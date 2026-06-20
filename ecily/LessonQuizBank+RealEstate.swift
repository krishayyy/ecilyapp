//  LessonQuizBank+RealEstate.swift
//  ecily
//
//  Quiz questions for Real Estate. Split out of LessonQuizBank.swift
//  (one file per world; main file keeps the lookup + registry).

import Foundation

extension LessonQuizBank {

    // MARK: - Real Estate

    static let re01: [QuizQuestion] = [
        QuizQuestion(id: "re_01_q1", question: "What is leverage in real estate investing?",
            options: ["Using credit cards to fund the entire property purchase", "Using a mortgage to control more asset than cash could", "Negotiating the seller down to a much lower asking price", "Renting instead of buying so you can stay flexible"],
            correctIndex: 1,
            explanation: "Leverage means using debt to amplify returns. Put $50k down on a $250k home. If it gains 5% ($12,500), your return on the $50k is 25%, not 5%. Leverage amplifies both gains and losses.",
            difficulty: .easy,
            optionExplanations: [
                "Credit cards at 20%+ APR aren't leverage, they're quicksand. Real estate leverage is a mortgage at far lower rates, secured by the property.",
                "Right. A $50k down payment controls a $250k asset, amplifying gains and losses on your actual cash.",
                "Negotiating price is just good buying. Leverage means using borrowed money to control more asset than your cash could alone.",
                "Renting is the opposite of leverage. No debt, no asset, no amplification. Leverage means owning with borrowed money."
            ]),
        QuizQuestion(id: "re_01_q2", question: "The median homeowner's net worth is roughly how many times that of a renter?",
            options: ["2x", "5x", "40x", "100x"],
            correctIndex: 2,
            explanation: "The most recent Fed survey (the Survey of Consumer Finances) puts the median homeowner's net worth at ~$396,000 versus ~$10,400 for renters, roughly 38x. Home equity is the main wealth-building vehicle for middle-class Americans, built through forced savings and appreciation.",
            difficulty: .medium,
            optionExplanations: [
                "2x undersells it badly. The Fed's survey shows a gap closer to 40x, driven by decades of forced savings through equity.",
                "5x still misses the scale. Median homeowner net worth (~$396k) versus renter (~$10.4k) is roughly a 38 to 40x gap.",
                "Right. About 40x (~$396k vs ~$10.4k median). Equity is the middle-class wealth engine, built one payment at a time.",
                "100x overshoots. The real gap is around 40x. Dramatic enough without exaggerating."
            ]),
        QuizQuestion(id: "re_01_q3", question: "Real estate offers four return sources simultaneously. Which set is correct?",
            options: ["Cash flow, appreciation, tax benefits, and loan paydown", "Dividends, interest, royalties, and capital gains", "Rent, resale value, side income, and trading profits", "Equity, debt, market growth, and dividends"],
            correctIndex: 0,
            explanation: "Real estate's four return engine: cash flow from rent, appreciation in property value, tax benefits like depreciation and the mortgage interest deduction, and mortgage paydown building equity. No other common asset class offers all four at once.",
            difficulty: .hard,
            optionExplanations: [
                "Right. Cash flow, appreciation, tax benefits, and loan paydown all run at once. Few assets pay you four ways at the same time.",
                "Dividends, interest, and royalties are returns from stocks, bonds, and IP. That list belongs to different asset classes.",
                "Rent and value gesture at two of the four, but income and trading profits blur the rest. The missing pieces are tax benefits and paydown.",
                "Equity and debt are how deals are financed, not how they pay you. The four sources are cash flow, appreciation, tax breaks, and paydown."
            ]),
    ]

