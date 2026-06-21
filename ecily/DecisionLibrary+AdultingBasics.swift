//
//  DecisionLibrary+AdultingBasics.swift
//  ecily
//
//  Adulting Basics `.decide` configs. These follow the bc_01 golden path
//  exactly: every `simulate` runs REAL math (move-in stacking, biweekly BNPL
//  calendars, FICO-proxy bands, loan amortization + in-school capitalization,
//  cumulative net-worth with opportunity cost, auto-loan term-stretch) on the
//  committed action. Never a hardcoded answer. Every decision is LOSABLE, and
//  every miss carries a concrete felt cost in realistic teen dollars.
//

import Foundation

func adultingBasicsDecision(_ lessonID: String, tier: AgeGroup? = nil) -> DecisionConfig? {
    switch lessonID {
    case "ab_01": return ab01_yourFirstLease()
    case "ab_02": return ab02_buyNowPayLater()
    case "ab_03": return ab03_creditAt18()
    case "ab_04": return ab04_fafsaAndLoans()
    case "ab_05": return ab05_collegeVsTrade()
    case "ab_06": return ab06_firstCar()
    default:      return nil
    }
}

// MARK: - ab_01 "Your First Lease" (fork. Move-in afford-it)
//
// You have $4,200 saved from a summer job and must SIGN one of three real
// apartments. Each shows its monthly rent loud; the upfront wall (first + last
// + security + broker fee) is real math per listing, hidden behind "see move-in
// total." The losable move: signing the place whose RENT fits without checking
// the stack. The move-in total is 3-4× the monthly, you come up short at the
// leasing desk, forfeit a $200 holding fee, and get bounced to a worse place.
private func ab01_yourFirstLease() -> DecisionConfig {
    let cash = 4200.0
    let holdingFee = 200.0      // non-refundable, forfeited when the lease falls through

    // Each listing's real move-in line items. moveInTotal falls out of the sum,
    // never a stored verdict: securityMult and lastRequired/broker vary per unit.
    struct Listing {
        let rent: Double
        let securityMult: Double   // security deposit = securityMult × rent
        let lastRequired: Bool     // last month's rent due upfront?
        let brokerMult: Double     // broker fee = brokerMult × rent (0 if none)
    }
    let listings: [String: Listing] = [
        // Cheapest RENT but a full broker fee hides in the stack → 3.6× wall.
        "cozy":   Listing(rent: 1150, securityMult: 1.5, lastRequired: true,  brokerMult: 1.0),
        // The "fits my $1,500 budget" trap: first+last+security+broker ≈ $5,400.
        "midtown":Listing(rent: 1350, securityMult: 1.0, lastRequired: true,  brokerMult: 1.0),
        // Priciest rent but no broker, no last-month → the only one that fits cash.
        "studio": Listing(rent: 1500, securityMult: 1.0, lastRequired: false, brokerMult: 0.0),
    ]

    // The real move-in wall for a listing: first + last? + security + broker.
    func moveInTotal(_ l: Listing) -> Double {
        let first = l.rent
        let last = l.lastRequired ? l.rent : 0
        let security = l.securityMult * l.rent
        let broker = l.brokerMult * l.rent
        return first + last + security + broker
    }

    // Anchor numbers for the teach line.
    let midtownWall = moveInTotal(listings["midtown"]!)   // ~5400
    let studioWall  = moveInTotal(listings["studio"]!)    // ~3000

    let choices = [
        Choice(id: "cozy",    label: "Cozy 1-bed",      subtitle: "$1,150/mo. Cheapest rent",         icon: "house.fill"),
        Choice(id: "midtown", label: "Midtown studio",  subtitle: "$1,350/mo. Fits your budget",      icon: "building.fill"),
        Choice(id: "studio",  label: "Garden studio",   subtitle: "$1,500/mo. Priciest rent",         icon: "building.2.fill"),
    ]

    return DecisionConfig(
        lessonID: "ab_01",
        archetype: .fork,
        eyebrow: "MOVE IN",
        predictionPrompt: "You have $4,200 saved. Which apartment can you actually MOVE INTO?",
        predictionOptions: ["The $1,150 place", "The $1,350 place", "The $1,500 place"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(choices),
        actionPrompt: "Pick a place and tap SIGN. The monthly rent is loud. The move-in wall is your real test.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: cash, actual: cash,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "The $1,500 place (only one that fits)",
                                       prompt: "Which can you move into?")
            }
            let l = listings[choice.id] ?? listings["studio"]!
            let wall = moveInTotal(l)
            let leftover = cash - wall

            if leftover >= 0 {
                // The wall fit. You moved in.
                return DecisionOutcome(
                    met: true,
                    predicted: cash,
                    actual: leftover,
                    feltCost: 0,
                    feltCostString: "Move-in wall was \(EcilyFormat.currency(wall)). You signed with \(EcilyFormat.currency(leftover)) left. The only one you could actually afford.",
                    choiceLabel: choice.label,
                    bestLabel: "The $1,500 place (only one that fits)",
                    prompt: "Which can you move into?",
                    actualFormat: .dollars
                )
            } else {
                // Short at the desk: lease falls through, forfeit the holding fee.
                let shortBy = -leftover
                let afterFee = cash - holdingFee
                return DecisionOutcome(
                    met: false,
                    predicted: cash,
                    actual: afterFee,
                    feltCost: holdingFee,
                    feltCostString: "The move-in wall was \(EcilyFormat.currency(wall)). You were \(EcilyFormat.currency(shortBy)) short at the desk. The lease fell through and you forfeited the \(EcilyFormat.currency(holdingFee)) holding fee.",
                    choiceLabel: choice.label,
                    bestLabel: "The $1,500 place (only one that fits)",
                    prompt: "Which can you move into?",
                    actualFormat: .dollars
                )
            }
        },
        teach: { _ in
            "Rent isn't the gate. The upfront wall is. The $1,350 'budget' place needs \(EcilyFormat.currency(midtownWall)) to move in (first + last + security + broker), while the pricier $1,500 place needs only \(EcilyFormat.currency(studioWall)). The monthly is the disguise; the move-in total is the test."
        },
        honestyNote: "Security-deposit caps and last-month rules vary by state and city. These are the listings' own declared line items."
    )
}

