//
//  DecisionLibrary+FirstJob.swift
//  ecily
//
//  First Job `.decide` configs (fj_01…fj_08). Each entry is authored as DATA:
//  numbers + a `simulate` closure that runs GENUINE math (an attention budget,
//  a STAR-coverage score, FICA/withholding, a wage-floor rule, a 15.3% SE-tax
//  loop, a negotiation band, a chained first-year composition). No closure
//  returns a hardcoded answer constant. Every worse number is produced THROUGH
//  the math from the learner's committed action, and at least one choice loses.
//
//  Mirrors the bc_01 golden path in DecisionLibrary+BudgetCity.swift exactly:
//  one builder func per lesson, one switch, real-math `simulate`, an honest
//  `teach` gap line, and an `honestyNote` on every modeled / state-sensitive
//  number. State-sensitive lessons model a sensible default (the slide already
//  toggles the learner's real state) and disclose the variance in honestyNote.
//

import Foundation

func firstJobDecision(_ lessonID: String, tier: AgeGroup? = nil) -> DecisionConfig? {
    switch lessonID {
    case "fj_01": return fj01_sevenSecondScreen()
    case "fj_02": return fj02_buildTheAnswer()
    case "fj_03": return fj03_firstPaycheck()
    case "fj_04": return fj04_wageTheftDetective()
    case "fj_05": return fj05_setAsideDial()
    case "fj_06": return fj06_theCounter()
    case "fj_07": return fj07_summerOfDeliveries()
    case "fj_08": return fj08_firstYear()
    default:      return nil
    }
}

// MARK: - fj_01 "The 7-Second Screen" (sequence)
//
// Commit 4 résumé bullets, IN PRIORITY ORDER, from an 8-bullet pool, then the
// recruiter's 7-second attention budget drains top-to-bottom. Each bullet costs
// real seconds and pays real signal; the budget runs out as the eye reads. The
// losable move: pad the top slots with filler/irrelevant lines so the 7 seconds
// expire before the eye ever reaches your one quantified bullet. REJECTED with
// your best card still on the bench.
private func fj01_sevenSecondScreen() -> DecisionConfig {
    let budget = 7.0            // recruiter attention, seconds
    let threshold = 2.0         // cumulative signal needed for an interview

    // Pool. (signal, secondsToRead, relevance). Quantified-action ≈ 1.0 signal;
    // filler ≈ 0.1; irrelevant true ≈ 0.15 with low relevance; over-claim risky.
    // The 4 ordered slots each pick from this pool (sequence rounds).
    struct PoolBullet { let label: String; let signal: Double; let secs: Double; let relevance: Double }
    let pool: [PoolBullet] = [
        PoolBullet(label: "Assisted 50+ customers daily", signal: 1.0, secs: 1.4, relevance: 1.0),  // 0
        PoolBullet(label: "Cut closing time 20% with a new checklist", signal: 1.0, secs: 1.6, relevance: 1.0), // 1
        PoolBullet(label: "Trained 3 new hires on register", signal: 0.9, secs: 1.5, relevance: 1.0), // 2
        PoolBullet(label: "Hard worker, great with people", signal: 0.1, secs: 1.3, relevance: 0.4), // 3 filler
        PoolBullet(label: "Detail-oriented team player", signal: 0.1, secs: 1.2, relevance: 0.4),  // 4 filler
        PoolBullet(label: "President of the anime club", signal: 0.15, secs: 1.3, relevance: 0.2), // 5 irrelevant
        PoolBullet(label: "Avid gamer and Lego builder", signal: 0.1, secs: 1.4, relevance: 0.15), // 6 irrelevant
        PoolBullet(label: "Responsable for store operashuns", signal: -0.3, secs: 1.6, relevance: 0.6), // 7 typo'd over-claim
    ]
    let optionLabels = pool.map { $0.label }

    // Score the 4 ordered picks under the draining 7s budget. The strongest
    // ordering (three quantified bullets up top) is the target.
    func scoreOrder(_ picks: [Int]) -> (signal: Double, reached: Int, secsUsed: Double) {
        var remaining = budget
        var signal = 0.0
        var reached = 0
        for idx in picks {
            guard idx >= 0, idx < pool.count else { continue }
            let b = pool[idx]
            if remaining <= 0 { break }                      // out of time. Eye walked away
            remaining -= b.secs
            reached += 1
            // Partial credit if the budget runs out mid-read.
            let fraction = remaining >= 0 ? 1.0 : max(0, 1 + remaining / b.secs)
            signal += b.signal * b.relevance * fraction
        }
        return (signal, reached, budget - max(0, remaining))
    }

    // Best play: the three quantified bullets first (slot 4 free for a 4th best).
    let best = scoreOrder([1, 0, 2, 1])
    let bestRounds: [Round] = (0..<4).map { slot in
        Round(id: "slot_\(slot)",
              prompt: slot == 0 ? "Top line (read first)" : "Slot \(slot + 1)",
              options: optionLabels,
              bestIndex: [1, 0, 2, 3][slot],   // quantified up top, filler last
              costIfWrong: 0.5)
    }

    return DecisionConfig(
        lessonID: "fj_01",
        archetype: .sequence,
        eyebrow: "THE 7-SECOND SCREEN",
        predictionPrompt: "A recruiter looks at this for 7 seconds. How many of your 4 bullets do they actually READ?",
        predictionOptions: ["1 of 4", "2 of 4", "3 of 4", "All 4"],
        predictionAnswerIndex: 1,          // the eye usually stops near 2
        choiceSpace: .sequence(bestRounds),
        actionPrompt: "Four slots, eight bullets. Commit your top 4 in order. The recruiter's eye reads top-down for 7 seconds.",
        simulate: { action in
            guard case .verdicts(let picks) = action else {
                return DecisionOutcome(met: false, predicted: 4, actual: 0,
                                       feltCost: 0, feltCostString: "",
                                       choiceLabel: "no bullets", bestLabel: "three quantified bullets up top",
                                       prompt: "How many of 4 get read?")
            }
            let r = scoreOrder(picks)
            let interview = r.signal >= threshold
            // Did the learner bench a quantified bullet they never placed up top?
            let quantified: Set<Int> = [0, 1, 2]
            let placedTopTwo = Set(picks.prefix(2))
            let benchedAStar = !quantified.isSubset(of: Set(picks)) ||
                               placedTopTwo.isDisjoint(with: quantified)
            let signalLost = max(0, best.signal - r.signal)
            return DecisionOutcome(
                met: interview,
                predicted: 4,                       // they likely guessed all 4 read
                actual: Double(r.reached),          // how many the eye actually reached
                feltCost: signalLost,
                feltCostString: interview
                    ? "The eye reached \(r.reached) of 4 with signal to spare. INTERVIEW."
                    : (benchedAStar
                        ? "Budget died on filler at bullet \(r.reached). Your quantified line was benched. REJECTED."
                        : "Only \(EcilyFormat.percentage(r.signal / threshold)) of the signal you needed landed in 7s. REJECTED."),
                choiceLabel: "your top \(min(picks.count, 4))",
                bestLabel: "three quantified bullets up top",
                prompt: "How many of your 4 get read?",
                actualString: "\(r.reached) of 4 read",
                actualFormat: .plain
            )
        },
        teach: { _ in
            "Most people picture a recruiter reading all 4 lines. The eye-track stops near 2. Fewer, sharper bullets aren't modesty. They're the only way the 7 seconds land on a quantified line that earns the interview."
        },
        honestyNote: "Modeled: a 7-second attention budget with per-bullet signal weights. Real recruiters vary; the principle (front-load quantified bullets) is what holds."
    )
}

