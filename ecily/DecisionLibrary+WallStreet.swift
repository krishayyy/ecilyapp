//
//  DecisionLibrary+WallStreet.swift
//  ecily
//
//  Wall Street `.decide` configs. Ws_01..ws_11. Each is true manipulation:
//  the learner commits a belief, commits an action, and a `simulate` closure
//  runs GENUINE finance math (compounding, surprise-pricing, fee drag, tax
//  slices, employer match, bond present-value) on that committed action. At
//  least one path in every lesson is LOSABLE. A worse number falls out of the
//  math, never a hardcoded constant.
//
//  Structure mirrors DecisionLibrary+BudgetCity.swift (the bc_01 golden path):
//  a top-level switch over lesson ids, one private builder func per lesson.
//
//  Finance constants used: ~7% real market, monthly compounding (12),
//  ~15% federal long-term cap-gains, 50% employer match capped at 6% of
//  salary, present-value bond seesaw. Returning nil for an unknown id falls
//  back to the lesson's existing bespoke/explore interactive.
//

import Foundation

func wallStreetDecision(_ lessonID: String, tier: AgeGroup? = nil) -> DecisionConfig? {
    switch lessonID {
    case "ws_01": return ws01_ownTheSlice()
    case "ws_02": return ws02_priceTheSurprise()
    case "ws_03": return ws03_spreadTheChips()
    case "ws_04": return ws04_timeMachine()
    case "ws_05": return ws05_taxFreeOrTaxed()
    case "ws_06": return ws06_claimTheMatch()
    case "ws_07": return ws07_readTheFinePrint()
    case "ws_08": return ws08_timingVsRule()
    case "ws_09": return ws09_matchTheMoney()
    case "ws_10": return ws10_buildAndSurvive()
    case "ws_11": return ws11_lendItOut()
    case "ws_12": return ws12_holdForTheRate()
    default:      return nil
    }
}

// MARK: - ws_01 "Own the Slice" (fork). PRICE VS VALUE
//
// Two firms earn the IDENTICAL $4/share and grow earnings the same 10%. One
// trades at $60 (P/E 15), one at $40 (P/E 10). Both re-rate toward a fair
// anchor multiple, so they END at the same price. Your return is decided
// purely by the price you PAID. Losable move: buying the hyped $60 share
// because the logo felt familiar, then watching it slide as it re-rates down.
private func ws01_ownTheSlice() -> DecisionConfig {
    let cash = 300.0
    let e0 = 4.0            // earnings per share, both firms
    let g = 0.10           // earnings growth over the run year, both firms
    let peFair = 11.0      // anchor multiple both mood-revert toward
    let hypePrice = 60.0   // P/E 15
    let valuePrice = 40.0  // P/E 10

    // Both firms end at the SAME fair-anchored price; only entry price differs.
    let endPrice = e0 * (1 + g) * peFair   // 4.4 * 11 = 48.40

    func returnPct(entry: Double) -> Double { (endPrice - entry) / entry }

    let choices = [
        Choice(id: "buyHype",  label: "Buy the sneaker brand",  subtitle: "$60/share · earns $4 · the one you all wear", icon: "flame.fill"),
        Choice(id: "wait",     label: "Wait, buy nothing",      subtitle: "keep the $300 in cash this year",            icon: "pause.circle.fill"),
        Choice(id: "buyValue", label: "Buy the rival",          subtitle: "$40/share · earns the SAME $4 · less hype",  icon: "tag.fill"),
    ]

    return DecisionConfig(
        lessonID: "ws_01",
        archetype: .fork,
        eyebrow: "PRICE VS VALUE",
        predictionPrompt: "Two companies earn the exact same money and grow it the same. One costs $60 a share, one costs $40. Which makes you more over the next year?",
        predictionOptions: ["The $60 one", "The $40 one", "No difference. Same kind of company"],
        predictionAnswerIndex: 1,
        choiceSpace: .fork(choices),
        actionPrompt: "You have $300 of birthday money. Pick one, then run one honest year of earnings.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Buy the rival",
                                       prompt: "Which makes more. The $60 share or the $40 share?")
            }
            let entry: Double
            let label: String
            switch choice.id {
            case "buyHype":  entry = hypePrice;  label = "the $60 sneaker brand"
            case "buyValue": entry = valuePrice; label = "the $40 rival"
            default:         entry = 0;          label = "waiting in cash"
            }

            // Best play = the $40 rival (highest return on identical earnings).
            let bestEnd  = cash + (cash / valuePrice) * (endPrice - valuePrice)
            let bestGain = bestEnd - cash

            if choice.id == "wait" {
                // No position: you sat out the cheap winner's gain.
                let missed = bestGain
                return DecisionOutcome(
                    met: false, predicted: cash, actual: cash, feltCost: missed,
                    feltCostString: "You sat in cash. The $40 buyer turned $300 into \(EcilyFormat.currency(bestEnd)). You left \(EcilyFormat.currency(missed)) on the table.",
                    choiceLabel: "waiting in cash", bestLabel: "Buy the rival at $40",
                    prompt: "Which makes more. The $60 share or the $40 share?",
                    actualFormat: .dollars)
            }

            let shares = cash / entry
            let endValue = shares * endPrice
            let met = endValue >= bestEnd - 0.5   // only the $40 entry can win
            let cost = bestEnd - endValue

            let costString: String
            if choice.id == "buyHype" {
                costString = "Your 5 shares slid from $60 to \(EcilyFormat.currency(endPrice)) as the market noticed you overpaid for $4 of earnings. You're at \(EcilyFormat.currency(endValue)). \(EcilyFormat.currency(cost)) behind the kid who bought the identical rival at $40."
            } else {
                costString = "You bought the same $4 of earnings for $40. Re-rating up to \(EcilyFormat.currency(endPrice)) turned $300 into \(EcilyFormat.currency(endValue)). The best play."
            }

            return DecisionOutcome(
                met: met, predicted: cash, actual: endValue, feltCost: abs(cost),
                feltCostString: costString,
                choiceLabel: label, bestLabel: "Buy the rival at $40",
                prompt: "Which makes more. The $60 share or the $40 share?",
                actualFormat: .dollars)
        },
        teach: { outcome in
            "Both companies earned the same and ended at the same price (\(EcilyFormat.currency(endPrice))). The only thing that changed your return was what you PAID. Price is not value. Overpaying for a great business still loses."
        },
        honestyNote: "Modeled at 10% earnings growth re-rating to a fair P/E of 11. Real multiples wander, the price-vs-value gap is the point."
    )
}

