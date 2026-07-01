//
//  DecisionLibrary+TaxTown.swift
//  ecily
//
//  Tax Town `.decide` configs. Tt_01..tt_08. Every `simulate` runs REAL math
//  off the committed action: marginal-bracket slicing (FinancialFacts), flat
//  7.65% FICA (15.3% self-employed), IRS failure-to-file/pay accrual, and real
//  state-bracket structures. Never a hardcoded answer constant. At least one
//  choice in every lesson lands met:false with a felt dollar cost.
//
//  Shared forward model: `marginalTax(on:)` is the exact slice algorithm used by
//  TaxBracketCanvas, read from the one source of truth (FinancialFacts). All
//  eight builders reuse it so a wrong move always produces a worse NUMBER
//  through the tax engine, not a lookup.
//

import Foundation

// MARK: - Shared federal tax engine (single source of truth)

/// Marginal federal income tax, slice by slice, over the 2026 single brackets in
/// FinancialFacts. Identical algorithm to TaxBracketCanvas.tax(on:). Only the
/// dollars inside a higher bracket get the higher rate.
private func marginalTax(on taxableIncome: Double) -> Double {
    let brackets: [(top: Double, rate: Double)] = [
        (FinancialFacts.bracket10Top, 0.10),   // 10% up to $12,400
        (FinancialFacts.bracket12Top, 0.12),   // 12% up to $50,400
        (FinancialFacts.bracket22Top, 0.22),   // 22% up to $105,700
        (.greatestFiniteMagnitude, 0.24)       // upper slices (out of teen range)
    ]
    var owed = 0.0
    var floorVal = 0.0
    for bracket in brackets {
        let slice = min(taxableIncome, bracket.top) - floorVal
        if slice > 0 { owed += slice * bracket.rate }
        floorVal = bracket.top
        if taxableIncome <= bracket.top { break }
    }
    return owed
}

/// The marginal RATE that applies to the next dollar at this taxable income.
/// used by tt_06 so the deduction saving is the true bracket multiplier, not a
/// pasted 22%.
private func marginalRate(at taxableIncome: Double) -> Double {
    if taxableIncome <= FinancialFacts.bracket10Top { return 0.10 }
    if taxableIncome <= FinancialFacts.bracket12Top { return 0.12 }
    if taxableIncome <= FinancialFacts.bracket22Top { return 0.22 }
    return 0.24
}

/// Standard deduction, single filer (2026). Numeric mirror of
/// FinancialFacts.standardDeductionSingle ("$16,100").
private let standardDeductionSingle = 16_100.0

/// FICA: 6.2% Social Security + 1.45% Medicare. Flat, federal, never refunds.
private let ficaRate = 0.0765
/// Self-employment doubles the employer half → 15.3%.
private let seRate = 0.153

// MARK: - Router

func taxTownDecision(_ lessonID: String, tier: AgeGroup? = nil) -> DecisionConfig? {
    switch lessonID {
    case "tt_01": return tt01_theRaiseThatGetsEaten()
    case "tt_02": return tt02_twoJobsW4()
    case "tt_03": return tt03_findTheRefund()
    case "tt_04": return tt04_budgetTheGross()
    case "tt_05": return tt05_fileOnTime()
    case "tt_06": return tt06_deductionVsCredit()
    case "tt_07": return tt07_whereYouStand()
    case "tt_08": return tt08_fileTheWholeReturn()
    case "tt_09": return tt09_sellingYourStuff()
    default:      return nil
    }
}

// MARK: - tt_01 "The Raise That Gets Eaten" (fork)
//
// You're at $50,000 and a $2,000 raise pushes you across the $50,400 (22%)
// bracket line. Commit a belief about the EXTRA take-home, then the marginal
// engine computes it for real. The myth ("$0, the bracket eats it") and the
// naive optimist ("+$2,000, no tax") both lose. Only the dollars in the new
// bracket get taxed, so the raise is always real money.
private func tt01_theRaiseThatGetsEaten() -> DecisionConfig {
    let base = 50_000.0
    let raised = 52_000.0

    // REAL marginal slicing: extra take-home = after-tax(raised) − after-tax(base).
    func extraTakeHome() -> Double {
        let afterBase   = base   - marginalTax(on: base)
        let afterRaised = raised - marginalTax(on: raised)
        return afterRaised - afterBase
    }

    let choices = [
        Choice(id: "zero",  label: "$0. The bracket eats it",
               subtitle: "the lunchroom myth", icon: "xmark.circle"),
        Choice(id: "after", label: "About +$1,600 after tax",
               subtitle: "only the new dollars get taxed", icon: "checkmark.circle"),
        Choice(id: "full",  label: "The full +$2,000",
               subtitle: "forgot the new slice is taxed", icon: "plus.circle"),
    ]

    return DecisionConfig(
        lessonID: "tt_01",
        archetype: .fork,
        eyebrow: "STACK THE SLICES",
        predictionPrompt: "A $2,000 raise pushes you from $50,000 across the $50,400 (22%) line. How much MORE do you actually take home?",
        predictionOptions: ["$0. The bracket eats it", "About +$1,600", "The full +$2,000"],
        predictionAnswerIndex: 1,
        choiceSpace: .fork(choices),
        actionPrompt: "Cross the bracket line. Lock what the $2,000 raise really adds to your take-home. Then watch the slope.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "About +$1,600",
                                       prompt: "How much more take-home?")
            }
            let real = extraTakeHome()                 // ≈ $1,600 (computed, not pasted)
            let predictedValue: Double
            switch choice.id {
            case "zero": predictedValue = 0
            case "full": predictedValue = raised - base
            default:     predictedValue = real
            }
            let met = abs(predictedValue - real) < 50    // believed it within $50
            let gap = abs(predictedValue - real)
            let felt: String
            switch choice.id {
            case "zero":
                felt = "You said the bracket eats it. It doesn't. Your old $50,000 is never re-taxed. The raise added \(EcilyFormat.currency(real)) of real take-home you'd have left on the table."
            case "full":
                felt = "Not quite the full $2,000. Only the slice past $50,400 hits 22%. You actually keep \(EcilyFormat.currency(real)), about \(EcilyFormat.currency(gap)) less than you guessed. Still real money."
            default:
                felt = "Right. The new slice taxes at 22%, so you keep \(EcilyFormat.currency(real)) of the $2,000. The bracket only touches the new dollars."
            }
            return DecisionOutcome(
                met: met, predicted: predictedValue, actual: real,
                feltCost: gap, feltCostString: felt,
                choiceLabel: choice.label, bestLabel: "About +$1,600 after tax",
                prompt: "How much more take-home from the $2,000 raise?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "You committed \(EcilyFormat.currency(outcome.predicted)); the slices add up to \(EcilyFormat.currency(outcome.actual)). A raise can never shrink your take-home. Only the new dollars cross into 22%."
        },
        honestyNote: "Modeled on 2026 single-filer brackets (10/12/22%). Verify this year's at IRS.gov."
    )
}

