//  LessonQuizBank+CreditCity.swift
//  ecily
//
//  Quiz questions for Credit City. Split out of LessonQuizBank.swift
//  (one file per world; main file keeps the lookup + registry).

import Foundation

extension LessonQuizBank {

    // MARK: - Credit City

    static let cc01: [QuizQuestion] = [
        QuizQuestion(id: "cc_01_q1", question: "What is a credit score?",
            options: ["The cash sitting in your bank account", "A 300 to 850 rating of how reliably you repay", "The total credit card debt you currently carry", "The amount of money you earn each month"],
            correctIndex: 1,
            explanation: "A credit score is a snapshot of how trustworthy you are with borrowed money, on a 300 to 850 scale. Lenders use it to decide whether to lend and at what rate. Higher score, lower rates, thousands saved over a lifetime.",
            difficulty: .easy,
            optionExplanations: [
                "Your bank balance never touches your score. You can be rich with terrible credit or broke with excellent credit. The score tracks how you repay, not what you have.",
                "Right. 300 to 850, measuring how reliably you pay back what you borrow. Higher score, cheaper borrowing, and the gap adds up to thousands over a lifetime.",
                "Debt is one ingredient, not the score itself. You can carry a balance and still have great credit, as long as you pay it exactly as agreed.",
                "Income isn't in the formula at all. Credit bureaus don't even know your salary. The score watches behavior: payments, balances, and history."
            ]),
        QuizQuestion(id: "cc_01_q2", question: "How does a bad credit score affect your life beyond just loans?",
            options: ["It only changes the rate on car loans", "It can block apartments, raise insurance, and reach jobs", "It has no effect once you stop borrowing money", "It only matters when you apply for a mortgage"],
            correctIndex: 1,
            explanation: "Credit reaches far past loans. Landlords check it before renting. Insurers use it to price policies. Some employers review it. Cell carriers check it. A weak score adds friction to ordinary life.",
            difficulty: .medium,
            optionExplanations: [
                "Car loans are one door of many. The same number gets checked by landlords, insurers, cell carriers, and sometimes employers.",
                "Right. Credit follows you into apartments, insurance pricing, phone plans, even some job applications. A weak score adds friction everywhere.",
                "If only. Your score leaves the lending world constantly. Renting an apartment is often the first place teens find out it matters.",
                "Mortgages are the biggest stage, but far from the only one. The score gets pulled for rentals, premiums, deposits, and more."
            ]),
        QuizQuestion(id: "cc_01_q3", question: "On a $300,000 30-year mortgage: credit score 760 gets 6.5% rate; score 620 gets 8.5%. Roughly how much more does the 620 score pay?",
            options: ["About $5,000 more", "About $30,000 more", "About $148,000 more", "The same, rates are federally fixed"],
            correctIndex: 2,
            explanation: "At 6.5%, the monthly payment runs about $1,896 ($682k total). At 8.5%, about $2,307 ($830k total). The difference is roughly $148,000 over 30 years. Your credit score literally costs you or saves you six figures over a lifetime.",
            difficulty: .hard,
            optionExplanations: [
                "$5,000 wouldn't even cover ONE year of the payment gap. Two percentage points on $300k for 30 years compounds to six figures.",
                "$30,000 underestimates by about 5x. The 2% rate gap costs roughly $411 every month, for 360 months, which is about $148,000.",
                "Right. About $148,000: $1,896 a month at 6.5% versus $2,307 at 8.5%, over 30 years. A credit score is a six figure number wearing a three digit disguise.",
                "Mortgage rates are anything but federally fixed. They're priced per borrower, and credit score is a primary input. The gap here costs about $148,000."
            ]),
    ]

