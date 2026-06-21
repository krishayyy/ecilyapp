//
//  DecisionLibrary+CreditCity.swift
//  ecily
//
//  Credit City `.decide` configs (cc_01…cc_10). Every config runs REAL math in
//  its `simulate` closure. Amortization, the FICO weighted-penalty model,
//  snapshot utilization, ROI spreads, revolving min-payment loops, payday
//  rollover fees, seeded fraud timelines, DTI underwriting. Never a hardcoded
//  answer constant. The learner commits a belief first, then a losable action,
//  then lives the number the math produces.
//
//  Built on the bc_01 golden-path template (DecisionLibrary+BudgetCity.swift).
//

import Foundation

func creditCityDecision(_ lessonID: String, tier: AgeGroup? = nil) -> DecisionConfig? {
    switch lessonID {
    case "cc_01": return cc01_theScoreIsThePrice()
    case "cc_02": return cc02_pickTwoLevers()
    case "cc_03": return cc03_timeTheSnapshot()
    case "cc_04": return cc04_oneBorrow()
    case "cc_05": return cc05_theMinimumTrap()
    case "cc_06": return cc06_theRollover()
    case "cc_07": return cc07_freezeVsWatch()
    case "cc_08": return cc08_aimTheDollar()
    case "cc_09": return cc09_beTheBank()
    case "cc_10": return cc10_oneSignature()
    default:      return nil
    }
}

// MARK: - Shared math helpers

/// Standard fixed-installment amortization. Monthly payment on principal `p` at
/// annual `apr`, over `n` months. Monthly compounding (r = apr/12).
private func amortizedMonthly(_ p: Double, apr: Double, months n: Double) -> Double {
    let r = apr / 12
    if r == 0 { return p / n }
    let factor = pow(1 + r, n)
    return p * r * factor / (factor - 1)
}

/// Total interest paid over the life of a fixed-installment loan.
private func amortizedTotalInterest(_ p: Double, apr: Double, months n: Double) -> Double {
    amortizedMonthly(p, apr: apr, months: n) * n - p
}

/// Real risk-based-pricing tiers (illustrative, monotonic). Higher score → lower APR.
private func aprForScore(_ score: Int) -> Double {
    switch score {
    case 760...: return 0.055   // super-prime
    case 690..<760: return 0.085 // prime
    default: return 0.14         // subprime
    }
}

