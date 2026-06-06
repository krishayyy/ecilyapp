// BudgetStory.swift
// ecily — The continuous story thread running through Budget City.
// One balance. One protagonist. Seven episodes. Choices compound.

import SwiftUI
import Combine

// MARK: - Financial Identity

enum FinancialIdentity: String, Codable, Equatable {
    case fresh, survivor, saver, spender, strategist, prepared

    var title: String {
        switch self {
        case .fresh:      return "New in Town"
        case .survivor:   return "Survivor"
        case .saver:      return "Money Saver"
        case .spender:    return "Big Spender"
        case .strategist: return "Strategist"
        case .prepared:   return "Prepared"
        }
    }

    var blurb: String {
        switch self {
        case .fresh:      return "Your story is just starting."
        case .survivor:   return "You paid the bills. Most of them."
        case .saver:      return "You're building something."
        case .spender:    return "Money in, money out."
        case .strategist: return "You think before you spend."
        case .prepared:   return "When life hits, you're ready."
        }
    }

    var icon: String {
        switch self {
        case .fresh:      return "person.circle"
        case .survivor:   return "flame.fill"
        case .saver:      return "banknote.fill"
        case .spender:    return "cart.fill"
        case .strategist: return "chart.bar.fill"
        case .prepared:   return "shield.fill"
        }
    }

    var color: Color {
        switch self {
        case .fresh:      return EcilyDesign.Colors.xpBlue
        case .survivor:   return EcilyDesign.Colors.warning
        case .saver:      return EcilyDesign.Colors.wallStreetGreen
        case .spender:    return EcilyDesign.Colors.error
        case .strategist: return EcilyDesign.Colors.gold
        case .prepared:   return EcilyDesign.Colors.wallStreetGreen
        }
    }
}

// MARK: - Episode State

enum EpisodeState {
    case locked, current, completed
}

// MARK: - Budget Episode

struct BudgetEpisode: Identifiable {
    let id: String           // matches CityBuilding.id / ScenarioLibrary key
    let chapter: Int
    let title: String        // e.g. "The Apartment"
    let lessonName: String   // the one true financial truth
    // One sentence shown after a correct outcome — reinforces the principle.
    let lessonCorrect: String
    // One sentence shown after an incorrect outcome — explains the concept without lecturing.
    let lessonIncorrect: String
    let icon: String
    let accentColor: Color
    let cliffhanger: String  // shown on completion to tease next
    let isFinale: Bool

    // Some moments can't be re-rolled. An emergency you weren't ready for
    // is a lesson, not a retry — you live with it and move on.
    var allowsRetry: Bool = true

    // Rewards — scale with chapter so later episodes feel bigger
    let xpReward: Int
    let coinReward: Int

    // Economics applied to running state on decision
    let cashCorrect: Double
    let cashWrong: Double
    let savingsCorrect: Double
    let savingsWrong: Double
}

// MARK: - Budget Story (episode library)

enum BudgetStory {

    static let startingCash: Double = 800

