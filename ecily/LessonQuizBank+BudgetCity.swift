//  LessonQuizBank+BudgetCity.swift
//  ecily
//
//  Quiz questions for Budget City. Split out of LessonQuizBank.swift
//  (one file per world; main file keeps the lookup + registry).

import Foundation

extension LessonQuizBank {

    // MARK: - Budget City

    static let bc01: [QuizQuestion] = [
        QuizQuestion(id: "bc_01_q1", question: "You and a friend trade chores for snacks, but you keep arguing about how many bags of chips mowing the lawn is 'worth.' Which job of money would fix this?",
            options: ["Medium of exchange, a thing to hand over instead of chores", "Store of value, a way to bank that worth for later", "Unit of account, one shared measure to price both sides", "None of money's jobs, every trade fights like this"],
            correctIndex: 2,
            explanation: "Money's third job is unit of account: a common yardstick for value. Once everything is priced in dollars, lawn mow vs chips becomes simple math. Its other two jobs are medium of exchange and store of value.",
            difficulty: .easy,
            optionExplanations: [
                "Cash in hand would end the chores for chips swap, true. But the fight is about what each thing is WORTH, and only a shared measuring stick settles that.",
                "Store of value solves saving for later, not arguing about worth today. Your problem isn't time. It's that you two have no common yardstick.",
                "Right, unit of account is money as a measuring stick. Price the mow and the chips in dollars and the argument turns into simple math.",
                "Feels true if you've only ever bartered, but that's the trap. Pricing both sides in dollars is exactly how money kills this argument."
            ]),
        QuizQuestion(id: "bc_01_q2", question: "Instead of trading your old console straight across for a friend's skateboard, you sell it for $120 cash and buy the exact board you want somewhere else. What job did money just do?",
            options: ["Store of value, it parked your worth over time", "Medium of exchange, it bridged two trades you couldn't swap", "Unit of account, it measured what each item was worth", "Price guarantee, it proved both items were fairly priced"],
            correctIndex: 1,
            explanation: "That's medium of exchange: money is the universal middleman, so you never need to find someone who wants exactly what you have AND has exactly what you want. Bartering dies the moment a third option exists.",
            difficulty: .medium,
            optionExplanations: [
                "It did hold value briefly, but that's not the star of this trade. The point of the move was avoiding a perfect two way swap, which is the middleman job.",
                "Right, money sat in the middle so you didn't need someone who wants your console AND has your board. That double coincidence problem is why barter died.",
                "Money did measure the prices, but measuring wasn't the magic here. The magic was that cash split one impossible swap into two easy trades.",
                "Nice wish, but money never guarantees fairness. Prices come from negotiation. Money just made the trade possible without a perfect match."
            ]),
        QuizQuestion(id: "bc_01_q3", question: "If printing money is basically free, why can't the government just print enough to make everyone rich?",
            options: ["It could, politicians simply choose not to do it", "More dollars chase the same goods, so each one buys less", "The gold supply caps how many dollars can be printed", "New dollars only reach banks, never reaching regular people"],
            correctIndex: 1,
            explanation: "When the money supply grows faster than the stuff there is to buy, prices inflate and each dollar buys less. The dollar hasn't been tied to gold since 1971. Its value rests entirely on trust, which is exactly why over printing destroys it.",
            difficulty: .hard,
            optionExplanations: [
                "Feels like a conspiracy, but it's math, not politics. Printing trillions wouldn't create more food, homes, or sneakers, just higher price tags on the same stuff.",
                "Right, wealth is stuff, not paper. Double the dollars without doubling the goods and prices roughly double too. Everyone has more money and nobody is richer.",
                "That was true once, but the US left the gold standard in 1971. Nothing physically stops the printer today. Only the inflation consequence does.",
                "Where new money enters does matter, but even if every citizen got a check, prices would still rise to absorb it. The problem is more dollars, same goods."
            ]),
    ]