    static let cc02: [QuizQuestion] = [
        QuizQuestion(id: "cc_02_q1", question: "What is the single most important factor in your FICO credit score?",
            options: ["Length of credit history (15%)", "Credit mix (10%)", "Payment history (35%)", "Amounts owed (30%)"],
            correctIndex: 2,
            explanation: "Payment history is 35% of your FICO score, the single biggest slice. Paying on time, every time, is the number one move. One late payment can drop your score 100 points and stays on your report for 7 years.",
            difficulty: .easy,
            optionExplanations: [
                "History length matters (15%) but it mostly rewards patience. The heavyweight is payment history at 35%.",
                "Credit mix is the smallest slice at 10%. Lenders care most about one question: do you pay on time?",
                "Right. Payment history is 35%, the biggest factor by far. One late payment can cost 100 points and lingers for 7 years. On time, every time.",
                "Amounts owed is the strong runner up at 30%, but the crown belongs to payment history at 35%."
            ]),
        QuizQuestion(id: "cc_02_q2", question: "For optimal credit scoring, your credit utilization should be kept under:",
            options: ["50%", "30%", "10%", "Doesn't matter if you pay in full"],
            correctIndex: 2,
            explanation: "30% gets quoted everywhere, but research shows keeping utilization under 10% (per card AND total) produces the best scores. Even if you pay in full monthly, a high statement balance hurts your score for that month.",
            difficulty: .medium,
            optionExplanations: [
                "50% utilization actively hurts. Lenders read half used credit as strain. Even the casual guideline says under 30%.",
                "30% is the commonly quoted ceiling, but it's a speed limit, not a target. The best scores cluster under 10%.",
                "Right. Under 10%, per card and overall, is where top scores live. 30% is merely 'not hurting'; single digits is optimizing.",
                "Paying in full helps your wallet but doesn't erase the snapshot. The statement balance is what gets reported, so a high statement month dings the score anyway."
            ]),
        QuizQuestion(id: "cc_02_q3", question: "You have two credit cards: Card A has a $1,000 limit and $900 balance. Card B has a $5,000 limit and $100 balance. What's your total utilization?",
            options: ["10%", "90%", "16.7%", "45%"],
            correctIndex: 2,
            explanation: "Total utilization is total balances divided by total limits: $1,000 / $6,000 = 16.7%. But Card A alone sits at 90%, and high per card utilization hurts too. Pay down Card A to improve both numbers.",
            difficulty: .hard,
            optionExplanations: [
                "10% would need just $600 in balances across both cards, but you're carrying $1,000. The total comes to 16.7%.",
                "90% is Card A's individual utilization, a real problem but not the total. Across both cards, $1,000 ÷ $6,000 = 16.7%.",
                "Right. $1,000 ÷ $6,000 = 16.7% total. But Card A alone sits at 90%, and per card utilization counts too, so paying it down fixes both at once.",
                "45% would be the average of the two cards' rates, but utilization isn't averaged, it's totaled: $1,000 ÷ $6,000 = 16.7%."
            ]),
    ]

    static let cc03: [QuizQuestion] = [
        QuizQuestion(id: "cc_03_q1", question: "What is the easiest way for someone under 18 to start building credit?",
            options: ["Open a credit card in their own name", "Take out a car loan in their own name", "Get added to a parent's card as a user", "Open a savings account at a local bank"],
            correctIndex: 2,
            explanation: "As an authorized user on a parent's card, their on time payment history and the account's age get added to your credit report, even if you never use the card. It's the fastest credit building tool available under 18.",
            difficulty: .easy,
            optionExplanations: [
                "Under 18 you can't sign a credit card contract; minors legally can't hold one. The workaround is riding on a parent's account instead.",
                "A car loan needs income, credit, and adulthood, and starting credit with debt is backwards anyway. There's a free, zero risk option.",
                "Right. As an authorized user, the parent's on time history and account age flow onto YOUR report, even if you never touch the card.",
                "Savings accounts never report to credit bureaus; saving builds wealth, not credit history. The bureaus only watch borrowing behavior."
            ]),
        QuizQuestion(id: "cc_03_q2", question: "What is a secured credit card and why is it useful for building credit?",
            options: ["A locking card that physically protects your money", "A real card where your cash deposit sets the limit", "A prepaid debit card you load with your own cash", "A backup card you keep only for true emergencies"],
            correctIndex: 1,
            explanation: "A secured card asks for a deposit (say $200) that becomes your limit. The issuer reports to all 3 bureaus just like a regular card. After 6 to 12 months of responsible use, you can graduate to an unsecured card.",
            difficulty: .medium,
            optionExplanations: [
                "Nothing physical about it. 'Secured' means secured by money, not by a lock. Your deposit is the collateral the issuer holds.",
                "Right. Your deposit becomes your limit, the issuer reports to all three bureaus, and 6 to 12 clean months can graduate you to a regular card.",
                "Prepaid debit spends YOUR money and reports to nobody, so zero credit gets built. A secured card is real credit with a deposit behind it.",
                "Built for everyday use, like gas and small recurring bills, because history needs activity. A card kept only for emergencies builds nothing."
            ]),
        QuizQuestion(id: "cc_03_q3", question: "Why does 'too many new credit accounts' hurt your score?",
            options: ["More accounts always means more debt right away", "The inquiries read as desperation and lower your file age", "New accounts somehow earn you less interest back", "Credit bureaus quietly charge a fee per new account"],
            correctIndex: 1,
            explanation: "Each new account adds a hard inquiry (about 5 points) and pulls down your average account age. Five or more inquiries in 2 years can read as desperate for credit. Space new applications 6 to 12 months apart.",
            difficulty: .hard,
            optionExplanations: [
                "Opening accounts doesn't create debt by itself; empty cards carry no balance. The damage is the signal: inquiries plus a younger average age.",
                "Right. Every application adds a hard inquiry (about 5 points) and each new account dilutes your average age. A burst reads as financial distress.",
                "Credit accounts don't earn interest, that's backwards, and the score doesn't care about earnings. It cares about inquiries and account age.",
                "Bureaus charge no per account fees; they make money selling data, not billing you. The cost here is paid in points, not in dollars."
            ]),
    ]