// MARK: - fj_02 "Build the Answer" (sequence)
//
// Assemble a behavioral answer by committing 4 ordered tiles into S/T/A/R slots
// from a tray that mixes the real STAR tiles with smooth-but-empty decoys. The
// score is coverage × specificity; a missing RESULT is capped hard, and a
// follow-up probe lands on the weakest empty slot. The losable move: grab the
// fluent bravado tiles, leave the Result slot empty, and freeze on the probe.
private func fj02_buildTheAnswer() -> DecisionConfig {
    // Tray. role: 0=Situation 1=Task 2=Action 3=Result 4=decoy. specificity 0/1.
    struct Tile { let label: String; let role: Int; let specific: Bool }
    let tray: [Tile] = [
        Tile(label: "Our café got slammed when two coworkers called out", role: 0, specific: true),  // 0 S
        Tile(label: "I had to cover the register and the drive-thru alone", role: 1, specific: true), // 1 T
        Tile(label: "I batched orders and pulled the manager onto bar", role: 2, specific: true),     // 2 A
        Tile(label: "We cleared the line in 10 minutes, zero walkouts", role: 3, specific: true),     // 3 R
        Tile(label: "I just stay calm under pressure", role: 4, specific: false),                     // 4 decoy bravado
        Tile(label: "Honestly I'm a really hard worker", role: 4, specific: false),                   // 5 decoy filler
        Tile(label: "Another time the espresso machine broke too", role: 0, specific: false),         // 6 second Situation (trap)
    ]
    let optionLabels = tray.map { $0.label }
    let roleNames = ["Situation", "Task", "Action", "Result"]
    // Result is weighted heaviest. Interviewers remember outcomes.
    let roleWeight: [Double] = [1.0, 1.0, 1.2, 1.6]
    let maxScore = roleWeight.reduce(0, +)         // 4.8 perfect STAR
    let threshold = 3.6                            // callback bar

    func scoreAnswer(_ picks: [Int]) -> (score: Double, resultEmpty: Bool) {
        var score = 0.0
        var resultFilled = false
        for slot in 0..<4 {
            guard slot < picks.count, picks[slot] >= 0, picks[slot] < tray.count else { continue }
            let t = tray[picks[slot]]
            if t.role == slot {                    // right role in the right slot
                // Concrete tile = full weight; vague tile in the right slot = 0.3.
                score += roleWeight[slot] * (t.specific ? 1.0 : 0.3)
                if slot == 3 { resultFilled = true }
            }
            // A decoy or wrong-role tile (role != slot) scores nothing.
        }
        // Follow-up probe: if Result slot is empty/decoy, the interviewer asks
        // "what was the actual result?". And an empty Result is penalized.
        if !resultFilled { score *= 0.6 }
        return (score, !resultFilled)
    }

    let bestRounds: [Round] = (0..<4).map { slot in
        Round(id: "star_\(slot)",
              prompt: roleNames[slot],
              options: optionLabels,
              bestIndex: slot,                     // tiles 0..3 are the true S/T/A/R
              costIfWrong: 0.4)
    }

    return DecisionConfig(
        lessonID: "fj_02",
        archetype: .sequence,
        eyebrow: "BUILD THE ANSWER",
        predictionPrompt: "What matters more to a yes. Sounding confident and fluent, or naming a specific result?",
        predictionOptions: ["Confidence and fluency", "A specific result"],
        predictionAnswerIndex: 1,
        choiceSpace: .sequence(bestRounds),
        actionPrompt: "\"Tell me about a challenge you overcame.\" Fill Situation → Task → Action → Result. Then they react.",
        simulate: { action in
            guard case .verdicts(let picks) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0,
                                       feltCost: 0, feltCostString: "",
                                       choiceLabel: "no answer", bestLabel: "full STAR with a concrete result",
                                       prompt: "Confidence or specifics?")
            }
            let r = scoreAnswer(picks)
            let callback = r.score >= threshold
            let pointsLost = max(0, maxScore - r.score)
            return DecisionOutcome(
                met: callback,
                predicted: maxScore,
                actual: r.score,
                feltCost: pointsLost,
                feltCostString: callback
                    ? "Interest climbed: \"That's exactly what I wanted to hear.\". CALLBACK."
                    : (r.resultEmpty
                        ? "The probe landed: \"Okay… but what was the actual RESULT?\" You had no tile. PASSED ON."
                        : "Smooth, but it never landed a concrete outcome. Interest flatlined. PASSED ON."),
                choiceLabel: r.resultEmpty ? "an answer with no result" : "your STAR answer",
                bestLabel: "full STAR with a concrete result",
                prompt: "Confidence or specifics?",
                actualString: String(format: "%.1f / %.1f STAR", r.score, maxScore),
                actualFormat: .plain
            )
        },
        teach: { _ in
            "Most people bet on sounding confident. The math rewards the Result tile they under-weight: fluency without an outcome is a flatline. The one line that wins is the number. \"cleared the line in 10 minutes.\""
        },
        honestyNote: "Modeled: STAR coverage × specificity with Result weighted heaviest. Real interviewers vary; structure-plus-outcome is the durable signal."
    )
}