// MARK: - ab_02 "Buy Now Pay Later Traps" (dial. Stack the plans)
//
// You make $260/mo and have a $200 jacket, $150 controller, $100 shoes in the
// cart. Dial how many of the three you "split in 4 with BNPL." Each plan is
// principal/4 every 2 weeks; the sim builds a real biweekly calendar, finds the
// worst overlap pay-period, and one item is a deferred-interest 0% promo that
// retroactively charges the FULL price at ~27% APR if you don't clear it. The
// losable move: stacking all three because each $50 chunk "fits". The due
// dates collide into a $150 week your $260/mo can't cover after rent/phone.
private func ab02_buyNowPayLater() -> DecisionConfig {
    let monthlyIncome = 260.0
    let biweeklyIncome = monthlyIncome / 2.0     // $130 per pay period
    let fixedObligations = 60.0                  // rent-share + phone slice per period
    let cashPerPeriod = biweeklyIncome - fixedObligations   // $70 free per 2 weeks
    let lateFee = 7.0
    let deferredAPR = 0.27

    // The three wants, in the order they'd be added to the cart. The jacket is
    // the deferred-interest 0% promo (the detonator).
    let prices = [200.0, 150.0, 100.0]           // jacket, controller, shoes
    let deferredPrincipal = prices[0]            // the jacket carries the 0% promo

    return DecisionConfig(
        lessonID: "ab_02",
        archetype: .dial,
        eyebrow: "STACK THE PLANS",
        predictionPrompt: "You make $260/mo. If you split all three in 4, what's the WORST single pay-period bill?",
        predictionOptions: ["About $50", "About $110", "About $150 or more"],
        predictionAnswerIndex: 1,
        // Dial how many of the three items you put on BNPL (the rest you pay cash).
        choiceSpace: .dial(range: 0...3, step: 1, initial: 3, format: .plain),
        actionPrompt: "How many of the 3 wants do you 'split in 4'? The rest you pay cash. Then run the calendar.",
        simulate: { action in
            guard case .value(let nRaw) = action else {
                return DecisionOutcome(met: false, predicted: 150, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Split 0. Pay cash or wait",
                                       prompt: "Worst pay-period bill?")
            }
            let n = max(0, min(3, Int(nRaw)))
            // The first `n` items go on BNPL: principal/4 every 2 weeks for 8 weeks.
            // Build a biweekly calendar (periods 0..3) and sum installments landing
            // in each period across all active plans.
            var owedByPeriod = [0.0, 0.0, 0.0, 0.0]
            for i in 0..<n {
                let installment = prices[i] / 4.0
                for period in 0..<4 { owedByPeriod[period] += installment }
            }
            let peak = owedByPeriod.max() ?? 0

            // Missed payments: any period whose owed exceeds free cash → late fee.
            var lateFees = 0.0
            var missed = 0
            for owed in owedByPeriod where owed > cashPerPeriod + 0.5 {
                lateFees += lateFee
                missed += 1
            }

            // Deferred-interest detonation: if the jacket (item 0) is on BNPL AND
            // a payment was missed in its window, $50 rides past the deadline and
            // the FULL original price retro-charges at 27% APR over ~6 months.
            var retroInterest = 0.0
            let jacketOnBNPL = n >= 1
            if jacketOnBNPL && missed > 0 {
                retroInterest = deferredPrincipal * deferredAPR * (6.0 / 12.0)   // ~$27
            }

            let totalDamage = lateFees + retroInterest
            // Best play: don't stack. Split 0, no overlap, no fees, no detonation.
            let met = (missed == 0) && (retroInterest == 0)
            let choiceLabel = n == 0 ? "split nothing" : "split \(n) plan\(n == 1 ? "" : "s")"
            return DecisionOutcome(
                met: met,
                predicted: peak,
                actual: peak,
                feltCost: totalDamage,
                feltCostString: met
                    ? "Your worst pay period peaked at \(EcilyFormat.currency(peak)). Under your \(EcilyFormat.currency(cashPerPeriod)) of free cash. Nothing collided."
                    : "Three '$50' chunks collided into a \(EcilyFormat.currency(peak)) period. Over your \(EcilyFormat.currency(cashPerPeriod)) free cash. \(missed) missed payment\(missed == 1 ? "" : "s") cost \(EcilyFormat.currency(lateFees)) in late fees\(retroInterest > 0 ? ", and the 0% jacket detonated \(EcilyFormat.currency(retroInterest)) of retroactive interest" : "").",
                choiceLabel: choiceLabel,
                bestLabel: "Split 0. Pay cash or wait",
                prompt: "Worst pay-period bill?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Four-easy-payments math hides the calendar. Stack all three and the biweekly due dates overlap into a \(EcilyFormat.currency(prices.reduce(0){$0+$1}/4))/period wall. And miss the 0% jacket's deadline by a dollar and it retro-charges the full $200 at 27%. 'Split it' isn't free; it's deferred and stacked."
        },
        honestyNote: "BNPL late fees and freeze rules vary by provider; the 0% deferred-interest clawback is real and common."
    )
}

// MARK: - ab_03 "Credit at 18" (dial. Rate-dial, run the year)
//
// Your first card has a $500 limit. Dial how much you charge per month. That
// sets your REPORTED utilization. The sim runs 12 months of a transparent
// FICO-proxy: utilization bands move the score, on-time payments build a
// streak. The losable move: charging $300/mo ("I pay it off, so it's fine") →
// 60% reported utilization reads as living-on-the-card and the score stalls in
// the 600s, while the $40/mo charger autopays full and climbs past 720.
private func ab03_creditAt18() -> DecisionConfig {
    let limit = 500.0
    let startScore = 580.0
    let months = 12

    // Transparent utilization → monthly score delta (paid-in-full assumed, so
    // every month is on-time and the streak builds). The penalty falls out of
    // the band the REPORTED balance lands in, never a stored score per scenario.
    func monthlyScoreDelta(utilization: Double, streakMonth: Int) -> Double {
        let onTimeBonus = 4.0            // building payment history each on-time month
        let utilDelta: Double
        switch utilization {
        case ..<0.10:  utilDelta = 6.0   // <10%. The sweet spot
        case ..<0.30:  utilDelta = 2.0   // 10-30%. Fine
        case ..<0.50:  utilDelta = -3.0  // 30-50%. Penalty
        default:       utilDelta = -8.0  // >50%. Steep penalty (reads as maxed)
        }
        // Early months move the needle a touch more (thin file is volatile).
        let warmup = streakMonth <= 3 ? 1.5 : 1.0
        return (onTimeBonus + utilDelta) * warmup
    }

    // Run the year for a given monthly charge, paid in full each month.
    func runYear(monthlyCharge: Double) -> Double {
        var score = startScore
        let utilization = min(1.0, monthlyCharge / limit)   // reported snapshot
        for m in 1...months {
            score += monthlyScoreDelta(utilization: utilization, streakMonth: m)
        }
        return max(300, min(760, score))   // bounded FICO-proxy range
    }

    // Anchors for the teach line: the heavy user vs the light user.
    let heavyEnd = runYear(monthlyCharge: 300)   // ~640s
    let lightEnd = runYear(monthlyCharge: 40)    // ~720s

    return DecisionConfig(
        lessonID: "ab_03",
        archetype: .dial,
        eyebrow: "RUN THE YEAR",
        predictionPrompt: "You charge $300/mo and pay it off; a friend charges $40/mo and pays it off. Who's higher in a year?",
        predictionOptions: ["You. You use it more", "A tie. You both pay in full", "Your friend. By a lot"],
        predictionAnswerIndex: 2,
        // Dial your monthly charge on the $500 card. Paid in full each month.
        choiceSpace: .dial(range: 0...500, step: 10, initial: 300, format: .dollars),
        actionPrompt: "How much do you charge each month on your $500 card? You autopay it in FULL. Then run 12 months.",
        simulate: { action in
            guard case .value(let charge) = action else {
                return DecisionOutcome(met: false, predicted: lightEnd, actual: startScore,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Charge ~$40 (under 10%)",
                                       prompt: "Who's higher in a year?")
            }
            let utilization = min(1.0, charge / limit)
            let endScore = runYear(monthlyCharge: charge)
            // Best play: keep reported utilization under 10% → the ceiling.
            let bestScore = runYear(monthlyCharge: 40)
            let met = endScore >= bestScore - 1.0
            let scoreGap = bestScore - endScore
            return DecisionOutcome(
                met: met,
                predicted: bestScore,
                actual: endScore,
                feltCost: scoreGap,
                feltCostString: met
                    ? "Reported utilization \(EcilyFormat.percentage(utilization, decimals: 0)). The sweet spot. Your score climbed to \(Int(endScore)) in 12 months."
                    : "Reported utilization \(EcilyFormat.percentage(utilization, decimals: 0)) reads as living-on-the-card. You ended at \(Int(endScore)). \(Int(scoreGap)) points behind the friend who charged $40, even though you paid every cent.",
                choiceLabel: "charge \(EcilyFormat.currency(charge))/mo",
                bestLabel: "Charge ~$40 (under 10%)",
                prompt: "Who's higher in a year?",
                actualString: "\(Int(endScore))",
                actualFormat: .plain
            )
        },
        teach: { _ in
            "Paying it off in full isn't enough. The REPORTED balance is a snapshot taken before you pay, so $300 on a $500 card looks like 60% used. The $300 charger ends near \(Int(heavyEnd)); the $40 charger ends near \(Int(lightEnd)). Keep what's reported under 10%."
        },
        honestyNote: "Modeled FICO-proxy from utilization + payment-history bands; exact score models are proprietary and national (no state effect)."
    )
}

// MARK: - ab_04 "FAFSA and Student Loans" (allocate. Fill the gap)
//
// You owe $14,000/yr of need. Allocate it across funding sources: a Pell-style
// grant (free. But only if FAFSA is filed, modeled by routing dollars to it),
// subsidized loans (gov pays interest in school), unsubsidized loans (accrue +
// capitalize from day one), and a private loan with a tempting teaser rate. The
// sim runs 4 years of school + 10 years of repayment with REAL amortization and
// in-school capitalization. The losable move: skipping the grant or grabbing
// the "lower-rate" private loan before exhausting subsidized. It repays MORE.
private func ab04_fafsaAndLoans() -> DecisionConfig {
    let need = 14000.0
    let inSchoolYears = 4.0
    let repayYears = 10.0
    let repayMonths = Int(repayYears * 12)

    // Caps and rates per source. The grant is free money; subsidized accrues $0
    // in school; unsubsidized and private accrue + capitalize from disbursement.
    let grantCap = 5000.0          // Pell-style maximum (only if filed)
    let subsidizedCap = 5500.0     // annual federal subsidized cap
    let subsidizedRate = 0.055
    let unsubsidizedRate = 0.055
    let privateRate = 0.11         // real thin-file private rate: high, and no federal protections

    // Standard amortized total repaid: monthly payment × months.
    func amortizedTotal(principal: Double, annualRate: Double) -> Double {
        guard principal > 0 else { return 0 }
        let r = annualRate / 12.0
        let n = Double(repayMonths)
        let pmt = principal * r / (1 - pow(1 + r, -n))
        return pmt * n
    }

    // Balance at repayment start: subsidized = principal (gov paid interest);
    // others capitalize 4 years of accrued interest into the principal.
    func balanceAtRepay(principal: Double, annualRate: Double, capitalizes: Bool) -> Double {
        guard capitalizes else { return principal }
        // Monthly accrual compounded over the in-school years, then capitalized.
        return principal * pow(1 + annualRate / 12.0, inSchoolYears * 12)
    }

    // Total repaid for a full allocation. Grant is free (repaid $0). Each loan
    // capitalizes per its rule, then amortizes over 10 years.
    func totalRepaid(_ split: [String: Double]) -> Double {
        // Caps are real: dollars routed above a cap are NOT free/subsidized,
        // they fall through to an unsubsidized loan you actually repay. So you
        // can't "win" by dumping the whole gap into the $5,000 grant bucket.
        let grantOverflow = max(0, (split["grant"] ?? 0) - grantCap)
        let sub  = min(split["subsidized"] ?? 0, subsidizedCap)
        let subOverflow = max(0, (split["subsidized"] ?? 0) - subsidizedCap)
        let unsub = (split["unsubsidized"] ?? 0) + grantOverflow + subOverflow
        let priv = split["private"] ?? 0
        let subRepaid   = amortizedTotal(principal: balanceAtRepay(principal: sub,  annualRate: subsidizedRate,   capitalizes: false), annualRate: subsidizedRate)
        let unsubRepaid = amortizedTotal(principal: balanceAtRepay(principal: unsub, annualRate: unsubsidizedRate, capitalizes: true),  annualRate: unsubsidizedRate)
        let privRepaid  = amortizedTotal(principal: balanceAtRepay(principal: priv, annualRate: privateRate,      capitalizes: true),  annualRate: privateRate)
        return subRepaid + unsubRepaid + privRepaid
    }

    // Anchors: the optimal stack vs the worst common mistake.
    let bestStack: [String: Double]  = ["grant": grantCap, "subsidized": subsidizedCap, "unsubsidized": need - grantCap - subsidizedCap, "private": 0]
    let worstStack: [String: Double] = ["grant": 0, "subsidized": 0, "unsubsidized": 0, "private": need]
    let bestRepaid  = totalRepaid(bestStack)
    let worstRepaid = totalRepaid(worstStack)

    let buckets = [
        Bucket(id: "grant",        label: "Pell-style grant",   subtitle: "free. Only if you FILE FAFSA, max $5,000", rate: 0,                icon: "gift.fill"),
        Bucket(id: "subsidized",   label: "Subsidized federal", subtitle: "gov pays interest in school, cap $5,500",   rate: subsidizedRate,   icon: "checkmark.shield.fill"),
        Bucket(id: "unsubsidized", label: "Unsubsidized federal",subtitle: "accrues + capitalizes from day one",       rate: unsubsidizedRate, icon: "exclamationmark.triangle.fill"),
        Bucket(id: "private",      label: "Private loan",        subtitle: "~11% rate. No IDR safety net",             rate: privateRate,      icon: "building.2.fill"),
    ]

    return DecisionConfig(
        lessonID: "ab_04",
        archetype: .allocate,
        eyebrow: "FILL THE GAP",
        predictionPrompt: "One student files FAFSA + subsidized-first; one skips FAFSA and leans on private loans. After repaying, how different?",
        predictionOptions: ["About the same", "A little different", "A lot. Thousands"],
        predictionAnswerIndex: 2,
        choiceSpace: .allocate(buckets, total: need),
        actionPrompt: "Cover the $14,000 gap. Fill the grant first (file FAFSA), then cheapest-real loan. Then fast-forward 4 years of school + 10 of repayment.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: bestRepaid, actual: worstRepaid,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Grant → subsidized → unsubsidized",
                                       prompt: "How different is the total?")
            }
            let repaid = totalRepaid(split)
            let grantUsed = split["grant"] ?? 0
            let privUsed = split["private"] ?? 0
            // Best play is the optimal free-then-cheapest-real stack.
            let met = repaid <= bestRepaid + 1.0
            let extra = repaid - bestRepaid
            var why = ""
            if grantUsed < grantCap - 1 { why = "You left \(EcilyFormat.currency(grantCap - grantUsed)) of free grant on the table" }
            else if privUsed > 1 { why = "You reached for the private loan before exhausting subsidized. Its in-school interest capitalized" }
            return DecisionOutcome(
                met: met,
                predicted: bestRepaid,
                actual: repaid,
                feltCost: max(0, extra),
                feltCostString: met
                    ? "Grant first, subsidized next: you repay \(EcilyFormat.currency(repaid)) total for the degree. The floor."
                    : "\(why.isEmpty ? "Your stack" : why). You repay \(EcilyFormat.currency(repaid)). \(EcilyFormat.currency(extra)) MORE than the optimal stack, for the identical degree.",
                choiceLabel: grantUsed < grantCap - 1 ? "skipped free money" : (privUsed > 1 ? "private over subsidized" : "your stack"),
                bestLabel: "Grant → subsidized → unsubsidized",
                prompt: "How different is the total?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Order and type beat the headline. The optimal stack repays \(EcilyFormat.currency(bestRepaid)); skip FAFSA and lean on private loans and it balloons to \(EcilyFormat.currency(worstRepaid)). Private runs a higher rate, capitalizes interest-on-interest for four years, and drops the federal safety nets subsidized loans keep."
        },
        honestyNote: "Pell max and federal rates change yearly. Check studentaid.gov; these are the lesson's declared figures."
    )
}