    static let cc04: [QuizQuestion] = [
        QuizQuestion(id: "cc_04_q1", question: "Which of these is generally considered 'good debt'?",
            options: ["A 24% credit card balance on everyday stuff", "A 400% payday loan to cover this week's gap", "A 6.5% mortgage on a home that gains value", "An 8% car loan on a luxury car that drops fast"],
            correctIndex: 2,
            explanation: "Good debt builds net worth or earns more than it costs. A 6.5% mortgage on a home that gains 3 to 4% a year while building equity qualifies. Credit card balances and payday loans only destroy wealth.",
            difficulty: .easy,
            optionExplanations: [
                "24% on purchases that lose value instantly is the textbook BAD debt. Nothing about a carried card balance builds net worth.",
                "400% is wealth destruction at top speed. Payday loans are the most expensive debt legally available, and they build nothing.",
                "Right. A fair rate mortgage on a home that gains value builds equity while you live there. Debt that grows your net worth is the good kind.",
                "Cars lose value the moment they leave the lot, and luxury models drop more and faster. Financing that loss is the opposite of building wealth."
            ]),
        QuizQuestion(id: "cc_04_q2", question: "You borrow $20,000 for a nursing degree at 5% interest. The degree leads to a $70,000/year salary vs no degree ($35,000). Is this good or bad debt?",
            options: ["Bad, because borrowing money is always a mistake", "Good, because the return far outweighs the cost", "Neutral, it hangs on the interest rate alone", "Bad, you could have learned this free online"],
            correctIndex: 1,
            explanation: "The math: a $35k salary gap across a 40 year career is $1.4M in extra income. The $20k loan at 5% runs about $25k repaid over a standard 10 year term. That's roughly a 55 to 1 return. Debt that creates earning power far above its cost is genuinely good debt.",
            difficulty: .medium,
            optionExplanations: [
                "'All debt is bad' is a slogan, not analysis. This loan buys a $35k a year raise for about $25k total cost, and the math votes yes.",
                "Right. $35k more per year across a career versus about $25k repaid is a spectacular return. Debt that builds earning power is what good debt means.",
                "The rate matters, but it isn't the whole equation; the return is. Even at a higher rate, a $1.4M lifetime income gap dwarfs the cost.",
                "Free videos don't issue nursing licenses; credentials gatekeep this career. The degree IS the product, and its return is enormous."
            ]),
        QuizQuestion(id: "cc_04_q3", question: "Mathematically, when does consumer debt become 'good debt'?",
            options: ["Whenever the interest rate sits comfortably under 10%", "Whenever the borrowed dollar earns back more than it costs", "Never, since consumer debt is always a losing bet", "Whenever the total balance stays under five thousand"],
            correctIndex: 1,
            explanation: "The test is simple: if a borrowed dollar returns more than it costs (say, earning 12% when the loan costs 4%), the debt is mathematically good. In practice, few consumer debts clear that bar, because consumer goods don't generate returns.",
            difficulty: .hard,
            optionExplanations: [
                "A rate threshold alone proves nothing; 9% borrowed for a depreciating toy is still bad debt. The test is whether the return beats the cost.",
                "Right. Debt is good when the borrowed dollar reliably earns more than it costs, after risk. It's a high bar most consumer purchases never clear.",
                "'Never' overshoots; education and mortgages can clear the bar. The honest version is that it's rare, because consumer goods earn nothing.",
                "Balance size is irrelevant to the principle. A small loan for nothing productive is still bad; a large one with strong returns can be good."
            ]),
    ]