// MARK: - ws_02 "Price the Surprise" (fork → wager). PRICE THE SURPRISE
//
// Earnings night. The crowd already expects +30% growth (priced in). You hold
// 4 shares at $100. Choice: SELL before, HOLD, or BUY MORE on "great news."
// The actual print is +20%. Genuinely good, but a -10pt MISS vs expectations,
// so the price GAPS DOWN. Losable move: buying more on obviously-good news
// that was already in the price. The gap falls out of the surprise formula.
private func ws02_priceTheSurprise() -> DecisionConfig {
    let priceBefore = 100.0
    let heldShares = 4.0
    let expectedGrowth = 0.30   // the visible "whisper"
    let actualGrowth = 0.20     // revealed after the bell. A beat, but a miss vs 30%
    let k = 0.7                 // surprise sensitivity

    // Gap closes the surprise only: -10pt surprise → ~-7% move.
    let surprise = actualGrowth - expectedGrowth
    let priceAfter = priceBefore * (1 + k * surprise)   // 100 * (1 - 0.07) = 93

    let choices = [
        Choice(id: "sell",    label: "Sell before the report",  subtitle: "lock in your 4 shares at $100",       icon: "arrow.up.right.circle.fill"),
        Choice(id: "hold",    label: "Hold into the report",    subtitle: "keep your 4 shares, ride the print",  icon: "hand.raised.fill"),
        Choice(id: "buyMore", label: "Buy 4 more at $100",      subtitle: "“the news is going to be great”", icon: "cart.fill.badge.plus"),
    ]

    return DecisionConfig(
        lessonID: "ws_02",
        archetype: .wager,
        eyebrow: "PRICE THE SURPRISE",
        predictionPrompt: "The company is about to report earnings 20% better than last year. The crowd already expected 30%. After the report, the stock will…",
        predictionOptions: ["Jump up", "Fall", "Not move"],
        predictionAnswerIndex: 1,
        choiceSpace: .fork(choices),
        actionPrompt: "It's earnings night. The whisper says +30%. You hold 4 shares at $100. Make one call, then the real number drops.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Sell before the report",
                                       prompt: "After a +20% beat against a +30% expectation, the stock…")
            }
            let perShareMove = priceAfter - priceBefore   // -7

            let sharesAfter: Double
            let label: String
            switch choice.id {
            case "sell":    sharesAfter = 0;               label = "selling before the print"
            case "buyMore": sharesAfter = heldShares * 2;  label = "buying 4 more at $100"
            default:        sharesAfter = heldShares;      label = "holding 4 shares"
            }

            // Best play = sell before a known overpriced print (0 exposure to the gap).
            let pnl = sharesAfter * perShareMove                 // your gap P&L
            let met = pnl >= -0.01                               // only selling avoids the loss
            let cost = -pnl                                       // dollars lost to the gap

            let costString: String
            switch choice.id {
            case "buyMore":
                costString = "Earnings beat by 20%. A record year. And the stock still gapped to \(EcilyFormat.currency(priceAfter)) because the crowd needed 30%. You doubled to 8 shares at the worst moment: down \(EcilyFormat.currency(cost))."
            case "hold":
                costString = "Good news, but +20% missed the +30% already priced in. Your 4 shares dropped to \(EcilyFormat.currency(priceAfter)). Down \(EcilyFormat.currency(cost)). The market traded the surprise, not the headline."
            default:
                costString = "You sold the overpriced print at $100 before the gap to \(EcilyFormat.currency(priceAfter)). You dodged the \(EcilyFormat.currency(abs(perShareMove))) per-share drop."
            }

            return DecisionOutcome(
                met: met, predicted: 0, actual: pnl, feltCost: abs(cost),
                feltCostString: costString,
                choiceLabel: label, bestLabel: "Sell before the report",
                prompt: "After a +20% beat against a +30% expectation, the stock…",
                actualFormat: .dollars)
        },
        teach: { _ in
            "The crowd already paid for +30%. A +20% print is great news AND a miss, so the price fell \(EcilyFormat.currency(abs(priceAfter - priceBefore))) to close the gap. The market pays for the surprise, not the headline you read."
        },
        honestyNote: "Modeled: price moves ~0.7× the growth surprise. Real reactions vary by stock and mood. The buy-the-rumor, sell-the-news effect is real."
    )
}

