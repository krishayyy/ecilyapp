//  LessonQuizBank+TaxTown.swift
//  ecily
//
//  Quiz questions for Tax Town. Split out of LessonQuizBank.swift
//  (one file per world; main file keeps the lookup + registry).

import Foundation

extension LessonQuizBank {

    // MARK: - Tax Town

    static let tt01: [QuizQuestion] = [
        QuizQuestion(id: "tt_01_q1", question: "You get a raise that bumps you into the 22% bracket. A coworker warns: 'Careful, now ALL your income gets taxed at 22%. You might take home less!' Are they right?",
            options: ["Yes, crossing a bracket can shrink your take-home", "No, only dollars above the line hit the 22% rate", "Yes, unless you file a special exemption first", "No, every raise is fully tax-free for one year"],
            correctIndex: 1,
            explanation: "The most common tax myth in America. US brackets are marginal: 10% on the first slice, 12% on the next, 22% only on the top slice. A raise can never reduce your after-tax pay, so never turn down money to 'stay in a lower bracket.'",
            difficulty: .easy,
            optionExplanations: [
                "This is the myth in action. Brackets are marginal, so only dollars above the line get the new rate. No raise can shrink your take-home.",
                "Right. Only the slice above the threshold is taxed at 22%, and everything below keeps its lower rates. Never turn down a raise to 'stay in a lower bracket.'",
                "No exemption needed, because there's no problem to exempt. Marginal brackets already guarantee a raise always increases take-home pay.",
                "Raises are taxed like all wages, first year included. The real news is better: brackets are marginal, so the raise nets you more money regardless."
            ]),
        QuizQuestion(id: "tt_01_q2", question: "What is the difference between your marginal tax rate and your effective tax rate?",
            options: ["They always land on the exact same number", "Marginal is the rate on your last dollar earned", "Effective is the average across all your income", "Marginal applies only to investment income gains"],
            correctIndex: 1,
            explanation: "If you earn $50k, you don't pay 22% on all $50k. You pay 10% on the first slice, 12% on the next, and 22% only on the top slice, and the exact thresholds adjust for inflation every year. Your effective rate is much lower than your marginal bracket.",
            difficulty: .medium,
            optionExplanations: [
                "They only match for income entirely inside the bottom bracket. For everyone else, the effective rate sits well below the marginal one.",
                "Right. Marginal is the rate on your last dollar, and effective is the average across all your dollars. A 22%-bracket earner usually pays an effective rate in the low teens.",
                "True for effective, but that's the OTHER rate. Effective is the average; marginal is the rate on your last dollar. Both describe the same paycheck differently.",
                "Marginal rates apply to ordinary income of all kinds. Investment income has its own rules, but that's a different distinction entirely."
            ]),
        QuizQuestion(id: "tt_01_q3", question: "Federal taxes fund national programs. Which of these is primarily funded by federal income tax?",
            options: ["Your local weekly garbage collection routes", "Social Security, Medicare, and the military", "Your state's roads, bridges, and highways", "Your own city's police and fire departments"],
            correctIndex: 1,
            explanation: "Federal income tax funds national programs: Social Security, Medicare/Medicaid, national defense, and federal debt. State and local taxes fund roads, police, and schools. Understanding this helps you see where your money goes.",
            difficulty: .hard,
            optionExplanations: [
                "Garbage trucks run on local taxes, mostly property and city taxes. Federal income tax operates at national scale.",
                "Right. Social Security, Medicare, the military, and interest on the national debt eat most of the federal budget. That's where your Box 2 money goes.",
                "State roads come from state budgets, gas taxes especially. The federal layer funds national programs instead.",
                "City police are funded by city and state budgets. The federal slice of your paycheck works at the national level: defense and Social Security."
            ]),
    ]

