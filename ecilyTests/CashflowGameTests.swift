//
//  CashflowGameTests.swift
//  ecilyTests
//
//  Income integrity for "Cashflow: 30 Days": 4 paydays (days 7/14/21/28) of
//  monthlyIncome/4 must hand the player exactly the monthly income the
//  scenario promises — no 4.33-weeks rounding leak.
//

import Testing
import Foundation
import SwiftUI
@testable import ecily

struct CashflowIncomeTests {

    private func neutralChoice() -> CashflowChoice {
        CashflowChoice(label: "Do nothing", cashImpact: 0, savingsImpact: 0,
                       stressDelta: 0, outcome: "", insight: nil)
    }

    private func scenario(startingCash: Double, monthlyIncome: Double,
                          bills: [CashflowScenario.FixedExpense] = []) -> CashflowScenario {
        CashflowScenario(id: "test_scenario", title: "Test", subtitle: "",
                         icon: "house.fill", accent: .blue,
                         startingCash: startingCash, monthlyIncome: monthlyIncome,
                         fixedExpenses: bills, context: "")
    }

    /// Plays the full 30-day month making only zero-impact choices, so the
    /// final cash isolates exactly what the income/bill engine paid out.
    private func playFullMonth(_ s: CashflowScenario) -> CashflowGameState {
        let state = CashflowGameState(scenario: s)
        var safety = 0
        while state.phase != .finale && safety < 200 {
            state.chooseOption(neutralChoice())   // event -> outcome
            state.advance()                       // outcome -> dayEnd
            state.advance()                       // dayEnd -> bills+income, next day
            safety += 1
        }
        return state
    }

    @Test func fourPaydaysPayExactlyMonthlyIncome() {
        // $1,200/mo over a 30-day month: paydays on 7/14/21/28 at $300 each
        // must land on EXACTLY $1,200 — strict equality, no float dust.
        let state = playFullMonth(scenario(startingCash: 0, monthlyIncome: 1200))
        #expect(state.phase == .finale)
        #expect(state.currentDay == 30)
        #expect(state.cash == 1200)
        #expect(state.savings == 0)
        #expect(state.finalNetWorth == 1200)
    }

    @Test func thirtyDayMonthContainsExactlyFourPaydays() {
        // The engine pays on day % 7 == 0 — a 30-day month must contain
        // exactly 4 such days (7, 14, 21, 28). 29 days would silently
        // underpay; 35 would overpay.
        let paydays = (1...30).filter { $0 % 7 == 0 }
        #expect(paydays == [7, 14, 21, 28])
    }

    @Test func weeklySplitTimesFourReconstructsMonthlyIncomeForEveryScenario() {
        // Division by 4 is exact in binary floating point, so the 4-payday
        // model can never under- or over-pay any catalog scenario.
        for s in CashflowScenarioCatalog.all {
            let weekly = s.monthlyIncome / 4
            #expect(weekly * 4 == s.monthlyIncome,
                    "Scenario \(s.id): weekly×4 must equal monthlyIncome exactly")
        }
    }

    @Test func everyCatalogScenarioMonthBalancesToTheDollar() {
        // startingCash + monthlyIncome - all fixed bills == final cash when
        // the player makes only neutral choices, for every shipped scenario.
        for s in CashflowScenarioCatalog.all {
            let state = playFullMonth(s)
            let billTotal = s.fixedExpenses
                .filter { (1...30).contains($0.dayOfMonth) }
                .reduce(0) { $0 + $1.amount }
            let expected = s.startingCash + s.monthlyIncome - billTotal
            #expect(state.phase == .finale, "Scenario \(s.id) never reached the finale")
            #expect(abs(state.cash - expected) < 0.0001,
                    "Scenario \(s.id): expected \(expected), got \(state.cash)")
        }
    }

    @Test func billsAreChargedOnTheirDayExactlyOnce() {
        let s = scenario(startingCash: 100, monthlyIncome: 0, bills: [
            .init(label: "Phone", amount: 40, dayOfMonth: 5),
            .init(label: "Subscription", amount: 11.99, dayOfMonth: 12),
        ])
        let state = playFullMonth(s)
        #expect(abs(state.cash - (100 - 40 - 11.99)) < 0.0001)
    }
}