// MARK: - ws_03 "Spread the Chips" (allocate). DIVERSIFY OR DIE
//
// Allocate ten $100 chips across tech / index / bonds / savings, then run a
// deterministic boom → crash → recovery. An all-in-tech ghost ($1,000 in tech)
// rockets in the boom and finishes at $962.50 after the crash. Losable move:
// concentrating (<3 assets) to chase the boom. One bad year guts you and you
// finish behind the ghost AND behind a spread portfolio.
private func ws03_spreadTheChips() -> DecisionConfig {
    let total = 1000.0
    // Per-asset deterministic year factors: [boom, crash, recovery].
    let factors: [String: [Double]] = [
        "tech":    [1.40, 0.55, 1.25],
        "index":   [1.18, 0.80, 1.22],
        "bonds":   [1.03, 1.05, 1.02],
        "savings": [1.04, 1.04, 1.04],
    ]
    func runAsset(_ amount: Double, _ id: String) -> Double {
        (factors[id] ?? [1, 1, 1]).reduce(amount) { $0 * $1 }
    }
    // All-in-tech ghost: 1000 * 1.40 * 0.55 * 1.25 = 962.50
    let ghostFinal = runAsset(total, "tech")

    let buckets = [
        Bucket(id: "tech",    label: "One hot tech stock", subtitle: "+40% boom, then -45% crash", rate: 0,    icon: "flame.fill"),
        Bucket(id: "index",   label: "Index fund",         subtitle: "owns 500 companies",         rate: 0,    icon: "chart.bar.fill"),
        Bucket(id: "bonds",   label: "Bonds",              subtitle: "steady, barely moves",       rate: 0.03, icon: "doc.text.fill"),
        Bucket(id: "savings", label: "Savings",            subtitle: "4%, flat through it all",     rate: 0.04, icon: "building.columns.fill"),
    ]

    return DecisionConfig(
        lessonID: "ws_03",
        archetype: .allocate,
        eyebrow: "DIVERSIFY OR DIE",
        predictionPrompt: "Will betting everything on one hot stock beat a spread-out portfolio after a boom, a crash, and a recovery?",
        predictionOptions: ["All-in tech wins", "The spread wins", "They tie"],
        predictionAnswerIndex: 1,
        choiceSpace: .allocate(buckets, total: total),
        actionPrompt: "Split ten $100 chips across the four. Then run three years: boom, crash, recovery.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: ghostFinal, actual: 0, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "A spread across 3+ assets",
                                       prompt: "All-in tech vs a spread. Which wins after boom, crash, recovery?")
            }
            var finalTotal = 0.0
            for (id, amount) in split { finalTotal += runAsset(amount, id) }

            let usedAssets = split.filter { $0.value > 0.5 }.count
            let concentrated = usedAssets < 3
            let beatGhost = finalTotal >= ghostFinal - 0.5
            let met = !concentrated && beatGhost

            let dominant = split.max(by: { $0.value < $1.value })?.key ?? "tech"
            let domLabel = buckets.first(where: { $0.id == dominant })?.label ?? "one asset"
            let cost = max(0, ghostFinal - finalTotal)

            let costString: String
            if concentrated && !beatGhost {
                costString = "Everything riding on \(domLabel). The boom took you higher, then one crash year took it down. You finished at \(EcilyFormat.currency(finalTotal)), behind even the all-in ghost. No shock absorber."
            } else if concentrated {
                costString = "You bet too narrowly (\(usedAssets) of 4). It worked THIS time, but one bad year with no spread is how portfolios die. You finished \(EcilyFormat.currency(finalTotal))."
            } else if !beatGhost {
                costString = "Your spread landed at \(EcilyFormat.currency(finalTotal)), a hair behind the lucky all-in ghost (\(EcilyFormat.currency(ghostFinal))). Spread a touch wider into the survivors."
            } else {
                costString = "Your spread finished \(EcilyFormat.currency(finalTotal)). Ahead of the all-in-tech ghost's \(EcilyFormat.currency(ghostFinal)). The crash that gutted the ghost barely dented you."
            }

            return DecisionOutcome(
                met: met, predicted: ghostFinal, actual: finalTotal, feltCost: cost,
                feltCostString: costString,
                choiceLabel: "mostly \(domLabel)", bestLabel: "A spread across 3+ assets",
                prompt: "All-in tech vs a spread. Which wins after boom, crash, recovery?",
                actualFormat: .dollars)
        },
        teach: { _ in
            "The all-in-tech bet led after the boom, then the crash dropped it to \(EcilyFormat.currency(ghostFinal)). Spreading felt like leaving money on the table. Until the one year it saved you. No single story can sink a diversified portfolio."
        },
        honestyNote: "Modeled with fixed boom/crash/recovery factors so it's repeatable. Real years aren't scripted, but concentration risk is exactly this shape."
    )
}

// MARK: - ws_04 "Time Machine" (dial). TIME IS THE MULTIPLIER
//
// Two savers, same $1,000 (and same monthly habit baked into the curve), same
// 7%, both run to age 66. You DIAL the start age of the late saver. The thing
// you can get wrong: believing a 10-year-late start is "only 10 years" you can
// catch up. The permanent gap is carved by live compound math, biggest at the
// end because the skipped years would have compounded LAST.
private func ws04_timeMachine() -> DecisionConfig {
    let principal = 1000.0
    let rate = 0.07
    let endAge = 66.0
    let earlyStart = 16.0

    func compound(years: Double) -> Double { principal * pow(1 + rate, years) }
    let earlyFinal = compound(years: endAge - earlyStart)   // 50 yrs

    return DecisionConfig(
        lessonID: "ws_04",
        archetype: .dial,
        eyebrow: "TIME IS THE MULTIPLIER",
        predictionPrompt: "Two savers, same $1,000, same 7%. One starts at 16, one waits to 26. By 66, how far ahead is the early one?",
        predictionOptions: ["A little ahead", "A lot ahead", "About double"],
        predictionAnswerIndex: 2,
        choiceSpace: .dial(range: 16...46, step: 1, initial: 26, format: .years),
        actionPrompt: "Drag the late saver's start age. Same $1,000, same 7%, both run to 66. Watch the gap.",
        simulate: { action in
            guard case .value(let startAge) = action else {
                return DecisionOutcome(met: false, predicted: earlyFinal, actual: 0, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Start at 16",
                                       prompt: "How far ahead is the saver who started 10 years earlier?")
            }
            let lateYears = max(0, endAge - startAge)
            let lateFinal = compound(years: lateYears)
            let gap = earlyFinal - lateFinal
            let delay = startAge - earlyStart
            // "Caught up" would require landing within a few % of the early saver.
            let met = lateFinal >= earlyFinal * 0.95

            let costString: String
            if delay <= 0.5 {
                costString = "Starting at 16 too: $1,000 becomes \(EcilyFormat.currency(earlyFinal)) by 66. Every year you don't wait is a year that compounds at the end. The most valuable kind."
            } else {
                costString = "Waiting \(String(format: "%.0f", delay)) years (start at \(String(format: "%.0f", startAge))) drops the same $1,000 to \(EcilyFormat.currency(lateFinal)). \(EcilyFormat.currency(gap)) behind. Same money, no extra cost, just lost years you can't buy back."
            }

            return DecisionOutcome(
                met: met, predicted: earlyFinal, actual: lateFinal, feltCost: gap,
                feltCostString: costString,
                choiceLabel: "start at \(String(format: "%.0f", startAge))", bestLabel: "Start at 16",
                prompt: "How far ahead is the saver who started 10 years earlier?",
                actualFormat: .dollars)
        },
        teach: { _ in
            "Waiting doesn't cost you the years you skipped. It costs you the years those dollars would have compounded LAST, which are the biggest ones. The gap WIDENS the longer you wait, it never shrinks."
        },
        honestyNote: "Modeled at 7% annual compounding to age 66. Real returns vary year to year, but time is always the biggest lever."
    )
}

