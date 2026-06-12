// PortfolioService.swift
// ecily — Firestore ops + trade math for the single-player paper portfolio.
//
// Extracted from UserViewModel (portfolioBuy / portfolioSell / savePortfolioOnly)
// so the money-moving mutations live behind one seam. The trade math itself is
// pure (PortfolioTradeMath) and unit-testable without Firestore; the service
// wraps it in the same atomic runTransaction pattern the view model used:
// read the live user document, mutate ONLY the portfolio field, write it back —
// so no concurrent XP grant, lesson completion, or streak update can be
// silently overwritten.

import Foundation
import FirebaseFirestore

// MARK: - Pure Trade Math (the Firestore-free seam)

/// Average-cost paper-trading math, exactly as the Firestore transactions
/// apply it. Pure value-in/value-out — no I/O, no side effects — so the
/// cost/proceeds, weighted-average basis, and guard rules are unit-testable.
enum PortfolioTradeMath {

    /// Shares-owned guard slack on a sell — "sell ALL" survives float drift.
    static let sellShareEpsilon = 0.00001
    /// Positions below this share count after a sell are removed as dust.
    static let dustShareThreshold = 0.0001

    struct SellOutcome {
        let portfolio: Portfolio
        /// Realized P&L on the shares sold (proceeds vs average cost basis).
        let realizedPnL: Double
    }

    /// Applies a buy: deducts cost from cash and merges the lot into the
    /// holding at the share-weighted average price. Throws
    /// `TradeError.insufficientFunds` when cost exceeds the cash balance.
    static func applyingBuy(to portfolio: Portfolio, symbol: String, shares: Double, price: Double) throws -> Portfolio {
        var p = portfolio
        let cost = shares * price
        guard p.balance >= cost else { throw TradeError.insufficientFunds }

        p.balance -= cost
        if let idx = p.holdings.firstIndex(where: { $0.symbol == symbol }) {
            let existing = p.holdings[idx]
            let totalShares = existing.shares + shares
            let newAvg = ((existing.avgBuyPrice * existing.shares) + (price * shares)) / totalShares
            p.holdings[idx].shares      = totalShares
            p.holdings[idx].avgBuyPrice = newAvg
            p.holdings[idx].currentPrice = price
        } else {
            p.holdings.append(Portfolio.Holding(
                symbol: symbol, shares: shares, avgBuyPrice: price, currentPrice: price
            ))
        }
        p.recordSnapshot()
        return p
    }

    /// Applies a sell: credits proceeds to cash, trims (or removes) the
    /// holding, and reports realized P&L on the shares sold. Throws
    /// `TradeError.notOwned` / `.insufficientShares` on bad orders.
    static func applyingSell(to portfolio: Portfolio, symbol: String, shares: Double, price: Double) throws -> SellOutcome {
        var p = portfolio
        guard let idx = p.holdings.firstIndex(where: { $0.symbol == symbol }) else {
            throw TradeError.notOwned
        }
        guard p.holdings[idx].shares >= shares - sellShareEpsilon else {
            throw TradeError.insufficientShares
        }

        // Realized P&L on the shares being sold (proceeds vs cost basis).
        let realizedPnL = (price - p.holdings[idx].avgBuyPrice) * shares
        p.balance += shares * price
        let remaining = p.holdings[idx].shares - shares
        if remaining < dustShareThreshold {
            p.holdings.remove(at: idx)
        } else {
            p.holdings[idx].shares       = remaining
            p.holdings[idx].currentPrice = price
        }
        p.recordSnapshot()
        return SellOutcome(portfolio: p, realizedPnL: realizedPnL)
    }
}

// MARK: - Portfolio Service (Firestore execution)

@MainActor
final class PortfolioService {

    struct SellResult {
        let portfolio: Portfolio
        let realizedPnL: Double
    }

    private let db = Firestore.firestore()

    /// Executes a buy inside a Firestore transaction. Returns the updated
    /// portfolio on a committed write, or nil when the transaction no-oped
    /// (encode failure) — matching the prior UserViewModel behavior exactly.
    func executeBuy(uid: String, symbol: String, shares: Double, price: Double) async throws -> Portfolio? {
        let userRef = db.collection("users").document(uid)

        var tradeError: Error?
        var updatedPortfolio: Portfolio?

        _ = try await db.runTransaction { transaction, errorPointer in
            let snap: DocumentSnapshot
            do { snap = try transaction.getDocument(userRef) }
            catch let e as NSError { errorPointer?.pointee = e; return nil }

            guard var u = try? snap.data(as: EcilyUser.self) else {
                errorPointer?.pointee = NSError(domain: "TradeError", code: 100,
                    userInfo: [NSLocalizedDescriptionKey: "Could not read account data."])
                return nil
            }
            do {
                u.portfolio = try PortfolioTradeMath.applyingBuy(
                    to: u.portfolio, symbol: symbol, shares: shares, price: price
                )
            } catch {
                tradeError = error; return nil
            }

            guard let encoded = try? Firestore.Encoder().encode(u.portfolio) else { return nil }
            transaction.updateData(["portfolio": encoded], forDocument: userRef)
            updatedPortfolio = u.portfolio
            return nil
        }

        if let err = tradeError { throw err }
        return updatedPortfolio
    }

    /// Executes a sell inside a Firestore transaction. Returns the updated
    /// portfolio plus the realized P&L on a committed write, or nil when the
    /// transaction no-oped (encode failure).
    func executeSell(uid: String, symbol: String, shares: Double, price: Double) async throws -> SellResult? {
        let userRef = db.collection("users").document(uid)

        var tradeError: Error?
        var result: SellResult?

        _ = try await db.runTransaction { transaction, errorPointer in
            let snap: DocumentSnapshot
            do { snap = try transaction.getDocument(userRef) }
            catch let e as NSError { errorPointer?.pointee = e; return nil }

            guard var u = try? snap.data(as: EcilyUser.self) else {
                errorPointer?.pointee = NSError(domain: "TradeError", code: 100,
                    userInfo: [NSLocalizedDescriptionKey: "Could not read account data."])
                return nil
            }
            let outcome: PortfolioTradeMath.SellOutcome
            do {
                outcome = try PortfolioTradeMath.applyingSell(
                    to: u.portfolio, symbol: symbol, shares: shares, price: price
                )
            } catch {
                tradeError = error; return nil
            }
            u.portfolio = outcome.portfolio

            guard let encoded = try? Firestore.Encoder().encode(u.portfolio) else { return nil }
            transaction.updateData(["portfolio": encoded], forDocument: userRef)
            result = SellResult(portfolio: outcome.portfolio, realizedPnL: outcome.realizedPnL)
            return nil
        }

        if let err = tradeError { throw err }
        return result
    }

    /// Writes only the portfolio field — safe to call concurrently with
    /// other user-document writes (XP, streak, lesson progress).
    func savePortfolio(uid: String, _ portfolio: Portfolio) async {
        do {
            let encoded = try Firestore.Encoder().encode(portfolio)
            try await db.collection("users").document(uid).updateData(["portfolio": encoded])
        } catch {
            AppConstants.logError(error, context: "savePortfolioOnly")
        }
    }
}
