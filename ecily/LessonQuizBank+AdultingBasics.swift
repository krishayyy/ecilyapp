//  LessonQuizBank+AdultingBasics.swift
//  ecily
//
//  Quiz questions for Adulting Basics. Split out of LessonQuizBank.swift
//  (one file per world; main file keeps the lookup + registry).

import Foundation

extension LessonQuizBank {

    // MARK: - Adulting Basics

    static let ab01: [QuizQuestion] = [
        QuizQuestion(id: "ab_01_q1", question: "What is a security deposit on an apartment?",
            options: ["A nonrefundable application fee you never get back", "Your money the landlord holds, owed back if undamaged", "Just your first month of rent, paid a bit early upfront", "Optional damage insurance that quietly covers the landlord"],
            correctIndex: 1,
            explanation: "The deposit is YOUR money, held as protection against damage. State law sets the rules, including how fast it comes back after move-out (often 14 to 30 days) and what can legally be deducted. Normal wear and tear usually can't be charged to you.",
            difficulty: .easy,
            optionExplanations: [
                "Application fees are the ones you never get back. A deposit is your money, held in trust, owed back if you leave the place undamaged.",
                "Right. It's your money the landlord holds, and state law forces its return, usually within 14 to 30 days, minus real damage.",
                "First month's rent pays for housing. The deposit pays for nothing. It's collateral that comes back to you.",
                "Not optional and not insurance. It's a refundable holding governed by state law, including what can and can't be deducted."
            ]),
        QuizQuestion(id: "ab_01_q2", question: "What's the single best move to protect your security deposit?",
            options: ["Pay your rent a few days early every single month", "Photograph every wall on day one, then email it", "Promise the landlord you'll never hang a single thing on the walls", "Offer the landlord a much larger deposit upfront"],
            correctIndex: 1,
            explanation: "Move-in documentation is your evidence. A timestamped email with 100+ photos makes it nearly impossible for a landlord to blame old damage on you at move-out. Ten minutes of photos routinely saves people over a thousand dollars.",
            difficulty: .medium,
            optionExplanations: [
                "Early rent builds goodwill, not evidence. Deposit disputes are won with proof of move-in condition, not with punctuality.",
                "Right. Timestamped photos emailed on day one make old damage impossible to pin on you. Ten minutes can save four figures.",
                "Bare walls won't save you from being blamed for the previous tenant's damage. Documentation will.",
                "A bigger deposit is just more of your money at risk. Protection comes from evidence, not from generosity."
            ]),
        QuizQuestion(id: "ab_01_q3", question: "Your heat breaks in January and the landlord ignores you for weeks. What's true in most states?",
            options: ["You just have to wait it out, since it's their building", "Heat is legally required, so you have rights to enforce", "You can simply stop paying rent forever with zero risk at all", "You have to quietly cover the whole repair cost yourself"],
            correctIndex: 1,
            explanation: "Working heat, hot water, and a pest-free unit are legally required living conditions in most states. Put every request in writing, keep copies, and check your state's tenant rights group before withholding rent. The remedies are powerful but state-specific, and doing it wrong can get you evicted.",
            difficulty: .hard,
            optionExplanations: [
                "Their building, their timeline is what bad landlords count on you believing. Habitability law says otherwise in most states.",
                "Right. Heat falls under the warranty of habitability. Document everything in writing, then use your state's specific remedies.",
                "Permanently stopping rent gets you evicted. Withholding is regulated and procedural. Used wrong, your power becomes theirs.",
                "Paying yourself without process can forfeit reimbursement. Repair-and-deduct exists in many states but has rules. Written notice first."
            ]),
    ]

