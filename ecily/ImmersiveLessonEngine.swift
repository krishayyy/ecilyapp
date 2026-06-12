//
//  ImmersiveLessonEngine.swift
//  ecily
//
//  Data models + haptic orchestrator for the immersive lesson engine.
//

import SwiftUI
import CoreHaptics
import Combine

// MARK: - Scenario Data Model

struct ScenarioLesson: Identifiable {
    let id: String
    let missionTitle: String       // e.g. "BUDGET DROP"
    let lessonTitle: String        // e.g. "Needs vs Wants"
    let accentColor: Color
    let worldID: String
    let xpReward: Int
    let coinReward: Int
    var icon: String = "dollarsign.circle.fill"  // SF Symbol for briefing screen
    let beats: [ScenarioBeat]
    let challenge: LessonChallenge

    // Convenience: legacy scenarios pass decision: directly
    init(id: String, missionTitle: String, lessonTitle: String, accentColor: Color,
         worldID: String, xpReward: Int, coinReward: Int,
         icon: String = "dollarsign.circle.fill",
         beats: [ScenarioBeat], decision: ScenarioDecision) {
        self.id = id; self.missionTitle = missionTitle; self.lessonTitle = lessonTitle
        self.accentColor = accentColor; self.worldID = worldID
        self.xpReward = xpReward; self.coinReward = coinReward; self.icon = icon
        self.beats = beats; self.challenge = .decision(decision)
    }

    // Game challenge init
    init(id: String, missionTitle: String, lessonTitle: String, accentColor: Color,
         worldID: String, xpReward: Int, coinReward: Int,
         icon: String = "dollarsign.circle.fill",
         beats: [ScenarioBeat], challenge: LessonChallenge) {
        self.id = id; self.missionTitle = missionTitle; self.lessonTitle = lessonTitle
        self.accentColor = accentColor; self.worldID = worldID
        self.xpReward = xpReward; self.coinReward = coinReward; self.icon = icon
        self.beats = beats; self.challenge = challenge
    }
}

struct ScenarioBeat: Identifiable {
    let id = UUID()
    let type: BeatType
    let headline: String           // max 5 words, will be ALL CAPS
    let subtext: String?           // max 8 words
    let stat: StatDisplay?
    let duration: Double           // seconds before auto-advancing
    let haptic: BeatHapticType
    let entry: BeatEntry

    enum BeatType {
        case slam                  // crashes in from above with screen shake
        case drift                 // floats in smoothly
        case counter(from: Double, to: Double, prefix: String, suffix: String)
        case split(left: String, right: String, leftColor: Color, rightColor: Color)
        case alert                 // notification-style drop in
        case reveal                // dark background, element reveals
    }

    enum BeatEntry {
        case shake                 // screen shake on entry
        case flash                 // white flash then content
        case vignette              // darkness closes in
        case normal
    }

    enum BeatHapticType {
        case heavyImpact
        case collision
        case tension               // repeating medium
        case success
        case error
        case none
    }

    struct StatDisplay {
        let value: String
        let label: String
        let color: Color
    }
}

struct ScenarioDecision {
    let prompt: String
    let urgency: DecisionUrgency
    let optionA: ScenarioOption
    let optionB: ScenarioOption

    enum DecisionUrgency {
        case timed(seconds: Int)
        case open
    }
}

struct ScenarioOption: Identifiable {
    let id = UUID()
    let icon: String
    let label: String
    let sublabel: String
    let isCorrect: Bool
    let consequence: ScenarioConsequence
}

struct ScenarioConsequence {
    let type: ConsequenceType
    let headline: String
    let bodyText: String
    let xpGain: Int

    enum ConsequenceType {
        case win
        case learn
    }
}

// MARK: - Scenario Library

@MainActor
struct ScenarioLibrary {
    static func scenario(for lessonID: String, world: World) -> ScenarioLesson? {
        let c = world.accentColor
        let id = world.id
        switch lessonID {
        // Budget City — legacy IDs
        case "bc_02":         return needsVsWants(accent: c, worldID: id)
        case "bc_03":         return budgetDrop(accent: c, worldID: id)
        // Budget City — building IDs
        case "bc_apartment":  return bcApartment(accent: c, worldID: id)
        case "bc_bank":       return bcBank(accent: c, worldID: id)
        case "bc_grocery":    return bcGrocery(accent: c, worldID: id)
        case "bc_jobcenter":  return bcJobCenter(accent: c, worldID: id)
        case "bc_coffeeshop": return bcCoffeeShop(accent: c, worldID: id)
        case "bc_mall":       return bcMall(accent: c, worldID: id)
        case "bc_hospital":   return bcHospital(accent: c, worldID: id)
        // Wall Street
        case "ws_04":         return compoundInterest(accent: c, worldID: id)
        // Credit City
        case "cc_02":         return creditScore(accent: c, worldID: id)
        case "cc_05":         return debtTrap(accent: c, worldID: id)
        default:              return nil
        }
    }

    // MARK: Needs vs Wants

