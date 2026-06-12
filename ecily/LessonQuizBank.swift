//  LessonQuizBank.swift
//  ecily
//
//  3 quiz questions for every lesson across all 10 worlds.

import Foundation

struct LessonQuizBank {

    static func quiz(for lessonID: String) -> [QuizQuestion] {
        return bank[lessonID] ?? []
    }

    private static let bank: [String: [QuizQuestion]] = [
        "bc_01": bc01, "bc_02": bc02, "bc_03": bc03, "bc_04": bc04,
        "bc_05": bc05, "bc_06": bc06, "bc_07": bc07, "bc_08": bc08,
        "bc_09": bc09, "bc_10": bc10, "bc_11": bc11,
        "ws_01": ws01, "ws_02": ws02, "ws_03": ws03, "ws_04": ws04,
        "ws_05": ws05, "ws_06": ws06, "ws_07": ws07, "ws_08": ws08,
        "ws_09": ws09, "ws_10": ws10, "ws_11": ws11,
        "tt_01": tt01, "tt_02": tt02, "tt_03": tt03, "tt_04": tt04,
        "tt_05": tt05, "tt_06": tt06, "tt_07": tt07, "tt_08": tt08,
        "cc_01": cc01, "cc_02": cc02, "cc_03": cc03, "cc_04": cc04,
        "cc_05": cc05, "cc_06": cc06, "cc_07": cc07, "cc_08": cc08,
        "cc_09": cc09, "cc_10": cc10,
        "fj_01": fj01, "fj_02": fj02, "fj_03": fj03, "fj_04": fj04,
        "fj_05": fj05, "fj_06": fj06, "fj_07": fj07, "fj_08": fj08,
        "cz_01": cz01, "cz_02": cz02, "cz_03": cz03, "cz_04": cz04,
        "cz_05": cz05, "cz_06": cz06, "cz_07": cz07,
        "re_01": re01, "re_02": re02, "re_03": re03, "re_04": re04,
        "re_05": re05, "re_06": re06,
        "mm_01": mm01, "mm_02": mm02, "mm_03": mm03, "mm_04": mm04,
        "mm_05": mm05, "mm_06": mm06, "mm_07": mm07, "mm_08": mm08,
        "mm_09": mm09, "mm_10": mm10, "mm_11": mm11,
        "ab_01": ab01, "ab_02": ab02, "ab_03": ab03, "ab_04": ab04,
        "ab_05": ab05, "ab_06": ab06,
        "ir_01": ir01, "ir_02": ir02, "ir_03": ir03, "ir_04": ir04,
        "ir_05": ir05, "ir_06": ir06,
    ]

    // MARK: - Budget City

    private static let bc01: [QuizQuestion] = [
        QuizQuestion(id: "bc_01_q1", question: "You and a friend trade chores for snacks, but you keep arguing about how many bags of chips mowing the lawn is 'worth.' Which job of money would fix this?",
            options: ["Medium of exchange — something to hand over instead of chores", "Store of value — a way to save the value for later", "Unit of account — a shared measure so both sides can price things", "Nothing — every trade has this problem"],
            correctIndex: 2,
            explanation: "Money's third job is unit of account: a common yardstick for value. Once everything is priced in dollars, 'lawn-mow vs chips' becomes simple math. Its other two jobs: medium of exchange and store of value.",
            difficulty: .easy,
            optionExplanations: [
                "Tempting — cash in hand would end the chores-for-chips swap. But the fight is about what each thing is WORTH, and only a shared measuring stick settles that.",
                "Store of value solves saving for later, not arguing about worth today. Your problem isn't time — it's that you two have no common yardstick.",
                "Exactly — unit of account is money as a measuring stick. Price the mow and the chips in dollars and the argument turns into simple math.",
                "Feels true if you've only ever bartered — but that's the trap. Pricing both sides in dollars is precisely how money kills this argument."
            ]),
        QuizQuestion(id: "bc_01_q2", question: "Instead of trading your old console straight across for a friend's skateboard, you sell it for $120 cash and buy the exact board you want somewhere else. What job did money just do?",
            options: ["Store of value — it held worth over time", "Medium of exchange — it sat in the middle so you didn't need a perfect swap", "Unit of account — it measured the prices", "It guaranteed both items were fairly priced"],
            correctIndex: 1,
            explanation: "That's medium of exchange: money is the universal middleman, so you never need to find someone who wants exactly what you have AND has exactly what you want. Bartering dies the moment a third option exists.",
            difficulty: .medium,
            optionExplanations: [
                "It did hold value briefly, but that's not the star of this trade. The point of the move was avoiding a perfect two-way swap — that's the middleman job.",
                "Right — money sat in the middle so you didn't need someone who wants your console AND has your board. That double-coincidence problem is why barter died.",
                "Money did measure the prices, but measuring wasn't the magic here. The magic was that cash split one impossible swap into two easy trades.",
                "Nice wish, but money never guarantees fairness — prices come from negotiation. Money just made the trade possible without a perfect match."
            ]),
        QuizQuestion(id: "bc_01_q3", question: "If printing money is basically free, why can't the government just print enough to make everyone rich?",
            options: ["It could — politicians just choose not to", "More dollars chasing the same goods makes every dollar worth less — prices rise to match", "The gold supply limits how much can be printed", "New dollars only go to banks, never to regular people"],
            correctIndex: 1,
            explanation: "When the money supply grows faster than the stuff there is to buy, prices inflate and each dollar buys less. (The dollar hasn't been tied to gold since 1971 — its value rests entirely on trust, which is exactly why over-printing destroys it.)",
            difficulty: .hard,
            optionExplanations: [
                "Feels like a conspiracy, but it's math, not politics. Printing trillions wouldn't create more food, homes, or sneakers — just higher price tags on the same stuff.",
                "Exactly — wealth is stuff, not paper. Double the dollars without doubling the goods and prices roughly double too. Everyone has more money and nobody is richer.",
                "That was true once — but the US left the gold standard in 1971. Nothing physically stops the printer today; only the inflation consequence does.",
                "Where new money enters does matter, but even if every citizen got a check, prices would still rise to absorb it. The problem is more dollars, same goods."
            ]),
    ]

    private static let bc02: [QuizQuestion] = [
        QuizQuestion(id: "bc_02_q1", question: "Which of these is a NEED, not a want?",
            options: ["New AirPods", "Netflix subscription", "Bus fare to school", "Designer sneakers"],
            correctIndex: 2,
            explanation: "A need is something you can't safely function without. Transportation to school is a need. Everything else on this list is a want — nice to have, not necessary to survive.",
            difficulty: .easy,
            optionExplanations: [
                "AirPods feel essential when everyone has them — that's social pressure talking, not survival. You'd function fine with $20 earbuds or none.",
                "It's only a few dollars a month, so it feels harmless — but cheap and necessary aren't the same thing. Entertainment is the textbook want.",
                "Right — you can't safely skip getting to school. The test isn't price, it's function: needs keep your life running, wants make it nicer.",
                "Shoes are a need; DESIGNER shoes are a want wearing a need costume. The upgrade from functional to flashy is where need quietly becomes want."
            ]),
        QuizQuestion(id: "bc_02_q2", question: "Money's tight this month and something has to be cut. Which category goes first — and why?",
            options: ["Needs — they're usually the biggest line, so cutting them frees the most", "Wants — needs keep you alive and functioning, so they get cut last", "Both equally — fairness matters", "Neither — cover the gap with a credit card"],
            correctIndex: 1,
            explanation: "This is the whole point of the needs/wants split: when money gets tight, the wants column is your shock absorber. People who never sorted them end up cutting groceries to keep subscriptions — or borrowing at 24% APR to keep both.",
            difficulty: .medium,
            optionExplanations: [
                "Tempting logic — biggest line, biggest savings. But cutting rent or groceries breaks your life. Size isn't the test; survivability is.",
                "Exactly — wants are your shock absorber. Sorting needs from wants in calm times is what makes a tight month a downgrade instead of a crisis.",
                "Fairness is for splitting pizza, not budgets. Needs and wants aren't equals — one keeps you housed and fed, the other just keeps you entertained.",
                "The card feels like a painless escape hatch — but at roughly 24% APR, this month's gap becomes next month's bigger one. Borrowing for wants digs the hole deeper."
            ]),
        QuizQuestion(id: "bc_02_q3", question: "You earn $800/month. Rent is $400, groceries are $150, and you spend $300 on clothes. What's the problem?",
            options: ["Rent is too high", "You're spending $50 more than you earn", "Clothes count as a need", "There is no problem"],
            correctIndex: 1,
            explanation: "$400 + $150 + $300 = $850, but you only earn $800. You're $50 in the hole each month. The clothes (a want) are the flexible category to cut.",
            difficulty: .hard,
            optionExplanations: [
                "Rent at 50% of income is high but it's a fixed need — and it's not what breaks this budget. The real problem is the total: $850 out on $800 in.",
                "Right — $400 + $150 + $300 = $850 on $800 of income. You caught it. And the fix is sitting in the wants column: that $300 on clothes.",
                "Basic clothing can be a need, but $300 a month is a want. Either way, relabeling it doesn't fix the math — you're still spending more than you earn.",
                "Easy to miss if you don't add it up — which is exactly the point. $850 out on $800 in means a $50 hole every month, filled by debt or drained savings."
            ]),
    ]

    private static let bc03: [QuizQuestion] = [
        QuizQuestion(id: "bc_03_q1", question: "You get paid $200. Put the 50/30/20 rule into action — which split is right?",
            options: ["$100 needs / $60 wants / $40 savings", "$100 savings / $60 needs / $40 wants", "$120 needs / $60 wants / $20 savings", "$100 wants / $60 savings / $40 needs"],
            correctIndex: 0,
            explanation: "50% to needs ($100), 30% to wants ($60), 20% to savings ($40). The order matters as much as the math: the savings slice moves FIRST, before the wants get a chance to eat it.",
            difficulty: .easy,
            optionExplanations: [
                "Exactly — 50% needs ($100), 30% wants ($60), 20% savings ($40). And move the savings first, on payday, before the wants column ever sees it.",
                "Saving half sounds heroic, but that's not this rule — and unrealistic plans collapse fast. 50/30/20 gives needs the biggest slice because life is expensive.",
                "Check the percentages: $120 of $200 is 60% to needs and only 10% saved. The rule caps needs at 50% so savings always gets its full 20%.",
                "That puts the biggest slice on wants and the smallest on needs — fun month, rough landing. The 50 in 50/30/20 belongs to needs."
            ]),
        QuizQuestion(id: "bc_03_q2", question: "You make $500/month. Using 50/30/20, how much should go to savings?",
            options: ["$50", "$100", "$150", "$200"],
            correctIndex: 1,
            explanation: "$500 × 20% = $100 to savings. That's $1,200 per year just from a part-time job — and it compounds if you invest it.",
            difficulty: .medium,
            optionExplanations: [
                "$50 is 10% — half the target. Savings gets the 20 in 50/30/20: $500 × 0.20 = $100.",
                "Right — $500 × 20% = $100. Do that every month and it's $1,200 a year from a part-time job, before compounding even joins in.",
                "$150 is 30% — that's the WANTS slice, not savings. Easy to swap the two; remember savings is the smallest number in 50/30/20.",
                "$200 is 40% — double the rule. Generous, but the question asks what 50/30/20 says, and the 20 means 20%: $100."
            ]),
        QuizQuestion(id: "bc_03_q3", question: "A high earner might adjust 50/30/20 to 70/10/20. What changed and why?",
            options: ["They spend more on needs (70%) and less on wants (10%)", "They save 70% because they can afford it", "They spend 70% on wants since they're rich", "The rule doesn't apply to high earners"],
            correctIndex: 0,
            explanation: "At higher incomes, actual needs like housing eat a bigger slice. Cutting wants (10%) and keeping savings (20%) still builds wealth. The framework is flexible — the 20% savings floor is what matters most.",
            difficulty: .hard,
            optionExplanations: [
                "Right — bigger incomes often come with bigger fixed needs like housing, so needs grows to 70% and wants shrinks to 10%. Notice what didn't move: the 20% savings floor.",
                "Saving 70% would be 20/10/70, not 70/10/20 — the first number always belongs to needs. The savings slice here is still the familiar 20%.",
                "Rich or not, a 70%-wants budget is how high earners end up broke — and it's not what these numbers say. The 70 here is needs, like an expensive city's rent.",
                "Backwards — the flexing IS the rule applying. The percentages bend to fit real life; the one non-negotiable is keeping that 20% savings floor."
            ]),
    ]

    private static let bc04: [QuizQuestion] = [
        QuizQuestion(id: "bc_04_q1", question: "How many months of expenses should your emergency fund cover?",
            options: ["1 month", "2 months", "3 to 6 months", "12 months"],
            correctIndex: 2,
            explanation: "3–6 months is the standard target. Less and you're exposed to any major setback; more and you're tying up money that could be invested.",
            difficulty: .easy,
            optionExplanations: [
                "One month vanishes with a single car repair or a short job gap. It's a start, but it's not a cushion — the target is 3–6 months.",
                "Two months sounds solid until you learn the average job search runs longer than that. 3–6 months is the standard for a reason.",
                "Right — 3–6 months covers a job loss, a medical surprise, or a major repair without debt. Less leaves you exposed; much more starts costing you investment growth.",
                "A year of cash feels ultra-safe, but past 6 months you're hoarding money that could be compounding in investments. Safety has an opportunity cost too."
            ]),
        QuizQuestion(id: "bc_04_q2", question: "Where should you keep your emergency fund?",
            options: ["Invested in stocks for growth", "A high-yield savings account — liquid and safe", "Under your mattress in cash", "In your checking account so it's easy to spend"],
            correctIndex: 1,
            explanation: "Your emergency fund needs to be accessible (liquid), stable (not in stocks that can drop 40%), and earning some interest. A HYSA hits all three. A checking account earns nothing.",
            difficulty: .medium,
            optionExplanations: [
                "Growth sounds nice until the market drops 30% the same week your car dies. Emergency money must be stable — stocks are for goals that can wait.",
                "Exactly — a HYSA is the sweet spot: instantly accessible, can't crash, and still earns real interest while it waits for an emergency.",
                "Mattress cash earns nothing, loses value to inflation every year, and can burn, flood, or walk away. Insured bank accounts exist for exactly this.",
                "If it sits next to your spending money, it becomes spending money. Checking also earns basically zero — separation is half the protection."
            ]),
        QuizQuestion(id: "bc_04_q3", question: "Your monthly expenses are $1,200. What's the MINIMUM emergency fund target?",
            options: ["$600", "$1,200", "$3,600", "$7,200"],
            correctIndex: 2,
            explanation: "$1,200 × 3 months = $3,600 minimum. If you lose your job, that's 3 months to find new income without going into debt. Six months ($7,200) is even better if your income is variable.",
            difficulty: .hard,
            optionExplanations: [
                "$600 is half a month of expenses — one bad week, not an emergency fund. The minimum target is 3 months: $1,200 × 3.",
                "That's exactly one month. Helpful, but a job loss or injury usually takes longer than 30 days to recover from. Multiply by at least 3.",
                "Right — $1,200 × 3 = $3,600. That buys you three months to handle a job loss or big emergency without touching a credit card.",
                "$7,200 is the 6-month version — a great stretch goal, especially with variable income. But the question asks for the MINIMUM, which is 3 months: $3,600."
            ]),
    ]

    private static let bc05: [QuizQuestion] = [
        QuizQuestion(id: "bc_05_q1", question: "What's the main difference between a checking and savings account?",
            options: ["Checking earns more interest", "Checking is for daily spending; savings earns interest and is for storing money", "Savings has no fees; checking always does", "They are identical"],
            correctIndex: 1,
            explanation: "Checking = your spending wallet. Savings = your growing piggy bank. Each has a different job. Mixing them leads to spending what you meant to save.",
            difficulty: .easy,
            optionExplanations: [
                "Other way around — checking usually earns little to nothing. The interest lives in savings; checking's job is moving money, not growing it.",
                "Right — checking is the wallet, savings is the vault. Keeping them separate is what stops you from accidentally spending what you meant to keep.",
                "Fees depend on the bank, not the account type — plenty of checking accounts are free and some savings accounts aren't. That's not the dividing line.",
                "If they were identical, banks wouldn't offer both. One is built for constant transactions, the other for storing money and earning interest."
            ]),
        QuizQuestion(id: "bc_05_q2", question: "A High-Yield Savings Account (HYSA) pays 4% APY. A regular savings account pays 0.01% APY. On $1,000, what's the annual difference?",
            options: ["About $0.10", "About $40", "About $400", "About $4,000"],
            correctIndex: 1,
            explanation: "4% of $1,000 = $40. 0.01% = $0.10. You earn ~$40 more per year in a HYSA. Over decades, that gap compounds dramatically. Online banks like Ally, Marcus, and SoFi offer high-yield rates that move with the Fed — compare current APYs before opening.",
            difficulty: .medium,
            optionExplanations: [
                "$0.10 is what the 0.01% account pays — that's the sad half of the comparison, not the difference. The HYSA earns about $40 more.",
                "Right — 4% of $1,000 is $40, versus a dime at 0.01%. Same money, same risk, 400x the interest — just for picking a better bank.",
                "$400 would be a 40% return — no savings account pays that. Move the decimal: 4% of $1,000 is $40.",
                "$4,000 would mean your money quadrupled in a year in a savings account. If anyone promises that, it's a scam — the real answer is about $40."
            ]),
        QuizQuestion(id: "bc_05_q3", question: "APY stands for Annual Percentage Yield. What makes it different from a simple interest rate?",
            options: ["APY includes the effect of compounding", "APY only counts monthly payments", "APY is always lower than the interest rate", "APY only applies to checking accounts"],
            correctIndex: 0,
            explanation: "APY accounts for compounding — earning interest on your interest. A 5% APY compounds monthly, so your effective return is slightly higher than a simple 5% rate. Always compare APY, not raw rates.",
            difficulty: .hard,
            optionExplanations: [
                "Exactly — APY bakes in compounding, the interest earned on your interest. That's why it's the honest number for comparing accounts.",
                "APY has nothing to do with payment schedules — it measures what your money earns in a year, compounding included.",
                "Backwards — compounding pushes APY slightly ABOVE the simple rate. A 5% rate compounded monthly works out to about 5.12% APY.",
                "APY applies to anything that earns compounding interest — savings, CDs, money market accounts. Checking is actually where it matters least."
            ]),
    ]

    private static let bc06: [QuizQuestion] = [
        QuizQuestion(id: "bc_06_q1", question: "You're $60 away from the $300 speaker you've saved months for. A concert ticket this Friday costs exactly $60. You buy the ticket. What's the opportunity cost?",
            options: ["$60 — the price of the ticket", "The speaker — the next-best thing you gave up", "Nothing — you got equal value in fun", "$300 — the full speaker price"],
            correctIndex: 1,
            explanation: "Opportunity cost isn't the price tag — it's the best alternative you gave up. The ticket cost $60 AND the speaker (for now). Neither choice is wrong, but you can't make a smart trade-off if you only see one side of it.",
            difficulty: .easy,
            optionExplanations: [
                "$60 is the price, not the opportunity cost. Opportunity cost is what the money COULD have done — in this case, finished off the speaker fund.",
                "Right — opportunity cost is the next-best thing you gave up: the speaker. Seeing both sides of a trade-off is what makes it a real decision.",
                "Even a great choice has an opportunity cost — 'worth it' doesn't mean 'free.' The fun cost you the speaker, at least for now.",
                "You didn't lose the whole $300 — your savings are intact. You gave up the $60 that would have completed it, and with it, the speaker for now."
            ]),
        QuizQuestion(id: "bc_06_q2", question: "You spend $500 on a new phone instead of investing it at 7% annually. In 30 years, what's your opportunity cost?",
            options: ["$500", "$1,050", "About $3,800", "About $50,000"],
            correctIndex: 2,
            explanation: "$500 at 7% for 30 years = $500 × (1.07)^30 ≈ $3,806. That's the real cost of that phone — not $500, but nearly $3,800 in future wealth foregone.",
            difficulty: .hard,
            optionExplanations: [
                "$500 is just the sticker price. Opportunity cost asks what that money would have become — at 7% for 30 years, nearly 8x more.",
                "$1,050 is roughly simple interest — $35 a year for 30 years. Compounding earns interest on the interest, which is why the real number is almost $3,800.",
                "Right — $500 × (1.07)^30 ≈ $3,800. Every big purchase quietly has two price tags: the one on the box, and the future one.",
                "$50,000 would take about 68 years at 7%, not 30. Compounding is powerful, but the right math is $500 × (1.07)^30 ≈ $3,800."
            ]),
        QuizQuestion(id: "bc_06_q3", question: "Which statement best describes how opportunity cost affects everyday decisions?",
            options: ["Only big purchases have opportunity costs", "Every spending decision involves a trade-off with an alternative use of money", "Opportunity cost only matters when investing", "Saving money has no opportunity cost"],
            correctIndex: 1,
            explanation: "Every dollar spent is a dollar that can't be saved, invested, or used elsewhere. Even saving has opportunity cost — saved cash earns less than invested cash. It's always a trade-off.",
            difficulty: .medium,
            optionExplanations: [
                "Size doesn't create the trade-off — choice does. A $5 coffee has an opportunity cost just like a $500 phone; small ones just add up quietly.",
                "Right — every dollar can only be used once, so every choice closes off an alternative. Opportunity cost isn't occasional; it's the price of choosing.",
                "Investing makes opportunity cost visible, but it doesn't own the concept. Skipping the movie to work a shift has one too — it applies to every decision.",
                "Even saving isn't free — cash parked in savings gives up the higher returns investing might earn. There's no choice without a trade-off."
            ]),
    ]

    private static let bc07: [QuizQuestion] = [
        QuizQuestion(id: "bc_07_q1", question: "Which of these is a classic red flag for a financial scam?",
            options: ["A guaranteed 1% return from a bank", "An investment promising 30% monthly returns with zero risk", "A job that pays $15/hour", "A credit card with 20% APR"],
            correctIndex: 1,
            explanation: "No legitimate investment offers guaranteed high returns with zero risk. That combination is the #1 scam signal. If it sounds too good to be true — it is, every single time.",
            difficulty: .easy,
            optionExplanations: [
                "Boring and low is what legitimate looks like. A bank guaranteeing 1% is normal business — it's the thrilling promises you should fear.",
                "Right — high returns, guaranteed, zero risk: pick any two and it's still a lie. That combination is the universal signature of a scam.",
                "$15/hour is just a wage — unexciting and real. Scams don't usually look modest; they look like winning lottery tickets someone is strangely eager to share.",
                "20% APR is painful but completely legal and disclosed — that's a real (if expensive) product, not a scam. The scam is the one promising you'll EARN 30% monthly."
            ]),
        QuizQuestion(id: "bc_07_q2", question: "Someone DMs you saying you won a $500 gift card, but you need to pay $20 shipping first. What is this?",
            options: ["A legitimate promotion", "An advance-fee scam", "A phishing attack", "A government refund"],
            correctIndex: 1,
            explanation: "This is an advance-fee scam. You pay the 'fee' and never receive anything. The gift card doesn't exist. Legitimate prizes never require upfront payment.",
            difficulty: .medium,
            optionExplanations: [
                "Real promotions never charge you to receive a prize. The moment winning costs money, it stopped being a promotion.",
                "Right — pay-to-receive-your-prize is the advance-fee scam in its purest form. The $20 is the whole point; the $500 card never existed.",
                "Close cousin, but phishing hunts your passwords and data. This one wants your money upfront — that's the advance-fee playbook.",
                "The government doesn't DM refunds — and never asks for shipping fees. Anyone official-sounding who wants payment first is running a script."
            ]),
        QuizQuestion(id: "bc_07_q3", question: "Which resource can you use to verify if a financial advisor or broker is legitimate?",
            options: ["Their own website", "FINRA BrokerCheck (brokercheck.finra.org)", "Their follower count on social media", "How many YouTube videos they have"],
            correctIndex: 1,
            explanation: "FINRA BrokerCheck is the official tool to verify brokers and advisors — it shows licenses, complaints, and disciplinary history. Anyone legit will be in there. Always verify independently.",
            difficulty: .hard,
            optionExplanations: [
                "Their own website says whatever they want it to. Verification only counts when it comes from a source they don't control.",
                "Right — BrokerCheck is the official registry: licenses, employment history, complaints, and disciplinary actions. Anyone legitimate shows up there.",
                "Followers are bought and sold by the thousand. Audience size measures marketing skill, not licenses — some of the biggest scams had the biggest followings.",
                "A YouTube catalog proves they can talk, not that they're licensed to manage money. Check the regulator's database, not the content feed."
            ]),
    ]

    private static let bc08: [QuizQuestion] = [
        QuizQuestion(id: "bc_08_q1", question: "In zero-based budgeting, what happens to every dollar you earn?",
            options: ["It goes straight to savings", "It gets assigned a specific job before the month begins", "It sits in checking until needed", "50% is saved automatically"],
            correctIndex: 1,
            explanation: "Zero-based budgeting means income minus all assigned expenses equals zero. Every dollar has a purpose — savings, bills, fun — before you spend it. Nothing floats freely.",
            difficulty: .easy,
            optionExplanations: [
                "Saving everything isn't a budget, it's a wish. Zero-based budgeting assigns every dollar a job — and savings is just one of the jobs.",
                "Exactly — income minus assigned dollars equals zero. When every dollar has a job before the month starts, none of them wander off.",
                "Money 'sitting until needed' is exactly what zero-based budgeting eliminates — unassigned dollars are the ones that vanish on impulse buys.",
                "A fixed 50% auto-save is a different rule — and not this one. Zero-based budgeting is about assigning ALL dollars on purpose, whatever the split."
            ]),
        QuizQuestion(id: "bc_08_q2", question: "Variable expenses change month-to-month. Which of these is a variable expense?",
            options: ["Monthly rent", "Netflix subscription", "Groceries", "Car insurance payment"],
            correctIndex: 2,
            explanation: "Groceries vary — you might spend $150 one month and $200 the next. Rent, subscriptions, and insurance are fixed. Budgeting for variables requires estimating based on history.",
            difficulty: .medium,
            optionExplanations: [
                "Rent is the classic FIXED expense — same number every month, easy to plan around. Variable means the amount itself moves.",
                "Subscriptions are fixed by design — the same charge hits every month. That predictability is the opposite of variable.",
                "Right — groceries swing month to month, which is what makes them variable. Budgeting them means estimating from your own history, not copying last month.",
                "Insurance premiums are locked in by your policy — fixed. Variable expenses are the ones where the number itself changes, like food or gas."
            ]),
        QuizQuestion(id: "bc_08_q3", question: "You budget $200 for food but only spend $160. What's the smartest move with the extra $40?",
            options: ["Spend it on something fun since it's 'extra'", "Roll it to next month's food budget, or redirect to savings/debt", "Leave it in checking and ignore it", "Cancel that budget category"],
            correctIndex: 1,
            explanation: "Budget surpluses should be redirected with intention — to savings, debt payoff, or the next month's same category. Treating it as 'fun money' defeats the whole budget.",
            difficulty: .hard,
            optionExplanations: [
                "'Extra' money spent on impulse stops being a budget win — it's just delayed impulse spending. Surpluses need jobs too.",
                "Right — redirect it on purpose: next month's groceries, savings, or debt. A surplus only counts as progress if you decide where it goes.",
                "Money ignored in checking gets absorbed into random spending within weeks. Unassigned dollars don't wait patiently — they leak.",
                "One good month doesn't mean the category was wrong — food costs swing. Killing the category just guarantees a surprise next month."
            ]),
    ]

    private static let bc09: [QuizQuestion] = [
        QuizQuestion(id: "bc_09_q1", question: "What do FDIC and NCUA insurance actually protect?",
            options: ["Your investments from losing value", "Your deposits, up to $250,000 per person per institution, if the bank or credit union fails", "Your credit score", "You from overdraft fees"],
            correctIndex: 1,
            explanation: "FDIC insures bank deposits and NCUA insures credit union deposits — both up to $250,000 per depositor, per institution. If the institution collapses, you get your money back. Investments like stocks are never covered. Always confirm a bank is insured before depositing.",
            difficulty: .easy,
            optionExplanations: [
                "No insurance protects investments from losing value — market risk is yours by design. FDIC covers bank DEPOSITS when the BANK fails.",
                "Right — if the institution collapses, your deposits come back, up to $250,000 per person per institution. It's the reason a bank failure isn't your personal disaster.",
                "Credit scores have no insurance — they're just a record of your behavior. FDIC and NCUA are strictly about deposits surviving a bank failure.",
                "Overdraft fees are between you and your bank's fee schedule. Deposit insurance kicks in for one event only: the institution itself going under."
            ]),
        QuizQuestion(id: "bc_09_q2", question: "What is a credit union?",
            options: ["A government-run bank", "A member-owned nonprofit financial institution — profits flow back to members as lower fees and better rates", "A company that issues credit cards", "A bank that only makes loans"],
            correctIndex: 1,
            explanation: "Credit unions are owned by their members, not shareholders. No profit motive means typically lower fees, better loan rates, and more forgiving service. Almost anyone can join one through an employer, school, or community group — and deposits are NCUA-insured just like FDIC.",
            difficulty: .medium,
            optionExplanations: [
                "Credit unions aren't government-run — they're owned by their own members. The government's role is just insuring deposits through NCUA.",
                "Right — members are the owners, so profits cycle back as lower fees and better rates. It's a bank where the customers ARE the shareholders.",
                "Credit unions issue credit cards among many services, but so do banks. Their defining feature is ownership: members, not shareholders.",
                "Loans are one product, not the definition. Credit unions offer checking, savings, cards, and loans — what's different is who owns the place."
            ]),
        QuizQuestion(id: "bc_09_q3", question: "A bank charges a $12 monthly maintenance fee unless you keep a $1,500 minimum balance. If you can't keep the minimum, what does the account cost you per year?",
            options: ["$12", "$60", "$144", "$0 — maintenance fees are refundable"],
            correctIndex: 2,
            explanation: "$12 × 12 months = $144 a year just to hold your own money — while the account likely pays you almost nothing in interest. Fee-free online banks and credit unions make this cost completely avoidable. Read the fee schedule before opening any account.",
            difficulty: .hard,
            optionExplanations: [
                "$12 is one month. The fee repeats every month you're under the minimum — twelve times a year.",
                "$60 would be five months of fees. This one bites all twelve: $12 × 12 = $144.",
                "Right — $12 × 12 = $144 a year just for holding your own money. Fee-free banks make that an entirely optional loss.",
                "Maintenance fees are not refundable — they're the bank's revenue, gone for good. The fix is choosing an account without them."
            ]),
    ]

    private static let bc10: [QuizQuestion] = [
        QuizQuestion(id: "bc_10_q1", question: "'Only 3 left in stock!' is an example of which marketing tactic?",
            options: ["Social proof", "Artificial scarcity", "Price anchoring", "A loyalty reward"],
            correctIndex: 1,
            explanation: "Artificial scarcity manufactures urgency so you buy before thinking. The panic you feel is engineered, not real — the warehouse usually has plenty. If a 'deal' requires you to decide in the next five minutes, that's your cue to walk away and decide tomorrow.",
            difficulty: .easy,
            optionExplanations: [
                "Social proof is 'thousands bought this' — borrowed crowds, not vanishing stock. 'Only 3 left' is manufactured shortage.",
                "Right — fake shortage creates real panic. The urgency you feel is the product; the warehouse is usually fine.",
                "Anchoring rigs your sense of price with a bigger number nearby. This trick rigs your sense of TIME — buy now or lose it forever.",
                "A loyalty reward gives you something for repeat business. This gives you nothing but a deadline and a racing pulse."
            ]),
        QuizQuestion(id: "bc_10_q2", question: "A store displays a $1,000 watch next to a $200 watch, making the $200 one feel like a bargain. What is this tactic?",
            options: ["Artificial scarcity", "Social proof", "Price anchoring", "A flash sale"],
            correctIndex: 2,
            explanation: "Anchoring: the first price you see becomes your reference point, so $200 feels cheap next to $1,000 — even if the $200 watch is overpriced. Defend yourself by deciding what something is worth to YOU before you look at the price tags around it.",
            difficulty: .medium,
            optionExplanations: [
                "Scarcity pressures you with time — 'almost gone.' This setup pressures you with comparison: the $1,000 watch exists to reframe the $200 one.",
                "Social proof leans on other people's choices. No crowd here — just a deliberately expensive neighbor making $200 look small.",
                "Right — the first big number becomes your reference point, and suddenly $200 'feels' cheap. Decide what it's worth to you BEFORE looking around it.",
                "A flash sale compresses time. This is pure price psychology — nothing is discounted; your sense of 'expensive' just got recalibrated."
            ]),
        QuizQuestion(id: "bc_10_q3", question: "What is a 'dark pattern' in app or website design?",
            options: ["A dark-mode color scheme", "Design intentionally engineered to extract money — pre-checked add-ons, fees revealed only at checkout, subscriptions that are easy to start but hard to cancel", "Any advertising banned by the FTC", "Ads that only run at night"],
            correctIndex: 1,
            explanation: "Dark patterns weaponize design against your wallet: the free trial that auto-renews behind a deliberately confusing cancellation flow is the classic. Each pattern has a name and a dollar value to the company. Recognizing them is the closest thing to immunity.",
            difficulty: .hard,
            optionExplanations: [
                "Dark mode is a color preference; dark patterns are a wallet strategy. The name is about intent, not aesthetics.",
                "Right — design engineered against you: pre-checked boxes, surprise checkout fees, cancellation mazes. Naming the pattern is most of the defense.",
                "Most dark patterns are legal (so far) — that's what makes them effective. They live in the gap between deceptive and merely 'clever.'",
                "Nothing to do with the clock. The 'dark' is the intent — design that quietly works for the company's revenue and against your judgment."
            ]),
    ]

