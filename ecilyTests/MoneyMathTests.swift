//
//  MoneyMathTests.swift
//  ecilyTests
//
//  Core money math: compound growth, paycheck deductions, and portfolio
//  cost-basis / P&L primitives.
//
//  NOTE on scope (intentional, not an oversight):
//  - EcilyMoneyKit.swift contains only visual components and a *private*
//    currency formatter — it has no testable math API. The model-level
//    compound-interest API in the codebase is
//    MoneyRaceChallenge.Account.balance(startAmount:after:), tested here.
//  - A monthly-contribution annuity ("$100/mo at 7% for 10 years") does not
//    exist as a model API anywhere in the app — the only pow()-based
//    projections outside LessonGameModels live in private computed properties
//    inside views (ShopView, SaveView, TimeMachineCanvas) and cannot be
//    tested without refactoring source, which this suite must not do.
//  - The two-lot average-cost merge on a buy lives only inside the Firestore
//    transaction closure of UserViewModel.portfolioBuy/portfolioSell and is
//    not unit-testable without a Firestore emulator or a source refactor.
//    The cost-basis *primitives* it feeds (Holding.gainLoss,
//    Holding.gainLossPercent with its divide-by-zero guard, and
//    Portfolio.totalValue) are tested below.
//

import Testing
import Foundation
import SwiftUI
@testable import ecily

// MARK: - Compound growth (MoneyRaceChallenge.Account.balance)

struct CompoundGrowthTests {

    private func account(rate: Double) -> MoneyRaceChallenge.Account {
        MoneyRaceChallenge.Account(
            name: "Test", sublabel: "", annualRate: rate,
            color: .blue, isCorrect: true
        )
    }

    @Test func lumpSumAtSevenPercentForTenYears() {
        // $100 at 7%/yr for 10 years = 100 * 1.07^10 = $196.7151357...
        let value = account(rate: 0.07).balance(startAmount: 100, after: 10)
        #expect(abs(value - 196.71513572895657) < 1e-9)
    }

    @Test func lumpSumAtTenPercentForThirtyYears() {
        // $1,000 at 10%/yr for 30 years = 1000 * 1.1^30 ≈ $17,449.40
        let value = account(rate: 0.10).balance(startAmount: 1000, after: 30)
        #expect(abs(value - 1000 * pow(1.1, 30)) < 1e-6)
        #expect(abs(value - 17449.402268886445) < 1e-6)
    }

    @Test func zeroRateNeverGrows() {
        let value = account(rate: 0).balance(startAmount: 500, after: 25)
        #expect(value == 500)
    }

    @Test func zeroYearsReturnsPrincipal() {
        let value = account(rate: 0.07).balance(startAmount: 250, after: 0)
        #expect(value == 250)
    }

    @Test func growthIsMonotonicInYears() {
        let acct = account(rate: 0.05)
        var previous = acct.balance(startAmount: 100, after: 0)
        for years in 1...40 {
            let next = acct.balance(startAmount: 100, after: years)
            #expect(next > previous, "Balance must strictly grow year over year at a positive rate")
            previous = next
        }
    }
}

// MARK: - Paycheck math (PaycheckDecoderChallenge.netPay)

struct PaycheckMathTests {

    @Test func netPayIsGrossMinusAllDeductions() {
        let challenge = PaycheckDecoderChallenge(
            employer: "Test Co",
            grossPay: 1000,
            deductions: [
                .init(name: "Federal tax", amount: 120,    explanation: "", color: .red),
                .init(name: "FICA",        amount: 76.50,  explanation: "", color: .red),
                .init(name: "State tax",   amount: 50,     explanation: "", color: .red),
            ]
        )
        #expect(abs(challenge.netPay - 753.50) < 1e-9)
    }

    @Test func netPayWithNoDeductionsEqualsGross() {
        let challenge = PaycheckDecoderChallenge(employer: "T", grossPay: 840, deductions: [])
        #expect(challenge.netPay == 840)
    }
}

// MARK: - Portfolio cost basis & P/L (Portfolio / Portfolio.Holding)

struct PortfolioMathTests {

    @Test func unrealizedGainOnAWinningPosition() {
        let h = Portfolio.Holding(symbol: "AAPL", shares: 10, avgBuyPrice: 50, currentPrice: 65)
        #expect(h.currentValue == 650)
        #expect(h.gainLoss == 150)                       // (65 - 50) * 10
        #expect(abs(h.gainLossPercent - 30) < 1e-9)      // +30%
    }

    @Test func unrealizedLossOnALosingPosition() {
        let h = Portfolio.Holding(symbol: "MEME", shares: 5, avgBuyPrice: 100, currentPrice: 40)
        #expect(h.gainLoss == -300)                      // (40 - 100) * 5
        #expect(abs(h.gainLossPercent - (-60)) < 1e-9)   // -60%
    }

    @Test func zeroCostBasisDoesNotDivideByZero() {
        // Divide-by-zero guard: avgBuyPrice == 0 must yield 0%, not inf/NaN.
        let h = Portfolio.Holding(symbol: "FREE", shares: 3, avgBuyPrice: 0, currentPrice: 12)
        #expect(h.gainLossPercent == 0)
        #expect(h.gainLossPercent.isFinite)
        #expect(h.gainLoss == 36)                        // absolute gain still real
    }

    @Test func totalValueIsCashPlusMarketValueOfHoldings() {
        let p = Portfolio(
            balance: 1000,
            holdings: [
                .init(symbol: "A", shares: 10, avgBuyPrice: 50, currentPrice: 65),  // 650
                .init(symbol: "B", shares: 2,  avgBuyPrice: 30, currentPrice: 25),  // 50
            ],
            isPermanent: true
        )
        #expect(abs(p.totalValue - 1700) < 1e-9)
    }

    @Test func emptyPortfolioTotalValueIsJustCash() {
        let p = Portfolio(balance: 5000, holdings: [], isPermanent: true)
        #expect(p.totalValue == 5000)
    }

    /// Documents the average-cost / realized-P&L model the trading code uses
    /// (UserViewModel.portfolioBuy/portfolioSell embed these same formulas in
    /// Firestore transactions). Buy 2 lots, sell part: average cost is the
    /// share-weighted blend, realized P&L is (price - avg) * sharesSold, and
    /// the remainder keeps the same basis (unrealized P&L on what's left).
    @Test func twoLotAverageCostAndPartialSale() {
        // Lot 1: 10 @ $50. Lot 2: 10 @ $70.
        let lot1Shares = 10.0, lot1Price = 50.0
        let lot2Shares = 10.0, lot2Price = 70.0
        let totalShares = lot1Shares + lot2Shares
        let avg = ((lot1Price * lot1Shares) + (lot2Price * lot2Shares)) / totalShares
        #expect(avg == 60)   // weighted average cost

        // Sell 5 @ $80 — same realized-P&L formula as portfolioSell.
        let sellShares = 5.0, sellPrice = 80.0
        let realized = (sellPrice - avg) * sellShares
        #expect(realized == 100)   // (80 - 60) * 5

        // The remaining position keeps the $60 basis.
        let remaining = Portfolio.Holding(
            symbol: "T", shares: totalShares - sellShares,
            avgBuyPrice: avg, currentPrice: sellPrice
        )
        #expect(remaining.shares == 15)
        #expect(remaining.gainLoss == 300)               // (80 - 60) * 15
        #expect(abs(remaining.gainLossPercent - 33.333333333333336) < 1e-9)
    }
}
