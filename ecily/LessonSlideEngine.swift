//  LessonSlideEngine.swift
//  ecily

import SwiftUI

// MARK: - Dynamic Slide Types

enum DynamicSlide: Identifiable {
    case hook(title: String, hookFact: String, icon: String)
    case concept(title: String, body: String)
    case visual(type: LessonVisualType, caption: String)
    case example(label: String, body: String)
    case keyTakeaway(body: String, emoji: String)
    case interactivePrompt(type: InteractiveType, label: String)

    var id: String {
        switch self {
        case .hook(let t, _, _): return "hook_\(t)"
        case .concept(let t, _): return "concept_\(t)"
        case .visual(let vt, _): return "visual_\(vt)"
        case .example(let l, _): return "example_\(l)"
        case .keyTakeaway(let b, _): return "takeaway_\(b.prefix(20))"
        case .interactivePrompt(let t, _): return "interactive_\(t.rawValue)"
        }
    }
}

enum LessonVisualType: String {
    case compoundGrowth
    case budgetPie503020
    case paycheckBreakdown
    case creditScoreArc
    case stockMarketLine
    case taxBreakdown
    case debtTrap
    case savingsGoal
    case inflationErosion
    case needsVsWants
    case interestRate
}

// MARK: - Slide Engine

struct LessonSlideEngine {

    static func build(lesson: Lesson, world: World, ageGroup: AgeGroup) -> [DynamicSlide] {
        let content = lesson.contentByAge[ageGroup] ?? lesson.contentByAge[.midTeen] ?? ""
        let example = lesson.examplesByAge[ageGroup] ?? lesson.examplesByAge[.midTeen] ?? ""

        var slides: [DynamicSlide] = []

        // 1. Hook slide — quick fact or question to grab attention
        let hook = hookFact(for: lesson, ageGroup: ageGroup)
        slides.append(.hook(title: lesson.title, hookFact: hook, icon: world.icon))

        // 2. Concept slide — core content
        if !content.isEmpty {
            slides.append(.concept(title: "Here's The Deal", body: content))
        }

        // 3. Visual slide — animated infographic
        if let vType = visualType(for: lesson, world: world) {
            let caption = visualCaption(for: lesson, ageGroup: ageGroup)
            slides.append(.visual(type: vType, caption: caption))
        }

        // 4. Example slide — real-world application
        if !example.isEmpty {
            slides.append(.example(label: "REAL EXAMPLE", body: example))
        }

        // 5. Key takeaway
        let takeaway = keyTakeaway(for: lesson, ageGroup: ageGroup)
        let emoji = world.emoji
        slides.append(.keyTakeaway(body: takeaway, emoji: emoji))

        // 6. Interactive prompt (if applicable)
        if lesson.hasInteractive, let iType = lesson.interactiveType {
            slides.append(.interactivePrompt(type: iType, label: interactiveLabel(for: iType)))
        }

        return slides
    }

    // MARK: - Visual Type Mapping

    private static func visualType(for lesson: Lesson, world: World) -> LessonVisualType? {
        // First check explicit interactive type
        switch lesson.interactiveType {
        case .compoundInterest: return .compoundGrowth
        case .budgetSlider: return .budgetPie503020
        case .paycheck: return .paycheckBreakdown
        case .creditSimulator: return .creditScoreArc
        case .stockTrade: return .stockMarketLine
        case .taxCalculator: return .taxBreakdown
        case .debtCalculator: return .debtTrap
        default: break
        }

        // Fallback: match by lesson ID patterns
        let id = lesson.id
        if id.contains("bc_03") { return .budgetPie503020 }
        if id.contains("bc_04") { return .savingsGoal }
        if id.contains("bc_06") { return .inflationErosion }
        if id.contains("bc_02") { return .needsVsWants }
        if id.contains("ws_04") { return .compoundGrowth }
        if id.contains("ws_01") || id.contains("ws_02") { return .stockMarketLine }
        if id.contains("ws_03") || id.contains("ws_07") || id.contains("ws_08") { return .compoundGrowth }
        if id.contains("tt_04") { return .taxBreakdown }
        if id.contains("cc_02") { return .creditScoreArc }
        if id.contains("cc_05") { return .debtTrap }
        if id.contains("cc_04") { return .interestRate }
        return nil
    }