    static let tt02: [QuizQuestion] = [
        QuizQuestion(id: "tt_02_q1", question: "What does the W-4 form do?",
            options: ["Reports your full annual income to the IRS", "Tells your employer how much tax to withhold", "Files your actual annual tax return for you", "Applies to the IRS to send you a refund"],
            correctIndex: 1,
            explanation: "The W-4 is your withholding instruction to your employer. It determines how much federal tax gets taken out of each paycheck. Get it wrong and you either owe big in April or give the IRS an interest-free loan.",
            difficulty: .easy,
            optionExplanations: [
                "Reporting income to the IRS is the W-2's job, and your employer files that, not you. The W-4 points the other direction: instructions to your employer.",
                "Right. The W-4 tells your employer how much tax to hold back from each check. Set it wrong and April brings either a surprise bill or proof you overpaid all year.",
                "Your annual return is the 1040, filed each spring. The W-4 is a one-time setup form you hand your employer when you start a job.",
                "There's no refund application. Refunds happen automatically when your 1040 shows you overpaid. The W-4 decides how much gets withheld in the first place."
            ]),
        QuizQuestion(id: "tt_02_q2", question: "The W-4 was redesigned in 2020. What replaced the old 'withholding allowances' system?",
            options: ["Nothing changed, you still claim allowances", "Steps for status, jobs, and dependent credits", "Your employer now picks your withholding amount", "A flat 20% withholding rate for every worker"],
            correctIndex: 1,
            explanation: "Allowances were eliminated in 2020. The modern W-4 works in steps: Step 1 is your filing status, Step 2 has a checkbox if you work multiple jobs, Step 3 claims dependent credits, and Step 4 lets you request extra withholding. For one simple job, most teens just complete Step 1 and sign.",
            difficulty: .medium,
            optionExplanations: [
                "Allowances are gone, eliminated in the 2020 redesign. If a guide mentions 'claiming allowances,' it's describing the old form.",
                "Right. The modern W-4 walks through steps: filing status, a multiple-jobs checkbox, dependent credits, extra withholding. One simple job? Step 1 and a signature.",
                "Your employer never picks for you. Withholding follows YOUR form. The redesign changed the questions, not who answers them.",
                "No flat rate exists, since withholding still scales with your situation. The steps personalize it; 20%-for-everyone would massively over-tax most teens."
            ]),
        QuizQuestion(id: "tt_02_q3", question: "You work two part-time jobs. Why might your withholding be less accurate with a standard W-4?",
            options: ["A W-4 only works for one single job at a time", "Each job withholds as if it's your only income", "Two jobs means you must file two tax returns", "The W-4 auto-adjusts itself for your extra jobs"],
            correctIndex: 1,
            explanation: "Each employer withholds tax as if that job is your only income. Combined, your tax bracket may be higher than either employer assumes. The W-4 Step 2 has a multiple-job checkbox, so use it to avoid underpaying.",
            difficulty: .hard,
            optionExplanations: [
                "The W-4 works fine with multiple jobs, since Step 2 exists precisely for that. The danger is forgetting to use it.",
                "Right. Each employer assumes its paycheck is your whole income, so both withhold at the lowest rates. Combined, you can land in a higher bracket than either planned for.",
                "Always one return, no matter how many jobs. All your W-2s feed into a single 1040. The issue is withholding accuracy, not paperwork count.",
                "Nothing automatic about it. Your employers don't know about each other, so coordinating them is your job via the Step 2 checkbox."
            ]),
    ]