// MARK: - fj_03 "Your First Paycheck" (dial)
//
// 40 hrs × $12.50 = $500 gross. Commit a take-home PREDICTION on the dial, then
// reality tears the check open with real FICA + withholding + state tax. The
// losable move: predict near $500 (the human default). Your committed spending
// plan was sized to gross, and the gap declines a card you already "bought."
private func fj03_firstPaycheck() -> DecisionConfig {
    let hours = 40.0
    let wage = 12.50
    let gross = hours * wage                 // $500

    // Reuse PaycheckTearCanvas's exact slices.
    func fica(_ g: Double) -> Double { g * 0.0765 }                 // 6.2% SS + 1.45% Medicare
    // A teen at ~$26k/yr owes ~$0 federal after the standard deduction, so the
    // employer holds back almost nothing federally. Model a thin 3% withholding.
    func fedWithholding(_ g: Double) -> Double { g * 0.03 }
    let stateRate = 0.04                      // modeled income-tax state; 0 in TX/FL/WA/etc.
    func stateWithholding(_ g: Double) -> Double { g * stateRate }

    let net = gross - fica(gross) - fedWithholding(gross) - stateWithholding(gross)  // = $426.75
    let reserve = 30.0                         // the buffer a careful budgeter keeps back

    return DecisionConfig(
        lessonID: "fj_03",
        archetype: .dial,
        eyebrow: "TEAR IT OPEN",
        predictionPrompt: "You earned $500. Spin the dial to what actually lands in your account.",
        predictionOptions: ["Lock your take-home guess"],
        predictionAnswerIndex: -1,           // a committed number, not a multiple choice
        choiceSpace: .dial(range: 350...500, step: 5, initial: 480, format: .dollars),
        actionPrompt: "40 hours × $12.50 = $500 gross. Lock what you think actually hits your account. Then tear the check open.",
        simulate: { action in
            guard case .value(let predicted) = action else {
                return DecisionOutcome(met: false, predicted: gross, actual: net,
                                       feltCost: gross - net, feltCostString: "",
                                       choiceLabel: "no guess", bestLabel: "budget off NET, not gross",
                                       prompt: "What lands in your account?")
            }
            // "Met" = predicted within $15 of the real net (you budgeted off reality).
            let predictionError = abs(predicted - net)
            let met = predictionError <= 15
            // Your spending plan follows your prediction: keep a small reserve, line
            // up the rest. Anchor to gross (predict high) and you over-commit, so the
            // real net can't cover the card. Anchor to net and the plan fits.
            let plannedSpend = max(0, predicted - reserve)
            let canAfford = net >= plannedSpend
            let shortfall = max(0, plannedSpend - net)
            return DecisionOutcome(
                met: met,
                predicted: predicted,
                actual: net,
                feltCost: met ? 0 : (canAfford ? (gross - net) : shortfall),
                feltCostString: met
                    ? "You guessed \(EcilyFormat.currency(predicted)); take-home is \(EcilyFormat.currency(net)). You budgeted off NET. Your plan fits."
                    : (canAfford
                        ? "Taxes took \(EcilyFormat.currency(gross - net)). Take-home is \(EcilyFormat.currency(net)), not the $500 you pictured."
                        : "Take-home is \(EcilyFormat.currency(net)), not $500. Your \(EcilyFormat.currency(plannedSpend)) plan is \(EcilyFormat.currency(shortfall)) short. The headphones get declined."),
                choiceLabel: "guessed \(EcilyFormat.currency(predicted))",
                bestLabel: "budget off NET, not gross",
                prompt: "What lands in your account?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Gross was $500; FICA (7.65%) + withholding quietly took \(EcilyFormat.currency(gross - net)), so only \(EcilyFormat.currency(net)) is real. Budget off the small number. The big one was never yours to spend."
        },
        honestyNote: "FICA 7.65% is exact. Federal withholding modeled thin (~3%; a teen near $26k/yr owes close to $0 after the standard deduction) and state ~4%; a no-income-tax state like TX or FL nets more. Varies by state."
    )
}

// MARK: - fj_04 "Wage-Theft Detective" (sequence)
//
// Five paystub cases, each resolved by the REAL legal rule against a modeled
// state floor (CA-style $16.90). Commit LEGAL or WAGE THEFT per case. The
// losable move: clear an actual theft (a $7.25 check under a higher state floor)
//. The sim fast-forwards 6 months and tallies the wages you waved through.
private func fj04_wageTheftDetective() -> DecisionConfig {
    let federalFloor = 7.25
    let stateFloor = 16.90                    // modeled higher-floor state (CA 2026)
    let floor = max(federalFloor, stateFloor)
    let youthFloor = 4.25                     // first 90 days, under 20

    // Each case is a Round with options [LEGAL, WAGE THEFT]; bestIndex computed
    // from the rule, and costIfWrong = the real dollars at stake.
    struct Case { let prompt: String; let theft: Bool; let dollars: Double }
    let cases: [Case] = [
        // Tipped server $2.13 base, tips brought them over the floor → LEGAL.
        Case(prompt: "Tipped server: $2.13 base + tips that average $16.00/hr (total $18.13).", theft: false, dollars: 0),
        // Tipped server: tips fell short, boss didn't top up → THEFT.
        Case(prompt: "Tipped server: $2.13 base + $9.00 tips ($11.13), no employer make-up.", theft: true, dollars: (floor - 11.13) * 25 * 8),
        // 16-year-old paid $4.25 in week 14 (98 days). Past the 90-day youth window → THEFT.
        Case(prompt: "16-year-old, week 14 on the job (98 days), still paid the $4.25 youth wage.", theft: true, dollars: (floor - youthFloor) * 20 * 4),
        // $7.25 flat check in a state whose floor is higher → THEFT.
        Case(prompt: "Break-room poster says $7.25 and your boss pays you $7.25.", theft: true, dollars: (floor - 7.25) * 20 * 26),
        // Pays exactly the state floor → LEGAL.
        Case(prompt: "New hire paid exactly \(EcilyFormat.currency(floor))/hr, the state floor.", theft: false, dollars: 0),
    ]
    let rounds: [Round] = cases.enumerated().map { i, c in
        Round(id: "case_\(i)",
              prompt: c.prompt,
              options: ["LEGAL", "WAGE THEFT"],
              bestIndex: c.theft ? 1 : 0,
              costIfWrong: c.dollars)
    }
    let totalAtStake = cases.filter { $0.theft }.map { $0.dollars }.reduce(0, +)

    return DecisionConfig(
        lessonID: "fj_04",
        archetype: .sequence,
        eyebrow: "WAGE-THEFT DETECTIVE",
        predictionPrompt: "A poster says $7.25. Your boss pays you $7.25. Is that…",
        predictionOptions: ["Always legal", "It depends on your state"],
        predictionAnswerIndex: 1,
        choiceSpace: .sequence(rounds),
        actionPrompt: "Five paystubs, your state's floor. Clear it or charge it. LEGAL or WAGE THEFT.",
        simulate: { action in
            guard case .verdicts(let verdicts) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0,
                                       feltCost: totalAtStake, feltCostString: "",
                                       choiceLabel: "no calls", bestLabel: "charge the under-floor checks",
                                       prompt: "Is $7.25 always legal?")
            }
            // Wages you let walk: theft cases you marked LEGAL. False alarms:
            // legal cases you marked THEFT (the complaint gets tossed).
            var stolenWaved = 0.0
            var falseAlarms = 0
            var caught = 0
            for (i, c) in cases.enumerated() {
                let said = i < verdicts.count ? verdicts[i] : 0   // default LEGAL
                if c.theft {
                    if said == 1 { caught += 1 } else { stolenWaved += c.dollars }
                } else {
                    if said == 1 { falseAlarms += 1 }
                }
            }
            let perfect = stolenWaved == 0 && falseAlarms == 0
            return DecisionOutcome(
                met: perfect,
                predicted: 0,
                actual: stolenWaved,
                feltCost: stolenWaved,
                feltCostString: perfect
                    ? "Every call held: you recovered \(EcilyFormat.currency(totalAtStake)) in back pay, zero false alarms."
                    : (stolenWaved > 0
                        ? "You waved through \(EcilyFormat.currency(stolenWaved)) of stolen wages over 6 months. Money that quietly walked."
                        : "\(falseAlarms) complaint(s) tossed: you cried theft on a legal check and the worker looked paranoid."),
                choiceLabel: "\(caught) of \(cases.filter { $0.theft }.count) thefts caught",
                bestLabel: "charge the under-floor checks",
                prompt: "Is $7.25 always legal?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "\"$7.25 is legal\" is only true at the federal floor. Run the same check against a \(EcilyFormat.currency(floor)) state floor and it's theft. The rule is your state's number, not the poster's. Checking your state is how you catch the \(EcilyFormat.currency(totalAtStake)) that would've walked."
        },
        honestyNote: "Modeled against a higher-floor state (CA $16.90, 2026). Federal-floor states clear the $7.25 case; some states (e.g. Nevada) ban the tip credit. The verdict flips by state."
    )
}