    static let bc02: [QuizQuestion] = [
        QuizQuestion(id: "bc_02_q1", question: "Which of these is a NEED, not a want?",
            options: ["New AirPods", "Netflix subscription", "Bus fare to school", "Designer sneakers"],
            correctIndex: 2,
            explanation: "A need is something you can't safely function without. Transportation to school is a need. Everything else on this list is a want, nice to have, not necessary to survive.",
            difficulty: .easy,
            optionExplanations: [
                "AirPods feel essential when everyone has them, but that's social pressure talking, not survival. You'd function fine with $20 earbuds or none.",
                "It's only a few dollars a month, so it feels harmless. But cheap and necessary aren't the same thing. Entertainment is the textbook want.",
                "Right, you can't safely skip getting to school. The test isn't price, it's function: needs keep your life running, wants make it nicer.",
                "Shoes are a need. DESIGNER shoes are a want wearing a need costume. The jump from functional to flashy is where need quietly becomes want."
            ]),
        QuizQuestion(id: "bc_02_q2", question: "Money's tight this month and something has to be cut. Which category goes first, and why?",
            options: ["Needs first, they're the biggest line so they free the most", "Wants first, needs keep you alive so they get cut last", "Both equally, fairness across the budget is what matters", "Neither one, just cover the gap with a credit card"],
            correctIndex: 1,
            explanation: "This is the whole point of the needs and wants split: when money gets tight, the wants column is your shock absorber. People who never sorted them end up cutting groceries to keep subscriptions, or borrowing at 24% APR to keep both.",
            difficulty: .medium,
            optionExplanations: [
                "Tempting logic: biggest line, biggest savings. But cutting rent or groceries breaks your life. Size isn't the test. Survivability is.",
                "Right, wants are your shock absorber. Sorting needs from wants in calm times is what makes a tight month a downgrade instead of a crisis.",
                "Fairness is for splitting pizza, not budgets. Needs and wants aren't equals. One keeps you housed and fed, the other just keeps you entertained.",
                "The card feels like a painless escape hatch, but at roughly 24% APR this month's gap becomes next month's bigger one. Borrowing for wants digs the hole deeper."
            ]),
        QuizQuestion(id: "bc_02_q3", question: "You earn $800/month. Rent is $400, groceries are $150, and you spend $300 on clothes. What's the problem?",
            options: ["Rent is too high", "You spend $50 more than you earn", "Clothes count as a need", "There is no problem"],
            correctIndex: 1,
            explanation: "$400 + $150 + $300 = $850, but you only earn $800. You're $50 in the hole each month. The clothes, a want, are the flexible category to cut.",
            difficulty: .hard,
            optionExplanations: [
                "Rent at 50% of income is high, but it's a fixed need and it's not what breaks this budget. The real problem is the total: $850 out on $800 in.",
                "Right, $400 + $150 + $300 = $850 on $800 of income. You caught it. And the fix is sitting in the wants column: that $300 on clothes.",
                "Basic clothing can be a need, but $300 a month is a want. Either way, relabeling it doesn't fix the math. You're still spending more than you earn.",
                "Easy to miss if you don't add it up, which is exactly the point. $850 out on $800 in means a $50 hole every month, filled by debt or drained savings."
            ]),
    ]

    static let bc03: [QuizQuestion] = [
        QuizQuestion(id: "bc_03_q1", question: "You get paid $200. Put the 50/30/20 rule into action. Which split is right?",
            options: ["$100 needs / $60 wants / $40 savings", "$100 savings / $60 needs / $40 wants", "$120 needs / $60 wants / $20 savings", "$100 wants / $60 savings / $40 needs"],
            correctIndex: 0,
            explanation: "50% to needs ($100), 30% to wants ($60), 20% to savings ($40). The order matters as much as the math: the savings slice moves FIRST, before the wants get a chance to eat it.",
            difficulty: .easy,
            optionExplanations: [
                "Right, 50% needs ($100), 30% wants ($60), 20% savings ($40). And move the savings first, on payday, before the wants column ever sees it.",
                "Saving half sounds heroic, but that's not this rule, and unrealistic plans collapse fast. 50/30/20 gives needs the biggest slice because life is expensive.",
                "Check the percentages: $120 of $200 is 60% to needs and only 10% saved. The rule caps needs at 50% so savings always gets its full 20%.",
                "That puts the biggest slice on wants and the smallest on needs: fun month, rough landing. The 50 in 50/30/20 belongs to needs."
            ]),
        QuizQuestion(id: "bc_03_q2", question: "You make $500/month. Using 50/30/20, how much should go to savings?",
            options: ["$50", "$100", "$150", "$200"],
            correctIndex: 1,
            explanation: "$500 × 20% = $100 to savings. That's $1,200 per year just from a part-time job, and it compounds if you invest it.",
            difficulty: .medium,
            optionExplanations: [
                "$50 is 10%, half the target. Savings gets the 20 in 50/30/20: $500 × 0.20 = $100.",
                "Right, $500 × 20% = $100. Do that every month and it's $1,200 a year from a part-time job, before compounding even joins in.",
                "$150 is 30%, the WANTS slice, not savings. Easy to swap the two. Remember savings is the smallest number in 50/30/20.",
                "$200 is 40%, double the rule. Generous, but the question asks what 50/30/20 says, and the 20 means 20%: $100."
            ]),
        QuizQuestion(id: "bc_03_q3", question: "A high earner might adjust 50/30/20 to 70/10/20. What changed and why?",
            options: ["Needs grew to 70% and wants shrank to 10%", "They now save 70% because they can afford it", "They spend 70% on wants since they're rich", "The whole rule stops applying to high earners"],
            correctIndex: 0,
            explanation: "At higher incomes, actual needs like housing eat a bigger slice. Cutting wants to 10% and keeping savings at 20% still builds wealth. The framework is flexible. The 20% savings floor is what matters most.",
            difficulty: .hard,
            optionExplanations: [
                "Right, bigger incomes often come with bigger fixed needs like housing, so needs grows to 70% and wants shrinks to 10%. Notice what didn't move: the 20% savings floor.",
                "Saving 70% would be 20/10/70, not 70/10/20. The first number always belongs to needs. The savings slice here is still the familiar 20%.",
                "Rich or not, a 70% wants budget is how high earners end up broke, and it's not what these numbers say. The 70 here is needs, like an expensive city's rent.",
                "Backwards. The flexing IS the rule applying. The percentages bend to fit real life. The one non negotiable is keeping that 20% savings floor."
            ]),
    ]

