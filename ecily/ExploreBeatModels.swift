//
//  ExploreBeatModels.swift
//  ecily
//
//  Configuration for the explore beat — the manipulable diagram with a goal —
//  and the drag-to-guess predict. One canonical challenge per visual type so
//  every lesson can host a hands-on beat without per-lesson authoring.
//

import SwiftUI

// MARK: - Explore Challenge

/// One manipulable canvas with a goal. The learner drags until the success
/// condition holds; Continue stays locked until then. The canvas archetype
/// is derived from the visual type, the numbers below parameterize it.
struct ExploreChallenge {
    let visual: LessonVisualType
    /// Allcaps eyebrow above the canvas, e.g. "FIND IT"
    let eyebrow: String
    /// The goal, phrased as an instruction: "Drag until your money doubles."
    let goal: String
    /// Shown once the goal lands — the payoff line that names the insight.
    let insight: String

    /// Curve canvases: scrub domain (years) and the target the learner hunts.
    var curve: CurveSpec? = nil
    /// Allocation canvases: segments and their target percentages.
    var allocation: AllocationSpec? = nil
    /// Dial canvases: input range and the zone that satisfies the goal.
    var dial: DialSpec? = nil
    /// Bucket sort: items to classify into two buckets.
    var buckets: BucketSpec? = nil

    struct CurveSpec {
        let years: ClosedRange<Double>
        let value: (Double) -> Double      // x → dollars (or % for erosion)
        let startLabel: String             // e.g. "$1,000 today"
        let targetValue: Double            // goal threshold the scrub must reach
        let targetLabel: String            // e.g. "DOUBLED"
        let rising: Bool                   // false → erosion/debt curves count down
        let format: (Double) -> String
        /// x-axis unit label; the savings curve scrubs months, the rest years.
        var axisUnit: String = "yrs"
    }

    struct AllocationSpec {
        let segments: [(name: String, icon: String, target: Double)]
        let tolerance: Double              // ± percentage points per segment
        let total: String                  // e.g. "$500 paycheck"
    }

    struct DialSpec {
        let inputLabel: String             // e.g. "CARD BALANCE"
        let inputRange: ClosedRange<Double>
        let inputFormat: (Double) -> String
        let output: (Double) -> Double     // input → score
        let outputRange: ClosedRange<Double>
        let goalZone: ClosedRange<Double>  // output zone that completes the goal
        let zoneLabel: String              // e.g. "GOOD CREDIT"
    }

    struct BucketSpec {
        let leftLabel: String
        let rightLabel: String
        let items: [(name: String, icon: String, isLeft: Bool)]
    }
}

// MARK: - Guess Config

/// Drag-to-guess: commit a numeric estimate before the lesson explains
/// anything; the reveal then draws reality against the learner's marker.
struct GuessConfig {
    let prompt: String
    let range: ClosedRange<Double>
    let answer: Double
    let format: (Double) -> String
    /// Reveal copy after committing — lands harder when the guess was far off.
    let reveal: String
}

// MARK: - Library

enum ExploreLibrary {

    nonisolated private static func dollars(_ v: Double) -> String {
        v >= 100 ? "$\(Int(v.rounded()))" : String(format: "$%.2f", v)
    }

