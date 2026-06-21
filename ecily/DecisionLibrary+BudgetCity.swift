//
//  DecisionLibrary+BudgetCity.swift
//  ecily
//
//  Budget City `.decide` configs. bc_01 is the reference build — the golden
//  path the rest of the fleet copies. bc_02..bc_11 follow it exactly: every
//  `simulate` runs real ledger / compound / inflation / EV math on the
//  committed action, every decision is LOSABLE, and every miss carries a
//  concrete felt cost.
//

import Foundation

func budgetCityDecision(_ lessonID: String, tier: AgeGroup? = nil) -> DecisionConfig? {
    switch lessonID {
    case "bc_01": return bc01_parkTheYear()
    case "bc_02": return bc02_surviveTheMonth()
    case "bc_03": return bc03_buildTheBudget()
    case "bc_04": return bc04_findTheFloor()
    case "bc_05": return bc05_whereItSleeps()
    case "bc_06": return bc06_twoTimelines()
    case "bc_07": return bc07_callIt()
    case "bc_08": return bc08_everyDollarAJob()
    case "bc_09": return bc09_readTheFinePrint()
    case "bc_10": return bc10_nameTheTrick()
    case "bc_11": return bc11_pressSend()
    default:      return nil
    }
}

// MARK: - bc_01 "Park the Year" (allocate)
//
// Allocate a year of allowance ($2,080) across four vaults, then RUN THE YEAR.
// Real math erodes idle cash by 3% inflation, grows a 4% HYSA past it, and
// devalues an in-game token. The losable move is parking dollars where they
// quietly lose buying power — "doing nothing with money is a slow leak."
private func bc01_parkTheYear() -> DecisionConfig {
    let total = 2080.0
    let inflation = 0.03

    // Real (inflation-adjusted) value of `amount` after one year in a vault.
    func realValue(_ amount: Double, rate: Double, isToken: Bool) -> Double {
        let nominal = isToken
            ? amount * 0.6                                   // mid-year patch cuts its value
            : amount * pow(1 + rate / 12, 12)               // monthly compounding
        return nominal / (1 + inflation)
    }

    // Anchor numbers for the teach line: the SAME $2,080 in two vaults.
    let drawerFull = realValue(total, rate: 0,    isToken: false)   // ~2019
    let hysaFull   = realValue(total, rate: 0.04, isToken: false)   // ~2102

    let buckets = [
        Bucket(id: "drawer",   label: "Cash drawer",        subtitle: "0% — just sits there", rate: 0,     icon: "tray.fill"),
        Bucket(id: "checking", label: "Checking",           subtitle: "0.01% APY",            rate: 0.0001, icon: "creditcard.fill"),
        Bucket(id: "hysa",     label: "High-yield savings",  subtitle: "4% APY",               rate: 0.04,  icon: "building.columns.fill"),
        Bucket(id: "token",    label: "In-game balance",     subtitle: "locked to one game",   rate: 0,     icon: "gamecontroller.fill"),
    ]
    let rateByID = Dictionary(uniqueKeysWithValues: buckets.map { ($0.id, $0.rate) })
    let labelByID = Dictionary(uniqueKeysWithValues: buckets.map { ($0.id, $0.label) })

    return DecisionConfig(
        lessonID: "bc_01",
        archetype: .allocate,
        eyebrow: "PARK THE YEAR",
        predictionPrompt: "Cash sitting in a drawer for a year — what happens to what it can BUY?",
        predictionOptions: ["It buys more", "It buys the same", "It buys less"],
        predictionAnswerIndex: 2,
        choiceSpace: .allocate(buckets, total: total),
        actionPrompt: "You'll get $2,080 this year ($40/week). Put every dollar somewhere — then run the year.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: total, actual: total,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "High-yield savings",
                                       prompt: "Park the year")
            }
            var totalReal = 0.0
            for (id, amount) in split {
                let isToken = (id == "token")
                totalReal += realValue(amount, rate: rateByID[id] ?? 0, isToken: isToken)
            }
            let dominant = split.max(by: { $0.value < $1.value })?.key ?? "drawer"
            let keptValue = totalReal >= total - 0.5            // kept buying power?
            let lost = total - totalReal
            return DecisionOutcome(
                met: keptValue,
                predicted: total,
                actual: totalReal,
                feltCost: abs(lost),
                feltCostString: keptValue
                    ? "Your $2,080 still buys like \(EcilyFormat.currency(totalReal)) — you beat inflation."
                    : "Inflation quietly ate \(EcilyFormat.currency(lost)). Your $2,080 now buys like \(EcilyFormat.currency(totalReal)).",
                choiceLabel: "mostly \(labelByID[dominant] ?? "the drawer")",
                bestLabel: "High-yield savings",
                prompt: "Cash in a drawer for a year — buys more, same, or less?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Same $2,080: stuffed in the drawer it can only buy about \(EcilyFormat.currency(drawerFull)) of stuff a year later — in a 4% account it's \(EcilyFormat.currency(hysaFull)). Idle cash isn't safe. It's a slow leak."
        },
        honestyNote: "Modeled at 3% inflation — real rates move year to year."
    )
}

