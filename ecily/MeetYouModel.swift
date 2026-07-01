//
//  MeetYouModel.swift
//  ecily
//
//  The data captured by the "meet you" onboarding, plus the deterministic
//  finance math behind the live payoff. This is the first concrete seed of the
//  engine's LearnerState living inside Ecily: every answer becomes state the
//  tutor will read to make the first lesson about THIS person, not nobody.
//
//  Rule that matters: every NUMBER here is computed deterministically
//  (FinanceMath), never guessed by a model. Copy is human, never the math.
//

import SwiftUI

// MARK: - LearnerStateSeed

/// The minimal life-state captured at the front door. Maps cleanly onto the
/// existing EcilyUser fields so it can persist later without a second source of truth.
struct LearnerStateSeed {
    var name: String = ""
    var stage: MeetYouStage? = nil
    var income: IncomeMode? = nil
    var feeling: MoneyFeeling? = nil
    var goal: MoneyGoal? = nil
    /// The anchor number, "what I could set aside each month." A band is enough.
    var monthly: Double = 200

    var firstName: String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        return trimmed.split(separator: " ").first.map(String.init) ?? trimmed
    }

    /// Bridge to the app's existing user model (used when we persist later).
    var situation: MoneySituation { income?.situation ?? .noIncomeYet }
    var financialGoal: FinancialGoal { goal?.financialGoal ?? .buildSavings }
}

// MARK: - Life stage

enum MeetYouStage: String, CaseIterable, Identifiable {
    case inSchool, justStarted, fewYearsIn, figuringOut
    var id: String { rawValue }

    var label: String {
        switch self {
        case .inSchool:    return "In school"
        case .justStarted: return "Just started working"
        case .fewYearsIn:  return "A few years in"
        case .figuringOut: return "Still figuring it out"
        }
    }
    /// Reacts to the choice. Never flattery, never "you're behind." Tight.
    var reaction: String {
        switch self {
        case .inSchool:    return "Earliest you can start. You're ahead."
        case .justStarted: return "Perfect timing. It's all just starting."
        case .fewYearsIn:  return "Real decisions ahead now."
        case .figuringOut: return "That's most people. We'll fix it."
        }
    }
    /// Calm, single-tint icon for the choice capsule.
    var symbol: String {
        switch self {
        case .inSchool:    return "graduationcap"
        case .justStarted: return "sunrise"
        case .fewYearsIn:  return "chart.line.uptrend.xyaxis"
        case .figuringOut: return "arrow.triangle.branch"
        }
    }
    /// Short form for the closing mirror.
    var phrase: String {
        switch self {
        case .inSchool:    return "in school"
        case .justStarted: return "just starting out"
        case .fewYearsIn:  return "a few years in"
        case .figuringOut: return "still figuring it out"
        }
    }
}

// MARK: - Income mode

enum IncomeMode: String, CaseIterable, Identifiable {
    case allowance, partTime, fullTime, nothingSteady
    var id: String { rawValue }

    var label: String {
        switch self {
        case .allowance:     return "Allowance & gifts"
        case .partTime:      return "A part-time thing"
        case .fullTime:      return "Full-time income"
        case .nothingSteady: return "Nothing steady yet"
        }
    }
    var reaction: String {
        switch self {
        case .allowance:     return "Even that builds the habit."
        case .partTime:      return "A paycheck changes everything."
        case .fullTime:      return "Real income, real stakes."
        case .nothingSteady: return "We'll work with what's coming."
        }
    }
    /// Calm, single-tint icon for the choice capsule.
    var symbol: String {
        switch self {
        case .allowance:     return "gift"
        case .partTime:      return "clock"
        case .fullTime:      return "briefcase"
        case .nothingSteady: return "circle.dotted"
        }
    }
    /// Pre-seeds the payoff slider so it's never a blank field.
    var suggestedMonthly: Double {
        switch self {
        case .allowance:     return 60
        case .partTime:      return 350
        case .fullTime:      return 1200
        case .nothingSteady: return 40
        }
    }
    var situation: MoneySituation {
        switch self {
        case .allowance:     return .allowanceGifts
        case .partTime:      return .partTimeJob
        case .fullTime:      return .fullTimeJob
        case .nothingSteady: return .noIncomeYet
        }
    }
}

// MARK: - The honest feeling (seeds the emotional read)

enum MoneyFeeling: String, CaseIterable, Identifiable {
    case stressed, confused, curious, chill
    var id: String { rawValue }