    static let cc05: [QuizQuestion] = [
        QuizQuestion(id: "cc_05_q1", question: "What is the danger of only making the minimum payment on a credit card?",
            options: ["Your credit score takes an immediate hit there", "You pay for years and owe way more in interest", "The bank cancels the card out from under you", "Your credit limit quietly shrinks each month"],
            correctIndex: 1,
            explanation: "A $1,000 balance at 24% APR with $25 minimum payments takes 5 plus years to clear and racks up $800 plus in interest. You end up paying nearly double what you bought. Minimum payments are designed to maximize the bank's profit.",
            difficulty: .easy,
            optionExplanations: [
                "Minimum payments PROTECT your score; they count as paying on time. The damage is quieter, years of interest piling onto the balance.",
                "Right. Minimums are built to stretch repayment for years. $1,000 at 24% with $25 payments means 5 plus years and $800 plus in interest, nearly double.",
                "Cards don't get cancelled for paying the minimum; issuers LOVE minimum payers. You're their most profitable customer, and that's the trap.",
                "Limits don't shrink from minimum payments. What grows is the interest, slowly, every month, exactly by design."
            ]),
        QuizQuestion(id: "cc_05_q2", question: "You carry a $2,000 balance at 20% APR for 12 months without paying it down. Roughly how much interest do you pay?",
            options: ["$20", "$200", "$400", "$600"],
            correctIndex: 2,
            explanation: "$2,000 at 20% is $400 a year in interest. That's about $33 a month, just for the privilege of owing money, and only if the balance never grows. Card interest compounds monthly, so it gets worse over time.",
            difficulty: .medium,
            optionExplanations: [
                "$20 would be a 1% rate, which credit cards only wish. At 20% APR, a $2,000 balance costs about $400 a year.",
                "$200 is a 10% rate, half the real one. At 20%, the interest on a $2,000 balance runs about $400.",
                "Right. $2,000 at 20% is $400 a year, about $33 every month, for nothing. And real card interest compounds monthly, so it's slightly worse.",
                "$600 would be a 30% APR; some cards get there, but this one is 20%, so about $400 on a $2,000 balance."
            ]),
        QuizQuestion(id: "cc_05_q3", question: "A store offers '24 months same as cash' financing. What hidden risk exists?",
            options: ["None at all, it really is the same as cash", "A balance at month 24 triggers all the interest", "The real term is secretly 12 months, not 24", "The store quietly tacks extra fees on after you buy"],
            correctIndex: 1,
            explanation: "Deferred interest is the trap. Miss paying 100% of the balance by month 24 and you get hit with all 24 months of interest at once, often 26 to 30% APR. 'Same as cash' only holds if you pay in full. Read the fine print.",
            difficulty: .hard,
            optionExplanations: [
                "If it were truly the same as cash, the financing wouldn't exist. The catch hides at month 24, and it lands retroactively.",
                "Right. Deferred interest means a $1 leftover at month 24 triggers all 24 months of interest at once, often near 30% APR. The catch is huge.",
                "The term doesn't secretly shrink; 24 months is real. What's hidden is what happens if ANY balance survives to the deadline.",
                "No surprise add on fees. The trap is older and meaner: interest accruing silently the whole time, charged in full if you miss the payoff."
            ]),
    ]