    private static let bc11: [QuizQuestion] = [
        QuizQuestion(id: "bc_11_q1", question: "A stranger online is selling concert tickets and insists you pay with Venmo or Cash App before they send anything. What's the real situation?",
            options: ["It's fine — Venmo refunds scams just like a credit card does", "It's a classic scam setup — P2P payments are instant, irreversible cash", "It's safe as long as their profile looks real", "It's only risky if the tickets cost over $100"],
            correctIndex: 1,
            explanation: "P2P apps move money like handing over cash — no chargeback, no fraud department to claw it back. That's exactly why scammers demand them. Never pay a stranger ahead of goods; the refund-me-like-a-credit-card protection you're imagining only exists on actual credit cards.",
            difficulty: .easy,
            optionExplanations: [
                "That's the dangerous assumption the scam depends on. Venmo isn't a credit card — there's no chargeback, no fraud team clawing it back.",
                "Right — P2P payments are instant, irreversible cash. Scammers insist on them for exactly that reason: once sent, it's gone.",
                "Profiles are minutes of work to fake — photos, posts, mutual-looking friends. Realness of the profile proves nothing about the tickets.",
                "The amount changes how much you lose, not whether you lose it. A $40 scam and a $400 scam use identical mechanics."
            ]),
        QuizQuestion(id: "bc_11_q2", question: "You're selling AirPods online. The buyer sends a screenshot showing the payment 'pending' and says 'ship them and it'll clear.' What do you do?",
            options: ["Ship them — the screenshot proves they paid", "Wait — only money actually sitting in your in-app balance counts", "Ship them, but only after they confirm their address", "Send them $1 first to verify the account is real"],
            correctIndex: 1,
            explanation: "Screenshots are free to fake — it's one of the most common P2P scams. Real P2P payments land instantly; there is no legitimate 'pending until you ship.' The money in your actual balance, inside the app, is the only proof that counts. No balance, no deal.",
            difficulty: .medium,
            optionExplanations: [
                "Screenshots are the cheapest thing on earth to fake — that image took 30 seconds in an editor. Pixels aren't payment.",
                "Right — real P2P money lands in your balance instantly. There is no legitimate 'pending until you ship' — that line IS the scam.",
                "The address isn't the problem — the payment is. Confirming where to send free AirPods doesn't make the fake payment real.",
                "Sending money to 'verify' just hands a scammer $1 and confirms your account is live. Verification flows backwards: their money in YOUR balance is the only test."
            ]),
        QuizQuestion(id: "bc_11_q3", question: "A stranger 'accidentally' sends you $400 on Cash App and begs you to send it back. Why is sending it back the losing move?",
            options: ["It isn't — returning the money settles it fairly for everyone", "The 'accident' was funded by a stolen card; that payment gets reversed later, while the $400 you sent stays gone", "Accidental transfers legally become your money after 24 hours", "Sending money to an unverified account freezes yours"],
            correctIndex: 1,
            explanation: "This is the accidental-transfer scam: the 'oops' payment comes from a stolen card. When the real cardholder disputes it, the app claws back the $400 — but the $400 YOU sent was authorized, so it's gone for good. Never send it back yourself: report the payment in the app and let the platform reverse it.",
            difficulty: .hard,
            optionExplanations: [
                "It feels like basic decency — that's exactly the lever the scam pulls. The kind move is reporting it in-app, not refunding it yourself.",
                "Right — the 'oops' was paid with a stolen card. That payment gets reversed later; the money YOU sent was authorized and stays gone. You'd be out $400.",
                "No such rule exists — mistaken transfers don't ripen into your property. The real danger isn't keeping it; it's 'returning' it before the original payment reverses.",
                "Account freezes aren't the trap here. The trap is timing: their stolen-card payment reverses, your genuine payment doesn't."
            ]),
    ]

    // MARK: - Wall Street

    private static let ws01: [QuizQuestion] = [
        QuizQuestion(id: "ws_01_q1", question: "What do you actually own when you buy a stock?",
            options: ["A loan to the company", "A tiny ownership share of the company", "A guarantee of future profits", "A right to work at the company"],
            correctIndex: 1,
            explanation: "Stocks = ownership. Buy one share of Apple and you own a tiny fraction of Apple Inc. — its assets, earnings, and future. If Apple grows, your piece is worth more.",
            difficulty: .easy,
            optionExplanations: [
                "Lending is what BONDS are — you become a creditor. A stock makes you an owner: tiny, but real.",
                "Right — a share is a slice of the actual company: its assets, earnings, and future. The company grows, your slice grows with it.",
                "No guarantee comes with the certificate. Profits may come as growth or dividends — or not at all. Ownership means sharing the risk, too.",
                "Owning shares gets you zero job rights — shareholders and employees are completely different roles. You own a piece; you don't work there."
            ]),
        QuizQuestion(id: "ws_01_q2", question: "The S&P 500 has averaged about what annual return since 1957?",
            options: ["3%", "7–10%", "15–20%", "25%"],
            correctIndex: 1,
            explanation: "The S&P 500's long-run average is roughly 10% nominal (about 7% after inflation). This is why long-term stock investing beats savings accounts, bonds, and most alternatives.",
            difficulty: .medium,
            optionExplanations: [
                "3% is closer to what bonds or a good savings account pay. Stocks have rewarded the extra risk with roughly triple that over the long run.",
                "Right — about 10% nominal, roughly 7% after inflation, averaged across decades. That average includes crashes — patience is the price of the return.",
                "15–20% per year sustained would make everyone a billionaire on autopilot. Individual great years hit that; the long-run AVERAGE is 7–10%.",
                "25% a year is hedge-fund-legend territory, not a market average. Even the best investors in history averaged around 20%. The index does 7–10%."
            ]),
        QuizQuestion(id: "ws_01_q3", question: "What's the difference between a stock's price and its intrinsic value?",
            options: ["They are always equal", "Price is what you pay; intrinsic value is what the business is actually worth", "Intrinsic value is set by the government", "Price is always higher than intrinsic value"],
            correctIndex: 1,
            explanation: "Price is market sentiment — what buyers and sellers agree on today. Intrinsic value is what the business is fundamentally worth based on earnings, assets, and growth. Great investors buy when price < intrinsic value.",
            difficulty: .hard,
            optionExplanations: [
                "If they were always equal, bargains and bubbles couldn't exist. The gap between price and value is where all of investing happens.",
                "Right — price is today's mood; intrinsic value is the business's actual worth. Buying when price sits below value is the core of value investing.",
                "No one sets intrinsic value — not the government, not the exchange. It's an estimate built from earnings, assets, and growth prospects.",
                "Markets overshoot in BOTH directions — panics drag prices below value, manias push them above. Neither side is permanent."
            ]),
    ]

    private static let ws02: [QuizQuestion] = [
        QuizQuestion(id: "ws_02_q1", question: "What primarily determines a stock's price in the market?",
            options: ["The government sets prices nightly", "Supply and demand — how many buyers vs sellers", "The company decides its own price", "The price never changes after IPO"],
            correctIndex: 1,
            explanation: "Stock prices are set by supply and demand in real time. Good news = more buyers = price up. Bad news = more sellers = price down. The market is a continuous auction.",
            difficulty: .easy,
            optionExplanations: [
                "No government sets stock prices — markets would have nothing to do. Prices come from the live auction between buyers and sellers.",
                "Right — more eager buyers than sellers pushes price up; the reverse pushes it down. The market is a nonstop auction, repricing every second.",
                "Companies set their IPO price once — after that, the market owns the number. Apple can't decree its own share price.",
                "Prices move every trading second after IPO — that's the whole spectacle. A frozen price would mean no one was trading at all."
            ]),
        QuizQuestion(id: "ws_02_q2", question: "It's 7 PM and you place a market order to buy a stock. What actually happens?",
            options: ["It executes instantly at the price you saw", "It waits for the 9:30 AM ET open — and may fill at a noticeably different price", "It's automatically cancelled at midnight", "It routes to overseas markets at the same price"],
            correctIndex: 1,
            explanation: "US markets trade 9:30 AM–4:00 PM ET. An overnight market order fills at the next open, where news can gap the price away from what you saw. After-hours trading exists but is thin — one reason limit orders beat market orders outside market hours.",
            difficulty: .medium,
            optionExplanations: [
                "Markets are closed at 7 PM — nothing executes instantly. Your order sits in line for the 9:30 AM open, whatever price that brings.",
                "Right — it queues for the open, and overnight news can gap the price far from what you saw. That's why limit orders beat market orders after hours.",
                "Orders don't expire at midnight — an open market order waits for the bell. The risk isn't cancellation; it's filling at a surprise price.",
                "Your US stock order doesn't tour foreign exchanges. It waits for the US open — and the open price owes nothing to last night's quote."
            ]),
        QuizQuestion(id: "ws_02_q3", question: "A company reports earnings that beat expectations by 20%, but the stock drops 5%. What likely happened?",
            options: ["The earnings were fake", "The strong results were already 'priced in' and investors expected even more", "The market made an error", "The company must have done something illegal"],
            correctIndex: 1,
            explanation: "Markets are forward-looking. If everyone already expected great earnings, the price already reflected that. When even great news disappoints vs expectations, stocks fall — called 'buy the rumor, sell the news.'",
            difficulty: .hard,
            optionExplanations: [
                "Fake earnings is the rare, dramatic explanation. The boring, common one: everyone expected great numbers, so great numbers changed nothing.",
                "Right — markets price the FUTURE, so known good news is already in the price. Beating estimates by less than the whisper number still disappoints.",
                "The market isn't making an error — it's recalibrating expectations. The price reflected hope; the report just told it exactly how much was justified.",
                "Nothing illegal needed — this happens constantly. 'Buy the rumor, sell the news' is normal market behavior, not a crime scene."
            ]),
    ]

    private static let ws03: [QuizQuestion] = [
        QuizQuestion(id: "ws_03_q1", question: "An index fund tracks a market index. What does the S&P 500 index represent?",
            options: ["500 random companies", "500 of the largest US companies by market cap", "500 tech companies only", "The 500 cheapest stocks"],
            correctIndex: 1,
            explanation: "The S&P 500 includes 500 of the largest US publicly traded companies — Apple, Microsoft, Amazon, and 497 others. One index fund buys you a tiny piece of all of them.",
            difficulty: .easy,
            optionExplanations: [
                "Nothing random about it — a committee selects large, profitable US companies. It's a curated list of giants, not a lottery.",
                "Right — 500 of the largest US companies across every industry. One fund, one purchase, and you own a sliver of all of them.",
                "Tech is the biggest slice but far from the whole pie — healthcare, banks, energy, and retail are all in there. Tech-only is what the Nasdaq-100 leans toward.",
                "Cheapest isn't a criterion at all — if anything it's the opposite: these are America's most valuable companies by market cap."
            ]),
        QuizQuestion(id: "ws_03_q2", question: "Over 15 years, roughly what % of actively managed funds fail to beat an S&P 500 index fund?",
            options: ["About 20%", "About 50%", "About 75%", "About 92%"],
            correctIndex: 3,
            explanation: "Per SPIVA research, ~92% of active funds underperform the S&P 500 over 15 years after fees. Index funds win because of lower costs and because it's extremely hard to consistently beat the market.",
            difficulty: .medium,
            optionExplanations: [
                "Flip it — 20% is closer to the share that occasionally WINS over short stretches. Give it 15 years and the failure rate climbs past 90%.",
                "A coin flip would be 50% — active managers do worse than chance after fees over time. The 15-year number is about 92%.",
                "75% is the right direction but still too kind. Stretch the window to 15 years and roughly 92% of active funds trail the index.",
                "Right — about 92% lose to the index over 15 years, per SPIVA. The pros' fees and trading costs eat whatever edge they have. That's the case for indexing."
            ]),
        QuizQuestion(id: "ws_03_q3", question: "Vanguard's VFIAX charges 0.04% annual expense ratio. An active fund charges 1%. On $10,000 over 30 years at 7% growth, roughly how much more do you keep with VFIAX?",
            options: ["About $100", "About $1,000", "About $20,000", "About $50,000"],
            correctIndex: 2,
            explanation: "A 1% fee drag on $10k over 30 years costs roughly $20,000+ in lost compounding. The 0.04% vs 1% difference sounds small but compounds to a massive gap. Expense ratios matter enormously long-term.",
            difficulty: .hard,
            optionExplanations: [
                "$100 is roughly the fee difference in YEAR ONE. Fees don't just add up — they compound against you for 30 years.",
                "$1,000 still treats fees as a flat charge. The real damage is compounding: every fee dollar also forfeits its future growth.",
                "Right — about $20,000 lost to a 'tiny' 1% fee on $10k over 30 years. Fees cut your compounding rate, and compounding never forgets.",
                "$50,000 overshoots — the whole portfolio only grows to about $76k fee-free. The right answer is still shocking enough: roughly $20,000."
            ]),
    ]

    private static let ws04: [QuizQuestion] = [
        QuizQuestion(id: "ws_04_q1", question: "You invest $500 at 8% and never add another cent. About how long until it doubles to $1,000?",
            options: ["About 4 years", "About 9 years", "About 16 years", "About 25 years"],
            correctIndex: 1,
            explanation: "Rule of 72: divide 72 by the return rate to estimate doubling time. 72 ÷ 8 ≈ 9 years. At 10% it's ~7 years; in a 1% savings account it's 72 years. The fastest mental math in investing.",
            difficulty: .easy,
            optionExplanations: [
                "Four years would need an 18% return — nearly double the market's best long-run averages. At 8%, use the Rule of 72: 72 ÷ 8 = 9.",
                "Right — Rule of 72: 72 ÷ 8 ≈ 9 years to double. The fastest mental math in investing, and it works at any rate.",
                "16 years at 8% gets you well past $1,500 — more than one double. The Rule of 72 says one doubling needs only 72 ÷ 8 ≈ 9 years.",
                "25 years at 8% would turn $500 into about $3,400 — way past doubling. 72 ÷ 8 = 9 years for the first double."
            ]),
        QuizQuestion(id: "ws_04_q2", question: "$100/month invested at 7% from age 18 to 65 vs starting at 30. How much more does starting at 18 produce?",
            options: ["About $60,000 more", "About $120,000 more", "About $260,000 more", "Identical — same total invested"],
            correctIndex: 2,
            explanation: "Starting at 18 grows to roughly $440,000; starting at 30 reaches about $180,000. That's ~$260,000 more just from starting 12 years earlier — even though you invest the same amount per month. Time is the most powerful variable.",
            difficulty: .medium,
            optionExplanations: [
                "If returns merely added up, the gap would be small like this. But compounding multiplies — those 12 early years are worth about $260,000.",
                "$120,000 is still thinking linearly. The 12 extra years don't add growth, they multiply it: the real gap is about $260,000.",
                "Right — roughly $440k vs $180k. The 18-year-old's extra $14,400 of contributions buys about $260,000 of outcome. Early dollars are the heavyweights.",
                "Same monthly amount, wildly different totals — that's the point. Each dollar invested at 18 compounds for up to 47 years; at 30, only 35. Time does the work."
            ]),
        QuizQuestion(id: "ws_04_q3", question: "What's the difference between simple interest and compound interest?",
            options: ["Simple interest earns more over time", "Compound interest earns returns on your previous returns; simple interest only earns on the principal", "They are identical over long periods", "Compound interest is only available through banks"],
            correctIndex: 1,
            explanation: "Simple interest: $1,000 × 7% = $70/year, always on the original $1,000. Compound: Year 1 = $70, Year 2 = 7% of $1,070 = $74.90, etc. The difference explodes exponentially over decades.",
            difficulty: .hard,
            optionExplanations: [
                "Backwards — simple interest is the slow lane. It pays only on the original principal forever, while compound interest snowballs.",
                "Right — compound interest pays you on your principal AND your past interest. Year by year the base grows, and growth on growth goes exponential.",
                "They start nearly identical and then diverge massively — long periods are exactly where compounding runs away from simple interest.",
                "Compounding isn't a bank product — it's math. Any reinvested return compounds: stocks, index funds, retirement accounts, even reinvested dividends."
            ]),
    ]

    private static let ws05: [QuizQuestion] = [
        QuizQuestion(id: "ws_05_q1", question: "What's the key tax advantage of a Roth IRA?",
            options: ["Contributions are tax-deductible now", "All growth and qualified withdrawals are completely tax-free", "You pay no taxes on contributions or withdrawals", "The government matches your contributions"],
            correctIndex: 1,
            explanation: "Roth IRA: you contribute after-tax money, it grows tax-free, and qualified withdrawals in retirement are tax-free. The government never taxes those gains again. That's the superpower.",
            difficulty: .easy,
            optionExplanations: [
                "That's the TRADITIONAL IRA's perk — deduct now, pay taxes later. Roth flips it: pay tax now, never again.",
                "Right — after-tax money goes in, then decades of growth come out completely tax-free in retirement. The IRS never touches those gains again.",
                "Too good to be true — no account skips taxes entirely. Roth contributions ARE taxed (now); it's the growth and withdrawals that go free.",
                "No government match exists — you're thinking of an EMPLOYER 401k match. The Roth's gift is tax-free growth, not free deposits."
            ]),
        QuizQuestion(id: "ws_05_q2", question: "Which statement about Roth IRA contribution limits is true?",
            options: ["There is no limit — contribute as much as you want", "There's an annual limit (recently around $7,000–$7,500), and you can never contribute more than your earned income", "The limit is over $20,000, like a 401k", "Only people over 21 can contribute"],
            correctIndex: 1,
            explanation: "The IRS caps IRA contributions each year — recently around $7,000–$7,500, adjusted for inflation (check IRS.gov for this year's number). And your contribution can never exceed your earned income: earn $3,000 from a summer job, and $3,000 is your personal max.",
            difficulty: .medium,
            optionExplanations: [
                "Unlimited contributions would make the Roth a billionaire's tax dodge — which is exactly why the IRS caps it every year.",
                "Right — there's an annual cap (around $7,000–$7,500, inflation-adjusted), and earned income is a second ceiling: earn $3,000, contribute at most $3,000.",
                "The $20,000+ limit belongs to the 401k. IRAs run on a much smaller annual cap — recently around $7,000.",
                "No age-21 rule — any age works with EARNED income. A 15-year-old with a W-2 job can fund a custodial Roth IRA."
            ]),
        QuizQuestion(id: "ws_05_q3", question: "You contribute $7,000/year to a Roth IRA from age 18 to 28 (10 years = $70k invested), then stop. Your friend starts at 28 and contributes $7,000/year until 65. Who likely has more at 65?",
            options: ["Your friend — they invested much more total", "You — the 10 years of early compounding wins", "They're equal", "Depends on the market"],
            correctIndex: 1,
            explanation: "This is the power of compound interest. At a ~10% average return, your early $70k grows to roughly $3.8M by 65, while your friend's $259k invested over 37 years reaches roughly $2.3M. At lower returns the gap narrows, but starting a decade earlier is an enormous head start.",
            difficulty: .hard,
            optionExplanations: [
                "More money in, yes — $259k vs your $70k. But your dollars each compound for up to 47 years, and that head start outruns 27 extra years of deposits.",
                "Right — your early $70k can outgrow their $259k because compounding rewards time more than amount. The first decade of investing is the most valuable one you'll ever get.",
                "Not even close to equal at higher returns — the early starter can finish a million-plus ahead. Equal-ish contributions don't mean equal outcomes; timing is a multiplier.",
                "Returns affect the SIZE of the gap, not its direction — at typical long-run returns the early starter wins clearly. Only at very low returns does the race tighten."
            ]),
    ]

    private static let ws06: [QuizQuestion] = [
        QuizQuestion(id: "ws_06_q1", question: "What is an employer 401k match?",
            options: ["Your employer invests in stocks on your behalf", "Your employer adds free money to your 401k when you contribute", "A bonus that's only paid out when you retire", "A loan from your employer repaid from future paychecks"],
            correctIndex: 1,
            explanation: "Employer match = free money. If your employer matches 3% and you contribute 3%, they add another 3% for free. That's an instant 100% return on that portion. Never leave the match unclaimed.",
            difficulty: .easy,
            optionExplanations: [
                "They're not picking stocks for you — you still choose the investments. The match is simpler: contribute, and they add money on top.",
                "Right — free money, conditional only on you contributing. Match 3% and contribute 3%, and you've doubled that slice of savings instantly.",
                "Not a retirement-day bonus — the match lands in your account with every paycheck and starts compounding immediately.",
                "Nothing to repay — a match is compensation, not a loan. The only catch is vesting: leave too early and unvested match money stays behind."
            ]),
        QuizQuestion(id: "ws_06_q2", question: "Traditional 401k vs Roth 401k: what's the key difference?",
            options: ["Traditional has higher contribution limits", "Traditional: pre-tax now, taxed on withdrawal. Roth 401k: post-tax now, tax-free withdrawal", "Roth 401k has no contribution limit", "They are identical products"],
            correctIndex: 1,
            explanation: "Traditional 401k reduces your taxable income now (good if you're in a high bracket). Roth 401k is post-tax but tax-free in retirement. Young people in low brackets often benefit more from Roth.",
            difficulty: .medium,
            optionExplanations: [
                "Limits are identical — both share the same annual 401k cap. The difference is purely WHEN the tax bill arrives.",
                "Right — Traditional defers the tax (break now, bill later); Roth prepays it (bill now, tax-free later). Young, low-bracket earners often come out ahead with Roth.",
                "Roth 401k follows the same contribution limit as Traditional. Don't confuse it with the Roth IRA's separate, smaller cap either.",
                "Identical until tax day — then completely different. One was taxed going in, the other gets taxed coming out. Decades of growth ride on that difference."
            ]),
        QuizQuestion(id: "ws_06_q3", question: "Your salary is $60k and your employer matches 50% of your 401k contributions up to 6% of salary. What's the maximum FREE money from your employer per year?",
            options: ["$1,800", "$3,600", "$3,000", "$1,380"],
            correctIndex: 0,
            explanation: "6% of $60k = $3,600 from you. Employer matches 50% of that = $1,800 free. To get the full match you contribute $3,600. The $1,800 employer contribution is a guaranteed 50% instant return.",
            difficulty: .hard,
            optionExplanations: [
                "Right — you put in 6% of $60k ($3,600), and the employer adds 50% of that: $1,800. A guaranteed 50% return just for participating.",
                "$3,600 is YOUR contribution — the full 6%. The employer matches half of it: $1,800 in free money.",
                "$3,000 is 5% of salary — not a number in this formula. The match is 50% × $3,600 = $1,800.",
                "$1,380 looks like a tax-style calculation, but no — it's simpler: half of your $3,600 contribution is $1,800."
            ]),
    ]

    private static let ws07: [QuizQuestion] = [
        QuizQuestion(id: "ws_07_q1", question: "What's a key practical difference between an ETF and a mutual fund?",
            options: ["ETFs can only hold tech stocks", "ETFs trade on exchanges throughout the day like stocks; mutual funds trade once daily at market close", "Mutual funds are always cheaper", "ETFs require a $10,000 minimum"],
            correctIndex: 1,
            explanation: "ETFs trade intraday on exchanges, so you can buy/sell any time markets are open — just like a stock. Mutual funds price once at end of day. For long-term investors, this difference usually doesn't matter much.",
            difficulty: .easy,
            optionExplanations: [
                "ETFs hold anything an index or manager defines — bonds, energy, the whole market. Tech-only is one flavor, not the definition.",
                "Right — ETFs trade live all day like stocks; mutual funds settle once at the close. For buy-and-hold investors, the difference rarely matters.",
                "Sometimes, but not reliably — plenty of index mutual funds are dirt cheap and plenty of ETFs aren't. Compare expense ratios, not categories.",
                "No five-figure gatekeeping — one share (or a fraction of one) gets you in. Minimums are actually more common on MUTUAL funds."
            ]),
        QuizQuestion(id: "ws_07_q2", question: "SPY (S&P 500 ETF) has a 0.0945% expense ratio. An active mutual fund has 0.80%. On $50,000 over 20 years at 7%, roughly how much is lost to fees in the active fund?",
            options: ["About $1,000", "About $7,000", "About $24,000", "About $5,000"],
            correctIndex: 2,
            explanation: "The trap answer is $7,000 (0.7% × $50k × 20 years) — that ignores compounding, which is the whole point. Fees cut your growth rate: $50k at ~6.91% net grows to ~$190k, at 6.20% net only ~$166k. The gap is roughly $24,000 — more than triple the naive estimate. Tiny percentages, huge compounded cost.",
            difficulty: .medium,
            optionExplanations: [
                "$1,000 wouldn't even cover the fee difference's first few years on $50k. Compounded over 20, the drag reaches about $24,000.",
                "$7,000 is the trap — 0.7% × $50k × 20 years, calculated flat. But fees compound: each fee dollar also loses all its future growth. Real cost: ~$24,000.",
                "Right — about $24,000, more than triple the naive flat estimate. Fees don't subtract from your money; they subtract from your growth RATE.",
                "$5,000 still treats the fee as a simple subtraction. The compounding math lands near $24,000 — small percentages, decades, big number."
            ]),
        QuizQuestion(id: "ws_07_q3", question: "What is a 'load fee' on a mutual fund?",
            options: ["A fee for large purchases", "A sales commission paid when buying (front-end load) or selling (back-end load) shares", "A penalty for early withdrawal", "A tax on dividends"],
            correctIndex: 1,
            explanation: "Load fees are sales commissions — front-end loads are charged when you buy (e.g., 5% off the top), back-end loads when you sell. No-load funds charge neither. Always choose no-load index funds when possible.",
            difficulty: .hard,
            optionExplanations: [
                "Loads hit purchases of every size — they're sales commissions, not big-spender surcharges. The cut comes out whether you invest $100 or $100,000.",
                "Right — it's a sales commission: front-end loads skim when you buy, back-end loads when you sell. No-load index funds skip both.",
                "Early-withdrawal penalties are a retirement-account concept. A load is charged for the TRANSACTION itself — it's how the fund pays its salespeople.",
                "Dividend taxes go to the IRS; loads go to whoever sold you the fund. Different pockets, both avoidable — buy no-load funds."
            ]),
    ]

    private static let ws08: [QuizQuestion] = [
        QuizQuestion(id: "ws_08_q1", question: "Dollar cost averaging means:",
            options: ["Investing all your money at once when prices are low", "Investing a fixed amount regularly regardless of market price", "Tracking the average price of the dollar", "Waiting for the perfect time to invest"],
            correctIndex: 1,
            explanation: "DCA = investing the same amount (e.g., $200/month) on a schedule no matter what. When prices are low you buy more shares; when high, fewer. Over time this lowers your average cost per share.",
            difficulty: .easy,
            optionExplanations: [
                "Going all-in at the 'low' assumes you can spot the low — nobody reliably can. DCA is the opposite: fixed amount, fixed schedule, no predictions.",
                "Right — same amount, every interval, regardless of price. Low prices buy you more shares, high prices fewer, and your average cost smooths out.",
                "Nothing to do with currency tracking — the 'dollar' is just your fixed contribution. It's a schedule for buying investments, not a forex strategy.",
                "Waiting for the perfect moment is market timing — the exact disease DCA cures. The point is investing on schedule precisely because timing fails."
            ]),
        QuizQuestion(id: "ws_08_q2", question: "Why do financial experts recommend DCA over trying to time the market?",
            options: ["DCA always beats lump sum investing", "Even professionals consistently fail to time the market; DCA removes that pressure", "DCA is required by law for retirement accounts", "DCA earns higher guaranteed returns"],
            correctIndex: 1,
            explanation: "Research shows even professional fund managers can't reliably time the market. Missing the 10 best market days per decade can cut returns nearly in half. DCA keeps you invested consistently.",
            difficulty: .medium,
            optionExplanations: [
                "It usually doesn't beat lump sum, actually — that's not the argument. DCA wins on discipline and psychology, not raw returns.",
                "Right — even professionals fail at timing, and missing just the 10 best days a decade can nearly halve returns. DCA keeps you invested without a crystal ball.",
                "No law requires DCA anywhere. It happens to be how 401k paycheck contributions work, but that's payroll convenience, not regulation.",
                "Nothing about DCA is guaranteed — it still rides the market. The promise is behavioral: no agonizing over entry points, no sitting in cash forever."
            ]),
        QuizQuestion(id: "ws_08_q3", question: "Lump sum investing vs DCA: historically, which strategy typically outperforms over long periods?",
            options: ["DCA always wins", "Lump sum wins about two-thirds of the time historically", "They're always equal", "DCA wins in bull markets; lump sum in bear markets"],
            correctIndex: 1,
            explanation: "Vanguard's research shows lump sum investing beats DCA about two-thirds of the time across historical periods — because more money is invested sooner and markets trend up over time. But DCA wins on risk-adjusted returns and psychological comfort for most investors.",
            difficulty: .hard,
            optionExplanations: [
                "DCA's edge is comfort, not performance — historically it loses to lump sum most of the time. 'Always wins' isn't true of any strategy.",
                "Right — about two-thirds of the time lump sum wins, per Vanguard, because money invested sooner compounds longer in a market that mostly rises.",
                "They can't be equal — they hold different amounts of stock at different times. Historically that difference favors lump sum roughly 2 times out of 3.",
                "A tidy theory, but markets aren't labeled bull or bear in advance — and the historical tally isn't conditional: lump sum wins about two-thirds overall."
            ]),
    ]

    private static let ws09: [QuizQuestion] = [
        QuizQuestion(id: "ws_09_q1", question: "What is the fundamental relationship between risk and return in investing?",
            options: ["Lower risk always produces higher returns", "Higher potential returns typically come with higher risk", "Risk and return are unrelated", "Government bonds are the highest return investment"],
            correctIndex: 1,
            explanation: "Risk and return are directly linked — it's the core tradeoff in investing. Higher potential return = higher potential loss. Anyone promising high returns with zero risk is lying.",
            difficulty: .easy,
            optionExplanations: [
                "If low risk paid more, everyone would crowd in until it didn't. Markets price risk — safety costs you return.",
                "Right — higher potential return is compensation for accepting bigger possible losses. It's the core trade-off; nobody pays you extra for taking no risk.",
                "They're tightly linked — that link is practically the first law of investing. Returns are the payment for bearing risk.",
                "Government bonds are nearly the LOWEST returning major asset — that's the price of their safety. The highest returns live where the risk does."
            ]),
        QuizQuestion(id: "ws_09_q2", question: "Why can a 17-year-old afford to take more investment risk than a 60-year-old?",
            options: ["Teens have more money to invest", "A teen has 40+ years to recover from market downturns; a 60-year-old may need the money in 5 years", "Teens pay lower taxes on investments", "There's no difference — risk tolerance is personal only"],
            correctIndex: 1,
            explanation: "Time horizon is everything. A market crash hurts less when you have decades to recover. A 60-year-old who needs money in 5 years can't wait for a recovery. Time diversifies risk.",
            difficulty: .medium,
            optionExplanations: [
                "Most teens have LESS money — and it doesn't matter. The advantage is time: decades for compounding to repair any crash.",
                "Right — time horizon is the whole story. A crash at 17 is a buying opportunity with 40 years of recovery ahead; a crash at 60 can wreck retirement plans.",
                "Tax rates don't depend on being a teen — and they're not the reason. The edge is having decades to ride out downturns.",
                "Personality matters, but it's not the only input — time horizon is objective. Five years to recover versus forty changes the math for anyone."
            ]),
        QuizQuestion(id: "ws_09_q3", question: "Fund A returned 10% with stomach-churning swings. Fund B returned 9% with far smaller ones. Which was the better risk-adjusted investment?",
            options: ["Fund A — final return is all that matters", "Fund B — nearly the same return for far less risk taken", "Neither — risk-adjusted performance can't be measured", "Fund A — high volatility means higher future returns"],
            correctIndex: 1,
            explanation: "This is what the Sharpe ratio measures: excess return per unit of volatility. Fund B delivered almost the same growth while risking much less — the mark of a better investment. Chasing raw returns while ignoring the risk taken is how portfolios blow up.",
            difficulty: .hard,
            optionExplanations: [
                "Final return ignores the ride — and the ride is where investors panic-sell and lock in losses. Return per unit of risk is the fairer scoreboard.",
                "Right — nearly identical return for far less volatility is simply better investing. That's what the Sharpe ratio formalizes: excess return per unit of risk.",
                "It absolutely can be measured — the Sharpe ratio does exactly this, and it's standard across the industry.",
                "Volatility is not a promise of future returns — it's just risk you already endured. Paying more risk for the same return is a bad trade in any market."
            ]),
    ]

    private static let ws10: [QuizQuestion] = [
        QuizQuestion(id: "ws_10_q1", question: "You want to start investing but you've never placed a trade in your life. What's the smartest zero-cost first step?",
            options: ["Start with $50 real money — stakes make you learn faster", "Paper trade — practice with simulated money until your strategy survives a few weeks", "Watch finance influencers until you feel confident", "Wait until you've saved enough to start big"],
            correctIndex: 1,
            explanation: "Paper trading gives you real market movements with zero real losses. Your early mistakes — everyone makes them — cost nothing. Pros test every new strategy on paper first, and 'confidence from watching videos' is not a strategy.",
            difficulty: .easy,
            optionExplanations: [
                "Stakes do sharpen attention — and they also fund expensive rookie mistakes. Get the mistakes out free first; real money comes after the strategy survives.",
                "Right — paper trading is real markets, fake money. Every beginner blunder happens at a cost of exactly zero, and pros test new strategies this way too.",
                "Watching builds vocabulary, not skill — and influencer confidence is not your competence. You learn markets by making decisions, even simulated ones.",
                "Waiting to 'start big' just delays the learning — and starting big with no experience is the most expensive way to learn. Practice costs nothing; start now, on paper."
            ]),
        QuizQuestion(id: "ws_10_q2", question: "Most new investors beat the market in paper trading but underperform with real money. Why?",
            options: ["Paper trading uses different prices", "Real money triggers emotional decisions — fear and greed override logic", "Paper trading is rigged to make people feel confident", "Real money earns better returns"],
            correctIndex: 1,
            explanation: "Emotions are the investor's biggest enemy. Paper trading has no fear of losing real money. With real stakes, people panic-sell at bottoms and chase tops — classic behavioral finance traps.",
            difficulty: .medium,
            optionExplanations: [
                "Paper platforms mirror real market prices — the data is the same. What's missing is the fear, and fear turns out to be the variable that matters.",
                "Right — real losses trigger panic-selling at bottoms and greedy chasing at tops. The market didn't change; the stakes did. Emotions are the gap between paper and reality.",
                "Paper trading isn't rigged — it's the same market. The overconfidence comes from inside: it's easy to be disciplined when nothing hurts.",
                "Money doesn't earn more by being real — returns don't know who owns them. Real money typically earns LESS because emotions sabotage the strategy."
            ]),
        QuizQuestion(id: "ws_10_q3", question: "What does a diversified paper portfolio typically include?",
            options: ["All the same industry stocks", "A mix of asset classes — stocks across sectors, bonds, possibly REITs", "Only the top 5 performing stocks", "Crypto only"],
            correctIndex: 1,
            explanation: "Diversification spreads risk. A smart portfolio holds different sectors (tech, healthcare, consumer), asset types (stocks, bonds), and sizes (large-cap, small-cap). When one falls, others may hold steady.",
            difficulty: .hard,
            optionExplanations: [
                "Same-industry stocks rise and fall together — when the sector sneezes, the whole portfolio catches it. That's concentration wearing a costume.",
                "Right — different sectors, different asset classes, different sizes. When one piece falls, others can hold the line — that's the entire job of diversification.",
                "Yesterday's top 5 is a momentum bet, not a portfolio. Winners rotate constantly, and chasing them is one of the oldest ways to underperform.",
                "All-crypto is the opposite of diversified — one asset class, maximum volatility, everything correlated. Fine as a tiny slice; fatal as the whole plan."
            ]),
    ]