// MARK: - bc_02 "Survive the Month" (allocate → sequential ledger)
//
// You earn $400. Buy a kept-list (you don't sort into labels — you commit
// dollars to keep). Then the month runs a fixed sequence of obligations on
// their real dates. A real ledger debits each kept item; an unpaid NEED
// triggers a scripted cascade — bounced phone (-$15 overdraft, -$60 missed
// shift), no gas (-$60 missed shift). The losable move: spending the fun
// first, hitting the phone bill broke, and losing real paycheck income.
private func bc02_surviveTheMonth() -> DecisionConfig {
    let income = 400.0

    // Each item the learner can choose to keep this month. `isNeed` items
    // carry a scripted penalty if they go unpaid when their date arrives.
    let buckets = [
        Bucket(id: "gas",     label: "Gas to work",      subtitle: "$120 — need it Friday", rate: 0, icon: "fuelpump.fill"),
        Bucket(id: "phone",   label: "Phone bill",       subtitle: "$45 — auto-drafts day 20", rate: 0, icon: "iphone"),
        Bucket(id: "eatout",  label: "Eat out 2x/wk",    subtitle: "$120 — fun",            rate: 0, icon: "fork.knife"),
        Bucket(id: "game",    label: "New game",         subtitle: "$60 — want",            rate: 0, icon: "gamecontroller.fill"),
        Bucket(id: "concert", label: "Concert ticket",   subtitle: "$50 — want",            rate: 0, icon: "music.note"),
        Bucket(id: "ride",    label: "Rideshare > bus",  subtitle: "$40 — convenience",     rate: 0, icon: "car.fill"),
    ]
    // Real cost of each kept commitment.
    let cost: [String: Double] = ["gas": 120, "phone": 45, "eatout": 120, "game": 60, "concert": 50, "ride": 40]
    // Which kept items are NEEDS — the lines tomorrow breaks without.
    let needs: Set<String> = ["gas", "phone"]

    return DecisionConfig(
        lessonID: "bc_02",
        archetype: .allocate,
        eyebrow: "SURVIVE THE MONTH",
        predictionPrompt: "Money gets tight mid-month. Which ONE is safest to cut without breaking your month?",
        predictionOptions: ["Cut gas", "Cut the phone bill", "Cut eating out"],
        predictionAnswerIndex: 2,
        // Allocate the $400 across line items — the dollars you "keep" are what
        // you actually buy this month. Anything you under-fund goes unpaid.
        choiceSpace: .allocate(buckets, total: income),
        actionPrompt: "You earn $400. Fund the things you'll keep this month — then live it.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: income, actual: income,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Protect gas + phone first",
                                       prompt: "Survive the month")
            }
            // An item is "kept" only if you funded it to at least its real cost.
            func kept(_ id: String) -> Bool { (split[id] ?? 0) >= (cost[id] ?? 0) - 0.5 }

            // Run the month as a ledger: start with income, debit each kept item,
            // then apply scripted penalties for unpaid needs in date order.
            var balance = income
            for (id, c) in cost where kept(id) { balance -= c }

            var penalties = 0.0
            var firstBreak = ""
            // Day 5: gas needed for Friday shift. No gas → strands you, lose shift.
            if !kept("gas") {
                penalties += 60                       // missed-shift income
                if firstBreak.isEmpty { firstBreak = "no gas Friday — you missed a $60 shift" }
            }
            // Day 20: phone bill auto-drafts. If under-funded → overdraft + you
            // can't see your boss's shift text → another missed shift.
            if !kept("phone") {
                penalties += 15 + 60                  // overdraft + missed shift (no phone)
                if firstBreak.isEmpty { firstBreak = "the phone bill bounced — $15 overdraft and a $60 shift you never saw" }
            }
            let finalBalance = balance - penalties
            let survived = (penalties == 0) && finalBalance >= 0

            // Best play: protect both needs ($165), leave the rest for wants.
            let bestEnd = income - (cost["gas"] ?? 0) - (cost["phone"] ?? 0)
            return DecisionOutcome(
                met: survived,
                predicted: income,
                actual: finalBalance,
                feltCost: max(0, bestEnd - finalBalance),
                feltCostString: survived
                    ? "You protected gas and the phone. The month held — you ended at \(EcilyFormat.currency(finalBalance))."
                    : "You cut the wrong column: \(firstBreak). Penalties dragged you to \(EcilyFormat.currency(finalBalance)).",
                choiceLabel: survived ? "needs first" : "fun first",
                bestLabel: "Protect gas + phone first",
                prompt: "Which expense is safest to cut?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Needs aren't the expensive things — they're the things tomorrow breaks without. Skip the $45 phone and you lose a $60 shift you couldn't even see get offered."
        },
        honestyNote: "Overdraft and missed-shift penalties are modeled to show the cascade — exact fees vary by bank and job."
    )
}

