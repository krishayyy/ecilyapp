//
//  DecisionLibrary+InsuranceRisk.swift
//  ecily
//
//  Insurance & Risk `.decide` configs (ir_01..ir_06). Authored as DATA: real
//  ledger / bill-engine / cap-math / two-fund / benefit math, never a lookup
//  table. Every config is LOSABLE. A wrong dial, fork, route, or sequence
//  produces a worse number THROUGH the math and a felt cost.
//
//  Three reusable shapes carry the world:
//   • .dial. Commit a deductible / number, scripted disasters run the cost
//              forward, the uncovered remainder lands on YOU (ir_01).
//   • .fork. Commit a plan / limits / life-stage move, real math detonates
//              the gate you forgot existed (ir_02, ir_03, ir_05).
//   • .sequence / .allocate. Route each loss / deduction onto the thing that
//              actually pays; a mis-route lands on your balance (ir_04, ir_06).
//
//  Follows DecisionLibrary+BudgetCity.swift (bc_01) structure exactly.
//

import Foundation

func insuranceRiskDecision(_ lessonID: String, tier: AgeGroup? = nil) -> DecisionConfig? {
    switch lessonID {
    case "ir_01": return ir01_setTheSeesaw()
    case "ir_02": return ir02_hitTheCeiling()
    case "ir_03": return ir03_whoPaysTheCrash()
    case "ir_04": return ir04_whoCoversYourStuff()
    case "ir_05": return ir05_doYouNeedItYet()
    case "ir_06": return ir06_whatYourPaycheckBuys()
    default:      return nil
    }
}

