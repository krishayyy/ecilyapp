//
//  BespokeCanvasRegistry.swift
//  ecily
//
//  Flagship lessons get hand-built, multi-stage interactives instead of the
//  generic explore archetypes. This registry is the single source of truth
//  for which lessons have one — the engine consults it when sequencing and
//  the player resolves the view through it.
//

import SwiftUI

enum BespokeCanvasRegistry {

    /// Lesson IDs with a bespoke interactive, and the eyebrow each shows.
    private static let eyebrows: [String: String] = [
        "ws_04": "TIME MACHINE",       // compound interest
        "ws_08": "BEAT THE MARKET",    // timing vs DCA
        "tt_04": "TEAR IT OPEN",       // FICA / paycheck deductions
        "cc_02": "CONTROL BOARD",      // credit score factors
        "bc_03": "BUILD THE BUDGET",   // 50/30/20
        "bc_04": "STRESS TEST",        // emergency fund
        "ws_03": "SPREAD THE CHIPS",   // diversification
        "ws_05": "SKETCH THE CURVE",   // Roth IRA / monthly compounding
        "ws_09": "MATCH THE MONEY",    // risk vs reward ladder
        "tt_01": "STACK THE SLICES",   // marginal brackets
        "cc_03": "THE 30% DIAL",       // credit utilization
        "cc_08": "KILL THE DEBT"       // avalanche vs snowball
    ]

    static func hasCanvas(for lessonID: String) -> Bool {
        eyebrows[lessonID] != nil
    }

    static func eyebrow(for lessonID: String) -> String {
        eyebrows[lessonID] ?? "TRY IT"
    }

    /// Stage counts drive the player's expectations (dots, a11y copy).
    /// Two-goal canvases report 2 so DONE lands exactly when the canvas does.
    static func stageCount(for lessonID: String) -> Int {
        switch lessonID {
        case "ws_03", "ws_09", "tt_01", "cc_03": return 2
        default: return 3
        }
    }

    @ViewBuilder
    static func view(for lessonID: String, context: BespokeCanvasContext) -> some View {
        switch lessonID {
        case "ws_04": TimeMachineCanvas(context: context)
        case "ws_08": MarketTimingCanvas(context: context)
        case "tt_04": PaycheckTearCanvas(context: context)
        case "cc_02": CreditControlBoardCanvas(context: context)
        case "bc_03": BudgetBuilderCanvas(context: context)
        case "bc_04": FundShieldCanvas(context: context)
        case "ws_03": DiversificationCanvas(context: context)
        case "ws_05": CompoundCurveCanvas(context: context)
        case "ws_09": RiskLadderCanvas(context: context)
        case "tt_01": TaxBracketCanvas(context: context)
        case "cc_03": UtilizationDialCanvas(context: context)
        case "cc_08": InterestSnowballCanvas(context: context)
        default: EmptyView()
        }
    }
}