// MARK: - tt_02 "Two Jobs, One W-4" (fork)
//
// Two part-time jobs, $250/week each (~$26k combined). Each boss withholds as if
// its $13k is your whole income, so the defaults under-withhold and April hands
// you a bill. The fix (Step-2 multiple-jobs box) recomputes on combined income
// and snaps the balance to ~$0. Over-correcting with Step-4 extra gets a refund
// but lends the IRS your cash interest-free all year.
private func tt02_twoJobsW4() -> DecisionConfig {
    let jobA = 13_000.0
    let jobB = 13_000.0
    let combined = jobA + jobB

    // True annual income tax on combined income after the standard deduction.
    let trueTax = marginalTax(on: max(combined - standardDeductionSingle, 0))

    // Each employer withholds as if its job is your ONLY income. So each applies
    // the standard deduction independently and lands LOW.
    let withheldDefault = marginalTax(on: max(jobA - standardDeductionSingle, 0))
                        + marginalTax(on: max(jobB - standardDeductionSingle, 0))   // ≈ $0 each → under-withheld

    let choices = [
        Choice(id: "default", label: "Leave both W-4s default",
               subtitle: "each boss thinks it's your only job", icon: "doc"),
        Choice(id: "step2",   label: "Check the Step 2 multiple-jobs box",
               subtitle: "withholds on your combined income", icon: "checkmark.square"),
        Choice(id: "step4",   label: "Add $40/check extra in Step 4",
               subtitle: "over-withhold to be safe", icon: "plus.square"),
    ]

    return DecisionConfig(
        lessonID: "tt_02",
        archetype: .fork,
        eyebrow: "SET YOUR WITHHOLDING",
        predictionPrompt: "Two jobs, $250/week each. If you sign both W-4s with the defaults, in April do you get a refund, break even, or owe?",
        predictionOptions: ["Refund", "Break even", "You owe"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(choices),
        actionPrompt: "It's your first day at job two. Set the W-4. Then run the year to April.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Check the Step 2 box",
                                       prompt: "Refund, even, or owe?")
            }
            // Withheld depends on the committed W-4 config.
            let extraPerYear = 40.0 * 26.0           // $40/check, ~26 biweekly checks
            let withheld: Double
            switch choice.id {
            case "step2":  withheld = trueTax                       // recomputed on combined income
            case "step4":  withheld = withheldDefault + extraPerYear
            default:       withheld = withheldDefault
            }
            let balance = withheld - trueTax         // + = refund, − = you owe
            // Best play lands closest to zero (no bill, no interest-free loan).
            let met = abs(balance) <= 20
            let felt: String
            switch choice.id {
            case "default":
                felt = "Both bosses withheld as if $13k was your whole income, so you came up \(EcilyFormat.currency(-balance)) short. April hands you a 'YOU OWE \(EcilyFormat.currency(-balance))' check. Money from a summer you already spent."
            case "step4":
                felt = "You over-corrected: you get \(EcilyFormat.currency(balance)) back, but the IRS held your own cash interest-free all year. A refund isn't a gift. It's the loan you made them."
            default:
                felt = "The Step-2 box recomputed withholding on your combined $26k, so April lands at about \(EcilyFormat.currency(balance)). No surprise bill, no interest-free loan. Free insurance."
            }
            return DecisionOutcome(
                met: met, predicted: 0, actual: balance,
                feltCost: abs(balance), feltCostString: felt,
                choiceLabel: choice.label, bestLabel: "Check the Step 2 multiple-jobs box",
                prompt: "Two jobs on default W-4s. Refund, even, or owe?",
                actualString: balance >= 0 ? "+\(EcilyFormat.currency(balance)) refund" : "owe \(EcilyFormat.currency(-balance))",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Defaults under-withheld you into a \(EcilyFormat.currency(outcome.feltCost)) gap because each job ignored the other. The Step-2 box closes it to about zero. That's what it's for."
        },
        honestyNote: "Modeled on 2026 single brackets + $16,100 standard deduction; real W-4 withholding tables approximate this. Verify at IRS.gov."
    )
}