// MARK: - ws_05 "Tax-Free or Taxed" (fork). KEEP EVERY DOLLAR
//
// Same $1,000 summer-job money, same ~7% market, 47 years to 65. ROTH grows
// tax-free; the TAXABLE twin eats a small annual dividend drag AND a ~15%
// cap-gains slice on the gains at withdrawal. Losable move: "a normal account,
// taxes are small". The slice lands at the END, on the biggest number.
private func ws05_taxFreeOrTaxed() -> DecisionConfig {
    let principal = 1000.0
    let years = 47.0
    let rRoth = 0.07            // tax-free monthly compounding
    let rTaxable = 0.067       // ~0.3% annual dividend drag → lower effective rate
    let capGains = 0.15        // federal long-term cap-gains slice at withdrawal

    func monthly(_ p: Double, _ r: Double, _ yrs: Double) -> Double {
        p * pow(1 + r / 12, 12 * yrs)
    }
    let rothFinal = monthly(principal, rRoth, years)
    let taxableGross = monthly(principal, rTaxable, years)
    let taxableNet = taxableGross - capGains * (taxableGross - principal)
    let taxLoss = rothFinal - taxableNet

    let choices = [
        Choice(id: "roth",    label: "Roth IRA",       subtitle: "grows tax-free forever · 15-min form", icon: "lock.shield.fill"),
        Choice(id: "taxable", label: "Normal account", subtitle: "no form, but taxed at the end",         icon: "doc.plaintext.fill"),
    ]

    return DecisionConfig(
        lessonID: "ws_05",
        archetype: .fork,
        eyebrow: "KEEP EVERY DOLLAR",
        predictionPrompt: "Same $1,000 summer job, same 7% market, 47 years. One in a Roth, one in a normal account. At 65, how much does the normal account lose to taxes?",
        predictionOptions: ["Basically nothing", "A few hundred", "Thousands"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(choices),
        actionPrompt: "Put your $1,000 summer-job money in one account. Run it to 65.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: rothFinal, actual: 0, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Roth IRA",
                                       prompt: "How much does the normal account lose to taxes by 65?")
            }
            let isRoth = choice.id == "roth"
            let finalValue = isRoth ? rothFinal : taxableNet
            let met = isRoth
            let cost = rothFinal - finalValue

            let costString: String
            if isRoth {
                costString = "Tax-free: your $1,000 grew to \(EcilyFormat.currency(rothFinal)) and you keep every cent at 65. The 15-minute form did its job."
            } else {
                costString = "Same market, but a 15% slice plus dividend drag skimmed \(EcilyFormat.currency(cost)). You cash out \(EcilyFormat.currency(taxableNet)) instead of the Roth's \(EcilyFormat.currency(rothFinal)). A form you skipped cost you thousands."
            }

            return DecisionOutcome(
                met: met, predicted: rothFinal, actual: finalValue, feltCost: cost,
                feltCostString: costString,
                choiceLabel: isRoth ? "Roth IRA" : "Normal account", bestLabel: "Roth IRA",
                prompt: "How much does the normal account lose to taxes by 65?",
                actualFormat: .dollars)
        },
        teach: { _ in
            "Both curves trace the same for decades, then at cash-out the taxable one loses \(EcilyFormat.currency(taxLoss)) off the top. Tax doesn't hurt while it's small. It hurts at the end, on the biggest number. Roth contributions also stay withdrawable, so it doubles as a backup fund."
        },
        honestyNote: "Modeled at 7% with ~15% federal long-term cap-gains and a small dividend drag. Your state may add more tax on top."
    )
}

// MARK: - ws_06 "Claim the Match" (dial). CLAIM THE MATCH
//
// First real job, $40,000 salary, employer matches 50% up to 6% of salary
// (max free match = $1,200/yr). You DIAL your contribution %. Below 6% you
// forfeit free match; that forfeited amount compounds at 7% for 10 years into
// real lost wealth. Losable move: dialing to 3% (or 0%) "to keep more cash."
private func ws06_claimTheMatch() -> DecisionConfig {
    let salary = 40_000.0
    let matchRate = 0.5        // employer matches 50%...
    let matchCap = 0.06        // ...up to 6% of salary
    let rate = 0.07
    let horizon = 10.0
    let maxMatch = matchCap * matchRate * salary   // $1,200

    return DecisionConfig(
        lessonID: "ws_06",
        archetype: .dial,
        eyebrow: "CLAIM THE MATCH",
        predictionPrompt: "Your job matches 50% of what you put in, up to 6% of your $40k salary. If you contribute 3% to keep more cash now, how much free money are you leaving behind?",
        predictionOptions: ["None", "A little", "Hundreds every year"],
        predictionAnswerIndex: 2,
        choiceSpace: .dial(range: 0...10, step: 1, initial: 3, format: .percent),
        actionPrompt: "Dial how much of your paycheck you contribute. The match is free money. Up to 6%.",
        simulate: { action in
            guard case .value(let contribPct) = action else {
                return DecisionOutcome(met: false, predicted: maxMatch, actual: 0, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Contribute 6%",
                                       prompt: "Contributing only 3%, how much free match do you forfeit?")
            }
            let pct = contribPct / 100.0
            let employerMatch = min(pct, matchCap) * matchRate * salary
            let leftOnTable = maxMatch - employerMatch
            // 10 years of forfeited annual match compounded at 7% (annuity).
            var lifetimeLost = 0.0
            for yr in 0..<Int(horizon) {
                lifetimeLost += leftOnTable * pow(1 + rate, horizon - 1 - Double(yr))
            }
            let met = leftOnTable < 0.5   // only 6%+ claims the full match

            let costString: String
            if met {
                costString = "You claimed the full \(EcilyFormat.currency(maxMatch)) match every year. A guaranteed 50% return before the market does anything."
            } else {
                costString = "At \(String(format: "%.0f", contribPct))% you only unlocked \(EcilyFormat.currency(employerMatch)) of the \(EcilyFormat.currency(maxMatch)) match. You left \(EcilyFormat.currency(leftOnTable)) of free money behind. About \(EcilyFormat.currency(lifetimeLost)) over 10 years. You took a voluntary pay cut."
            }

            return DecisionOutcome(
                met: met, predicted: maxMatch, actual: employerMatch, feltCost: leftOnTable,
                feltCostString: costString,
                choiceLabel: "\(String(format: "%.0f", contribPct))% contribution", bestLabel: "Contribute 6%",
                prompt: "Contributing only 3%, how much free match do you forfeit?",
                actualFormat: .dollars)
        },
        teach: { _ in
            "The match isn't a bonus for later. It's a guaranteed 50% return you grab on day one or forfeit forever. Stopping below 6% leaves \(EcilyFormat.currency(maxMatch)) of free money on the table every single year."
        },
        honestyNote: "Modeled: 50% match capped at 6% of a $40k salary, forfeited match compounded at 7% for 10 years. Real plans vary. Always contribute at least to the full match."
    )
}