// MARK: - cc_01 "The Score Is the Price" (fork)
//
// Same $14,000 used car. Pick which score + term you bring to the dealership.
// REAL amortization funds the loan at the score's APR; total interest is what
// you live with. The losable move: a 600 score stretched to 72 months feels
// affordable monthly but costs ~$4,900 more than the 760/48mo ghost. The score
// IS the price, made of interest you generated.
private func cc01_theScoreIsThePrice() -> DecisionConfig {
    let principal = 14_000.0

    // Ghost / best play: 760 score, 48-month term.
    let bestInterest = amortizedTotalInterest(principal, apr: aprForScore(760), months: 48)

    let choices = [
        Choice(id: "s760_48", label: "760 score · 48 mo", subtitle: "~5.5% APR", icon: "checkmark.seal.fill"),
        Choice(id: "s760_72", label: "760 score · 72 mo", subtitle: "~5.5% APR, stretched", icon: "seal.fill"),
        Choice(id: "s690_48", label: "690 score · 48 mo", subtitle: "~8.5% APR", icon: "creditcard.fill"),
        Choice(id: "s600_48", label: "600 score · 48 mo", subtitle: "~14% APR", icon: "exclamationmark.triangle.fill"),
        Choice(id: "s600_72", label: "600 score · 72 mo", subtitle: "~14% APR, stretched", icon: "exclamationmark.triangle.fill"),
    ]
    func params(_ id: String) -> (score: Int, months: Double) {
        switch id {
        case "s760_48": return (760, 48)
        case "s760_72": return (760, 72)
        case "s690_48": return (690, 48)
        case "s600_48": return (600, 48)
        default:        return (600, 72) // s600_72
        }
    }

    return DecisionConfig(
        lessonID: "cc_01",
        archetype: .fork,
        eyebrow: "THE SAME CAR",
        predictionPrompt: "The 760 buyer and the 600 buyer want the EXACT same $14,000 car. Over the loan, how much MORE does the 600 pay in interest?",
        predictionOptions: ["Same", "About $1,500 more", "About $5,000 more"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(choices),
        actionPrompt: "Pick the score and term you bring to the dealership. Then the loan funds. And you live with the total.",
        simulate: { action in
            guard case .pick(let c) = action else {
                return DecisionOutcome(met: false, predicted: bestInterest, actual: bestInterest,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "760 score · 48 mo",
                                       prompt: "Same car. How much more does the 600 pay?")
            }
            let p = params(c.id)
            let apr = aprForScore(p.score)
            let monthly = amortizedMonthly(principal, apr: apr, months: p.months)
            let interest = amortizedTotalInterest(principal, apr: apr, months: p.months)
            let extra = interest - bestInterest
            let met = interest <= bestInterest + 0.5    // only the 760/48 baseline "wins"
            return DecisionOutcome(
                met: met,
                predicted: bestInterest,
                actual: interest,
                feltCost: max(0, extra),
                feltCostString: met
                    ? "Best play. Your interest on the identical car is just \(EcilyFormat.currency(interest)). Monthly \(EcilyFormat.currency(monthly))."
                    : "Monthly looks fine at \(EcilyFormat.currency(monthly)). But you paid \(EcilyFormat.currency(extra)) MORE in interest than the 760/48-mo buyer, for the identical car.",
                choiceLabel: c.label,
                bestLabel: "760 score · 48 mo",
                prompt: "Same car. How much more does the 600 pay?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "The 760/48 buyer paid \(EcilyFormat.currency(bestInterest)) in interest; you paid \(EcilyFormat.currency(outcome.actual)). The score wasn't a badge. It was the price tag on every dollar you borrowed."
        },
        honestyNote: "APR-by-score tiers are illustrative risk-based-pricing bands; real rates vary by lender and market."
    )
}

// MARK: - cc_02 "Pick Two Levers" (allocate)
//
// Scarce effort budget: spend exactly 2 of 5 actions. The REAL weighted FICO
// penalty model rescores you (35% payment history, 30% utilization dominate).
// Losable move: spending effort on "open a card for mix" + "dispute a ding".
// the small levers. Nets ~+8, while clearing a late payment + dropping
// utilization was worth ~+90. Effort isn't the variable; LEVERAGE is.
private func cc02_pickTwoLevers() -> DecisionConfig {
    let baseScore = 850.0

    // Starting penalties (the messy file you're improving).
    let latePenalty = 90.0     // one 30-day-late on file (payment history, 35%)
    let utilPenalty = 110.0    // utilization at ~90% (utilization, 30%)
    let agePenalty = 18.0      // short average age
    let inquiryPenalty = 8.0   // a couple recent inquiries
    let mixPenalty = 6.0       // thin credit mix
    let startScore = baseScore - latePenalty - utilPenalty - agePenalty - inquiryPenalty - mixPenalty

    // Each action's REAL effect on the weighted penalty sum (delta to total score).
    // Note the TRAP: opening a card adds a hard inquiry + lowers average age.
    func gain(_ id: String) -> Double {
        switch id {
        case "paylate":  return latePenalty            // clears the 30-day-late → +90
        case "payutil":  return utilPenalty            // utilization 90% → <10% → +110
        case "opencard": return -8.0                   // hard inquiry + younger age → NET LOSS
        case "agehist":  return agePenalty * 0.4       // let history age a month → +~7
        case "dispute":  return 4.0                    // small ding removed → +4
        default:         return 0
        }
    }

    // Buckets carry rate=0; this allocation is binary effort, not dollars.
    let buckets = [
        Bucket(id: "paylate",  label: "Pay the late bill current", subtitle: "payment history", rate: 0, icon: "calendar.badge.exclamationmark"),
        Bucket(id: "payutil",  label: "Pay the card under 10%",    subtitle: "utilization",      rate: 0, icon: "gauge.with.dots.needle.bottom.50percent"),
        Bucket(id: "opencard", label: "Open a card for 'mix'",      subtitle: "credit mix",       rate: 0, icon: "plus.rectangle.on.rectangle"),
        Bucket(id: "agehist",  label: "Let history age",            subtitle: "age of accounts",  rate: 0, icon: "hourglass"),
        Bucket(id: "dispute",  label: "Dispute a small ding",       subtitle: "one inquiry",      rate: 0, icon: "magnifyingglass"),
    ]
    // "total" is the effort budget: 2 units, learner places 1 unit on each of two actions.
    let effortBudget = 2.0

    // Best pair = the two highest-gain actions.
    let bestGain = gain("paylate") + gain("payutil")   // 90 + 110 = 200

    return DecisionConfig(
        lessonID: "cc_02",
        archetype: .allocate,
        eyebrow: "PICK TWO LEVERS",
        predictionPrompt: "You can take 2 actions this month. Which SINGLE action moves your score the most?",
        predictionOptions: ["Pay the late bill current", "Drop utilization to 5%", "Open a card for better mix"],
        predictionAnswerIndex: 1,   // utilization (30%, +110) edges the late clear (+90)
        choiceSpace: .allocate(buckets, total: effortBudget),
        actionPrompt: "Spend your 2 effort units on exactly 2 of these. Then the real FICO model rescores you.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: bestGain, actual: 0,
                                       feltCost: bestGain, feltCostString: "", choiceLabel: "", bestLabel: "Pay it current + pay it down",
                                       prompt: "Which single action moves the score most?",
                                       actualFormat: .plain)
            }
            // A bucket is "chosen" if any effort landed on it.
            let chosen = split.filter { $0.value > 0.01 }.map { $0.key }
            let totalGain = chosen.reduce(0.0) { $0 + gain($1) }
            let finalScore = startScore + totalGain
            let bestFinal = startScore + bestGain
            let lostPoints = bestFinal - finalScore
            let met = lostPoints <= 0.5
            let chosenLabels = chosen.compactMap { id in buckets.first(where: { $0.id == id })?.label }.joined(separator: " + ")
            return DecisionOutcome(
                met: met,
                predicted: bestFinal,
                actual: finalScore,
                feltCost: max(0, lostPoints),
                feltCostString: met
                    ? "You pulled the two heavy levers. Your score jumped \(Int(totalGain.rounded())) points to \(Int(finalScore.rounded()))."
                    : "Same effort, +\(Int(totalGain.rounded())) points to \(Int(finalScore.rounded())). The pair you skipped (pay it current + pay it down) was worth +\(Int(bestGain.rounded())). You left \(Int(lostPoints.rounded())) points on the table.",
                choiceLabel: chosenLabels.isEmpty ? "no levers" : chosenLabels,
                bestLabel: "Pay it current + pay it down",
                prompt: "Which single action moves the score most?",
                actualString: "\(Int(finalScore.rounded()))",
                actualFormat: .plain
            )
        },
        teach: { outcome in
            "Payment history (35%) and utilization (30%) dwarf the rest. Opening a card for 'mix' actually LOSES points short-term. Effort wasn't the variable. Leverage was."
        },
        honestyNote: "FICO weights are federal; exact point swings are modeled illustrative tiers, not your literal future score."
    )
}