    static func needsVsWants(accent: Color, worldID: String) -> ScenarioLesson {
        ScenarioLesson(
            id: "needs_vs_wants",
            missionTitle: "BUDGET DROP",
            lessonTitle: "Needs vs Wants",
            accentColor: accent,
            worldID: worldID,
            xpReward: 50,
            coinReward: 10,
            beats: [
                ScenarioBeat(
                    type: .slam,
                    headline: "YOU JUST GOT PAID",
                    subtext: nil,
                    stat: .init(value: "$800", label: "in your account", color: EcilyDesign.Colors.gold),
                    duration: 2.2,
                    haptic: .heavyImpact,
                    entry: .shake
                ),
                ScenarioBeat(
                    type: .alert,
                    headline: "RENT IS DUE",
                    subtext: "Tomorrow.",
                    stat: .init(value: "$650", label: "landlord is waiting", color: EcilyDesign.Colors.error),
                    duration: 2.0,
                    haptic: .collision,
                    entry: .vignette
                ),
                ScenarioBeat(
                    type: .alert,
                    headline: "NEW JORDANS DROPPED",
                    subtext: "Limited. Gone by tonight.",
                    stat: .init(value: "$180", label: "exclusive colorway", color: EcilyDesign.Colors.periwinkle),
                    duration: 2.0,
                    haptic: .tension,
                    entry: .normal
                ),
                ScenarioBeat(
                    type: .split(
                        left: "NEED", right: "WANT",
                        leftColor: EcilyDesign.Colors.wallStreetGreen,
                        rightColor: EcilyDesign.Colors.creditPink
                    ),
                    headline: "WHAT HAPPENS NEXT?",
                    subtext: nil,
                    stat: nil,
                    duration: 1.8,
                    haptic: .none,
                    entry: .flash
                )
            ],
            decision: ScenarioDecision(
                prompt: "You have $800. What do you do?",
                urgency: .timed(seconds: 12),
                optionA: ScenarioOption(
                    icon: "house.fill",
                    label: "Pay Rent",
                    sublabel: "Keep the lights on",
                    isCorrect: true,
                    consequence: ScenarioConsequence(
                        type: .win,
                        headline: "SMART MOVE",
                        bodyText: "Rent is a need. You stay housed. Jordans will come back. Your apartment won't.",
                        xpGain: 50
                    )
                ),
                optionB: ScenarioOption(
                    icon: "figure.walk",
                    label: "Buy Jordans",
                    sublabel: "Limited drop, though",
                    isCorrect: false,
                    consequence: ScenarioConsequence(
                        type: .learn,
                        headline: "EVICTED.",
                        bodyText: "You have $620 left after the Jordans. Rent is $650. You're $30 short. Fresh kicks, no home.",
                        xpGain: 15
                    )
                )
            )
        )
    }

    // MARK: Compound Interest

    static func compoundInterest(accent: Color, worldID: String) -> ScenarioLesson {
        ScenarioLesson(
            id: "compound_interest",
            missionTitle: "TIME MACHINE",
            lessonTitle: "Compound Interest",
            accentColor: accent,
            worldID: worldID,
            xpReward: 60,
            coinReward: 12,
            beats: [
                ScenarioBeat(
                    type: .reveal,
                    headline: "ONE DOLLAR.",
                    subtext: nil,
                    stat: .init(value: "$1", label: "right now", color: EcilyDesign.Colors.gold),
                    duration: 2.0,
                    haptic: .heavyImpact,
                    entry: .flash
                ),
                ScenarioBeat(
                    type: .counter(from: 1, to: 2.59, prefix: "$", suffix: ""),
                    headline: "10 YEARS LATER",
                    subtext: "7% average market return.",
                    stat: nil,
                    duration: 2.5,
                    haptic: .none,
                    entry: .normal
                ),
                ScenarioBeat(
                    type: .counter(from: 2.59, to: 7.61, prefix: "$", suffix: ""),
                    headline: "30 YEARS LATER",
                    subtext: "You did nothing. Money did everything.",
                    stat: nil,
                    duration: 2.5,
                    haptic: .tension,
                    entry: .normal
                ),
                ScenarioBeat(
                    type: .slam,
                    headline: "TIME IS THE CHEAT CODE",
                    subtext: nil,
                    stat: .init(value: "START NOW", label: "not later. now.", color: accent),
                    duration: 2.2,
                    haptic: .success,
                    entry: .shake
                )
            ],
            decision: ScenarioDecision(
                prompt: "You have $500. Where does it go?",
                urgency: .timed(seconds: 10),
                optionA: ScenarioOption(
                    icon: "chart.line.uptrend.xyaxis",
                    label: "Invest It",
                    sublabel: "Index fund, set and forget",
                    isCorrect: true,
                    consequence: ScenarioConsequence(
                        type: .win,
                        headline: "COMPOUNDING STARTS NOW",
                        bodyText: "At 7% return, your $500 becomes $3,800 in 30 years. Without touching it.",
                        xpGain: 60
                    )
                ),
                optionB: ScenarioOption(
                    icon: "bag.fill",
                    label: "Spend It",
                    sublabel: "Treat yourself",
                    isCorrect: false,
                    consequence: ScenarioConsequence(
                        type: .learn,
                        headline: "OPPORTUNITY COST",
                        bodyText: "That $500 shopping trip cost you $3,800 in future money. The clothes are already old.",
                        xpGain: 20
                    )
                )
            )
        )
    }

    // MARK: Budget Drop