    static let re02: [QuizQuestion] = [
        QuizQuestion(id: "re_02_q1", question: "The price-to-rent ratio in a city is 30. This suggests:",
            options: ["Buying is clearly the better deal at this ratio", "Renting may win, the home is pricey versus rent", "The market is priced about right at this level", "You should buy now, before prices climb higher"],
            correctIndex: 1,
            explanation: "Price-to-rent ratio is home price divided by annual rent. Above 20 usually favors renting, under 15 favors buying. At 30, the home is expensive relative to rent, so your money may work harder invested elsewhere while you rent.",
            difficulty: .easy,
            optionExplanations: [
                "Buying always wins ignores the price tag. At 30x annual rent you pay a huge premium that renting plus investing may beat.",
                "Right. A ratio of 30 means three decades of rent equals the price, a strong signal that renting and investing the difference wins.",
                "30 isn't fair value. Historically, ratios above ~20 tilt toward renting. At 30, homes are priced rich relative to rents.",
                "Buy now before it rises is FOMO logic. Expensive markets can stall or fall. Urgency is a sales tactic, not analysis."
            ]),
        QuizQuestion(id: "re_02_q3", question: "What is the 'break-even horizon' in rent vs buy analysis?",
            options: ["The year your mortgage finally gets paid off in full", "The years you must stay for buying to beat renting", "The point when home prices stop rising in your area", "The income you need to qualify for the mortgage"],
            correctIndex: 1,
            explanation: "Break-even horizon accounts for closing costs (2 to 5%), selling costs (about 6%), carrying costs, and the returns you give up by not investing. In many markets you need to stay 5 to 10 years for buying to beat renting.",
            difficulty: .medium,
            optionExplanations: [
                "Payoff date is about the loan, not the comparison. Break-even horizon asks when buying beats renting, usually years 5 to 10, not year 30.",
                "Right. Closing and selling costs mean buying needs years to pull ahead. Move too soon and renting quietly wins.",
                "Home prices stopping isn't a defined milestone. The horizon is about recovering transaction costs, not calling the market top.",
                "Qualifying income is a lender question. Break-even horizon is a personal one: how long must I stay for buying to win?"
            ]),
        QuizQuestion(id: "re_02_q2", question: "A $400,000 home with 20% down at 7% interest. Monthly payment is ~$2,130. Comparable rent is $1,800. Why might renting still be better?",
            options: ["Renting just wins by default, no real math needed here", "The $80k could earn 7% elsewhere, plus tax and upkeep add up", "The two paths cost about the same once you total everything up", "Buying still wins, since every monthly payment builds equity"],
            correctIndex: 1,
            explanation: "True ownership cost: mortgage plus property tax (~1.2%/yr = $400/mo) plus insurance ($150/mo) plus maintenance (1%/yr = $333/mo), about $3,000/mo versus $1,800 rent. The $80k down also has an opportunity cost. Rent vs buy is math, not emotion.",
            difficulty: .hard,
            optionExplanations: [
                "Renting always wins over-rotates. The answer flips with the numbers. In this market the math favors renting, elsewhere it reverses.",
                "Right. Add the $80k's lost returns plus taxes, insurance, and upkeep, and true ownership cost nears $3,000 a month against $1,800 rent.",
                "They only tie if you compare mortgage to rent and stop. Taxes, insurance, upkeep, and the down payment's lost returns break that tie.",
                "Equity builds is true but incomplete. Early payments are mostly interest, and the extra $1,200 a month of carrying costs could compound elsewhere."
            ]),
    ]

