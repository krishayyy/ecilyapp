//
//  DecisionLibrary.swift
//  ecily
//
//  The registry of authored `.decide` configs, keyed by lesson id. This is the
//  router only: it dispatches on the lesson's world prefix to a per-world
//  partial file (`DecisionLibrary+<World>.swift`), so the rollout fleet edits
//  ONLY its own world's file — never this one — and never collides.
//
//  Graceful degradation is the core contract: a lesson with no config returns
//  nil, and `InteractiveLessonEngine.build` falls back to the existing
//  bespoke/explore path. A half-finished world never breaks the build or the
//  player; it just keeps the old generic interactive until its config lands.
//

import Foundation

enum DecisionLibrary {

    /// Flagship lessons whose hand-built bespoke canvas is richer AND already
    /// losable, so we keep the flagship instead of the generic decide surface.
    /// (BudgetBuilder = bc_03, FundShield = bc_04.) Returning nil here lets
    /// `InteractiveLessonEngine.build` fall through to the `.bespoke` beat.
    private static let keepBespoke: Set<String> = ["bc_03", "bc_04"]

    /// The authored decision for a lesson, or nil to fall back to bespoke/explore.
    static func config(for lessonID: String, tier: AgeGroup? = nil) -> DecisionConfig? {
        if keepBespoke.contains(lessonID) { return nil }
        let prefix = lessonID.split(separator: "_").first.map(String.init) ?? ""
        switch prefix {
        case "bc": return budgetCityDecision(lessonID, tier: tier)
        case "ws": return wallStreetDecision(lessonID, tier: tier)
        case "mm": return moneyMindsetDecision(lessonID, tier: tier)
        case "cc": return creditCityDecision(lessonID, tier: tier)
        case "fj": return firstJobDecision(lessonID, tier: tier)
        case "tt": return taxTownDecision(lessonID, tier: tier)
        case "cz": return cryptoZoneDecision(lessonID, tier: tier)
        case "ir": return insuranceRiskDecision(lessonID, tier: tier)
        case "re": return realEstateDecision(lessonID, tier: tier)
        case "ab": return adultingBasicsDecision(lessonID, tier: tier)
        default:   return nil
        }
    }

    static func has(_ lessonID: String) -> Bool { config(for: lessonID) != nil }
}