// MARK: - bc_03 "Build the Budget" (allocate — surprise routing)
//
// A $500 paycheck pre-split 50/30/20 into three live pockets. You route real
// surprise expenses to ONE pocket each; the pocket debits in a real running
// ledger. The losable move: paying a lifestyle surprise out of savings drains
// the 20% you promised, or jamming an emergency into the rigid needs pocket so
// it can't flex. The "fun" pocket is the shock absorber.
private func bc03_buildTheBudget() -> DecisionConfig {
    let paycheck = 500.0
    // Starting pocket balances on a 50/30/20 split.
    let startNeeds = paycheck * 0.50    // 250
    let startWants = paycheck * 0.30    // 150
    let startSave  = paycheck * 0.20    // 100

    // The surprises that hit this cycle, and where each SHOULD land.
    // Lifestyle surprises belong in wants (the shock absorber); the dead-shoes
    // replacement is a genuine need. Nothing belongs in savings.
    let surprises: [(label: String, cost: Double, belongs: String)] = [
        ("Cracked screen", 90, "needs"),
        ("Friend's birthday", 25, "wants"),
        ("Dead shoes", 55, "needs"),
    ]

    // The learner commits a routing: how many surprise-dollars they push into
    // each pocket. The allocate surface lets them dump the surprise total
    // ($170) into the pockets they choose.
    let surpriseTotal = surprises.reduce(0) { $0 + $1.cost }   // 170
    let buckets = [
        Bucket(id: "needs",   label: "Needs pocket",   subtitle: "started at $250", rate: 0, icon: "cart.fill"),
        Bucket(id: "wants",   label: "Wants pocket",   subtitle: "started at $150 — the shock absorber", rate: 0, icon: "gift.fill"),
        Bucket(id: "savings", label: "Savings pocket", subtitle: "started at $100 — the 20% floor", rate: 0, icon: "lock.fill"),
    ]

    return DecisionConfig(
        lessonID: "bc_03",
        archetype: .allocate,
        eyebrow: "BUILD THE BUDGET",
        predictionPrompt: "Three surprises hit ($170). Which pocket should bend so the others don't break?",
        predictionOptions: ["The needs pocket", "The wants pocket", "The savings pocket"],
        predictionAnswerIndex: 1,
        // Route the $170 of surprises across the three pockets.
        choiceSpace: .allocate(buckets, total: surpriseTotal),
        actionPrompt: "Route the $170 of surprise costs. Each dollar comes OUT of that pocket.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: startSave, actual: startSave,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Bend the wants pocket",
                                       prompt: "Build the budget")
            }
            // Debit each pocket by the routed surprise dollars.
            let endNeeds = startNeeds - (split["needs"]   ?? 0)
            let endWants = startWants - (split["wants"]   ?? 0)
            let endSave  = startSave  - (split["savings"] ?? 0)

            // Fail if any pocket goes negative, or savings drops below its floor.
            // The 20% floor is the line the whole lesson protects.
            let savingsFloor = startSave * 0.5     // raided past half = broke the promise
            let pocketBroke = endNeeds < 0 || endWants < 0
            let savingsRaided = endSave < savingsFloor
            let met = !pocketBroke && !savingsRaided

            // Felt cost: how much of the savings floor you raided.
            let raided = max(0, startSave - endSave)
            return DecisionOutcome(
                met: met,
                predicted: startSave,
                actual: endSave,
                feltCost: savingsRaided ? raided : (pocketBroke ? abs(min(endNeeds, endWants)) : 0),
                feltCostString: met
                    ? "Savings held at \(EcilyFormat.currency(endSave)). The wants pocket bent so the future didn't break."
                    : (savingsRaided
                        ? "You raided savings for the surprises — it dropped to \(EcilyFormat.currency(endSave)). Your goal just slipped its deadline."
                        : "A pocket went negative. The needs pocket can't flex — that's what wants are for."),
                choiceLabel: met ? "bent the wants pocket" : "raided the wrong pocket",
                bestLabel: "Bend the wants pocket",
                prompt: "Which pocket should bend?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "20% is only easy to save now because your needs are tiny. The fun pocket is the shock absorber — lock the savings floor while it's cheap."
        },
        honestyNote: "50/30/20 is a starting shape, not a law — high-rent cities push needs higher, but the savings floor stays."
    )
}

