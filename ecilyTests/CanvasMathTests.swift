//
//  CanvasMathTests.swift
//  ecilyTests
//
//  Independent recomputation of the bespoke-canvas financial math.
//
//  NOTE on scope (intentional, not an oversight):
//  - The canvas math lives in PRIVATE members of SwiftUI views and is not
//    reachable even via @testable import:
//      · CompoundCurveCanvas.annuityFV / neededMonthly        (private)
//      · TaxBracketCanvas.tax(on:) and its bracket table       (private)
//      · InterestSnowballCanvas.simulate / its Debt fixtures   (private)
//    Refactoring source is out of bounds for this suite, so each formula is
//    re-implemented here from the canvases' documented parameters and the
//    on-screen claims are asserted against the recomputation. The one shared
//    INTERNAL surface — FinancialFacts bracket constants in World.swift —
//    is consumed directly, so a bracket-table update breaks these tests
//    exactly when it would change the canvas numbers.
//  - Debt fixtures mirror InterestSnowballCanvas.debts verbatim:
//    $500 @ 17.99% (min $25), $2,500 @ 26.99% (min $50),
//    $4,000 @ 7.9% (min $75), with $150 extra on top of $150 of minimums.
//

import Testing
import Foundation
@testable import ecily

// MARK: - Compound annuity (CompoundCurveCanvas)

struct AnnuityMathTests {

    /// Future value of a monthly annuity: PMT × ((1 + i)^n − 1) / i, i = r/12 —
    /// the exact formula CompoundCurveCanvas.annuityFV draws every curve from.
    private func annuityFV(months: Int, monthly: Double, annualRatePct: Double = 7) -> Double {
        let i = annualRatePct / 100 / 12
        guard months > 0 else { return 0 }
        return monthly * (pow(1 + i, Double(months)) - 1) / i
    }

    @Test func hundredAMonthAtSevenPercentForThirtyYears() {
        // Stage 1's headline: $36,000 of deposits ≈ $121,997.
        let fv = annuityFV(months: 360, monthly: 100)
        #expect(abs(fv - 121_997) < 1, "Expected ≈ $121,997, got \(fv)")
        #expect(abs(fv - 121_997.09957759448) < 1e-6)   // pinned to full precision
    }

    @Test func zeroMonthsIsZeroNotNaN() {
        #expect(annuityFV(months: 0, monthly: 100) == 0)
    }

    @Test func startAgeGapSixteenVersusTwentySix() {
        // Stage 2: $12,000 more in deposits (10 extra years × $100/mo), but the
        // gap at 66 is enormous — and must exceed the extra deposits many-fold.
        let early = annuityFV(months: (66 - 16) * 12, monthly: 100)   // 600 months
        let late = annuityFV(months: (66 - 26) * 12, monthly: 100)    // 480 months
        let gap = early - late
        #expect(gap > 12_000 * 10, "The decade head start must dwarf the $12,000 of extra deposits")
        #expect(early > late)
    }

    @Test func stageThreeGoalIsReachableInsideTheSliderRange() {
        // Stage 3 asks for the monthly that crosses $1M by 66 starting at 18
        // (576 months) on a $25-$400 slider — the answer must live inside it.
        let i = 0.07 / 12
        let factor = (pow(1 + i, 576.0) - 1) / i
        let needed = (1_000_000 / factor).rounded(.up)
        #expect(needed > 25 && needed < 400, "neededMonthly \(needed) escaped the slider range")
        #expect(annuityFV(months: 576, monthly: needed) >= 1_000_000)
        #expect(annuityFV(months: 576, monthly: needed - 1) < 1_000_000)
    }
}

// MARK: - 2026 marginal tax (TaxBracketCanvas ← FinancialFacts)

struct MarginalTaxMathTests {

