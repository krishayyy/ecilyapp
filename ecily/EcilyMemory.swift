// EcilyMemory.swift
// ecily — The SOUL layer. Cily remembers your real behavior across the WHOLE app.
//
// Budget City proved the idea: every choice leaves a mark, and later moments
// confront you with it, by name. This file generalizes that Echo/Moment pattern
// app-wide — across lessons, trading, the shop, streaks, and worlds — so Cily
// can react like a friend who's actually been paying attention.
//
// Shared types (EcilyMomentTag, EcilyMoment) live HERE. EcilyEcho.swift builds
// on top of this store. This file does NOT import or modify BudgetCityMemory.

import SwiftUI
import Combine

// MARK: - App-wide Moment Tag
// Covers behavior across every world / surface. Add cases here as new
// surfaces start recording — the Echo engine switches over these.

enum EcilyMomentTag: String, Codable, CaseIterable {
    // Lessons
    case lessonAced            // crushed a quiz / lesson
    case lessonStruggled       // bombed it / bailed early
    case worldCompleted        // finished every lesson in a world

    // Streaks & cadence
    case streakHit             // extended the streak
    case streakBroken          // lost the streak
    case returnedAfterGap      // came back after going quiet

    // Trading
    case tradeWin              // closed a position in the green
    case tradeLoss             // closed a position in the red

    // Shop / spending
    case splurgedInShop        // dropped coins on a want
    case savedInShop           // walked away / banked coins

    // Budgeting (app-wide, not Budget City internal)
    case budgetKept            // stayed under budget
    case budgetBlown           // went over

    // Milestones
    case firstTimeMilestone    // first lesson, first trade, level up, etc.

    /// Coarse emotional polarity — used by the Echo engine for tone fallbacks.
    var polarity: CilyEcho.Tone {
        switch self {
        case .lessonAced, .worldCompleted, .streakHit, .tradeWin,
             .savedInShop, .budgetKept, .firstTimeMilestone:
            return .good
        case .lessonStruggled, .streakBroken, .tradeLoss,
             .splurgedInShop, .budgetBlown:
            return .bad
        case .returnedAfterGap:
            return .neutral
        }
    }
}

// MARK: - Ecily Moment (persisted)
// Dates are passed IN by callers so pure logic stays deterministic and testable.
// The live store (EcilyMemory.record) stamps Date() for real events.

struct EcilyMoment: Codable, Identifiable {
    let id: String
    let tag: EcilyMomentTag
    let date: Date
    let headline: String          // short, human: "Aced Compound Interest"
    let detail: String            // context: "Money Mindset · 5/5 correct"
    let dollars: Double?          // optional $ amount tied to the moment
    let worldID: String?          // optional originating world

    init(
        id: String = UUID().uuidString,
        tag: EcilyMomentTag,
        date: Date,
        headline: String,
        detail: String = "",
        dollars: Double? = nil,
        worldID: String? = nil
    ) {
        self.id = id
        self.tag = tag
        self.date = date
        self.headline = headline
        self.detail = detail
        self.dollars = dollars
        self.worldID = worldID
    }
}

// MARK: - Memory Store
// @MainActor singleton. Mirrors BudgetCityMemory's UserDefaults/JSON persistence.

@MainActor
final class EcilyMemory: ObservableObject {

    static let shared = EcilyMemory()

    @Published private(set) var moments: [EcilyMoment] = []

    private let key = "ecily_global_moments_v1"
    private let maxMoments = 200   // keep the journal bounded

    init() { load() }

    // MARK: Recording

    /// Records a real event. Stamps Date() unless a date is supplied.
    func record(
        tag: EcilyMomentTag,
        headline: String,
        detail: String = "",
        dollars: Double? = nil,
        worldID: String? = nil,
        date: Date = Date()
    ) {
        let moment = EcilyMoment(
            tag: tag,
            date: date,
            headline: headline,
            detail: detail,
            dollars: dollars,
            worldID: worldID
        )
        record(moment)
    }