    static let ab02: [QuizQuestion] = [
        QuizQuestion(id: "ab_02_q1", question: "Why does Buy Now Pay Later feel 'free' even though it changes how much you spend?",
            options: ["Because it honestly is free in every single case", "Four small payments hide the pain of spending", "Merchants quietly lower their listed prices for BNPL users", "BNPL purchases actually build up your savings over time"],
            correctIndex: 1,
            explanation: "BNPL was engineered to make $200 feel like $50. Merchants pay the BNPL company 2 to 6% of each sale because it reliably makes people buy more and hesitate less. The free financing is paid for by your changed behavior.",
            difficulty: .easy,
            optionExplanations: [
                "Really free ignores late fees, deferred interest, and the spending bump. Merchants pay BNPL 2 to 6% because it makes you buy more.",
                "Right. Four small payments numb the pain of paying, and people reliably spend 10 to 40% more. The real cost is your judgment.",
                "No price cut exists. If anything, the merchant's BNPL fees get baked into prices. The deal is psychological, not financial.",
                "BNPL builds nothing for you. No savings, often no credit benefit. It's a spending tool dressed up as a payment plan."
            ]),
        QuizQuestion(id: "ab_02_q2", question: "What happens if you miss a BNPL payment?",
            options: ["Nothing at all, since these plans always stay interest-free", "Late fees, a frozen account, and credit damage", "The whole purchase just gets cancelled and fully refunded", "You quietly get an automatic, no-questions payment extension"],
            correctIndex: 1,
            explanation: "Klarna charges late fees, Afterpay can freeze your account, Affirm charges interest on longer plans, and missed payments can be reported to credit bureaus. Several invisible $40 plans stacking up at once is exactly how the trap is built to work.",
            difficulty: .medium,
            optionExplanations: [
                "Always interest-free is the marketing. The fine print has late fees, account freezes, and real interest on longer plans.",
                "Right. Late fees, frozen accounts, and possible credit damage. Several invisible $40 plans stacking up is the trap working.",
                "No undo button here. The purchase stays yours, the debt stays yours, and a late fee joins the pile.",
                "Extensions aren't automatic. Some apps offer them if you ask ahead, but missing silently just triggers the penalties."
            ]),
        QuizQuestion(id: "ab_02_q3", question: "A BNPL plan advertises '0% APR for 12 months' with deferred interest. You pay off all but $50 by the deadline. What happens?",
            options: ["You owe a little interest on just the leftover $50 balance", "Interest on the whole balance hits, back to day one", "The leftover $50 simply gets quietly forgiven by the lender", "Your rate stays parked at a flat 0% as long as you keep paying"],
            correctIndex: 1,
            explanation: "Deferred interest is the most predatory clause in consumer finance. Miss the deadline by $50 and all 12 months of interest, often 26 to 30% APR on the full original amount, hits at once. Only use 0% promos if the cash is already set aside to pay in full.",
            difficulty: .hard,
            optionExplanations: [
                "Interest on just the $50 is how a fair product would work. Deferred interest isn't fair. It charges the whole balance retroactively.",
                "Right. Miss by $50 and twelve months of interest on the full amount lands at once. Only use 0% promos with cash set aside.",
                "Forgiveness isn't in the contract. The $50 survives, and it drags a full year of retroactive interest in with it.",
                "The 0% was conditional the whole time. Deferred means interest was building silently, waiting for you to slip up."
            ]),
    ]