    static let tt03: [QuizQuestion] = [
        QuizQuestion(id: "tt_03_q1", question: "What does Box 1 on your W-2 show?",
            options: ["The Social Security tax that was withheld", "Your total federal taxable wages for the year", "The state income tax that was withheld", "Your Medicare wages for the full year"],
            correctIndex: 1,
            explanation: "Box 1 is your total federal taxable wages. This is the number you report as income on your tax return. It may be less than your total pay if you contributed pre-tax to a 401k or health insurance.",
            difficulty: .easy,
            optionExplanations: [
                "Social Security tax has its own box, Box 4. Box 1 is the headline: your federal taxable wages.",
                "Right. Box 1 is your federal taxable wages, the number that flows onto your tax return. Pre-tax 401k or health contributions make it smaller than your gross pay.",
                "State withholding lives further down the form, Box 17. Box 1 is federal taxable wages, the starting line for your 1040.",
                "Medicare wages get Box 5, and they can differ from Box 1 because of pre-tax deductions. Box 1 is the federal income tax number."
            ]),
        QuizQuestion(id: "tt_03_q2", question: "Box 2 on your W-2 shows $1,200. You calculate you owe $800 in federal tax. What happens?",
            options: ["You owe the IRS $400 more", "You receive a $400 refund", "Nothing, you just file it", "You owe $1,200 to the IRS"],
            correctIndex: 1,
            explanation: "Box 2 is what was already withheld. If your withholding ($1,200) exceeds what you actually owe ($800), you get a $400 refund. The IRS held $1,200 of your money and is returning the overpayment.",
            difficulty: .medium,
            optionExplanations: [
                "Other direction. You don't owe more, they owe YOU. Withholding ($1,200) exceeded your actual tax ($800), so $400 comes back.",
                "Right. $1,200 withheld minus $800 owed = $400 refund. Nice to receive, but it means you lent the IRS $400 all year at 0% interest.",
                "Filing isn't just paperwork here, since there's $400 on the table. The return is how you claim back the difference between withheld and owed.",
                "The $1,200 was already paid throughout the year via withholding, so that debt is settled. Comparing it with the $800 owed is what produces the refund."
            ]),
        QuizQuestion(id: "tt_03_q3", question: "You earned income as both an employee (W-2) and a freelancer (1099-NEC). How does this affect your tax filing?",
            options: ["Only the W-2 income is actually taxable", "Both count, and the 1099 adds self-employment tax", "The 1099 income is auto-taxed by the payer", "You file two separate tax returns for each one"],
            correctIndex: 1,
            explanation: "Both W-2 and 1099-NEC income are taxable and reported on the same 1040. 1099 income also triggers self-employment tax (15.3% for Social Security and Medicare) because no employer withheld it for you.",
            difficulty: .hard,
            optionExplanations: [
                "All income is taxable. The IRS got a copy of that 1099 too, and their computers cross-check. Leaving it off invites an automated letter.",
                "Right. Both go on the same 1040, and the 1099 income carries an extra charge: self-employment tax, since no employer withheld FICA for you.",
                "1099 means NOTHING was withheld, which is the entire point of the form. The payer sent you gross money, so the taxes are your job.",
                "One return covers everything. W-2 wages and 1099 income have separate sections on the same 1040. Two returns isn't a thing for one person."
            ]),
    ]

    static let tt04: [QuizQuestion] = [
        QuizQuestion(id: "tt_04_q1", question: "Your paycheck lands $87 lighter than you calculated. The stub shows deductions labeled 'Soc Sec' and 'Medicare.' What happened?",
            options: ["A payroll error, so ask for the $87 back", "FICA, 7.65% of every check by federal law", "A penalty for filling your W-4 out wrong", "A bank hold that releases in a few days"],
            correctIndex: 1,
            explanation: "FICA (Federal Insurance Contributions Act) takes 6.2% for Social Security and 1.45% for Medicare from every single paycheck, with no opt-out and no refund at filing time. Budget on your net pay, never your gross.",
            difficulty: .easy,
            optionExplanations: [
                "Not an error. Every paycheck you'll ever earn has this deduction. It's FICA: 7.65% for Social Security and Medicare, by law.",
                "Right. FICA takes 6.2% for Social Security plus 1.45% for Medicare, every check, no opt-out, no April refund. Budget from net pay, always.",
                "The W-4 can't cause this. FICA is flat and mandatory regardless of what you filed. Even a perfect W-4 leaves these two lines on your stub.",
                "Banks hold deposits sometimes, but this money isn't waiting anywhere. It went to Social Security and Medicare, permanently."
            ]),
        QuizQuestion(id: "tt_04_q2", question: "You earn $500 in a paycheck. How much is withheld for FICA?",
            options: ["$38.25", "$50.00", "$76.50", "$100.00"],
            correctIndex: 0,
            explanation: "$500 times 7.65% = $38.25 in FICA. Your employer matches this exact amount too, so the government receives $76.50 total on your $500 paycheck, but you only see $38.25 withheld from your check.",
            difficulty: .medium,
            optionExplanations: [
                "Right. $500 times 7.65% = $38.25. Your employer quietly pays a matching $38.25 on top, so the government collects $76.50 on this check.",
                "$50 would be a flat 10%, close but not it. FICA is precisely 7.65%: 6.2% Social Security plus 1.45% Medicare. That's $38.25 here.",
                "$76.50 is the TOTAL including your employer's matching share, but only $38.25 of it comes out of your own check.",
                "$100 would be 20%, more like income tax territory. FICA alone is 7.65%: $38.25 on a $500 check."
            ]),
        QuizQuestion(id: "tt_04_q3", question: "Self-employed people pay 15.3% self-employment tax. Why is it double the employee rate?",
            options: ["Self-employed people simply tend to earn more", "They pay both the employee and employer halves", "Freelancers sit in a higher overall tax bracket", "The 15.3% also folds in their state taxes too"],
            correctIndex: 1,
            explanation: "When you're employed, your employer pays half of FICA. Self-employed people are their own employer, so they pay both halves, which is 15.3%. You can deduct half of SE tax on your return, which slightly reduces the burden.",
            difficulty: .hard,
            optionExplanations: [
                "Income level has nothing to do with it. The rate doubles for a structural reason: self-employed people have no employer to split the bill with.",
                "Right. Employees split FICA with their employer, 7.65% each. Self-employed people ARE the employer, so both halves land on them: 15.3%.",
                "Tax brackets are a separate system, since SE tax is flat. The doubling is about wearing both hats: employee and employer.",
                "State taxes are their own layer, never bundled into SE tax. The 15.3% is purely federal: both halves of Social Security and Medicare."
            ]),
    ]

