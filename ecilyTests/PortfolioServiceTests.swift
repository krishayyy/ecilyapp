//
//  PortfolioServiceTests.swift
//  ecilyTests
//
//  Trade math extracted from UserViewModel's Firestore transactions into
//  PortfolioTradeMath (see PortfolioService.swift). These are the formulas the
//  live buy/sell path applies inside its transaction — now pure and testable:
//  cost/proceeds, weighted-average cost basis, realized P&L, dust removal,
//  and the insufficient-funds / insufficient-shares / not-owned guards.
//  Firestore stays behind the PortfolioService seam; nothing here touches it.
//

import Testing
import Foundation
@testable import ecily

// MARK: - Buys (cost + weighted-average basis)

struct PortfolioTradeMathBuyTests {

    private func portfolio(balance: Double, holdings: [Portfolio.Holding] = []) -> Portfolio {
        Portfolio(balance: balance, holdings: holdings, isPermanent: true)
    }

    @Test func firstBuyDeductsCostAndOpensPosition() throws {
        let p = try PortfolioTradeMath.applyingBuy(
            to: portfolio(balance: 10_000), symbol: "AAPL", shares: 10, price: 150
        )
        #expect(abs(p.balance - 8_500) < 1e-9)           // 10000 - 10*150
        #expect(p.holdings.count == 1)
        let h = try #require(p.holdings.first)
        #expect(h.symbol == "AAPL")
        #expect(h.shares == 10)
        #expect(h.avgBuyPrice == 150)
        #expect(h.currentPrice == 150)
    }

    @Test func secondLotBlendsToWeightedAverageCost() throws {
        // Lot 1: 10 @ $50 already held. Lot 2: 10 @ $70.
        let start = portfolio(
            balance: 1_000,
            holdings: [.init(symbol: "T", shares: 10, avgBuyPrice: 50, currentPrice: 50)]
        )
        let p = try PortfolioTradeMath.applyingBuy(to: start, symbol: "T", shares: 10, price: 70)
        let h = try #require(p.holdings.first)
        #expect(h.shares == 20)
        #expect(h.avgBuyPrice == 60)                     // (50*10 + 70*10) / 20
        #expect(h.currentPrice == 70)                    // marked to the fill price
        #expect(abs(p.balance - 300) < 1e-9)             // 1000 - 700
        #expect(p.holdings.count == 1)                   // merged, not a second row
    }

    @Test func buyForExactBalanceIsAllowed() throws {
        let p = try PortfolioTradeMath.applyingBuy(
            to: portfolio(balance: 500), symbol: "VTI", shares: 2, price: 250
        )
        #expect(p.balance == 0)
        #expect(p.holdings.first?.shares == 2)
    }

    @Test func insufficientFundsThrowsAndChangesNothing() {
        let start = portfolio(balance: 100)
        #expect {
            try PortfolioTradeMath.applyingBuy(to: start, symbol: "NVDA", shares: 1, price: 100.01)
        } throws: { error in
            guard case TradeError.insufficientFunds = error else { return false }
            return true
        }
        // Value semantics: the caller's portfolio is untouched on failure.
        #expect(start.balance == 100)
        #expect(start.holdings.isEmpty)
    }

    @Test func buyRecordsASnapshot() throws {
        let p = try PortfolioTradeMath.applyingBuy(
            to: portfolio(balance: 1_000), symbol: "SPY", shares: 1, price: 400
        )
        #expect(p.snapshots.count == 1)
        // Snapshot captures total value (cash + market value) after the trade.
        #expect(abs((p.snapshots.first?.totalValue ?? 0) - 1_000) < 1e-9)
    }
}

// MARK: - Sells (proceeds + realized P&L + guards)

struct PortfolioTradeMathSellTests {

    /// 15 shares @ $60 basis with $300 cash — the canonical fixture.
    private func heldPortfolio(shares: Double = 15, avg: Double = 60, cash: Double = 300) -> Portfolio {
        Portfolio(
            balance: cash,
            holdings: [.init(symbol: "T", shares: shares, avgBuyPrice: avg, currentPrice: avg)],
            isPermanent: true
        )
    }

