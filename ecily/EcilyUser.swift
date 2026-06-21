//
//  EcilyUser.swift
//  ecily

import Foundation
import SwiftUI
import FirebaseFirestore

// MARK: - User Role

enum UserRole: String, Codable, CaseIterable {
    case independent = "independent"
    case student     = "student"      // in a teacher's class
    case teacher     = "teacher"

    var displayName: String {
        switch self {
        case .independent: return "Learning on my own"
        case .student:     return "I'm in a class"
        case .teacher:     return "I'm a teacher"
        }
    }

    var icon: String {
        switch self {
        case .independent: return "person.fill"
        case .student:     return "graduationcap.fill"
        case .teacher:     return "person.badge.key.fill"
        }
    }
}

// MARK: - Review Item State (Leitner spaced repetition)

/// Per-question spaced-review state, keyed by quiz-question ID in
/// `EcilyUser.reviewState`. Box 1-5 Leitner: correct → box+1 (max 5),
/// wrong → back to box 1. Intervals live in `UserViewModel.reviewIntervalDays`.
struct ReviewItemState: Codable {
    var box: Int          // 1-5
    var nextDue: Date
    var lastSeen: Date?
    var missCount: Int
}

struct EcilyUser: Codable, Identifiable {
    @DocumentID var id: String?
    var uid: String
    var name: String
    var email: String
    var age: Int
    var state: USState
    var moneySituation: MoneySituation
    var goals: [FinancialGoal]
    var explanationStyle: ExplanationStyle
    var colorScheme: AppColorScheme
    var accentTheme: AccentTheme

    // Birthday (optional, captured during onboarding for accurate age)
    var birthday: Date?

    // Progress
    var xp: Int
    var level: Int
    var streak: Int
    /// Highest streak ever reached, optional so pre-existing Firestore docs
    /// decode unchanged. Trophy shelf reads max(streak, bestStreak ?? 0).
    var bestStreak: Int?
    var lastActiveDate: Date?
    var completedLessons: [String]
    var worldProgress: [String: WorldProgress]

    // Portfolio
    var portfolio: Portfolio
    var sandbox: Portfolio

    // Coins & inventory
    var ecilyCoins: Int
    var unlockedCosmetics: [String]
    var equippedSkin: String
    var streakFreezeCount: Int
    var watchlist: [String]
    var ownedShopItemIDs: [String]
    var hasXPBoost: Bool

    // Social
    var username: String           // unique handle for friend search (lowercase)
    var friendIDs: [String]
    var pendingFriendRequests: [FriendRequest]   // requests received
    var isLeaderboardPublic: Bool
    var activeChallengeIDs: [String]             // for badge count
    var blockedUIDs: [String]                    // users hidden from leaderboard/friends

    // Role
    var role: UserRole
    var classroomCode: String?    // for students who joined a teacher's class
    var ownClassroomCode: String? // for teachers, their generated code

    // Onboarding
    var isOnboardingComplete: Bool
    var joinDate: Date

    // Saved Cily responses
    var savedCilyMessages: [SavedCilyMessage]

    // AI-generated personalized path (built right after onboarding)
    var recommendedWorldOrder: [String]
    var personalizedWelcomeMessage: String?

    // Personalization superagent memory
    var lessonSummaries: [String: String]   // lessonID → "2-bullet summary of key learnings"
    var learningArc: String?                // AI narrative updated after each lesson

    // Daily Review, Leitner spaced repetition, keyed by quiz-question ID.
    // Seeded lazily by ReviewView (completed-lesson questions without state
    // are treated as box 1, due now) and advanced via recordReview.
    var reviewState: [String: ReviewItemState] = [:]

    // Live status (for teacher dashboard)
    var currentLessonID: String?    // lesson the student is currently in (nil if idle)
    var currentWorldID: String?     // matching world ID

    var ageGroup: AgeGroup {
        switch age {
        case 13...14: return .youngTeen
        case 15...16: return .midTeen
        default:      return .olderTeen
        }
    }