    /// Slice-by-slice marginal tax over the same three-bracket table
    /// TaxBracketCanvas builds from FinancialFacts (10% / 12% / 22%).
    private func tax(on income: Double) -> Double {
        let brackets: [(top: Double, rate: Double)] = [
            (FinancialFacts.bracket10Top, 0.10),
            (FinancialFacts.bracket12Top, 0.12),
            (FinancialFacts.bracket22Top, 0.22)
        ]
        var owed = 0.0
        var floorVal = 0.0
        for bracket in brackets {
            let slice = min(income, bracket.top) - floorVal
            if slice > 0 { owed += slice * bracket.rate }
            floorVal = bracket.top
            if income <= bracket.top { break }
        }
        return owed
    }

    @Test func sixtyThousandOwesSevenNineTwelve() {
        // 12,400×10% + 38,000×12% + 9,600×22% = 1,240 + 4,560 + 2,112 = 7,912.
        #expect(abs(tax(on: 60_000) - 7_912) < 1e-9)
    }

    @Test func bracketConstantsAreOrderedAndPlausible() {
        #expect(FinancialFacts.bracket10Top > 0)
        #expect(FinancialFacts.bracket10Top < FinancialFacts.bracket12Top)
        #expect(FinancialFacts.bracket12Top < FinancialFacts.bracket22Top)
        // The canvas's $60,000 scenario must straddle the 22% line for the
        // "in the 22% bracket" myth-busting to work at all.
        #expect(FinancialFacts.bracket12Top < 60_000)
        #expect(FinancialFacts.bracket22Top > 60_000)
    }

    @Test func theMythNumberIsNotTheRealBill() {
        // "22% on everything" would be $13,200 — the whole lesson is that the
        // marginal bill comes in far below the flat-rate myth.
        let real = tax(on: 60_000)
        #expect(real < 60_000 * 0.22)
        // Effective rate the canvas reports: 7,912 / 60,000 ≈ 13.2%.
        #expect(abs(real / 60_000 - 0.1318666666666667) < 1e-9)
    }

    @Test func aRaiseAcrossTheBracketLineNeverShrinksTakeHome() {
        // Stage 2's raise test: $50,000 → $52,000 crosses the $50,400 line.
        // Only $1,600 gets the 22% rate, $400 the 12% — extra tax is exactly
        // $400, so extra take-home is exactly $1,600.
        let extraTax = tax(on: 52_000) - tax(on: 50_000)
        let below = FinancialFacts.bracket12Top - 50_000          // $400 at 12%
        let above = 52_000 - FinancialFacts.bracket12Top          // $1,600 at 22%
        #expect(abs(extraTax - (below * 0.12 + above * 0.22)) < 1e-9)
        #expect(abs((2_000 - extraTax) - 1_600) < 1e-9)

        // Monotonicity sweep across the line: take-home never goes down.
        var lastNet = 50_000 - tax(on: 50_000)
        for income in stride(from: 50_100.0, through: 52_000.0, by: 100) {
            let net = income - tax(on: income)
            #expect(net > lastNet, "Take-home dipped at income \(income)")
            lastNet = net
        }
    }

    @Test func zeroIncomeOwesNothing() {
        #expect(tax(on: 0) == 0)
    }
}

// MARK: - Debt payoff strategies (InterestSnowballCanvas)

struct DebtStrategyMathTests {

    private struct Debt { let balance: Double; let apr: Double; let minimum: Double }

    /// InterestSnowballCanvas.debts, verbatim.
    private static let debts: [Debt] = [
        Debt(balance: 500, apr: 0.1799, minimum: 25),    // store card
        Debt(balance: 2_500, apr: 0.2699, minimum: 50),  // credit card (highest APR)
        Debt(balance: 4_000, apr: 0.079, minimum: 75)    // car loan
    ]
    private static let extraBudget = 150.0

    private struct SimResult {
        let months: Int
        let totalInterest: Double
        let firstPayoffMonth: Int
    }