    static let bc04: [QuizQuestion] = [
        QuizQuestion(id: "bc_04_q1", question: "How many months of expenses should your emergency fund cover?",
            options: ["About 1 month", "About 2 months", "Around 3 to 6 months", "A full 12 months"],
            correctIndex: 2,
            explanation: "3 to 6 months is the standard target. Less and you're exposed to any major setback. More and you're tying up money that could be invested.",
            difficulty: .easy,
            optionExplanations: [
                "One month vanishes with a single car repair or a short job gap. It's a start, but it's not a cushion. The target is 3 to 6 months.",
                "Two months sounds solid until you learn the average job search runs longer than that. 3 to 6 months is the standard for a reason.",
                "Right, 3 to 6 months covers a job loss, a medical surprise, or a major repair without debt. Less leaves you exposed. Much more starts costing you growth.",
                "A year of cash feels ultra safe, but past 6 months you're hoarding money that could be compounding in investments. Safety has an opportunity cost too."
            ]),
        QuizQuestion(id: "bc_04_q2", question: "Where should you keep your emergency fund?",
            options: ["Invested in stocks, chasing growth on it", "A high-yield savings account, liquid and safe", "Under your mattress, in physical cash", "Your everyday checking, easy to reach and spend"],
            correctIndex: 1,
            explanation: "Your emergency fund needs to be accessible (liquid), stable (not in stocks that can drop 40%), and earning some interest. A HYSA hits all three. A checking account earns nothing.",
            difficulty: .medium,
            optionExplanations: [
                "Growth sounds nice until the market drops 30% the same week your car dies. Emergency money must be stable. Stocks are for goals that can wait.",
                "Right, a HYSA is the sweet spot: instantly accessible, can't crash, and still earns real interest while it waits for an emergency.",
                "Mattress cash earns nothing, loses value to inflation every year, and can burn, flood, or walk away. Insured bank accounts exist for exactly this.",
                "If it sits next to your spending money, it becomes spending money. Checking also earns basically zero. Separation is half the protection."
            ]),
        QuizQuestion(id: "bc_04_q3", question: "Your monthly expenses are $1,200. What's the MINIMUM emergency fund target?",
            options: ["$600", "$1,200", "$3,600", "$7,200"],
            correctIndex: 2,
            explanation: "$1,200 × 3 months = $3,600 minimum. If you lose your job, that's 3 months to find new income without going into debt. Six months ($7,200) is even better if your income is variable.",
            difficulty: .hard,
            optionExplanations: [
                "$600 is half a month of expenses: one bad week, not an emergency fund. The minimum target is 3 months: $1,200 × 3.",
                "That's exactly one month. Helpful, but a job loss or injury usually takes longer than 30 days to recover from. Multiply by at least 3.",
                "Right, $1,200 × 3 = $3,600. That buys you three months to handle a job loss or big emergency without touching a credit card.",
                "$7,200 is the 6 month version, a great stretch goal, especially with variable income. But the question asks for the MINIMUM, which is 3 months: $3,600."
            ]),
    ]