// MARK: - ir_01 "Set the Seesaw" (dial)
//
// Commit ONE deductible for a phone plan, then live a bad year. Real ledger:
// the premium scales by a deductible factor, three scripted repair events run
// the cost forward, and you pay min(repair, deductible) on each. A too-high
// deductible leaves a real repair entirely on YOU; a too-low one over-pays the
// insurer to "budget for you." The losable move: a $250 deductible eats a $180
// crack whole (repair < deductible → insurer pays $0) on top of premiums paid.
private func ir01_setTheSeesaw() -> DecisionConfig {
    let basePremium = 60.0            // annual base
    let cushion = 150.0               // your allowance buffer

    // factor table. Higher deductible → cheaper premium (the seesaw)
    func premiumFactor(_ deductible: Double) -> Double {
        switch deductible {
        case ..<37.5:   return 4.0    // $25  (tiny deductible = pricey premium)
        case ..<75:     return 2.8    // $50
        case ..<175:    return 1.0    // $100 (the balanced middle)
        default:        return 0.7    // $250 (cheap premium, but you eat the repairs)
        }
    }

    // scripted bad year, never random
    let events: [(name: String, repair: Double)] = [
        ("cracked screen", 180.0),
        ("lost charger",    40.0),
        ("shattered phone", 320.0),
    ]
    let uninsuredYear = events.reduce(0.0) { $0 + $1.repair }   // $540 if no plan

    // out-of-pocket for a given deductible: premium + Σ min(repair, deductible)
    func outOfPocket(_ deductible: Double) -> Double {
        let premium = basePremium * premiumFactor(deductible)
        let claims = events.reduce(0.0) { $0 + min($1.repair, deductible) }
        return premium + claims
    }

    // the smartest deductible minimizes total out-of-pocket against this script
    let candidates = [25.0, 50.0, 100.0, 250.0]
    let bestDeductible = candidates.min(by: { outOfPocket($0) < outOfPocket($1) }) ?? 100.0
    let bestCost = outOfPocket(bestDeductible)

    return DecisionConfig(
        lessonID: "ir_01",
        archetype: .dial,
        eyebrow: "SET THE SEESAW",
        predictionPrompt: "Lower deductible costs more every month. After a bad year of breaks, does a HIGH deductible save you money or cost you more?",
        predictionOptions: ["Saves money", "About the same", "Costs more"],
        predictionAnswerIndex: 2,
        choiceSpace: .dial(range: 25...250, step: 25, initial: 250, format: .dollars),
        actionPrompt: "Set your phone-plan deductible. You've got a $150 cushion. Then run a bad year: cracked screen, lost charger, shattered phone.",
        simulate: { action in
            guard case .value(let raw) = action else {
                return DecisionOutcome(met: false, predicted: cushion, actual: bestCost,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "$\(Int(bestDeductible)) deductible", prompt: "Set the seesaw")
            }
            // snap to the nearest real deductible tier
            let deductible = candidates.min(by: { abs($0 - raw) < abs($1 - raw) }) ?? 100.0
            let total = outOfPocket(deductible)
            let premium = basePremium * premiumFactor(deductible)
            // did you land within $10 of the smartest play? (both extremes miss)
            let met = total <= bestCost + 10.0
            let extra = total - bestCost
            let felt: String
            if met {
                felt = "You spent \(EcilyFormat.currency(total)) total. About as low as this bad year of breaks gets. Insurance still paid the part above your deductible on the big repairs."
            } else if deductible >= 250 {
                felt = "Your $250 deductible ate the $180 crack whole. The repair was under the deductible, so insurance paid $0. And you still paid \(EcilyFormat.currency(premium)) in premiums. You spent \(EcilyFormat.currency(total)) total, \(EcilyFormat.currency(extra)) more than the smart play."
            } else {
                felt = "You spent \(EcilyFormat.currency(total)), \(EcilyFormat.currency(extra)) more than the smartest deductible for this bad year of breaks."
            }
            return DecisionOutcome(
                met: met,
                predicted: cushion,
                actual: total,
                feltCost: max(0, extra),
                feltCostString: felt,
                choiceLabel: "$\(Int(deductible)) deductible",
                bestLabel: "$\(Int(bestDeductible)) deductible",
                prompt: "High deductible after a bad year. Saves money or costs more?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Same bad year, no insurance at all, costs \(EcilyFormat.currency(uninsuredYear)) in repairs. The smartest deductible (\(EcilyFormat.currency(bestDeductible))) lands you at \(EcilyFormat.currency(bestCost)). Insure what you can't absorb, eat what you can. The seesaw is the dial between them."
        },
        honestyNote: "Modeled phone plan. Premiums and deductibles vary by carrier."
    )
}

// MARK: - ir_02 "Hit the Ceiling" (fork)
//
// Pick ONE health plan, then a catastrophic year ($42,000 billed) runs through
// the real deductible → coinsurance → OOP-max staircase. The cheap-premium
// HDHP slams into its $8,000 ceiling; total spent beats the "richer" plan you
// thought was wasteful. Losable move: pick on the $120 monthly bill, then the
// year you actually get sick costs you ~$1,360 MORE.
private func ir02_hitTheCeiling() -> DecisionConfig {
    struct Plan { let id, label: String; let premium, deductible, oopMax: Double }
    let coinsurance = 0.20
    let hdhp = Plan(id: "hdhp", label: "Cheap HDHP", premium: 120, deductible: 5000, oopMax: 8000)
    let rich = Plan(id: "rich", label: "Richer plan", premium: 340, deductible: 1000, oopMax: 4000)
    let catastrophicBill = 42_000.0   // scripted: ER + appendectomy

    // real sequential-gate bill engine
    func youPay(plan: Plan, billed: Double) -> Double {
        var pay = min(plan.deductible, billed)
        let remaining = max(0, billed - plan.deductible)
        pay += remaining * coinsurance
        return min(pay, plan.oopMax)
    }
    func annualCost(plan: Plan, billed: Double) -> Double {
        youPay(plan: plan, billed: billed) + 12 * plan.premium
    }

    let hdhpBad = annualCost(plan: hdhp, billed: catastrophicBill)   // $9,440
    let richBad = annualCost(plan: rich, billed: catastrophicBill)   // $8,080

    return DecisionConfig(
        lessonID: "ir_02",
        archetype: .fork,
        eyebrow: "HIT THE CEILING",
        predictionPrompt: "A bad year bills $42,000. On a plan with a $5,000 deductible and $8,000 out-of-pocket max, how much of that $42,000 do YOU actually pay?",
        predictionOptions: ["Around $5,000", "Around $8,000", "All $42,000"],
        predictionAnswerIndex: 1,
        choiceSpace: .fork([
            Choice(id: "hdhp", label: "Cheap HDHP", subtitle: "$120/mo · $5,000 deductible · $8,000 OOP max", icon: "dollarsign.circle"),
            Choice(id: "rich", label: "Richer plan", subtitle: "$340/mo · $1,000 deductible · $4,000 OOP max", icon: "cross.case.fill"),
        ]),
        actionPrompt: "You just aged off your parent's plan. Pick one for the year, then a bad health year hits: an ER trip and surgery, $42,000 billed.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: 5000, actual: richBad,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "Richer plan", prompt: "Hit the ceiling")
            }
            let plan = (choice.id == "hdhp") ? hdhp : rich
            let myCost = annualCost(plan: plan, billed: catastrophicBill)
            let bestCost = min(hdhpBad, richBad)
            let bestPlan = (hdhpBad < richBad) ? hdhp : rich
            let met = myCost <= bestCost + 0.5
            let share = youPay(plan: plan, billed: catastrophicBill)
            let extra = myCost - bestCost
            let felt: String
            if met {
                felt = "In this $42,000 year you paid \(EcilyFormat.currency(share)) in bills (you hit the \(EcilyFormat.currency(plan.oopMax)) ceiling) plus \(EcilyFormat.currency(12 * plan.premium)) in premiums. \(EcilyFormat.currency(myCost)) total, the lower of the two."
            } else {
                felt = "The 'cheap' HDHP hit its \(EcilyFormat.currency(plan.oopMax)) out-of-pocket max in real bills, plus \(EcilyFormat.currency(12 * plan.premium)) in premiums = \(EcilyFormat.currency(myCost)). The plan you skipped would've capped you \(EcilyFormat.currency(extra)) lower in the exact year you got sick."
            }
            return DecisionOutcome(
                met: met,
                predicted: plan.deductible,
                actual: myCost,
                feltCost: max(0, extra),
                feltCostString: felt,
                choiceLabel: plan.label,
                bestLabel: bestPlan.label,
                prompt: "Of a $42,000 bad year, how much do YOU pay?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Same $42,000 year: the HDHP costs \(EcilyFormat.currency(hdhpBad)) all-in, the richer plan \(EcilyFormat.currency(richBad)). The lowest premium isn't the cheapest plan. The out-of-pocket max is the wall. Compare premium + worst-case ceiling, not the monthly bill."
        },
        honestyNote: "Illustrative ACA-style example plans. Real deductibles and OOP maxes vary by plan and marketplace."
    )
}

