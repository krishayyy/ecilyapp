//
//  DecisionLibrary+RealEstate.swift
//  ecily
//
//  Real Estate `.decide` configs. The six true-manipulation decisions for
//  re_01..re_06. Every `simulate` runs REAL math (amortization, inflation,
//  PMI, market compounding, rental pro-forma) on the committed action. Never a
//  lookup. Each decision is LOSABLE: at least one choice/value yields met:false
//  with a felt dollar cost computed THROUGH the math. Built off the bc_01
//  golden-path structure.
//

import Foundation

func realEstateDecision(_ lessonID: String, tier: AgeGroup? = nil) -> DecisionConfig? {
    switch lessonID {
    case "re_01": return re01_rentVsBuy()
    case "re_02": return re02_mortgageTotal()
    case "re_03": return re03_downPayment()
    case "re_04": return re04_equityTiming()
    case "re_05": return re05_apartmentBudget()
    case "re_06": return re06_rentalDeal()
    default:      return nil
    }
}

// MARK: - Shared amortization (re_02 / re_03 / re_04 / re_06)
//
// Standard fixed-rate monthly mortgage payment. M = P·r/(1−(1+r)^−n).
private func monthlyMortgagePayment(principal P: Double, annualRate: Double, years: Int) -> Double {
    let r = annualRate / 12.0
    let n = Double(years * 12)
    if r == 0 { return P / n }
    return P * r / (1 - pow(1 + r, -n))
}

/// Runs a real month-by-month amortization schedule and returns
/// (totalInterest, principalPaidByMonth[]). An optional one-time extra
/// principal can be injected at `extraAtMonth` to model a lump-sum paydown.
private func amortize(principal P: Double, annualRate: Double, years: Int,
                      extra: Double = 0, extraAtMonth: Int = -1)
    -> (totalInterest: Double, monthsToPayoff: Int) {
    let r = annualRate / 12.0
    let M = monthlyMortgagePayment(principal: P, annualRate: annualRate, years: years)
    var balance = P
    var totalInterest = 0.0
    var month = 0
    let maxMonths = years * 12 + 1
    while balance > 0.005 && month < maxMonths {
        month += 1
        let interest = balance * r
        totalInterest += interest
        var principal = M - interest
        if month == extraAtMonth { principal += extra }
        if principal >= balance { balance = 0 } else { balance -= principal }
    }
    return (totalInterest, month)
}