    static let cc06: [QuizQuestion] = [
        QuizQuestion(id: "cc_06_q1", question: "What is the average APR on a payday loan?",
            options: ["15-20%", "30-40%", "100-200%", "391% or higher"],
            correctIndex: 3,
            explanation: "Payday loans average 391% APR, and that's not a typo. A $200 loan due in 2 weeks usually costs $230 to $250 to repay. Roll it over and that $200 can cost $400 to $600 in fees within months.",
            difficulty: .easy,
            optionExplanations: [
                "15-20% is credit card territory, expensive, but payday loans make cards look generous. The real average is 391% APR.",
                "30-40% is roughly the worst credit cards and credit union PALs. Payday lending runs in a different universe: 391% on average.",
                "Even 100-200% undershoots. The average payday APR is 391%, a $200 two week loan costing $230 or more to repay.",
                "Right. 391% APR on average, and that's not a typo. Two week terms with fat fees, annualized, look small and cost everything."
            ]),
        QuizQuestion(id: "cc_06_q2", question: "What percentage of payday loans are rolled over or renewed rather than paid off?",
            options: ["About 10%", "About 30%", "About 50%", "About 80%"],
            correctIndex: 3,
            explanation: "About 80% of payday loans get rolled over. The whole model runs on repeat borrowers. Most people can't repay the full amount in 2 weeks, so they pay just the fee and renew. It's built on purpose as a debt trap.",
            difficulty: .medium,
            optionExplanations: [
                "If only 10% rolled over, payday lending would barely turn a profit. The model needs repeat borrowers, and gets them: about 80%.",
                "30% would mean most people escape after one loan. Reality is flipped: roughly 80% roll over, paying fee after fee after fee.",
                "Half would already be damning, but the truth is worse. About 80% of payday loans get rolled over or renewed instead of paid off.",
                "Right. About 80%. Most borrowers can't repay in two weeks, so they pay the fee and renew, exactly the cycle the product is built to create."
            ]),
        QuizQuestion(id: "cc_06_q3", question: "What is a better alternative to a payday loan for a $300 emergency?",
            options: ["A credit card cash advance, costly but far cheaper", "A credit union payday alternative loan, capped at 28%", "A second payday loan from a different lender", "Doing nothing and letting the debt pile up"],
            correctIndex: 1,
            explanation: "Credit unions offer Payday Alternative Loans at a 28% APR cap, still high but a fraction of 391%. Credit unions, community banks, and local nonprofits often have emergency funds for members. A credit card cash advance is another option.",
            difficulty: .hard,
            optionExplanations: [
                "A cash advance is the lesser evil (roughly 30% APR versus 391%), but the question asks for the BEST option, and credit unions beat it.",
                "Right. Payday Alternative Loans cap at 28% APR, under a tenth of payday rates. Credit unions built them on purpose as the escape hatch.",
                "A second payday loan to cover the first is the debt spiral's signature move. Now two 391% clocks are running at the same time.",
                "Ignoring a $300 emergency doesn't pause it; bills grow fees, collections, and credit damage. The move is cheaper borrowing, not no plan."
            ]),
    ]