    static let bc05: [QuizQuestion] = [
        QuizQuestion(id: "bc_05_q1", question: "What's the main difference between a checking and savings account?",
            options: ["Checking pays you more interest than savings", "Checking is for spending, savings is for growing", "Savings is always fee-free, checking always charges", "They're identical, just two names for one thing"],
            correctIndex: 1,
            explanation: "Checking is your spending wallet. Savings is your growing piggy bank. Each has a different job. Mixing them leads to spending what you meant to save.",
            difficulty: .easy,
            optionExplanations: [
                "Other way around. Checking usually earns little to nothing. The interest lives in savings. Checking's job is moving money, not growing it.",
                "Right, checking is the wallet, savings is the vault. Keeping them separate is what stops you from accidentally spending what you meant to keep.",
                "Fees depend on the bank, not the account type. Plenty of checking accounts are free and some savings accounts aren't. That's not the dividing line.",
                "If they were identical, banks wouldn't offer both. One is built for constant transactions, the other for storing money and earning interest."
            ]),
        QuizQuestion(id: "bc_05_q2", question: "A High-Yield Savings Account (HYSA) pays 4% APY. A regular savings account pays 0.01% APY. On $1,000, what's the annual difference?",
            options: ["About $0.10", "About $40", "About $400", "About $4,000"],
            correctIndex: 1,
            explanation: "4% of $1,000 = $40. 0.01% = $0.10. You earn about $40 more per year in a HYSA. Over decades, that gap compounds dramatically. Online banks like Ally, Marcus, and SoFi offer high-yield rates that move with the Fed, so compare current APYs before opening.",
            difficulty: .medium,
            optionExplanations: [
                "$0.10 is what the 0.01% account pays: the sad half of the comparison, not the difference. The HYSA earns about $40 more.",
                "Right, 4% of $1,000 is $40, versus a dime at 0.01%. Same money, same risk, 400x the interest, just for picking a better bank.",
                "$400 would be a 40% return, and no savings account pays that. Move the decimal: 4% of $1,000 is $40.",
                "$4,000 would mean your money quadrupled in a year in a savings account. If anyone promises that, it's a scam. The real answer is about $40."
            ]),
        QuizQuestion(id: "bc_05_q3", question: "APY stands for Annual Percentage Yield. What makes it different from a simple interest rate?",
            options: ["APY folds in the effect of compounding", "APY only counts the monthly payments", "APY always lands below the interest rate", "APY only applies to checking accounts"],
            correctIndex: 0,
            explanation: "APY accounts for compounding, earning interest on your interest. A 5% APY compounds monthly, so your effective return is slightly higher than a simple 5% rate. Always compare APY, not raw rates.",
            difficulty: .hard,
            optionExplanations: [
                "Right, APY bakes in compounding, the interest earned on your interest. That's why it's the honest number for comparing accounts.",
                "APY has nothing to do with payment schedules. It measures what your money earns in a year, compounding included.",
                "Backwards. Compounding pushes APY slightly ABOVE the simple rate. A 5% rate compounded monthly works out to about 5.12% APY.",
                "APY applies to anything that earns compounding interest: savings, CDs, money market accounts. Checking is actually where it matters least."
            ]),
    ]