    init(
        uid: String,
        name: String,
        email: String,
        age: Int,
        state: USState,
        moneySituation: MoneySituation,
        goals: [FinancialGoal],
        explanationStyle: ExplanationStyle,
        colorScheme: AppColorScheme,
        accentTheme: AccentTheme = .periwinkle,
        birthday: Date?,
        xp: Int,
        level: Int,
        streak: Int,
        bestStreak: Int? = nil,
        lastActiveDate: Date?,
        completedLessons: [String],
        worldProgress: [String: WorldProgress],
        portfolio: Portfolio,
        sandbox: Portfolio,
        ecilyCoins: Int,
        unlockedCosmetics: [String],
        equippedSkin: String,
        streakFreezeCount: Int,
        watchlist: [String],
        ownedShopItemIDs: [String] = [],
        hasXPBoost: Bool = false,
        username: String = "",
        friendIDs: [String] = [],
        pendingFriendRequests: [FriendRequest] = [],
        isLeaderboardPublic: Bool = false,
        activeChallengeIDs: [String] = [],
        blockedUIDs: [String] = [],
        role: UserRole,
        classroomCode: String?,
        ownClassroomCode: String?,
        isOnboardingComplete: Bool,
        joinDate: Date,
        savedCilyMessages: [SavedCilyMessage] = [],
        recommendedWorldOrder: [String],
        personalizedWelcomeMessage: String?,
        currentLessonID: String?,
        currentWorldID: String?,
        lessonSummaries: [String: String] = [:],
        learningArc: String? = nil,
        reviewState: [String: ReviewItemState] = [:]
    ) {
        self.uid = uid
        self.name = name
        self.email = email
        self.age = age
        self.state = state
        self.moneySituation = moneySituation
        self.goals = goals
        self.explanationStyle = explanationStyle
        self.colorScheme = colorScheme
        self.accentTheme = accentTheme
        self.birthday = birthday
        self.xp = xp
        self.level = level
        self.streak = streak
        self.bestStreak = bestStreak
        self.lastActiveDate = lastActiveDate
        self.completedLessons = completedLessons
        self.worldProgress = worldProgress
        self.portfolio = portfolio
        self.sandbox = sandbox
        self.ecilyCoins = ecilyCoins
        self.unlockedCosmetics = unlockedCosmetics
        self.equippedSkin = equippedSkin
        self.streakFreezeCount = streakFreezeCount
        self.watchlist = watchlist
        self.ownedShopItemIDs = ownedShopItemIDs
        self.hasXPBoost = hasXPBoost
        self.username = username
        self.friendIDs = friendIDs
        self.pendingFriendRequests = pendingFriendRequests
        self.isLeaderboardPublic = isLeaderboardPublic
        self.activeChallengeIDs = activeChallengeIDs
        self.blockedUIDs = blockedUIDs
        self.role = role
        self.classroomCode = classroomCode
        self.ownClassroomCode = ownClassroomCode
        self.isOnboardingComplete = isOnboardingComplete
        self.joinDate = joinDate
        self.savedCilyMessages = savedCilyMessages
        self.recommendedWorldOrder = recommendedWorldOrder
        self.personalizedWelcomeMessage = personalizedWelcomeMessage
        self.currentLessonID = currentLessonID
        self.currentWorldID = currentWorldID
        self.lessonSummaries = lessonSummaries
        self.learningArc = learningArc
        self.reviewState = reviewState
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self._id = try c.decodeIfPresent(DocumentID<String>.self, forKey: .id) ?? DocumentID<String>(wrappedValue: nil)
        self.uid = try c.decode(String.self, forKey: .uid)
        self.name = try c.decode(String.self, forKey: .name)
        self.email = try c.decode(String.self, forKey: .email)
        self.age = try c.decode(Int.self, forKey: .age)
        self.state = try c.decode(USState.self, forKey: .state)
        self.moneySituation = try c.decode(MoneySituation.self, forKey: .moneySituation)
        self.goals = try c.decode([FinancialGoal].self, forKey: .goals)
        self.explanationStyle = try c.decode(ExplanationStyle.self, forKey: .explanationStyle)
        self.colorScheme = try c.decode(AppColorScheme.self, forKey: .colorScheme)
        self.accentTheme = (try? c.decode(AccentTheme.self, forKey: .accentTheme)) ?? .periwinkle
        self.birthday = try c.decodeIfPresent(Date.self, forKey: .birthday)
        self.xp = try c.decode(Int.self, forKey: .xp)
        self.level = try c.decode(Int.self, forKey: .level)
        self.streak = try c.decode(Int.self, forKey: .streak)
        self.bestStreak = try? c.decodeIfPresent(Int.self, forKey: .bestStreak)
        self.lastActiveDate = try c.decodeIfPresent(Date.self, forKey: .lastActiveDate)
        self.completedLessons = try c.decode([String].self, forKey: .completedLessons)
        self.worldProgress = try c.decode([String: WorldProgress].self, forKey: .worldProgress)
        self.portfolio = try c.decode(Portfolio.self, forKey: .portfolio)
        self.sandbox = try c.decode(Portfolio.self, forKey: .sandbox)
        self.ecilyCoins = try c.decode(Int.self, forKey: .ecilyCoins)
        self.unlockedCosmetics = try c.decode([String].self, forKey: .unlockedCosmetics)
        self.equippedSkin = try c.decode(String.self, forKey: .equippedSkin)
        self.streakFreezeCount = try c.decode(Int.self, forKey: .streakFreezeCount)
        self.watchlist = try c.decode([String].self, forKey: .watchlist)
        self.ownedShopItemIDs = (try? c.decode([String].self, forKey: .ownedShopItemIDs)) ?? []
        self.hasXPBoost = (try? c.decode(Bool.self, forKey: .hasXPBoost)) ?? false
        self.username = (try? c.decode(String.self, forKey: .username)) ?? ""
        self.friendIDs = (try? c.decode([String].self, forKey: .friendIDs)) ?? []
        self.pendingFriendRequests = (try? c.decode([FriendRequest].self, forKey: .pendingFriendRequests)) ?? []
        self.isLeaderboardPublic = (try? c.decode(Bool.self, forKey: .isLeaderboardPublic)) ?? false
        self.activeChallengeIDs = (try? c.decode([String].self, forKey: .activeChallengeIDs)) ?? []
        self.blockedUIDs = (try? c.decode([String].self, forKey: .blockedUIDs)) ?? []
        self.role = try c.decode(UserRole.self, forKey: .role)
        self.classroomCode = try c.decodeIfPresent(String.self, forKey: .classroomCode)
        self.ownClassroomCode = try c.decodeIfPresent(String.self, forKey: .ownClassroomCode)
        self.isOnboardingComplete = try c.decode(Bool.self, forKey: .isOnboardingComplete)
        self.joinDate = try c.decode(Date.self, forKey: .joinDate)
        self.savedCilyMessages = (try? c.decode([SavedCilyMessage].self, forKey: .savedCilyMessages)) ?? []
        self.recommendedWorldOrder = try c.decode([String].self, forKey: .recommendedWorldOrder)
        self.personalizedWelcomeMessage = try c.decodeIfPresent(String.self, forKey: .personalizedWelcomeMessage)
        self.currentLessonID = try c.decodeIfPresent(String.self, forKey: .currentLessonID)
        self.currentWorldID = try c.decodeIfPresent(String.self, forKey: .currentWorldID)
        self.lessonSummaries = (try? c.decode([String: String].self, forKey: .lessonSummaries)) ?? [:]
        self.learningArc = try? c.decode(String.self, forKey: .learningArc)
        self.reviewState = (try? c.decode([String: ReviewItemState].self, forKey: .reviewState)) ?? [:]
    }