    static let tt05: [QuizQuestion] = [
        QuizQuestion(id: "tt_05_q1", question: "It's April 10. You have your W-2 but haven't filed, and you're worried you might owe money you don't have. What's the right move?",
            options: ["Wait until you can pay, then file the return", "File by April 15 anyway, even if you can't pay", "Skip this year and file two returns next April", "File an extension, which pushes the payment back"],
            correctIndex: 1,
            explanation: "Failure-to-file costs 5% per month; failure-to-pay only 0.5% per month. File on time even if you can't pay, because the IRS offers payment plans. And the trap in the last option: an extension moves the paperwork deadline to October, not the payment deadline.",
            difficulty: .easy,
            optionExplanations: [
                "Waiting compounds the damage. The failure-to-FILE penalty (5%/month) dwarfs the failure-to-pay one (0.5%/month). File now, sort the payment after.",
                "Right. File on time even broke. Not filing costs 10x more per month than not paying, and the IRS happily sets up payment plans.",
                "Skipping a year doesn't defer anything. Penalties and interest run the whole time, and the IRS already has your W-2 on file.",
                "The classic extension trap: it moves the PAPERWORK deadline to October, but payment is still due April 15. Interest starts ticking either way."
            ]),
        QuizQuestion(id: "tt_05_q2", question: "Which free filing program does the IRS itself offer for people under its income cap (around $80k)?",
            options: ["TurboTax Free Edition", "H&R Block Online", "IRS Free File", "AARP TaxAide"],
            correctIndex: 2,
            explanation: "IRS Free File partners with tax software companies to offer free filing for incomes under the annual cap (around $80k, and IRS.gov has the current threshold). For simple returns (W-2 only), FreeTaxUSA is also free for federal, and VITA sites offer free in-person help.",
            difficulty: .medium,
            optionExplanations: [
                "TurboTax's 'free' edition is a commercial product famous for upselling mid-filing. The IRS's own program is Free File, a different thing.",
                "H&R Block is a private company's offering. The question asks what the IRS itself runs: Free File, for incomes under the cap.",
                "Right. IRS Free File offers genuinely free filing for incomes under roughly $80k. VITA sites and FreeTaxUSA round out the free options for simple returns.",
                "AARP TaxAide is a great volunteer program, but it's run by AARP, not the IRS. The IRS's own program is Free File."
            ]),
        QuizQuestion(id: "tt_05_q3", question: "You filed late and owe $500 in taxes. What penalties might apply?",
            options: ["None at all if it happens to be your first time", "Both a failure-to-file and a failure-to-pay penalty", "A flat one-time $100 fee added onto the balance", "Your future refund gets forfeited to the IRS for good"],
            correctIndex: 1,
            explanation: "The failure-to-file penalty is 5% per month on what you owe (max 25%). Failure-to-pay is 0.5%/month. Together they compound fast. Always file on time, even if you can't pay. Not filing is worse than not paying.",
            difficulty: .hard,
            optionExplanations: [
                "First-timers can sometimes request abatement, but it's not automatic. By default the penalties apply to everyone, immediately.",
                "Right. 5% per month for not filing (capped at 25%) plus 0.5% per month for not paying, with interest on top. Filing on time kills the big one.",
                "No flat fee exists. Penalties scale with what you owe and how late you are. Percentages per month, not a one-time $100.",
                "Refunds aren't forfeited for late filing. You actually have about three years to claim one. The penalties here exist because you OWE."
            ]),
    ]

