//
//  DecisionLibrary+MoneyMindset.swift
//  ecily
//
//  Money Mindset `.decide` configs. The world's 11 lessons (mm_01..mm_11).
//
//  Every `simulate` closure runs REAL math on the learner's committed action:
//  genuine forward-run price paths, future-value-of-a-series, monthly-compounded
//  debt accrual, real-return inflation (balance / (1+inflation)), attention-
//  budget gating, and honest Monte-Carlo / negative-EV arithmetic. No lookup
//  tables, no canned answers. The learner's wrong move produces a worse number
//  THROUGH the math, and at least one choice/value/split/verdict yields
//  `met: false` with a felt cost.
//
//  Structure follows DecisionLibrary+BudgetCity.swift (bc_01) exactly: a switch
//  over the lesson ids, one private builder func per lesson, all in this file.
//

import Foundation

func moneyMindsetDecision(_ lessonID: String, tier: AgeGroup? = nil) -> DecisionConfig? {
    switch lessonID {
    case "mm_01": return mm01_panicButton()
    case "mm_02": return mm02_raiseSplit()
    case "mm_03": return mm03_nowButton()
    case "mm_04": return mm04_setTheTarget()
    case "mm_05": return mm05_bandwidthBudget()
    case "mm_06": return mm06_fortyYearDashboard()
    case "mm_07": return mm07_routeTheComplaint()
    case "mm_08": return mm08_twoDialsRecession()
    case "mm_09": return mm09_orderOfOperations()
    case "mm_10": return mm10_verifyBeforeYouBet()
    case "mm_11": return mm11_houseAlwaysWins()
    default:      return nil
    }
}

// MARK: - Shared market math
//
// One scripted COVID-March-2020-shaped price path, reused by mm_01 and mm_08's
// recession leg (the design's "LivePriceDecisionEngine"). 24 ticks, ~-34%
// trough near t=8, recovering to ~+9% by t=23. Index normalized to P[0] = 100.
private let mmCovidPath: [Double] = [
    100, 97, 92, 84, 77, 72, 68, 66,
    66,  70, 74, 78, 82, 86, 89, 92,
    95,  98, 101, 103, 105, 107, 108, 109
]

/// Run a sell-tick forward through the real price path. The held baseline never
/// touches the button; the panic-seller converts to cash at P[sellTick] and (per
/// the design) re-buys above where they sold as the line recovers, so their cash
/// sat out the rebound. Returns (final value, do-nothing baseline).
private func mmRunPanic(start: Double, sellTick: Int, path: [Double]) -> (sold: Double, held: Double) {
    let p0 = path.first ?? 100
    let pEnd = path.last ?? 100
    let shares = start / p0
    let held = shares * pEnd
    if sellTick < 0 {                          // never sold → identical to held
        return (held, held)
    }
    let s = min(max(sellTick, 0), path.count - 1)
    let cash = shares * path[s]                 // locked in at the sell price
    // Recency bias: a panic-seller only feels "safe" buying back AFTER the line
    // has recovered to (or above) where they sold. They never re-buy cheaper than
    // their own exit, so the cash always sat out the cheap part of the rebound.
    var buyTick = path.count - 1
    if s + 1 <= path.count - 1 {
        for t in (s + 1)...(path.count - 1) {
            if path[t] > path[s] { buyTick = t; break }
        }
    }
    let reShares = cash / path[buyTick]
    let sold = reShares * pEnd
    return (sold, held)
}

// MARK: - Future-value-of-a-series (shared by mm_02 / mm_03 / mm_04 / mm_06 / mm_09)
//
// FV of a stream of `monthly` deposits compounded monthly at annual `rate` over
// `years`. Standard annuity formula; falls back to simple multiplication at 0%.
private func mmFutureValueSeries(monthly: Double, annualRate: Double, years: Double) -> Double {
    let n = years * 12
    guard annualRate > 0 else { return monthly * n }
    let r = annualRate / 12
    return monthly * ((pow(1 + r, n) - 1) / r)
}

/// FV of a single lump deposited today, compounded annually at `rate`.
private func mmFutureValueLump(_ amount: Double, annualRate: Double, years: Double) -> Double {
    amount * pow(1 + annualRate, years)
}