    static func budgetDrop(accent: Color, worldID: String) -> ScenarioLesson {
        ScenarioLesson(
            id: "budget_503020",
            missionTitle: "MONEY SPLIT",
            lessonTitle: "The 50/30/20 Rule",
            accentColor: accent,
            worldID: worldID,
            xpReward: 45,
            coinReward: 9,
            beats: [
                ScenarioBeat(
                    type: .counter(from: 0, to: 1000, prefix: "$", suffix: ""),
                    headline: "YOUR PAYCHECK HIT",
                    subtext: nil,
                    stat: nil,
                    duration: 2.0,
                    haptic: .heavyImpact,
                    entry: .shake
                ),
                ScenarioBeat(
                    type: .split(left: "NEEDS", right: "$500",
                                 leftColor: EcilyDesign.Colors.taxBlue,
                                 rightColor: .white),
                    headline: "50% GOES HERE FIRST",
                    subtext: "Rent. Food. Transport. Non-negotiable.",
                    stat: nil,
                    duration: 2.2,
                    haptic: .collision,
                    entry: .vignette
                ),
                ScenarioBeat(
                    type: .split(left: "WANTS", right: "$300",
                                 leftColor: EcilyDesign.Colors.creditPink,
                                 rightColor: .white),
                    headline: "30% IS YOURS",
                    subtext: "Games. Food. Clothes. Have fun.",
                    stat: nil,
                    duration: 2.2,
                    haptic: .none,
                    entry: .normal
                ),
                ScenarioBeat(
                    type: .slam,
                    headline: "20% MAKES FUTURE YOU RICH",
                    subtext: nil,
                    stat: .init(value: "$200", label: "every month, automatically", color: EcilyDesign.Colors.wallStreetGreen),
                    duration: 2.2,
                    haptic: .success,
                    entry: .flash
                )
            ],
            decision: ScenarioDecision(
                prompt: "Your $1,000 check. What's the split?",
                urgency: .open,
                optionA: ScenarioOption(
                    icon: "chart.pie.fill",
                    label: "50 / 30 / 20",
                    sublabel: "The proven formula",
                    isCorrect: true,
                    consequence: ScenarioConsequence(
                        type: .win,
                        headline: "LOCKED IN",
                        bodyText: "With 20% saved monthly, you'll have $2,400 after one year. Automatically.",
                        xpGain: 45
                    )
                ),
                optionB: ScenarioOption(
                    icon: "questionmark.circle.fill",
                    label: "Wing It",
                    sublabel: "Figure it out as I go",
                    isCorrect: false,
                    consequence: ScenarioConsequence(
                        type: .learn,
                        headline: "NO PLAN = NO MONEY",
                        bodyText: "Studies show people without a budget spend 20% more. That's $200 a month gone.",
                        xpGain: 10
                    )
                )
            )
        )
    }

    // MARK: Credit Score

    static func creditScore(accent: Color, worldID: String) -> ScenarioLesson {
        ScenarioLesson(
            id: "credit_score",
            missionTitle: "SCORE CHECK",
            lessonTitle: "Credit Scores",
            accentColor: accent,
            worldID: worldID,
            xpReward: 55,
            coinReward: 11,
            beats: [
                ScenarioBeat(
                    type: .counter(from: 300, to: 800, prefix: "", suffix: ""),
                    headline: "YOUR CREDIT SCORE",
                    subtext: "A number that follows you everywhere.",
                    stat: nil,
                    duration: 2.5,
                    haptic: .heavyImpact,
                    entry: .flash
                ),
                ScenarioBeat(
                    type: .split(left: "LOW SCORE", right: "HIGH SCORE",
                                 leftColor: EcilyDesign.Colors.error,
                                 rightColor: EcilyDesign.Colors.wallStreetGreen),
                    headline: "SAME CAR. VERY DIFFERENT COST.",
                    subtext: "Bad score = $4,000 more in interest.",
                    stat: nil,
                    duration: 2.5,
                    haptic: .collision,
                    entry: .vignette
                ),
                ScenarioBeat(
                    type: .slam,
                    headline: "PAY ON TIME. EVERY TIME.",
                    subtext: "35% of your score. That's it.",
                    stat: .init(value: "35%", label: "just from paying on time", color: accent),
                    duration: 2.0,
                    haptic: .success,
                    entry: .shake
                )
            ],
            decision: ScenarioDecision(
                prompt: "Credit card bill drops. What do you do?",
                urgency: .timed(seconds: 12),
                optionA: ScenarioOption(
                    icon: "checkmark.circle.fill",
                    label: "Pay It Now",
                    sublabel: "Full balance, done",
                    isCorrect: true,
                    consequence: ScenarioConsequence(
                        type: .win,
                        headline: "+CREDIT POINTS",
                        bodyText: "On-time payments stack up. 12 months of this and lenders start competing for you.",
                        xpGain: 55
                    )
                ),
                optionB: ScenarioOption(
                    icon: "clock.fill",
                    label: "Pay Later",
                    sublabel: "I'll remember",
                    isCorrect: false,
                    consequence: ScenarioConsequence(
                        type: .learn,
                        headline: "MISSED IT.",
                        bodyText: "One missed payment drops your score 100 points. Takes 2 years to recover. Always autopay.",
                        xpGain: 15
                    )
                )
            )
        )
    }

    // MARK: Debt Trap