    /// Records a pre-built moment (deterministic callers can construct + pass in).
    func record(_ moment: EcilyMoment) {
        moments.append(moment)
        moments.sort { $0.date < $1.date }
        if moments.count > maxMoments {
            moments.removeFirst(moments.count - maxMoments)
        }
        save()
    }

    // MARK: Queries

    /// Most recent `n` moments, newest first.
    func recent(_ n: Int = 10) -> [EcilyMoment] {
        Array(moments.suffix(n).reversed())
    }

    /// Most recent moment for a tag, if any.
    func moment(tag: EcilyMomentTag) -> EcilyMoment? {
        moments.last { $0.tag == tag }
    }

    /// Most recent moment matching any of the tags, newest wins.
    func moment(anyOf tags: [EcilyMomentTag]) -> EcilyMoment? {
        moments.last { tags.contains($0.tag) }
    }

    func hasMoment(tag: EcilyMomentTag) -> Bool {
        moments.contains { $0.tag == tag }
    }

    /// The single newest moment overall.
    var lastMoment: EcilyMoment? { moments.last }

    /// Days since the most recent moment of any kind, relative to `now`.
    /// Returns nil if there are no moments yet.
    func daysSinceLastActivity(now: Date = Date()) -> Int? {
        guard let last = moments.last else { return nil }
        let secs = now.timeIntervalSince(last.date)
        return max(0, Int(secs / 86_400))
    }

    func count(tag: EcilyMomentTag) -> Int {
        moments.filter { $0.tag == tag }.count
    }

    func reset() {
        moments = []
        save()
    }

    // MARK: Coach Digest

    /// Distills the journal into a compact, token-efficient digest for Cily's
    /// system prompt — most recent + most significant moments, one human line
    /// each, newest first, capped at `maxChars` (~600 chars ≈ 150 tokens).
    /// Returns "" when nothing is recorded yet.
    ///
    /// Privacy: lines contain only in-app activity (lesson titles, world names,
    /// streaks, paper-trade tickers/amounts) — no PII beyond what the system
    /// prompt already carries (first name, state).
    func coachDigest(now: Date = Date(), maxChars: Int = 600) -> String {
        guard !moments.isEmpty else { return "" }

        // Pick per category so one noisy surface can't crowd out the rest.
        var picked: [EcilyMoment] = []
        func pick(_ tags: [EcilyMomentTag], limit: Int) {
            picked.append(contentsOf: moments.filter { tags.contains($0.tag) }.suffix(limit))
        }
        if let streak = moment(anyOf: [.streakHit, .streakBroken]) {
            picked.append(streak)              // current streak state, incl. recent breaks
        }
        pick([.lessonAced], limit: 2)
        pick([.lessonStruggled], limit: 2)
        pick([.tradeWin, .tradeLoss], limit: 2)
        pick([.worldCompleted], limit: 2)
        pick([.firstTimeMilestone], limit: 1)  // surfaces review/level milestones once recorded
        if let last = lastMoment, last.tag == .returnedAfterGap { picked.append(last) }

        var seen = Set<String>()
        let ordered = picked
            .sorted { $0.date > $1.date }
            .filter { seen.insert($0.id).inserted }

        var lines: [String] = []
        var total = 0
        for m in ordered {
            let line = digestLine(for: m, now: now)
            if total + line.count + 1 > maxChars { break }
            lines.append(line)
            total += line.count + 1
        }
        return lines.joined(separator: "\n")
    }