// MARK: - ir_03 "Who Pays the Crash" (fork)
//
// Pick liability limits, then cause a scripted at-fault crash. Real cap-math:
// per-person and per-accident caps clip the bill, and everything ABOVE the cap
// lands on YOU as personal debt. State-minimum limits save ~$18/mo and then
// leave you owing $22,000 when the injuries breach the cap. Losable move: the
// cheap 25/50/25 to save $216/yr.
private func ir03_whoPaysTheCrash() -> DecisionConfig {
    // limits in thousands: perPerson / perAccident (bodily) / property
    struct Limits { let id, label: String; let perPerson, perAccident, property, monthly: Double }
    let minLimits = Limits(id: "min", label: "State minimum 25/50/25", perPerson: 25_000, perAccident: 50_000, property: 25_000, monthly: 47)
    let upLimits  = Limits(id: "up",  label: "Upgraded 100/300/100",  perPerson: 100_000, perAccident: 300_000, property: 100_000, monthly: 65)

    // scripted at-fault crash: two people injured, their car wrecked
    let injuryPerson1 = 46_000.0
    let injuryPerson2 = 26_000.0          // total bodily $72,000
    let injuryTotal = injuryPerson1 + injuryPerson2
    let propertyBill = 19_000.0

    // real cap-math: per-person cap clips each victim, per-accident caps the sum,
    // property cap clips the property bill; the remainder is YOUR debt.
    func youOwe(_ l: Limits) -> Double {
        let paidP1 = min(injuryPerson1, l.perPerson)
        let paidP2 = min(injuryPerson2, l.perPerson)
        let bodilyPaid = min(paidP1 + paidP2, l.perAccident)
        let bodilyOwed = injuryTotal - bodilyPaid
        let propertyOwed = max(0, propertyBill - l.property)
        return bodilyOwed + propertyOwed
    }

    let minOwed = youOwe(minLimits)   // breach → personal debt
    let upOwed  = youOwe(upLimits)    // $0
    let premiumDelta = (minLimits.monthly - upLimits.monthly) * 12   // -$216 (min "saves")

    return DecisionConfig(
        lessonID: "ir_03",
        archetype: .fork,
        eyebrow: "WHO PAYS THE CRASH",
        predictionPrompt: "You cause a crash. Injuries total $72,000. You have liability insurance. How much lands on YOU personally?",
        predictionOptions: ["$0. I'm insured", "A few hundred", "Tens of thousands"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork([
            Choice(id: "min", label: "State minimum 25/50/25", subtitle: "$47/mo · saves $18/mo", icon: "dollarsign.circle"),
            Choice(id: "up", label: "Upgraded 100/300/100", subtitle: "$65/mo · much higher caps", icon: "shield.lefthalf.filled"),
        ]),
        actionPrompt: "First policy as a new driver. Pick your liability limits, then a scripted at-fault crash runs the bill: two people hurt ($72,000), their car wrecked ($19,000).",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: minOwed,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: upLimits.label, prompt: "Who pays the crash")
            }
            let limits = (choice.id == "min") ? minLimits : upLimits
            let owed = youOwe(limits)
            // the upgrade saves you from the breach; minimum loses if it leaves debt
            let met = owed <= 0.5
            let yearlyPremium = limits.monthly * 12
            let felt: String
            if owed > 0 {
                let savedVsUp = (upLimits.monthly - limits.monthly) * 12
                felt = "Your policy paid its caps and stopped. \(EcilyFormat.currency(owed)) in injury bills landed on YOU. They can garnish your paycheck for it. The \(EcilyFormat.currency(abs(savedVsUp))) a year you saved on premiums sits next to a \(EcilyFormat.currency(owed)) personal debt."
            } else {
                felt = "Your higher caps absorbed the whole $91,000 crash. You owe $0 personally. The extra \(EcilyFormat.currency(abs(premiumDelta))) a year in premiums just bought you out of a five-figure debt."
            }
            return DecisionOutcome(
                met: met,
                predicted: 0,
                actual: owed,
                feltCost: owed,
                feltCostString: felt,
                choiceLabel: limits.label,
                bestLabel: upLimits.label,
                prompt: "Injuries total $72,000. How much lands on YOU?",
                actualString: owed > 0 ? "\(EcilyFormat.currency(owed)) on you" : "$0 on you",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "State minimum here leaves you owing \(EcilyFormat.currency(minOwed)); the upgrade owes \(EcilyFormat.currency(upOwed)) for \(EcilyFormat.currency(abs(premiumDelta))) more a year. Liability is the one thing you must NOT self-insure. A crash can cost more than you'll ever have. Never under-insure what can ruin you."
        },
        honestyNote: "25/50/25 is a typical state minimum, but exact required limits vary by state."
    )
}