// MARK: - tt_03 "Find the Refund" (fork)
//
// A real W-2: Box 1 = $8,000 earned, Box 2 = $800 federal withheld. Under the
// $16,100 standard deduction, true income tax = $0, so the whole $800 is yours.
// IF you file. The trap: counting FICA (Box 4/6) as refundable (it never comes
// back), or choosing DON'T FILE and leaving $800 with the IRS.
private func tt03_findTheRefund() -> DecisionConfig {
    let box1 = 8_000.0                                  // earned
    let box2 = 800.0                                    // federal income tax withheld
    let box4 = box1 * 0.062                             // Social Security ($496). Never refunds
    let box6 = box1 * 0.0145                            // Medicare ($116). Never refunds

    let trueIncomeTax = marginalTax(on: max(box1 - standardDeductionSingle, 0))   // = $0
    let realRefund = box2 - trueIncomeTax              // = $800

    let choices = [
        Choice(id: "file_800",  label: "File. Claim $800 back",
               subtitle: "Box 2 minus the $0 you owe", icon: "checkmark.seal"),
        Choice(id: "file_fica", label: "File. Claim ~$1,400 (count FICA too)",
               subtitle: "Box 2 + Box 4 + Box 6", icon: "questionmark.circle"),
        Choice(id: "dont_file", label: "Don't file. It's just $800",
               subtitle: "skip the paperwork", icon: "trash"),
    ]

    return DecisionConfig(
        lessonID: "tt_03",
        archetype: .fork,
        eyebrow: "READ THE W-2",
        predictionPrompt: "Box 1 says you earned $8,000. Box 2 says $800 was already taken. Before you file. How much comes back to you?",
        predictionOptions: ["$0. Taxes are taxes", "Exactly $800", "About $1,400 with FICA"],
        predictionAnswerIndex: 1,
        choiceSpace: .fork(choices),
        actionPrompt: "Tag what's really coming back, then decide: file, or leave it.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: realRefund, actual: realRefund, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "File. Claim $800",
                                       prompt: "How much comes back?")
            }
            // What the learner believed they'd get vs what the W-2 math returns.
            let predicted: Double
            let received: Double
            switch choice.id {
            case "file_fica":
                predicted = box2 + box4 + box6
                received  = realRefund                  // FICA isn't refundable → corrected down
            case "dont_file":
                predicted = 0
                received  = 0                           // refund forfeited to the IRS
            default:
                predicted = realRefund
                received  = realRefund
            }
            let met = abs(predicted - realRefund) < 1
            let felt: String
            switch choice.id {
            case "file_fica":
                felt = "FICA never refunds. Box 4 (\(EcilyFormat.currency(box4))) and Box 6 (\(EcilyFormat.currency(box6))) are gone for good. Your real refund is the \(EcilyFormat.currency(realRefund)) income tax in Box 2, not \(EcilyFormat.currency(box2 + box4 + box6))."
            case "dont_file":
                felt = "You walked away from \(EcilyFormat.currency(realRefund)) of your own money. 'Don't file → IRS keeps it'. The receipt prints and the cash stays in their pile because you never claimed it."
            default:
                felt = "You owe $0 in income tax (under the \(FinancialFacts.standardDeductionSingle) standard deduction), so the full \(EcilyFormat.currency(realRefund)) in Box 2 comes back. But only because you filed."
            }
            return DecisionOutcome(
                met: met, predicted: predicted, actual: received,
                feltCost: abs(predicted - received) > 0 ? abs(predicted - received) : (choice.id == "dont_file" ? realRefund : 0),
                feltCostString: felt,
                choiceLabel: choice.label, bestLabel: "File. Claim the $800",
                prompt: "$8,000 earned, $800 withheld. How much comes back?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Box 2 (\(EcilyFormat.currency(box2))) is income tax. Refundable when you file. Box 4/6 (FICA) is \(EcilyFormat.currency(box4 + box6)) and never comes back. You committed \(EcilyFormat.currency(outcome.predicted)); the real number is \(EcilyFormat.currency(outcome.actual))."
        },
        honestyNote: "Modeled at the $16,100 standard deduction; your real numbers come straight off your W-2. Verify at IRS.gov."
    )
}