    static let bc06: [QuizQuestion] = [
        QuizQuestion(id: "bc_06_q1", question: "You're $60 away from the $300 speaker you've saved months for. A concert ticket this Friday costs exactly $60. You buy the ticket. What's the opportunity cost?",
            options: ["$60, the price you paid for the ticket", "The speaker, the next-best thing you gave up", "Nothing, you got equal value back in fun", "$300, the full price of the speaker itself"],
            correctIndex: 1,
            explanation: "Opportunity cost isn't the price tag. It's the best alternative you gave up. The ticket cost $60 AND the speaker, for now. Neither choice is wrong, but you can't make a smart trade-off if you only see one side of it.",
            difficulty: .easy,
            optionExplanations: [
                "$60 is the price, not the opportunity cost. Opportunity cost is what the money COULD have done, which here was finishing off the speaker fund.",
                "Right, opportunity cost is the next-best thing you gave up: the speaker. Seeing both sides of a trade-off is what makes it a real decision.",
                "Even a great choice has an opportunity cost. Worth it doesn't mean free. The fun cost you the speaker, at least for now.",
                "You didn't lose the whole $300. Your savings are intact. You gave up the $60 that would have completed it, and with it, the speaker for now."
            ]),
        QuizQuestion(id: "bc_06_q2", question: "You spend $500 on a new phone instead of investing it at 7% annually. In 30 years, what's your opportunity cost?",
            options: ["$500", "$1,050", "About $3,800", "About $50,000"],
            correctIndex: 2,
            explanation: "$500 at 7% for 30 years = $500 × (1.07)^30 which is about $3,806. That's the real cost of that phone. Not $500, but nearly $3,800 in future wealth given up.",
            difficulty: .hard,
            optionExplanations: [
                "$500 is just the sticker price. Opportunity cost asks what that money would have become, and at 7% for 30 years it's nearly 8x more.",
                "$1,050 is roughly simple interest: $35 a year for 30 years. Compounding earns interest on the interest, which is why the real number is almost $3,800.",
                "Right, $500 × (1.07)^30 is about $3,800. Every big purchase quietly has two price tags: the one on the box, and the future one.",
                "$50,000 would take about 68 years at 7%, not 30. Compounding is powerful, but the right math is $500 × (1.07)^30, about $3,800."
            ]),
        QuizQuestion(id: "bc_06_q3", question: "Which statement best describes how opportunity cost affects everyday decisions?",
            options: ["Only big purchases ever carry an opportunity cost", "Every spending choice trades off another use of money", "Opportunity cost only ever shows up when you're investing", "Saving money carries no opportunity cost at all"],
            correctIndex: 1,
            explanation: "Every dollar spent is a dollar that can't be saved, invested, or used elsewhere. Even saving has opportunity cost: saved cash earns less than invested cash. It's always a trade-off.",
            difficulty: .medium,
            optionExplanations: [
                "Size doesn't create the trade-off, choice does. A $5 coffee has an opportunity cost just like a $500 phone. Small ones just add up quietly.",
                "Right, every dollar can only be used once, so every choice closes off an alternative. Opportunity cost isn't occasional. It's the price of choosing.",
                "Investing makes opportunity cost visible, but it doesn't own the concept. Skipping the movie to work a shift has one too. It applies to every decision.",
                "Even saving isn't free. Cash parked in savings gives up the higher returns investing might earn. There's no choice without a trade-off."
            ]),
    ]

    static let bc07: [QuizQuestion] = [
        QuizQuestion(id: "bc_07_q1", question: "Which of these is a classic red flag for a financial scam?",
            options: ["A bank advertising a guaranteed 1% return", "An investment promising 30% a month, zero risk", "A part-time job that pays $15 an hour", "A credit card carrying a 20% APR rate"],
            correctIndex: 1,
            explanation: "No legitimate investment offers guaranteed high returns with zero risk. That combination is the number one scam signal. If it sounds too good to be true, it is, every single time.",
            difficulty: .easy,
            optionExplanations: [
                "Boring and low is what legitimate looks like. A bank guaranteeing 1% is normal business. It's the thrilling promises you should fear.",
                "Right, high returns, guaranteed, zero risk: pick any two and it's still a lie. That combination is the universal signature of a scam.",
                "$15 an hour is just a wage, unexciting and real. Scams don't usually look modest. They look like lottery tickets someone is strangely eager to share.",
                "20% APR is painful but completely legal and disclosed, a real if expensive product, not a scam. The scam is the one promising you'll EARN 30% a month."
            ]),
        QuizQuestion(id: "bc_07_q2", question: "Someone DMs you saying you won a $500 gift card, but you need to pay $20 shipping first. What is this?",
            options: ["A legitimate promotion", "An advance-fee scam", "A phishing attack", "A government refund"],
            correctIndex: 1,
            explanation: "This is an advance-fee scam. You pay the fee and never receive anything. The gift card doesn't exist. Legitimate prizes never require upfront payment.",
            difficulty: .medium,
            optionExplanations: [
                "Real promotions never charge you to receive a prize. The moment winning costs money, it stopped being a promotion.",
                "Right, pay to receive your prize is the advance-fee scam in its purest form. The $20 is the whole point. The $500 card never existed.",
                "Close cousin, but phishing hunts your passwords and data. This one wants your money upfront, which is the advance-fee playbook.",
                "The government doesn't DM refunds, and never asks for shipping fees. Anyone official sounding who wants payment first is running a script."
            ]),
        QuizQuestion(id: "bc_07_q3", question: "Which resource can you use to verify if a financial advisor or broker is legitimate?",
            options: ["The advisor's own polished personal website", "FINRA BrokerCheck, the official broker registry", "Their follower count across social media", "How many YouTube videos they have posted"],
            correctIndex: 1,
            explanation: "FINRA BrokerCheck (brokercheck.finra.org) is the official tool to verify brokers and advisors. It shows licenses, complaints, and disciplinary history. Anyone legit will be in there. Always verify independently.",
            difficulty: .hard,
            optionExplanations: [
                "Their own website says whatever they want it to. Verification only counts when it comes from a source they don't control.",
                "Right, BrokerCheck is the official registry: licenses, employment history, complaints, and disciplinary actions. Anyone legitimate shows up there.",
                "Followers are bought and sold by the thousand. Audience size measures marketing skill, not licenses. Some of the biggest scams had the biggest followings.",
                "A YouTube catalog proves they can talk, not that they're licensed to manage money. Check the regulator's database, not the content feed."
            ]),
    ]