    /// The canonical hands-on challenge for a visual type. Worlds reuse the
    /// archetypes; the numbers stay finance-true (7% market, FICA 7.65%).
    static func challenge(for visual: LessonVisualType) -> ExploreChallenge {
        switch visual {

        case .compoundGrowth:
            return ExploreChallenge(
                visual: visual, eyebrow: "FIND IT",
                goal: "Drag through time until $1,000 doubles on its own.",
                insight: "About 10 years at 7% — the Rule of 72. You didn't add a cent; time did all of it.",
                curve: .init(
                    years: 0...40,
                    value: { 1000 * pow(1.07, $0) },
                    startLabel: "$1,000 today",
                    targetValue: 2000, targetLabel: "DOUBLED",
                    rising: true, format: dollars
                )
            )

        case .interestRate:
            return ExploreChallenge(
                visual: visual, eyebrow: "FIND IT",
                goal: "Drag through time until the 4% account earns $500 more than 0.01% ever will.",
                insight: "Same money, same effort — the rate is the whole difference. Banks count on you never moving it.",
                curve: .init(
                    years: 0...10,
                    value: { 10_000 * pow(1.04, $0) - 10_000 * pow(1.0001, $0) },
                    startLabel: "$10,000 in each account",
                    targetValue: 500, targetLabel: "+$500 GAP",
                    rising: true, format: dollars
                )
            )

        case .inflationErosion:
            return ExploreChallenge(
                visual: visual, eyebrow: "WATCH IT",
                goal: "Drag through time and find when cash under the mattress loses a quarter of its power.",
                insight: "About 10 years at 3% inflation. Cash that just sits doesn't stay safe — it quietly shrinks.",
                curve: .init(
                    years: 0...30,
                    value: { 1000 * pow(0.97, $0) },
                    startLabel: "$1,000 of buying power",
                    targetValue: 750, targetLabel: "−25% POWER",
                    rising: false, format: dollars
                )
            )

        case .savingsGoal:
            return ExploreChallenge(
                visual: visual, eyebrow: "FIND IT",
                goal: "Drag through the months until $25 a week becomes a $1,000 emergency fund.",
                insight: "About 9 months. A safety net isn't a windfall — it's a small habit with a finish line.",
                curve: .init(
                    years: 0...12,                       // months on this one
                    value: { $0 * 108.33 },              // $25/wk ≈ $108.33/mo
                    startLabel: "$25 every week",
                    targetValue: 1000, targetLabel: "FUNDED",
                    rising: true, format: dollars,
                    axisUnit: "mo"
                )
            )

        case .debtTrap:
            return ExploreChallenge(
                visual: visual, eyebrow: "WATCH IT",
                goal: "Drag through time and watch what a $1,000 balance at 24% APR really costs when you pay only minimums.",
                insight: "Minimum payments mostly feed interest. By the payoff you've handed over nearly double the $1,000 — that's the trap working as designed.",
                curve: .init(
                    years: 0...8,
                    value: { 1000 * pow(1.10, $0) },     // ≈ total cost (principal + accrued interest) on minimums
                    startLabel: "$1,000 borrowed",
                    targetValue: 1800, targetLabel: "NEARLY 2X PAID",
                    rising: true, format: dollars
                )
            )

        case .stockMarketLine:
            return ExploreChallenge(
                visual: visual, eyebrow: "ZOOM OUT",
                goal: "Drag from one scary year out to twenty — and watch the dips flatten into a climb.",
                insight: "Every 20-year window of the S&P 500 in history has been positive. Panic is a zoom level.",
                curve: .init(
                    years: 1...20,
                    value: { 1000 * pow(1.10, $0) },
                    startLabel: "$1,000 invested",
                    targetValue: 1000 * pow(1.10, 18), targetLabel: "THE LONG VIEW",
                    rising: true, format: dollars
                )
            )

        case .budgetPie503020:
            return ExploreChallenge(
                visual: visual, eyebrow: "BALANCE IT",
                goal: "Drag the three slices of a $500 paycheck into the 50/30/20 shape.",
                insight: "Half to needs, 30% to wants, a fifth to savings. The shape matters more than the dollar amounts.",
                allocation: .init(
                    segments: [
                        ("Needs", "house.fill", 50),
                        ("Wants", "gamecontroller.fill", 30),
                        ("Savings", "banknote.fill", 20)
                    ],
                    tolerance: 4, total: "$500 paycheck"
                )
            )

        case .paycheckBreakdown:
            return ExploreChallenge(
                visual: visual, eyebrow: "GUESS THE CUT",
                goal: "Slide the deductions until a $600 gross check matches what really lands in your account.",
                insight: "FICA takes 7.65% before you ever see it. Gross pay is the offer; net pay is the truth.",
                allocation: .init(
                    segments: [
                        ("Take-home", "checkmark.seal.fill", 85),
                        ("FICA", "building.columns.fill", 8),
                        ("Withholding", "doc.text.fill", 7)
                    ],
                    tolerance: 4, total: "$600 gross pay"
                )
            )

        case .taxBreakdown:
            return ExploreChallenge(
                visual: visual, eyebrow: "BALANCE IT",
                goal: "Split a $1,000 paycheck the way taxes actually do.",
                insight: "Most teens owe zero income tax thanks to the standard deduction — but FICA takes its cut from dollar one.",
                allocation: .init(
                    segments: [
                        ("Yours", "person.fill", 85),
                        ("FICA", "building.columns.fill", 8),
                        ("Income tax", "doc.text.fill", 7)
                    ],
                    tolerance: 4, total: "$1,000 paycheck"
                )
            )

        case .creditScoreArc:
            return ExploreChallenge(
                visual: visual, eyebrow: "PUSH IT",
                goal: "Drag your card balance up and find where the score starts to crack.",
                insight: "Past 30% of your limit, the score slides fast. Utilization is a dial you control every month.",
                dial: .init(
                    inputLabel: "CARD BALANCE",
                    inputRange: 0...1000,
                    inputFormat: dollars,
                    output: { balance in
                        let utilization = balance / 1000.0
                        if utilization <= 0.30 { return 780 - utilization * 100 }
                        return max(560, 750 - (utilization - 0.30) * 271)
                    },
                    outputRange: 300...850,
                    goalZone: 300...660,
                    zoneLabel: "SCORE DAMAGE"
                )
            )

        case .needsVsWants:
            return ExploreChallenge(
                visual: visual, eyebrow: "SORT IT",
                goal: "Sort the five purchases — survival on the left, everything else on the right.",
                insight: "A want can feel urgent. The test is simple: what happens if you skip it for a month?",
                buckets: .init(
                    leftLabel: "NEED", rightLabel: "WANT",
                    items: [
                        ("Groceries", "cart.fill", true),
                        ("Concert tickets", "music.note", false),
                        ("Bus pass", "bus.fill", true),
                        ("New skin", "paintbrush.fill", false),
                        ("Phone bill", "phone.fill", true)
                    ]
                )
            )
        }
    }