    /// One human-readable digest line for a moment.
    private func digestLine(for m: EcilyMoment, now: Date) -> String {
        let when = Self.relativeDays(from: m.date, to: now)
        switch m.tag {
        case .lessonAced, .lessonStruggled:
            // detail looks like "World Name · 4/5"
            let world = m.detail.components(separatedBy: " · ").first ?? ""
            return world.isEmpty ? "\(m.headline) \(when)." : "\(m.headline) (\(world)) \(when)."
        case .streakHit:
            // headline looks like "12-day streak"
            return "Current streak: \(m.headline), last hit \(when)."
        case .streakBroken:
            // detail looks like "Was at 12 days"
            let was = m.detail.isEmpty ? "" : " (\(m.detail.lowercased()))"
            return "Streak broken \(when)\(was)."
        case .tradeWin, .tradeLoss:
            // headline looks like "Green on AAPL"; dollars = abs P/L
            let verb = m.tag == .tradeWin ? "won" : "lost"
            let amount = m.dollars.map { " $\(Int($0.rounded()))" } ?? ""
            let symbol = m.headline.components(separatedBy: " on ").last ?? m.headline
            return "Paper trade: \(verb)\(amount) on \(symbol) \(when)."
        case .worldCompleted:
            return "\(m.headline) \(when)."     // "Finished Tax Town 3 days ago."
        case .returnedAfterGap:
            return "Returned after a quiet stretch \(when)."
        default:
            let tail = m.detail.isEmpty ? "" : " — \(m.detail.lowercased())"
            return "\(m.headline)\(tail), \(when)."
        }
    }

    /// "today" / "yesterday" / "3 days ago" / "last week" / "2 weeks ago".
    static func relativeDays(from date: Date, to now: Date = Date()) -> String {
        let days = max(0, Int(now.timeIntervalSince(date) / 86_400))
        switch days {
        case 0:        return "today"
        case 1:        return "yesterday"
        case 2...6:    return "\(days) days ago"
        case 7...13:   return "last week"
        case 14...55:  return "\(days / 7) weeks ago"
        default:       return "a while back"
        }
    }

    // MARK: Persistence (mirrors BudgetCityMemory)

    private func save() {
        if let data = try? JSONEncoder().encode(moments) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([EcilyMoment].self, from: data) else { return }
        moments = decoded
    }
}

// MARK: - CilyMemoryRecorder — one-liner facade for call sites
// Keeps recording call sites tiny and consistent across the app.
// All convenience funcs are @MainActor (the store is main-actor isolated).

@MainActor
enum CilyMemoryRecorder {

    private static var store: EcilyMemory { EcilyMemory.shared }

    // MARK: Lessons

    /// Records a completed lesson. `aced` true if the score cleared the bar.
    static func lessonCompleted(
        title: String,
        worldName: String,
        worldID: String? = nil,
        correct: Int,
        total: Int,
        aced: Bool
    ) {
        let tag: EcilyMomentTag = aced ? .lessonAced : .lessonStruggled
        let scoreLine = total > 0 ? "\(worldName) · \(correct)/\(total)" : worldName
        store.record(
            tag: tag,
            headline: aced ? "Aced \(title)" : "Wrestled with \(title)",
            detail: scoreLine,
            worldID: worldID
        )
    }

    static func worldCompleted(worldName: String, worldID: String? = nil) {
        store.record(
            tag: .worldCompleted,
            headline: "Finished \(worldName)",
            detail: "Every lesson, done",
            worldID: worldID
        )
    }

    // MARK: Streaks

    /// Records a streak change. Positive `current` that grew → hit; a drop to a
    /// lower value than `previous` → broken.
    static func streakChanged(current: Int, previous: Int) {
        if current > previous && current >= 2 {
            store.record(
                tag: .streakHit,
                headline: "\(current)-day streak",
                detail: "Showed up again"
            )
        } else if current < previous && previous >= 2 {
            store.record(
                tag: .streakBroken,
                headline: "Streak reset",
                detail: "Was at \(previous) days"
            )
        }
    }

    /// Records a return after a quiet stretch. Caller decides the gap is real.
    static func returnedAfterGap(days: Int) {
        store.record(
            tag: .returnedAfterGap,
            headline: "Back after \(days) day\(days == 1 ? "" : "s")",
            detail: "Picked it back up"
        )
    }

