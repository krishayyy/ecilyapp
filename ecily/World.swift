    //
    //  World.swift
    //  ecily
    //
    //  Created by Krishay on 4/29/26.
    //


    import SwiftUI

    // MARK: - Year-Sensitive Financial Figures
    /// Single source of truth for dollar figures that change annually (IRS limits, etc.).
    /// Update these once a year when the IRS publishes new numbers — lesson copy that
    /// quotes a hard figure interpolates from here. All other lesson text is written
    /// year-agnostic on purpose ("check IRS.gov for this year's number").
    enum FinancialFacts {
        /// Annual IRA contribution limit, under age 50 (2026). Verify at IRS.gov each fall.
        static let iraLimit = "$7,500"
        /// Annual 401(k) employee contribution limit, under age 50 (2026). Verify at IRS.gov.
        static let limit401k = "$24,500"
        /// Standard deduction for a single filer (2026). Verify at IRS.gov.
        static let standardDeductionSingle = "$16,100"
        /// Federal minimum wage — unchanged since 2009.
        static let federalMinimumWage = "$7.25"
    }

    // MARK: - World Model
    struct World: Identifiable {
        let id: String
        let name: String
        let subtitle: String
        let accentColor: Color
        let backgroundColor: Color
        let secondaryColor: Color
        let lessons: [Lesson]
        let unlockLevel: Int
        let sceneType: WorldSceneType
        
        var totalLessons: Int { lessons.count }
        var totalXP: Int { lessons.reduce(0) { $0 + $1.xpReward } }

        /// Light-mode version of each world — same identity, brighter palette
        var lightBackground: Color {
            switch id {
            case "budget_city":   return Color(hex: "#F2FBF7")  // sunlit marketplace
            case "wall_street":   return Color(hex: "#EDFAF4")  // daytime NYSE
            case "tax_town":      return Color(hex: "#EEF4FF")  // government marble
            case "credit_city":   return Color(hex: "#FFF0F6")  // bright shopping district
            case "first_job":     return Color(hex: "#FFF8F2")  // morning office
            case "crypto_zone":   return Color(hex: "#EDF8FF")  // bright cyber
            case "real_estate":   return Color(hex: "#FAF6EE")  // sunny neighbourhood
            case "money_mindset":    return Color(hex: "#F7F0FF")  // clear mindscape
            case "insurance_risk":  return Color(hex: "#EDFDF6")  // safety green
            case "adulting_basics": return Color(hex: "#FFFBEB")  // warm amber
            default:               return Color(hex: "#F5F7FA")
            }
        }

        /// Returns the right background for the current color scheme
        func lessonBackground(isDark: Bool) -> Color {
            isDark ? backgroundColor : lightBackground
        }

        var icon: String {
            switch id {
            case "budget_city":   return "dollarsign.circle.fill"
            case "wall_street":   return "chart.line.uptrend.xyaxis"
            case "tax_town":      return "building.columns.fill"
            case "credit_city":   return "creditcard.fill"
            case "first_job":     return "briefcase.fill"
            case "crypto_zone":   return "bitcoinsign.circle.fill"
            case "real_estate":   return "house.fill"
            case "money_mindset":    return "brain.head.profile"
            case "insurance_risk":  return "shield.fill"
            case "adulting_basics": return "key.fill"
            default:               return "star.fill"
            }
        }
    }

    enum WorldSceneType: String {
        case budgetCity       // Teen bedroom → city
        case wallStreet       // NYC skyline rising
        case taxTown          // Washington DC
        case creditCity       // Shopping mall
        case firstJob         // Office building
        case cryptoZone       // Neon cyber world
        case realEstate       // Neighborhood
        case mindset          // Abstract mindscape
        case insuranceRisk    // Safety shield environment
        case adultingBasics   // Real-world apartment/city
    }

    // MARK: - Lesson Model
    struct Lesson: Identifiable {
        let id: String
        let title: String
        let subtitle: String
        let xpReward: Int
        let coinReward: Int
        let duration: Int // minutes
        let type: LessonType
        let slides: [LessonSlide]
        let quiz: [QuizQuestion]
        let hasInteractive: Bool
        let interactiveType: InteractiveType?
        
        // Age-aware content
        let contentByAge: [AgeGroup: String]
        let examplesByAge: [AgeGroup: String]
    }

    enum LessonType: String {
        case core       // Required
        case bonus      // Optional extra
        case challenge  // Hard version
        case special    // Seasonal/event
    }

    enum InteractiveType: String {
        case budgetSlider
        case stockTrade
        case taxCalculator
        case creditSimulator
        case resumeBuilder
        case mockInterview
        case paycheck
        case debtCalculator
        case compoundInterest
        case dragAndDrop
        case quickPractice    // Universal scenario practice for any lesson
    }

    struct LessonSlide: Identifiable {
        let id: String
        let type: SlideType
        let title: String
        let content: String
        let visualType: VisualType
        let animationKey: String? // SceneKit animation to play
        
        enum SlideType {
            case intro, concept, example, keyTakeaway, transition
        }
        
        enum VisualType {
            case cityscape, character, chart, infographic, comparison, none
        }
    }

    struct QuizQuestion: Identifiable {
        let id: String
        let question: String
        let options: [String]
        let correctIndex: Int
        let explanation: String
        let difficulty: Difficulty
        
        enum Difficulty: String {
            case easy, medium, hard
        }
    }

    // MARK: - Full Curriculum
    struct Curriculum {
        static let worlds: [World] = [
            budgetCity,
            wallStreet,
            taxTown,
            creditCity,
            firstJob,
            insuranceRisk,
            cryptoZone,
            realEstate,
            adultingBasics,
            mindset
        ]
        
        // MARK: World 1 - Budget City
        static let budgetCity = World(
            id: "budget_city",
            name: "Budget City",
            subtitle: "Master your money flow",
            accentColor: EcilyDesign.Colors.budgetTeal,
            backgroundColor: Color(hex: "#0A1A1A"),
            secondaryColor: Color(hex: "#14B8A6"),
            unlockLevel: 1,
            sceneType: .budgetCity,
            lessons: [
                Lesson(id: "bc_01", title: "What Is Money?", subtitle: "The basics that school never taught", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: budgetQuiz1,
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Money is basically a tool we all agreed to use instead of trading stuff. Without it, you'd have to trade your sneakers for food.",
                        .midTeen: "Money is a medium of exchange — it replaced bartering and lets economies function. It has three jobs: store of value, medium of exchange, unit of account.",
                        .olderTeen: "Money functions as a medium of exchange, store of value, and unit of account. Fiat currency is backed by government trust, not gold since 1971."
                       ],
                       examplesByAge: [
                        .youngTeen: "Imagine trying to pay for Fortnite skins with homework — money makes that trade simple.",
                        .midTeen: "When you Venmo a friend for pizza, you're using money as a medium of exchange.",
                        .olderTeen: "The Federal Reserve controls the money supply — printing more causes inflation, which erodes your purchasing power."
                       ]),
                Lesson(id: "bc_02", title: "Needs vs Wants", subtitle: "The decision that changes everything", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: budgetQuiz2,
                       hasInteractive: true, interactiveType: .dragAndDrop,
                       contentByAge: [
                        .youngTeen: "Needs are things you can't survive without. Wants are everything else. The trick is knowing which is which.",
                        .midTeen: "Every dollar you spend is a choice. Needs vs wants helps you decide if a purchase is worth it.",
                        .olderTeen: "Distinguishing needs from wants is the foundation of financial discipline — it prevents lifestyle inflation."
                       ],
                       examplesByAge: [
                        .youngTeen: "Food = need. New AirPods = want. Bus to school = need. Netflix = want.",
                        .midTeen: "Car for work = need. New rims on the car = want. Understand the difference.",
                        .olderTeen: "Housing = need. Designer furniture = want. Health insurance = need. Premium gym = want."
                       ]),
                Lesson(id: "bc_03", title: "Your First Budget", subtitle: "The 50/30/20 rule", xpReward: 150, coinReward: 35, duration: 8, type: .core,
                       slides: [], quiz: budgetQuiz3,
                       hasInteractive: true, interactiveType: .budgetSlider,
                       contentByAge: [
                        .youngTeen: "50% of your money goes to needs. 30% to wants. 20% to savings. That's the whole secret.",
                        .midTeen: "The 50/30/20 rule is a budgeting framework. 50% needs, 30% wants, 20% savings and investing.",
                        .olderTeen: "The 50/30/20 rule is a starting framework. High earners should adjust toward 70/10/20 or use zero-based budgeting for more precision."
                       ],
                       examplesByAge: [
                        .youngTeen: "If you make $200/month: $100 for needs, $60 for fun stuff, $40 goes to savings. Simple.",
                        .midTeen: "With a $500/month part-time job: $250 needs, $150 fun, $100 savings. That $100 every month becomes $1,200 a year.",
                        .olderTeen: "On $40k/year: ~$20k needs, $12k discretionary, $8k savings. But maxing a Roth IRA (\(FinancialFacts.iraLimit) this year) should be priority in the savings bucket."
                       ]),
                Lesson(id: "bc_04", title: "Emergency Fund", subtitle: "Your financial safety net", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "An emergency fund is money you never touch unless something goes wrong. Like a phone breaking or losing a job.",
                        .midTeen: "3-6 months of expenses saved for emergencies. This is the difference between a bad week and a financial crisis.",
                        .olderTeen: "3-6 months of essential expenses in a high-yield savings account. Not invested — liquid, accessible, boring, and critical."
                       ],
                       examplesByAge: [
                        .youngTeen: "If your bike breaks and you need $100 to fix it — your emergency fund covers it without touching your savings goal.",
                        .midTeen: "If you lose your job, your emergency fund means you have 3 months to find another without going into debt.",
                        .olderTeen: "Calculate your monthly essentials: rent, food, transport, utilities. Multiply by 3-6. That's your target."
                       ]),
                Lesson(id: "bc_05", title: "Banking Basics", subtitle: "Checking vs savings explained", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Checking is for everyday spending. Savings is where your money grows. They're different accounts for different jobs.",
                        .midTeen: "Checking accounts for daily transactions. Savings accounts earn interest — your money makes more money while it sits there.",
                        .olderTeen: "Checking for liquidity. HYSA (High-Yield Savings Account) for emergency fund and short-term savings — online banks routinely pay hundreds of times the 0.01% APY big banks offer. Compare current rates before opening."
                       ],
                       examplesByAge: [
                        .youngTeen: "Think of checking as your wallet and savings as a piggy bank that pays you just for keeping money in it.",
                        .midTeen: "If you put $1,000 in a savings account with 4% APY, you'd earn $40 just for doing nothing. That's your money working.",
                        .olderTeen: "Online banks like Marcus, Ally, SoFi, and Discover pay competitive HYSA rates. Traditional banks like Chase pay 0.01%. That difference can be hundreds of times — always compare current APYs."
                       ]),
                Lesson(id: "bc_06", title: "Opportunity Cost", subtitle: "Every choice costs you something", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Every time you spend money, you're giving up something else you could have done with it.",
                        .midTeen: "Opportunity cost is what you give up when you make a choice. Spending $100 on shoes means not investing that $100.",
                        .olderTeen: "Opportunity cost is the value of the next best alternative foregone. Applied to finance: spending vs investing, immediate vs delayed gratification."
                       ],
                       examplesByAge: [
                        .youngTeen: "Buying a $15 game means you can't save that $15 toward your goal. That saved $15 is the opportunity cost.",
                        .midTeen: "Spending $500 on a new phone instead of investing it means missing years of compound growth.",
                        .olderTeen: "$500 invested at 18 vs spent: at 7% return, that $500 becomes ~$8,000 by 55. That's the opportunity cost of one purchase."
                       ]),
                Lesson(id: "bc_07", title: "Scam Protection", subtitle: "Protect yourself from financial predators", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "If someone promises easy money or asks for your personal info online — it's almost always a scam. Period.",
                        .midTeen: "Financial scams target teens specifically because you're online a lot and less experienced. Know the red flags.",
                        .olderTeen: "Common scams: phishing, job scams, crypto pump-and-dump, romance scams. Red flag: urgency + guaranteed returns + secrecy."
                       ],
                       examplesByAge: [
                        .youngTeen: "DMs saying you won a gift card, fake job offers that pay way too much, 'invest $50 get $500 tomorrow' — all scams.",
                        .midTeen: "Fake job listings that ask for your SSN upfront, check cashing scams, social media investment gurus — know the signs.",
                        .olderTeen: "Verify every financial opportunity independently. Real investments don't need urgency or secrecy. Use FINRA BrokerCheck."
                       ]),
                Lesson(id: "bc_08", title: "Budget Challenge", subtitle: "Test your money skills", xpReward: 200, coinReward: 50, duration: 10, type: .challenge,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .budgetSlider,
                       contentByAge: [
                        .youngTeen: "Time to put it all together! Build a real budget and see if your money covers everything.",
                        .midTeen: "Build a complete monthly budget from scratch and optimize it.",
                        .olderTeen: "Advanced budgeting challenge: manage variable income, unexpected expenses, and investment contributions simultaneously."
                       ],
                       examplesByAge: [:]),
                Lesson(id: "bc_09", title: "Choose Your Bank", subtitle: "Not all banks are equal", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Banks are not all the same. Some charge hidden fees, some pay you almost nothing in interest. Knowing the difference saves you money every month.",
                        .midTeen: "Choosing the right bank affects your fees, savings rate, and financial security. FDIC-insured banks and NCUA-insured credit unions both protect your deposits up to $250,000.",
                        .olderTeen: "Banking selection criteria: FDIC/NCUA insurance, monthly maintenance fees, minimum balance requirements, overdraft policies, ATM network, APY on savings, and digital features. Credit unions are member-owned nonprofits — often lower fees and better rates."
                       ],
                       examplesByAge: [
                        .youngTeen: "Chase charges $12/month unless you keep $1,500 in your account. Online banks like Marcus charge $0 and pay a real interest rate. For a teen, the online bank wins every time.",
                        .midTeen: "Credit unions are member-owned nonprofits — they often have lower fees, better rates, and better service than big banks. Anyone can join through employer, school, or community groups.",
                        .olderTeen: "Optimal setup: local credit union for primary checking (lower fees, human service), online HYSA like Marcus/Ally/SoFi for emergency fund (compare current APYs), separate brokerage for investing. Never keep more than $250k at any single institution — FDIC limit."
                       ]),
                Lesson(id: "bc_10", title: "How Ads Hack Your Brain", subtitle: "What marketers don't want you to know", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Companies spend billions studying how to make you buy things you don't need. Learning their tricks is how you protect your money.",
                        .midTeen: "Advertising psychology uses proven techniques to trigger purchases: artificial scarcity, social proof, price anchoring, and FOMO. Recognizing them makes you immune.",
                        .olderTeen: "Behavioral economics weaponized by marketers: artificial scarcity ('only 3 left!'), social proof, decoy pricing, sunk cost exploitation, and dark patterns in app design — intentionally difficult cancellation flows, pre-checked add-ons, hidden fees revealed at checkout."
                       ],
                       examplesByAge: [
                        .youngTeen: "'Only 3 left!' creates panic you wouldn't otherwise feel. 'Everyone's buying this!' makes you follow the crowd. These are manufactured feelings, not facts.",
                        .midTeen: "Buy now pay later was engineered to reduce purchase hesitation. Free trials auto-renew because cancellation friction is intentionally high. Every dark pattern has a name and a dollar value to the company.",
                        .olderTeen: "The FTC requires disclosures for paid endorsements but enforcement is limited. TikTok shopping, influencer marketing, and native advertising blur paid content and genuine recommendation. Apply source skepticism to all financial content on social media — assume any recommendation has a financial motive."
                       ])
            ]
        )
        
        // MARK: World 2 - Wall Street
        static let wallStreet = World(
            id: "wall_street",
            name: "Wall Street",
            subtitle: "Build real wealth",
            accentColor: EcilyDesign.Colors.wallStreetGreen,
            backgroundColor: Color(hex: "#050F0A"),
            secondaryColor: EcilyDesign.Colors.wallStreetGold,
            unlockLevel: 2,
            sceneType: .wallStreet,
            lessons: [
                Lesson(id: "ws_01", title: "What Is a Stock?", subtitle: "Own a piece of the world", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "A stock is a tiny piece of a company. Buy Apple stock = you own a tiny piece of Apple.",
                        .midTeen: "Stocks are ownership shares in a company. When the company grows, your stock value grows.",
                        .olderTeen: "Equities represent fractional ownership with claims on earnings and assets. Price reflects market sentiment and intrinsic value."
                       ],
                       examplesByAge: [
                        .youngTeen: "If Nike is worth $100 billion and split into 1 billion pieces, each stock is worth $100. You buy one = you own 1/1,000,000,000 of Nike.",
                        .midTeen: "If you'd bought $100 of Apple stock in 2014, it would be worth ~$900 today. Stocks let your money grow with the company.",
                        .olderTeen: "Stocks outperform bonds, real estate, and cash over long periods. S&P 500 average return: ~10% annually since 1957."
                       ]),
                Lesson(id: "ws_02", title: "The Stock Market", subtitle: "How billions move daily", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "The stock market is basically a giant store where people buy and sell pieces of companies all day.",
                        .midTeen: "The stock market is an exchange where buyers and sellers trade shares. Prices move based on supply and demand.",
                        .olderTeen: "Exchanges like NYSE and NASDAQ facilitate price discovery through continuous auction mechanisms. Market hours: 9:30AM-4PM ET."
                       ],
                       examplesByAge: [
                        .youngTeen: "Imagine if everyone in school could buy and sell pieces of the school store — prices go up when everyone wants a piece, down when nobody does.",
                        .midTeen: "Good earnings news = stock price goes up (more buyers). Bad news = price goes down. Supply and demand in real time.",
                        .olderTeen: "Pre-market and after-hours trading exists but has lower liquidity. Institutional investors move markets; retail follows."
                       ]),
                Lesson(id: "ws_03", title: "Index Funds", subtitle: "The smarter way to invest", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Instead of picking one stock and hoping, an index fund buys a tiny piece of hundreds of companies at once.",
                        .midTeen: "Index funds track a market index like the S&P 500. Instead of picking winners, you own the whole market.",
                        .olderTeen: "Passive index investing consistently outperforms active management over 20+ year periods. Expense ratio matters — Vanguard VFIAX: 0.04% vs average active fund: 1%."
                       ],
                       examplesByAge: [
                        .youngTeen: "Instead of betting $100 on one horse, you bet $1 on 100 horses. Way safer.",
                        .midTeen: "S&P 500 index fund owns Apple, Microsoft, Amazon, Google + 496 others. One investment, instant diversification.",
                        .olderTeen: "Warren Buffett recommended index funds for average investors in his will. Berkshire vs S&P 500 over 40 years: comparable. Fee drag is real."
                       ]),
                Lesson(id: "ws_04", title: "Compound Interest", subtitle: "The 8th wonder of the world", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "Compound interest is earning money on your money. The longer you wait, the faster it grows.",
                        .midTeen: "Compound interest means you earn returns on your returns. $1,000 at 10% = $1,100. Next year 10% of $1,100 = $1,210. It snowballs.",
                        .olderTeen: "Compound growth formula: A = P(1 + r/n)^(nt). Key insight: time is the biggest multiplier. At 7%, every dollar invested at 18 grows to roughly 3x what the same dollar invested at 35 reaches by retirement."
                       ],
                       examplesByAge: [
                        .youngTeen: "If you invest $1,000 at 18 and never add more, at 7% it's $29,000 by 65. Just by waiting.",
                        .midTeen: "$100/month from 18 to 65 at 7% grows to roughly $440,000. The same $100/month starting at 30 reaches only about $180,000. Those 12 extra years are worth ~$260,000.",
                        .olderTeen: "Rule of 72: divide 72 by your return rate = years to double. At 7%: 72/7 = ~10 years. At 10%: 7.2 years."
                       ]),
                Lesson(id: "ws_05", title: "Roth IRA", subtitle: "The teen wealth cheat code", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "A Roth IRA is a special account where your money grows completely tax-free. Open one young and future you will be rich.",
                        .midTeen: "Roth IRA: contribute after-tax money, it grows tax-free forever. There's an annual cap (\(FinancialFacts.iraLimit) this year — IRS.gov has the current number). And you need earned income to contribute.",
                        .olderTeen: "Roth IRA advantages: tax-free growth, no RMDs, contributions can be withdrawn anytime penalty-free. Annual limit: \(FinancialFacts.iraLimit) (adjusts with inflation — verify at IRS.gov). Must have earned income equal to or greater than contribution."
                       ],
                       examplesByAge: [
                        .youngTeen: "Put $1,000 from your job into a Roth IRA at 15. You pay taxes now, but that $1,000 grows to ~$50,000 tax-free by retirement. The government can't touch it.",
                        .midTeen: "Max a Roth IRA for 10 years starting at 18: $70,000 invested = potentially $2M+ by 65. All tax-free. Zero.",
                        .olderTeen: "Backdoor Roth for high earners. Roth conversion ladder for early retirement. Spousal Roth IRA. These are advanced tax strategies to know."
                       ]),
                Lesson(id: "ws_06", title: "401k & Employer Match", subtitle: "Free money you're leaving behind", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "A 401k is a savings account through your job where your boss might add extra money for free. Always take the free money.",
                        .midTeen: "A 401k lets you invest pre-tax money for retirement. Many employers match up to 3-6% of your salary — that's free money you're leaving if you don't contribute.",
                        .olderTeen: "Traditional 401k: pre-tax contributions reduce taxable income now, taxed on withdrawal. Roth 401k: post-tax now, tax-free later. Employer match = 50-100% instant return. Maximize before taxable investing."
                       ],
                       examplesByAge: [
                        .youngTeen: "Job pays $30k/year. You put in 5% ($1,500). Boss matches 3% ($900). That's $900 free every year just for saving.",
                        .midTeen: "At $40k salary, 6% contribution = $2,400 from you. 4% match = $1,600 free. $4,000/year invested before taxes.",
                        .olderTeen: "The 401k has an annual employee contribution limit (\(FinancialFacts.limit401k) this year — IRS.gov has the current number). With $50k salary and 6% match: $3,000 free. Not contributing to get the match is leaving 100% ROI on the table."
                       ]),
                Lesson(id: "ws_07", title: "ETFs vs Mutual Funds", subtitle: "Know what you're buying", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Both are baskets of stocks. ETFs trade like stocks all day. Mutual funds only trade once daily at market close.",
                        .midTeen: "ETFs and mutual funds both hold many investments. ETFs are more flexible and usually cheaper. Both give you diversification.",
                        .olderTeen: "ETFs: intraday trading, lower expense ratios, tax-efficient. Mutual funds: fractional shares, automatic investment, may have load fees. For long-term passive investing: ETFs usually win on cost."
                       ],
                       examplesByAge: [
                        .youngTeen: "ETF = a pizza you can sell any slice of anytime. Mutual Fund = whole pizza, sold at end of day only.",
                        .midTeen: "SPY and VOO are S&P 500 ETFs you can buy on any brokerage. VFINX is the mutual fund equivalent — same stocks, different structure.",
                        .olderTeen: "Compare expense ratios: Vanguard VOO: 0.03%. SPDR SPY: 0.0945%. Active mutual fund average: 0.68%. Over 30 years: massive compounding difference."
                       ]),
                Lesson(id: "ws_08", title: "Dollar Cost Averaging", subtitle: "Invest without timing the market", xpReward: 125, coinReward: 30, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Instead of trying to buy at the perfect time, just invest the same amount every month. Works better than guessing.",
                        .midTeen: "Dollar cost averaging means investing a fixed amount regularly regardless of price. Buy more shares when cheap, fewer when expensive.",
                        .olderTeen: "DCA eliminates timing risk and reduces average cost per share over volatile periods. Psychologically removes the temptation to time the market — which even professionals fail to do consistently."
                       ],
                       examplesByAge: [
                        .youngTeen: "Invest $50 every month no matter what. Some months you buy at $10/share, some at $8. Over time your average is always cheaper than just guessing.",
                        .midTeen: "$200/month into S&P 500 ETF for 1 year. Sometimes you buy high, sometimes low. Your average cost beats lump-sum investing most of the time.",
                        .olderTeen: "Lump-sum investing beats DCA ~68% of the time in bull markets. But DCA wins on risk-adjusted returns and reduces regret. Best for regular income investors."
                       ]),
                Lesson(id: "ws_09", title: "Risk vs Reward", subtitle: "The most important investment rule", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Higher risk = chance of bigger rewards AND bigger losses. Lower risk = smaller but safer gains. No such thing as high return with zero risk.",
                        .midTeen: "Risk and return are directly related. Stocks: high risk, high reward. Bonds: lower risk, lower return. Cash: no risk, inflation risk.",
                        .olderTeen: "Modern Portfolio Theory: optimize for maximum return per unit of risk. Sharpe ratio measures risk-adjusted performance. Young investors should hold higher equity allocation — time diversifies risk."
                       ],
                       examplesByAge: [
                        .youngTeen: "Savings account: safe but earns almost nothing. Stocks: can double OR drop 50%. Crypto: can 10x OR go to zero. Higher risk = higher chance of both outcomes.",
                        .midTeen: "Your age determines your risk tolerance. At 16 you have 50 years to recover from losses. At 65 you don't. Hence stocks when young, bonds when older.",
                        .olderTeen: "Asset allocation rule of thumb: 110 minus your age = stock percentage. At 18: 92% stocks. At 65: 45% stocks. Adjust based on actual risk tolerance."
                       ]),
                Lesson(id: "ws_10", title: "Paper Trading Challenge", subtitle: "Trade with $10k fake money", xpReward: 250, coinReward: 75, duration: 15, type: .challenge,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "Time to invest! You have $10,000 in fake money. Build a portfolio using what you've learned.",
                        .midTeen: "Paper trading challenge: build a diversified portfolio and beat the S&P 500 return this month.",
                        .olderTeen: "Advanced paper trading: implement a full investment thesis with allocation percentages, rebalancing rules, and risk management strategy."
                       ],
                       examplesByAge: [:]),
                Lesson(id: "ws_11", title: "Bonds: Lending Money for Returns", subtitle: "The other half of investing", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "When you buy a bond, you're lending money to a company or government. They pay you back with interest. Safer than stocks, lower returns — a different tool for a different job.",
                        .midTeen: "Bonds are debt instruments. You lend money for a fixed period and receive regular interest payments. Types: Treasury (US government), corporate (companies), and municipal (state/city governments).",
                        .olderTeen: "Bond mechanics: face value, coupon rate, maturity, yield to maturity (YTM). Price and yield move inversely — rates rise, bond prices fall. Duration measures interest rate sensitivity. Credit ratings (AAA to D) reflect default risk. Investment-grade vs high-yield ('junk') bonds."
                       ],
                       examplesByAge: [
                        .youngTeen: "US Treasury bond: lend $1,000 to the US government for 10 years, get $30-40/year in interest, get your $1,000 back at the end. Safest investment on Earth — backed by the US government.",
                        .midTeen: "I-Bonds in 2022 paid 9.62% — higher than most stocks that year because inflation was so high. Bonds aren't always boring. They serve different roles at different economic moments.",
                        .olderTeen: "Portfolio construction: bonds cushion equity volatility. The 60/40 stock/bond portfolio is the traditional balanced allocation. Zero-coupon bonds for known future expenses. Municipal bonds are tax-exempt at federal level — most valuable for high earners in high-tax states."
                       ])
            ]
        )
        
        // MARK: World 3 - Tax Town
        static let taxTown = World(
            id: "tax_town",
            name: "Tax Town",
            subtitle: "Beat the tax game",
            accentColor: EcilyDesign.Colors.taxBlue,
            backgroundColor: Color(hex: "#050A1A"),
            secondaryColor: Color(hex: "#3B82F6"),
            unlockLevel: 3,
            sceneType: .taxTown,
            lessons: [
                Lesson(id: "tt_01", title: "What Are Taxes?", subtitle: "Why the government takes your money", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Taxes are money you pay to the government to fund schools, roads, hospitals, and everything public.",
                        .midTeen: "Taxes fund public services. Federal taxes go to national programs (Medicare, military, infrastructure). State taxes fund local services.",
                        .olderTeen: "Progressive tax system: higher earners pay higher marginal rates. Effective rate vs marginal rate — critical distinction most people misunderstand."
                       ],
                       examplesByAge: [
                        .youngTeen: "Every road you drive on, every public school, every fire station — all paid for by taxes.",
                        .midTeen: "Your state's tax money funds the public school you go to. Federal taxes fund student loans, military, Medicare.",
                        .olderTeen: "Federal brackets work in slices: 10% on the first ~$12k, 12% on the next slice, then 22%, and so on — the exact thresholds adjust for inflation every year (IRS.gov has the current table). Marginal ≠ effective rate."
                       ]),
                Lesson(id: "tt_02", title: "Your First W-4", subtitle: "Fill this out on day one of your job", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .paycheck,
                       contentByAge: [
                        .youngTeen: "Your first day at work they'll hand you a W-4. It tells your boss how much tax to take from your paycheck.",
                        .midTeen: "The W-4 determines your withholding — how much federal tax is taken from each paycheck. Getting it wrong means owing money in April.",
                        .olderTeen: "The W-4 was redesigned in 2020 — withholding 'allowances' no longer exist. It now works in steps: Step 1 is your filing status, Step 2 has a checkbox for multiple jobs, Step 3 claims dependent credits, Step 4 lets you request extra withholding. For one simple job, completing Step 1 and signing is usually all you need."
                       ],
                       examplesByAge: [
                        .youngTeen: "You earn $500/month. W-4 tells your boss: take $40 for taxes. Then in April the government checks if you paid enough.",
                        .midTeen: "With one part-time job, most teens just fill out Step 1 (name, SSN, single filing status) and sign — the default withholding works fine. Working two jobs? Check the box in Step 2 so neither employer under-withholds.",
                        .olderTeen: "Use IRS withholding estimator tool for precision. Multiple jobs, side income, investments complicate withholding significantly."
                       ]),
                Lesson(id: "tt_03", title: "Reading a W-2", subtitle: "Decode your tax document", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "W-2 is the paper your job sends you every January. It shows how much you earned and how much tax was taken.",
                        .midTeen: "Your W-2 comes in January. Box 1 = taxable wages. Box 2 = federal tax withheld. Box 4 = Social Security tax. Box 6 = Medicare tax.",
                        .olderTeen: "W-2 boxes decoded: 1 (federal wages), 2 (federal withholding), 3 (SS wages), 4 (SS tax), 5 (Medicare wages), 6 (Medicare tax), 12 (various codes), 16-17 (state info)."
                       ],
                       examplesByAge: [
                        .youngTeen: "Box 1 says $8,000 — that's what you earned. Box 2 says $800 — that's what your boss already sent to the government for you.",
                        .midTeen: "If Box 2 is higher than what you owe, you get a refund. If it's lower, you owe more. W-2 is the foundation of your tax return.",
                        .olderTeen: "Multiple W-2s compound complexity. Foreign income, RSUs, and non-standard compensation may generate 1099s instead of W-2s."
                       ]),
                Lesson(id: "tt_04", title: "FICA Taxes", subtitle: "Social Security and Medicare", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "FICA taxes are automatically taken from every paycheck. They pay for Social Security (retirement) and Medicare (health) for older Americans.",
                        .midTeen: "FICA = 7.65% of every paycheck. 6.2% Social Security + 1.45% Medicare. Your employer matches this. You won't see this money until retirement.",
                        .olderTeen: "Employee FICA: 6.2% SS (up to an annual wage base around $180k, adjusted yearly) + 1.45% Medicare. Self-employed pay 15.3% (both sides). Additional 0.9% Medicare surtax above $200k."
                       ],
                       examplesByAge: [
                        .youngTeen: "Make $1,000 at your job. $76.50 goes to FICA automatically. You don't choose this — it's required by law.",
                        .midTeen: "On a $20/hr job working 20 hrs/week: $400/week gross. About $30.60 goes to FICA before you see any money.",
                        .olderTeen: "Self-employment tax doubles FICA to 15.3%. LLC and S-Corp structures can reduce this legally. Critical tax planning for freelancers."
                       ]),
                Lesson(id: "tt_05", title: "Filing Your First Return", subtitle: "Step by step", xpReward: 175, coinReward: 45, duration: 10, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .taxCalculator,
                       contentByAge: [
                        .youngTeen: "Filing taxes means telling the government what you earned. If they took too much, you get money back (refund!). If too little, you pay the difference.",
                        .midTeen: "File by April 15th every year. Gather W-2s, use free IRS Free File or FreeTaxUSA, enter your info, submit. Most teens get a refund.",
                        .olderTeen: "Form 1040 structure: income → adjustments → AGI → deductions → taxable income → tax liability → credits → refund or owe. Standard deduction (single): \(FinancialFacts.standardDeductionSingle) this year — it adjusts annually."
                       ],
                       examplesByAge: [
                        .youngTeen: "Use FreeTaxUSA — it's free for most people. Enter your W-2 info, it calculates everything, submit online. Takes 20 minutes.",
                        .midTeen: "IRS Free File if your income is under the annual cap (around $80k — check IRS.gov). TurboTax/H&R Block have teen/simple returns free. April 15 deadline. File even if you think you don't owe.",
                        .olderTeen: "IRS Direct File is free for simple returns in participating states. TaxAct for DIY complexity. CPA for investments, self-employment, multiple states."
                       ]),
                Lesson(id: "tt_06", title: "Tax Deductions 101", subtitle: "Keep more of your money legally", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Deductions are expenses that reduce how much income the government taxes. Less taxable income = less tax owed.",
                        .midTeen: "Standard deduction vs itemized. Standard is simpler and higher for most people. Deductions reduce your taxable income dollar for dollar.",
                        .olderTeen: "Above-the-line deductions (student loan interest, IRA contributions) reduce AGI. Below-the-line: standard (\(FinancialFacts.standardDeductionSingle) single this year) vs itemized (mortgage interest, charitable, state and local taxes)."
                       ],
                       examplesByAge: [
                        .youngTeen: "You earned $10,000. The standard deduction is around $15,000. Since you earned less than that, you owe ZERO federal income tax. But you still pay FICA.",
                        .midTeen: "Most teens earning under the standard deduction (around $15k — it adjusts yearly) pay zero federal income tax because it wipes their taxable income out. Still file to get withholding refunded.",
                        .olderTeen: "Traditional IRA contribution reduces AGI by up to the annual IRA limit. Student loan interest deduction up to $2.5k. HSA contributions pre-tax. Strategic deduction stacking."
                       ]),
                Lesson(id: "tt_07", title: "State Taxes Deep Dive", subtitle: "Your state specific guide", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Your state might also take taxes from your paycheck. Some states take zero! Others take a lot.",
                        .midTeen: "State income tax varies hugely. Texas and Florida: 0%. California: up to 13.3%. Know your state's rate — it affects where you might want to live.",
                        .olderTeen: "State tax planning: income vs no-income tax states affects take-home by thousands annually. Remote work creates nexus issues. Some states tax capital gains differently than federal."
                       ],
                       examplesByAge: [
                        .youngTeen: "If you live in Texas and make $20,000/year, you pay zero state income tax. Same job in California? About $200 in state taxes.",
                        .midTeen: "Earning $30k in California: ~$600 state tax. Same $30k in Florida: $0 state tax. Over a career that difference is massive.",
                        .olderTeen: "High earners often move from CA (13.3%) to TX/FL (0%) for tax savings. At $500k income: ~$65k annual state tax difference. Must actually establish domicile."
                       ]),
                Lesson(id: "tt_08", title: "Tax Master Challenge", subtitle: "File a complete mock return", xpReward: 250, coinReward: 75, duration: 12, type: .challenge,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .taxCalculator,
                       contentByAge: [
                        .youngTeen: "You've got a fake W-2. Fill out a complete tax return and find your refund!",
                        .midTeen: "Complete a full 1040 with W-2, side income, and standard deduction. Calculate your exact refund.",
                        .olderTeen: "Complex return: W-2 + 1099-NEC side income + investment income + student loan interest deduction. Optimize for minimum tax owed."
                       ],
                       examplesByAge: [:])
            ]
        )
        
        // MARK: World 4 - Credit City
        static let creditCity = World(
            id: "credit_city",
            name: "Credit City",
            subtitle: "Build an 800+ score",
            accentColor: EcilyDesign.Colors.creditPink,
            backgroundColor: Color(hex: "#1A050F"),
            secondaryColor: Color(hex: "#EC4899"),
            unlockLevel: 4,
            sceneType: .creditCity,
            lessons: [
                Lesson(id: "cc_01", title: "What Is Credit?", subtitle: "Borrowed trust", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Credit is the ability to borrow money and pay it back later. Your credit score shows lenders if they can trust you.",
                        .midTeen: "Credit is a financial tool that lets you use money you don't have yet. Used wisely it builds wealth; used poorly it destroys it.",
                        .olderTeen: "Credit is leveraged financial trust. Positive credit enables lower borrowing costs, better housing options, sometimes employment. Negative credit is financially devastating and hard to repair."
                       ],
                       examplesByAge: [
                        .youngTeen: "Good credit = you can borrow money for a car, apartment, or house at low interest. Bad credit = they won't lend you money, or charge you double.",
                        .midTeen: "Credit score 750+ gets you 4% mortgage. Score 580 might get 8%. On a $300k house that's $150k+ difference in total interest paid.",
                        .olderTeen: "Credit score affects mortgage rates, car loans, insurance premiums, apartment approvals, and sometimes job offers. FICO 800+ saves tens of thousands over a lifetime."
                       ]),
                Lesson(id: "cc_02", title: "Credit Score Breakdown", subtitle: "What FICO actually measures", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .creditSimulator,
                       contentByAge: [
                        .youngTeen: "Your credit score is a number between 300-850. Higher is better. 700+ is good. 800+ is excellent.",
                        .midTeen: "FICO score components: payment history (35%), amounts owed (30%), length of history (15%), new credit (10%), credit mix (10%).",
                        .olderTeen: "FICO 8 vs FICO 9 vs VantageScore — lenders use different models. Payment history dominates. Utilization should stay under 10% for optimal scoring, not 30% as commonly stated."
                       ],
                       examplesByAge: [
                        .youngTeen: "Pay on time every month = biggest factor. Don't max out cards = second biggest. Start early = third biggest. Easy formula.",
                        .midTeen: "One late payment can drop your score 100 points. One missed payment stays on your report 7 years. Time is the only real cure.",
                        .olderTeen: "Optimal credit utilization: 1-9% per card AND total. 0% utilization actually hurts slightly. Multiple cards with low balances beats one card near limit."
                       ]),
                Lesson(id: "cc_03", title: "Building Credit as a Teen", subtitle: "Start early win forever", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "You can start building credit before 18 by becoming an authorized user on a trusted adult's credit card — or by opening a secured card the moment you turn 18.",
                        .midTeen: "Options: authorized user on a trusted adult's account, secured credit card, credit-builder loan. Start at 18 with a secured card, use it for one purchase/month, pay in full.",
                        .olderTeen: "Credit building strategy: become AU on a trusted adult's oldest card (inherits history). At 18: secured card → unsecured after 6-12 months. Student credit cards with no annual fee."
                       ],
                       examplesByAge: [
                        .youngTeen: "If someone you trust has good credit, ask to be added as an authorized user — you inherit their history without risk. No one available? A secured card the day you turn 18 works just as well.",
                        .midTeen: "Discover it Student card: no annual fee, 2% cashback, reports to all 3 bureaus. Use it for gas once/month, pay in full. Score builds automatically.",
                        .olderTeen: "Velocity matters: too many new accounts (5+ inquiries in 2 years) signals desperation to lenders. Strategic spacing of new applications."
                       ]),
                Lesson(id: "cc_04", title: "Good Debt vs Bad Debt", subtitle: "Not all debt is created equal", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Good debt helps you make more money (like a student loan for a degree). Bad debt costs you money for stuff that loses value (like credit card debt for clothes).",
                        .midTeen: "Good debt: low interest, builds net worth (mortgage, student loans for high-ROI degrees). Bad debt: high interest, depreciating assets (credit cards, car loans for luxury cars).",
                        .olderTeen: "Debt ROI analysis: if borrowed money returns more than its cost, it's mathematically good debt. 3% mortgage vs 7% investment return = good. 24% credit card debt = almost never good."
                       ],
                       examplesByAge: [
                        .youngTeen: "Student loan for nursing school at 5% interest → nursing pays $70k/year → clearly worth it. Credit card for a trip at 24% interest → bad debt.",
                        .midTeen: "Mortgage at 6% on a home appreciating at 4% + equity building = good debt math. $1000 on a credit card at 24% APR = $240/year just in interest.",
                        .olderTeen: "Leverage is a multiplier — of both gains and losses. Real estate investors use debt strategically. Consumer debt almost never produces positive ROI."
                       ]),
                Lesson(id: "cc_05", title: "Credit Card Traps", subtitle: "How they get you", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "Credit cards charge crazy interest if you don't pay the full amount every month. $1,000 of debt can cost you hundreds in interest.",
                        .midTeen: "Minimum payment trap: $1,000 at 24% APR with $25 minimum payments takes 5+ years and costs $800 in interest. Always pay in full.",
                        .olderTeen: "APR, grace periods, balance transfer traps, introductory rate expiration, annual fees, foreign transaction fees. Credit cards are profitable for issuers for a reason — they profit from your mistakes."
                       ],
                       examplesByAge: [
                        .youngTeen: "You owe $500 on a credit card at 20% APR. If you only pay the minimum ($15/month), you'd pay for 4+ years and owe $300 in pure interest.",
                        .midTeen: "Buy now pay later sounds free but often has deferred interest — if you miss one payment they charge all the interest retroactively.",
                        .olderTeen: "Balance transfers: 0% promo ends, remaining balance hit with full APR retroactively in some cases. Always read the fine print on introductory offers."
                       ]),
                Lesson(id: "cc_06", title: "Predatory Lending", subtitle: "Traps designed for you", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Some places lend money at insane rates that trap people in debt forever. Payday loans, buy-now-pay-later, rent-to-own stores.",
                        .midTeen: "Payday loans: 400%+ APR. They're designed to trap borrowers in cycles of debt. Never use them. Credit unions are the alternative.",
                        .olderTeen: "Payday lending: 391% average APR. 80% of loans rolled over. Demographically targets low-income, minorities. CFPB regulations vary by state. Alternatives: credit unions, community banks, emergency funds."
                       ],
                       examplesByAge: [
                        .youngTeen: "Payday loan: borrow $200, pay back $240 in 2 weeks. If you can't, roll it over. In 6 months you've paid $200 in fees and still owe $200.",
                        .midTeen: "Rent-to-own a $500 TV: $50/month for 18 months = $900 total. You paid $400 extra for that TV. That's predatory pricing.",
                        .olderTeen: "Buy Now Pay Later (Klarna, Afterpay) targets impulse purchases. Can hurt credit if missed. Often no grace period. Read terms — deferred interest clauses."
                       ]),
                Lesson(id: "cc_07", title: "Identity Theft", subtitle: "Protect your financial identity", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Someone stealing your personal info can open credit cards in your name and ruin your credit before you even know.",
                        .midTeen: "Identity theft can destroy a credit score you haven't even built yet. Teens are actually prime targets because they rarely check credit reports.",
                        .olderTeen: "Freeze credit at all 3 bureaus (Equifax, Experian, TransUnion) — free, instant online. Check annualcreditreport.com free weekly. Place fraud alert if compromised."
                       ],
                       examplesByAge: [
                        .youngTeen: "Someone got your SSN, opened 5 credit cards, maxed them all, disappeared. You find out at 18 when you try to rent an apartment. It happens.",
                        .midTeen: "Freeze your credit at all 3 bureaus now — it's free. Means nobody can open new accounts in your name without you unfreezing it.",
                        .olderTeen: "Credit freeze vs fraud alert: freeze prevents new accounts, fraud alert requires lender verification. Freeze is stronger. Monitor with Credit Karma (Equifax/TransUnion) and Experian app."
                       ]),
                Lesson(id: "cc_08", title: "Getting Out of Debt", subtitle: "Avalanche vs snowball — which wins?", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "If you're in debt, there are two proven strategies to get out. One saves more money. One keeps you more motivated. Both work far better than just paying minimums forever.",
                        .midTeen: "Debt avalanche: pay minimums on all, attack highest interest rate first — saves the most money. Debt snowball: pay minimums on all, attack smallest balance first — wins psychologically. Both beat doing nothing.",
                        .olderTeen: "Avalanche is mathematically optimal — minimizes total interest paid. Snowball is behaviorally optimal — momentum from quick wins increases follow-through. Research shows snowball may produce better real-world outcomes due to behavioral factors. Hybrid: start with snowball for momentum, switch to avalanche once motivated."
                       ],
                       examplesByAge: [
                        .youngTeen: "You have a $200 credit card at 20% APR and a $1,000 student loan at 5%. Avalanche: pay credit card first — costs most per dollar. Snowball: pay $200 credit card first — quick win, feel momentum.",
                        .midTeen: "Avalanche on 3 debts — credit card 24%, car loan 7%, student loan 5%: throw every extra dollar at the credit card. Once cleared, roll that full payment amount to the car loan. Waterfall effect — each payoff accelerates the next.",
                        .olderTeen: "Debt consolidation: personal loan at 10% to pay off 5 credit cards at 22% reduces rate and simplifies payments. Check origination fees — sometimes net negative. Balance transfers: 0% promo works if you'll pay full balance before promo ends. Deferred interest clauses: missing end date triggers retroactive interest on original full amount."
                       ]),
                Lesson(id: "cc_09", title: "How Lenders Actually Decide", subtitle: "The 5 Cs of credit", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Banks don't just check your credit score. They look at 5 things to decide if they'll lend you money and how much interest to charge.",
                        .midTeen: "The 5 Cs of credit: Character (credit history), Capacity (income to repay), Capital (savings and assets), Conditions (loan purpose and economy), Collateral (asset securing the loan). Score is just one signal.",
                        .olderTeen: "TILA (Truth in Lending Act) requires lenders to disclose APR, total cost of credit, and all fees before signing. Right of rescission: you can back out of home equity loans within 3 business days. CFPB enforces consumer lending protections — file complaints at consumerfinance.gov."
                       ],
                       examplesByAge: [
                        .youngTeen: "Even with a good credit score, a lender might deny a big loan if your income is too low to realistically repay it. Score is just one piece of the picture.",
                        .midTeen: "Secured vs unsecured loans: secured (mortgage, car loan) use an asset as collateral — you get lower rates because the lender can take the asset if you stop paying. Unsecured (credit cards, personal loans) — no collateral, higher rates.",
                        .olderTeen: "Debt-to-income ratio (DTI): total monthly debt payments divided by gross monthly income. Most lenders require DTI < 43%. Front-end housing ratio < 28%. These hard limits exist regardless of credit score. Understanding underwriting criteria lets you prepare your application to maximize approval odds."
                       ])
            ]
        )
        
        // MARK: World 5 - First Job
        static let firstJob = World(
            id: "first_job",
            name: "First Job",
            subtitle: "Get hired and paid right",
            accentColor: EcilyDesign.Colors.jobOrange,
            backgroundColor: Color(hex: "#1A0D05"),
            secondaryColor: Color(hex: "#F97316"),
            unlockLevel: 1,
            sceneType: .firstJob,
            lessons: [
                Lesson(id: "fj_01", title: "Resume That Gets Hired", subtitle: "Build yours in 20 minutes", xpReward: 150, coinReward: 40, duration: 15, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .resumeBuilder,
                       contentByAge: [
                        .youngTeen: "A resume is a one-page document that shows a boss why they should hire you. It lists what you've done and what you're good at.",
                        .midTeen: "Your resume is your first impression. It should be one page, clean, with strong action verbs, and tailored to each job.",
                        .olderTeen: "Resume optimization: ATS keyword matching, quantified achievements, functional vs chronological format, tailored objectives, clean formatting that passes both ATS and human review."
                       ],
                       examplesByAge: [
                        .youngTeen: "Even if you've never had a job, you can list school clubs, volunteer work, skills like coding or languages, and awards.",
                        .midTeen: "Instead of 'I helped customers' write 'Assisted 50+ customers daily in fast-paced retail environment.' Action verbs + specifics = stronger resume.",
                        .olderTeen: "Quantify everything: 'Managed social media' vs 'Grew Instagram following 40% to 2,300 followers in 6 months through strategic content.' The second gets interviews."
                       ]),
                Lesson(id: "fj_02", title: "Nail the Interview", subtitle: "Practice makes perfect", xpReward: 175, coinReward: 45, duration: 15, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .mockInterview,
                       contentByAge: [
                        .youngTeen: "Interviews are conversations where you show why you're the right person for the job. Be honest, enthusiastic, and ask questions.",
                        .midTeen: "STAR method: Situation, Task, Action, Result. Use it for behavioral questions. Research the company beforehand. Ask thoughtful questions.",
                        .olderTeen: "Behavioral interviewing: STAR responses, quantified examples, cultural fit assessment. Research: recent news, company values, role requirements. Questions to ask: team structure, success metrics, growth."
                       ],
                       examplesByAge: [
                        .youngTeen: "'Tell me about yourself' answer: Your name, grade, one thing you're passionate about, why you want this specific job. Keep it 60 seconds.",
                        .midTeen: "'Tell me about a challenge you overcame': Situation (I had two deadlines clash), Task (complete both), Action (I prioritized and communicated), Result (both submitted on time, got A).",
                        .olderTeen: "Negotiate from offer stage not application. Know market rates (Glassdoor, Levels.fyi, LinkedIn Salary). BATNA — always have another option before negotiating."
                       ]),
                Lesson(id: "fj_03", title: "Your First Paycheck", subtitle: "Decode where your money went", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .paycheck,
                       contentByAge: [
                        .youngTeen: "Your first paycheck will be smaller than you expect. Federal tax, state tax, and FICA all come out before you see anything.",
                        .midTeen: "Gross vs net pay. Gross = what you earned. Net = what you take home after taxes, FICA, and any deductions.",
                        .olderTeen: "Paycheck line items: gross wages, federal withholding, SS tax (6.2%), Medicare (1.45%), state withholding, 401k contribution, health insurance premium, HSA contribution."
                       ],
                       examplesByAge: [
                        .youngTeen: "Earn $500 gross. After FICA ($38.25), federal tax (~$60), state tax (varies): take home might be $380-420. That's normal.",
                        .midTeen: "If CA resident earning $2,000/month: FICA (~$153), fed tax (~$200), CA tax (~$60) = take home ~$1,587. Your effective tax rate is about 20%.",
                        .olderTeen: "401k contributions reduce taxable income. Health insurance premiums often pre-tax (saves marginal rate). FSA/HSA also pre-tax. Optimize pre-tax benefits to maximize net pay."
                       ]),
                Lesson(id: "fj_04", title: "Minimum Wage in Your State", subtitle: "Know your rights", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Every state has a minimum — the least your boss can pay you per hour. Know what it is so you don't get underpaid.",
                        .midTeen: "Federal minimum is $7.25 but many states are higher. Know your state's rate. You have the right to be paid at least this much.",
                        .olderTeen: "Minimum wage varies by state, city, and industry. Tipped minimum wage differs ($2.13 federal but states vary). Know your state's youth wage (some states allow lower rate for under 20)."
                       ],
                       examplesByAge: [
                        .youngTeen: "California's minimum wage is more than double the federal \(FinancialFacts.federalMinimumWage), which is all Texas requires. Same job, same hours — hundreds of dollars more per month in California. Where you live matters.",
                        .midTeen: "If a boss pays you $7.25 in California, that's illegal. You can report to your state labor board. You have protection.",
                        .olderTeen: "Living wage vs minimum wage: MIT Living Wage Calculator shows actual cost of living by county. Minimum wage is often below living wage in major metros."
                       ]),
                Lesson(id: "fj_05", title: "Side Hustles", subtitle: "Multiple income streams", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "A side hustle is making extra money outside of a regular job. Selling stuff, lawn care, tutoring, content creation.",
                        .midTeen: "Side hustles generate additional income and diversify your earnings. Some grow into full businesses. Tax implications: you're self-employed.",
                        .olderTeen: "Side income is Schedule C self-employment. Subject to self-employment tax (15.3%) on top of income tax. Track all expenses — equipment, home office (pro-rated), mileage."
                       ],
                       examplesByAge: [
                        .youngTeen: "Reselling sneakers, mowing lawns, tutoring classmates, selling art online, being a pet sitter — all real ways teens make extra money.",
                        .midTeen: "Freelance graphic design, social media management, photography, tutoring ($25-50/hr for SAT), content creation — all scalable side income.",
                        .olderTeen: "Side hustle → LLC → tax optimization. Sole proprietor vs LLC: liability protection + tax flexibility. Quarterly estimated taxes required when earning over $1k/year self-employed."
                       ]),
                Lesson(id: "fj_06", title: "Negotiating Your Pay", subtitle: "Ask and you shall receive", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .mockInterview,
                       contentByAge: [
                        .youngTeen: "You can ask for more money. Most people never ask — but asking nicely and professionally usually works.",
                        .midTeen: "Always negotiate. The first offer is rarely the best. Know your market rate, have a number in mind, and be confident asking for it.",
                        .olderTeen: "Negotiation: never give first number, always anchor high, negotiate total comp (salary + equity + benefits + PTO), get offer in writing, 24-48hr decision window is standard."
                       ],
                       examplesByAge: [
                        .youngTeen: "Boss offers $12/hour. You can say: 'I'm really excited about this opportunity. Based on my research and the responsibilities, would $13.50 be possible?' Simple. Respectful. Works.",
                        .midTeen: "Research Glassdoor for market rate. Come with data: 'Based on my research, roles like this in this area typically pay $X. I was hoping for $Y.' Data removes emotion.",
                        .olderTeen: "Never accept verbal offers. Get written offers. Negotiate signing bonus if base is fixed. Ask about review timeline for raise eligibility. Counter once firmly, then decide."
                       ]),
                Lesson(id: "fj_07", title: "Gig Economy Taxes", subtitle: "DoorDash, Uber, freelance — don't get blindsided", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .taxCalculator,
                       contentByAge: [
                        .youngTeen: "Working for DoorDash, Uber Eats, or doing freelance work means you're self-employed. Nobody takes taxes out for you — that's YOUR job now. Ignore it and get a nasty surprise in April.",
                        .midTeen: "Gig workers are 1099 contractors. You owe self-employment tax (15.3%) PLUS regular income tax on every dollar earned. You must pay quarterly estimated taxes — April, June, September, and January.",
                        .olderTeen: "Self-employment tax: 15.3% (12.4% Social Security + 2.9% Medicare) on net self-employment income. Half is deductible above-the-line. Quarterly estimated taxes via Form 1040-ES. Schedule C for income reporting and business expense deductions."
                       ],
                       examplesByAge: [
                        .youngTeen: "Earn $3,000 on DoorDash over summer. Think you keep it all? You actually owe ~$460 in self-employment tax alone, plus income tax on top. Save 25-30% of every gig paycheck or you'll owe in April with nothing left.",
                        .midTeen: "Deductible gig expenses: mileage (the IRS standard mileage rate — roughly 70¢/mile, updated yearly), phone bill (% used for work), insulated delivery bags, parking fees. These reduce your taxable income. Track every expense — it adds up to hundreds saved at tax time.",
                        .olderTeen: "IRS safe harbor: pay 90% of current year tax OR 100% of prior year tax in quarterly installments to avoid underpayment penalty. The SE Tax Deduction (half of SE tax reduces your AGI) partially offsets the burden. Apps like QuickBooks Self-Employed and Keeper Tax automate expense tracking for gig workers."
                       ])
            ]
        )
        
        // MARK: World 6 - Crypto Zone
        static let cryptoZone = World(
            id: "crypto_zone",
            name: "Crypto Zone",
            subtitle: "Understand digital money",
            accentColor: EcilyDesign.Colors.cryptoNeon,
            backgroundColor: Color(hex: "#020A10"),
            secondaryColor: EcilyDesign.Colors.cryptoPurple,
            unlockLevel: 6,
            sceneType: .cryptoZone,
            lessons: [
                Lesson(id: "cz_01", title: "What Is Blockchain?", subtitle: "The technology behind it all", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Blockchain is a digital ledger that records transactions. Nobody can change it. Nobody owns it. Everyone can see it.",
                        .midTeen: "Blockchain is a distributed ledger — thousands of computers keep the same record. No bank or government controls it. That's the point.",
                        .olderTeen: "Blockchain: distributed ledger technology using cryptographic hashing and consensus mechanisms (PoW, PoS) to achieve trustless, immutable transaction records without central authority."
                       ],
                       examplesByAge: [
                        .youngTeen: "Imagine a Google Doc that thousands of people can read but nobody can edit or delete. Every Bitcoin transaction is recorded on that Doc.",
                        .midTeen: "When you send Bitcoin, the transaction is broadcast to thousands of computers that all verify and record it simultaneously. No bank needed.",
                        .olderTeen: "SHA-256 hashing makes each block cryptographically dependent on the previous one. Altering any transaction requires recomputing every subsequent block simultaneously across 51%+ of network — practically impossible."
                       ]),
                Lesson(id: "cz_02", title: "Bitcoin vs Ethereum", subtitle: "The two giants explained", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Bitcoin is digital gold — a store of value. Ethereum is more like a platform where developers build apps and programs.",
                        .midTeen: "Bitcoin: digital store of value, limited supply (21 million). Ethereum: programmable blockchain powering DeFi, NFTs, smart contracts.",
                        .olderTeen: "Bitcoin: UTXO model, PoW, 21M supply cap, digital gold narrative. Ethereum: account model, PoS post-merge, gas fees, programmable via Solidity. Competing and complementary value propositions."
                       ],
                       examplesByAge: [
                        .youngTeen: "Bitcoin = the digital version of gold you save. Ethereum = the digital version of the internet people build on.",
                        .midTeen: "If Bitcoin is the dollar, Ethereum is like Venmo's network — built on infrastructure, used for apps and transactions.",
                        .olderTeen: "ETH Layer 2s (Arbitrum, Optimism, Base) solve the scalability trilemma. Bitcoin Lightning Network for micropayments. Different technical architectures reflect different design goals."
                       ]),
                Lesson(id: "cz_03", title: "Crypto vs Stocks", subtitle: "Know the difference", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Stocks are pieces of real companies with real earnings. Crypto is different — its value depends on what people believe it's worth.",
                        .midTeen: "Stocks: backed by company earnings, regulated, established history. Crypto: no earnings backing, less regulated, volatile, new asset class.",
                        .olderTeen: "Equities: intrinsic value from DCF analysis, dividends, book value. Crypto: no cash flow, valued on utility/adoption/scarcity/speculation. Correlation to equities increasing over time."
                       ],
                       examplesByAge: [
                        .youngTeen: "Apple stock is worth something because Apple makes real money selling iPhones. Bitcoin is worth what people agree it's worth — no company behind it.",
                        .midTeen: "Apple stock dropped 30% in 2022 — scary. Bitcoin dropped 75% that same year. Same bear market, completely different magnitude. That's the risk difference.",
                        .olderTeen: "Efficient market hypothesis applies weakly to crypto (less institutional analysis, more retail). Higher alpha potential but also higher fraud risk. Regulatory risk is existential."
                       ]),
                Lesson(id: "cz_04", title: "Volatility & Risk", subtitle: "Why crypto is different", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Crypto can go up 50% or down 50% in a week. It's exciting but also dangerous. Never invest money you can't afford to lose.",
                        .midTeen: "Bitcoin 2021: $69k. 2022: $16k. 75% drop. 2024: $73k. This volatility is normal for crypto — stomach it or don't invest.",
                        .olderTeen: "Crypto volatility: Bitcoin realized volatility ~60% annualized vs S&P 500 ~15%. Position sizing critical — most advisors recommend <5% of portfolio in crypto even for believers."
                       ],
                       examplesByAge: [
                        .youngTeen: "If you put your car savings ($2,000) into crypto and it drops 70%, you've got $600. Only invest what you'd be okay losing completely.",
                        .midTeen: "Rule: never invest in crypto money you need in the next 5 years. It might be down exactly when you need it.",
                        .olderTeen: "Correlation breakdown during liquidity crises — 2022 showed crypto correlating with NASDAQ in downturns. Diversification benefit disappears exactly when you need it."
                       ]),
                Lesson(id: "cz_05", title: "NFTs — What Went Wrong", subtitle: "The lesson everyone learned", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "NFTs were digital art files that people paid millions for. Then the market crashed 97%. Here's why it happened and what to learn.",
                        .midTeen: "NFT mania 2021-2022: speculation, celebrity hype, zero utility. Bored Ape Yacht Club down 90%+. Good lesson in bubble dynamics.",
                        .olderTeen: "NFT bubble: artificial scarcity + speculative mania + celebrity FOMO + wash trading inflated volumes. Fundamental value analysis vs Greater Fool Theory."
                       ],
                       examplesByAge: [
                        .youngTeen: "People paid $100k for a picture of a cartoon ape. Then nobody wanted them anymore. The lesson: hype is not value.",
                        .midTeen: "NFT lesson: when celebrities you follow start promoting investments, it usually means the smart money is already out and you're the exit liquidity.",
                        .olderTeen: "Greater Fool Theory in practice: value derived entirely from finding someone to pay more. NFTs had no cash flows, no utility for most holders. Classic speculative mania playbook."
                       ]),
                Lesson(id: "cz_06", title: "Crypto Strategy", subtitle: "Understand it before you can trade it", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Here's the truth: you can't legally open a crypto exchange account until you're 18 — and that's fine. The smartest move right now is understanding how it works, so IF you ever invest, you already know the risks before a single dollar is at stake.",
                        .midTeen: "You can't legally trade crypto until 18 (exchanges are required to verify age). Use these years to learn the principles: position sizing (most advisors say 5% of a portfolio max), why long-term holders beat traders, why people stick to BTC/ETH over hyped altcoins, and how scams work.",
                        .olderTeen: "If you're 18+ and choose to invest: small allocation (≤5%), long-term hold, BTC/ETH over speculative altcoins. Tax note: held >1 year qualifies for long-term capital gains rates. Security: 2FA everywhere, never share a seed phrase, self-custody via hardware wallet for significant amounts. Under 18? None of this is available to you yet — and waiting costs you nothing."
                       ],
                       examplesByAge: [
                        .youngTeen: "Practice without money: pick a pretend amount, 'invest' it in Bitcoin on paper, and check it once a month for six months. You'll feel the wild swings — and learn the lesson — without risking a dollar you can't get back.",
                        .midTeen: "Paper-trade a $50/month DCA plan and watch how your average cost changes as prices swing. Learn the safety rules now: 2FA on everything, never share a seed phrase, and 'guaranteed returns' always means scam. When you're 18 you'll be ready — most adults who lost money in crypto skipped this step.",
                        .olderTeen: "Tax loss harvesting in crypto (no wash sale rule currently). A Roth IRA can hold spot Bitcoin ETFs for tax-free growth. On-chain self-custody vs custodial exchange risk — exchanges have collapsed and taken customer funds with them (FTX, Celsius)."
                       ])
            ]
        )
        
        // MARK: World 7 - Real Estate
        static let realEstate = World(
            id: "real_estate",
            name: "Real Estate",
            subtitle: "Build through property",
            accentColor: EcilyDesign.Colors.realEstateBrown,
            backgroundColor: Color(hex: "#0D0A05"),
            secondaryColor: Color(hex: "#A16207"),
            unlockLevel: 5,
            sceneType: .realEstate,
            lessons: [
                Lesson(id: "re_01", title: "Renting vs Buying", subtitle: "The real math", xpReward: 125, coinReward: 30, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Renting = paying someone else for a place to live. Buying = you own it and build wealth over time. Both have pros and cons.",
                        .midTeen: "Buying builds equity. Renting gives flexibility. The real answer depends on how long you'll stay, your down payment, and the local market.",
                        .olderTeen: "Price-to-rent ratio analysis: areas above 20x favor renting. Transaction costs (6-8%) mean you need 5+ years to break even buying vs renting + investing the difference."
                       ],
                       examplesByAge: [
                        .youngTeen: "Rent a $1,500/month apartment vs buy a $300k house with $1,800/month mortgage. Buying builds equity but costs more upfront and you're responsible for repairs.",
                        .midTeen: "If you'll move in 3 years: rent. If you'll stay 7+ years in the same city: buying often wins. Rule of thumb only — always run the math.",
                        .olderTeen: "NYT Rent vs Buy calculator: accounts for opportunity cost of down payment, property taxes, maintenance (1-2% annually), appreciation, and tax deductions."
                       ]),
                Lesson(id: "re_02", title: "How Mortgages Work", subtitle: "The biggest loan you'll ever take", xpReward: 125, coinReward: 30, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "A mortgage is a giant loan to buy a house. You pay it back over 15-30 years with interest. The house is collateral — miss payments and you lose it.",
                        .midTeen: "Mortgage basics: principal + interest + PMI (if < 20% down) + property taxes + insurance (PITI). 30-year fixed is most common.",
                        .olderTeen: "Fixed vs ARM: fixed predictable, ARM lower initial rate with risk. Amortization front-loads interest — in year 1 of a 30yr mortgage, 80%+ of payment is interest. Points, origination fees, APR vs rate."
                       ],
                       examplesByAge: [
                        .youngTeen: "Borrow $250k at 6% for 30 years: $1,499/month. Total paid: $539,640. You pay $289,640 in interest alone. Understanding this changes how you think about big purchases.",
                        .midTeen: "$300k mortgage at 7% vs 6%: $332/month difference. Over 30 years: $119,520 more. A half-point difference in rate matters enormously.",
                        .olderTeen: "DTI (debt-to-income) ratio: most lenders require < 43%. Front-end ratio (housing costs/income) < 28%. Pre-approval ≠ pre-qualification. Lock rate when market volatile."
                       ]),
                Lesson(id: "re_03", title: "Down Payments", subtitle: "How much do you actually need?", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "A down payment is the chunk of cash you pay upfront when buying a house. More down = smaller loan = less interest.",
                        .midTeen: "Down payment options: 3% conventional, 3.5% FHA, 0% VA/USDA. Less than 20% means paying PMI (~0.5-1% annually) until you hit 20% equity.",
                        .olderTeen: "Down payment tradeoffs: larger down = lower rate, no PMI, less interest. But opportunity cost of capital deployed in illiquid real estate vs market. First-time buyer programs vary by state."
                       ],
                       examplesByAge: [
                        .youngTeen: "20% on a $300k house = $60,000 upfront. 3% = $9,000. Lower upfront means higher monthly payment and an extra PMI charge until you build equity.",
                        .midTeen: "FHA loan: 3.5% down on $250k = $8,750. But you pay MIP (mortgage insurance premium) which is expensive. Good for first-time buyers who can't save 20%.",
                        .olderTeen: "Down payment assistance programs by state (often 0-3% grants/forgivable loans for first-time buyers). Income limits apply. Research your state housing finance agency."
                       ]),
                Lesson(id: "re_04", title: "Building Equity", subtitle: "Your property working for you", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Equity is how much of your home you actually own. As you pay the mortgage and the home gains value, your equity grows.",
                        .midTeen: "Equity = home value - mortgage balance. It grows through payments and appreciation. Can be accessed via HELOC or cash-out refinance.",
                        .olderTeen: "Equity building: amortization (slow initially), appreciation, principal paydown. HELOCs and HELs access equity. Cash-out refi resets amortization clock — analyze carefully."
                       ],
                       examplesByAge: [
                        .youngTeen: "Buy $300k house, put 20% down ($60k equity). After 5 years of payments + appreciation to $330k = maybe $90k equity. Sold = $90k profit (minus fees).",
                        .midTeen: "Equity is like forced savings. Every mortgage payment builds it. Rising home prices multiply it. That's why homeowners' net worth averages 40x renters'.",
                        .olderTeen: "Leveraged return on equity: 20% down on $300k = $60k invested. House appreciates 5% = $15k gain. Return on your $60k = 25%. Leverage amplifies both gains and losses."
                       ]),
                Lesson(id: "re_05", title: "First Apartment Budget", subtitle: "Can you actually afford it?", xpReward: 125, coinReward: 30, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .budgetSlider,
                       contentByAge: [
                        .youngTeen: "Living on your own costs way more than just rent. Add utilities, food, transport, internet, and everything else — it adds up fast.",
                        .midTeen: "True cost of first apartment: rent + utilities + renters insurance + groceries + transport + internet + laundry + furnishing. Budget everything before signing.",
                        .olderTeen: "First apartment financial planning: PITI or rent + utilities (~$150-300), renters insurance (~$15/mo), 3 months expenses emergency fund before move-in, security deposit (1-2 months rent), moving costs."
                       ],
                       examplesByAge: [
                        .youngTeen: "Rent $1,200. Utilities $100. Groceries $200. Phone $50. Internet $50. Transport $100. Entertainment $100. Total: $1,800/month minimum. Need to earn $5,400/month (30% rule) to afford it.",
                        .midTeen: "The 30% rule: housing should be max 30% of gross income. To afford $1,500/month rent: need $60k/year ($5k/month gross). That's the math.",
                        .olderTeen: "Rent-to-income ratio, security deposits, renters insurance (protect your stuff, required by many landlords), lease terms, subletting clauses, renters rights by state."
                       ]),
                Lesson(id: "re_06", title: "Real Estate Investing", subtitle: "Beyond your first home", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Real estate investing means buying properties to rent out or sell for profit. REITs let you invest in real estate without buying property.",
                        .midTeen: "Rental properties, house hacking, REITs, real estate crowdfunding. Each has different capital requirements, risk profiles, and time commitment.",
                        .olderTeen: "Cap rate analysis, cash-on-cash return, 1% rule, NOI, DSCR. REITs: diversified, liquid, taxed as ordinary income. Direct ownership: tax advantages (depreciation, 1031 exchange), illiquid, management intensive."
                       ],
                       examplesByAge: [
                        .youngTeen: "Buy a REIT with $100 and earn dividends from hundreds of properties. No landlord headaches. Real estate returns without owning property.",
                        .midTeen: "House hacking: buy a duplex, live in one unit, rent the other. Renters pay your mortgage. You build equity while living nearly free.",
                        .olderTeen: "1% rule: monthly rent should be ≥1% of purchase price. $200k property → $2k+/month rent. 1031 exchange defers capital gains on property sales indefinitely."
                       ])
            ]
        )
        
        // MARK: World 8 - Money Mindset
        static let mindset = World(
            id: "money_mindset",
            name: "Money Mindset",
            subtitle: "Think like the wealthy",
            accentColor: EcilyDesign.Colors.mindsetViolet,
            backgroundColor: Color(hex: "#0A050F"),
            secondaryColor: Color(hex: "#7C3AED"),
            unlockLevel: 7,
            sceneType: .mindset,
            lessons: [
                Lesson(id: "mm_01", title: "Behavioral Finance", subtitle: "Why we make dumb money decisions", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Our brains make us bad at money decisions. We're wired to want things NOW even when waiting is smarter.",
                        .midTeen: "Behavioral finance studies why people make irrational financial decisions. Loss aversion, recency bias, herd mentality — you need to know these.",
                        .olderTeen: "Kahneman's System 1 vs System 2 thinking applied to finance. Loss aversion (Tversky): losses feel 2x worse than equivalent gains feel good. Implications for portfolio management."
                       ],
                       examplesByAge: [
                        .youngTeen: "Why you'll pay $20 to not lose $20 but won't walk 10 minutes to save $20 on a purchase. Loss hurts more than gain feels good.",
                        .midTeen: "Panic selling during COVID crash (March 2020) then buying back at the top — classic recency bias. The market recovered 70% in one year.",
                        .olderTeen: "Disposition effect: holding losers too long (avoid realizing loss) selling winners too early (lock in gains). Exact opposite of tax-optimal strategy."
                       ]),
                Lesson(id: "mm_02", title: "Lifestyle Inflation", subtitle: "The trap nobody talks about", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "As people earn more, they spend more. The person earning $100k can be just as broke as someone earning $30k if they upgrade everything.",
                        .midTeen: "Lifestyle inflation: every raise gets eaten by a nicer apartment, better car, more expensive nights out. Net worth stays the same despite higher income.",
                        .olderTeen: "Parkinson's Law applied to income: expenses rise to meet income. Automate savings increases with every raise before lifestyle upgrades. Hedonic adaptation makes upgrades temporary happiness."
                       ],
                       examplesByAge: [
                        .youngTeen: "Get a raise from $12 to $15/hour? The temptation is to spend the extra $3/hour. Instead invest half of every raise automatically.",
                        .midTeen: "New job pays $20k more? Lifestyle creep: nicer apartment ($500 more/month), new car ($400/month), more eating out ($300/month) = $1,200/month extra spending. Net zero.",
                        .olderTeen: "50% rule: save/invest 50% of every raise or bonus automatically. You lived without it before — keep living without it. Frugality multiplied by income = wealth."
                       ]),
                Lesson(id: "mm_03", title: "Delayed Gratification", subtitle: "The one skill that predicts wealth", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "The ability to wait for a bigger reward instead of taking a smaller one now is the biggest predictor of financial success. Literally.",
                        .midTeen: "The Stanford marshmallow study: kids who waited had better life outcomes decades later. Financial success = waiting to spend, investing first.",
                        .olderTeen: "Hyperbolic discounting: humans irrationally overvalue present rewards vs future ones. Design your environment to make future-you the default (automation, removal of temptation, commitment devices)."
                       ],
                       examplesByAge: [
                        .youngTeen: "Spend $100 now on stuff vs invest $100. At 18, invested $100 becomes $2,500 by retirement. Same $100, completely different outcome based on waiting.",
                        .midTeen: "Delayed gratification isn't about suffering — it's about deciding consciously. Buy the cheaper version now, invest the difference, buy the premium version later with investment gains.",
                        .olderTeen: "Commitment devices (automated investing, separate high-yield accounts for goals, credit card cooling-off periods) make delayed gratification automatic rather than willpower-dependent."
                       ]),
                Lesson(id: "mm_04", title: "Financial Goal Setting", subtitle: "Dreams need numbers", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "A financial goal isn't 'I want to save money.' It's 'I will save $50/month to have $600 for a new phone in 12 months.' Specific goals work. Vague ones don't.",
                        .midTeen: "SMART financial goals: Specific, Measurable, Achievable, Relevant, Time-bound. Break big goals into monthly saving targets.",
                        .olderTeen: "Goal hierarchy: immediate (< 1yr, HYSA), short-term (1-5yr, bonds/CDs), long-term (5yr+, equities). Goal-based investing aligns risk tolerance with time horizon."
                       ],
                       examplesByAge: [
                        .youngTeen: "Bad goal: save money. Good goal: save $30/month for 8 months to buy AirPods Pro ($240) by Christmas.",
                        .midTeen: "Reverse engineer goals: want $10k for college expenses in 3 years? Need to save $278/month. Can't afford it? Adjust the goal or the timeline.",
                        .olderTeen: "Coast FIRE calculation: amount needed at target age where compound growth alone reaches retirement number. Minimum savings rate to coast = powerful motivator."
                       ]),
                Lesson(id: "mm_05", title: "Scarcity vs Abundance", subtitle: "How you think about money changes everything", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Scarcity mindset: there's never enough. Abundance mindset: money is a skill you can learn and grow. One leads to fear, one leads to wealth.",
                        .midTeen: "People with scarcity mindset make worse financial decisions — tunnel vision on immediate needs. Abundance mindset allows for long-term planning.",
                        .olderTeen: "Mullainathan & Shafir 'Scarcity' research: cognitive bandwidth consumed by financial scarcity leads to worse decision-making across domains. Poverty is partially self-reinforcing through mental bandwidth depletion."
                       ],
                       examplesByAge: [
                        .youngTeen: "Fear of being broke makes people do things that keep them broke (payday loans, lottery, avoiding savings because 'what's the point'). Learning changes the cycle.",
                        .midTeen: "Abundance mindset: 'I don't have money now but I'm learning to build it.' Scarcity mindset: 'I'll never have money.' One is a plan, one is a prison.",
                        .olderTeen: "Financial education as bandwidth restoration: when people understand financial systems, they make better decisions independent of income level. That's literally what Ecily is designed to do."
                       ]),
                Lesson(id: "mm_07", title: "Know Your Consumer Rights", subtitle: "The agencies that protect your money", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "When a company cheats you financially, you have real power to fight back. There are government agencies designed specifically to protect people like you.",
                        .midTeen: "Three agencies protect your financial rights: CFPB (Consumer Financial Protection Bureau) for banking and credit, FTC (Federal Trade Commission) for fraud and scams, and your state's attorney general for local violations.",
                        .olderTeen: "CFPB jurisdiction: banks, credit unions, credit card companies, debt collectors, mortgage servicers. FCRA (Fair Credit Reporting Act) gives you the right to dispute inaccurate credit report items — bureaus have 30 days to investigate. FDCPA limits how debt collectors can contact you. Chargebacks via your card issuer are a powerful and underused consumer tool."
                       ],
                       examplesByAge: [
                        .youngTeen: "Company won't refund your money after a scam? File a complaint at cfpb.gov — companies respond because regulators are watching. It actually works, and it's free.",
                        .midTeen: "Inaccurate item on your credit report? Write a dispute letter to that bureau. They have 30 days to investigate and must remove it if they can't verify it. Free. Powerful. Required by federal law.",
                        .olderTeen: "Chargeback process: contact your card issuer, file dispute, issuer contacts merchant, merchant has 45 days to respond with evidence. Win rate for clear fraud: very high. For service disputes: document everything beforehand. Credit card chargebacks are a consumer protection right, not a favor the bank is doing you."
                       ]),
                Lesson(id: "mm_08", title: "How the Economy Affects Your Money", subtitle: "Inflation, interest rates, recessions — decoded", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Big economic events affect your money even when you're not paying attention. Inflation means your money buys less. High interest rates mean borrowing costs more. This stuff matters to you personally.",
                        .midTeen: "The Federal Reserve controls interest rates to manage inflation. When inflation is high, the Fed raises rates — making borrowing expensive, slowing spending, cooling prices. This directly changes your savings APY and loan rates.",
                        .olderTeen: "Fed policy transmission mechanism: rate hikes → higher HYSA APY, higher mortgage rates, lower bond prices, lower stock valuations (via higher discount rate). Recession: two consecutive quarters of negative GDP growth. Personal finance recession playbook: build cash reserves, avoid new variable-rate debt, hold investments — don't panic sell."
                       ],
                       examplesByAge: [
                        .youngTeen: "When inflation hit 8% in 2022, $100 of groceries cost $108 one year later. Your savings had to earn 8% just to stay even. That's why inflation is called 'the silent tax' — it steals from you without asking.",
                        .midTeen: "Fed raised rates 2022-2023: mortgage rates went from 3% to 7.5%. Someone buying a $300k house in 2023 paid $600 more per month than in 2021. Same house. Same loan. $600/month more just because of Fed policy.",
                        .olderTeen: "Yield curve inversion (short-term rates exceeding long-term) has preceded every US recession since the 1970s. Not a guarantee but a historically reliable signal. Dollar-cost averaging through recessions historically produces excellent long-term returns — investors who held through March 2020 COVID crash recovered fully within 12 months."
                       ]),
                Lesson(id: "mm_09", title: "Build Your Financial Plan", subtitle: "Connect all the dots", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "A financial plan puts all your money goals in one place — income, savings, investments, debt, insurance — all working together toward what you actually want in life.",
                        .midTeen: "A complete financial plan covers: income and budgeting, emergency fund, debt payoff strategy, insurance coverage, investment allocation, and retirement savings. Most people have maybe two of these in place.",
                        .olderTeen: "Financial planning components: net worth statement, cash flow analysis, insurance coverage audit, tax minimization strategy, investment policy statement, estate basics (beneficiaries, will). Fiduciary standard: a fiduciary advisor is legally required to act in your best interest — fee-only CFP vs commission-based broker are fundamentally different relationships."
                       ],
                       examplesByAge: [
                        .youngTeen: "The order of operations: (1) basic budget, (2) $1,000 emergency fund, (3) eliminate high-interest debt, (4) invest for retirement. In that exact order. Each step makes the next one possible.",
                        .midTeen: "Financial order of operations: employer 401k match first (instant 100% return), then high-interest debt, then Roth IRA max, then taxable investing. Most people skip to step 4 without doing 1-3 — that's a mistake.",
                        .olderTeen: "When hiring a financial advisor, ask: 'Are you a fiduciary at all times?' If not, they can legally recommend products that benefit them at your expense. Fee-only fiduciary CFPs charge hourly or flat fee — no commissions, no hidden incentives."
                       ]),
                Lesson(id: "mm_10", title: "Finding Trustworthy Financial Info", subtitle: "Don't get played by FinTok", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Anyone can call themselves a financial expert on TikTok. Learning to spot trustworthy sources is how you protect your money from bad advice — and there is a lot of bad advice out there.",
                        .midTeen: "Evaluate financial information by: credentials (CFP, CPA, CFA), conflicts of interest (do they earn money if you follow their advice?), primary sources (IRS.gov, CFPB, SEC.gov) vs opinion, and track record.",
                        .olderTeen: "Conflict of interest audit: does this person profit if you follow their advice? Affiliate links, product placements, paid partnerships, and commission structures all create misaligned incentives. SEC EDGAR for public company filings, FINRA BrokerCheck for advisor registration and disciplinary history, IRS.gov for authoritative tax facts."
                       ],
                       examplesByAge: [
                        .youngTeen: "'Invest in this coin!' from someone with no credentials who earns commissions on referrals is marketing, not advice. IRS.gov is always more reliable than any financial influencer on any platform.",
                        .midTeen: "r/personalfinance and r/financialindependence on Reddit have heavily moderated wikis built on mainstream professional consensus. Far more reliable than random influencer videos. Always trace advice back to a primary source.",
                        .olderTeen: "Credential verification: CFP (Certified Financial Planner) — check at cfp.net. CFA (Chartered Financial Analyst). CPA (Certified Public Accountant) for tax matters. Check FINRA BrokerCheck before any advisory relationship — it shows complaints, disciplinary history, and registration status."
                       ]),
                Lesson(id: "mm_06", title: "The Full Picture", subtitle: "You now know more than most adults", xpReward: 500, coinReward: 150, duration: 10, type: .special,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "You've learned what most adults never learn. Budgeting, investing, taxes, credit, jobs, crypto, real estate, and how to think about money. That's real power.",
                        .midTeen: "Most adults never received financial education like this. You're ahead of the game — now apply it consistently.",
                        .olderTeen: "You now understand the complete personal finance stack from behavioral psychology to tax optimization. The gap between knowledge and action is where wealth is built or lost."
                       ],
                       examplesByAge: [
                        .youngTeen: "Your mission: share at least one thing you learned with someone you care about. Knowledge multiplied is wealth multiplied.",
                        .midTeen: "Next steps: open a Roth IRA, check your credit, automate savings. Turn knowledge into action.",
                        .olderTeen: "The financial system is complex by design. You now understand it well enough to navigate it intelligently. Keep learning — tax law changes, markets evolve, new products emerge."
                       ])
            ]
        )
        
        // MARK: World 9 - Insurance & Risk
        static let insuranceRisk = World(
            id: "insurance_risk",
            name: "Insurance & Risk",
            subtitle: "Protect everything you build",
            accentColor: Color(hex: "#059669"),
            backgroundColor: Color(hex: "#021A10"),
            secondaryColor: Color(hex: "#10B981"),
            unlockLevel: 5,
            sceneType: .insuranceRisk,
            lessons: [
                Lesson(id: "ir_01", title: "What Is Insurance?", subtitle: "The safety net most people ignore", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Insurance is paying a small amount every month so that if something huge goes wrong — car crash, hospital visit, apartment fire — you don't lose everything you've worked for.",
                        .midTeen: "Insurance transfers risk from you to an insurance company. You pay premiums. If a covered event happens, they pay the big bill. It's a mathematical tool that protects against catastrophic losses.",
                        .olderTeen: "Four risk management strategies: risk avoidance (don't do the risky thing), risk reduction (wear a seatbelt), risk retention (self-insuring via emergency fund), and risk transfer (insurance). Insurance is essential for high-severity, low-frequency events that exceed your ability to self-insure."
                       ],
                       examplesByAge: [
                        .youngTeen: "Car insurance costs $100/month. One $30,000 accident — they pay. Without it, you owe $30,000 personally. $1,200/year vs potentially $30,000 in one moment. Insurance is the math that protects you.",
                        .midTeen: "Premium: what you pay monthly. Deductible: what you pay first before insurance covers the rest. Higher deductible = lower premium. Lower deductible = higher premium. Match your deductible to your emergency fund size.",
                        .olderTeen: "Expected value analysis: 1% chance of $100,000 loss = $1,000 expected cost. Insurance priced above EV is profitable for insurer. Rational to buy when: you can't absorb the worst-case loss, or the peace of mind has independent value beyond expected value math."
                       ]),
                Lesson(id: "ir_02", title: "Health Insurance Decoded", subtitle: "The most important insurance you'll ever have", xpReward: 175, coinReward: 45, duration: 10, type: .core,
                       slides: [], quiz: LessonQuizBank.quiz(for: "ir_02"),
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Health insurance pays for doctor visits and hospital bills. Without it, one ER visit can cost $10,000+. Most people have to figure out their own coverage by 26 — knowing how it works before then matters.",
                        .midTeen: "Key terms: premium (monthly cost), deductible (you pay first before coverage kicks in), copay (flat fee per visit), coinsurance (% you pay after deductible), out-of-pocket maximum (most you'll ever pay in one year — your financial ceiling).",
                        .olderTeen: "HMO vs PPO vs HDHP: HMO requires primary care physician referrals, lower cost. PPO: any doctor, higher cost, more flexibility. HDHP: high deductible, low premium, pairs with HSA (triple tax advantage — pre-tax in, tax-free growth, tax-free withdrawal for medical). ACA marketplace tiers: Bronze (low premium, high deductible), Silver, Gold, Platinum (high premium, low deductible)."
                       ],
                       examplesByAge: [
                        .youngTeen: "Many people can stay on a parent's plan until 26 — but lots of teens can't or don't have that option. Either way, the second you have to pick your own, your job's plan or healthcare.gov are your two starting points. Being uninsured is gambling everything on staying healthy.",
                        .midTeen: "HDHP + HSA strategy: low monthly premium, but you fund an HSA with pre-tax dollars. HSA triple tax benefit: contributions are pre-tax, money grows tax-free, withdrawals for medical expenses are tax-free. Unlike FSA, HSA rolls over every year — invest it like a Roth IRA for healthcare.",
                        .olderTeen: "ACA premium tax credits: if your income is 100-400% of the Federal Poverty Level, you qualify for subsidies on marketplace plans. Open enrollment: Nov 1-Jan 15. Qualifying life events trigger special enrollment (turning 26, job loss, marriage, having a child). Missing enrollment and going uninsured is a financially catastrophic risk."
                       ]),
                Lesson(id: "ir_03", title: "Car Insurance 101", subtitle: "Required by law — understand what you're buying", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Car insurance is required by law to drive. It covers damage to others if you cause an accident. Without it: illegal AND financially devastating if anything happens.",
                        .midTeen: "Coverage types: liability (required, pays others you harm), collision (pays repair to your car), comprehensive (theft, weather, non-collision damage). Limits written as 25/50/25 mean $25k per person, $50k per accident, $25k property damage.",
                        .olderTeen: "Coverage optimization: state minimums are often dangerously insufficient — a single medical bill can exceed $25k per person easily. Umbrella policy adds $1M+ liability coverage for roughly $200/year — one of the best insurance values available. Uninsured/underinsured motorist coverage is essential since 1 in 8 US drivers carry no insurance."
                       ],
                       examplesByAge: [
                        .youngTeen: "Teen drivers pay more because statistically teens have more accidents. Good grades discount, defensive driving course, being added to an existing family policy (if applicable), and a higher deductible all help lower your rate significantly.",
                        .midTeen: "Compare at least 3 quotes before buying: Progressive, Geico, State Farm have different pricing models. Same exact coverage, wildly different prices. Takes 20 minutes and often saves $300-600/year.",
                        .olderTeen: "Credit score affects auto insurance rates in most states. Claims history follows you across carriers. Accident forgiveness policies exist — read terms carefully. Drop comprehensive and collision when your car's value falls below 10× your annual premium for those coverages."
                       ]),
                Lesson(id: "ir_04", title: "Renters Insurance", subtitle: "$15/month that saves you thousands", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Renters insurance protects your stuff — laptop, clothes, phone — if there's a fire, theft, or water damage. Costs about $15/month. Most people skip it and deeply regret it.",
                        .midTeen: "Renters insurance covers three things: personal property (your stuff), liability (if someone gets hurt in your apartment), and additional living expenses (hotel costs if your apartment becomes unlivable). Your landlord's insurance covers the building — never your belongings.",
                        .olderTeen: "Replacement cost vs actual cash value: replacement cost reimburses the full current cost to replace an item. ACV deducts depreciation — your 3-year-old $1,500 laptop gets its depreciated value (~$400), not what it costs to replace it. Pay the small premium difference for replacement cost coverage."
                       ],
                       examplesByAge: [
                        .youngTeen: "Apartment fire destroys your laptop ($1,200), clothes ($800), gaming setup ($600). Renters insurance replaces everything. Without it: you start completely over with nothing. $15/month is worth it.",
                        .midTeen: "Lemonade app: renters insurance as cheap as $5-15/month. Takes 90 seconds. Some landlords require it. Even if yours doesn't — get it. Your laptop alone is worth more than a year of premiums.",
                        .olderTeen: "Do a home inventory: photograph every item of value with a timestamp. Store in cloud, not on your phone (which might be stolen). This documentation is what makes claims fast and maximizes payout. Liability limit of $100k is standard and sufficient for most renter situations."
                       ]),
                Lesson(id: "ir_05", title: "Life Insurance Basics", subtitle: "When you need it and when you don't", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Life insurance pays money to people who depend on you financially if you die. As a teen with no dependents, you probably don't need it yet — but understanding it now means you'll make the right call at 25.",
                        .midTeen: "Two main types: term life (coverage for a fixed period, affordable, pure protection) and whole life (permanent coverage with savings component, expensive, frequently oversold). Most financial advisors agree: buy term, invest the difference.",
                        .olderTeen: "Term life: pure death benefit, level premiums for the term, no cash value buildup. Best vehicle for income replacement during working years. Whole life premium is 5-10× term for the same death benefit. Insurance agents earn 50-100% of the first year's premium on whole life products — this creates enormous conflict of interest in what they recommend."
                       ],
                       examplesByAge: [
                        .youngTeen: "If nobody financially depends on your income to pay their bills, you don't need life insurance yet. When you have a spouse, kids, or anyone counting on your paycheck — that's when you get it.",
                        .midTeen: "At 25 with a spouse and child: 20-year term, $500k coverage costs $25-30/month. Same death benefit in whole life: $300-400/month. Take term, invest the $270 monthly difference in a Roth IRA.",
                        .olderTeen: "Income replacement formula: 10-12× annual income in term coverage. DIME method: Debt + Income (years to retirement) + Mortgage balance + Education (kids' college costs). Get quotes from Policygenius, Haven Life, or Banner Life. Term life is a commodity — shop on price."
                       ]),
                Lesson(id: "ir_06", title: "Government Safety Nets", subtitle: "What you're actually paying for with every paycheck", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "The government has programs that help people who lose a job, get sick, or retire. You pay into some of them right now from every paycheck — here's what you're actually funding.",
                        .midTeen: "Social Security: retirement income based on lifetime earnings history. Medicare: health insurance for people 65+. Medicaid: health insurance for low-income individuals. Unemployment insurance: temporary income replacement if you're laid off through no fault of your own.",
                        .olderTeen: "Social Security: 40 quarters of work credits required for retirement benefits. Benefit calculated from highest 35 earning years. Full retirement age: 67 (born after 1960). Claim at 62: permanent 30% reduction. Claim at 70: maximum benefit, 24% higher than full retirement age. Medicare parts: A (hospital, premium-free), B (outpatient — monthly premium, adjusts yearly), C (Medicare Advantage), D (prescriptions)."
                       ],
                       examplesByAge: [
                        .youngTeen: "That 6.2% Social Security tax leaving your paycheck every week? It's building credits toward your future retirement benefit. And if you become disabled before retirement, Social Security Disability Insurance (SSDI) can replace part of your income.",
                        .midTeen: "Unemployment insurance: if you're laid off (not fired for cause, not quit), you can collect 40-50% of your salary for up to 26 weeks while job hunting. Apply the same week — processing takes 2-3 weeks. Benefit amount and duration vary significantly by state.",
                        .olderTeen: "Social Security long-term solvency: trust fund projected to be depleted around 2035, which would trigger approximately a 21% automatic benefit cut without Congressional action. Prudent long-term financial planning should model reduced Social Security benefits. Medicaid expansion under ACA: 138% of FPL threshold in expansion states, covering millions who previously had no coverage option."
                       ])
            ]
        )

        // MARK: World 10 - Adulting Basics
        static let adultingBasics = World(
            id: "adulting_basics",
            name: "Adulting 101",
            subtitle: "Stuff they never taught you",
            accentColor: Color(hex: "#D97706"),
            backgroundColor: Color(hex: "#120A00"),
            secondaryColor: Color(hex: "#F59E0B"),
            unlockLevel: 3,
            sceneType: .adultingBasics,
            lessons: [
                Lesson(id: "ab_01", title: "Your First Lease", subtitle: "Sign nothing without reading this first", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "A lease is a legal contract that locks you into paying rent for months or years. Breaking it early can cost thousands of dollars. Read every single line before you sign anything.",
                        .midTeen: "Lease basics: lease length (usually 12 months), security deposit (1-2 months rent, returned if no damage), subletting rules, pet policies, maintenance responsibilities split between you and landlord, and early termination penalties.",
                        .olderTeen: "Lease review checklist: rent amount and any escalation clauses, security deposit terms (state law dictates return timeline, usually 14-30 days after move-out), subletting rights, lease-break penalties, maintenance responsibility division, utility inclusions, guest policies. Tenant rights are state-specific — know yours before you sign."
                       ],
                       examplesByAge: [
                        .youngTeen: "Breaking a lease early typically costs 2 months rent minimum. On a $1,200/month apartment that's $2,400 to leave. Always understand the exit terms before you commit.",
                        .midTeen: "Document everything before move-in: take 100+ photos and video of every wall, appliance, carpet, and surface. Send them to your landlord via email on day one. This single step protects your entire security deposit when you move out.",
                        .olderTeen: "Tenant protections: landlord must give proper notice (24-48 hours in most states) before entering your unit. Right to habitable conditions — broken heat in winter, no hot water, active pest infestation — all legally actionable. Contact your state's tenant rights organization or law school clinic for free guidance before disputes escalate."
                       ]),
                Lesson(id: "ab_02", title: "Buy Now Pay Later Traps", subtitle: "The debt that doesn't feel like debt", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "Afterpay, Klarna, and Affirm let you buy now and pay later in installments. They feel free, but they're engineered to make you spend more and quietly stack up debt you don't see coming.",
                        .midTeen: "BNPL splits purchases into 4 payments and removes the psychological pain of spending. Research shows people spend 10-40% more with BNPL than with cash. Multiple BNPL plans stack invisibly. Missed payments damage your credit.",
                        .olderTeen: "BNPL business model: merchants subsidize consumer borrowing (paying 2-6% fee) to increase conversion rates. Consumer gets 0% interest as the draw. Deferred interest BNPL products are predatory — missing the payoff deadline or one payment triggers retroactive interest on the full original amount back to purchase date. CFPB is increasingly treating BNPL as credit cards for regulatory purposes."
                       ],
                       examplesByAge: [
                        .youngTeen: "You Afterpay a $200 jacket. Then Affirm a $150 gaming controller. Then Klarna $100 shoes. Suddenly you have $450 in upcoming payments you barely remember agreeing to. That's exactly how the trap works.",
                        .midTeen: "Missed BNPL payment: Klarna charges late fees, Afterpay freezes your account and may report to bureaus, Affirm has interest on longer-term plans. None of them are truly free — the cost is paid through your spending behavior.",
                        .olderTeen: "The deferred interest clause: some BNPL products advertise 0% APR for 12 months. Miss one payment or don't pay the full balance by the deadline: retroactive interest on the entire original balance charged back to day one. Use BNPL only if you have the cash earmarked and would pay it regardless — treat it as a payment scheduling tool, not a credit product."
                       ]),
                Lesson(id: "ab_03", title: "Credit at 18: Your Action Plan", subtitle: "Day-one guide to building from zero", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "When you turn 18, you can open real accounts in your name. The specific moves you make in the first year set your credit score trajectory for the next decade.",
                        .midTeen: "Credit-building action plan at 18: (1) Check if authorized user history transferred to your file. (2) Apply for one student or secured card. (3) Use it for one small recurring purchase monthly. (4) Set autopay for the full balance. Repeat for 12 months without variation.",
                        .olderTeen: "Credit velocity strategy: one secured or student card at 18. At 12-18 months with 700+ score, apply for one unsecured card (Discover it, Chase Freedom Student). At 24 months, consider a second card to optimize utilization across lines. Each hard inquiry causes 5-10 point temporary drop — space applications 6+ months apart to minimize impact."
                       ],
                       examplesByAge: [
                        .youngTeen: "Step 1: At 18, apply for Discover it Student or Capital One Quicksilver Student. Step 2: Use only for gas or one subscription. Step 3: Set autopay for full balance. Step 4: Never exceed 10% of your credit limit. In 12 months: 720+ score without ever paying a dollar in interest.",
                        .midTeen: "Secured card path: deposit $200-500 as collateral, spend under $30/month on it, autopay the full balance. After 6-12 months, issuers often 'graduate' you to an unsecured card and return your deposit. Your score is now real, established, and building automatically.",
                        .olderTeen: "Utilization optimization: keep each individual card AND your total utilization under 10% for maximum score impact (not 30% as commonly overstated). Having a $1,000 limit with a $90 balance is ideal. Multiple cards with small balances beats one card near its limit. Payment history is 35% of your FICO score — a single 30-day late payment can drop your score 60-110 points and stays on your report for 7 years."
                       ]),
                Lesson(id: "ab_04", title: "FAFSA and Student Loans", subtitle: "The most important financial decision of your life", xpReward: 200, coinReward: 60, duration: 12, type: .core,
                       slides: [], quiz: LessonQuizBank.quiz(for: "ab_04"),
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "FAFSA is a free form that unlocks college money — grants you never have to pay back, and loans at low interest rates. Fill it out no matter what your family's income is. Millions of dollars go unclaimed every year because people assume they won't qualify.",
                        .midTeen: "FAFSA opens October 1 each year — fill it out immediately, because some aid is first-come first-served. It uses your family's tax information to calculate your Student Aid Index (SAI), which determines the size of your financial aid package from every school.",
                        .olderTeen: "FAFSA determines access to: Pell Grants (over $7,000/yr at the maximum recently — never repaid; studentaid.gov has the current figure), subsidized federal loans (interest paused while enrolled), unsubsidized federal loans, work-study programs, and institutional merit/need aid. Federal loans carry protections private loans never will: income-driven repayment, public service forgiveness, deferment, and forbearance."
                       ],
                       examplesByAge: [
                        .youngTeen: "FAFSA can give you money for college you NEVER pay back. It's completely free to apply. Takes about 30 minutes. Most schools have February 1 priority deadlines. Don't leave thousands of dollars on the table because you didn't fill out one form.",
                        .midTeen: "Federal loan types: Subsidized (need-based, government pays interest while you're in school — the better deal), Unsubsidized (available to anyone, interest accrues from day one of disbursement), and PLUS loans (for parents). Private loans are the last resort — they have none of the federal protections and typically higher rates.",
                        .olderTeen: "Income-Driven Repayment: IDR plans cap payments at a percentage of your discretionary income and forgive the remaining balance after a set number of years — the specific plans keep changing, so check studentaid.gov for current options. PSLF (Public Service Loan Forgiveness): 120 qualifying payments while employed full-time by government or nonprofit = full forgiveness. Capitalization trap: unpaid interest added to principal, which then accrues interest — compounds powerfully against you. Never refinance federal loans to private — you permanently lose all federal protections."
                       ]),
                Lesson(id: "ab_05", title: "College vs Trade School: Run the Numbers", subtitle: "The decision nobody helps you calculate", xpReward: 175, coinReward: 45, duration: 10, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "College is not the only path to a good income. Licensed plumbers, electricians, and HVAC technicians earn $60-100k per year with zero student debt and immediate job placement. Run the numbers before you decide.",
                        .midTeen: "Education ROI formula: (lifetime earnings premium over no degree) minus (cost of education + opportunity cost of years not working). A $200k degree that raises your salary $10k/year takes 20 years to break even. Trade school at $15k that raises your income $30k/year breaks even in 6 months.",
                        .olderTeen: "Four-year degree ROI varies enormously by major AND institution. Engineering at an in-state school: strong positive ROI. Liberal arts at a private school: potentially negative NPV over a full career. BLS Occupational Outlook Handbook gives median wages for every occupation. Use data, not assumptions, to make this decision."
                       ],
                       examplesByAge: [
                        .youngTeen: "Electrician path: 4-year apprenticeship (earning $20-25/hr while training), licensed at 22, median salary $60-80k+, zero student debt. vs. 4-year liberal arts degree: $120k+ debt, entry salary $38-45k, 8+ years to break even financially. Numbers don't lie.",
                        .midTeen: "ROI comparison example — plumber ($65k) vs working retail without training ($35k): $30k/year income premium. Trade school cost: $15k. Payback period: 6 months. Social science degree ($120k cost, $43k starting salary vs $38k without degree): $5k premium, 24-year payback. Very different math.",
                        .olderTeen: "Use BLS Occupational Outlook Handbook for actual wage data and job growth projections by occupation. Community college then transfer to four-year saves $40-60k while earning the identical credential. In-state vs out-of-state: $30-50k cost difference for the same degree. High-paying fields without four-year degrees: aviation mechanic, dental hygienist, radiation therapist, plumber, electrician. Research the actual market before committing to any path."
                       ])
            ]
        )

        // MARK: Quiz Questions (sample)
        // MARK: - Demo World (guest-only, never shown in Curriculum.worlds)
        static let demoWorld = World(
            id: "demo_world",
            name: "Money Basics",
            subtitle: "3 lessons. No sign-in required.",
            accentColor: Color(hex: "#6366F1"),
            backgroundColor: Color(hex: "#0A0A1A"),
            secondaryColor: Color(hex: "#818CF8"),
            unlockLevel: 0,
            sceneType: .budgetCity,
            lessons: [
                Lesson(id: "dm_01", title: "What Is Money?", subtitle: "The 60-second version", xpReward: 0, coinReward: 0, duration: 3, type: .core,
                       slides: [], quiz: demoQuiz1,
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Money is just a tool we all agreed to use instead of trading stuff directly. It has three jobs: you can spend it, save it, and use it to measure how much things are worth.",
                        .midTeen: "Money is a medium of exchange — it replaced bartering and makes economies work. It stores value, measures prices, and moves between people as payment.",
                        .olderTeen: "Fiat currency functions as a medium of exchange, store of value, and unit of account. Its value is backed by government trust, not commodities like gold."
                       ],
                       examplesByAge: [
                        .youngTeen: "Without money, you'd need to trade sneakers for food. Money makes that swap instant.",
                        .midTeen: "Every time you Venmo a friend for pizza, you're using money as a medium of exchange.",
                        .olderTeen: "The Fed controls the money supply — printing more causes inflation, shrinking your purchasing power."
                       ]),
                Lesson(id: "dm_02", title: "Needs vs Wants", subtitle: "The decision that changes everything", xpReward: 0, coinReward: 0, duration: 3, type: .core,
                       slides: [], quiz: demoQuiz2,
                       hasInteractive: true, interactiveType: .dragAndDrop,
                       contentByAge: [
                        .youngTeen: "Needs are things you can't survive without — food, shelter, getting to school. Wants are everything else. Knowing the difference is the first money skill.",
                        .midTeen: "Every dollar is a choice. Separating needs from wants stops you from running out of money before the month ends.",
                        .olderTeen: "Distinguishing needs from wants is the foundation of financial discipline. It's what prevents lifestyle inflation from eating every raise you ever get."
                       ],
                       examplesByAge: [
                        .youngTeen: "Food = need. New AirPods = want. Bus fare = need. Extra streaming service = want.",
                        .midTeen: "Car for commuting = need. Upgraded rims = want. Health insurance = need. Premium gym = want.",
                        .olderTeen: "Housing = need. Designer furniture = want. The delta between your needs and income is your wealth-building potential."
                       ]),
                Lesson(id: "dm_03", title: "Your First Budget", subtitle: "The rule that actually works", xpReward: 0, coinReward: 0, duration: 4, type: .special,
                       slides: [], quiz: demoQuiz3,
                       hasInteractive: true, interactiveType: .budgetSlider,
                       contentByAge: [
                        .youngTeen: "Split any money you get into three buckets: 50% for things you need, 30% for things you want, 20% for savings. That's the whole secret.",
                        .midTeen: "The 50/30/20 rule gives every dollar a job. Needs get 50%, wants 30%, savings 20%. It works whether you earn $200 or $2,000 a month.",
                        .olderTeen: "The 50/30/20 framework is a starting point. High earners adjust toward 70/10/20 or switch to zero-based budgeting — every dollar assigned, nothing left untracked."
                       ],
                       examplesByAge: [
                        .youngTeen: "If you earn $200/month: $100 for needs, $60 for fun, $40 into savings. Small amounts compound huge over time.",
                        .midTeen: "On a $1,000/month job: $500 needs, $300 wants, $200 saved. That $200/month becomes $2,400/year — and earns interest.",
                        .olderTeen: "At $4,000/month: $2,000 needs, $1,200 wants, $800 invested. At 8% annual return, that's over $1.4M by retirement."
                       ])
            ]
        )

        static let demoQuiz1 = [
            QuizQuestion(id: "dq1_1", question: "What are the three jobs of money?", options: ["Earn, spend, borrow", "Medium of exchange, store of value, unit of account", "Save, invest, donate", "Cash, credit, crypto"], correctIndex: 1, explanation: "Money serves as a medium of exchange (for transactions), store of value (holds worth over time), and unit of account (measures the value of things).", difficulty: .easy)
        ]

        static let demoQuiz2 = [
            QuizQuestion(id: "dq2_1", question: "Which of these is a NEED?", options: ["Netflix", "New sneakers", "Groceries", "Gaming headset"], correctIndex: 2, explanation: "Groceries are a need — you need food to survive. The others are wants, even if they feel important in the moment.", difficulty: .easy)
        ]

        static let demoQuiz3 = [
            QuizQuestion(id: "dq3_1", question: "Using 50/30/20, how much of a $500 paycheck goes to savings?", options: ["$50", "$100", "$150", "$200"], correctIndex: 1, explanation: "20% of $500 = $100 to savings. $250 to needs, $150 to wants. That $100/month becomes $1,200/year working for you.", difficulty: .easy)
        ]

        static let budgetQuiz1 = [
            QuizQuestion(id: "bq1_1", question: "What are the three main functions of money?", options: ["Spend, save, invest", "Medium of exchange, store of value, unit of account", "Earn, spend, borrow", "Cash, credit, crypto"], correctIndex: 1, explanation: "Money serves as a medium of exchange (for buying/selling), store of value (holds worth over time), and unit of account (measures value of things).", difficulty: .medium),
            QuizQuestion(id: "bq1_2", question: "What backs the US dollar today?", options: ["Gold in Fort Knox", "Silver reserves", "Government trust and law", "Oil reserves"], correctIndex: 2, explanation: "Since 1971, the US dollar is fiat currency — it's backed by government trust and legal tender laws, not a physical commodity.", difficulty: .hard),
            QuizQuestion(id: "bq1_3", question: "If a product costs $100 today and inflation is 5%, what will it cost next year?", options: ["$95", "$100", "$105", "$110"], correctIndex: 2, explanation: "Inflation of 5% means prices rise 5%. $100 × 1.05 = $105. This is why saving cash long-term loses purchasing power.", difficulty: .easy)
        ]
        
        static let budgetQuiz2 = [
            QuizQuestion(id: "bq2_1", question: "Which of these is a NEED?", options: ["Netflix subscription", "Transportation to work", "New gaming headset", "Eating out with friends"], correctIndex: 1, explanation: "Transportation to work is a need — without it you can't earn income. The others are wants, even if they feel important.", difficulty: .easy),
            QuizQuestion(id: "bq2_2", question: "Using the 50/30/20 rule, how much should go to savings from a $1,000 paycheck?", options: ["$50", "$100", "$200", "$300"], correctIndex: 2, explanation: "20% of $1,000 = $200 to savings/investing. The other 80% goes to needs (50%) and wants (30%).", difficulty: .easy)
        ]
        
        static let budgetQuiz3 = [
            QuizQuestion(id: "bq3_1", question: "You earn $600/month. Using 50/30/20, how much should you spend on wants?", options: ["$120", "$180", "$240", "$300"], correctIndex: 1, explanation: "30% of $600 = $180 for wants. $300 for needs, $120 for savings.", difficulty: .easy),
            QuizQuestion(id: "bq3_2", question: "Two friends each invest $100/month at 7%. One starts at 18, the other at 30. Who has more at 65?", options: ["The one who started at 30", "They end up about equal", "The 18-year-old — with more than double the money", "Impossible to know"], correctIndex: 2, explanation: "Starting at 18 grows to roughly $440,000 by 65; starting at 30 reaches only about $180,000. Same $100/month — those 12 extra years of compounding more than double the result. Starting early means you need far less per month to hit the same goal.", difficulty: .medium)
        ]
    }

    // Extension for lessons array init
    extension World {
        init(id: String, name: String, subtitle: String, accentColor: Color, backgroundColor: Color, secondaryColor: Color, unlockLevel: Int, sceneType: WorldSceneType, lessons: [Lesson]) {
            self.id = id
            self.name = name
            self.subtitle = subtitle
            self.accentColor = accentColor
            self.backgroundColor = backgroundColor
            self.secondaryColor = secondaryColor
            self.lessons = lessons
            self.unlockLevel = unlockLevel
            self.sceneType = sceneType
        }
    }