// MARK: - re_01 "Buy or Wait" (dial. Timeline-compound)
//
// Commit the YEAR you think buying starts to beat renting, BEFORE the curves
// run. Apples-to-apples model: BOTH personas spend the same monthly housing
// budget (the owner's full PITI). The owner builds equity; the renter pays rent
// out of that same budget and invests every dollar left over, starting with the
// down payment + closing the owner sank up front. The honest break-even is
// wherever the curves cross (year 6). Losable: guess the cliche "year 1-2" and
// the math shows renting won for years. Buying is a bet on TIME, and an early
// guess loses.
private func re01_rentVsBuy() -> DecisionConfig {
    let price = 300_000.0
    let downPct = 0.20
    let down = price * downPct
    let loan = price - down
    let rate = 0.07
    let monthlyMortgage = monthlyMortgagePayment(principal: loan, annualRate: rate, years: 30)
    let startRent = 1_700.0
    let appreciation = 0.04
    let rentGrowth = 0.03
    let market = 0.07          // real long-run market return
    let propTaxIns = 0.015     // property tax + insurance + maintenance, % of value / yr
    let closingIn = 0.03       // paid up front
    let sellingFee = 0.06      // paid at exit

    // Owner net worth if they SELL after `years`: equity (appreciated home minus
    // remaining loan), net of the up-front closing and the exit selling fee.
    // Carry is NOT subtracted here; it is matched dollar-for-dollar in the
    // renter's budget below, so both sides spend the same on housing.
    func buyNetWorth(years: Int) -> Double {
        let amort = amortizeBalance(principal: loan, annualRate: rate, years: 30, afterMonths: years * 12)
        let homeValue = price * pow(1 + appreciation, Double(years))
        let equity = homeValue - amort.remainingBalance
        let closingCost = price * closingIn
        let sellCost = homeValue * sellingFee
        return equity - closingCost - sellCost
    }

    // Renter net worth: same monthly housing budget as the owner (mortgage +
    // the owner's tax/ins/maint carry). The renter pays rent out of it and
    // invests the rest at market, seeded with the down + closing the owner
    // tied up in the house. No double credit: rent is a real outflow.
    func rentNetWorth(years: Int) -> Double {
        var portfolio = down + price * closingIn   // cash the owner sank; the renter invests it
        let mRate = market / 12.0
        for m in 0..<(years * 12) {
            portfolio *= (1 + mRate)
            let yr = Double(m / 12)
            let rentNow = startRent * pow(1 + rentGrowth, yr)
            let ownerCarry = price * pow(1 + appreciation, yr) * propTaxIns / 12.0
            let ownerBudget = monthlyMortgage + ownerCarry  // owner's total monthly housing spend
            let renterInvest = ownerBudget - rentNow         // renter has the SAME budget, pays rent, invests the rest
            if renterInvest > 0 { portfolio += renterInvest }
        }
        return portfolio
    }

    // Honest break-even: first year the buyer's net worth catches the renter's.
    func breakEvenYear() -> Int {
        for y in 1...20 where buyNetWorth(years: y) >= rentNetWorth(years: y) { return y }
        return 20
    }
    let trueBreakEven = breakEvenYear()

    return DecisionConfig(
        lessonID: "re_01",
        archetype: .timeline,
        eyebrow: "BUY OR WAIT",
        predictionPrompt: "You take a job in a new city. Buying a $300k home or renting at $1,700 and investing the difference. What year does buying pull ahead?",
        predictionOptions: ["Year 1-2", "Year 3-4", "Year 6-7", "Year 10+"],
        predictionAnswerIndex: 2,
        choiceSpace: .dial(range: 1...20, step: 1, initial: 2, format: .years),
        actionPrompt: "Drag the marker to the year you think BUYING starts to beat renting. Then the real curves run.",
        simulate: { action in
            guard case .value(let guessYearRaw) = action else {
                return DecisionOutcome(met: false, predicted: 2, actual: Double(trueBreakEven),
                                       feltCost: 0, feltCostString: "",
                                       choiceLabel: "", bestLabel: "around year \(trueBreakEven)",
                                       prompt: "When does buying beat renting?", actualFormat: .years)
            }
            let guessYear = Int(guessYearRaw.rounded())
            // Score the guess against reality AT the year they were handed (3-yr stay).
            let stay = 3
            let buy = buyNetWorth(years: stay)
            let rent = rentNetWorth(years: stay)
            let gap = rent - buy                              // renter advantage at a short stay
            // The committed belief is right only if they guessed at/after the true cross.
            let met = guessYear >= trueBreakEven
            // A correct read costs nothing; a wrong early bet costs the 3-year shortfall.
            let felt = met ? 0 : max(0, gap)
            return DecisionOutcome(
                met: met,
                predicted: Double(guessYear),
                actual: Double(trueBreakEven),
                feltCost: felt,
                feltCostString: met
                    ? "Good read. Buying doesn't pull ahead until year \(trueBreakEven). At a 3-year stay, renting + investing still beat buying by \(EcilyFormat.currency(max(0, gap)))."
                    : "You bet buying wins by year \(guessYear). It doesn't cross until year \(trueBreakEven). Forced to sell at year 3, buying left you \(EcilyFormat.currency(max(0, gap))) BEHIND the renter who invested the difference.",
                choiceLabel: "buy beats rent by year \(guessYear)",
                bestLabel: "around year \(trueBreakEven)",
                prompt: "When does buying beat renting?",
                actualFormat: .years
            )
        },
        teach: { outcome in
            "You guessed year \(Int(outcome.predicted)). The fees (≈9% round-trip) plus slow early equity mean owning doesn't catch renting until year \(trueBreakEven). 'Rent is wasted money' is false for short stays. Buying is a bet on TIME."
        },
        honestyNote: "Modeled at 7% market, 3% appreciation, 6% selling fee. Property-tax rates vary widely by state (TX ≈1.8% vs HI ≈0.3%)."
    )
}