    static let tt06: [QuizQuestion] = [
        QuizQuestion(id: "tt_06_q1", question: "The standard deduction for a single filer is approximately:",
            options: ["$1,000", "$5,000", "$15,000", "$50,000"],
            correctIndex: 2,
            explanation: "The single-filer standard deduction is roughly $15,000 to $16,500. It rises most years with inflation, and IRS.gov has this year's exact figure. If you earn less than it, you owe zero federal income tax (though you still owe FICA). Most teens fall under this threshold.",
            difficulty: .easy,
            optionExplanations: [
                "$1,000 is off by an order of magnitude. The single-filer standard deduction is around $15,000, adjusted upward most years.",
                "$5,000 is roughly a third of the real figure. It's about $15,000, which is why most teen earnings escape federal income tax entirely.",
                "Right. Roughly $15,000 for a single filer. Earn less than that and your federal income tax is zero (FICA still applies, though).",
                "$50,000 would exempt most of the country from income tax. The actual figure is about $15,000."
            ]),
        QuizQuestion(id: "tt_06_q2", question: "What does a tax deduction actually do?",
            options: ["It cuts the tax you owe dollar for dollar", "It lowers your taxable income, then your tax", "It wipes out all of your taxes for that year", "It applies only to people who own a business"],
            correctIndex: 1,
            explanation: "A deduction reduces your taxable income, not your tax bill directly. If you're in the 22% bracket and claim a $1,000 deduction, you save $220 in taxes (22% of $1,000). Credits are dollar-for-dollar, which makes them more powerful.",
            difficulty: .medium,
            optionExplanations: [
                "Dollar-for-dollar is what a CREDIT does, the more powerful species. A deduction only shrinks the income that gets taxed.",
                "Right. Deductions shrink taxable income, so the saving equals deduction times your bracket. $1,000 deducted in the 22% bracket saves $220, not $1,000.",
                "No deduction wipes out a year's taxes. It just trims the income being taxed. Even huge deductions only save you their amount times your rate.",
                "Plenty of deductions are for individuals: the standard deduction, student loan interest, IRA contributions. Business owners have extras, not a monopoly."
            ]),
        QuizQuestion(id: "tt_06_q3", question: "What are 'above-the-line' deductions and why are they more valuable?",
            options: ["They are only available to very high earners", "They cut your AGI before other deductions hit", "They are identical to the standard deduction", "They only ever apply to business income earned"],
            correctIndex: 1,
            explanation: "Above-the-line deductions (like IRA contributions, student loan interest, HSA contributions) reduce your Adjusted Gross Income. Lower AGI can qualify you for more credits and other deductions, a cascading benefit.",
            difficulty: .hard,
            optionExplanations: [
                "Income limits vary by deduction, but above-the-line ones (like IRA contributions) are broadly available. That's not what makes them special.",
                "Right. They cut your AGI itself, and since AGI gates many credits and benefits, lowering it can unlock savings beyond the deduction. A cascading win.",
                "Not identical. They stack ON TOP of the standard deduction. You can take both, which is exactly why above-the-line ones are prized.",
                "Student loan interest and IRA contributions are above-the-line and have nothing to do with business income. They're for regular filers too."
            ]),
    ]