    static func debtTrap(accent: Color, worldID: String) -> ScenarioLesson {
        ScenarioLesson(
            id: "debt_trap",
            missionTitle: "DANGER ZONE",
            lessonTitle: "The Debt Trap",
            accentColor: EcilyDesign.Colors.error,
            worldID: worldID,
            xpReward: 55,
            coinReward: 11,
            beats: [
                ScenarioBeat(
                    type: .slam,
                    headline: "YOU BORROWED $500",
                    subtext: "25% APR credit card. Easy money.",
                    stat: .init(value: "$500", label: "borrowed", color: EcilyDesign.Colors.error),
                    duration: 2.0,
                    haptic: .heavyImpact,
                    entry: .shake
                ),
                ScenarioBeat(
                    type: .counter(from: 500, to: 625, prefix: "$", suffix: ""),
                    headline: "ONE YEAR PASSES",
                    subtext: "You only paid the minimum.",
                    stat: nil,
                    duration: 2.5,
                    haptic: .tension,
                    entry: .vignette
                ),
                ScenarioBeat(
                    type: .counter(from: 625, to: 976, prefix: "$", suffix: ""),
                    headline: "THREE YEARS LATER",
                    subtext: "Still paying. Still growing.",
                    stat: nil,
                    duration: 2.5,
                    haptic: .tension,
                    entry: .vignette
                ),
                ScenarioBeat(
                    type: .reveal,
                    headline: "MINIMUM PAYMENTS ARE A TRAP",
                    subtext: "They keep you paying forever.",
                    stat: .init(value: "+$476", label: "in interest. for $500.", color: EcilyDesign.Colors.error),
                    duration: 2.2,
                    haptic: .error,
                    entry: .flash
                )
            ],
            decision: ScenarioDecision(
                prompt: "You have $100 extra this month.",
                urgency: .open,
                optionA: ScenarioOption(
                    icon: "creditcard.fill",
                    label: "Kill the Debt",
                    sublabel: "Extra payment on balance",
                    isCorrect: true,
                    consequence: ScenarioConsequence(
                        type: .win,
                        headline: "BREAKING THE TRAP",
                        bodyText: "Every dollar above minimum saves you 3x in future interest. Attack the principal.",
                        xpGain: 55
                    )
                ),
                optionB: ScenarioOption(
                    icon: "gamecontroller.fill",
                    label: "Treat Yourself",
                    sublabel: "Debt can wait",
                    isCorrect: false,
                    consequence: ScenarioConsequence(
                        type: .learn,
                        headline: "THE TRAP TIGHTENS",
                        bodyText: "That $100 game cost you $300 in interest over 3 years. The debt keeps compounding.",
                        xpGain: 15
                    )
                )
            )
        )
    }

    // MARK: ── Budget City Buildings ──────────────────────────────────────

    // bc_apartment — Needs vs Wants
    static func bcApartment(accent: Color, worldID: String) -> ScenarioLesson {
        ScenarioLesson(
            id: "bc_apartment",
            missionTitle: "RENT DAY",
            lessonTitle: "Needs vs Wants",
            accentColor: EcilyDesign.Colors.gold,
            worldID: worldID,
            xpReward: 75,
            coinReward: 15,
            icon: "house.fill",
            beats: [
                ScenarioBeat(
                    type: .slam,
                    headline: "FIRST PLACE. REAL BILLS.",
                    subtext: "Independence hits different.",
                    stat: .init(value: "$800", label: "in your account", color: EcilyDesign.Colors.gold),
                    duration: 2.2,
                    haptic: .heavyImpact,
                    entry: .shake
                ),
                ScenarioBeat(
                    type: .alert,
                    headline: "RENT DUE: $650",
                    subtext: "Tomorrow. Non-negotiable.",
                    stat: .init(value: "$650", label: "landlord is waiting", color: EcilyDesign.Colors.error),
                    duration: 2.0,
                    haptic: .collision,
                    entry: .flash
                ),
                ScenarioBeat(
                    type: .alert,
                    headline: "LIMITED DROP. YOUR SIZE.",
                    subtext: "$180. Gone by tonight.",
                    stat: .init(value: "$180", label: "exclusive release", color: EcilyDesign.Colors.periwinkle),
                    duration: 2.0,
                    haptic: .tension,
                    entry: .normal
                ),
                ScenarioBeat(
                    type: .slam,
                    headline: "DO THE MATH FIRST.",
                    subtext: "$800 − $650 rent = $150. Drop costs $180.",
                    stat: .init(value: "−$30", label: "you can't cover both", color: EcilyDesign.Colors.error),
                    duration: 2.5,
                    haptic: .heavyImpact,
                    entry: .vignette
                ),
            ],
            challenge: .swipeSort(SwipeSortChallenge(items: [
                .init(label: "Rent",          icon: "house.fill",              isNeed: true,  explanation: "Shelter keeps you alive. No rent = no roof."),
                .init(label: "Medicine",      icon: "pills.fill",              isNeed: true,  explanation: "Health is non-negotiable. Always a need."),
                .init(label: "Groceries",     icon: "cart.fill",               isNeed: true,  explanation: "Food keeps you alive. That's the definition of a need."),
                .init(label: "AirPods",       icon: "airpodspro",              isNeed: false, explanation: "Nice to have. You'll survive without wireless audio."),
                .init(label: "Electricity",   icon: "bolt.fill",               isNeed: true,  explanation: "Lights, heat, fridge. Non-negotiable need."),
                .init(label: "Netflix",       icon: "tv.fill",                 isNeed: false, explanation: "Entertainment is a want. Good want — but a want."),
                .init(label: "Water Bill",    icon: "drop.fill",               isNeed: true,  explanation: "Water for drinking, showering, cooking. Need."),
                .init(label: "Jordans",       icon: "figure.walk",             isNeed: false, explanation: "You already have shoes. These are a want."),
                .init(label: "Bus Pass",      icon: "bus.fill",                isNeed: true,  explanation: "Getting to work is how you earn. Need."),
                .init(label: "Concert Tix",   icon: "music.mic",               isNeed: false, explanation: "Fun. Not essential. Classic want."),
            ]))
        )
    }