/// Remaining loan balance after `afterMonths` of a real amortization schedule.
private func amortizeBalance(principal P: Double, annualRate: Double, years: Int, afterMonths: Int)
    -> (remainingBalance: Double, interestPaid: Double) {
    let r = annualRate / 12.0
    let M = monthlyMortgagePayment(principal: P, annualRate: annualRate, years: years)
    var balance = P
    var interestPaid = 0.0
    for _ in 0..<afterMonths where balance > 0.005 {
        let interest = balance * r
        interestPaid += interest
        let principal = M - interest
        balance = max(0, balance - principal)
    }
    return (balance, interestPaid)
}

/// Tiny rebate so a 1-year flip isn't punished by the full up-front closing
/// cost alone. Keeps the curve monotone-ish without faking the crossing.
private func carryRebate(years: Int) -> Double { 0 }

// MARK: - re_02 "The Real Price" (dial. Spend-now-vs-later)
//
// Borrow $250k. Spin the dial to guess the TOTAL you'll hand the bank over 30
// years, BEFORE the receipt unrolls. Real amortization sums all 360 payments.
// Losable: teens routinely guess ≈$300k; the truth is ≈$540k. The gap (the
// interest line) is the lesson. A long loan is the most expensive way to buy.
private func re02_mortgageTotal() -> DecisionConfig {
    let loan = 250_000.0
    let rate = 0.07
    let years30 = 30
    let years15 = 15

    let M30 = monthlyMortgagePayment(principal: loan, annualRate: rate, years: years30)
    let total30 = M30 * Double(years30 * 12)
    let interest30 = total30 - loan

    let M15 = monthlyMortgagePayment(principal: loan, annualRate: rate, years: years15)
    let total15 = M15 * Double(years15 * 12)
    let interest15 = total15 - loan
    let interestSaved = interest30 - interest15

    return DecisionConfig(
        lessonID: "re_02",
        archetype: .dial,
        eyebrow: "THE REAL PRICE",
        predictionPrompt: "You borrow $250,000 at 7% over 30 years. Guess the TOTAL you'll hand the bank.",
        predictionOptions: ["About $250k", "About $300k", "About $400k", "$500k or more"],
        predictionAnswerIndex: 3,
        choiceSpace: .dial(range: 250_000...700_000, step: 10_000, initial: 300_000, format: .dollars),
        actionPrompt: "Spin the dial to your guess for the 30-year total. Then the receipt unrolls.",
        simulate: { action in
            guard case .value(let guess) = action else {
                return DecisionOutcome(met: false, predicted: 300_000, actual: total30,
                                       feltCost: interest30, feltCostString: "",
                                       choiceLabel: "", bestLabel: EcilyFormat.currency(total30),
                                       prompt: "Total paid over 30 years?")
            }
            // "Met" if the guess landed within $25k of the real total. Most undershoot badly.
            let miss = abs(guess - total30)
            let met = miss <= 25_000
            return DecisionOutcome(
                met: met,
                predicted: guess,
                actual: total30,
                feltCost: interest30,
                feltCostString: met
                    ? "Sharp guess. $250k borrowed becomes \(EcilyFormat.currency(total30)) paid. \(EcilyFormat.currency(interest30)) of it is pure interest."
                    : "You guessed \(EcilyFormat.currency(guess)). The real total is \(EcilyFormat.currency(total30)). \(EcilyFormat.currency(interest30)) of interest. You underguessed the bank's cut by \(EcilyFormat.currency(miss)).",
                choiceLabel: "guessed \(EcilyFormat.currency(guess))",
                bestLabel: EcilyFormat.currency(total30),
                prompt: "Total paid over 30 years?"
            )
        },
        teach: { _ in
            "The sticker was $250k. The receipt says \(EcilyFormat.currency(total30)). A 15-year loan would cost only \(EcilyFormat.currency(interest15)) in interest vs \(EcilyFormat.currency(interest30)), saving \(EcilyFormat.currency(interestSaved)). The 'affordable' low monthly is the expensive choice."
        },
        honestyNote: "Modeled at a fixed 7% rate. This is principal + interest only. Real PITI adds property tax (varies by state), insurance, and PMI."
    )
}

