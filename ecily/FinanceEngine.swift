//
//  FinanceEngine.swift
//  ecily
//
//  THE moat. Not a course — a loop. A decaying LearnerState, a deterministic
//  SELECT rubric that scores every candidate beat for THIS person right now,
//  and a Reducer that folds the outcome back in so the next pick changes. The
//  catalog is tiny on purpose: never-ending comes from concept × lens × state,
//  not from authoring more lessons.
//
//  The model is a commodity; THIS rubric is the product. All numbers are real
//  (FinanceMath), never guessed.
//

import Foundation

// MARK: - Concepts

enum FinanceConceptID: String, CaseIterable {
    case needsVsWants, budgetRule, emergencyFund, compoundInterest, firstInvestment, debtPayoff
}

/// Per-concept memory: how often seen, how well grasped (decays over time).
struct ConceptCell {
    var seen: Int = 0
    var grasp: Double = 0           // 0…1
    var lastSeenDay: Int = -999     // for cooldown / decay (days since epoch)
}

// MARK: - LearnerState (the thing the rubric reads)

struct LearnerState {
    var name: String
    var stage: MeetYouStage?
    var income: IncomeMode?
    var feeling: MoneyFeeling?
    var goal: MoneyGoal?
    var monthly: Double
    var concepts: [FinanceConceptID: ConceptCell] = [:]
    var recent: [FinanceConceptID] = []     // last few, for the recency cooldown
    var today: Int                          // day index, so cooldown/decay are testable

    init(seed: LearnerStateSeed, today: Int = 0) {
        name = seed.firstName
        stage = seed.stage
        income = seed.income
        feeling = seed.feeling
        goal = seed.goal
        monthly = max(seed.monthly, 20)
        self.today = today
    }

    func cell(_ id: FinanceConceptID) -> ConceptCell { concepts[id] ?? ConceptCell() }
}

// MARK: - Beat (what SELECT produces, GENERATE fills, the user ACTs on)

struct EngineBeat: Identifiable {
    let id = UUID()
    let concept: FinanceConceptID
    let lensID: String
    let reason: String          // the human "why this?" (debug + in-app)
    let reaction: String        // grey framing, name woven in
    let prompt: String          // the predict question
    let options: [String]       // predict-commit
    let correctIndex: Int
    let revealHeadline: String  // the felt payoff (real number)
    let revealBody: String
}

// MARK: - Catalog model

struct ConceptLens {
    let id: String
    let applies: (LearnerState) -> Bool
    let make: (LearnerState) -> EngineBeat
}

struct ConceptDef {
    let id: FinanceConceptID
    let prereqs: [FinanceConceptID]
    /// PUSH — how urgently this person's situation needs it now (0…1).
    let needNow: (LearnerState) -> Double
    /// PULL — goals this concept serves.
    let goals: Set<MoneyGoal>
    let lenses: [ConceptLens]

    func lens(for s: LearnerState) -> ConceptLens { lenses.first { $0.applies(s) } ?? lenses[lenses.count - 1] }
}

// MARK: - The engine (SELECT + UPDATE)

enum FinanceEngine {

    /// Tunable, versioned weights. Hand-set at launch, A/B-able later.
    struct Weights { var need = 0.55; var pull = 0.35; var fresh = 0.12 }
    static let weights = Weights()

    /// SELECT — the moat. Pure, deterministic. Returns the single next beat.
    static func next(_ state: LearnerState, catalog: [ConceptDef] = Catalog.all) -> EngineBeat {
        // Eligible = prereqs met (seen or grasped) AND not in the recency cooldown.
        let cooldown = Set(state.recent.suffix(2))
        let eligible = catalog.filter { c in
            let prereqsMet = c.prereqs.allSatisfy { state.cell($0).seen > 0 }
            return prereqsMet && !cooldown.contains(c.id)
        }
        let pool = eligible.isEmpty ? catalog.filter { !cooldown.contains($0.id) } : eligible
        let candidates = pool.isEmpty ? catalog : pool

        let best = candidates.max { score($0, state) < score($1, state) } ?? catalog[0]
        return best.lens(for: state).make(state)
    }

    /// The score. PUSH (need) + PULL (goal) + a small freshness nudge.
    static func score(_ c: ConceptDef, _ s: LearnerState) -> Double {
        let need = c.needNow(s)
        let pull = c.goals.contains(s.goal ?? .understand) ? 1.0 : 0.0
        let fresh = s.cell(c.id).seen == 0 ? 1.0 : 0.0
        return weights.need * need + weights.pull * pull + weights.fresh * fresh
    }

    /// UPDATE — fold the outcome back in so step 5 changes step 1.
    static func record(_ beat: EngineBeat, correct: Bool, into state: inout LearnerState) {
        var cell = state.cell(beat.concept)
        cell.seen += 1
        cell.grasp = min(1, cell.grasp + (correct ? 0.5 : 0.25))
        cell.lastSeenDay = state.today
        state.concepts[beat.concept] = cell
        state.recent.append(beat.concept)
        if state.recent.count > 6 { state.recent.removeFirst(state.recent.count - 6) }
    }

    /// A readable explanation of WHY this beat was chosen (the in-app "why this?").
    static func reason(_ c: FinanceConceptID, _ s: LearnerState) -> String {
        switch c {
        case .debtPayoff:      return "You said you want to pay something off — so we start where it hurts."
        case .emergencyFund:   return s.feeling == .stressed ? "Money stresses you out — a cushion fixes most of that." : "A safety net comes before everything else."
        case .compoundInterest: return "The one idea that makes every other money move worth more."
        case .firstInvestment: return "You want to invest — here's the first real move."
        case .budgetRule:      return "Knowing where your money goes is step one."
        case .needsVsWants:    return "Every money decision starts here."
        }
    }
}

// MARK: - Small format helper

enum EngineFmt {
    static func dollars(_ v: Double) -> String { "$" + Int(v.rounded()).formatted() }
}