    private static let ws11: [QuizQuestion] = [
        QuizQuestion(id: "ws_11_q1", question: "When you buy a bond, what are you actually doing?",
            options: ["Buying ownership in a company", "Lending money to a government or company in exchange for regular interest payments", "Betting on interest rate movements", "Buying a type of insurance"],
            correctIndex: 1,
            explanation: "A bond is a loan FROM you. You lend $1,000, collect interest payments along the way, and get your $1,000 back at maturity. Stocks make you an owner; bonds make you a lender. Lenders take less risk and earn lower — but steadier — returns.",
            difficulty: .easy,
            optionExplanations: [
                "Ownership is the stock side of the street. A bond makes you the LENDER — you hand over money and collect interest, no ownership involved.",
                "Right — you're the bank: lend the money, collect interest, get the principal back at maturity. Less upside than stocks, far steadier ride.",
                "Rate speculation is a trading strategy, not the instrument itself. At its core a bond is just a loan with a schedule.",
                "Insurance pays when bad things happen; bonds pay on a calendar. The only resemblance is that both feel boring — which, for bonds, is the point."
            ]),
        QuizQuestion(id: "ws_11_q2", question: "Interest rates rise sharply. What happens to the price of bonds people already own?",
            options: ["They rise too", "They fall — bond prices and interest rates move in opposite directions", "Nothing changes", "The government refunds the difference"],
            correctIndex: 1,
            explanation: "If new bonds pay 5% and your old bond pays 3%, nobody will buy yours at full price — its price drops until its yield is competitive. This inverse relationship is the core mechanic of bond markets, and it's why bond funds lost money when rates spiked in 2022.",
            difficulty: .medium,
            optionExplanations: [
                "Intuitive but inverted. New bonds paying 5% make your old 3% bond look stale — its price must DROP to compete.",
                "Right — rates and bond prices are a seesaw. When new bonds pay more, existing lower-rate bonds sell at a discount. It's why bond funds fell hard in 2022.",
                "Existing bonds can't ignore the new competition — nobody pays full price for 3% when 5% is on the shelf. The market reprices them immediately.",
                "No refunds in bond markets — the government doesn't compensate holders when rates move. The adjustment happens in the bond's price, at your expense."
            ]),
        QuizQuestion(id: "ws_11_q3", question: "What does a bond's credit rating (AAA down to D) measure?",
            options: ["How long until the bond matures", "The risk that the issuer defaults and fails to pay you back", "The bond's interest rate", "How easily the bond can be sold"],
            correctIndex: 1,
            explanation: "Rating agencies grade default risk. US Treasuries sit at the top — backed by the US government. 'High-yield' (junk) bonds pay more interest precisely because the issuer might not pay you back. Higher yield is compensation for risk, never free money.",
            difficulty: .hard,
            optionExplanations: [
                "Time to maturity is printed on the bond itself — no agency needed. Ratings answer a scarier question: will you get paid back at all?",
                "Right — ratings grade default risk, AAA (safest) down to D (already defaulted). Junk bonds pay more interest precisely because repayment is less certain.",
                "The interest rate is set when the bond is issued — the rating helps DETERMINE it, but it measures something else: the odds the issuer pays you back.",
                "Ease of selling is liquidity — a real concern, different measurement. Ratings are about the issuer's ability to honor the debt."
            ]),
    ]

    // MARK: - Tax Town

    private static let tt01: [QuizQuestion] = [
        QuizQuestion(id: "tt_01_q1", question: "You get a raise that bumps you into the 22% bracket. A coworker warns: 'Careful — now ALL your income gets taxed at 22%. You might take home less!' Are they right?",
            options: ["Yes — crossing a bracket can shrink your take-home pay", "No — only the dollars ABOVE the threshold are taxed at 22%; a raise never lowers your take-home", "Yes, unless you file a special exemption", "No — raises are tax-free for the first year"],
            correctIndex: 1,
            explanation: "The most common tax myth in America. US brackets are marginal: 10% on the first slice, 12% on the next, 22% only on the top slice. A raise can never reduce your after-tax pay — never turn down money to 'stay in a lower bracket.'",
            difficulty: .easy,
            optionExplanations: [
                "This is the myth in action. Brackets are marginal — only dollars above the line get the new rate. No raise can shrink your take-home pay.",
                "Right — only the slice ABOVE the threshold is taxed at 22%; everything below keeps its lower rates. Never turn down a raise to 'stay in a lower bracket.'",
                "No exemption needed because there's no problem to exempt — marginal brackets already guarantee a raise always increases take-home pay.",
                "Raises are taxed like all wages, first year included. The good news is better: brackets are marginal, so the raise nets you more money regardless."
            ]),
        QuizQuestion(id: "tt_01_q2", question: "What is the difference between your marginal tax rate and your effective tax rate?",
            options: ["They are always the same", "Marginal rate = the rate on your last dollar earned. Effective rate = your actual average % paid on all income", "Effective rate is always higher", "Marginal rate only applies to investment income"],
            correctIndex: 1,
            explanation: "If you earn $50k, you don't pay 22% on all $50k. You pay 10% on the first slice, 12% on the next, and 22% only on the top slice — the exact thresholds adjust for inflation every year. Your effective rate is much lower than your marginal bracket.",
            difficulty: .medium,
            optionExplanations: [
                "They only match for income entirely inside the bottom bracket. For everyone else, the effective rate sits well below the marginal one.",
                "Right — marginal is the rate on your LAST dollar; effective is the average across ALL your dollars. A 22%-bracket earner usually pays an effective rate in the low teens.",
                "Backwards — effective is always LOWER (or equal), because your first slices of income are taxed at the gentler lower-bracket rates.",
                "Marginal rates apply to ordinary income of all kinds. Investment income has its own rules, but that's a different distinction entirely."
            ]),
        QuizQuestion(id: "tt_01_q3", question: "Federal taxes fund national programs. Which of these is primarily funded by federal income tax?",
            options: ["Local garbage collection", "Social Security, Medicare, military, and federal debt interest", "State roads and bridges", "Your city's police department"],
            correctIndex: 1,
            explanation: "Federal income tax funds national programs: Social Security, Medicare/Medicaid, national defense, and federal debt. State/local taxes fund roads, police, schools. Understanding this helps you see where your money goes.",
            difficulty: .hard,
            optionExplanations: [
                "Garbage trucks run on LOCAL taxes — property and city taxes. Federal income tax operates at national scale.",
                "Right — Social Security, Medicare, the military, and interest on the national debt eat most of the federal budget. That's where your Box 2 money goes.",
                "State roads come from state budgets — gas taxes especially. The federal layer funds national programs.",
                "City police are funded by city and state budgets. The federal slice of your paycheck works at the national level: defense, Social Security, Medicare."
            ]),
    ]

    private static let tt02: [QuizQuestion] = [
        QuizQuestion(id: "tt_02_q1", question: "What does the W-4 form do?",
            options: ["Reports your annual income to the IRS", "Tells your employer how much federal income tax to withhold from each paycheck", "Files your annual tax return", "Applies for a tax refund"],
            correctIndex: 1,
            explanation: "The W-4 is your withholding instruction to your employer. It determines how much federal tax gets taken out of each paycheck. Get it wrong and you either owe big in April or give the IRS an interest-free loan.",
            difficulty: .easy,
            optionExplanations: [
                "Reporting income to the IRS is the W-2's job — and your employer files that, not you. The W-4 points the other direction: instructions TO your employer.",
                "Right — the W-4 tells your employer how much tax to hold back from each check. Set it wrong and April brings either a surprise bill or proof you overpaid all year.",
                "Your annual return is the 1040, filed each spring. The W-4 is a one-time setup form you hand your employer when you start a job.",
                "There's no refund application — refunds happen automatically when your 1040 shows you overpaid. The W-4's role is upstream: deciding how much gets withheld at all."
            ]),
        QuizQuestion(id: "tt_02_q2", question: "The W-4 was redesigned in 2020. What replaced the old 'withholding allowances' system?",
            options: ["Nothing — you still claim allowances", "A step-based form: filing status, a multiple-jobs checkbox, and dependent credits", "Your employer picks your withholding for you", "A flat 20% withholding for everyone"],
            correctIndex: 1,
            explanation: "Allowances were eliminated in 2020. The modern W-4 works in steps: Step 1 is your filing status, Step 2 has a checkbox if you work multiple jobs, Step 3 claims dependent credits, and Step 4 lets you request extra withholding. For one simple job, most teens just complete Step 1 and sign.",
            difficulty: .medium,
            optionExplanations: [
                "Allowances are gone — eliminated in the 2020 redesign. If a guide mentions 'claiming allowances,' it's describing the old form.",
                "Right — the modern W-4 walks through steps: filing status, a multiple-jobs checkbox, dependent credits, extra withholding. One simple job? Step 1 and a signature.",
                "Your employer never picks for you — withholding follows YOUR form. The redesign changed the questions, not who answers them.",
                "No flat rate exists — withholding still scales with your situation. The steps personalize it; 20%-for-everyone would massively over-tax most teens."
            ]),
        QuizQuestion(id: "tt_02_q3", question: "You work two part-time jobs. Why might your withholding be less accurate with a standard W-4?",
            options: ["W-4 only works for one job at a time", "Each employer withholds as if that's your only job, potentially under-withholding your combined income", "Two jobs means you file two tax returns", "The W-4 automatically adjusts for multiple jobs"],
            correctIndex: 1,
            explanation: "Each employer withholds tax as if that job is your only income. Combined, your tax bracket may be higher than either employer assumes. The W-4 Step 2 has a multiple-job checkbox — use it to avoid underpaying.",
            difficulty: .hard,
            optionExplanations: [
                "The W-4 works fine with multiple jobs — Step 2 exists precisely for that. The danger is forgetting to use it.",
                "Right — each employer assumes its paycheck is your whole income, so both withhold at the lowest rates. Combined, you can land in a higher bracket than either planned for.",
                "Always one return, no matter how many jobs — all your W-2s feed into a single 1040. The issue is withholding accuracy, not paperwork count.",
                "Nothing automatic about it — your employers don't know about each other. Coordinating them is your job, via the Step 2 checkbox."
            ]),
    ]

    private static let tt03: [QuizQuestion] = [
        QuizQuestion(id: "tt_03_q1", question: "What does Box 1 on your W-2 show?",
            options: ["Your Social Security tax withheld", "Your total federal taxable wages for the year", "Your state tax withheld", "Your Medicare wages"],
            correctIndex: 1,
            explanation: "Box 1 = your total federal taxable wages. This is the number you report as income on your tax return. It may be less than your total pay if you contributed pre-tax to a 401k or health insurance.",
            difficulty: .easy,
            optionExplanations: [
                "Social Security tax has its own box (Box 4). Box 1 is the headline: your federal taxable wages.",
                "Right — Box 1 is your federal taxable wages, the number that flows onto your tax return. Pre-tax 401k or health contributions make it smaller than your gross pay.",
                "State withholding lives further down the form (Box 17). Box 1 is federal taxable wages — the starting line for your 1040.",
                "Medicare wages get Box 5 — and they can differ from Box 1 because of pre-tax deductions. Box 1 is the federal income tax number."
            ]),
        QuizQuestion(id: "tt_03_q2", question: "Box 2 on your W-2 shows $1,200. You calculate you owe $800 in federal tax. What happens?",
            options: ["You owe the IRS $400 more", "You receive a $400 refund", "Nothing — you just file the form", "You owe $1,200 to the IRS"],
            correctIndex: 1,
            explanation: "Box 2 is what was already withheld. If your withholding ($1,200) exceeds what you actually owe ($800), you get a $400 refund. The IRS held $1,200 of your money and is returning the overpayment.",
            difficulty: .medium,
            optionExplanations: [
                "Other direction — you don't owe more, they owe YOU. Withholding ($1,200) exceeded your actual tax ($800), so $400 comes back.",
                "Right — $1,200 withheld minus $800 owed = $400 refund. Nice to receive, but it means you lent the IRS $400 all year at 0% interest.",
                "Filing isn't just paperwork here — there's $400 on the table. The return is how you claim back the difference between withheld and owed.",
                "The $1,200 was already paid throughout the year via withholding — that debt is settled. The comparison with the $800 you owe is what produces the refund."
            ]),
        QuizQuestion(id: "tt_03_q3", question: "You earned income as both an employee (W-2) and a freelancer (1099-NEC). How does this affect your tax filing?",
            options: ["Only the W-2 income is taxable", "Both must be reported; the 1099 income also requires self-employment tax payment", "1099 income is automatically taxed by the payer", "You file two separate tax returns"],
            correctIndex: 1,
            explanation: "Both W-2 and 1099-NEC income are taxable and reported on the same 1040. 1099 income also triggers self-employment tax (15.3% for Social Security and Medicare) because no employer withheld it for you.",
            difficulty: .hard,
            optionExplanations: [
                "All income is taxable — the IRS got a copy of that 1099 too, and their computers cross-check. Leaving it off invites an automated letter.",
                "Right — both go on the same 1040, and the 1099 income carries an extra charge: self-employment tax, since no employer withheld FICA for you.",
                "1099 means NOTHING was withheld — that's the entire point of the form. The payer sent you gross money; the taxes are your job.",
                "One return covers everything — W-2 wages and 1099 income have separate sections on the same 1040. Two returns isn't a thing for one person."
            ]),
    ]

    private static let tt04: [QuizQuestion] = [
        QuizQuestion(id: "tt_04_q1", question: "Your paycheck lands $87 lighter than you calculated. The stub shows deductions labeled 'Soc Sec' and 'Medicare.' What happened?",
            options: ["A payroll error — ask for the $87 back", "FICA — a mandatory 7.65% of every paycheck that funds Social Security and Medicare", "A penalty for filling out your W-4 wrong", "A temporary bank hold that releases in a few days"],
            correctIndex: 1,
            explanation: "FICA (Federal Insurance Contributions Act) takes 6.2% for Social Security and 1.45% for Medicare from every single paycheck — no opt-out, and no refund at filing time. Budget on your net pay, never your gross.",
            difficulty: .easy,
            optionExplanations: [
                "Not an error — every paycheck you'll ever earn has this deduction. It's FICA: 7.65% for Social Security and Medicare, by law.",
                "Right — FICA takes 6.2% for Social Security plus 1.45% for Medicare, every check, no opt-out, no April refund. Budget from net pay, always.",
                "The W-4 can't cause this — FICA is flat and mandatory regardless of what you filed. Even a perfect W-4 leaves these two lines on your stub.",
                "Banks hold deposits sometimes, but this money isn't waiting anywhere — it went to Social Security and Medicare, permanently."
            ]),
        QuizQuestion(id: "tt_04_q2", question: "You earn $500 in a paycheck. How much is withheld for FICA?",
            options: ["$38.25", "$50.00", "$76.50", "$100.00"],
            correctIndex: 0,
            explanation: "$500 × 7.65% = $38.25 in FICA. Your employer matches this exact amount too, so the government receives $76.50 total on your $500 paycheck — but you only see $38.25 withheld from your check.",
            difficulty: .medium,
            optionExplanations: [
                "Right — $500 × 7.65% = $38.25. Your employer quietly pays a matching $38.25 on top, so the government collects $76.50 on this check.",
                "$50 would be a flat 10% — close, but FICA is precisely 7.65%: 6.2% Social Security + 1.45% Medicare. That's $38.25 here.",
                "$76.50 is the TOTAL including your employer's matching share — but only $38.25 of it comes out of your check.",
                "$100 would be 20% — that's more like income tax territory. FICA alone is 7.65%: $38.25 on a $500 check."
            ]),
        QuizQuestion(id: "tt_04_q3", question: "Self-employed people pay 15.3% self-employment tax. Why is it double the employee rate?",
            options: ["Self-employed people earn more", "They pay both the employee (7.65%) and employer (7.65%) portions of FICA", "Freelancers have a higher tax bracket", "It includes state taxes"],
            correctIndex: 1,
            explanation: "When you're employed, your employer pays half of FICA. Self-employed people are their own employer, so they pay both halves = 15.3%. You can deduct half of SE tax on your return, which slightly reduces the burden.",
            difficulty: .hard,
            optionExplanations: [
                "Income level has nothing to do with it — the rate doubles for a structural reason: self-employed people have no employer to split the bill with.",
                "Right — employees split FICA with their employer, 7.65% each. Self-employed people ARE the employer, so both halves land on them: 15.3%.",
                "Tax brackets are a separate system — SE tax is flat. The doubling is about wearing both hats: employee and employer.",
                "State taxes are their own layer, never bundled into SE tax. The 15.3% is purely federal: both halves of Social Security and Medicare."
            ]),
    ]

    private static let tt05: [QuizQuestion] = [
        QuizQuestion(id: "tt_05_q1", question: "It's April 10. You have your W-2 but haven't filed — and you're worried you might owe money you don't have. What's the right move?",
            options: ["Wait until you can pay, then file", "File by April 15 anyway — the penalty for not FILING is 10x the penalty for not paying", "Skip this year and file two returns next April", "File an extension — that pushes back the payment too"],
            correctIndex: 1,
            explanation: "Failure-to-file costs 5% per month; failure-to-pay only 0.5% per month. File on time even if you can't pay — the IRS offers payment plans. And the trap in the last option: an extension moves the paperwork deadline to October, not the payment deadline.",
            difficulty: .easy,
            optionExplanations: [
                "Waiting compounds the damage — the failure-to-FILE penalty (5%/month) dwarfs the failure-to-pay one (0.5%/month). File now, sort the payment after.",
                "Right — file on time even broke. Not filing costs 10x more per month than not paying, and the IRS happily sets up payment plans.",
                "Skipping a year doesn't defer anything — penalties and interest run the whole time, and the IRS already has your W-2 on file.",
                "The classic extension trap: it moves the PAPERWORK deadline to October, but payment is still due April 15. Interest starts ticking either way."
            ]),
        QuizQuestion(id: "tt_05_q2", question: "Which free filing program does the IRS itself offer for people under its income cap (around $80k)?",
            options: ["TurboTax Free Edition", "H&R Block Online", "IRS Free File", "AARP TaxAide"],
            correctIndex: 2,
            explanation: "IRS Free File partners with tax software companies to offer free filing for incomes under the annual cap (around $80k — IRS.gov has the current threshold). For simple returns (W-2 only), FreeTaxUSA is also free for federal, and VITA sites offer free in-person help.",
            difficulty: .medium,
            optionExplanations: [
                "TurboTax's 'free' edition is a commercial product famous for upselling mid-filing. The IRS's own program is Free File — different thing.",
                "H&R Block is a private company's offering. The question asks what the IRS itself runs: Free File, for incomes under the cap.",
                "Right — IRS Free File offers genuinely free filing for incomes under roughly $80k. VITA sites and FreeTaxUSA round out the free options for simple returns.",
                "AARP TaxAide is a great volunteer program — but it's run by AARP, not the IRS. The IRS's own program is Free File."
            ]),
        QuizQuestion(id: "tt_05_q3", question: "You filed late and owe $500 in taxes. What penalties might apply?",
            options: ["No penalties if it's your first time", "Failure-to-file penalty (5%/month, up to 25%) plus failure-to-pay penalty (0.5%/month)", "A flat $100 fee", "Your refund is forfeited permanently"],
            correctIndex: 1,
            explanation: "The failure-to-file penalty is 5% per month on what you owe (max 25%). Failure-to-pay is 0.5%/month. Together they compound fast. Always file on time — even if you can't pay. Not filing is worse than not paying.",
            difficulty: .hard,
            optionExplanations: [
                "First-timers can sometimes request abatement, but it's not automatic — by default the penalties apply to everyone, immediately.",
                "Right — 5% per month for not filing (capped at 25%) plus 0.5% per month for not paying, with interest on top. Filing on time kills the big one.",
                "No flat fee exists — penalties scale with what you owe and how late you are. Percentages per month, not a one-time $100.",
                "Refunds aren't forfeited for late filing — you actually have about three years to claim one. The penalties in this scenario exist because you OWE."
            ]),
    ]

    private static let tt06: [QuizQuestion] = [
        QuizQuestion(id: "tt_06_q1", question: "The standard deduction for a single filer is approximately:",
            options: ["$1,000", "$5,000", "$15,000", "$50,000"],
            correctIndex: 2,
            explanation: "The single-filer standard deduction is roughly $15,000–$16,500 — it rises most years with inflation, and IRS.gov has this year's exact figure. If you earn less than it, you owe zero federal income tax (though you still owe FICA). Most teens fall under this threshold.",
            difficulty: .easy,
            optionExplanations: [
                "$1,000 is off by an order of magnitude — the single-filer standard deduction is around $15,000, adjusted upward most years.",
                "$5,000 is roughly a third of the real figure. It's about $15,000 — which is why most teen earnings escape federal income tax entirely.",
                "Right — roughly $15,000 for a single filer. Earn less than that and your federal income tax is zero (FICA still applies, though).",
                "$50,000 would exempt most of the country from income tax. The actual figure is about $15,000."
            ]),
        QuizQuestion(id: "tt_06_q2", question: "What does a tax deduction actually do?",
            options: ["Directly reduces the tax you owe dollar-for-dollar", "Reduces your taxable income, which then lowers your tax bill", "Eliminates all taxes for that year", "Only applies to business owners"],
            correctIndex: 1,
            explanation: "A deduction reduces your taxable income — not your tax bill directly. If you're in the 22% bracket and claim a $1,000 deduction, you save $220 in taxes (22% × $1,000). Credits are dollar-for-dollar — more powerful.",
            difficulty: .medium,
            optionExplanations: [
                "Dollar-for-dollar is what a CREDIT does — the more powerful species. A deduction only shrinks the income that gets taxed.",
                "Right — deductions shrink taxable income, so the saving equals deduction × your bracket. $1,000 deducted in the 22% bracket saves $220, not $1,000.",
                "No deduction wipes out a year's taxes — it just trims the income being taxed. Even huge deductions only save you their amount times your rate.",
                "Plenty of deductions are for individuals — the standard deduction, student loan interest, IRA contributions. Business owners have extras, not a monopoly."
            ]),
        QuizQuestion(id: "tt_06_q3", question: "What are 'above-the-line' deductions and why are they more valuable?",
            options: ["They're only available to high earners", "They reduce your AGI before standard/itemized deductions, lowering your tax base even more", "They're identical to standard deductions", "They only apply to business income"],
            correctIndex: 1,
            explanation: "Above-the-line deductions (like IRA contributions, student loan interest, HSA contributions) reduce your Adjusted Gross Income. Lower AGI can qualify you for more credits and other deductions — a cascading benefit.",
            difficulty: .hard,
            optionExplanations: [
                "Income limits vary by deduction, but above-the-line ones (like IRA contributions) are broadly available — that's not what makes them special.",
                "Right — they cut your AGI itself, and since AGI gates many credits and benefits, lowering it can unlock savings beyond the deduction. A cascading win.",
                "Not identical — they stack ON TOP of the standard deduction. You can take both; that's exactly why above-the-line ones are prized.",
                "Student loan interest and IRA contributions are above-the-line and have nothing to do with business income. They're for regular filers too."
            ]),
    ]

    private static let tt07: [QuizQuestion] = [
        QuizQuestion(id: "tt_07_q1", question: "Which states have zero state income tax?",
            options: ["California and New York", "Texas and Florida", "Ohio and Michigan", "All states have some income tax"],
            correctIndex: 1,
            explanation: "Nine states have no income tax: Texas, Florida, Nevada, Washington, Wyoming, South Dakota, Alaska, Tennessee, and New Hampshire. Living in one vs California (up to 13.3%) can save thousands annually.",
            difficulty: .easy,
            optionExplanations: [
                "California and New York are the OPPOSITE — among the highest income tax states in the country. The zero-tax list includes Texas and Florida.",
                "Right — Texas and Florida charge zero state income tax, along with seven others including Nevada, Washington, and Tennessee.",
                "Ohio and Michigan both levy state income taxes — moderate ones, but real. The famous zero-tax pair is Texas and Florida.",
                "Nine states charge none at all — that's what makes state choice a genuine financial decision, especially for remote workers."
            ]),
        QuizQuestion(id: "tt_07_q2", question: "A remote worker earning $80,000 moves from California to Texas. Roughly how much do they save annually on state income tax?",
            options: ["About $100", "About $4,000", "About $12,000", "Nothing — they pay federal taxes either way"],
            correctIndex: 1,
            explanation: "California's brackets are graduated, so the EFFECTIVE rate on $80k (after the state standard deduction) works out to roughly 4–5% — about $3,500–$4,500 — not the scary 9.3% top rate applied to every dollar. Texas charges 0%. The common mistake: applying the top marginal rate to all your income.",
            difficulty: .medium,
            optionExplanations: [
                "$100 would make state taxes irrelevant — they're not. California's effective bite on $80k is around $4,000 a year.",
                "Right — about $4,000, using California's EFFECTIVE rate (roughly 4–5% after graduated brackets and deductions), not the scary 9.3% top rate. Texas: zero.",
                "$12,000 comes from slapping a double-digit rate on every dollar — the classic marginal/effective mix-up. Graduated brackets bring the real cost near $4,000.",
                "Federal taxes follow you anywhere, true — but the question is the STATE layer, and that layer drops from about $4,000 to zero in Texas."
            ]),
        QuizQuestion(id: "tt_07_q3", question: "You work remotely and move from New York to Florida, but keep your NY bank account and visit NY occasionally. Are you still subject to NY state income tax?",
            options: ["No — you live in Florida now", "Possibly — NY aggressively pursues former residents; you must establish true domicile in Florida", "Only if you earn over $1M", "Only on income earned while physically in NY"],
            correctIndex: 1,
            explanation: "New York is notorious for 'domicile audits.' Simply claiming Florida residency isn't enough — you must spend fewer than 183 days in NY AND establish Florida as your true domicile (driver's license, voting, banks, etc.).",
            difficulty: .hard,
            optionExplanations: [
                "Saying you live in Florida and proving it are different things — and NY runs domicile audits on exactly this pattern. Loose ties back to NY keep you taxable.",
                "Right — NY pursues former residents aggressively. Under 183 NY days AND genuine Florida domicile (license, voting, doctors, banks) is the standard to clear.",
                "Domicile audits aren't reserved for millionaires — high earners get priority, but the residency rules bind everyone.",
                "That's how NONRESIDENT taxation works once you've truly left — but until you prove the move, NY can claim your WHOLE income as a domiciliary."
            ]),
    ]

    private static let tt08: [QuizQuestion] = [
        QuizQuestion(id: "tt_08_q1", question: "On Form 1040, what is 'Adjusted Gross Income' (AGI)?",
            options: ["Your take-home pay after taxes", "Total income minus specific above-the-line deductions", "Your income after standard deduction", "Total gross wages before any deductions"],
            correctIndex: 1,
            explanation: "AGI = total income (wages, freelance, investments) minus above-the-line deductions (IRA, student loan interest, HSA). AGI is crucial — it determines eligibility for credits, Roth IRA contributions, and more.",
            difficulty: .medium,
            optionExplanations: [
                "Take-home pay is an after-everything number from your paycheck. AGI is a tax-return concept: total income minus above-the-line deductions.",
                "Right — AGI = total income minus above-the-line deductions like IRA contributions and student loan interest. It's the gatekeeper number for credits and eligibility.",
                "One step too far — subtracting the standard deduction gives TAXABLE income. AGI sits just before that step.",
                "Gross wages is the starting point, before anything. AGI is that total income AFTER above-the-line deductions trim it."
            ]),
        QuizQuestion(id: "tt_08_q2", question: "You have a W-2 showing $18,000 income and a 1099-NEC showing $4,000 freelance income. What is your total taxable income (before deductions)?",
            options: ["$18,000", "$4,000", "$22,000", "$14,000"],
            correctIndex: 2,
            explanation: "$18,000 + $4,000 = $22,000 total income. From this you'd subtract deductions. A standard deduction of $14,600 (the exact figure adjusts yearly) would bring taxable income to $7,400. You'd also owe self-employment tax on the $4,000 freelance income.",
            difficulty: .easy,
            optionExplanations: [
                "$18,000 ignores the freelance income — and the IRS has a copy of that 1099. Both incomes count: $22,000 total.",
                "$4,000 is just the freelance side. Total income means everything: $18,000 + $4,000 = $22,000.",
                "Right — $18,000 + $4,000 = $22,000. Deductions come off next, and the freelance $4,000 also owes self-employment tax.",
                "$14,000 looks like subtraction — but income sources ADD together. W-2 plus 1099 = $22,000."
            ]),
        QuizQuestion(id: "tt_08_q3", question: "You earned $22,000 total. The standard deduction that year is $14,600, so your taxable income is $7,400. You're in the 10% bracket. How much federal income tax do you owe (before credits)?",
            options: ["$740", "$2,200", "$1,460", "$0"],
            correctIndex: 0,
            explanation: "$7,400 × 10% = $740 in federal income tax. Note: you still owe FICA on your W-2 income ($18,000 × 7.65% = $1,377) and self-employment tax on your $4,000 freelance income. Federal income tax is just one piece.",
            difficulty: .hard,
            optionExplanations: [
                "Right — $7,400 × 10% = $740. Remember the full picture though: FICA and self-employment tax come on top of this.",
                "$2,200 taxes the whole $22,000 at 10% — but the standard deduction already removed $14,600 from play. Only $7,400 is taxable: $740.",
                "$1,460 is 10% of the standard deduction — the wrong slice. Tax applies to what's LEFT after it: $7,400 × 10% = $740.",
                "$0 would be right if income fell under the standard deduction — but $22,000 doesn't. The $7,400 above it gets taxed: $740."
            ]),
    ]

    // MARK: - Credit City

    private static let cc01: [QuizQuestion] = [
        QuizQuestion(id: "cc_01_q1", question: "What is a credit score?",
            options: ["Your bank account balance", "A number (300–850) that measures how reliably you repay borrowed money", "How much credit card debt you have", "Your monthly income"],
            correctIndex: 1,
            explanation: "Credit score = a snapshot of your creditworthiness on a 300–850 scale. Lenders use it to decide if they'll lend you money and at what interest rate. Higher score = lower rates = thousands saved over a lifetime.",
            difficulty: .easy,
            optionExplanations: [
                "Bank balance never touches your credit score — you can be rich with terrible credit or broke with excellent credit. The score tracks repayment behavior.",
                "Right — 300 to 850, measuring how reliably you repay what you borrow. Higher score, cheaper borrowing — the difference compounds to thousands over a lifetime.",
                "Debt amount is one ingredient, not the score itself. You can carry debt and have great credit — if you pay it exactly as agreed.",
                "Income isn't in the formula at all — credit bureaus don't even know your salary. The score watches behavior: payments, balances, history."
            ]),
        QuizQuestion(id: "cc_01_q2", question: "How does a bad credit score affect your life beyond just loans?",
            options: ["Only affects car loans", "Can affect apartment approvals, insurance premiums, cell phone plans, and sometimes job offers", "No effect beyond borrowing", "Only matters for mortgage applications"],
            correctIndex: 1,
            explanation: "Credit affects far more than loans. Landlords check it before renting. Insurers use it to price policies. Some employers review it. Cell carriers check it. A poor score creates friction in everyday life.",
            difficulty: .medium,
            optionExplanations: [
                "Car loans are one door of many. The same number is checked by landlords, insurers, cell carriers, and sometimes employers.",
                "Right — credit follows you into apartments, insurance pricing, phone plans, even some job applications. A weak score adds friction to ordinary life.",
                "If only — your score escapes the lending world constantly. Renting an apartment is often the first place teens discover it matters.",
                "Mortgages are the biggest stage, but far from the only one. The score gets consulted for rentals, premiums, deposits, and more."
            ]),
        QuizQuestion(id: "cc_01_q3", question: "On a $300,000 30-year mortgage: credit score 760 gets 6.5% rate; score 620 gets 8.5%. Roughly how much more does the 620 score pay?",
            options: ["About $5,000 more", "About $30,000 more", "About $148,000 more", "The same — rates are federally fixed"],
            correctIndex: 2,
            explanation: "At 6.5%, monthly payment ≈ $1,896 ($682k total). At 8.5%, monthly ≈ $2,307 ($830k total). Difference: ~$148,000 over 30 years. Your credit score literally costs you or saves you six figures over a lifetime.",
            difficulty: .hard,
            optionExplanations: [
                "$5,000 wouldn't even cover ONE year of the payment gap. Two percentage points on $300k for 30 years compounds to six figures.",
                "$30,000 underestimates by about 5x. The 2% rate gap costs roughly $411 every month, for 360 months — about $148,000.",
                "Right — about $148,000: $1,896/month at 6.5% versus $2,307 at 8.5%, over 30 years. A credit score is a six-figure number wearing a three-digit disguise.",
                "Mortgage rates are anything but federally fixed — they're priced per borrower, and credit score is a primary input. The gap here costs about $148,000."
            ]),
    ]