// MARK: - ws_07 "Read the Fine Print" (fork). READ THE FINE PRINT
//
// Two funds hold the IDENTICAL S&P 500 stocks. ETF: 0.03% fee, no load.
// Mutual fund: 0.80% fee + 5% front-end load (and a flashier recent number,
// the bait). Commit $10,000, run 20 years at the same gross 7%. Losable move:
// chasing the loaded fund's headline number. The load + drag compound into a
// car's worth of lost wealth. The naive flat estimate is shown beside the real
// compounded gap to detonate "fees are small."
private func ws07_readTheFinePrint() -> DecisionConfig {
    let principal = 10_000.0
    let years = 20.0
    let gross = 0.07
    let etfFee = 0.0003
    let loadFee = 0.008
    let frontLoad = 0.05

    let etfFinal = principal * pow(1 + (gross - etfFee), years)
    let loadedInvested = principal * (1 - frontLoad)        // only $9,500 invested
    let loadedFinal = loadedInvested * pow(1 + (gross - loadFee), years)
    let realGap = etfFinal - loadedFinal
    // The tempting naive estimate: flat fee + load, no compounding.
    let naiveGap = loadFee * principal * years + frontLoad * principal   // ~$1,900

    let choices = [
        Choice(id: "etf",    label: "Fund A. ETF",         subtitle: "0.03% fee · no load", icon: "checkmark.seal.fill"),
        Choice(id: "loaded", label: "Fund B. Mutual fund", subtitle: "0.80% fee · 5% buy-in · bigger recent number", icon: "sparkles"),
    ]

    return DecisionConfig(
        lessonID: "ws_07",
        archetype: .fork,
        eyebrow: "READ THE FINE PRINT",
        predictionPrompt: "Two funds own the exact same 500 companies. One charges 0.03% a year. The other charges 0.80% plus a 5% buy-in. On $10,000 over 20 years, how far apart do they end?",
        predictionOptions: ["About $2,000", "Way more than that", "Basically the same"],
        predictionAnswerIndex: 1,
        choiceSpace: .fork(choices),
        actionPrompt: "Put $10,000 in one fund. Same stocks, same 7% gross. Run 20 years.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: etfFinal, actual: 0, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Fund A. The ETF",
                                       prompt: "How far apart do two identical funds end after 20 years of fees?")
            }
            let isETF = choice.id == "etf"
            let finalValue = isETF ? etfFinal : loadedFinal
            let met = isETF
            let cost = etfFinal - finalValue

            let costString: String
            if isETF {
                costString = "Lowest fee, no load: $10,000 grew to \(EcilyFormat.currency(etfFinal)). You kept the growth instead of handing it to the fund company."
            } else {
                costString = "The 5% load meant only \(EcilyFormat.currency(loadedInvested)) ever got invested, then 0.80% bled the growth rate for 20 years. You ended at \(EcilyFormat.currency(loadedFinal)). \(EcilyFormat.currency(cost)) behind, on the EXACT same companies. A naive guess said \(EcilyFormat.currency(naiveGap)); compounding made it \(EcilyFormat.currency(cost))."
            }

            return DecisionOutcome(
                met: met, predicted: etfFinal, actual: finalValue, feltCost: cost,
                feltCostString: costString,
                choiceLabel: isETF ? "Fund A (ETF)" : "Fund B (loaded)", bestLabel: "Fund A. The ETF",
                prompt: "How far apart do two identical funds end after 20 years of fees?",
                actualFormat: .dollars)
        },
        teach: { _ in
            "A fee isn't a one-time charge. It's a permanently slower growth rate. The naive guess was \(EcilyFormat.currency(naiveGap)); compounded over 20 years the real gap is \(EcilyFormat.currency(realGap)). Same stocks, a car's worth of wealth handed away."
        },
        honestyNote: "Modeled at 7% gross with the fee subtracted from the rate and a 5% front load. Real fund returns vary, but low-fee, no-load always wins the long game."
    )
}

// MARK: - ws_08 "Timing vs Rule" (dial). YOU CAN'T TIME IT
//
// On a scripted 24-month price chart you DIAL how many of the best months you'd
// miss by panic-selling (0..3). Even missing just the 3 best months erases most
// of two years of gains, because the best days hide right next to the worst.
// Losable move: believing you can step out and miss "only a few" days. The
// surviving value is recomputed live from the price array with the top months
// zeroed.
private func ws08_timingVsRule() -> DecisionConfig {
    // Fixed 24-month price array (deterministic, repeatable). Bottom at month 8.
    let prices: [Double] = [
        100, 96, 91, 88, 94, 89, 84, 80, 78, 83, 87, 92,
         95, 90, 97, 103, 99, 106, 110, 104, 112, 118, 121, 126
    ]
    let lump = 1200.0
    let finalPrice = prices.last!
    // Buy-and-hold all $1,200 at month 0, ride to the end.
    let buyHold = lump * finalPrice / prices[0]

    // Per-month single-step returns; the biggest ones are the "best days."
    func monthlyReturns() -> [Double] {
        var r: [Double] = []
        for i in 1..<prices.count { r.append(prices[i] / prices[i - 1]) }
        return r
    }

    return DecisionConfig(
        lessonID: "ws_08",
        archetype: .dial,
        eyebrow: "YOU CAN'T TIME IT",
        predictionPrompt: "If you'd panicked and missed just the 3 best months of these two years, how much of your gain survives?",
        predictionOptions: ["Most of it", "About half", "Almost none"],
        predictionAnswerIndex: 2,
        choiceSpace: .dial(range: 0...3, step: 1, initial: 0, format: .plain),
        actionPrompt: "You bought and held $1,200. Dial how many of the best months you'd miss by jumping out.",
        simulate: { action in
            guard case .value(let missCount) = action else {
                return DecisionOutcome(met: false, predicted: buyHold, actual: 0, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Stay in. Miss zero days",
                                       prompt: "Miss the 3 best months. How much gain survives?")
            }
            let n = Int(missCount.rounded())
            var returns = monthlyReturns()
            // Zero out (flatten to 1.0) the n biggest single-month returns.
            let topIndices = returns.enumerated()
                .sorted { $0.element > $1.element }
                .prefix(n)
                .map { $0.offset }
            for idx in topIndices { returns[idx] = 1.0 }
            let crippled = returns.reduce(lump) { $0 * $1 }

            let fullGain = buyHold - lump
            let survivingGain = crippled - lump
            let cost = buyHold - crippled
            // "Survived" = kept most of the gain (only missing zero does that).
            let met = n == 0

            let costString: String
            if n == 0 {
                costString = "Staying fully in: $1,200 became \(EcilyFormat.currency(buyHold)). You didn't have to guess the bottom. You just didn't leave."
            } else {
                let pctLeft = fullGain > 0 ? max(0, survivingGain / fullGain) : 0
                costString = "Miss the \(n) best month\(n == 1 ? "" : "s") and $1,200 drops to \(EcilyFormat.currency(crippled)). Only \(EcilyFormat.percentage(pctLeft)) of your gain survives. You lost \(EcilyFormat.currency(cost)) trying to dodge the scary days."
            }

            return DecisionOutcome(
                met: met, predicted: buyHold, actual: crippled, feltCost: cost,
                feltCostString: costString,
                choiceLabel: "miss \(n) best month\(n == 1 ? "" : "s")", bestLabel: "Stay in. Miss zero days",
                prompt: "Miss the 3 best months. How much gain survives?",
                actualFormat: .dollars)
        },
        teach: { _ in
            "The best days hide right next to the scary days. Leaving to dodge the crash dodges the recovery too. Missing just 3 months turns \(EcilyFormat.currency(buyHold)) into far less. A no-feelings rule beats your hand-timed guesses."
        },
        honestyNote: "Modeled on a fixed 24-month price path so it's repeatable. Real markets differ, but best/worst days really do cluster together."
    )
}