    enum CodingKeys: String, CodingKey {
        case id, uid, name, email, age, state, moneySituation, goals, explanationStyle, colorScheme, accentTheme, birthday
        case xp, level, streak, bestStreak, lastActiveDate, completedLessons, worldProgress, portfolio, sandbox
        case ecilyCoins, unlockedCosmetics, equippedSkin, streakFreezeCount, watchlist
        case ownedShopItemIDs, hasXPBoost
        case username, friendIDs, pendingFriendRequests, isLeaderboardPublic, activeChallengeIDs, blockedUIDs
        case role, classroomCode, ownClassroomCode, isOnboardingComplete, joinDate
        case savedCilyMessages
        case recommendedWorldOrder, personalizedWelcomeMessage, currentLessonID, currentWorldID
        case lessonSummaries, learningArc
        case reviewState
    }

    static func newUser(uid: String, name: String, email: String) -> EcilyUser {
        EcilyUser(
            uid: uid,
            name: name,
            email: email,
            age: 13,
            state: .california,
            moneySituation: .noIncomeYet,
            goals: [],
            explanationStyle: .normal,
            colorScheme: .dark,
            birthday: nil,
            xp: 0,
            level: 1,
            streak: 0,
            lastActiveDate: nil,
            completedLessons: [],
            worldProgress: [:],
            portfolio: Portfolio(
                balance: AppConstants.startingPortfolioValue,
                holdings: [],
                isPermanent: true
            ),
            sandbox: Portfolio(
                balance: AppConstants.startingSandboxValue,
                holdings: [],
                isPermanent: false
            ),
            ecilyCoins: 0,
            unlockedCosmetics: ["default"],
            equippedSkin: "default",
            streakFreezeCount: 0,
            watchlist: [],
            ownedShopItemIDs: [],
            hasXPBoost: false,
            role: .independent,
            classroomCode: nil,
            ownClassroomCode: nil,
            isOnboardingComplete: false,
            joinDate: Date(),
            recommendedWorldOrder: [],
            personalizedWelcomeMessage: nil,
            currentLessonID: nil,
            currentWorldID: nil,
            lessonSummaries: [:],
            learningArc: nil
        )
    }