    static let episodes: [BudgetEpisode] = [

        BudgetEpisode(
            id: "bc_apartment",
            chapter: 1,
            title: "The Apartment",
            lessonName: "Needs before wants",
            lessonCorrect: "Covering rent, utilities, and food before anything else is how you keep the lights on every single month.",
            lessonIncorrect: "Wants feel urgent but they're not. Rent is due whether you feel like paying it or not — needs always come first.",
            icon: "house.fill",
            accentColor: EcilyDesign.Colors.gold,
            cliffhanger: "You have $150 left. Rent's paid. But can you eat?",
            isFinale: false,
            xpReward: 60, coinReward: 12,
            cashCorrect: -650, cashWrong: -180,
            savingsCorrect: 0, savingsWrong: 0
        ),

        BudgetEpisode(
            id: "bc_bank",
            chapter: 2,
            title: "First Paycheck",
            lessonName: "Pay yourself first",
            lessonCorrect: "Moving money to savings before you spend it means you always make progress, no matter how little is left over.",
            lessonIncorrect: "Spending what's left after bills means savings never happen. Paying yourself first — even $10 — breaks the cycle.",
            icon: "building.columns.fill",
            accentColor: EcilyDesign.Colors.wallStreetGreen,
            cliffhanger: "Fridge stocked. $100 saved. A job offer just dropped.",
            isFinale: false,
            xpReward: 65, coinReward: 13,
            cashCorrect: -50, cashWrong: -50,
            savingsCorrect: 50, savingsWrong: 0
        ),

        BudgetEpisode(
            id: "bc_grocery",
            chapter: 3,
            title: "The Grocery Run",
            lessonName: "Make it last",
            lessonCorrect: "Buying only what you need and staying under budget means your money works the whole week, not just until Wednesday.",
            lessonIncorrect: "Going over budget on one run means something else doesn't get paid — the math is unforgiving.",
            icon: "cart.fill",
            accentColor: Color(hex: "#7BC47B"),
            cliffhanger: "$40 bought a full week. Friday paycheck hits soon — know what you actually keep.",
            isFinale: false,
            xpReward: 70, coinReward: 14,
            cashCorrect: -40, cashWrong: -120,
            savingsCorrect: 0, savingsWrong: 0
        ),

        BudgetEpisode(
            id: "bc_jobcenter",
            chapter: 4,
            title: "The Job Offer",
            lessonName: "Gross isn't what you get",
            lessonCorrect: "Federal taxes, FICA, and sometimes state taxes are taken before you ever see the money — knowing this prevents a nasty surprise.",
            lessonIncorrect: "The number on the job offer is not what hits your account. Taxes are deducted automatically whether you plan for them or not.",
            icon: "briefcase.fill",
            accentColor: EcilyDesign.Colors.xpBlue,
            cliffhanger: "$490 in your account. A daily habit is costing you more than you think.",
            isFinale: false,
            xpReward: 75, coinReward: 15,
            cashCorrect: 490, cashWrong: 390,
            savingsCorrect: 0, savingsWrong: 0
        ),

        BudgetEpisode(
            id: "bc_coffeeshop",
            chapter: 5,
            title: "The Subscription Drain",
            lessonName: "Subscriptions stack silently",
            lessonCorrect: "Cutting recurring charges is the fastest way to free up cash — most people have no idea how much they're paying monthly.",
            lessonIncorrect: "Subscriptions charge you whether you use them or not. They're designed to be forgotten — audit them regularly.",
            icon: "app.badge.fill",
            accentColor: Color(hex: "#C49A6E"),
            cliffhanger: "You cut $140/month. That's $1,680/year. The mall is still calling.",
            isFinale: false,
            xpReward: 80, coinReward: 16,
            cashCorrect: -10, cashWrong: -150,
            savingsCorrect: 50, savingsWrong: 0
        ),

        BudgetEpisode(
            id: "bc_mall",
            chapter: 6,
            title: "The Mall",
            lessonName: "Every dollar has a cost",
            lessonCorrect: "Walking away is the hardest financial skill to learn. Every dollar you don't spend today is worth more than two you earn tomorrow.",
            lessonIncorrect: "Opportunity cost is real: that $200 isn't just gone — it's also the $394 it would've been in 10 years if you'd invested it instead.",
            icon: "bag.fill",
            accentColor: Color(hex: "#C47BC4"),
            cliffhanger: "That $200 is now $100 in savings. Something's about to go wrong.",
            isFinale: false,
            xpReward: 85, coinReward: 17,
            cashCorrect: -100, cashWrong: -200,
            savingsCorrect: 100, savingsWrong: 0
        ),

        BudgetEpisode(
            id: "bc_hospital",
            chapter: 7,
            title: "The ER",
            lessonName: "Emergency fund saves everything",
            lessonCorrect: "An emergency fund isn't just savings — it's a firewall between a bad day and a financial crisis. You built one. It worked.",
            lessonIncorrect: "Without a buffer, any unexpected bill goes directly onto a credit card at 20–30% interest. The emergency costs twice what it should.",
            icon: "cross.fill",
            accentColor: EcilyDesign.Colors.error,
            cliffhanger: "Season 1 complete. Wall Street is next.",
            isFinale: true,
            allowsRetry: false,
            xpReward: 100, coinReward: 20,
            cashCorrect: -300, cashWrong: -500,
            savingsCorrect: -200, savingsWrong: 0
        ),
    ]

    static func episode(id: String) -> BudgetEpisode? {
        episodes.first { $0.id == id }
    }
}

// MARK: - Story Store

@MainActor
final class BudgetStoryStore: ObservableObject {

    @Published var cash: Double = BudgetStory.startingCash
    @Published var savings: Double = 0
    @Published var completedEpisodes: [String] = []
    @Published var choiceLog: [String: Bool] = [:]    // episodeID → wasCorrect
    @Published var qualityLog: [String: Double] = [:]  // episodeID → quality (0.0–1.0)

    private let cashKey       = "ecily_bc_cash_v1"
    private let savingsKey    = "ecily_bc_savings_v1"
    private let completedKey  = "ecily_bc_completed_v1"
    private let choiceLogKey  = "ecily_bc_choices_v1"
    private let qualityLogKey = "ecily_bc_quality_v1"

    init() { load() }

    // MARK: - Derived State

    var netWorth: Double { cash + savings }