    // MARK: Trading

    /// Records a closed trade. `pnl` positive → win, negative → loss.
    static func tradeClosed(symbol: String, pnl: Double) {
        let win = pnl >= 0
        store.record(
            tag: win ? .tradeWin : .tradeLoss,
            headline: win ? "Green on \(symbol)" : "Red on \(symbol)",
            detail: win ? "Closed up" : "Closed down",
            dollars: abs(pnl),
            worldID: "wall_street"
        )
    }

    // MARK: Shop

    /// Records a shop decision. `bought` true → splurge, false → walked away.
    static func shopDecision(itemName: String, coins: Int, bought: Bool) {
        store.record(
            tag: bought ? .splurgedInShop : .savedInShop,
            headline: bought ? "Bought \(itemName)" : "Skipped \(itemName)",
            detail: bought ? "Spent \(coins) coins" : "Kept \(coins) coins",
            dollars: Double(coins)
        )
    }

    // MARK: Budget (app-wide)

    static func budgetResult(kept: Bool, overUnder: Double, label: String = "your budget") {
        store.record(
            tag: kept ? .budgetKept : .budgetBlown,
            headline: kept ? "Kept \(label)" : "Blew \(label)",
            detail: kept ? "Stayed under" : "Went over",
            dollars: abs(overUnder)
        )
    }

    // MARK: Milestones

    static func milestone(_ headline: String, detail: String = "", dollars: Double? = nil, worldID: String? = nil) {
        store.record(
            tag: .firstTimeMilestone,
            headline: headline,
            detail: detail,
            dollars: dollars,
            worldID: worldID
        )
    }
}

// MARK: - Coach Conversation Log
// Rolling summary of recent Cily chats — last 5 topics, one line each — so a
// returning user gets continuity ("last time we talked Roth IRAs"). Condensed
// locally, no extra API call. Same UserDefaults/JSON pattern as EcilyMemory.

struct CoachTopic: Codable {
    let question: String   // condensed user question
    let advice: String     // condensed first beat of Cily's reply
    let date: Date
}

@MainActor
final class CoachConversationLog: ObservableObject {

    static let shared = CoachConversationLog()

    @Published private(set) var topics: [CoachTopic] = []

    private let key = "ecily_coach_topics_v1"
    private let maxTopics = 5

    init() { load() }

    /// Records one user → Cily exchange. The raw exchange already went to the
    /// server inside chat history — this stores nothing new, just less of it.
    func recordExchange(question: String, reply: String, date: Date = Date()) {
        let q = Self.condense(question, max: 50)
        let a = Self.condense(reply, max: 70)
        guard !q.isEmpty else { return }
        topics.append(CoachTopic(question: q, advice: a, date: date))
        if topics.count > maxTopics {
            topics.removeFirst(topics.count - maxTopics)
        }
        save()
    }

    /// Most recent topic — used by the offline greeting template.
    var lastTopic: CoachTopic? { topics.last }

    /// Prompt-ready digest, newest first, one line per topic. "" if empty.
    func continuityDigest(now: Date = Date()) -> String {
        guard !topics.isEmpty else { return "" }
        return topics.reversed().map { t in
            "• \(EcilyMemory.relativeDays(from: t.date, to: now)): asked \"\(t.question)\" — you covered: \(t.advice)"
        }.joined(separator: "\n")
    }

    func reset() {
        topics = []
        save()
    }

    // MARK: Helpers

    /// Single line, collapsed whitespace, hard cap with ellipsis.
    private static func condense(_ text: String, max: Int) -> String {
        let oneLine = text
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        guard oneLine.count > max else { return oneLine }
        return String(oneLine.prefix(max)).trimmingCharacters(in: .whitespaces) + "…"
    }

    // MARK: Persistence (mirrors EcilyMemory)

    private func save() {
        if let data = try? JSONEncoder().encode(topics) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([CoachTopic].self, from: data) else { return }
        topics = decoded
    }
}
