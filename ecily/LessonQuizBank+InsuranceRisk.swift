//  LessonQuizBank+InsuranceRisk.swift
//  ecily
//
//  Quiz questions for Insurance & Risk. Split out of LessonQuizBank.swift
//  (one file per world; main file keeps the lookup + registry).

import Foundation

extension LessonQuizBank {

    // MARK: - Insurance & Risk

    static let ir01: [QuizQuestion] = [
        QuizQuestion(id: "ir_01_q1", question: "What is insurance, fundamentally?",
            options: ["A savings account that grows your emergency money", "Trading a small steady premium for protection from a huge loss", "A government benefit you get for free just for being a citizen of the country", "An investment that quietly grows in value over time"],
            correctIndex: 1,
            explanation: "Insurance is risk transfer. You pay a known small cost, the premium, so a company absorbs the unknown huge cost, like a $30,000 accident. You are not trying to win. You are capping your worst case at a price you can afford.",
            difficulty: .easy,
            optionExplanations: [
                "A savings account keeps the risk on you. Insurance moves it. The premium buys someone else absorbing the catastrophe.",
                "Right. Insurance caps your worst case at a price you can plan for: small certain cost, huge uncertain cost transferred.",
                "Some insurance is government run, but the idea is risk transfer: paying to make a catastrophe someone else's bill.",
                "Most insurance grows nothing. Premiums are spent whether or not you claim. You are buying protection, not returns."
            ]),
        QuizQuestion(id: "ir_01_q2", question: "What's the relationship between your deductible and your premium?",
            options: ["A higher deductible means a higher monthly premium too", "A higher deductible means a lower premium, since you cover more", "The two numbers move completely independently of each other", "Deductibles only ever show up on health insurance plans"],
            correctIndex: 1,
            explanation: "The deductible is what you pay before insurance kicks in. Agree to absorb more of the small stuff and the insurer charges you less monthly. Smart rule: set your deductible as high as your emergency fund can comfortably cover, never higher.",
            difficulty: .medium,
            optionExplanations: [
                "Intuition says more cost everywhere, but it is a seesaw. Agreeing to a higher deductible lowers the monthly premium.",
                "Right. Take on more of the small risk yourself and the insurer charges less. Set the deductible at what your fund covers.",
                "They are directly linked. The deductible is the lever that moves your premium. More self coverage, cheaper policy.",
                "Deductibles show up in auto, home, and renters policies too. The same seesaw works the same way everywhere."
            ]),
        QuizQuestion(id: "ir_01_q3", question: "Which kind of event is insurance actually FOR?",
            options: ["Small predictable costs you see coming, like oil changes", "Rare disasters that would wipe you out, like a $30,000 crash", "Everyday purchases you talk yourself into and later regret", "Anything you could already cover straight from your savings"],
            correctIndex: 1,
            explanation: "Insurers price premiums above the expected cost of claims. That is how they profit. So insuring small, affordable risks loses you money on average. Self insure those with your emergency fund. Buy insurance for the losses you truly could not absorb.",
            difficulty: .hard,
            optionExplanations: [
                "Insuring oil changes means paying a company to budget for you. Predictable costs belong in your budget, not a policy.",
                "Right. Insurance is for the wipe out events. Self insure the small stuff and transfer only what you could not survive.",
                "Regret is not a peril, so no policy covers bad purchases. Insurance handles real losses, not your spending decisions.",
                "If savings can absorb it, paying premium markup on it loses money on average. Keep insurance for what savings cannot."
            ]),
    ]