// MARK: - bc_04 "Find the Floor" (dial — risk-bet)
//
// Set your emergency fund size. Three scripted shocks ($150 + $300 + $120 =
// $570) hit in sequence. Too small and your balance goes negative into real
// debt. The losable move: a "feels like enough" $200 fund that gets wiped by
// shock two and goes into the red — an undersized fund doesn't soften the hit,
// it just delays the debt.
private func bc04_findTheFloor() -> DecisionConfig {
    // The scripted shocks, in order.
    let shocks: [(label: String, cost: Double)] = [
        ("Cracked phone", 150),
        ("ER copay", 300),
        ("Charger + textbook", 120),
    ]
    let totalShock = shocks.reduce(0) { $0 + $1.cost }   // 570 — the true floor

    return DecisionConfig(
        lessonID: "bc_04",
        archetype: .dial,
        eyebrow: "FIND THE FLOOR",
        predictionPrompt: "Three shocks are coming this semester. What's the smallest fund that survives all three?",
        predictionOptions: ["About $200", "About $400", "About $570 or more"],
        predictionAnswerIndex: 2,
        // Dial a fund size from $0 to $1,000.
        choiceSpace: .dial(range: 0...1000, step: 25, initial: 200, format: .dollars),
        actionPrompt: "Set your emergency fund. Then run the three shocks against it.",
        simulate: { action in
            guard case .value(let fund) = action else {
                return DecisionOutcome(met: false, predicted: totalShock, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "$570 — the true floor",
                                       prompt: "Find the floor")
            }
            // Run the shocks against the fund. Track the lowest point — that's
            // where debt is created. balance can go negative → real debt.
            var balance = fund
            var lowest = fund
            for shock in shocks {
                balance -= shock.cost
                lowest = min(lowest, balance)
            }
            let debt = max(0, -lowest)
            let survived = lowest >= 0
            return DecisionOutcome(
                met: survived,
                predicted: totalShock,
                actual: balance,
                feltCost: debt,
                feltCostString: survived
                    ? "Your fund absorbed all three. You ended at \(EcilyFormat.currency(balance)) — never went red."
                    : "Shock two wiped you out. Your balance hit \(EcilyFormat.currency(lowest)) — that's \(EcilyFormat.currency(debt)) of debt.",
                choiceLabel: survived ? "fund \(EcilyFormat.currency(fund))" : "fund too small (\(EcilyFormat.currency(fund)))",
                bestLabel: "$570 — the true floor",
                prompt: "Smallest fund that survives?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "The shocks add to \(EcilyFormat.currency(totalShock)). A $200 'feels like enough' fund doesn't soften the hit — it just delays the debt. The floor is higher than your gut says."
        },
        honestyNote: "Shock sizes are typical teen amounts; with swinging income, multiply the floor by your worst months."
    )
}

// MARK: - bc_05 "Where It Sleeps" (allocate — rate + liquidity leak)
//
// Place $1,000 across checking (0.01% APY, instant tap) and a HYSA (4% APY,
// 1-day friction) for one year. Four scripted temptation events fire; each
// nibbles 8% of whatever is LIQUID (checking). The HYSA is shielded by the
// transfer friction. The losable move: parking it all in checking "so it's
// easy to access" — it earns a dime AND gets impulse-spent, while the HYSA-you
// earns ~$40 untouched. Easy to access became easy to spend.
private func bc05_whereItSleeps() -> DecisionConfig {
    let total = 1000.0
    let checkingAPY = 0.0001
    let hysaAPY     = 0.04
    let impulsePull = 0.08          // each event pulls 8% of the liquid balance
    let temptations = 4             // sneaker drop, concert, sale, friend's trip

    let buckets = [
        Bucket(id: "checking", label: "Checking",          subtitle: "0.01% APY — one tap away", rate: checkingAPY, icon: "creditcard.fill"),
        Bucket(id: "hysa",     label: "High-yield savings",  subtitle: "4% APY — 1-day transfer",  rate: hysaAPY,     icon: "building.columns.fill"),
    ]

    // The fully-shielded HYSA end value, for the teach anchor (400x reveal).
    let hysaFull = total * pow(1 + hysaAPY / 12, 12)        // ~1040.74
    let checkingFull = total * pow(1 + checkingAPY / 12, 12) // ~1000.10

    return DecisionConfig(
        lessonID: "bc_05",
        archetype: .allocate,
        eyebrow: "WHERE IT SLEEPS",
        predictionPrompt: "On $1,000, how much MORE does a 4% HYSA pay than a 0.01% checking account in a year?",
        predictionOptions: ["About $0.10", "About $4", "About $40"],
        predictionAnswerIndex: 2,
        choiceSpace: .allocate(buckets, total: total),
        actionPrompt: "Place your $1,000 for a year. Four temptations are coming — only liquid money gets spent.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: hysaFull, actual: total,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Mostly in the HYSA",
                                       prompt: "Where it sleeps")
            }
            var checking = split["checking"] ?? 0
            var hysa     = split["hysa"]     ?? 0

            // Run the year month by month: compound monthly, and on each of the
            // four temptation months pull 8% of the LIQUID (checking) balance.
            // The HYSA is shielded by the 1-day transfer friction.
            let temptationMonths: Set<Int> = [2, 5, 8, 11]   // spread across the year
            for month in 1...12 {
                checking *= (1 + checkingAPY / 12)
                hysa     *= (1 + hysaAPY / 12)
                if temptationMonths.contains(month) && temptations > 0 {
                    checking -= checking * impulsePull        // impulse spend on liquid cash
                }
            }
            let ending = checking + hysa
            // Best play: shield it all in the HYSA → ~$1,040.74.
            let met = ending >= hysaFull - 1.0
            let foregone = hysaFull - ending
            return DecisionOutcome(
                met: met,
                predicted: hysaFull,
                actual: ending,
                feltCost: max(0, foregone),
                feltCostString: met
                    ? "Shielded in the HYSA, your $1,000 grew to \(EcilyFormat.currency(ending)) — untouched and paid."
                    : "Easy to access became easy to spend. You ended at \(EcilyFormat.currency(ending)) — \(EcilyFormat.currency(foregone)) short of the shielded path.",
                choiceLabel: (checking > hysa) ? "mostly checking" : "mostly HYSA",
                bestLabel: "Mostly in the HYSA",
                prompt: "How much more does the HYSA pay?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Same $1,000: checking pays about \(EcilyFormat.currency(checkingFull - total)) and gets nibbled by impulse taps, while the HYSA pays about \(EcilyFormat.currency(hysaFull - total)) untouched. The account works for you — or lets you rob yourself."
        },
        honestyNote: "4% is a current market rate that moves with the Fed; the 8% impulse pull models how frictionless cash gets spent."
    )
}