    // MARK: - Hook Facts (attention-grabbing opening per lesson)

    private static func hookFact(for lesson: Lesson, ageGroup: AgeGroup) -> String {
        let facts: [String: [AgeGroup: String]] = [
            "bc_01": [.youngTeen: "Did you know? Money hasn't always existed — people used to trade cows for grain.", .midTeen: "Fun fact: the US dollar hasn't been backed by gold since 1971.", .olderTeen: "The US dollar loses ~2-3% of its value every year to inflation."],
            "bc_02": [.youngTeen: "Most teens spend 80% of their money on wants without realizing it.", .midTeen: "People who write down their budget before spending save 20% more on average.", .olderTeen: "Research shows spending decisions made without labels cost 23% more on average."],
            "bc_03": [.youngTeen: "The 50/30/20 rule is used by millions of people to manage their money.", .midTeen: "People who follow a budget are 3x more likely to hit their financial goals.", .olderTeen: "Zero-based budgeting can reduce unnecessary spending by 15-20%."],
            "bc_04": [.youngTeen: "60% of Americans can't cover a $1,000 emergency without borrowing.", .midTeen: "Having even $500 saved reduces financial stress significantly.", .olderTeen: "Only 44% of Americans could cover a $1,000 emergency from savings."],
            "bc_05": [.youngTeen: "High-yield savings accounts pay 400x more interest than regular bank accounts.", .midTeen: "The average big bank savings rate is 0.01%. The best HYSAs pay 5%.", .olderTeen: "Keeping money in a 0.01% savings account costs you ~$490/year per $10k vs a 5% HYSA."],
            "bc_06": [.youngTeen: "Every purchase you make costs you not just money, but what else that money could have done.", .midTeen: "The average teen spends $2,300/year. Invested at 10%, that's $500k by retirement.", .olderTeen: "Opportunity cost is why Warren Buffett still clips coupons — he thinks in future value."],
            "bc_07": [.youngTeen: "Teens lose over $1 billion to scams every year.", .midTeen: "People ages 18-29 lose more to fraud than seniors — because they're online more.", .olderTeen: "Crypto scams alone took $3.8 billion in 2023. Your generation is the primary target."],
            "bc_08": [.youngTeen: "People with written budgets save twice as much as those without.", .midTeen: "The average American spends $1,500/year on things they don't remember buying.", .olderTeen: "Zero-based budgeting assigns every dollar a job before the month begins."],
            "ws_01": [.youngTeen: "If you had put $100 in Apple stock in 2004, it'd be worth $17,000 today.", .midTeen: "Stocks have outperformed every other asset class over any 20-year period in history.", .olderTeen: "The S&P 500 has never had a negative 20-year return in its history."],
            "ws_02": [.youngTeen: "$553 billion worth of stocks trade on US markets every single day.", .midTeen: "The stock market recovers from every crash — it's up 10x since 2009.", .olderTeen: "High-frequency traders execute millions of orders per second — but retail investors still win with patience."],
            "ws_03": [.youngTeen: "Even Warren Buffett tells regular people to just buy an index fund.", .midTeen: "Over 15 years, 92% of actively managed funds fail to beat index funds.", .olderTeen: "A 1% expense ratio costs you 25% of your final wealth over 30 years compared to 0.04%."],
            "ws_04": [.youngTeen: "A penny doubled every day for 30 days = $5 million. That's compound interest.", .midTeen: "$1 invested at birth grows to $218 by retirement at 7% with no additions.", .olderTeen: "Einstein called compound interest the 8th wonder of the world. Time is the only ingredient you can't buy."],
            "ws_05": [.youngTeen: "A Roth IRA is the only account where the government can NEVER tax your gains.", .midTeen: "Starting a Roth IRA at 16 vs 26 = roughly $1 million more at retirement.", .olderTeen: "The Roth IRA is the most powerful tax-advantaged account available to young earners."],
            "ws_06": [.youngTeen: "Many employers will literally give you free money — you just have to show up to the 401k.", .midTeen: "Not contributing to get your employer match is the equivalent of turning down a 100% raise.", .olderTeen: "Employer match is a guaranteed 50-100% instant return — nothing else comes close."],
            "ws_07": [.youngTeen: "One index ETF can own pieces of 500 different companies.", .midTeen: "The difference between a 0.03% and 1% expense ratio is $100,000+ over 30 years.", .olderTeen: "ETFs have democratized institutional-quality diversification for anyone with $1."],
            "ws_08": [.youngTeen: "Trying to time the market perfectly is impossible — even professional investors can't do it.", .midTeen: "Missing just the 10 best market days per decade cuts your returns nearly in half.", .olderTeen: "Studies show DCA beats lump-sum investing psychologically and on risk-adjusted returns."],
            "ws_09": [.youngTeen: "Risk and reward are inseparable — if something promises huge returns with zero risk, it's a scam.", .midTeen: "Your biggest asset at 16 is time — it lets you take more risk than anyone older.", .olderTeen: "Volatility is not the same as risk. For long-term investors, volatility is opportunity."],
            "ws_10": [.youngTeen: "Paper trading lets you practice investing with fake money before using real money.", .midTeen: "Most investors beat the market their first year of paper trading — and lose to it with real money. Why?", .olderTeen: "Behavioral finance: emotions are the primary reason retail investors underperform the market."],
            "tt_01": [.youngTeen: "Taxes fund every school, road, and hospital in your city.", .midTeen: "The US collects $4.4 trillion in taxes per year — about $13,000 per person.", .olderTeen: "The marginal tax rate is NOT what you pay on all your income — most people misunderstand this."],
            "tt_02": [.youngTeen: "Getting your W-4 wrong could mean owing money to the IRS in April.", .midTeen: "Most teens should claim 0 on their W-4 — it's the safest option.", .olderTeen: "The W-4 redesign in 2020 made it more precise but confusing — most people get it wrong."],
            "tt_03": [.youngTeen: "Your W-2 is literally the only thing you need to file your taxes.", .midTeen: "The W-2 form exists since 1944 — the same core information as always.", .olderTeen: "Box 12 on your W-2 has 30+ codes — most people have no idea what they mean."],
            "tt_04": [.youngTeen: "7.65% of every paycheck you earn goes to FICA — and you never see it.", .midTeen: "Self-employed people pay double FICA — 15.3% — because they're their own employer.", .olderTeen: "Social Security's trust fund may be depleted by 2033 — your generation may get reduced benefits."],
            "tt_05": [.youngTeen: "Filing taxes is free for most teens — and takes less than 20 minutes.", .midTeen: "Most teens who worked get a refund when they file. Free money you're leaving unclaimed.", .olderTeen: "The IRS pays you interest if you overpaid — but only if you file."],
            "tt_06": [.youngTeen: "Most teens owe zero federal income tax — the standard deduction is $14,600.", .midTeen: "Tax deductions can legally reduce your tax bill by thousands of dollars.", .olderTeen: "Above-the-line deductions reduce AGI, which cascades to reduce multiple other taxes."],
            "tt_07": [.youngTeen: "Some states have zero income tax — where you live affects your paycheck.", .midTeen: "Moving from California to Texas on a $100k salary saves $9,000+ per year.", .olderTeen: "State tax arbitrage is legal and one of the highest-ROI moves available to remote workers."],
            "tt_08": [.youngTeen: "Completing this challenge means you know more about taxes than 60% of adults.", .midTeen: "Most adults hire someone to do taxes that a smart teen can handle in 30 minutes.", .olderTeen: "Tax optimization is the highest guaranteed ROI you can find — every dollar saved is a dollar earned."],
            "cc_01": [.youngTeen: "Your credit score follows you for life — landlords, employers, and banks check it.", .midTeen: "A credit score of 750+ saves tens of thousands on loans over a lifetime.", .olderTeen: "Credit scores were invented in 1989. Before that, lending decisions were often discriminatory and arbitrary."],
            "cc_02": [.youngTeen: "One late payment can drop your credit score by 100 points overnight.", .midTeen: "Your payment history alone is worth 35% of your entire credit score.", .olderTeen: "FICO 8 vs FICO 9 vs VantageScore — different models, different results, different lenders use different ones."],
            "cc_03": [.youngTeen: "You can start building credit before your 18th birthday with a parent's help.", .midTeen: "Starting credit at 16 vs 22 means 6 extra years of credit history — worth 10-30 points.", .olderTeen: "Length of credit history = 15% of FICO. Every month of history from a young age compounds."],
            "cc_04": [.youngTeen: "Not all debt is evil — a student loan for a high-paying career can be the best investment.", .midTeen: "A mortgage is the one debt that most financial experts agree is often 'good debt.'", .olderTeen: "The concept of 'good debt' requires ROI analysis — borrowed money must return more than its cost."],
            "cc_05": [.youngTeen: "Credit card companies make their profit from people who only pay the minimum.", .midTeen: "$1,000 in credit card debt at 24% APR with minimum payments = 5 years and $800 in interest.", .olderTeen: "The credit card industry is a $100B/year industry. Their revenue = your mistakes."],
            "cc_06": [.youngTeen: "Payday loans charge 400%+ interest — that's not a typo.", .midTeen: "80% of payday loans are rolled over or renewed — the trap is by design.", .olderTeen: "The CFPB found payday lending disproportionately targets low-income communities and people of color."],
            "cc_07": [.youngTeen: "Identity theft affects 1 in 15 Americans every year — teens are a prime target.", .midTeen: "Cleaning up identity theft takes an average of 200 hours and 6 months.", .olderTeen: "Child identity theft can go undetected for years — victims don't discover it until they apply for credit."],
            "fj_01": [.youngTeen: "Your first paycheck will be less than you expected — but knowing why makes it less shocking.", .midTeen: "Most teens are confused about taxes on their first paycheck. Today that changes.", .olderTeen: "Understanding your paycheck is the foundation of every financial decision you'll make."],
            "fj_02": [.youngTeen: "Negotiating your first salary could mean $500,000 more over a 40-year career.", .midTeen: "68% of people accept the first salary offer without negotiating.", .olderTeen: "Salary negotiation compounds — every raise builds on your previous base. First salary matters most."],
            "fj_03": [.youngTeen: "Building a resume at 16 gives you a massive head start on everyone who waits.", .midTeen: "Employers spend an average of 7 seconds reviewing a resume.", .olderTeen: "ATS systems automatically reject 70% of resumes before a human ever sees them."],
            "fj_04": [.youngTeen: "Benefits like health insurance can be worth more than $5,000 extra in salary.", .midTeen: "The 'total compensation' of a job is often 30-50% more than the base salary.", .olderTeen: "When comparing job offers, benefits, 401k match, equity, and PTO can swing the real value by $20k+."],
            "fj_05": [.youngTeen: "Self-employed people often earn more but pay double the taxes — there are ways around this.", .midTeen: "Freelancers earn 45% more per hour on average than employees — but lose benefits.", .olderTeen: "Self-employment tax is 15.3% — but S-Corp election can legally reduce it by thousands."],
            "fj_06": [.youngTeen: "Every professional has a personal brand — yours starts today.", .midTeen: "LinkedIn profiles that look professional get 40x more opportunities.", .olderTeen: "Personal brand = career insurance. When companies downsize, well-known people get kept."],
            "fj_07": [.youngTeen: "Side hustles aren't just for adults — teens make thousands per year freelancing.", .midTeen: "The average side hustle earns $483/month. For teens that's 100% pure savings.", .olderTeen: "Side income diversification is the #1 financial risk management tool available to young professionals."],
            "fj_08": [.youngTeen: "This challenge simulates your first real job — nail it and you're ahead of 90% of adults.", .midTeen: "Most adults were never taught workplace financial basics. You are.", .olderTeen: "Workplace negotiation, benefits optimization, and first-job tax strategy compound over decades."],
            "cz_01": [.youngTeen: "Crypto is real money that exists only on computers — no banks, no government.", .midTeen: "Bitcoin has been declared 'dead' 474 times by media. It's still here.", .olderTeen: "Blockchain consensus mechanisms solve the Byzantine Generals Problem — a 30-year-old computer science challenge."],
            "cz_02": [.youngTeen: "The blockchain is like a notebook that everyone can see and nobody can erase.", .midTeen: "Blockchain's decentralization means no single company or government controls it.", .olderTeen: "Proof of Work vs Proof of Stake: fundamentally different security and energy models."],
            "cz_03": [.youngTeen: "Bitcoin's total supply is capped at 21 million — that's why people compare it to digital gold.", .midTeen: "Only 21 million Bitcoin will ever exist. Over 19 million have already been mined.", .olderTeen: "Bitcoin halving events occur every ~4 years, reducing mining rewards and historically triggering bull cycles."],
            "cz_04": [.youngTeen: "People have lost millions of dollars in crypto — not from hacks, but from losing their passwords.", .midTeen: "Over $100 billion in crypto has been lost to forgotten wallets and scams.", .olderTeen: "Not your keys, not your coins. Hardware wallets are the only truly secure cold storage."],
            "cz_05": [.youngTeen: "DeFi lets you earn interest on crypto without any bank in the middle.", .midTeen: "DeFi protocols generate yields through liquidity provision, lending, and staking.", .olderTeen: "DeFi TVL peaked at $180B in 2021. Smart contract risk, rug pulls, and oracle manipulation are real risks."],
            "cz_06": [.youngTeen: "Most NFTs lost 95%+ of their value after the 2021 hype. Speculation is not investing.", .midTeen: "NFTs are just receipts proving ownership — the actual content lives elsewhere.", .olderTeen: "The NFT market is largely wash trading and speculation. Real use cases exist in IP rights and gaming."],
            "cz_07": [.youngTeen: "Crypto taxes are real and the IRS tracks them — every trade is a taxable event.", .midTeen: "Crypto is taxed as property — every swap, sale, and use is a taxable event.", .olderTeen: "Crypto tax optimization: HIFO method, tax-loss harvesting, long-term gains treatment after 1 year."],
            "re_01": [.youngTeen: "Real estate is the #1 way middle-class Americans build wealth.", .midTeen: "The median US homeowner's net worth is 40x that of a renter.", .olderTeen: "Real estate combines appreciation, rental income, tax benefits, and leverage — four returns in one."],
            "re_02": [.youngTeen: "Renting isn't wasting money — sometimes it's the smartest financial move.", .midTeen: "The 'rent vs buy' calculation is more complex than 'buying is always better.'", .olderTeen: "Price-to-rent ratio above 20 means renting is often better than buying in that market."],
            "re_03": [.youngTeen: "To buy a house you need a down payment — usually 3-20% of the price.", .midTeen: "A 20% down payment avoids PMI — an extra insurance fee that costs $100-200/month.", .olderTeen: "PMI costs 0.5-1.5% of loan annually. 80/10/10 piggyback loan or lender-paid PMI can avoid it."],
            "re_04": [.youngTeen: "Mortgage interest is one of the biggest deductions on your taxes.", .midTeen: "Understanding your mortgage means knowing where $1,000 in payments actually goes.", .olderTeen: "Amortization front-loads interest — in year 1, most of your payment is interest, not principal."],
            "re_05": [.youngTeen: "Buying a property to rent it out is how many people earn passive income.", .midTeen: "Rental properties cash-flow positive when rent exceeds mortgage + expenses.", .olderTeen: "The 1% rule: monthly rent should be ≥1% of purchase price for positive cash flow. Calculate cap rate."],
            "re_06": [.youngTeen: "You can invest in real estate without buying a building through REITs.", .midTeen: "REITs are required by law to pay out 90% of profits as dividends to shareholders.", .olderTeen: "REITs vs direct real estate: liquidity vs leverage. REITs in tax-advantaged accounts maximize after-tax return."],
            "mm_01": [.youngTeen: "Your money mindset was mostly set by age 7 — but it can absolutely be changed.", .midTeen: "People with growth money mindsets accumulate 2-3x more wealth than those with fixed mindsets.", .olderTeen: "Behavioral economics shows 90% of financial decisions are emotional, not rational."],
            "mm_02": [.youngTeen: "Waiting 24 hours before buying anything over $50 can save you hundreds per year.", .midTeen: "Impulse purchases account for 40% of all consumer spending.", .olderTeen: "Temporal discounting — valuing future rewards less than present ones — is the root of most financial self-sabotage."],
            "mm_03": [.youngTeen: "FOMO is how most people lose money in investments. Others' excitement is your warning sign.", .midTeen: "Herd behavior in investing consistently leads to buying high and selling low.", .olderTeen: "Loss aversion is twice as powerful as equivalent gains — knowing this changes how you invest."],
            "mm_04": [.youngTeen: "Setting a specific financial goal makes you 42% more likely to achieve it.", .midTeen: "SMART financial goals (Specific, Measurable, Achievable, Relevant, Time-bound) work because they create accountability.", .olderTeen: "Implementation intentions ('If X, then Y') dramatically outperform vague goals in behavioral research."],
            "mm_05": [.youngTeen: "Automation is the biggest secret of wealthy people — they save before they spend.", .midTeen: "Automating savings removes willpower from the equation — and willpower always runs out.", .olderTeen: "The 'pay yourself first' principle, when automated, has been shown to increase lifetime savings by 40-60%."],
            "mm_06": [.youngTeen: "The people you spend time with influence your spending habits more than you think.", .midTeen: "Social spending pressure accounts for 25% of consumer debt according to research.", .olderTeen: "Your income is often the average of your 5 closest friends. Network deliberately."],
            "mm_07": [.youngTeen: "Learning about money is the highest-return investment you can make at your age.", .midTeen: "Financial literacy directly correlates with higher lifetime earnings and lower debt.", .olderTeen: "Financial education ROI is measurable: financially literate individuals retire with 25% more wealth on average."]
        ]

        let lessonFacts = facts[lesson.id]
        return lessonFacts?[ageGroup] ?? lessonFacts?[.midTeen] ?? "Let's learn something that will change how you think about money."
    }