    static let ab03: [QuizQuestion] = [
        QuizQuestion(id: "ab_03_q1", question: "You just turned 18 with no credit history. What's the standard first move?",
            options: ["Apply for five cards at once to grab the biggest possible limits", "Open one starter card, one small charge, autopay in full", "Take out a personal loan just to prove that you can repay it", "Wait all the way until 21, since credit before then is too risky"],
            correctIndex: 1,
            explanation: "One card, one small purchase a month, autopay in full. That boring routine is the entire playbook. Twelve months of it typically builds a solid score without paying a cent of interest. Applying for many cards at once tanks your score with hard inquiries.",
            difficulty: .easy,
            optionExplanations: [
                "Five applications at once means five hard inquiries and a thin file that looks desperate. The score drops before it even starts.",
                "Right. One card, one small recurring charge, autopay in full. The boring routine that quietly builds an excellent score.",
                "A loan means paying interest just to look responsible. A credit card used correctly builds the same history at zero cost.",
                "Waiting wastes your most valuable credit ingredient: time. Average account age matters, and 18 is when the clock can start."
            ]),
        QuizQuestion(id: "ab_03_q2", question: "Why set autopay for the FULL statement balance instead of the minimum?",
            options: ["Minimum payments don't count as on-time payments at all", "History builds either way, but paying in full skips interest", "Paying the full statement balance quietly earns you double rewards", "Minimum payments are actually illegal for anyone under 21"],
            correctIndex: 1,
            explanation: "On-time minimum payments do protect your payment history, but carrying the rest of the balance costs 20%+ APR. Autopay in full gets you all of the credit building with none of the interest. If you can't pay in full, you're spending beyond the card's real purpose.",
            difficulty: .medium,
            optionExplanations: [
                "Minimums do count as on-time. That's not the problem. The problem is the 20%+ APR charged on everything you didn't pay.",
                "Right. Full-balance autopay captures every credit-building benefit while paying the bank exactly $0 in interest.",
                "No double rewards for paying in full. The reward is real but different. Zero interest, every single month.",
                "Minimum payments are legal at any age, just expensive. The under-21 rules are about income when applying, not payment size."
            ]),
        QuizQuestion(id: "ab_03_q3", question: "Your first card has a $500 limit. For maximum score benefit, what should your reported balance stay under?",
            options: ["$450 (90%)", "$250 (50%)", "$150 (30%)", "$50 (10%)"],
            correctIndex: 3,
            explanation: "Under 10% utilization, about $50 on a $500 limit, produces the best scores. The commonly quoted 30% is a ceiling, not a target. One quirk: 0% can score slightly worse than 1 to 9%, so a small balance you pay in full each month is ideal.",
            difficulty: .hard,
            optionExplanations: [
                "$450 is 90% utilization. To a scoring model, that looks like someone living on the card. High utilization is the score-killer.",
                "$250 is 50%, better than maxed out, but models start penalizing well below half. The sweet spot is under 10%.",
                "$150 is the famous 30%, but that's the ceiling before serious damage, not the target. Under 10% is where top scores live.",
                "Right. Under 10%, about $50 here, is where the best scores sit. 30% is a ceiling people mistake for a goal."
            ]),
    ]

    static let ab04: [QuizQuestion] = [
        QuizQuestion(id: "ab_04_q1", question: "Senior year. Your family says 'we earn too much for aid, so skip the FAFSA.' What's the smartest move?",
            options: [
                "Skip it, since the long form means you won't ever qualify anyway",
                "File it anyway, since it's free and gates work-study and loans",
                "Wait until you've fully committed to one college, then decide",
                "Only bother filing it if you happen to apply to private schools"
            ],
            correctIndex: 1,
            explanation: "FAFSA, the Free Application for Federal Student Aid, takes about 30 minutes and costs nothing. Many middle-income families qualify for more than they expect, and plenty of schools require it even for merit aid. Skipping it leaves money on the table unexamined.",
            difficulty: .easy,
            optionExplanations: [
                "We earn too much is the most expensive guess in college finance. The formula weighs family size, siblings in school, and more.",
                "Right. FAFSA is free, takes about 30 minutes, and gates work-study, subsidized loans, and even some merit aid. Always file.",
                "Waiting flips the order. Aid offers arrive with admissions decisions, and some aid is first-come. File early, decide later.",
                "Public schools use FAFSA too. It's the federal form behind nearly all aid everywhere, not just a private-school thing."
            ]),
        QuizQuestion(id: "ab_04_q2", question: "Roughly how large can a maximum Pell Grant award be per academic year?",
            options: ["Around $500 a year", "Around $1,500 a year", "More than $7,000", "Around $50,000 a year"],
            correctIndex: 2,
            explanation: "The maximum Pell Grant has been over $7,000 per academic year in recent years. It adjusts annually, so studentaid.gov has the current figure, and it never has to be repaid. Pell Grants are need-based awards for undergraduate students. Filing FAFSA as early as possible (Oct 1) maximizes your aid.",
            difficulty: .medium,
            optionExplanations: [
                "$500 wouldn't cover textbooks. The maximum Pell is more than ten times that amount.",
                "$1,500 still way undershoots. The max has been over $7,000 per year, and it never has to be repaid.",
                "Right. Over $7,000 a year at the max, free and clear. The single best reason need-eligible students file FAFSA early.",
                "$50,000 would cover entire private tuitions. Pell is generous but not that generous. The max sits above $7,000."
            ]),
        QuizQuestion(id: "ab_04_q3", question: "What is the key difference between a subsidized and an unsubsidized federal student loan?",
            options: [
                "Subsidized loans always come with noticeably higher interest rates",
                "On subsidized, the government covers your interest during school",
                "Unsubsidized loans are only ever offered out to graduate students",
                "Subsidized loans must be repaid the very moment you graduate"
            ],
            correctIndex: 1,
            explanation: "Subsidized federal loans are need-based, and the government covers the interest while you're enrolled at least half-time, so your balance doesn't grow in school. Unsubsidized loans accrue interest from disbursement day, and unpaid interest capitalizes (gets added to principal) when repayment begins, raising your total debt. Always exhaust subsidized loans first.",
            difficulty: .hard,
            optionExplanations: [
                "Rates are actually the same for undergrad subsidized and unsubsidized loans. The difference is who pays the interest in school.",
                "Right. Subsidized means the government covers in-school interest, so your balance holds still while you study. Use those first.",
                "Backwards. Grad students can only get unsubsidized loans. Subsidized loans are reserved for need-eligible undergrads.",
                "Both get a six-month grace period after graduation. The repayment start isn't the difference. In-school interest is."
            ]),
    ]

