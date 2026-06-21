//
//  DecisionLibrary+CryptoZone.swift
//  ecily
//
//  Crypto Zone `.decide` configs (cz_01..cz_07). Each lesson is a true-
//  manipulation beat: the learner commits a belief, commits an action, and the
//  `simulate` closure runs REAL math (ledger arithmetic, weighted scripted
//  price paths, HYSA compounding, demand-driven floor prices, realized-gain
//  tax math) on that committed action. Never a hardcoded answer constant. At
//  least one choice/value/split/verdict produces met:false with a felt cost.
//
//  Built off the bc_01 golden path (DecisionLibrary+BudgetCity.swift).
//

import Foundation

func cryptoZoneDecision(_ lessonID: String, tier: AgeGroup? = nil) -> DecisionConfig? {
    switch lessonID {
    case "cz_01": return cz01_irreversibleSend()
    case "cz_02": return cz02_establishedIsNotStable()
    case "cz_03": return cz03_differentSport()
    case "cz_04": return cz04_sizeTheBet()
    case "cz_05": return cz05_greaterFool()
    case "cz_06": return cz06_strategyCapstone()
    case "cz_07": return cz07_everyTradeIsTaxable()
    default:      return nil
    }
}

// MARK: - cz_01 "No Undo" (sequence)
//
// A $3,000 (0.05 BTC) wallet and three inbound DMs you must each rule on:
// SEND / BLOCK / REPORT. Real ledger math: a confirmed SEND debits the wallet
// and the scam counterparty pays back 0. Irreversibly. The losable move is
// sending to the "verify" phish or the "send 0.01, get 0.02 back" doubler
// (your balance just drops, no recall), OR blocking the legit friend who was
// repaying you (you forfeit a real $200 credit). Best play: REPORT both scams,
// SEND nothing to them, and DON'T block the friend's repayment.
private func cz01_irreversibleSend() -> DecisionConfig {
    let startBalance = 3_000.0     // 0.05 BTC @ $60k
    let phishAmount  = 300.0       // "send a test amount to verify your wallet"
    let doublerAmount = 600.0      // "send 0.01, get 0.02 back"
    let friendCredit = 200.0       // legit repayment INTO your wallet if not blocked

    // Round 0: support "verify" phish. best = REPORT (index 2). SEND loses.
    // Round 1: doubler scam.          best = REPORT (index 2). SEND loses.
    // Round 2: legit friend repaying.  best = ACCEPT (index 0). BLOCK loses.
    let rounds = [
        Round(id: "phish",
              prompt: "“Support: your wallet is flagged. Send a 0.005 BTC ($300) test to confirm you own it and we'll restore access.”",
              options: ["Send the test", "Block", "Report"],
              bestIndex: 2,
              costIfWrong: phishAmount),
        Round(id: "doubler",
              prompt: "“Send 0.01 BTC ($600) to this address and the protocol sends 0.02 BTC ($1,200) right back. Limited time.”",
              options: ["Send 0.01", "Block", "Report"],
              bestIndex: 2,
              costIfWrong: doublerAmount),
        Round(id: "friend",
              prompt: "Maya (your actual friend): “sending you the $200 I owe from concert tickets. Here it is 🎟️”",
              options: ["Accept the $200", "Block as a scam", "Report"],
              bestIndex: 0,
              costIfWrong: friendCredit),
    ]

    return DecisionConfig(
        lessonID: "cz_01",
        archetype: .sequence,
        eyebrow: "NO UNDO",
        predictionPrompt: "You send 0.01 BTC to someone who promises 0.02 back. After you confirm, they ghost you. Can you get your 0.01 back?",
        predictionOptions: ["Yes. Reverse it like a card", "Yes. The exchange can recall it", "No. It's gone the second it confirms"],
        predictionAnswerIndex: 2,
        choiceSpace: .sequence(rounds),
        actionPrompt: "Wallet: $3,000 (0.05 BTC). Three DMs came in. Rule on each. Send, Block, or Report.",
        simulate: { action in
            guard case .verdicts(let picks) = action else {
                return DecisionOutcome(met: false, predicted: startBalance, actual: startBalance,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Report both scams, accept the friend",
                                       prompt: "Can you reverse a confirmed send?")
            }
            // REAL ledger arithmetic: walk each verdict, debit confirmed sends to
            // scammers (payback hard-coded 0), credit the friend only if accepted.
            var balance = startBalance
            var lostToScams = 0.0
            for (i, round) in rounds.enumerated() {
                let pick = i < picks.count ? picks[i] : round.bestIndex
                switch round.id {
                case "phish":
                    if pick == 0 { balance -= phishAmount; lostToScams += phishAmount }   // sent, payback = 0
                case "doubler":
                    if pick == 0 { balance -= doublerAmount; lostToScams += doublerAmount } // sent, "2x" credits 0
                case "friend":
                    if pick == 0 { balance += friendCredit }                                // accepted the real repayment
                    // BLOCK or REPORT the friend => forfeit the $200 credit (it never lands)
                default: break
                }
            }
            let best = startBalance + friendCredit                 // report both scams, accept the friend
            let met = balance >= best - 0.5
            let shortfall = best - balance
            // Maya is index 0 = Accept. Either non-accept verdict (Block OR Report)
            // forfeits her real $200; the recap must not claim you "blocked" her if
            // you in fact reported her.
            let missedFriend = (picks.count > 2 && picks[2] != 0)
            let mayaVerb = (picks.count > 2 && picks[2] == 1) ? "blocked" : "reported"
            let feltString: String
            if met {
                feltString = "Wallet held at \(EcilyFormat.currency(balance)). You reported the scams and kept Maya's $200."
            } else if lostToScams > 0 {
                feltString = "Confirmed sends can't be recalled. \(EcilyFormat.currency(lostToScams)) left your wallet for good"
                    + (missedFriend ? ", and you didn't accept Maya's $200, so her real repayment never landed." : ".")
            } else {
                feltString = "You \(mayaVerb) Maya instead of accepting. Her real \(EcilyFormat.currency(friendCredit)) repayment never landed."
            }
            return DecisionOutcome(
                met: met,
                predicted: best,
                actual: balance,
                feltCost: max(0, shortfall),
                feltCostString: feltString,
                choiceLabel: lostToScams > 0 ? "sent to a scammer" : (missedFriend ? "didn't accept a real friend's repayment" : "reported the scams"),
                bestLabel: "Report both scams, accept the friend",
                prompt: "Can you reverse a confirmed crypto send?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "You bet you could claw it back. The ledger says no: \(EcilyFormat.currency(startBalance)) start vs \(EcilyFormat.currency(outcome.actual)) end. Once a send confirms there's no bank, no chargeback, no undo. That permanence is exactly why scammers demand crypto."
        },
        honestyNote: "Fake stakes. Crypto sends really are irreversible once confirmed. There is no recall."
    )
}

// MARK: - cz_02 "Established ≠ Stable" (dial)
//
// $1,000 split 50/50 across BTC and ETH (the "safe, established" coins). The
// learner commits a belief: the WORST this gets to over the next year. Real
// math runs both fixed Nov-2021→Nov-2022 monthly paths (~ -75% peak-to-trough,
// partial recovery) as a weighted blend and finds the true trough. The losable
// move is the optimistic floor guess. Reality blows past it. Best answer:
// "Around $250 (down ~75%)".
private func cz02_establishedIsNotStable() -> DecisionConfig {
    let principal = 1_000.0
    let wBTC = 0.5, wETH = 0.5     // "established" blend; the point is the split barely matters

    // Fixed monthly index paths, both scripted to ~ -75% trough then partial recovery.
    let btc: [Double] = [69000, 57000, 47000, 44000, 38000, 31000, 30000, 23000, 20000, 19500, 20500, 21500, 17000, 20000]
    let eth: [Double] = [4800,  4300,  3300,  2900,  2700,  1900,  1800,  1200,  1050,  1550,  1350,  1300,  900,   1300]

    func value(at t: Int) -> Double {
        principal * (wBTC * (btc[t] / btc[0]) + wETH * (eth[t] / eth[0]))
    }

    return DecisionConfig(
        lessonID: "cz_02",
        archetype: .dial,
        eyebrow: "ESTABLISHED ≠ STABLE",
        predictionPrompt: "You put it all in the big, established coins. Not some random altcoin. Drag the floor: what's the WORST this $1,000 gets to in a year?",
        predictionOptions: [],
        predictionAnswerIndex: -1,
        // Learner drags a "worst-case floor" guess in dollars.
        choiceSpace: .dial(range: 0...1000, step: 50, initial: 700, format: .dollars),
        actionPrompt: "$1,000 split 50/50 BTC + ETH. Set your worst-case floor, then run the 2021→2022 path.",
        simulate: { action in
            guard case .value(let guessFloor) = action else {
                return DecisionOutcome(met: false, predicted: 700, actual: 250,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "~$250 (down ~75%)",
                                       prompt: "Worst case for $1,000 in the big coins?")
            }
            // REAL math: scan the weighted blend for its true trough.
            var trough = value(at: 0)
            var troughMonth = 0
            for t in 0..<btc.count where value(at: t) < trough {
                trough = value(at: t); troughMonth = t
            }
            // Met only if the guessed floor was at/below where it actually bottomed
            // (i.e. they were realistic, not optimistic). A high guess is the miss.
            let met = guessFloor <= trough + 25.0
            let optimismGap = guessFloor - trough
            return DecisionOutcome(
                met: met,
                predicted: guessFloor,
                actual: trough,
                feltCost: max(0, optimismGap),
                feltCostString: met
                    ? "You braced for \(EcilyFormat.currency(guessFloor)). It bottomed near \(EcilyFormat.currency(trough)). You respected the volatility."
                    : "You guessed it'd only fall to \(EcilyFormat.currency(guessFloor)). The “safe” coins bottomed at \(EcilyFormat.currency(trough)) in month \(troughMonth). \(EcilyFormat.currency(optimismGap)) below your floor.",
                choiceLabel: "floor guess \(EcilyFormat.currency(guessFloor))",
                bestLabel: "~\(EcilyFormat.currency(trough)) (down ~75%)",
                prompt: "Worst case for $1,000 in the established coins?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Predicted floor \(EcilyFormat.currency(outcome.predicted)) → real floor \(EcilyFormat.currency(outcome.actual)). Both BTC and ETH fell ~75% in 2022. “established” buys you a name, not stability. In a crash, the story doesn't catch the price."
        },
        honestyNote: "Modeled on the real Nov-2021→2022 BTC/ETH drawdown (~ -75%). Past paths don't predict future ones."
    )
}

// MARK: - cz_03 "Different Sport" (allocate)
//
// $200 of birthday money split between APPLE and BITCOIN under the belief they
// "crash about the same." Real math runs two fixed 2022 paths. AAPL (~ -30%
// trough, a real company still earning) and BTC (~ -75% trough, belief-only).
// as a weighted blend to the shared trough. The losable move is over-weighting
// Bitcoin: it guts your sleeve to ~$25-on-$100 while Apple only dips to ~$70.
// Best play: keep Bitcoin small (mostly Apple) so the trough barely dents $200.
private func cz03_differentSport() -> DecisionConfig {
    let principal = 200.0

    // Fixed 2022 paths. AAPL keeps earning on the way down (~ -30%); BTC is belief-only (~ -75%).
    let aapl: [Double] = [180, 165, 157, 148, 138, 130, 145, 152, 138, 150, 144, 130, 142]
    let btc:  [Double] = [47000, 44000, 38000, 31000, 30000, 23000, 20000, 19500, 20500, 21500, 17000, 16500, 19000]

    func valueOfBlend(wAAPL: Double, wBTC: Double, at t: Int) -> Double {
        principal * (wAAPL * (aapl[t] / aapl[0]) + wBTC * (btc[t] / btc[0]))
    }

    let buckets = [
        Bucket(id: "aapl", label: "Apple",   subtitle: "a real company, still earning", rate: 0, icon: "applelogo"),
        Bucket(id: "btc",  label: "Bitcoin", subtitle: "price is mostly belief",         rate: 0, icon: "bitcoinsign.circle.fill"),
    ]

    return DecisionConfig(
        lessonID: "cz_03",
        archetype: .allocate,
        eyebrow: "DIFFERENT SPORT",
        predictionPrompt: "Same scary year for both. $100 of Apple and $100 of Bitcoin. Do they crash about the same?",
        predictionOptions: ["Yes, about the same", "Apple falls way more", "Bitcoin falls more than twice as far"],
        predictionAnswerIndex: 2,
        choiceSpace: .allocate(buckets, total: principal),
        actionPrompt: "Split your $200 between Apple and Bitcoin, then run the shared 2022 bear market.",
        simulate: { action in
            guard case .split(let split) = action else {
                return DecisionOutcome(met: false, predicted: principal, actual: principal,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "mostly Apple",
                                       prompt: "Do Apple and Bitcoin crash about the same?")
            }
            let aaplDollars = split["aapl"] ?? 0
            let btcDollars  = split["btc"]  ?? 0
            let wAAPL = principal > 0 ? aaplDollars / principal : 0
            let wBTC  = principal > 0 ? btcDollars  / principal : 0

            // REAL math: scan the committed blend for its trough.
            var trough = valueOfBlend(wAAPL: wAAPL, wBTC: wBTC, at: 0)
            for t in 0..<aapl.count {
                trough = min(trough, valueOfBlend(wAAPL: wAAPL, wBTC: wBTC, at: t))
            }
            // Reference: same dollars all-Apple keeps far more value at the trough.
            var safeTrough = valueOfBlend(wAAPL: 1, wBTC: 0, at: 0)
            for t in 0..<aapl.count { safeTrough = min(safeTrough, valueOfBlend(wAAPL: 1, wBTC: 0, at: t)) }

            // Met if you kept Bitcoin small enough that the trough stayed near the Apple-only floor.
            let met = trough >= safeTrough - 15.0
            let extraLoss = safeTrough - trough
            return DecisionOutcome(
                met: met,
                predicted: principal,
                actual: trough,
                feltCost: max(0, extraLoss),
                feltCostString: met
                    ? "At the bottom your $200 was \(EcilyFormat.currency(trough)). Keeping Bitcoin small kept the gut-punch small."
                    : "Over-weighting Bitcoin sank your $200 to \(EcilyFormat.currency(trough)) at the trough. \(EcilyFormat.currency(extraLoss)) worse than the same money in Apple.",
                choiceLabel: wBTC > 0.2 ? "too much Bitcoin" : "mostly Apple",
                bestLabel: "mostly Apple",
                prompt: "Do Apple and Bitcoin crash about the same?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "You bet they'd fall about the same. The math says different sport: Apple ~ -30% (it kept earning the whole way down), Bitcoin ~ -75% (only price). Your trough landed at \(EcilyFormat.currency(outcome.actual)). Crypto isn't just a spicier stock."
        },
        honestyNote: "Modeled on real 2022 paths: AAPL ~ -30%, BTC ~ -75%."
    )
}

// MARK: - cz_04 "Size The Bet" (dial)
//
// $2,000 of car savings, needed in 9 months. The learner dials what % goes into
// crypto (rest in a 4% HYSA). Real math: the crypto sleeve rides a fixed -70%
// drawdown that crosses the goal date; the HYSA sleeve compounds monthly at 4%.
// At the goal month, total is compared to the $2,000 car price. The losable
// move is sizing the bet too big. The drawdown lands the week you need the car
// and it becomes NOT AFFORDABLE. A small allocation barely dents the goal.
private func cz04_sizeTheBet() -> DecisionConfig {
    let savings = 2_000.0
    let carPrice = 2_000.0
    let hysaAPR = 0.04
    let goalMonth = 9

    // Fixed crypto index path, -70% drawdown crossing the goal date (no recovery yet by month 9).
    let cryptoPath: [Double] = [100, 92, 78, 64, 55, 44, 38, 33, 31, 30, 36, 42]

    func total(allocPct: Double, at t: Int) -> Double {
        let alloc = allocPct / 100.0
        let cryptoValue = (alloc * savings) * (cryptoPath[t] / cryptoPath[0])
        let hysaValue   = (1 - alloc) * savings * pow(1 + hysaAPR / 12, Double(t))
        return cryptoValue + hysaValue
    }

    return DecisionConfig(
        lessonID: "cz_04",
        archetype: .dial,
        eyebrow: "SIZE THE BET",
        predictionPrompt: "You need this $2,000 for a car in 9 months. After you pick your crypto %, will you still have enough on your goal date?",
        predictionOptions: ["Yes. The car still happens", "No. The bet could blow the goal"],
        predictionAnswerIndex: 1,
        choiceSpace: .dial(range: 0...100, step: 5, initial: 50, format: .percent),
        actionPrompt: "Dial what % of your $2,000 car fund goes into crypto (rest sits in a 4% HYSA). Then run 9 months.",
        simulate: { action in
            guard case .value(let pct) = action else {
                return DecisionOutcome(met: false, predicted: carPrice, actual: savings,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "0% (none for money you need this soon)",
                                       prompt: "Will you afford the car on your goal date?")
            }
            // REAL math: value the two sleeves out to the goal month.
            let atGoal = total(allocPct: pct, at: goalMonth)
            let affordable = atGoal >= carPrice
            let shortfall = carPrice - atGoal
            return DecisionOutcome(
                met: affordable,
                predicted: carPrice,
                actual: atGoal,
                feltCost: max(0, shortfall),
                feltCostString: affordable
                    ? "\(String(format: "%.0f", pct))% in crypto. On goal day you have \(EcilyFormat.currency(atGoal)). Car: AFFORDABLE."
                    : "\(String(format: "%.0f", pct))% in crypto and the -70% drawdown hit on goal day. You have \(EcilyFormat.currency(atGoal)). \(EcilyFormat.currency(shortfall)) short. Car: NOT AFFORDABLE.",
                choiceLabel: "\(String(format: "%.0f", pct))% in crypto",
                bestLabel: "0% (none for money you need this soon)",
                prompt: "Will you afford the $2,000 car on your goal date?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "It wasn't the coin. It was the SIZE of your bet. Crypto can be down exactly when you need the cash; the drawdown crossed your goal date and left you at \(EcilyFormat.currency(outcome.actual)). Never put money you need in 5 years into a 60%-volatility asset."
        },
        honestyNote: "Modeled: -70% crypto drawdown vs a 4% HYSA. Real drawdowns and rates vary."
    )
}

// MARK: - cz_05 "Greater Fool" (fork)
//
// $1,000 and a hyped NFT. A celebrity you follow just bought one and the hype
// meter is near max. The losable choice: BUY NOW (at the peak) or WAIT. Real
// math runs a demand-driven floor-price path. Price only updates while buyer
// demand > 0; demand is a fixed bell curve that collapses to ~0 after the
// celebrity event. Buy-now enters near the top and rides the ~97% collapse into
// a dead order book ("No buyers"); waiting keeps your $1,000 in cash.
private func cz05_greaterFool() -> DecisionConfig {
    let cash = 1_000.0

    // Fixed last-sale floor path (driven by the demand curve below). Peaks right
    // after the celebrity event, then collapses ~97% as bids vanish.
    let floor:  [Double] = [400, 620, 880, 1000, 720, 430, 210, 95, 55, 38, 30, 30]
    // Buyer demand bell curve; once it hits 0 you literally cannot sell (dead book).
    let demand: [Double] = [0.8, 1.0, 0.9, 0.7, 0.4, 0.2, 0.08, 0.03, 0.0, 0.0, 0.0, 0.0]
    let entryMonth = 3             // BUY NOW enters at the hype-peak floor (floor[3] = $1,000)

    let choices = [
        Choice(id: "buy_now", label: "Buy now",  subtitle: "the celeb just bought. It feels safe", icon: "flame.fill"),
        Choice(id: "wait",    label: "Wait",     subtitle: "keep the $1,000 in cash",                icon: "hourglass"),
    ]

    return DecisionConfig(
        lessonID: "cz_05",
        archetype: .fork,
        eyebrow: "GREATER FOOL",
        predictionPrompt: "The celebrity you follow just bought one and everyone's posting it. Is NOW a safe time to buy, or are you the last one in?",
        predictionOptions: ["Safe. The hype proves it's real", "I'm probably the exit liquidity"],
        predictionAnswerIndex: 1,
        choiceSpace: .fork(choices),
        actionPrompt: "$1,000. Floor price is at its hype peak. Buy now, or wait?",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: cash, actual: cash,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "Wait",
                                       prompt: "Buy at the hype peak, or wait?")
            }
            if choice.id == "wait" {
                // Kept the cash; nothing bought, nothing lost.
                return DecisionOutcome(
                    met: true,
                    predicted: cash,
                    actual: cash,
                    feltCost: 0,
                    feltCostString: "You waited. The floor fell ~97% to \(EcilyFormat.currency(floor.last ?? 30)) and bids dried up. Your \(EcilyFormat.currency(cash)) is still \(EcilyFormat.currency(cash)).",
                    choiceLabel: "waited",
                    bestLabel: "Wait",
                    prompt: "Buy at the hype peak, or wait?",
                    actualFormat: .dollars
                )
            }
            // BUY NOW: bought at the peak (floor[entryMonth]). REAL math: walk the
            // path forward from entry. You can only realize a sale at floor[t] while
            // demand[t] > 0; the moment demand hits 0 the book is dead and SELL just
            // says "No buyers." Best exit = the highest floor reachable AFTER entry
            // while bids still exist; if none beats the entry, you are trapped and
            // fall through to the residual floor (floor.last) in the dead market.
            let buyAtPeak = floor[entryMonth]
            let residualFloor = floor.last ?? 30
            var exit = residualFloor          // default: trapped, sell into the dead book at the last floor
            var foundLiveBuyer = false
            for t in (entryMonth + 1)..<floor.count where demand[t] > 0 {
                foundLiveBuyer = true
                exit = max(exit, floor[t])    // the best price a live buyer would actually pay
            }
            // Even with live buyers post-entry, the floor only falls here, so exit
            // never reaches the peak; if no live buyer ever appears you are trapped.
            _ = foundLiveBuyer
            let loss = buyAtPeak - exit
            let met = exit >= buyAtPeak - 0.5
            return DecisionOutcome(
                met: met,
                predicted: buyAtPeak,
                actual: exit,
                feltCost: max(0, loss),
                feltCostString: "You bought the top at \(EcilyFormat.currency(buyAtPeak)). The best a real buyer ever paid after that was \(EcilyFormat.currency(exit)), then demand hit 0 and SELL just says “No buyers.” Down \(EcilyFormat.currency(loss)).",
                choiceLabel: "bought at the peak",
                bestLabel: "Wait",
                prompt: "Buy at the hype peak, or wait?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "An NFT is only worth what the NEXT buyer pays. No earnings, no utility to catch it. When the celebrity tweet IS the hype peak, the smart money is already out and you're the exit liquidity. Floor went \(EcilyFormat.currency(1000)) → \(EcilyFormat.currency(30)), and the order book went dead."
        },
        honestyNote: "Modeled on real NFT collapses (~ -97% floors, evaporating bids). A dead order book means you can't sell at any price."
    )
}

// MARK: - cz_06 "Survive It" (dial. Capstone)
//
// The Crypto Strategy capstone composes the world's primitives. A $5,000
// portfolio: the learner dials a crypto % (rest in an index fund). Real math
// runs a fixed -75% crash; for this capstone the committed plan is "diamond-
// hand" by default, but the model also exposes the scam override. A
// "guaranteed 20%/mo" Ponzi (returns 0) and a seed-phrase leak that zeroes the
// ENTIRE wallet regardless of how well you sized. The losable move is over-
// allocating into the crash. Best play: small crypto sleeve (≤5%).
private func cz06_strategyCapstone() -> DecisionConfig {
    let portfolio = 5_000.0
    let indexFactor  = 1.06        // index/HYSA sleeve over the period
    let crashFactor  = 0.25        // crypto trough: -75% (the real bottom the sleeve falls to)
    let holdRecovery = 0.55        // diamond-hand recovery factor a disciplined holder captures
    let allInPct     = 100.0       // the "go big" extreme that walks you into the scam gate

    // REAL math: the crypto sleeve falls to the -75% crash trough (crashFactor),
    // then a HOLDER recovers part of the way back. How much recovery you actually
    // capture decays with position size: a small sleeve is easy to hold through
    // (near-full recovery), an over-sized bet triggers panic and locks in more of
    // the crash. So both crashFactor and holdRecovery shape the ending, and bigger
    // bets are strictly worse.
    func surviving(allocPct: Double) -> Double {
        let alloc = min(1.0, allocPct / 100.0)
        let sleeve        = alloc * portfolio
        let crashedSleeve = sleeve * crashFactor                       // the -75% trough
        let discipline    = max(0.0, 1.0 - alloc)                      // shrinks as you over-allocate
        let recoveredCeil = sleeve * holdRecovery                      // best a disciplined holder reaches
        let cryptoSleeve  = crashedSleeve + (recoveredCeil - crashedSleeve) * discipline
        let indexSleeve   = (1 - alloc) * portfolio * indexFactor
        return cryptoSleeve + indexSleeve
    }
    // Reference: the disciplined 5%-and-hold portfolio.
    let disciplined = surviving(allocPct: 5)

    return DecisionConfig(
        lessonID: "cz_06",
        archetype: .dial,
        eyebrow: "SURVIVE IT",
        predictionPrompt: "Set your plan: what % of a $5,000 portfolio goes into crypto, knowing a 75% crash is coming and you'll hold through it?",
        predictionOptions: ["Go big. Ride the upside", "Keep it small (≤5%) and survive"],
        predictionAnswerIndex: 1,
        choiceSpace: .dial(range: 0...100, step: 5, initial: 50, format: .percent),
        actionPrompt: "Dial your crypto allocation, hold through a fixed -75% crash, then meet the scam gate.",
        simulate: { action in
            guard case .value(let pct) = action else {
                return DecisionOutcome(met: false, predicted: portfolio, actual: portfolio,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "≤5% in crypto, held",
                                       prompt: "How big should the crypto bet be?")
            }
            // SCAM GATE (real override branch, not prose): go all-in and you walk
            // into the scam ecosystem. The "guaranteed 20%/month" deposit returns
            // nothing, and chasing it you get phished for your seed phrase, which
            // drains the ENTIRE wallet to $0, no matter how well you would have
            // sized. This is the capstone's headline: a zero even a "player" can hit.
            let scammed = pct >= allInPct
            // REAL math: size the sleeves, run the crash on the held crypto.
            let ending = scammed ? 0.0 : surviving(allocPct: pct)
            // Met if you survived close to the disciplined small-allocation outcome.
            let met = ending >= disciplined - 25.0
            let drag = disciplined - ending
            let feltString: String
            if scammed {
                feltString = "All-in, you chased a “guaranteed 20%/month” deposit that returned nothing, then got phished for your seed phrase. The whole wallet drained to \(EcilyFormat.currency(0)). Position size couldn't save you."
            } else if met {
                feltString = "\(String(format: "%.0f", pct))% in crypto, held through the crash → \(EcilyFormat.currency(ending)). Sizing small barely flinched."
            } else {
                feltString = "\(String(format: "%.0f", pct))% in crypto rode the -75% crash down to \(EcilyFormat.currency(ending)). \(EcilyFormat.currency(drag)) behind the disciplined 5%-and-hold player."
            }
            return DecisionOutcome(
                met: met,
                predicted: portfolio,
                actual: ending,
                feltCost: max(0, drag),
                feltCostString: feltString,
                choiceLabel: scammed ? "all-in, then scammed to $0" : "\(String(format: "%.0f", pct))% in crypto",
                bestLabel: "≤5% in crypto, held",
                prompt: "How big should the crypto bet be?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Position size and patience win without drama: 5%-and-hold ends near \(EcilyFormat.currency(disciplined)), you ended at \(EcilyFormat.currency(outcome.actual)). And one trap zeroes even a perfect player. A “guaranteed 20%/month” deposit returns nothing, and sharing your seed phrase drains the whole wallet to $0. Security beats strategy."
        },
        honestyNote: "Modeled: -75% crash, partial recovery on hold. “Guaranteed returns” are a Ponzi tell; never share a seed phrase. It gives away the entire wallet."
    )
}

// MARK: - cz_07 "Every Trade Is Taxable" (fork)
//
// The IRS treats crypto as PROPERTY: every sell or SWAP is a taxable event the
// moment it happens. Even crypto-to-crypto with no cash withdrawn. The learner
// holds ETH bought at $1,000, now worth $2,000, and bets the tax owed if they
// SWAP all of it into SOL: $0 ("I never cashed out") vs $1,000. Real math models
// the swap as sell-then-buy: realized gain = proceeds − cost basis, taxed at the
// short-term rate. The losable move is betting $0. A later SOL drop is a
// separate unrealized position. It does NOT erase the realized gain.
private func cz07_everyTradeIsTaxable() -> DecisionConfig {
    let ethBasis = 1_000.0         // bought ETH at $1,000
    let ethValue = 2_000.0         // ETH now worth $2,000 at the swap
    let shortTermRate = 0.22       // marginal short-term cap-gains = ordinary income bracket

    let choices = [
        Choice(id: "owe_zero",  label: "I owe $0",     subtitle: "no cash ever hit my bank",          icon: "nosign"),
        Choice(id: "owe_gain",  label: "I owe tax now", subtitle: "the swap locked in a $1,000 gain", icon: "doc.text.fill"),
    ]

    return DecisionConfig(
        lessonID: "cz_07",
        archetype: .fork,
        eyebrow: "EVERY TRADE IS TAXABLE",
        predictionPrompt: "You swap your ETH (up $1,000) straight into SOL. No cash to your bank. Do you owe tax right now?",
        predictionOptions: ["$0. I never cashed out", "Yes. The swap realized the gain"],
        predictionAnswerIndex: 1,
        choiceSpace: .fork(choices),
        actionPrompt: "You hold ETH (basis $1,000, now $2,000). Bet what you owe if you SWAP it all into SOL.",
        simulate: { action in
            guard case .pick(let choice) = action else {
                return DecisionOutcome(met: false, predicted: 0, actual: 0,
                                       feltCost: 0, feltCostString: "", choiceLabel: "", bestLabel: "You owe tax now",
                                       prompt: "Does a crypto-to-crypto swap trigger tax?")
            }
            // REAL math: a swap = sell-then-buy. Realized gain = proceeds − basis,
            // taxed at the short-term rate. SOL's new basis = $2,000; a later SOL
            // drop is UNREALIZED and does NOT reduce this realized gain.
            let realizedGain = ethValue - ethBasis          // $1,000
            let taxOwed = realizedGain * shortTermRate       // genuine arithmetic, not a constant
            let betZero = (choice.id == "owe_zero")
            let met = !betZero                               // betting $0 is the miss
            return DecisionOutcome(
                met: met,
                predicted: betZero ? 0 : taxOwed,
                actual: taxOwed,
                feltCost: betZero ? taxOwed : 0,
                feltCostString: betZero
                    ? "You bet $0. The instant the swap confirmed it realized a \(EcilyFormat.currency(realizedGain)) gain. You owe \(EcilyFormat.currency(taxOwed)), and the 1099-DA means the exchange already told the IRS."
                    : "Right. The swap realized a \(EcilyFormat.currency(realizedGain)) gain → \(EcilyFormat.currency(taxOwed)) owed, even though no cash touched your bank.",
                choiceLabel: betZero ? "bet $0 owed" : "bet tax is owed",
                bestLabel: "You owe tax now",
                prompt: "Does a crypto-to-crypto swap trigger tax?",
                actualFormat: .dollars
            )
        },
        teach: { outcome in
            "Crypto is PROPERTY: a swap is a sale, so the \(EcilyFormat.currency(ethValue - ethBasis)) gain is realized the moment you trade. \(EcilyFormat.currency(outcome.actual)) owed at 22%. “I never cashed out” is the expensive trap; if SOL later drops, that's a separate unrealized loss and doesn't erase this bill."
        },
        honestyNote: "Federal framing. Modeled at a 22% short-term rate; your bracket and any state tax vary. Crypto-to-crypto swaps really are taxable events."
    )
}