// MARK: - ir_04 "Who Covers Your Stuff" (sequence)
//
// Route five scripted disasters onto the policy that ACTUALLY pays: Landlord,
// Your renters policy, or Nobody. Real assignment-scoring: each peril has one
// true payer; a wrong route lands that loss on YOUR balance. The near-universal
// trap is "Landlord covers my burned laptop". His policy rebuilds the walls,
// your stuff stays ash. Losable move: route your belongings to the landlord.
private func ir04_whoCoversYourStuff() -> DecisionConfig {
    // options per round: 0 = Landlord, 1 = Your renters policy, 2 = Nobody (you eat it)
    let opts = ["Landlord's policy", "Your renters policy", "Nobody. You eat it"]
    let rounds = [
        Round(id: "fire",  prompt: "An apartment fire destroys your laptop, clothes, and gaming setup ($2,600). Whose policy replaces them?",
              options: opts, bestIndex: 1, costIfWrong: 2_600),
        Round(id: "sued",  prompt: "A friend slips in your kitchen and sues you for $4,000. What covers it?",
              options: opts, bestIndex: 1, costIfWrong: 4_000),
        Round(id: "hotel", prompt: "A burst pipe forces you into a hotel for two weeks ($1,500). What pays?",
              options: opts, bestIndex: 1, costIfWrong: 1_500),
        Round(id: "bike",  prompt: "Your $600 bike is stolen from the building lobby. What covers it?",
              options: opts, bestIndex: 1, costIfWrong: 600),
        Round(id: "roof",  prompt: "The building's roof collapses. Who pays to rebuild the structure?",
              options: opts, bestIndex: 0, costIfWrong: 0),   // landlord's building. Correct
    ]
    let bestIndex = Dictionary(uniqueKeysWithValues: rounds.map { ($0.id, $0.bestIndex) })
    let costByID  = Dictionary(uniqueKeysWithValues: rounds.map { ($0.id, $0.costIfWrong) })
    let totalAtRisk = rounds.reduce(0.0) { $0 + $1.costIfWrong }   // $8,700 your-stuff exposure

    return DecisionConfig(
        lessonID: "ir_04",
        archetype: .sequence,
        eyebrow: "WHO COVERS YOUR STUFF",
        predictionPrompt: "Your apartment burns. Your laptop, clothes, and gaming setup are gone. Whose insurance replaces them?",
        predictionOptions: ["The landlord's", "Mine (renters)", "Nobody"],
        predictionAnswerIndex: 1,
        choiceSpace: .sequence(rounds),
        actionPrompt: "Move-in day. Route each disaster onto the policy that actually pays. The landlord's policy only ever covers the BUILDING.",
        simulate: { action in
            guard case .verdicts(let picks) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: totalAtRisk,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "Your renters policy", prompt: "Who covers your stuff")
            }
            var eaten = 0.0
            var wrongRoutedToLandlord = false
            for (i, round) in rounds.enumerated() {
                guard i < picks.count else { continue }
                let chosen = picks[i]
                let correct = bestIndex[round.id] ?? round.bestIndex
                if chosen != correct {
                    eaten += costByID[round.id] ?? 0
                    if chosen == 0 && round.id != "roof" { wrongRoutedToLandlord = true }
                }
            }
            let premiumsSaved = 0.0   // they kept the $15/mo policy in this stage
            let met = eaten <= 0.5
            let felt: String
            if met {
                felt = "Every loss routed to the policy that actually pays. Your renters policy ($15/mo) caught \(EcilyFormat.currency(totalAtRisk)) of losses; the landlord's covered the building."
            } else if wrongRoutedToLandlord {
                felt = "You sent your belongings to the landlord. His policy rebuilt clean white walls. And your stuff stayed a pile of ash. \(EcilyFormat.currency(eaten)) in losses he never covers landed on YOU."
            } else {
                felt = "\(EcilyFormat.currency(eaten)) in losses landed on no one but you. The landlord covers walls, not your life inside them."
            }
            return DecisionOutcome(
                met: met,
                predicted: premiumsSaved,
                actual: eaten,
                feltCost: eaten,
                feltCostString: felt,
                choiceLabel: met ? "routed it right" : "mis-routed a loss",
                bestLabel: "Your renters policy",
                prompt: "Apartment burns. Whose insurance replaces your stuff?",
                actualString: eaten > 0 ? "\(EcilyFormat.currency(eaten)) on you" : "$0 on you",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Skip the $15/mo ($180/yr) and a single fire-plus-lawsuit year leaves \(EcilyFormat.currency(totalAtRisk - 0)) on you. The landlord's policy covers the BUILDING, never your belongings, your liability, or your hotel. Renters insurance is the cheapest big-exposure cover you'll ever buy."
        },
        honestyNote: "Replacement-cost coverage pays full price; cash-value (ACV) pays the depreciated value, often a fraction."
    )
}