    static let ir02: [QuizQuestion] = [
        QuizQuestion(id: "ir_02_q1", question: "What does the 'out-of-pocket maximum' on a health insurance plan mean?",
            options: [
                "The most the insurance company will ever pay out in a year",
                "The most you will pay for covered care in a year, then they cover all",
                "The flat monthly premium you owe whether or not you use care",
                "The deductible amount you have to pay first before any coverage kicks in at all"
            ],
            correctIndex: 1,
            explanation: "The out of pocket maximum is your financial ceiling for covered in network care in a plan year. Once your deductible, copays, and coinsurance reach that limit, insurance pays 100% of covered costs for the rest of the year. It is the most important number when comparing plans, since it caps your catastrophic exposure.",
            difficulty: .easy,
            optionExplanations: [
                "Backwards. The out of pocket max caps what you pay, not what they pay. After you hit it, insurance covers all covered care.",
                "Right. It is your annual ceiling. Deductible plus copays plus coinsurance cannot pass it, so it is the number to compare on.",
                "The premium is your fixed monthly cost no matter what. The out of pocket max caps the variable costs once you use care.",
                "The deductible is the first threshold. The out of pocket max is the final one. One starts coverage, the other ends spending."
            ]),
        QuizQuestion(id: "ir_02_q2", question: "Which health plan type typically pairs with a Health Savings Account (HSA) and why?",
            options: [
                "An HMO, because it makes you get a referral from a primary doctor",
                "A PPO, because it lets you see any doctor with no referral needed",
                "A high deductible plan, because the IRS requires one to open an HSA",
                "A platinum ACA plan, because it carries the lowest deductible around"
            ],
            correctIndex: 2,
            explanation: "HSAs are only open to people enrolled in a high deductible health plan. The HSA has a triple tax advantage: contributions are pre tax, the money grows tax free, and withdrawals for qualified medical costs are tax free. Unlike an FSA, an HSA balance rolls over every year and can be invested, which makes it a strong long term healthcare savings tool.",
            difficulty: .medium,
            optionExplanations: [
                "HMO referral rules have nothing to do with HSA eligibility. The IRS pairs HSAs specifically with high deductible plans.",
                "PPO flexibility is nice but beside the point. HSA eligibility is set by the plan's deductible, not by its network rules.",
                "Right. The IRS requires a high deductible plan for an HSA, and the reward is a triple tax advantage: in, growth, and out.",
                "A platinum low deductible plan is the opposite of HSA eligible. The high deductible is the legal entry requirement here."
            ]),
        QuizQuestion(id: "ir_02_q3", question: "Under the Affordable Care Act (ACA), until what age can you stay on a parent's health insurance plan?",
            options: ["18", "21", "24", "26"],
            correctIndex: 3,
            explanation: "The ACA lets young adults stay on a parent's health plan until age 26, no matter their marital status, financial dependence, or whether they live with the parent. This is often the cheapest option for young adults. Once you turn 26, you get a 60 day Special Enrollment Period to find your own coverage through an employer or the ACA marketplace.",
            difficulty: .hard,
            optionExplanations: [
                "18 is when you become a legal adult, not when coverage ends. The ACA extends a parent's plan well past that age.",
                "21 mixes this up with other age lines. Health coverage on a parent's plan runs all the way to 26.",
                "24 is a dependency cutoff in other places, like financial aid. Health insurance gives you until 26.",
                "Right. 26 no matter the marriage, money, or address, then a 60 day window to line up your own coverage."
            ]),
    ]