    var label: String {
        switch self {
        case .stressed: return "Stressed"
        case .confused: return "Confused"
        case .curious:  return "Curious"
        case .chill:    return "Pretty chill"
        }
    }
    var reaction: String {
        switch self {
        case .stressed: return "Makes sense. Let's bring it down."
        case .confused: return "It's built to feel that way. We'll fix it."
        case .curious:  return "Good. That's the hard part to teach."
        case .chill:    return "Love it. Let's sharpen it."
        }
    }
    /// Calm, single-tint icon for the choice capsule.
    var symbol: String {
        switch self {
        case .stressed: return "wind"
        case .confused: return "questionmark.circle"
        case .curious:  return "sparkle"
        case .chill:    return "moon"
        }
    }
    var phrase: String {
        switch self {
        case .stressed: return "it stresses you out a little"
        case .confused: return "it feels confusing"
        case .curious:  return "you're curious about it"
        case .chill:    return "you feel pretty calm about it"
        }
    }
}

// MARK: - What they want (the pull)

enum MoneyGoal: String, CaseIterable, Identifiable {
    case saveMore, stopBroke, invest, understand, payOff
    var id: String { rawValue }

    var label: String {
        switch self {
        case .saveMore:   return "Save more"
        case .stopBroke:  return "Stop feeling broke"
        case .invest:     return "Start investing"
        case .understand: return "Just understand it"
        case .payOff:     return "Pay something off"
        }
    }
    var reaction: String {
        switch self {
        case .saveMore:   return "The floor everything else stacks on."
        case .stopBroke:  return "Most of that's fixable. Fast."
        case .invest:     return "You don't need much to start."
        case .understand: return "Once it clicks, it's not scary."
        case .payOff:     return "Best guaranteed win there is."
        }
    }
    /// Calm, single-tint icon for the choice capsule.
    var symbol: String {
        switch self {
        case .saveMore:   return "square.stack.3d.up"
        case .stopBroke:  return "lifepreserver"
        case .invest:     return "leaf"
        case .understand: return "lightbulb"
        case .payOff:     return "checkmark.seal"
        }
    }
    var phrase: String {
        switch self {
        case .saveMore:   return "save more"
        case .stopBroke:  return "stop feeling broke"
        case .invest:     return "start investing"
        case .understand: return "actually understand it"
        case .payOff:     return "pay something off"
        }
    }
    /// The concrete first thing the tutor will start them on (the proof it listened).
    var firstLesson: String {
        switch self {
        case .saveMore:   return "the one savings move that fits your month"
        case .stopBroke:  return "where your money actually goes each month"
        case .invest:     return "how money grows while you're not looking"
        case .understand: return "the three numbers that run your whole money life"
        case .payOff:     return "the fastest way to kill what you owe"
        }
    }
    /// Short, heard line for the closing screen (reflects what they want, fast).
    var proofLine: String {
        switch self {
        case .saveMore:   return "Let's build that cushion."
        case .stopBroke:  return "Let's fix that broke feeling."
        case .invest:     return "Let's put your money to work."
        case .understand: return "Let's make it all click."
        case .payOff:     return "Let's wipe out what you owe."
        }
    }
    var financialGoal: FinancialGoal {
        switch self {
        case .saveMore:   return .buildSavings
        case .stopBroke:  return .budgeting
        case .invest:     return .startInvesting
        case .understand: return .buildCredit
        case .payOff:     return .killDebt
        }
    }
    /// The real Curriculum lesson id this goal opens into (all verified to exist).
    var firstLessonID: String {
        switch self {
        case .saveMore:   return "bc_04"   // Emergency Fund
        case .stopBroke:  return "bc_03"   // Your First Budget (50/30/20)
        case .invest:     return "ws_01"   // What Is a Stock?
        case .understand: return "bc_01"   // What Is Money?
        case .payOff:     return "cc_01"   // What Is Credit?
        }
    }
}

// MARK: - FinanceMath (deterministic; the model never touches a number)

enum FinanceMath {
    /// Future value of a recurring monthly contribution, compounded monthly.
    /// FV = P * (((1 + r)^n - 1) / r), r = monthly rate, n = months.
    static func futureValue(monthly: Double, years: Double, annualRate: Double = 0.07) -> Double {
        let r = annualRate / 12
        let n = years * 12
        guard r > 0 else { return monthly * n }
        return monthly * ((pow(1 + r, n) - 1) / r)
    }

    /// Total actually contributed (no growth) over the period, for the honest
    /// "you put in X, it became Y" contrast.
    static func contributed(monthly: Double, years: Double) -> Double {
        monthly * years * 12
    }
}