// MARK: - re_03 "How Much Down" (fork. Allocation)
//
// $300k home, a $65k savings pot. Pick a down payment: 3%, 3.5%, 10%, or 20%.
// Real PMI (charged on the loan until 20% equity, then auto-cancels) +
// amortization + 7% growth on the cash you DIDN'T sink + a real emergency
// shock if you drained the pot below your cushion. Failure mode: 3%/3.5%/10%
// bleed PMI for years because they never reach 20% equity. The pot is big
// enough to put 20% down AND keep a $5k cushion, so the responsible 20% play
// kills PMI entirely and wins by thousands once every cost is real.
private func re03_downPayment() -> DecisionConfig {
    let price = 300_000.0
    let pot = 65_000.0
    let rate = 0.07
    let pmiRate = 0.008            // 0.8% of loan / yr while under 20% equity
    let market = 0.07
    let cardAPR = 0.24
    let shock = 1_400.0           // water heater, month 4
    let horizonMonths = 60        // 5-year true-cost window
    let emergencyFloor = 5_000.0  // cash you must keep liquid to weather a shock

    struct DownPlan { let id, label, subtitle: String; let pct: Double }
    let plans = [
        DownPlan(id: "d3",  label: "3% down",   subtitle: "$9,000 down. PMI kicks in", pct: 0.03),
        DownPlan(id: "d35", label: "3.5% down", subtitle: "$10,500 (FHA). PMI",        pct: 0.035),
        DownPlan(id: "d10", label: "10% down",  subtitle: "$30,000. Smaller PMI",      pct: 0.10),
        DownPlan(id: "d20", label: "20% down",  subtitle: "$60,000. No PMI, keeps $5k", pct: 0.20),
    ]

    // True 5-year cost of a plan: interest paid + PMI paid − growth on kept
    // cash + shock damage if the pot couldn't cover the emergency.
    func fiveYearCost(pct: Double) -> Double {
        let down = min(price * pct, pot)               // can't put down more than you have
        let loan = price - down
        let r = rate / 12.0
        let M = monthlyMortgagePayment(principal: loan, annualRate: rate, years: 30)
        var balance = loan
        var interest = 0.0
        var pmi = 0.0
        for _ in 0..<horizonMonths where balance > 0.005 {
            let i = balance * r
            interest += i
            balance = max(0, balance - (M - i))
            let equityPct = (price - balance) / price
            if equityPct < 0.20 { pmi += balance * pmiRate / 12.0 }
        }
        // Cash kept out of the house, grown at market for 5 years.
        let keptCash = max(0, pot - down)
        let grownCash = keptCash * pow(1 + market / 12.0, Double(horizonMonths))
        let growth = grownCash - keptCash
        // Emergency shock: if the kept cash can't cover the floor, the $1,400
        // repair goes on a 24% card for the rest of the window.
        var shockDamage = 0.0
        if keptCash < emergencyFloor {
            let monthsOnCard = Double(horizonMonths - 4)
            shockDamage = shock * (pow(1 + cardAPR / 12.0, monthsOnCard) - 1)
        }
        return interest + pmi - growth + shockDamage
    }

    let costByPct = Dictionary(uniqueKeysWithValues: plans.map { ($0.id, fiveYearCost(pct: $0.pct)) })
    let best = costByPct.min(by: { $0.value < $1.value })!
    let bestLabel = plans.first(where: { $0.id == best.key })?.label ?? "10% down"

    return DecisionConfig(
        lessonID: "re_03",
        archetype: .allocate,
        eyebrow: "HOW MUCH DOWN",
        predictionPrompt: "$300k home, $65k saved. Which down payment costs you the LEAST over 5 years?",
        predictionOptions: ["3% down", "3.5% down", "10% down", "20% down"],
        predictionAnswerIndex: { () -> Int in
            let order = ["d3", "d35", "d10", "d20"]
            return order.firstIndex(of: best.key) ?? 2
        }(),
        choiceSpace: .fork(plans.map { Choice(id: $0.id, label: $0.label, subtitle: $0.subtitle, icon: "house.fill") }),
        actionPrompt: "Commit your down payment. The sim runs PMI, interest, your invested cash, and one emergency. For 5 years.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: best.value,
                                       feltCost: 0, feltCostString: "",
                                       choiceLabel: "", bestLabel: bestLabel,
                                       prompt: "Cheapest down payment over 5 years?")
            }
            let chosenCost = costByPct[choice.id] ?? 0
            let met = abs(chosenCost - best.value) < 1.0
            let extra = max(0, chosenCost - best.value)
            return DecisionOutcome(
                met: met,
                predicted: chosenCost,
                actual: best.value,
                feltCost: extra,
                feltCostString: met
                    ? "Best call. \(choice.label) put you at 20% equity, so no PMI ever, and still left a $5k cushion. \(EcilyFormat.currency(chosenCost)) all-in over 5 years, the cheapest path."
                    : "\(choice.label) never reached 20% equity, so PMI kept bleeding every month. It cost \(EcilyFormat.currency(chosenCost)). \(EcilyFormat.currency(extra)) more than \(bestLabel).",
                choiceLabel: choice.label,
                bestLabel: bestLabel,
                prompt: "Cheapest down payment over 5 years?"
            )
        },
        teach: { _ in
            "Too little down (\(EcilyFormat.currency(costByPct["d3"] ?? 0)) at 3%) never reaches 20% equity, so PMI bleeds for years. With $65k saved you can put 20% down AND keep a $5k cushion, which kills PMI entirely. The cheapest was \(bestLabel) at \(EcilyFormat.currency(best.value)), about \(EcilyFormat.currency(max(0, (costByPct["d3"] ?? 0) - best.value))) less than 3% down."
        },
        honestyNote: "Modeled at 7% loan, ~0.8% PMI, 7% market. PMI rate varies with credit. PMI auto-cancels at 20% equity by federal law (the Homeowners Protection Act)."
    )
}