    static let ir03: [QuizQuestion] = [
        QuizQuestion(id: "ir_03_q1", question: "Which car insurance coverage is legally required to drive in nearly every state?",
            options: ["Comprehensive, which pays for theft and weather damage to you", "Collision, which pays to repair your own car after a crash", "Liability, which pays for injuries and damage you cause others", "Roadside assistance, which sends a tow truck when you break down"],
            correctIndex: 2,
            explanation: "Liability coverage is the legal minimum almost everywhere because it protects the people you might hurt. Collision and comprehensive are optional add ons. Driving uninsured is illegal and financially brutal. One accident can mean owing tens of thousands out of your own pocket.",
            difficulty: .easy,
            optionExplanations: [
                "Comprehensive covers your car against theft and weather. Nice, but optional. The law cares about damage you do to others.",
                "Collision fixes your car, and it is also optional. States make you protect the people you might hit, not your own bumper.",
                "Right. Liability is the legal floor almost everywhere because it pays for harm you cause others. One crash can cost a fortune.",
                "Roadside assistance is a convenience add on. No state requires a tow truck membership before it lets you drive."
            ]),
        QuizQuestion(id: "ir_03_q2", question: "Your policy reads 25/50/25. What does the middle number mean?",
            options: ["A flat $50 you pay toward the policy premium each month", "A $50,000 cap on all injuries in one crash, no matter how many", "A 50% coinsurance share you owe once the deductible is met", "A $50,000 limit set aside just for the property you happen to damage"],
            correctIndex: 1,
            explanation: "25/50/25 means $25k bodily injury per person, $50k total per accident, and $25k property damage. One serious multi person crash can blow far past those caps, and you owe the rest. That is why state minimums are often dangerously low, and higher limits cost surprisingly little more.",
            difficulty: .medium,
            optionExplanations: [
                "Premiums are not written into coverage codes. 25/50/25 describes limits in thousands of dollars, not your monthly bill.",
                "Right. $50k is the per accident cap for everyone's injuries combined, which one serious crash can blow straight past.",
                "Coinsurance is health insurance vocabulary. Auto liability numbers are dollar caps: per person, per accident, property.",
                "$50k property reads the wrong slot. Property is the third number, $25k here. The middle is total bodily injury per crash."
            ]),
        QuizQuestion(id: "ir_03_q3", question: "When does it make sense to DROP collision and comprehensive coverage on your car?",
            options: ["Never, since keeping full coverage is always the safe play", "When the car's value drops near 10x what that coverage costs", "The moment the car loan is paid off and the title is yours", "When you turn 25 and your premiums finally start dropping"],
            correctIndex: 1,
            explanation: "Collision and comprehensive can only ever pay out your car's value. If your car is worth $2,000 and that coverage costs $600 a year, you are paying a third of the car's value every year to protect it. Keep liability always, since it protects your whole financial future, not just the car.",
            difficulty: .hard,
            optionExplanations: [
                "Never dropping sounds careful but ignores the math. Paying $600 a year to protect a $2,000 car is a trade insurers love.",
                "Right. When the car's value falls near 10x the coverage cost, self insure the car and keep liability forever.",
                "The loan payoff lets you choose, but it is not the trigger. A paid off newer car may still be worth insuring. Value is the test.",
                "25 changes your premium, not the logic. The drop decision is about the car's value versus the coverage cost, at any age."
            ]),
    ]

    static let ir04: [QuizQuestion] = [
        QuizQuestion(id: "ir_04_q1", question: "Your apartment building catches fire. Whose insurance replaces your laptop and clothes?",
            options: ["Your landlord's policy, since they are the ones who own the building", "Your renters insurance, since the landlord only covers the building itself", "The city's disaster fund, which steps in any time residents lose everything they own", "Nobody's policy at all, so you are stuck starting your whole life over"],
            correctIndex: 1,
            explanation: "This is the single most common renters insurance mix up. The landlord's policy rebuilds the walls. Everything inside your unit is your problem. Renters insurance runs roughly $15 a month, and your laptop alone is worth more than a year of premiums.",
            difficulty: .easy,
            optionExplanations: [
                "The most common renters mistake. The landlord's policy rebuilds walls. Everything you own inside is on you, about $15 a month.",
                "Right. The landlord covers the building, you cover your stuff. One laptop is worth more than years of renters premiums.",
                "The city does not insure private belongings. Disaster aid is rare, limited, and never something to plan your life around.",
                "Starting over is only true if you skipped the roughly $15 a month policy. That gap is the entire pitch for renters insurance."
            ]),
        QuizQuestion(id: "ir_04_q2", question: "Besides your belongings, renters insurance also covers:",
            options: ["Engine repairs on your car after it breaks down on you", "Liability if a guest gets hurt, plus a hotel if your place floods", "Your roommate's belongings, all rolled into your own policy", "Your monthly rent in the stretch after you lose your job"],
            correctIndex: 1,
            explanation: "Renters insurance has three parts: personal property, which is your stuff, liability, in case someone slips in your kitchen and sues, and additional living expenses, like a hotel while fire damage is repaired. Roommates each need their own policy, since yours does not cover their things.",
            difficulty: .medium,
            optionExplanations: [
                "Cars are auto policy territory. Renters insurance stops at your unit and at your own personal liability for guests.",
                "Right. Your stuff, your liability, and hotel costs. Three real protections bundled into one cheap monthly policy.",
                "Roommates need their own policies. Yours covers your belongings and your liability, never the things they own.",
                "Job loss is not a covered peril. Renters insurance handles property and liability events, never your lost income."
            ]),
        QuizQuestion(id: "ir_04_q3", question: "Your 3-year-old $1,500 laptop is stolen. How do 'replacement cost' and 'actual cash value' (ACV) policies differ?",
            options: ["They pay you the exact same amount, so the label barely matters", "Replacement cost buys a new equivalent, while ACV pays only ~$400", "ACV always pays you more, since it factors in what you paid first", "Replacement cost needs a police report, while ACV asks for nothing"],
            correctIndex: 1,
            explanation: "ACV pays what your used laptop was worth, not what a new one costs. Replacement cost coverage pays to actually replace it. The premium difference is small, so always choose replacement cost. Keep a photo inventory of your valuables in the cloud too, since it makes claims fast and complete.",
            difficulty: .hard,
            optionExplanations: [
                "Same payout would make the better coverage free. ACV deducts three years of depreciation, while replacement cost does not.",
                "Right. Replacement cost buys you a new equivalent. ACV pays used laptop value, maybe $400. Always pick replacement cost.",
                "ACV pays less by definition, since depreciation only subtracts. Replacement cost is richer and only slightly pricier.",
                "A police report applies to the theft claim either way. The policies differ on the payout math, not on the paperwork."
            ]),
    ]

