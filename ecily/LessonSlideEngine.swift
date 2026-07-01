//  LessonSlideEngine.swift
//  ecily

import SwiftUI

// MARK: - Dynamic Slide Types

enum DynamicSlide: Identifiable {
    case hook(title: String, hookFact: String, icon: String, ageGroup: AgeGroup)
    case whyItMatters(reason: String)
    case concept(title: String, body: String, firstName: String)
    case visual(type: LessonVisualType, caption: String)
    case example(label: String, body: String)
    case mythBuster(myth: String, truth: String)
    case reflection(question: String, options: [String], correctIndex: Int, reaction: String)
    case keyTakeaway(body: String, icon: String, ageGroup: AgeGroup)
    case actionStep(steps: [String])
    case interactivePrompt(type: InteractiveType, label: String)
    case story(StoryStage)   // story-layer title card / beat / choice, see EcilyStoryEngine.swift

    var id: String {
        switch self {
        case .hook(let t, _, _, _): return "hook_\(t)"
        case .whyItMatters(let r): return "why_\(r.prefix(20))"
        case .concept(let t, _, _): return "concept_\(t)"
        case .visual(let vt, _): return "visual_\(vt)"
        case .example(let l, _): return "example_\(l)"
        case .mythBuster(let m, _): return "myth_\(m.prefix(20))"
        case .reflection(let q, _, _, _): return "reflection_\(q.prefix(20))"
        case .keyTakeaway(let b, _, _): return "takeaway_\(b.prefix(20))"
        case .actionStep(let s): return "action_\(s.first?.prefix(20) ?? "")"
        case .interactivePrompt(let t, _): return "interactive_\(t.rawValue)"
        case .story(let stage): return "story_\(stage.id)"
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

    static func build(
        lesson: Lesson,
        world: World,
        ageGroup: AgeGroup,
        firstName: String = "",
        personalized: PersonalizedLessonContent? = nil,  // AI-generated content; falls back to static dicts
        explanationStyle: ExplanationStyle = .normal,    // Influences how static content gets surfaced
        primaryGoal: String? = nil,
        moneySituation: MoneySituation? = nil,
        user: EcilyUser? = nil                           // story-layer personalization (tokens, variants, state facts)
    ) -> [DynamicSlide] {
        // The age dict has three slots (youngTeen/midTeen/olderTeen). We use the
        // explanation style to shift which slot we read. `simple` pulls from a
        // simpler register than the user's actual age, `deep` pulls from a more
        // technical register. This means style actually changes what shows up.
        let effectiveAge = effectiveAgeGroup(actual: ageGroup, style: explanationStyle)
        let staticContent = lesson.contentByAge[effectiveAge] ?? lesson.contentByAge[.midTeen] ?? ""
        let staticExample = lesson.examplesByAge[effectiveAge] ?? lesson.examplesByAge[.midTeen] ?? ""

        // Use AI-generated strings when available, fall back to static dicts
        let hook     = personalized?.hookFact      ?? hookFact(for: lesson, ageGroup: effectiveAge)
        // Concept ("Here's The Deal") and worked example ("How It Plays Out") are
        // the teaching beats. Ship the authored, on-topic copy and never let AI
        // generation override them: the generator drifts off the lesson's subject
        // (a stock lesson came out as paycheck/FICA-tax math). AI fills only if a
        // lesson somehow has no authored copy. The hook/takeaway/reflection/quiz
        // stay personalized, that's framing and practice, not the core teaching.
        let content  = staticContent.isEmpty  ? (personalized?.conceptBody ?? "") : staticContent
        let example  = staticExample.isEmpty  ? (personalized?.exampleBody ?? "") : staticExample
        let takeaway = personalized?.keyTakeaway   ?? keyTakeaway(for: lesson, ageGroup: effectiveAge)

        let staticRefl = reflectionPrompt(for: lesson.id, ageGroup: effectiveAge)
        let reflQ    = personalized?.reflectionQuestion   ?? staticRefl.0
        let reflOpts = personalized?.reflectionOptions    ?? staticRefl.1
        let reflIdx  = personalized?.reflectionCorrectIndex ?? staticRefl.2
        let reflReact = personalized?.reflectionReaction  ?? staticRefl.3

        var slides: [DynamicSlide] = []

        // 1. Hook: attention-grabbing fact
        slides.append(.hook(title: lesson.title, hookFact: hook, icon: world.icon, ageGroup: effectiveAge))

        // 2. Why It Matters: personal relevance, before any teaching
        let why = whyItMatters(for: lesson.id, ageGroup: effectiveAge)
        if !why.isEmpty {
            let personalizedWhy = appendGoalLine(to: why, goal: primaryGoal, situation: moneySituation)
            slides.append(.whyItMatters(reason: personalizedWhy))
        }

        // 3. Concept: the core teaching
        if !content.isEmpty {
            slides.append(.concept(title: "Here's The Deal", body: content, firstName: firstName))
        }

        // 4. Visual diagram
        if let vType = visualType(for: lesson, world: world) {
            let caption = visualCaption(for: lesson, ageGroup: effectiveAge)
            slides.append(.visual(type: vType, caption: caption))
        }

        // 5. Example: concrete real-world application
        if !example.isEmpty {
            slides.append(.example(label: "REAL EXAMPLE", body: example))
        }

        // 6. Myth Buster: common misconception corrected
        if let myth = mythBuster(for: lesson.id) {
            slides.append(.mythBuster(myth: myth.0, truth: myth.1))
        }

        // 7. Reflection: retrieval practice
        slides.append(.reflection(question: reflQ, options: reflOpts, correctIndex: reflIdx, reaction: reflReact))

        // 8. Key takeaway
        slides.append(.keyTakeaway(body: takeaway, icon: world.icon, ageGroup: effectiveAge))

        // 9. Action Step: "do this today"
        let actions = actionSteps(for: lesson.id, ageGroup: effectiveAge)
        if !actions.isEmpty {
            slides.append(.actionStep(steps: actions))
        }

        // 10. Interactive prompt: ALWAYS present. Falls back to quickPractice if lesson has no specific simulator.
        let iType: InteractiveType = lesson.interactiveType ?? .quickPractice
        slides.append(.interactivePrompt(type: iType, label: interactiveLabel(for: iType)))

        // 11. Story layer: when this lesson has an authored episode, weave its
        // resolved beats between the slides (title card → cold open → rising
        // beats → choice + payoff → cliffhanger). Personalization tokens and
        // moneySituation/age variants resolve here, before render. Lessons
        // without an episode return the classic arc untouched.
        if StoryRegistry.episodes[lesson.id] != nil {
            let context = StoryContext(
                user: user,
                fallbackFirstName: firstName,
                fallbackAgeGroup: ageGroup,
                fallbackMoneySituation: moneySituation
            )
            if let episode = StoryRegistry.resolvedEpisode(for: lesson.id, context: context) {
                return StoryWeaver.weave(episode, into: slides)
            }
        }

        return slides
    }

    /// Map (actualAge, style) → which age-group register to read content from.
    /// • `simple` pulls one age slot younger (more analogies, less jargon)
    /// • `normal` matches the user's actual age
    /// • `deep` pulls one slot older (more technical, more numbers)
    /// This means a midTeen who picks "simple" reads the youngTeen content,
    /// and a midTeen who picks "deep" reads the olderTeen content. The
    /// setting actually changes what they see.
    private static func effectiveAgeGroup(actual: AgeGroup, style: ExplanationStyle) -> AgeGroup {
        switch (actual, style) {
        case (.youngTeen, .simple): return .youngTeen        // can't go simpler
        case (.youngTeen, .normal): return .youngTeen
        case (.youngTeen, .deep):   return .midTeen

        case (.midTeen, .simple):   return .youngTeen
        case (.midTeen, .normal):   return .midTeen
        case (.midTeen, .deep):     return .olderTeen

        case (.olderTeen, .simple): return .midTeen
        case (.olderTeen, .normal): return .olderTeen
        case (.olderTeen, .deep):   return .olderTeen        // can't go deeper
        }
    }

    // MARK: - Goal Connection (appended to whyItMatters when user context is available)

    private static func appendGoalLine(to base: String, goal: String?, situation: MoneySituation?) -> String {
        guard let goal, !goal.isEmpty else { return base }
        let line: String
        switch situation {
        case .noIncomeYet:
            line = "When you start earning, this is one of the first things that decides how fast you get to \(goal)."
        case .allowanceGifts:
            line = "Even on allowance, getting this right is a direct path to \(goal). Small habits here compound hard."
        case .partTimeJob:
            line = "On a part-time income, this is one of the highest-leverage moves you can make toward \(goal)."
        case .fullTimeJob:
            line = "At your income level, this has the biggest dollar impact on your timeline to \(goal)."
        case nil:
            line = "This is a direct move toward \(goal)."
        }
        return "\(base)\n\n\(line)"
    }

    // MARK: - Why It Matters (personal relevance)

    private static func whyItMatters(for lessonID: String, ageGroup: AgeGroup) -> String {
        let reasons: [String: String] = [
            // Budget City
            "bc_01": "Most adults manage money the way they were taught at home, which usually means they weren't. Understanding what money actually IS is step zero.",
            "bc_02": "The average American spends $18,000/year on wants they don't need. Tell needs from wants and you're already ahead of most adults.",
            "bc_03": "People who budget are 3x more likely to hit their financial goals. This single rule is the difference between drifting and building.",
            "bc_04": "60% of Americans can't cover a $1,000 emergency without going into debt. An emergency fund is the difference between a setback and a spiral.",
            "bc_05": "Big banks pay you 0.01% interest. The best online banks pay around 4%. Rates move with the Fed. Over your lifetime, that's tens of thousands of dollars you're handing over.",
            "bc_06": "Every dollar you spend now is a dollar you can't invest. Understanding opportunity cost is what makes wealthy people think differently.",
            "bc_07": "Scammers target teens because most teens haven't been taught the warning signs. Pattern recognition here protects your money for life.",
            "bc_08": "Without a plan, your money disappears. With a plan, it builds. The plan IS the difference.",
            "bc_09": "Tracking is what makes budgets actually work. People who actually watch their spending find money they didn't know they were losing, every single time.",
            "bc_10": "Saving for a specific goal is 3x more effective than vague 'I should save more.' Goals turn wishes into outcomes.",
            "bc_11": "Venmo, Cash App, and Zelle are how your generation moves money, and unlike a credit card, a P2P payment has no undo. One pressured send to the wrong person is simply gone. Knowing the scripts beats learning them the expensive way.",

            // Wall Street
            "ws_01": "Stocks have outperformed every other investment over any 20-year window in history. Starting at 16 vs 26 is worth literal millions.",
            "ws_02": "Markets crash. Every time, they recover. Knowing how they actually work means you don't panic-sell when everyone else does.",
            "ws_03": "92% of fund managers fail to beat a simple index fund. That means YOU can match them by doing almost nothing.",
            "ws_04": "Einstein called compound interest the 8th wonder of the world. Once you actually feel how it works, you'll never want to wait to start.",
            "ws_05": "The Roth IRA is the single most powerful account available to you right now. Most people don't open one until 30+. That's a million-dollar mistake.",
            "ws_06": "Your employer's 401k match is free money. Not taking it is the equivalent of working for less than you agreed to.",
            "ws_07": "A 1% fee difference compounds into hundreds of thousands of dollars over a lifetime. Understanding fees IS the investment skill.",
            "ws_08": "Trying to time the market is how people lose. Investing consistently, even small amounts, beats waiting for the 'perfect' moment.",
            "ws_09": "Risk isn't bad. Misunderstanding risk is. The right amount of risk for YOU depends on your timeline, and as a teen, you have time on your side.",
            "ws_10": "Paper trading lets you make every mistake without losing real money. Skip this and your first lessons cost real dollars.",

            // Tax Town
            "tt_01": "Taxes are the biggest expense most people have. Understanding them is the difference between paying what you owe and paying more than you owe.",
            "tt_02": "Filling out a W-4 wrong means owing money to the IRS in April. Most teens get this wrong because no one teaches it.",
            "tt_03": "Your W-2 is the one document you actually need to file taxes. Understanding it takes 5 minutes and saves a lifetime of confusion.",
            "tt_04": "FICA takes 7.65% from every paycheck and you can't opt out. Budgeting on gross pay instead of net pay is how people end up short every month.",
            "tt_05": "Most teens who file taxes get a refund. Not filing means leaving free money with the IRS.",
            "tt_06": "Deductions can legally cut your tax bill by thousands. Most adults don't know what they can deduct. You're about to.",
            "tt_07": "Where you live can cost you thousands per year in extra taxes. On a $100k salary, California's state income tax runs about $5,000/year that Texas never touches. This single fact has caused millionaires to relocate states.",
            "tt_08": "Filing taxes for the first time is intimidating until you've done it once. After that, it's a 30-minute task every April.",

            // Credit City
            "cc_01": "Your credit score follows you everywhere: apartment applications, job offers, car loans. A score under 650 costs you tens of thousands over a lifetime.",
            "cc_02": "One late payment can drop your score 100+ points. Three actions account for 80% of your score. Learn them now, win forever.",
            "cc_03": "Starting credit at 16 vs 22 means 6 extra years of history, worth 10-30 points on your score. That's a lower interest rate on your first car or house.",
            "cc_04": "All debt isn't bad. Some debt makes you richer. Some debt destroys you. Telling them apart is a foundational adult skill.",
            "cc_05": "Credit card companies make billions from people who pay only the minimum. Don't be one of them. Ever.",
            "cc_06": "Payday loans charge 400%+ APR by design. They're legal predatory products. Knowing the alternatives saves real lives, real fast.",
            "cc_07": "Identity theft hits 1 in 15 Americans yearly. Teens are now a top target because they have clean credit nobody monitors. Lock yours down.",
            "cc_08": "Your debt-to-income ratio decides if you can get a mortgage. Most adults don't even know what theirs is. Yours starts now.",
            "cc_09": "Bankruptcy stays on your record for 7-10 years. Knowing how it works, and how to avoid it, protects your future credit.",
            "cc_10": "Co-signing is the one credit decision where someone ELSE's behavior writes on YOUR report. You'll stand on both sides of it, asking a parent soon, being asked by a friend later, and 'it's just a signature' has wrecked credit scores and friendships alike.",

            // Crypto Zone
            "cz_01": "Crypto is real, but most of it is scams. The skill is telling the real innovation from the hype.",
            "cz_02": "Blockchain is the underlying tech behind crypto, and behind some real future-of-money innovation. Understanding it lets you see past the noise.",
            "cz_03": "Bitcoin's supply is mathematically capped at 21 million. That single fact is why it's called digital gold. Scarcity is built in.",
            "cz_04": "Lost crypto wallets hold over $100 billion in Bitcoin that will never be recovered. Storage isn't paranoid. It's essential.",
            "cz_05": "DeFi can earn you 5-15% APY, but smart contract bugs have erased billions. The yields are real, and so are the risks.",
            "cz_06": "Most NFTs lost 95%+ of their value. Knowing the difference between speculation and investment is what separates winners from bag-holders.",

            // First Job
            "fj_01": "Your first paycheck is going to be smaller than you expected. Knowing why makes you ready instead of confused.",
            "fj_02": "The salary you negotiate at 22 sets every raise for the next decade. Negotiating $2k more is worth $100k+ over a career.",
            "fj_03": "Recruiters spend 7 seconds scanning a resume. A focused, quantified resume gets you the interview. A wall of text gets deleted.",
            "fj_04": "Health insurance, 401k match, and PTO can be worth $10-30k beyond your salary. People who only compare base pay leave fortunes on the table.",
            "fj_05": "Freelancers pay self-employment tax (15.3%) on top of regular tax. Most first-time freelancers get destroyed in April because no one warned them.",
            "fj_06": "Your professional reputation compounds like interest. Bad reputation at 22 follows you. Great reputation at 22 opens every door.",
            "fj_07": "Side hustles are 100% pure savings for teens, since you don't have rent or bills yet. Even $200/month invested becomes serious money.",

            // Real Estate
            "re_01": "The median homeowner has 40x the net worth of the median renter. Real estate is the #1 wealth builder for normal people.",
            "re_02": "Rent vs buy is math, not morality. Sometimes buying wins. Sometimes renting wins. Knowing how to do the calculation is the skill.",
            "re_03": "A 20% down payment avoids PMI, saving $100-200/month for the life of the loan. That's tens of thousands over time.",
            "re_04": "Year-one mortgage payments are 70%+ interest. Understanding this is how you decide whether to pay extra principal or invest elsewhere.",
            "re_05": "Rental properties can build generational wealth, or bankrupt you. The 1% rule and cap rate calculation are non-negotiable before you ever buy.",
            "re_06": "REITs let you own real estate with $50 instead of $50,000. They're how teenagers can become real estate investors right now.",

            // Insurance & Risk
            "ir_01": "One uninsured ER visit can cost $30,000+. Insurance isn't about saving money. It's about not losing everything.",
            "ir_02": "Without health insurance, a single ER visit averages $2,500-$30,000+. One night in the hospital averages $11,700. Health insurance is the difference between a medical event and a financial catastrophe.",
            "ir_03": "Renters insurance costs $15-20/month and covers thousands in losses. Most renters skip it. Most regret it after a fire or break-in.",
            "ir_04": "Health insurance language is intentionally confusing. Deductible, copay, OOP max: knowing what each means decides whether you're protected or fooled.",
            "ir_05": "Term life at 25 can cost $20/month. At 45, the same coverage often runs double or triple that. But cheap only matters once someone depends on your income. Knowing when you actually need it is the skill.",
            "ir_06": "Disability is more likely than death for young workers. Most don't have it. It's the single most overlooked insurance for your earning years.",

            // Adulting Basics
            "ab_01": "Apartment hunting has 20+ gotchas: security deposits, broker fees, credit checks, last month upfront. Knowing them all saves $2k+ on your first lease.",
            "ab_02": "Your utility bills, phone plan, and subscriptions compound silently. Auditing them once a year saves $500-2,000 without changing your life.",
            "ab_03": "Cars depreciate 20% the second you drive off the lot. New vs used vs lease is a 6-figure decision most teens make without thinking.",
            "ab_04": "FAFSA unlocks Pell Grants (up to $7,395/yr, never repaid), federal loans with income-driven repayment, and work-study. Millions of eligible students never file it. That's free money left on the table.",
            "ab_05": "Building a personal financial dashboard puts your goals where you can't ignore them, and what you watch is what you fix. Visibility creates accountability.",
            "ab_06": "A first car is usually a teen's first four- or five-figure financial decision, and the only one where a trained professional negotiates against you. Insurance, interest, and depreciation can quietly double the price. Ten minutes of math levels the table.",

            // Money Mindset
            "mm_01": "Most financial decisions are emotional, not rational. Knowing this, and overriding it, is the single biggest predictor of wealth.",
            "mm_02": "Researchers estimate somewhere between a third and half of everything people buy is unplanned. The exact number is argued, but stores are engineered around it. The 24-hour rule alone can save you thousands per year.",
            "mm_03": "FOMO causes more losses than every crash combined. Spotting it in yourself is how you stop buying the top and selling the bottom.",
            "mm_04": "Goals without numbers are wishes. Specific written goals get achieved 42% more often. The specificity IS the magic.",
            "mm_05": "Automating savings removes willpower from the equation, and willpower always runs out. This one habit is worth more than any investing strategy.",
            "mm_06": "Your spending mirrors your friend group. Choosing financially aware friends is one of the highest-leverage wealth decisions you can make.",
            "mm_07": "Financial literacy correlates with 25% more retirement savings. The act of learning this stuff IS the head start.",
            "mm_08": "Lifestyle inflation is why people earning $300k still feel broke. Locking in your savings rate before raises is how you keep getting ahead.",
            "mm_09": "Gratitude practice changes brain chemistry around money. People who practice it report higher financial satisfaction at lower income levels.",
            "mm_10": "Knowledge only counts when it's used. The next step is doing one small thing today instead of waiting for the perfect plan.",
            "mm_11": "Betting apps and loot boxes are engineered to reach you years before you can legally use a casino. The house edge isn't luck, it's arithmetic baked into every price. See the math once and the 'easy money' pitch never works on you again.",

            // Demo
            "dm_01": "Money is just a tool, but the people who understand the tool always end up using it better. Even one concept changes how you spend tomorrow.",
            "dm_02": "Wanting things isn't bad. Mistaking wants for needs is what keeps people broke. Once you can tell them apart, you have a superpower.",
            "dm_03": "The 50/30/20 rule is a starting point, not a cage. Most people who use it consistently hit financial milestones years earlier than those who don't.",
        ]
        return reasons[lessonID] ?? "Most adults never learned this. Knowing it now means you'll make decisions from understanding, not guesswork, and the gap compounds for the rest of your life."
    }

    // MARK: - Myth Busters (correct common misconceptions)

    private static func mythBuster(for lessonID: String) -> (String, String)? {
        let myths: [String: (String, String)] = [
            // Budget City
            "bc_01": ("Money is the root of all evil.", "The actual quote is 'the LOVE of money is the root of all evil.' Money itself is just a tool. What you do with it is what matters."),
            "bc_02": ("If I can afford it, I should buy it.", "Affording something doesn't make it a need. Plenty of millionaires went broke buying things they 'could afford.' The question isn't can you, it's should you."),
            "bc_03": ("Budgeting means restricting yourself.", "A budget isn't a cage. It's a plan. It tells your money where to go BEFORE you wonder where it went."),
            "bc_04": ("I'll start saving when I make more money.", "Studies show people who can't save on $30k can't save on $300k either. The habit matters more than the amount. Start now, even with $5."),
            "bc_05": ("All banks are basically the same.", "Big banks pay 0.01% interest. Online banks pay around 4%. On $10,000 that's the difference between $1 and $400 per year. Banks are not the same."),
            "bc_06": ("A $5 coffee is just $5.", "$5 daily for 40 years invested at 10% = close to a million dollars. That coffee isn't $5. It's nearly a million-dollar habit."),
            "bc_07": ("Scams only target dumb or old people.", "Teens lose more to online fraud than retirees. Scammers target whoever's online most, and your generation is the most online."),
            "bc_08": ("Budgets need to be perfect to work.", "An imperfect budget you actually use beats a perfect one you abandon. 'Good enough' wins forever."),
            "bc_09": ("Tracking spending is too tedious to keep up with.", "Modern apps auto-categorize everything. The 'tedious' part takes 2 minutes a week. The leaks you find pay for that time many times over."),
            "bc_10": ("Saving for something specific is just nice-to-have.", "Goal-based saving works because your brain treats 'house fund' differently than a generic pile. Specificity is the trick."),
            "bc_11": ("If I get scammed on Venmo or Cash App, support will refund me like a credit card would.", "P2P payments you authorize are treated like handed-over cash. Fraud protections cover someone hacking your account. Not payments you were tricked into sending. The refund department you're imagining doesn't exist, which makes prevention the whole game."),

            // Wall Street
            "ws_01": ("The stock market is gambling.", "Gambling is zero-sum. For you to win, someone has to lose. Stocks represent ownership in companies that produce real value. Over 30 years, that's not gambling. It's growth."),
            "ws_02": ("Crashes mean stocks are dangerous.", "Every crash in US history has been followed by full recovery. People who SOLD during crashes lost. People who held, and bought more, won."),
            "ws_03": ("You need to pick winning stocks to do well.", "92% of professional fund managers fail to beat the S&P 500. Buying ONE index fund beats most people who 'pick stocks.' Less work, better results."),
            "ws_04": ("$100 isn't enough to start investing.", "$100 at 10% for 50 years = $11,739. Most platforms have ZERO minimums. Waiting until you have 'enough' is how people stay broke."),
            "ws_05": ("Roth IRAs are only for adults with real jobs.", "Anyone with earned income can open one, including teen babysitting or lawn-mowing money. Starting at 15 vs 25 is worth $500k+ at retirement."),
            "ws_06": ("The 401k match isn't worth dealing with.", "It's literally free money, the only investment with a guaranteed 100% return. Not taking it is voluntarily lowering your salary."),
            "ws_07": ("Higher-fee funds must perform better.", "Reality is the opposite. Vanguard's 0.03% fee fund beats most 1%+ actively managed funds over 15+ years. Fees compound against you."),
            "ws_08": ("I should wait for the market to dip before investing.", "Trying to time the market is how people lose. Investors who waited 'for a better moment' missed gains worth more than any dip would've saved."),
            "ws_09": ("Risk means I'll definitely lose money.", "Risk = volatility, not certainty of loss. The S&P 500 has lost money in 1-year windows. It's never lost money in 20-year windows. Time turns risk into return."),
            "ws_10": ("Paper trading isn't useful. Only real money teaches you.", "Real money triggers panic that prevents learning. Paper trading lets you make 100 mistakes safely. Pros use it before every new strategy."),

            // Tax Town
            "tt_01": ("Rich people don't pay taxes.", "They pay less as a percentage by using legal strategies (long-term capital gains, deductions, retirement accounts). Most are available to you too, once you know they exist."),
            "tt_02": ("My employer takes care of my taxes.", "They only WITHHOLD an estimate. You're still responsible for filing, and getting the refund or paying the shortfall."),
            "tt_03": ("My W-2 is too complicated to understand.", "It has 5 boxes that matter for most people. Box 1 = earnings. Box 2 = federal tax paid. The rest is detail. 5 minutes and you're literate."),
            "tt_04": ("FICA is optional or refundable.", "FICA (Social Security + Medicare) is mandatory and you don't get it back as a refund. You only see it later as Social Security benefits. Plan around net pay."),
            "tt_05": ("Teens don't need to file taxes.", "If you had a W-2 job and any tax was withheld, you should file. You probably get money BACK. Leaving it with the IRS is leaving your own money behind."),
            "tt_06": ("Deductions and credits are basically the same thing.", "Deductions reduce taxable income. Credits reduce taxes directly. A $1,000 credit saves $1,000. A $1,000 deduction saves maybe $220. Credits are way more valuable."),
            "tt_07": ("State taxes are basically the same everywhere.", "States range from 0% (Texas, Florida) to a top rate of 13.3% (California). But top rates are marginal. California's brackets climb from 1%, so on $100k the effective state tax is about $5,000/year. Still $5,000 more than Texas charges. Where you live is a tax decision."),
            "tt_08": ("You need a CPA to file your taxes.", "For most teens and young workers, FreeTaxUSA or IRS Free File handles it in 30 minutes. CPAs are for complex situations, not your $4,000 summer job."),

            // Credit City
            "cc_01": ("Credit scores only matter for buying a house.", "They affect car loans, apartments, phone plans, job offers, and even car insurance rates. A bad score costs you across your entire adult life."),
            "cc_02": ("Checking your own credit score hurts it.", "Checking YOUR OWN score (a 'soft pull') doesn't affect it at all. You can, and should, check it every month for free."),
            "cc_03": ("You shouldn't get a credit card until you have a job.", "You need credit HISTORY, not a job. Get added as an authorized user on a trusted adult's account, or open a secured card at 18. By 22, you can have 4+ years of history while others are just starting."),
            "cc_04": ("All debt is bad debt.", "A 5% student loan that gets you a $60k/year job is great debt. A 22% credit card balance for new clothes is terrible debt. ROI is the only thing that matters."),
            "cc_05": ("Carrying a balance helps build credit.", "Total myth. Paying in full every month builds credit just fine. Carrying a balance just costs you interest. The credit card industry LOVES this myth."),
            "cc_06": ("Payday loans are emergency-only safety nets.", "They're 400%+ APR debt traps designed so you can't escape. Credit unions, employer advances, and 0% credit cards all beat them by a mile."),
            "cc_07": ("Identity theft only happens to people who are careless.", "Massive data breaches (Equifax, T-Mobile) leak millions of records at once. You can be perfectly careful and still get hit. Credit freezes are the actual defense."),
            "cc_08": ("Debt-to-income ratio is just a banker thing.", "DTI decides if you can get a mortgage, car loan, or even some apartments. Under 36% is healthy. Over 50% means you're financially stuck. Track it now."),
            "cc_09": ("Bankruptcy is the easy way out of debt.", "It stays on your credit 7-10 years, can prevent you from getting housing, and doesn't even clear all debts (student loans, recent taxes survive). It's a last resort, not a shortcut."),
            "cc_10": ("A co-signer is just a backup the lender calls if everything else fails.", "A co-signer is a full debtor from day one. In many states the lender can pursue the co-signer FIRST. No courtesy call, no waiting. Missed payments hit the co-signer's report in real time, and the whole loan counts against their borrowing power even when every payment is on time."),

            // Crypto Zone
            "cz_01": ("Crypto is the future of all money.", "Some crypto has real use cases. Most is speculation. Treat it as high-risk, not as a savings account. Never invest what you can't afford to lose."),
            "cz_02": ("Blockchain is just for crypto.", "Blockchain tech is also being used for supply chains, voting, identity, and contracts. The technology is bigger than the coins."),
            "cz_03": ("Bitcoin can keep getting created forever.", "Bitcoin's supply is mathematically capped at 21 million. Over 19.7M are already mined. This scarcity is why it's compared to gold."),
            "cz_04": ("Crypto on an exchange is the same as crypto in a wallet.", "If the exchange gets hacked or goes bankrupt (FTX, Mt. Gox), your crypto is gone. 'Not your keys, not your coins' is the rule."),
            "cz_05": ("DeFi yields are 'too good to be true' scams.", "Some real DeFi yields exist from real activity (liquidity providing, staking). But many high yields are unsustainable Ponzi-like schemes. Knowing which is which is the skill."),
            "cz_06": ("NFTs are valuable digital art.", "Most NFTs are speculation, not art. The picture is usually free to right-click. You're buying a receipt on a blockchain. That's it. Treat them like collectibles, not investments."),

            // First Job
            "fj_01": ("My take-home pay will roughly equal my salary.", "Federal, state, FICA, and benefits cut 20-35% off gross. A $60k salary nets ~$45k take-home. Plan budgets around net, not gross."),
            "fj_02": ("You shouldn't negotiate your first salary. Be grateful for the offer.", "Companies expect candidates to negotiate. Not negotiating leaves money on the table for your entire career. Always ask. Politely, with reasons."),
            "fj_03": ("Long resumes show you've done more.", "Recruiters scan resumes for 7 seconds. A focused 1-page resume beats a 3-page life story. Less is more."),
            "fj_04": ("Salary is the only thing to compare between offers.", "Health insurance, 401k match, PTO, equity, and bonus structure can swing total comp by $20k+. A lower base with great benefits often wins."),
            "fj_05": ("Freelance income gets taxed the same as a job.", "Freelancers pay both halves of FICA (15.3% self-employment tax) PLUS regular income tax. Set aside 25-30% of every freelance dollar for taxes."),
            "fj_06": ("Personal branding is for influencers, not real careers.", "Your LinkedIn IS your resume now. Hiring managers Google you before interviews. Building reputation early opens doors for decades."),
            "fj_07": ("Side hustles aren't worth it unless they're huge.", "$300/month side income invested at 10% from age 18-30 = over $60,000. Tiny side income beats no side income."),

            // Real Estate
            "re_01": ("Real estate always goes up.", "2008 proved otherwise. Prices fell 30-50% in some areas. Real estate is cyclical. Long-term it trends up, but timing and location matter enormously."),
            "re_02": ("Renting is throwing money away.", "Renting buys you flexibility. Owning has hidden costs (taxes, maintenance, repairs) often equal to 2-4% of home value per year. Sometimes renting is mathematically smarter."),
            "re_03": ("You need 20% down or you can't buy.", "FHA loans allow 3.5% down. VA loans allow 0% down for veterans. 20% just avoids PMI. It isn't required. Don't let this myth keep you renting."),
            "re_04": ("Your mortgage payment all goes to building equity.", "Year 1, most of it is interest. By year 30, most is principal. Amortization schedules show the split, and they're shocking on the first read."),
            "re_05": ("Rental properties are passive income.", "Tenants break things at 2am. Vacancies happen. Maintenance is real. 'Passive' real estate income is anything but passive, unless you hire a property manager (8-12% of rent)."),
            "re_06": ("REITs aren't real real estate.", "REITs own thousands of actual properties. Buying a REIT is buying a slice of all of them. They pay dividends from real rent. It's the most accessible real estate ownership available."),

            // Insurance & Risk
            "ir_01": ("Insurance is a waste of money if nothing happens.", "Insurance is paying a small known cost to avoid a large unknown one. The ONE time you need it pays for every premium you ever paid."),
            "ir_02": ("The cheapest health insurance plan saves you the most money.", "The cheapest premium often means the highest deductible. On a $500/month HDHP with a $5,000 deductible, one ER trip costs you $5,000 before insurance pays anything. Always compare premium + expected out-of-pocket, not just the monthly bill."),
            "ir_03": ("Renters insurance is only for people with expensive stuff.", "$15/month covers $10,000+ of your stuff PLUS liability if a friend gets hurt at your place. Skip it and one fire wipes out everything you own."),
            "ir_04": ("Pick the lowest premium health plan to save money.", "Low premium often means high deductible. One ER trip on a 'cheap' plan can cost $5,000+. Always compare total potential cost, not just monthly premium."),
            "ir_05": ("Life insurance is for older people with kids.", "Term life at 25 costs about $20/month for $500k coverage. At 45 it's often double or triple that. But cheap doesn't mean necessary: most teens don't need it yet because no one depends on their income. The move is knowing WHEN you'll need it (kids, mortgage, partner), because being young and healthy then is what makes it cheap."),
            "ir_06": ("Disability won't happen to me. I'm healthy.", "1 in 4 of today's 20-year-olds will be disabled before retirement. Disability insurance protects your income, the engine of every other financial goal."),

            // Adulting Basics
            "ab_01": ("First month's rent is all you need to move in.", "Most leases require first + last + security + sometimes broker fee = 3-4 months upfront. A $1,500/mo apartment can need $5,000+ to start. Budget for it."),
            "ab_02": ("My bills are all necessary fixed costs.", "Phone plans, streaming services, gym memberships, and 'forgot to cancel' subscriptions average $200+/month per household. An hour of auditing saves real money."),
            "ab_03": ("New cars are safer and more reliable than used.", "A 3-year-old car costs 30-40% less and has the same safety features. It already took the biggest depreciation hit. Used + reliable brand wins for most buyers."),
            "ab_04": ("My family makes too much money to qualify for FAFSA aid.", "FAFSA is not just for low-income families. Many middle-income households qualify for subsidized federal loans regardless of family income. Additionally, filing FAFSA is required to access work-study programs and some merit scholarships at schools that use FAFSA data for all aid decisions."),
            "ab_05": ("Tracking net worth is for rich people.", "It's how anyone, at any income, sees if they're moving forward or backward. Numbers don't lie. Tracking is the diagnostic that comes before any treatment."),
            "ab_06": ("If the monthly payment fits my budget, I can afford the car.", "The payment is the dial dealers turn to make any car 'fit': stretch the term and the number drops while the total climbs. Affording a car means the out-the-door price, the interest, the insurance, the gas, AND the repairs all fit. Judge the total; the monthly is just the total wearing a disguise."),

            // Money Mindset
            "mm_01": ("I'm just bad with money. I always have been.", "Money skills are LEARNED, not innate. People who feel 'bad with money' just weren't taught. You're not bad. You're early."),
            "mm_02": ("Impulse buys are small. They don't matter.", "The average American spends $300/month on impulse buys. That's $3,600/year. Invested for 40 years at 10%, that's $1.5 million. They matter."),
            "mm_03": ("Everyone's making money on this. I'd be dumb not to.", "When everyone's excited about an investment, that's when it's usually peaking. The crowd is almost always wrong at the top."),
            "mm_04": ("Setting specific goals limits your options.", "Vague goals get vague results. 'I want to save more' produces nothing. 'I'll save $200/month for a $5,000 emergency fund by December' produces $5,000. Specificity creates outcomes."),
            "mm_05": ("Automating savings is for people who can't control themselves.", "It's for everyone, because willpower runs out. Even disciplined people use automation because it removes the daily decision. Save first, spend the rest."),
            "mm_06": ("My friends don't really affect my spending.", "Studies show you'll spend like the average of your 5 closest friends. If they always order Uber Eats and DoorDash, so will you. Choose deliberately."),
            "mm_07": ("Once I learn the basics, I'm done.", "Money rules change with tax laws, life stages, and new tools. Top earners read about money their entire lives. Ongoing learning IS the strategy."),
            "mm_08": ("If I get a raise, I deserve to upgrade my life.", "Lifestyle inflation is the #1 wealth killer. People who lock in their savings rate and invest raises get rich. People who upgrade their cars don't."),
            "mm_09": ("Gratitude has nothing to do with money.", "Studies link gratitude to lower impulse spending and higher financial satisfaction. Brain chemistry around 'enough' matters more than dollar amounts."),
            "mm_10": ("I should keep learning more before I take any action.", "Knowledge without action is entertainment. Open ONE account today. Move $50. Doing one tiny thing beats learning everything and doing nothing."),
            "mm_11": ("After losing five bets in a row, you're due for a win.", "That's the gambler's fallacy. The coin, the wheel, and the game have no memory. A 50/50 event is 50/50 on every single try, whatever the streak. 'Due' is the feeling that empties accounts; independence is the math that protects yours."),

            // Demo
            "dm_01": ("Money is bad or evil.", "Money is a tool. Hammers can build houses or break windows. Money is the same. What matters is what you do with it."),
            "dm_02": ("If I want something, it must be important.", "Wants feel like needs in the moment. That's the trap. The 24-hour rule (wait a day before any purchase over $50) destroys most impulse buys."),
            "dm_03": ("I need a big paycheck to start budgeting.", "The earlier you build the habit on $20/week, the more naturally it scales to $20,000/week. Start small. Start now."),
        ]
        return myths[lessonID]
    }

    // MARK: - Action Steps ("do this today")

    private static func actionSteps(for lessonID: String, ageGroup: AgeGroup) -> [String] {
        let steps: [String: [String]] = [
            // Budget City
            "bc_01": ["Open your banking app right now", "Look at what you spent this week", "Notice patterns. That's all"],
            "bc_02": ["Look at your last 5 purchases", "Label each one: Need or Want", "Notice what surprises you"],
            "bc_03": ["Calculate what 20% of your income looks like in $", "Set up an automatic transfer for that amount", "Forget it exists. Let it grow"],
            "bc_04": ["Figure out your monthly essentials (food, transport, phone)", "Multiply by 3. That's your emergency fund target", "Open a separate HYSA today to start it"],
            "bc_05": ["Check what interest rate your bank pays right now", "Compare to Ally, Marcus, or SoFi (around 4% APY, rates move with the Fed)", "If yours is lower, open a HYSA this week"],
            "bc_06": ["Pick one recurring purchase you make weekly", "Calculate what that costs per year", "Decide if it's still worth it"],
            "bc_07": ["Block one suspicious DM or text you've gotten this week", "Tell one friend about a scam tactic", "Save the FTC scam reporting link (reportfraud.ftc.gov)"],
            "bc_08": ["List every recurring subscription you have", "Cancel one you forgot about", "Set a recurring 1st-of-the-month review"],
            "bc_09": ["Download a budget app (Copilot, YNAB, or Monarch)", "Link one account to test it", "Categorize one week of transactions"],
            "bc_10": ["Pick one financial goal worth saving for", "Calculate exactly how much it costs", "Divide by months until deadline. That's your monthly save"],
            "bc_11": ["Turn on the PIN or Face ID lock inside your payment app", "Set your Venmo activity to private, since public feeds tell scammers who to target", "Save reportfraud.ftc.gov, where payment scams get reported"],

            // Wall Street
            "ws_01": ["Look up the chart for any stock you recognize", "Notice how it moved over 5 years", "That's ownership, not magic"],
            "ws_02": ["Pull up the S&P 500 chart on Google", "Find every crash since 1950", "Notice they all recovered"],
            "ws_03": ["Look up VTI, VOO, or SPY in the Trade tab", "Read their 5-year chart", "These are the boring funds that beat everyone"],
            "ws_04": ["Open Google and search 'compound interest calculator'", "Plug in $100, 10%, 50 years", "Be shocked at the number"],
            "ws_05": ["Google 'best Roth IRA for beginners'", "Pick one (Fidelity, Schwab, Vanguard are all great)", "Open the account this weekend. Takes 15 minutes"],
            "ws_06": ["If you have a job: ask HR about 401k match", "Contribute AT LEAST enough to get the full match", "Increase by 1% every birthday"],
            "ws_07": ["Look up the expense ratio on any fund you own or have access to", "If it's over 0.5%, find a cheaper alternative", "Calculate what the difference saves over 30 years"],
            "ws_08": ["Set up a $25/month automatic investment into an index fund", "Don't check it for 6 months", "Watch what consistency does"],
            "ws_09": ["Take the Vanguard risk tolerance quiz online", "See what asset allocation it recommends", "Compare it to what you actually own"],
            "ws_10": ["Open the Trade tab in this app right now", "Pick 3 companies you actually use", "Buy 1 paper share of each. Track them weekly"],

            // Tax Town
            "tt_01": ["Look up your state's top income tax rate", "Add it to the federal rate (10-37%)", "Now you know your real marginal rate"],
            "tt_02": ["Find your most recent W-4 (or look up the form online)", "Verify it says what you intended", "If you owed money last April, adjust now"],
            "tt_03": ["Pull out a W-2 (yours, or Google 'example W-2 form' to see a real one)", "Find Box 1, Box 2, and Box 12", "You now know more about W-2s than most adults"],
            "tt_04": ["Calculate 7.65% of your gross pay", "That's the FICA invisible to you", "Budget on the net number, never gross"],
            "tt_05": ["If you worked, gather your W-2", "Use FreeTaxUSA or IRS Free File", "Spend 20 minutes filing. Get your refund"],
            "tt_06": ["List 3 deductions you might qualify for", "Write down which are deductions vs credits", "Save the list for tax season"],
            "tt_07": ["Look up your state's income tax rate", "Compare it to neighboring states", "Notice the difference for remote workers"],
            "tt_08": ["Bookmark IRS Free File for next April", "Set a calendar reminder for Feb 1", "File the moment you get your W-2"],

            // Credit City
            "cc_01": ["Check your credit score for free at Credit Karma or AnnualCreditReport.com", "Look for any accounts you don't recognize", "Set a calendar reminder to check monthly"],
            "cc_02": ["Look at your credit report and find your oldest account", "Note your payment history", "Set up autopay on every bill to never miss again"],
            "cc_03": ["Ask a trusted adult with good credit if they'll add you as an authorized user", "Or research student credit cards (Discover Student, Capital One Quicksilver Student)", "Apply for ONE card and use it carefully"],
            "cc_04": ["List every debt you have (or might soon have)", "Calculate the ROI of each (return vs interest)", "Anything with negative ROI = bad debt to avoid"],
            "cc_05": ["Look at your credit card balance right now", "Calculate the interest you'd pay if you only paid the minimum (try unbury.us)", "Set up autopay for the full balance"],
            "cc_06": ["Save the number of a local credit union", "Bookmark 'cash advance employer policy' link", "Promise yourself: payday loans are off the table forever"],
            "cc_07": ["Freeze your credit at Equifax, Experian, and TransUnion (free)", "Enable 2FA on your bank and email", "Set up free fraud alerts on Credit Karma"],
            "cc_08": ["Calculate your debt-to-income ratio (monthly debt ÷ monthly gross income)", "Under 36% = healthy", "Plan how to keep it that way as you grow"],
            "cc_09": ["Look up your state's bankruptcy laws", "Understand what survives bankruptcy (student loans, child support)", "Build the emergency fund that means you'll never need this"],
            "cc_10": ["Before asking anyone to co-sign for you, write down the full monthly payment and exactly how your income covers it, then show them", "Decide your own co-signing rule today: account access and payment alerts required, payment must fit YOUR budget, or the answer is no", "Practice the alternative: point a friend with thin credit toward a secured card or credit-builder loan, which fixes the real problem with nobody's score at stake"],

            // Crypto Zone
            "cz_01": ["Decide a max % of your portfolio for crypto (most experts: 1-5%)", "Stick to top 2-3 by market cap (Bitcoin, Ethereum)", "Never invest what you can't lose"],
            "cz_02": ["Watch the 'But how does bitcoin actually work?' YouTube video by 3Blue1Brown", "Take 26 minutes. It'll click", "Now you understand the tech behind every coin"],
            "cz_03": ["Look up the Bitcoin halving schedule", "Note the next one", "Notice the historical price pattern around halvings"],
            "cz_04": ["If you own any crypto, move it off exchanges to a wallet", "Try Coinbase Wallet, Phantom, or Rainbow", "Write your seed phrase on paper, never digitally"],
            "cz_05": ["Look up DefiLlama for current real DeFi yields", "Note: yields above 20% are usually red flags", "Compare to your HYSA. Most won't beat it"],
            "cz_06": ["Research OpenSea floor prices of 2021's top NFTs", "Compare to today's prices", "Let that be a lifelong lesson"],

            // First Job
            "fj_01": ["Look up a paycheck calculator (SmartAsset has a good one)", "Plug in your expected salary + state", "See your real take-home"],
            "fj_02": ["Practice saying 'I was hoping for closer to $X' out loud", "Research market rates on Glassdoor or Levels.fyi", "Never accept the first offer without countering"],
            "fj_03": ["Audit your current resume", "Cut anything that's not quantified or relevant", "Get it under 1 page. Every line earns its spot"],
            "fj_04": ["List every job benefit you currently have (or that you're being offered)", "Estimate the dollar value of each", "Add them to your salary, that's your real comp"],
            "fj_05": ["If you have freelance income: open a separate bank account for taxes", "Move 25-30% of every payment into it", "Hire a tax pro your first freelance year"],
            "fj_06": ["Update your LinkedIn headline and photo today", "Add 3 specific recent wins", "Connect with 5 people from your school or job"],
            "fj_07": ["Brainstorm one skill you have that someone would pay for", "List 3 platforms where you could offer it (Fiverr, Upwork, local)", "Spend 30 min setting up a profile"],

            // Real Estate
            "re_01": ["Look up home prices on Zillow in a city you'd like to live in", "Find a listing and check what similar homes sold for 10 years ago", "That's real estate appreciation, wealth-building in action"],
            "re_02": ["Find rent vs buy calculator (NYTimes has the best one)", "Plug in numbers for your city", "Notice the breakeven year: under 5 = rent; over 7 = consider buying"],
            "re_03": ["Look up the median home price in 3 cities you might live in", "Calculate 3.5% (FHA) and 20% down for each", "Now you know real housing math"],
            "re_04": ["Find a free amortization calculator online", "Run a $300k loan at 7% for 30 years", "Notice how much is interest in year 1"],
            "re_05": ["Look up the 1% rule and cap rate formulas", "Find a property on Zillow in your area", "Calculate both. Does it meet the threshold?"],
            "re_06": ["Look up VNQ (Vanguard's REIT index)", "Notice the dividend yield (usually 3-5%)", "That's real estate income with $50 instead of $50k"],

            // Insurance & Risk
            "ir_01": ["List every insurance policy you (or your family) have", "Note the deductibles and coverage limits", "Identify any gaps"],
            "ir_02": ["If you're under 26, check if you can stay on a parent's plan, often the cheapest option", "Compare premium + deductible + OOP max across 2-3 plans at healthcare.gov", "If choosing an HDHP, open an HSA and contribute the deductible amount"],
            "ir_03": ["If you rent, get a renters insurance quote today (Lemonade, State Farm)", "Should be $15-20/month", "Buy it before you need it"],
            "ir_04": ["Look up any health plan you're currently on, then check the deductible and OOP max", "Calculate worst-case yearly medical cost at those limits", "That number IS your insurance gap"],
            "ir_05": ["Get a term life quote at Policygenius for 20 years, $500k", "Note the price at your current age", "Lock it in before you have kids, since the premium will never be cheaper"],
            "ir_06": ["Check if your employer offers disability insurance", "If yes, enroll today (often a few dollars)", "If no, get a quote at Breeze or Guardian"],

            // Adulting Basics
            "ab_01": ["Find an apartment in your dream city online", "Note: 1st + last + security + broker", "Add them all up, that's the real move-in cost"],
            "ab_02": ["Open your bank account or Apple Card app", "Find every recurring charge under $20", "Cancel one you don't actively use today"],
            "ab_03": ["Pick a car you'd buy if money were no object", "Look up the same model used (2-3 years old)", "Compare prices and feel the depreciation"],
            "ab_04": ["Go to studentaid.gov and create your FSA ID, which you'll need to file FAFSA", "File FAFSA October 1 or as soon as possible, since some aid is first-come, first-served", "Compare any subsidized loan offers before considering unsubsidized, because subsidized is always the better deal"],
            "ab_05": ["List your assets (cash, investments) minus your debts", "Write the number down", "That's your net worth, track it monthly"],
            "ab_06": ["Get a real insurance quote on one specific car you'd actually buy, before you ever shop", "Run $15,000 at 9% through any auto loan calculator at 60 vs 72 months, then compare the TOTALS, not the payments", "Look up your state DMV's sales tax, title, and registration costs, which are the rest of your out-the-door number"],

            // Money Mindset
            "mm_01": ["Notice one emotional money decision you made this week", "Identify the trigger", "Write down what you'd do differently next time"],
            "mm_02": ["Pick your next 'want' purchase over $50", "Add it to a 'waiting list' note", "Buy it in 24 hours only if you still want it"],
            "mm_03": ["Notice the next 'everyone's doing this!' investment hype", "Don't act on it", "Wait 30 days and observe what happened"],
            "mm_04": ["Write down one financial goal with a number and a date", "Tape it where you'll see it daily", "Calculate what you need to do each week"],
            "mm_05": ["Set up ONE automatic transfer today (savings or investment)", "Pick an amount you won't miss, even $10", "Increase it once a quarter"],
            "mm_06": ["List your 5 closest friends", "Average their money habits", "Decide if you want to be that average, or change something"],
            "mm_07": ["Subscribe to 1 financial newsletter (Morning Brew, The Hustle)", "Read 5 minutes a day", "Compound your knowledge like your money"],
            "mm_08": ["Calculate your current savings rate (savings ÷ gross income)", "Commit to keeping it the same when you get a raise", "Bank the rest"],
            "mm_09": ["List 5 things money has already given you that you're grateful for", "Notice you have more than you remember", "Spend from abundance, not scarcity"],
            "mm_10": ["Pick the SINGLE most important money move you've learned", "Do it this week", "Tell one person what you did"],
            "mm_11": ["Count the betting and loot box ads you see in one day of sports or gaming content, since noticing the push is half the defense", "If a game you play sells loot boxes, find its disclosed drop rates and run the real odds on one banner", "Want stakes? Open the Trade tab and paper trade instead: real practice, fake consequences"],

            // Demo
            "dm_01": ["Open your banking app", "Look at one purchase you made this week", "Ask: was it worth what it cost?"],
            "dm_02": ["List the last 5 things you bought", "Mark each: NEED or WANT", "Notice the ratio"],
            "dm_03": ["Calculate 50%, 30%, 20% of your next paycheck", "Decide what category each part will fund", "Pay yourself first when it arrives"],
        ]

        if let s = steps[lessonID] { return s }

        return [
            "Write down one thing you learned today",
            "Tell one person about it",
            "Decide one specific thing you'll do differently this week"
        ]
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
        if id.contains("bc_09") { return .interestRate }      // banks compete on rate
        if id.contains("ws_11") { return .interestRate }      // bonds = rates
        if id.contains("cz_02") { return .stockMarketLine }   // BTC vs ETH price action
        if id.contains("cz_05") { return .stockMarketLine }   // the crash everyone learned from
        if id.contains("mm_02") { return .inflationErosion }  // lifestyle creep erodes like inflation
        return nil
    }

    // MARK: - Hook Facts (attention-grabbing opening per lesson)

    private static func hookFact(for lesson: Lesson, ageGroup: AgeGroup) -> String {
        let facts: [String: [AgeGroup: String]] = [
            "bc_01": [.youngTeen: "Did you know? Money hasn't always existed. People used to trade cows for grain.", .midTeen: "Fun fact: the US dollar hasn't been backed by gold since 1971.", .olderTeen: "The US dollar loses ~2-3% of its value every year to inflation."],
            "bc_02": [.youngTeen: "Most teens spend nearly everything they get on wants, without ever noticing the moment they chose to.", .midTeen: "People who decide on paper before they spend keep more of their money. The plan beats the impulse.", .olderTeen: "Unlabeled spending is autopilot spending, and autopilot consistently overpays."],
            "bc_03": [.youngTeen: "The 50/30/20 rule is used by millions of people to manage their money.", .midTeen: "People who follow a budget are 3x more likely to hit their financial goals.", .olderTeen: "Zero-based budgeting forces every dollar to justify itself. Unnecessary spending rarely survives the interview."],
            "bc_04": [.youngTeen: "60% of Americans can't cover a $1,000 emergency without borrowing.", .midTeen: "Having even $500 saved reduces financial stress significantly.", .olderTeen: "Only 44% of Americans could cover a $1,000 emergency from savings."],
            "bc_05": [.youngTeen: "High-yield savings accounts pay 400x more interest than regular bank accounts.", .midTeen: "The average big bank savings rate is 0.01%. The best HYSAs pay around 4%. Rates move with the Fed.", .olderTeen: "Keeping money in a 0.01% savings account costs you ~$400/year per $10k vs a 4% HYSA."],
            "bc_06": [.youngTeen: "Every purchase you make costs you not just money, but what else that money could have done.", .midTeen: "The average teen spends $2,300/year. Invested at 10%, that's $500k by retirement.", .olderTeen: "Opportunity cost is why Warren Buffett still clips coupons. He thinks in future value."],
            "bc_07": [.youngTeen: "Scammers take hundreds of millions of dollars from teens every year, and almost none of it comes back.", .midTeen: "People ages 18-29 lose more to fraud than seniors, because they're online more.", .olderTeen: "Crypto scams alone took $3.8 billion in 2023. Your generation is the primary target."],
            "bc_08": [.youngTeen: "People with written budgets save twice as much as those without.", .midTeen: "Most people can't tell you where a chunk of last month's money went. A budget is how you make it confess.", .olderTeen: "Zero-based budgeting assigns every dollar a job before the month begins."],
            "bc_11": [.youngTeen: "Money sent on Venmo or Cash App is like cash handed to a stranger. There is no undo button.", .midTeen: "People reported losing over $200 million to payment-app scams in a single recent year. Most of it never came back.", .olderTeen: "A credit card payment can be charged back. A P2P payment can't. That one difference powers almost every Venmo and Cash App scam."],
            "ws_01": [.youngTeen: "If you had put $100 in Apple stock in 2004, it'd be worth $17,000 today.", .midTeen: "Stocks have outperformed every other asset class over any 20-year period in history.", .olderTeen: "The S&P 500 has never had a negative 20-year return in its history."],
            "ws_02": [.youngTeen: "$553 billion worth of stocks trade on US markets every single day.", .midTeen: "The stock market recovers from every crash. It's up 10x since 2009.", .olderTeen: "High-frequency traders execute millions of orders per second, but retail investors still win with patience."],
            "ws_03": [.youngTeen: "Even Warren Buffett tells regular people to just buy an index fund.", .midTeen: "Over 15 years, 92% of actively managed funds fail to beat index funds.", .olderTeen: "A 1% expense ratio costs you 25% of your final wealth over 30 years compared to 0.04%."],
            "ws_04": [.youngTeen: "A penny doubled every day for 30 days = $5 million. That's compound interest.", .midTeen: "$1 invested at birth grows to about $80 by age 65 at 7%, with nothing added. Time does almost all the work.", .olderTeen: "Einstein called compound interest the 8th wonder of the world. Time is the only ingredient you can't buy."],
            "ws_05": [.youngTeen: "A Roth IRA is the only account where the government can NEVER tax your gains.", .midTeen: "Starting a Roth IRA at 16 vs 26 = roughly $1 million more at retirement.", .olderTeen: "The Roth IRA is the most powerful tax-advantaged account available to young earners."],
            "ws_06": [.youngTeen: "Many employers will literally give you free money. You just have to show up to the 401k.", .midTeen: "Not contributing to get your employer match is the equivalent of turning down a 100% raise.", .olderTeen: "Employer match is a guaranteed 50-100% instant return. Nothing else comes close."],
            "ws_07": [.youngTeen: "One index ETF can own pieces of 500 different companies.", .midTeen: "The difference between a 0.03% and 1% expense ratio is $100,000+ over 30 years.", .olderTeen: "ETFs have democratized institutional-quality diversification for anyone with $1."],
            "ws_08": [.youngTeen: "Trying to time the market perfectly is impossible. Even professional investors can't do it.", .midTeen: "Missing just the 10 best market days per decade cuts your returns nearly in half.", .olderTeen: "Studies show DCA beats lump-sum investing psychologically and on risk-adjusted returns."],
            "ws_09": [.youngTeen: "Risk and reward are inseparable. If something promises huge returns with zero risk, it's a scam.", .midTeen: "Your biggest asset at 16 is time. It lets you take more risk than anyone older.", .olderTeen: "Volatility is not the same as risk. For long-term investors, volatility is opportunity."],
            "ws_10": [.youngTeen: "Paper trading lets you practice investing with fake money before using real money.", .midTeen: "Most investors beat the market their first year of paper trading, then lose to it with real money. Why?", .olderTeen: "Behavioral finance: emotions are the primary reason retail investors underperform the market."],
            "tt_01": [.youngTeen: "Taxes fund every school, road, and hospital in your city.", .midTeen: "The US collects $4.4 trillion in taxes per year. About $13,000 per person.", .olderTeen: "The marginal tax rate is NOT what you pay on all your income. Most people misunderstand this."],
            "tt_02": [.youngTeen: "Getting your W-4 wrong could mean owing money to the IRS in April.", .midTeen: "For one simple job, most teens just fill in Step 1 of the W-4 and sign. The form's defaults handle the rest.", .olderTeen: "The W-4 redesign in 2020 made it more precise but confusing. Most people get it wrong."],
            "tt_03": [.youngTeen: "Your W-2 is literally the only thing you need to file your taxes.", .midTeen: "The W-2 form exists since 1944. The same core information as always.", .olderTeen: "Box 12 on your W-2 has 30+ codes. Most people have no idea what they mean."],
            "tt_04": [.youngTeen: "7.65% of every paycheck you earn goes to FICA, and you never see it.", .midTeen: "Self-employed people pay double FICA, 15.3%, because they're their own employer.", .olderTeen: "Social Security's trust fund may be depleted by 2033. Your generation may get reduced benefits."],
            "tt_05": [.youngTeen: "Filing taxes is free for most teens, and takes less than 20 minutes.", .midTeen: "Most teens who worked get a refund when they file. Free money you're leaving unclaimed.", .olderTeen: "The IRS pays you interest if you overpaid, but only if you file."],
            "tt_06": [.youngTeen: "Most teens owe zero federal income tax. The standard deduction is about $16,000 (it adjusts each year).", .midTeen: "Tax deductions can legally reduce your tax bill by thousands of dollars.", .olderTeen: "Above-the-line deductions reduce AGI, which cascades to reduce multiple other taxes."],
            "tt_07": [.youngTeen: "Some states have zero income tax. Where you live affects your paycheck.", .midTeen: "Moving from California to Texas on a $100k salary saves about $5,000 per year in state income tax.", .olderTeen: "State tax arbitrage is legal and one of the highest-ROI moves available to remote workers."],
            "tt_08": [.youngTeen: "Your first tax return is a 30-minute job, and it usually ends with the IRS sending YOU money.", .midTeen: "Most adults hire someone to do taxes that a smart teen can handle in 30 minutes.", .olderTeen: "Tax optimization is the highest guaranteed ROI you can find. Every dollar saved is a dollar earned."],
            "cc_01": [.youngTeen: "Your credit score follows you for life. Landlords, employers, and banks check it.", .midTeen: "A credit score of 750+ saves tens of thousands on loans over a lifetime.", .olderTeen: "Credit scores were invented in 1989. Before that, lending decisions were often discriminatory and arbitrary."],
            "cc_02": [.youngTeen: "One late payment can drop your credit score by 100 points overnight.", .midTeen: "Your payment history alone is worth 35% of your entire credit score.", .olderTeen: "FICO 8 vs FICO 9 vs VantageScore: different models, different results, and different lenders use different ones."],
            "cc_03": [.youngTeen: "You can start building credit before your 18th birthday. There are real options even without a parent's credit card.", .midTeen: "Starting credit at 16 vs 22 means 6 extra years of credit history, worth 10-30 points.", .olderTeen: "Length of credit history = 15% of FICO. Every month of history from a young age compounds."],
            "cc_04": [.youngTeen: "Not all debt is evil. A student loan for a high-paying career can be the best investment.", .midTeen: "A mortgage is the one debt that most financial experts agree is often 'good debt.'", .olderTeen: "The concept of 'good debt' requires ROI analysis. Borrowed money must return more than its cost."],
            "cc_05": [.youngTeen: "Credit card companies make their profit from people who only pay the minimum.", .midTeen: "$1,000 in credit card debt at 24% APR with minimum payments = 5 years and $800 in interest.", .olderTeen: "The credit card industry is a $100B/year industry. Their revenue = your mistakes."],
            "cc_06": [.youngTeen: "Payday loans charge 400%+ interest. That's not a typo.", .midTeen: "80% of payday loans are rolled over or renewed. The trap is by design.", .olderTeen: "The CFPB found payday lending disproportionately targets low-income communities and people of color."],
            "cc_07": [.youngTeen: "Identity theft affects 1 in 15 Americans every year. Teens are a prime target.", .midTeen: "Cleaning up identity theft takes an average of 200 hours and 6 months.", .olderTeen: "Child identity theft can go undetected for years. Victims don't discover it until they apply for credit."],
            "cc_10": [.youngTeen: "A co-signature isn't a recommendation. It's a legal promise to pay every dollar of someone else's loan if they don't.", .midTeen: "Lenders ask for a co-signer when their own math says the borrower is too risky. The co-signer volunteers for exactly the risk the bank refused.", .olderTeen: "A co-signed loan sits on YOUR credit report and counts in YOUR debt-to-income ratio for its entire life. It can shrink your own mortgage approval years later, even with a perfect payment record."],
            "fj_01": [.youngTeen: "Your first paycheck will be less than you expected, but knowing why makes it less shocking.", .midTeen: "Most teens are confused about taxes on their first paycheck. Today that changes.", .olderTeen: "Understanding your paycheck is the foundation of every financial decision you'll make."],
            "fj_02": [.youngTeen: "Negotiating your first salary could mean $500,000 more over a 40-year career.", .midTeen: "68% of people accept the first salary offer without negotiating.", .olderTeen: "Salary negotiation compounds. Every raise builds on your previous base. First salary matters most."],
            "fj_03": [.youngTeen: "Building a resume at 16 gives you a massive head start on everyone who waits.", .midTeen: "Employers spend an average of 7 seconds reviewing a resume.", .olderTeen: "ATS software screens most resumes before a human ever sees them. Formatting and keywords decide if yours survives."],
            "fj_04": [.youngTeen: "Benefits like health insurance can be worth more than $5,000 extra in salary.", .midTeen: "The 'total compensation' of a job is often 30-50% more than the base salary.", .olderTeen: "When comparing job offers, benefits, 401k match, equity, and PTO can swing the real value by $20k+."],
            "fj_05": [.youngTeen: "Self-employed people often earn more but pay double the taxes. There are ways around this.", .midTeen: "Freelancers earn 45% more per hour on average than employees, but lose benefits.", .olderTeen: "Self-employment tax is 15.3%, but an S-Corp election can legally reduce it by thousands."],
            "fj_06": [.youngTeen: "Every professional has a personal brand. Yours starts today.", .midTeen: "LinkedIn profiles that look professional get 40x more opportunities.", .olderTeen: "Personal brand = career insurance. When companies downsize, well-known people get kept."],
            "fj_07": [.youngTeen: "Side hustles aren't just for adults. Teens make thousands per year freelancing.", .midTeen: "Surveys put typical side-hustle income at a few hundred dollars a month. For teens that's 100% pure savings.", .olderTeen: "Side income diversification is the #1 financial risk management tool available to young professionals."],
            "fj_08": [.youngTeen: "This challenge simulates your first real job. Nail it and you're ahead of 90% of adults.", .midTeen: "Most adults were never taught workplace financial basics. You are.", .olderTeen: "Workplace negotiation, benefits optimization, and first-job tax strategy compound over decades."],
            "cz_01": [.youngTeen: "Crypto is real money that exists only on computers. No banks, no government.", .midTeen: "Bitcoin has been declared 'dead' 474 times by media. It's still here.", .olderTeen: "Blockchain consensus mechanisms solve the Byzantine Generals Problem, a 30-year-old computer science challenge."],
            "cz_02": [.youngTeen: "The blockchain is like a notebook that everyone can see and nobody can erase.", .midTeen: "Blockchain's decentralization means no single company or government controls it.", .olderTeen: "Proof of Work vs Proof of Stake: fundamentally different security and energy models."],
            "cz_03": [.youngTeen: "Bitcoin's total supply is capped at 21 million. That's why people compare it to digital gold.", .midTeen: "Only 21 million Bitcoin will ever exist. Over 19 million have already been mined.", .olderTeen: "Bitcoin halving events occur every ~4 years, reducing mining rewards and historically triggering bull cycles."],
            "cz_04": [.youngTeen: "People have lost millions of dollars in crypto. Not from hacks, but from losing their passwords.", .midTeen: "Over $100 billion in crypto has been lost to forgotten wallets and scams.", .olderTeen: "Not your keys, not your coins. Hardware wallets are the only truly secure cold storage."],
            "cz_05": [.youngTeen: "DeFi lets you earn interest on crypto without any bank in the middle.", .midTeen: "DeFi protocols generate yields through liquidity provision, lending, and staking.", .olderTeen: "DeFi TVL peaked at $180B in 2021. Smart contract risk, rug pulls, and oracle manipulation are real risks."],
            "cz_06": [.youngTeen: "Most NFTs lost 95%+ of their value after the 2021 hype. Speculation is not investing.", .midTeen: "NFTs are just receipts proving ownership. The actual content lives elsewhere.", .olderTeen: "The NFT market is largely wash trading and speculation. Real use cases exist in IP rights and gaming."],
            "cz_07": [.youngTeen: "Crypto taxes are real and the IRS tracks them. Every trade is a taxable event.", .midTeen: "Crypto is taxed as property. Every swap, sale, and use is a taxable event.", .olderTeen: "Crypto tax optimization: HIFO method, tax-loss harvesting, long-term gains treatment after 1 year."],
            "re_01": [.youngTeen: "Real estate is the #1 way middle-class Americans build wealth.", .midTeen: "The median US homeowner's net worth is 40x that of a renter.", .olderTeen: "Real estate combines appreciation, rental income, tax benefits, and leverage. Four returns in one."],
            "re_02": [.youngTeen: "Renting isn't wasting money. Sometimes it's the smartest financial move.", .midTeen: "The 'rent vs buy' calculation is more complex than 'buying is always better.'", .olderTeen: "Price-to-rent ratio above 20 means renting is often better than buying in that market."],
            "re_03": [.youngTeen: "To buy a house you need a down payment. Usually 3-20% of the price.", .midTeen: "A 20% down payment avoids PMI. An extra insurance fee that costs $100-200/month.", .olderTeen: "PMI costs 0.5-1.5% of loan annually. 80/10/10 piggyback loan or lender-paid PMI can avoid it."],
            "re_04": [.youngTeen: "Mortgage interest is one of the biggest deductions on your taxes.", .midTeen: "Understanding your mortgage means knowing where $1,000 in payments actually goes.", .olderTeen: "Amortization front-loads interest. In year 1, most of your payment is interest, not principal."],
            "re_05": [.youngTeen: "Buying a property to rent it out is how many people earn passive income.", .midTeen: "Rental properties cash-flow positive when rent exceeds mortgage + expenses.", .olderTeen: "The 1% rule: monthly rent should be ≥1% of purchase price for positive cash flow. Calculate cap rate."],
            "re_06": [.youngTeen: "You can invest in real estate without buying a building through REITs.", .midTeen: "REITs are required by law to pay out 90% of profits as dividends to shareholders.", .olderTeen: "REITs vs direct real estate: liquidity vs leverage. REITs in tax-advantaged accounts maximize after-tax return."],
            "ab_06": [.youngTeen: "A new car starts losing value the moment it leaves the lot, commonly around 20% in the first year. A 3-year-old used car is the same machine after someone else paid that bill.", .midTeen: "Insurance is the first-car shocker: teen drivers pay the highest rates of any age group, commonly thousands per year, varying by state, insurer, and the exact car. Quote it before you choose.", .olderTeen: "Dealers often make more profit on the financing and add-ons than on the car itself. 'What monthly payment are you looking for?' is their favorite tool. After this lesson it stops working on you."],
            "mm_01": [.youngTeen: "Your money mindset was mostly set by age 7, but it can absolutely be changed.", .midTeen: "People with growth money mindsets accumulate 2-3x more wealth than those with fixed mindsets.", .olderTeen: "Behavioral economics shows most money decisions run on fast, emotional 'System 1' thinking, not careful logic."],
            "mm_02": [.youngTeen: "Waiting 24 hours before buying anything over $50 can save you hundreds per year.", .midTeen: "Researchers estimate a third to half of all purchases are unplanned. Stores are engineered around that fact.", .olderTeen: "Temporal discounting, valuing future rewards less than present ones, is the root of most financial self-sabotage."],
            "mm_03": [.youngTeen: "FOMO is how most people lose money in investments. Others' excitement is your warning sign.", .midTeen: "Herd behavior in investing consistently leads to buying high and selling low.", .olderTeen: "Loss aversion is twice as powerful as equivalent gains, and knowing this changes how you invest."],
            "mm_04": [.youngTeen: "Setting a specific financial goal makes you 42% more likely to achieve it.", .midTeen: "SMART financial goals (Specific, Measurable, Achievable, Relevant, Time-bound) work because they create accountability.", .olderTeen: "Implementation intentions ('If X, then Y') dramatically outperform vague goals in behavioral research."],
            "mm_05": [.youngTeen: "Automation is the biggest secret of wealthy people. They save before they spend.", .midTeen: "Automating savings removes willpower from the equation, and willpower always runs out.", .olderTeen: "The 'pay yourself first' principle works best automated. When companies made 401k saving the default, new-hire participation jumped from about a third to nearly 90%."],
            "mm_06": [.youngTeen: "The people you spend time with influence your spending habits more than you think.", .midTeen: "People spend 25-50% more when shopping with friends than alone. Keeping up is expensive.", .olderTeen: "Your income is often the average of your 5 closest friends. Network deliberately."],
            "mm_07": [.youngTeen: "Learning about money is the highest-return investment you can make at your age.", .midTeen: "Financial literacy directly correlates with higher lifetime earnings and lower debt.", .olderTeen: "Financial education ROI is measurable: financially literate individuals retire with 25% more wealth on average."],
            "mm_11": [.youngTeen: "Loot boxes run on the same psychology as slot machines. Random rewards are the most habit-forming kind. Some countries regulate them as gambling.", .midTeen: "A 4-leg parlay of coin flips hits 1 time in 16, but betting apps pay about 13x, not 16x. That gap is the entire business model.", .olderTeen: "Every dollar through a standard -110 line costs about 4.5 cents in expected value. The sportsbook doesn't need you to lose today. The math collects on its own schedule."]
        ]

        let lessonFacts = facts[lesson.id]
        return lessonFacts?[ageGroup] ?? lessonFacts?[.midTeen] ?? "Let's learn something that will change how you think about money."
    }

    // MARK: - Visual Captions

    private static func visualCaption(for lesson: Lesson, ageGroup: AgeGroup) -> String {
        // Lesson-specific captions outrank the interactive-type defaults.
        if lesson.id == "mm_11" {
            return "Markets drift up over decades. The house edge grinds down forever. Opposite signs."
        }
        switch lesson.interactiveType {
        case .compoundInterest:
            return ageGroup == .youngTeen ? "Watch your money multiply over time" : "Compound growth vs. simple savings, where the gap grows exponentially"
        case .budgetSlider:
            return "The 50/30/20 rule, your money's blueprint"
        case .paycheck:
            return "Where does your paycheck actually go?"
        case .creditSimulator:
            return "Credit score range: 300 (poor) → 850 (exceptional)"
        case .stockTrade:
            return "Markets trend up over time, and volatility is normal"
        case .taxCalculator:
            return "How your income gets split between you and the government"
        case .debtCalculator:
            return "High-interest debt grows faster than you can pay it"
        default:
            break
        }

        if lesson.id.contains("bc_04") { return "Your safety net, months of expenses saved" }
        if lesson.id.contains("bc_02") { return "Needs vs. wants, where every dollar is a choice" }
        if lesson.id.contains("cc_04") { return "Interest rate comparison: good debt vs bad debt" }
        return "See how the numbers work"
    }

    // MARK: - Key Takeaways

    private static func keyTakeaway(for lesson: Lesson, ageGroup: AgeGroup) -> String {
        let takeaways: [String: String] = [
            "bc_01": "Money is a tool. The sooner you learn to control it, the more it works for you, not against you.",
            "bc_02": "Every time you spend money, ask: is this a need or a want? That question alone can save you thousands.",
            "bc_03": "50% needs. 30% wants. 20% savings. Three numbers that can change your entire financial life.",
            "bc_04": "Build your emergency fund first. Everything else in personal finance depends on this foundation.",
            "bc_05": "Your savings should be earning around 4% APY. Rates move with the Fed. If it's earning 0.01%, your bank is quietly stealing from you.",
            "bc_06": "Every dollar you spend today is a future dollar you gave up. Think in future value, not today's prices.",
            "bc_07": "If it sounds too good to be true, it's a scam. Always. No exceptions.",
            "bc_08": "A budget isn't a restriction. It's a plan that gives every dollar a job before you earn it.",
            "bc_11": "Treat P2P apps like cash: people you know, money in the actual balance, and never let urgency push the Send button. A stranger who needs Venmo RIGHT NOW is a script, not an emergency.",
            "ws_01": "Owning stock means owning a real piece of a real company. You're not gambling. You're becoming an owner.",
            "ws_02": "Markets are driven by fear and greed. Be greedy when others are fearful, fearful when others are greedy.",
            "ws_03": "You don't have to pick winners. Buy the whole market with an index fund and let time do the work.",
            "ws_04": "Start now. Compound interest rewards time more than money. $100 today beats $1,000 next decade.",
            "ws_05": "Open a Roth IRA as soon as you have earned income. Future you will thank you every single year.",
            "ws_06": "Never leave free money on the table. Contribute at least enough to get your full employer match. Always.",
            "ws_07": "Low-fee ETFs beat most professional fund managers. Less cost = more wealth.",
            "ws_08": "Dollar cost average into the market consistently. Time in the market beats timing the market.",
            "ws_09": "More risk = more potential reward and more potential loss. Your age determines how much risk you can handle.",
            "ws_10": "Paper trading reveals your real investment psychology. Your emotions are your biggest financial risk.",
            "tt_01": "Taxes fund society. Understanding them helps you legally pay less while contributing your fair share.",
            "tt_02": "Fill out your W-4 carefully. With one job and no dependents, Step 1 plus a signature is usually all you need. A refund beats owing money in April.",
            "tt_03": "Your W-2 is your tax blueprint. Box 1 is what you earned. Box 2 is what was already paid.",
            "tt_04": "FICA taxes 7.65% of every paycheck, automatic and non-negotiable. Plan your budget around net pay.",
            "tt_05": "Filing taxes is free, fast, and usually results in a refund for teens. Do it every year, no exceptions.",
            "tt_06": "Most teens pay zero federal income tax due to the standard deduction. But still file to get withholding back.",
            "tt_07": "Where you live affects your taxes significantly. State taxes vary from 0% to 13%+.",
            "tt_08": "File every year, file on time, and check your withholding. That routine legally keeps more of your money, forever.",
            "cc_01": "Credit is a tool, powerful for those who master it, devastating for those who don't.",
            "cc_02": "Pay on time. Keep balances low. Start early. That's literally 80% of your credit score.",
            "cc_03": "Every month you build credit history compounds. Start before 18 as an authorized user if possible.",
            "cc_04": "Good debt builds your net worth. Bad debt destroys it. Always calculate the real cost.",
            "cc_05": "Pay your credit card in FULL every single month. The minimum payment is a trap.",
            "cc_06": "Payday loans and predatory lenders are designed to keep you trapped. Use credit unions instead.",
            "cc_07": "Freeze your credit at all three bureaus. Check it free weekly at AnnualCreditReport.com.",
            "cc_10": "Co-signing makes someone else's loan fully, legally yours. Say yes only when you could absorb every payment without hardship, you have account visibility, and there's an exit plan. Otherwise point them to the authorized-user or secured-card path that builds credit without risking yours.",
            "ab_06": "Buy the total, not the payment: out-the-door price + interest + insurance + gas + repairs. A reliable used car, the shortest loan you can manage (or none), and your own pre-approval beat every trick in the showroom.",
            "fj_01": "Your take-home pay is less than your gross salary. Plan your budget around net income.",
            "fj_02": "Always negotiate. Even a $2,000 raise at 22 becomes over $100,000 by retirement through compounding.",
            "fj_03": "Your resume is your first impression. Make it clear, quantified, and tailored to the job.",
            "fj_04": "Benefits can be worth more than salary. Calculate total compensation, not just the base number.",
            "fj_05": "Track every dollar of freelance income. Quarterly estimated taxes prevent a massive April bill.",
            "fj_06": "Your professional reputation compounds like interest. Build it deliberately and protect it fiercely.",
            "fj_07": "Multiple income streams remove the risk of a single employer controlling your financial life.",
            "fj_08": "First job skills like negotiation, benefits, and taxes pay dividends every single year after.",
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
            "mm_01": "Your money mindset was learned, and can be unlearned. Financial freedom starts between your ears.",
            "mm_02": "Delay impulse purchases 24 hours. Most of the time, you won't want it anymore.",
            "mm_03": "When everyone's excited about an investment, be cautious. When everyone's selling, consider buying.",
            "mm_04": "Write down a specific financial goal with a deadline. Vague goals stay vague.",
            "mm_05": "Automate every savings goal. Remove willpower from the equation. Set it and forget it.",
            "mm_06": "Your peer group shapes your spending more than you realize. Choose financially-minded friends.",
            "mm_07": "Financial education is the highest-ROI investment available to you right now. Keep going.",
            "mm_11": "Gambling is entertainment with a negative-math engine attached. Know the real price, set a hard limit before you start, and never call it a way to make money. The house's edge never takes a day off."
        ]

        return takeaways[lesson.id] ?? "Knowledge is power. Apply what you've learned and let your money work for you."
    }

    // MARK: - Reflection Prompts (retrieval practice before the takeaway)

    static func reflectionPrompt(for lessonID: String, ageGroup: AgeGroup) -> (String, [String], Int, String) {
        if let p = reflectionPrompts[lessonID] { return p }

        // Generic fallback
        return (
            "What's the most important thing to do with the money concept you just learned?",
            ["Apply it immediately. Small habits compound", "Think about it more before acting", "Wait until I have more money"],
            0,
            "Small, consistent action beats waiting for the 'right time'. Start now, adjust as you learn."
        )
    }

    private static let reflectionPrompts: [String: (String, [String], Int, String)] = [
            "bc_01": ("You get $20. What's the smartest thing to do first?",
                      ["Spend it on what I want", "Put some aside before spending", "Ask someone else what to do"],
                      1,
                      "Putting money aside before you spend is how you stay ahead. Every time."),
            "bc_02": ("Your friend wants to split a $60 dinner. You have $80. Is dinner a need or a want?",
                      ["Need. Food is a need", "Want. Eating out is optional", "Depends on if I'm hungry"],
                      1,
                      "Eating is a need. Eating out is a want. That distinction saves thousands over a lifetime."),
            "bc_03": ("You just got paid $200. What's the smartest first move?",
                      ["Put $40 in savings before touching it", "Pay whatever bills are due", "Spend what I need, save what's left"],
                      0,
                      "Savings first. Always. If you wait until after spending, it never happens."),
            "bc_04": ("Your phone breaks. You have $0 in savings. What do you do?",
                      ["Put it on a credit card", "Borrow from a friend", "I'd have an emergency fund for this"],
                      2,
                      "Exactly. An emergency fund means a broken phone is annoying, not a crisis."),
            "bc_05": ("Where should you keep your emergency fund?",
                      ["Checking account so it's easy to access", "A high-yield savings account", "Invested in the stock market"],
                      1,
                      "HYSA: earns ~4% interest (rates move with the Fed), stays liquid. Checking earns nothing. Stocks can drop 30% when you need it most."),
            "bc_06": ("$5 coffee every day. You stop for a year. What happened to that money?",
                      ["I saved about $1,825", "Not much, it's just coffee", "About $500 max"],
                      0,
                      "$5 × 365 = $1,825. Invested at 10% for 30 years = over $31,000. That's what opportunity cost means."),
            "bc_07": ("Someone messages you: 'Double your money in 48 hours, guaranteed!' What do you do?",
                      ["Check if it sounds legit first", "Ignore. It's a scam", "Ask how much they need"],
                      1,
                      "Guaranteed returns + urgency = always a scam. No exceptions. Block and move on."),
            "bc_08": ("Zero-based budgeting means every dollar has a job. What's the job of your savings category?",
                      ["To pay for fun stuff later", "To grow and protect your future", "To cover bills that come up"],
                      1,
                      "Savings is your future self's money. Not an emergency spending pool."),
            "bc_11": ("A stranger 'accidentally' Venmos you $300 and messages: 'Please send it back, that's my rent money!' What's the right move?",
                      ["Send it back. It's the honest thing to do", "Don't touch it. Report it in the app and let support reverse it", "Send half back and wait to see what happens"],
                      1,
                      "The 'accident' is the script: that $300 came from a stolen card and will vanish when it's disputed. But money YOU send stays sent. Reporting it in-app is both the honest move and the safe one."),
            "ws_01": ("What does owning stock in Apple actually mean?",
                      ["You own a piece of Apple's physical stores", "You own a tiny fraction of the company", "You've lent Apple money"],
                      1,
                      "You're an owner, not a lender. Stocks = ownership. Bonds = lending. Big difference."),
            "ws_02": ("Markets crash. What's the historically smartest move?",
                      ["Sell everything to stop the bleeding", "Buy more. Everything's on sale", "Wait and do nothing"],
                      1,
                      "Crashes are sales. Every market crash in history has recovered. Patient buyers win."),
            "ws_03": ("92% of fund managers fail to beat the S&P 500 over 15 years. So you should…",
                      ["Pick a fund manager who's been in top 10% for 3 years", "Just buy a low-cost index fund", "Try to pick individual stocks yourself"],
                      1,
                      "Index funds + low fees + time = the strategy that beats most professionals. Simple wins."),
            "ws_04": ("You invest $100 at 7% per year. In 10 years, you have roughly…",
                      ["$170, just 7% × 10 = $70 gain", "$197, compound interest adds more each year", "$200, easy math"],
                      1,
                      "$197. Compound interest earns interest ON interest. It accelerates, and the longer you wait, the more you miss."),
            "ws_05": ("What's the biggest advantage of a Roth IRA for a 17-year-old?",
                      ["You get a tax deduction today", "All future gains are tax-free forever", "The government matches your contributions"],
                      1,
                      "Tax-free growth forever. Pay taxes now at a low teen rate, never pay taxes on those gains again."),
            "fj_01": ("You get your first paycheck. It's $300 less than you expected. What happened?",
                      ["Your employer made a mistake", "Taxes and FICA were withheld automatically", "You didn't fill out your W-4"],
                      1,
                      "Federal, state, and FICA taxes come out before you see a dollar. Budget on net pay, not gross."),
            "fj_02": ("They offer you $15/hr. You say…",
                      ["'That works for me, thanks'", "'I was thinking $17. Here's why I'm worth that'", "'Can I have a week to think about it?'"],
                      1,
                      "Negotiating your first salary could mean $500k+ more over a career. That first number is your baseline."),
            "cc_01": ("Landlords, employers, lenders. They all check your credit score. Your credit score affects…",
                      ["Just loans and credit cards", "Almost every major financial decision you'll make", "Only big purchases like cars"],
                      1,
                      "Rent, job offers, insurance, loans. Your credit score touches all of it. Build it early."),
            "cc_02": ("Your credit score drops 90 points overnight. What most likely happened?",
                      ["You checked your credit score too many times", "You missed one payment", "Your balance got too high"],
                      1,
                      "Payment history = 35% of your score. One missed payment hits harder than almost anything else."),
            "cc_05": ("Credit card charges 24% APR. You pay the minimum on $1,000. What happens?",
                      ["You pay it off in about a year", "It takes 5+ years and you pay nearly $800 extra", "Interest stops once you start paying"],
                      1,
                      "Minimum payments are designed to keep you paying forever. Full balance, every month."),
            "tt_01": ("Your town has schools, roads, and hospitals. Who pays for them?",
                      ["The government from nothing", "Taxes. Including yours once you have a job", "Donations and grants"],
                      1,
                      "Taxes fund the infrastructure around you. Understanding them helps you legally keep more of yours."),
            "tt_05": ("You worked at 15, made $4,000. Should you file taxes?",
                      ["No, teens don't have to file", "Yes. You probably get a refund", "Only if you made over $12,000"],
                      1,
                      "Most teens get money BACK when they file. That's your withholding refunded. Free money you're leaving unclaimed."),

            // Wall Street, missing lessons
            "ws_06": ("Your employer offers a 401k with 100% match up to 6%. You contribute 3%. What are you doing?",
                      ["Leaving half the free money on the table", "Smart. I don't want to lock up too much", "Getting the full benefit"],
                      0,
                      "Employer match is an instant 100% return. Always contribute enough to capture the full match. Always."),
            "ws_07": ("An ETF and a mutual fund both hold the same stocks. The ETF charges 0.03%, the mutual fund 1.2%. Over 30 years on $10,000 (assuming ~8% growth), the difference is…",
                      ["A few hundred dollars", "Almost nothing", "Over $25,000"],
                      2,
                      "Fees compound just like returns. Against you. 1.2% sounds tiny but destroys tens of thousands over a lifetime. Low-cost index ETFs win."),
            "ws_08": ("The market just dropped 20%. You invest $200 anyway. Compared to last month, you just bought…",
                      ["Less shares. Prices are lower", "The same amount of shares", "25% more shares for the same money"],
                      2,
                      "Dollar cost averaging means crashes automatically buy you more shares. You turn market fear into a buying opportunity every single time."),
            "ws_09": ("Higher potential return always means…",
                      ["Higher fees", "Higher potential loss", "More time required"],
                      1,
                      "Risk and reward are inseparable. Anyone promising high return with low risk is lying. Understanding this protects you from every investment scam."),
            "ws_10": ("You paper traded for 2 weeks and lost money. What does that actually mean?",
                      ["I'm not cut out for investing", "I learned something without losing real money. That's the point", "The market is rigged"],
                      1,
                      "Paper trading failures are tuition you didn't pay. Every mistake you make with fake money is a lesson that would've cost you real money."),

            // Tax Town, missing lessons
            "tt_02": ("Your new job gives you a W-4. What does this form actually control?",
                      ["Whether you have to file taxes in April", "How much tax gets withheld from each paycheck", "Your total tax bill for the year"],
                      1,
                      "The modern W-4 (redesigned in 2020, no more 'allowances') walks you through Steps 1-4: filing status, dependents, and any extra withholding. Get it right and your paychecks roughly match your real tax bill, with no surprise in April."),
            "tt_03": ("Box 1 on your W-2 is $28,000. Box 2 is $3,200. What does Box 2 represent?",
                      ["What you earned total", "Federal taxes already withheld from your checks", "Your state tax rate"],
                      1,
                      "Box 2 is money already taken. If your actual tax bill is less than $3,200, you get the difference back as a refund."),
            "tt_04": ("FICA takes 7.65% from your paycheck. You'll get this money back someday if you…",
                      ["File your taxes correctly", "Never. It's gone", "Reach retirement age and claim Social Security and Medicare"],
                      2,
                      "FICA funds your future. Social Security and Medicare exist partly because of what's being taken from you right now."),
            "tt_06": ("You're self-employed and spent $800 on work equipment. You can deduct this, meaning…",
                      ["You get $800 cash back", "Your taxable income drops by $800. You pay tax on $800 less", "The government pays for it"],
                      1,
                      "Deductions reduce taxable income, not taxes directly. But less taxable income = less tax owed. This is legal, smart, and used by every business."),
            "tt_07": ("You move from Texas (no state income tax) to California (up to 13.3%). Your $60k salary just got…",
                      ["The same. Federal taxes are what matter", "About $2,000 more expensive per year", "Cheaper because California has more services"],
                      1,
                      "California state income tax on a $60k single filer runs roughly $2,000 a year, money Texas never touched. State taxes change your take-home, and where you live is a tax decision. People literally move states to keep more money."),
            "tt_08": ("You forgot to report $500 of freelance income on your taxes. The IRS finds it 3 years later. You owe…",
                      ["Just the $500", "$500 plus potential penalties and interest", "Nothing. It was a mistake"],
                      1,
                      "The IRS charges penalties and interest on unpaid taxes. Report all income, especially freelance. That $500 mistake could cost $700+."),

            // Credit City, missing lessons
            "cc_03": ("You're 16 with no credit history. The fastest safe way to build credit is…",
                      ["Get a regular credit card and use it carefully", "Become an authorized user on a trusted adult's account", "Take out a small loan"],
                      1,
                      "Becoming an authorized user on a trusted person's account instantly adds their history to your report. Zero risk. No one available? A secured card at 18 is the next best path."),
            "cc_04": ("You take out a $20,000 student loan at 5% to get a degree that earns $45k/year. This is…",
                      ["Bad debt. Loans are always dangerous", "Good debt. The degree generates more than the cost", "Depends on the interest rate only"],
                      1,
                      "Good debt has a positive ROI. Bad debt funds things that lose value. A degree paying $45k on a $20k loan is math that works in your favor."),
            "cc_06": ("A payday loan charges $15 per $100 borrowed for 2 weeks. That's an APR of roughly…",
                      ["15%", "39%", "390%"],
                      2,
                      "Payday loans are the most expensive legal debt in America. $15 per 2 weeks = 390% APR. Banks refuse these customers, for good reason."),
            "cc_07": ("You get an email: 'Your account has been compromised. Click here to verify your SSN.' You should…",
                      ["Click it. Better safe than sorry", "Delete it and go directly to your bank's official site", "Reply asking for proof it's real"],
                      1,
                      "Phishing emails mimic real institutions. Legitimate companies never ask for your SSN via email. Always go directly to the official website."),
            "cc_10": ("A close friend asks you to co-sign their $15,000 car loan. The bank turned them down on their own. What's the clearest way to see the decision?",
                      ["They're a good friend who promises to pay. Your signature is mostly a formality", "The bank, with all its data, priced this loan as too risky. Co-signing means accepting the exact risk the bank refused", "Co-sign, but have them sign a private IOU to you as protection"],
                      1,
                      "The lender's 'no' was a professional risk assessment. A co-signature doesn't make the loan safer. It moves the refused risk onto you: full liability, both credit reports, your DTI. Helping them build credit fixes the real problem without staking your score on it."),

            // First Job, missing lessons
            "fj_03": ("Your gross pay is $800. After taxes you take home $640. Which number do you budget with?",
                      ["$800. Gross is what you earned", "$640. Budget on what you actually get", "Split the difference at $720"],
                      1,
                      "Budget on net, not gross. Every financial mistake made with gross pay results in a shortfall. $640 is your real number."),
            "fj_04": ("Your state raises minimum wage $2/hour. Your employer raises prices 5%. Who actually benefits?",
                      ["Workers always benefit from higher minimum wage", "It's complicated. Some workers gain, others lose hours or jobs", "Only corporations benefit"],
                      1,
                      "Minimum wage impacts are nuanced. Know your rights AND the economics. Negotiate your value instead of relying only on the minimum floor."),
            "fj_05": ("You freelance on weekends making $400/month. The most important thing to do first is…",
                      ["Spend it on growing the business", "Set 25-30% aside for self-employment taxes", "Open a separate bank account"],
                      1,
                      "Freelancers pay both employee AND employer taxes, about 15.3% self-employment tax plus income tax. Not setting this aside is how people end up owing thousands."),
            "fj_06": ("You got a job offer at $16/hr. You ask for $18. They say $17. The right move is…",
                      ["Accept immediately before they take it back", "Ask for $17.50 and a 90-day review", "Decline. They didn't meet your number"],
                      1,
                      "Counter-offers are normal and expected. $17.50 with a 90-day review gives you a path to $18+ and shows you know how to negotiate professionally."),

            // Crypto Zone
            "cz_01": ("A blockchain transaction is verified by thousands of computers worldwide. This means…",
                      ["It's faster than a bank transfer", "No single person or company can alter the record", "It costs nothing to send"],
                      1,
                      "Decentralization is the point. No middleman, no single point of failure. The tradeoff: slower, energy-intensive, irreversible. There's no undo button."),
            "cz_02": ("Bitcoin has a maximum supply of 21 million coins. Ethereum has no hard cap. This difference means…",
                      ["Ethereum is more trustworthy", "Bitcoin has built-in scarcity like gold; Ethereum's value is more utility-driven", "Bitcoin will always be worth more"],
                      1,
                      "Scarcity drives different value propositions. Bitcoin = digital gold. Ethereum = programmable money. Neither is objectively better. They serve different purposes."),
            "cz_03": ("You invest $1,000 in crypto. It drops 60% in 3 months. Has the S&P 500 ever lost more than half its value?",
                      ["Many times. It's normal", "Once. 2007-09, about -57%, and it fully recovered", "Never. Stocks don't drop that much"],
                      1,
                      "60% crypto drops are common. The S&P 500's worst drop ever was ~57% in 2007-09. It took years, and it fully recovered. Crypto can do that in weeks. Size your position with that reality in mind."),
            "cz_04": ("Luna crypto was worth $90 in April 2022. By May it was worth $0.0002. Your $10,000 became…",
                      ["$100", "$2", "About 2 cents. Basically zero"],
                      2,
                      "Crypto can go to essentially zero. Stocks in companies have assets, earnings, and legal protections. Many crypto tokens have none of that. Risk is real."),
            "cz_05": ("Someone sells you an NFT for $5,000. It's now worth $12. The most likely reason is…",
                      ["NFT markets are seasonal", "You bought at the speculative peak with no underlying utility", "You chose the wrong marketplace"],
                      1,
                      "Most NFTs had no utility. Just speculation. Price is only what someone else will pay. When enthusiasm dries up, so does the price. Buy things with real value."),
            "cz_06": ("You want to put 5% of your portfolio in crypto. The smartest approach is…",
                      ["Buy the coin with the most recent gains", "Split between Bitcoin and Ethereum, the most established assets", "Find a new altcoin before it moons"],
                      1,
                      "Chasing gains is how people buy high and sell low. BTC and ETH have the deepest liquidity, longest history, and clearest use cases. Boring wins."),

            // Real Estate
            "re_01": ("Rent is $1,200/month. A mortgage on the same home is $1,350/month. You should…",
                      ["Always buy. Building equity beats renting", "Do the full math. Insurance, taxes, maintenance add 2-4% of home value annually", "Rent. Mortgage is always more expensive"],
                      1,
                      "True homeownership cost includes property tax, insurance, HOA, and maintenance, often $400-800/month more. Sometimes renting is the smarter financial choice."),
            "re_02": ("30-year mortgage at 7% on $250,000. Over 30 years you pay roughly…",
                      ["$250,000. The loan amount", "$350,000. Some interest added", "$598,000. More than double"],
                      2,
                      "At 7%, you pay $348k in interest alone, more than the home costs. Mortgage math is shocking until you know it. Every extra payment destroys future interest."),
            "re_03": ("You have $15,000 saved for a home down payment on a $200,000 house. That's 7.5%. You'll pay PMI until…",
                      ["You've paid 36 payments", "You have 20% equity. About $40k worth", "The bank removes it automatically after 2 years"],
                      1,
                      "PMI costs 0.5-1.5% of the loan annually, hundreds of dollars/month for nothing. Get to 20% equity fast and cancel it."),
            "re_04": ("You've paid $30,000 of principal on a $250,000 home now worth $280,000. Your equity is…",
                      ["$30,000, what you've paid", "$60,000, appreciation plus payments", "$50,000, and it can be borrowed against"],
                      1,
                      "Equity = market value minus remaining mortgage. Appreciation + principal payments build it. This is why real estate is called wealth-building. The math compounds."),
            "re_05": ("Your first apartment is $1,400/month. The rule says rent should be no more than 30% of gross income. You need to earn at least…",
                      ["$2,800/month", "$4,667/month", "$3,500/month"],
                      1,
                      "$1,400 ÷ 0.30 = $4,667/month gross, or about $56k/year. If you're under that, you're housing-cost-burdened. Many people are. Plan accordingly."),
            "re_06": ("You buy a duplex. Tenant's rent covers your mortgage. You call this…",
                      ["A risky bet", "House hacking. Living for free while building equity", "A conflict of interest"],
                      1,
                      "House hacking is one of the most powerful wealth tools for young people. Tenant pays your mortgage. You build equity. Your housing costs drop to near zero."),

            // Money Mindset
            "mm_01": ("You get $500. Research shows you'll feel the loss of $500 far more than the joy of gaining $500. This is called…",
                      ["FOMO", "Loss aversion", "Opportunity cost"],
                      1,
                      "Loss aversion is wired into your brain. It causes panic-selling, keeping losing investments, and avoiding smart risks. Knowing it exists is how you override it."),
            "mm_02": ("You earn $30k and save 20%. You get a raise to $60k. Your savings should be…",
                      ["Still $6k. You earned the upgrade", "$12k minimum. Match the percentage", "As much as possible. You're rich now"],
                      1,
                      "Lifestyle inflation is the biggest wealth killer. People double income and save the same dollar amount. Keep the savings rate, not just the dollar amount."),
            "mm_03": ("Study shows kids who ate 1 marshmallow now vs 2 later were more financially successful at 40. Why?",
                      ["Marshmallows are a brain food", "Delayed gratification is the core skill behind saving, investing, and long-term thinking", "They had more self-control genes"],
                      1,
                      "Every financial skill, saving, investing, not taking on bad debt, requires choosing future you over present you. That muscle can be trained."),
            "mm_04": ("'I want to be rich' is a wish. A financial goal is…",
                      ["'I want $1M by 40'", "'Save $500/month, starting today, reaching $250k in 25 years at 7%'", "'Cut spending and invest more'"],
                      1,
                      "Specific + measurable + time-bound = real goal. Vague goals produce vague results. Numbers create accountability. Your money follows your specificity."),
            "mm_05": ("Scarcity mindset says 'I can't afford that.' Abundance mindset says…",
                      ["'Money grows on trees'", "'How can I afford that?', then finds a way", "'Others have more than me'"],
                      1,
                      "The question 'how can I afford this?' activates problem-solving. 'I can't afford it' shuts it down. Same words, opposite financial trajectories."),
            "mm_06": ("Knowing all of this is step zero. What actually changes your financial life?",
                      ["Keep learning. There's always more to know", "Open a Roth IRA, automate savings, and start now", "Share what you know. Teach others"],
                      1,
                      "Knowledge without action is entertainment. The real win is doing one thing today: open that account, start that budget, make that first investment. You're ready."),
            "mm_11": ("Your 4-leg parlay is four coin flips. The app pays about 13x your stake if all four hit. What's the true chance, and the fair payout?",
                      ["About 1 in 4, each leg only halves it a little", "1 in 16, so a fair payout would be 16x and the app keeps the gap", "1 in 8, so 13x is actually better than fair"],
                      1,
                      "½ × ½ × ½ × ½ = 1/16. A fair payout on a 1-in-16 shot is 16x. The app pays about 13x and keeps the difference. Every leg you add widens that gap, which is exactly why the app keeps suggesting one more leg."),

            // Adulting Basics
            "ab_06": ("At the dealership, the salesperson opens with: 'What monthly payment are you looking for?' What's the savvy move?",
                      ["Name a payment a little below what you can afford. Leave negotiating room", "Don't negotiate the payment. Ask for the out-the-door price in writing, with your own pre-approval ready", "Give your honest number. Transparency gets the best deals"],
                      1,
                      "Any payment target can be 'hit' by stretching the loan term and packing in add-ons while the true cost climbs. The out-the-door price in writing plus your own bank or credit-union pre-approval removes both levers at once."),

            // Demo world
            "dm_01": ("You hand a cashier $10. They give you change. Money just acted as…",
                      ["A store of value", "A medium of exchange", "A unit of account"],
                      1,
                      "That transaction required a shared belief that the $10 had value. Medium of exchange is money's most basic job, and it only works because everyone agrees."),
            "dm_02": ("You're hungry but also want new headphones. You have $30. Food is a…",
                      ["Want. You could wait", "Need. Survival comes first", "Depends on how hungry you are"],
                      1,
                      "Needs keep you alive and functional. Wants improve life but aren't essential. The second you can tell the difference, you've got more power over your money."),
            "dm_03": ("You get $400/month from a part-time job. Using 50/30/20, how much goes to savings?",
                      ["$40", "$80", "$120"],
                      1,
                      "20% of $400 = $80/month = $960/year. Start that habit now at $400/month and it'll feel natural at $4,000/month."),
        ]

    // MARK: - Reflection Per-Option Explanations (per-distractor feedback)
    //
    // `DynamicSlide.reflection` carries a single generic `reaction` string, so the
    // enum case (and every renderer that pattern-matches it) stays untouched. These
    // arrays add targeted feedback per option, index-aligned with the reflection's
    // options, correct index included, matching the quality bar of LessonQuizBank's
    // `optionExplanations`. A renderer opts in by calling one of the lookups below
    // (by lesson ID, or by the question text the slide already carries). Both return
    // nil for AI-personalized reflections and the generic fallback; callers should
    // then fall back to the existing `reaction` string, exactly as today.

    /// Per-option explanations for a lesson's reflection prompt, index-aligned with
    /// the options returned by `reflectionPrompt(for:ageGroup:)`. Nil if unknown.
    static func reflectionOptionExplanations(for lessonID: String) -> [String]? {
        reflectionOptionExplanationsByLesson[lessonID]
    }

    /// Same lookup keyed by the reflection question text, the only identifier the
    /// `.reflection` slide itself carries. Nil for AI-generated/fallback questions.
    static func reflectionOptionExplanations(forQuestion question: String) -> [String]? {
        guard let id = lessonIDByReflectionQuestion[question] else { return nil }
        return reflectionOptionExplanationsByLesson[id]
    }

    private static let lessonIDByReflectionQuestion: [String: String] = {
        var map: [String: String] = [:]
        for (id, prompt) in reflectionPrompts { map[prompt.0] = id }
        return map
    }()

    private static let reflectionOptionExplanationsByLesson: [String: [String]] = [
        "bc_01": [
            "Spending first feels natural because the money is right there. But 'save what's left' always becomes 'save nothing.' Spending is what happens AFTER you pay yourself.",
            "Exactly. Putting money aside before you spend is how you stay ahead. Every time.",
            "Other people can advise, but outsourcing the decision means you never build the muscle. The habit you're training is deciding FIRST what the money is for."
        ],
        "bc_02": [
            "Eating is the need. Eating OUT is the upgrade. Calling the whole $60 dinner a 'need' is exactly how wants sneak into the needs budget.",
            "Right. Eating is a need, eating out is a want. That one distinction saves thousands over a lifetime.",
            "Hunger decides that you eat, not WHERE you eat. 'Depends how I feel' is the loophole that lets every want reclassify itself as a need."
        ],
        "bc_03": [
            "Right. Savings first, always. If you wait until after spending, it never happens.",
            "Bills matter, but bills get paid either way. Savings is the category that silently dies when it goes last. Pay yourself first, then bills, then the rest.",
            "'Save what's left' is the most common plan in America, and it produces $0 saved. There's never anything left. Flip the order."
        ],
        "bc_04": [
            "The credit card turns a $500 phone into $700+ once interest starts. A broken phone becomes a months-long debt. That's the spiral an emergency fund exists to prevent.",
            "Borrowing from friends puts your relationships on the line for your phone, and it still leaves you with no plan for the NEXT emergency.",
            "Exactly. An emergency fund means a broken phone is annoying, not a crisis."
        ],
        "bc_05": [
            "Checking is too easy to access. Emergency money sitting next to spending money becomes spending money. It also earns nothing while it waits.",
            "Right. A HYSA earns real interest (rates move with the Fed), stays liquid, and keeps the money one deliberate step away from impulse spending.",
            "Stocks can drop 30% the same week your car breaks down. The market doesn't care about your timing. Emergency money must be boring on purpose."
        ],
        "bc_06": [
            "Right. $5 × 365 = $1,825. Invested, that one habit is worth over $31,000 in 30 years. That's opportunity cost.",
            "'Just coffee' is exactly how $1,825 a year disappears. Small daily amounts are invisible one at a time and enormous in total.",
            "$500 is the guess your brain makes because each purchase feels tiny. Run the actual math: $5 × 365 days = $1,825. Daily habits multiply by 365."
        ],
        "bc_07": [
            "'Checking if it's legit' is the opening the script needs. There is nothing to check. Guaranteed + huge returns + urgency is the complete anatomy of a scam.",
            "Right. Guaranteed returns plus urgency equals scam, always. Block and move on. No exceptions, no curiosity.",
            "Asking questions feels safe but it tells the scammer you're engaging, and engagement is the product. The only winning move is not playing."
        ],
        "bc_08": [
            "If savings is just 'fun stuff later,' it's a wants category wearing a costume, and it'll get raided like one. Savings has a more serious job.",
            "Right. Savings' job is your future: growth and protection. Fun money and bill money get their own categories.",
            "Bills that 'come up' are exactly what the bills categories and emergency fund cover. If savings doubles as a bill pool, it never grows."
        ],
        "bc_11": [
            "Honest instinct, wrong move. That $300 came from a stolen card. When the real owner disputes it, the $300 vanishes from your account, but the money YOU sent stays sent. You'd be out $300 for being nice.",
            "Right. Report it in the app and let support reverse it. That's both the honest move and the only one that doesn't cost you $300 when the stolen-card payment gets clawed back.",
            "Half measures don't help. ANY money you send is your real money leaving forever, while their stolen-card payment gets reversed in full. There's no version of sending that ends well."
        ],
        "ws_01": [
            "Apple's stores belong to the corporation, not to individual shareholders. Your share is a claim on the whole company's value and profits, not a slice of real estate.",
            "Right. You own a tiny fraction of the company itself. Owner, not lender.",
            "Lending is what BONDS are. Stock makes you an owner who shares the upside; a bond makes you a creditor collecting interest. Different game entirely."
        ],
        "ws_02": [
            "Selling during a crash converts a temporary drop into a permanent loss. It's the single most expensive panic in investing. Every US crash has eventually recovered; sellers just weren't there for it.",
            "Right. Crashes are sales. Every market crash in history has recovered, and patient buyers got paid for showing up when it was scary.",
            "Doing nothing beats panic-selling, but it leaves the discount on the table. If your timeline is long, fear in the market is opportunity for you."
        ],
        "ws_03": [
            "Past top-10% performance doesn't persist. This year's hot manager is usually next year's average one. Chasing winners is how you end up paying high fees for coin-flip results.",
            "Right. A low-cost index fund beats 92% of the professionals over 15 years. Simple wins.",
            "If 92% of full-time professionals with research teams can't beat the index, the odds you will from your phone are worse. Buy the index and spend your energy elsewhere."
        ],
        "ws_04": [
            "$170 is simple-interest thinking. 7% × 10 years on the original $100 only. Compound interest earns interest ON the interest, which pushes it to $197.",
            "Right. $197. Each year's interest joins the principal and starts earning too. The snowball accelerates the longer it rolls.",
            "$200 rounds the right way but skips the mechanism. It's $197, and the reason it beats $170 is that interest earns interest. That gap becomes enormous over decades."
        ],
        "ws_05": [
            "The deduction-today perk belongs to TRADITIONAL accounts. A Roth flips it: no break now, but a much bigger prize later, especially when your tax rate is teen-low.",
            "Right. All future gains tax-free, forever. Pay tax now at the lowest rate you'll ever have, never pay tax on the growth again.",
            "No government match exists. You're thinking of an EMPLOYER 401k match. The Roth's superpower is decades of tax-free growth."
        ],
        "ws_06": [
            "Right. Contributing 3% against a 6% match leaves half the free money unclaimed. Match money is an instant 100% return; capture all of it, always.",
            "It's not 'locked up' in any way that justifies refusing free money. A 100% instant return beats every other use of those dollars, period.",
            "Full benefit requires contributing the full 6%. The match only doubles what YOU put in. At 3%, you're collecting half of what's offered."
        ],
        "ws_07": [
            "A few hundred dollars is the flat-math guess. But fees don't subtract once, they compound against you every single year for 30 years.",
            "'Almost nothing' is exactly what the fund industry wants 1.2% to sound like. On a growth rate, 1.2% per year is devastating.",
            "Right. Over $25,000 on a single $10,000 investment. Fees compound just like returns, only against you. Low-cost index ETFs win."
        ],
        "ws_08": [
            "Backwards. Lower prices mean your $200 buys MORE shares, not fewer. The dollar amount is fixed; the share count floats.",
            "The same dollars at lower prices must buy more shares. That's the arithmetic that makes consistent investing quietly powerful in down markets.",
            "Right. A 20% drop means roughly 25% more shares for the same $200. Dollar cost averaging turns market fear into an automatic bulk discount."
        ],
        "ws_09": [
            "Fees and risk are separate dials. Plenty of high-risk assets are cheap to buy, and plenty of low-risk funds charge too much. The law is risk ↔ reward.",
            "Right. Higher potential return always rides with higher potential loss. Anyone selling high return with no risk is lying to you.",
            "Time can MANAGE risk, but it isn't the price of return. The price is the chance of losing money. That tradeoff is the one rule no investment escapes."
        ],
        "ws_10": [
            "Two weeks of paper losses says nothing about your ceiling. Every investor's first trades are bad. The difference is yours were free.",
            "Right. You just learned real lessons at zero cost. That's the entire point of paper trading.",
            "'Rigged' is what losses feel like before you understand them. Study WHY the trades lost. That autopsy is the value you just earned for free."
        ],
        "tt_01": [
            "Governments have no money of their own. Every road and school is funded by someone's taxes. 'From nothing' is just not seeing where it comes from.",
            "Right. Taxes fund the infrastructure around you, and once you earn, yours join in. Understanding the system is how you legally keep more of your share.",
            "Donations and grants are a rounding error next to tax revenue. Schools, roads, and hospitals run on taxes, including, soon, yours."
        ],
        "tt_02": [
            "Whether you must file is decided by income rules, not the W-4. This form's whole job happens during the year, on each paycheck.",
            "Right. The W-4 controls how much tax is withheld from each check. Set it right and April holds no surprises.",
            "Your total tax bill is set by tax law and your income. The W-4 only controls how much gets PREPAID along the way. Mismatch the two and you owe or overpaid."
        ],
        "tt_03": [
            "Total earnings is Box 1's job. Box 2 is the tax already taken out of those earnings before you ever saw them.",
            "Right. Box 2 is federal tax already withheld. If your real tax bill comes in under $3,200, the difference comes back as your refund.",
            "State tax has its own boxes further down the form (15-17). Box 2 is strictly FEDERAL tax already paid in."
        ],
        "tt_04": [
            "Filing correctly gets back overpaid INCOME tax. FICA is a separate, non-refundable lane. No filing trick returns it.",
            "Not never, but not as a refund either. FICA comes back as Social Security checks and Medicare coverage when you retire.",
            "Right. FICA funds Social Security and Medicare, and you collect at retirement age. It's a forced contribution to future-you, not a tax refund."
        ],
        "tt_05": [
            "'Teens don't file' confuses not being REQUIRED with not benefiting. If tax was withheld from your checks, filing is how you get it back.",
            "Right. File and you'll probably get your withholding refunded. That's your money sitting at the IRS until you ask.",
            "The $12,000-ish threshold is about when filing becomes mandatory. Below it you can still file voluntarily, and that's exactly how you claim your refund."
        ],
        "tt_06": [
            "Cash back would make it a rebate. A deduction is quieter: it shrinks the income the IRS is allowed to tax.",
            "Right. Your taxable income drops by $800, so you pay tax on $800 less. The saving equals $800 times your tax rate.",
            "The government never pays for your equipment. It just agrees not to tax the money you spent on it. You still bore most of the cost."
        ],
        "tt_07": [
            "Federal taxes follow you to any state, but the STATE layer is brand new the day you move. California adds a real bill that Texas never sent.",
            "Right. Roughly $2,000 a year on a $60k salary, because California's graduated brackets work out to an effective ~3% there. Where you live is a tax decision.",
            "More services don't make your paycheck bigger. They're funded BY the new state tax you'll now pay. The take-home math got worse, not better."
        ],
        "tt_08": [
            "The $500 was income you owed tax on, and three years of penalties and interest have been quietly accruing on top of that tax.",
            "Right. Unpaid tax plus failure penalties plus interest. A $500 omission can balloon past $700. Report everything, especially freelance income.",
            "'It was a mistake' isn't a defense the IRS recognizes. Penalties apply automatically. Honest bookkeeping is cheaper than honest apologies."
        ],
        "cc_01": [
            "Loans and cards are just the obvious part. Landlords, insurers, some employers, and phone carriers all peek at your credit too.",
            "Right. Your credit score touches almost every major financial decision: rent, jobs, insurance, loans. Build it early, guard it always.",
            "Big purchases are where the DOLLARS are biggest, but the score's reach is wider. It can decide whether you even get the apartment or the job."
        ],
        "cc_02": [
            "Checking your own score is a soft pull. It has zero effect, no matter how often you look. That myth keeps people from monitoring their own credit.",
            "Right. One missed payment. Payment history is 35% of your score, and a single miss hits harder than almost anything else.",
            "High balances hurt, but gradually and recoverably. The overnight 90-point cliff is the signature of a missed payment hitting your history."
        ],
        "cc_03": [
            "Regular credit cards aren't issued to 16-year-olds. Under 18 you can't legally hold the contract. The under-18 door is authorized user status.",
            "Right. Authorized user on a trusted adult's account adds their history to your report instantly, with zero risk to you. No one available? Secured card at 18.",
            "A loan means paying real interest just to manufacture history, and lenders barely offer them to minors anyway. There's a free path: authorized user."
        ],
        "cc_04": [
            "'Loans are always dangerous' ignores the math. This one buys an income stream worth many times its cost. Blanket fear of debt is as expensive as blanket comfort with it.",
            "Right. A $20k loan that unlocks a $45k/year income is positive-ROI debt. The degree out-earns the debt many times over.",
            "Rate matters, but it's only half the equation. A 5% loan for something worthless is still bad debt. ROI = what the borrowed money EARNS versus what it costs."
        ],
        "cc_05": [
            "A year is what most people assume. The minimum is engineered to stretch far longer. At 24% APR, minimums mostly service interest, barely touching the balance.",
            "Right. 5+ years and nearly $800 in interest on a $1,000 balance. Minimum payments are a product designed to keep you paying.",
            "Interest never pauses for partial payments. It accrues on whatever balance remains, every single day. Only paying in FULL stops the meter."
        ],
        "cc_06": [
            "15% is the fee per TWO WEEKS, not per year. That's the trick of how it's advertised. Annualize it and the number explodes.",
            "39% would be a brutal credit card. Payday lending is ten times worse. The fee repeats every two weeks: $15 × 26 cycles.",
            "Right. $15 per $100 every 2 weeks × 26 cycles = 390% APR. The most expensive legal debt in America, by design."
        ],
        "cc_07": [
            "'Better safe than sorry' is exactly the instinct the email is engineered to trigger. Clicking is the unsafe move. Real institutions never collect SSNs by email link.",
            "Right. Delete it and navigate to your bank's site yourself. If something's genuinely wrong, it'll be waiting in your real account.",
            "Replying confirms your address is live and you're willing to engage. You've just promoted yourself on the scammer's list. Don't ask phishers for ID."
        ],
        "cc_10": [
            "A promise between friends has zero legal weight against the loan contract you'd be signing, and if promises were enough, the bank wouldn't have demanded a second debtor. 'Formality' is exactly what a co-signature isn't.",
            "Right. The bank ran the numbers and declined the risk; your signature accepts it instead. Full liability, both credit reports, and your DTI carry that loan until it's gone.",
            "A private IOU can't outrank the lender's contract. If your friend can't pay the BANK, the same empty wallet can't pay your IOU either. Protection that only works when it isn't needed isn't protection."
        ],
        "fj_01": [
            "It feels like an error the first time, but the math is universal. Every paycheck in America arrives pre-shrunk. Your employer didn't shortchange you.",
            "Right. Federal, state, and FICA taxes come out before you see a dollar. Budget on net pay, not gross.",
            "A missing W-4 changes HOW MUCH gets withheld, not whether. Withholding happens regardless. The $300 gap is taxes doing what taxes do."
        ],
        "fj_02": [
            "Instant acceptance locks in the floor, and every future raise compounds on that floor. Gratitude and negotiation aren't opposites.",
            "Right. A number plus a reason is professional, expected, and the worst case is they say no. That first number is your baseline for years.",
            "Stalling without a counter just delays the same decision. The week changes nothing. Come back with a number and a reason; that's the move that pays."
        ],
        "fj_03": [
            "$800 is what you earned on paper. But rent doesn't accept paper. Budgeting on gross is planning to spend money that was never coming.",
            "Right. $640 is your real number. Budget on what lands in the account, never on what the offer letter said.",
            "Splitting the difference is budgeting with $80 of imaginary money. Comfortably wrong is still wrong. The bank balance says $640."
        ],
        "fj_04": [
            "'Always benefit' skips the tradeoffs. Some workers get the raise, others lose hours, shifts, or openings. Real economics rarely moves in one direction.",
            "Right. It's genuinely complicated: some gain, some lose hours or jobs. Know your rights AND the economics, and negotiate your own value above the floor.",
            "'Only corporations win' is the mirror-image oversimplification. Plenty of workers do see bigger checks. The honest answer is: it's mixed."
        ],
        "fj_05": [
            "Reinvesting feels productive, but growing a business on the IRS's 25-30% is borrowing from the one creditor that always collects, with penalties.",
            "Right. Set aside 25-30% first. Self-employment tax (15.3%) plus income tax hits freelance dollars harder than W-2 dollars, and no employer is withholding for you.",
            "A separate account is a great SECOND move, but the account only helps if the tax money actually goes into it. The percentage comes first."
        ],
        "fj_06": [
            "Counter-offers don't get 'taken back'. Negotiation is expected, and $17 on the table means they want you. Panic-accepting leaves the last dollars unclaimed.",
            "Right. $17.50 plus a 90-day review accepts their momentum and builds a path to $18+. That's negotiating like a professional.",
            "Walking over fifty cents an hour mistakes stubbornness for leverage. They moved $1 toward you, which is negotiation working. Meet it."
        ],
        "cz_01": [
            "Speed isn't the point. Many blockchains are SLOWER than bank rails. The thousands of computers exist for trustlessness, not quickness.",
            "Right. Decentralization means no single person, company, or government can rewrite the record. That's the entire innovation.",
            "Free isn't it either. Verification costs real energy and fees, sometimes painful ones. What you're buying is a record nobody can alter."
        ],
        "cz_02": [
            "No cap doesn't mean untrustworthy. Ethereum's rules are public and enforced by code, just DIFFERENT rules tuned for utility over scarcity.",
            "Right. Bitcoin sells scarcity like digital gold; Ethereum sells programmability. Different designs for different jobs, not better and worse.",
            "'Always worth more' confuses today's price chart with a law of nature. Markets reprice constantly. The cap guarantees scarcity, not rank."
        ],
        "cz_03": [
            "'Many times' would make a 60% crypto drop feel routine for stocks too. It isn't. The S&P has crossed −50% only once, and crypto does it in months.",
            "Right. Once: 2007-09, about −57%, and it took years to recover. Crypto routinely does that in weeks. Size your position accordingly.",
            "'Never' underestimates stocks' bad days. 2007-09 took the S&P down ~57%. Rare for stocks; routine for crypto. That gap is the lesson."
        ],
        "cz_04": [
            "$100 would be a 99% loss. Luna fell further than that. $90 → $0.0002 wipes out 99.999...% of the value.",
            "$2 still overestimates it by 100x. Run the division: $10,000 × ($0.0002 ÷ $90) lands at about two CENTS.",
            "Right. About 2 cents. Crypto tokens can go to effectively zero because, unlike companies, many have no assets, earnings, or legal claims underneath."
        ],
        "cz_05": [
            "'Seasonal' implies the price comes back. Speculative collapses aren't seasons. Nothing under the price was holding it up.",
            "Right. You bought at the speculative peak of an asset with no underlying utility. Price was only ever what the next buyer would pay, and the next buyer left.",
            "The marketplace just hosts the listing. No venue can protect a $5,000 price for something with $12 of demand. The problem was the asset, not the store."
        ],
        "cz_06": [
            "Buying the coin with the biggest recent gains is momentum-chasing, historically the script for buying high and selling low.",
            "Right. Bitcoin and Ethereum carry the deepest liquidity, longest track records, and clearest use cases. For a 5% slice, boring is correct.",
            "Hunting the 'next moonshot' altcoin is lottery logic. Most go to zero, and the ones that don't are impossible to identify in advance. That's gambling wearing an investing costume."
        ],
        "re_01": [
            "'Always buy' ignores the iceberg under the mortgage: taxes, insurance, maintenance, closing costs. Equity isn't free; it comes with a second invoice.",
            "Right. Run the FULL math. Ownership adds 2-4% of home value per year in taxes, insurance, and maintenance. Sometimes renting genuinely wins.",
            "The sticker comparison misleads both directions. The $150 gap isn't the real cost difference, and 'mortgage always costs more' is as lazy as 'always buy.'"
        ],
        "re_02": [
            "$250,000 is just the principal. It ignores the entire cost of borrowing for 30 years, which at 7% is bigger than the loan itself.",
            "'Some interest' is the right instinct at the wrong scale. At 7% over 30 years, the interest isn't a tip, it's a second house.",
            "Right. About $598,000 total: $250k borrowed plus ~$348k of interest. More than double. That's why extra principal payments hit so hard."
        ],
        "re_03": [
            "PMI removal isn't a payment-count milestone. It's an EQUITY milestone. 36 payments may or may not get you there.",
            "Right. PMI drops when you reach 20% equity, about $40k on this house. Until then you're paying hundreds a month for insurance that protects the LENDER.",
            "Nothing automatic happens at 2 years. Automatic termination comes at 22% equity by law, and you can request removal at 20%. Equity is the trigger, not time."
        ],
        "re_04": [
            "$30,000 counts only your payments and ignores the market doing its own work. The house gained $30k of value on top.",
            "Right. Equity = market value minus what you still owe. $30k of principal paid plus $30k of appreciation = $60,000 working for you.",
            "$50,000 splits the difference instead of adding. Both forces build equity fully: principal paydown AND appreciation. (And yes, equity can be borrowed against, carefully.)"
        ],
        "re_05": [
            "$2,800 doubles the rent but misreads the rule. 30% means rent ÷ 0.30, not rent × 2. You'd be at 50% of income: cost-burdened.",
            "Right. $1,400 ÷ 0.30 = $4,667/month gross, about $56k/year. Below that, the apartment is eating too much of your life.",
            "$3,500 puts rent at 40% of income, past the warning line. The rule's arithmetic is rent divided by 0.30, and it exists for a reason."
        ],
        "re_06": [
            "There's risk in any leverage, but 'risky bet' misses that a tenant is paying down your mortgage. This is one of the most proven wealth plays for young buyers.",
            "Right. House hacking: tenants cover the mortgage while you build equity and live nearly free. Few moves compound faster at a young age.",
            "No conflict. Being an owner-occupant landlord is legal and common (FHA loans even favor it). The interests align: you maintain the property you live in."
        ],
        "ab_06": [
            "Lowballing the payment still plays their game. Any number you name can be 'hit' with a longer term and packed add-ons while the real total grows. The payment conversation itself is the trap.",
            "Right. The out-the-door price in writing kills the payment shell game, and pre-approval forces their financing to beat a real competing offer. Two moves, both levers gone.",
            "Honesty isn't the problem. The FRAME is. A truthful payment number still lets them stretch the term and pack add-ons to meet it. Be honest about the out-the-door price you'll pay instead."
        ],
        "mm_01": [
            "FOMO is fear of missing a GAIN everyone else is getting. This is about the asymmetric sting of losses. Related wiring, different bug.",
            "Right. Loss aversion: losses hurt roughly twice as much as equal gains feel good. It drives panic-selling and holding losers too long. Naming it is how you outvote it.",
            "Opportunity cost is what the money COULD have done elsewhere. A reasoning tool, not a feeling. The gut-punch asymmetry described here is loss aversion."
        ],
        "mm_02": [
            "Keeping the same $6k while income doubles means your savings RATE just got cut in half. Lifestyle quietly absorbed the raise. That's the trap working as designed.",
            "Right. Match the percentage: $12k minimum at $60k. Lock the rate before the lifestyle locks in, and every raise makes you richer instead of just busier.",
            "'Save everything, I'm rich now' burns out in a month. Unsustainable extremes collapse back to old habits. The durable move is holding the percentage."
        ],
        "mm_03": [
            "Marshmallows were just the prop. Any treat works. The experiment measured what kids would DO for a bigger reward later.",
            "Right. Delayed gratification is the muscle under every financial skill: saving, investing, refusing bad debt, and it trains like any muscle.",
            "Calling it genes makes it fate, and the research points the other way: the skill responds to strategy and practice. Trainable beats inherited."
        ],
        "mm_04": [
            "'$1M by 40' has a number and a date but no engine. HOW does it happen? A goal without a mechanism is still mostly a wish.",
            "Right. Amount, cadence, start date, destination, timeline. A goal with a mechanism executes itself; the specificity IS the plan.",
            "'Cut spending and invest more' is a direction, not a destination. Nothing to measure, no date to miss. Vague in, vague out."
        ],
        "mm_05": [
            "'Money grows on trees' is just denial with better branding. Abundance thinking isn't pretending resources are infinite.",
            "Right. 'How can I afford it?' opens a problem to solve: earn more, save longer, restructure. The question activates the machinery that 'I can't' shuts off.",
            "'Others have more than me' is comparison, and comparison is scarcity's favorite costume. It produces envy, not plans."
        ],
        "mm_06": [
            "More learning is the most comfortable way to avoid acting. At some point another video is procrastination with a clear conscience.",
            "Right. Open the account, automate the transfer, start now. Action converts everything you've learned into actual money.",
            "Teaching others is generous and it reinforces YOUR knowledge, but explaining compound interest doesn't compound anything. Your accounts need you first."
        ],
        "mm_11": [
            "1 in 4 is the chance of hitting just TWO coin flips (½ × ½). Four legs multiply twice more, down to 1/16. Parlays always feel closer than they are, and that feeling is the product.",
            "Right. ½ taken four times is 1/16, so fair pay is 16x. At about 13x, the missing chunk is the house edge, and it compounds with every leg you add.",
            "1 in 8 is three coin flips (½ × ½ × ½). The fourth leg halves it again to 1/16, and at true 16-to-1 odds, a 13x payout is well under fair, not above it."
        ],
        "dm_01": [
            "Store of value is money sitting still, holding its worth for later. This money moved, doing a job right now.",
            "Right. Medium of exchange: money's most basic job, and it only works because everyone agrees the paper has value.",
            "Unit of account is money as a measuring stick, pricing the item at $10 in the first place. The HANDOVER is exchange."
        ],
        "dm_02": [
            "Hunger doesn't wait. Food is the definition of a need. Calling it a want is the kind of reclassification that breaks budgets from the other direction.",
            "Right. Needs keep you alive and functional, and food tops the list. Headphones will still exist next month.",
            "'Depends how hungry' negotiates with biology. The NEED is eating. What's negotiable is how fancy the eating gets."
        ],
        "dm_03": [
            "$40 is 10%, half the rule's savings slice. The 20 in 50/30/20 means a full 20% goes to future-you.",
            "Right. 20% of $400 is $80 a month, $960 a year. Build the habit at this size and it scales automatically with your income.",
            "$120 is 30%. That's the WANTS slice of the rule. Generous, but savings' share is 20%: $80."
        ],
    ]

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
        case .quickPractice: return "Try It Yourself"
        }
    }
}