// MARK: - ws_09 "Match the Money" (sequence). TIME PICKS THE RUNG
//
// Three goals (concert next month, car in 2 years, retirement in 50 years).
// For each you tap the rung its money should live on: CHECKING / HYSA / INDEX.
// A mismatch fires a specific felt loss computed from the rung rate × the
// stated horizon. Losable move: short-deadline money on a high rung (a 20% dip
// the week of the show) or long-deadline money on a low rung (inflation erodes
// it for 50 years).
private func ws09_matchTheMoney() -> DecisionConfig {
    // Each round: pick the rung. options = [Checking 0%, HYSA ~4%, Index ~7%].
    // bestIndex is the right rung; costIfWrong seeds the recap weight.
    let rounds = [
        Round(id: "concert", prompt: "$150 concert money. Show is next month",
              options: ["Checking", "HYSA", "Index funds"], bestIndex: 0, costIfWrong: 30),
        Round(id: "car",     prompt: "$2,000 car fund. Buying in 2 years",
              options: ["Checking", "HYSA", "Index funds"], bestIndex: 1, costIfWrong: 400),
        Round(id: "retire",  prompt: "$100/mo retirement money. Won't touch for 50 years",
              options: ["Checking", "HYSA", "Index funds"], bestIndex: 2, costIfWrong: 355_000),
    ]

    return DecisionConfig(
        lessonID: "ws_09",
        archetype: .sequence,
        eyebrow: "TIME PICKS THE RUNG",
        predictionPrompt: "True or false: money you need in one month and money you won't touch for 50 years belong in the same place.",
        predictionOptions: ["True", "False"],
        predictionAnswerIndex: 1,
        choiceSpace: .sequence(rounds),
        actionPrompt: "Put each goal's money on the right rung. The deadline picks the rung.",
        simulate: { action in
            guard case .verdicts(let picks) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Match each rung to its deadline",
                                       prompt: "Do near-term and 50-year money belong in the same place?")
            }
            var totalCost = 0.0
            var firstMiss: String? = nil

            // Concert: $150, 1 month. Only the Index rung (2) carries the 20% dip.
            // An FDIC-insured HYSA can't fall 20% in a month, so HYSA stays safe.
            if picks.indices.contains(0), picks[0] == 2 {
                let loss = 150.0 * 0.20      // $30 vaporized right when needed
                totalCost += loss
                if firstMiss == nil {
                    firstMiss = "The $150 concert money sat in index funds and met a normal 20% dip the week of the show. $150 became \(EcilyFormat.currency(150 - loss)). You can't afford the tickets. A savings account would have held the line."
                }
            }
            // Car: $2,000, 2 years. Index → exposed to a bad year right at the deadline.
            if picks.indices.contains(1), picks[1] == 2 {
                let loss = 2000.0 * 0.18    // a down year lands inside your 2-yr window
                totalCost += loss
                if firstMiss == nil {
                    firstMiss = "Car money in stocks caught a down year at the 2-year mark. $2,000 became \(EcilyFormat.currency(2000 - loss)). Short deadlines can't wait for a recovery."
                }
            } else if picks.indices.contains(1), picks[1] == 0 {
                let loss = 2000.0 * (pow(1.04, 2) - 1)  // HYSA growth forgone in checking
                totalCost += loss
                if firstMiss == nil {
                    firstMiss = "Car money parked in 0% checking missed \(EcilyFormat.currency(loss)) of safe HYSA growth over 2 years."
                }
            }
            // Retirement: $100/mo, 50 years. Checking/HYSA → enormous forgone compounding.
            if picks.indices.contains(2), picks[2] != 2 {
                let monthly = 100.0, n = 50.0 * 12
                let fvIndex = monthly * (pow(1 + 0.07 / 12, n) - 1) / (0.07 / 12)   // ~$545k
                let altRate = picks[2] == 1 ? 0.04 : 0.0001
                let fvAlt = monthly * (pow(1 + altRate / 12, n) - 1) / (altRate / 12)
                let loss = fvIndex - fvAlt
                totalCost += loss
                if firstMiss == nil {
                    firstMiss = "50-year money on a low rung: \(EcilyFormat.currency(fvAlt)) instead of \(EcilyFormat.currency(fvIndex)) in an index. Inflation and forgone growth quietly ate \(EcilyFormat.currency(loss))."
                }
            }

            let met = totalCost < 0.5
            let costString = met
                ? "Every goal on the rung that matches its deadline. Short money safe, long money growing. Nothing got wrecked."
                : (firstMiss ?? "A goal sat on the wrong rung for its deadline.")

            return DecisionOutcome(
                met: met, predicted: 0, actual: totalCost, feltCost: totalCost,
                feltCostString: costString,
                choiceLabel: "your placements", bestLabel: "Match each rung to its deadline",
                prompt: "Do near-term and 50-year money belong in the same place?",
                actualFormat: .dollars)
        },
        teach: { _ in
            "Risk isn't a personality trait or a number to maximize. It's a clock. The SAME 20% dip is a discount on 50-year money and a disaster on next month's money. The deadline picks the rung."
        },
        honestyNote: "Modeled with ~4% HYSA and ~7% index over the stated horizons. Market-rate assumptions, not guarantees; short-term dips are normal."
    )
}