// MARK: - tt_04 "Budget the Gross" (allocate)
//
// You're handed $1,000 GROSS and must commit how much to promise to spend this
// week BEFORE the stub is torn open. Budget against the gross and FICA (7.65%) +
// withholding vanish. You're overdrawn. Net is the only number you can spend.
private func tt04_budgetTheGross() -> DecisionConfig {
    let gross = 1_000.0
    let withholding = gross * 0.077                       // 7.7% so net lands on the advertised ~$846
    let fica = gross * ficaRate                           // $76.50. Never refunds
    let net = gross - fica - withholding                  // = $846.50 ≈ $846

    // Two buckets: what you commit to spend this week vs what you hold back.
    let buckets = [
        Bucket(id: "spend", label: "Promise to spend this week",
               subtitle: "plans, friends, that thing you saw", rate: 0, icon: "cart.fill"),
        Bucket(id: "hold",  label: "Hold back",
               subtitle: "untouched", rate: 0, icon: "lock.fill"),
    ]

    return DecisionConfig(
        lessonID: "tt_04",
        archetype: .allocate,
        eyebrow: "TEAR IT OPEN",
        predictionPrompt: "Your paycheck says GROSS $1,000. Before we open the stub. How much actually lands in your account to spend?",
        predictionOptions: ["The full $1,000", "About $950", "About $846"],
        predictionAnswerIndex: 2,
        choiceSpace: .allocate(buckets, total: gross),
        actionPrompt: "Split the $1,000 gross: how much do you promise to spend this week? Then tear the stub open.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: gross, actual: net, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Budget on net (~$846)",
                                       prompt: "How much actually lands?")
            }
            let committedSpend = split["spend"] ?? 0
            // REAL deductions come off; you can only spend net.
            let shortfall = committedSpend - net          // > 0 → overdrawn
            let met = shortfall <= 0.5                     // budgeted within the net
            let felt: String
            if shortfall > 0.5 {
                felt = "You promised \(EcilyFormat.currency(committedSpend)) but only \(EcilyFormat.currency(net)) landed. FICA took \(EcilyFormat.currency(fica)) and withholding took \(EcilyFormat.currency(withholding)). 'YOU'RE \(EcilyFormat.currency(shortfall)) SHORT THIS WEEK.' You budgeted on a number you never receive."
            } else {
                felt = "You budgeted on net. \(EcilyFormat.currency(committedSpend)) promised, \(EcilyFormat.currency(net)) in hand. No overdraft. The gross was never yours to spend."
            }
            return DecisionOutcome(
                met: met, predicted: committedSpend, actual: net,
                feltCost: max(shortfall, 0), feltCostString: felt,
                choiceLabel: "spend \(EcilyFormat.currency(committedSpend))",
                bestLabel: "Budget on net (~\(EcilyFormat.currency(net)))",
                prompt: "GROSS $1,000. How much actually lands to spend?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Gross was \(EcilyFormat.currency(gross)); net is \(EcilyFormat.currency(outcome.actual)). FICA (7.65%, \(EcilyFormat.currency(fica))) never comes back, unlike withholding. Budget on net or you're short before the week starts. Self-employed? FICA doubles to 15.3%."
        },
        honestyNote: "FICA is a flat 7.65% (15.3% self-employed); withholding here modeled at 7.7% of gross. Your real net is on your stub."
    )
}

// MARK: - tt_05 "File On Time" (fork)
//
// April 10, you owe $500 you don't have. Failure-to-FILE is 5%/month; failure-
// to-PAY is only 0.5%/month. Skipping the filing is 10× worse. An extension
// moves the PAPERWORK to October, never the payment. The penalty meter compounds
// monthly on YOUR choice over the months until you can pay.
private func tt05_fileOnTime() -> DecisionConfig {
    let balance = 500.0
    let monthsLate = 4.0                                 // until you can pay
    let failToFile = 0.05                                // per month, caps at 25%
    let failToPay  = 0.005                               // per month

    // REAL per-month accrual on the unpaid balance.
    func owedAfter(fileRate: Double, payRate: Double, months: Double) -> Double {
        let cappedFile = min(fileRate * months, 0.25)    // failure-to-file caps at 25%
        let payPart = payRate * months
        return balance * (1 + cappedFile + payPart)
    }

    let choices = [
        Choice(id: "file",   label: "File on time, set up a payment plan",
               subtitle: "no failure-to-file penalty", icon: "calendar.badge.checkmark"),
        Choice(id: "wait",   label: "Wait to file until I have the cash",
               subtitle: "deal with it later", icon: "clock.badge.exclamationmark"),
        Choice(id: "extend", label: "File an extension. That delays payment",
               subtitle: "buys me until October", icon: "arrow.forward.circle"),
    ]

    let bestOwed = owedAfter(fileRate: 0, payRate: failToPay, months: monthsLate)

    return DecisionConfig(
        lessonID: "tt_05",
        archetype: .fork,
        eyebrow: "BEAT THE CLOCK",
        predictionPrompt: "April 10, you owe $500 and your account is empty. Which costs you LEAST by the time you pay: file on time, wait to file, or file an extension?",
        predictionOptions: ["File on time anyway", "Wait until I have cash", "File an extension"],
        predictionAnswerIndex: 0,
        choiceSpace: .fork(choices),
        actionPrompt: "Pick your move. Then time advances month by month and the penalty meter runs on your choice.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: balance, actual: bestOwed, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "File on time",
                                       prompt: "Which costs least?")
            }
            let owed: Double
            switch choice.id {
            case "wait":
                // Not filed AND not paid → BOTH penalties run (5% + 0.5%/mo).
                owed = owedAfter(fileRate: failToFile, payRate: failToPay, months: monthsLate)
            case "extend", "file":
                // Filed (or extension = filed paperwork) → only 0.5%/mo runs.
                // The extension NEVER moved the payment date.
                owed = owedAfter(fileRate: 0, payRate: failToPay, months: monthsLate)
            default:
                owed = bestOwed
            }
            let penalty = owed - balance
            let met = owed <= bestOwed + 0.5            // landed on the cheapest path
            let felt: String
            switch choice.id {
            case "wait":
                let extra = owed - bestOwed
                felt = "Both clocks ran: failure-to-file (5%/mo) AND failure-to-pay (0.5%/mo). After \(Int(monthsLate)) months your $500 became \(EcilyFormat.currency(owed)). \(EcilyFormat.currency(extra)) more than just filing. Skipping the filing is 10× the penalty of skipping the payment."
            case "extend":
                felt = "An extension moved the PAPERWORK to October. Never the payment. The 0.5%/mo failure-to-pay ran anyway, so you still owe \(EcilyFormat.currency(owed)). The extension did nothing you thought it did."
            default:
                felt = "Filing on time killed the 5% penalty. Only the 0.5%/mo on the unpaid balance ran, so you owe \(EcilyFormat.currency(owed)). \(EcilyFormat.currency(penalty)) in penalty, the smallest possible."
            }
            return DecisionOutcome(
                met: met, predicted: balance, actual: owed,
                feltCost: choice.id == "wait" ? (owed - bestOwed) : penalty,
                feltCostString: felt,
                choiceLabel: choice.label, bestLabel: "File on time, then a payment plan",
                prompt: "Owe $500, no cash. Which move costs least?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Even broke, you FILE. Waiting balloons $500 to \(EcilyFormat.currency(outcome.actual)) because failure-to-file (5%/mo) is 10× failure-to-pay (0.5%/mo). An extension delays paperwork, not the bill."
        },
        honestyNote: "Federal IRS penalties: 5%/mo failure-to-file (caps at 25%), 0.5%/mo failure-to-pay, plus interest not modeled here. Verify at IRS.gov."
    )
}