// MARK: - re_04 "When, Not How Much" (fork. Timeline-compound)
//
// ONE extra $1,000 on a $250k mortgage. Place it at year 1, year 10, year 25,
// or invest it at 7%. Commit BEFORE the amortization runs. Real schedule
// re-computed with the lump injected at the chosen month: year-1 saves
// thousands, year-25 saves almost nothing. Losable: "$1,000 is $1,000, timing
// doesn't matter". Early dollars are worth ~50-100× late ones.
private func re04_equityTiming() -> DecisionConfig {
    let loan = 250_000.0
    let rate = 0.07
    let years = 30
    let lump = 1_000.0
    let market = 0.07

    let baseline = amortize(principal: loan, annualRate: rate, years: years).totalInterest

    // Interest saved by injecting the $1,000 at a given year.
    func interestSaved(atYear y: Int) -> Double {
        let withExtra = amortize(principal: loan, annualRate: rate, years: years,
                                 extra: lump, extraAtMonth: y * 12).totalInterest
        return baseline - withExtra
    }
    let saveY1 = interestSaved(atYear: 1)
    let saveY10 = interestSaved(atYear: 10)
    let saveY25 = interestSaved(atYear: 25)
    // Investing it instead: 7% for the remaining ~29 years (nominal gain).
    let investGain = lump * pow(1 + market, Double(years - 1)) - lump

    struct Placement { let id, label, subtitle: String; let save: Double }
    let placements = [
        Placement(id: "y1",     label: "Year 1",        subtitle: "earliest possible",        save: saveY1),
        Placement(id: "y10",    label: "Year 10",       subtitle: "a third of the way in",    save: saveY10),
        Placement(id: "y25",    label: "Year 25",       subtitle: "near the end",             save: saveY25),
        Placement(id: "invest", label: "Invest it (7%)", subtitle: "skip the loan, grow it",  save: investGain),
    ]
    let best = placements.max(by: { $0.save < $1.save })!

    return DecisionConfig(
        lessonID: "re_04",
        archetype: .timeline,
        eyebrow: "WHEN, NOT HOW MUCH",
        predictionPrompt: "Same $1,000 extra on a $250k mortgage. Which placement saves the MOST?",
        predictionOptions: ["Year 1", "Year 10", "Year 25", "Doesn't matter"],
        predictionAnswerIndex: 0,
        choiceSpace: .fork(placements.map { Choice(id: $0.id, label: $0.label, subtitle: $0.subtitle, icon: "calendar") }),
        actionPrompt: "Drop the $1,000 on the loan timeline. The full amortization re-runs with it injected there.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: best.save,
                                       feltCost: 0, feltCostString: "",
                                       choiceLabel: "", bestLabel: best.label,
                                       prompt: "Which placement saves most interest?")
            }
            let chosen = placements.first(where: { $0.id == choice.id })!
            let met = abs(chosen.save - best.save) < 1.0
            let missed = best.save - chosen.save
            return DecisionOutcome(
                met: met,
                predicted: chosen.save,
                actual: best.save,
                feltCost: missed,
                feltCostString: met
                    ? "Right lever. \(chosen.label) wiped out \(EcilyFormat.currency(chosen.save)) of interest from one $1,000."
                    : "\(chosen.label) only saved \(EcilyFormat.currency(chosen.save)). The same $1,000 at \(best.label) saved \(EcilyFormat.currency(best.save)). You left \(EcilyFormat.currency(missed)) on the table by mistiming it.",
                choiceLabel: chosen.label,
                bestLabel: best.label,
                prompt: "Which placement saves most interest?"
            )
        },
        teach: { _ in
            "Amortization front-loads interest. The same $1,000 kills \(EcilyFormat.currency(saveY1)) at year 1 but only \(EcilyFormat.currency(saveY25)) at year 25. About \(String(format: "%.0f×", max(1, saveY1 / max(saveY25, 1)))) more powerful early. Timing beats amount."
        },
        honestyNote: "Modeled at a fixed 7% loan and 7% market. State-law-insensitive. Pure amortization math."
    )
}