// MARK: - cc_03 "Time the Snapshot" (dial)
//
// $300 limit, you genuinely spent $270 (90%). Dial how much you pay BEFORE the
// statement closes (timing the reported snapshot). REAL piecewise utilization →
// penalty + a history-length bonus. Losable move: pay $0 before the statement
// ("I pay it off eventually") → reports 90% → ~−110, vs paying $250 early →
// reports 7% → ~0. Same total paid, ~80 points lost to free timing.
private func cc03_timeTheSnapshot() -> DecisionConfig {
    let limit = 300.0
    let spend = 270.0
    let baseScore = 720.0
    let historyBonusMonthsSince16 = 24.0  // ghost started at 16: 24 months of history

    // Piecewise utilization penalty (reported snapshot drives it).
    func utilPenalty(_ util: Double) -> Double {
        switch util {
        case ..<0.10: return 0
        case ..<0.30: return 15
        case ..<0.50: return 45
        case ..<0.75: return 80
        default:      return 110   // 75%+ snapshot
        }
    }
    // Ghost / best play: pay $250 before the statement (same thin file the
    // learner has, so the dial is graded against a score the learner can match).
    let bestReportedUtil = (spend - 250.0) / limit
    let bestScore = baseScore - utilPenalty(bestReportedUtil)
    _ = historyBonusMonthsSince16  // history-length is a separate lever, not graded here

    return DecisionConfig(
        lessonID: "cc_03",
        archetype: .dial,
        eyebrow: "TIME THE SNAPSHOT",
        predictionPrompt: "You'll pay the whole $270 off either way. Does it matter WHETHER you pay $250 before the statement closes or after?",
        predictionOptions: ["No difference", "Worth a few points", "Worth 80+ points"],
        predictionAnswerIndex: 2,
        choiceSpace: .dial(range: 0...270, step: 10, initial: 0, format: .dollars),
        actionPrompt: "Slide how much of the $270 you pay BEFORE the statement closes. Then the snapshot is taken and scored.",
        simulate: { action in
            guard case .value(let paidBefore) = action else {
                return DecisionOutcome(met: false, predicted: bestScore, actual: baseScore,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Pay $250 before the statement closes",
                                       prompt: "Pay before or after the statement?", actualFormat: .plain)
            }
            // The dial only times the snapshot; history length is fixed for everyone here,
            // so the learner's score is graded against the exact same formula as bestScore
            // (no history term on either side). The dial alone can fully match the ghost.
            let reportedUtil = max(0, (spend - paidBefore) / limit)
            let score = baseScore - utilPenalty(reportedUtil)
            let lost = bestScore - score
            // Met only if they got utilization under 10% AND essentially matched the ghost.
            let met = lost <= 5.0
            return DecisionOutcome(
                met: met,
                predicted: bestScore,
                actual: score,
                feltCost: max(0, lost),
                feltCostString: met
                    ? "You paid \(EcilyFormat.currency(paidBefore)) early. The snapshot reports \(EcilyFormat.percentage(reportedUtil, decimals: 0)) utilization. Score \(Int(score.rounded()))."
                    : "Snapshot reports \(EcilyFormat.percentage(reportedUtil, decimals: 0)) utilization. Same total paid, but the teen who paid $250 before the statement scores \(Int(lost.rounded())) points higher. For free.",
                choiceLabel: "paid \(EcilyFormat.currency(paidBefore)) before statement",
                bestLabel: "Pay $250 before the statement closes",
                prompt: "Pay before or after the statement?",
                actualString: "\(Int(score.rounded()))",
                actualFormat: .plain
            )
        },
        teach: { outcome in
            "Your score is a photo taken on one day. Paying $250 a few days earlier dropped the reported snapshot from 90% to 7%. Worth ~80 points the dial proved. Same total paid, free."
        },
        honestyNote: "Utilization→point bands are modeled illustrative tiers; FICO is a snapshot of statement-date balances (federal)."
    )
}

// MARK: - cc_04 "One Borrow" (allocate)
//
// One $8,000 borrow this year. Split across school (6%), car (9%), credit card
// (24%). REAL math: each slice's 5-yr net = grown return − amortized repayment.
// Losable move: load the 24% card. It earns $0 and compounds cost into a
// NEGATIVE net slice, while the underfunded 6% school slice would have grown.
// "Good vs bad" is the sign on a number you computed, not the rate label.
private func cc04_oneBorrow() -> DecisionConfig {
    let pot = 8_000.0
    let years = 5.0
    let months = years * 12

    // Per-option: borrow APR and the annual RETURN the borrowed dollar earns.
    // school: education ROI as wage lift; car: enables income (modeled return);
    // card: clothes/trips depreciate → 0 return.
    func apr(_ id: String) -> Double { id == "school" ? 0.06 : id == "car" ? 0.09 : 0.24 }
    func annualReturn(_ id: String) -> Double { id == "school" ? 0.09 : id == "car" ? 0.07 : 0.0 }

    // 5-year net worth contribution of a single slice.
    func sliceNet(_ id: String, amount: Double) -> Double {
        guard amount > 0 else { return 0 }
        let grown = amount * pow(1 + annualReturn(id), years)            // what it becomes
        let repaid = amortizedMonthly(amount, apr: apr(id), months: months) * months // what you pay back
        return grown - repaid
    }

    let buckets = [
        Bucket(id: "school", label: "Community-college credits", subtitle: "6% loan · lifts your wage path", rate: 0.06, icon: "graduationcap.fill"),
        Bucket(id: "car",    label: "Used car to reach a job",   subtitle: "9% loan · unlocks income",       rate: 0.09, icon: "car.fill"),
        Bucket(id: "card",   label: "Maxed card for clothes/trips", subtitle: "24% card · earns nothing",     rate: 0.24, icon: "creditcard.fill"),
    ]

    // Best play: all $8k into the highest positive-spread slice (school).
    let bestNet = sliceNet("school", amount: pot)

    return DecisionConfig(
        lessonID: "cc_04",
        archetype: .allocate,
        eyebrow: "ONE BORROW",
        predictionPrompt: "You can borrow $8,000 once. Which single dollar GROWS your net worth, and which one shrinks it?",
        predictionOptions: ["The 6% school loan grows it", "The 9% car loan grows it most", "The 24% card grows it"],
        predictionAnswerIndex: 0,
        choiceSpace: .allocate(buckets, total: pot),
        actionPrompt: "Split your one $8,000 borrow across the three. Then each dollar runs 5 years. And is graded by its NET, not its rate.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: bestNet, actual: 0,
                                       feltCost: bestNet, feltCostString: "", choiceLabel: "", bestLabel: "All into the 6% school loan",
                                       prompt: "Which borrowed dollar grows you?")
            }
            var net = 0.0
            for (id, amount) in split { net += sliceNet(id, amount: amount) }
            let cardSlice = split["card"] ?? 0
            let lost = bestNet - net
            let met = lost <= 1.0
            let dominant = split.max(by: { $0.value < $1.value })?.key ?? "school"
            let dominantLabel = buckets.first(where: { $0.id == dominant })?.label ?? "the split"
            return DecisionOutcome(
                met: met,
                predicted: bestNet,
                actual: net,
                feltCost: max(0, lost),
                feltCostString: met
                    ? "Every dollar went where it earns more than it costs. 5 years out your $8k borrow is worth \(EcilyFormat.currency(net)) of net worth."
                    : (cardSlice > 0
                        ? "The \(EcilyFormat.currency(cardSlice)) on the 24% card earned $0 and compounded cost into the red. Net 5-yr worth is \(EcilyFormat.currency(net)). \(EcilyFormat.currency(lost)) below borrowing it all for school."
                        : "Net 5-yr worth is \(EcilyFormat.currency(net)). \(EcilyFormat.currency(lost)) below the all-school play."),
                choiceLabel: "mostly \(dominantLabel)",
                bestLabel: "All into the 6% school loan",
                prompt: "Which borrowed dollar grows you?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "The 24% card isn't bad because 24 is big. It's bad because nothing it bought EARNS. Good vs bad debt is the SPREAD: return minus cost, ending green or red."
        },
        honestyNote: "Returns are modeled (education ~9%/yr wage lift, car ~7% income unlock, card 0%). Real ROI varies a lot."
    )
}