// MARK: - ir_05 "Do You Need It Yet?" (fork)
//
// Age 17, no dependents, a salesperson pressing whole life. Real two-fund math:
// whole-life premium is ~12× term, year-one cash value ≈ $0 (front-loaded
// commission), and "buy term + invest the difference" compounds at 7% into a
// gap a whole-life cash bar can't catch. The trap: insurance feels "always
// good," so the losable move is BUYING when you have no one to protect.
private func ir05_doYouNeedItYet() -> DecisionConfig {
    // 17-year-old: zero dependents → income to replace = $0 → need = $0
    let dependents = 0
    let termMonthly = 18.0            // a 17yo term rate (illustrative)
    let wholeMonthly = termMonthly * 12   // whole ≈ 12× term ≈ $216/mo, call it the $300 tier
    let wholePremium = 300.0          // what the agent is actually pitching
    let years = 8                     // 17 → 25, before any dependents arrive
    let n = years * 12
    let r = 0.07                      // real market
    let wholeInternal = 0.02          // whole-life internal return after commission

    // FV of investing the difference (buy term, invest the rest) at 7% monthly
    func futureValue(monthly: Double, annualRate: Double, months: Int) -> Double {
        let i = annualRate / 12
        guard i > 0 else { return monthly * Double(months) }
        return monthly * ((pow(1 + i, Double(months)) - 1) / i)
    }
    let investDifference = wholePremium - termMonthly                 // ≈ $282/mo invested
    let indexValue = futureValue(monthly: investDifference, annualRate: r, months: n)
    // Buy NOTHING and you pay no premium at all, so the FULL $300/mo compounds
    // (vs the term buyer, who spends $18 on protection and invests the $282 rest).
    let buyNothingValue = futureValue(monthly: wholePremium, annualRate: r, months: n)
    // Whole-life cash value, derived on its OWN terms (not reusing the index investor's $282):
    // the whole-life buyer pays the full $300. Inside that premium, the real protection
    // (cost of insurance) is the term-equivalent rate; the rest is the policy's savings leg.
    let costOfInsurance = termMonthly                                 // protection cost baked into the premium
    let wholeSavingsContribution = wholePremium - costOfInsurance     // $282/mo that *could* compound
    // Front-loaded commission: the entire first policy year goes to the agent, so only the
    // remaining months actually grow at the slow internal rate. No bare magic multiplier.
    let commissionMonths = 12
    let wholeCash = futureValue(monthly: wholeSavingsContribution,
                                annualRate: wholeInternal,
                                months: n - commissionMonths)
    let wealthGap = indexValue - wholeCash
    let totalPaidToWhole = wholePremium * Double(n)                   // dollars handed over
    let termPaid = termMonthly * Double(n)                            // 8 yrs of cheap protection you didn't need
    let termNet = indexValue - termPaid                               // the term buyer's net position vs the best path

    return DecisionConfig(
        lessonID: "ir_05",
        archetype: .fork,
        eyebrow: "DO YOU NEED IT YET?",
        predictionPrompt: "A salesperson says buy whole life NOW to 'lock in your youth. It's an investment.' At 17 with no one depending on your income, do you need life insurance?",
        predictionOptions: ["Yes. Lock it in young", "Only term, just in case", "No. No dependents, no need"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork([
            Choice(id: "whole", label: "Buy Whole Life", subtitle: "$300/mo · 'builds cash value'", icon: "lock.shield.fill"),
            Choice(id: "term", label: "Buy Term", subtitle: "$18/mo · pure protection", icon: "shield"),
            Choice(id: "none", label: "Buy Nothing", subtitle: "invest the money instead", icon: "chart.line.uptrend.xyaxis"),
        ]),
        actionPrompt: "You're 17. No partner, no kids, no one lives on your paycheck. Make the call. Then run 8 years forward to age 25.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: indexValue,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "Buy nothing, invest it", prompt: "Do you need it yet")
            }
            // need is gated by dependents, not age. At 17 with 0 dependents, need = $0.
            let needed = dependents > 0
            let met = !needed && choice.id == "none"   // right move: no need → don't buy
            let felt: String
            switch choice.id {
            case "whole":
                felt = "Eight years of $300/mo = \(EcilyFormat.currency(totalPaidToWhole)) handed over. Your 'cash value' grew to about \(EcilyFormat.currency(wholeCash)). Most of year one was the agent's commission. The same money in an index fund would be \(EcilyFormat.currency(indexValue)): a \(EcilyFormat.currency(wealthGap)) gap, to insure an income nobody depends on."
            case "term":
                felt = "Term is cheap real protection. But at 17 with zero dependents there's no income to replace, so you're paying \(EcilyFormat.currency(termMonthly * Double(n))) over 8 years for a risk that doesn't exist yet."
            default:
                felt = "Right call: no dependents, no need. The full \(EcilyFormat.currency(wholePremium))/mo you didn't hand an agent grew to about \(EcilyFormat.currency(buyNothingValue)) by 25. And you can still lock cheap term the moment a baby actually depends on you."
            }
            // Each losing branch reports its OWN honest number. Whole life shows the
            // stunted cash value (felt cost = the wealth gap). Term shows the net
            // position after the premium it wasted (felt cost = the premium paid for a
            // risk that doesn't exist yet). Only "none" gets the full best number and $0 cost.
            let actualValue: Double
            let feltAmount: Double
            switch choice.id {
            case "whole":
                actualValue = wholeCash
                feltAmount = wealthGap
            case "term":
                actualValue = termNet
                feltAmount = termPaid
            default:
                actualValue = buyNothingValue
                feltAmount = 0
            }
            return DecisionOutcome(
                met: met,
                predicted: 0,
                actual: actualValue,
                feltCost: max(0, feltAmount),
                feltCostString: felt,
                choiceLabel: choice.label,
                bestLabel: "Buy nothing, invest it",
                prompt: "At 17 with no dependents. Do you need life insurance?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Life insurance replaces income for people who DEPEND on it. No dependents, no need yet. When you do need it: term is cheap pure protection, whole life is ~12× the cost (much of year one is commission). Buy term, invest the difference. Here that difference grew to \(EcilyFormat.currency(indexValue)) vs \(EcilyFormat.currency(wholeCash)) of cash value."
        },
        honestyNote: "Modeled at 7% market return and a ~2% whole-life internal return after commission. Real policies and markets vary."
    )
}