    static let ab05: [QuizQuestion] = [
        QuizQuestion(id: "ab_05_q1", question: "What's the basic formula for the ROI of any education path?",
            options: ["Just the tuition bill minus the full cost of all your books", "Extra lifetime earnings minus cost and income you skip", "Your starting salary simply divided evenly across four years", "The school's overall ranking multiplied by its acceptance rate"],
            correctIndex: 1,
            explanation: "Education is an investment, so run it like one. How much more will you earn, minus what it costs and the income you skip while training. A $200k degree that adds $10k a year takes 20 years to break even. Run the numbers before you sign the loans.",
            difficulty: .easy,
            optionExplanations: [
                "Tuition minus books measures cost against cost. ROI needs the benefit side: how much more you'll earn from the credential.",
                "Right. Earnings boost minus cost minus the income you skip. Run education like the investment it actually is.",
                "Salary over four years ignores both the cost and the income you skipped while studying. Half the equation is missing.",
                "Rankings and acceptance rates measure prestige, not payoff. A famous name with weak earnings can be a terrible investment."
            ]),
        QuizQuestion(id: "ab_05_q2", question: "Trade school costs $15,000 and raises your income from $35k to $65k per year. Roughly how long until the education pays for itself?",
            options: ["About 6 months", "About 5 years", "About 10 years", "About 20 years"],
            correctIndex: 0,
            explanation: "The income premium is $30k a year. $15,000 divided by $30,000 is half a year to break even. Compare a $120k degree that adds $5k a year: a 24-year payback. Neither path is automatically right, but the math is wildly different and almost nobody runs it.",
            difficulty: .medium,
            optionExplanations: [
                "Right. $15,000 cost divided by the $30,000 yearly premium is about 6 months. Few investments anywhere pay back that fast.",
                "5 years would fit if the raise were $3k a year. Here it's $30k a year, so the $15k cost repays in roughly half a year.",
                "10 years assumes a tiny income bump. Divide the $15k cost by the actual $30k annual premium and it's six months.",
                "20 years describes the expensive-degree example, not this one. $15,000 divided by $30,000 a year is half a year."
            ]),
        QuizQuestion(id: "ab_05_q3", question: "Where can you find real median wages and job-growth projections for any career?",
            options: ["Asking a handful of adults you know what they happen to earn", "The BLS Occupational Outlook Handbook at bls.gov", "A college's own glossy marketing brochure", "The pay range listed on one single job posting"],
            correctIndex: 1,
            explanation: "The Bureau of Labor Statistics publishes median pay, required training, and 10-year growth projections for essentially every occupation, free. Pair it with one more data move: community college then transfer can save $40 to 60k for the identical four-year credential.",
            difficulty: .hard,
            optionExplanations: [
                "A few adults you know is a sample size of vibes. Anecdotes from one city and one generation versus national median data.",
                "Right. The BLS Occupational Outlook Handbook has median pay and 10-year projections for nearly every job, free.",
                "A school's brochure is marketing. It gets paid when you enroll, so its numbers are curated. Check the neutral source.",
                "One job posting is one employer's budget on one day. Medians across thousands of workers tell the real story."
            ]),
    ]