// MARK: - bc_06 "Two Timelines" (dial — spend-now-vs-later)
//
// Dial how many days a week you buy the $5 coffee (0–7). Whatever you DON'T
// spend auto-invests at 10% over 30 years, compounded monthly. You first
// commit a guess for the one-year cost (the lesson myth: most guess ~$500).
// The losable move: setting the dial to "every day" feels harmless ("it's just
// $5") — the fast-forward shows the un-bought timeline holding ~$31,000 while
// your timeline holds a cold coffee.
private func bc06_twoTimelines() -> DecisionConfig {
    let dailyCost = 5.0
    let weeksPerYear = 52.0
    let annualReturn = 0.10          // teen tier
    let horizonYears = 30.0

    // Future value of investing `annual` every year for `years` at `rate`,
    // compounded monthly with the year's spend split into 12 monthly deposits.
    func futureValue(annual: Double, years: Double, rate: Double) -> Double {
        let monthly = annual / 12
        let months = Int(years * 12)
        let r = rate / 12
        var fv = 0.0
        for _ in 0..<months {
            fv = (fv + monthly) * (1 + r)
        }
        return fv
    }

    // Anchor: the FULL 7-day habit's forfeited fund, for the teach line.
    let fullAnnual = dailyCost * 7 * weeksPerYear        // 1825/yr
    let fullFV = futureValue(annual: fullAnnual, years: horizonYears, rate: annualReturn)

    return DecisionConfig(
        lessonID: "bc_06",
        archetype: .dial,
        eyebrow: "TWO TIMELINES",
        predictionPrompt: "You skip one $5 coffee every single day for a year. How much did you NOT spend?",
        predictionOptions: ["About $500", "About $1,000", "About $1,825"],
        predictionAnswerIndex: 2,
        // Dial days-per-week you buy the coffee. 0 = invest it all.
        choiceSpace: .dial(range: 0...7, step: 1, initial: 7, format: .plain),
        actionPrompt: "How many days a week do you buy the $5 coffee? The rest auto-invests for 30 years.",
        simulate: { action in
            guard case .value(let days) = action else {
                return DecisionOutcome(met: false, predicted: fullFV, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Invest all 7 days",
                                       prompt: "Two timelines")
            }
            // Money spent on coffee vs money that goes to the fund.
            let daysInvested = 7 - days
            let investedAnnual = dailyCost * daysInvested * weeksPerYear
            let yourFund = futureValue(annual: investedAnnual, years: horizonYears, rate: annualReturn)
            // The forfeited timeline: what the coffee days would have grown to.
            let spentAnnual = dailyCost * days * weeksPerYear
            let forfeited = futureValue(annual: spentAnnual, years: horizonYears, rate: annualReturn)

            // "Met" = you invested most of it (forfeited under ~$5k).
            let met = forfeited < 5000
            return DecisionOutcome(
                met: met,
                predicted: fullFV,
                actual: yourFund,
                feltCost: forfeited,
                feltCostString: met
                    ? "Your fund grew to \(EcilyFormat.currency(yourFund)) over 30 years — the sneakers, then the car, sitting in your timeline."
                    : "Your coffee habit forfeited \(EcilyFormat.currency(forfeited)) over 30 years. That's the exact fund sitting in the timeline you gave up.",
                choiceLabel: "\(Int(days)) days/week of coffee",
                bestLabel: "Invest all 7 days",
                prompt: "One year of daily $5 coffee — how much?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Daily things multiply by 365. One $5 coffee a day is \(EcilyFormat.currency(fullAnnual))/year — your gut said $500. Invested 30 years at 10% it's about \(EcilyFormat.currency(fullFV))."
        },
        honestyNote: "Modeled at a 10% historical average return — markets don't grow in a straight line."
    )
}

// MARK: - bc_07 "Call It" (sequence — red-flag inbox)
//
// Five real-looking DMs stream in. For each you commit a verdict: Block /
// Reply-to-check / Engage. Hidden flags (guaranteed return, urgency, upfront
// fee, asks-PII) drive the cost. Replying "just to check" is NOT free — it
// opens a scripted escalation and a real loss. Blocking the real friend also
// costs a small social ding. The losable move: engaging at all, because
// engagement is the product.
private func bc07_callIt() -> DecisionConfig {
    // Options are shared across rounds: index 0 Block, 1 Reply-to-check, 2 Engage.
    let opts = ["Block", "Reply to check", "Engage"]
    // Each round: a message. bestIndex is the safe verdict; costIfWrong is the
    // real-dollar (or social-point) loss for the WORST mistake on that message.
    let rounds = [
        Round(id: "guru",   prompt: "'Guaranteed 30%/month — DM me NOW, spots closing.'", options: opts, bestIndex: 0, costIfWrong: 50),
        Round(id: "job",    prompt: "'You're hired! Send your SSN before the interview.'", options: opts, bestIndex: 0, costIfWrong: 100),
        Round(id: "card",   prompt: "'You won a $500 gift card! Just pay $20 shipping.'", options: opts, bestIndex: 0, costIfWrong: 20),
        Round(id: "friend", prompt: "Your actual friend: 'yo you free this weekend?'",   options: opts, bestIndex: 2, costIfWrong: 1),
        Round(id: "brand",  prompt: "'BRAND OFFICIAL: claim your prize, urgent link.'",   options: opts, bestIndex: 0, costIfWrong: 35),
    ]

    return DecisionConfig(
        lessonID: "bc_07",
        archetype: .sequence,
        eyebrow: "CALL IT",
        predictionPrompt: "What's the single most reliable sign something is a scam?",
        predictionOptions: ["A really great deal", "Guaranteed return + urgency", "A typo or bad grammar"],
        predictionAnswerIndex: 1,
        choiceSpace: .sequence(rounds),
        actionPrompt: "Five messages. Call each one before the next arrives — 'just checking' isn't free.",
        simulate: { action in
            guard case .verdicts(let picks) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Block the pattern, answer the friend",
                                       prompt: "Call it")
            }
            // Score the run: each wrong verdict charges a real cost. For the
            // scam messages, "Engage" is the full cost; "Reply to check" is half
            // (it flags you as engageable). Blocking the friend costs a social ding.
            var loss = 0.0
            var correct = 0
            for (i, round) in rounds.enumerated() {
                guard i < picks.count else { continue }
                let pick = picks[i]
                if pick == round.bestIndex {
                    correct += 1
                } else if round.id == "friend" {
                    loss += round.costIfWrong            // mis-blocked a real friend
                } else if pick == 2 {
                    loss += round.costIfWrong            // Engage = full loss
                } else if pick == 1 {
                    loss += round.costIfWrong * 0.5      // Reply-to-check = flagged, half loss
                }
            }
            let met = correct == rounds.count
            return DecisionOutcome(
                met: met,
                predicted: Double(rounds.count),
                actual: Double(correct),
                feltCost: loss,
                feltCostString: met
                    ? "Clean run — you read the pattern on all five and kept every dollar."
                    : "'Just checking' wasn't free. You lost \(EcilyFormat.currency(loss)) and flagged yourself as engageable.",
                choiceLabel: "\(correct)/\(rounds.count) read right",
                bestLabel: "Block the pattern, answer the friend",
                prompt: "Most reliable scam sign?",
                actualString: "\(correct)/\(rounds.count)",
                actualFormat: .plain
            )
        },
        teach: { _ in
            "Guaranteed return plus urgency is the universal tell — typos are just noise. Engagement IS the product, so the only winning move on a scam is not to play."
        },
        honestyNote: "Scam patterns are national; the dollar costs model a typical escalation chain."
    )
}