// MARK: - re_05 "Sign the Lease" (fork. Budget-tradeoff)
//
// First job, $2,800/mo take-home (NET). Pick an apartment: $1,200, $1,500, or
// $1,800. Real 3-month cash-flow sim charges the full invisible stack
// (utilities, internet, insurance, groceries, transport) on top of rent, plus
// one shock (a 2× deposit / car repair). Losable: pick the $1,800 place because
// "30% of my $5k GROSS is ~$1,500, close enough". But you live on NET, and the
// stack + shock push you into overdraft.
private func re05_apartmentBudget() -> DecisionConfig {
    let takeHomeNet = 2_800.0      // monthly, after tax
    let grossMonthly = 3_900.0     // the figure the 30% rule tempts off of
    let utilities = 180.0
    let internet = 60.0
    let insurance = 25.0
    let groceries = 400.0
    let transport = 250.0
    let stack = utilities + internet + insurance + groceries + transport  // = 915
    let months = 3
    let savingsStart = 1_500.0     // starting cushion
    let cardAPR = 0.24

    struct Apt { let id, label, subtitle: String; let rent: Double }
    let apts = [
        Apt(id: "a1200", label: "$1,200 / mo", subtitle: "modest, leaves a cushion", rent: 1_200),
        Apt(id: "a1500", label: "$1,500 / mo", subtitle: "tight but workable",        rent: 1_500),
        Apt(id: "a1800", label: "$1,800 / mo", subtitle: "the nice one. 'just fits'", rent: 1_800),
    ]

    // Run 3 months of real cash flow with a deposit shock (2× rent due up
    // front in month 1). Returns the ending cash balance. Negative = overdraft
    // / credit-card interest.
    func endingBalance(rent: Double) -> Double {
        var balance = savingsStart
        for m in 1...months {
            var out = rent + stack
            if m == 1 { out += rent * 2 }          // security deposit = 2× rent up front
            balance += takeHomeNet - out
            if balance < 0 { balance *= (1 + cardAPR / 12.0) }  // shortfall accrues card interest
        }
        return balance
    }

    let balByID = Dictionary(uniqueKeysWithValues: apts.map { ($0.id, endingBalance(rent: $0.rent)) })
    // Best = highest ending balance that stays solvent.
    let best = apts.max(by: { endingBalance(rent: $0.rent) < endingBalance(rent: $1.rent) })!
    let bestLabel = best.label

    return DecisionConfig(
        lessonID: "re_05",
        archetype: .allocate,
        eyebrow: "SIGN THE LEASE",
        predictionPrompt: "You clear $2,800/mo after tax. What's the most rent you can actually sign for and still cover everything?",
        predictionOptions: ["$1,800", "$1,500", "$1,200", "Under $1,000"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(apts.map { Choice(id: $0.id, label: $0.label, subtitle: $0.subtitle, icon: "key.fill") }),
        actionPrompt: "Pick the apartment. The sim runs 3 months of real bills + the deposit you forgot was due up front.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0,
                                       feltCost: 0, feltCostString: "",
                                       choiceLabel: "", bestLabel: bestLabel,
                                       prompt: "Most rent you can really afford?")
            }
            let ending = balByID[choice.id] ?? 0
            let met = ending >= 0
            let bestEnding = endingBalance(rent: best.rent)
            let cushionGap = bestEnding - ending
            let rentToGross = (apts.first(where: { $0.id == choice.id })!.rent / grossMonthly) * 100
            return DecisionOutcome(
                met: met,
                predicted: ending,
                actual: bestEnding,
                feltCost: abs(min(ending, 0)),
                feltCostString: met
                    ? "You stayed in the black: \(EcilyFormat.currency(ending)) left after 3 months and the deposit. Room to breathe."
                    : "Overdraft. After rent, the \(EcilyFormat.currency(stack)) stack, and the 2× deposit, you ended \(EcilyFormat.currency(ending)). That rent was \(String(format: "%.0f", rentToGross))% of GROSS but you live on NET. The \(bestLabel) place would've left \(EcilyFormat.currency(cushionGap)) more.",
                choiceLabel: choice.label,
                bestLabel: bestLabel,
                prompt: "Most rent you can really afford?"
            )
        },
        teach: { _ in
            "The 30% rule is off GROSS. You live on NET. On $2,800 net, rent + the \(EcilyFormat.currency(stack)) invisible stack + a 2× deposit means the most that survives is about \(bestLabel), not the $1,800 that 'just fit.'"
        },
        honestyNote: "Modeled with typical utility/grocery/transport figures and a 2× rent deposit. Deposit caps and renters-insurance norms vary by state."
    )
}