    static let bc08: [QuizQuestion] = [
        QuizQuestion(id: "bc_08_q1", question: "In zero-based budgeting, what happens to every dollar you earn?",
            options: ["It heads straight into savings, all of it", "It gets a specific job before the month starts", "It sits in checking until you happen to need it", "Half of it gets saved automatically for you"],
            correctIndex: 1,
            explanation: "Zero-based budgeting means income minus all assigned expenses equals zero. Every dollar has a purpose, whether savings, bills, or fun, before you spend it. Nothing floats freely.",
            difficulty: .easy,
            optionExplanations: [
                "Saving everything isn't a budget, it's a wish. Zero-based budgeting assigns every dollar a job, and savings is just one of the jobs.",
                "Right, income minus assigned dollars equals zero. When every dollar has a job before the month starts, none of them wander off.",
                "Money sitting until needed is exactly what zero-based budgeting eliminates. Unassigned dollars are the ones that vanish on impulse buys.",
                "A fixed 50% auto-save is a different rule, and not this one. Zero-based budgeting is about assigning ALL dollars on purpose, whatever the split."
            ]),
        QuizQuestion(id: "bc_08_q2", question: "Variable expenses change month-to-month. Which of these is a variable expense?",
            options: ["Monthly rent", "Netflix subscription", "Groceries", "Car insurance payment"],
            correctIndex: 2,
            explanation: "Groceries vary. You might spend $150 one month and $200 the next. Rent, subscriptions, and insurance are fixed. Budgeting for variables means estimating based on history.",
            difficulty: .medium,
            optionExplanations: [
                "Rent is the classic FIXED expense: same number every month, easy to plan around. Variable means the amount itself moves.",
                "Subscriptions are fixed by design. The same charge hits every month. That predictability is the opposite of variable.",
                "Right, groceries swing month to month, which is what makes them variable. Budgeting them means estimating from your own history, not copying last month.",
                "Insurance premiums are locked in by your policy: fixed. Variable expenses are the ones where the number itself changes, like food or gas."
            ]),
        QuizQuestion(id: "bc_08_q3", question: "You budget $200 for food but only spend $160. What's the smartest move with the extra $40?",
            options: ["Spend it on something fun, since it's extra", "Roll it forward or send it to savings or debt", "Leave it in checking and just ignore it", "Cancel that food budget category entirely"],
            correctIndex: 1,
            explanation: "Budget surpluses should be redirected with intention, to savings, debt payoff, or the next month's same category. Treating it as fun money defeats the whole budget.",
            difficulty: .hard,
            optionExplanations: [
                "Extra money spent on impulse stops being a budget win. It's just delayed impulse spending. Surpluses need jobs too.",
                "Right, redirect it on purpose: next month's groceries, savings, or debt. A surplus only counts as progress if you decide where it goes.",
                "Money ignored in checking gets absorbed into random spending within weeks. Unassigned dollars don't wait patiently. They leak.",
                "One good month doesn't mean the category was wrong. Food costs swing. Killing the category just guarantees a surprise next month."
            ]),
    ]