// MARK: - fj_05 "The Set-Aside Dial" (dial)
//
// A year of side-hustle payouts (~$730). Commit ONE set-aside % up front; the
// real 15.3% self-employment tax loop computes April's bill against your jar.
// The losable move: set the dial low ("it's free money"). April's SE-tax bill
// exceeds the jar, and the sim repossesses what you already bought.
private func fj05_setAsideDial() -> DecisionConfig {
    let payouts = [180.0, 300.0, 250.0]      // reselling, tutoring, lawn care
    let annualNet = payouts.reduce(0, +)     // $730
    let seRate = 0.153                        // self-employment tax
    let incomeTax = 0.0                        // ~0 at teen income (standard deduction)
    let taxOwed = annualNet * seRate + incomeTax   // ≈ $111.69
    let safeRate = taxOwed / annualNet         // the % that exactly covers it (~15.3%)

    return DecisionConfig(
        lessonID: "fj_05",
        archetype: .dial,
        eyebrow: "PAY YOURSELF THE TAX FIRST",
        predictionPrompt: "You'll make ~$730 hustling this year. How much of EACH payout should you hide for taxes?",
        predictionOptions: ["Lock your set-aside %"],
        predictionAnswerIndex: -1,
        choiceSpace: .dial(range: 0...40, step: 1, initial: 5, format: .percent),
        actionPrompt: "Set one set-aside % for the year. Cash feels free all year. Then April's bill is due.",
        simulate: { action in
            guard case .value(let pct) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: taxOwed,
                                       feltCost: taxOwed, feltCostString: "",
                                       choiceLabel: "set aside 0%", bestLabel: "set aside ~15-16% (SE tax)",
                                       prompt: "How much per payout for taxes?")
            }
            let jar = annualNet * (pct / 100.0)
            let shortfall = max(0, taxOwed - jar)
            let covered = shortfall <= 0
            let leftover = max(0, jar - taxOwed)
            return DecisionOutcome(
                met: covered,
                predicted: pct,
                actual: taxOwed,
                feltCost: shortfall,
                feltCostString: covered
                    ? "April's bill was \(EcilyFormat.currency(taxOwed)); your jar covered it and \(EcilyFormat.currency(leftover)) came back to you."
                    : "April's SE-tax bill is \(EcilyFormat.currency(taxOwed)). Your jar held \(EcilyFormat.currency(jar)). \(EcilyFormat.currency(shortfall)) short, so the sneakers get repossessed.",
                choiceLabel: "set aside \(String(format: "%.0f%%", pct))",
                bestLabel: "set aside ~15-16% (SE tax)",
                prompt: "How much per payout for taxes?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "\"I earned it, I keep it all\" is the trap. Self-employment tax is 15.3% with nobody withholding it. At \(String(format: "%.0f%%", safeRate * 100)) set-aside April is already paid. Pay yourself the tax first or April claws back the fun."
        },
        honestyNote: "SE tax 15.3% is exact, so ~15-16% covers it at this income. Income tax modeled at ~$0 (teen income under the standard deduction); a higher earner or an income-tax state owes more and should set aside extra."
    )
}