    private static let cc02: [QuizQuestion] = [
        QuizQuestion(id: "cc_02_q1", question: "What is the single most important factor in your FICO credit score?",
            options: ["Length of credit history (15%)", "Credit mix (10%)", "Payment history (35%)", "Amounts owed (30%)"],
            correctIndex: 2,
            explanation: "Payment history = 35% of your FICO score. Paying on time, every time is the #1 move. One late payment can drop your score 100 points and stays on your report for 7 years.",
            difficulty: .easy,
            optionExplanations: [
                "History length matters (15%) but it mostly rewards patience. The heavyweight is payment history at 35%.",
                "Credit mix is the smallest slice — 10%. Lenders care most about one question: do you pay on time?",
                "Right — payment history is 35%, the biggest factor by far. One late payment can cost 100 points and lingers for 7 years. On time, every time.",
                "Amounts owed is the strong runner-up at 30% — but the crown belongs to payment history at 35%."
            ]),
        QuizQuestion(id: "cc_02_q2", question: "For optimal credit scoring, your credit utilization should be kept under:",
            options: ["50%", "30%", "10%", "Doesn't matter if you pay in full"],
            correctIndex: 2,
            explanation: "While 30% is commonly cited, research shows keeping utilization under 10% (per card AND total) produces the best scores. Even if you pay in full monthly, a high statement balance hurts your score for that month.",
            difficulty: .medium,
            optionExplanations: [
                "50% utilization actively hurts — lenders read half-used credit as strain. Even the casual guideline says under 30%.",
                "30% is the commonly quoted ceiling, but it's a speed limit, not a target. The best scores cluster under 10%.",
                "Right — under 10%, per card and overall, is where top scores live. 30% is merely 'not hurting'; single digits is optimizing.",
                "Paying in full helps your wallet but doesn't erase the snapshot — the statement balance is what gets reported. A high statement month dings the score anyway."
            ]),
        QuizQuestion(id: "cc_02_q3", question: "You have two credit cards: Card A has a $1,000 limit and $900 balance. Card B has a $5,000 limit and $100 balance. What's your total utilization?",
            options: ["10%", "90%", "16.7%", "45%"],
            correctIndex: 2,
            explanation: "Total utilization = total balances / total limits = $1,000 / $6,000 = 16.7%. But Card A individually is at 90% — high per-card utilization also hurts. Pay down Card A to improve both metrics.",
            difficulty: .hard,
            optionExplanations: [
                "10% would need just $600 in balances across both cards — you're carrying $1,000. Total comes to 16.7%.",
                "90% is Card A's INDIVIDUAL utilization — a real problem, but not the total. Across both cards: $1,000 ÷ $6,000 = 16.7%.",
                "Right — $1,000 ÷ $6,000 = 16.7% total. But Card A alone sits at 90%, and per-card utilization counts too — paying it down attacks both problems at once.",
                "45% would be the average of the two cards' rates — but utilization isn't averaged, it's totaled: $1,000 ÷ $6,000 = 16.7%."
            ]),
    ]

    private static let cc03: [QuizQuestion] = [
        QuizQuestion(id: "cc_03_q1", question: "What is the easiest way for someone under 18 to start building credit?",
            options: ["Get their own credit card", "Take out a car loan", "Become an authorized user on a parent's credit card", "Open a savings account"],
            correctIndex: 2,
            explanation: "As an authorized user on a parent's card, their positive payment history and account age are added to your credit report — even if you never use the card. It's the fastest credit-building tool available under 18.",
            difficulty: .easy,
            optionExplanations: [
                "Under 18, you can't sign a credit card contract — minors can't legally hold one. The workaround is riding on a parent's account.",
                "A car loan needs income, credit, and adulthood — and starting credit with debt is backwards anyway. There's a free, zero-risk option.",
                "Right — as an authorized user, the parent's on-time history and account age flow onto YOUR report, even if you never touch the card.",
                "Savings accounts never report to credit bureaus — saving builds wealth, not credit history. The bureaus only see borrowing behavior."
            ]),
        QuizQuestion(id: "cc_03_q2", question: "What is a secured credit card and why is it useful for building credit?",
            options: ["A card with a physical lock", "A card backed by a cash deposit that becomes your credit limit — reports to bureaus and builds history", "A prepaid debit card", "A card only for emergencies"],
            correctIndex: 1,
            explanation: "Secured cards require a deposit (e.g., $200) that becomes your limit. The issuer reports to all 3 credit bureaus just like a regular card. After 6–12 months of responsible use, you can upgrade to an unsecured card.",
            difficulty: .medium,
            optionExplanations: [
                "Nothing physical about it — 'secured' means secured by money, not hardware. Your deposit is the collateral.",
                "Right — your deposit becomes your limit, the issuer reports to all three bureaus, and 6–12 clean months can graduate you to a regular card. Training wheels that build a real record.",
                "Prepaid debit spends YOUR money and reports to no one — zero credit built. A secured card is actual credit with a safety deposit behind it.",
                "It's built for everyday use — groceries, gas, small recurring bills — because building history requires activity. An unused emergency card builds nothing."
            ]),
        QuizQuestion(id: "cc_03_q3", question: "Why does 'too many new credit accounts' hurt your score?",
            options: ["More accounts means more debt automatically", "Multiple inquiries and new accounts signal financial desperation to lenders and lower average account age", "New accounts earn less interest", "Credit bureaus charge fees for each new account"],
            correctIndex: 1,
            explanation: "Each new account generates a hard inquiry (−5 points each) and reduces your average account age. 5+ inquiries in 2 years can signal you're desperately seeking credit. Space new applications 6–12 months apart.",
            difficulty: .hard,
            optionExplanations: [
                "Opening accounts doesn't create debt by itself — empty cards carry no balance. The damage is signaling: inquiries plus a younger average account age.",
                "Right — every application adds a hard inquiry (about 5 points) and each new account dilutes your average age. A burst of them reads as financial distress.",
                "Credit accounts don't earn interest — that's backwards — and the score doesn't care about earnings. It cares about inquiries and account age.",
                "Bureaus charge no per-account fees — they make money selling data, not billing you. The cost here is paid in points, not dollars."
            ]),
    ]

    private static let cc04: [QuizQuestion] = [
        QuizQuestion(id: "cc_04_q1", question: "Which of these is generally considered 'good debt'?",
            options: ["Credit card balance at 24% APR", "Payday loan at 400% APR", "Mortgage at 6.5% on an appreciating home", "Car loan on a luxury vehicle"],
            correctIndex: 2,
            explanation: "Good debt builds net worth or earns more than it costs. A mortgage at 6.5% on a home that appreciates 3–4%/year while building equity qualifies. Credit card debt and payday loans destroy wealth.",
            difficulty: .easy,
            optionExplanations: [
                "24% APR on purchases that lose value instantly — credit card balances are the textbook BAD debt. Nothing about them builds net worth.",
                "400% APR is wealth destruction at maximum speed — payday loans are the worst debt legally available.",
                "Right — a reasonable-rate mortgage on an appreciating home builds equity while you live there. Debt that grows your net worth is the 'good' kind.",
                "Cars lose value the moment they leave the lot — and luxury models lose more, faster. Financing depreciation is the opposite of building wealth."
            ]),
        QuizQuestion(id: "cc_04_q2", question: "You borrow $20,000 for a nursing degree at 5% interest. The degree leads to a $70,000/year salary vs no degree ($35,000). Is this good or bad debt?",
            options: ["Bad — debt is always bad", "Good — the ROI far exceeds the cost", "Neutral — depends on interest rate only", "Bad — you could've learned for free online"],
            correctIndex: 1,
            explanation: "ROI: $35k salary gap × 40-year career = $1.4M extra income. Cost: $20k loan at 5% ≈ $25k repaid over a standard 10-year term. Return on investment is roughly 55:1. The debt that creates earning potential far exceeding its cost is genuinely good debt.",
            difficulty: .medium,
            optionExplanations: [
                "'All debt is bad' is a slogan, not analysis. This loan buys a $35k/year raise for about $25k total cost — the math votes yes.",
                "Right — $35k more per year across a career versus about $25k repaid is a spectacular return. Debt that builds earning power is what good debt means.",
                "The rate matters, but it's not the whole equation — ROI is. Even at a higher rate, a $1.4M lifetime income gap dwarfs the cost.",
                "Free videos don't issue nursing licenses — credentials gatekeep this career. The degree IS the product, and its ROI is enormous."
            ]),
        QuizQuestion(id: "cc_04_q3", question: "Mathematically, when does consumer debt become 'good debt'?",
            options: ["When the interest rate is under 10%", "When the borrowed money generates returns that exceed the borrowing cost after risk adjustment", "Never — consumer debt is always bad", "When the balance is under $5,000"],
            correctIndex: 1,
            explanation: "Debt ROI analysis: if a borrowed dollar returns more than it costs (e.g., investing borrowed money at 12% when cost is 4%), it's mathematically good. In practice, few consumer debts meet this bar — consumer goods don't generate returns.",
            difficulty: .hard,
            optionExplanations: [
                "A rate threshold alone proves nothing — 9% borrowed for a depreciating toy is still bad debt. The test is whether returns beat the cost.",
                "Right — debt is good when the borrowed dollar reliably earns more than it costs, after accounting for risk. High bar — most consumer purchases never clear it.",
                "'Never' overshoots — education and mortgages can clear the bar. The honest version: it's rare, because consumer goods don't generate returns.",
                "Balance size is irrelevant to the principle — a small loan for nothing productive is still bad debt; a large one with strong ROI can be good."
            ]),
    ]

    private static let cc05: [QuizQuestion] = [
        QuizQuestion(id: "cc_05_q1", question: "What is the danger of only making the minimum payment on a credit card?",
            options: ["Your credit score drops immediately", "You pay for years and end up paying much more in interest than you borrowed", "The card gets cancelled", "Your credit limit decreases"],
            correctIndex: 1,
            explanation: "$1,000 at 24% APR with $25 minimum payments = 5+ years of payments and $800+ in interest. You'd pay nearly double what you originally borrowed. Minimum payments are designed to maximize bank profit.",
            difficulty: .easy,
            optionExplanations: [
                "Minimum payments PROTECT your score — they count as paying on time. The damage is quieter: years of interest piling onto the balance.",
                "Right — minimums are engineered to stretch repayment for years. $1,000 at 24% with $25 payments means 5+ years and $800+ in interest — nearly double the debt.",
                "Cards don't get cancelled for paying the minimum — issuers LOVE minimum payers. You're their most profitable customer; that's the problem.",
                "Limits don't shrink from minimum payments. What grows is the interest — slowly, monthly, by design."
            ]),
        QuizQuestion(id: "cc_05_q2", question: "You carry a $2,000 balance at 20% APR for 12 months without paying it down. Roughly how much interest do you pay?",
            options: ["$20", "$200", "$400", "$600"],
            correctIndex: 2,
            explanation: "$2,000 × 20% = $400/year in interest. Monthly that's about $33 — just for the privilege of owing money. And that's if the balance doesn't grow. Credit card interest compounds monthly, making it worse over time.",
            difficulty: .medium,
            optionExplanations: [
                "$20 would be a 1% rate — credit cards wish. At 20% APR, a $2,000 balance costs about $400 a year.",
                "$200 is 10% — half the actual rate. At 20%, the interest on $2,000 runs about $400.",
                "Right — $2,000 × 20% = $400 a year, about $33 every month, purchased nothing. And real card interest compounds monthly, so it's slightly worse.",
                "$600 would be 30% APR — some cards get there, but this one is 20%: about $400 on a $2,000 balance."
            ]),
        QuizQuestion(id: "cc_05_q3", question: "A store offers '24 months same as cash' financing. What hidden risk exists?",
            options: ["None — it's actually the same as cash", "Deferred interest: if any balance remains at month 24, ALL accumulated interest is charged retroactively", "You must pay in 12 months instead", "The store adds fees after purchase"],
            correctIndex: 1,
            explanation: "Deferred interest is a trap. If you don't pay 100% of the balance by month 24, you get hit with all 24 months of interest at once — often 26–30% APR. 'Same as cash' only applies if paid in full. Read the fine print.",
            difficulty: .hard,
            optionExplanations: [
                "If it were truly the same as cash, the financing wouldn't exist. The catch hides at month 24 — and it's retroactive.",
                "Right — deferred interest means a $1 leftover balance at month 24 triggers ALL 24 months of interest at once, often near 30% APR. 'Same as cash' has an asterisk the size of the balance.",
                "The term doesn't secretly shrink — 24 months is real. What's hidden is what happens if ANY balance survives to the deadline.",
                "No surprise add-on fees — the trap is older and meaner: interest accruing silently the whole time, charged in full if you miss the payoff."
            ]),
    ]

    private static let cc06: [QuizQuestion] = [
        QuizQuestion(id: "cc_06_q1", question: "What is the average APR on a payday loan?",
            options: ["15–20%", "30–40%", "100–200%", "391% or higher"],
            correctIndex: 3,
            explanation: "Payday loans average 391% APR — not a typo. A $200 loan due in 2 weeks typically costs $230–$250 to repay. If rolled over, that $200 can cost $400–$600 in fees within months.",
            difficulty: .easy,
            optionExplanations: [
                "15–20% is credit card territory — expensive, but payday loans make cards look generous. The average is 391% APR.",
                "30–40% is roughly the worst credit cards and PALs. Payday lending operates in a different universe: 391% on average.",
                "Even 100–200% undershoots. The average payday APR is 391% — a $200 two-week loan costing $230+ to repay.",
                "Right — 391% APR on average, and that's not a typo. Two-week terms with fat fees, annualized, are designed to look small and cost everything."
            ]),
        QuizQuestion(id: "cc_06_q2", question: "What percentage of payday loans are rolled over or renewed rather than paid off?",
            options: ["About 10%", "About 30%", "About 50%", "About 80%"],
            correctIndex: 3,
            explanation: "~80% of payday loans are rolled over. The business model depends on repeat borrowers — most people can't repay the full amount in 2 weeks, so they pay just the fee and renew. It's intentionally designed as a debt trap.",
            difficulty: .medium,
            optionExplanations: [
                "If only 10% rolled over, payday lending would barely be profitable. The business model needs repeat borrowers — and gets them: about 80%.",
                "30% would mean most people escape after one loan. Reality is inverted: roughly 80% roll over, paying fee after fee.",
                "Half would already be damning — the truth is worse. About 80% of payday loans get rolled over or renewed.",
                "Right — about 80%. Most borrowers can't repay in two weeks, so they pay the fee and renew — exactly the cycle the product is built to create."
            ]),
        QuizQuestion(id: "cc_06_q3", question: "What is a better alternative to a payday loan for a $300 emergency?",
            options: ["A credit card cash advance (still expensive but much less)", "A credit union emergency loan or payday alternative loan (PAL)", "Another payday loan from a different lender", "Doing nothing and letting the debt pile up"],
            correctIndex: 1,
            explanation: "Credit unions offer Payday Alternative Loans (PALs) at maximum 28% APR — still high but far better than 391%. Credit unions, community banks, and local nonprofits often have emergency funds for members. A credit card cash advance is another option.",
            difficulty: .hard,
            optionExplanations: [
                "A cash advance is the lesser evil (roughly 30% APR vs 391%) — but the question asks for the BEST alternative, and credit unions beat it.",
                "Right — Payday Alternative Loans cap at 28% APR, less than a tenth of payday rates. Credit unions built them specifically as the escape hatch.",
                "A second payday loan to manage the first is the debt spiral's signature move — now two 391% clocks are running.",
                "Ignoring a $300 emergency doesn't pause it — unpaid bills grow fees, collections, and credit damage. The move is cheaper borrowing, not no plan."
            ]),
    ]

    private static let cc07: [QuizQuestion] = [
        QuizQuestion(id: "cc_07_q1", question: "What is the best free tool to check your credit report?",
            options: ["Paying a credit repair company $99/month", "AnnualCreditReport.com — the official free federally mandated source", "Your bank's app", "Experian.com premium service"],
            correctIndex: 1,
            explanation: "AnnualCreditReport.com lets you check reports from all 3 bureaus (Equifax, Experian, TransUnion) for free. By law, every American is entitled to free weekly reports. Credit Karma is also free but uses VantageScore, not FICO.",
            difficulty: .easy,
            optionExplanations: [
                "Paying monthly for what the law gives you free is the credit repair industry's favorite trick. Start at the official source instead.",
                "Right — AnnualCreditReport.com is the federally mandated source for free reports from all three bureaus, now available weekly.",
                "Bank apps show a score — handy, but it's not your REPORT, and often a VantageScore, not FICO. The full report lives at AnnualCreditReport.com.",
                "Experian's premium tier charges for monitoring extras. The report itself is yours free by law — no subscription required."
            ]),
        QuizQuestion(id: "cc_07_q2", question: "If you discover fraudulent accounts on your credit report, what's the fastest protective action?",
            options: ["Wait and see if they clear up", "Place a credit freeze at all three bureaus immediately", "Close your bank accounts", "Send a letter to the FTC and wait 6 months"],
            correctIndex: 1,
            explanation: "A credit freeze (also called security freeze) prevents anyone from opening new accounts in your name — it's free and takes minutes online at each bureau. Freeze first, then dispute the fraudulent accounts.",
            difficulty: .medium,
            optionExplanations: [
                "Fraud doesn't clear itself up — it compounds while you wait, and new accounts keep opening. Speed is the whole game.",
                "Right — freeze all three bureaus first; it blocks ANY new account in your name, free, in minutes. Then dispute the fraudulent accounts one by one.",
                "Your bank accounts aren't the breach — your identity is. Closing them disrupts your life without stopping a single new fraudulent credit line.",
                "Report to the FTC at IdentityTheft.gov, yes — but a letter-and-wait approach leaves the door open for months. Freeze first, paperwork second."
            ]),
        QuizQuestion(id: "cc_07_q3", question: "Child identity theft often goes undetected for years. Why is this particularly damaging?",
            options: ["Children have less money to steal", "The child may discover years of ruined credit history when they first apply for credit at 18–21", "It only affects the parents' credit", "Banks automatically protect minors"],
            correctIndex: 1,
            explanation: "Thieves target children because no one checks a child's credit for years. By the time the victim applies for their first credit card or student loan at 18, they may find accounts, delinquencies, and even a mortgage in their name.",
            difficulty: .hard,
            optionExplanations: [
                "Thieves don't want a child's money — they want the clean, unmonitored Social Security number. It's a blank credit identity nobody is watching.",
                "Right — the theft can run undetected for a decade, and the victim discovers the wreckage at 18 applying for their first card or student loan. Years of damage, zero warning.",
                "It hits the child's OWN record — their SSN, their report, their problem at 18. Parents' credit stays untouched, which is why nobody notices.",
                "No automatic protection exists — banks don't monitor minors' credit. Parents have to proactively freeze a child's file; few know they can."
            ]),
    ]

    private static let cc08: [QuizQuestion] = [
        QuizQuestion(id: "cc_08_q1", question: "In the debt avalanche method, which debt gets every extra dollar first?",
            options: ["The smallest balance", "The one with the highest interest rate", "The newest debt", "The largest balance"],
            correctIndex: 1,
            explanation: "Avalanche: pay minimums on everything, then throw every extra dollar at the highest interest rate. It's the mathematically optimal strategy — it minimizes the total interest you pay over the life of your debts.",
            difficulty: .easy,
            optionExplanations: [
                "Smallest balance first is the SNOWBALL — the motivation play. Avalanche is the math play: highest rate first.",
                "Right — highest interest rate gets every extra dollar while everything else gets minimums. Mathematically, this is the cheapest path out of debt.",
                "Age of the debt is irrelevant to both methods — neither the newest nor oldest matters. Avalanche sorts by one column only: the rate.",
                "Biggest balance first feels productive but wastes money — a big balance at a low rate bleeds slower than a small one at 26%."
            ]),
        QuizQuestion(id: "cc_08_q2", question: "The debt snowball method costs more in interest than avalanche. Why does it still work so well for many people?",
            options: ["It's secretly cheaper", "Paying off small balances quickly creates wins that build motivation — so people actually stick with the plan", "Lenders forgive snowballed debts", "It raises your credit score faster"],
            correctIndex: 1,
            explanation: "Snowball attacks the smallest balance first. The math is slightly worse, but the psychology is better: each paid-off account is a visible victory. Research suggests the momentum effect means snowball users are more likely to finish. The best plan is the one you'll actually complete.",
            difficulty: .medium,
            optionExplanations: [
                "No secret math — snowball genuinely costs more in interest. Its edge is human, not financial.",
                "Right — quick small-balance wins create momentum, and momentum keeps people in the game. A slightly costlier plan you finish beats an optimal one you abandon.",
                "Lenders forgive nothing based on your payoff order — they don't even know which method you're using. The benefit is entirely in your behavior.",
                "Score effects are roughly the same either way — both methods pay everything off eventually. Snowball's advantage is motivation, not credit mechanics."
            ]),
        QuizQuestion(id: "cc_08_q3", question: "You have a $300 store card at 26% APR, a $2,000 credit card at 22%, and a $9,000 car loan at 7%. Using avalanche with $200 extra per month, where does the $200 go first?",
            options: ["The car loan — it's the biggest balance", "The $2,000 card — biggest high-interest balance", "The $300 store card — highest rate at 26%", "Split evenly across all three"],
            correctIndex: 2,
            explanation: "Avalanche targets the highest RATE regardless of balance — the 26% store card. It's gone in about six weeks, then the freed-up payment rolls into the 22% card, then the car loan. That waterfall effect is why each payoff accelerates the next.",
            difficulty: .hard,
            optionExplanations: [
                "Biggest balance, lowest rate — the car loan is exactly where avalanche DOESN'T start. It costs 7% while the store card bleeds 26%.",
                "The $2,000 card is target number TWO. Avalanche ranks by rate, and 26% beats 22% — the store card goes first despite its size.",
                "Right — 26% is the highest rate, so the $300 store card dies first (about six weeks), then its payment rolls into the 22% card. The waterfall accelerates with each payoff.",
                "Splitting evenly feels fair but fights no fire — diluted payments let the 26% card keep compounding. Concentration is the whole strategy."
            ]),
    ]

    private static let cc09: [QuizQuestion] = [
        QuizQuestion(id: "cc_09_q1", question: "You're the loan officer. An applicant has a 780 credit score, but existing debt payments already eat 55% of their monthly income. Approve or deny?",
            options: ["Approve — a 780 score is elite, the rest is noise", "Deny — capacity is missing: their income can't realistically absorb another payment", "Approve, but make them promise to budget better", "Deny — anyone carrying any debt is a bad risk"],
            correctIndex: 1,
            explanation: "Lenders weigh the '5 Cs': Character (history), Capacity (income vs payments), Capital (savings), Conditions, and Collateral. A great score can't fix a 55% debt load — capacity is the C that kills this application.",
            difficulty: .easy,
            optionExplanations: [
                "A 780 proves they've PAID reliably — it can't prove they can afford MORE. With 55% of income already committed, there's no room for your loan.",
                "Right — capacity is the killer C here. Character (the 780) is great, but income already 55% consumed by debt payments leaves no realistic room for another.",
                "Promises aren't underwriting — lenders approve on numbers, not intentions. The numbers say their income is already spoken for.",
                "Carrying debt isn't disqualifying — most approved borrowers have some. The problem is the PROPORTION: 55% of income is far past safe limits."
            ]),
        QuizQuestion(id: "cc_09_q2", question: "What's the difference between a secured and an unsecured loan?",
            options: ["Secured loans charge no interest", "Secured loans are backed by collateral the lender can take if you stop paying — which is why they carry lower rates", "Unsecured loans never have to be repaid", "Secured loans skip the credit check"],
            correctIndex: 1,
            explanation: "Mortgages and car loans are secured — stop paying and the lender takes the house or car, so their risk (and your rate) is lower. Credit cards and personal loans are unsecured — no collateral means higher rates. Risk to the lender always shows up in your interest rate.",
            difficulty: .medium,
            optionExplanations: [
                "Secured loans absolutely charge interest — just less of it, because the collateral shrinks the lender's risk.",
                "Right — collateral (the house, the car) backs the loan, so the lender's downside is covered and your rate drops. Unsecured credit charges more because there's nothing to take.",
                "Every loan must be repaid — unsecured just means no specific asset is pledged. Default still brings collections, lawsuits, and credit wreckage.",
                "Credit checks happen for both — collateral reduces the lender's risk; it doesn't replace knowing whether you pay your bills."
            ]),
        QuizQuestion(id: "cc_09_q3", question: "Your gross monthly income is $4,000 and your total monthly debt payments are $1,800. Most lenders require DTI under 43%. Do you qualify?",
            options: ["Yes — your DTI is 25%", "No — your DTI is 45%, above the ceiling", "Yes — DTI only counts mortgage payments", "No — having any debt disqualifies you"],
            correctIndex: 1,
            explanation: "DTI = $1,800 ÷ $4,000 = 45%. That's above the typical 43% ceiling, so most lenders decline — even with a great credit score. These hard underwriting limits exist regardless of your FICO. Paying down debt or raising income are the only two levers.",
            difficulty: .hard,
            optionExplanations: [
                "Check the division — $1,800 ÷ $4,000 is 45%, not 25%. A 25% DTI would mean only $1,000 in monthly payments.",
                "Right — $1,800 ÷ $4,000 = 45%, over the typical 43% ceiling. These underwriting limits hold regardless of credit score; pay down debt or raise income.",
                "DTI counts ALL monthly debt payments — cards, car, student loans, and the proposed housing payment. Cherry-picking the mortgage isn't how lenders calculate it.",
                "Debt itself doesn't disqualify — almost every borrower has some. The ratio is what matters, and 45% is just past the line."
            ]),
    ]

    private static let cc10: [QuizQuestion] = [
        QuizQuestion(id: "cc_10_q1", question: "Your friend's loan application says 'co-signer required.' If you sign, what are you legally agreeing to?",
            options: ["To vouch for their character, like a reference", "To pay your half if they can't cover the whole payment", "To pay the entire loan — every dollar — if they don't", "To be contacted before the lender takes any action against them"],
            correctIndex: 2,
            explanation: "A co-signer is a full debtor from day one — equally responsible for the entire balance, not a share of it. If payments stop, the lender can come straight after the co-signer, and in many states doesn't have to sue the borrower first. The loan and every payment (or miss) also appear on the co-signer's credit report.",
            difficulty: .easy,
            optionExplanations: [
                "That's exactly the misunderstanding co-signing trades on — a reference costs nothing if things go wrong. A co-signature is a binding promise to PAY, enforceable in court.",
                "There is no 'half' — co-signed liability isn't split. Both signers each owe 100% of the balance, and the lender collects from whichever one is easier to collect from.",
                "Right — full liability for the whole debt. The lender asked for your signature precisely because their underwriting didn't trust the borrower to repay alone.",
                "No courtesy call is required — the first sign of trouble is often a late mark already sitting on YOUR credit report. Visibility only exists if you demand account access up front."
            ]),
        QuizQuestion(id: "cc_10_q2", question: "What's the key difference between being an AUTHORIZED USER on someone's credit card and CO-SIGNING their loan?",
            options: ["They're the same thing with different names", "An authorized user can use the account but owes nothing; a co-signer may never touch the money but owes everything", "An authorized user owes the debt; a co-signer doesn't", "Co-signing builds your credit faster, so it's the better deal"],
            correctIndex: 1,
            explanation: "Authorized user: you can spend on the card and inherit its payment history, but you have zero legal obligation to pay. Co-signer: you're fully liable for the entire debt even if you never used a cent of it. AU status is the classic zero-risk teen credit-building move; co-signing is the opposite end of the risk scale.",
            difficulty: .medium,
            optionExplanations: [
                "The names mark opposite ends of the risk scale — one borrows someone's good history for free, the other takes on their entire debt.",
                "Right — AU gets the benefit (inherited history) with none of the liability; a co-signer gets all of the liability, often with none of the benefit.",
                "Exactly backwards — the authorized user owes nothing and can't be pursued for the balance. The co-signer is the one the collection calls come for.",
                "Both can add history to your report, but 'faster' isn't the test — AU builds credit at zero risk, while co-signing stakes your score and your wallet on someone else's behavior."
            ]),
        QuizQuestion(id: "cc_10_q3", question: "You earn $5,000/month gross with $1,100 in monthly debt payments. You co-sign a friend's $400/month car loan and they never miss a payment. When YOU apply for a mortgage, what debt-to-income ratio does the lender see?",
            options: ["22% — the co-signed loan isn't yours", "30% — the $400 counts as your payment, perfect record or not", "8% — only the co-signed loan counts", "0% — co-signed debts don't appear on credit reports"],
            correctIndex: 1,
            explanation: "($1,100 + $400) ÷ $5,000 = 30%. The co-signed payment counts in YOUR debt-to-income ratio for the life of the loan, because legally it's your obligation — the lender doesn't care that your friend has been flawless. This is the quiet cost of co-signing: it can shrink your own borrowing power for years even when nothing goes wrong.",
            difficulty: .hard,
            optionExplanations: [
                "22% is the math WITHOUT the co-signed loan ($1,100 ÷ $5,000) — but you signed for that $400, so underwriting counts it as yours. Perfect payment history doesn't remove the obligation.",
                "Right — ($1,100 + $400) ÷ $5,000 = 30%. The co-signed payment rides in your DTI for the loan's whole life, quietly shrinking your own borrowing power even when nothing goes wrong.",
                "8% counts ONLY the co-signed loan ($400 ÷ $5,000) and forgets your own $1,100 — lenders add every monthly obligation together, yours and co-signed alike.",
                "Co-signed loans absolutely appear on your credit report — that's half the point of requiring a co-signer. The lender wants your report on the hook, not just your goodwill."
            ]),
    ]

    // MARK: - First Job

    private static let fj01: [QuizQuestion] = [
        QuizQuestion(id: "fj_01_q1", question: "What is the difference between gross pay and net pay?",
            options: ["They are the same thing", "Gross = total earnings before deductions; net = what you actually take home after taxes and deductions", "Net is always higher than gross", "Gross only includes tips"],
            correctIndex: 1,
            explanation: "Gross pay is what you earn. Net pay is what hits your bank. The difference is taxes (federal, state, FICA) plus any deductions for health insurance or 401k. Always budget around net — that's your real income.",
            difficulty: .easy,
            optionExplanations: [
                "They look the same until your first paycheck arrives smaller than expected — that gap is the deductions. Gross is the headline number; net is what actually lands.",
                "Right — gross is what you earn, net is what you keep, and the gap is taxes and deductions; budget from net, the only number that pays bills.",
                "Easy to flip the labels, but net is gross AFTER subtractions — it can only be smaller. Think of a fishing net: it catches what's left.",
                "Tips are part of gross pay, not the whole thing. Gross means ALL earnings — wages, overtime, tips — before anything is taken out."
            ]),
        QuizQuestion(id: "fj_01_q2", question: "You earn $15/hour × 40 hours = $600 gross. If withholdings total FICA (7.65%), federal tax (12%), and state tax (3%), roughly what's your net pay?",
            options: ["$600", "$540", "$465", "$400"],
            correctIndex: 2,
            explanation: "Do the math the stub does: 7.65% + 12% + 3% = 22.65% withheld. $600 × 0.7735 ≈ $464 — about $465. Real-world note: actual federal withholding on $600/week is usually lower than a flat 12% thanks to the standard deduction, so your real check lands a bit higher — but always compute from the rates on YOUR stub.",
            difficulty: .medium,
            optionExplanations: [
                "$600 is your gross — picking it means ignoring withholding entirely. The check that hits your account is always smaller than the wage math.",
                "$540 comes from knocking off only about 10% — one tax, not all three. Stack them: 7.65 + 12 + 3 = 22.65% withheld.",
                "Right — 22.65% withheld leaves $600 × 0.7735 ≈ $465; net pay is a math problem, not a mystery, so always run your stub's actual rates.",
                "$400 assumes a third of your check vanishes — that's overshooting. These rates total 22.65%, leaving about $465, not $400."
            ]),
        QuizQuestion(id: "fj_01_q3", question: "Your paystub shows a 'pre-tax 401k contribution' of $50. How does this affect your federal income tax?",
            options: ["No effect — it's your money either way", "It reduces your taxable income by $50, lowering your federal income tax", "It increases your taxes since it's extra income", "It's taxed at a special 401k rate"],
            correctIndex: 1,
            explanation: "Pre-tax 401k contributions reduce your taxable income. If you contribute $50 and are in the 12% bracket, you save $6 in federal taxes. This is why contributing to a traditional 401k effectively costs less than the contribution amount.",
            difficulty: .hard,
            optionExplanations: [
                "Feels logical — it's your money either way. But WHERE it goes changes taxes: pre-tax contributions come out before the IRS counts your income.",
                "Right — pre-tax means the IRS taxes $50 less of your income, so a $50 contribution only costs about $44 of take-home in the 12% bracket.",
                "Backwards — contributions aren't extra income, they're income you redirected before taxes. Your taxable income goes DOWN by $50, not up.",
                "There's no special 401k rate going in — pre-tax money simply skips income tax now and gets taxed later, when you withdraw in retirement."
            ]),
    ]

    private static let fj02: [QuizQuestion] = [
        QuizQuestion(id: "fj_02_q1", question: "What percentage of people accept a job offer without negotiating salary?",
            options: ["About 10%", "About 25%", "About 50%", "About 68%"],
            correctIndex: 3,
            explanation: "~68% of people accept the first offer. But studies show most employers expect negotiation and have a salary range. Even a $2,000–$5,000 first-year raise compounds to $100,000+ more over a 40-year career due to percentage raises building on a higher base.",
            difficulty: .easy,
            optionExplanations: [
                "If only — 10% would mean almost everyone negotiates. The reality is the opposite: most people take the first number offered.",
                "Still too optimistic. Negotiating feels risky, so most people skip it — far more than a quarter.",
                "Half would already be a lot of money left on the table. The real number is higher — accepting without negotiating is the default, not the exception.",
                "Right — about 68% never counter, while employers usually hold a range expecting one; just asking puts you in the minority that gets paid more."
            ]),
        QuizQuestion(id: "fj_02_q2", question: "What's the most effective strategy before negotiating salary?",
            options: ["Ask for the maximum possible", "Research market rates on Glassdoor, LinkedIn, and Bureau of Labor Statistics, then anchor high with a specific number", "Mention you have other offers (even if you don't)", "Wait for the employer to give their best offer first"],
            correctIndex: 1,
            explanation: "Data beats gut feeling in negotiation. Research what the role pays in your market at your experience level, then anchor at the top of the range. Specific numbers (e.g., '$67,500') signal research and confidence.",
            difficulty: .medium,
            optionExplanations: [
                "The 'shoot for the moon' instinct backfires without data — a number you can't justify reads as unserious. Research first, then aim high WITH receipts.",
                "Exactly — data beats vibes in negotiation, and a specific researched number like $67,500 signals you know what the role pays.",
                "Bluffing about offers is a trap — if they call it, your credibility is gone. Real market data gives you the same leverage without the lie.",
                "Waiting feels polite, but whoever anchors first shapes the range. Going second means negotiating inside THEIR number, not yours."
            ]),
        QuizQuestion(id: "fj_02_q3", question: "You're offered $55,000. You counter with $62,000. They come back with $59,000. Should you accept?",
            options: ["Always accept immediately to show you're easy to work with", "Consider accepting, or ask for non-salary benefits if they won't move on base", "Demand $62,000 or walk away", "Never accept a counter-offer"],
            correctIndex: 1,
            explanation: "$59k vs $55k = $4,000/year more. If salary is capped, negotiate total comp: signing bonus, extra PTO, remote work, professional development budget, earlier review. Companies often have flexibility in non-salary benefits even when salary is fixed.",
            difficulty: .hard,
            optionExplanations: [
                "The 'be agreeable' instinct costs real money — instant acceptance signals you'd have taken less. A short pause and one more ask is normal, not rude.",
                "Right — $59k is $4,000 a year over the original, and if base is capped, PTO, bonus, or remote days are still on the table.",
                "Ultimatums feel strong but turn a $4k win into a standoff. They moved $4,000 toward you — that's negotiation working, not failing.",
                "A blanket 'never accept' rule mistakes stubbornness for strategy. The question is whether $59k plus benefits meets your researched market value."
            ]),
    ]