    // bc_bank — Why Money Grows (3 account types)
    static func bcBank(accent: Color, worldID: String) -> ScenarioLesson {
        ScenarioLesson(
            id: "bc_bank",
            missionTitle: "MONEY WORKS",
            lessonTitle: "Why Money Grows",
            accentColor: EcilyDesign.Colors.wallStreetGreen,
            worldID: worldID,
            xpReward: 75,
            coinReward: 15,
            icon: "building.columns.fill",
            beats: [
                ScenarioBeat(
                    type: .slam,
                    headline: "THE BANK RENTS YOUR MONEY",
                    subtext: "Your $100 deposit → loaned to someone at 8%.",
                    stat: .init(value: "$100", label: "you deposit", color: EcilyDesign.Colors.wallStreetGreen),
                    duration: 2.5,
                    haptic: .heavyImpact,
                    entry: .shake
                ),
                ScenarioBeat(
                    type: .split(left: "BANK EARNS 8%", right: "YOU GET 0.5%",
                                 leftColor: EcilyDesign.Colors.error,
                                 rightColor: EcilyDesign.Colors.wallStreetGreen),
                    headline: "YOUR CUT: $0.50 PER YEAR",
                    subtext: "They pocket $7.50. You get fifty cents.",
                    stat: nil,
                    duration: 2.8,
                    haptic: .collision,
                    entry: .vignette
                ),
                ScenarioBeat(
                    type: .split(left: "HYSA: 5%", right: "INVESTED: 7%",
                                 leftColor: EcilyDesign.Colors.xpBlue,
                                 rightColor: EcilyDesign.Colors.gold),
                    headline: "HYSA PASSES MORE BACK TO YOU",
                    subtext: "$100 → Regular: $105. HYSA: $163. Invested: $197.",
                    stat: nil,
                    duration: 3.0,
                    haptic: .none,
                    entry: .normal
                ),
                ScenarioBeat(
                    type: .reveal,
                    headline: "WHERE IT LIVES MATTERS",
                    subtext: nil,
                    stat: .init(value: "$92", label: "difference per $100 over 10yr", color: EcilyDesign.Colors.gold),
                    duration: 2.5,
                    haptic: .success,
                    entry: .flash
                ),
            ],
            challenge: .moneyRace(MoneyRaceChallenge(
                startAmount: 500,
                totalYears: 10,
                accounts: [
                    MoneyRaceChallenge.Account(
                        name: "Regular Savings",
                        sublabel: "Big Bank • 0.5% APY",
                        annualRate: 0.005,
                        color: EcilyDesign.Colors.error,
                        isCorrect: false
                    ),
                    MoneyRaceChallenge.Account(
                        name: "High-Yield Savings",
                        sublabel: "Online Bank • 5% APY • FDIC",
                        annualRate: 0.05,
                        color: EcilyDesign.Colors.wallStreetGreen,
                        isCorrect: true
                    ),
                    MoneyRaceChallenge.Account(
                        name: "Invested",
                        sublabel: "Index Fund • 7% avg return",
                        annualRate: 0.07,
                        color: EcilyDesign.Colors.gold,
                        isCorrect: false
                    ),
                ],
                quizPrompt: "Your $500 emergency fund needs to be safe AND grow. Where does it go?"
            ))
        )
    }

    // bc_grocery — Opportunity Cost
    static func bcGrocery(accent: Color, worldID: String) -> ScenarioLesson {
        ScenarioLesson(
            id: "bc_grocery",
            missionTitle: "THE HIDDEN PRICE",
            lessonTitle: "Opportunity Cost",
            accentColor: EcilyDesign.Colors.xpBlue,
            worldID: worldID,
            xpReward: 80,
            coinReward: 16,
            icon: "arrow.triangle.branch",
            beats: [
                // Beat 1 — Set the scene: you made a choice
                ScenarioBeat(
                    type: .slam,
                    headline: "YOU SPENT $150 ON KICKS.",
                    subtext: "Fair. Your money. Your call.",
                    stat: .init(value: "$150", label: "spent", color: EcilyDesign.Colors.gold),
                    duration: 2.2,
                    haptic: .heavyImpact,
                    entry: .shake
                ),
                // Beat 2 — Show what that $150 could have been
                ScenarioBeat(
                    type: .alert,
                    headline: "BUT THAT $150 HAD ANOTHER LIFE.",
                    subtext: "Invested for 10 years: $295.",
                    stat: .init(value: "$295", label: "what you gave up", color: EcilyDesign.Colors.wallStreetGreen),
                    duration: 2.5,
                    haptic: .collision,
                    entry: .flash
                ),
                // Beat 3 — Name the concept
                ScenarioBeat(
                    type: .reveal,
                    headline: "THAT'S OPPORTUNITY COST.",
                    subtext: "The value of the best thing you didn't choose.",
                    stat: .init(value: "OC", label: "opportunity cost", color: EcilyDesign.Colors.xpBlue),
                    duration: 2.8,
                    haptic: .success,
                    entry: .vignette
                ),
                // Beat 4 — Make it stick: every dollar has a hidden price
                ScenarioBeat(
                    type: .split(left: "WHAT YOU GOT",
                                 right: "WHAT YOU GAVE UP",
                                 leftColor: EcilyDesign.Colors.error,
                                 rightColor: EcilyDesign.Colors.wallStreetGreen),
                    headline: "EVERY PURCHASE. BOTH SIDES.",
                    subtext: "Most people only see the left.",
                    stat: nil,
                    duration: 2.5,
                    haptic: .none,
                    entry: .normal
                ),
            ],
            decision: ScenarioDecision(
                prompt: "Jordan spends $200 on a gaming controller. What's the opportunity cost?",
                urgency: .open,
                optionA: ScenarioOption(
                    icon: "dollarsign.circle.fill",
                    label: "The $200 itself",
                    sublabel: "That's just what it cost",
                    isCorrect: false,
                    consequence: ScenarioConsequence(
                        type: .learn,
                        headline: "NOT QUITE.",
                        bodyText: "The $200 is the price. Opportunity cost is what that $200 could have become — the best thing you gave up by choosing this. That controller might have been $400 invested in 8 years.",
                        xpGain: 20
                    )
                ),
                optionB: ScenarioOption(
                    icon: "arrow.up.right.circle.fill",
                    label: "The best alternative",
                    sublabel: "What $200 could have been",
                    isCorrect: true,
                    consequence: ScenarioConsequence(
                        type: .win,
                        headline: "EXACTLY.",
                        bodyText: "Opportunity cost isn't the price tag — it's the best thing you gave up. $200 could have been a month of rent, or $400 invested in 8 years. Every purchase has a hidden price. Most people never see it. You do now.",
                        xpGain: 80
                    )
                )
            )
        )
    }