    static let bc09: [QuizQuestion] = [
        QuizQuestion(id: "bc_09_q1", question: "What do FDIC and NCUA insurance actually protect?",
            options: ["Your investments from dropping in value", "Your deposits if the bank or credit union fails", "Your credit score from any future damage", "You from getting hit with overdraft fees"],
            correctIndex: 1,
            explanation: "FDIC insures bank deposits and NCUA insures credit union deposits, both up to $250,000 per depositor, per institution. If the institution collapses, you get your money back. Investments like stocks are never covered. Always confirm a bank is insured before depositing.",
            difficulty: .easy,
            optionExplanations: [
                "No insurance protects investments from losing value. Market risk is yours by design. FDIC covers bank DEPOSITS when the BANK fails.",
                "Right, if the institution collapses your deposits come back, up to $250,000 per person per institution. It's why a bank failure isn't your personal disaster.",
                "Credit scores have no insurance. They're just a record of your behavior. FDIC and NCUA are strictly about deposits surviving a bank failure.",
                "Overdraft fees are between you and your bank's fee schedule. Deposit insurance kicks in for one event only: the institution itself going under."
            ]),
        QuizQuestion(id: "bc_09_q2", question: "What is a credit union?",
            options: ["A bank that the government runs directly", "A member-owned nonprofit that returns profits to you", "A company whose main job is issuing credit cards", "A type of bank that only ever makes loans"],
            correctIndex: 1,
            explanation: "Credit unions are owned by their members, not shareholders. No profit motive means typically lower fees, better loan rates, and more forgiving service. Almost anyone can join one through an employer, school, or community group, and deposits are NCUA-insured just like FDIC.",
            difficulty: .medium,
            optionExplanations: [
                "Credit unions aren't government run. They're owned by their own members. The government's role is just insuring deposits through NCUA.",
                "Right, members are the owners, so profits cycle back as lower fees and better rates. It's a bank where the customers ARE the shareholders.",
                "Credit unions issue credit cards among many services, but so do banks. Their defining feature is ownership: members, not shareholders.",
                "Loans are one product, not the definition. Credit unions offer checking, savings, cards, and loans. What's different is who owns the place."
            ]),
        QuizQuestion(id: "bc_09_q3", question: "A bank charges a $12 monthly maintenance fee unless you keep a $1,500 minimum balance. If you can't keep the minimum, what does the account cost you per year?",
            options: ["$12", "$60", "$144", "$0, fees are refundable"],
            correctIndex: 2,
            explanation: "$12 × 12 months = $144 a year just to hold your own money, while the account likely pays you almost nothing in interest. Fee-free online banks and credit unions make this cost completely avoidable. Read the fee schedule before opening any account.",
            difficulty: .hard,
            optionExplanations: [
                "$12 is one month. The fee repeats every month you're under the minimum, twelve times a year.",
                "$60 would be five months of fees. This one bites all twelve: $12 × 12 = $144.",
                "Right, $12 × 12 = $144 a year just for holding your own money. Fee-free banks make that an entirely optional loss.",
                "Maintenance fees are not refundable. They're the bank's revenue, gone for good. The fix is choosing an account without them."
            ]),
    ]

    static let bc10: [QuizQuestion] = [
        QuizQuestion(id: "bc_10_q1", question: "'Only 3 left in stock!' is an example of which marketing tactic?",
            options: ["Social proof, the crowd-is-buying nudge", "Artificial scarcity, a manufactured shortage", "Price anchoring, a high number set nearby", "A loyalty reward, earned through repeat business"],
            correctIndex: 1,
            explanation: "Artificial scarcity manufactures urgency so you buy before thinking. The panic you feel is engineered, not real. The warehouse usually has plenty. If a deal requires you to decide in the next five minutes, that's your cue to walk away and decide tomorrow.",
            difficulty: .easy,
            optionExplanations: [
                "Social proof is thousands bought this: borrowed crowds, not vanishing stock. Only 3 left is manufactured shortage.",
                "Right, fake shortage creates real panic. The urgency you feel is the product. The warehouse is usually fine.",
                "Anchoring rigs your sense of price with a bigger number nearby. This trick rigs your sense of TIME: buy now or lose it forever.",
                "A loyalty reward gives you something for repeat business. This gives you nothing but a deadline and a racing pulse."
            ]),
        QuizQuestion(id: "bc_10_q2", question: "A store displays a $1,000 watch next to a $200 watch, making the $200 one feel like a bargain. What is this tactic?",
            options: ["Artificial scarcity", "Social proof", "Price anchoring", "A flash sale"],
            correctIndex: 2,
            explanation: "Anchoring: the first price you see becomes your reference point, so $200 feels cheap next to $1,000, even if the $200 watch is overpriced. Defend yourself by deciding what something is worth to YOU before you look at the price tags around it.",
            difficulty: .medium,
            optionExplanations: [
                "Scarcity pressures you with time, the almost gone line. This setup pressures you with comparison: the $1,000 watch exists to reframe the $200 one.",
                "Social proof leans on other people's choices. No crowd here, just a deliberately expensive neighbor making $200 look small.",
                "Right, the first big number becomes your reference point, and suddenly $200 feels cheap. Decide what it's worth to you BEFORE looking around it.",
                "A flash sale compresses time. This is pure price psychology. Nothing is discounted. Your sense of expensive just got recalibrated."
            ]),
        QuizQuestion(id: "bc_10_q3", question: "What is a 'dark pattern' in app or website design?",
            options: ["A dark-mode color scheme for night use", "Design built to quietly pull money from you", "Any advertising the FTC has outright banned", "Ads that are only scheduled to run at night"],
            correctIndex: 1,
            explanation: "Dark patterns weaponize design against your wallet: the free trial that auto-renews behind a deliberately confusing cancellation flow is the classic. Pre-checked add-ons, fees shown only at checkout, and subscriptions easy to start but hard to cancel all count. Each pattern has a name and a dollar value to the company. Recognizing them is the closest thing to immunity.",
            difficulty: .hard,
            optionExplanations: [
                "Dark mode is a color preference. Dark patterns are a wallet strategy. The name is about intent, not aesthetics.",
                "Right, design engineered against you: pre-checked boxes, surprise checkout fees, cancellation mazes. Naming the pattern is most of the defense.",
                "Most dark patterns are legal, for now, which is what makes them effective. They live in the gap between deceptive and merely clever.",
                "Nothing to do with the clock. The dark is the intent: design that quietly works for the company's revenue and against your judgment."
            ]),
    ]