    private static let fj03: [QuizQuestion] = [
        QuizQuestion(id: "fj_03_q1", question: "How long do recruiters typically spend reviewing a resume on first glance?",
            options: ["2 minutes", "30 seconds", "7 seconds", "5 minutes"],
            correctIndex: 2,
            explanation: "Eye-tracking research shows recruiters spend about 7 seconds on initial resume review. Your name, current role, last company, and experience must be immediately visible. Clarity beats cleverness.",
            difficulty: .easy,
            optionExplanations: [
                "Two minutes is what we WISH recruiters spent. With hundreds of resumes per posting, the first pass is a skim measured in seconds.",
                "Closer, but still too generous — eye-tracking studies clock the first pass at about 7 seconds. Your top third has to do all the work.",
                "Right — about 7 seconds on first glance, which is why your name, role, and results need to land instantly; clarity beats cleverness.",
                "Five minutes happens only AFTER you survive the 7-second skim. Design for the skim first; depth matters later."
            ]),
        QuizQuestion(id: "fj_03_q2", question: "What is an ATS (Applicant Tracking System) and why does it matter?",
            options: ["A type of resume format", "Software that scans resumes for keywords before a human sees them — most resumes at large companies get filtered out here", "A background check service", "An interview scheduling tool"],
            correctIndex: 1,
            explanation: "Most large companies use ATS to filter resumes automatically. If your resume doesn't include the right keywords from the job description, a human never sees it. Tailor your resume language to match each job posting.",
            difficulty: .medium,
            optionExplanations: [
                "Tempting guess from the name, but ATS isn't a format — it's the software gatekeeper that reads your resume before any human does.",
                "Right — ATS software filters most resumes out on keywords alone, so mirroring the job posting's language is how you reach a human.",
                "Background checks come at the END of hiring. ATS sits at the very start — it decides whether a person ever sees your resume at all.",
                "Scheduling tools exist, but that's not ATS. The stakes are bigger: ATS is the filter that screens you in or out before interviews even exist."
            ]),
        QuizQuestion(id: "fj_03_q3", question: "Four resume bullets for the same role. Which one gets the interview?",
            options: ["'Responsible for managing social media accounts'", "'Grew Instagram following 40% in 3 months by creating weekly Reels'", "'Hardworking team player passionate about marketing'", "'Experienced in all aspects of social media'"],
            correctIndex: 1,
            explanation: "Quantified achievements beat vague responsibilities every time. '40% in 3 months' proves impact and is verifiable. Recruiters see 'responsible for' and 'team player' on every resume — a specific result is what makes them stop scrolling.",
            difficulty: .hard,
            optionExplanations: [
                "'Responsible for' describes a chore, not a result — every applicant managed SOMETHING. Recruiters skim past duty-language on autopilot.",
                "Right — '40% in 3 months' is specific, verifiable proof of impact, and proof is what stops a recruiter mid-skim.",
                "'Hardworking team player' is on practically every resume, which makes it invisible. Adjectives claim; numbers prove.",
                "'All aspects' sounds comprehensive but says nothing checkable. Vague breadth loses to one sharp, measurable win every time."
            ]),
    ]

    private static let fj04: [QuizQuestion] = [
        QuizQuestion(id: "fj_04_q1", question: "Company A offers $60k salary, no benefits. Company B offers $52k with full health insurance, 401k match, and 20 PTO days. Which is likely the better offer?",
            options: ["Company A — higher salary always wins", "Company B — benefits can add $8k–$15k+ in real value", "They're equal", "Always choose base salary over benefits"],
            correctIndex: 1,
            explanation: "Health insurance alone can be worth $5k–$10k/year. Add 401k match (~$1,500) and PTO value and Company B's total compensation likely exceeds Company A's. Always calculate total comp, not just base.",
            difficulty: .easy,
            optionExplanations: [
                "The bigger headline number is magnetic — but $60k with zero benefits means buying your own health insurance, easily $5k–$10k a year out of pocket.",
                "Right — insurance, match, and PTO are real money, so B's total compensation likely beats A's bigger headline salary.",
                "Calling them equal skips the math. Benefits aren't decoration — priced out, B's package is likely worth thousands more per year.",
                "An 'always' rule is the trap — salary is just one line of total comp. Sometimes base wins, but only the full calculation can tell you."
            ]),
        QuizQuestion(id: "fj_04_q2", question: "What does it mean when a job offer says '401k vesting schedule: 3 years cliff vesting'?",
            options: ["You can access the 401k after 3 months", "The employer's contributions become yours only after you stay 3 years — leave before then and you forfeit the match", "You must contribute for 3 years before the account opens", "It means the 401k earns 3% annually"],
            correctIndex: 1,
            explanation: "Vesting schedules protect companies from employees taking the match and immediately leaving. Cliff vesting: 0% until year 3, then 100%. Graded vesting: 20% per year. Understand this before accepting — it affects when you can leave.",
            difficulty: .medium,
            optionExplanations: [
                "Easy to misread '3 years' as a short waiting period for access. Cliff vesting is harsher: leave at 2 years 11 months and the entire match vanishes.",
                "Right — cliff vesting means the employer match is 0% yours until year 3, then 100%, so your exit timing has a real price tag.",
                "The account opens right away and your OWN contributions are always yours — vesting only governs the EMPLOYER'S money and when it becomes yours.",
                "Vesting has nothing to do with returns — it's an ownership timeline for employer contributions, not an interest rate."
            ]),
        QuizQuestion(id: "fj_04_q3", question: "You're comparing two job offers. How do you calculate 'total compensation' for comparison?",
            options: ["Just compare base salaries", "Add: base salary + employer 401k match + health insurance value + equity + PTO value + bonuses + other perks", "Multiply salary by benefits multiplier", "Use only the numbers in the offer letter"],
            correctIndex: 1,
            explanation: "Total comp = everything. For tech roles, equity (stock options/RSUs) can dwarf base salary. For traditional roles, benefits, match, and bonus matter most. Tools like levels.fyi and LinkedIn Salary can help benchmark total comp.",
            difficulty: .hard,
            optionExplanations: [
                "Comparing bases alone feels clean, but it ignores thousands in match, insurance, equity, and PTO — the smaller salary can easily be the richer offer.",
                "Right — total comp is everything added up, and for some roles the non-salary pieces are worth more than the base itself.",
                "There's no magic multiplier — benefits have actual dollar values you can look up and add. Real arithmetic beats a made-up factor.",
                "Offer letters often omit the value of insurance, equity, and PTO. You have to price those yourself — tools like levels.fyi help benchmark."
            ]),
    ]

    private static let fj05: [QuizQuestion] = [
        QuizQuestion(id: "fj_05_q1", question: "If you earn freelance income, when do you typically need to pay taxes?",
            options: ["Only when you file in April", "Quarterly estimated taxes (April, June, September, January)", "Weekly to the IRS", "Only if you earn over $50,000"],
            correctIndex: 1,
            explanation: "The IRS expects quarterly estimated tax payments if you expect to owe $1,000+ for the year. Missing these triggers underpayment penalties. Deadlines: April 15, June 15, September 15, and January 15.",
            difficulty: .easy,
            optionExplanations: [
                "April-only thinking comes from W-2 life, where an employer withholds all year. Freelancers ARE their own withholding — the IRS wants its cut quarterly.",
                "Right — freelancers prepay quarterly (April, June, September, January) once they expect to owe $1,000+, or underpayment penalties kick in.",
                "Weekly would be brutal, and it's not the rule. The IRS asks for four estimated payments a year — quarterly, not constantly.",
                "There's no $50,000 free pass — the trigger is expecting to owe about $1,000 in tax for the year, which a few thousand in profit can hit."
            ]),
        QuizQuestion(id: "fj_05_q2", question: "As a freelancer, self-employment tax is 15.3%. But you can deduct half of it. If you earned $20,000 freelance, roughly how much SE tax can you deduct?",
            options: ["$765", "$1,530", "$3,060", "$0 — there's no deduction"],
            correctIndex: 1,
            explanation: "Back-of-napkin: $20,000 × 15.3% = $3,060, and you deduct half ($1,530). The real computation is slightly less because SE tax applies to 92.35% of net earnings: $20,000 × 0.9235 × 15.3% ≈ $2,826, so the deductible half is ≈ $1,413. Either way, that above-the-line deduction reduces your AGI and partially offsets paying both employee and employer FICA.",
            difficulty: .medium,
            optionExplanations: [
                "$765 is half of just the 7.65% employee-side FICA — but SE tax is BOTH halves, 15.3%. Half of $3,060 is $1,530.",
                "Right — $20,000 × 15.3% ≈ $3,060 and you deduct half, about $1,530 (precisely ≈$1,413 after the 92.35% adjustment).",
                "$3,060 is the full SE tax bill, not the deduction. You owe all of it — but only HALF of it is deductible from your income.",
                "The deduction is real — the employer half of SE tax comes off your income, the IRS's nod to you playing both employer and employee."
            ]),
        QuizQuestion(id: "fj_05_q3", question: "What is the main tax advantage of electing S-Corp status as a self-employed person?",
            options: ["S-Corps pay no federal taxes", "You can split income into salary (subject to SE tax) and distributions (not subject to SE tax), potentially saving thousands", "S-Corps get lower income tax rates", "S-Corps don't have to file quarterly"],
            correctIndex: 1,
            explanation: "S-Corp election lets you pay yourself a 'reasonable salary' (subject to 15.3% SE tax) and take remaining profit as distributions (not subject to SE tax). At $100k net profit, this can save $5k–$15k in SE taxes annually.",
            difficulty: .hard,
            optionExplanations: [
                "'No federal taxes' misreads pass-through status — S-Corp profits still land on your personal return. The structure changes WHICH tax, not whether.",
                "Right — salary pays SE tax, distributions don't, and that split can save thousands once profits are high enough to justify the paperwork.",
                "S-Corps don't get a discount rate — income passes through to your ordinary brackets. The savings come from the salary/distribution split.",
                "Quarterly obligations don't disappear with an S — estimated taxes and payroll filings still apply. If anything, the paperwork grows."
            ]),
    ]

    private static let fj06: [QuizQuestion] = [
        QuizQuestion(id: "fj_06_q1", question: "What does 'personal brand' mean in a professional context?",
            options: ["Your company's logo", "How you are perceived professionally — your reputation, expertise, and what you're known for", "Your clothing style at work", "Your personal social media presence only"],
            correctIndex: 1,
            explanation: "Personal brand = your professional reputation. It's what people say about you when you're not in the room. A strong brand opens doors that resumes alone can't — speaking invitations, job referrals, and media coverage.",
            difficulty: .easy,
            optionExplanations: [
                "Logos belong to companies — a personal brand is about YOU. It's the reputation that follows you between jobs.",
                "Right — your brand is what people say about you when you're not in the room, and it opens doors resumes can't.",
                "Style is the surface; brand is the substance. People remember what you're reliably great at, not what you wore.",
                "Social media is one channel, but brand is everything — how coworkers, bosses, and your network perceive your work, online and off."
            ]),
        QuizQuestion(id: "fj_06_q2", question: "Why does completing your LinkedIn profile matter so much for getting noticed?",
            options: ["It doesn't — recruiters only read resumes", "Recruiters search LinkedIn by keywords, and incomplete profiles barely surface in results", "A complete profile guarantees job offers", "It only matters once you have 10+ years of experience"],
            correctIndex: 1,
            explanation: "Recruiters search LinkedIn the way you search Google — by keywords. A complete profile (photo, headline, skills, experience) surfaces in far more of those searches, so a 20-minute profile update meaningfully changes how often opportunities find you.",
            difficulty: .medium,
            optionExplanations: [
                "Backwards — many recruiters find candidates on LinkedIn BEFORE any resume exists. An empty profile means you're invisible to that whole channel.",
                "Right — search visibility is the mechanism. Complete profiles surface in recruiter searches; incomplete ones effectively don't exist.",
                "Nothing guarantees offers. A complete profile gets you FOUND — what happens next still depends on your skills and interviews.",
                "Opposite — early-career is when LinkedIn matters most, because you don't yet have a network or reputation doing that work for you."
            ]),
        QuizQuestion(id: "fj_06_q3", question: "Why is professional networking important even before you need a job?",
            options: ["It isn't — only cold applications work", "A large share of jobs are filled through referrals; building relationships before you need them is strategic", "Networking is only for executives", "It helps companies, not employees"],
            correctIndex: 1,
            explanation: "Recruiters and hiring managers consistently rank referrals as a top hiring channel. Building relationships when you don't need anything creates genuine connections. When you do need a job, you have warm introductions instead of cold applications.",
            difficulty: .hard,
            optionExplanations: [
                "Cold applications feel like the official path, but most roles are filled through people. Applying without connections is the hardest mode.",
                "Right — a huge share of jobs are filled through people, so relationships built BEFORE you need them become warm intros when you do.",
                "Waiting until you're an executive misses the point — networks compound like money, and starting early is the advantage.",
                "Networking is mutual — referrals get candidates hired faster AND into better-fitting roles. You're not doing companies a favor by staying invisible."
            ]),
    ]

    private static let fj07: [QuizQuestion] = [
        QuizQuestion(id: "fj_07_q1", question: "What is a major financial benefit of having multiple income streams?",
            options: ["You pay less taxes", "If one income source disappears, others provide financial stability", "You automatically qualify for better credit", "Side income is tax-free"],
            correctIndex: 1,
            explanation: "Income diversification is risk management. If your employer downsizes and side income covers 30% of your expenses, the impact of job loss is dramatically reduced. Multiple streams = financial resilience.",
            difficulty: .easy,
            optionExplanations: [
                "More streams usually means MORE tax paperwork, not less. The real win is resilience, not a tax break.",
                "Right — income diversification is risk management: one stream dying becomes an inconvenience instead of a crisis.",
                "Credit scores don't care how many income sources you have — they track how you handle debt. The benefit here is stability, not score points.",
                "Side income is fully taxable — the IRS wants its share from dollar one. Believing otherwise is how freelancers get surprise tax bills."
            ]),
        QuizQuestion(id: "fj_07_q2", question: "Surveys put typical side-hustle income around $500/month. For a teen with low expenses, what's the most powerful use of that money?",
            options: ["Spend it on lifestyle improvements", "Invest all of it — it compounds dramatically over time starting young", "Save half, spend half", "Use it for college tuition only"],
            correctIndex: 1,
            explanation: "$500/month invested at 7% from age 17 to 65 = over $2 million. Side hustle income for teens is unique because living costs are low — every dollar invested early compounds for 48 years.",
            difficulty: .medium,
            optionExplanations: [
                "Lifestyle upgrades feel earned, but they convert a once-in-a-lifetime compounding window into stuff. At 17, time is the superpower.",
                "Right — $500 a month at 7% from 17 to 65 compounds past $2 million, because low teen expenses make every dollar investable.",
                "Half-and-half sounds balanced, but teens already have most needs covered — this is the one life stage where near-total investing is realistic.",
                "College is one good use, not the only one — and locking every dollar to tuition ignores Roth IRAs and decades of compounding."
            ]),
        QuizQuestion(id: "fj_07_q3", question: "Which side hustle skill is most valuable for long-term income diversification?",
            options: ["Any skill that creates a scalable income stream — clients, content, or products you can serve/sell repeatedly without proportional time increase", "Physical labor gigs only (DoorDash, Instacart)", "Skills that pay the most per hour today", "Skills your employer doesn't know about"],
            correctIndex: 0,
            explanation: "Scalable side hustles (freelance writing, tutoring, digital products, consulting) allow income growth without proportional time. Trading time for dollars has a hard cap. Building skills that scale — clients, audience, products — compounds.",
            difficulty: .hard,
            optionExplanations: [
                "Right — scalable income breaks the time-for-money cap: products, content, and repeatable services grow without more hours.",
                "Gig apps pay today but cap hard — every dollar requires your hours. They're fine starts, terrible ceilings.",
                "Chasing today's top hourly rate optimizes the wrong variable — an hourly wage never scales past your available hours.",
                "Secrecy isn't a strategy — and many employers don't mind side work. The valuable skill is scalability, not stealth."
            ]),
    ]

    private static let fj08: [QuizQuestion] = [
        QuizQuestion(id: "fj_08_q1", question: "What's the most important thing to do in your first 90 days at a new job?",
            options: ["Ask for a raise immediately", "Show results, build relationships, understand the culture, and exceed initial expectations", "Keep your head down and say nothing", "Apply for other jobs as backup"],
            correctIndex: 1,
            explanation: "The first 90 days set your trajectory. Deliver on commitments, learn names, understand team priorities, and be known as reliable. New hires who impress early get more opportunities, better projects, and faster promotions.",
            difficulty: .easy,
            optionExplanations: [
                "Asking for a raise before proving value reads as entitled — leverage comes from delivered results, and you don't have any yet.",
                "Right — early reliability sets your trajectory: deliver, learn names, exceed expectations, and the best projects find you.",
                "Invisible isn't safe — heads-down silence reads as disengaged. You can be humble AND visible: ask questions, ship work, meet people.",
                "Job hunting on day one splits your energy when first impressions matter most. Win the 90 days first; options follow performance."
            ]),
        QuizQuestion(id: "fj_08_q2", question: "Your boss offers to pay for a professional certification ($1,500) as part of your benefits. Should you take it?",
            options: ["No — it benefits the company, not you", "Yes — employer-paid education is tax-free to you up to $5,250 and builds your market value", "Only if it's in your exact field", "Negotiate cash instead"],
            correctIndex: 1,
            explanation: "Up to $5,250 of employer educational assistance is tax-free per year. More importantly, certifications boost your market value and negotiating power at your next job review or when you leave. Always say yes to education benefits.",
            difficulty: .medium,
            optionExplanations: [
                "'Only helps the company' has it backwards — the certification lives on YOUR resume forever, and you take it to every future negotiation.",
                "Right — employer education money is tax-free to you up to $5,250 a year, and the credential raises your market value for good.",
                "Adjacent skills count too — credentials broaden what you can do next. A free $1,500 investment in your resume rarely needs to be exact-field.",
                "Companies almost never swap education budgets for cash — ask and you usually just lose the benefit. Take the credential; it outlasts the job."
            ]),
        QuizQuestion(id: "fj_08_q3", question: "How does your starting salary affect your earnings over a 40-year career?",
            options: ["Not much — raises reset everything", "Dramatically — every future percentage raise builds on your current base, so a higher starting salary compounds into $100k–$500k+ more over a career", "Only the last 10 years of salary matter for retirement", "Starting salary is negotiated away by year 3"],
            correctIndex: 1,
            explanation: "If two people both get 3% annual raises, the one starting at $60k ends at $195k while the $50k starter ends at $163k — a $32k/year difference by the end, never closing. Starting salary is the most important number you'll negotiate.",
            difficulty: .hard,
            optionExplanations: [
                "'Raises reset everything' is the comforting myth — but raises are PERCENTAGES of your base, so a low start gets dragged forward for decades.",
                "Right — every future raise multiplies your base, so a higher start compounds into six figures of extra career earnings.",
                "Retirement formulas vary, but your savings power all along depends on every year's salary — the early years absolutely count.",
                "Gaps don't self-correct by year 3 — both salaries grow by the same percentages, so the dollar gap actually WIDENS every year."
            ]),
    ]

    // MARK: - Crypto Zone

    private static let cz01: [QuizQuestion] = [
        QuizQuestion(id: "cz_01_q1", question: "What makes cryptocurrency different from traditional currency?",
            options: ["It's backed by gold", "It's decentralized — no single bank or government controls it", "It can only be used online", "It's anonymous and untraceable"],
            correctIndex: 1,
            explanation: "Crypto is decentralized — it runs on a distributed network with no central authority. No bank can freeze it, no government can print more Bitcoin (above its cap). This is the core innovation, not the price speculation.",
            difficulty: .easy,
            optionExplanations: [
                "Crypto isn't backed by gold — or anything physical. Its value comes from code-enforced scarcity and network trust.",
                "Right — decentralization is the real innovation: no bank or government controls the ledger or can print more Bitcoin.",
                "Online-only isn't the differentiator — most dollars are already digital. What's new is that no central authority sits in the middle.",
                "The anonymity myth trips people up — most blockchains are PUBLIC ledgers, and transactions are traceable forever. Pseudonymous, not invisible."
            ]),
        QuizQuestion(id: "cz_01_q2", question: "Bitcoin has been declared 'dead' by media over 470 times since 2010. What does this tell us?",
            options: ["Bitcoin is actually dead", "Predictions about disruptive technologies are often wrong; volatility ≠ failure", "Media is always right about finance", "Bitcoin will eventually go to zero"],
            correctIndex: 1,
            explanation: "From $0.01 to over $100,000 in about 15 years, with hundreds of 'death' declarations along the way. This teaches skepticism of dramatic predictions and shows that volatility is normal for early-stage technologies.",
            difficulty: .medium,
            optionExplanations: [
                "470 obituaries for something that has traded over $100k is the joke writing itself — being declared dead isn't the same as dying.",
                "Right — dramatic predictions about new tech are usually wrong, and volatility is what early-stage adoption looks like, not failure.",
                "If media finance calls were always right, those 470 death notices would have stuck. Treat headlines as sentiment, not truth.",
                "Maybe it eventually fails, maybe not — but 'will go to zero' is exactly the kind of confident prediction this track record warns against."
            ]),
        QuizQuestion(id: "cz_01_q3", question: "What percentage of your portfolio do most financial advisors recommend allocating to crypto (if any)?",
            options: ["50% or more for young investors", "30–40% as it's the future", "0–5%, due to extreme volatility and speculative nature", "Crypto should replace all other investments"],
            correctIndex: 2,
            explanation: "Even crypto-positive advisors recommend 1–5% max for most investors. Crypto's extreme volatility (60–80% drawdowns are normal) means large allocations can devastate a portfolio. Only invest what you can afford to lose entirely.",
            difficulty: .hard,
            optionExplanations: [
                "'Young = go all-in' confuses time horizon with risk tolerance — a 70% drawdown on half your portfolio hurts at any age.",
                "'It's the future' is a thesis, not an allocation. Even true believers cap positions, because 60–80% crashes are routine in crypto.",
                "Right — 0–5% keeps crypto's upside without letting a routine 70% drawdown wreck your whole plan; only risk what you can lose entirely.",
                "Replacing everything with crypto is concentration risk at maximum volume. Diversification exists because no single asset is a sure thing."
            ]),
    ]

    private static let cz02: [QuizQuestion] = [
        QuizQuestion(id: "cz_02_q1", question: "What is a blockchain?",
            options: ["A type of cryptocurrency", "A distributed digital ledger that records transactions across many computers — immutable and transparent", "A type of digital wallet", "A government database"],
            correctIndex: 1,
            explanation: "A blockchain is a chain of transaction records (blocks) distributed across thousands of computers. No single party controls it. Records can't be altered retroactively without redoing all subsequent blocks — making fraud extremely hard.",
            difficulty: .easy,
            optionExplanations: [
                "Easy mix-up — Bitcoin is a cryptocurrency that RUNS ON a blockchain. The blockchain is the ledger technology underneath.",
                "Right — a blockchain is a shared, tamper-resistant ledger copied across thousands of computers, with no single owner.",
                "Wallets store your keys; the blockchain stores the RECORD. One is your access, the other is the public ledger everyone shares.",
                "It's the opposite of a government database — no central administrator at all. The design exists to avoid one party holding the record."
            ]),
        QuizQuestion(id: "cz_02_q2", question: "What problem does blockchain's decentralization solve?",
            options: ["Makes transactions faster than banks", "Eliminates the need to trust a central authority — participants trust the math and code instead", "Creates new types of money", "Removes all transaction fees"],
            correctIndex: 1,
            explanation: "Traditionally you trust a bank to accurately record your balance. With blockchain, the record is maintained by thousands of nodes simultaneously — no single point of failure or corruption. Trust the math, not the institution.",
            difficulty: .medium,
            optionExplanations: [
                "Speed is a common sales pitch, but many blockchains are SLOWER than card networks. The breakthrough is removing the trusted middleman.",
                "Right — blockchain replaces 'trust the bank' with 'trust the math': thousands of nodes keep the same record honest.",
                "New money is an application, not the core fix. The underlying problem solved is needing a central party to keep honest records.",
                "Fees haven't vanished — network fees can spike past bank fees. Decentralization solves trust, not cost."
            ]),
        QuizQuestion(id: "cz_02_q3", question: "Bitcoin uses Proof of Work (PoW). Ethereum switched to Proof of Stake (PoS). What's the main difference?",
            options: ["PoW is faster than PoS", "PoW uses massive computational energy (mining); PoS uses staked collateral to validate — 99% more energy efficient", "PoS is less secure than PoW", "They produce identical results"],
            correctIndex: 1,
            explanation: "Bitcoin mining consumes more electricity than some countries. Ethereum's switch to PoS cut energy use by ~99.95%. PoS validators stake crypto as collateral (lose it if dishonest) vs PoW miners solving energy-intensive puzzles.",
            difficulty: .hard,
            optionExplanations: [
                "Intuition says the energy-hungry one must be faster — it's not. PoW is deliberately slow and costly; that cost IS the security.",
                "Right — PoW burns electricity to secure the chain; PoS locks up staked collateral instead, cutting energy use by roughly 99.95%.",
                "The 'PoS is weaker' debate exists, but it's not the MAIN difference — the defining gap is energy: mining hardware versus staked collateral.",
                "Identical results would make Ethereum's massive migration pointless — the switch cut energy use ~99.95%. The consensus mechanism matters."
            ]),
    ]

    private static let cz03: [QuizQuestion] = [
        QuizQuestion(id: "cz_03_q1", question: "What is Bitcoin's maximum supply?",
            options: ["Unlimited", "1 billion BTC", "21 million BTC", "100 million BTC"],
            correctIndex: 2,
            explanation: "Only 21 million Bitcoin will ever exist — it's hard-coded into the protocol. Nearly 20 million of the 21 million cap have already been mined. The scarcity is programmatic and enforced by math, unlike fiat currency that can be printed infinitely.",
            difficulty: .easy,
            optionExplanations: [
                "Unlimited is fiat's property, not Bitcoin's — the hard cap is the entire point. Scarcity is written into the protocol.",
                "A billion sounds suitably huge, but the cap is far tighter: 21 million, ever. Tight supply is core to the design.",
                "Right — 21 million, hard-coded, with nearly 20 million already mined; the scarcity is math, not policy.",
                "100 million is off by about 5x — the cap is 21 million BTC. (Each coin splits into 100 million satoshis, which may be the source of the mix-up.)"
            ]),
        QuizQuestion(id: "cz_03_q2", question: "What is a Bitcoin halving and why does it matter?",
            options: ["Bitcoin's price is cut in half", "The reward miners receive per block is cut in half approximately every 4 years, reducing new supply", "Bitcoin splits into two currencies", "Transaction fees double"],
            correctIndex: 1,
            explanation: "Every ~210,000 blocks (~4 years), the block reward halves. From 50 BTC → 25 → 12.5 → 6.25 → 3.125. Less new supply being created while demand potentially grows creates price pressure. Historically correlates with bull runs 12–18 months later.",
            difficulty: .medium,
            optionExplanations: [
                "Natural guess from the name, but the halving cuts the MINING REWARD, not the price — historically price has often risen afterward.",
                "Right — every ~4 years the per-block reward halves, throttling new supply while demand does whatever it wants.",
                "That's a fork, not a halving — splits like Bitcoin Cash are a different event entirely. Halving just shrinks the block reward.",
                "Fees don't double on a schedule — they float with network demand. The halving only touches the new-coin reward miners earn."
            ]),
        QuizQuestion(id: "cz_03_q3", question: "About 3–4 million Bitcoin are estimated to be permanently lost. What effect does this have on effective supply?",
            options: ["No effect — lost coins can be recovered eventually", "It reduces circulating supply below 21 million, making remaining coins relatively scarcer", "Lost coins are automatically reissued by miners", "It increases inflation"],
            correctIndex: 1,
            explanation: "Lost Bitcoin (forgotten passwords, dead owners, early mining waste) reduces the actual circulating supply permanently. Of the ~19.7M mined, only ~15–17M are actively circulating. This makes each accessible Bitcoin somewhat scarcer than the 21M cap suggests.",
            difficulty: .hard,
            optionExplanations: [
                "Without the keys, recovery is mathematically off the table — there's no password-reset desk in a decentralized system. Lost means lost.",
                "Right — lost coins shrink the real circulating supply below 21 million, making accessible Bitcoin scarcer than the cap suggests.",
                "No reissue mechanism exists — miners mint new coins on the fixed schedule only. Nobody, including miners, can resurrect lost ones.",
                "Backwards — removing coins from circulation is deflationary pressure. Fewer available coins means MORE scarcity, not inflation."
            ]),
    ]

    private static let cz04: [QuizQuestion] = [
        QuizQuestion(id: "cz_04_q1", question: "You keep $2,000 of crypto on an exchange. Overnight, the exchange freezes all withdrawals — it's happened (FTX, Celsius). What does 'not your keys, not your coins' mean here?",
            options: ["Nothing — exchange deposits are FDIC-insured like a bank", "The exchange holds the private keys, so it controls — and can lose — your crypto", "Your crypto is safe as long as your password is strong", "A court will force them to return it within days"],
            correctIndex: 1,
            explanation: "Crypto on an exchange is an IOU — the exchange holds the keys. FTX collapsed with $8 billion of customer funds, and no FDIC insurance applies. Self-custody (your own wallet, your own keys) is the only version where you actually control your coins.",
            difficulty: .easy,
            optionExplanations: [
                "The FDIC-like safety assumption is the expensive myth here — no US deposit insurance covers crypto on an exchange. FTX proved it with $8 billion.",
                "Right — whoever holds the private keys holds the coins, and on an exchange that's them, not you.",
                "Your password protects your LOGIN, not the coins — the exchange holds the actual keys. If they freeze or fail, a strong password is irrelevant.",
                "Courts move in years, not days — FTX customers waited through long bankruptcy proceedings for recoveries. Prevention beats litigation."
            ]),
        QuizQuestion(id: "cz_04_q2", question: "What is a hardware wallet and why is it the safest storage?",
            options: ["A wallet app on your phone", "A physical device (like a USB drive) that stores your private keys offline, away from internet hackers", "A paper with your password written on it", "Your bank's crypto custody service"],
            correctIndex: 1,
            explanation: "Hardware wallets (Ledger, Trezor) keep private keys on an air-gapped physical device. Hackers can't steal what's never connected to the internet. For any significant crypto holding, hardware wallet = non-negotiable.",
            difficulty: .medium,
            optionExplanations: [
                "Phone apps are hot wallets — convenient but internet-connected, which means phishable and hackable. Hardware wallets stay offline by design.",
                "Right — keys on an offline device can't be phished or remotely hacked; for serious holdings, cold storage is the standard.",
                "Paper with secrets written down is a backup METHOD, not a hardware wallet — and risky if it's your only line of defense.",
                "Bank custody just recreates the exchange problem — someone else holds your keys. A hardware wallet means YOU hold them, offline."
            ]),
        QuizQuestion(id: "cz_04_q3", question: "Your hardware wallet is destroyed in a fire. Your crypto is gone — true or false?",
            options: ["True — the device is the wallet", "False — your seed phrase (12–24 words) can restore access on any compatible wallet device", "True — without the device, access is impossible", "False — the exchange automatically restores it"],
            correctIndex: 1,
            explanation: "The seed phrase IS your wallet. The hardware device is just a convenient interface. Memorize or securely store your 12–24 word seed phrase offline (never digital). Anyone with your seed phrase has your crypto. Protect it like cash.",
            difficulty: .hard,
            optionExplanations: [
                "Feels true — the device seems like the vault. But it's just an interface; the 12–24 word seed phrase is the actual wallet.",
                "Right — the seed phrase IS the wallet: restore it on any compatible device and your crypto is back.",
                "Access lives in the seed phrase, not the silicon. Burned device plus intact seed phrase equals full recovery.",
                "Exchanges can't restore self-custodied wallets — they were never involved. Only your seed phrase brings the coins back."
            ]),
    ]