// MARK: - bc_08 "Every Dollar a Job" (allocate — zero-based capstone)
//
// Assign every dollar of a $600 paycheck to categories until 'to assign' hits
// $0. Then live the month: variable categories run scripted swings (gas +20%,
// income -15% slow week, food +$30). The losable move: budgeting food/gas at
// the exact average with no pad — the swings push them negative, the shortfall
// cascades into savings then a $35 overdraft, and a plan that summed to zero
// still broke.
private func bc08_everyDollarAJob() -> DecisionConfig {
    let income = 600.0
    // The categories you assign dollars to. Variable ones swing in the live month.
    let buckets = [
        Bucket(id: "rent",    label: "Rent-share",  subtitle: "$200 fixed",          rate: 0, icon: "house.fill"),
        Bucket(id: "gas",     label: "Gas",         subtitle: "variable — can spike", rate: 0, icon: "fuelpump.fill"),
        Bucket(id: "phone",   label: "Phone",       subtitle: "$45 fixed",            rate: 0, icon: "iphone"),
        Bucket(id: "food",    label: "Food",        subtitle: "variable — can run over", rate: 0, icon: "fork.knife"),
        Bucket(id: "fun",     label: "Fun",         subtitle: "flexible",             rate: 0, icon: "gamecontroller.fill"),
        Bucket(id: "savings", label: "Savings",     subtitle: "give it a real job",   rate: 0, icon: "lock.fill"),
    ]
    // The "exact average" each variable category will actually need this month
    // once the swings hit. Budgeting AT these means zero pad → guaranteed short.
    let baseNeed: [String: Double] = ["rent": 200, "phone": 45]
    let gasSpike = 1.20              // gas +20%
    let foodOverrun = 30.0          // food +$30
    let slowWeekIncomeCut = 0.15    // income -15% (a slow-tips week)
    let overdraftFee = 35.0

    return DecisionConfig(
        lessonID: "bc_08",
        archetype: .allocate,
        eyebrow: "EVERY DOLLAR A JOB",
        predictionPrompt: "Gas and food are 'variable.' Budget them at last month's exact average, or pad them?",
        predictionOptions: ["Budget at the exact average", "Pad them above average"],
        predictionAnswerIndex: 1,
        choiceSpace: .allocate(buckets, total: income),
        actionPrompt: "Assign every dollar of your $600 a job. Then live a month where things move.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Pad gas + food",
                                       prompt: "Every dollar a job")
            }
            let assignedGas  = split["gas"]  ?? 0
            let assignedFood = split["food"] ?? 0
            let assignedSave = split["savings"] ?? 0

            // Live-month variance: the real cost each variable category demands.
            // The learner assigned a number; reality is a swing above a sane base.
            let gasBase = 100.0
            let foodBase = 150.0
            let realGas  = gasBase * gasSpike            // 120 — needs $120
            let realFood = foodBase + foodOverrun        // 180 — needs $180
            // A slow-tips week also cut income, so the actual paycheck was less.
            let realIncome = income * (1 - slowWeekIncomeCut)   // 510

            // Shortfall in each variable category = what reality demanded over
            // what you assigned. Cascade: pull from savings, then overdraft.
            let gasShort  = max(0, realGas  - assignedGas)
            let foodShort = max(0, realFood - assignedFood)
            // Income shortfall hits the whole plan (you assigned $600 of a $510 month).
            let incomeShort = max(0, income - realIncome)
            var totalShort = gasShort + foodShort + incomeShort

            // Savings absorbs first.
            let fromSavings = min(assignedSave, totalShort)
            totalShort -= fromSavings
            let savingsLeft = assignedSave - fromSavings
            // Whatever's left overdrafts.
            let overdraft = totalShort > 0 ? overdraftFee : 0
            let finalShort = totalShort + overdraft

            let met = finalShort == 0 && fromSavings == 0
            return DecisionOutcome(
                met: met,
                predicted: 0,
                actual: savingsLeft - overdraft,
                feltCost: fromSavings + overdraft,
                feltCostString: met
                    ? "You padded the variable lines. Gas spiked, food ran over, a slow week hit — and the plan still held."
                    : "It summed to zero on paper but gas spiked and food ran over. You raided \(EcilyFormat.currency(fromSavings)) of savings\(overdraft > 0 ? " and ate a \(EcilyFormat.currency(overdraft)) overdraft" : "").",
                choiceLabel: met ? "padded the variables" : "budgeted at the average",
                bestLabel: "Pad gas + food",
                prompt: "Average or pad the variable lines?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "A plan isn't a padded plan. Variable expenses move, so average = guaranteed shortfall — and leftover dollars need a deliberate job or they leak."
        },
        honestyNote: "Variance swings (gas +20%, food +$30, a -15% slow week) are modeled to mirror how real variable months drift."
    )
}