    static let re03: [QuizQuestion] = [
        QuizQuestion(id: "re_03_q1", question: "What is PMI (Private Mortgage Insurance)?",
            options: ["Insurance that covers the buyer if they lose their job", "Insurance you pay that protects the lender under 20% down", "Insurance for flood or earthquake damage to the home", "A government program that guarantees your home mortgage loan"],
            correctIndex: 1,
            explanation: "PMI protects the lender, not you, if you default. It costs 0.5 to 1.5% of the loan a year, so on a $300k loan that's $1,500 to $4,500. Putting 20% down avoids PMI. You can also drop it once you hit 20% equity.",
            difficulty: .easy,
            optionExplanations: [
                "Job-loss protection would be nice, but that's not PMI. PMI pays the lender if you default. You fund it, they're covered.",
                "Right. PMI is lender protection you pay for when putting under 20% down, and it goes away once you reach 20% equity.",
                "Flood and earthquake are separate property policies. PMI insures the loan's risk to the lender, not the house against disasters.",
                "Government guarantees like FHA insurance are a cousin, but PMI is private, required by conventional lenders below 20% down."
            ]),
        QuizQuestion(id: "re_03_q2", question: "You buy a $350,000 home with 10% down ($35k). PMI is 0.8%/year. How much PMI do you pay annually?",
            options: ["$280", "$2,520", "$3,500", "$1,400"],
            correctIndex: 1,
            explanation: "PMI is figured on the loan amount: $350k minus $35k is a $315k loan. $315,000 times 0.8% is $2,520 a year (about $210 a month). This runs until you reach 20% equity (~$70k). One more reason 20% down makes sense.",
            difficulty: .medium,
            optionExplanations: [
                "$280 comes from taking 0.8% of the $35k down payment, but PMI is charged on the loan: $315k times 0.8% is $2,520.",
                "Right. $315,000 loan times 0.8% is $2,520 a year (about $210 a month) until you reach 20% equity.",
                "$3,500 looks like 1% of the full $350k price, but PMI uses your rate on the loan amount: 0.8% of $315k is $2,520.",
                "$1,400 is 0.4% of the price, half the right rate on the wrong base. The math is 0.8% of the $315k loan: $2,520."
            ]),
        QuizQuestion(id: "re_03_q3", question: "What is an 80/10/10 piggyback loan and why do people use it?",
            options: ["A loan needing 10% down plus 10% PMI on top", "An 80% first loan, 10% second loan, 10% down, no PMI", "A plan with three equal mortgage payments each year", "A government program built for first-time home buyers"],
            correctIndex: 1,
            explanation: "80/10/10 means an 80% first mortgage, a 10% second mortgage or HELOC, and 10% down, which avoids PMI. The second loan's interest can top PMI cost, so run the math. It also helps if you expect to sell something soon for the last 10%.",
            difficulty: .hard,
            optionExplanations: [
                "The numbers aren't down payment plus PMI. They're slices of the price: 80% first mortgage, 10% second mortgage, 10% down.",
                "Right. Stacking a 10% second mortgage on 10% down gets the first loan to 80%, so PMI never applies.",
                "Three payments a year isn't a thing. The three numbers describe how the purchase is split: 80% loan, 10% loan, 10% cash.",
                "It's a private financing structure, not a government program. Any buyer can use it if a lender offers the second mortgage."
            ]),
    ]