    // bc_jobcenter — Income & Taxes
    static func bcJobCenter(accent: Color, worldID: String) -> ScenarioLesson {
        ScenarioLesson(
            id: "bc_jobcenter",
            missionTitle: "FIRST PAYCHECK",
            lessonTitle: "Where Your Money Goes",
            accentColor: EcilyDesign.Colors.wallStreetGreen,
            worldID: worldID,
            xpReward: 85,
            coinReward: 17,
            icon: "briefcase.fill",
            beats: [
                ScenarioBeat(
                    type: .slam,
                    headline: "OFFER: $15/HR",
                    subtext: "40 hours a week. Let's go.",
                    stat: .init(value: "$600", label: "per week gross", color: EcilyDesign.Colors.gold),
                    duration: 2.2,
                    haptic: .heavyImpact,
                    entry: .shake
                ),
                ScenarioBeat(
                    type: .counter(from: 600, to: 490, prefix: "$", suffix: ""),
                    headline: "TAXES TOOK $110",
                    subtext: "Gone before you touch it.",
                    stat: nil,
                    duration: 2.5,
                    haptic: .collision,
                    entry: .flash
                ),
                ScenarioBeat(
                    type: .split(left: "GROSS $600", right: "NET $490",
                                 leftColor: EcilyDesign.Colors.error,
                                 rightColor: EcilyDesign.Colors.wallStreetGreen),
                    headline: "KNOW THE DIFFERENCE",
                    subtext: "Budget from net. Never gross.",
                    stat: nil,
                    duration: 2.5,
                    haptic: .none,
                    entry: .normal
                ),
                ScenarioBeat(
                    type: .alert,
                    headline: "FILE YOUR W-4",
                    subtext: "Or owe a surprise bill later.",
                    stat: nil,
                    duration: 2.2,
                    haptic: .tension,
                    entry: .vignette
                ),
            ],
            challenge: .paycheckDecoder(PaycheckDecoderChallenge(
                employer: "First Job Inc.",
                grossPay: 600,
                deductions: [
                    PaycheckDecoderChallenge.Deduction(
                        name: "Federal Income Tax",
                        amount: 48,
                        explanation: "Goes to the federal government. Funds roads, defense, and national programs.",
                        color: EcilyDesign.Colors.error
                    ),
                    PaycheckDecoderChallenge.Deduction(
                        name: "State Income Tax",
                        amount: 18,
                        explanation: "Goes to your state. Funds schools and local infrastructure.",
                        color: EcilyDesign.Colors.creditPink
                    ),
                    PaycheckDecoderChallenge.Deduction(
                        name: "Social Security",
                        amount: 37,
                        explanation: "6.2% of every paycheck. Funds retirement benefits for future you.",
                        color: EcilyDesign.Colors.xpBlue
                    ),
                    PaycheckDecoderChallenge.Deduction(
                        name: "Medicare",
                        amount: 7,
                        explanation: "1.45% always. Funds health coverage for people over 65.",
                        color: EcilyDesign.Colors.periwinkle
                    ),
                ]
            ))
        )
    }

    // bc_coffeeshop — The Latte Effect
    static func bcCoffeeShop(accent: Color, worldID: String) -> ScenarioLesson {
        ScenarioLesson(
            id: "bc_coffeeshop",
            missionTitle: "SMALL HABITS",
            lessonTitle: "The Latte Effect",
            accentColor: EcilyDesign.Colors.gold,
            worldID: worldID,
            xpReward: 75,
            coinReward: 15,
            icon: "cup.and.saucer.fill",
            beats: [
                ScenarioBeat(
                    type: .slam,
                    headline: "IT'S JUST $6",
                    subtext: "One coffee. One time. Whatever.",
                    stat: .init(value: "$6", label: "per day", color: EcilyDesign.Colors.gold),
                    duration: 2.0,
                    haptic: .none,
                    entry: .normal
                ),
                ScenarioBeat(
                    type: .counter(from: 6, to: 2190, prefix: "$", suffix: ""),
                    headline: "$6 × 365 DAYS",
                    subtext: "That's what you're actually spending.",
                    stat: nil,
                    duration: 2.5,
                    haptic: .collision,
                    entry: .flash
                ),
                ScenarioBeat(
                    type: .counter(from: 2190, to: 21900, prefix: "$", suffix: ""),
                    headline: "INVESTED OVER 10 YEARS",
                    subtext: "If you'd redirected it.",
                    stat: nil,
                    duration: 2.5,
                    haptic: .success,
                    entry: .normal
                ),
                ScenarioBeat(
                    type: .split(left: "USED CAR", right: "MACBOOK PRO",
                                 leftColor: EcilyDesign.Colors.wallStreetGreen,
                                 rightColor: EcilyDesign.Colors.xpBlue),
                    headline: "$21,900 COULD BUY",
                    subtext: "Or 3 years of rent, or a real trip abroad.",
                    stat: nil,
                    duration: 2.5,
                    haptic: .none,
                    entry: .flash
                ),
                ScenarioBeat(
                    type: .reveal,
                    headline: "SMALL DAILY CHOICE. REAL MONEY.",
                    subtext: "Not in 30 years. In 10.",
                    stat: .init(value: "$21,900", label: "from one habit shift", color: EcilyDesign.Colors.gold),
                    duration: 2.5,
                    haptic: .success,
                    entry: .vignette
                ),
            ],
            challenge: .habitCalculator(HabitCalculatorChallenge(
                habitLabel: "Daily Coffee",
                habitIcon: "cup.and.saucer.fill",
                defaultDailySpend: 6,
                maxDailySpend: 20,
                quizOptions: [
                    HabitCalculatorChallenge.QuizOption(
                        label: "Daily Coffee",
                        sublabel: "$6/day × 365 days",
                        annualCost: 2190,
                        isCorrect: true
                    ),
                    HabitCalculatorChallenge.QuizOption(
                        label: "Lunch Out 2x/Week",
                        sublabel: "$15/meal × 2 × 52 weeks",
                        annualCost: 1560,
                        isCorrect: false
                    ),
                    HabitCalculatorChallenge.QuizOption(
                        label: "Streaming + Takeout",
                        sublabel: "$90/mo in subscriptions",
                        annualCost: 1080,
                        isCorrect: false
                    ),
                ]
            ))
        )
    }