    static let ir05: [QuizQuestion] = [
        QuizQuestion(id: "ir_05_q1", question: "When do you actually NEED life insurance?",
            options: ["The moment you turn 18 and step into legal adulthood", "When people depend on your income to keep paying their bills", "Whenever a friendly salesperson tells you it is time to buy", "Only once you cross age 50 and retirement starts feeling close"],
            correctIndex: 1,
            explanation: "Life insurance replaces your income for people who depend on it. No dependents means no need yet, no matter what a salesperson says. A teen buying life insurance is almost always a sign that someone earned a commission, not that a real risk got covered.",
            difficulty: .easy,
            optionExplanations: [
                "Turning 18 creates no need. Life insurance replaces income for people who depend on it, and at 18 that is usually nobody.",
                "Right. Life insurance exists for the people your paycheck supports. No dependents, no need yet, whatever the seller says.",
                "A salesperson's pitch tracks their commission, not your real risk. Whole life pitched to teens is a commission story.",
                "Age is not the trigger, dependents are. A 30 year old parent needs it. A 60 year old with grown kids and savings may not."
            ]),
        QuizQuestion(id: "ir_05_q2", question: "What does the classic advice 'buy term and invest the difference' mean?",
            options: ["Buy whole life, since its built in savings is the 'difference' here", "Buy cheap term and invest the savings, since whole life costs far more", "Term insurance is itself the investment, so it quietly does both jobs at once", "Buy both term and whole life together so you are fully protected"],
            correctIndex: 1,
            explanation: "A healthy 25 year old might pay around $25 to $30 a month for a $500k 20 year term policy. Whole life with the same death benefit can run $300 to $400 a month. Investing that roughly $300 monthly difference in a Roth IRA typically builds far more wealth than a whole life policy's cash value.",
            difficulty: .medium,
            optionExplanations: [
                "That is the whole life sales framing. The strategy says the opposite: skip the big markup and invest the savings yourself.",
                "Right. Term covers the death risk cheaply, and investing the roughly $300 monthly difference usually beats whole life cash value.",
                "Term is pure insurance and builds nothing, and that is the point. The investing happens separately, with the money you saved.",
                "Buying both means paying the whole life markup anyway. The strategy exists to avoid that markup, not to double down on it."
            ]),
        QuizQuestion(id: "ir_05_q3", question: "Why do insurance agents so often push whole life policies?",
            options: ["Whole life is simply the best product for almost everyone", "Agents can pocket 50 to 100% of year one premium as commission", "Whole life is required by law before anyone can buy a home", "Term policies are illegal to advertise, so agents push the rest"],
            correctIndex: 1,
            explanation: "A $400 a month whole life policy can pay the agent thousands in first year commission. A $25 a month term policy pays them very little. That incentive, not your best interest, drives many recommendations. Term life is a commodity, so shop on price from several insurers.",
            difficulty: .hard,
            optionExplanations: [
                "Best for everyone describes no financial product. Whole life fits narrow estate cases, not the masses it gets sold to.",
                "Right. First year commissions of 50 to 100% of premium explain the enthusiasm. Term is the commodity to shop on price.",
                "No law requires life insurance for homeowners. Lenders require home insurance. A required whole life pitch is just a lie.",
                "Term is advertised everywhere, legally. Its low price is exactly why agents do not lead with it when they pitch you."
            ]),
    ]

