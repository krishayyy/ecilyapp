//
//  StakesModels.swift
//  ecily
//
//  The "Stakes" primitive: the data model behind the one graded, LOSABLE beat
//  every lesson plugs into. Unlike explore/guess/bespoke engagement gates, a
//  `.decide` beat can be done WRONG, run through real math, and cost the
//  learner something they feel, the only mechanism in the lesson layer where a
//  poor choice has a felt consequence (today only .check/.predict are graded,
//  and those are lookup-table multiple choice).
//
//  Authored as DATA, numbers + real-math closures, never new engineer-written
//  canvases. A new lesson earns true manipulation by writing a `DecisionConfig`
//  entry in a per-world `DecisionLibrary` partial, not a SwiftUI view. That is
//  how this scales to 80+ lessons.
//
//  Contract (see stakes_spec §1.3/§1.4 and §6):
//    • The gate opens on RESOLVE, not on correctness. A wrong-but-resolved
//      choice still passes, the learner must be allowed to fail and feel it.
//    • `simulate` runs REAL math (a genuine compounding/inflation/tax loop),
//      never a hardcoded answer constant.
//    • A miss is a recap entry + an honest amber verdict, never a green flash,
//      and never a hard completion block.
//

import SwiftUI

// MARK: - Archetype

/// Selects the engine view that renders a decision. Six reusable engines cover
/// the full curriculum; `custom` is the escape hatch for the two bespoke
/// dual-resource / Monte-Carlo lessons that land in a later wave.
enum StakesArchetype {
    case fork        // discrete pick, at least one option loses money/score
    case dial        // commit a number on a slider, off-optimum bleeds a meter
    case allocate    // split a fixed pot into buckets; bad split → shortfall
    case timeline    // commit a habit/timing, run forward, felt gap to a ghost
    case wager       // commit a bet/strategy, real scenario, bankroll/debt
    case sequence    // N committed taps, each can be wrong (inbox/calendar)
    case custom      // bespoke StakesCanvas conformer (escape hatch)
}

// MARK: - Value Format

/// How a committed number reads back to the learner. Used by DialEngine and
/// any readout that surfaces a raw `Double`.
enum ValueFormat {
    case dollars
    case percent          // value is already a percentage point, e.g. 30 → "30%"
    case percentFraction  // value is a fraction, e.g. 0.04 → "4%"
    case years
    case months
    case plain

    func string(_ value: Double) -> String {
        switch self {
        case .dollars:         return EcilyFormat.currency(value)
        case .percent:         return String(format: "%.0f%%", value)
        case .percentFraction: return EcilyFormat.percentage(value)
        case .years:           return String(format: "%.0f yr", value)
        case .months:          return String(format: "%.0f mo", value)
        case .plain:           return String(format: "%g", value)
        }
    }
}

// MARK: - Choice / Bucket / Round

/// One discrete option in a fork (or one vault target in an allocation). Some
/// choices LOSE, that is the point. `key` is a stable identifier the
/// `simulate` closure switches on; `subtitle` carries the honest fine print
/// (an APY, a fee, a catch) so the cost is attributable to the CHOICE.
struct Choice: Identifiable, Equatable {
    let id: String          // stable key, e.g. "drawer", "hysa", "token"
    let label: String       // "Cash drawer", "High-yield savings"
    let subtitle: String?   // "0% APY", "4% APY", "only works in-game"
    let icon: String?       // SF Symbol

    init(id: String, label: String, subtitle: String? = nil, icon: String? = nil) {
        self.id = id
        self.label = label
        self.subtitle = subtitle
        self.icon = icon
    }

    static func == (lhs: Choice, rhs: Choice) -> Bool { lhs.id == rhs.id }
}

/// One destination in an allocation: a vault the learner routes dollars into.
/// `rate` is its annual yield (a fraction, e.g. 0.04 for HYSA). The engine
/// renders a bar per bucket; the `simulate` closure reads the committed
/// dollars off each.
struct Bucket: Identifiable, Equatable {
    let id: String
    let label: String
    let subtitle: String?   // "4% APY", "0% APY, devalues in-game"
    let rate: Double        // annual yield as a fraction
    let icon: String?

    init(id: String, label: String, subtitle: String? = nil,
         rate: Double, icon: String? = nil) {
        self.id = id
        self.label = label
        self.subtitle = subtitle
        self.rate = rate
        self.icon = icon
    }

    static func == (lhs: Bucket, rhs: Bucket) -> Bool { lhs.id == rhs.id }
}

/// One committed verdict in a SequenceEngine run (an inbox item, a calendar
/// slot). Each round can be answered wrong; hidden flags drive the cost.
struct Round: Identifiable, Equatable {
    let id: String
    let prompt: String
    let options: [String]
    let bestIndex: Int      // the verdict that avoids the cost
    let costIfWrong: Double // dollars (or points) charged on a wrong tap

    static func == (lhs: Round, rhs: Round) -> Bool { lhs.id == rhs.id }
}

// MARK: - Choice Space