    static let cc07: [QuizQuestion] = [
        QuizQuestion(id: "cc_07_q1", question: "What is the best free tool to check your credit report?",
            options: ["A credit repair company charging you $99 a month", "AnnualCreditReport.com, the free federally backed source", "Your bank's app, which shows a quick score number", "Experian's premium tier, with monitoring add ons"],
            correctIndex: 1,
            explanation: "AnnualCreditReport.com lets you pull reports from all 3 bureaus (Equifax, Experian, TransUnion) for free. By law, every American gets free weekly reports. Credit Karma is free too, but it shows a VantageScore, not your FICO.",
            difficulty: .easy,
            optionExplanations: [
                "Paying monthly for what the law gives you free is the credit repair industry's favorite trick. Start at the official source instead.",
                "Right. AnnualCreditReport.com is the federally backed source for free reports from all three bureaus, now available every week.",
                "Bank apps show a score, which is handy, but it's not your REPORT, and often a VantageScore. The full report lives at AnnualCreditReport.com.",
                "Experian's premium tier charges for monitoring extras. The report itself is yours free by law, no subscription required to read it."
            ]),
        QuizQuestion(id: "cc_07_q2", question: "If you discover fraudulent accounts on your credit report, what's the fastest protective action?",
            options: ["Wait a while and see if the accounts clear up", "Freeze your credit at all three bureaus right now", "Close out every bank account you currently hold open", "Mail the FTC a letter and wait about six months"],
            correctIndex: 1,
            explanation: "A credit freeze (also called a security freeze) stops anyone from opening new accounts in your name. It's free and takes minutes online at each bureau. Freeze first, then dispute the fraudulent accounts.",
            difficulty: .medium,
            optionExplanations: [
                "Fraud doesn't clear itself up; it compounds while you wait, and new accounts keep opening. Speed is the whole game here.",
                "Right. Freeze all three bureaus first; it blocks ANY new account in your name, free, in minutes. Then dispute the fake accounts one by one.",
                "Your bank accounts aren't the breach; your identity is. Closing them disrupts your life without stopping a single new fraudulent line.",
                "Reporting to the FTC at IdentityTheft.gov helps, but a letter and wait approach leaves the door open for months. Freeze first, paperwork second."
            ]),
        QuizQuestion(id: "cc_07_q3", question: "Child identity theft often goes undetected for years. Why is this particularly damaging?",
            options: ["Kids simply have less money for a thief to take", "The teen finds years of ruined credit at age 18", "It only ever damages the parents' credit record", "Banks step in and protect minors automatically"],
            correctIndex: 1,
            explanation: "Thieves target kids because no one checks a child's credit for years. By the time the victim applies for a first card or student loan at 18, they may find accounts, missed payments, even a mortgage opened in their name.",
            difficulty: .hard,
            optionExplanations: [
                "Thieves don't want a child's money; they want the clean, unwatched Social Security number. It's a blank credit identity nobody is checking.",
                "Right. The theft can run undetected for a decade, then surfaces at 18 on a first card or loan application. Years of damage, zero warning.",
                "It hits the child's OWN record: their SSN, their report, their problem at 18. The parents' credit stays untouched, which is why nobody notices.",
                "No automatic protection exists; banks don't monitor minors' credit. Parents have to freeze a child's file themselves, and few know they can."
            ]),
    ]

    static let cc08: [QuizQuestion] = [
        QuizQuestion(id: "cc_08_q1", question: "In the debt avalanche method, which debt gets every extra dollar first?",
            options: ["The debt that carries the very smallest balance", "The debt with the highest interest rate", "The debt you opened most recently", "The debt with the largest balance"],
            correctIndex: 1,
            explanation: "Avalanche means paying minimums on everything, then throwing every spare dollar at the highest interest rate. It's the mathematically best strategy because it minimizes the total interest you pay over the life of your debts.",
            difficulty: .easy,
            optionExplanations: [
                "Smallest balance first is the SNOWBALL, the motivation play. Avalanche is the math play, and the math says highest rate first.",
                "Right. The highest rate gets every extra dollar while everything else gets minimums. Mathematically, this is the cheapest path out of debt.",
                "Age of the debt is irrelevant to both methods; neither newest nor oldest matters. Avalanche sorts by one column only, which is the rate.",
                "Biggest balance first feels productive but wastes money. A big balance at a low rate bleeds slower than a small one at 26%."
            ]),
        QuizQuestion(id: "cc_08_q2", question: "The debt snowball method costs more in interest than avalanche. Why does it still work so well for many people?",
            options: ["It is secretly the cheaper option in the end", "Fast small wins build momentum, so people finish", "Lenders quietly forgive debts you snowball away", "It lifts your credit score noticeably faster too"],
            correctIndex: 1,
            explanation: "Snowball attacks the smallest balance first. The math is slightly worse, but the psychology is better: each paid off account is a visible win. That momentum makes snowball users more likely to finish. The best plan is the one you actually complete.",
            difficulty: .medium,
            optionExplanations: [
                "No secret math; snowball genuinely costs more in interest than avalanche. Its real edge is human, not financial, and that's the whole point.",
                "Right. Quick small balance wins build momentum, and momentum keeps people going. A costlier plan you finish beats an optimal one you quit.",
                "Lenders forgive nothing based on your payoff order; they don't even know which method you use. The benefit lives entirely in your behavior.",
                "Score effects are about the same either way; both methods clear the debt eventually. Snowball's edge is motivation, not credit mechanics."
            ]),
        QuizQuestion(id: "cc_08_q3", question: "You have a $300 store card at 26% APR, a $2,000 credit card at 22%, and a $9,000 car loan at 7%. Using avalanche with $200 extra per month, where does the $200 go first?",
            options: ["The car loan, because it is the biggest balance", "The $2,000 card, the biggest high rate balance", "The $300 store card, the highest rate at 26%", "Split the $200 evenly across all three debts"],
            correctIndex: 2,
            explanation: "Avalanche targets the highest RATE no matter the balance, so the 26% store card. It's gone in about six weeks, then that freed up payment rolls into the 22% card, then the car loan. That waterfall is why each payoff speeds up the next.",
            difficulty: .hard,
            optionExplanations: [
                "Biggest balance, lowest rate: the car loan is exactly where avalanche does NOT start. It costs 7% while the store card bleeds 26%.",
                "The $2,000 card is target number TWO. Avalanche ranks by rate, and 26% beats 22%, so the store card goes first despite its size.",
                "Right. 26% is the highest rate, so the $300 store card dies first in about six weeks, then its payment rolls into the 22% card. The waterfall builds.",
                "Splitting evenly feels fair but fights no fire. Diluted payments let the 26% card keep compounding. Concentration is the whole strategy."
            ]),
    ]