    private static let cz05: [QuizQuestion] = [
        QuizQuestion(id: "cz_05_q1", question: "What is DeFi (Decentralized Finance)?",
            options: ["A government-backed crypto program", "Financial services (lending, borrowing, trading) built on blockchain without traditional banks or intermediaries", "A type of stablecoin", "Crypto regulated by the Federal Reserve"],
            correctIndex: 1,
            explanation: "DeFi uses smart contracts to provide financial services — lending, borrowing, trading, earning yield — without banks. No credit checks, no gatekeepers. Anyone with a wallet and crypto can participate, anywhere in the world.",
            difficulty: .easy,
            optionExplanations: [
                "'Decentralized' and 'government-backed' are opposites — DeFi is specifically finance WITHOUT institutional gatekeepers.",
                "Right — DeFi rebuilds lending, borrowing, and trading as smart contracts, with no bank in the middle.",
                "Stablecoins are tokens USED in DeFi, not DeFi itself — the term covers the whole ecosystem of bankless financial services.",
                "Fed regulation would make it centralized finance. DeFi's defining feature is that code, not a regulator or bank, runs the service."
            ]),
        QuizQuestion(id: "cz_05_q2", question: "What is 'liquidity providing' in DeFi?",
            options: ["Buying lots of crypto at once", "Depositing pairs of tokens into a liquidity pool to enable trading, earning fees in return", "Providing loans to other users", "Mining new cryptocurrency"],
            correctIndex: 1,
            explanation: "DEXs (decentralized exchanges) use liquidity pools instead of order books. You deposit equal values of two tokens (e.g., ETH + USDC); traders swap against your pool. You earn a % of every trade. Risk: impermanent loss if prices diverge significantly.",
            difficulty: .medium,
            optionExplanations: [
                "Buying a lot at once is just... buying. Liquidity providing means DEPOSITING token pairs into a pool that other people trade against.",
                "Right — you stock the pool traders swap against and earn a slice of every trade, with impermanent loss as the catch.",
                "Lending is a different DeFi activity with its own protocols — liquidity providing specifically feeds trading pools on DEXs.",
                "Mining secures a blockchain and mints coins — liquidity providing earns trading fees from a pool. Different machines, different rewards."
            ]),
        QuizQuestion(id: "cz_05_q3", question: "What is 'smart contract risk' in DeFi?",
            options: ["The risk of losing your private keys", "Code vulnerabilities in smart contracts that hackers can exploit to drain funds", "Regulatory risk from governments", "The risk that crypto prices fall"],
            correctIndex: 1,
            explanation: "Smart contracts are code, and code can have bugs. $3–4 billion in DeFi funds were exploited in 2022 alone through contract vulnerabilities. Even audited protocols get hacked. DeFi yields reflect these real risks — higher yield = higher risk.",
            difficulty: .hard,
            optionExplanations: [
                "Key loss is real but it's CUSTODY risk — smart contract risk is the protocol's code itself failing, even when your keys are perfect.",
                "Right — smart contracts are code, code has bugs, and billions have been drained through exploits even in audited protocols.",
                "Regulatory risk is its own category — smart contract risk is narrower and more technical: exploitable bugs in the protocol's code.",
                "Price risk exists everywhere in crypto — smart contract risk is the extra DeFi-specific layer: the code holding your funds can be hacked."
            ]),
    ]

    private static let cz06: [QuizQuestion] = [
        QuizQuestion(id: "cz_06_q1", question: "What does an NFT actually prove?",
            options: ["Exclusive ownership of the digital file itself", "Ownership of a token on a blockchain linked to a digital asset — not necessarily the file or copyright", "That the content can never be copied", "A legally binding contract with the artist"],
            correctIndex: 1,
            explanation: "An NFT is a blockchain receipt proving you own that specific token. The actual image/file usually lives on a server — and can be copied by anyone. You own the token, not necessarily the copyright or the file. This is a common misunderstanding.",
            difficulty: .easy,
            optionExplanations: [
                "The intuitive trap — owning the token feels like owning the file. But the image usually lives on a server and anyone can copy it.",
                "Right — an NFT is a blockchain receipt for a token POINTING at an asset, not the file or the copyright itself.",
                "Nothing stops copying — right-click-save works fine. The blockchain only proves which wallet holds the official token.",
                "No contract with the artist comes built in — copyright stays with the creator unless explicitly transferred. You own the token, that's it."
            ]),
        QuizQuestion(id: "cz_06_q2", question: "NFT trading volume dropped ~97% from the 2022 peak. What does this suggest about the 2021–2022 NFT market?",
            options: ["NFTs were a legitimate long-term investment", "The market was largely speculation-driven with minimal real utility, leading to collapse when hype faded", "NFTs will recover quickly", "The drop was caused by government regulation"],
            correctIndex: 1,
            explanation: "Most 2021 NFTs have lost 95%+ of their value. The market was driven by FOMO and speculation, not fundamental utility. Real NFT use cases (gaming items, event tickets, IP rights) exist but are separate from the speculative art bubble.",
            difficulty: .medium,
            optionExplanations: [
                "'Legitimate long-term investment' is hard to square with a 97% volume collapse — assets with real utility don't evaporate when hype does.",
                "Right — when prices run on FOMO instead of utility, the market dies with the hype; most 2021 NFTs lost 95%+ of their value.",
                "A quick recovery is hope, not analysis — speculative bubbles rarely reflate to their peaks. Tulips never traded like 1637 again.",
                "Regulation makes a tidy villain, but no crackdown caused this — buyers simply stopped showing up once the hype faded."
            ]),
        QuizQuestion(id: "cz_06_q3", question: "What is 'wash trading' in NFT markets and why does it inflate apparent value?",
            options: ["Cleaning NFTs of fraudulent history", "An entity buying and selling NFTs to themselves using different wallets to artificially inflate prices and trading volume", "Trading NFTs for real-world items", "Illegal tax washing of crypto profits"],
            correctIndex: 1,
            explanation: "Wash trading: sell an NFT to your own wallet for $10k, then list it at $50k as 'previously sold for $10k.' Blockchain analysis firms estimate 50–95% of some NFT collections' volume was wash trading. Never assume on-chain prices reflect real demand.",
            difficulty: .hard,
            optionExplanations: [
                "The name suggests cleaning, but it's the opposite — wash trading DIRTIES the data by faking sales between one owner's wallets.",
                "Right — selling to yourself across wallets manufactures fake volume and price history, so on-chain 'sold for' numbers can be pure theater.",
                "Real-world swaps aren't the scheme — wash trading is self-dealing: the same owner on both sides of the trade, inflating the stats.",
                "Close-sounding but different — that's mixing in tax terminology. NFT wash trading is about faking market demand, not laundering gains."
            ]),
    ]

    private static let cz07: [QuizQuestion] = [
        QuizQuestion(id: "cz_07_q1", question: "In the US, how is cryptocurrency taxed by the IRS?",
            options: ["As currency — no tax on transactions", "As property — every sale, trade, or use is a potentially taxable event", "Only taxed on withdrawal from exchanges", "Only taxed if you earn over $10,000"],
            correctIndex: 1,
            explanation: "The IRS classifies crypto as property, not currency. Every time you sell, trade crypto-to-crypto, or use crypto to buy something, it's a taxable event. Gains are capital gains; losses can offset gains.",
            difficulty: .easy,
            optionExplanations: [
                "Crypto acting like 'currency' is exactly what the IRS rejected — it's property, so spending or trading it triggers capital gains math.",
                "Right — property treatment means every sale, swap, or purchase with crypto is a potential taxable event.",
                "The withdrawal myth has cost people real penalties — the taxable moment is the TRADE, not when dollars touch your bank account.",
                "No $10,000 floor exists — gains are reportable from the first dollar. Small trades still go on your return."
            ]),
        QuizQuestion(id: "cz_07_q2", question: "You bought 1 ETH for $1,000 and swapped it for SOL when ETH was worth $2,000. Is this taxable?",
            options: ["No — you didn't convert to cash", "Yes — crypto-to-crypto trades are taxable; you have a $1,000 capital gain", "Only if you convert SOL to USD later", "Only if the gain exceeds $10,000"],
            correctIndex: 1,
            explanation: "The IRS treats crypto-to-crypto swaps as selling the first asset and buying the second. Your $1,000 ETH gain is realized and taxable the moment you swap — even though you never touched USD. This surprises many crypto holders.",
            difficulty: .medium,
            optionExplanations: [
                "'No cash, no tax' is the most expensive crypto myth — the IRS sees a swap as selling your ETH at $2,000, full stop.",
                "Right — the swap realizes your $1,000 gain instantly; what SOL does later is a separate tax story.",
                "Waiting for USD conversion doesn't defer anything — the gain locked in the moment you traded the ETH away.",
                "There's no $10,000 threshold for capital gains — a $1,000 gain is taxable income in the year you realize it."
            ]),
        QuizQuestion(id: "cz_07_q3", question: "What is the HIFO (Highest In, First Out) accounting method and why might it benefit crypto investors?",
            options: ["It's an illegal tax avoidance method", "It allows you to sell the highest-cost-basis tokens first, minimizing taxable gains in any given sale", "It maximizes reported gains to satisfy the IRS", "It only applies to Bitcoin, not altcoins"],
            correctIndex: 1,
            explanation: "If you bought ETH at multiple prices, HIFO lets you report the highest-cost lots as sold first — minimizing your gain (or maximizing loss) on each sale. FIFO would use your oldest/lowest-cost lots, producing larger gains. HIFO is IRS-allowed and can save significant taxes.",
            difficulty: .hard,
            optionExplanations: [
                "It sounds too clever to be legal, but it isn't — HIFO is an accepted accounting method as long as you keep proper per-lot records.",
                "Right — selling your priciest lots first shrinks each reported gain, which is exactly why record-keeping pays in crypto.",
                "Backwards — HIFO MINIMIZES reported gains. The IRS doesn't require you to maximize your own tax bill, just to be accurate and consistent.",
                "HIFO is asset-agnostic — it works for any crypto (or stock lots) where you track cost basis per purchase."
            ]),
    ]

    // MARK: - Real Estate

    private static let re01: [QuizQuestion] = [
        QuizQuestion(id: "re_01_q1", question: "What is leverage in real estate investing?",
            options: ["Using credit cards to buy property", "Using borrowed money (mortgage) to control a larger asset than you could buy with cash alone", "Negotiating a lower purchase price", "Renting instead of buying"],
            correctIndex: 1,
            explanation: "Leverage = using debt to amplify returns. Put $50k down on a $250k home (20% down). If it appreciates 5% ($12,500), your return on the $50k invested is 25% — not 5%. Leverage amplifies both gains and losses.",
            difficulty: .easy,
            optionExplanations: [
                "Credit cards at 20%+ APR aren't leverage, they're quicksand — real estate leverage means a mortgage at far lower rates secured by the property.",
                "Right — leverage means a $50k down payment controls a $250k asset, amplifying gains (and losses) on your actual cash.",
                "Negotiating price is just good buying — leverage specifically means using borrowed money to control more asset than your cash could alone.",
                "Renting is the opposite of leverage — no debt, no asset, no amplification. Leverage requires owning with borrowed money."
            ]),
        QuizQuestion(id: "re_01_q2", question: "The median homeowner's net worth is roughly how many times that of a renter?",
            options: ["2x", "5x", "40x", "100x"],
            correctIndex: 2,
            explanation: "The most recent Fed survey (the Survey of Consumer Finances) puts the median homeowner's net worth at ~$396,000 vs ~$10,400 for renters — roughly 38x. Home equity is the primary wealth-building vehicle for middle-class Americans, built through forced savings and appreciation.",
            difficulty: .medium,
            optionExplanations: [
                "2x undersells it badly — the Fed's survey shows a gap closer to 40x, driven by decades of forced savings through equity.",
                "5x still misses the scale — median homeowner net worth (~$396k) versus renter (~$10.4k) is roughly a 38–40x gap.",
                "Right — about 40x (~$396k vs ~$10.4k median): equity is the middle-class wealth engine, built one payment at a time.",
                "100x overshoots — the real gap is around 40x. Dramatic enough without exaggerating."
            ]),
        QuizQuestion(id: "re_01_q3", question: "Real estate offers four return sources simultaneously. Which set is correct?",
            options: ["Cash flow, appreciation, tax benefits, and leverage", "Dividends, interest, royalties, and capital gains", "Rent, value, income, and trading profits", "Equity, debt, growth, and dividends"],
            correctIndex: 0,
            explanation: "Real estate's 'four return engine': (1) cash flow from rent, (2) appreciation in property value, (3) tax benefits (depreciation, mortgage interest deduction), (4) mortgage paydown building equity. No other common asset class offers all four simultaneously.",
            difficulty: .hard,
            optionExplanations: [
                "Right — cash flow, appreciation, tax benefits, and loan paydown all run at once; few assets pay you four ways simultaneously.",
                "Dividends, interest, and royalties are returns from stocks, bonds, and IP — that list belongs to different asset classes.",
                "Rent and value gesture at two of the four, but 'income' and 'trading profits' blur the rest — the missing pieces are tax benefits and paydown.",
                "Equity and debt are how deals are FINANCED, not how they pay you — the four sources are cash flow, appreciation, tax breaks, and paydown."
            ]),
    ]

    private static let re02: [QuizQuestion] = [
        QuizQuestion(id: "re_02_q1", question: "The price-to-rent ratio in a city is 30. This suggests:",
            options: ["Buying is clearly better", "Renting may be better — it would take 30 years of rent to equal the purchase price", "The market is fairly priced", "You must buy immediately before prices rise"],
            correctIndex: 1,
            explanation: "Price-to-rent ratio = home price ÷ annual rent. Above 20 typically favors renting; under 15 favors buying. At 30, the home is expensive relative to rent — your money works harder invested elsewhere while renting.",
            difficulty: .easy,
            optionExplanations: [
                "'Buying always wins' ignores the price tag — at 30x annual rent you're paying a huge premium that renting plus investing may beat.",
                "Right — a ratio of 30 means three decades of rent equals the price, a strong signal that renting and investing the difference wins.",
                "30 isn't fair value — historically, ratios above ~20 tilt toward renting. At 30, homes are priced rich relative to rents.",
                "'Buy now before it rises' is FOMO logic — expensive markets can stagnate or fall. Urgency is a sales tactic, not analysis."
            ]),
        QuizQuestion(id: "re_02_q3", question: "What is the 'break-even horizon' in rent vs buy analysis?",
            options: ["The point at which your mortgage is paid off", "The number of years you must stay in the home for buying to financially outperform renting", "When home prices stop rising", "The income needed to qualify for a mortgage"],
            correctIndex: 1,
            explanation: "Break-even horizon accounts for closing costs (2–5%), transaction costs when selling (6%), carrying costs, and foregone investment returns. In many markets you need to stay 5–10 years for buying to beat renting financially.",
            difficulty: .medium,
            optionExplanations: [
                "Payoff date is about the loan, not the comparison — break-even horizon asks when buying BEATS renting, usually years 5–10, not year 30.",
                "Right — closing and selling costs mean buying needs years to pull ahead; move too soon and renting quietly wins.",
                "Home prices stopping isn't a defined milestone — the horizon is about recovering transaction costs, not calling the market top.",
                "Qualifying income is a lender question — break-even horizon is a personal math question: how long must I stay for buying to win?"
            ]),
        QuizQuestion(id: "re_02_q2", question: "A $400,000 home with 20% down at 7% interest. Monthly payment is ~$2,130. Comparable rent is $1,800. Why might renting still be better?",
            options: ["Renting is always better", "The $80k down payment invested at 7% = $5,600/year in foregone returns; plus property tax, insurance, and maintenance add $500+/month", "The numbers are equivalent", "You should just buy — equity builds"],
            correctIndex: 1,
            explanation: "True cost of ownership: mortgage + property tax (~1.2%/yr = $400/mo) + insurance ($150/mo) + maintenance (1%/yr = $333/mo) = ~$3,000/mo actual cost vs $1,800 rent. Plus $80k down has opportunity cost. Rent vs buy is math, not emotion.",
            difficulty: .hard,
            optionExplanations: [
                "'Renting is always better' over-rotates — the answer flips with the numbers. In THIS market the math favors renting; elsewhere it reverses.",
                "Right — add the $80k's foregone returns plus taxes, insurance, and maintenance, and true ownership cost nears $3,000/month against $1,800 rent.",
                "They only look equivalent if you compare mortgage to rent and stop — taxes, insurance, maintenance, and the down payment's lost returns break the tie.",
                "'Equity builds' is true but incomplete — early payments are mostly interest, and the extra $1,200/month of carrying costs could compound elsewhere."
            ]),
    ]

    private static let re03: [QuizQuestion] = [
        QuizQuestion(id: "re_03_q1", question: "What is PMI (Private Mortgage Insurance)?",
            options: ["Insurance for the buyer if they lose their job", "Insurance the lender requires if your down payment is under 20% — it protects the lender, not you", "Flood or earthquake insurance", "A government mortgage guarantee program"],
            correctIndex: 1,
            explanation: "PMI protects the lender (not you!) if you default. It costs 0.5–1.5% of the loan annually — on a $300k loan that's $1,500–$4,500/year. Putting 20% down eliminates PMI. You can also remove it once you hit 20% equity.",
            difficulty: .easy,
            optionExplanations: [
                "Job-loss protection would be nice, but that's not PMI — PMI pays the LENDER if you default. You fund it; they're covered.",
                "Right — PMI is lender protection you pay for when putting under 20% down, and it goes away once you reach 20% equity.",
                "Flood and earthquake are separate property policies — PMI insures the loan's risk to the lender, not the house against disasters.",
                "Government guarantees (like FHA insurance) are a cousin, but PMI is PRIVATE — required by conventional lenders below 20% down."
            ]),
        QuizQuestion(id: "re_03_q2", question: "You buy a $350,000 home with 10% down ($35k). PMI is 0.8%/year. How much PMI do you pay annually?",
            options: ["$280", "$2,520", "$3,500", "$1,400"],
            correctIndex: 1,
            explanation: "PMI is calculated on the loan amount: $350k − $35k = $315k loan. $315,000 × 0.8% = $2,520/year ($210/month). This continues until you reach 20% equity (~$70k). Another reason why 20% down makes financial sense.",
            difficulty: .medium,
            optionExplanations: [
                "$280 comes from taking 0.8% of the $35k down payment — but PMI is charged on the LOAN: $315k × 0.8% = $2,520.",
                "Right — $315,000 loan × 0.8% = $2,520 a year (about $210 a month) until you reach 20% equity.",
                "$3,500 looks like 1% of the full $350k price — but PMI uses YOUR rate on the LOAN amount: 0.8% of $315k = $2,520.",
                "$1,400 is 0.4% of the purchase price — half the right rate on the wrong base. The math is 0.8% of the $315k loan: $2,520."
            ]),
        QuizQuestion(id: "re_03_q3", question: "What is an 80/10/10 piggyback loan and why do people use it?",
            options: ["A loan requiring 10% down and 10% PMI", "An 80% first mortgage + 10% second mortgage + 10% down — avoids PMI without 20% down", "Three equal mortgage payments per year", "A government first-time buyer program"],
            correctIndex: 1,
            explanation: "80/10/10: 80% primary mortgage, 10% HELOC or second mortgage, 10% down payment = 0% PMI. The second mortgage interest may exceed PMI cost, so run the math. Also useful when you expect to sell an asset soon for the remaining 10%.",
            difficulty: .hard,
            optionExplanations: [
                "The numbers aren't down-payment-plus-PMI — they're slices of the price: 80% first mortgage, 10% second mortgage, 10% down.",
                "Right — stacking a 10% second mortgage on 10% down gets the first loan to 80%, so PMI never applies.",
                "Three payments a year isn't a thing — the three numbers describe how the purchase is split: 80% loan, 10% loan, 10% cash.",
                "It's a private financing structure, not a government program — any buyer can use it if a lender offers the second mortgage."
            ]),
    ]

    private static let re04: [QuizQuestion] = [
        QuizQuestion(id: "re_04_q1", question: "What is mortgage amortization?",
            options: ["The process of paying off a loan through scheduled payments over time", "Refinancing your mortgage", "Building home equity through renovations", "The interest rate on your loan"],
            correctIndex: 0,
            explanation: "Amortization = your payment schedule. Each fixed monthly payment covers interest owed plus principal. Early payments are mostly interest; late payments are mostly principal. This is why paying extra early has huge long-term impact.",
            difficulty: .easy,
            optionExplanations: [
                "Right — amortization is the payoff schedule, where each fixed payment slowly shifts from mostly interest to mostly principal.",
                "Refinancing replaces a loan with a new one — amortization is the payment schedule INSIDE a loan, interest-heavy first, principal later.",
                "Renovations build equity through value — amortization builds it through scheduled payments chipping away at principal.",
                "The rate sets how much interest you owe; amortization is the SCHEDULE that spreads payments across the loan's life."
            ]),
        QuizQuestion(id: "re_04_q2", question: "On a $300,000 30-year mortgage at 7%, your month 1 payment is ~$1,996. How much goes to principal vs interest?",
            options: ["Half and half ($998 each)", "~$1,750 interest, ~$246 principal", "$500 interest, $1,496 principal", "All principal in month 1"],
            correctIndex: 1,
            explanation: "Month 1: $300,000 × 7%/12 = $1,750 interest. Only $246 reduces your balance. By month 360 it flips. This is front-loaded interest by design. Making even one extra principal payment per year can save years of payments.",
            difficulty: .medium,
            optionExplanations: [
                "Half-and-half is the intuitive guess, but month 1 is front-loaded: $300,000 × 7% ÷ 12 = $1,750 goes to interest alone.",
                "Right — $1,750 interest, $246 principal: early payments mostly rent your debt, which is why extra principal early is so powerful.",
                "That split is the loan's FINAL years moved to the front — at month 1 the balance is biggest, so interest claims nearly everything.",
                "All principal in month 1 would mean a loan with no cost — interest accrues on the full $300k from day one, taking $1,750 of that payment."
            ]),
        QuizQuestion(id: "re_04_q3", question: "You have a $300k mortgage at 7%. Making one extra $1,000 principal payment in year 1 saves approximately how much total interest?",
            options: ["About $1,070", "About $6,500", "About $3,000", "About $500"],
            correctIndex: 1,
            explanation: "That $1,000 in year 1 stops accruing 7% interest for the next ~29 years. The interest it would have racked up: $1,000 × (1.07^29 − 1) ≈ $6,100. Exact calculators land around $6,000–$6,600 depending on timing, but the point stands: early principal payments are among the highest-ROI financial moves for homeowners.",
            difficulty: .hard,
            optionExplanations: [
                "$1,070 is just one year of 7% on $1,000 — but the savings compound for ~29 remaining years, reaching roughly $6,000–$6,600.",
                "Right — $1,000 of avoided balance compounds at 7% for ~29 years, about $6,100 of interest that never gets charged.",
                "$3,000 assumes the savings stop compounding partway — run 7% on $1,000 for 29 years and it's roughly double that.",
                "$500 treats it like half a year of interest — early extra principal actually saves around $6,500 because the avoided interest compounds for decades."
            ]),
    ]

    private static let re05: [QuizQuestion] = [
        QuizQuestion(id: "re_05_q1", question: "What is the '1% rule' in rental property investing?",
            options: ["Your profit margin should be at least 1%", "Monthly rent should be at least 1% of the purchase price for positive cash flow", "Property values should increase 1% annually", "Put 1% down on investment properties"],
            correctIndex: 1,
            explanation: "1% rule: if a property costs $200,000, aim for $2,000/month in rent. This rough screen filters out overpriced properties. It's a quick heuristic — actual cash flow analysis requires accounting for all expenses.",
            difficulty: .easy,
            optionExplanations: [
                "Profit margin isn't the rule — the screen is rent-to-price: monthly rent should be at least 1% of what you paid.",
                "Right — $200k property, $2,000/month rent target: a fast filter for whether positive cash flow is even possible.",
                "Appreciation hopes aren't the 1% rule — the rule checks RENT against PRICE, the cash-flow side of the deal.",
                "1% down would be extreme leverage, not a screening rule — investment properties usually require 15–25% down."
            ]),
        QuizQuestion(id: "re_05_q2", question: "What is a 'cap rate' in real estate?",
            options: ["The maximum rent you can charge", "Net Operating Income ÷ Purchase Price — measures the unlevered return of a property", "The interest rate cap on a variable mortgage", "Property tax rate"],
            correctIndex: 1,
            explanation: "Cap rate = NOI / price. Example: $18,000 NOI on a $200,000 property = 9% cap rate. Higher cap rate = better return but often more risk. Residential cap rates typically range 4–10%. Compare to alternatives when evaluating deals.",
            difficulty: .medium,
            optionExplanations: [
                "Maximum rent is set by the market, not a formula — cap rate measures the RETURN: net operating income divided by price.",
                "Right — NOI ÷ price is the clean way to compare properties as if bought in cash, no mortgage noise.",
                "Rate caps on adjustable mortgages are a lending term — cap rate is an investing metric: NOI over purchase price.",
                "Property tax is one line item inside NOI — the cap rate is the whole ratio: what the property nets relative to its cost."
            ]),
        QuizQuestion(id: "re_05_q3", question: "A rental property costs $250,000. Rent: $2,200/mo. Annual expenses (mortgage, insurance, maintenance, vacancy): $22,000. What is the annual cash flow?",
            options: ["$4,400 — positive cash flow", "$26,400 — that's the gross rent", "−$4,400 — it's losing money", "$0 — break even"],
            correctIndex: 0,
            explanation: "$2,200 × 12 = $26,400 annual rent. $26,400 − $22,000 expenses = $4,400 positive cash flow ($367/month). Plus you're building equity through mortgage paydown and appreciation. A modest but real return on your down payment investment.",
            difficulty: .hard,
            optionExplanations: [
                "Right — $26,400 rent minus $22,000 expenses = $4,400 a year of cash flow, with equity and appreciation working quietly underneath.",
                "$26,400 is gross rent before a single expense — cash flow is what SURVIVES the expenses: $26,400 − $22,000 = $4,400.",
                "Negative $4,400 flips the subtraction — rent ($26,400) exceeds expenses ($22,000) here, so the property nets positive $4,400.",
                "Break-even would need expenses to exactly match the $26,400 rent — they're $22,000, leaving $4,400 of real cash flow."
            ]),
    ]

    private static let re06: [QuizQuestion] = [
        QuizQuestion(id: "re_06_q1", question: "What is a REIT (Real Estate Investment Trust)?",
            options: ["A government program for first-time homebuyers", "A company that owns income-producing real estate and trades like a stock — paying dividends from rent", "A type of mortgage loan", "A crowdfunding site where you lend money to house flippers"],
            correctIndex: 1,
            explanation: "REITs let you invest in real estate like a stock. A REIT might own hundreds of apartment buildings or commercial properties. By law, they must pay 90% of taxable income as dividends. You get real estate exposure without being a landlord.",
            difficulty: .easy,
            optionExplanations: [
                "First-time buyer programs help you buy a HOME — a REIT is a company you buy SHARES of, which owns property at scale.",
                "Right — a REIT is landlording by stock ticker: it owns buildings, collects rent, and pays you dividends.",
                "A mortgage is debt you owe — a REIT is equity you OWN in a property company. Opposite sides of the real estate ledger.",
                "Crowdfunded flip-lending exists, but REITs are regulated, exchange-traded companies — liquid, diversified, and bound to a 90% payout rule."
            ]),
        QuizQuestion(id: "re_06_q2", question: "REITs are legally required to pay out what percentage of taxable income as dividends?",
            options: ["25%", "50%", "75%", "90%"],
            correctIndex: 3,
            explanation: "To maintain REIT status, companies must pay at least 90% of taxable income as dividends. This makes REITs attractive for income investors — yields typically range 3–8%. The tradeoff: less retained earnings for growth.",
            difficulty: .medium,
            optionExplanations: [
                "25% would let REITs hoard income like normal companies — the law demands nearly all of it flow out to shareholders.",
                "50% is only about half the requirement — REIT status demands at least 90% of taxable income paid as dividends.",
                "75% is close but still short — the legal line is 90%, which is exactly why REIT yields run high.",
                "Right — 90% minimum payout is the deal REITs make for their tax treatment, making them income machines."
            ]),
        QuizQuestion(id: "re_06_q3", question: "Why are REITs most tax-efficient when held in a Roth IRA or 401k?",
            options: ["REITs get special capital gains treatment", "REIT dividends are taxed as ordinary income (not the lower qualified dividend rate); tax-advantaged accounts eliminate this tax drag", "REITs aren't allowed in taxable accounts", "There's no tax difference"],
            correctIndex: 1,
            explanation: "Most REIT dividends are non-qualified = taxed as ordinary income (up to 37%). In a Roth IRA: zero tax forever. In a traditional 401k: tax-deferred. Holding REITs in taxable accounts wastes their high yields to ordinary income tax.",
            difficulty: .hard,
            optionExplanations: [
                "REIT dividends mostly get the WORSE treatment — ordinary income rates, not capital gains. That's exactly why sheltering them matters.",
                "Right — REIT dividends are taxed as ordinary income, so a Roth or 401k wrapper turns that tax drag to zero.",
                "REITs are perfectly legal in taxable accounts — just tax-inefficient there. The IRS allows it; the math discourages it.",
                "There's a big difference — non-qualified dividends can be taxed up to 37% in a taxable account versus 0% in a Roth."
            ]),
    ]

    // MARK: - Money Mindset

    private static let mm01: [QuizQuestion] = [
        QuizQuestion(id: "mm_01_q1", question: "You catch yourself thinking 'I'm just bad with money — I always have been.' What does the research actually say?",
            options: ["Money skill is mostly genetic — some people have it, some don't", "Money habits are learned young, by watching home — and can be deliberately rewired at any age", "Mindset is irrelevant; only income determines outcomes", "Habits lock in permanently once you're an adult"],
            correctIndex: 1,
            explanation: "Studies show money attitudes — scarcity vs abundance, spending vs saving — largely form by age 7 through observing the adults around you. But unlike height, they're changeable: people who adopt a growth view of money skills accumulate 2–3x more wealth over time.",
            difficulty: .easy,
            optionExplanations: [
                "'Genetic' feels like an excuse with citations, but money habits are learned behavior — mostly absorbed at home young, and fully rewireable.",
                "Right — money attitudes form early by watching the adults around you, and deliberate practice can rewrite them at any age.",
                "Income matters, but mindset shapes what you DO with income — growth-minded people build 2–3x more wealth at the same earnings.",
                "Adult brains keep learning — habits feel permanent because nobody examines them, not because they're locked."
            ]),
        QuizQuestion(id: "mm_01_q2", question: "What is a 'fixed' vs 'growth' money mindset?",
            options: ["Fixed: I can't change my financial situation. Growth: I can learn, improve, and build wealth through effort and strategy", "Fixed: I stick to one investment. Growth: I diversify", "Fixed: I use cash only. Growth: I use credit", "They're the same thing"],
            correctIndex: 0,
            explanation: "Fixed mindset: 'I'm bad with money, that's just who I am.' Growth mindset: 'I don't know this yet, but I can learn it.' Research shows growth mindset people accumulate 2–3x more wealth over time due to persistently seeking financial education.",
            difficulty: .medium,
            optionExplanations: [
                "Right — fixed says 'I'm just bad with money'; growth says 'I haven't learned this YET' — and that yet is worth real wealth.",
                "Sticking to one investment vs diversifying is portfolio strategy — mindset is about whether you believe your money SKILLS can grow.",
                "Cash vs credit is a payment choice, not a mindset — the fixed/growth split is about whether financial skill is learnable.",
                "They're opposites — one treats money skill as fate, the other as practice. The difference shows up in net worth over decades."
            ]),
        QuizQuestion(id: "mm_01_q3", question: "Daniel Kahneman described two modes of thinking: fast (System 1) and slow (System 2). Which one drives most everyday money decisions?",
            options: ["Slow, deliberate System 2 — people mostly calculate", "Fast, intuitive System 1 — emotions and mental shortcuts", "Neither — money decisions are basically random", "It's an even 50/50 split"],
            correctIndex: 1,
            explanation: "Kahneman's research ('Thinking, Fast and Slow') shows most everyday decisions — money included — run on fast, intuitive System 1: emotions, habits, and mental shortcuts. Slow, logical System 2 only takes over when you deliberately engage it. This is why 'just be rational' is bad advice. Systems and automation beat relying on willpower.",
            difficulty: .hard,
            optionExplanations: [
                "We'd like to believe we calculate — but System 2 is lazy and only engages when summoned. Daily money choices run on autopilot.",
                "Right — fast, emotional System 1 drives most money decisions, which is why automation beats willpower every time.",
                "Random would almost be better — the errors are PREDICTABLE, driven by consistent System 1 shortcuts. Predictable means designable-around.",
                "50/50 flatters us — deliberate System 2 thinking is the rare exception, reserved for decisions we consciously slow down for."
            ]),
    ]

    private static let mm02: [QuizQuestion] = [
        QuizQuestion(id: "mm_02_q1", question: "What is the '24-hour rule' for impulse purchases?",
            options: ["Wait 24 hours before making a purchase over a certain amount — most impulses fade", "Only shop for 24 hours per week", "Pay off credit cards within 24 hours", "Budget 24% of income for wants"],
            correctIndex: 0,
            explanation: "The 24-hour rule: if you want to buy something, wait 24 hours. Most impulse purchases feel unnecessary after a day. For larger purchases, apply a 72-hour or 1-week rule. Friction is the enemy of impulse spending.",
            difficulty: .easy,
            optionExplanations: [
                "Right — sleep on it and most 'must-haves' quietly become 'don't-cares'; friction is the impulse-killer.",
                "Rationing shopping hours isn't the rule — the 24-hour rule targets the GAP between wanting and buying, where impulses cool off.",
                "Paying cards fast is good hygiene, but this rule is about the moment BEFORE purchase — inserting a one-day pause.",
                "24 isn't a budget percentage here — it's hours of waiting before you buy, letting the dopamine spike fade first."
            ]),
        QuizQuestion(id: "mm_02_q2", question: "What is 'temporal discounting' in behavioral economics?",
            options: ["Discounts that expire over time", "The tendency to value smaller immediate rewards over larger future rewards", "Investing more the longer you wait", "Discounting future cash flows to present value"],
            correctIndex: 1,
            explanation: "Temporal discounting = 'I'd rather have $50 now than $100 next year.' Our brains heavily discount the future. This drives impulsive spending and under-saving. Recognizing this bias helps you make decisions your future self will appreciate.",
            difficulty: .medium,
            optionExplanations: [
                "Expiring discounts are a store tactic — temporal discounting is the brain bug those tactics exploit: now feels worth more than later.",
                "Right — your brain marks down future rewards, which is why $50 today beats $100 next year for most people, irrationally.",
                "More investing over time isn't the concept — temporal discounting is the bias that makes waiting feel like losing.",
                "Discounted cash flow is the finance-class cousin — the behavioral version is about your BRAIN undervaluing future you."
            ]),
        QuizQuestion(id: "mm_02_q3", question: "Studies of shopper behavior find roughly what share of purchases are unplanned?",
            options: ["Almost none — under 5%", "Around 10%", "Somewhere between a third and a half — estimates vary, but it's massive", "Over 90%"],
            correctIndex: 2,
            explanation: "Estimates differ by study and category, but researchers consistently land somewhere between a third and half of purchases being unplanned. Retailers exploit this with checkout displays, limited-time offers, and one-click buying. Designing friction into your spending (e.g., removing saved credit cards) reduces impulse purchases.",
            difficulty: .hard,
            optionExplanations: [
                "Under 5% would make impulse buying a rounding error — and retailers wouldn't redesign entire stores around a rounding error.",
                "10% still understates it — study after study puts unplanned purchases at a third to a half of everything bought. The checkout aisle is not an accident.",
                "Right — researchers argue the exact number, but the range is a third to a half, which is why adding friction (like removing saved cards) genuinely changes your spending.",
                "Over 90% would mean almost nobody ever shops with a plan — the real range is a third to a half. Bad enough, and entirely by retail design."
            ]),
    ]

