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

    // Birthday (optional — captured during onboarding for accurate age)
    var birthday: Date?

    // Progress
    var xp: Int
    var level: Int
    var streak: Int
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

    // Role
    var role: UserRole
    var classroomCode: String?    // for students who joined a teacher's class
    var ownClassroomCode: String? // for teachers — their generated code

    // Onboarding
    var isOnboardingComplete: Bool
    var joinDate: Date

    // AI-generated personalized path (built right after onboarding)
    var recommendedWorldOrder: [String]
    var personalizedWelcomeMessage: String?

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
        birthday: Date?,
        xp: Int,
        level: Int,
        streak: Int,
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
        role: UserRole,
        classroomCode: String?,
        ownClassroomCode: String?,
        isOnboardingComplete: Bool,
        joinDate: Date,
        recommendedWorldOrder: [String],
        personalizedWelcomeMessage: String?,
        currentLessonID: String?,
        currentWorldID: String?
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
        self.birthday = birthday
        self.xp = xp
        self.level = level
        self.streak = streak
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
        self.role = role
        self.classroomCode = classroomCode
        self.ownClassroomCode = ownClassroomCode
        self.isOnboardingComplete = isOnboardingComplete
        self.joinDate = joinDate
        self.recommendedWorldOrder = recommendedWorldOrder
        self.personalizedWelcomeMessage = personalizedWelcomeMessage
        self.currentLessonID = currentLessonID
        self.currentWorldID = currentWorldID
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
        self.birthday = try c.decodeIfPresent(Date.self, forKey: .birthday)
        self.xp = try c.decode(Int.self, forKey: .xp)
        self.level = try c.decode(Int.self, forKey: .level)
        self.streak = try c.decode(Int.self, forKey: .streak)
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
        self.role = try c.decode(UserRole.self, forKey: .role)
        self.classroomCode = try c.decodeIfPresent(String.self, forKey: .classroomCode)
        self.ownClassroomCode = try c.decodeIfPresent(String.self, forKey: .ownClassroomCode)
        self.isOnboardingComplete = try c.decode(Bool.self, forKey: .isOnboardingComplete)
        self.joinDate = try c.decode(Date.self, forKey: .joinDate)
        self.recommendedWorldOrder = try c.decode([String].self, forKey: .recommendedWorldOrder)
        self.personalizedWelcomeMessage = try c.decodeIfPresent(String.self, forKey: .personalizedWelcomeMessage)
        self.currentLessonID = try c.decodeIfPresent(String.self, forKey: .currentLessonID)
        self.currentWorldID = try c.decodeIfPresent(String.self, forKey: .currentWorldID)
    }

    enum CodingKeys: String, CodingKey {
        case id, uid, name, email, age, state, moneySituation, goals, explanationStyle, colorScheme, birthday
        case xp, level, streak, lastActiveDate, completedLessons, worldProgress, portfolio, sandbox
        case ecilyCoins, unlockedCosmetics, equippedSkin, streakFreezeCount, watchlist
        case ownedShopItemIDs, hasXPBoost
        case role, classroomCode, ownClassroomCode, isOnboardingComplete, joinDate
        case recommendedWorldOrder, personalizedWelcomeMessage, currentLessonID, currentWorldID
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
            currentWorldID: nil
        )
    }
}

// MARK: - Age Group

enum AgeGroup: String, Codable {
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
            return "More mature. Reference real adult decisions — taxes, first apartment, investing seriously."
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

struct Portfolio: Codable {
    var balance: Double
    var holdings: [Holding]
    var isPermanent: Bool

    var totalValue: Double {
        balance + holdings.reduce(0) { $0 + $1.currentValue }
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