    static let cc09: [QuizQuestion] = [
        QuizQuestion(id: "cc_09_q1", question: "You're the loan officer. An applicant has a 780 credit score, but existing debt payments already eat 55% of their monthly income. Approve or deny?",
            options: ["Approve, a 780 is elite and the rest is noise", "Deny, their income can't absorb another payment", "Approve, but make them promise to budget tightly", "Deny, anyone carrying any debt is a bad risk"],
            correctIndex: 1,
            explanation: "Lenders weigh the 5 Cs: Character (history), Capacity (income versus payments), Capital (savings), Conditions, and Collateral. A great score can't fix a 55% debt load. Capacity is the C that sinks this application.",
            difficulty: .easy,
            optionExplanations: [
                "A 780 proves they've PAID reliably; it can't prove they can afford MORE. With 55% of income already committed, there's no room for your loan.",
                "Right. Capacity is the killer C here. Character (the 780) is great, but income already 55% eaten by payments leaves no realistic room for more.",
                "Promises aren't underwriting; lenders approve on numbers, not good intentions. The numbers say their income is already spoken for.",
                "Carrying debt isn't disqualifying; most approved borrowers have some. The problem is the PROPORTION: 55% of income is far past safe limits."
            ]),
        QuizQuestion(id: "cc_09_q2", question: "What's the difference between a secured and an unsecured loan?",
            options: ["A secured loan charges you no interest at all", "A secured loan is backed by collateral, so lower rate", "An unsecured loan never actually has to be repaid", "A secured loan lets you skip the credit check too"],
            correctIndex: 1,
            explanation: "Mortgages and car loans are secured: stop paying and the lender takes the house or car, so their risk and your rate are lower. Credit cards and personal loans are unsecured, with no collateral and higher rates. The lender's risk always shows up in your rate.",
            difficulty: .medium,
            optionExplanations: [
                "Secured loans absolutely charge interest, just less of it, because the collateral shrinks the lender's risk on the deal.",
                "Right. Collateral like a house or car backs the loan, so the lender's downside is covered and your rate drops. No collateral means a higher rate.",
                "Every loan must be repaid; unsecured just means no specific asset is pledged. Default still brings collections, lawsuits, and credit wreckage.",
                "Credit checks happen for both. Collateral reduces the lender's risk; it doesn't replace knowing whether you actually pay your bills."
            ]),
        QuizQuestion(id: "cc_09_q3", question: "Your gross monthly income is $4,000 and your total monthly debt payments are $1,800. Most lenders require DTI under 43%. Do you qualify?",
            options: ["Yes, your DTI works out to 25%", "No, your DTI is 45%, above the ceiling", "Yes, DTI counts only the mortgage payment", "No, carrying any debt at all disqualifies you"],
            correctIndex: 1,
            explanation: "DTI is $1,800 divided by $4,000, which is 45%. That's above the typical 43% ceiling, so most lenders decline, even with a great score. These hard underwriting limits hold no matter your FICO. The only two levers are paying down debt or raising income.",
            difficulty: .hard,
            optionExplanations: [
                "Check the division: $1,800 ÷ $4,000 is 45%, not 25%. A 25% DTI would mean only $1,000 in monthly payments.",
                "Right. $1,800 ÷ $4,000 = 45%, over the typical 43% ceiling. These limits hold regardless of credit score, so pay down debt or raise income.",
                "DTI counts ALL monthly debt payments: cards, car, student loans, and the proposed housing payment. Picking just the mortgage isn't how it works.",
                "Debt itself doesn't disqualify; almost every borrower has some. The ratio is what matters, and 45% sits just past the line."
            ]),
    ]