    // bc_mall — Real FOMO experience (10s timer + tactic breakdown)
    static func bcMall(accent: Color, worldID: String) -> ScenarioLesson {
        ScenarioLesson(
            id: "bc_mall",
            missionTitle: "FOMO ATTACK",
            lessonTitle: "The Impulse Trap",
            accentColor: EcilyDesign.Colors.error,
            worldID: worldID,
            xpReward: 80,
            coinReward: 16,
            icon: "bag.fill",
            beats: [
                ScenarioBeat(
                    type: .alert,
                    headline: "MEMBERS ONLY DROP",
                    subtext: "Exclusive to you. 48-hour window.",
                    stat: .init(value: "NEW", label: "release just dropped", color: EcilyDesign.Colors.error),
                    duration: 1.8,
                    haptic: .heavyImpact,
                    entry: .flash
                ),
                ScenarioBeat(
                    type: .alert,
                    headline: "ONLY 3 LEFT IN YOUR SIZE",
                    subtext: "Restocking: Unknown.",
                    stat: .init(value: "3", label: "remaining", color: EcilyDesign.Colors.error),
                    duration: 2.0,
                    haptic: .collision,
                    entry: .shake
                ),
                ScenarioBeat(
                    type: .alert,
                    headline: "8 PEOPLE VIEWING NOW",
                    subtext: "Someone just added it to their cart.",
                    stat: nil,
                    duration: 2.0,
                    haptic: .tension,
                    entry: .vignette
                ),
                ScenarioBeat(
                    type: .slam,
                    headline: "OFFER EXPIRES IN 10 SECONDS",
                    subtext: nil,
                    stat: .init(value: "$200", label: "decide now", color: EcilyDesign.Colors.error),
                    duration: 1.5,
                    haptic: .heavyImpact,
                    entry: .shake
                ),
            ],
            challenge: .tacticSpotter(TacticSpotterChallenge(
                intro: "Brands spend billions studying psychology. Can you name their moves in under 3 seconds?",
                rounds: [
                    TacticSpotterChallenge.Round(
                        message: "⚡ ONLY 3 LEFT IN YOUR SIZE",
                        options: ["FAKE SCARCITY", "SOCIAL PROOF", "PRICE ANCHORING"],
                        correctIndex: 0,
                        explanation: "Scarcity makes your brain panic. 'Only 3 left' is often reset daily or fake entirely."
                    ),
                    TacticSpotterChallenge.Round(
                        message: "47,000 people bought this week",
                        options: ["ARTIFICIAL URGENCY", "SOCIAL PROOF", "LOSS AVERSION"],
                        correctIndex: 1,
                        explanation: "Social proof hijacks your brain: 'Everyone else is buying it, so it must be good.'"
                    ),
                    TacticSpotterChallenge.Round(
                        message: "⏰ Sale ends in 48 hours",
                        options: ["FAKE SCARCITY", "PRICE ANCHORING", "ARTIFICIAL URGENCY"],
                        correctIndex: 2,
                        explanation: "Artificial urgency forces a rushed decision. Slowing down costs them money, not you."
                    ),
                ]
            ))
        )
    }

    // bc_hospital — Emergency Fund (ER bill, fund vs credit card)
    static func bcHospital(accent: Color, worldID: String) -> ScenarioLesson {
        ScenarioLesson(
            id: "bc_hospital",
            missionTitle: "CRISIS MODE",
            lessonTitle: "Emergency Fund",
            accentColor: EcilyDesign.Colors.error,
            worldID: worldID,
            xpReward: 90,
            coinReward: 18,
            icon: "cross.fill",
            beats: [
                ScenarioBeat(
                    type: .slam,
                    headline: "TWISTED ANKLE. URGENT CARE.",
                    subtext: "Happened fast. Cost more.",
                    stat: nil,
                    duration: 2.0,
                    haptic: .collision,
                    entry: .shake
                ),
                ScenarioBeat(
                    type: .alert,
                    headline: "URGENT CARE BILL: $1,200",
                    subtext: "Due in 30 days.",
                    stat: .init(value: "$1,200", label: "unexpected, due now", color: EcilyDesign.Colors.error),
                    duration: 2.2,
                    haptic: .heavyImpact,
                    entry: .flash
                ),
                ScenarioBeat(
                    type: .split(left: "NO FUND", right: "HAS FUND",
                                 leftColor: EcilyDesign.Colors.error,
                                 rightColor: EcilyDesign.Colors.wallStreetGreen),
                    headline: "TWO DIFFERENT LIVES",
                    subtext: "Credit card debt vs zero panic.",
                    stat: nil,
                    duration: 2.5,
                    haptic: .none,
                    entry: .normal
                ),
                ScenarioBeat(
                    type: .counter(from: 1200, to: 1622, prefix: "$", suffix: ""),
                    headline: "CREDIT CARD — 2 YEARS LATER",
                    subtext: "Minimum payments at 24% APR.",
                    stat: .init(value: "+$422", label: "in interest for $1,200", color: EcilyDesign.Colors.error),
                    duration: 2.5,
                    haptic: .tension,
                    entry: .vignette
                ),
            ],
            decision: ScenarioDecision(
                prompt: "Bill's here. Do you have an emergency fund?",
                urgency: .timed(seconds: 15),
                optionA: ScenarioOption(
                    icon: "shield.fill",
                    label: "Use Emergency Fund",
                    sublabel: "Cover it, zero debt",
                    isCorrect: true,
                    consequence: ScenarioConsequence(
                        type: .win,
                        headline: "FUND DID ITS JOB.",
                        bodyText: "You paid $1,200 and walked away. Credit score intact. No panic. No debt spiral. This is what you built all season.",
                        xpGain: 90
                    )
                ),
                optionB: ScenarioOption(
                    icon: "creditcard.fill",
                    label: "Put It on Credit",
                    sublabel: "Deal with it later",
                    isCorrect: false,
                    consequence: ScenarioConsequence(
                        type: .learn,
                        headline: "$1,622 TOTAL.",
                        bodyText: "Interest turned a $1,200 bill into 24 months of payments. Emergency fund target: 3 months of expenses. Start the moment this season ends.",
                        xpGain: 25
                    )
                )
            )
        )
    }
}