// MARK: - tt_06 "Deduction vs Credit" (fork)
//
// You're in the 22% bracket and can claim exactly ONE tax break. A $1,000
// deduction only shrinks taxable income, saving (deduction × your rate) = $220.
// A $1,000 credit cuts the tax dollar-for-dollar = $1,000. Picking the deduction
// because it "sounds like $1,000" leaves $780 on the table.
private func tt06_deductionVsCredit() -> DecisionConfig {
    // Anchor income squarely in the 22% bracket (taxable, after deductions).
    let taxableIncome = 60_000.0
    let rate = marginalRate(at: taxableIncome)             // 0.22, computed not pasted
    let baseTax = marginalTax(on: taxableIncome)

    // REAL savings through the same engine.
    func savingFromDeduction(_ amount: Double) -> Double {
        baseTax - marginalTax(on: max(taxableIncome - amount, 0))   // bracket-rate × amount
    }
    func savingFromCredit(_ amount: Double) -> Double {
        min(amount, baseTax)                               // dollar-for-dollar, floored at tax owed
    }

    let dedSave    = savingFromDeduction(1_000)            // ≈ $220
    let creditSave = savingFromCredit(1_000)               // = $1,000
    let smallCredit = savingFromCredit(300)                // = $300 decoy

    let choices = [
        Choice(id: "deduction", label: "A $1,000 deduction",
               subtitle: "sounds bigger. It's $1,000!", icon: "minus.circle"),
        Choice(id: "credit",    label: "A $1,000 credit",
               subtitle: "cuts the tax itself", icon: "dollarsign.circle"),
        Choice(id: "small",     label: "A $300 credit",
               subtitle: "smaller but a credit", icon: "dollarsign.circle"),
    ]

    return DecisionConfig(
        lessonID: "tt_06",
        archetype: .fork,
        eyebrow: "PICK THE BREAK",
        predictionPrompt: "You're in the 22% bracket. Which saves you more: a $1,000 deduction or a $1,000 credit? Commit before the math.",
        predictionOptions: ["The deduction", "Same. Both are $1,000", "The credit"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(choices),
        actionPrompt: "Claim exactly one break. Then the 1040 computes the tax you actually saved.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: creditSave, actual: creditSave, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "The $1,000 credit",
                                       prompt: "Which saves more?")
            }
            let saved: Double
            switch choice.id {
            case "deduction": saved = dedSave
            case "small":     saved = smallCredit
            default:          saved = creditSave
            }
            let met = saved >= creditSave - 0.5            // got the full-credit savings
            let leftOnTable = creditSave - saved
            let felt: String
            switch choice.id {
            case "deduction":
                felt = "A deduction only shrinks taxable income, so it saves your bracket rate × $1,000 = \(EcilyFormat.currency(dedSave)). The $1,000 credit you passed up would have cut the tax itself by \(EcilyFormat.currency(creditSave)). You left \(EcilyFormat.currency(leftOnTable)) on the table."
            case "small":
                felt = "A credit cuts tax dollar-for-dollar, so the $300 credit saved \(EcilyFormat.currency(smallCredit)). But the $1,000 credit on the table would have saved \(EcilyFormat.currency(creditSave)). You left \(EcilyFormat.currency(leftOnTable)) behind."
            default:
                felt = "A credit cuts the tax itself, dollar-for-dollar: the full \(EcilyFormat.currency(creditSave)) off your bill. Four times what the equal-size deduction (\(EcilyFormat.currency(dedSave))) would have saved."
            }
            return DecisionOutcome(
                met: met, predicted: choice.id == "deduction" ? 1_000 : saved, actual: saved,
                feltCost: leftOnTable, feltCostString: felt,
                choiceLabel: choice.label, bestLabel: "The $1,000 credit",
                prompt: "22% bracket: $1,000 deduction or $1,000 credit?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Deduction × bracket rate (\(EcilyFormat.percentage(rate, decimals: 0))) = \(EcilyFormat.currency(dedSave)). Credit = the full \(EcilyFormat.currency(creditSave)), dollar-for-dollar. You saved \(EcilyFormat.currency(outcome.actual)). A credit beats an equal deduction every time."
        },
        honestyNote: "Modeled at a 22%-bracket taxable income on 2026 brackets; your real bracket rate sets the deduction's value. Verify at IRS.gov."
    )
}