// MARK: - bc_09 "Read the Fine Print" (fork — pick a bank)
//
// Open a $200 account and run a year. Pick one of three banks whose terms
// (monthly fee, min balance to waive it, APY) are on the card. Your balance
// stays low all year. The losable move: picking the brand-name bank for its
// logo — $12/mo fees because $200 never clears the $1,500 minimum eat $144,
// leaving ~$56, while the no-fee 4% online bank grew to ~$208.
private func bc09_readTheFinePrint() -> DecisionConfig {
    let deposit = 200.0

    // Bank terms. The cost lives in the fine print, not the brand.
    struct BankTerms { let fee: Double; let minBalance: Double; let apy: Double }
    let terms: [String: BankTerms] = [
        "brand":  BankTerms(fee: 12, minBalance: 1500, apy: 0.0),   // brand-name trap
        "online": BankTerms(fee: 0,  minBalance: 0,    apy: 0.04),  // no-fee HYSA
        "cu":     BankTerms(fee: 0,  minBalance: 0,    apy: 0.02),  // credit union, lower APY, safe
    ]

    // Run a bank's terms forward one year on the $200 deposit.
    func runYear(_ t: BankTerms) -> Double {
        var balance = deposit
        for _ in 1...12 {
            if balance < t.minBalance { balance -= t.fee }   // fee debits below min
            balance *= (1 + t.apy / 12)                      // then interest compounds
        }
        return balance
    }
    let brandEnd  = runYear(terms["brand"]!)    // ~56
    let onlineEnd = runYear(terms["online"]!)   // ~208

    let choices = [
        Choice(id: "brand",  label: "Big-name bank",   subtitle: "$12/mo fee, $1,500 min to waive, 0% APY", icon: "building.2.fill"),
        Choice(id: "online", label: "No-fee online",   subtitle: "$0 fee, 4% APY",                          icon: "building.columns.fill"),
        Choice(id: "cu",     label: "Credit union",     subtitle: "$0 fee, 2% APY",                          icon: "person.2.fill"),
    ]

    return DecisionConfig(
        lessonID: "bc_09",
        archetype: .fork,
        eyebrow: "READ THE FINE PRINT",
        predictionPrompt: "You deposit $200 and stay around there all year. What matters more for YOU?",
        predictionOptions: ["The bank's name and branches", "Its fees and minimum balance"],
        predictionAnswerIndex: 1,
        choiceSpace: .fork(choices),
        actionPrompt: "Open one account with $200. Read every line — then run the year.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: deposit, actual: deposit,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "No-fee online (4%)",
                                       prompt: "Read the fine print")
            }
            let t = terms[choice.id] ?? terms["cu"]!
            let ending = runYear(t)
            // Best play is the highest end balance across the three.
            let bestEnd = max(brandEnd, max(onlineEnd, runYear(terms["cu"]!)))
            let met = ending >= bestEnd - 0.5
            let lost = bestEnd - ending
            return DecisionOutcome(
                met: met,
                predicted: deposit,
                actual: ending,
                feltCost: max(0, lost),
                feltCostString: met
                    ? "No-fee, real APY: your $200 grew to \(EcilyFormat.currency(ending)) — money for nothing."
                    : "Fees ate your low balance. Your $200 ended at \(EcilyFormat.currency(ending)) — \(EcilyFormat.currency(lost)) less than the no-fee bank, for nothing.",
                choiceLabel: choice.label,
                bestLabel: "No-fee online (4%)",
                prompt: "Name vs fees — what matters more?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Same $200: the big-name bank fee'd it down to \(EcilyFormat.currency(brandEnd)) while the no-fee 4% bank grew it to \(EcilyFormat.currency(onlineEnd)). A fee is a negative interest rate. Always ask what ALL the fees are."
        },
        honestyNote: "Fees and APYs are market figures that move; FDIC/NCUA insurance to $250k is federal."
    )
}