    /// Drag-to-guess beat for visual types with one canonical "most people
    /// get this wrong" number. nil → the lesson keeps its text predict only.
    static func guess(for visual: LessonVisualType) -> GuessConfig? {
        switch visual {
        case .compoundGrowth:
            return GuessConfig(
                prompt: "You invest $1,000 at 16 and never touch it. What's it worth at 66?",
                range: 1000...40_000, answer: 29_457,
                format: { "$\(Int($0.rounded()).formatted())" },
                reveal: "About $29,000 — at 7%, fifty years multiplies money 29x. Most people guess a third of that."
            )
        case .inflationErosion:
            return GuessConfig(
                prompt: "A $10 burrito today — what does it cost in 20 years at normal inflation?",
                range: 10...40, answer: 18,
                format: { String(format: "$%.0f", $0) },
                reveal: "About $18. Inflation compounds too — against you. That's why parked cash loses."
            )
        case .interestRate:
            return GuessConfig(
                prompt: "$10,000 sits in a big-bank savings account at 0.01% for a year. How much interest?",
                range: 0...500, answer: 1,
                format: { String(format: "$%.0f", $0) },
                reveal: "One dollar. The same money in a 4% HYSA earns about $400. Same effort, 400x the result."
            )
        case .creditScoreArc:
            return GuessConfig(
                prompt: "One missed payment hits a 750 score. How far does it fall?",
                range: 0...200, answer: 100,
                format: { "−\(Int($0.rounded())) pts" },
                reveal: "Around 100 points — overnight. It takes months of on-time payments to climb back."
            )
        case .paycheckBreakdown:
            return GuessConfig(
                prompt: "Your first job pays $600 for the pay period. What actually hits your account?",
                range: 400...600, answer: 510,
                format: { "$\(Int($0.rounded()))" },
                reveal: "Around $510. FICA and withholding come out before you ever see it — gross pay is a story, net pay is the truth."
            )
        case .debtTrap:
            return GuessConfig(
                prompt: "You pay only minimums on a $1,000 card at 24% APR. How long to pay it off?",
                range: 1...15, answer: 7,
                format: { "\(Int($0.rounded())) yrs" },
                reveal: "About 7 years — and roughly another $1,000 in interest on top of what you borrowed. Minimums are the trap."
            )
        default:
            return nil
        }
    }

    /// World-default visual: keeps the explore beat thematically true for
    /// lessons with no per-lesson mapping, so no lesson ships hands-free.
    static func defaultVisual(forWorldID id: String) -> LessonVisualType {
        switch id {
        case "budget_city":     return .budgetPie503020
        case "wall_street":     return .compoundGrowth
        case "tax_town":        return .taxBreakdown
        case "credit_city":     return .creditScoreArc
        case "first_job":       return .paycheckBreakdown
        case "crypto_zone":     return .stockMarketLine
        case "real_estate":     return .interestRate
        case "money_mindset":   return .inflationErosion
        case "insurance_risk":  return .savingsGoal
        case "adulting_basics": return .budgetPie503020
        default:                return .compoundGrowth
        }
    }
}