    static let bc11: [QuizQuestion] = [
        QuizQuestion(id: "bc_11_q1", question: "A stranger online is selling concert tickets and insists you pay with Venmo or Cash App before they send anything. What's the real situation?",
            options: ["It's fine, Venmo refunds scams like a credit card", "It's a classic scam, P2P money is instant and gone", "It's safe enough as long as their profile looks real", "It's only risky if the tickets cost over $100"],
            correctIndex: 1,
            explanation: "P2P apps move money like handing over cash. No chargeback, no fraud department to claw it back. That's exactly why scammers demand them. Never pay a stranger ahead of goods. The refund-me-like-a-credit-card protection you're imagining only exists on actual credit cards.",
            difficulty: .easy,
            optionExplanations: [
                "That's the dangerous assumption the scam depends on. Venmo isn't a credit card. There's no chargeback, no fraud team clawing it back.",
                "Right, P2P payments are instant, irreversible cash. Scammers insist on them for exactly that reason: once sent, it's gone.",
                "Profiles are minutes of work to fake: photos, posts, mutual-looking friends. Realness of the profile proves nothing about the tickets.",
                "The amount changes how much you lose, not whether you lose it. A $40 scam and a $400 scam use identical mechanics."
            ]),
        QuizQuestion(id: "bc_11_q2", question: "You're selling AirPods online. The buyer sends a screenshot showing the payment 'pending' and says 'ship them and it'll clear.' What do you do?",
            options: ["Ship them now, the screenshot proves they paid", "Wait, only money in your actual balance counts", "Ship them once they confirm their mailing address", "Send them $1 first to verify the account is real"],
            correctIndex: 1,
            explanation: "Screenshots are free to fake, and it's one of the most common P2P scams. Real P2P payments land instantly. There is no legitimate pending until you ship. The money in your actual balance, inside the app, is the only proof that counts. No balance, no deal.",
            difficulty: .medium,
            optionExplanations: [
                "Screenshots are the cheapest thing on earth to fake. That image took 30 seconds in an editor. Pixels aren't payment.",
                "Right, real P2P money lands in your balance instantly. There is no legitimate pending until you ship. That line IS the scam.",
                "The address isn't the problem, the payment is. Confirming where to send free AirPods doesn't make the fake payment real.",
                "Sending money to verify just hands a scammer $1 and confirms your account is live. It runs backwards: their money in YOUR balance is the only test."
            ]),
        QuizQuestion(id: "bc_11_q3", question: "A stranger 'accidentally' sends you $400 on Cash App and begs you to send it back. Why is sending it back the losing move?",
            options: ["It isn't, returning it settles things fairly for both", "The oops was a stolen card, so it reverses and yours doesn't", "Accidental transfers become your money after 24 hours", "Sending money to an unverified account freezes yours"],
            correctIndex: 1,
            explanation: "This is the accidental-transfer scam: the oops payment comes from a stolen card. When the real cardholder disputes it, the app claws back the $400, but the $400 YOU sent was authorized, so it's gone for good. Never send it back yourself. Report the payment in the app and let the platform reverse it.",
            difficulty: .hard,
            optionExplanations: [
                "It feels like basic decency, which is exactly the lever the scam pulls. The kind move is reporting it in-app, not refunding it yourself.",
                "Right, the oops was paid with a stolen card. That payment gets reversed later. The money YOU sent was authorized and stays gone. You'd be out $400.",
                "No such rule exists. Mistaken transfers don't ripen into your property. The danger isn't keeping it. It's returning it before the original payment reverses.",
                "Account freezes aren't the trap here. The trap is timing: their stolen-card payment reverses, your genuine payment doesn't."
            ]),
    ]

}