// MARK: - ws_10 "Build and Survive" (allocate). THE CAPSTONE
//
// Allocate $10,000 across a tech name, healthcare, consumer, an index fund, and
// bonds, then run ONE scripted volatile month where the tech name tanks -30%.
// Race the S&P benchmark (-7% that month). Losable move: concentrating (>50%
// in one name). The bad-news week guts you while a spread barely flinches.
// Re-tests diversification (ws_03), risk-time (ws_09), and not-timing (ws_08).
private func ws10_buildAndSurvive() -> DecisionConfig {
    let total = 10_000.0
    // One scripted volatile month. Multiplicative factors per asset.
    let factors: [String: Double] = [
        "tech":       0.70,   // -30% on bad news
        "healthcare": 1.02,
        "consumer":   1.05,
        "index":      0.93,   // tracks the S&P that month, the diversified anchor
        "bonds":      1.01,
    ]
    let benchFactor = 0.93                  // S&P that month: -7%
    let benchmarkEnd = total * benchFactor  // $9,300

    let buckets = [
        Bucket(id: "tech",       label: "The tech stock you love", subtitle: "high upside, high drama", rate: 0,    icon: "flame.fill"),
        Bucket(id: "healthcare", label: "Healthcare name",         subtitle: "defensive, steady",        rate: 0,    icon: "cross.case.fill"),
        Bucket(id: "consumer",   label: "Consumer name",           subtitle: "everyday spending",        rate: 0,    icon: "cart.fill"),
        Bucket(id: "index",      label: "Index fund",              subtitle: "owns 500 companies",       rate: 0,    icon: "chart.bar.fill"),
        Bucket(id: "bonds",      label: "Bonds",                   subtitle: "ballast, barely moves",    rate: 0.03, icon: "doc.text.fill"),
    ]

    return DecisionConfig(
        lessonID: "ws_10",
        archetype: .allocate,
        eyebrow: "THE CAPSTONE",
        predictionPrompt: "You're putting all $10,000 into the one company you love most. The next month is bumpy. Will you beat the boring index that owns 500 companies?",
        predictionOptions: ["Yes, I'll beat it", "No, one bad week wrecks me", "It'll be a tie"],
        predictionAnswerIndex: 1,
        choiceSpace: .allocate(buckets, total: total),
        actionPrompt: "Build your $10,000 portfolio across the five. Then survive one volatile month and race the S&P.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: benchmarkEnd, actual: 0, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Spread across 4+ assets",
                                       prompt: "All-in on one stock vs the index. Survive the bumpy month?")
            }
            var portfolioEnd = 0.0
            for (id, amount) in split { portfolioEnd += amount * (factors[id] ?? 1.0) }

            let dominant = split.max(by: { $0.value < $1.value })
            let domShare = (dominant?.value ?? 0) / total
            let concentrated = domShare > 0.50
            let usedAssets = split.filter { $0.value > 0.5 }.count
            let spreadWide = usedAssets >= 4
            let beatBenchmark = portfolioEnd > benchmarkEnd
            // Capstone pass: beat the index, not over-concentrated, AND truly
            // spread (4+ assets) so a 2-asset 50/50 split can't sneak through.
            let met = beatBenchmark && !concentrated && spreadWide
            let cost = max(0, benchmarkEnd - portfolioEnd)
            let domLabel = buckets.first(where: { $0.id == dominant?.key })?.label ?? "one name"

            let costString: String
            if concentrated && (dominant?.key == "tech") {
                costString = "All your weight on \(domLabel). The -30% news week turned $10,000 into \(EcilyFormat.currency(portfolioEnd)). The index you raced sat at \(EcilyFormat.currency(benchmarkEnd)). One bad week, one story, wrecked you."
            } else if concentrated {
                costString = "Over half on \(domLabel). Too much riding on one story. You ended \(EcilyFormat.currency(portfolioEnd)) vs the index's \(EcilyFormat.currency(benchmarkEnd)). Spread it out so no single week can take you down."
            } else if !beatBenchmark {
                costString = "Your spread landed at \(EcilyFormat.currency(portfolioEnd)), just under the index's \(EcilyFormat.currency(benchmarkEnd)). Lean a bit more on the defensive names that held the line."
            } else if !spreadWide {
                costString = "You beat the index at \(EcilyFormat.currency(portfolioEnd)), but only \(usedAssets) names carried it. That worked this month. Spread across 4+ so no single week can take you down."
            } else {
                costString = "Spread wide, you ended \(EcilyFormat.currency(portfolioEnd)). Above the S&P's \(EcilyFormat.currency(benchmarkEnd)). The tech name tanked and the rest of your portfolio held the line."
            }

            return DecisionOutcome(
                met: met, predicted: benchmarkEnd, actual: portfolioEnd, feltCost: cost,
                feltCostString: costString,
                choiceLabel: concentrated ? "mostly \(domLabel)" : "a spread portfolio",
                bestLabel: "Spread across 4+ assets",
                prompt: "All-in on one stock vs the index. Survive the bumpy month?",
                actualFormat: .dollars)
        },
        teach: { _ in
            "Diversification isn't caution. It's what lets you survive the one week you didn't see coming. The all-in bet got gutted to far below the \(EcilyFormat.currency(benchmarkEnd)) index; a spread barely flinched. You just felt it with fake money so you never learn it with real money."
        },
        honestyNote: "Modeled as one scripted volatile month so it's repeatable. Real months differ, but one story should never be able to take you down."
    )
}