/// What the learner manipulates. The engine view is chosen by `archetype`, but
/// the shape of the committed input lives here.
enum ChoiceSpace {
    /// Discrete options, at least one of which loses.
    case fork([Choice])
    /// Commit a single number on a slider; off-optimum charges a meter.
    case dial(range: ClosedRange<Double>, step: Double,
              initial: Double, format: ValueFormat)
    /// Split a fixed pot across buckets; a bad split breaks the month.
    case allocate([Bucket], total: Double)
    /// N committed taps under hidden flags / a deadline.
    case sequence([Round])
}

// MARK: - The committed action

/// What the engine hands back to `simulate`: the learner's committed action,
/// in whatever shape the `ChoiceSpace` produced. `simulate` switches on the
/// case that matches the config's archetype.
enum DecisionAction: Equatable {
    case pick(Choice)                       // fork
    case value(Double)                      // dial
    case split([String: Double])            // allocate, bucket id → dollars
    case verdicts([Int])                    // sequence, one chosen index per round

    /// A short human label for the committed action, for the recap line.
    var shortLabel: String {
        switch self {
        case .pick(let c):      return c.label
        case .value(let v):     return String(format: "%g", v)
        case .split:            return "your split"
        case .verdicts:         return "your calls"
        }
    }
}

// MARK: - Outcome

/// The richer channel the standalone `.decide` beat carries, NOT a bare bool.
/// `met` decides the honest verdict color and whether the decision scores; the
/// frozen prediction vs the real `actual` is the teaching, and `feltCostString`
/// becomes the recap line on a miss.
struct DecisionOutcome {
    let met: Bool             // did the choice meet/beat the committed prediction?
    let predicted: Double     // what the learner committed to believing
    let actual: Double        // what the REAL math produced
    let feltCost: Double      // $ or % lost relative to the best available path
    let feltCostString: String// "You lost $62 of buying power"
    let choiceLabel: String   // what they picked
    let bestLabel: String     // what would have won
    let prompt: String        // the prediction prompt, for the recap
    /// How the headline `actual` number reads (dollars by default, so credit
    /// scores / percentages render right without per-call wiring).
    var actualString: String? = nil   // author override; else formatted by actualFormat
    var actualFormat: ValueFormat = .dollars

    /// Convenience for the player's `resolveDecision`, mirrors MissedCheckRecap.
    var recapAnswer: String { bestLabel }
    var recapExplanation: String { feltCostString }
}

// MARK: - DecisionConfig

/// The full authored spec for one lesson's decision. Everything an engine view
/// needs, plus the two closures that make failure real:
///   • `simulate` runs the genuine math on the committed action.
///   • `teach` turns the predicted-vs-actual gap into a one-line lesson.
struct DecisionConfig {
    let lessonID: String
    let archetype: StakesArchetype
    let eyebrow: String                 // "PARK THE YEAR", "READ THE FINE PRINT"

    /// The belief the learner commits BEFORE acting. The pinned marker the real
    /// result slides past, the gap is the teaching.
    let predictionPrompt: String
    let predictionOptions: [String]
    /// Index into `predictionOptions` that reality actually supports, drives
    /// whether the committed belief was right (a SECOND, softer signal beyond
    /// `outcome.met`). -1 if the prediction is purely subjective.
    let predictionAnswerIndex: Int

    /// What the learner manipulates (includes LOSABLE choices).
    let choiceSpace: ChoiceSpace

    /// The instruction shown over the action surface ("Allocate the year").
    let actionPrompt: String

    /// REAL math, never a lookup table. Receives the committed action, returns
    /// the felt outcome. Must run a genuine compounding / inflation / tax /
    /// amortization loop.
    let simulate: (DecisionAction) -> DecisionOutcome

    /// The predicted-vs-actual gap line, shown frozen next to reality.
    let teach: (DecisionOutcome) -> String

    /// Provenance / approximation tag, "MODELED", "3% inflation", "varies by
    /// state", so a fake-stakes number is never read as real-world precision.
    let honestyNote: String?
}

// MARK: - Stakes Context (the standalone primitive's richer contract)

/// What every archetype engine view receives. Distinct from
/// `BespokeCanvasContext`: this carries the richer `onResolve(DecisionOutcome)`
/// channel the standalone `.decide` beat needs (commit a prediction, run real
/// math, report the felt gap), so flagship canvases stay drop-in while the
/// stakes engines get the extra signal.
struct StakesContext {
    let accent: Color
    let fg: Color
    let isDark: Bool
    let reduceMotion: Bool
    /// Fires exactly once, the prediction is locked (idempotent upstream).
    let onCommit: () -> Void
    /// Fires exactly once after the real math runs, carries the felt outcome.
    let onResolve: (DecisionOutcome) -> Void
}

// MARK: - Stakes Canvas protocol

/// Every archetype engine conforms, so `DecideBeat` can dispatch on archetype
/// and the escape-hatch customs slot in identically.
protocol StakesCanvas: View {
    init(config: DecisionConfig, ctx: StakesContext)
}