    static let tt07: [QuizQuestion] = [
        QuizQuestion(id: "tt_07_q1", question: "Which states have zero state income tax?",
            options: ["California and New York", "Texas and Florida", "Ohio and Michigan", "Every state has some income tax"],
            correctIndex: 1,
            explanation: "Nine states have no income tax: Texas, Florida, Nevada, Washington, Wyoming, South Dakota, Alaska, Tennessee, and New Hampshire. Living in one versus California (up to 13.3%) can save thousands annually.",
            difficulty: .easy,
            optionExplanations: [
                "California and New York are the OPPOSITE, among the highest income tax states in the country. The zero-tax list includes Texas and Florida.",
                "Right. Texas and Florida charge zero state income tax, along with seven others including Nevada, Washington, and Tennessee.",
                "Ohio and Michigan both levy state income taxes, moderate ones but real. The famous zero-tax pair is Texas and Florida.",
                "Nine states charge none at all. That's what makes state choice a genuine financial decision, especially for remote workers."
            ]),
        QuizQuestion(id: "tt_07_q2", question: "A remote worker earning $80,000 moves from California to Texas. Roughly how much do they save annually on state income tax?",
            options: ["About $100", "About $4,000", "About $12,000", "Nothing, federal tax is the same"],
            correctIndex: 1,
            explanation: "California's brackets are graduated, so the EFFECTIVE rate on $80k (after the state standard deduction) works out to roughly 4 to 5%, about $3,500 to $4,500, not the scary 9.3% top rate applied to every dollar. Texas charges 0%. The common mistake: applying the top marginal rate to all your income.",
            difficulty: .medium,
            optionExplanations: [
                "$100 would make state taxes irrelevant, but they're not. California's effective bite on $80k is around $4,000 a year.",
                "Right. About $4,000, using California's EFFECTIVE rate (roughly 4 to 5% after graduated brackets and deductions), not the scary 9.3% top rate. Texas: zero.",
                "$12,000 comes from slapping a double-digit rate on every dollar, the classic marginal/effective mix-up. Graduated brackets bring the real cost near $4,000.",
                "Federal taxes follow you anywhere, true, but the question is the STATE layer, and that layer drops from about $4,000 to zero in Texas."
            ]),
        QuizQuestion(id: "tt_07_q3", question: "You work remotely and move from New York to Florida, but keep your NY bank account and visit NY occasionally. Are you still subject to NY state income tax?",
            options: ["No, you officially live down in Florida now", "Possibly, NY chases former residents hard", "Only if you happen to earn over $1M a year", "Only on income earned while physically in NY"],
            correctIndex: 1,
            explanation: "New York is notorious for 'domicile audits.' Simply claiming Florida residency isn't enough. You must spend fewer than 183 days in NY AND establish Florida as your true domicile (driver's license, voting, banks, and so on).",
            difficulty: .hard,
            optionExplanations: [
                "Saying you live in Florida and proving it are different things, and NY runs domicile audits on exactly this pattern. Loose ties back to NY keep you taxable.",
                "Right. NY pursues former residents aggressively. Under 183 NY days AND genuine Florida domicile (license, voting, doctors, banks) is the standard to clear.",
                "Domicile audits aren't reserved for millionaires. High earners get priority, but the residency rules bind everyone.",
                "That's how NONRESIDENT taxation works once you've truly left, but until you prove the move, NY can claim your WHOLE income as a domiciliary."
            ]),
    ]

    static let tt08: [QuizQuestion] = [
        QuizQuestion(id: "tt_08_q1", question: "On Form 1040, what is 'Adjusted Gross Income' (AGI)?",
            options: ["Your take-home pay after all taxes come out", "Total income minus above-the-line deductions", "Your income left after the standard deduction", "Total gross wages before any deductions at all"],
            correctIndex: 1,
            explanation: "AGI = total income (wages, freelance, investments) minus above-the-line deductions (IRA, student loan interest, HSA). AGI is crucial, because it determines eligibility for credits, Roth IRA contributions, and more.",
            difficulty: .medium,
            optionExplanations: [
                "Take-home pay is an after-everything number from your paycheck. AGI is a tax-return concept: total income minus above-the-line deductions.",
                "Right. AGI = total income minus above-the-line deductions like IRA contributions and student loan interest. It's the gatekeeper number for credits and eligibility.",
                "One step too far. Subtracting the standard deduction gives TAXABLE income. AGI sits just before that step.",
                "Gross wages is the starting point, before anything. AGI is that total income AFTER above-the-line deductions trim it."
            ]),
        QuizQuestion(id: "tt_08_q2", question: "You have a W-2 showing $18,000 income and a 1099-NEC showing $4,000 freelance income. What is your total taxable income (before deductions)?",
            options: ["$18,000", "$4,000", "$22,000", "$14,000"],
            correctIndex: 2,
            explanation: "$18,000 plus $4,000 = $22,000 total income. From this you'd subtract deductions. A standard deduction of $14,600 (the exact figure adjusts yearly) would bring taxable income to $7,400. You'd also owe self-employment tax on the $4,000 freelance income.",
            difficulty: .easy,
            optionExplanations: [
                "$18,000 ignores the freelance income, and the IRS has a copy of that 1099. Both incomes count: $22,000 total.",
                "$4,000 is just the freelance side. Total income means everything: $18,000 plus $4,000 = $22,000.",
                "Right. $18,000 plus $4,000 = $22,000. Deductions come off next, and the freelance $4,000 also owes self-employment tax.",
                "$14,000 looks like subtraction, but income sources ADD together. W-2 plus 1099 = $22,000."
            ]),
        QuizQuestion(id: "tt_08_q3", question: "You earned $22,000 total. The standard deduction that year is $14,600, so your taxable income is $7,400. You're in the 10% bracket. How much federal income tax do you owe (before credits)?",
            options: ["$740", "$2,200", "$1,460", "$0"],
            correctIndex: 0,
            explanation: "$7,400 times 10% = $740 in federal income tax. Note: you still owe FICA on your W-2 income ($18,000 times 7.65% = $1,377) and self-employment tax on your $4,000 freelance income. Federal income tax is just one piece.",
            difficulty: .hard,
            optionExplanations: [
                "Right. $7,400 times 10% = $740. Remember the full picture though: FICA and self-employment tax come on top of this.",
                "$2,200 taxes the whole $22,000 at 10%, but the standard deduction already removed $14,600 from play. Only $7,400 is taxable: $740.",
                "$1,460 is 10% of the standard deduction, the wrong slice. Tax applies to what's LEFT after it: $7,400 times 10% = $740.",
                "$0 would be right if income fell under the standard deduction, but $22,000 doesn't. The $7,400 above it gets taxed: $740."
            ]),
    ]