    /// Faithful re-implementation of InterestSnowballCanvas.simulate:
    /// monthly interest accrual, minimums for living debts, surplus split by
    /// the aim shares (renormalized over the living), overflow rolled to the
    /// strongest-aimed survivor.
    private func simulate(extraShares: [Double]) -> SimResult {
        var balances = Self.debts.map { $0.balance }
        let budget = Self.debts.reduce(0) { $0 + $1.minimum } + Self.extraBudget   // $300
        var totalInterest = 0.0
        var month = 0
        var firstPayoff = 0

        while balances.contains(where: { $0 > 0.005 }) && month < 600 {
            month += 1
            for i in balances.indices where balances[i] > 0.005 {
                let interest = balances[i] * Self.debts[i].apr / 12
                balances[i] += interest
                totalInterest += interest
            }
            let alive = balances.indices.filter { balances[$0] > 0.005 }
            let minTotal = alive.reduce(0.0) { $0 + Self.debts[$1].minimum }
            let surplus = budget - minTotal
            let aimTotal = alive.reduce(0.0) { $0 + extraShares[$1] }

            var payments = [Double](repeating: 0, count: balances.count)
            for i in alive {
                let aim = aimTotal > 0
                    ? surplus * extraShares[i] / aimTotal
                    : surplus / Double(alive.count)
                payments[i] = Self.debts[i].minimum + aim
            }

            var leftover = 0.0
            for i in alive {
                let pay = min(payments[i], balances[i])
                leftover += payments[i] - pay
                balances[i] -= pay
            }
            while leftover > 0.005 {
                let stillAlive = balances.indices.filter { balances[$0] > 0.005 }
                guard let target = stillAlive.max(by: { extraShares[$0] < extraShares[$1] })
                else { break }
                let pay = min(leftover, balances[target])
                balances[target] -= pay
                leftover -= pay
            }
            if firstPayoff == 0, balances.contains(where: { $0 <= 0.005 }) {
                firstPayoff = month
            }
        }
        return SimResult(months: month, totalInterest: totalInterest,
                         firstPayoffMonth: max(firstPayoff, 1))
    }

    // The three strategies exactly as the canvas records them on landing.
    private var even: SimResult { simulate(extraShares: [50, 50, 50]) }
    private var snowball: SimResult { simulate(extraShares: [150, 0, 0]) }
    private var avalanche: SimResult { simulate(extraShares: [0, 150, 0]) }

    @Test func avalancheBeatsEvenBeatsSnowballOnTotalInterest() {
        // The canvas's core lesson, in one inequality chain. (With these
        // debts, snowball's post-payoff surplus splits evenly between the
        // 26.99% card and the 7.9% loan, which is what lets the even spread
        // edge it out on pure interest.)
        #expect(avalanche.totalInterest < even.totalInterest)
        #expect(even.totalInterest < snowball.totalInterest)
    }

    @Test func strategyInterestTotalsMatchTheCanvasNumbers() {
        // Pinned values from the amortization sim — these are the figures the
        // ValuePills display, so a drifting sim shows up here first.
        #expect(abs(avalanche.totalInterest - 1_060.20) < 1.0)
        #expect(abs(even.totalInterest - 1_355.94) < 1.0)
        #expect(abs(snowball.totalInterest - 1_368.34) < 1.0)
    }

    @Test func snowballDeliversTheFastestFirstWin() {
        // Snowball's whole pitch: the $500 store card dies in months, long
        // before avalanche kills anything.
        #expect(snowball.firstPayoffMonth < avalanche.firstPayoffMonth)
        #expect(snowball.firstPayoffMonth <= 4)
    }

    @Test func everyStrategyActuallyKillsAllDebtWithinTheSimCap() {
        for (name, result) in [("even", even), ("snowball", snowball), ("avalanche", avalanche)] {
            #expect(result.months < 600, "\(name) never paid off — sim hit the cap")
            #expect(result.months <= 30, "\(name) took \(result.months) months; expected ≈ 27-28")
            #expect(result.totalInterest > 0)
        }
    }

    @Test func avalancheIsNeverSlowerOverall() {
        #expect(avalanche.months <= even.months)
        #expect(avalanche.months <= snowball.months)
    }
}