    static let ab06: [QuizQuestion] = [
        QuizQuestion(id: "ab_06_q1", question: "You've saved exactly $8,000 and found an $8,000 used car. Why isn't your savings enough?",
            options: ["It is enough, since the price tag is simply the price", "Tax, title, and registration pile on, plus insurance", "Used cars always demand a full 20% down payment in cash", "Dealers tack on a required financing fee even to cash buys"],
            correctIndex: 1,
            explanation: "The sticker is where the costs begin. Sales tax, title, and registration vary by state but commonly add several hundred to over a thousand dollars at purchase. Then insurance starts the day you drive, teen rates are the highest of any age group, and used cars need repairs on their own schedule. The move: buy below your savings and keep the rest for fees and a repair fund.",
            difficulty: .easy,
            optionExplanations: [
                "The price is the biggest line, not the only one. The state takes its cut, and insurance and repairs start immediately. Budgeting the sticker alone is how first cars become debt.",
                "Right. The real number is price plus tax, title, and registration, plus insurance from day one and a repair fund. Total cost of ownership, not sticker price, is the number that has to fit.",
                "Down payments only exist when you're borrowing. Paying cash means no loan at all. The real gap here is taxes, fees, insurance, and repairs.",
                "Financing fees come with financing. A cash purchase skips them entirely. What you can't skip is the state's tax-title-registration bill and the insurance meter."
            ]),
        QuizQuestion(id: "ab_06_q2", question: "Same $15,000 loan at 9% APR: 60 months costs about $311/month with roughly $3,700 total interest. The dealer offers 72 months at about $270/month. What does the longer loan actually do?",
            options: ["Saves you real money, a clean $41 less every month", "Costs about $800 more total, and keeps you underwater longer", "Costs exactly the same, since the interest rate didn't change", "Cuts the interest, because each monthly payment is smaller"],
            correctIndex: 1,
            explanation: "At 72 months the same loan runs to roughly $4,500 in interest, about $800 more than the 60-month version, for the identical car. Same rate, more months of balance for that rate to feed on. Dealers sell the payment because it sounds like a discount. The total is where the truth lives.",
            difficulty: .medium,
            optionExplanations: [
                "The $41 a month is real, and it's the bait. You make 12 extra payments, so the savings adds up to about $800 more out of your pocket. Payment down, total up.",
                "Right. About $4,500 vs $3,700 in interest, plus an extra year of being underwater, owing more than the car's falling value. Watch the total, never the payment.",
                "The rate didn't change, but the time did. Interest accrues on the balance every month it exists, and 72 months gives it 12 more months to feed. Same rate, bigger bill.",
                "Smaller payments shrink the balance slower, which means more interest, not less. Each payment covers more interest and less principal. The math runs opposite to the instinct."
            ]),
        QuizQuestion(id: "ab_06_q3", question: "First question at the dealership: 'What monthly payment are you looking for?' Why is that the salesperson's favorite question?",
            options: ["It helps them find the one car that truly fits your real budget", "A payment target lets them stretch the term and add-ons", "Monthly payment is legally how every single car has to be priced", "It's just friendly small talk, and the real negotiation comes later"],
            correctIndex: 1,
            explanation: "Once you name a payment, almost any total can be made to fit. Stretch the term, fold in add-ons and financing markup, and your number still appears on the page while the real cost climbs. The counter-move: negotiate the out-the-door price in writing (price with tax, title, and every fee), and walk in pre-approved by a bank or credit union so their financing has to beat a real offer.",
            difficulty: .hard,
            optionExplanations: [
                "It sounds helpful, and that's what makes it work. Your budget is about total cost, and the payment question exists to keep the total off the table.",
                "Right. The payment is a lever. A longer term plus packed add-ons can hit any monthly number while the true cost grows. Negotiate the out-the-door price and bring your own pre-approval.",
                "No law prices cars by the month. The out-the-door price is exactly what you're entitled to demand in writing. Payment-first framing is a sales tactic, not a regulation.",
                "It is the negotiation. Anchoring you to a payment before you've seen the total is the opening move. By the time numbers go on paper, the frame is already set."
            ]),
    ]

}