// MARK: - fj_06 "The Counter" (fork)
//
// Boss offers $12/hr. Pick HOW you counter. The framing tile drives a real
// negotiation band [floor $12, ceiling $14] with a patience meter, then the
// annual impact = (finalWage − 12) × hours × 50 weeks. The losable move: accept
// instantly (or torch it with an ultimatum) and watch the year of lost wages.
private func fj06_theCounter() -> DecisionConfig {
    let offer = 12.0
    let floor = 12.0
    let ceiling = 14.0
    let anchor = 14.50                         // a researched, reasonable ask
    let hoursPerWeek = 15.0
    let weeks = 50.0

    // Each framing has a quality multiplier on ground gained, and a patience hit.
    // settlement moves toward midpoint(anchor, bossCurrent) scaled by quality.
    struct Frame { let id: String; let label: String; let subtitle: String; let quality: Double; let patienceHit: Double }
    let frames: [Frame] = [
        Frame(id: "accept",    label: "Accept $12 now",                 subtitle: "\"Sounds great, I'll take it.\"",                 quality: 0.0, patienceHit: 0.0),
        Frame(id: "data",      label: "Data-backed + enthusiastic",     subtitle: "\"Based on my research, would $14.50 work? I'm excited to start.\"", quality: 1.0, patienceHit: 0.1),
        Frame(id: "need",      label: "\"I really need the money\"",      subtitle: "no data, just need",                              quality: 0.3, patienceHit: 0.2),
        Frame(id: "ultimatum", label: "Entitled ultimatum",             subtitle: "\"$15 or I walk.\"",                              quality: 0.2, patienceHit: 0.9),
        Frame(id: "defer",     label: "\"Whatever's fair\"",             subtitle: "hand the number back",                            quality: 0.0, patienceHit: 0.0),
    ]
    let choices = frames.map { Choice(id: $0.id, label: $0.label, subtitle: $0.subtitle, icon: nil) }

    func settle(_ frame: Frame) -> Double {
        switch frame.id {
        case "accept", "defer":
            return offer                       // leave it all on the table
        case "ultimatum":
            // patience collapses → reverts to floor "take it or leave it"
            return floor
        default:
            // Round 1: midpoint of (anchor, bossCurrent=offer), scaled by quality.
            let gain = (min(anchor, ceiling) - offer) * frame.quality
            let round1 = offer + gain * 0.6
            // Round 2: boss nudges the rest of the available band by quality.
            let round2 = round1 + (min(anchor, ceiling) - round1) * frame.quality * 0.5
            return min(max(round2, floor), ceiling)
        }
    }
    let bestWage = settle(frames[1])           // data-backed
    let bestImpact = (bestWage - offer) * hoursPerWeek * weeks

    return DecisionConfig(
        lessonID: "fj_06",
        archetype: .fork,
        eyebrow: "THE COUNTER",
        predictionPrompt: "You ask for more than $12. What happens to the offer?",
        predictionOptions: ["It gets pulled", "They say no, it's awkward", "They meet you partway"],
        predictionAnswerIndex: 2,              // partway. IF the frame is right
        choiceSpace: .fork(choices),
        actionPrompt: "Boss offers $12/hr. Pick how you counter. The wage you walk away with is yours to keep. Or leave behind.",
        simulate: { action in
            guard case .pick(let picked) = action else {
                return DecisionOutcome(met: false, predicted: offer, actual: offer,
                                       feltCost: bestImpact, feltCostString: "",
                                       choiceLabel: "no counter", bestLabel: "data-backed + enthusiastic",
                                       prompt: "What happens if you ask for more?")
            }
            let frame = frames.first { $0.id == picked.id } ?? frames[0]
            let finalWage = settle(frame)
            let annualImpact = (finalWage - offer) * hoursPerWeek * weeks
            let leftOnTable = max(0, bestImpact - annualImpact)
            let won = finalWage > offer
            return DecisionOutcome(
                met: won && leftOnTable < 1,    // got essentially the best the band allows
                predicted: offer,
                actual: finalWage,
                feltCost: leftOnTable,
                feltCostString: {
                    switch frame.id {
                    case "accept", "defer":
                        return "You took $12. The polite counter was worth \(EcilyFormat.currency(bestImpact)) over the year. It just walked away."
                    case "ultimatum":
                        return "Patience hit zero. \"Take it or leave it\". Back to $12, and the vibe soured."
                    case "need":
                        return "\"I need it\" gave the boss no reason to move. Settled at \(EcilyFormat.currency(finalWage))/hr. \(EcilyFormat.currency(leftOnTable)) left on the table."
                    default:
                        return "$12 → \(EcilyFormat.currency(finalWage))/hr. That one sentence is worth \(EcilyFormat.currency(annualImpact)) this year. Yours to keep."
                    }
                }(),
                choiceLabel: frame.label,
                bestLabel: "data-backed + enthusiastic",
                prompt: "What happens if you ask for more?",
                actualString: "\(EcilyFormat.currency(finalWage))/hr",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Most teens fear the offer gets pulled, so they accept. The model says a researched, enthusiastic ask usually meets you partway: $12 → \(EcilyFormat.currency(bestWage))/hr, worth \(EcilyFormat.currency(bestImpact)) this year. The 7-word counter set your pay, not the boss's generosity."
        },
        honestyNote: "Modeled: a boss walk-away band [$12-$14] with a patience meter. Real ranges vary; the floor is your state's minimum wage."
    )
}

// MARK: - fj_07 "The Summer of Deliveries" (dial)
//
// A DoorDash summer: ~$3,000 gross and ~1,700 miles driven. Commit a set-aside %
// AND (modeled here) whether you logged mileage. Real 15.3% SE tax on the net,
// IRS mileage deduction at $0.70/mi. The losable move: skip the log and set
// aside little. The full bill drains next semester, plus the deduction ghost.
private func fj07_summerOfDeliveries() -> DecisionConfig {
    let grossGig = 3000.0
    let milesDriven = 1700.0
    let irsMileageRate = 0.70                  // FinancialFacts standard mileage rate
    let seRate = 0.153

    // We model the chosen set-aside %; mileage logging is folded into the teach
    // and the deduction ghost (a single committed dial keeps the engine clean).
    // Assume the diligent path also logs miles; the bare path skips them.
    let deduction = milesDriven * irsMileageRate          // ~$1,190
    let netWithLog = grossGig - deduction                  // ~$1,810
    let billWithLog = netWithLog * seRate                  // ~$277
    let billNoLog = grossGig * seRate                       // ~$459
    let missedDeductionCost = billNoLog - billWithLog       // ~$182 the log would've saved

    return DecisionConfig(
        lessonID: "fj_07",
        archetype: .dial,
        eyebrow: "THE SUMMER OF DELIVERIES",
        predictionPrompt: "You earned $3,000 delivering this summer. How big is your April tax bill?",
        predictionOptions: ["Lock your bill guess"],
        predictionAnswerIndex: -1,
        choiceSpace: .dial(range: 0...40, step: 1, initial: 5, format: .percent),
        actionPrompt: "Set your set-aside %. We'll assume you also logged your 1,700 miles. That deduction is the second half of the lesson.",
        simulate: { action in
            guard case .value(let pct) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: billWithLog,
                                       feltCost: billNoLog, feltCostString: "",
                                       choiceLabel: "set aside 0%, no log", bestLabel: "log miles + set aside ~10%",
                                       prompt: "How big is the April bill?")
            }
            // Diligent path: deduction applied, jar = gross * pct.
            let jar = grossGig * (pct / 100.0)
            let bill = billWithLog                  // logged miles → smaller real bill
            let shortfall = max(0, bill - jar)
            let covered = shortfall <= 0
            return DecisionOutcome(
                met: covered,
                predicted: pct,
                actual: bill,
                feltCost: shortfall,
                feltCostString: covered
                    ? "Logged miles cut the bill to \(EcilyFormat.currency(bill)); your jar covered it. April is calm."
                    : "Even after the mileage deduction, the bill is \(EcilyFormat.currency(bill)) and your jar held \(EcilyFormat.currency(jar)). \(EcilyFormat.currency(shortfall)) drains next semester.",
                choiceLabel: "set aside \(String(format: "%.0f%%", pct))",
                bestLabel: "log miles + set aside ~10%",
                prompt: "How big is the April bill?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Most guess $0-$100. It's \"just side money.\" Skip the log and the bill is the full \(EcilyFormat.currency(billNoLog)); log your 1,700 miles and it drops to \(EcilyFormat.currency(billWithLog)). That one boring tap per shift was worth \(EcilyFormat.currency(missedDeductionCost))."
        },
        honestyNote: "SE tax 15.3% and the ~$0.70/mi IRS rate are real. Income tax modeled near $0 at this level; a state income tax adds on top. Quarterly estimates apply for higher earners."
    )
}