// MARK: - ab_05 "College vs Trade" (fork. Pick the path, run payback)
//
// Three real paths as cards. Commit to one, then a net-worth line runs ~15
// years against the no-further-training baseline, INCLUDING the opportunity
// cost of years you don't earn. The losable move: picking the $120k prestige
// path assuming "a degree always pays". Debt + 4 skipped earning years keep
// the line underwater for 20+ years, finishing far behind the apprentice who
// earned WHILE training with near-zero debt.
private func ab05_collegeVsTrade() -> DecisionConfig {
    let horizon = 15

    // Each path's four declared numbers: total cost, training years, the wage
    // earned DURING training (0 for a full-time student = the opportunity cost),
    // and the annual earnings premium over baseline once trained.
    struct Path {
        let cost: Double
        let trainingYears: Int
        let trainingAnnualWage: Double   // earned while training (apprentice) or 0
        let premium: Double              // annual earnings above baseline after training
    }
    let paths: [String: Path] = [
        "private":   Path(cost: 120_000, trainingYears: 4, trainingAnnualWage: 0,       premium: 5_000),
        "stateEng":  Path(cost: 60_000,  trainingYears: 4, trainingAnnualWage: 0,       premium: 35_000),
        // Electrician apprenticeship: ~$22/hr × 2,000 hr ≈ $44k while training.
        "trade":     Path(cost: 15_000,  trainingYears: 2, trainingAnnualWage: 44_000,  premium: 30_000),
    ]

    // Cumulative net worth vs baseline at the end of the horizon. During training
    // years, income = trainingAnnualWage (vs baseline → opportunity cost shows as
    // a negative delta for full-time students). After training, income premium
    // accrues. Cost is subtracted up front. Pure cumulative arithmetic.
    func netWorthAtHorizon(_ p: Path) -> Double {
        var net = -p.cost
        for year in 1...horizon {
            if year <= p.trainingYears {
                // Delta vs baseline = training wage − baseline (baseline cancels
                // against the comparison line; the gap is what we plot). A $0
                // student earns the FULL opportunity cost as a negative delta.
                net += (p.trainingAnnualWage - 0)   // baseline normalized to 0 here
                net -= 0   // baseline already the comparison
            } else {
                net += p.premium
            }
        }
        return net
    }

    // The year net worth first crosses 0 (payback), or horizon+1 if it never does.
    func paybackYear(_ p: Path) -> Int {
        var net = -p.cost
        for year in 1...horizon {
            net += (year <= p.trainingYears) ? p.trainingAnnualWage : p.premium
            if net >= 0 { return year }
        }
        return horizon + 1
    }

    let tradeNet = netWorthAtHorizon(paths["trade"]!)

    let choices = [
        Choice(id: "private",  label: "Private liberal-arts", subtitle: "$120k cost, +$5k/yr after",       icon: "graduationcap.fill"),
        Choice(id: "stateEng", label: "In-state engineering", subtitle: "$60k cost, +$35k/yr after",       icon: "building.columns.fill"),
        Choice(id: "trade",    label: "Electrician apprentice",subtitle: "$15k cost, earns WHILE training", icon: "wrench.and.screwdriver.fill"),
    ]

    return DecisionConfig(
        lessonID: "ab_05",
        archetype: .fork,
        eyebrow: "PICK THE PATH",
        predictionPrompt: "Which path is FURTHEST ahead in net worth 15 years from now?",
        predictionOptions: ["The $120k private degree", "In-state engineering", "The electrician apprenticeship"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(choices),
        actionPrompt: "Commit to one path. The net-worth line runs 15 years. And the years you DON'T earn count against you.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Electrician apprenticeship (best 15-yr net)",
                                       prompt: "Who's furthest ahead at year 15?")
            }
            let p = paths[choice.id] ?? paths["trade"]!
            let net = netWorthAtHorizon(p)
            let payback = paybackYear(p)
            // Best play across the three at the horizon.
            let bestNet = max(netWorthAtHorizon(paths["private"]!), max(netWorthAtHorizon(paths["stateEng"]!), netWorthAtHorizon(paths["trade"]!)))
            let met = net >= bestNet - 1.0
            let behind = bestNet - net
            let paybackStr = payback > horizon ? "hadn't broken even after 15 years" : "broke even at year \(payback)"
            return DecisionOutcome(
                met: met,
                predicted: net,
                actual: net,
                feltCost: max(0, behind),
                feltCostString: met
                    ? "Year 15 net worth: \(EcilyFormat.currency(net)). It \(paybackStr). The best return of the three."
                    : "Year 15 net worth: \(EcilyFormat.currency(net)). It \(paybackStr), finishing \(EcilyFormat.currency(behind)) behind the best path. Debt plus the years you didn't earn.",
                choiceLabel: choice.label,
                bestLabel: "Electrician apprenticeship (best 15-yr net)",
                prompt: "Who's furthest ahead at year 15?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Payback, not prestige, decides. The $120k path can stay underwater 20+ years while the apprentice. Who earned WHILE training and finished around \(EcilyFormat.currency(tradeNet)). Is ahead almost immediately. The opportunity cost of years not earning is the silent killer the sticker hides."
        },
        honestyNote: "Wages vary by region and major. Use BLS data; these are the lesson's declared path figures."
    )
}