    static let re04: [QuizQuestion] = [
        QuizQuestion(id: "re_04_q1", question: "What is mortgage amortization?",
            options: ["Paying off a loan through set payments spread over time", "Replacing your current mortgage with a brand new one", "Building home equity by renovating and adding value", "The yearly interest rate the lender charges on the loan"],
            correctIndex: 0,
            explanation: "Amortization is your payment schedule. Each fixed monthly payment covers the interest owed plus some principal. Early payments are mostly interest, later ones mostly principal. That's why paying extra early matters so much.",
            difficulty: .easy,
            optionExplanations: [
                "Right. Amortization is the payoff schedule, where each fixed payment slowly shifts from mostly interest to mostly principal.",
                "Refinancing swaps your loan for a new one. Amortization is the payment schedule inside a loan, interest-heavy first, principal later.",
                "Renovations build equity through value. Amortization builds it through scheduled payments chipping away at principal.",
                "The rate sets how much interest you owe. Amortization is the schedule that spreads payments across the loan's life."
            ]),
        QuizQuestion(id: "re_04_q2", question: "On a $300,000 30-year mortgage at 7%, your month 1 payment is ~$1,996. How much goes to principal vs interest?",
            options: ["About $998 interest, about $998 principal", "About $1,750 interest, about $246 principal", "About $500 interest, about $1,496 principal", "About $0 interest, the full payment to principal"],
            correctIndex: 1,
            explanation: "Month 1: $300,000 times 7% divided by 12 is $1,750 of interest. Only $246 cuts your balance. By month 360 it flips. The interest is front-loaded by design. Even one extra principal payment a year can save years off the loan.",
            difficulty: .medium,
            optionExplanations: [
                "Half and half is the intuitive guess, but month 1 is front-loaded: $300,000 times 7% divided by 12 is $1,750 of interest alone.",
                "Right. $1,750 interest, $246 principal. Early payments mostly rent your debt, which is why extra principal early is so powerful.",
                "That split is the loan's final years moved to the front. At month 1 the balance is biggest, so interest claims nearly everything.",
                "No interest in month 1 would mean a free loan. Interest accrues on the full $300k from day one, taking $1,750 of that payment."
            ]),
        QuizQuestion(id: "re_04_q3", question: "You have a $300k mortgage at 7%. Making one extra $1,000 principal payment in year 1 saves approximately how much total interest?",
            options: ["About $1,070", "About $6,500", "About $3,000", "About $500"],
            correctIndex: 1,
            explanation: "That $1,000 in year 1 stops accruing 7% interest for the next ~29 years. The interest it would have racked up is $1,000 times (1.07^29 minus 1), about $6,100. Exact calculators land around $6,000 to $6,600 depending on timing. Either way, early principal payments are among the highest-ROI moves a homeowner can make.",
            difficulty: .hard,
            optionExplanations: [
                "$1,070 is just one year of 7% on $1,000, but the savings compound for ~29 more years, reaching roughly $6,000 to $6,600.",
                "Right. $1,000 of avoided balance compounds at 7% for ~29 years, about $6,100 of interest that never gets charged.",
                "$3,000 assumes the savings stop compounding partway. Run 7% on $1,000 for 29 years and it's roughly double that.",
                "$500 treats it like half a year of interest. Early extra principal actually saves around $6,500, since the avoided interest compounds for decades."
            ]),
    ]

    static let re05: [QuizQuestion] = [
        QuizQuestion(id: "re_05_q1", question: "Beyond rent, which costs should you budget for in a first apartment?",
            options: ["Just rent, the landlord usually covers the rest", "Utilities, groceries, transport, internet, and renters insurance", "Only rent and a one-time deposit you get back later", "Rent and property taxes, like a homeowner pays"],
            correctIndex: 1,
            explanation: "Living on your own costs way more than rent alone. Utilities, groceries, transport, internet, and renters insurance all stack on top. Budget every line before you sign, or the real number sneaks up on you.",
            difficulty: .easy,
            optionExplanations: [
                "Landlords rarely cover the extras. You pay utilities, groceries, transport, internet, and insurance on top of rent.",
                "Right. Rent is just the start. Utilities, food, getting around, internet, and renters insurance all add up fast.",
                "The deposit comes back (maybe), but it isn't the only extra. Utilities, food, transport, and internet are monthly costs.",
                "Renters don't pay property taxes, the landlord does. Your real extras are utilities, groceries, transport, and internet."
            ]),
        QuizQuestion(id: "re_05_q2", question: "The 30% rule says housing should be at most what share of your gross income?",
            options: ["50% of your gross income", "30% of your gross income", "10% of your gross income", "70% of your gross income"],
            correctIndex: 1,
            explanation: "The 30% rule keeps housing at or under 30% of your gross (pre-tax) income. To afford $1,500 a month rent, you'd want about $5,000 a month coming in ($60k a year). Go much past 30% and the rest of your budget gets squeezed.",
            difficulty: .medium,
            optionExplanations: [
                "50% on housing leaves almost nothing for food, transport, and savings. The rule caps it near 30%.",
                "Right. Keep housing at or under 30% of gross income, so $1,500 rent wants about $5,000 a month coming in.",
                "10% is lower than most renters can hit. The common guideline is up to 30%, not a tenth of your income.",
                "70% would mean rent eats your whole paycheck. The 30% rule exists to stop exactly that."
            ]),
        QuizQuestion(id: "re_05_q3", question: "Rent is $1,200 a month. About how much should you expect to hand over as a security deposit?",
            options: ["A flat $50 application fee, nothing more", "$1,200 to $2,400, roughly one to two months of rent", "A full year of rent, paid up front", "Nothing, deposits aren't a real thing anymore"],
            correctIndex: 1,
            explanation: "Security deposits usually run one to two months of rent, so on $1,200 rent that's $1,200 to $2,400 due up front. It's separate from your first month's rent, so save for both before move-in day.",
            difficulty: .hard,
            optionExplanations: [
                "An application fee is small and separate. The deposit itself is much bigger, usually one to two months of rent.",
                "Right. One to two months of rent means $1,200 to $2,400 here, due up front and on top of first month's rent.",
                "A full year up front isn't standard. Deposits are typically one to two months of rent, not twelve.",
                "Deposits are very real. Expect to put down one to two months of rent before you get the keys."
            ]),
    ]