    @Test func partialSellCreditsProceedsAndRealizesPnL() throws {
        // Sell 5 @ $80 against a $60 basis — same formula the live path uses.
        let out = try PortfolioTradeMath.applyingSell(
            to: heldPortfolio(), symbol: "T", shares: 5, price: 80
        )
        #expect(abs(out.portfolio.balance - 700) < 1e-9)     // 300 + 5*80
        #expect(out.realizedPnL == 100)                      // (80 - 60) * 5
        let h = try #require(out.portfolio.holdings.first)
        #expect(h.shares == 10)
        #expect(h.avgBuyPrice == 60)                         // remainder keeps its basis
        #expect(h.currentPrice == 80)                        // marked to the fill price
    }

    @Test func realizedLossIsNegative() throws {
        let out = try PortfolioTradeMath.applyingSell(
            to: heldPortfolio(avg: 100), symbol: "T", shares: 5, price: 40
        )
        #expect(out.realizedPnL == -300)                     // (40 - 100) * 5
        #expect(abs(out.portfolio.balance - 500) < 1e-9)     // 300 + 5*40
    }

    @Test func sellingEverythingRemovesTheHolding() throws {
        let out = try PortfolioTradeMath.applyingSell(
            to: heldPortfolio(shares: 15), symbol: "T", shares: 15, price: 80
        )
        #expect(out.portfolio.holdings.isEmpty)
        #expect(abs(out.portfolio.balance - 1_500) < 1e-9)   // 300 + 15*80
    }

    @Test func dustRemainderBelowThresholdIsRemoved() throws {
        // Remaining 0.00005 < 0.0001 dust threshold → position closed.
        let out = try PortfolioTradeMath.applyingSell(
            to: heldPortfolio(shares: 1.00005), symbol: "T", shares: 1, price: 60
        )
        #expect(out.portfolio.holdings.isEmpty)
    }

    @Test func epsilonToleranceAllowsSellAllAfterFloatDrift() throws {
        // "Sell ALL" can ask for marginally more than owned (string round-trip
        // drift); the 1e-5 epsilon guard must let it through.
        let owned = 3.0000000001
        let out = try PortfolioTradeMath.applyingSell(
            to: heldPortfolio(shares: owned), symbol: "T", shares: 3.000000005, price: 60
        )
        #expect(out.portfolio.holdings.isEmpty)
    }

    @Test func sellingMoreThanOwnedThrowsInsufficientShares() {
        let start = heldPortfolio(shares: 2)
        #expect {
            try PortfolioTradeMath.applyingSell(to: start, symbol: "T", shares: 3, price: 60)
        } throws: { error in
            guard case TradeError.insufficientShares = error else { return false }
            return true
        }
        #expect(start.holdings.first?.shares == 2)           // untouched on failure
        #expect(start.balance == 300)
    }

    @Test func sellingAnUnownedSymbolThrowsNotOwned() {
        #expect {
            try PortfolioTradeMath.applyingSell(to: heldPortfolio(), symbol: "ZZZZ", shares: 1, price: 10)
        } throws: { error in
            guard case TradeError.notOwned = error else { return false }
            return true
        }
    }

    @Test func sellRecordsASnapshot() throws {
        let out = try PortfolioTradeMath.applyingSell(
            to: heldPortfolio(), symbol: "T", shares: 5, price: 80
        )
        #expect(out.portfolio.snapshots.count == 1)
    }

    @Test func buyThenPartialSellRoundTripMatchesMoneyMathModel() throws {
        // Mirrors MoneyMathTests.twoLotAverageCostAndPartialSale end-to-end
        // through the real mutation API: two lots, then a partial sale.
        var p = Portfolio(balance: 10_000, holdings: [], isPermanent: true)
        p = try PortfolioTradeMath.applyingBuy(to: p, symbol: "T", shares: 10, price: 50)
        p = try PortfolioTradeMath.applyingBuy(to: p, symbol: "T", shares: 10, price: 70)
        #expect(p.holdings.first?.avgBuyPrice == 60)

        let out = try PortfolioTradeMath.applyingSell(to: p, symbol: "T", shares: 5, price: 80)
        #expect(out.realizedPnL == 100)                      // (80 - 60) * 5
        let h = try #require(out.portfolio.holdings.first)
        #expect(h.shares == 15)
        #expect(h.gainLoss == 300)                           // (80 - 60) * 15 unrealized
        // Cash: 10000 - 500 - 700 + 400 = 9200
        #expect(abs(out.portfolio.balance - 9_200) < 1e-9)
    }
}