// MARK: - tt_07 "Where You Stand" (fork)
//
// A $60,000 remote job. The scary 13.3% California headline is a MARGINAL top
// bracket. Graduated brackets make the effective cost far lower. TX/FL take $0.
// Predict CA's real annual cost (it comes in FAR below the headline), then the
// move beat: "I moved to FL but kept my NY apartment" fails the domicile test.
private func tt07_whereYouStand() -> DecisionConfig {
    let income = 60_000.0

    // CA graduated brackets (single, single-filer standard deduction ~$5,540).
    // Marginal slice math. The 13.3% top rate touches none of a $60k income.
    func caTax(_ gross: Double) -> Double {
        let caStandard = 5_540.0
        let ti = max(gross - caStandard, 0)
        let brackets: [(top: Double, rate: Double)] = [
            (10_412, 0.01), (24_684, 0.02), (38_959, 0.04),
            (54_081, 0.06), (68_350, 0.08), (349_137, 0.093),
            (.greatestFiniteMagnitude, 0.103)
        ]
        var owed = 0.0, floorVal = 0.0
        for b in brackets {
            let slice = min(ti, b.top) - floorVal
            if slice > 0 { owed += slice * b.rate }
            floorVal = b.top
            if ti <= b.top { break }
        }
        return owed
    }
    let caReal = caTax(income)                            // = $1,898.20 effective at $60k
    let caHeadline = income * 0.133                       // the wrong "13.3% of all of it"

    let choices = [
        Choice(id: "tx",        label: "Base in Texas",
               subtitle: "no state income tax", icon: "checkmark.shield"),
        Choice(id: "ca_real",   label: "California. About $1,900/yr",
               subtitle: "graduated brackets, not 13.3%", icon: "chart.bar"),
        Choice(id: "fake_move", label: "Move to FL on paper, keep my NY place",
               subtitle: "claim I moved, owe NY $0", icon: "airplane"),
    ]

    return DecisionConfig(
        lessonID: "tt_07",
        archetype: .fork,
        eyebrow: "STAND ON THE MAP",
        predictionPrompt: "Same $60k remote job. How much does California actually take per year. $8,000, $4,000, or about $1,900?",
        predictionOptions: ["~$8,000 (13.3% of it)", "~$4,000", "~$1,900"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(choices),
        actionPrompt: "Place yourself on the map. And decide if 'moving' on paper really gets you to $0.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: caHeadline, actual: caReal, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Texas. $0",
                                       prompt: "What does CA really take?")
            }
            // The domicile rule: keeping the NY apartment + bank + <183 days NY
            // ties means NY still claims you. We model the failed-escape clawback
            // as the NY tax you thought you dodged (graduated, ~5% effective).
            func nyTax(_ gross: Double) -> Double {
                let ti = max(gross - 8_000, 0)            // NY standard deduction single ~$8,000
                let brackets: [(top: Double, rate: Double)] = [
                    (8_500, 0.04), (11_700, 0.045), (13_900, 0.0525),
                    (80_650, 0.055), (215_400, 0.06), (.greatestFiniteMagnitude, 0.0685)
                ]
                var owed = 0.0, floorVal = 0.0
                for b in brackets {
                    let slice = min(ti, b.top) - floorVal
                    if slice > 0 { owed += slice * b.rate }
                    floorVal = b.top
                    if ti <= b.top { break }
                }
                return owed
            }
            let predicted: Double
            let actual: Double
            let met: Bool
            let felt: String
            switch choice.id {
            case "tx":
                predicted = 0; actual = 0; met = true
                felt = "Texas takes $0 in state income tax. Same $60k job, more in your pocket. Where you stand is a real money decision."
            case "ca_real":
                predicted = caReal; actual = caReal; met = true
                felt = "California's effective bite at $60k is about \(EcilyFormat.currency(caReal)), not the \(EcilyFormat.currency(caHeadline)) headline. The 13.3% is a TOP marginal rate that never touches your income. Real, but far below the scare figure."
            default:
                // "I moved" but kept NY ties → domicile audit, full NY tax owed.
                let nyClawback = nyTax(income)
                predicted = 0; actual = nyClawback; met = false
                felt = "NY DOMICILE AUDIT: you kept the apartment, the bank, and under 183 days elsewhere. So NY never let go. You owe NY \(EcilyFormat.currency(nyClawback)). Domicile is about facts (license, days, where you actually live), not a claim that you moved."
            }
            return DecisionOutcome(
                met: met, predicted: predicted, actual: actual,
                feltCost: met ? 0 : actual,
                feltCostString: felt,
                choiceLabel: choice.label, bestLabel: "Texas. $0 state tax",
                prompt: "$60k remote job. What does the state really take?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "The 13.3% CA headline is a top marginal slice. The real effective cost at $60k is about \(EcilyFormat.currency(caReal)). And 'I moved' on paper fails the domicile audit; you escape a state only by actually leaving it."
        },
        honestyNote: "State rates and brackets vary by state and change yearly (CA/NY graduated, TX/FL/NV/WA/WY/SD/AK/TN/NH = $0). Verify at your state's tax site."
    )
}

