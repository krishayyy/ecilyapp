//
//  FinanceCatalog.swift
//  ecily
//
//  The finite concept set the engine draws from. Beats are authored as DATA
//  (lens + template), not screens — so concept × lens × life-state generates an
//  endless personalized path from a handful of nodes. Every number is real
//  (FinanceMath + the user's own figure).
//

import Foundation

enum Catalog {

    static let all: [ConceptDef] = [
        needsVsWants, budgetRule, emergencyFund, compoundInterest, firstInvestment, debtPayoff
    ]

    private static func d(_ v: Double) -> String { EngineFmt.dollars(v) }

    // MARK: needs vs wants

    static let needsVsWants = ConceptDef(
        id: .needsVsWants, prereqs: [],
        needNow: { _ in 0.4 },
        goals: [.stopBroke, .understand],
        lenses: [ConceptLens(id: "base", applies: { _ in true }) { s in
            EngineBeat(concept: .needsVsWants, lensID: "base",
                reason: FinanceEngine.reason(.needsVsWants, s),
                reaction: "Okay, \(s.name).",
                prompt: "Quick gut check — which one is actually a need?",
                options: ["A phone plan", "The newest iPhone", "Four streaming apps"],
                correctIndex: 0,
                revealHeadline: "A need keeps your life running.",
                revealBody: "Most 'broke' isn't about income — it's wants wearing a need costume. Spotting the difference is the whole game.")
        }]
    )

    // MARK: 50/30/20

    static let budgetRule = ConceptDef(
        id: .budgetRule, prereqs: [.needsVsWants],
        needNow: { s in (s.goal == .stopBroke || s.goal == .saveMore) ? 0.6 : 0.35 },
        goals: [.stopBroke, .saveMore],
        lenses: [ConceptLens(id: "base", applies: { _ in true }) { s in
            EngineBeat(concept: .budgetRule, lensID: "base",
                reason: FinanceEngine.reason(.budgetRule, s),
                reaction: "Here's the simplest plan that actually works.",
                prompt: "Of every $100 you get, how much should go straight to savings?",
                options: ["$5", "$20", "$50"],
                correctIndex: 1,
                revealHeadline: "50 needs · 30 wants · 20 save",
                revealBody: "On your ~\(d(s.monthly)) a month, that's about \(d(s.monthly * 0.2)) to savings — automatic, boring, and it works.")
        }]
    )

    // MARK: emergency fund

    static let emergencyFund = ConceptDef(
        id: .emergencyFund, prereqs: [],
        needNow: { s in min(1, (s.feeling == .stressed ? 0.9 : 0.4) + (s.income == .nothingSteady ? 0.15 : 0)) },
        goals: [.saveMore, .stopBroke],
        lenses: [ConceptLens(id: "base", applies: { _ in true }) { s in
            EngineBeat(concept: .emergencyFund, lensID: "base",
                reason: FinanceEngine.reason(.emergencyFund, s),
                reaction: s.feeling == .stressed ? "That money-stress? This is the fix." : "Before anything fancy — a cushion.",
                prompt: "How much should sit untouched for emergencies?",
                options: ["One week", "3 to 6 months", "A whole year"],
                correctIndex: 1,
                revealHeadline: "3–6 months of expenses",
                revealBody: "Even \(d(s.monthly * 0.2)) a month builds it. The day something breaks, you won't reach for a credit card.")
        }]
    )

    // MARK: compound interest — TWO lenses, same concept (the moat in one place)

    static let compoundInterest = ConceptDef(
        id: .compoundInterest, prereqs: [],
        needNow: { _ in 0.6 },
        goals: [.invest, .saveMore, .understand],
        lenses: [
            // Debt lens — for someone trying to pay something off.
            ConceptLens(id: "againstYou", applies: { $0.goal == .payOff }) { s in
                EngineBeat(concept: .compoundInterest, lensID: "againstYou",
                    reason: FinanceEngine.reason(.compoundInterest, s),
                    reaction: "Hey \(s.name). Here's the part nobody tells you.",
                    prompt: "Compounding grows savings. What does it do to debt?",
                    options: ["Nothing", "Piles up against you", "Shrinks it"],
                    correctIndex: 1,
                    revealHeadline: "It compounds against you.",
                    revealBody: "Every month you don't pay, interest earns interest — on what YOU owe. That's why killing high-rate debt is a guaranteed return, often better than investing.")
            },
            // Savings lens — everyone else. Uses their real number.
            ConceptLens(id: "idle", applies: { _ in true }) { s in
                let fv = FinanceMath.futureValue(monthly: s.monthly, years: 5, annualRate: 0.07)
                return EngineBeat(concept: .compoundInterest, lensID: "idle",
                    reason: FinanceEngine.reason(.compoundInterest, s),
                    reaction: "Hey \(s.name). Watch this.",
                    prompt: "Your \(d(s.monthly)) a month, if it just sits in checking — where is it in 5 years?",
                    options: ["About the same", "A little more", "A lot more"],
                    correctIndex: 2,
                    revealHeadline: "\(d(fv)) in 5 years",
                    revealBody: "Same \(d(s.monthly)) a month — but growing at ~7% instead of sitting still. That gap is compounding, working for you.")
            }
        ]
    )

    // MARK: first investment

    static let firstInvestment = ConceptDef(
        id: .firstInvestment, prereqs: [.compoundInterest],
        needNow: { s in s.goal == .invest ? 0.7 : 0.3 },
        goals: [.invest],
        lenses: [ConceptLens(id: "base", applies: { _ in true }) { s in
            EngineBeat(concept: .firstInvestment, lensID: "base",
                reason: FinanceEngine.reason(.firstInvestment, s),
                reaction: "You don't need much to start.",
                prompt: "What's the simplest first investment for most people?",
                options: ["One hot stock", "A broad index fund", "Crypto"],
                correctIndex: 1,
                revealHeadline: "One index fund = hundreds of companies",
                revealBody: "Put \(d(s.monthly * 0.2)) a month into a broad index fund and you own a slice of the whole market. Diversified, cheap, proven.")
        }]
    )

    // MARK: debt payoff

    static let debtPayoff = ConceptDef(
        id: .debtPayoff, prereqs: [],
        needNow: { s in s.goal == .payOff ? 1.0 : 0.1 },
        goals: [.payOff],
        lenses: [ConceptLens(id: "base", applies: { _ in true }) { s in
            EngineBeat(concept: .debtPayoff, lensID: "base",
                reason: FinanceEngine.reason(.debtPayoff, s),
                reaction: "Let's go get this, \(s.name).",
                prompt: "Two debts. Which do you attack first to save the most money?",
                options: ["Smallest balance", "Highest interest rate", "Whichever"],
                correctIndex: 1,
                revealHeadline: "Highest rate first — the avalanche",
                revealBody: "It costs you the least overall. The 'smallest balance first' snowball feels better and keeps you going — pick the one you'll actually finish.")
        }]
    )
}