// MARK: - Haptic Orchestrator

@MainActor
final class HapticOrchestrator: ObservableObject {
    private var engine: CHHapticEngine?

    init() { prepareEngine() }

    private func prepareEngine() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            try engine?.start()
            engine?.resetHandler = { [weak self] in self?.prepareEngine() }
            engine?.stoppedHandler = { _ in }
        } catch {}
    }

    func play(_ type: ScenarioBeat.BeatHapticType) {
        switch type {
        case .heavyImpact:  playHeavyImpact()
        case .collision:    playCollision()
        case .tension:      playTension()
        case .success:      playSuccess()
        case .error:        playError()
        case .none:         break
        }
    }

    private func playHeavyImpact() {
        guard engine != nil else {
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            return
        }
        let events: [CHHapticEvent] = [
            .init(eventType: .hapticTransient, parameters: [
                .init(parameterID: .hapticIntensity, value: 1.0),
                .init(parameterID: .hapticSharpness, value: 0.8)
            ], relativeTime: 0),
            .init(eventType: .hapticTransient, parameters: [
                .init(parameterID: .hapticIntensity, value: 0.6),
                .init(parameterID: .hapticSharpness, value: 0.4)
            ], relativeTime: 0.08),
            .init(eventType: .hapticTransient, parameters: [
                .init(parameterID: .hapticIntensity, value: 0.3),
                .init(parameterID: .hapticSharpness, value: 0.2)
            ], relativeTime: 0.16)
        ]
        playPattern(events)
    }

    private func playCollision() {
        guard engine != nil else {
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
            return
        }
        let events: [CHHapticEvent] = [
            .init(eventType: .hapticTransient, parameters: [
                .init(parameterID: .hapticIntensity, value: 1.0),
                .init(parameterID: .hapticSharpness, value: 1.0)
            ], relativeTime: 0),
            .init(eventType: .hapticContinuous, parameters: [
                .init(parameterID: .hapticIntensity, value: 0.4),
                .init(parameterID: .hapticSharpness, value: 0.1)
            ], relativeTime: 0.05, duration: 0.15)
        ]
        playPattern(events)
    }

    private func playTension() {
        guard engine != nil else {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            return
        }
        let events: [CHHapticEvent] = (0..<4).map { i in
            CHHapticEvent(eventType: .hapticTransient, parameters: [
                .init(parameterID: .hapticIntensity, value: Float(0.3 + Double(i) * 0.15)),
                .init(parameterID: .hapticSharpness, value: 0.5)
            ], relativeTime: Double(i) * 0.12)
        }
        playPattern(events)
    }

    private func playSuccess() {
        guard engine != nil else {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            return
        }
        let events: [CHHapticEvent] = [
            .init(eventType: .hapticTransient, parameters: [
                .init(parameterID: .hapticIntensity, value: 0.7),
                .init(parameterID: .hapticSharpness, value: 0.3)
            ], relativeTime: 0),
            .init(eventType: .hapticTransient, parameters: [
                .init(parameterID: .hapticIntensity, value: 1.0),
                .init(parameterID: .hapticSharpness, value: 0.6)
            ], relativeTime: 0.12),
            .init(eventType: .hapticTransient, parameters: [
                .init(parameterID: .hapticIntensity, value: 0.5),
                .init(parameterID: .hapticSharpness, value: 0.2)
            ], relativeTime: 0.22)
        ]
        playPattern(events)
    }

    private func playError() {
        guard engine != nil else {
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            return
        }
        let events: [CHHapticEvent] = [
            .init(eventType: .hapticTransient, parameters: [
                .init(parameterID: .hapticIntensity, value: 1.0),
                .init(parameterID: .hapticSharpness, value: 0.0)
            ], relativeTime: 0),
            .init(eventType: .hapticContinuous, parameters: [
                .init(parameterID: .hapticIntensity, value: 0.5),
                .init(parameterID: .hapticSharpness, value: 0.0)
            ], relativeTime: 0.1, duration: 0.3),
            .init(eventType: .hapticTransient, parameters: [
                .init(parameterID: .hapticIntensity, value: 0.8),
                .init(parameterID: .hapticSharpness, value: 0.0)
            ], relativeTime: 0.45)
        ]
        playPattern(events)
    }

    private func playPattern(_ events: [CHHapticEvent]) {
        guard let engine else { return }
        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {}
    }
}