    static let cc10: [QuizQuestion] = [
        QuizQuestion(id: "cc_10_q1", question: "Your friend's loan application says 'co-signer required.' If you sign, what are you legally agreeing to?",
            options: ["To vouch for their character, the way a reference would", "To pay your half if they can't cover the full payment", "To pay the entire loan, every dollar, if they don't", "To get a courtesy call before the lender comes after them"],
            correctIndex: 2,
            explanation: "A co-signer is a full debtor from day one, on the hook for the entire balance, not a share of it. If payments stop, the lender can come straight after the co-signer, and in many states doesn't have to sue the borrower first. The loan and every payment, or miss, also land on the co-signer's report.",
            difficulty: .easy,
            optionExplanations: [
                "That's exactly the misread co-signing trades on; a reference costs nothing if things go wrong. A co-signature is a binding promise to PAY, enforceable in court.",
                "There is no 'half'; co-signed liability isn't split. Both signers each owe 100% of the balance, and the lender chases whichever one is easier to collect from.",
                "Right. Full liability for the whole debt. The lender asked for your signature precisely because their underwriting didn't trust the borrower to repay alone.",
                "No courtesy call is required. The first sign of trouble is often a late mark already sitting on YOUR report. You only get visibility if you demand account access up front."
            ]),
        QuizQuestion(id: "cc_10_q2", question: "What's the key difference between being an AUTHORIZED USER on someone's credit card and CO-SIGNING their loan?",
            options: ["They are the same thing under two different names", "A user can spend but owes nothing; a co-signer owes all", "An authorized user owes the debt; a co-signer does not", "Co-signing builds credit faster, so it's the better deal"],
            correctIndex: 1,
            explanation: "An authorized user can spend on the card and inherit its payment history, but has zero legal duty to pay. A co-signer is fully liable for the whole debt even if they never spent a cent. Authorized user is the classic zero risk teen move; co-signing is the opposite end of the scale.",
            difficulty: .medium,
            optionExplanations: [
                "The names mark opposite ends of the risk scale: one borrows someone's good history for free, the other takes on their entire debt.",
                "Right. A user gets the benefit (inherited history) with none of the liability; a co-signer gets all of the liability, often with none of the benefit.",
                "Exactly backwards. The authorized user owes nothing and can't be chased for the balance. The co-signer is the one the collection calls come for.",
                "Both can add history to your report, but 'faster' isn't the test. A user builds credit at zero risk; co-signing stakes your score on someone else."
            ]),
        QuizQuestion(id: "cc_10_q3", question: "You earn $5,000/month gross with $1,100 in monthly debt payments. You co-sign a friend's $400/month car loan and they never miss a payment. When YOU apply for a mortgage, what debt-to-income ratio does the lender see?",
            options: ["22%, because the co-signed loan isn't really yours", "30%, the $400 counts whether they pay or not", "8%, because only the co-signed loan counts here", "0%, since co-signed debts don't show on reports"],
            correctIndex: 1,
            explanation: "($1,100 + $400) divided by $5,000 is 30%. The co-signed payment counts in YOUR debt-to-income ratio for the life of the loan, because legally it's your obligation. The lender doesn't care that your friend has been flawless. That's the quiet cost of co-signing: it can shrink your own borrowing power for years even when nothing goes wrong.",
            difficulty: .hard,
            optionExplanations: [
                "22% is the math WITHOUT the co-signed loan ($1,100 ÷ $5,000), but you signed for that $400, so underwriting counts it as yours. A perfect record doesn't erase the obligation.",
                "Right. ($1,100 + $400) ÷ $5,000 = 30%. The co-signed payment rides in your DTI for the loan's whole life, quietly shrinking your borrowing power even when nothing goes wrong.",
                "8% counts ONLY the co-signed loan ($400 ÷ $5,000) and forgets your own $1,100. Lenders add every monthly obligation together, yours and co-signed alike.",
                "Co-signed loans absolutely show on your report; that's half the point of requiring a co-signer. The lender wants your report on the hook, not just your goodwill."
            ]),
    ]

}