    static let re06: [QuizQuestion] = [
        QuizQuestion(id: "re_06_q1", question: "What is a REIT (Real Estate Investment Trust)?",
            options: ["A government program built for first-time home buyers", "A company that owns rental property and trades like stock", "A type of mortgage loan you take out to buy a home", "A crowdfunding site where you lend cash to house flippers"],
            correctIndex: 1,
            explanation: "REITs let you invest in real estate like a stock. One REIT might own hundreds of apartment buildings or commercial properties. By law they must pay out 90% of taxable income as dividends. You get the exposure without being a landlord.",
            difficulty: .easy,
            optionExplanations: [
                "First-time buyer programs help you buy a home. A REIT is a company you buy shares of, which owns property at scale.",
                "Right. A REIT is landlording by stock ticker: it owns buildings, collects rent, and pays you dividends.",
                "A mortgage is debt you owe. A REIT is equity you own in a property company. Opposite sides of the real estate ledger.",
                "Crowdfunded flip-lending exists, but REITs are regulated, exchange-traded companies: liquid, diversified, and bound to a 90% payout rule."
            ]),
        QuizQuestion(id: "re_06_q2", question: "REITs are legally required to pay out what percentage of taxable income as dividends?",
            options: ["25%", "50%", "75%", "90%"],
            correctIndex: 3,
            explanation: "To keep REIT status, a company must pay out at least 90% of taxable income as dividends. That makes REITs appealing to income investors, with yields usually around 3 to 8%. The tradeoff is less money kept inside for growth.",
            difficulty: .medium,
            optionExplanations: [
                "25% would let REITs hoard income like normal companies. The law demands nearly all of it flow out to shareholders.",
                "50% is only about half the requirement. REIT status demands at least 90% of taxable income paid as dividends.",
                "75% is close but still short. The legal line is 90%, which is exactly why REIT yields run high.",
                "Right. The 90% minimum payout is the deal REITs make for their tax treatment, which makes them income machines."
            ]),
        QuizQuestion(id: "re_06_q3", question: "Why are REITs most tax-efficient when held in a Roth IRA or 401k?",
            options: ["REITs get a special low capital gains tax rate on payouts", "REIT dividends hit ordinary income rates a Roth erases", "REITs aren't even allowed to be held in regular taxable accounts", "There is just no real tax difference between the account types"],
            correctIndex: 1,
            explanation: "Most REIT dividends are non-qualified, so they're taxed as ordinary income, up to 37%. In a Roth IRA it's zero tax forever. In a traditional 401k it's tax-deferred. Holding REITs in a taxable account hands a lot of that high yield to taxes.",
            difficulty: .hard,
            optionExplanations: [
                "REIT dividends mostly get the worse treatment, ordinary income rates, not capital gains. That's exactly why sheltering them matters.",
                "Right. REIT dividends are taxed as ordinary income, so a Roth or 401k wrapper turns that tax drag to zero.",
                "REITs are perfectly legal in taxable accounts, just tax-inefficient there. The IRS allows it, the math discourages it.",
                "There's a big difference. Non-qualified dividends can be taxed up to 37% in a taxable account versus 0% in a Roth."
            ]),
    ]

}