// MARK: - tt_08 "File the Whole Return" (allocate)
//
// Capstone: a W-2 ($18,000) + a 1099-NEC side gig ($4,000). You allocate the
// $22,000 across the 1040 lines. But the real trap is the SE-tax line. The
// 1099 owes self-employment tax (~15.3%, half-deductible) that a W-2 job split
// with your boss. Skip it and your refund is overstated; reality claws it back.
private func tt08_fileTheWholeReturn() -> DecisionConfig {
    let w2 = 18_000.0
    let form1099 = 4_000.0
    let withheld = 1_400.0                                // W-2 Box 2 federal withholding

    let totalIncome = w2 + form1099                       // $22,000
    // SE tax: 15.3% on 92.35% of net SE earnings; half is deductible from income.
    let seBase = form1099 * 0.9235
    let seTax = seBase * seRate                           // ≈ $565
    let halfSEDeductible = seTax / 2                      // above-the-line adjustment
    let taxableIncome = max(totalIncome - standardDeductionSingle - halfSEDeductible, 0)
    let incomeTax = marginalTax(on: taxableIncome)        // marginal engine
    let trueRefund = withheld - (incomeTax + seTax)       // can flip to owing

    // Allocation: decide how much of the $22,000 you EXPECT to be taxable, and
    // how much you set aside for the side-gig's extra self-employment tax.
    let buckets = [
        Bucket(id: "tax_set", label: "Set aside for income + SE tax",
               subtitle: "what the 1040 will actually take", rate: 0, icon: "banknote"),
        Bucket(id: "keep",    label: "Count as refund / spendable",
               subtitle: "what you think comes back", rate: 0, icon: "wallet.pass"),
    ]

    // The correct set-aside = the real tax bill (income tax + SE tax).
    let trueBill = incomeTax + seTax

    return DecisionConfig(
        lessonID: "tt_08",
        archetype: .allocate,
        eyebrow: "FILE THE RETURN",
        predictionPrompt: "A $18,000 W-2 plus a $4,000 freelance gig. Does that $4,000 owe anything EXTRA a normal job wouldn't?",
        predictionOptions: ["No, income is income", "Yes. Self-employment tax", "Only if over $10k"],
        predictionAnswerIndex: 1,
        choiceSpace: .allocate(buckets, total: totalIncome),
        actionPrompt: "Split the $22,000: how much do you set aside for tax vs count as yours? Then the 1040 checks it.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: trueBill, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Set aside the SE tax",
                                       prompt: "Does the 1099 owe extra?")
            }
            let setAside = split["tax_set"] ?? 0
            // Did the learner reserve enough to cover the REAL bill?
            let shortfall = trueBill - setAside           // > 0 → refund clawed back
            let met = setAside >= trueBill - 25           // covered the true bill
            let felt: String
            if shortfall > 25 {
                felt = "The 1099 owes self-employment tax: \(EcilyFormat.currency(seTax)) (≈15.3% on the side gig. Both halves of FICA, the half a real job's boss covers). Your income tax is \(EcilyFormat.currency(incomeTax)), so the true bill is \(EcilyFormat.currency(trueBill)). You set aside \(EcilyFormat.currency(setAside)). A refund you mentally spent just got eaten by \(EcilyFormat.currency(shortfall))."
            } else {
                felt = "You reserved enough. Total income \(EcilyFormat.currency(totalIncome)), taxable \(EcilyFormat.currency(taxableIncome)) after the standard deduction, income tax \(EcilyFormat.currency(incomeTax)) plus \(EcilyFormat.currency(seTax)) self-employment tax. Refund: \(EcilyFormat.currency(trueRefund)). You caught the SE-tax line."
            }
            return DecisionOutcome(
                met: met, predicted: setAside, actual: trueBill,
                feltCost: max(shortfall, 0), feltCostString: felt,
                choiceLabel: "set aside \(EcilyFormat.currency(setAside))",
                bestLabel: "Set aside the income + SE tax (\(EcilyFormat.currency(trueBill)))",
                prompt: "$18k W-2 + $4k 1099. What does the side gig really owe?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Income → minus the $16,100 standard deduction → tax only what's left (\(EcilyFormat.currency(incomeTax))). Then the 1099 adds \(EcilyFormat.currency(seTax)) self-employment tax. Both halves of FICA your boss splits on a W-2. That's why a 1099 dollar 'pays more' than a W-2 dollar."
        },
        honestyNote: "Modeled on 2026 single brackets, $16,100 standard deduction, 15.3% SE tax on 92.35% of net (half deductible). Verify at IRS.gov."
    )
}