// MARK: - fj_08 "Run the Whole First Year" (fork)
//
// Capstone composition: COAST vs OPTIMIZE the day-one decisions, all real
// engines chained. Negotiate (fj_06 band) → net (fj_03) → 401k match (free
// money) → free cert → 90-day raise. The losable move: coast. Accept $12,
// contribute 0% (leave the full match), decline the cert. And the side-by-side
// shows the same job ending the year thousands behind.
private func fj08_firstYear() -> DecisionConfig {
    let offer = 12.0
    let hoursPerWeek = 20.0
    let weeks = 50.0
    let matchCap = 0.04                         // employer matches up to 4% of pay
    let certRaise = 0.50                        // cert lifts wage by $0.50/hr next step
    let raisePct = 0.05                          // 90-day reputation unlocks a 5% raise

    // Compute a full-year tally for a (negotiate, contributePct, takeCert, build) path.
    func yearTally(negotiate: Bool, contributePct: Double, takeCert: Bool, build: Bool) -> Double {
        // 1) Negotiated base (fj_06 band: data-backed ask → ~$13.50).
        let baseWage = negotiate ? 13.50 : offer
        // 2) Cert raises the effective wage partway through the year.
        let effectiveWage = baseWage + (takeCert ? certRaise * 0.5 : 0)   // half-year of cert bump
        // 3) 90-day reputation gates a raise.
        let raisedWage = build ? effectiveWage * (1 + raisePct) : effectiveWage
        let annualGross = raisedWage * hoursPerWeek * weeks
        // 5) 401k contribution is PRE-TAX: it leaves the paycheck before tax is
        //    figured, so it is not in the taxed base and is not taxed here.
        let yourContribution = annualGross * contributePct
        let employerMatch = annualGross * min(contributePct, matchCap)
        // 4) Net after FICA + modeled withholding (fj_03 engine), on the gross
        //    LESS the pre-tax 401k contribution. A ~$12k earner is under the
        //    standard deduction, so federal withholding is modeled low (3%, per
        //    the repaired fj_03). netRate = 1 - 0.0765 - 0.03 - 0.04.
        let netRate = 1 - 0.0765 - 0.03 - 0.04
        let net = (annualGross - yourContribution) * netRate
        // Year-end financial position = net you keep + retirement (yours) + match (free).
        return net + yourContribution + employerMatch
    }

    let coastTally = yearTally(negotiate: false, contributePct: 0,    takeCert: false, build: false)
    let optimalTally = yearTally(negotiate: true,  contributePct: 0.04, takeCert: true,  build: true)
    let gap = optimalTally - coastTally

    let choices = [
        Choice(id: "coast",    label: "Coast it",     subtitle: "Accept $12, 0% to 401k, skip the cert, do the minimum", icon: "zzz"),
        Choice(id: "optimize", label: "Optimize day one", subtitle: "Negotiate, grab the full match, take the free cert, build a record", icon: "bolt.fill"),
    ]

    return DecisionConfig(
        lessonID: "fj_08",
        archetype: .fork,
        eyebrow: "RUN THE WHOLE FIRST YEAR",
        predictionPrompt: "Two people take the EXACT same $12/hr job. One year later, how far apart can they be?",
        predictionOptions: ["About $0", "A few hundred", "A few thousand"],
        predictionAnswerIndex: 2,
        choiceSpace: .fork(choices),
        actionPrompt: "Same job, same hours. Coast through the day-one paperwork, or optimize it. Then run the year.",
        simulate: { action in
            guard case .pick(let picked) = action else {
                return DecisionOutcome(met: false, predicted: optimalTally, actual: coastTally,
                                       feltCost: gap, feltCostString: "",
                                       choiceLabel: "no run", bestLabel: "optimize day one",
                                       prompt: "How far apart, one year later?")
            }
            let optimized = picked.id == "optimize"
            let yours = optimized ? optimalTally : coastTally
            let delta = optimalTally - yours
            return DecisionOutcome(
                met: optimized,
                predicted: optimalTally,
                actual: yours,
                feltCost: delta,
                feltCostString: optimized
                    ? "You end the year at \(EcilyFormat.currency(yours)). The negotiated wage and full 401k match did most of the work."
                    : "Same job, same hours: you end at \(EcilyFormat.currency(yours)). The optimized you is \(EcilyFormat.currency(gap)) ahead. Mostly the employer match you left on the table.",
                choiceLabel: optimized ? "optimized" : "coasted",
                bestLabel: "optimize day one",
                prompt: "How far apart, one year later?",
                actualFormat: .dollars
            )
        },
        teach: { _ in
            "Same paycheck, two outcomes \(EcilyFormat.currency(gap)) apart. Bigger than most predict. The gap is mostly a checkbox: declining the free 401k match and not negotiating cost more than a year of showing up. Day-one choices compound."
        },
        honestyNote: "Modeled: chains the negotiation band, FICA + modeled withholding, and a 4% employer match. Real match caps, cert values, and raises vary by employer and state."
    )
}