    private static let mm03: [QuizQuestion] = [
        QuizQuestion(id: "mm_03_q1", question: "What is 'FOMO' in the context of investing?",
            options: ["A government investment program", "Fear Of Missing Out — the anxiety that causes people to chase hot investments after they've already run up", "A financial analysis method", "A type of mutual fund"],
            correctIndex: 1,
            explanation: "FOMO causes investors to buy assets after massive gains (buying high), then panic-sell during corrections (selling low). The classic wealth-destroying cycle. When everyone you know is excited about an investment, that's often when it's most overvalued.",
            difficulty: .easy,
            optionExplanations: [
                "Government programs don't chase hype — FOMO is the emotion that does: fear of missing out, pushing you to buy AFTER the run-up.",
                "Right — FOMO is buying high because everyone else already did, the first half of the classic buy-high-sell-low cycle.",
                "Analysis methods have formulas — FOMO has feelings. It's the anxiety that overrides analysis entirely.",
                "Not a fund — a feeling. The most expensive one in investing."
            ]),
        QuizQuestion(id: "mm_03_q2", question: "Your group chat won't stop talking about a stock that's up 300% this month. Everyone's buying. Historically, what is this moment?",
            options: ["A confirmation signal — crowds spot winners early", "Usually near the top — peak excitement tends to mean peak price", "Irrelevant — past gains say nothing either way", "A guaranteed crash within the week"],
            correctIndex: 1,
            explanation: "Buffett's rule: 'Be fearful when others are greedy, and greedy when others are fearful.' By the time everyone you know is buying, the easy gains are usually gone — that's exactly how people buy the top. Contrarian thinking is uncomfortable and historically profitable.",
            difficulty: .medium,
            optionExplanations: [
                "'Crowds spot winners early' is survivorship bias — by the time it reaches your group chat, the early money is in and looking to sell.",
                "Right — maximum hype tends to mark maximum price; the people who bought low are selling TO the people arriving now.",
                "Past gains do carry information — about sentiment. A 300% month with viral buzz historically signals late-stage mania, not neutrality.",
                "A crash within the week is too precise — manias can run longer than anyone expects. 'Usually near the top' is the honest claim."
            ]),
        QuizQuestion(id: "mm_03_q3", question: "Loss aversion research by Kahneman and Tversky shows losses are felt how much more intensely than equivalent gains?",
            options: ["Equally", "1.5x more intensely", "2x more intensely", "5x more intensely"],
            correctIndex: 2,
            explanation: "Losing $100 hurts roughly twice as much psychologically as gaining $100 feels good. This asymmetry causes investors to hold losing positions too long (avoiding the pain of realizing a loss) and sell winners too early. Knowing this helps you make more rational decisions.",
            difficulty: .hard,
            optionExplanations: [
                "Equal would be the rational baseline — and exactly what Kahneman and Tversky disproved. Losses loom larger.",
                "1.5x is in the neighborhood but shy — the research centers around 2x: losing $100 stings about twice as hard as winning $100 feels good.",
                "Right — about 2x, which explains holding losers too long and selling winners too soon; name the bias and you can outvote it.",
                "5x overstates it — the measured asymmetry is roughly 2x. Strong enough to warp decisions, not apocalyptic."
            ]),
    ]

    private static let mm04: [QuizQuestion] = [
        QuizQuestion(id: "mm_04_q1", question: "What makes a SMART financial goal effective?",
            options: ["It's about spending money smartly", "It's Specific, Measurable, Achievable, Relevant, and Time-bound", "It involves both saving and investing", "It's set by a financial advisor"],
            correctIndex: 1,
            explanation: "SMART goals work because vague goals stay vague. 'Save money' vs 'Save $3,000 for an emergency fund by December 31 by saving $250/month' — the second one has a plan. Studies show specific goals with deadlines are 42% more likely to be achieved.",
            difficulty: .easy,
            optionExplanations: [
                "'Spending smartly' is a pun, not the framework — SMART is an acronym for how to STRUCTURE a goal so it actually happens.",
                "Right — Specific, Measurable, Achievable, Relevant, Time-bound: vague goals stay wishes; SMART goals become plans.",
                "Saving and investing might be IN a goal, but SMART is about the goal's shape — specific, measurable, deadline-driven.",
                "No advisor required — SMART is a free structure anyone can apply to any goal, from a $500 fund to retirement."
            ]),
        QuizQuestion(id: "mm_04_q2", question: "You want to buy a $1,200 laptop in 8 months. Using SMART goal principles, what's your monthly savings target?",
            options: ["Whatever you can", "$100/month for 12 months", "$150/month for 8 months", "$1,200 all at once"],
            correctIndex: 2,
            explanation: "$1,200 ÷ 8 months = $150/month. That's SMART: Specific ($1,200 laptop), Measurable ($150/month), Achievable (reasonable amount), Relevant (a real need), Time-bound (8 months). Breaking goals into monthly amounts makes them actionable.",
            difficulty: .medium,
            optionExplanations: [
                "'Whatever you can' is the anti-SMART answer — no number, no deadline, no way to know if you're on track.",
                "$100 for 12 months gets you $1,200 — but four months LATE. The deadline is part of the goal: 8 months means $150.",
                "Right — $1,200 ÷ 8 = $150 a month: specific, measurable, and time-bound enough to put on autopilot.",
                "Saving $1,200 at once isn't a plan, it's a hope — breaking it into $150 monthly chunks is what makes it achievable."
            ]),
        QuizQuestion(id: "mm_04_q3", question: "What are 'implementation intentions' and why do they dramatically improve goal achievement?",
            options: ["Plans made by financial professionals", "'If [situation], then [action]' commitments that pre-commit behavior before the moment of decision", "Intentions to implement new financial products", "A type of investment strategy"],
            correctIndex: 1,
            explanation: "Research by Peter Gollwitzer: 'If it's the first of the month, then I transfer $200 to savings' works 2–3x better than just saying 'I'll save $200/month.' Pre-committing removes the decision moment — habits don't require willpower if they're automatic.",
            difficulty: .hard,
            optionExplanations: [
                "Nothing professional about it — implementation intentions are a free psychology tool: pre-deciding WHEN and WHERE you'll act.",
                "Right — 'if it's payday, then transfer $200' pre-makes the decision, and pre-made decisions don't need willpower.",
                "Implementing products isn't the concept — it's implementing BEHAVIOR: scripting your future actions before temptation shows up.",
                "Not an investment strategy — a behavior strategy that works 2–3x better than vague intentions, per Gollwitzer's research."
            ]),
    ]

    private static let mm05: [QuizQuestion] = [
        QuizQuestion(id: "mm_05_q1", question: "What does 'pay yourself first' mean?",
            options: ["Always keep cash for emergencies", "Automatically transfer savings before spending anything — savings come out of income first, spending from what's left", "Pay your bills before fun spending", "Give yourself a weekly allowance"],
            correctIndex: 1,
            explanation: "'Pay yourself first' reverses the typical order. Instead of saving what's left after spending, you automatically save first and live on the rest. Automating this removes willpower entirely — the money moves before you see it.",
            difficulty: .easy,
            optionExplanations: [
                "Emergency cash is its own tool — 'pay yourself first' is about ORDER: savings leave your account before spending gets a vote.",
                "Right — flip the order: save automatically first, spend what's left, and your savings stop depending on leftovers.",
                "Bills-before-fun is ordinary budgeting — pay yourself first puts SAVINGS ahead of even that, automated on payday.",
                "An allowance manages spending — pay yourself first protects saving, by moving the money before you can touch it."
            ]),
        QuizQuestion(id: "mm_05_q2", question: "Why is automating savings more effective than deciding to save monthly?",
            options: ["Automated transfers earn higher interest", "It removes the decision moment — willpower is depleted and unreliable; automation doesn't need willpower", "Banks offer bonuses for automated transfers", "It's a legal requirement for retirement accounts"],
            correctIndex: 1,
            explanation: "Willpower is a finite resource depleted by daily decisions. When you have to actively decide to save each month, competing priorities win. Automation removes the choice entirely — the savings happen before temptation enters the picture.",
            difficulty: .medium,
            optionExplanations: [
                "Same interest either way — banks don't pay loyalty bonuses for automation. The edge is behavioral: no decision, no failure point.",
                "Right — willpower runs out; automation doesn't. Removing the monthly decision is the whole trick.",
                "No bank bonus drives this — the gain is psychological: an automatic transfer can't be skipped by a tired, tempted you.",
                "Nothing legally requires it — people automate because it works, turning saving from a recurring choice into a default."
            ]),
        QuizQuestion(id: "mm_05_q3", question: "When companies switched 401k saving from opt-in to automatic enrollment, participation among new hires roughly:",
            options: ["Rose a few percentage points", "Rose 15–20 points", "More than doubled — from about a third to nearly 90%", "Didn't change"],
            correctIndex: 2,
            explanation: "Landmark automatic-enrollment studies found new-hire 401k participation jumped from roughly a third under opt-in to nearly 90% when saving became the default. Same people, same money — the only change was removing the need to actively choose. Defaults are that powerful.",
            difficulty: .hard,
            optionExplanations: [
                "A few points is what most people would guess for a paperwork change — the measured jump was tens of percentage points.",
                "15–20 points is still an underestimate — participation went from about a third of new hires to nearly 90%.",
                "Right — from about a third to nearly 90%, the strongest evidence in personal finance that systems beat motivation.",
                "'No change' is the null hypothesis the research demolished — defaults are among the most powerful forces in personal finance."
            ]),
    ]

    private static let mm06: [QuizQuestion] = [
        QuizQuestion(id: "mm_06_q1", question: "How do peers influence your spending?",
            options: ["They have no real influence on adults", "Social comparison and peer expectations significantly shape spending habits — and the debt that comes with them", "Only online influencers matter", "Peers only affect teens, not adults"],
            correctIndex: 1,
            explanation: "Research shows people spend 25–50% more when shopping with friends vs alone. Social comparison ('lifestyle creep') drives spending on visible goods to match peer standards. Financial peer groups shape long-term outcomes dramatically.",
            difficulty: .easy,
            optionExplanations: [
                "'Adults are immune' is what every influenced adult believes — research shows people spend 25–50% more shopping with friends.",
                "Right — social comparison quietly sets your 'normal,' and your normal sets your spending.",
                "Influencers are one channel, but your actual friends move your money more — their habits become your baseline.",
                "Adults are arguably MORE susceptible — bigger paychecks, bigger comparisons. Lifestyle creep is peer pressure with a mortgage."
            ]),
        QuizQuestion(id: "mm_06_q2", question: "Your friend group orders delivery most nights, and your own spending has quietly crept up to match. What's actually happening?",
            options: ["Coincidence — friends don't influence spending", "Social spending drift — you tend toward the habits of the people closest to you", "Food inflation — it's hitting everyone the same", "Nothing fixable — saying no means losing the friends"],
            correctIndex: 1,
            explanation: "'You are the average of the 5 people you spend the most time with' applies hard to money — people spend 25–50% more shopping with friends than alone. You don't need new friends; you need to notice the drift and suggest the cheaper hang sometimes.",
            difficulty: .medium,
            optionExplanations: [
                "Coincidence is the comfortable story — but spending patterns track friend groups too consistently for that. The drift is real and measurable.",
                "Right — you drift toward your group's habits without ever deciding to; noticing the drift is the fix, not new friends.",
                "Inflation raises prices, but it didn't change your ORDER FREQUENCY — matching the group's nightly habit did.",
                "The all-or-nothing frame is false — suggesting the cheaper hang sometimes keeps both the friends and the budget."
            ]),
        QuizQuestion(id: "mm_06_q3", question: "What is 'lifestyle inflation' and why is it financially dangerous?",
            options: ["Inflation that only affects luxury goods", "The tendency to increase spending as income rises, preventing wealth accumulation even at high income levels", "A government economic indicator", "Inflation caused by lifestyle choices"],
            correctIndex: 1,
            explanation: "Lifestyle inflation: $40k salary = live on $40k. $80k salary = live on $80k. You earn twice as much but save the same $0. High-income earners with lifestyle inflation often have less net worth than moderate earners who saved consistently. Income ≠ wealth.",
            difficulty: .hard,
            optionExplanations: [
                "Luxury-only inflation isn't the term — lifestyle inflation is YOUR spending rising to absorb every raise, at any price level.",
                "Right — when spending grows in lockstep with income, raises buy lifestyle instead of freedom; income isn't wealth, savings are.",
                "Not a government statistic — a personal pattern: each raise disappearing into upgraded everything.",
                "Close-sounding, but it's not prices rising from choices — it's your DEFINITION of normal rising with your paycheck."
            ]),
    ]

    private static let mm07: [QuizQuestion] = [
        QuizQuestion(id: "mm_07_q1", question: "Research shows financially literate individuals retire with approximately how much more wealth than financially illiterate peers?",
            options: ["5% more", "10% more", "25% more", "50% more"],
            correctIndex: 2,
            explanation: "Studies consistently find financially literate people accumulate ~25% more wealth by retirement. Financial education ROI is measurable and significant — the knowledge you're building now has compounding returns over a lifetime.",
            difficulty: .easy,
            optionExplanations: [
                "5% would make financial education barely worth the time — the measured gap is about 25%, a meaningful retirement difference.",
                "10% undersells it — studies consistently land near 25% more wealth for the financially literate.",
                "Right — about 25% more retirement wealth, which makes learning this stuff one of the best-paying habits you'll ever build.",
                "50% overstates the research — 25% is the well-supported figure. Still an enormous edge for free knowledge."
            ]),
        QuizQuestion(id: "mm_07_q2", question: "What is the most high-leverage financial skill a young person can develop?",
            options: ["Day trading", "Understanding compound interest, tax efficiency, and automatic saving — foundational principles that multiply over time", "Real estate flipping", "Cryptocurrency trading"],
            correctIndex: 1,
            explanation: "The fundamentals — compound interest, tax efficiency, living below your means, and automation — compound over decades. Someone who masters these at 18 and earns $50k will often retire wealthier than a lazy high-earner who never learned them.",
            difficulty: .medium,
            optionExplanations: [
                "Day trading SEEMS like a skill — but most retail day traders lose money. High activity, negative edge.",
                "Right — compound interest, tax efficiency, and automation are boring, learnable, and they multiply for fifty years.",
                "Flipping is a job with leverage risk, not a foundational skill — it depends on market timing the fundamentals never need.",
                "Crypto trading is speculation on hard mode — volatile and stacked against amateurs. Fundamentals pay more reliably than adrenaline."
            ]),
        QuizQuestion(id: "mm_07_q3", question: "What does it mean that financial education has 'compounding returns'?",
            options: ["Financial books earn dividends", "Each concept you learn unlocks more advanced knowledge; better decisions compound financially over decades", "You earn more interest the more you study", "Financial certifications pay compound salaries"],
            correctIndex: 1,
            explanation: "Learning about compound interest helps you invest earlier. Investing earlier grows your portfolio. A larger portfolio lets you understand more advanced strategies. Each piece of knowledge builds on the last AND your financial decisions compound in real dollars simultaneously.",
            difficulty: .hard,
            optionExplanations: [
                "Books don't pay dividends — but acting on what's in them does. The phrase points at knowledge stacking, not literal payouts.",
                "Right — each concept unlocks the next while better decisions stack real dollars: knowledge compounds twice.",
                "Interest doesn't track study hours — the compounding is indirect: learning leads to earlier, better decisions, which snowball.",
                "Certifications can raise salaries, but that's linear — the compounding is concepts building on concepts and dollars on dollars."
            ]),
    ]

    private static let mm08: [QuizQuestion] = [
        QuizQuestion(id: "mm_08_q1", question: "Inflation is 6% and your savings account pays 1%. What is really happening to your money?",
            options: ["It's growing 1% in real terms", "It's losing about 5% of its purchasing power every year", "Nothing — savings accounts are always safe", "It's growing 7%"],
            correctIndex: 1,
            explanation: "Real return = interest minus inflation: 1% − 6% = −5%. Your balance grows on paper, but it buys 5% less stuff each year. That's why inflation is called the silent tax — and why long-term money needs to earn more than inflation to actually grow.",
            difficulty: .easy,
            optionExplanations: [
                "The 1% growth is nominal — an illusion. Subtract 6% inflation and your real return is −5%: the balance rises while its buying power falls.",
                "Right — 1% earned minus 6% inflation = −5% real return; the silent tax eats quietly while the balance looks fine.",
                "'Safe' means insured against bank failure, not against inflation — purchasing power can shrink even when the number never does.",
                "7% comes from adding instead of subtracting — inflation works AGAINST your interest: 1% − 6% = −5% real."
            ]),
        QuizQuestion(id: "mm_08_q2", question: "When the Federal Reserve raises interest rates, what typically happens?",
            options: ["Borrowing gets cheaper and prices rise faster", "Borrowing gets more expensive, spending slows, and inflation cools — savings APYs also rise", "The stock market is guaranteed to go up", "Taxes automatically increase"],
            correctIndex: 1,
            explanation: "Higher Fed rates ripple everywhere: mortgages, car loans, and credit cards cost more, which slows spending and cools inflation. The silver lining: savings accounts and CDs start paying real interest. Fed policy directly changes your personal finances in both directions.",
            difficulty: .medium,
            optionExplanations: [
                "Backwards — raising rates makes borrowing MORE expensive to slow spending. Cheaper borrowing is what rate CUTS do.",
                "Right — pricier loans cool spending and inflation, and your savings APY finally earns something; Fed moves hit your wallet from both sides.",
                "Markets often DROP on rate hikes — expensive money squeezes profits and valuations. No guarantees in either direction.",
                "Taxes are Congress's lever, not the Fed's — the Fed steers interest rates, which reprices loans and savings, not your tax bill."
            ]),
        QuizQuestion(id: "mm_08_q3", question: "A recession hits and your investments drop 30%. Historically, what has been the best move for a long-term investor?",
            options: ["Sell everything before it gets worse", "Keep investing on schedule — markets have recovered from every US recession, and you're buying at discounted prices", "Move everything into crypto", "Wait until the news declares the recession over, then buy back in"],
            correctIndex: 1,
            explanation: "Panic selling locks in losses, and waiting for the 'all clear' means buying back higher — markets move before headlines do. Investors who kept dollar-cost averaging through the March 2020 crash were fully recovered within a year. Time in the market beats timing the market.",
            difficulty: .hard,
            optionExplanations: [
                "Selling in a panic converts a temporary drop into a permanent loss — the classic mistake the scary headline is designed to provoke.",
                "Right — every US recession has ended, and steady buying through the dip means buying shares on sale.",
                "Fleeing one crashed asset for a MORE volatile one is fear wearing a strategy costume — crypto tends to drop harder in risk-off markets.",
                "Waiting for the official all-clear means buying back after the recovery — markets bottom while the headlines are still terrible."
            ]),
    ]

    private static let mm09: [QuizQuestion] = [
        QuizQuestion(id: "mm_09_q1", question: "In the financial order of operations, what comes FIRST?",
            options: ["Investing in index funds", "A basic budget and a starter emergency fund", "Buying a house", "Picking individual stocks"],
            correctIndex: 1,
            explanation: "The order matters: (1) budget, (2) starter emergency fund, (3) kill high-interest debt, (4) invest for the long term. Skipping steps is how people end up selling investments at a loss to cover an emergency. Each step makes the next one safe.",
            difficulty: .easy,
            optionExplanations: [
                "Investing first feels productive, but without a cash buffer the first emergency forces you to sell — possibly at a loss. Foundation first.",
                "Right — a budget plus a starter emergency fund makes every later step safe; skip them and one bad month undoes everything.",
                "A house is a much later chapter — it needs the budget, the fund, and a clean debt picture already in place.",
                "Stock picking is the LAST stop, if ever — the order exists because each early step protects the next."
            ]),
        QuizQuestion(id: "mm_09_q2", question: "You have a 401k with a 100% employer match up to 4%, and credit card debt at 22% APR. You can't fully fund both. What's the standard order?",
            options: ["Pay the card first — debt always comes before investing", "Contribute enough to capture the full match (an instant 100% return), then attack the 22% debt", "Max the 401k completely before touching the debt", "Split every dollar evenly"],
            correctIndex: 1,
            explanation: "A 100% match is a guaranteed instant doubling — even 22% debt can't beat that. But after the match, paying off a 22% card is a guaranteed 22% 'return,' which beats the market's historical 7–10%. Match → high-interest debt → then broader investing.",
            difficulty: .medium,
            optionExplanations: [
                "'Debt always first' is usually right — except a 100% match is a guaranteed instant double, which even 22% APR can't outrun.",
                "Right — grab the 100% match (nothing beats an instant double), then turn the full firehose on the 22% card.",
                "Maxing the 401k beyond the match means earning maybe 7–10% while paying 22% — after the match, the card is the better 'investment.'",
                "Splitting evenly feels fair but optimizes nothing — money should chase the highest guaranteed return: match first, then the 22% debt."
            ]),
        QuizQuestion(id: "mm_09_q3", question: "What does it mean that a financial advisor is a 'fiduciary'?",
            options: ["They work for free", "They're legally required to act in your best interest — not to sell whatever pays them the biggest commission", "They're employed by the government", "They guarantee your investment returns"],
            correctIndex: 1,
            explanation: "Non-fiduciary advisors can legally recommend products that benefit themselves at your expense. Ask any advisor: 'Are you a fiduciary at all times?' Fee-only fiduciary CFPs charge a flat or hourly fee with no commissions — the incentives are aligned with yours.",
            difficulty: .hard,
            optionExplanations: [
                "Fiduciaries definitely charge — the difference is HOW: transparent fees instead of hidden commissions on products they push.",
                "Right — fiduciary means legally bound to your best interest; always ask 'are you a fiduciary at all times?'",
                "Not a government job — a legal STANDARD any advisor can be held to. Fee-only fiduciary CFPs are the gold standard.",
                "Nobody can guarantee returns — anyone who does is waving a red flag. Fiduciary guarantees loyalty, not performance."
            ]),
    ]

    private static let mm10: [QuizQuestion] = [
        QuizQuestion(id: "mm_10_q1", question: "A TikTok creator says 'this coin is about to 100x — sign up with my link!' What's the biggest red flag?",
            options: ["Nothing — big accounts can't afford to lie", "They earn referral money if you follow the advice — a direct conflict of interest", "Only that crypto is involved — a stock tip would be fine", "That they posted it publicly instead of privately"],
            correctIndex: 1,
            explanation: "Always ask: does this person profit if I follow their advice? Affiliate links, referral codes, and paid promotions mean you're watching marketing, not advice. Combine that with a 'guaranteed' return and you have the complete scam starter pack.",
            difficulty: .easy,
            optionExplanations: [
                "'Big accounts can't afford to lie' has it backwards — big accounts are exactly who promoters pay, and audience size isn't a credential.",
                "Right — when the recommender profits from your click, you're watching an ad; add a 'guaranteed 100x' and it's the full scam kit.",
                "The asset isn't the issue — a stock tip with a referral code has the SAME conflict. Follow the incentive, not the ticker.",
                "Public vs private changes nothing — the red flag is the financial incentive behind the 'advice,' wherever it's posted."
            ]),
        QuizQuestion(id: "mm_10_q2", question: "Which of these is a PRIMARY source for tax information?",
            options: ["A finance influencer's video", "A screenshot shared in a group chat", "IRS.gov", "A friend who 'knows taxes'"],
            correctIndex: 2,
            explanation: "Primary sources — IRS.gov for taxes, CFPB and SEC.gov for consumer and investment rules — are authoritative and free. Influencers and friends may mean well, but always trace any financial claim back to the primary source before acting on it.",
            difficulty: .medium,
            optionExplanations: [
                "Influencers summarize (and sometimes mangle) primary sources — useful pointers at best, never the authority itself.",
                "A screenshot is a photocopy of a rumor — no author, no date, no accountability. Trace claims to the source before acting.",
                "Right — IRS.gov is the primary source: free, authoritative, and the place every tax claim should be checked.",
                "A knowledgeable friend is a secondary source with good intentions — verify against IRS.gov before money moves."
            ]),
        QuizQuestion(id: "mm_10_q3", question: "Before trusting a financial advisor, which tool shows their registration, complaints, and disciplinary history?",
            options: ["Their Instagram follower count", "FINRA BrokerCheck (brokercheck.finra.org)", "Google reviews", "Their personal website's testimonials page"],
            correctIndex: 1,
            explanation: "BrokerCheck is the official, free registry — licenses, employment history, customer complaints, and disciplinary actions. Verify CFPs at cfp.net. Anyone legitimate will appear in these databases; anyone who doesn't is an automatic no.",
            difficulty: .hard,
            optionExplanations: [
                "Follower counts measure marketing, not integrity — some of the biggest financial frauds had the best content.",
                "Right — BrokerCheck is the free official registry of licenses, complaints, and discipline; legitimate advisors all appear there.",
                "Google reviews can be bought, filtered, and faked — regulatory records can't. Check the registry, then the reviews.",
                "Testimonial pages are curated by the person being vetted — the regulatory database is curated by regulators. Big difference."
            ]),
    ]

    // Accuracy note: every figure below is computed inside its own question
    // (independent-event products, -110 payout asymmetry, 0.99^100) — no
    // prevalence statistics, per the content audit's no-invented-numbers rule.
    private static let mm11: [QuizQuestion] = [
        QuizQuestion(id: "mm_11_q1", question: "A game's loot box shows a flat 1% drop rate for the top prize, no guarantee counter. You've opened 99 boxes without a hit. What's true about box #100?",
            options: ["It's guaranteed — 100 boxes × 1% adds up to 100%", "Still 1% — each box is independent, and the game never owes you a hit", "Better than 1% — the odds build after every miss", "Worse than 1% — games quietly lower the odds after big spending"],
            correctIndex: 1,
            explanation: "Each pull is its own 1-in-100 longshot — odds don't accumulate. Run it: 100 pulls that each miss 99% of the time leave you with nothing about 37% of the time (0.99 multiplied by itself 100 times). That 'almost there' feeling is the design — it's why some countries regulate loot boxes as gambling.",
            difficulty: .easy,
            optionExplanations: [
                "Percentages don't stack across independent tries — 100 pulls at 1% still leave you empty about 37% of the time (0.99 multiplied 100 times). Some games add a separate 'pity' guarantee, but that's a printed rule, not the odds building.",
                "Right — every box is its own 1-in-100 longshot. No memory, no momentum, no 'due.' The near-miss feeling is engineered, not mathematical.",
                "That's the gambler's fallacy in a loot box skin — random events don't owe you anything. The 99 misses bought you nothing but the receipts.",
                "Disclosed rates are fixed where law requires disclosure — the trap isn't secret rate-rigging, it's that a flat 1% is far worse than your brain wants to believe."
            ]),
        QuizQuestion(id: "mm_11_q2", question: "A standard sports bet is priced -110: you stake $110 to win $100 on roughly a coin flip. If you bet this line over and over and win exactly half the time, what happens?",
            options: ["You break even — half wins, half losses", "You slowly lose — wins pay $100 but losses cost $110, about $5 lost per bet on average", "You come out ahead — winning half your bets is solid", "It depends on streaks — a hot run beats the pricing"],
            correctIndex: 1,
            explanation: "Half the time you're +$100, half the time you're −$110 — that averages out to −$5 per bet, about 4.5 cents lost per dollar staked. The asymmetry IS the house edge: you can win half your bets and still bleed money. Parlays multiply that edge with every leg you add.",
            difficulty: .medium,
            optionExplanations: [
                "Feels like it should — but the payouts aren't symmetric. +$100 on wins and −$110 on losses nets out to −$5 per bet at a 50% win rate. The edge hides in the pricing, not the picks.",
                "Right — the book wins on the pricing gap, automatically, on volume. To merely break even at -110 you'd need to win about 52.4% of the time (110 ÷ 210).",
                "Winning half only works when wins pay at least what losses cost. At -110 they don't — that missing $10 per win is the sportsbook's entire business model.",
                "Streaks are real as experiences and useless as math — over many bets, results converge on the built-in −$5 average. The book prices for the long run, and the long run always shows up."
            ]),
        QuizQuestion(id: "mm_11_q3", question: "A fair coin lands heads 5 times straight. Your friend bets big on tails because it's 'due.' What's the actual chance of tails on flip six?",
            options: ["Well above 50% — tails has to catch up", "Exactly 50% — the coin has no memory", "Below 50% — heads is clearly on a hot streak", "Unknowable without watching more flips"],
            correctIndex: 1,
            explanation: "Each flip is independent: 50/50 every time, regardless of history. 'Due' is the gambler's fallacy, and 'hot streak' is the same error in the other direction. Five straight heads was unlikely in advance (1 in 32) — but it already happened, and flip six starts from scratch.",
            difficulty: .hard,
            optionExplanations: [
                "'Due' is the gambler's fallacy — the law of large numbers works by drowning streaks in volume over thousands of flips, not by correcting them on the next one.",
                "Right — independence is the whole lesson. The coin doesn't know, the roulette wheel doesn't know, and the betting app is counting on you feeling otherwise.",
                "The 'hot streak' read is the mirror-image mistake — past flips of a fair coin carry zero information about the next one, in either direction.",
                "More flips would only confirm what's already knowable: a fair coin is 50/50 by definition, on every single flip, forever."
            ]),
    ]

    // MARK: - Adulting Basics

    private static let ab01: [QuizQuestion] = [
        QuizQuestion(id: "ab_01_q1", question: "What is a security deposit on an apartment?",
            options: ["A nonrefundable application fee", "Money (usually 1–2 months' rent) the landlord holds and must return if you leave the unit undamaged", "Your first month's rent", "Optional insurance for the landlord"],
            correctIndex: 1,
            explanation: "The deposit is YOUR money held as protection against damage. State law sets the rules — including how fast it must be returned after move-out (usually 14–30 days) and what can legally be deducted. Normal wear and tear generally can't be charged against it.",
            difficulty: .easy,
            optionExplanations: [
                "Application fees are the nonrefundable ones — the deposit is different: your money, held in trust, owed back if you leave the place undamaged.",
                "Right — it's YOUR money the landlord holds, and state law forces its return (usually within 14–30 days) minus legitimate damage.",
                "First month's rent pays for housing; the deposit pays for nothing — it's collateral that comes back to you.",
                "Not optional and not insurance — it's a refundable holding governed by state law, including what can and can't be deducted."
            ]),
        QuizQuestion(id: "ab_01_q2", question: "What's the single best move to protect your security deposit?",
            options: ["Pay rent a few days early every month", "Photograph and video every wall, appliance, and surface on day one — and email it all to your landlord", "Never hang anything on the walls", "Offer a larger deposit upfront"],
            correctIndex: 1,
            explanation: "Move-in documentation is your evidence. A timestamped email with 100+ photos makes it nearly impossible for a landlord to blame pre-existing damage on you at move-out. Ten minutes of photos routinely saves people over a thousand dollars.",
            difficulty: .medium,
            optionExplanations: [
                "Early rent builds goodwill, not evidence — deposit disputes are won with proof of move-in condition, not punctuality.",
                "Right — timestamped photos emailed on day one make pre-existing damage impossible to pin on you; ten minutes can save four figures.",
                "Bare walls won't save you from being blamed for the PREVIOUS tenant's damage — documentation will.",
                "A bigger deposit is just more of your money at risk — protection comes from evidence, not generosity."
            ]),
        QuizQuestion(id: "ab_01_q3", question: "Your heat breaks in January and the landlord ignores you for weeks. What's true in most states?",
            options: ["You just have to wait — it's their building", "Heat is part of the legal 'warranty of habitability' — you have enforceable rights, and your state may allow remedies like repair-and-deduct", "You can simply stop paying rent permanently", "You must pay for the repair yourself"],
            correctIndex: 1,
            explanation: "Working heat, hot water, and a pest-free unit are legally required living conditions in most states. Put every request in writing, keep copies, and check your state's tenant rights organization before withholding rent — remedies are powerful but state-specific, and doing it wrong can get you evicted.",
            difficulty: .hard,
            optionExplanations: [
                "'Their building, their timeline' is what bad landlords count on you believing — habitability law says otherwise in most states.",
                "Right — heat is a warranty-of-habitability item: document everything in writing, then use your state's specific remedies.",
                "Permanently stopping rent gets you evicted — withholding is regulated, state-specific, and procedural. Used wrong, your power becomes theirs.",
                "Paying yourself without process can forfeit reimbursement — repair-and-deduct exists in many states but has rules. Written notice first."
            ]),
    ]

    private static let ab02: [QuizQuestion] = [
        QuizQuestion(id: "ab_02_q1", question: "Why does Buy Now Pay Later feel 'free' even though it changes how much you spend?",
            options: ["Because it actually is free in every case", "Splitting a price into 4 small payments removes the psychological pain of spending — research shows people spend 10–40% more", "Merchants lower prices for BNPL users", "BNPL purchases build your savings"],
            correctIndex: 1,
            explanation: "BNPL was engineered to make $200 feel like $50. Merchants pay the BNPL company 2–6% of each sale because it reliably makes people buy more and hesitate less. The 'free' financing is paid for by your changed behavior.",
            difficulty: .easy,
            optionExplanations: [
                "'Actually free' ignores late fees, deferred interest, and the spending bump — merchants pay BNPL 2–6% BECAUSE it makes you buy more.",
                "Right — four small payments anesthetize the pain of paying, and people reliably spend 10–40% more; the real cost is your judgment.",
                "No price cut exists — if anything, the merchant's BNPL fees get baked into prices. The 'deal' is psychological.",
                "BNPL builds nothing for you — no savings, often no credit benefit. It's a spending tool dressed as a payment plan."
            ]),
        QuizQuestion(id: "ab_02_q2", question: "What happens if you miss a BNPL payment?",
            options: ["Nothing — BNPL plans are always interest-free", "Late fees, frozen accounts, and potentially damage to your credit report", "The purchase is cancelled and refunded", "You automatically get a payment extension"],
            correctIndex: 1,
            explanation: "Klarna charges late fees, Afterpay can freeze your account, Affirm charges interest on longer plans — and missed payments can be reported to credit bureaus. Several invisible $40 payment plans stacking up at once is exactly how the trap is designed to work.",
            difficulty: .medium,
            optionExplanations: [
                "'Always interest-free' is the marketing — the fine print has late fees, account freezes, and real interest on longer plans.",
                "Right — late fees, frozen accounts, and possible credit damage; several invisible $40 plans stacking up is the trap working as designed.",
                "No undo button — the purchase stays yours, the debt stays yours, and a late fee joins them.",
                "Extensions aren't automatic — some apps offer them if you ask ahead, but missing silently triggers the penalty machine."
            ]),
        QuizQuestion(id: "ab_02_q3", question: "A BNPL plan advertises '0% APR for 12 months' with deferred interest. You pay off all but $50 by the deadline. What happens?",
            options: ["You owe interest only on the remaining $50", "Interest on the ENTIRE original balance is charged retroactively, back to the purchase date", "The $50 is forgiven", "Your rate stays 0% as long as you keep paying"],
            correctIndex: 1,
            explanation: "Deferred interest is the most predatory clause in consumer finance: miss the deadline by $50 and all 12 months of interest — often 26–30% APR on the full original amount — hits at once. Only use 0% promos if the cash is already set aside to pay in full.",
            difficulty: .hard,
            optionExplanations: [
                "Interest on just the $50 is how a FAIR product would work — deferred interest isn't fair: it charges the WHOLE original balance retroactively.",
                "Right — miss by $50 and twelve months of interest on the full amount lands at once; only use 0% promos with the cash already set aside.",
                "Forgiveness isn't in the contract — the $50 survives, and it drags a year of retroactive interest in with it.",
                "The 0% was conditional the whole time — 'deferred' means interest was accruing silently, waiting for you to slip."
            ]),
    ]