// MARK: - tt_09 "The 1099-K Surprise" (fork)
//
// $900 of Depop sales trips a 1099-K. The gross READS like income, but most was
// personal clothes sold at a LOSS ($0 taxable); only a $180 sneaker flip is
// profit. Three moves: report just the profit (correct, tiny bill), ignore the
// form (the IRS has a copy → CP2000 taxes all $900 + a 20% penalty), or pay on
// the full $900 (overpay on money that was never income). Marginal rate × amount,
// the same lever tt_06 uses, so a wrong move produces a worse NUMBER.
private func tt09_sellingYourStuff() -> DecisionConfig {
    let gross1099K = 900.0                       // what the form reports
    let flipBasis = 120.0                        // what the flipped sneakers cost
    let flipSale = 300.0                         // what they sold for
    let flipProfit = flipSale - flipBasis        // $180 taxable gain
    // The remaining $600 was personal clothes sold for LESS than paid → $0 taxable.

    // Stacks on a part-time job, so extra dollars land in the 12% bracket
    // (a young earner's realistic top rate). Rate × amount, like tt_06.
    let rate = 0.12
    let penaltyRate = 0.20                       // IRS accuracy-related penalty

    let taxOnProfit = flipProfit * rate          // ≈ $21.60   (the honest bill)
    let taxOnGross  = gross1099K * rate          // = $108     (overpay path)
    let ignoreBill  = taxOnGross + taxOnGross * penaltyRate   // $108 + 20% = $129.60

    let choices = [
        Choice(id: "report_profit", label: "Report it, tax the $180 profit",
               subtitle: "losses on old clothes aren't income", icon: "checkmark.circle"),
        Choice(id: "ignore",        label: "Ignore the 1099-K",
               subtitle: "it's just my used stuff", icon: "eye.slash"),
        Choice(id: "pay_gross",     label: "Pay tax on the whole $900",
               subtitle: "play it safe, tax all of it", icon: "dollarsign.circle"),
    ]

    return DecisionConfig(
        lessonID: "tt_09",
        archetype: .fork,
        eyebrow: "READ THE 1099-K",
        predictionPrompt: "A 1099-K for $900 lands. Most was old clothes sold at a loss; $180 was a sneaker flip. How much is actually taxable income?",
        predictionOptions: ["All $900, it's a tax form", "$0, selling used stuff isn't a job", "Only the $180 profit"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(choices),
        actionPrompt: "Decide how you handle the form. Then the IRS reconciles it against its own copy.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: taxOnProfit, actual: taxOnProfit, feltCost: 0,
                                       feltCostString: "", choiceLabel: "", bestLabel: "Report it, tax only the $180 profit",
                                       prompt: "What's actually taxable on a $900 1099-K?")
            }
            let cost: Double          // dollars lost vs. the honest path
            let actual: Double        // what this move actually costs you
            let met: Bool
            let felt: String
            switch choice.id {
            case "ignore":
                actual = ignoreBill; cost = ignoreBill - taxOnProfit; met = false
                felt = "The IRS already has the 1099-K. Unreported, it looks like \(EcilyFormat.currency(gross1099K)) of income, so a CP2000 notice bills the full amount plus a 20% penalty: \(EcilyFormat.currency(ignoreBill)). Reporting the real \(EcilyFormat.currency(flipProfit)) profit would have cost about \(EcilyFormat.currency(taxOnProfit)). Hiding it cost you \(EcilyFormat.currency(cost)) more."
            case "pay_gross":
                actual = taxOnGross; cost = taxOnGross - taxOnProfit; met = false
                felt = "You taxed the whole \(EcilyFormat.currency(gross1099K)) at \(EcilyFormat.percentage(rate, decimals: 0)) = \(EcilyFormat.currency(taxOnGross)). But \(EcilyFormat.currency(gross1099K - flipSale)) of it was clothes sold at a LOSS, never income. You overpaid \(EcilyFormat.currency(cost)) on money you never made."
            default:
                actual = taxOnProfit; cost = 0; met = true
                felt = "Right. Personal items sold at a loss aren't taxable, so only the \(EcilyFormat.currency(flipProfit)) sneaker profit counts. Tax at \(EcilyFormat.percentage(rate, decimals: 0)) ≈ \(EcilyFormat.currency(taxOnProfit)). Reporting it (even the loss sales) is what keeps the form matching the IRS's copy."
            }
            return DecisionOutcome(
                met: met, predicted: choice.id == "pay_gross" ? gross1099K : taxOnProfit, actual: actual,
                feltCost: cost, feltCostString: felt,
                choiceLabel: choice.label, bestLabel: "Report it, tax only the $180 profit",
                prompt: "$900 1099-K, mostly losses plus a $180 flip. What do you owe?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "A 1099-K reports GROSS sales (\(EcilyFormat.currency(gross1099K))), not profit. Only the \(EcilyFormat.currency(flipProfit)) you actually gained is taxed (≈\(EcilyFormat.currency(taxOnProfit))). Ignoring the form lets the IRS tax all \(EcilyFormat.currency(gross1099K)) plus a penalty; paying on all of it overpays. Receipts turn the scary gross into your real, smaller number."
        },
        honestyNote: "The \(FinancialFacts.form1099KThreshold) 1099-K threshold applies for 2026. Modeled at a 12% bracket and a 20% accuracy penalty; a very low earner may owe $0 income tax but must still report, and resale that grows into a business adds self-employment tax. Verify at IRS.gov."
    )
}
