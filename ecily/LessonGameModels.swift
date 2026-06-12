// LessonGameModels.swift
// ecily — Game challenge types, results, and grade system.
// Every Budget City episode gets its own game. One size fits none.

import SwiftUI

// MARK: - GameResult

struct GameResult {
    let score: Int          // 0–100
    let bestCombo: Int
    let totalCorrect: Int
    let totalItems: Int

    var grade: Grade {
        switch score {
        case 95...100: return .s
        case 78...94:  return .a
        case 55...77:  return .b
        default:       return .c
        }
    }

    var xpMultiplier: Double {
        switch grade {
        case .s: return 1.00
        case .a: return 0.85
        case .b: return 0.65
        case .c: return 0.40
        }
    }

    enum Grade: String, Equatable {
        case s = "S"
        case a = "A"
        case b = "B"
        case c = "C"

        var color: Color {
            switch self {
            case .s: return EcilyDesign.Colors.gold
            case .a: return EcilyDesign.Colors.wallStreetGreen
            case .b: return EcilyDesign.Colors.xpBlue
            case .c: return EcilyDesign.Colors.error
            }
        }

        var label: String {
            switch self {
            case .s: return "PERFECT"
            case .a: return "SOLID"
            case .b: return "GETTING IT"
            case .c: return "TRY AGAIN"
            }
        }

        var subtitle: String {
            switch self {
            case .s: return "You saw every angle."
            case .a: return "Sharp instincts."
            case .b: return "Almost there."
            case .c: return "The knowledge sticks."
            }
        }
    }
}

// MARK: - LessonChallenge

enum LessonChallenge {
    case decision(ScenarioDecision)
    case swipeSort(SwipeSortChallenge)
    case moneyRace(MoneyRaceChallenge)
    case paycheckDecoder(PaycheckDecoderChallenge)
    case habitCalculator(HabitCalculatorChallenge)
    case tacticSpotter(TacticSpotterChallenge)
}

// MARK: - Swipe Sort (Ep 1 — Needs vs Wants)

struct SwipeSortChallenge {
    struct Item: Identifiable {
        let id = UUID()
        let label: String
        let icon: String
        let isNeed: Bool
        let explanation: String
    }
    let items: [Item]
}

// MARK: - Money Race (Ep 2 — Why Money Grows)

struct MoneyRaceChallenge {
    struct Account: Identifiable {
        let id = UUID()
        let name: String
        let sublabel: String
        let annualRate: Double
        let color: Color
        let isCorrect: Bool

        func balance(startAmount: Double, after years: Int) -> Double {
            startAmount * pow(1 + annualRate, Double(years))
        }
    }

    let startAmount: Double
    let totalYears: Int
    let accounts: [Account]
    let quizPrompt: String
}

// MARK: - Paycheck Decoder (Ep 4 — Where Your Money Goes)

struct PaycheckDecoderChallenge {
    struct Deduction: Identifiable {
        let id = UUID()
        let name: String
        let amount: Double
        let explanation: String
        let color: Color
    }

    let employer: String
    let grossPay: Double
    let deductions: [Deduction]

    var netPay: Double {
        grossPay - deductions.reduce(0) { $0 + $1.amount }
    }
}

// MARK: - Habit Calculator (Ep 5 — The Latte Effect)

struct HabitCalculatorChallenge {
    struct QuizOption: Identifiable {
        let id = UUID()
        let label: String
        let sublabel: String
        let annualCost: Double
        let isCorrect: Bool
    }

    let habitLabel: String
    let habitIcon: String
    let defaultDailySpend: Double
    let maxDailySpend: Double
    let quizOptions: [QuizOption]
}

// MARK: - Tactic Spotter (Ep 6 — The Impulse Trap)

struct TacticSpotterChallenge {
    struct Round: Identifiable {
        let id = UUID()
        let message: String
        let options: [String]
        let correctIndex: Int
        let explanation: String
    }

    let intro: String
    let rounds: [Round]
}