    private static let ab03: [QuizQuestion] = [
        QuizQuestion(id: "ab_03_q1", question: "You just turned 18 with no credit history. What's the standard first move?",
            options: ["Apply for five credit cards at once to maximize your limits", "Open one student or secured card, use it for one small recurring purchase, and autopay the full balance", "Take out a personal loan to prove you can repay", "Wait until 21 — credit before then is risky"],
            correctIndex: 1,
            explanation: "One card, one small purchase a month, autopay in full — that boring routine is the entire playbook. Twelve months of it typically builds a solid score without paying a cent of interest. Applying for many cards at once tanks your score with hard inquiries.",
            difficulty: .easy,
            optionExplanations: [
                "Five applications at once means five hard inquiries and a thin file that looks desperate — the score you're building drops before it starts.",
                "Right — one card, one small recurring charge, autopay in full: the boring routine that quietly builds an excellent score.",
                "A loan means paying interest just to LOOK responsible — a credit card used correctly builds the same history at zero cost.",
                "Waiting wastes your most valuable credit ingredient: time. Average account age matters, and 18 is when the clock can start."
            ]),
        QuizQuestion(id: "ab_03_q2", question: "Why set autopay for the FULL statement balance instead of the minimum?",
            options: ["Minimum payments don't count as on-time payments", "Payment history builds either way — but paying in full means you never pay a cent of interest", "Full payments earn double rewards", "Minimum payments are illegal under 21"],
            correctIndex: 1,
            explanation: "On-time minimum payments do protect your payment history, but carrying the rest of the balance costs 20%+ APR. Autopay-in-full gets you all of the credit-building with none of the interest. If you can't pay in full, you're spending beyond the card's real purpose.",
            difficulty: .medium,
            optionExplanations: [
                "Minimums DO count as on-time — that's not the problem. The problem is the 20%+ APR charged on everything you didn't pay.",
                "Right — full-balance autopay captures every credit-building benefit while paying the bank exactly $0 in interest.",
                "No double rewards for paying in full — the reward is real but different: zero interest, forever.",
                "Minimum payments are legal at any age — just expensive. The under-21 rules are about income when applying, not payment size."
            ]),
        QuizQuestion(id: "ab_03_q3", question: "Your first card has a $500 limit. For maximum score benefit, what should your reported balance stay under?",
            options: ["$450 (90%)", "$250 (50%)", "$150 (30%)", "$50 (10%)"],
            correctIndex: 3,
            explanation: "Under 10% utilization — about $50 on a $500 limit — produces the best scores. The commonly quoted 30% is a ceiling, not a target. One quirk: 0% can score slightly worse than 1–9%, so a small balance that you pay in full each month is ideal.",
            difficulty: .hard,
            optionExplanations: [
                "$450 is 90% utilization — to a scoring model, that looks like someone living on the card. High utilization is the score-killer.",
                "$250 is 50% — better than maxed, but models start penalizing well below half. The sweet spot is under 10%.",
                "$150 is the famous 30% — but that's the CEILING before serious damage, not the target. Under 10% is where top scores live.",
                "Right — under 10% (about $50 here) is where the best scores sit; 30% is a ceiling people mistake for a goal."
            ]),
    ]

    private static let ab04: [QuizQuestion] = [
        QuizQuestion(id: "ab_04_q1", question: "Senior year. Your family says 'we earn too much for aid — skip the FAFSA.' What's the smartest move?",
            options: [
                "Skip it — the form is long and you won't qualify anyway",
                "File it anyway — it's free, and it's the only gateway to work-study, subsidized loans, and some merit scholarships",
                "Wait until you've committed to a college, then decide",
                "Only file it if you're applying to private schools"
            ],
            correctIndex: 1,
            explanation: "FAFSA (Free Application for Federal Student Aid) takes about 30 minutes and costs nothing. Many middle-income families qualify for more than they expect — and plenty of schools require it even for merit aid. Skipping it is leaving money on the table unexamined.",
            difficulty: .easy,
            optionExplanations: [
                "'We earn too much' is the most expensive guess in college finance — the formula weighs family size, siblings in school, and more. File and find out.",
                "Right — FAFSA is free, takes about 30 minutes, and gates work-study, subsidized loans, and even some merit aid; always file.",
                "Waiting flips the order — aid offers ARRIVE with admissions decisions, and some aid is first-come. File early, decide later.",
                "Public schools use FAFSA too — it's the federal form behind nearly all aid everywhere, not a private-school thing."
            ]),
        QuizQuestion(id: "ab_04_q2", question: "Roughly how large can a maximum Pell Grant award be per academic year?",
            options: ["$500", "$1,500", "Over $7,000", "$50,000"],
            correctIndex: 2,
            explanation: "The maximum Pell Grant has been over $7,000 per academic year in recent years (it adjusts annually — studentaid.gov has the current figure) — and it never has to be repaid. Pell Grants are need-based awards for undergraduate students. Filing FAFSA as early as possible (Oct 1) maximizes your aid.",
            difficulty: .medium,
            optionExplanations: [
                "$500 wouldn't cover textbooks — the maximum Pell is more than ten times that.",
                "$1,500 still way undershoots — the max has been over $7,000 per year, and it never has to be repaid.",
                "Right — over $7,000 a year at the maximum, free and clear: the single best reason need-eligible students file FAFSA early.",
                "$50,000 would cover entire private tuitions — Pell is generous but not that generous. The max sits above $7,000."
            ]),
        QuizQuestion(id: "ab_04_q3", question: "What is the key difference between a subsidized and an unsubsidized federal student loan?",
            options: [
                "Subsidized loans have higher interest rates",
                "Subsidized loans: the government pays interest while you're in school. Unsubsidized: interest accrues from day one of disbursement",
                "Unsubsidized loans are only for graduate students",
                "Subsidized loans must be repaid immediately after graduation"
            ],
            correctIndex: 1,
            explanation: "Subsidized federal loans are need-based and the government covers the interest while you're enrolled at least half-time — so your balance doesn't grow in school. Unsubsidized loans accrue interest from disbursement day; unpaid interest capitalizes (gets added to principal) when repayment begins, increasing your total debt. Always exhaust subsidized loans first.",
            difficulty: .hard,
            optionExplanations: [
                "Rates are actually the SAME for undergrad subsidized and unsubsidized loans — the difference is who pays the interest during school.",
                "Right — subsidized means the government covers in-school interest, so your balance holds still while you study; exhaust those first.",
                "Backwards — grad students can ONLY get unsubsidized; subsidized loans are for need-eligible undergrads.",
                "Both get a six-month grace period after graduation — the repayment start isn't the difference; in-school interest is."
            ]),
    ]

    private static let ab05: [QuizQuestion] = [
        QuizQuestion(id: "ab_05_q1", question: "What's the basic formula for the ROI of any education path?",
            options: ["Tuition minus the cost of books", "The lifetime earnings boost minus (cost of the education + income you gave up while studying)", "Starting salary divided by four years", "The school's ranking times its acceptance rate"],
            correctIndex: 1,
            explanation: "Education is an investment, so run it like one: how much MORE will you earn, minus what it costs AND the income you skip while training. A $200k degree that adds $10k/year takes 20 years to break even. Run the numbers before you sign the loans.",
            difficulty: .easy,
            optionExplanations: [
                "Tuition minus books measures cost against cost — ROI needs the BENEFIT side: how much more you'll earn because of the credential.",
                "Right — earnings boost minus cost minus foregone income: run education like the investment it is.",
                "Salary over four years ignores both the cost AND the income you skipped while studying — half the equation is missing.",
                "Rankings and acceptance rates measure prestige, not payoff — a famous name with weak earnings outcomes can be a terrible investment."
            ]),
        QuizQuestion(id: "ab_05_q2", question: "Trade school costs $15,000 and raises your income from $35k to $65k per year. Roughly how long until the education pays for itself?",
            options: ["About 6 months", "About 5 years", "About 10 years", "About 20 years"],
            correctIndex: 0,
            explanation: "The income premium is $30k/year. $15,000 ÷ $30,000 = half a year to break even. Compare a $120k degree that adds $5k/year: 24-year payback. Neither path is automatically right — but the math is wildly different and almost nobody runs it.",
            difficulty: .medium,
            optionExplanations: [
                "Right — $15,000 cost ÷ $30,000 yearly income premium = about 6 months to break even; few investments anywhere pay back that fast.",
                "5 years would be the answer if the raise were $3k a year — here it's $30k a year, so the $15k cost repays in roughly half a year.",
                "10 years assumes a tiny income bump — divide the $15k cost by the actual $30k annual premium and it's six months.",
                "20 years describes the expensive-degree example, not this one — $15,000 ÷ $30,000 per year is half a year."
            ]),
        QuizQuestion(id: "ab_05_q3", question: "Where can you find real median wages and job-growth projections for any career?",
            options: ["Asking a few adults you know what they earn", "The BLS Occupational Outlook Handbook (bls.gov)", "A college's own marketing brochure", "The salary range on a single job posting"],
            correctIndex: 1,
            explanation: "The Bureau of Labor Statistics publishes median pay, required training, and 10-year growth projections for essentially every occupation — free. Pair it with one more data move: community college then transfer can save $40–60k for the identical four-year credential.",
            difficulty: .hard,
            optionExplanations: [
                "A few adults you know is a sample size of vibes — anecdotes from one city and one generation versus national median data.",
                "Right — the BLS Occupational Outlook Handbook has median pay and 10-year projections for nearly every job, free.",
                "A school's brochure is marketing — it gets paid when you enroll, so its numbers are curated. Check the neutral source.",
                "One job posting is one employer's budget on one day — medians across thousands of workers tell the real story."
            ]),
    ]

    private static let ab06: [QuizQuestion] = [
        QuizQuestion(id: "ab_06_q1", question: "You've saved exactly $8,000 and found an $8,000 used car. Why isn't your savings enough?",
            options: ["It is enough — the price is the price", "Sales tax, title, and registration add costs on top, then insurance and repairs start — the price tag is only the entry fee", "Used cars always need a 20% down payment", "Dealers add a mandatory financing fee to cash purchases"],
            correctIndex: 1,
            explanation: "The sticker is where the costs BEGIN. Sales tax, title, and registration vary by state but commonly add several hundred to over a thousand dollars at purchase. Then insurance starts the day you drive — teen rates are the highest of any age group — and used cars need repairs on their own schedule. The move: buy below your savings and keep the rest for fees and a repair fund.",
            difficulty: .easy,
            optionExplanations: [
                "The price is just the biggest line, not the only one — the state takes its cut (tax, title, registration), and insurance and repairs start immediately. Budgeting the sticker alone is how first cars become debt.",
                "Right — the real number is price plus tax, title, and registration, plus insurance from day one and a repair fund. Total cost of ownership, not sticker price, is the number that has to fit.",
                "Down payments only exist when you're borrowing — paying cash means no loan at all. The real gap here is taxes, fees, insurance, and repairs.",
                "Financing fees come with FINANCING — a cash purchase skips them entirely. What you can't skip is the state's tax-title-registration bill and the insurance meter."
            ]),
        QuizQuestion(id: "ab_06_q2", question: "Same $15,000 loan at 9% APR: 60 months costs about $311/month with roughly $3,700 total interest. The dealer offers 72 months at about $270/month. What does the longer loan actually do?",
            options: ["Saves you money — $41 less every month", "Costs about $800 more in total interest, and you owe more than the car is worth for longer", "Costs the same — the interest rate didn't change", "Cuts the interest, since each payment is smaller"],
            correctIndex: 1,
            explanation: "At 72 months the same loan runs to roughly $4,500 in interest — about $800 more than the 60-month version, for the identical car. Same rate, more months of balance for that rate to feed on. Dealers sell the payment because it sounds like a discount; the total is where the truth lives.",
            difficulty: .medium,
            optionExplanations: [
                "The $41/month is real — and it's the bait. You make 12 EXTRA payments, so the 'savings' adds up to about $800 more out of your pocket. Payment down, total up.",
                "Right — about $4,500 vs $3,700 in interest, plus an extra year of being underwater (owing more than the car's falling value). Watch the total, never the payment.",
                "The RATE didn't change, but the TIME did — interest accrues on the balance every month it exists, and 72 months gives it 12 more months to feed. Same rate, bigger bill.",
                "Smaller payments shrink the balance SLOWER, which means more interest, not less — each payment covers more interest and less principal. The math runs opposite to the instinct."
            ]),
        QuizQuestion(id: "ab_06_q3", question: "First question at the dealership: 'What monthly payment are you looking for?' Why is that the salesperson's favorite question?",
            options: ["It helps them find the car that genuinely fits your budget", "A target payment lets them stretch the loan term and pack in add-ons while still 'hitting your number'", "Monthly payment is legally how cars must be priced", "It's small talk — the real negotiation comes later"],
            correctIndex: 1,
            explanation: "Once you name a payment, almost any total can be made to 'fit' — stretch the term, fold in add-ons and financing markup, and your number still appears on the page while the real cost climbs. The counter-move: negotiate the out-the-door price in writing (price with tax, title, and every fee), and walk in pre-approved by a bank or credit union so their financing has to beat a real offer.",
            difficulty: .hard,
            optionExplanations: [
                "It sounds helpful — that's what makes it work. Your budget is about TOTAL cost, and the payment question exists to keep the total off the table.",
                "Right — the payment is a lever: longer term plus packed add-ons can hit any monthly number while the true cost grows. Negotiate the out-the-door price and bring your own pre-approval.",
                "No law prices cars by the month — the out-the-door price is exactly what you're entitled to demand in writing. Payment-first framing is a sales tactic, not a regulation.",
                "It IS the negotiation — anchoring you to a payment before you've seen the total is the opening move. By the time numbers go on paper, the frame is already set."
            ]),
    ]

    // MARK: - Insurance & Risk

    private static let ir01: [QuizQuestion] = [
        QuizQuestion(id: "ir_01_q1", question: "What is insurance, fundamentally?",
            options: ["A savings account for emergencies", "Transferring the risk of a catastrophic loss to a company, in exchange for a small regular premium", "A government benefit program", "An investment that grows over time"],
            correctIndex: 1,
            explanation: "Insurance is risk transfer: you pay a known small cost (the premium) so a company absorbs the unknown huge cost (the $30,000 accident). You're not trying to 'win' — you're capping your worst-case scenario at a price you can afford.",
            difficulty: .easy,
            optionExplanations: [
                "A savings account keeps the risk on YOU — insurance moves it. The premium buys someone else absorbing the catastrophe.",
                "Right — insurance caps your worst case at a price you can plan for: small certain cost, huge uncertain cost transferred.",
                "Some insurance is government-run, but the CONCEPT is risk transfer — paying to make a catastrophe someone else's bill.",
                "Most insurance grows nothing — premiums are spent whether or not you claim. You're buying protection, not returns."
            ]),
        QuizQuestion(id: "ir_01_q2", question: "What's the relationship between your deductible and your premium?",
            options: ["Higher deductible = higher premium", "Higher deductible = lower premium — you're taking on more of the small risk yourself", "They're completely unrelated", "Deductibles only exist on health insurance"],
            correctIndex: 1,
            explanation: "The deductible is what you pay before insurance kicks in. Agree to absorb more of the small stuff and the insurer charges you less monthly. Smart rule: set your deductible as high as your emergency fund can comfortably cover — never higher.",
            difficulty: .medium,
            optionExplanations: [
                "Intuition says more cost everywhere — but it's a seesaw: agreeing to a HIGHER deductible LOWERS the monthly premium.",
                "Right — take on more of the small risk yourself and the insurer charges less; set the deductible at what your emergency fund covers.",
                "They're directly linked — the deductible is the lever that moves your premium. More self-coverage, cheaper policy.",
                "Deductibles show up in auto, home, and renters policies too — the seesaw works the same everywhere."
            ]),
        QuizQuestion(id: "ir_01_q3", question: "Which kind of event is insurance actually FOR?",
            options: ["Predictable small costs, like oil changes", "High-severity, low-frequency events that would wipe you out — like a $30,000 accident", "Everyday purchases you might regret", "Anything you could already cover from savings"],
            correctIndex: 1,
            explanation: "Insurers price premiums above the expected cost of claims — that's how they profit. So insuring small, affordable risks loses you money on average; self-insure those with your emergency fund (risk retention). Buy insurance for the losses you genuinely couldn't absorb (risk transfer).",
            difficulty: .hard,
            optionExplanations: [
                "Insuring oil changes means paying a company overhead to budget for you — predictable costs belong in your budget, not a policy.",
                "Right — insurance is for the wipe-out events; self-insure the small stuff and transfer only what you couldn't survive.",
                "Regret isn't a peril — no policy covers bad purchases. Insurance handles losses, not decisions.",
                "If savings can absorb it, paying premium markup on it loses money on average — keep insurance for what savings can't handle."
            ]),
    ]

    private static let ir02: [QuizQuestion] = [
        QuizQuestion(id: "ir_02_q1", question: "What does the 'out-of-pocket maximum' on a health insurance plan mean?",
            options: [
                "The maximum amount the insurance company will ever pay",
                "The most you will pay for covered healthcare in one year — after which insurance covers 100%",
                "The monthly premium you pay regardless of medical use",
                "The deductible amount you pay before any coverage begins"
            ],
            correctIndex: 1,
            explanation: "The out-of-pocket maximum (OOP max) is your financial ceiling for covered in-network care in a plan year. Once you've paid your deductible + copays + coinsurance up to that limit, insurance pays 100% of covered costs for the rest of the year. It's the most important number when comparing plans — it caps your catastrophic exposure.",
            difficulty: .easy,
            optionExplanations: [
                "Backwards direction — the OOP max caps what YOU pay, not what they pay. After you hit it, insurance covers 100% of covered care.",
                "Right — it's your annual ceiling: deductible plus copays plus coinsurance can't exceed it, making it THE number for comparing plans.",
                "The premium is your fixed monthly cost regardless of care — the OOP max caps the variable costs when you USE care.",
                "The deductible is the FIRST threshold; the OOP max is the FINAL one. Deductible starts coverage; the max ends your spending."
            ]),
        QuizQuestion(id: "ir_02_q2", question: "Which health plan type typically pairs with a Health Savings Account (HSA) and why?",
            options: [
                "HMO — because it requires a primary care physician referral",
                "PPO — because it allows any doctor without a referral",
                "HDHP (High Deductible Health Plan) — the IRS requires HDHP enrollment to open an HSA",
                "Platinum ACA plan — because it has the lowest deductible"
            ],
            correctIndex: 2,
            explanation: "HSAs are only available to people enrolled in an HDHP (High Deductible Health Plan). The HSA triple tax advantage: contributions are pre-tax (reducing taxable income), money grows tax-free, and withdrawals for qualified medical expenses are tax-free. Unlike a Flexible Spending Account (FSA), HSA balances roll over every year and can be invested — making it a powerful long-term healthcare savings vehicle.",
            difficulty: .medium,
            optionExplanations: [
                "HMO referral rules have nothing to do with HSA eligibility — the IRS pairs HSAs specifically with high-deductible plans.",
                "PPO flexibility is nice but irrelevant here — HSA eligibility is defined by the plan's DEDUCTIBLE structure, not its network rules.",
                "Right — the IRS requires HDHP enrollment for an HSA, and the reward is the triple tax advantage: in, growth, and out all tax-free.",
                "A platinum low-deductible plan is the OPPOSITE of HSA-eligible — the high deductible is the legal entry requirement."
            ]),
        QuizQuestion(id: "ir_02_q3", question: "Under the Affordable Care Act (ACA), until what age can you stay on a parent's health insurance plan?",
            options: ["18", "21", "24", "26"],
            correctIndex: 3,
            explanation: "The ACA allows young adults to remain on a parent's health insurance plan until age 26, regardless of marital status, financial dependence, or whether you live with the parent. This is often the cheapest option for young adults — but once you turn 26, you have a 60-day Special Enrollment Period to find your own coverage through your employer or the ACA marketplace (healthcare.gov).",
            difficulty: .hard,
            optionExplanations: [
                "18 is when you become a legal adult, not when coverage ends — the ACA extends parental plans well past that.",
                "21 mixes this up with other age lines — health coverage on a parent's plan runs to 26.",
                "24 is a dependency cutoff in other contexts (like financial aid) — health insurance gives you until 26.",
                "Right — 26 regardless of marriage, money, or address, then a 60-day window to line up your own coverage."
            ]),
    ]

    private static let ir03: [QuizQuestion] = [
        QuizQuestion(id: "ir_03_q1", question: "Which car insurance coverage is legally required to drive in nearly every state?",
            options: ["Comprehensive — theft and weather damage", "Collision — repairs to your own car", "Liability — pays for injuries and damage you cause to OTHERS", "Roadside assistance"],
            correctIndex: 2,
            explanation: "Liability coverage is the legal minimum almost everywhere because it protects the people you might hurt. Collision (your car) and comprehensive (theft, hail, deer) are optional add-ons. Driving uninsured is illegal AND financially catastrophic — one accident can mean owing tens of thousands personally.",
            difficulty: .easy,
            optionExplanations: [
                "Comprehensive covers YOUR car against theft and weather — nice, but optional. The law cares about the damage you do to others.",
                "Collision fixes YOUR car — also optional. States mandate protecting the people you might hit, not your own bumper.",
                "Right — liability is the legal floor almost everywhere because it pays for harm you cause others; one uninsured crash can mean owing tens of thousands.",
                "Roadside assistance is a convenience add-on — no state requires a tow-truck membership to drive."
            ]),
        QuizQuestion(id: "ir_03_q2", question: "Your policy reads 25/50/25. What does the middle number mean?",
            options: ["A $50 monthly premium", "$50,000 maximum for ALL injuries in one accident, no matter how many people are hurt", "50% coinsurance after the deductible", "$50,000 for property damage"],
            correctIndex: 1,
            explanation: "25/50/25 = $25k bodily injury per person / $50k total per accident / $25k property damage. One serious multi-person accident can blow far past those caps — and you owe the rest. That's why state minimums are often dangerously low, and higher limits cost surprisingly little more.",
            difficulty: .medium,
            optionExplanations: [
                "Premiums aren't written into coverage codes — 25/50/25 describes LIMITS in thousands of dollars, not your monthly bill.",
                "Right — $50k is the per-ACCIDENT cap for everyone's injuries combined, which one serious crash can blow straight past.",
                "Coinsurance is health-insurance vocabulary — auto liability numbers are dollar caps in thousands: per person, per accident, property.",
                "$50k property damage reads the wrong slot — property is the THIRD number ($25k here); the middle is total bodily injury per accident."
            ]),
        QuizQuestion(id: "ir_03_q3", question: "When does it make sense to DROP collision and comprehensive coverage on your car?",
            options: ["Never — always keep full coverage", "When the car's value gets low — a common rule: below roughly 10x what those coverages cost you per year", "The moment the car loan is paid off", "When you turn 25"],
            correctIndex: 1,
            explanation: "Collision/comprehensive can only ever pay out your car's value. If your car is worth $2,000 and those coverages cost $600/year, you're paying a third of the car's value annually to protect it. Keep liability always — it protects your whole financial future, not just the car.",
            difficulty: .hard,
            optionExplanations: [
                "'Never drop coverage' sounds prudent but ignores math — paying $600 a year to protect a $2,000 car is a trade your insurer loves.",
                "Right — when the car's value falls near 10x the coverage cost, self-insure the car and keep liability forever.",
                "The loan payoff lets you CHOOSE, but it isn't the trigger — a paid-off newer car may still be worth insuring. Value is the test.",
                "25 changes your premium, not the logic — the drop decision is about the car's value versus the coverage's cost, at any age."
            ]),
    ]

    private static let ir04: [QuizQuestion] = [
        QuizQuestion(id: "ir_04_q1", question: "Your apartment building catches fire. Whose insurance replaces your laptop and clothes?",
            options: ["Your landlord's — they own the building", "Your renters insurance — the landlord's policy covers the building, never your belongings", "The city's", "Nobody's — you start over"],
            correctIndex: 1,
            explanation: "This is the single most common renters-insurance misunderstanding. The landlord's policy rebuilds the walls; everything inside your unit is your problem. Renters insurance runs roughly $15/month — your laptop alone is worth more than a year of premiums.",
            difficulty: .easy,
            optionExplanations: [
                "The most common renters mistake — the landlord's policy rebuilds WALLS. Everything you own inside is on you, about $15 a month to cover.",
                "Right — the landlord covers the building, you cover your stuff; one laptop is worth more than years of renters premiums.",
                "The city doesn't insure private belongings — disaster aid is rare, limited, and never a plan.",
                "'Start over' is only true if you skipped the ~$15-a-month policy — that's the entire pitch for renters insurance."
            ]),
        QuizQuestion(id: "ir_04_q2", question: "Besides your belongings, renters insurance also covers:",
            options: ["Your car's engine repairs", "Liability if a guest is injured in your place, plus hotel costs if your unit becomes unlivable", "Your roommate's belongings automatically", "Your rent if you lose your job"],
            correctIndex: 1,
            explanation: "Renters insurance has three parts: personal property (your stuff), liability (someone slips in your kitchen and sues), and additional living expenses (a hotel while fire damage is repaired). Roommates each need their own policy — yours doesn't cover their things.",
            difficulty: .medium,
            optionExplanations: [
                "Cars are auto-policy territory — renters insurance stops at your unit and your personal liability.",
                "Right — stuff, liability, and hotel costs: three protections in one cheap policy.",
                "Roommates need their OWN policies — yours covers your belongings and liability, not theirs.",
                "Job loss isn't a covered peril — renters insurance covers property and liability events, not income."
            ]),
        QuizQuestion(id: "ir_04_q3", question: "Your 3-year-old $1,500 laptop is stolen. How do 'replacement cost' and 'actual cash value' (ACV) policies differ?",
            options: ["They pay the same amount", "Replacement cost pays today's full price for a new equivalent; ACV deducts depreciation and might pay only ~$400", "ACV always pays more", "Replacement cost requires a police report; ACV doesn't"],
            correctIndex: 1,
            explanation: "ACV pays what your used laptop was worth — not what a new one costs. Replacement cost coverage pays to actually replace it. The premium difference is small; always choose replacement cost. And keep a photo inventory of your valuables in the cloud — it makes claims fast and complete.",
            difficulty: .hard,
            optionExplanations: [
                "Same payout would make the better coverage free — ACV deducts three years of depreciation; replacement cost doesn't.",
                "Right — replacement cost buys you a NEW equivalent; ACV pays used-laptop value, maybe $400. Always pick replacement cost.",
                "ACV pays LESS by definition — depreciation only subtracts. Replacement cost is the richer (and only slightly pricier) option.",
                "A police report relates to the theft claim either way — the policies differ on the PAYOUT MATH, not the paperwork."
            ]),
    ]

    private static let ir05: [QuizQuestion] = [
        QuizQuestion(id: "ir_05_q1", question: "When do you actually NEED life insurance?",
            options: ["The moment you turn 18", "When someone depends on your income — a spouse, kids, or family who couldn't pay the bills without your paycheck", "Whenever a salesperson recommends it", "Only after age 50"],
            correctIndex: 1,
            explanation: "Life insurance replaces your income for people who depend on it. No dependents = no need yet, no matter what a salesperson says. A teen buying life insurance is almost always a sign someone earned a commission, not that a real risk got covered.",
            difficulty: .easy,
            optionExplanations: [
                "Turning 18 creates no need — life insurance replaces income for people who DEPEND on it, and at 18 that's usually nobody.",
                "Right — life insurance exists for the people your paycheck supports; no dependents, no need yet, whatever the salesperson says.",
                "A salesperson's recommendation tracks their commission, not your risk — whole life pitched to teens is a commission story.",
                "Age isn't the trigger, dependents are — a 30-year-old parent needs it; a 60-year-old with grown kids and savings may not."
            ]),
        QuizQuestion(id: "ir_05_q2", question: "What does the classic advice 'buy term and invest the difference' mean?",
            options: ["Buy whole life — its savings component is the 'difference'", "Buy affordable term coverage and invest the premium savings yourself, since whole life costs 5–10x more for the same death benefit", "Term insurance is itself an investment", "Buy both term and whole life for full protection"],
            correctIndex: 1,
            explanation: "A healthy 25-year-old might pay ~$25–30/month for a $500k 20-year term policy; whole life with the same death benefit can run $300–400/month. Investing that ~$300 monthly difference in a Roth IRA typically builds far more wealth than a whole life policy's cash value.",
            difficulty: .medium,
            optionExplanations: [
                "That's the whole-life sales framing — the strategy says the opposite: skip whole life's 5–10x markup and invest the savings yourself.",
                "Right — term covers the death risk cheaply, and investing the ~$300 monthly difference typically beats whole life's cash value handily.",
                "Term is pure insurance — it builds nothing, and that's the point. The INVESTING happens separately, with the money you saved.",
                "Buying both means paying the whole-life markup anyway — the strategy exists to AVOID that markup, not double down on it."
            ]),
        QuizQuestion(id: "ir_05_q3", question: "Why do insurance agents so often push whole life policies?",
            options: ["Whole life is the best product for everyone", "Agents can earn 50–100% of the first year's premium in commission — an enormous conflict of interest", "Whole life is required by law for homeowners", "Term policies are illegal to advertise"],
            correctIndex: 1,
            explanation: "A $400/month whole life policy can pay the agent thousands in first-year commission; a $25/month term policy pays them very little. That incentive — not your best interest — drives many recommendations. Term life is a commodity: shop on price from multiple insurers.",
            difficulty: .hard,
            optionExplanations: [
                "'Best for everyone' describes no financial product — whole life suits narrow estate-planning cases, not the masses it's sold to.",
                "Right — first-year commissions of 50–100% of premium explain the enthusiasm; term is the commodity to shop on price.",
                "No law requires life insurance for homeowners — lenders require HOME insurance. A 'required' whole life pitch is a lie.",
                "Term is advertised everywhere, legally — its low price is exactly why agents don't lead with it."
            ]),
    ]

    private static let ir06: [QuizQuestion] = [
        QuizQuestion(id: "ir_06_q1", question: "The 6.2% Social Security tax taken from every paycheck funds what?",
            options: ["A personal savings account with your name on it", "Retirement, disability, and survivor benefits — and you're earning credits toward your own future benefit", "The military budget", "Your state government"],
            correctIndex: 1,
            explanation: "Social Security is insurance, not a piggy bank: today's workers fund today's retirees, while you earn work credits toward your own retirement benefit. It also covers you NOW — if you became disabled, SSDI could replace part of your income decades before retirement age.",
            difficulty: .easy,
            optionExplanations: [
                "No personal account exists with your name on a pile of cash — today's taxes pay today's beneficiaries while you bank CREDITS toward yours.",
                "Right — it's social insurance: retirement, disability, and survivor protection, with credits accruing from your very first job.",
                "The military runs on general taxes — the 6.2% is earmarked: it funds Social Security benefits specifically.",
                "It's a federal program — states never touch the 6.2%. State taxes are the separate line on your stub."
            ]),
        QuizQuestion(id: "ir_06_q2", question: "You're laid off through no fault of your own. What does unemployment insurance do?",
            options: ["Pays your full salary indefinitely", "Temporarily replaces roughly 40–50% of your wages — up to about 26 weeks in most states — while you look for work", "Sends a one-time $1,000 check", "Only covers government employees"],
            correctIndex: 1,
            explanation: "Apply the same week you're laid off — processing takes 2–3 weeks. Quitting or being fired for cause generally doesn't qualify; layoffs do. Benefit amounts and duration vary a lot by state. It's a bridge, not a salary — which is exactly why the emergency fund exists too.",
            difficulty: .medium,
            optionExplanations: [
                "Full salary forever would remove the job-search incentive the system intentionally keeps — UI is a partial, temporary bridge.",
                "Right — roughly 40–50% of wages for up to about 26 weeks; apply the week you're laid off, because processing takes weeks.",
                "Not a one-time check — it's weekly payments, sized to your prior wages and capped by your state.",
                "It covers most W-2 workers, not just government ones — employers fund it through payroll taxes on nearly everyone."
            ]),
        QuizQuestion(id: "ir_06_q3", question: "What's the difference between Medicare and Medicaid?",
            options: ["They're two names for the same program", "Medicare is health insurance mainly for people 65+; Medicaid covers low-income individuals at any age", "Medicare is for the poor; Medicaid is for seniors", "Both are private insurance plans you buy at work"],
            correctIndex: 1,
            explanation: "Easy mnemonic: MediCARE is for the CAREworn (65+, funded by that 1.45% paycheck tax), MedicAID AIDs people with low incomes at any age. They're separate programs with separate rules — and some people qualify for both. Eligibility details vary by state for Medicaid.",
            difficulty: .hard,
            optionExplanations: [
                "Two very different programs share a prefix — one is age-based insurance, the other income-based assistance.",
                "Right — MediCARE for 65+, MedicAID for low income at any age: separate rules, and some people qualify for both.",
                "Flipped — the mnemonic helps: medicAID AIDs low-income people; mediCARE covers seniors.",
                "Both are GOVERNMENT programs — Medicare via payroll taxes, Medicaid via federal-state funding. Neither is bought at work."
            ]),
    ]
}