    static func guestUser(ageGroup: AgeGroup) -> EcilyUser {
        let age: Int
        switch ageGroup {
        case .youngTeen: age = 14
        case .midTeen:   age = 16
        case .olderTeen: age = 18
        }
        return EcilyUser(
            uid: "guest",
            name: "Guest",
            email: "",
            age: age,
            state: .california,
            moneySituation: .noIncomeYet,
            goals: [],
            explanationStyle: .normal,
            colorScheme: .dark,
            birthday: nil,
            xp: 0,
            level: 1,
            streak: 0,
            lastActiveDate: nil,
            completedLessons: [],
            worldProgress: [:],
            portfolio: Portfolio(balance: 0, holdings: [], isPermanent: false),
            sandbox: Portfolio(balance: 0, holdings: [], isPermanent: false),
            ecilyCoins: 0,
            unlockedCosmetics: ["default"],
            equippedSkin: "default",
            streakFreezeCount: 0,
            watchlist: [],
            role: .independent,
            classroomCode: nil,
            ownClassroomCode: nil,
            isOnboardingComplete: false,
            joinDate: Date(),
            recommendedWorldOrder: [],
            personalizedWelcomeMessage: nil,
            currentLessonID: nil,
            currentWorldID: nil
        )
    }
}

// MARK: - Saved Cily Message

struct SavedCilyMessage: Codable, Identifiable {
    var id: String = UUID().uuidString
    let content: String
    let savedAt: Date
    var note: String?        // optional user label
}

// MARK: - Age Group

enum AgeGroup: String, Codable, CaseIterable {
    case youngTeen
    case midTeen
    case olderTeen

    var label: String {
        switch self {
        case .youngTeen: return "13-14"
        case .midTeen:   return "15-16"
        case .olderTeen: return "17+"
        }
    }

    var voiceTone: String {
        switch self {
        case .youngTeen:
            return "Keep it super simple. Use everyday examples like gaming, sports, or allowance. Short sentences."
        case .midTeen:
            return "Casual but informative. Use examples like first jobs, saving for a car, or phone upgrades."
        case .olderTeen:
            return "More mature. Reference real adult decisions, taxes, first apartment, investing seriously."
        }
    }
}

// MARK: - Money Situation

enum MoneySituation: String, Codable, CaseIterable {
    case noIncomeYet    = "noIncomeYet"
    case allowanceGifts = "allowanceGifts"
    case partTimeJob    = "partTimeJob"
    case fullTimeJob    = "fullTimeJob"
}

// MARK: - Financial Goal

enum FinancialGoal: String, Codable, CaseIterable {
    case buildSavings   = "Build savings"
    case startInvesting = "Start investing"
    case budgeting      = "Master budgeting"
    case buildCredit    = "Build credit"
    case payForCollege  = "Pay for college"
    case ownAHome       = "Own a home"
    case buyACar        = "Buy a car"
    case killDebt       = "Kill debt"
}

// MARK: - Explanation Style

enum ExplanationStyle: String, Codable, CaseIterable {
    case simple = "Simple"
    case normal = "Normal"
    case deep   = "Deep"
}

// MARK: - App Color Scheme

enum AppColorScheme: String, Codable {
    case dark, light

    var swiftUIScheme: ColorScheme {
        self == .dark ? .dark : .light
    }
}

// MARK: - Accent Theme

enum AccentTheme: String, Codable, CaseIterable {
    case periwinkle = "periwinkle"
    case rose       = "rose"
    case sky        = "sky"
    case lavender   = "lavender"
    case slate      = "slate"