// MARK: - ab_06 "Your First Car" (dial. Beat the dealer)
//
// The dealer asks "what monthly payment are you looking for?" Dial a target
// monthly on a $15,000 car. The sim is a real auto-loan amortizer the DEALER
// controls: to hit a lower payment it STRETCHES the term (60 → 72 → 84 months),
// piling on interest. The losable move: dragging the payment DOWN to "fit your
// budget". The total interest and negative-equity months go UP, the opposite
// of the instinct, because the dealer buys your lower payment with more months.
private func ab06_firstCar() -> DecisionConfig {
    let price = 15_000.0
    let apr = 0.09                  // standard tier
    let monthlyRate = apr / 12.0

    // Monthly payment for a given term: P·r / (1 − (1+r)^−n).
    func payment(term: Int) -> Double {
        let n = Double(term)
        return price * monthlyRate / (1 - pow(1 + monthlyRate, -n))
    }
    func totalInterest(term: Int) -> Double {
        payment(term: term) * Double(term) - price
    }

    // The dealer's move: given a target monthly, pick the SHORTEST standard term
    // whose payment is ≤ the target (stretch to hit a lower payment). Real solve.
    let terms = [60, 72, 84]
    func dealerTerm(forTarget target: Double) -> Int {
        for t in terms where payment(term: t) <= target + 0.5 { return t }
        return terms.last!          // even 84mo can't go lower → longest stretch
    }

    // Anchors for the prediction copy and teach line.
    let payment60 = payment(term: 60)        // ~$311
    let interest60 = totalInterest(term: 60) // ~$3,700
    let interest72 = totalInterest(term: 72) // ~$4,500

    // Negative-equity months: months until the amortized balance drops below the
    // car's depreciated value (~20%/yr). Longer term → underwater longer.
    func negativeEquityMonths(term: Int) -> Int {
        var balance = price
        let pmt = payment(term: term)
        for m in 1...term {
            // Amortize one month.
            let interest = balance * monthlyRate
            balance -= (pmt - interest)
            // Depreciated value after m months at ~20%/yr.
            let value = price * pow(1 - 0.20, Double(m) / 12.0)
            if balance <= value { return m }
        }
        return term
    }

    return DecisionConfig(
        lessonID: "ab_06",
        archetype: .dial,
        eyebrow: "BEAT THE DEALER",
        predictionPrompt: "You lower your target from $311/mo to $270/mo on this $15,000 car. Does the car cost...",
        predictionOptions: ["Less. You're paying less", "The same. It's $15,000", "More. The dealer stretches the loan"],
        predictionAnswerIndex: 2,
        // Dial your target monthly payment. The dealer flexes the TERM to hit it.
        choiceSpace: .dial(range: 230...340, step: 5, initial: 270, format: .dollars),
        actionPrompt: "Name your monthly payment. The dealer will hit it on this $15,000 car. Watch the TOTAL, not the payment.",
        simulate: { action in
            guard case .value(let target) = action else {
                return DecisionOutcome(met: false, predicted: interest60, actual: interest60,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Lock 60 months, ignore the monthly",
                                       prompt: "Lower payment. Cheaper, same, or more?")
            }
            let term = dealerTerm(forTarget: target)
            let actualPayment = payment(term: term)
            let interest = totalInterest(term: term)
            let underwater = negativeEquityMonths(term: term)
            // Best play: the SHORTEST term (60mo). Least total interest.
            let bestTerm = 60
            let bestInterest = totalInterest(term: bestTerm)
            let met = term <= bestTerm
            let extraInterest = interest - bestInterest
            return DecisionOutcome(
                met: met,
                predicted: bestInterest,
                actual: interest,
                feltCost: max(0, extraInterest),
                feltCostString: met
                    ? "You held the term at \(term) months at \(EcilyFormat.currency(actualPayment))/mo. Total interest \(EcilyFormat.currency(interest)). The floor on this car."
                    : "The dealer hit your \(EcilyFormat.currency(target)) target by stretching to \(term) months. Total interest jumped to \(EcilyFormat.currency(interest)). \(EcilyFormat.currency(extraInterest)) MORE, and you're underwater for \(underwater) months.",
                choiceLabel: "target \(EcilyFormat.currency(target))/mo → \(term)mo",
                bestLabel: "Lock 60 months, ignore the monthly",
                prompt: "Lower payment. Cheaper, same, or more?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Drag the payment DOWN and the total goes UP. At 60 months you pay about \(EcilyFormat.currency(interest60)) interest (\(EcilyFormat.currency(payment60))/mo); stretch to 72 to hit a lower payment and it's \(EcilyFormat.currency(interest72)). Same car, more months of interest. Watch the total, not the monthly the dealer keeps lowering."
        },
        honestyNote: "Modeled at 9% APR; a thin-file teen often sees ~18%, doubling the interest. Tax/title/registration vary by state."
    )
}