    static let ir06: [QuizQuestion] = [
        QuizQuestion(id: "ir_06_q1", question: "The 6.2% Social Security tax taken from every paycheck funds what?",
            options: ["A personal savings account that sits there with your name on it", "Retirement, disability, and survivor benefits you earn credits toward", "The military budget, which this exact slice of every paycheck quietly pays into", "Your state government, which runs on this line from every check"],
            correctIndex: 1,
            explanation: "Social Security is insurance, not a piggy bank. Today's workers fund today's retirees, while you earn work credits toward your own retirement benefit. It also covers you now. If you became disabled, SSDI could replace part of your income decades before retirement age.",
            difficulty: .easy,
            optionExplanations: [
                "No personal account holds a pile of cash with your name on it. Today's taxes pay today's retirees while you bank credits.",
                "Right. It is social insurance: retirement, disability, and survivor protection, with credits building from your first job.",
                "The military runs on general taxes. The 6.2% is earmarked, and it funds Social Security benefits and nothing else.",
                "This is a federal program, so states never touch the 6.2%. State taxes are the separate line on your pay stub."
            ]),
        QuizQuestion(id: "ir_06_q2", question: "You're laid off through no fault of your own. What does unemployment insurance do?",
            options: ["Pays out your full salary for as long as you stay unemployed", "Replaces roughly 40 to 50% of your wages for about 26 weeks", "Sends a single one time $1,000 check to help you get by", "Covers only government employees who lose their public jobs"],
            correctIndex: 1,
            explanation: "Apply the same week you are laid off, since processing takes 2 to 3 weeks. Quitting or being fired for cause generally does not qualify, but layoffs do. Benefit amounts and duration vary a lot by state. It is a bridge, not a salary, which is exactly why the emergency fund exists too.",
            difficulty: .medium,
            optionExplanations: [
                "Full salary forever would kill the job search incentive the system keeps on purpose. UI is a partial, temporary bridge.",
                "Right. Roughly 40 to 50% of wages for up to about 26 weeks. Apply the week you are laid off, since processing takes weeks.",
                "Not a one time check. It is weekly payments, sized to your prior wages and capped by the state where you live.",
                "It covers most W-2 workers, not just government ones. Employers fund it through payroll taxes on nearly everyone."
            ]),
        QuizQuestion(id: "ir_06_q3", question: "What's the difference between Medicare and Medicaid?",
            options: ["They are really two names for one single government program", "Medicare mainly covers people 65+, Medicaid covers low income", "Medicare is for the poor and Medicaid is the one for seniors", "Both are private insurance plans you sign up for through work"],
            correctIndex: 1,
            explanation: "Easy mnemonic: MediCARE is for the CAREworn, people 65 and up, funded by that 1.45% paycheck tax. MedicAID AIDs people with low incomes at any age. They are separate programs with separate rules, and some people qualify for both. Eligibility details for Medicaid vary by state.",
            difficulty: .hard,
            optionExplanations: [
                "Two very different programs share a prefix. One is age based insurance, the other is income based assistance.",
                "Right. MediCARE for 65+, MedicAID for low income at any age. Separate rules, and some people qualify for both.",
                "Flipped. The mnemonic helps: medicAID AIDs low income people, while mediCARE covers older folks 65 and up.",
                "Both are government programs. Medicare runs on payroll taxes, Medicaid on federal and state funds. Neither is bought at work."
            ]),
    ]
}