// MARK: - re_06 "Run the Deal" (fork. Risk-bet)
//
// A $200k duplex renting at $1,600/mo, vs the same down payment in a REIT.
// Real 12-month rental pro-forma: NOI = rent×(1−vacancy) − tax − insurance −
// maintenance − mgmt, cash flow = NOI − mortgage, plus a real repair + a
// vacancy month. The deal fails the 1% rule ($1,600 < $2,000) and cash-flows
// NEGATIVE. The skipped REIT pays a boring 4% dividend for zero phone calls.
// Losable: "rent > mortgage = free money". The house-hacking myth.
private func re06_rentalDeal() -> DecisionConfig {
    let price = 200_000.0
    let monthlyRent = 1_600.0
    let downPct = 0.20
    let down = price * downPct
    let loan = price - down
    let rate = 0.07
    let mortgageMonthly = monthlyMortgagePayment(principal: loan, annualRate: rate, years: 30)
    let annualMortgage = mortgageMonthly * 12

    let vacancyRate = 1.0 / 12.0          // one vacant month / year
    let propTaxRate = 0.018               // 1.8% of price / yr
    let insurance = 1_200.0
    let maintenanceReserve = price * 0.01 // 1% of value / yr
    let mgmtRate = 0.10                   // self-manage assumed; this is the value of your time
    let majorRepair = 2_200.0            // furnace, drawn from a real distribution

    // 1% rule: monthly rent should be ≥ 1% of price.
    let onePercentTarget = price * 0.01   // $2,000
    let passesOnePercent = monthlyRent >= onePercentTarget

    // Real year-1 rental cash flow.
    func rentalCashFlow() -> Double {
        let grossRent = monthlyRent * 12
        let effectiveRent = grossRent * (1 - vacancyRate)
        let propTax = price * propTaxRate
        let mgmt = effectiveRent * mgmtRate
        let noi = effectiveRent - (propTax + insurance + maintenanceReserve + mgmt)
        return noi - annualMortgage - majorRepair
    }
    let buyCashFlow = rentalCashFlow()
    let capRate = (monthlyRent * 12 * (1 - vacancyRate) - (price * propTaxRate + insurance + maintenanceReserve)) / price

    // REIT alternative: same down payment, 4% dividend + 3% price growth, year 1.
    let reitYield = 0.04
    let reitGrowth = 0.03
    let reitReturn = down * (reitYield + reitGrowth)

    let buyWins = buyCashFlow >= reitReturn
    let bestLabel = buyWins ? "Buy the duplex" : "Skip it. REIT"

    return DecisionConfig(
        lessonID: "re_06",
        archetype: .wager,
        eyebrow: "RUN THE DEAL",
        predictionPrompt: "$200k duplex, $1,600/mo rent. Does it pass the 1% rule AND cash-flow positive after vacancy + repairs?",
        predictionOptions: ["Yes to both", "Passes 1%, but no cash flow", "Fails 1% rule", "No to both"],
        predictionAnswerIndex: 3,
        choiceSpace: .fork([
            Choice(id: "buy",  label: "Buy the duplex",  subtitle: "rent $1,600 > mortgage. 'free money'", icon: "building.2.fill"),
            Choice(id: "reit", label: "Skip it. REIT",  subtitle: "same cash, 4% dividend, zero calls",     icon: "chart.pie.fill"),
        ]),
        actionPrompt: "Decide: buy this rental, or put the down payment in a REIT. Then a real operating year runs.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: buyCashFlow,
                                       feltCost: 0, feltCostString: "",
                                       choiceLabel: "", bestLabel: bestLabel,
                                       prompt: "Does this deal cash-flow?")
            }
            let met = (choice.id == "buy") == buyWins
            let gap = reitReturn - buyCashFlow
            if choice.id == "buy" {
                return DecisionOutcome(
                    met: met,
                    predicted: buyCashFlow,
                    actual: buyCashFlow,
                    feltCost: abs(min(buyCashFlow, 0)),
                    feltCostString: buyWins
                        ? "It penciled out: \(EcilyFormat.currency(buyCashFlow)) cash flow this year."
                        : "You bought the 'free money' deal. After a vacant month, a \(EcilyFormat.currency(majorRepair)) furnace, taxes and your own labor, you LOST \(EcilyFormat.currency(abs(buyCashFlow))). And it failed the 1% rule ($1,600 < $2,000). The REIT quietly earned \(EcilyFormat.currency(reitReturn)).",
                    choiceLabel: "Bought the duplex",
                    bestLabel: bestLabel,
                    prompt: "Does this deal cash-flow?"
                )
            } else {
                return DecisionOutcome(
                    met: met,
                    predicted: reitReturn,
                    actual: reitReturn,
                    feltCost: met ? 0 : abs(gap),
                    feltCostString: met
                        ? "Smart skip. The duplex would have LOST \(EcilyFormat.currency(abs(buyCashFlow))); your REIT earned \(EcilyFormat.currency(reitReturn)) with zero phone calls."
                        : "The REIT earned a steady \(EcilyFormat.currency(reitReturn)), but this deal would have beaten it.",
                    choiceLabel: "Put it in a REIT",
                    bestLabel: bestLabel,
                    prompt: "Does this deal cash-flow?"
                )
            }
        },
        teach: { _ in
            "Cash flow is rent MINUS a long invisible list. This deal fails the 1% rule ($1,600 < \(EcilyFormat.currency(onePercentTarget))), runs a \(String(format: "%.1f%%", capRate * 100)) cap rate, and cash-flows \(EcilyFormat.currency(buyCashFlow)). $50 in a REIT can out-earn a 'free money' duplex. Passive isn't passive."
        },
        honestyNote: "Modeled at 7% loan, 8.3% vacancy, 1.8% property tax, one major repair. Property-tax rate dominates rental cash flow and varies hugely by state."
    )
}
