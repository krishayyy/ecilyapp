//
//  MoneyLifeModels.swift
//  ecily
//
//  "Your Money Life" — the endless mode. Where the lessons taught a skill, this
//  is where you LIVE it: a teen money life that runs day by day, BitLife-style.
//  Every day an absurd-but-real money trap drops, you commit, and the number
//  moves. Some choices pay off — or blow up — DAYS later, which is the whole
//  reason to come back tomorrow (and the whole point of compounding).
//
//  Authored as DATA (events + numbers), never engineer-written per-event views,
//  so the content fleet writes `LifeEvent`s in MoneyLifeContent, never new UI.
//  Same discipline as the `.decide` DecisionLibrary primitive this rhymes with.
//
//  Tone law lives in the content, not here: group-chat dry, never a lecture,
//  the money lesson is ONE line under the joke.
//

import SwiftUI

// MARK: - Verdict

/// How a committed choice (or a delayed payoff) landed. Drives the verdict
/// band color and the honest status read — never a green flash on a real loss.
enum LifeVerdict: Equatable {
    case win        // it worked, you came out ahead
    case mid        // a wash / it was fine / mildly dumb
    case loss       // it cost you, and you feel it

    var tag: String {
        switch self {
        case .win:  return "W"
        case .mid:  return "MID"
        case .loss: return "L"
        }
    }

    func color() -> Color {
        switch self {
        case .win:  return EcilyDesign.Colors.success
        case .mid:  return EcilyDesign.Colors.warning
        case .loss: return EcilyDesign.Colors.error
        }
    }
}

// MARK: - Delayed payoff

/// The magic: a choice can plant a consequence that resolves N days later.
/// "That coin Jaylen swore by" rugs on day +2. This is what makes the sim run
/// in real time and what pulls the player back — something is always cooking.
struct LifePayoff: Equatable {
    let afterDays: Int      // resolves this many days after the choice
    let eyebrow: String     // "PLOT TWIST", "THE RECKONING"
    let title: String       // the callback headline
    let result: String      // the narrated outcome (the punchline)
    let lesson: String       // one dry money truth
    let cashDelta: Double
    let netDelta: Double     // may differ from cash (an asset matured/tanked)
    let vibeDelta: Int
    let verdict: LifeVerdict
}

// MARK: - Choice

/// One option on an event. At least one choice on every event should be able to
/// lose — fake stakes, real lesson. `fine` is the honest catch (the APR, the
/// fee, the "only works in-game"). The deltas + payoff are the consequence.
struct LifeChoice: Identifiable, Equatable {
    let id: String
    let label: String
    let fine: String?       // small print under the label
    let icon: String?       // SF Symbol

    let result: String      // narrated immediate outcome (the punchline)
    let lesson: String       // ONE dry line of real money truth
    let verdict: LifeVerdict
    let cashDelta: Double    // immediate cash change
    let netDelta: Double     // immediate net-worth change
    let vibeDelta: Int       // -3...+3 feeling shift
    let payoff: LifePayoff?  // optional consequence that lands days later

    init(id: String, label: String, fine: String? = nil, icon: String? = nil,
         result: String, lesson: String, verdict: LifeVerdict,
         cashDelta: Double = 0, netDelta: Double? = nil, vibeDelta: Int = 0,
         payoff: LifePayoff? = nil) {
        self.id = id
        self.label = label
        self.fine = fine
        self.icon = icon
        self.result = result
        self.lesson = lesson
        self.verdict = verdict
        self.cashDelta = cashDelta
        self.netDelta = netDelta ?? cashDelta
        self.vibeDelta = vibeDelta
        self.payoff = payoff
    }

    static func == (lhs: LifeChoice, rhs: LifeChoice) -> Bool { lhs.id == rhs.id }
}

// MARK: - Event

/// One day's situation. `weight` biases the random draw; `minDay` keeps the
/// spicier / higher-stakes events out of day 1.
struct LifeEvent: Identifiable, Equatable {
    let id: String
    let eyebrow: String     // "GROUP CHAT", "THE MALL", "DOORDASH"
    let icon: String        // SF Symbol for the situation
    let title: String       // the setup (the joke)
    let body: String        // 1–2 lines of flavor
    let choices: [LifeChoice]
    let minDay: Int

    init(id: String, eyebrow: String, icon: String, title: String, body: String,
         minDay: Int = 1, choices: [LifeChoice]) {
        self.id = id
        self.eyebrow = eyebrow
        self.icon = icon
        self.title = title
        self.body = body
        self.minDay = minDay
        self.choices = choices
    }

    static func == (lhs: LifeEvent, rhs: LifeEvent) -> Bool { lhs.id == rhs.id }
}

// MARK: - Run state

/// The live money life. `vibe` (0–10) is the felt meter — hit 0 and you're
/// cooked. `history` feeds the net-worth line. `pending` holds payoffs keyed by
/// the day they fire.
struct LifeState {
    var day: Int = 1
    var age: Int = 16
    var cash: Double = 200
    var netWorth: Double = 200
    var vibe: Int = 6
    var history: [Double] = [200]
    var pending: [Int: [LifePayoff]] = [:]
    var seenEventIDs: Set<String> = []
    var streak: Int = 0          // days survived in a row

    static let vibeMax = 10
    static let finalDay = 7      // a "week" run; loops into the next week after

    var isCooked: Bool { vibe <= 0 }
}

/// What the player is looking at right now.
enum LifePhase: Equatable {
    case deciding(LifeEvent)
    case revealing(LifeReveal)
    case cooked            // vibe bottomed out — run over
    case weekComplete      // survived to finalDay — summary
}

/// A resolved beat being shown (either an immediate choice outcome or a payoff
/// callback). Unifies both so the reveal UI is one surface.
struct LifeReveal: Equatable {
    let eyebrow: String
    let title: String
    let result: String
    let lesson: String
    let verdict: LifeVerdict
    let cashDelta: Double
    let netDelta: Double
    let vibeDelta: Int
    let isPayoff: Bool     // true = a delayed callback landed
}