// MARK: - cc_05 "The Minimum Trap" (fork)
//
// $1,000 on a 24% card. Pick a payment STRATEGY. REAL revolving month-by-month
// loop (interest = balance·apr/12; min = max($25, 3%·balance), and at this balance
// 3% = $30 > the $25 floor so the percent term really does SHRINK as the balance
// drops). Losable move: "minimum" feels responsible but takes ~6.1 years and
// ~$867 interest. You nearly pay for the spree twice. Vs $340/mo done in 4.
private func cc05_theMinimumTrap() -> DecisionConfig {
    let startBalance = 1_000.0
    let apr = 0.24

    // Run the revolving card to payoff under a payment rule. Returns (months, totalInterest).
    func runCard(payment rule: (Double) -> Double) -> (months: Int, interest: Double) {
        var balance = startBalance
        var totalInterest = 0.0
        var months = 0
        while balance > 0.005 && months < 600 {
            let interest = balance * (apr / 12)
            totalInterest += interest
            balance += interest
            var pay = rule(balance)
            if pay > balance { pay = balance }     // last payment
            balance -= pay
            months += 1
        }
        return (months, totalInterest)
    }

    let choices = [
        Choice(id: "minimum",   label: "Pay the minimum", subtitle: "greater of $25 or 3% of balance", icon: "tortoise.fill"),
        Choice(id: "flat50",    label: "Flat $50/mo",     subtitle: "a steady chunk",                   icon: "hare.fill"),
        Choice(id: "aggressive", label: "$340/mo",         subtitle: "gone in ~3 months",                icon: "bolt.fill"),
    ]
    func rule(_ id: String) -> (Double) -> Double {
        switch id {
        case "minimum":    return { bal in max(25, 0.03 * bal) }
        case "flat50":     return { _ in 50 }
        default:           return { _ in 340 }   // aggressive
        }
    }

    let best = runCard(payment: rule("aggressive"))

    return DecisionConfig(
        lessonID: "cc_05",
        archetype: .fork,
        eyebrow: "THE MINIMUM TRAP",
        predictionPrompt: "On $1,000 at 24%, paying the MINIMUM every month, how long until it's gone?",
        predictionOptions: ["About 5 months", "About 1.5 years", "About 5 years"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(choices),
        actionPrompt: "Pick your payment strategy. The real revolving card runs your balance to zero. And clocks it.",
        simulate: { action in
            guard case .pick(let c) = action else {
                return DecisionOutcome(met: false, predicted: best.interest, actual: best.interest,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "$340/mo",
                                       prompt: "Minimum payment. How long?")
            }
            let result = runCard(payment: rule(c.id))
            let extra = result.interest - best.interest
            let met = result.interest <= best.interest + 0.5
            let years = Double(result.months) / 12
            let timeStr = result.months <= 12
                ? "\(result.months) months"
                : String(format: "%.1f years", years)
            return DecisionOutcome(
                met: met,
                predicted: best.interest,
                actual: result.interest,
                feltCost: max(0, extra),
                feltCostString: met
                    ? "Debt-free in \(timeStr) for just \(EcilyFormat.currency(result.interest)) interest. You barely fed the bank."
                    : "It feels responsible, but it took \(timeStr) and \(EcilyFormat.currency(result.interest)) in interest. \(EcilyFormat.currency(extra)) more than the $340/mo plan. You nearly paid for the spree twice.",
                choiceLabel: c.label,
                bestLabel: "$340/mo",
                prompt: "Minimum payment. How long?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "The percent-of-balance minimum SHRINKS as the balance drops, so the bar barely moves. 'I'm paying it' and 'I'm paying it forever' are not the same thing."
        },
        honestyNote: "Modeled at 24% APR with a 3%/$25 minimum. Real card minimums and APRs vary by issuer."
    )
}

// MARK: - cc_06 "The Rollover" (dial)
//
// $300 emergency. The payday loan charges a flat $45 fee every 2 weeks; the
// principal NEVER moves on a rollover. Dial how many times you roll it over.
// REAL math: feesPaid = 45 · rollovers, principal stays $300, effective APR ≈
// 391%. The PAL ghost (28% APR) costs ~$4. Losable move: a "small fee" you roll
// for months blows past the loan itself while you still owe the full $300.
private func cc06_theRollover() -> DecisionConfig {
    let principal = 300.0
    let feePerPeriod = 45.0
    let periodsPerYear = 365.0 / 14.0
    let effectiveAPR = (feePerPeriod / principal) * periodsPerYear   // ≈ 3.91 → 391%

    // PAL ghost: $300 at 28% APR, repaid over ~1 month → tiny interest.
    let palMonthly = amortizedMonthly(principal, apr: 0.28, months: 1)
    let palInterest = palMonthly * 1 - principal                      // ~$7 over a month

    // Best play = 0 rollovers (or take the PAL): essentially repay immediately.
    let bestFees = 0.0

    return DecisionConfig(
        lessonID: "cc_06",
        archetype: .dial,
        eyebrow: "THE ROLLOVER",
        predictionPrompt: "A payday loan charges $45 to borrow $300 for two weeks. As an ANNUAL interest rate, that's about:",
        predictionOptions: ["15%", "90%", "391%"],
        predictionAnswerIndex: 2,
        choiceSpace: .dial(range: 0...13, step: 1, initial: 0, format: .plain),
        actionPrompt: "You still don't have $300 in two weeks. Dial how many times you roll the payday loan over. Each roll: $45, principal frozen.",
        simulate: { action in
            guard case .value(let rolloversRaw) = action else {
                return DecisionOutcome(met: false, predicted: bestFees, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Credit-union PAL (28%)",
                                       prompt: "Payday $45/2wk. What annual rate?")
            }
            let rollovers = max(0, rolloversRaw.rounded())
            let feesPaid = feePerPeriod * rollovers
            // After rolling, you STILL owe the full $300 principal.
            let totalOut = feesPaid + (rollovers > 0 ? principal : 0)
            let extra = feesPaid - palInterest
            let met = rollovers <= 0.5    // only NOT rolling (paying on time / taking PAL) wins
            let weeks = Int(rollovers * 2)
            return DecisionOutcome(
                met: met,
                predicted: palInterest,
                actual: feesPaid,
                feltCost: max(0, extra),
                feltCostString: met
                    ? "You didn't roll. A credit-union PAL would've cost about \(EcilyFormat.currency(palInterest)) total. The trap never sprung."
                    : "After \(weeks) weeks you've paid \(EcilyFormat.currency(feesPaid)) in 'small fees' and STILL owe the full $300. The PAL ghost paid ~\(EcilyFormat.currency(palInterest)). That's \(EcilyFormat.currency(extra)) lost to a 391% rate.",
                choiceLabel: "\(Int(rollovers)) rollovers",
                bestLabel: "Credit-union PAL (28%)",
                prompt: "Payday $45/2wk. What annual rate?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "A $45 fee on $300 for two weeks is \(String(format: "%.0f%%", effectiveAPR * 100)) annualized. The principal never shrinks on a rollover. That frozen $300 is what 391% actually feels like."
        },
        honestyNote: "Payday loans are state-regulated. Some states cap or ban them. The 391% figure is the standard $45/$300/14-day example."
    )
}

// MARK: - cc_07 "Freeze vs Watch" (fork)
//
// Your SSN leaked. Pick your response. A SEEDED (deterministic, fair) discrete
// risk model opens fraud accounts through any bureau NOT frozen each round;
// monitoring DETECTS but doesn't PREVENT (p unchanged). Losable move:
// "wait and watch" or freeze only one bureau → accounts open through the open
// doors → score + cleanup cost. Freezing all three in round 1 takes zero hits.
private func cc07_freezeVsWatch() -> DecisionConfig {
    let rounds = 4
    let bureaus = 3
    let scoreHitPerFraud = 70.0     // each fraudulent account trashes the score
    let cleanupPerFraud = 220.0     // ~200 hours / $ to unwind, modeled as cost

    // Seeded per (bureau, round) "thief acts" outcome. Deterministic & replayable,
    // never slot-machine RNG. With this seed the thief fires on most open rounds.
    func thiefActs(bureau b: Int, round r: Int) -> Bool {
        // Deterministic hash → fires when the mixed value is even-ish. Tuned so an
        // un-frozen bureau gets hit on rounds 1..3 (≈ p 0.5+, attributable to choice).
        let h = (b &* 31 &+ r &* 17 &+ 7) % 4
        return h != 0
    }

    let choices = [
        Choice(id: "freezeall",  label: "Freeze all 3 bureaus now", subtitle: "every door shut, round 1", icon: "lock.fill"),
        Choice(id: "freezeone",  label: "Freeze just one bureau",   subtitle: "'probably enough'",         icon: "lock.open.fill"),
        Choice(id: "fraudalert", label: "Set a fraud alert only",   subtitle: "asks lenders to verify",    icon: "bell.badge.fill"),
        Choice(id: "monitor",    label: "Wait and watch / monitor", subtitle: "detects, doesn't prevent",  icon: "eye.fill"),
    ]
    // How many bureaus stay OPEN under each choice (frozen bureaus → p=0).
    func openBureaus(_ id: String) -> Int {
        switch id {
        case "freezeall": return 0
        case "freezeone": return bureaus - 1   // 2 still open
        default:          return bureaus       // alert & monitor prevent nothing
        }
    }

    // Best play (freeze all): zero fraud.
    let bestFraud = 0

    return DecisionConfig(
        lessonID: "cc_07",
        archetype: .fork,
        eyebrow: "THE CLOCK IS RUNNING",
        predictionPrompt: "Your SSN leaked. What actually STOPS a thief from opening new accounts in your name?",
        predictionOptions: ["Checking your report weekly", "Setting a fraud alert", "Freezing all three bureaus"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(choices),
        actionPrompt: "Pick your response. The timeline runs 4 rounds. The thief acts on every door you left open.",
        simulate: { action in
            guard case .pick(let c) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Freeze all 3 bureaus now",
                                       prompt: "What stops a thief. Monitor or freeze?", actualFormat: .dollars)
            }
            let open = openBureaus(c.id)
            // Count seeded fraud accounts through the bureaus still open, over the rounds.
            var fraudAccounts = 0
            for b in 0..<open {
                for r in 1...rounds where thiefActs(bureau: b, round: r) {
                    fraudAccounts += 1
                }
            }
            let cleanupCost = Double(fraudAccounts) * cleanupPerFraud
            let scoreDamage = Double(fraudAccounts) * scoreHitPerFraud
            let met = fraudAccounts <= bestFraud
            return DecisionOutcome(
                met: met,
                predicted: 0,
                actual: cleanupCost,
                feltCost: cleanupCost,
                feltCostString: met
                    ? "Every door shut in round 1. Zero fraudulent accounts opened. The thief found nothing."
                    : "\(fraudAccounts) fraudulent account\(fraudAccounts == 1 ? "" : "s") opened through the door\(open == 1 ? "" : "s") you left open. About \(EcilyFormat.currency(cleanupCost)) and \(Int(scoreDamage.rounded())) score points to unwind. Monitoring watched it happen.",
                choiceLabel: c.label,
                bestLabel: "Freeze all 3 bureaus now",
                prompt: "What stops a thief. Monitor or freeze?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Monitoring tells you it happened; freezing PREVENTS it. A partial freeze is still an open door, and the days you spent 'watching' were days the door stayed open."
        },
        honestyNote: "Fraud outcomes are seeded/deterministic so the result is attributable to your choice, not luck. Freezes are federally free at all three bureaus."
    )
}

// MARK: - cc_08 "Aim the Dollar" (allocate)
//
// 3 debts (store 26%/$300, card 22%/$2,000, car 7%/$9,000), fixed extra $150/mo.
// Aim the extra dollar across them. REAL month-by-month multi-debt waterfall:
// each debt accrues balance·rate/12, minimums paid, your extra applied per your
// split, rolls into the next when one clears. Losable move: aim it at the
// $9,000 CAR ("knock the scary one") or SPLIT evenly ("be fair"). Both lose to
// avalanche (highest rate first) by real months and dollars.
private func cc08_aimTheDollar() -> DecisionConfig {
    struct Debt { let id: String; let rate: Double; var balance: Double; let minRate: Double }
    let extra = 150.0

    func freshDebts() -> [Debt] {
        [
            Debt(id: "store", rate: 0.26, balance: 300,   minRate: 0.03),
            Debt(id: "card",  rate: 0.22, balance: 2_000, minRate: 0.03),
            Debt(id: "car",   rate: 0.07, balance: 9_000, minRate: 0.015),
        ]
    }

    // Run the waterfall. `targetSplit` is the fraction of `extra` aimed at each id.
    // When a debt clears, its share AND its minimum roll into the remaining debts
    // by the same target preference. Returns (months, totalInterest).
    func runPayoff(targetSplit: [String: Double]) -> (months: Int, interest: Double) {
        var debts = freshDebts()
        var totalInterest = 0.0
        var months = 0
        while debts.contains(where: { $0.balance > 0.005 }) && months < 1200 {
            // 1) accrue interest
            for i in debts.indices where debts[i].balance > 0 {
                let interest = debts[i].balance * (debts[i].rate / 12)
                totalInterest += interest
                debts[i].balance += interest
            }
            // 2) pay minimums
            var pool = extra
            for i in debts.indices where debts[i].balance > 0 {
                var minPay = max(25, debts[i].balance * debts[i].minRate)
                if minPay > debts[i].balance { minPay = debts[i].balance }
                debts[i].balance -= minPay
            }
            // 3) apply the learner-aimed extra by target weights (waterfall onto open debts)
            let openIDs = debts.filter { $0.balance > 0 }.map { $0.id }
            let weightSum = openIDs.reduce(0.0) { $0 + (targetSplit[$1] ?? 0) }
            for id in openIDs {
                guard pool > 0 else { break }
                let w = weightSum > 0 ? (targetSplit[id] ?? 0) / weightSum
                                      : 1.0 / Double(openIDs.count)   // no target → spread
                if let i = debts.firstIndex(where: { $0.id == id }) {
                    var pay = pool * w
                    if pay > debts[i].balance { pay = debts[i].balance }
                    debts[i].balance -= pay
                    pool -= pay
                }
            }
            // leftover extra (a debt cleared mid-month) cascades to highest-rate open debt
            if pool > 0.005 {
                let order = debts.indices.filter { debts[$0].balance > 0 }
                    .sorted { debts[$0].rate > debts[$1].rate }
                for i in order {
                    guard pool > 0 else { break }
                    var pay = pool
                    if pay > debts[i].balance { pay = debts[i].balance }
                    debts[i].balance -= pay
                    pool -= pay
                }
            }
            months += 1
        }
        return (months, totalInterest)
    }

    // The graded baseline is the model's TRUE minimum-interest run, not an assumed
    // ordering. On these balances the $300 store card clears off its minimum almost
    // immediately, so the extra dollar does the most work on the $2,000 / 22% card,
    // where the big balance is compounding. Search the single-target plans and take
    // the cheapest so we never grade against a baseline a learner can beat.
    let baselineCandidates: [(id: String, split: [String: Double])] = [
        ("store", ["store": 1, "card": 0, "car": 0]),
        ("card",  ["store": 0, "card": 1, "car": 0]),
        ("car",   ["store": 0, "card": 0, "car": 1]),
    ]
    let bestPlan = baselineCandidates
        .map { (id: $0.id, run: runPayoff(targetSplit: $0.split)) }
        .min { $0.run.interest < $1.run.interest }!
    let avalanche = bestPlan.run   // true minimum-interest run (the 22% card here)
    let bestTargetID = bestPlan.id // which single debt the optimum aims at

    let buckets = [
        Bucket(id: "store", label: "Store card · 26%", subtitle: "$300 balance",   rate: 0.26, icon: "bag.fill"),
        Bucket(id: "card",  label: "Credit card · 22%", subtitle: "$2,000 balance", rate: 0.22, icon: "creditcard.fill"),
        Bucket(id: "car",   label: "Car loan · 7%",     subtitle: "$9,000 balance", rate: 0.07, icon: "car.fill"),
    ]

    // The winning move, derived from the computed optimum (the 22% card on these
    // balances), never an assumed label.
    let bestLabel: String = {
        switch bestTargetID {
        case "store": return "All at the 26% store card"
        case "car":   return "All at the 7% car loan"
        default:      return "All at the 22% credit card"
        }
    }()

    return DecisionConfig(
        lessonID: "cc_08",
        archetype: .allocate,
        eyebrow: "AIM THE DOLLAR",
        predictionPrompt: "You have an extra $150/mo. The tiny $300 store card clears off its minimum fast either way. Where does the extra dollar save you the MOST interest?",
        predictionOptions: ["The $2,000 card at 22%", "Split evenly across all three", "Aim it at the biggest (car)"],
        predictionAnswerIndex: 0,
        choiceSpace: .allocate(buckets, total: extra),
        actionPrompt: "Aim your extra $150/mo across the three debts. The real waterfall runs them all to zero. And races your plan against the cheapest possible run.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: avalanche.interest, actual: avalanche.interest,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: bestLabel,
                                       prompt: "Where does the extra dollar save the most?")
            }
            let result = runPayoff(targetSplit: split)
            let extraInterest = result.interest - avalanche.interest
            // A costlier plan can still finish a month sooner (e.g. all-to-car),
            // so clamp the displayed month gap to never read "-1 months worse".
            let extraMonths = max(0, result.months - avalanche.months)
            let met = result.interest <= avalanche.interest + 1.0
            let dominant = split.max(by: { $0.value < $1.value })?.key ?? "store"
            let dominantLabel = buckets.first(where: { $0.id == dominant })?.label ?? "your split"
            let nonZero = split.filter { $0.value > 0.01 }.count
            let splitEvenish = nonZero >= 3
            // Only mention the month gap when this plan really is slower; a costlier
            // plan that finishes a touch sooner should lead with the dollar cost alone.
            let monthGapPhrase = extraMonths > 0 ? " and \(extraMonths) month\(extraMonths == 1 ? "" : "s")" : ""
            return DecisionOutcome(
                met: met,
                predicted: avalanche.interest,
                actual: result.interest,
                feltCost: max(0, extraInterest),
                feltCostString: met
                    ? "You aimed at the balance that costs the most interest. Debt-free in \(result.months) months for \(EcilyFormat.currency(result.interest)) interest. The optimal run."
                    : (splitEvenish
                        ? "Splitting it 'fairly' fought every fire weakly: \(result.months) months and \(EcilyFormat.currency(result.interest)) interest. \(EcilyFormat.currency(extraInterest))\(monthGapPhrase) worse than the best aim."
                        : "Aiming at \(dominantLabel) let the bigger high-rate balance keep compounding: \(result.months) months, \(EcilyFormat.currency(result.interest)) interest. \(EcilyFormat.currency(extraInterest))\(monthGapPhrase) worse than aiming where the interest piles up."),
                choiceLabel: splitEvenish ? "split it evenly" : "mostly \(dominantLabel)",
                bestLabel: bestLabel,
                prompt: "Where does the extra dollar save the most?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Same $150, same debts. The TARGET changed the result. Aim the extra dollar where the most interest is piling up (here the $2,000 card at 22%, since the tiny store card clears off its minimum anyway); spreading your fire or chasing the biggest balance both lose real months and dollars."
        },
        honestyNote: "Modeled with each card's stated APR and a 2-3%/$25 minimum. Your real minimums and rates set the exact months."
    )
}

// MARK: - cc_09 "Be the Bank" (sequence)
//
// YOU are the lender. Approve/deny three applicants; you only profit if they
// repay. REAL underwriting: P(repay) is a deterministic function of DTI band +
// payment history; bank P&L = Σ (interest earned if repay) − (principal lost if
// default). Losable move: approve the shiny 780 whose debt eats 55% of income.
// DTI>43% defaults, your bank takes the loss. Score isn't capacity.
private func cc09_beTheBank() -> DecisionConfig {
    struct Applicant {
        let prompt: String
        let principal: Double
        let interestIfRepaid: Double   // your profit if they repay
        let willRepay: Bool            // computed from DTI + history below
        let approveIsRight: Bool       // does approving beat denying for the bank?
    }

    // Deterministic repay model: DTI > 43% → default; missed payments → default;
    // clean + low DTI → repays.
    func repays(dti: Double, missedPayments: Bool) -> Bool {
        if dti > 0.43 { return false }
        if missedPayments { return false }
        return true
    }

    // A: 780 score but DTI 55% (over-leveraged). Default.
    let aRepay = repays(dti: 0.55, missedPayments: false)
    // B: high income but recent missed payments. Default.
    let bRepay = repays(dti: 0.20, missedPayments: true)
    // C: modest income, on-time, DTI 22%. The actually-safe one. Repays.
    let cRepay = repays(dti: 0.22, missedPayments: false)

    let applicants = [
        Applicant(prompt: "780 score, but debt payments already eat 55% of income.",
                  principal: 10_000, interestIfRepaid: 1_800, willRepay: aRepay, approveIsRight: aRepay),
        Applicant(prompt: "High income, but two missed payments in the last year.",
                  principal: 8_000, interestIfRepaid: 1_400, willRepay: bRepay, approveIsRight: bRepay),
        Applicant(prompt: "Modest income, never missed a payment, DTI 22%.",
                  principal: 6_000, interestIfRepaid: 1_000, willRepay: cRepay, approveIsRight: cRepay),
    ]

    // Sequence rounds: option 0 = Approve, option 1 = Deny. bestIndex = right call.
    // costIfWrong is the dollars the bank loses by making the wrong call here.
    let rounds: [Round] = applicants.enumerated().map { (i, a) in
        let bestIndex = a.approveIsRight ? 0 : 1
        // Wrong call cost: approving a defaulter loses principal; denying a repayer forgoes interest.
        let costIfWrong = a.approveIsRight ? a.interestIfRepaid : a.principal
        return Round(id: "app\(i)", prompt: a.prompt, options: ["Approve", "Deny"],
                     bestIndex: bestIndex, costIfWrong: costIfWrong)
    }

    // Best P&L: approve only the repayers, deny the rest.
    let bestPnL = applicants.reduce(0.0) { $0 + ($1.approveIsRight ? $1.interestIfRepaid : 0) }

    return DecisionConfig(
        lessonID: "cc_09",
        archetype: .sequence,
        eyebrow: "BE THE BANK",
        predictionPrompt: "A 780-score applicant already spends 55% of income on debt payments. As the bank. Approve or deny?",
        predictionOptions: ["Approve. 780 is elite", "Deny. Capacity is maxed", "Approve but charge more"],
        predictionAnswerIndex: 1,
        choiceSpace: .sequence(rounds),
        actionPrompt: "You're the bank. Approve or deny each applicant. You only profit if they repay. Then we tally your P&L.",
        simulate: { action in
            guard case .verdicts(let picks) = action else {
                return DecisionOutcome(met: false, predicted: bestPnL, actual: 0,
                                       feltCost: bestPnL, feltCostString: "", choiceLabel: "", bestLabel: "Approve only the low-DTI on-time payer",
                                       prompt: "780 at 55% DTI. Approve or deny?")
            }
            var pnl = 0.0
            for (i, a) in applicants.enumerated() {
                let approved = (i < picks.count) && picks[i] == 0
                if approved {
                    pnl += a.willRepay ? a.interestIfRepaid : -a.principal
                }
            }
            let lost = bestPnL - pnl
            let met = lost <= 0.5
            return DecisionOutcome(
                met: met,
                predicted: bestPnL,
                actual: pnl,
                feltCost: max(0, lost),
                feltCostString: met
                    ? "You lent on CAPACITY, not the shiny score. Your bank cleared \(EcilyFormat.currency(pnl)) in profit."
                    : (pnl < 0
                        ? "Your bank LOST \(EcilyFormat.currency(abs(pnl))). The 780 at 55% DTI couldn't absorb the payment and defaulted. Exactly why a real bank would deny YOU for the same reason."
                        : "Your bank made \(EcilyFormat.currency(pnl)). \(EcilyFormat.currency(lost)) short of the best play. You either approved a defaulter or denied the safe payer."),
                choiceLabel: "your approvals",
                bestLabel: "Approve only the low-DTI on-time payer",
                prompt: "780 at 55% DTI. Approve or deny?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Approval is CAPACITY (debt-to-income) and the 5 Cs, not the score alone. A 780 with DTI over 43% defaults. And that same math is what a bank runs on YOUR application."
        },
        honestyNote: "Repay/default is a modeled deterministic rule (DTI>43% or missed payments → default). Real underwriting weighs more, but capacity is the spine."
    )
}

// MARK: - cc_10 "One Signature" (fork)
//
// Your friend asks you to co-sign their $20,000 / $400-mo car loan. Choose: co-
// sign, or offer an alternative. REAL DTI math: even on the PERFECT-payment
// path, the $400 lands in YOUR DTI for the loan's life. When you apply for your
// own mortgage, the cc_09 lender model recomputes your inflated DTI and shrinks
// or denies you. Losable move: "it's just a signature". It's already your debt.
private func cc10_oneSignature() -> DecisionConfig {
    let yourIncomeMonthly = 4_000.0
    let yourExistingDebtMonthly = 880.0      // baseline DTI 22%
    let coSignedPayment = 400.0
    let mortgageQualifyDTI = 0.36            // lenders shrink/deny past here

    // Reuse cc_09's deterministic underwriting: how much mortgage you qualify for
    // is gated by DTI. We model "approved mortgage payment room" = (cap·income − debt).
    func mortgageRoom(extraDebt: Double) -> Double {
        let dti = (yourExistingDebtMonthly + extraDebt) / yourIncomeMonthly
        let room = mortgageQualifyDTI * yourIncomeMonthly - (yourExistingDebtMonthly + extraDebt)
        return max(0, room) * (dti > mortgageQualifyDTI ? 0 : 1)   // past the cap → denied (0 room)
    }
    // Roughly capitalize monthly room into a borrowable amount (30-yr, 7%).
    func borrowable(fromMonthlyRoom room: Double) -> Double {
        guard room > 0 else { return 0 }
        let r = 0.07 / 12, n = 360.0
        return room * (1 - pow(1 + r, -n)) / r
    }

    let baselineRoom = mortgageRoom(extraDebt: 0)
    let baselineBorrowable = borrowable(fromMonthlyRoom: baselineRoom)   // best play

    let choices = [
        Choice(id: "cosign",    label: "Co-sign the $20k loan", subtitle: "$400/mo on YOUR report",   icon: "signature"),
        Choice(id: "alternative", label: "Offer an alternative",  subtitle: "secured card / cheaper car they qualify for alone", icon: "arrow.triangle.branch"),
    ]

    return DecisionConfig(
        lessonID: "cc_10",
        archetype: .fork,
        eyebrow: "ONE SIGNATURE",
        predictionPrompt: "Your friend NEVER misses a payment on the $20k loan you co-signed. When you later apply for your own mortgage, does that loan affect YOU?",
        predictionOptions: ["No effect", "Only if they miss", "Counts against you the whole time"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(choices),
        actionPrompt: "Decide: co-sign, or offer an alternative. Then a year later, YOU apply for a mortgage and the lender runs your DTI.",
        simulate: { action in
            guard case .pick(let c) = action else {
                return DecisionOutcome(met: false, predicted: baselineBorrowable, actual: baselineBorrowable,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Offer an alternative",
                                       prompt: "Perfect-payment friend. Does it affect you?")
            }
            let cosigned = (c.id == "cosign")
            // Even on the perfect-payment path, the $400 sits in your DTI.
            let extraDebt = cosigned ? coSignedPayment : 0
            let room = mortgageRoom(extraDebt: extraDebt)
            let borrowableNow = borrowable(fromMonthlyRoom: room)
            let lost = baselineBorrowable - borrowableNow
            let yourDTI = (yourExistingDebtMonthly + extraDebt) / yourIncomeMonthly
            let met = !cosigned    // only NOT co-signing preserves your own borrowing power
            return DecisionOutcome(
                met: met,
                predicted: baselineBorrowable,
                actual: borrowableNow,
                feltCost: max(0, lost),
                feltCostString: met
                    ? "You kept your own capacity clear. Your DTI stays at \(EcilyFormat.percentage(yourDTI, decimals: 0)). You still qualify to borrow \(EcilyFormat.currency(borrowableNow)) for your own place."
                    : "Even though your friend paid PERFECTLY, the $400 sits in your DTI. It climbed to \(EcilyFormat.percentage(yourDTI, decimals: 0)). The lender shrank your mortgage by \(EcilyFormat.currency(lost)). For someone else's car.",
                choiceLabel: c.label,
                bestLabel: "Offer an alternative",
                prompt: "Perfect-payment friend. Does it affect you?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "A co-signer is a FULL debtor from day one. The payment lives in your DTI for the loan's life. Quietly shrinking your own borrowing power even when every payment is on time. 'Just a signature' is false even when nothing goes wrong."
        },
        honestyNote: "DTI thresholds are modeled lender guidelines (~36-43%). In many. Not all. States a lender can pursue the co-signer first; varies by state."
    )
}