    static let tt09: [QuizQuestion] = [
        QuizQuestion(id: "tt_09_q1", question: "A 1099-K lands showing $900 from your Depop sales. What does that number actually represent?",
            options: ["The profit you owe tax on", "Your total gross sales, before fees or what you paid", "A bill the IRS is sending you", "Only the items you sold at a profit"],
            correctIndex: 1,
            explanation: "A 1099-K reports GROSS payments you received, including fees and shipping. It is not your profit and not a tax bill. You owe tax only on real profit: sale price minus what you paid minus fees.",
            difficulty: .medium,
            optionExplanations: [
                "Profit is what you're taxed on, but the 1099-K doesn't show profit. It shows the full gross you were paid, which is almost always bigger.",
                "Right. The 1099-K is gross proceeds, fees and shipping included. Your taxable profit is a much smaller number you work out from your receipts.",
                "It's an information form, not a bill. It tells the IRS what you were paid; what you owe depends on your profit.",
                "It lumps everything together, gains and losses alike. You separate the taxable profit from the loss sales yourself."
            ]),
        QuizQuestion(id: "tt_09_q2", question: "You sold your old iPhone for $300. You originally paid $800 for it. How is that sale taxed?",
            options: ["Tax on the full $300", "Tax on $800", "Not taxable, you sold it at a loss", "Tax on $500"],
            correctIndex: 2,
            explanation: "You sold a personal item for less than you paid, so there's no gain and no tax. You also can't deduct the loss on personal-use property. Still report it so the 1099-K doesn't look like unreported income.",
            difficulty: .easy,
            optionExplanations: [
                "$300 is the sale price, not profit. You paid $800, so you actually lost money. No gain means no tax.",
                "$800 was your cost, not income. Selling for less than you paid is a loss, not taxable income.",
                "Right. Sold for $300 after paying $800 is a $500 loss. Personal items sold at a loss aren't taxable (and the loss isn't deductible). Still report it so the form matches.",
                "$500 is your loss, not a taxable amount. Losses on personal stuff you sell aren't taxed and aren't deductible."
            ]),
        QuizQuestion(id: "tt_09_q3", question: "Your $900 of sales was mostly old clothes sold at a loss, plus sneakers you flipped for a $180 profit. What's the smart move when the 1099-K shows up?",
            options: ["Ignore it, it's just used stuff", "Pay tax on the whole $900", "Report it, but only the $180 flip profit is taxable", "Sell only for cash next time so there's no form"],
            correctIndex: 2,
            explanation: "Report the 1099-K, but only the $180 of real profit is taxable. Ignoring it invites a CP2000 notice treating the full $900 as income plus a penalty; paying on all $900 overpays on money that was never income.",
            difficulty: .hard,
            optionExplanations: [
                "Ignoring it is the costliest move. The IRS has a copy, and unreported it looks like $900 of income, triggering back tax plus a penalty.",
                "Paying on all $900 overpays badly. Most of it sold at a loss; only the $180 profit is income.",
                "Right. Report the form so it matches IRS records, but net your basis: only the $180 flip profit is taxable. Receipts prove the rest were losses.",
                "Cash doesn't make profit tax-free, and dodging the form just erases your paper trail. Report it and pay on the real $180."
            ]),
    ]

}