    var color: Color {
        switch self {
        case .periwinkle: return Color(hex: "#C8A882")  // Champagne, warm gold
        case .rose:       return Color(hex: "#C49090")  // Blush, dusty rose
        case .sky:        return Color(hex: "#7B9EC8")  // Frost, dusty blue
        case .lavender:   return Color(hex: "#7DAA8A")  // Sage, muted green
        case .slate:      return Color(hex: "#8A9BB0")  // Stone, cool slate
        }
    }

    var label: String {
        switch self {
        case .periwinkle: return "Champagne"
        case .rose:       return "Blush"
        case .sky:        return "Frost"
        case .lavender:   return "Sage"
        case .slate:      return "Stone"
        }
    }
}

// MARK: - World Progress

struct WorldProgress: Codable {
    var completedLessons: [String]
    var masteryLevel: MasteryLevel
    var totalXP: Int

    enum MasteryLevel: String, Codable {
        case locked, beginner, intermediate, advanced, master, cilyElite

        var displayName: String {
            switch self {
            case .locked:       return "Locked"
            case .beginner:     return "Beginner"
            case .intermediate: return "Intermediate"
            case .advanced:     return "Advanced"
            case .master:       return "Master"
            case .cilyElite:    return "Cily Elite"
            }
        }
    }
}

// MARK: - Portfolio

struct PortfolioSnapshot: Codable, Identifiable {
    var id: String { timestamp.ISO8601Format() }
    var timestamp: Date
    var totalValue: Double
}

struct Portfolio: Codable {
    var balance: Double
    var holdings: [Holding]
    var isPermanent: Bool
    var snapshots: [PortfolioSnapshot] = []

    init(balance: Double, holdings: [Holding], isPermanent: Bool, snapshots: [PortfolioSnapshot] = []) {
        self.balance = balance
        self.holdings = holdings
        self.isPermanent = isPermanent
        self.snapshots = snapshots
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.balance = try c.decode(Double.self, forKey: .balance)
        self.holdings = try c.decode([Holding].self, forKey: .holdings)
        self.isPermanent = try c.decode(Bool.self, forKey: .isPermanent)
        // Older docs predate snapshots, synthesized Decodable would fail the
        // ENTIRE user decode on the missing key, so default it here.
        self.snapshots = try c.decodeIfPresent([PortfolioSnapshot].self, forKey: .snapshots) ?? []
    }

    var totalValue: Double {
        balance + holdings.reduce(0) { $0 + $1.currentValue }
    }

    /// Max snapshots kept in the stored doc, so a heavy trader's Firestore
    /// record stays bounded instead of growing on every trade.
    static let maxSnapshots = 365

    /// Record the current total value as a snapshot (call after every trade).
    mutating func recordSnapshot() {
        snapshots.append(PortfolioSnapshot(timestamp: Date(), totalValue: totalValue))
        // Bound the array: keep the very first snapshot (chart line anchor) plus
        // the most recent ones, dropping the oldest in between when over the cap.
        if snapshots.count > Portfolio.maxSnapshots {
            let first = snapshots[0]
            let recent = snapshots.suffix(Portfolio.maxSnapshots - 1)
            snapshots = [first] + recent
        }
    }

    /// Snapshots filtered to a given chart range, always including the first snapshot.
    func snapshotsForRange(_ range: ChartRange) -> [PortfolioSnapshot] {
        guard !snapshots.isEmpty else { return [] }
        let cutoff = Date().addingTimeInterval(-range.seconds)
        var filtered = snapshots.filter { $0.timestamp >= cutoff }
        // Always include the first ever snapshot so the line starts from the beginning
        if let first = snapshots.first, (filtered.first?.timestamp ?? Date()) > first.timestamp {
            filtered.insert(first, at: 0)
        }
        return filtered
    }

    struct Holding: Codable, Identifiable {
        var id: String { symbol }
        var symbol: String
        var shares: Double
        var avgBuyPrice: Double
        var currentPrice: Double

        var currentValue: Double    { shares * currentPrice }
        var gainLoss: Double        { (currentPrice - avgBuyPrice) * shares }
        var gainLossPercent: Double { avgBuyPrice > 0 ? ((currentPrice - avgBuyPrice) / avgBuyPrice) * 100 : 0 }
    }
}