// MARK: - ws_11 "Lend It Out" (fork). LEND IT OUT
//
// Car money you need in 18 months. Park it in a 1-year Treasury that pays a
// guaranteed 4% (matures right at your deadline), or chase stocks that can drop
// the week you have to sell. The scripted year takes stocks DOWN 20% right at
// the deadline. Losable move: putting a hard-deadline car fund in stocks. The
// guaranteed-bond path can't fall, so a real winning path exists; the stock
// path produces a real dollar shortfall.
private func ws11_lendItOut() -> DecisionConfig {
    let carMoney = 5000.0
    let bondRate = 0.04         // 1-year Treasury, held to maturity
    let bondTerm = 1.5          // 18 months to the deadline
    let stockDrop = 0.20        // a normal down year lands right at the deadline

    // Guaranteed: simple interest to the deadline, can't fall (held to maturity).
    let bondEnd = carMoney * (1 + bondRate * bondTerm)   // 5000 * 1.06 = 5300
    // Stocks: a -20% year lands exactly when you must sell.
    let stockEnd = carMoney * (1 - stockDrop)            // 5000 * 0.80 = 4000

    let choices = [
        Choice(id: "bond",  label: "1-year Treasury",  subtitle: "guaranteed 4%, matures at your deadline", icon: "lock.shield.fill"),
        Choice(id: "stock", label: "Stock index fund",  subtitle: "could be up, could be down on sale day",  icon: "chart.line.uptrend.xyaxis"),
    ]

    return DecisionConfig(
        lessonID: "ws_11",
        archetype: .fork,
        eyebrow: "LEND IT OUT",
        predictionPrompt: "You need your $5,000 car money in 18 months, no wiggle room. Where does a hard deadline belong?",
        predictionOptions: ["A guaranteed bond that matures on time", "Stocks, for the higher return", "It doesn't matter"],
        predictionAnswerIndex: 0,
        choiceSpace: .fork(choices),
        actionPrompt: "Park your $5,000 car fund. You're buying the car in 18 months. Pick the home, then run the year.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: bondEnd, actual: 0, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "1-year Treasury",
                                       prompt: "Where does hard-deadline car money belong?")
            }
            let isBond = choice.id == "bond"
            let finalValue = isBond ? bondEnd : stockEnd
            let met = isBond                       // only the guaranteed path clears the deadline
            let cost = max(0, bondEnd - finalValue)

            let costString: String
            if isBond {
                costString = "The 1-year Treasury matured right at your deadline. Your $5,000 grew to \(EcilyFormat.currency(bondEnd)), guaranteed. You drove off the lot with money to spare."
            } else {
                costString = "Stocks dropped \(String(format: "%.0f", stockDrop * 100))% the month you had to sell. Your $5,000 became \(EcilyFormat.currency(stockEnd)). \(EcilyFormat.currency(cost)) short of the guaranteed bond, and short of the car. A hard deadline can't wait for a recovery."
            }

            return DecisionOutcome(
                met: met, predicted: bondEnd, actual: finalValue, feltCost: cost,
                feltCostString: costString,
                choiceLabel: isBond ? "1-year Treasury" : "Stock index fund",
                bestLabel: "1-year Treasury",
                prompt: "Where does hard-deadline car money belong?",
                actualFormat: .dollars)
        },
        teach: { _ in
            "A bond is a loan with a maturity date you can aim at a deadline. Money you need on a fixed date belongs in something guaranteed to be there, not in stocks that can drop \(String(format: "%.0f", stockDrop * 100))% the week you have to sell. The guaranteed \(EcilyFormat.currency(bondEnd)) beats a coin-flip \(EcilyFormat.currency(stockEnd))."
        },
        honestyNote: "Modeled with a guaranteed 4% Treasury held to maturity vs a scripted -20% stock year at the deadline. Real returns vary, but a hard deadline can't ride out a drawdown."
    )
}

// MARK: - ws_12 "Hold for the Rate" (fork)
//
// A $2,000 ETF grew to $3,000: a $1,000 gain. Selling at month 11 makes it
// SHORT-term, taxed at the ordinary 12% bracket = $120. Holding two more months
// to cross one year makes it LONG-term, and at low income the long-term rate is
// 0% = $0. The third move ("it's tax-free, spend it") is the blindside: the
// short-term gain is real and unbudgeted. Rate × gain, real holding-period logic.
private func ws12_holdForTheRate() -> DecisionConfig {
    let basis = 2_000.0
    let saleValue = 3_000.0
    let gain = saleValue - basis             // $1,000 realized gain
    let ordinaryRate = 0.12                  // short-term = ordinary bracket (young earner)
    let longTermRate = 0.0                   // 0% LTCG bracket at low taxable income (2026)

    let shortTax = gain * ordinaryRate       // $120
    let longTax  = gain * longTermRate       // $0

    let choices = [
        Choice(id: "long",  label: "Wait to 13 months, then sell",
               subtitle: "long-term: 0/15/20%", icon: "calendar.badge.clock"),
        Choice(id: "short", label: "Sell now at 11 months",
               subtitle: "short-term: ordinary rate", icon: "bolt"),
        Choice(id: "spend", label: "Sell and spend it, gains are free money",
               subtitle: "ignore the tax", icon: "cart"),
    ]

    return DecisionConfig(
        lessonID: "ws_12",
        archetype: .fork,
        eyebrow: "MIND THE CALENDAR",
        predictionPrompt: "Your ETF gained $1,000. How is that taxed if you sell at 11 months versus 13 months?",
        predictionOptions: ["Same either way, a gain is a gain", "11 months is taxed less", "13 months is taxed less"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(choices),
        actionPrompt: "Decide when you sell. Then the holding period sets the rate.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: longTax, actual: longTax, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Hold past 1 year, then sell",
                                       prompt: "$1,000 gain: 11 months or 13 months?")
            }
            let actual: Double        // tax actually paid on the gain
            let cost: Double          // extra paid vs. the long-term path
            let met: Bool
            let felt: String
            switch choice.id {
            case "short":
                actual = shortTax; cost = shortTax - longTax; met = false
                felt = "Sold at 11 months, the $1,000 gain is SHORT-term, taxed like a paycheck at your \(EcilyFormat.percentage(ordinaryRate, decimals: 0)) bracket = \(EcilyFormat.currency(shortTax)). Two more months would have made it long-term: \(EcilyFormat.currency(longTax)) at your income. The calendar cost you \(EcilyFormat.currency(cost))."
            case "spend":
                actual = shortTax; cost = shortTax - longTax; met = false
                felt = "A realized gain in a brokerage isn't free money. Sold short-term, you owe \(EcilyFormat.currency(shortTax)) in April, and you already spent it. Holding past one year would have made the same gain long-term and tax-free at your income. The surprise bill: \(EcilyFormat.currency(shortTax))."
            default:
                actual = longTax; cost = 0; met = true
                felt = "Held past one year, the $1,000 becomes a LONG-term gain. At your income the long-term rate is 0%, so the tax is \(EcilyFormat.currency(longTax)). The exact same gain, taxed at nothing, because you crossed the one-year line."
            }
            return DecisionOutcome(
                met: met, predicted: longTax, actual: actual,
                feltCost: cost, feltCostString: felt,
                choiceLabel: choice.label, bestLabel: "Hold past 1 year, then sell",
                prompt: "$1,000 gain: short-term vs long-term tax?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Sell within a year and the gain is taxed like a paycheck (\(EcilyFormat.percentage(ordinaryRate, decimals: 0)) = \(EcilyFormat.currency(shortTax))). Hold past one year and it's long-term, taxed at 0/15/20%, and at your income that's \(EcilyFormat.currency(longTax)). Same $1,000 gain. The holding period set the tax."
        },
        honestyNote: "Modeled at a 12% ordinary bracket and the 0% long-term rate (taxable income under ~$48,350 single, 2026). Higher incomes pay 15% or 20% long-term. Gains inside a Roth IRA or 401k aren't taxed at all. Verify current brackets at IRS.gov."
    )
}