    var moneyIQ: Int {
        let correct = choiceLog.values.filter { $0 }.count
        let wrong   = choiceLog.values.filter { !$0 }.count
        let avgQuality: Double = qualityLog.isEmpty ? 0.5
            : qualityLog.values.reduce(0, +) / Double(qualityLog.count)
        let qualityBonus = Int((avgQuality - 0.5) * 60)
        return min(850, max(300, 500 + correct * 40 - wrong * 20 + qualityBonus))
    }

    var identity: FinancialIdentity {
        let correct = choiceLog.values.filter { $0 }.count
        let wrong   = choiceLog.values.filter { !$0 }.count
        guard !completedEpisodes.isEmpty else { return .fresh }
        if completedEpisodes.contains("bc_hospital") && (choiceLog["bc_hospital"] == true) {
            return .prepared
        }
        // Quality-weighted identity: a "strategist" must also play well, not just click correctly.
        let avgQuality: Double = qualityLog.isEmpty ? 0
            : qualityLog.values.reduce(0, +) / Double(qualityLog.count)
        if savings >= 150 && correct >= wrong && avgQuality >= 0.65 { return .strategist }
        if savings >= 50 && correct >= wrong { return .saver }
        if wrong > correct { return .spender }
        if savings > 0 { return .saver }
        return .survivor
    }

    var currentEpisodeID: String? {
        BudgetStory.episodes.first { !completedEpisodes.contains($0.id) }?.id
    }

    var currentChapter: Int {
        BudgetStory.episodes.first { !completedEpisodes.contains($0.id) }?.chapter ?? 8
    }

    func state(for episode: BudgetEpisode) -> EpisodeState {
        if completedEpisodes.contains(episode.id) { return .completed }
        if episode.id == currentEpisodeID           { return .current  }
        return .locked
    }

    // MARK: - Mutations

    // quality: 0.0–1.0 — how well the player performed.
    // 1.0 = perfect → full correct economics.
    // 0.75 = passing but sloppy → 75% of the way between wrong and correct.
    // This makes earlier choices compound meaningfully into later episodes.
    func applyOutcome(episodeID: String, correct: Bool, quality: Double = 1.0) {
        guard let ep = BudgetStory.episode(id: episodeID),
              !completedEpisodes.contains(episodeID) else { return }

        let q = max(0.0, min(1.0, quality))
        let cashDelta: Double
        let savingsDelta: Double
        if correct {
            cashDelta    = ep.cashWrong    + (ep.cashCorrect    - ep.cashWrong)    * q
            savingsDelta = ep.savingsWrong + (ep.savingsCorrect - ep.savingsWrong) * q
        } else {
            cashDelta    = ep.cashWrong
            savingsDelta = ep.savingsWrong
        }

        cash    = max(0, cash    + cashDelta)
        savings = max(0, savings + savingsDelta)

        choiceLog[episodeID] = correct
        qualityLog[episodeID] = correct ? q : 0.0
        completedEpisodes.append(episodeID)
        save()
    }

    func reset() {
        cash = BudgetStory.startingCash
        savings = 0
        completedEpisodes = []
        choiceLog = [:]
        qualityLog = [:]
        save()
    }

    /// Wipes both the story store AND the memory store in one call so they can never diverge.
    func resetAll(memory: BudgetCityMemory) {
        reset()
        memory.reset()
    }

    // MARK: - Persistence

    private func save() {
        UserDefaults.standard.set(cash,    forKey: cashKey)
        UserDefaults.standard.set(savings, forKey: savingsKey)
        if let c = try? JSONEncoder().encode(completedEpisodes) {
            UserDefaults.standard.set(c, forKey: completedKey)
        }
        if let l = try? JSONEncoder().encode(choiceLog) {
            UserDefaults.standard.set(l, forKey: choiceLogKey)
        }
        if let q = try? JSONEncoder().encode(qualityLog) {
            UserDefaults.standard.set(q, forKey: qualityLogKey)
        }
    }

    private func load() {
        // Use object(forKey:) to distinguish "never saved" from a legitimate $0 balance.
        // The old `savedCash > 0` guard silently reset broke players back to $800.
        if UserDefaults.standard.object(forKey: cashKey) != nil {
            cash = max(0, UserDefaults.standard.double(forKey: cashKey))
        }

        let savedSavings = UserDefaults.standard.double(forKey: savingsKey)
        savings = max(0, savedSavings)

        if let data = UserDefaults.standard.data(forKey: completedKey),
           let decoded = try? JSONDecoder().decode([String].self, from: data) {
            completedEpisodes = decoded
        }
        if let data = UserDefaults.standard.data(forKey: choiceLogKey),
           let decoded = try? JSONDecoder().decode([String: Bool].self, from: data) {
            choiceLog = decoded
        }
        if let data = UserDefaults.standard.data(forKey: qualityLogKey),
           let decoded = try? JSONDecoder().decode([String: Double].self, from: data) {
            qualityLog = decoded
        }
    }
}