    // MARK: - Visual Captions

    private static func visualCaption(for lesson: Lesson, ageGroup: AgeGroup) -> String {
        switch lesson.interactiveType {
        case .compoundInterest:
            return ageGroup == .youngTeen ? "Watch your money multiply over time" : "Compound growth vs. simple savings — the gap grows exponentially"
        case .budgetSlider:
            return "The 50/30/20 rule — your money's blueprint"
        case .paycheck:
            return "Where does your paycheck actually go?"
        case .creditSimulator:
            return "Credit score range: 300 (poor) → 850 (exceptional)"
        case .stockTrade:
            return "Markets trend up over time — volatility is normal"
        case .taxCalculator:
            return "How your income gets split between you and the government"
        case .debtCalculator:
            return "High-interest debt grows faster than you can pay it"
        default:
            break
        }

        if lesson.id.contains("bc_04") { return "Your safety net — months of expenses saved" }
        if lesson.id.contains("bc_02") { return "Needs vs. wants — every dollar is a choice" }
        if lesson.id.contains("cc_04") { return "Interest rate comparison — good debt vs bad debt" }
        return "See how the numbers work"
    }

    // MARK: - Key Takeaways

    private static func keyTakeaway(for lesson: Lesson, ageGroup: AgeGroup) -> String {
        let takeaways: [String: String] = [
            "bc_01": "Money is a tool. The sooner you learn to control it, the more it works for you — not against you.",
            "bc_02": "Every time you spend money, ask: is this a need or a want? That question alone can save you thousands.",
            "bc_03": "50% needs. 30% wants. 20% savings. Three numbers that can change your entire financial life.",
            "bc_04": "Build your emergency fund first. Everything else in personal finance depends on this foundation.",
            "bc_05": "Your savings should be earning 4-5% APY. If it's not, your bank is quietly stealing from you.",
            "bc_06": "Every dollar you spend today is a future dollar you gave up. Think in future value, not today's prices.",
            "bc_07": "If it sounds too good to be true, it's a scam. Always. No exceptions.",
            "bc_08": "A budget isn't a restriction — it's a plan that gives every dollar a job before you earn it.",
            "ws_01": "Owning stock means owning a real piece of a real company. You're not gambling — you're becoming an owner.",
            "ws_02": "Markets are driven by fear and greed. Be greedy when others are fearful, fearful when others are greedy.",
            "ws_03": "You don't have to pick winners. Buy the whole market with an index fund and let time do the work.",
            "ws_04": "Start now. Compound interest rewards time more than money. $100 today beats $1,000 next decade.",
            "ws_05": "Open a Roth IRA as soon as you have earned income. Future you will thank you every single year.",
            "ws_06": "Never leave free money on the table. Contribute at least enough to get your full employer match. Always.",
            "ws_07": "Low-fee ETFs beat most professional fund managers. Less cost = more wealth.",
            "ws_08": "Dollar cost average into the market consistently. Time in the market beats timing the market.",
            "ws_09": "More risk = more potential reward and more potential loss. Your age determines how much risk you can handle.",
            "ws_10": "Paper trading reveals your real investment psychology. Your emotions are your biggest financial risk.",
            "tt_01": "Taxes fund society — understanding them helps you legally pay less while contributing your fair share.",
            "tt_02": "Fill out your W-4 carefully. Claim 0 if you're unsure. A refund beats owing money in April.",
            "tt_03": "Your W-2 is your tax blueprint. Box 1 is what you earned. Box 2 is what was already paid.",
            "tt_04": "FICA taxes 7.65% of every paycheck — automatic and non-negotiable. Plan your budget around net pay.",
            "tt_05": "Filing taxes is free, fast, and usually results in a refund for teens. Do it every year, no exceptions.",
            "tt_06": "Most teens pay zero federal income tax due to the standard deduction. But still file to get withholding back.",
            "tt_07": "Where you live affects your taxes significantly. State taxes vary from 0% to 13%+.",
            "tt_08": "You now understand taxes better than most adults. Use that knowledge to legally keep more of your money.",
            "cc_01": "Credit is a tool — powerful for those who master it, devastating for those who don't.",
            "cc_02": "Pay on time. Keep balances low. Start early. That's literally 80% of your credit score.",
            "cc_03": "Every month you build credit history compounds. Start before 18 as an authorized user if possible.",
            "cc_04": "Good debt builds your net worth. Bad debt destroys it. Always calculate the real cost.",
            "cc_05": "Pay your credit card in FULL every single month. The minimum payment is a trap.",
            "cc_06": "Payday loans and predatory lenders are designed to keep you trapped. Use credit unions instead.",
            "cc_07": "Freeze your credit at all three bureaus. Check it free weekly at AnnualCreditReport.com.",
            "fj_01": "Your take-home pay is less than your gross salary. Plan your budget around net income.",
            "fj_02": "Always negotiate. Even a $2,000 raise at 22 becomes over $100,000 by retirement through compounding.",
            "fj_03": "Your resume is your first impression. Make it clear, quantified, and tailored to the job.",
            "fj_04": "Benefits can be worth more than salary. Calculate total compensation — not just the base number.",
            "fj_05": "Track every dollar of freelance income. Quarterly estimated taxes prevent a massive April bill.",
            "fj_06": "Your professional reputation compounds like interest. Build it deliberately and protect it fiercely.",
            "fj_07": "Multiple income streams remove the risk of a single employer controlling your financial life.",
            "fj_08": "First job skills — negotiation, benefits, taxes — pay dividends every single year after.",
            "cz_01": "Crypto is high-risk, high-reward, and genuinely speculative. Never invest more than you can lose.",
            "cz_02": "Blockchain solves the trust problem. Understanding it helps you separate real projects from hype.",
            "cz_03": "Bitcoin's scarcity is coded in. Understand the economics before you buy.",
            "cz_04": "Your keys = your crypto. No keys = you're just trusting someone else. Hardware wallets are safety.",
            "cz_05": "DeFi offers real yields but real risks. Smart contract bugs, rug pulls, and hacks are not theoretical.",
            "cz_06": "Most NFTs were speculation, not investment. Real use cases exist but require real research.",
            "cz_07": "Every crypto transaction is potentially taxable. Track everything. The IRS uses blockchain analytics.",
            "re_01": "Real estate builds generational wealth. Understand how leverage, appreciation, and rental income work together.",
            "re_02": "Rent vs buy is a math problem, not a moral one. Run the numbers for your specific market.",
            "re_03": "Save your down payment in a HYSA. Every percent down affects your rate and monthly payment.",
            "re_04": "Your early mortgage payments are mostly interest. Extra principal payments early save thousands.",
            "re_05": "Cash flow positive real estate requires discipline. The 1% rule and cap rate calculation are your tools.",
            "re_06": "REITs let you own real estate without landlord headaches. Ideal for tax-advantaged accounts.",
            "mm_01": "Your money mindset was learned — and can be unlearned. Financial freedom starts between your ears.",
            "mm_02": "Delay impulse purchases 24 hours. Most of the time, you won't want it anymore.",
            "mm_03": "When everyone's excited about an investment, be cautious. When everyone's selling, consider buying.",
            "mm_04": "Write down a specific financial goal with a deadline. Vague goals stay vague.",
            "mm_05": "Automate every savings goal. Remove willpower from the equation. Set it and forget it.",
            "mm_06": "Your peer group shapes your spending more than you realize. Choose financially-minded friends.",
            "mm_07": "Financial education is the highest-ROI investment available to you right now. Keep going."
        ]

        return takeaways[lesson.id] ?? "Knowledge is power. Apply what you've learned and let your money work for you."
    }

    // MARK: - Interactive Labels

    private static func interactiveLabel(for type: InteractiveType) -> String {
        switch type {
        case .budgetSlider: return "Build Your Budget"
        case .stockTrade: return "Try Paper Trading"
        case .taxCalculator: return "Calculate Your Taxes"
        case .creditSimulator: return "Simulate Your Score"
        case .resumeBuilder: return "Build Your Resume"
        case .mockInterview: return "Practice Interview"
        case .paycheck: return "Read a Paycheck"
        case .debtCalculator: return "Calculate Debt Cost"
        case .compoundInterest: return "See Compound Growth"
        case .dragAndDrop: return "Sort Needs vs Wants"
        }
    }
}
