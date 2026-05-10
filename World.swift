    //
    //  World.swift
    //  ecily
    //
    //  Created by Krishay on 4/29/26.
    //


    import SwiftUI

    // MARK: - World Model
    struct World: Identifiable {
        let id: String
        let name: String
        let subtitle: String
        let emoji: String
        let accentColor: Color
        let backgroundColor: Color
        let secondaryColor: Color
        let lessons: [Lesson]
        let unlockLevel: Int
        let sceneType: WorldSceneType
        
        var totalLessons: Int { lessons.count }
        var totalXP: Int { lessons.reduce(0) { $0 + $1.xpReward } }

        var icon: String {
            switch id {
            case "budget_city":   return "dollarsign.circle.fill"
            case "wall_street":   return "chart.line.uptrend.xyaxis"
            case "tax_town":      return "building.columns.fill"
            case "credit_city":   return "creditcard.fill"
            case "first_job":     return "briefcase.fill"
            case "crypto_zone":   return "bitcoinsign.circle.fill"
            case "real_estate":   return "house.fill"
            case "money_mindset": return "brain.head.profile"
            default:              return "star.fill"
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
            cryptoZone,
            realEstate,
            mindset
        ]
        
        // MARK: World 1 - Budget City
        static let budgetCity = World(
            id: "budget_city",
            name: "Budget City",
            subtitle: "Master your money flow",
            emoji: "💰",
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
                        .olderTeen: "On $40k/year: ~$20k needs, $12k discretionary, $8k savings. But maxing a Roth IRA ($7k) should be priority in the savings bucket."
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
                        .olderTeen: "Checking for liquidity. HYSA (High-Yield Savings Account) for emergency fund and short-term savings — look for 4-5% APY vs 0.01% at big banks."
                       ],
                       examplesByAge: [
                        .youngTeen: "Think of checking as your wallet and savings as a piggy bank that pays you just for keeping money in it.",
                        .midTeen: "If you put $1,000 in a savings account with 4% APY, you'd earn $40 just for doing nothing. That's your money working.",
                        .olderTeen: "Marcus, Ally, SoFi, Discover all offer 4%+ HYSA rates. Traditional banks like Chase pay 0.01%. That's a 400x difference."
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
                       examplesByAge: [:])
            ]
        )
        
        // MARK: World 2 - Wall Street
        static let wallStreet = World(
            id: "wall_street",
            name: "Wall Street",
            subtitle: "Build real wealth",
            emoji: "📈",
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
                        .olderTeen: "Compound growth formula: A = P(1 + r/n)^(nt). Key insight: starting early matters more than amount. $5k at 18 > $50k at 35 by retirement."
                       ],
                       examplesByAge: [
                        .youngTeen: "If you invest $1,000 at 18 and never add more, at 7% it's $29,000 by 65. Just by waiting.",
                        .midTeen: "$100/month from 18 to 65 at 7% = $525,000. Same amount starting at 30 = $243,000. 12 years = $282,000 difference.",
                        .olderTeen: "Rule of 72: divide 72 by your return rate = years to double. At 7%: 72/7 = ~10 years. At 10%: 7.2 years."
                       ]),
                Lesson(id: "ws_05", title: "Roth IRA", subtitle: "The teen wealth cheat code", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "A Roth IRA is a special account where your money grows completely tax-free. Open one young and future you will be rich.",
                        .midTeen: "Roth IRA: contribute after-tax money, it grows tax-free forever. $7,000/year max. But you need earned income to contribute.",
                        .olderTeen: "Roth IRA advantages: tax-free growth, no RMDs, contributions can be withdrawn anytime penalty-free. 2024 limit: $7,000. Must have earned income equal to or greater than contribution."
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
                        .olderTeen: "2024 401k contribution limit: $23,000. With $50k salary and 6% match: $3,000 free. Not contributing to get the match is leaving 100% ROI on the table."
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
                       examplesByAge: [:])
            ]
        )
        
        // MARK: World 3 - Tax Town
        static let taxTown = World(
            id: "tax_town",
            name: "Tax Town",
            subtitle: "Beat the tax game",
            emoji: "🧾",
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
                        .olderTeen: "2024 federal brackets: 10% on first $11,600, 12% on $11,600-$47,150, 22% on $47,150-$100,525. Marginal ≠ effective rate."
                       ]),
                Lesson(id: "tt_02", title: "Your First W-4", subtitle: "Fill this out on day one of your job", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .paycheck,
                       contentByAge: [
                        .youngTeen: "Your first day at work they'll hand you a W-4. It tells your boss how much tax to take from your paycheck.",
                        .midTeen: "The W-4 determines your withholding — how much federal tax is taken from each paycheck. Getting it wrong means owing money in April.",
                        .olderTeen: "W-4 withholding allowances determine estimated tax payments. Claim 0 for maximum withholding (safer, get refund). Claim more for more take-home pay but risk owing in April."
                       ],
                       examplesByAge: [
                        .youngTeen: "You earn $500/month. W-4 tells your boss: take $40 for taxes. Then in April the government checks if you paid enough.",
                        .midTeen: "Most teens should claim 0 allowances on their W-4 — means more taxes taken out but less chance of owing money when you file.",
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
                        .olderTeen: "Employee FICA: 6.2% SS (up to $168,600 wage base) + 1.45% Medicare. Self-employed pay 15.3% (both sides). Additional 0.9% Medicare surtax above $200k."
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
                        .olderTeen: "Form 1040 structure: income → adjustments → AGI → deductions → taxable income → tax liability → credits → refund or owe. Standard deduction 2024: $14,600 single."
                       ],
                       examplesByAge: [
                        .youngTeen: "Use FreeTaxUSA — it's free for most people. Enter your W-2 info, it calculates everything, submit online. Takes 20 minutes.",
                        .midTeen: "IRS Free File if income under $79k. TurboTax/H&R Block have teen/simple returns free. April 15 deadline. File even if you think you don't owe.",
                        .olderTeen: "IRS Direct File (new 2024) free for simple returns. TaxAct for DIY complexity. CPA for investments, self-employment, multiple states."
                       ]),
                Lesson(id: "tt_06", title: "Tax Deductions 101", subtitle: "Keep more of your money legally", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Deductions are expenses that reduce how much income the government taxes. Less taxable income = less tax owed.",
                        .midTeen: "Standard deduction vs itemized. Standard is simpler and higher for most people. Deductions reduce your taxable income dollar for dollar.",
                        .olderTeen: "Above-the-line deductions (student loan interest, IRA contributions) reduce AGI. Below-the-line: standard ($14,600 single 2024) vs itemized (mortgage interest, charitable, SALT up to $10k)."
                       ],
                       examplesByAge: [
                        .youngTeen: "You earned $10,000. Standard deduction is $14,600. Since $10,000 < $14,600, you owe ZERO federal income tax. But you still pay FICA.",
                        .midTeen: "Most teens earning under $14,600 pay zero federal income tax because the standard deduction wipes it out. Still file to get withholding refunded.",
                        .olderTeen: "Traditional IRA contribution reduces AGI by up to $7k. Student loan interest deduction up to $2.5k. HSA contributions pre-tax. Strategic deduction stacking."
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
            emoji: "💳",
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
                        .youngTeen: "You can start building credit before 18 by being added to your parent's credit card as an authorized user.",
                        .midTeen: "Options: authorized user, secured credit card, credit-builder loan. Start at 18 with a secured card, use it for one purchase/month, pay in full.",
                        .olderTeen: "Credit building strategy: become AU on parent's oldest card (inherits history). At 18: secured card → unsecured after 6-12 months. Student credit cards with no annual fee."
                       ],
                       examplesByAge: [
                        .youngTeen: "Ask your parent to add you to their oldest credit card. You don't even have to use it — their good history boosts your score.",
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
                       ])
            ]
        )
        
        // MARK: World 5 - First Job
        static let firstJob = World(
            id: "first_job",
            name: "First Job",
            subtitle: "Get hired and paid right",
            emoji: "💼",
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
                        .youngTeen: "In California minimum wage is $16/hour. In Texas it's $7.25. Same job, same hours — that's $720 more per month in California. Where you live matters.",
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
                       ])
            ]
        )
        
        // MARK: World 6 - Crypto Zone
        static let cryptoZone = World(
            id: "crypto_zone",
            name: "Crypto Zone",
            subtitle: "Understand digital money",
            emoji: "₿",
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
                Lesson(id: "cz_06", title: "Crypto Strategy", subtitle: "If you invest, invest smart", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "If you're going to invest in crypto, start small, only use money you can afford to lose completely, and stick to Bitcoin or Ethereum.",
                        .midTeen: "Crypto strategy: DCA into BTC/ETH only, 5% max of portfolio, long term hold, cold wallet for significant amounts, ignore altcoins.",
                        .olderTeen: "Institutional approach: BTC as digital gold allocation, ETH for smart contract exposure. Tax optimization: hold >1 year for long-term capital gains rate. Self-custody via hardware wallet for >$10k."
                       ],
                       examplesByAge: [
                        .youngTeen: "If you have $100 to experiment: put $50 in Bitcoin, $50 in Ethereum. Leave it alone for a year. Don't look at it daily.",
                        .midTeen: "$50/month DCA into 60% BTC + 40% ETH. Use Coinbase or Kraken (regulated). Enable 2FA. Never share seed phrase.",
                        .olderTeen: "Tax loss harvesting in crypto (no wash sale rule currently). Roth IRA can hold Bitcoin ETFs (IBIT, FBTC). On-chain vs custodial risk tradeoffs."
                       ])
            ]
        )
        
        // MARK: World 7 - Real Estate
        static let realEstate = World(
            id: "real_estate",
            name: "Real Estate",
            subtitle: "Build through property",
            emoji: "🏠",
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
            emoji: "🧠",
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
        
        // MARK: Quiz Questions (sample)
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
            QuizQuestion(id: "bq3_2", question: "Why does saving $100/month starting at 18 outperform $1,000/month starting at 30?", options: ["It doesn't", "Lower taxes", "Compound interest has more time to grow", "Market timing"], correctIndex: 2, explanation: "Compound interest snowballs over time. Starting early means your returns earn returns for more years — even small amounts become large with time.", difficulty: .medium)
        ]
    }

    // Extension for lessons array init
    extension World {
        init(id: String, name: String, subtitle: String, emoji: String, accentColor: Color, backgroundColor: Color, secondaryColor: Color, unlockLevel: Int, sceneType: WorldSceneType, lessons: [Lesson]) {
            self.id = id
            self.name = name
            self.subtitle = subtitle
            self.emoji = emoji
            self.accentColor = accentColor
            self.backgroundColor = backgroundColor
            self.secondaryColor = secondaryColor
            self.lessons = lessons
            self.unlockLevel = unlockLevel
            self.sceneType = sceneType
        }
    }