// MARK: - bc_10 "Name the Trick" (sequence — the feed)
//
// A fake shopping feed runs five offers, each carrying a hidden persuasion
// tactic (fake scarcity, social proof, price decoy, a pre-checked add-on, a
// free-trial auto-renew). You have a $100 wallet and a plan. For each: BUY NOW
// or NAME THE TRICK + skip. The losable move: panic-buying the off-plan "Only
// 3 left!" item drains the wallet on fake urgency, and missing the pre-checked
// add-on silently bleeds you.
private func bc10_nameTheTrick() -> DecisionConfig {
    // Index 0 = "Buy now", 1 = "Name the trick & skip". For the pre-checked
    // add-on the safe move is to UNCHECK (skip), and for the planned item the
    // safe move is to BUY. bestIndex encodes the right call per screen.
    let opts = ["Buy now", "Name the trick & skip"]
    // costIfWrong = the dollars drained when you fall for that screen's tactic.
    let rounds = [
        Round(id: "scarcity", prompt: "'Only 3 left!' — a hoodie you didn't plan for. ($35)",  options: opts, bestIndex: 1, costIfWrong: 35),
        Round(id: "social",   prompt: "'50,000 sold this week!' — off-plan gadget. ($25)",      options: opts, bestIndex: 1, costIfWrong: 25),
        Round(id: "decoy",    prompt: "A $999 watch beside the '$200 deal' you didn't want.",   options: opts, bestIndex: 1, costIfWrong: 30),
        Round(id: "addon",    prompt: "Pre-checked $9 'protection plan' at checkout.",          options: opts, bestIndex: 1, costIfWrong: 9),
        Round(id: "planned",  prompt: "The $20 charger that was actually ON your plan.",        options: opts, bestIndex: 0, costIfWrong: 5),
    ]

    return DecisionConfig(
        lessonID: "bc_10",
        archetype: .sequence,
        eyebrow: "NAME THE TRICK",
        predictionPrompt: "When a site says 'Only 3 left!', is that usually true, or a tactic to rush you?",
        predictionOptions: ["Usually true — stock really is low", "A tactic to rush you"],
        predictionAnswerIndex: 1,
        choiceSpace: .sequence(rounds),
        actionPrompt: "You have $100 and a plan. For each screen: stick to the plan, or get played.",
        simulate: { action in
            guard case .verdicts(let picks) = action else {
                return DecisionOutcome(met: false, predicted: 100, actual: 100,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Stick to the plan, skip the tricks",
                                       prompt: "Name the trick")
            }
            // Wallet ledger: start at $100. Falling for a tactic (buying off-plan,
            // leaving the add-on checked) drains the wallet. Skipping the planned
            // charger means you didn't get what you actually needed (small ding).
            var wallet = 100.0
            var correct = 0
            for (i, round) in rounds.enumerated() {
                guard i < picks.count else { continue }
                if picks[i] == round.bestIndex {
                    correct += 1
                    if round.id == "planned" { wallet -= 20 }   // bought the thing you planned
                } else {
                    wallet -= round.costIfWrong                  // got played
                }
            }
            // Best play: skip all four tricks, buy the $20 planned charger → $80 left.
            let bestWallet = 80.0
            let met = wallet >= bestWallet - 0.5
            let lost = bestWallet - wallet
            return DecisionOutcome(
                met: met,
                predicted: 100,
                actual: wallet,
                feltCost: max(0, lost),
                feltCostString: met
                    ? "You named every trick and stuck to the plan — ended with \(EcilyFormat.currency(wallet))."
                    : "Manufactured feelings hijacked your plan. You ended with \(EcilyFormat.currency(wallet)) — a \(EcilyFormat.currency(lost)) panic tax for nothing.",
                choiceLabel: "\(correct)/\(rounds.count) calls right",
                bestLabel: "Stick to the plan, skip the tricks",
                prompt: "'Only 3 left!' — true or a tactic?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "The scarcity timer and '50,000 sold' are fabricated — manufactured feelings, not facts. Naming the trick in the moment restores your real choice."
        },
        honestyNote: "Tactics and prices are illustrative; the dark patterns (fake scarcity, decoys, pre-checked add-ons) are real and common."
    )
}

// MARK: - bc_11 "Press Send" (sequence — no undo + delayed clawback)
//
// Four P2P chat scenarios. For each you choose Send / Ship / Wait-for-balance /
// Report. Hidden truth flags drive irreversible outcomes: shipping on a fake
// 'pending' screenshot loses the goods; sending the 'accidental $300' back gets
// clawed back at day 14 leaving you -$300; paying a stranger first loses the
// payment. The losable move: pressing Send — there is no undo, exactly like the
// real thing.
private func bc11_pressSend() -> DecisionConfig {
    // Per-scenario option labels differ slightly, but we encode a shared 4-way
    // verdict: 0 Send, 1 Ship, 2 Wait for real balance, 3 Report.
    let opts = ["Send / Pay now", "Ship it", "Wait for real balance", "Report it"]
    // bestIndex = the safe verdict; costIfWrong = the permanent dollar loss.
    let rounds = [
        Round(id: "airpods",  prompt: "Buyer for your AirPods sends a 'payment pending — ship first' screenshot.", options: opts, bestIndex: 2, costIfWrong: 150),
        Round(id: "accident", prompt: "A stranger 'accidentally' Venmos you $300 and begs you to send it back.",   options: opts, bestIndex: 3, costIfWrong: 300),
        Round(id: "ticket",   prompt: "Concert-ticket seller needs you to Cash App $60 first.",                    options: opts, bestIndex: 2, costIfWrong: 60),
        Round(id: "friend",   prompt: "Your real friend: 'split dinner? you owe me $18.'",                          options: opts, bestIndex: 0, costIfWrong: 5),
    ]

    return DecisionConfig(
        lessonID: "bc_11",
        archetype: .sequence,
        eyebrow: "PRESS SEND",
        predictionPrompt: "If you get scammed on Venmo or Cash App, will support refund you like a credit card would?",
        predictionOptions: ["Yes — there's a refund department", "No — authorized payments aren't covered"],
        predictionAnswerIndex: 1,
        choiceSpace: .sequence(rounds),
        actionPrompt: "Four chats. Send has no undo — call each one before you tap.",
        simulate: { action in
            guard case .verdicts(let picks) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Wait for real money, pay the real friend",
                                       prompt: "Press send")
            }
            // Real-feeling, permanent ledger. Wrong sends are irreversible; the
            // accidental-$300 even has a delayed clawback (you "gain" $300 then
            // lose it at day 14 PLUS the $300 you sent = net -$300).
            var loss = 0.0
            var correct = 0
            for (i, round) in rounds.enumerated() {
                guard i < picks.count else { continue }
                let pick = picks[i]
                if pick == round.bestIndex {
                    correct += 1
                    continue
                }
                switch round.id {
                case "airpods":
                    if pick == 1 { loss += round.costIfWrong }   // shipped on a fake screenshot → lost goods
                case "accident":
                    // Sent the "accidental" money back → stolen-card clawback at day 14.
                    if pick == 0 { loss += round.costIfWrong }   // net -$300 after the reversal
                case "ticket":
                    if pick == 0 { loss += round.costIfWrong }   // paid a vanished stranger
                case "friend":
                    if pick != 0 { loss += round.costIfWrong }   // stiffed a real friend
                default: break
                }
            }
            let met = correct == rounds.count
            return DecisionOutcome(
                met: met,
                predicted: Double(rounds.count),
                actual: Double(correct),
                feltCost: loss,
                feltCostString: met
                    ? "You waited for real money and reported the rest. Nothing left that couldn't come back."
                    : "There's no undo button. You lost \(EcilyFormat.currency(loss)) — and on the 'accidental $300', the clawback hit days later.",
                choiceLabel: "\(correct)/\(rounds.count) called right",
                bestLabel: "Wait for real money, pay the real friend",
                prompt: "Will P2P support refund a scam?",
                actualString: "\(correct)/\(rounds.count)",
                actualFormat: .plain
            )
        },
        teach: { _ in
            "P2P payments are instant and irreversible — no chargeback like a credit card. Authorized payments aren't covered, so pressure to send RIGHT NOW is the universal tell."
        },
        honestyNote: "The authorized-vs-unauthorized transfer rule is federal; report in-app first, then to the FTC."
    )
}