// MARK: - ir_06 "What Your Paycheck Buys" (allocate)
//
// First $600 paycheck. Route the FICA deductions onto the benefit each actually
// funds. With a "personal account with my name on it" decoy as the losable
// target. Real benefit math: SS = 6.2%, Medicare = 1.45%, and the layoff bridge
// replaces only ~45% of wages (not your full salary). Losable move: route SS to
// the decoy "account," over-counting a safety net that's really pay-as-you-go.
private func ir06_whatYourPaycheckBuys() -> DecisionConfig {
    let gross = 600.0                 // weekly paycheck
    let ssRate = 0.062
    let medicareRate = 0.0145
    let uiReplacement = 0.45          // partial bridge, varies by state
    let monthlyRent = 900.0

    let ssAmount = gross * ssRate            // $37.20/wk
    let medicareAmount = gross * medicareRate // $8.70/wk
    let uiWeekly = gross * uiReplacement     // ~$270/wk if laid off
    let uiMonthly = uiWeekly * 4.0           // ~$1,080/mo
    let monthlyBills = monthlyRent + 480.0   // rent + groceries ≈ $1,380/mo
    let shortfall = monthlyBills - uiMonthly // the hole the bridge leaves

    // Allocate the weekly FICA-relevant dollars onto the bucket each truly funds.
    // The "personal account" decoy has rate 0 and is the wrong destination for SS.
    // met is decided in simulate by checking the routing, NOT by the bucket rate.
    let buckets = [
        Bucket(id: "ssben", label: "Retirement + Disability + Survivor",
               subtitle: "what the 6.2% actually buys", rate: 0, icon: "figure.2.and.child.holdinghands"),
        Bucket(id: "medicare", label: "Health at 65 (Medicare)",
               subtitle: "what the 1.45% buys", rate: 0, icon: "cross.case.fill"),
        Bucket(id: "bridge", label: "Layoff bridge (Unemployment)",
               subtitle: "partial, ≤26 weeks", rate: 0, icon: "lifepreserver.fill"),
        Bucket(id: "myaccount", label: "A personal account with my name on it",
               subtitle: "feels right. But FICA isn't this", rate: 0, icon: "person.crop.circle.badge.xmark"),
    ]
    let totalToRoute = ssAmount + medicareAmount   // the FICA dollars on this check

    return DecisionConfig(
        lessonID: "ir_06",
        archetype: .allocate,
        eyebrow: "WHAT YOUR PAYCHECK BUYS",
        predictionPrompt: "You get laid off making $600/week. Unemployment kicks in. How much of that $600 does it actually replace?",
        predictionOptions: ["Nearly all of it", "About half", "About 10%"],
        predictionAnswerIndex: 1,
        choiceSpace: .allocate(buckets, total: totalToRoute),
        actionPrompt: "Your first $600 paycheck. Route the FICA deductions ($37.20 Social Security + $8.70 Medicare) onto the benefit each one actually funds.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: gross, actual: uiWeekly,
                                       feltCost: 0, feltCostString: "", choiceLabel: "",
                                       bestLabel: "Retirement + Disability + Survivor", prompt: "What your paycheck buys")
            }
            // The losable move: any FICA dollar routed to the "personal account" decoy
            // means you believe it's YOUR money in an account. It isn't (pay-as-you-go).
            let toDecoy = split["myaccount"] ?? 0
            let toRealBenefits = (split["ssben"] ?? 0) + (split["medicare"] ?? 0) + (split["bridge"] ?? 0)
            let routedRight = toDecoy <= 0.5 && toRealBenefits >= totalToRoute - 0.5
            let met = routedRight
            let felt: String
            if met {
                felt = "Routed right: your 6.2% buys a CLAIM on retirement, disability, and survivor benefits. Not a balance with your name on it. It's pay-as-you-go: today's workers fund today's retirees. And the layoff bridge only ever replaces about \(EcilyFormat.currency(uiWeekly)) of your $600. A bridge, not a salary."
            } else {
                felt = "You routed \(EcilyFormat.currency(toDecoy)) to 'a personal account with my name on it.' There is no such account. FICA is pay-as-you-go, today's workers fund today's retirees. You just over-counted your safety net by treating insurance as savings."
            }
            // Show the real felt gap: the unemployment shortfall on the budget.
            return DecisionOutcome(
                met: met,
                predicted: gross,
                actual: uiWeekly,
                feltCost: max(0, shortfall),
                feltCostString: felt + " On a $1,380/mo budget, the ~\(EcilyFormat.currency(uiMonthly))/mo bridge leaves a \(EcilyFormat.currency(shortfall)) hole. Exactly what an emergency fund is for.",
                choiceLabel: met ? "routed FICA right" : "routed FICA to a fake account",
                bestLabel: "Retirement + Disability + Survivor",
                prompt: "Laid off at $600/wk. How much does unemployment replace?",
                actualString: "\(EcilyFormat.currency(uiWeekly))/wk replaced",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Every paycheck, 6.2% buys Social Security (retirement + disability + survivor) and 1.45% buys Medicare. Insurance you're already paying for, not a savings account. Unemployment is a partial bridge (~\(EcilyFormat.currency(uiWeekly)) of $600), not your full salary. You're buying a claim, not a balance."
        },
        honestyNote: "Unemployment replacement rate, cap, and duration vary significantly by state; SS/Medicare rates are the federal FICA percentages. Benefit-cut framing is a projection, not a certainty."
    )
}