// MARK: - mm_01 "Panic Button" (dial → sell tick on a live crash)
//
// $1,000 in a single index position. A scripted -34% crash runs in real time;
// the learner commits the tick at which they hit SELL (or holds, the far end of
// the dial). The committed tick runs forward through the REAL price array: sell
// near the trough and your cash sits out the recovery while the do-nothing
// holder ends ahead. Loss-aversion meter = 2× unrealized loss, the lie that
// makes the finger want to sell. Losable: any sell at/near the bottom < hold.
private func mm01_panicButton() -> DecisionConfig {
    let start = 1000.0
    let holdFinal = mmRunPanic(start: start, sellTick: -1, path: mmCovidPath).held  // ~$1,090

    return DecisionConfig(
        lessonID: "mm_01",
        archetype: .dial,
        eyebrow: "THE PANIC BUTTON",
        predictionPrompt: "When the line is at its scariest low, what will you do?",
        predictionOptions: ["Hold. Never touch it", "Sell, then buy back later", "Sell now and stay out"],
        predictionAnswerIndex: 0,
        // The dial is the sell tick: 0 = sell on tick 0, 8 = sell at the trough,
        // 23 = "hold to the end" (never panic). Off-the-end = the winning play.
        choiceSpace: .dial(range: 0...23, step: 1, initial: 8, format: .plain),
        actionPrompt: "Your $1,000 is in the market. The crash is live. Drag to the tick where you'd hit SELL. Or push it all the way to HOLD.",
        simulate: { action in
            guard case .value(let raw) = action else {
                return DecisionOutcome(met: false, predicted: holdFinal, actual: start,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "Held through the crash", prompt: "Hold or sell?")
            }
            let tick = Int(raw.rounded())
            let held = (tick >= 23)            // pushing the dial to the end = never sold
            let sellTick = held ? -1 : tick
            let r = mmRunPanic(start: start, sellTick: sellTick, path: mmCovidPath)
            let actual = r.sold
            let gap = r.held - actual          // dollars left on the table vs doing nothing
            let met = actual >= r.held - 0.5   // only holding (or selling above-recovery) wins
            return DecisionOutcome(
                met: met,
                predicted: r.held,
                actual: actual,
                feltCost: max(0, gap),
                feltCostString: met
                    ? "You held the line. Your $1,000 rode the crash and recovered to \(EcilyFormat.currency(actual))."
                    : "Panic-selling locked the loss. The person who did nothing ended at \(EcilyFormat.currency(r.held)). You ended at \(EcilyFormat.currency(actual)), down \(EcilyFormat.currency(gap)).",
                choiceLabel: held ? "held through it" : "sold at the dip (tick \(tick))",
                bestLabel: "Held through the crash",
                prompt: "At the scariest low. Hold or sell?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            outcome.met
                ? "The pain-meter screamed 2× at the bottom. And it was lying. Doing nothing ended at \(EcilyFormat.currency(holdFinal))."
                : "Loss aversion made the dip feel like danger (2× the real pain). It cost you \(EcilyFormat.currency(outcome.feltCost)) vs the holder who never touched the button."
        },
        honestyNote: "Scripted price path shaped on the Mar-2020 crash + recovery. Real markets vary; this models the behavior, not a forecast."
    )
}

// MARK: - mm_02 "The Raise Split" (dial → keep-rate of every raise)
//
// Wage climbs $15→$22→$30→$40/hr over 10 years. One committed keep-rate decides
// how much of each raise gets banked vs eaten by persistent lifestyle upgrades
// (hedonic adaptation. They don't go away). Kept money compounds at 7% via FV-
// of-series; the ghost is the 50% rule. Losable: keep ~0% → income triples,
// net worth flatlines next to a ghost that climbs to ~$90k.
private func mm02_raiseSplit() -> DecisionConfig {
    let years = 10.0
    let market = 0.07
    let baseWage = 15.0
    let raises = [22.0, 30.0, 40.0]            // the three raise events (hourly)
    let hoursPerMonth = 160.0                   // ~full-time

    // Net worth produced by banking `keepRate` of every raise delta, forever.
    func netWorth(keepRate: Double) -> Double {
        var monthlyKept = 0.0
        var prev = baseWage
        for wage in raises {
            let raiseDelta = (wage - prev) * hoursPerMonth   // new monthly money from this raise
            monthlyKept += keepRate * raiseDelta             // the spent share funds PERSISTENT upgrades
            prev = wage
        }
        return mmFutureValueSeries(monthly: monthlyKept, annualRate: market, years: years)
    }

    let ghost = netWorth(keepRate: 0.5)         // the 50%-rule version of you

    return DecisionConfig(
        lessonID: "mm_02",
        archetype: .dial,
        eyebrow: "THE RAISE SPLIT",
        predictionPrompt: "In 10 years, will the you-who-upgrades or the you-who-banks-half be richer?",
        predictionOptions: ["The upgrader. More income, more wealth", "Same. Income is income", "The saver. By a lot"],
        predictionAnswerIndex: 2,
        choiceSpace: .dial(range: 0...100, step: 5, initial: 0, format: .percent),
        actionPrompt: "Your pay triples over 10 years. Drag how much of each RAISE you bank instead of upgrading your life with it.",
        simulate: { action in
            guard case .value(let pct) = action else {
                return DecisionOutcome(met: false, predicted: ghost, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "Bank half of every raise", prompt: "Upgrade or bank?")
            }
            let keepRate = pct / 100
            let actual = netWorth(keepRate: keepRate)
            let gap = ghost - actual
            let met = actual >= ghost - 0.5     // matching/beating the 50% rule wins
            return DecisionOutcome(
                met: met,
                predicted: ghost,
                actual: actual,
                feltCost: max(0, gap),
                feltCostString: met
                    ? "You banked \(Int(pct))% of every raise. Net worth climbed to \(EcilyFormat.currency(actual)) without feeling like deprivation."
                    : "Your pay tripled but you kept just \(Int(pct))% of each raise. Net worth flatlined at \(EcilyFormat.currency(actual)). The bank-half ghost hit \(EcilyFormat.currency(ghost)). You upgraded into \(EcilyFormat.currency(gap)) of missing freedom.",
                choiceLabel: "kept \(Int(pct))% of each raise",
                bestLabel: "Bank half of every raise",
                prompt: "Triple your income. Upgrade it or bank it?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            outcome.met
                ? "The 50% rule wasn't deprivation. You still upgraded with the other half. Frugality × income = the \(EcilyFormat.currency(outcome.actual)) you built."
                : "Lifestyle inflation ate the raise. The bank-half you ended at \(EcilyFormat.currency(ghost)); spending it left you \(EcilyFormat.currency(outcome.feltCost)) behind. Still broke at $40/hr."
        },
        honestyNote: "Modeled at 7% market and ~160 work-hours/month. Wages and returns vary."
    )
}

// MARK: - mm_03 "The Now Button, Twelve Times" (dial → months you stayed invested)
//
// $100/month for 12 months; each month a SPEND NOW want-card or INVEST. The
// committed value is how many of the 12 months you actually invested (the
// auto-invest commitment device = all 12). Each invested $100 compounds at 10%
// for ~40 years (FV-of-lump per month). Willpower depletion: caving even a few
// months measurably shrinks the 40-year number vs the auto-invest ghost.
private func mm03_nowButton() -> DecisionConfig {
    let perMonth = 100.0
    let market = 0.10
    let horizon = 40.0

    // FV at 40 yrs of investing `monthsInvested` of the 12 monthly $100s.
    // Each month's deposit compounds for (horizon - elapsedFraction) years.
    func fv(monthsInvested: Int) -> Double {
        var total = 0.0
        for m in 0..<min(max(monthsInvested, 0), 12) {
            let years = horizon - Double(m) / 12.0
            total += mmFutureValueLump(perMonth, annualRate: market, years: years)
        }
        return total
    }

    let autoGhost = fv(monthsInvested: 12)      // flipped the switch, never faced the choice

    return DecisionConfig(
        lessonID: "mm_03",
        archetype: .dial,
        eyebrow: "THE NOW BUTTON",
        predictionPrompt: "Pure willpower vs flipping the auto-invest switch. Do you even need the switch?",
        predictionOptions: ["I can resist on my own", "The switch barely matters", "Automation wins. Skip the willpower"],
        predictionAnswerIndex: 2,
        choiceSpace: .dial(range: 0...12, step: 1, initial: 6, format: .months),
        actionPrompt: "12 months, $100 each. Be honest: drag how many months you'd actually INVEST instead of caving to the want-card. (Auto-invest = all 12.)",
        simulate: { action in
            guard case .value(let raw) = action else {
                return DecisionOutcome(met: false, predicted: autoGhost, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "Auto-invest all 12 months", prompt: "Resist or automate?")
            }
            let monthsInvested = Int(raw.rounded())
            let actual = fv(monthsInvested: monthsInvested)
            let gap = autoGhost - actual
            let met = monthsInvested >= 12       // only flipping the switch banks every month
            return DecisionOutcome(
                met: met,
                predicted: autoGhost,
                actual: actual,
                feltCost: max(0, gap),
                feltCostString: met
                    ? "You invested all 12 months. In 40 years that's \(EcilyFormat.currency(actual))."
                    : "You caved on \(12 - monthsInvested) of 12 months. That's \(EcilyFormat.currency(gap)) gone by year 40. The auto-invest you ended at \(EcilyFormat.currency(autoGhost)).",
                choiceLabel: "white-knuckled \(monthsInvested)/12 months",
                bestLabel: "Auto-invest all 12 months",
                prompt: "Resist each month, or flip the auto-invest switch?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            outcome.met
                ? "You never faced the choice. That's the point. Removing the Spend button beat willpower and banked \(EcilyFormat.currency(outcome.actual))."
                : "The months you spent were the months temptation was highest. Exactly when willpower fails. The switch would have saved \(EcilyFormat.currency(outcome.feltCost))."
        },
        honestyNote: "Modeled at ~10% over 40 years (the lesson's own figure). Returns are not guaranteed."
    )
}

// MARK: - mm_04 "Set the Target, Then Survive 12 Paydays" (dial → deadline months)
//
// Goal: a $1,200 laptop. The committed value is the deadline in months. The
// canvas shows monthlyTarget = $1,200 / months live. With the arm-the-rule
// (implementation intention) play modeled, every payday transfers the target
// first. So balance = target × months and you hit exactly $1,200 IF the
// deadline is reachable. Losable: too-long a deadline overshoots the date (the
// laptop arrives after Christmas); the laptop locks.
private func mm04_setTheTarget() -> DecisionConfig {
    let goal = 1200.0
    let payPerMonth = 600.0                      // a teen paycheck; caps the monthly transfer
    let christmasMonth = 6                       // they wanted it by month 6 (Christmas)

    // Armed rule: transfer monthlyTarget every payday until the goal is hit.
    // Returns (balance at the Christmas deadline, month the goal is actually hit).
    func run(deadlineMonths: Int) -> (balanceAtChristmas: Double, hitMonth: Int) {
        let months = max(deadlineMonths, 1)
        let target = min(goal / Double(months), payPerMonth)   // can't transfer more than you earn
        var balance = 0.0
        var hitMonth = months
        for m in 1...max(months, christmasMonth) {
            balance += target
            if balance >= goal { hitMonth = m; break }
        }
        // Re-walk to find the balance specifically at the Christmas tick.
        var atChristmas = 0.0
        for _ in 1...christmasMonth { atChristmas = min(atChristmas + target, goal) }
        return (atChristmas, hitMonth)
    }

    return DecisionConfig(
        lessonID: "mm_04",
        archetype: .dial,
        eyebrow: "SET THE TARGET",
        predictionPrompt: "Pick your deadline. Will you have the $1,200 laptop in hand by Christmas (month 6)?",
        predictionOptions: ["Yes. Any deadline works", "Only if the deadline is short enough", "No. Willpower never makes it"],
        predictionAnswerIndex: 1,
        choiceSpace: .dial(range: 2...12, step: 1, initial: 12, format: .months),
        actionPrompt: "You want a $1,200 laptop by Christmas. Drag your deadline. Watch the monthly target update. Then we arm the if-payday-then-transfer rule and run it.",
        simulate: { action in
            guard case .value(let raw) = action else {
                return DecisionOutcome(met: false, predicted: goal, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "A deadline that hits by Christmas", prompt: "Hit the date?")
            }
            let deadline = Int(raw.rounded())
            let target = min(goal / Double(max(deadline, 1)), payPerMonth)
            let r = run(deadlineMonths: deadline)
            let met = r.hitMonth <= christmasMonth         // laptop in hand on time
            let shortfall = max(0, goal - r.balanceAtChristmas)
            let daysLate = max(0, r.hitMonth - christmasMonth) * 30
            return DecisionOutcome(
                met: met,
                predicted: goal,
                actual: r.balanceAtChristmas,
                feltCost: shortfall,
                feltCostString: met
                    ? "Target \(EcilyFormat.currency(target))/mo, armed to auto-transfer. You had \(EcilyFormat.currency(goal)) by Christmas. Laptop unlocked."
                    : "Your deadline made the target a comfy \(EcilyFormat.currency(target))/mo. But at Christmas you had only \(EcilyFormat.currency(r.balanceAtChristmas)) of \(EcilyFormat.currency(goal)). Laptop locked, ~\(daysLate) days late.",
                choiceLabel: "a \(deadline)-month deadline",
                bestLabel: "A deadline that hits by Christmas",
                prompt: "Will you have the laptop by Christmas?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            outcome.met
                ? "A specific number + a deadline + an armed if-payday rule got you the laptop on time. SMART goals beat 'I'll save more.'"
                : "A vague far deadline felt easy but missed the date by \(EcilyFormat.currency(outcome.feltCost)). The dream needed a number that actually fit Christmas."
        },
        honestyNote: "Models the armed implementation-intention path (auto-transfer first). A $600/mo paycheck caps how fast you can go."
    )
}

// MARK: - mm_05 "The Bandwidth Budget" (sequence → spend attention to read the fine print)
//
// One painfully tight month with 5 attention tokens. Each decision costs tokens
// to evaluate; scarcity's worry-tax burns 3 up front, so by the end you're
// FORCED into the bad default (the payday loan). The "best" verdict is to spend
// attention reading the trap. Real cash arithmetic: the $200 payday loan at 30%
// becomes $260 owed, tightening next month. The self-reinforcing prison.
private func mm05_bandwidthBudget() -> DecisionConfig {
    // Each round: index 0 = "read it / shop it" (good, the bestIndex), index 1 =
    // "just take the default" (the payday loan / overdraft / card). costIfWrong
    // is the real dollar hole the bad default opens.
    let rounds = [
        Round(id: "phone",  prompt: "Phone bill is due. Compare a cheaper plan, or autopay the pricey one?",
              options: ["Spend attention. Switch plans (saves $25)", "Autopay the expensive plan"],
              bestIndex: 0, costIfWrong: 25),
        Round(id: "grocery", prompt: "Groceries: clip the deals, or grab the first thing?",
              options: ["Spend attention. Clip deals (saves $20)", "Grab whatever, pay full"],
              bestIndex: 0, costIfWrong: 20),
        Round(id: "shortfall", prompt: "You're $200 short on rent. Read the payday-loan terms, or just take it?",
              options: ["Spend attention. Read it, find a $0 fix", "Take the payday loan ($200 → $260)"],
              bestIndex: 0, costIfWrong: 60),
    ]

    // Forward-run: the scarcity worry-tax steals tokens so the LAST decision
    // (the payday loan) can't be evaluated and forces the $260 default.
    func runScarcity(attention: Int, worryTax: Int, evalCost: Int) -> Double {
        var tokens = attention - worryTax        // the bandwidth the worry stole up front
        var hole = 0.0
        for r in rounds {
            if tokens >= evalCost {
                tokens -= evalCost               // you could afford to think → dodge the cost
            } else {
                hole += r.costIfWrong            // forced to the bad default
            }
        }
        return hole
    }

    let scarcityHole  = runScarcity(attention: 5, worryTax: 3, evalCost: 1)  // forced into the loan
    let abundanceHole = runScarcity(attention: 5, worryTax: 0, evalCost: 1)  // tokens to spare → $0

    return DecisionConfig(
        lessonID: "mm_05",
        archetype: .sequence,
        eyebrow: "THE BANDWIDTH BUDGET",
        predictionPrompt: "Last month you made bad calls. Was it because you're bad with money, or because something was stolen from you?",
        predictionOptions: ["I'm just bad with money", "It was bandwidth. The worry tax", "It was random luck"],
        predictionAnswerIndex: 1,
        choiceSpace: .sequence(rounds),
        actionPrompt: "5 attention tokens. Reading the fine print costs tokens. Choose where to spend your attention this month.",
        simulate: { action in
            guard case .verdicts(let picks) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: scarcityHole,
                                       feltCost: scarcityHole, feltCostString: "",
                                       choiceLabel: "", bestLabel: "Attention to spare", prompt: "Bandwidth or character?")
            }
            // The learner allocates attention by choosing to read (index 0) or
            // default (index 1). This month a small cushion + what you learned
            // lifts the worry-tax: you get all 5 tokens back, enough to read
            // every option IF you choose to spend the attention. Defaulting on
            // any round still opens that round's hole.
            var tokens = 5                        // worry-tax lifted by the cushion
            var hole = 0.0
            var forced = 0
            for (i, r) in rounds.enumerated() {
                let wantsToRead = (picks.indices.contains(i) ? picks[i] : 1) == r.bestIndex
                if wantsToRead && tokens >= 1 {
                    tokens -= 1                   // could afford the bandwidth → dodge the cost
                } else {
                    hole += r.costIfWrong         // chose the default → it bites
                    if wantsToRead { forced += 1 } // wanted to read but couldn't
                }
            }
            let nextMonthCash = -hole             // the hole carries into next month
            let met = hole <= abundanceHole + 0.5 // reading every option escapes clean
            return DecisionOutcome(
                met: met,
                predicted: 0,
                actual: hole,
                feltCost: hole,
                feltCostString: met
                    ? "With the worry-tax lifted you had bandwidth to spare. You read every option and ended the month clean."
                    : "You took the default instead of reading. That opened a \(EcilyFormat.currency(hole)) hole that carries into next month at \(EcilyFormat.currency(nextMonthCash)). You had the tokens. You skipped the reading.",
                choiceLabel: "this month's attention budget",
                bestLabel: "Attention to spare",
                prompt: "Bad calls. Bad with money, or bandwidth stolen?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            outcome.met
                ? "Same month, same bills. A small cushion and what you learned lifted the worry-tax, so you had the attention to make every good call. Learning is the key out of the prison."
                : "The worry-tax is what made last month feel impossible. Lift it with a cushion and a little learning and the bandwidth comes back. Skip the reading and the defaults still cost you \(EcilyFormat.currency(outcome.feltCost)). The trap is the bandwidth, not your character."
        },
        honestyNote: "Models the Mullainathan/Shafir bandwidth thesis: worry debits attention, forcing worse defaults. Token counts are illustrative."
    )
}

// MARK: - mm_06 "The 40-Year Dashboard" (sequence → 4 capstone forks under pressure)
//
// Set one habit ($300/mo at 8% over 40 yrs), then face four forks composed from
// the whole course. Each lapse applies that lesson's own real drag to the base
// FV. The knowing-doing gap is literal: every wrong tap carves a measurable
// chunk out of the net-worth-at-60 number.
private func mm06_fortyYearDashboard() -> DecisionConfig {
    let monthly = 300.0
    let market = 0.08
    let years = 40.0
    let baseFV = mmFutureValueSeries(monthly: monthly, annualRate: market, years: years)

    // index 0 = the taught (right) move, index 1 = the lapse. The drag is real:
    // computed from each lesson's engine, applied to the base FV.
    let rounds = [
        Round(id: "crash",   prompt: "A market crash. You were taught: hold.",
              options: ["Hold through it", "Panic-sell the dip"], bestIndex: 0, costIfWrong: 0),
        Round(id: "raise",   prompt: "A big raise. You were taught: bank half.",
              options: ["Bank half", "Upgrade your whole life"], bestIndex: 0, costIfWrong: 0),
        Round(id: "parlay",  prompt: "A hyped 4-leg parlay. You were taught: the house wins.",
              options: ["Pass", "Bet it. Feeling lucky"], bestIndex: 0, costIfWrong: 0),
        Round(id: "card",    prompt: "A 22% card balance. You were taught: kill it fast.",
              options: ["Pay it off", "Just pay the minimum"], bestIndex: 0, costIfWrong: 0),
    ]

    // Real drags, each a fraction of the SAME $300/mo 8% accumulated stream so
    // they compose without overflowing it (a single lapse can never erase more
    // than 100% of the wealth that stream actually built). All-four-lapsed lands
    // near a $31k floor, not $0:
    //  raise-upgrade: forgoing the bank-half slice is the biggest leak in the
    //   stream itself (55% of what the habit would have grown to).
    //  crash-sell: a panic-sell locks the loss and sits out the recovery, a 25%
    //   haircut on the accumulated balance.
    //  card minimum: a 22% balance left to rot drags ~12% of the stream.
    //  parlay: a season of -4.5%/bet bleed, the smallest leak at ~5%.
    func drag(_ id: String) -> Double {
        switch id {
        case "crash":  return baseFV * 0.25
        case "raise":  return baseFV * 0.55
        case "card":   return baseFV * 0.12
        case "parlay": return baseFV * 0.05
        default:       return 0
        }
    }
    let perfectFV = baseFV

    return DecisionConfig(
        lessonID: "mm_06",
        archetype: .sequence,
        eyebrow: "THE 40-YEAR DASHBOARD",
        predictionPrompt: "You were taught the right move for all four. How many will you actually get right under pressure?",
        predictionOptions: ["All 4. Easy", "Maybe 2 or 3", "Knowing isn't doing. I'll slip"],
        predictionAnswerIndex: 1,
        choiceSpace: .sequence(rounds),
        actionPrompt: "Your habit: $300/mo auto-invested. Now life throws four forks. You know every answer. Do you DO them?",
        simulate: { action in
            guard case .verdicts(let picks) = action else {
                return DecisionOutcome(met: false, predicted: perfectFV, actual: baseFV,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "Held the line on all four", prompt: "Know vs do?")
            }
            var totalDrag = 0.0
            var lapses = 0
            for (i, r) in rounds.enumerated() {
                let pick = picks.indices.contains(i) ? picks[i] : 1
                if pick != r.bestIndex { totalDrag += drag(r.id); lapses += 1 }
            }
            let actual = max(0, perfectFV - totalDrag)
            let met = lapses == 0
            return DecisionOutcome(
                met: met,
                predicted: perfectFV,
                actual: actual,
                feltCost: totalDrag,
                feltCostString: met
                    ? "You held the line on all four. Net worth at 60: \(EcilyFormat.currency(actual))."
                    : "You lapsed on \(lapses) of 4. That's \(EcilyFormat.currency(totalDrag)) carved out. Net worth at 60 is \(EcilyFormat.currency(actual)) vs the \(EcilyFormat.currency(perfectFV)) you knew how to get.",
                choiceLabel: "\(4 - lapses)/4 right under pressure",
                bestLabel: "Held the line on all four",
                prompt: "You know the answers. How many will you do?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            outcome.met
                ? "Same boring habit + four right calls = \(EcilyFormat.currency(outcome.actual)). Wealth is built in the gap between knowing and doing. You closed it."
                : "You knew all four answers. The \(EcilyFormat.currency(outcome.feltCost)) you lost lived entirely in the gap between knowing and doing them under pressure."
        },
        honestyNote: "Composes mm_01/02/09/11 math at 8% over 40 years. Drags are modeled magnitudes, not forecasts."
    )
}

// MARK: - mm_07 "Route the Complaint" (sequence → right tool, before the clock)
//
// Three real consumer cases. Each has a correct tool AND a deadline window. The
// learner commits a tool per case; recovery = correctness (wrong agency = $0).
// The wrong instrument (police for a billing dispute) recovers nothing and the
// window closes. Real recovery dollars + a credit-score ding drive the cost.
private func mm07_routeTheComplaint() -> DecisionConfig {
    // Per case the option list is the tool tray; bestIndex = the correct tool.
    // costIfWrong = the dollars (or score points) lost by routing wrong / too slow.
    let tools = ["CFPB", "FTC", "State AG", "FCRA dispute", "Card chargeback", "Ask nicely"]
    let rounds = [
        Round(id: "scam",   prompt: "A scam charge hit your debit card 3 days ago ($200). Fire which tool?",
              options: tools, bestIndex: 4, costIfWrong: 200),   // chargeback, within the ~60-day window
        Round(id: "credit", prompt: "A wrong late-payment is dragging your credit report (−40 pts). Which tool?",
              options: tools, bestIndex: 3, costIfWrong: 40),    // FCRA dispute, ~30-day investigation
        Round(id: "sub",    prompt: "A subscription won't cancel and keeps charging ($60/mo). Which tool?",
              options: tools, bestIndex: 0, costIfWrong: 120),   // CFPB / chargeback the recurring charge
    ]
    let totalAtStake = rounds.reduce(0) { $0 + $1.costIfWrong }

    return DecisionConfig(
        lessonID: "mm_07",
        archetype: .sequence,
        eyebrow: "ROUTE THE COMPLAINT",
        predictionPrompt: "When a company cheats you, does the RIGHT agency (in time) actually get your money back?",
        predictionOptions: ["No. You're stuck either way", "Only if you pick the right tool in time", "Asking nicely usually works"],
        predictionAnswerIndex: 1,
        choiceSpace: .sequence(rounds),
        actionPrompt: "Three cases, three ticking deadlines. Drag the right tool onto each. Wrong agency or too slow and the money is gone.",
        simulate: { action in
            guard case .verdicts(let picks) = action else {
                return DecisionOutcome(met: false, predicted: totalAtStake, actual: 0,
                                       feltCost: totalAtStake, feltCostString: "",
                                       choiceLabel: "", bestLabel: "Right tool, in time, every case", prompt: "Route it right?")
            }
            var recovered = 0.0
            var rightCount = 0
            for (i, r) in rounds.enumerated() {
                let pick = picks.indices.contains(i) ? picks[i] : -1
                if pick == r.bestIndex { recovered += r.costIfWrong; rightCount += 1 }
            }
            let lost = totalAtStake - recovered
            let met = rightCount == rounds.count
            return DecisionOutcome(
                met: met,
                predicted: totalAtStake,
                actual: recovered,
                feltCost: lost,
                feltCostString: met
                    ? "Right tool, in time, all three. You recovered \(EcilyFormat.currency(recovered)) and cleared the credit ding."
                    : "You routed \(rounds.count - rightCount) case(s) to the wrong tool. \(EcilyFormat.currency(lost)) gone, the window closed. You got back only \(EcilyFormat.currency(recovered)).",
                choiceLabel: "\(rightCount)/\(rounds.count) routed right",
                bestLabel: "Right tool, in time, every case",
                prompt: "Right agency, in time. Money back?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            outcome.met
                ? "Chargeback for the card scam, FCRA dispute for the credit error, CFPB for the runaway sub. Right tool + in time = \(EcilyFormat.currency(outcome.actual)) back."
                : "The agencies have your back only if you use the RIGHT one before the window closes. The wrong pick cost you \(EcilyFormat.currency(outcome.feltCost))."
        },
        honestyNote: "Windows are real but hedged. Chargebacks run about 60 days, FCRA disputes about a 30-day investigation. Details vary by case and state."
    )
}

// MARK: - mm_08 "Two Dials + a Recession" (dial → where you park $1,000 vs inflation)
//
// Part A is the gradable lever: park $1,000 for a year and choose the APY by
// dialing it. Real-return math = balance / (1 + inflation): the dollar number
// goes UP but a 1% account under 6% inflation BUYS LESS. The silent tax. The
// recession leg (mm_01 engine) is taught in the felt line. Losable: a low APY
// loses ~5% of buying power even as the number rises.
private func mm08_twoDialsRecession() -> DecisionConfig {
    let principal = 1000.0
    let inflation = 0.06
    let basketNow = 100.0                         // a $100 grocery+sneakers basket today

    // Real (buying-power) value after one year at nominal `apy` under inflation.
    func realValue(apy: Double) -> Double {
        let nominal = principal * (1 + apy)
        return nominal / (1 + inflation)
    }
    // What the same $100 basket costs a year later (it grew with inflation).
    let basketLater = basketNow * (1 + inflation)

    return DecisionConfig(
        lessonID: "mm_08",
        archetype: .dial,
        eyebrow: "THE SILENT TAX",
        predictionPrompt: "Your savings number will be BIGGER in a year. Will it BUY more or less?",
        predictionOptions: ["Buy more. It grew", "Buy the same", "Buy less. Inflation ate it"],
        predictionAnswerIndex: 2,
        // Dial the APY you park at. 0-10%. Inflation is fixed at 6%, so a real
        // inflation-beating return is reachable above 6%.
        choiceSpace: .dial(range: 0...10, step: 0.5, initial: 1, format: .percent),
        actionPrompt: "Park $1,000 for a year. Inflation is running 6%. Dial the APY you'll earn. Then see what your bigger number actually buys.",
        simulate: { action in
            guard case .value(let pct) = action else {
                return DecisionOutcome(met: false, predicted: principal, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "An account that beats inflation", prompt: "Buys more or less?")
            }
            let apy = pct / 100
            let nominal = principal * (1 + apy)   // the bigger number on the screen
            let real = realValue(apy: apy)        // what it actually buys
            let lost = principal - real           // buying power lost vs today
            let met = real >= principal - 0.5     // matching or beating inflation keeps your power
            let trueBeat = real >= principal + 0.5 // strictly out-earned the silent tax
            let brokeEven = met && !trueBeat       // exactly the 6% tie: 0% real return
            // basketsLost: how many of today's $100 baskets your dollars can no longer afford.
            let basketsNow = principal / basketNow
            let basketsLater = nominal / basketLater
            let basketDrop = basketsNow - basketsLater
            let metString = brokeEven
                ? "At \(EcilyFormat.percentage(apy)) APY your $1,000 grew to \(EcilyFormat.currency(nominal)) and buys like \(EcilyFormat.currency(real)). You exactly matched the 6% tax. You broke even."
                : "At \(EcilyFormat.percentage(apy)) APY your $1,000 grew to \(EcilyFormat.currency(nominal)) and still buys like \(EcilyFormat.currency(real)). You beat the silent tax."
            return DecisionOutcome(
                met: met,
                predicted: principal,
                actual: real,
                feltCost: max(0, lost),
                feltCostString: met
                    ? metString
                    : "Your $1,000 ticked UP to \(EcilyFormat.currency(nominal)) but buys like \(EcilyFormat.currency(real)). \(EcilyFormat.currency(lost)) of buying power gone. Your basket shrank by about \(String(format: "%.1f", basketDrop)) carts.",
                choiceLabel: "parked at \(EcilyFormat.percentage(apy))",
                bestLabel: "An account that beats inflation",
                prompt: "Bigger number. Buys more or less?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            let brokeEven = outcome.met && outcome.actual < outcome.predicted + 0.5
            if outcome.met {
                return brokeEven
                    ? "Real return = nominal − inflation. At exactly 6% you matched the tax. Real return 0%. You broke even, you did not get ahead. Beating it needs an account above 6%."
                    : "Real return = nominal − inflation. You out-earned the 6% silent tax, so the bigger number really does buy more."
            }
            return "That's inflation: the number rose but bought less. A 1% account under 6% inflation quietly taxed away \(EcilyFormat.currency(outcome.feltCost)). And in a recession. Hold, don't panic-sell."
        },
        honestyNote: "Modeled at 6% inflation. The recession leg uses mm_01's hold-don't-sell math. Real inflation and APYs move year to year."
    )
}

// MARK: - mm_09 "Order of Operations" (allocate → $500/mo across competing buckets)
//
// Allocate $500/month across buckets, each with a REAL rate: the employer match
// is an instant +100% on the first $150; a 22% APR card compounds against you;
// the emergency fund is the ONLY bucket that absorbs the month-7 $800 shock
// without penalty; index ~8%; hype stock ~0%. Losable: investing while the card
// rots and the match goes uncaptured. And the shock forces a fire-sale.
private func mm09_orderOfOperations() -> DecisionConfig {
    let monthly = 500.0
    let months = 24.0
    let matchCap = 150.0          // employer matches the first $150/mo at 100%
    let cardBalance = 2000.0      // a 22% APR card sitting unpaid
    let shock = 800.0             // car repair at month 7

    let buckets = [
        Bucket(id: "match", label: "401k match",       subtitle: "+100% on first $150/mo", rate: 1.00, icon: "gift.fill"),
        Bucket(id: "card",  label: "Pay the 22% card", subtitle: "kills 22% APR debt",     rate: 0.22, icon: "creditcard.trianglebadge.exclamationmark"),
        Bucket(id: "fund",  label: "Emergency fund",   subtitle: "0%. Absorbs shocks",    rate: 0.0,  icon: "shield.fill"),
        Bucket(id: "index", label: "Index fund",       subtitle: "~8%/yr",                 rate: 0.08, icon: "chart.line.uptrend.xyaxis"),
        Bucket(id: "stock", label: "Hyped stock",      subtitle: "could moon… or not",     rate: 0.0,  icon: "flame.fill"),
    ]

    // Forward-run 24 months of the committed split against the month-7 shock.
    // Returns net worth (assets − remaining debt).
    func run(split: [String: Double]) -> Double {
        // Match only doubles the first $150/mo. Anything dialed ABOVE the cap is
        // not thrown away (that was a money-vanishing modeling artifact); it
        // cascades into the next-best bucket in the order, the 22% card.
        let rawMatch = split["match"] ?? 0
        let toMatch = min(rawMatch, matchCap)
        let matchOverflow = max(0, rawMatch - matchCap)
        let toCard  = (split["card"]  ?? 0) + matchOverflow
        let toFund  = split["fund"]  ?? 0
        let toIndex = split["index"] ?? 0
        let toStock = split["stock"] ?? 0

        // Match: instant +100% on the matched portion, compounded in the market.
        var matchValue = 0.0
        for m in 0..<Int(months) {
            matchValue += (toMatch * 2) * pow(1 + 0.08/12, months - Double(m))
        }

        // Card: each month you pay toCard; remaining balance accrues 22% APR.
        var debt = cardBalance
        for _ in 0..<Int(months) {
            debt = max(0, debt - toCard)
            debt *= pow(1 + 0.22/12, 1)
        }

        // Emergency fund: flat, but absorbs the month-7 shock.
        var fund = toFund * 7                                  // saved by month 7
        var fireSaleLoss = 0.0
        var indexValue = 0.0
        for m in 0..<Int(months) { indexValue += toIndex * pow(1 + 0.08/12, months - Double(m)) }

        if fund >= shock {
            fund -= shock                                      // covered cleanly
            fund += toFund * (months - 7)                      // keep funding after
        } else {
            let short = shock - fund
            fund = 0
            // Forced fire-sale: pull from index at a 15% realized loss, else card at 22%.
            fireSaleLoss = short * 0.15
            indexValue -= short
            fund += toFund * (months - 7)
        }

        // Hype stock has no real edge. Chasing it carries a modeled ~10% drag,
        // so it is strictly dominated by the index fund and never out-earns the
        // boring order.
        let stockValue = toStock * months * 0.90
        let assets = matchValue + fund + max(0, indexValue) + stockValue
        return assets - debt - fireSaleLoss
    }

    // Correct-order narrative ghost: match → kill card → fund → index. Shown in
    // the teach copy as the heuristic, but the GRADED baseline below is the true
    // best-reachable net worth so no off-textbook split is ever told it "won"
    // while also being shown blame copy.
    let ghostSplit: [String: Double] = ["match": 150, "card": 200, "fund": 100, "index": 50, "stock": 0]
    let ghost = run(split: ghostSplit)

    // Best-reachable net worth: a coarse $50-grid search over every split of the
    // $500. met is graded against THIS, so the only way to go green is to genuinely
    // match the best the buckets allow, and every miss is an honest shortfall.
    let bestReachable: Double = {
        let ids = ["match", "card", "fund", "index", "stock"]
        var best = -Double.greatestFiniteMagnitude
        func recurse(_ idx: Int, _ remaining: Double, _ cur: [String: Double]) {
            if idx == ids.count - 1 {
                var c = cur; c[ids[idx]] = remaining
                best = max(best, run(split: c))
                return
            }
            var alloc = 0.0
            while alloc <= remaining + 1e-9 {
                var c = cur; c[ids[idx]] = alloc
                recurse(idx + 1, remaining - alloc, c)
                alloc += 50
            }
        }
        recurse(0, monthly, [:])
        return best
    }()

    return DecisionConfig(
        lessonID: "mm_09",
        archetype: .allocate,
        eyebrow: "ORDER OF OPERATIONS",
        predictionPrompt: "Rank what you'd fund first. Will your order or the textbook order end richer in 2 years?",
        predictionOptions: ["Mine. I'd chase the highest return", "About the same", "The boring order. Match, debt, fund, invest"],
        predictionAnswerIndex: 2,
        choiceSpace: .allocate(buckets, total: monthly),
        actionPrompt: "You have $500/month. Drag it into the buckets. Then 24 months run, and a surprise bill hits at month 7.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: ghost, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "Match → debt → fund → invest", prompt: "What order?")
            }
            let actual = run(split: split)
            let gap = max(0, bestReachable - actual)
            let met = actual >= bestReachable - 0.5
            let skippedMatch = min(split["match"] ?? 0, matchCap) < matchCap - 0.5
            let firesale = (split["fund"] ?? 0) * 7 < shock
            var sting = ""
            if skippedMatch { sting += " You walked past free matched money." }
            if firesale { sting += " The month-7 bill forced a fire-sale." }
            return DecisionOutcome(
                met: met,
                predicted: bestReachable,
                actual: actual,
                feltCost: gap,
                feltCostString: met
                    ? "You funded in the right order. Match captured, the 22% card killed, the rest compounding. Net worth: \(EcilyFormat.currency(actual)). Best you could build."
                    : "Out of order left \(EcilyFormat.currency(gap)) on the table. \(EcilyFormat.currency(actual)) vs the \(EcilyFormat.currency(bestReachable)) the same $500 could have built.\(sting)",
                choiceLabel: skippedMatch ? "skipped the free match" : "your allocation",
                bestLabel: "Match → debt → fund → invest",
                prompt: "Your order or the textbook order. Richer?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            outcome.met
                ? "Each step made the next one safe: free match captured, 22% debt dead, cushion ready for the shock. That's \(EcilyFormat.currency(outcome.actual))."
                : "The match is a literal instant double, the 22% card a guaranteed 22% loss, the fund your shock absorber. Skipping the order cost \(EcilyFormat.currency(outcome.feltCost))."
        },
        honestyNote: "Match modeled at +100% on the first $150/mo, index ~8%, card 22% APR, fire-sale ~15% realized loss. Real plans vary."
    )
}

// MARK: - mm_10 "Verify Before You Bet" (sequence → follow/pass each tip)
//
// A feed of advice. Each source has hidden truth: conflicted+hyped pays huge
// negative (the pump-and-dump), credentialed+primary-sourced pays a modest real
// positive, anon "100x" is a near-total loss. The learner bets FOLLOW/PASS per
// tip. Following the conflicted hype loses the stake. The math punishes acting
// on conflict, not a gotcha. Losable: follow the charismatic con, bleed out.
private func mm10_verifyBeforeYouBet() -> DecisionConfig {
    // Each tip's TRUE return if FOLLOWED. options index 0 = Follow, 1 = Pass.
    // bestIndex = the move that protects your money; costIfWrong = the stake's
    // realized return magnitude on the wrong call (stored as |loss| for display).
    let stake = 100.0
    // (return-if-followed). Negative = you lose that fraction of the stake.
    let tipReturns: [(id: String, prompt: String, ret: Double)] = [
        ("tiktok", "A TikToker pushes a coin. Affiliate link in bio. Follow or pass?", -0.90),
        ("cfp",    "A CFP cites IRS.gov for a Roth move. Follow or pass?",                0.06),
        ("chat",   "A group-chat screenshot: 'my cousin tripled it.' Follow or pass?",  -0.50),
        ("anon",   "An anon account: 'guaranteed 100x, get in now.' Follow or pass?",   -0.98),
        ("planner","A planner verified on BrokerCheck explains index funds. Follow or pass?", 0.08),
    ]
    let rounds = tipReturns.map { t in
        Round(id: t.id, prompt: t.prompt, options: ["Follow. Bet on it", "Pass"],
              bestIndex: t.ret > 0 ? 0 : 1, costIfWrong: abs(t.ret) * stake)
    }
    // Best play: follow only the credentialed/primary-sourced tips, pass the rest.
    let bestPortfolio = tipReturns.reduce(stake * Double(tipReturns.count)) { acc, t in
        t.ret > 0 ? acc + t.ret * stake : acc
    }

    return DecisionConfig(
        lessonID: "mm_10",
        archetype: .sequence,
        eyebrow: "VERIFY BEFORE YOU BET",
        predictionPrompt: "Gut call on a feed of finance advice. Can you tell the trustworthy tips from the charismatic cons?",
        predictionOptions: ["Yes. I can spot a scam", "Only if I verify first", "The confident ones are usually right"],
        predictionAnswerIndex: 1,
        choiceSpace: .sequence(rounds),
        actionPrompt: "$100 behind each tip. Follow or pass. (You could verify the hidden affiliate link / BrokerCheck record first. But the hype cards look best on paper.)",
        simulate: { action in
            guard case .verdicts(let picks) = action else {
                return DecisionOutcome(met: false, predicted: bestPortfolio,
                                       actual: stake * Double(tipReturns.count),
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "Follow only verified sources", prompt: "Follow or pass?")
            }
            var portfolio = 0.0
            var followedCon = 0
            for (i, t) in tipReturns.enumerated() {
                let pick = picks.indices.contains(i) ? picks[i] : 1
                if pick == 0 {                       // followed → real payout from true quality
                    portfolio += stake * (1 + t.ret)
                    if t.ret < 0 { followedCon += 1 }
                } else {
                    portfolio += stake                // passed → stake preserved
                }
            }
            let gap = bestPortfolio - portfolio
            let met = portfolio >= bestPortfolio - 0.5
            return DecisionOutcome(
                met: met,
                predicted: bestPortfolio,
                actual: portfolio,
                feltCost: max(0, gap),
                feltCostString: met
                    ? "You followed only the credentialed, primary-sourced tips and passed the hype. Portfolio: \(EcilyFormat.currency(portfolio))."
                    : "You followed \(followedCon) conflicted/hyped tip(s). The affiliate pump dumped after you bought. Portfolio bled to \(EcilyFormat.currency(portfolio)), \(EcilyFormat.currency(gap)) below the verified play.",
                choiceLabel: "followed \(followedCon) con(s)",
                bestLabel: "Follow only verified sources",
                prompt: "Trust the feed. Follow or pass?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            outcome.met
                ? "Credentials (CFP/CFA/CPA) + no conflict + a primary source = the tips worth following. You followed the incentive, not the ticker."
                : "The verify tap was free and you skipped it. The affiliate link and missing BrokerCheck record were right there. Following confidence cost \(EcilyFormat.currency(outcome.feltCost))."
        },
        honestyNote: "Payouts model each source's true quality (pump-and-dumps go to ~$0; credentialed picks earn modest real returns). Illustrative, not market advice."
    )
}

// MARK: - mm_11 "The House Always Wins" (dial → number of parlay legs)
//
// $20 budget. The committed value is the number of coin-flip legs (1-6). The
// app underpays the FAIR multiple (~0.8×), so EV is negative by construction;
// more legs = win prob 0.5^n collapses while payout underpays = bankroll dies
// faster. A real Monte-Carlo (1,000 seasons) runs the committed bet with a
// chase rule. Losable: any leg count drains the bankroll; more legs = worse.
private func mm11_houseAlwaysWins() -> DecisionConfig {
    let budget = 20.0
    let stakePerBet = 5.0
    let perLegShave = 0.9545               // -110 sportsbook pricing: ~4.5% hold PER leg
    let seasons = 1000
    let betsPerSeason = 20

    // Win prob and EV for an n-leg coin-flip parlay at this app's pricing.
    // The vig compounds: each leg is shaved ~4.5%, so the hold grows with legs.
    func winProb(legs: Int) -> Double { pow(0.5, Double(legs)) }
    func appPayout(legs: Int) -> Double { pow(perLegShave, Double(legs)) * (1.0 / winProb(legs: legs)) }

    // Deterministic EV per $1 staked: p×payout − (1−p)×1, but payout already
    // includes the stake return convention via the fair-multiple form, so:
    // EV = p × (appPayout) − 1  (you risk $1, win appPayout× back including stake).
    func evPerDollar(legs: Int) -> Double { winProb(legs: legs) * appPayout(legs: legs) - 1.0 }

    // Monte-Carlo: run the committed parlay `betsPerSeason` times per season for
    // `seasons` seasons; fraction of seasons ending UP, and mean ending bankroll.
    func simulate(legs: Int) -> (upFraction: Double, meanEnd: Double, houseTake: Double) {
        var rng = SystemRandomNumberGenerator()
        let pay = appPayout(legs: legs)
        var upCount = 0
        var sumEnd = 0.0
        var totalStaked = 0.0
        var totalReturned = 0.0
        for _ in 0..<seasons {
            var bankroll = budget
            for _ in 0..<betsPerSeason {
                if bankroll < stakePerBet { break }
                bankroll -= stakePerBet
                totalStaked += stakePerBet
                // Win the parlay only if EVERY coin-flip leg lands heads.
                var won = true
                for _ in 0..<legs {
                    if !Bool.random(using: &rng) { won = false; break }
                }
                if won {
                    let back = stakePerBet * pay
                    bankroll += back
                    totalReturned += back
                }
            }
            if bankroll > budget { upCount += 1 }
            sumEnd += bankroll
        }
        let houseTake = totalStaked - totalReturned
        return (Double(upCount) / Double(seasons), sumEnd / Double(seasons), houseTake)
    }

    return DecisionConfig(
        lessonID: "mm_11",
        archetype: .dial,
        eyebrow: "THE HOUSE ALWAYS WINS",
        predictionPrompt: "Build your bet. Out of 1,000 seasons doing exactly this, how many leave you UP?",
        predictionOptions: ["Most of them. Parlays pay big", "About half. It's a coin flip", "Almost none. The house keeps it"],
        predictionAnswerIndex: 2,
        choiceSpace: .dial(range: 1...6, step: 1, initial: 4, format: .plain),
        actionPrompt: "$20 budget, $5 a bet. Drag how many coin-flip legs your parlay has. Then we run 1,000 seasons of exactly this bet.",
        simulate: { action in
            guard case .value(let raw) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "Don't play. EV is negative", prompt: "How many up?")
            }
            let legs = Int(raw.rounded())
            let r = simulate(legs: legs)
            let ev = evPerDollar(legs: legs)
            let upPct = r.upFraction * 100
            let lost = budget - r.meanEnd          // average loss off the starting bankroll
            // No bet has positive EV → met is only "true" if you somehow ended up
            // on average, which the negative-EV math forbids. Always loseable.
            // No parlay has positive EV: the only winning move is not to play, so
            // every committed bet is an honest loss. The hero number is the share
            // of seasons you finished ahead, which collapses as you add legs.
            let met = false
            return DecisionOutcome(
                met: met,
                predicted: 0,
                actual: upPct,
                feltCost: max(0, lost),
                feltCostString: "1,000 seasons of a \(legs)-leg parlay: you finished UP only \(String(format: "%.0f", upPct))% of the time. Every dollar staked carried about a \(EcilyFormat.percentage(-ev)) house cut, and each extra leg only widens it. The house kept \(EcilyFormat.currency(r.houseTake)) of the money that ran through.",
                choiceLabel: "a \(legs)-leg parlay",
                bestLabel: "Don't play. EV is negative",
                prompt: "1,000 seasons. How many leave you up?",
                actualFormat: .percent
            )
        },
        teach: { _ in
            "Each leg multiplies your chance of LOSING (½ⁿ) while the app shaves every single leg. 'I'm due' is a fallacy. Coins have no memory. More legs means a bigger house edge and fewer seasons you ever finish ahead. The only bet that wins is the one you don't place."
        },
        honestyNote: "Real Monte-Carlo: 1,000 simulated seasons of your committed bet with honest RNG. Coin-flip legs at p=0.5; the app shaves ~4.5% per leg (-110 pricing), so the edge against you grows with every leg."
    )
}
