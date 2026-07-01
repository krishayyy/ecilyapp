    //
    //  World.swift
    //  ecily
    //
    //  Created by Krishay on 4/29/26.
    //


    import SwiftUI

    // MARK: - Year-Sensitive Financial Figures
    /// Single source of truth for dollar figures that change annually (IRS limits, etc.).
    /// Update these once a year when the IRS publishes new numbers, lesson copy that
    /// quotes a hard figure interpolates from here. All other lesson text is written
    /// year-agnostic on purpose ("check IRS.gov for this year's number").
    enum FinancialFacts {
        /// Annual IRA contribution limit, under age 50 (2026). Verify at IRS.gov each fall.
        static let iraLimit = "$7,500"
        /// Annual 401(k) employee contribution limit, under age 50 (2026). Verify at IRS.gov.
        static let limit401k = "$24,500"
        /// Standard deduction for a single filer (2026). Verify at IRS.gov.
        static let standardDeductionSingle = "$16,100"
        /// Federal minimum wage, unchanged since 2009.
        static let federalMinimumWage = "$7.25"
        /// 1099-K reporting threshold (tax year 2026). Payment apps (PayPal,
        /// Venmo, Cash App) and online marketplaces (eBay, Depop, Etsy, StubHub)
        /// report your GROSS sales to the IRS at or above this. Phased down:
        /// $5,000 (2024) → $2,500 (2025) → $600 (2026). Verify at IRS.gov.
        static let form1099KThreshold = "$600"

        // Federal income tax bracket tops, single filer, TAXABLE income
        // (2026 figures, verify at IRS.gov each fall). Numeric so the
        // bespoke tax canvases compute real marginal math from one source
        // of truth; any lesson copy quoting these hedges as "2026 figures".
        /// Top of the 10% bracket (2026, single).
        static let bracket10Top: Double = 12_400
        /// Top of the 12% bracket (2026, single).
        static let bracket12Top: Double = 50_400
        /// Top of the 22% bracket (2026, single).
        static let bracket22Top: Double = 105_700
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

        /// Light-mode version of each world, same identity, brighter palette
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
        /// Per-option rationale, parallel to `options`. For a wrong pick, the
        /// player shows this entry (why THAT answer is tempting and wrong)
        /// instead of the generic `explanation`. nil → fall back to
        /// `explanation` for every option.
        var optionExplanations: [String]? = nil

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
            secondaryColor: Color(hex: "#DBC093"),
            unlockLevel: 1,
            sceneType: .budgetCity,
            lessons: [
                Lesson(id: "bc_01", title: "What Is Money?", subtitle: "The basics that school never taught", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: budgetQuiz1,
                       hasInteractive: true, interactiveType: .quickPractice,
                       contentByAge: [
                        .youngTeen: "A $20 Fortnite skin costs real money but is worth $0 the second you want to trade it back. A $20 bill works everywhere, forever. That's the weird superpower money has, everyone agreed to trust it, so you don't have to trade sneakers for food.",
                        .midTeen: "Here's something nobody tells you: cash sitting in a drawer quietly loses value every year. Money has three jobs, you spend it, you store value in it, you measure prices with it, and inflation attacks the storing job. Knowing that changes where you keep yours.",
                        .olderTeen: "Inflation is why $13/hr buys less today than the day you got hired. Money works because everyone trusts it, the dollar hasn't been backed by gold since 1971, just government trust, and when the money supply grows faster than the economy, every dollar in your pocket shrinks a little."
                       ],
                       examplesByAge: [
                        .youngTeen: "V-Bucks only work inside one game and the company can change their value tomorrow. Dollars work at every store on Earth and nobody can ban your account. That's the difference between a token and money.",
                        .midTeen: "Keep $40/week in a drawer for a year: $2,080. With 3% inflation, it buys what $2,018 bought when you started, you silently lost a concert ticket's worth of value. A savings account that pays interest fights that.",
                        .olderTeen: "When inflation ran 8% in 2022, a $13/hr wage needed to become $14.04 just to break even. If your raise was smaller than inflation that year, you got a pay cut nobody announced. That's why the number on your paycheck isn't the whole story."
                       ]),
                Lesson(id: "bc_02", title: "Needs vs Wants", subtitle: "The decision that changes everything", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: budgetQuiz2,
                       hasInteractive: true, interactiveType: .dragAndDrop,
                       contentByAge: [
                        .youngTeen: "A need keeps your life running, a want just makes it nicer. The test isn't price, it's function: bus fare to school is a need even though it's cheap, designer sneakers are a want even though they cost more.",
                        .midTeen: "Sorting needs from wants is what saves you in a tight month. When money runs short, the wants column is your shock absorber, the stuff you cut first so groceries and rent stay covered. People who never sort them end up cutting food to keep a subscription.",
                        .olderTeen: "You already know food beats AirPods. The real version of this skill is harder: on a $400/month paycheck, gas, your phone bill, and eating out with friends are ALL competing, and two of them are commitments while one is a choice. Ranking your real expenses is the adult version of needs vs wants."
                       ],
                       examplesByAge: [
                        .youngTeen: "Food = need. New AirPods = want. Bus to school = need. Netflix = want.",
                        .midTeen: "You earn $400 a month. Gas $120 and your phone bill $45 are needs, $165 locked in. Eating out and a new game are wants. The month money gets tight, you cut the wants, not the gas. Cut the wrong column and you can't get to work.",
                        .olderTeen: "Run your real month: $400 paycheck. Gas $120, phone $45, that's $165 committed before any fun. Eat out twice a week at $15 and you've spent another $120 by week 3, leaving $115 for everything else. The math isn't 'never eat out', it's knowing which line item runs you dry first."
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
                        .olderTeen: "On $40k/year the plain rule is ~$20k needs, $12k wants, $8k savings. Move to a pricey city and rent alone eats more, so needs swell to 70% (~$28k) and wants shrink to 10% (~$4k). Notice savings stayed at 20%. That floor is the part you never cut."
                       ]),
                Lesson(id: "bc_04", title: "Emergency Fund", subtitle: "Your financial safety net", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .budgetSlider,
                       contentByAge: [
                        .youngTeen: "An emergency fund is money you never touch unless something goes wrong. Like a phone breaking or losing a job.",
                        .midTeen: "3-6 months of expenses saved for emergencies. This is the difference between a bad week and a financial crisis.",
                        .olderTeen: "3-6 months of essential expenses in a high-yield savings account. Not invested, liquid, accessible, boring, and critical."
                       ],
                       examplesByAge: [
                        .youngTeen: "If your bike breaks and you need $100 to fix it, your emergency fund covers it without touching your savings goal.",
                        .midTeen: "If you lose your job, your emergency fund means you have 3 months to find another without going into debt.",
                        .olderTeen: "Add up your monthly essentials: rent, food, transport, utilities come to $1,200. Multiply by 3 for the minimum: $3,600. Multiply by 6 if your income swings: $7,200. The 3-month number is the floor, not the goal."
                       ]),
                Lesson(id: "bc_05", title: "Banking Basics", subtitle: "Checking vs savings explained", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "Here's something you can actually use right now: a savings account literally pays you for doing nothing. Checking is your spending wallet. Savings is the account that pays YOU, and you can open one with a parent today, no job required.",
                        .midTeen: "Checking accounts for daily transactions. Savings accounts earn interest, your money makes more money while it sits there.",
                        .olderTeen: "Checking for liquidity. HYSA (High-Yield Savings Account) for emergency fund and short-term savings, online banks routinely pay hundreds of times the 0.01% APY big banks offer. Compare current rates before opening."
                       ],
                       examplesByAge: [
                        .youngTeen: "Put $200 of birthday-and-allowance money in a savings account paying 4% and it earns $8 a year while you sleep. Small? Sure. But it's the first money you ever made without doing anything, and the amount only goes up from here.",
                        .midTeen: "If you put $1,000 in a savings account with 4% APY, you'd earn $40 just for doing nothing. That's your money working.",
                        .olderTeen: "Online banks like Marcus, Ally, and SoFi pay competitive HYSA rates while Chase pays 0.01%, a gap of hundreds of times. Compare the APY, not the raw rate: APY folds in compounding (interest earned on your interest), so a 5% rate paid monthly actually works out to about 5.12% APY."
                       ]),
                Lesson(id: "bc_06", title: "Opportunity Cost", subtitle: "Every choice costs you something", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "Picture two timelines. Timeline A: you buy the $15 game skin today. Timeline B: that $15 goes in your sneaker fund. In six weeks, Timeline A has a skin nobody cares about anymore. Timeline B is holding the shoes. Every purchase quietly picks a timeline.",
                        .midTeen: "Opportunity cost is the timeline you didn't pick. Concert tickets this month vs the car fund, neither is wrong, but you should SEE both futures before choosing, not after.",
                        .olderTeen: "Every dollar can only do one job. The skill isn't memorizing a definition, it's running the other timeline before you spend: what else would this exact money become, and by when?"
                       ],
                       examplesByAge: [
                        .youngTeen: "Skip one $15 skin a week and in 6 weeks you've got $90, that's the sneakers, bought with money you'd never have noticed leaving. The skin would've been worth $0 by then anyway.",
                        .midTeen: "$40/week can be $180 concert tickets in 5 weeks, or stay on course for a $6,000 used car in 3 years. Pick on purpose: maybe tickets this month, car fund the other eleven. The trap is never choosing, that's how both futures disappear.",
                        .olderTeen: "Skip the $500 phone upgrade at 18: that's 5 weeks of gas money NOW. Invest it instead and at 7% it doubles roughly every decade, ~$1,000 at 28, ~$2,000 at 38, ~$4,000 at 48. One purchase, two completely different timelines."
                       ]),
                Lesson(id: "bc_07", title: "Scam Protection", subtitle: "Protect yourself from financial predators", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .quickPractice,
                       contentByAge: [
                        .youngTeen: "If someone promises easy money or asks for your personal info online, it's almost always a scam. Period.",
                        .midTeen: "Scams target teens because you're online a lot and newer to money. Two red flags catch most of them: a guaranteed high return with zero risk (real investing always has risk), and being asked to pay a fee upfront to claim a prize or job. Real money never works that way.",
                        .olderTeen: "Common scams: phishing, job scams, crypto pump-and-dump, romance scams. Red flag: urgency + guaranteed returns + secrecy."
                       ],
                       examplesByAge: [
                        .youngTeen: "DMs saying you won a gift card, fake job offers that pay way too much, 'invest $50 get $500 tomorrow', all scams.",
                        .midTeen: "A 'job' asks for your SSN before you've even interviewed: that's identity theft, not hiring. A 'guru' DMs you a guaranteed 30%-a-month return: no real investment promises that. The signs repeat: urgency, secrecy, and money or info wanted upfront.",
                        .olderTeen: "Verify every financial opportunity independently. Real investments don't need urgency or secrecy. Use FINRA BrokerCheck."
                       ]),
                Lesson(id: "bc_09", title: "Choose Your Bank", subtitle: "Not all banks are equal", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "Same $200, two banks, one year later: Bank A quietly fee'd it down to $56. Bank B grew it to $208. Picking the bank is a 10-minute decision that decides which story is yours, here's how to spot Bank B.",
                        .midTeen: "Here are the accounts you can actually open as a teen: a teen checking account (joint with a parent, usually $0 fees), a custodial savings account, and, if you have any earned income, even babysitting cash, a custodial Roth IRA. Both banks and credit unions insure your money up to $250,000 (FDIC/NCUA).",
                        .olderTeen: "Banking selection criteria: FDIC/NCUA insurance, monthly maintenance fees, minimum balance requirements, overdraft policies, ATM network, APY on savings, and digital features. Credit unions are member-owned nonprofits, often lower fees and better rates."
                       ],
                       examplesByAge: [
                        .youngTeen: "The math from the intro: $12/month in fees (what some big banks charge if your balance is low) eats $144 a year, more than half your $200. An online bank charges $0 and pays ~4%. Same money, opposite endings. Always ask one question: 'what are ALL the fees?'",
                        .midTeen: "The teen-account fee trap: some banks convert your free teen account to a fee-charging adult account on your 18th birthday automatically. Credit unions (member-owned nonprofits) and online banks usually don't. Ask before you open, not after the first $12 disappears.",
                        .olderTeen: "Optimal setup: local credit union for primary checking (lower fees, human service), online HYSA like Marcus/Ally/SoFi for emergency fund (compare current APYs), separate brokerage for investing. Never keep more than $250k at any single institution, FDIC limit."
                       ]),
                Lesson(id: "bc_10", title: "How Ads Hack Your Brain", subtitle: "What marketers don't want you to know", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .dragAndDrop,
                       contentByAge: [
                        .youngTeen: "Companies spend billions learning how to make you buy. One favorite trick is fake scarcity: 'Only 3 left!' creates panic so you buy before thinking, even though the warehouse is usually full. Spotting the trick is how you keep your money.",
                        .midTeen: "Advertising psychology uses proven techniques to trigger purchases: artificial scarcity, social proof, price anchoring, and FOMO. Recognizing them makes you immune.",
                        .olderTeen: "Behavioral economics weaponized by marketers: artificial scarcity ('only 3 left!'), social proof, decoy pricing, sunk cost exploitation, and dark patterns in app design, intentionally difficult cancellation flows, pre-checked add-ons, hidden fees revealed at checkout."
                       ],
                       examplesByAge: [
                        .youngTeen: "'Only 3 left!' creates panic you wouldn't otherwise feel. 'Everyone's buying this!' makes you follow the crowd. These are manufactured feelings, not facts.",
                        .midTeen: "Buy now pay later was engineered to reduce purchase hesitation. Free trials auto-renew because cancellation friction is intentionally high. Every dark pattern has a name and a dollar value to the company.",
                        .olderTeen: "The FTC requires disclosures for paid endorsements but enforcement is limited. TikTok shopping, influencer marketing, and native advertising blur paid content and genuine recommendation. Apply source skepticism to all financial content on social media, assume any recommendation has a financial motive."
                       ]),
                Lesson(id: "bc_11", title: "Venmo, Cash App, and the Scams That Live There", subtitle: "Instant money has no undo button", xpReward: 125, coinReward: 30, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .dragAndDrop,
                       contentByAge: [
                        .youngTeen: "Venmo and Cash App money moves like cash in a hallway: the second you hand it over, it's gone. No bank teller, no undo button, no dispute department like a credit card has. Between friends, that's fine. With strangers, that's exactly why scammers love it.",
                        .midTeen: "One rule explains every payment-app scam: P2P transfers are instant and irreversible. A credit card has a chargeback, a fraud department that can claw money back. Venmo, Cash App, and Zelle treat a payment like handed-over cash, so every scam is just a creative way to make you press Send first: fake buyers, fake 'payment pending' screenshots, fake emergencies. The universal tell is pressure, anyone rushing you to send RIGHT NOW is running a script.",
                        .olderTeen: "The mechanic scammers exploit: federal fraud protections cover UNAUTHORIZED transfers, someone hacking your account, not payments you were tricked into authorizing yourself. That one line is why 'I got scammed' usually ends with 'and the app couldn't help.' Every red flag here, pay-before-you-see, screenshot proof, accidental transfers, manufactured urgency, is someone engineering you into pressing Send. If you do get hit: report the payment in the app immediately, then at reportfraud.ftc.gov. Recovery is rare; reports are how the accounts get shut down."
                       ],
                       examplesByAge: [
                        .youngTeen: "A stranger online is 'selling' concert tickets but needs Cash App payment first. You send $60, they vanish, no tickets, no refund, no bank to call. The rule: never send money to someone you've never met for something you don't have yet.",
                        .midTeen: "You're selling AirPods. The 'buyer' sends a screenshot: 'payment pending, ship them and it'll clear.' Screenshots are free to fake, and real P2P payments land instantly, there is no legitimate 'pending until you ship.' Money in your actual balance, inside the app, is the only proof that counts. No balance, no deal.",
                        .olderTeen: "The 'accidental transfer' scam, play by play: a stranger sends you $500, then begs 'wrong person, please send it back!' You send $500 of YOUR money. Weeks later the original $500 vanishes, it was funded by a stolen card, and when the real cardholder disputes it, the app claws it back. You're out $500. The counter-move: never send it back yourself. Report it in the app and let the platform reverse it."
                       ]),
                Lesson(id: "bc_08", title: "Budget Challenge", subtitle: "Test your money skills", xpReward: 200, coinReward: 50, duration: 10, type: .challenge,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .budgetSlider,
                       contentByAge: [
                        .youngTeen: "Time to put it all together. Give every dollar a job before the month starts (that's zero-based budgeting) so income minus all your assigned spending lands at zero. Then watch the categories that swing, like food and gas, and decide where any leftover goes.",
                        .midTeen: "Build a full monthly budget from scratch using zero-based budgeting: every dollar gets a job until income minus spending hits zero. Plan extra room for variable expenses (food, gas) that change month to month, and when a category comes in under, redirect the surplus to savings or debt on purpose.",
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
            accentColor: EcilyDesign.Colors.wallStreetGreen,
            backgroundColor: Color(hex: "#050F0A"),
            secondaryColor: EcilyDesign.Colors.wallStreetGold,
            unlockLevel: 2,
            sceneType: .wallStreet,
            lessons: [
                Lesson(id: "ws_01", title: "What Is a Stock?", subtitle: "Own a piece of the world", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "A stock is a tiny piece of a company. Buy Apple stock = you own a tiny piece of Apple.",
                        .midTeen: "Stocks are ownership shares in a company. When the company grows, your stock value grows.",
                        .olderTeen: "A stock (a share, or 'equity') is fractional ownership: you own a sliver of the company's earnings and assets. Two numbers describe it. Price is what buyers and sellers agree on today, partly mood. Intrinsic value is what the business is actually worth based on its earnings and assets. They drift apart, and buying when price sits below value is the whole game."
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
                        .olderTeen: "Exchanges like the NYSE and NASDAQ are just nonstop auctions. Every second from 9:30AM to 4PM ET, the highest price a buyer will pay meets the lowest a seller will take, and that handshake becomes the quoted price. So the 'price' is never a fixed fact, it is the last trade that cleared."
                       ],
                       examplesByAge: [
                        .youngTeen: "Imagine if everyone in school could buy and sell pieces of the school store, prices go up when everyone wants a piece, down when nobody does.",
                        .midTeen: "Good news usually lifts a price, bad news drops it. But here is the twist that trips people up: if everyone already expected the good news, it is 'priced in' and the stock can fall anyway. A company beats earnings by 20%, but traders hoped for 30%, so it drops 5%. The market trades the surprise, not the headline.",
                        .olderTeen: "Pre-market and after-hours trading exists but has lower liquidity. Institutional investors move markets; retail follows."
                       ]),
                Lesson(id: "ws_03", title: "Index Funds", subtitle: "The smarter way to invest", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "Instead of picking one stock and hoping, an index fund buys a tiny piece of hundreds of companies at once.",
                        .midTeen: "Index funds track a market index like the S&P 500. Instead of picking winners, you own the whole market.",
                        .olderTeen: "Index funds just hold the whole market and barely trade. Paid stock-pickers ('active' funds) try to beat it, and over 15 years about 92% of them fail (SPIVA data). The reason is fees: an active fund's 1% yearly cut versus a Vanguard index fund's 0.04% (that yearly cut is the 'expense ratio') quietly bleeds your returns every single year."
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
                        .youngTeen: "Start small and near: $25/week in a 4% savings account is $600 in six months, a phone, paid in cash, plus a few dollars of interest you didn't work for. Now the kicker: keep that habit and invest it, and $1,000 left alone at 7% from age 18 is ~$24,000 by 65. Same snowball, bigger hill.",
                        .midTeen: "$100/month is $1,200 by this time next year, concert tickets AND the start of a car fund, with interest helping. Long game: that same $100/month at 7% from 18 to 65 grows to roughly $440,000. Starting at 30 instead reaches only about $180,000. The habit pays now; the head start pays forever.",
                        .olderTeen: "Rule of 72: divide 72 by your return rate = years to double. At 7%: ~10 years. So your summer-job $2,000 is ~$4,000 at 28, ~$8,000 at 38, and the doubling never stops. Near-term version: a 4% HYSA doubles in 18 years, but it also pays you real cash every single month while you save for the car."
                       ]),
                Lesson(id: "ws_05", title: "Roth IRA", subtitle: "The teen wealth cheat code", xpReward: 200, coinReward: 50, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "A Roth IRA is a special account where money from a real job grows completely tax-free, and here's the part nobody mentions: the money you put in can come back OUT any time, penalty-free. It's not locked away until you're old. It's a tax-free snowball you can still reach.",
                        .midTeen: "Roth IRA: contribute after-tax money, it grows tax-free forever. There's an annual cap (\(FinancialFacts.iraLimit) this year, IRS.gov has the current number). And you need earned income to contribute.",
                        .olderTeen: "Roth IRA advantages: tax-free growth, no RMDs, contributions can be withdrawn anytime penalty-free. Annual limit: \(FinancialFacts.iraLimit) (adjusts with inflation, verify at IRS.gov). Must have earned income equal to or greater than contribution."
                       ],
                       examplesByAge: [
                        .youngTeen: "Watch one summer-job $1,000 snowball at 7%: $1,070 after year one. ~$1,400 by year five. ~$2,000 by 25, and your original $1,000 stays withdrawable the whole time if life happens. Leave it alone and it's ~$29,000 by 65, completely tax-free. One summer. One form.",
                        .midTeen: "Near-term: contributions are always withdrawable, so a Roth quietly doubles as a backup emergency fund while it grows. Long-term: max it for 10 years starting at 18 (~$75,000 in) and at 7% it's on track for roughly $1M by 65, all tax-free.",
                        .olderTeen: "You have a W-2, so you can open one THIS year, that's the whole unlock. Custodial Roth if you're under 18 (Fidelity and Schwab offer them, a parent co-signs). Contribute up to your earned income or the annual limit, whichever is smaller. Fund it with one index fund and stop touching it."
                       ]),
                Lesson(id: "ws_06", title: "401k & Employer Match", subtitle: "Free money you're leaving behind", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "Hidden loot, real version: your future boss will owe you free money, and most adults never collect it. It's called a 401k match, your job adds extra money on top of what you save. You don't need it today; you need to be the person who grabs it on day one.",
                        .midTeen: "A 401k lets you invest pre-tax money for retirement. Many employers match up to 3-6% of your salary, that's free money you're leaving if you don't contribute.",
                        .olderTeen: "Traditional 401k: pre-tax contributions reduce taxable income now, taxed on withdrawal. Roth 401k: post-tax now, tax-free later. Employer match = 50-100% instant return. Maximize before taxable investing."
                       ],
                       examplesByAge: [
                        .youngTeen: "The loot math: job pays $30k. You save 5% ($1,500), boss adds $900, free, every year, forever. About 1 in 4 workers never claims it. Knowing this one fact at 13 makes you richer than most adults at 30.",
                        .midTeen: "At $40k salary, 6% contribution = $2,400 from you. 4% match = $1,600 free. $4,000/year invested before taxes.",
                        .olderTeen: "The 401k has an annual employee contribution limit (\(FinancialFacts.limit401k) this year, IRS.gov has the current number). With $50k salary and 6% match: $3,000 free. Not contributing to get the match is leaving 100% ROI on the table."
                       ]),
                Lesson(id: "ws_07", title: "ETFs vs Mutual Funds", subtitle: "Know what you're buying", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "Quick decoder, not a quiz: both are baskets holding hundreds of stocks. ETF = a pizza you can sell any slice of anytime. Mutual fund = whole pizza, sold once a day. For you, the answer is short: when you invest someday, you'll probably buy the ETF. Done.",
                        .midTeen: "You have $50 and want to invest, here's literally what happens: open a brokerage, search an S&P 500 ETF, buy $50 of it (fractional shares make any amount work). The ETF-vs-mutual-fund debate mostly ends there: ETFs are the cheaper, simpler version of the same basket.",
                        .olderTeen: "The decision in one line: buy the ETF version of the index fund, lower fees, no minimums, more tax-efficient. Everything else about fund structure is trivia until you're managing serious money."
                       ],
                       examplesByAge: [
                        .youngTeen: "One stock = betting on one player. An ETF = drafting the entire league with one purchase. That's why it's the default first investment.",
                        .midTeen: "Your first $50 in an S&P 500 ETF makes you a part-owner of Apple, Microsoft, Amazon, and ~497 other companies at once. That's the whole pitch, instant diversification for the price of a hoodie.",
                        .olderTeen: "What fees actually cost: on $10,000, a 0.03% ETF charges $3/year, while the average active mutual fund (0.68%) charges $68/year, and that gap compounds against you for decades. Worse, some mutual funds add a 'load,' a sales commission of around 5% just to buy in, so $10,000 starts as $9,500. ETFs and no-load index funds skip that entirely. Pick the low fee, skip the load."
                       ]),
                Lesson(id: "ws_08", title: "Dollar Cost Averaging", subtitle: "Invest without timing the market", xpReward: 125, coinReward: 30, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "Instead of trying to buy at the perfect time, just invest the same amount every month. Works better than guessing.",
                        .midTeen: "Dollar cost averaging means investing a fixed amount regularly regardless of price. Buy more shares when cheap, fewer when expensive.",
                        .olderTeen: "DCA eliminates timing risk and reduces average cost per share over volatile periods. Psychologically removes the temptation to time the market, which even professionals fail to do consistently."
                       ],
                       examplesByAge: [
                        .youngTeen: "Invest $50 every month no matter what. Some months you buy at $10/share, some at $8. Over time your average is always cheaper than just guessing.",
                        .midTeen: "$200/month into S&P 500 ETF for 1 year. Sometimes you buy high, sometimes low. Your average cost beats lump-sum investing most of the time.",
                        .olderTeen: "Clearing up the confusion: 'lump sum beats DCA' only matters if you HAVE a lump sum (inheritance, big bonus), then investing it all at once usually wins. If you're investing from a paycheck, DCA isn't a strategy choice, it's just what investing every payday IS. You're already doing it right."
                       ]),
                Lesson(id: "ws_09", title: "Risk vs Reward", subtitle: "The most important investment rule", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "Higher risk = chance of bigger rewards AND bigger losses. Lower risk = smaller but safer gains. No such thing as high return with zero risk.",
                        .midTeen: "Risk and return are directly related. Stocks: high risk, high reward. Bonds: lower risk, lower return. Cash: no risk, inflation risk.",
                        .olderTeen: "The real numbers: the S&P 500 dropped 34% in five weeks in March 2020, then fully recovered in five months. At 18, a crash is a discount, you have decades to recover and you're still buying. At 65, the same crash is a disaster. Same risk, opposite meaning, purely because of time."
                       ],
                       examplesByAge: [
                        .youngTeen: "Savings account: safe but earns almost nothing. Stocks: can double OR drop 50%. Crypto: can 10x OR go to zero. Higher risk = higher chance of both outcomes.",
                        .midTeen: "Your age determines your risk tolerance. At 16 you have 50 years to recover from losses. At 65 you don't. Hence stocks when young, bonds when older.",
                        .olderTeen: "Allocation rule of thumb: 110 minus your age = your stock percentage. At 18 that is 92% stocks, at 65 it is 45%. And when you compare two funds, do not just chase the bigger number: a fund returning 9% with calm, small swings beats one returning 10% with stomach-churning ones, because the smoother ride means you are far less likely to panic-sell at the bottom. Return per unit of risk is the real scoreboard."
                       ]),
                Lesson(id: "ws_11", title: "Bonds: Lending Money for Returns", subtitle: "The other half of investing", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "2022 was the year boring beat everything: stocks crashed, crypto imploded, and a US government savings bond paid 9.62%, the best safe return in decades. A bond is just you lending money to the government or a company, and them paying you for it. Boring is the secret weapon nobody respects until it wins.",
                        .midTeen: "Start with the upset: I-Bonds paid 9.62% in 2022 while the S&P 500 fell 19%. That's what bonds are FOR, when you lend money (to the US Treasury, a company, or a city) you get paid steady interest no matter what stocks are doing. Different tool, different job.",
                        .olderTeen: "The 2022 upset, I-Bonds at 9.62% while stocks fell 19%, shows the one bond mechanic worth knowing: bond returns come from interest rates, not company profits. When rates rise, new bonds pay more (and existing ones are worth less); when rates fall, the reverse. That's the whole engine."
                       ],
                       examplesByAge: [
                        .youngTeen: "Lend the US government $1,000 for 10 years and it pays you interest every single year, then hands your $1,000 back at the end. No crash can cancel it, the US has never missed a payment. That's why bonds are where people park money they cannot afford to lose.",
                        .midTeen: "Real menu, real numbers: a 1-year Treasury bill paying ~4% turns $1,000 into $1,040, guaranteed, in one year. That's how you'd park car-fund money you'll need soon: it grows, and a bad stock year can't touch it.",
                        .olderTeen: "Worked example: $5,000 of car money you need in 18 months does NOT belong in stocks, because a 2022-style year would turn it into $4,000 right when you need it. A Treasury or CD at ~4% makes it roughly $5,300 instead, guaranteed. One number to check first: the credit rating, graded AAA (safest) down to D (already defaulted). It scores the odds the borrower pays you back. US Treasuries sit near the top, so 'guaranteed' actually means something."
                       ]),
                Lesson(id: "ws_12", title: "When You Sell: Capital Gains", subtitle: "The tax that waits until you cash out", xpReward: 125, coinReward: 30, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "Buying a stock costs you nothing in tax. SELLING it for more than you paid is what gets taxed, and only the profit. The wild part: hold it longer than one year before you sell and the tax rate drops, sometimes all the way to zero.",
                        .midTeen: "When you sell an investment for a profit, that profit is a capital gain. Hold it one year or less and it's taxed like your paycheck, at your normal bracket. Hold it MORE than a year and it's a long-term gain, taxed at a lower rate: 0%, 15%, or 20%. At a teen's income, long-term is often literally 0%. Same gain, the calendar decides the tax.",
                        .olderTeen: "Realized gains are taxable; unrealized gains aren't, so simply holding defers the tax indefinitely. Short-term (held one year or less) is taxed at ordinary income rates; long-term (held over a year) gets the preferential 0/15/20% brackets. The 0% long-term bracket covers single filers up to roughly $48,350 of taxable income (2026), so a low-income young investor can realize long-term gains tax-free. Capital losses offset gains and up to $3,000 of ordinary income a year. And none of this applies inside a Roth: gains there are never taxed."
                       ],
                       examplesByAge: [
                        .youngTeen: "You put $2,000 in an ETF and it grows to $3,000. Sell at 11 months and you hand over about $120 of that $1,000 profit. Wait until 13 months and, at your income, you could owe $0. Two months of patience, $120 saved.",
                        .midTeen: "$1,000 gain, two timelines: sell before one year and it's ordinary income, about $120 at a 12% bracket. Sell after one year and the long-term rate at your income is 0%. The stock didn't change. The holding period did.",
                        .olderTeen: "$1,000 gain: short-term costs your ordinary rate (12% = $120 here); long-term at the 0% bracket costs $0. Cross the one-year line and the same sale is tax-free at low income. Day-trading turns every win into ordinary income and forfeits this, which is why 'time in the market' carries a tax edge, not just a compounding one."
                       ]),
                Lesson(id: "ws_10", title: "Paper Trading Challenge", subtitle: "Trade with $10k fake money", xpReward: 250, coinReward: 75, duration: 15, type: .challenge,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "You have $10,000 in fake money and zero real risk. Do not dump it all into one stock. Spread it across a few different kinds of companies (a tech name, a healthcare name, maybe a bond), so when one drops, the others can hold the line. That spreading is the whole skill.",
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
            accentColor: EcilyDesign.Colors.taxBlue,
            backgroundColor: Color(hex: "#050A1A"),
            secondaryColor: Color(hex: "#8FB4D6"),
            unlockLevel: 3,
            sceneType: .taxTown,
            lessons: [
                Lesson(id: "tt_01", title: "What Are Taxes?", subtitle: "Why the government takes your money", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .paycheck,
                       contentByAge: [
                        .youngTeen: "Taxes are money you pay to the government to fund schools, roads, hospitals, and everything public.",
                        .midTeen: "Let's kill the most expensive tax myth first: a raise can NEVER make you take home less money. Brackets work in slices, only the dollars inside a higher slice get the higher rate. Win that argument at lunch and you've learned more than most adults know.",
                        .olderTeen: "You already pay taxes, so skip the civics lecture: a $202.50 paycheck ($13.50/hr × 15 hrs) loses $15.49 to FICA before you ever touch it. This world is about knowing where every one of those dollars goes, and which ones you can legally get back."
                       ],
                       examplesByAge: [
                        .youngTeen: "Every road you drive on, every public school, every fire station, all paid for by taxes.",
                        .midTeen: "The myth in numbers: 'don't take the raise, it'll bump your bracket!' Wrong. If a bracket starts at $50,000, earning $50,100 means only the $100 above the line gets the higher rate, not your whole income. A raise is always more money.",
                        .olderTeen: "Your actual year at $13.50/hr, 15 hrs/week: ~$10,530 earned. Federal income tax: $0, you're under the \(FinancialFacts.standardDeductionSingle) standard deduction. FICA: ~$805 (not refundable). Anything in W-2 Box 2: refundable when you file. That's the whole map of where your money went."
                       ]),
                Lesson(id: "tt_02", title: "Your First W-4", subtitle: "Fill this out on day one of your job", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .paycheck,
                       contentByAge: [
                        .youngTeen: "You can legally work in most states at 14, so this is closer than it looks. Day one at that first job, they hand you a W-4: the form that tells your boss how much tax to hold back from each paycheck. Two minutes of knowing what it is beats an hour of panic at the hiring desk.",
                        .midTeen: "The W-4 determines your withholding, how much federal tax is taken from each paycheck. Getting it wrong means owing money in April.",
                        .olderTeen: "The W-4 was redesigned in 2020, withholding 'allowances' no longer exist. It now works in steps: Step 1 is your filing status, Step 2 has a checkbox for multiple jobs, Step 3 claims dependent credits, Step 4 lets you request extra withholding. For one simple job, completing Step 1 and signing is usually all you need."
                       ],
                       examplesByAge: [
                        .youngTeen: "You earn $500/month. W-4 tells your boss: take $40 for taxes. Then in April the government checks if you paid enough.",
                        .midTeen: "With one part-time job, most teens just fill out Step 1 (name, SSN, single filing status) and sign, the default withholding works fine. Working two jobs? Check the box in Step 2 so neither employer under-withholds.",
                        .olderTeen: "Two jobs at $250/week each: each boss withholds as if $250 is your whole income, so both use the lowest rate and together they hold back too little. Say you owe $600 for the year but only $400 got withheld. In April you write a $200 check. The fix is free: check the Step 2 box on the W-4 at your second job, or use the IRS withholding estimator at IRS.gov to set an exact extra amount."
                       ]),
                Lesson(id: "tt_03", title: "Reading a W-2", subtitle: "Decode your tax document", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .paycheck,
                       contentByAge: [
                        .youngTeen: "Heist puzzle, real version: the government already took a cut of every paycheck, and the W-2 (the paper your job sends every January) is the map showing where each dollar went. Read the map right and some of that money comes BACK to you.",
                        .midTeen: "Your W-2 is a find-the-refund puzzle. Box 1 = what you earned. Box 2 = what got sent to the government for you. If you earned under the standard deduction, most or all of Box 2 is YOUR money waiting to be claimed, Boxes 4 and 6 (Social Security, Medicare) are the part that doesn't come back.",
                        .olderTeen: "W-2 boxes decoded: 1 (federal wages), 2 (federal withholding), 3 (SS wages), 4 (SS tax), 5 (Medicare wages), 6 (Medicare tax), 12 (various codes), 16-17 (state info)."
                       ],
                       examplesByAge: [
                        .youngTeen: "Solve it: Box 1 says $8,000 earned. Box 2 says $800 already taken. But someone earning $8,000 owes $0 federal income tax, so that whole $800 is loot the government is holding for you. Filing a return is how you claim it.",
                        .midTeen: "The refund hunt in one line: Box 2 bigger than what you actually owe = money back. A teen earning $8,000 with $800 in Box 2 owes $0, file a simple return and the full $800 comes home. Skip filing and the government just keeps it.",
                        .olderTeen: "Say you have a W-2 from a store job and a 1099-NEC for $3,000 of tutoring on the side. Both land on the same 1040, so you add them together. The catch with the $3,000: no employer withheld FICA on it, so you owe self-employment tax of 15.3% (about $459) on that piece yourself. A W-2 splits that bill with your boss; a 1099 hands you both halves."
                       ]),
                Lesson(id: "tt_04", title: "FICA Taxes", subtitle: "Social Security and Medicare", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .paycheck,
                       contentByAge: [
                        .youngTeen: "A mystery for you: on a $1,000 paycheck, $76.50 vanishes before you ever see it. No one asked. You can't opt out. This lesson is the case file, who took it, where it went, and what you get back someday.",
                        .midTeen: "Case solved: the $76.50 missing from every $1,000 is FICA, 6.2% to Social Security (a retirement check with your name on it, decades out) and 1.45% to Medicare. Your employer secretly pays the same amount again on your behalf. Mandatory, invisible, and, unlike income tax withholding, never refundable.",
                        .olderTeen: "Employee FICA: 6.2% SS (up to an annual wage base around $180k, adjusted yearly) + 1.45% Medicare. Self-employed pay 15.3% (both sides). Additional 0.9% Medicare surtax above $200k."
                       ],
                       examplesByAge: [
                        .youngTeen: "Follow the trail: your $76.50 becomes this month's Social Security check for someone's grandma, and starts a tab the government keeps in YOUR name. Every dollar you pay in builds credits toward your own future check. It's not stolen; it's the longest IOU you'll ever hold.",
                        .midTeen: "On a $20/hr job working 20 hrs/week: $400/week gross. About $30.60 goes to FICA before you see any money.",
                        .olderTeen: "You mow lawns and clear $8,000 for the summer with no employer. A regular job would split FICA with your boss, 7.65% each. On your own you pay both halves, so 15.3% of $8,000 is about $1,224 in self-employment tax. One small break: you deduct half of that ($612) from your taxable income, so it stings a little less than the full sticker number."
                       ]),
                Lesson(id: "tt_05", title: "Filing Your First Return", subtitle: "Step by step", xpReward: 175, coinReward: 45, duration: 10, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .taxCalculator,
                       contentByAge: [
                        .youngTeen: "Filing taxes means telling the government what you earned. If they took too much, you get money back (refund!). If too little, you pay the difference.",
                        .midTeen: "File by April 15th every year. Gather W-2s, use free IRS Free File or FreeTaxUSA, enter your info, submit. Most teens get a refund. If you ever owe and cannot pay, still file on time: not filing costs 5% a month, while not paying costs only 0.5% a month, so filing late is ten times worse. An extension only moves the paperwork to October, not the payment, which is still due April 15th.",
                        .olderTeen: "Form 1040 structure: income → adjustments → AGI → deductions → taxable income → tax liability → credits → refund or owe. Standard deduction (single): \(FinancialFacts.standardDeductionSingle) this year, it adjusts annually."
                       ],
                       examplesByAge: [
                        .youngTeen: "Use FreeTaxUSA, it's free for most people. Enter your W-2 info, it calculates everything, submit online. Takes 20 minutes.",
                        .midTeen: "IRS Free File if your income is under the annual cap (around $80k, check IRS.gov). TurboTax/H&R Block have teen/simple returns free. April 15 deadline. File even if you think you don't owe.",
                        .olderTeen: "IRS Direct File is free for simple returns in participating states. TaxAct for DIY complexity. CPA for investments, self-employment, multiple states."
                       ]),
                Lesson(id: "tt_06", title: "Tax Deductions 101", subtitle: "Keep more of your money legally", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .taxCalculator,
                       contentByAge: [
                        .youngTeen: "Deductions are expenses that reduce how much income the government taxes. Less taxable income = less tax owed.",
                        .midTeen: "Standard deduction vs itemized: standard is simpler and higher for most people. A deduction shrinks the income you get taxed on, not your tax bill directly. So a $1,000 deduction in the 22% bracket saves you 22% of $1,000, which is $220, not the full $1,000. A credit is the stronger one: it cuts the tax itself dollar for dollar.",
                        .olderTeen: "Above-the-line deductions (student loan interest, IRA contributions) reduce AGI. Below-the-line: standard (\(FinancialFacts.standardDeductionSingle) single this year) vs itemized (mortgage interest, charitable, state and local taxes)."
                       ],
                       examplesByAge: [
                        .youngTeen: "You earned $10,000. The standard deduction is around $15,000. Since you earned less than that, you owe ZERO federal income tax. But you still pay FICA.",
                        .midTeen: "Most teens earning under the standard deduction (around $15k, it adjusts yearly) pay zero federal income tax because it wipes their taxable income out. Still file to get withholding refunded.",
                        .olderTeen: "Traditional IRA contribution reduces AGI by up to the annual IRA limit. Student loan interest deduction up to $2.5k. HSA contributions pre-tax. Strategic deduction stacking."
                       ]),
                Lesson(id: "tt_07", title: "State Taxes Deep Dive", subtitle: "Your state specific guide", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .taxCalculator,
                       contentByAge: [
                        .youngTeen: "Map game: same summer job, same hours, now drag your character across the map. Land in Texas or Florida? Your state takes $0. Land in a state with income tax? A slice disappears. Where you stand on the map changes your take-home, and most people never check.",
                        .midTeen: "Your state's bite on a summer job is the only state-tax number that matters right now. Nine states (including Texas and Florida) take zero income tax. Most others barely touch teen-level income. One lookup tells you yours.",
                        .olderTeen: "Forget the headlines about millionaires fleeing California. At YOUR income the gap is small but real. The skill: before any job (especially remote or across a state line), check your state's rate at teen income levels so the first paycheck doesn't surprise you. One trap for later: leaving a high-tax state like New York is not as simple as saying you moved. NY runs domicile audits, and you stay on the hook for NY tax until you spend under 183 days there AND build a real home base elsewhere (new license, voter registration, bank)."
                       ],
                       examplesByAge: [
                        .youngTeen: "Same $4,000 summer job: Texas keeps you whole. A few states would take a small slice, and a couple of paychecks in, you'd notice. Knowing your own state's rule is one search away.",
                        .midTeen: "Worked example at $13.50/hr, 15 hrs/week (~$10,500/year): Texas or Florida, $0 state tax. California, after its own standard deduction, roughly $50 for the whole year. The scary 13.3% rate you've heard about only kicks in above $1 million.",
                        .olderTeen: "Real numbers for a $10,500 grocery-store year: TX/FL/WA: $0. CA: ~$50 (its 1% bottom bracket, after the state deduction). A flat-tax state like PA: ~$320, flat taxes hit low earners hardest. Same job, three different paychecks. Check your state once and you're done."
                       ]),
                Lesson(id: "tt_09", title: "Selling Your Stuff", subtitle: "Depop, eBay, and the 1099-K surprise", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .taxCalculator,
                       contentByAge: [
                        .youngTeen: "Sell enough stuff on Depop, eBay, or Cash App and the app sends a form to the IRS called a 1099-K. Scary, but here's the secret: the form shows everything you SOLD, not what you EARNED. Selling your old hoodie for less than you paid isn't income. Only the stuff you sold for MORE than it cost you counts.",
                        .midTeen: "For 2026 the rule changed: once your sales on a marketplace or payment app hit \(FinancialFacts.form1099KThreshold) in a year, they report it to the IRS on a 1099-K. The number on it is your GROSS sales, including fees and shipping, so it always looks bigger than what you actually made. You owe tax only on PROFIT: sale price minus what you paid minus fees. Old clothes sold at a loss are not taxable. Sneakers you flipped for a gain are.",
                        .olderTeen: "The 1099-K threshold dropped to \(FinancialFacts.form1099KThreshold) for 2026 (down from $5,000 in 2024 and $2,500 in 2025). It reports gross proceeds, not income. Personal items sold at a loss are neither deductible nor taxable, but you still report the 1099-K so the IRS doesn't treat the full amount as unreported income. Resale for profit is taxable, and if it grows into a trade or business it moves to Schedule C and can trigger self-employment tax above $400 of net. Keep cost-basis records: receipts are what turn a scary gross number into your real, much smaller, taxable profit."
                       ],
                       examplesByAge: [
                        .youngTeen: "You sold $900 of stuff on Depop, so a 1099-K shows up. Most was old clothes you sold for less than you paid: $0 tax. But you flipped sneakers you bought for $120 and sold for $300. Only that $180 of profit is income, not the whole $900.",
                        .midTeen: "1099-K says $900. Ignore it and the IRS assumes all $900 was profit and bills you for it plus a penalty. Pay on the full $900 and you overpay on money that was never income. Report the real $180 profit and you owe about $22. Same form, three very different outcomes, decided by whether you kept your receipts.",
                        .olderTeen: "Gross 1099-K of $900: $600 was personal items sold at a loss (report, owe nothing), $180 was net flip profit (taxable), and fees inflate the gross. Reconcile it on Schedule 1 or Schedule C, net your basis, and the taxable number collapses from $900 to $180. The audit-bait move is leaving a 1099-K off the return entirely. The IRS already has a copy."
                       ]),
                Lesson(id: "tt_08", title: "Tax Master Challenge", subtitle: "File a complete mock return", xpReward: 250, coinReward: 75, duration: 12, type: .challenge,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .taxCalculator,
                       contentByAge: [
                        .youngTeen: "You've got a fake W-2 and a side-gig 1099. First add both incomes together to get your total. Then subtract the standard deduction (about $15,000), and only what is left gets taxed. If $7,400 is left and your rate is 10%, your tax is $740. Compare that to what was already withheld, and the difference is your refund.",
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
            secondaryColor: Color(hex: "#D69BB0"),
            unlockLevel: 4,
            sceneType: .creditCity,
            lessons: [
                Lesson(id: "cc_01", title: "What Is Credit?", subtitle: "Borrowed trust", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .creditSimulator,
                       contentByAge: [
                        .youngTeen: "Credit is the ability to borrow money and pay it back later. Your credit score shows lenders if they can trust you.",
                        .midTeen: "Two people buy the same house. One has a 750 credit score, the other 580. The 750 pays about $150,000 LESS over the loan, for the identical house. That number is what credit is: a score that prices every dollar you'll ever borrow.",
                        .olderTeen: "Same house, two buyers: 750 score vs 580 score, roughly $150,000 difference in total interest. That's the whole concept in one number. Credit is the invisible scoreboard that sets your price on apartments, car loans, sometimes even job offers, and you're about to start playing whether you want to or not."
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
                        .youngTeen: "Everyone starts this game at the same level: no score at all. The climb from 300 to 850 is a skill rating, and only a few moves actually move the bar: pay on time (the big one), keep balances tiny, and start early. The simulator below lets you run a character up the ladder and see which moves matter.",
                        .midTeen: "FICO score components: payment history (35%), amounts owed (30%), length of history (15%), new credit (10%), credit mix (10%).",
                        .olderTeen: "FICO 8 vs FICO 9 vs VantageScore, lenders use different models. Payment history dominates. Utilization should stay under 10% for optimal scoring, not 30% as commonly stated."
                       ],
                       examplesByAge: [
                        .youngTeen: "Pay on time every month = biggest factor. Don't max out cards = second biggest. Start early = third biggest. Easy formula.",
                        .midTeen: "One late payment can drop your score 100 points. One missed payment stays on your report 7 years. Time is the only real cure.",
                        .olderTeen: "Utilization is just balances divided by limits. Card A: $900 owed on a $1,000 limit is 90%, which screams strain. Card B: $100 on a $5,000 limit is 2%. Together that's $1,000 owed on $6,000 of limit, so 16.7% total, but lenders also read Card A's 90% on its own. Aim for under 10% on each card AND overall."
                       ]),
                Lesson(id: "cc_03", title: "Building Credit as a Teen", subtitle: "Start early win forever", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .creditSimulator,
                       contentByAge: [
                        .youngTeen: "You can start building credit before 18 by becoming an authorized user on a trusted adult's credit card, or by opening a secured card the moment you turn 18.",
                        .midTeen: "Options: authorized user on a trusted adult's account, secured credit card, credit-builder loan. Start at 18 with a secured card, use it for one purchase/month, pay in full.",
                        .olderTeen: "Credit building strategy: become AU on a trusted adult's oldest card (inherits history). At 18: secured card → unsecured after 6-12 months. Student credit cards with no annual fee."
                       ],
                       examplesByAge: [
                        .youngTeen: "If someone you trust has good credit, ask to be added as an authorized user, you inherit their history without risk. No one available? A secured card the day you turn 18 works just as well.",
                        .midTeen: "Secured card, plainly: you put down a deposit, say $200, and that deposit becomes your credit limit. It works like a normal card and reports to all 3 bureaus, so paying it on time builds real history. After 6 to 12 clean months most issuers refund the deposit and move you to a regular card.",
                        .olderTeen: "Velocity matters: too many new accounts (5+ inquiries in 2 years) signals desperation to lenders. Strategic spacing of new applications."
                       ]),
                Lesson(id: "cc_04", title: "Good Debt vs Bad Debt", subtitle: "Not all debt is created equal", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "Good debt helps you make more money (like a student loan for a degree). Bad debt costs you money for stuff that loses value (like credit card debt for clothes).",
                        .midTeen: "Good debt: low interest, builds net worth (mortgage, student loans for high-ROI degrees). Bad debt: high interest, depreciating assets (credit cards, car loans for luxury cars).",
                        .olderTeen: "Debt ROI analysis: if borrowed money returns more than its cost, it's mathematically good debt. 3% mortgage vs 7% investment return = good. 24% credit card debt = almost never good."
                       ],
                       examplesByAge: [
                        .youngTeen: "Student loan for nursing school at 5% interest → nursing pays $70k/year → clearly worth it. Credit card for a trip at 24% interest → bad debt.",
                        .midTeen: "Mortgage at 6% on a home appreciating at 4% + equity building = good debt math. $1000 on a credit card at 24% APR = $240/year just in interest.",
                        .olderTeen: "Leverage is a multiplier, of both gains and losses. Real estate investors use debt strategically. Consumer debt almost never produces positive ROI."
                       ]),
                Lesson(id: "cc_05", title: "Credit Card Traps", subtitle: "How they get you", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "Credit cards charge crazy interest if you don't pay the full amount every month. $1,000 of debt can cost you hundreds in interest.",
                        .midTeen: "Minimum payment trap: $1,000 at 24% APR with $25 minimum payments takes 5+ years and costs $800 in interest. Always pay in full.",
                        .olderTeen: "APR, grace periods, balance transfer traps, introductory rate expiration, annual fees, foreign transaction fees. Credit cards are profitable for issuers for a reason, they profit from your mistakes."
                       ],
                       examplesByAge: [
                        .youngTeen: "You owe $500 on a credit card at 20% APR. If you only pay the minimum ($15/month), you'd pay for 4+ years and owe $300 in pure interest.",
                        .midTeen: "Buy now pay later sounds free but often has deferred interest, if you miss one payment they charge all the interest retroactively.",
                        .olderTeen: "Balance transfers: 0% promo ends, remaining balance hit with full APR retroactively in some cases. Always read the fine print on introductory offers."
                       ]),
                Lesson(id: "cc_06", title: "Predatory Lending", subtitle: "Traps designed for you", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "Some places lend money at insane rates that trap people in debt forever. Payday loans, buy-now-pay-later, rent-to-own stores.",
                        .midTeen: "Payday loans: 400%+ APR. They're designed to trap borrowers in cycles of debt. Never use them. Credit unions are the alternative.",
                        .olderTeen: "Payday lending: 391% average APR. 80% of loans rolled over. Demographically targets low-income, minorities. CFPB regulations vary by state. Alternatives: credit unions, community banks, emergency funds."
                       ],
                       examplesByAge: [
                        .youngTeen: "Payday loan: borrow $200, pay back $240 in 2 weeks. If you can't, roll it over. In 6 months you've paid $200 in fees and still owe $200.",
                        .midTeen: "Rent-to-own a $500 TV: $50/month for 18 months = $900 total. You paid $400 extra for that TV. That's predatory pricing.",
                        .olderTeen: "The real escape hatch is a credit-union Payday Alternative Loan (a PAL), capped by law at 28% APR. On a $300 emergency that's a few dollars in interest instead of the $50-plus a payday lender charges every two weeks at 391%. Credit unions built PALs on purpose to pull people out of the payday cycle, so join one before you need it."
                       ]),
                Lesson(id: "cc_07", title: "Identity Theft", subtitle: "Protect your financial identity", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .creditSimulator,
                       contentByAge: [
                        .youngTeen: "Someone stealing your personal info can open credit cards in your name and ruin your credit before you even know.",
                        .midTeen: "Identity theft can destroy a credit score you haven't even built yet. Teens are actually prime targets because they rarely check credit reports.",
                        .olderTeen: "Freeze credit at all 3 bureaus (Equifax, Experian, TransUnion), free, instant online. Check annualcreditreport.com free weekly. Place fraud alert if compromised."
                       ],
                       examplesByAge: [
                        .youngTeen: "Someone got your SSN, opened 5 credit cards, maxed them all, disappeared. You find out at 18 when you try to rent an apartment. It happens.",
                        .midTeen: "Freeze your credit at all 3 bureaus now, it's free. Means nobody can open new accounts in your name without you unfreezing it.",
                        .olderTeen: "Credit freeze vs fraud alert: freeze prevents new accounts, fraud alert requires lender verification. Freeze is stronger. Monitor with Credit Karma (Equifax/TransUnion) and Experian app."
                       ]),
                Lesson(id: "cc_08", title: "Getting Out of Debt", subtitle: "Avalanche vs snowball, which wins?", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "Race setup: two people, the exact same debts, two different strategies. Avalanche attacks the highest interest rate first, wins on math. Snowball attacks the smallest balance first, wins on momentum. Who's debt-free first? Watch the race, then pick your fighter.",
                        .midTeen: "Debt avalanche: pay minimums on all, attack highest interest rate first, saves the most money. Debt snowball: pay minimums on all, attack smallest balance first, wins psychologically. Both beat doing nothing.",
                        .olderTeen: "Avalanche is mathematically optimal, minimizes total interest paid. Snowball is behaviorally optimal, momentum from quick wins increases follow-through. Research shows snowball may produce better real-world outcomes due to behavioral factors. Hybrid: start with snowball for momentum, switch to avalanche once motivated."
                       ],
                       examplesByAge: [
                        .youngTeen: "The race, played out: $200 card at 20% and a $1,000 loan at 5%. Both racers clear the $200 card first (it's both the highest rate AND the smallest balance, they agree this round). The strategies only split when the debts get messier, and that's exactly when picking one and sticking to it wins the race.",
                        .midTeen: "Avalanche on 3 debts, credit card 24%, car loan 7%, student loan 5%: throw every extra dollar at the credit card. Once cleared, roll that full payment amount to the car loan. Waterfall effect, each payoff accelerates the next.",
                        .olderTeen: "Debt consolidation: personal loan at 10% to pay off 5 credit cards at 22% reduces rate and simplifies payments. Check origination fees, sometimes net negative. Balance transfers: 0% promo works if you'll pay full balance before promo ends. Deferred interest clauses: missing end date triggers retroactive interest on original full amount."
                       ]),
                Lesson(id: "cc_09", title: "How Lenders Actually Decide", subtitle: "You're the lender, who gets approved?", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .creditSimulator,
                       contentByAge: [
                        .youngTeen: "Flip the table: YOU'RE the bank today. Three people want to borrow your money. One pays everything on time but earns very little. One earns a lot but has missed payments. One looks perfect but applied for five other loans this week. Approve or deny? Now you know what banks check, because you just checked it.",
                        .midTeen: "Play the lender and the 5 Cs teach themselves: would they pay you back (history)? CAN they pay you back (income)? Do they have backup money (savings)? Why do they want it (purpose)? Is there something you can take if they bail (collateral)? Every application you'll ever submit gets judged by someone running this exact checklist.",
                        .olderTeen: "Here's why your first card might get DENIED, and the counter-move for each: a thin file (no history at all, fix: authorized user or secured card), income too low to list (fix: your real job counts, $13.50/hr × 15 hrs is ~$10,500/year, plenty for a student card with a $500 limit), or too many recent applications (fix: one application, then wait). Denial isn't personal; it's a checklist you can prepare for."
                       ],
                       examplesByAge: [
                        .youngTeen: "The applicant with a perfect score but zero income? Real banks deny that loan too. Score alone never tells the whole story, banks want to see the money that will actually make the payments.",
                        .midTeen: "Secured vs unsecured loans: secured (mortgage, car loan) use an asset as collateral, you get lower rates because the lender can take the asset if you stop paying. Unsecured (credit cards, personal loans), no collateral, higher rates.",
                        .olderTeen: "The number that quietly approves or denies you is DTI, your debt-to-income ratio. Add up your monthly debt payments and divide by your gross monthly income. Earn $4,000 a month with $1,800 going to debt? That's $1,800 divided by $4,000, so 45%, and most lenders draw the line at 43%. Above it they decline no matter how good your score, so the only two fixes are paying down debt or earning more."
                       ]),
                // Accuracy note: this lesson teaches the legal mechanics of co-signing
                // (full liability, both-reports visibility, DTI impact), all structural
                // facts, no prevalence statistics. Covers the CD-3 invariant: co-signing
                // creates full liability for the co-signer.
                Lesson(id: "cc_10", title: "Co-Signing: One Signature, Two Debtors", subtitle: "Your name on someone else's loan", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .creditSimulator,
                       contentByAge: [
                        .youngTeen: "A co-signer isn't a reference or a character witness. Co-signing means legally promising to pay the WHOLE loan if the other person doesn't, every dollar, not a share. You'll meet this from both sides: soon, when you ask a parent to co-sign your first car loan or apartment, and later, when a friend asks you. The loan shows up on both people's credit reports, and a missed payment damages both scores at the same time.",
                        .midTeen: "The legal core: a co-signer is a full debtor from day one. If payments stop, the lender can come straight after the co-signer, in many states without suing the borrower first. Every payment (and every miss) lands on BOTH credit reports, and the whole monthly payment counts in the co-signer's debt-to-income ratio, which can block their own car loan or mortgage later. Don't confuse it with authorized user: an AU can use a card and inherit its history but owes nothing. A co-signer may never touch the money, and owes everything.",
                        .olderTeen: "Run the lender's logic: they asked for a co-signer because their own underwriting judged the borrower too risky to lend to alone. The co-signature transfers exactly that refused risk onto you, full, equal liability, with no requirement in many states that the lender pursue the borrower first. Collections, judgments, and wage garnishment can land on a co-signer who never drove the car. The debt sits in your DTI for the life of the loan, and co-signer release clauses, where they exist at all, typically require years of perfect payments and a re-check of the borrower's credit, read: rarely granted. When is it reasonable? Family member, payment you could absorb without hardship, full account visibility (login and payment alerts), and a written exit plan to refinance into the borrower's own name."
                       ],
                       examplesByAge: [
                        .youngTeen: "You ask a parent to co-sign a $6,000 car loan. Understand what you're really asking: if you miss a payment, it's their debt and their credit score on the line, instantly, not eventually. Treat that signature like borrowed trust: show them the monthly number and exactly how your income covers it before you ask.",
                        .midTeen: "Same goal, two tools: as an authorized user on a parent's card, you inherit their payment history and owe nothing, that's the teen credit-building move. Co-signing is the opposite end: a roommate misses two payments on a loan you co-signed, and you find out from the late marks on YOUR report and the collection calls to YOUR phone. AU builds your credit at no risk to you; co-signing risks their credit to fix yours.",
                        .olderTeen: "You're 23. A good friend asks you to co-sign a $20,000 car loan because the bank said no. The script: 'I can't co-sign, but here's what I can do.' Alternatives that actually help: a secured card or credit-builder loan to fix the underlying problem, a cheaper car they qualify for alone, or a small direct loan you could afford to never see again. If you ever do co-sign: get account access and autopay alerts, and confirm the payment fits YOUR budget, because legally, it is your payment."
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
            secondaryColor: Color(hex: "#E2B08C"),
            unlockLevel: 1,
            sceneType: .firstJob,
            lessons: [
                Lesson(id: "fj_01", title: "Resume That Gets Hired", subtitle: "Build yours in 20 minutes", xpReward: 150, coinReward: 40, duration: 15, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .resumeBuilder,
                       contentByAge: [
                        .youngTeen: "A resume is a one-page document that shows a boss why they should hire you. It lists what you've done and what you're good at.",
                        .midTeen: "Your resume is your first impression. It should be one page, clean, with strong action verbs, and tailored to each job.",
                        .olderTeen: "Already employed? Then this is a different problem: your resume isn't for getting A job, it's for leveling UP from the one you have. The job you're doing right now is generating bullet points, most people just never write them down."
                       ],
                       examplesByAge: [
                        .youngTeen: "Even if you've never had a job, you can list school clubs, volunteer work, skills like coding or languages, and awards.",
                        .midTeen: "Instead of 'I helped customers' write 'Assisted 50+ customers daily in fast-paced retail environment.' Action verbs + specifics = stronger resume.",
                        .olderTeen: "Mine your current job for numbers: 'stocked shelves' becomes 'managed restock for a 40-aisle store at 15 hrs/week while in school; trained 3 new hires; trusted to close.' Same shifts, written like someone who deserves $15/hr instead of $13.50, because the next employer only knows what's on the page."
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
                        .olderTeen: "Negotiate from offer stage not application. Know market rates (Glassdoor, Levels.fyi, LinkedIn Salary). BATNA, always have another option before negotiating."
                       ]),
                Lesson(id: "fj_04", title: "Minimum Wage in Your State", subtitle: "Know your rights", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .paycheck,
                       contentByAge: [
                        .youngTeen: "Detective case: is a boss allowed to pay a 14-year-old less than the poster in the break room says? Sometimes YES, legally. There are loopholes (youth wages, tipped wages, training wages), and knowing them is how you catch the difference between a legal loophole and actual wage theft.",
                        .midTeen: "Here's how employers legally pay people less than you'd think: a federal 'youth wage' allows $4.25/hr for the first 90 days under age 20. Tipped workers can be paid as little as $2.13/hr federally if tips cover the rest. Your state may block both, which is exactly why you check YOUR state's rules, not the federal poster.",
                        .olderTeen: "The loopholes, ranked by how often they're abused: tipped wage ($2.13 federal, if tips don't bring you to minimum, the employer MUST make up the gap, and 'must' gets skipped a lot), youth wage ($4.25 first 90 days, under 20), and training-wage 'mix-ups' that never end. Each one is legal until it isn't, and the line is your state's labor law."
                       ],
                       examplesByAge: [
                        .youngTeen: "California's minimum wage is more than double the federal \(FinancialFacts.federalMinimumWage), which is all Texas requires. Same job, same hours, hundreds of dollars more per month in California. Where you live matters.",
                        .midTeen: "If a boss pays you $7.25 in California, that's illegal. You can report to your state labor board. You have protection.",
                        .olderTeen: "Audit your own paystub once: hours × rate = gross, every time. Off-the-clock setup, unpaid 'closing duties,' and tip-credit shortfalls are the three most common ways teen workers get shorted. Your state labor board takes wage-theft complaints for free, and retaliation for filing is itself illegal."
                       ]),
                Lesson(id: "fj_05", title: "Side Hustles", subtitle: "Multiple income streams", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .taxCalculator,
                       contentByAge: [
                        .youngTeen: "A side hustle is making extra money outside of a regular job. Selling stuff, lawn care, tutoring, content creation.",
                        .midTeen: "Side hustles generate additional income and diversify your earnings. Some grow into full businesses. Tax implications: you're self-employed.",
                        .olderTeen: "Side income is Schedule C self-employment. Subject to self-employment tax (15.3%) on top of income tax. Track all expenses, equipment, home office (pro-rated), mileage."
                       ],
                       examplesByAge: [
                        .youngTeen: "Reselling sneakers, mowing lawns, tutoring classmates, selling art online, being a pet sitter, all real ways teens make extra money.",
                        .midTeen: "Freelance graphic design, social media management, photography, tutoring ($25-50/hr for SAT), content creation, all scalable side income.",
                        .olderTeen: "Side hustle → LLC → tax optimization. Sole proprietor vs LLC: liability protection + tax flexibility. Quarterly estimated taxes required when earning over $1k/year self-employed."
                       ]),
                Lesson(id: "fj_06", title: "Negotiating Your Pay", subtitle: "Ask and you shall receive", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .mockInterview,
                       contentByAge: [
                        .youngTeen: "You can ask for more money. Most people never ask, but asking nicely and professionally usually works.",
                        .midTeen: "Always negotiate. The first offer is rarely the best. Know your market rate, have a number in mind, and be confident asking for it.",
                        .olderTeen: "Negotiation: never give first number, always anchor high, negotiate total comp (salary + equity + benefits + PTO), get offer in writing, 24-48hr decision window is standard."
                       ],
                       examplesByAge: [
                        .youngTeen: "Boss offers $12/hour. You can say: 'I'm really excited about this opportunity. Based on my research and the responsibilities, would $13.50 be possible?' Simple. Respectful. Works.",
                        .midTeen: "Research Glassdoor for market rate. Come with data: 'Based on my research, roles like this in this area typically pay $X. I was hoping for $Y.' Data removes emotion.",
                        .olderTeen: "Never accept verbal offers. Get written offers. Negotiate signing bonus if base is fixed. Ask about review timeline for raise eligibility. Counter once firmly, then decide."
                       ]),
                Lesson(id: "fj_07", title: "Gig Economy Taxes", subtitle: "DoorDash, Uber, freelance, don't get blindsided", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .taxCalculator,
                       contentByAge: [
                        .youngTeen: "Working for DoorDash, Uber Eats, or doing freelance work means you're self-employed. Nobody takes taxes out for you, that's YOUR job now. Ignore it and get a nasty surprise in April.",
                        .midTeen: "The horror story first: you crush a $3,000 DoorDash summer, spend it, and in April a bill for ~$460 arrives anyway. That's self-employment tax (15.3%), gig apps withhold NOTHING, so the IRS bill is entirely your problem. The fix is one habit: set aside 25-30% of every gig payout the day it lands.",
                        .olderTeen: "Self-employment tax: 15.3% (12.4% Social Security + 2.9% Medicare) on net self-employment income. Half is deductible above-the-line. Quarterly estimated taxes via Form 1040-ES. Schedule C for income reporting and business expense deductions."
                       ],
                       examplesByAge: [
                        .youngTeen: "Earn $3,000 on DoorDash over summer. Think you keep it all? You actually owe ~$460 in self-employment tax alone, plus income tax on top. Save 25-30% of every gig paycheck or you'll owe in April with nothing left.",
                        .midTeen: "Deductible gig expenses: mileage (the IRS standard mileage rate, roughly 70¢/mile, updated yearly), phone bill (% used for work), insulated delivery bags, parking fees. These reduce your taxable income. Track every expense, it adds up to hundreds saved at tax time.",
                        .olderTeen: "IRS safe harbor: pay 90% of current year tax OR 100% of prior year tax in quarterly installments to avoid underpayment penalty. The SE Tax Deduction (half of SE tax reduces your AGI) partially offsets the burden. Apps like QuickBooks Self-Employed and Keeper Tax automate expense tracking for gig workers."
                       ]),
                Lesson(id: "fj_03", title: "Your First Paycheck", subtitle: "Decode where your money went", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .paycheck,
                       contentByAge: [
                        .youngTeen: "Game: you worked 40 hours at $12.50/hr, so the envelope should say $500... right? Lock in your guess before you tear it open, because taxes and FICA fly out of every paycheck before you ever see it, and the real number is going to be lower. How much lower? That's the game.",
                        .midTeen: "Gross vs net pay. Gross = what you earned. Net = what you take home after taxes, FICA, and any deductions. That gap between the two is exactly what Tax Town breaks down.",
                        .olderTeen: "Paycheck line items: gross wages, federal withholding, SS tax (6.2%), Medicare (1.45%), state withholding, 401k contribution, health insurance premium, HSA contribution."
                       ],
                       examplesByAge: [
                        .youngTeen: "The reveal, deduction by deduction: $500 gross. FICA snatches $38.25. Federal withholding grabs ~$60. State takes its cut (varies). Final answer: $380-420. If you guessed $500, you just learned why every adult sighs on payday, and why the withheld federal tax can come back at refund time.",
                        .midTeen: "If CA resident earning $2,000/month: FICA (~$153), fed tax (~$200), CA tax (~$60) = take home ~$1,587. Your effective tax rate is about 20%.",
                        .olderTeen: "401k contributions reduce taxable income. Health insurance premiums often pre-tax (saves marginal rate). FSA/HSA also pre-tax. Optimize pre-tax benefits to maximize net pay."
                       ]),
                Lesson(id: "fj_08", title: "First Job Challenge", subtitle: "Offer letter to first raise, play it right", xpReward: 200, coinReward: 50, duration: 10, type: .challenge,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .mockInterview,
                       contentByAge: [
                        .youngTeen: "Time to run a whole first job from start to finish! Negotiate the offer, decode the paycheck, and make your first 90 days count.",
                        .midTeen: "Full first-job simulation: negotiate the offer, fill out the paperwork right, claim every benefit, and build the 90-day reputation that earns the first raise.",
                        .olderTeen: "Advanced run-through: negotiate total comp (not just the hourly rate), set your W-4 and 401k on day one, say yes to employer-paid education, and build the 90-day track record that makes the review-time raise conversation easy."
                       ],
                       examplesByAge: [:])
            ]
        )
        
        // MARK: World 6 - Crypto Zone
        static let cryptoZone = World(
            id: "crypto_zone",
            name: "Crypto Zone",
            subtitle: "Understand digital money",
            accentColor: EcilyDesign.Colors.cryptoNeon,
            backgroundColor: Color(hex: "#020A10"),
            secondaryColor: Color(hex: "#A8B0E0"),
            unlockLevel: 6,
            sceneType: .cryptoZone,
            lessons: [
                Lesson(id: "cz_01", title: "What Is Blockchain?", subtitle: "The technology behind it all", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .quickPractice,
                       contentByAge: [
                        .youngTeen: "Blockchain is a digital ledger that records transactions. Nobody can change it. Nobody owns it. Everyone can see it.",
                        .midTeen: "Blockchain is a Google Doc thousands of computers share but nobody can edit or delete. That's genuinely it. The part that matters for your money: scammers use the same unchangeable-ness against you, send crypto to the wrong person and there is no bank, no chargeback, no undo button. Ever.",
                        .olderTeen: "Skip the computer-science lecture, here's the money-relevant version: blockchain records can't be reversed, which is precisely why scammers demand crypto. No chargebacks, no fraud department, no undo. The FTC logged over $1 billion in crypto scam losses in a single recent year, and 'irreversible by design' is the reason every one of those dollars stayed gone."
                       ],
                       examplesByAge: [
                        .youngTeen: "Imagine a Google Doc that thousands of people can read but nobody can edit or delete. Every Bitcoin transaction is recorded on that Doc.",
                        .midTeen: "When you send Bitcoin, the transaction is broadcast to thousands of computers that all verify and record it simultaneously. No bank needed.",
                        .olderTeen: "How the tech gets weaponized on people your age: 'send me 0.01 BTC and I'll send back 0.02' works because the mark knows the transfer is instant and the scammer knows it's irreversible. Same with fake 'support agents' asking you to 'verify your wallet.' The blockchain isn't the scam, its permanence is the getaway car."
                       ]),
                Lesson(id: "cz_02", title: "Bitcoin vs Ethereum", subtitle: "The two giants explained", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "Bitcoin is digital gold, a store of value. Ethereum is more like a platform where developers build apps and programs.",
                        .midTeen: "One slide is enough: Bitcoin = digital gold (capped at 21 million coins, you mostly hold it). Ethereum = a platform people build apps on. The rest of this lesson is the part that actually protects you: BOTH dropped about 75% in 2022. The 'safer, established' coins still behave like a rollercoaster.",
                        .olderTeen: "The real-numbers version, no jargon: Bitcoin is hard-capped at 21 million coins, that scarcity is the entire 'digital gold' argument. Ethereum is the rails other crypto apps run on. The number that should anchor every decision: both fell roughly 75% peak-to-trough in 2022. Scarcity and utility narratives did not soften the crash by a single percent."
                       ],
                       examplesByAge: [
                        .youngTeen: "Bitcoin = the digital version of gold you save. Ethereum = the digital version of the internet people build on.",
                        .midTeen: "If Bitcoin is the dollar, Ethereum is like Venmo's network, built on infrastructure, used for apps and transactions.",
                        .olderTeen: "Worked drawdown: $1,000 split across BTC/ETH at the November 2021 peak was worth roughly $250 a year later. It later recovered, but only for people who could wait years and didn't need the money. That waiting power, not picking the 'right' coin, is the whole skill."
                       ]),
                Lesson(id: "cz_03", title: "Crypto vs Stocks", subtitle: "Know the difference", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "Stocks are pieces of real companies with real earnings. Crypto is different, its value depends on what people believe it's worth.",
                        .midTeen: "Stocks: backed by company earnings, regulated, established history. Crypto: no earnings backing, less regulated, volatile, new asset class.",
                        .olderTeen: "Equities: intrinsic value from DCF analysis, dividends, book value. Crypto: no cash flow, valued on utility/adoption/scarcity/speculation. Correlation to equities increasing over time."
                       ],
                       examplesByAge: [
                        .youngTeen: "Split screen, same bear market: $100 of Apple drops to $70, ouch. $100 of Bitcoin drops to $25, that's not ouch, that's a different sport. Apple kept selling iPhones the whole way down; Bitcoin's only product is belief. Open the trading sim and feel the difference yourself.",
                        .midTeen: "Apple stock dropped 30% in 2022, scary. Bitcoin dropped 75% that same year. Same bear market, completely different magnitude. That's the risk difference.",
                        .olderTeen: "Efficient market hypothesis applies weakly to crypto (less institutional analysis, more retail). Higher alpha potential but also higher fraud risk. Regulatory risk is existential."
                       ]),
                Lesson(id: "cz_04", title: "Volatility & Risk", subtitle: "Why crypto is different", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "Crypto can go up 50% or down 50% in a week. It's exciting but also dangerous. Never invest money you can't afford to lose.",
                        .midTeen: "Bitcoin 2021: $69k. 2022: $16k. 75% drop. 2024: $73k. This volatility is normal for crypto, stomach it or don't invest.",
                        .olderTeen: "Crypto volatility: Bitcoin realized volatility ~60% annualized vs S&P 500 ~15%. Position sizing critical, most advisors recommend <5% of portfolio in crypto even for believers."
                       ],
                       examplesByAge: [
                        .youngTeen: "Run it in the sim, not your life: put pretend car savings ($2,000) into crypto and watch a 70% drop leave you $600. Feel that stomach-lurch on fake money once and you'll never need the lecture, only invest what you'd be okay losing completely.",
                        .midTeen: "Rule: never invest in crypto money you need in the next 5 years. It might be down exactly when you need it.",
                        .olderTeen: "Correlation breakdown during liquidity crises, 2022 showed crypto correlating with NASDAQ in downturns. Diversification benefit disappears exactly when you need it."
                       ]),
                Lesson(id: "cz_05", title: "NFTs, What Went Wrong", subtitle: "The lesson everyone learned", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .stockTrade,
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
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "Here's the truth: you can't legally open a crypto exchange account until you're 18, and that's fine. The smartest move right now is understanding how it works, so IF you ever invest, you already know the risks before a single dollar is at stake.",
                        .midTeen: "You can't legally trade crypto until 18 (exchanges are required to verify age). Use these years to learn the principles: position sizing (most advisors say 5% of a portfolio max), why long-term holders beat traders, why people stick to BTC/ETH over hyped altcoins, and how scams work.",
                        .olderTeen: "If you're 18+ and choose to invest: small allocation (≤5%), long-term hold, BTC/ETH over speculative altcoins. Tax note: held >1 year qualifies for long-term capital gains rates. Security: 2FA everywhere, never share a seed phrase, self-custody via hardware wallet for significant amounts. Under 18? None of this is available to you yet, and waiting costs you nothing."
                       ],
                       examplesByAge: [
                        .youngTeen: "Practice in the simulator below: 'invest' a pretend amount, then live through a -75% crash on funny money. Panic-sell or diamond-hand, either way you'll learn YOUR reaction before a single real dollar is ever at stake. That's the homework most adults who lost money skipped.",
                        .midTeen: "Paper-trade a $50/month DCA plan and watch how your average cost changes as prices swing. Learn the safety rules now: 2FA on everything, never share a seed phrase, and 'guaranteed returns' always means scam. When you're 18 you'll be ready, most adults who lost money in crypto skipped this step.",
                        .olderTeen: "Tax loss harvesting in crypto (no wash sale rule currently). A Roth IRA can hold spot Bitcoin ETFs for tax-free growth. On-chain self-custody vs custodial exchange risk, exchanges have collapsed and taken customer funds with them (FTX, Celsius)."
                       ]),
                Lesson(id: "cz_07", title: "Crypto and Taxes", subtitle: "Every swap is a taxable event", xpReward: 125, coinReward: 30, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .taxCalculator,
                       contentByAge: [
                        .youngTeen: "You can't trade crypto yet, exchanges check at 18, but bank this fact now: crypto is NOT invisible money. Every trade is recorded on a public ledger forever, and exchanges report directly to the IRS. The 'they'll never know' plan has cost people their savings plus penalties. When you do trade someday, you'll be the one who knew the rules first.",
                        .midTeen: "The rule almost every new trader learns too late: the IRS treats crypto as PROPERTY, not money. Sell it, swap one coin for another, or buy something with it, each is a taxable event, even if you never touch dollars. Swap Bitcoin you bought for $400 when it's worth $1,000, and tax is owed on the $600 gain the moment you swap. The exchange reports the trade whether you do or not.",
                        .olderTeen: "Three mechanics to know cold: (1) Cost basis, what you paid, sets every gain or loss: proceeds minus basis, calculated per trade. (2) Form 1099-DA: since 2025, US exchanges report your sales straight to the IRS, so 'forgetting' is now an automatic mismatch letter. (3) Losses work FOR you: realized crypto losses offset gains, plus up to $3,000 of ordinary income per year, and crypto currently has no wash sale rule, so harvesting a loss is legal even if you buy back in."
                       ],
                       examplesByAge: [
                        .youngTeen: "Someone swaps their Bitcoin for a meme coin and never cashes out to dollars. No cash ever touched their bank account, and they STILL owe tax on the Bitcoin's gain. That's the trap to remember: in crypto, trading IS cashing out as far as the IRS is concerned.",
                        .midTeen: "Real sequence: buy $500 of ETH. It grows to $900. You swap it all for SOL. That swap just locked in a $400 taxable gain, reportable this year, even though you own zero extra dollars. If the SOL then drops to $300, that does NOT undo the $400 gain you already realized. Crypto taxes run on each trade, not on your overall vibe.",
                        .olderTeen: "Loss harvesting in practice: you're up $800 on a coin you sold, down $600 on another you still hold. Sell the loser before December 31 and your taxable gain drops to $200. Bonus: anything held over a year gets long-term capital gains rates, at teen income the 0% bracket is realistic. Track every trade: the exchange's 1099-DA covers sales on its platform, but cost basis across wallets is still your job."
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
            secondaryColor: Color(hex: "#B8A88E"),
            unlockLevel: 5,
            sceneType: .realEstate,
            lessons: [
                Lesson(id: "re_01", title: "Renting vs Buying", subtitle: "The real math", xpReward: 125, coinReward: 30, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "Renting = paying someone else for a place to live. Buying = you own it, so every payment slowly builds wealth instead of disappearing. That is why the typical homeowner is worth about 40 times what a renter is worth.",
                        .midTeen: "Buying builds equity. Renting gives flexibility. The real answer depends on how long you'll stay, your down payment, and the local market.",
                        .olderTeen: "Your first place after graduation will be a rental, and that is the mathematically correct call. Buying costs 6 to 8% in fees just to enter and exit, so you need 5+ years in one spot to break even. The one-question framework: 'will I still be in this city in 5 years?' No (or not sure) = rent, invest the difference, zero guilt. When you do buy, owning pays you four ways at once: rent or saved rent, appreciation, tax breaks, and loan paydown."
                       ],
                       examplesByAge: [
                        .youngTeen: "Put $60k down on a $300k house and you control the whole $300k with leverage. If it rises 5% ($15k), that gain is on the full house, not just your $60k, so your real return is 25%. That is how owners pull ahead of renters over time, even when month to month a $1,800 mortgage looks pricier than $1,500 rent.",
                        .midTeen: "If you'll move in 3 years: rent. If you'll stay 7+ years in the same city: buying often wins. Rule of thumb only, always run the math.",
                        .olderTeen: "$50k down on a $250k home is leverage: a 5% gain ($12,500) is a 25% return on your actual cash. On top of that, the four return engines stack: rent you no longer pay, appreciation, tax benefits like depreciation and the interest deduction, and loan paydown chipping the balance every month. No other common asset pays all four at once."
                       ]),
                Lesson(id: "re_02", title: "How Mortgages Work", subtitle: "The biggest loan you'll ever take", xpReward: 125, coinReward: 30, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "Plot twist first: a $250,000 house actually costs about $540,000. The extra $289,640 is pure interest on the 30-year loan, almost a second house, paid to the bank. THAT's what a mortgage is, and seeing the trick now is why future-you won't be shocked by it.",
                        .midTeen: "Mortgage basics: principal + interest + PMI (if under 20% down) + property taxes + insurance (PITI). Two quick checks before you commit: the price-to-rent ratio (home price divided by yearly rent, above 20 favors renting) and the break-even horizon (the years you must stay for buying to beat renting, often 5 to 10 once you count fees).",
                        .olderTeen: "Fixed vs ARM: fixed predictable, ARM lower initial rate with risk. Amortization front-loads interest, so in year 1 of a 30yr mortgage 80%+ of the payment is interest. Before buying, screen the deal: price-to-rent above ~20 leans rent, and the break-even horizon (closing ~2 to 5%, selling ~6%, plus carrying costs) often means staying 5 to 10 years for buying to win."
                       ],
                       examplesByAge: [
                        .youngTeen: "The receipt: borrow $250k at 6% for 30 years = $1,499/month, $539,640 total. The same trap is everywhere: phone plans, car loans, all of it. Long loan + interest = you pay way more than the price tag. And because buying carries fees on the way in and out, you usually need to stay 5 to 10 years before owning beats renting. The sticker is never the cost.",
                        .midTeen: "$300k mortgage at 7% vs 6%: $332/month difference. Over 30 years: $119,520 more. A half-point difference in rate matters enormously.",
                        .olderTeen: "True ownership cost on a $400k home, 20% down at 7%: mortgage ~$2,130, plus property tax (~1.2% = $400/mo), insurance (~$150/mo), and maintenance (~1% = $333/mo) is about $3,000/mo versus $1,800 rent. The $80k down also gives up market returns. Lenders still check DTI under 43% and front-end housing under 28%, but the real call is that monthly gap."
                       ]),
                Lesson(id: "re_03", title: "Down Payments", subtitle: "How much do you actually need?", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "A down payment is the chunk of cash you pay upfront when buying a house. More down = smaller loan = less interest. Put under 20% down and you also pay PMI, an extra fee that protects the bank (not you) until you own 20% of the home.",
                        .midTeen: "Down payment options: 3% conventional, 3.5% FHA, 0% VA/USDA. Less than 20% means paying PMI (~0.5-1% annually) until you hit 20% equity.",
                        .olderTeen: "Down payment tradeoffs: larger down = lower rate, no PMI, less interest. But opportunity cost of capital deployed in illiquid real estate vs market. First-time buyer programs vary by state."
                       ],
                       examplesByAge: [
                        .youngTeen: "20% on a $300k house = $60,000 upfront. 3% = $9,000. Lower upfront means higher monthly payment and an extra PMI charge until you build equity.",
                        .midTeen: "PMI is charged on the loan, not the price. Buy a $350k home with 10% down ($35k) and your loan is $315k. At 0.8% PMI, that is $315,000 times 0.008 = $2,520 a year (about $210/mo) until you hit 20% equity. FHA works similarly with its MIP, handy when you cannot save 20%.",
                        .olderTeen: "The 80/10/10 piggyback dodges PMI: an 80% first mortgage, a 10% second mortgage or HELOC, and 10% down. The first loan stays at 80%, so PMI never applies. Watch the second loan's rate, since it can cost more than PMI would. State assistance programs (0 to 3% grants, income limits) are the other route in."
                       ]),
                Lesson(id: "re_04", title: "Building Equity", subtitle: "Your property working for you", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "Equity is how much of your home you actually own. It grows two ways: the home gains value, and your monthly payment chips at the loan on a schedule called amortization. Early on, most of each payment is interest, so equity builds slowly at first.",
                        .midTeen: "Equity = home value - mortgage balance. It grows through payments and appreciation. Can be accessed via HELOC or cash-out refinance.",
                        .olderTeen: "Equity building: amortization (slow initially), appreciation, principal paydown. HELOCs and HELs access equity. Cash-out refi resets amortization clock, analyze carefully."
                       ],
                       examplesByAge: [
                        .youngTeen: "Buy $300k house, put 20% down ($60k equity). After 5 years of payments + appreciation to $330k = maybe $90k equity. Sold = $90k profit (minus fees).",
                        .midTeen: "On a $300k loan at 7%, month 1 of $1,996 is about $1,750 interest and only $246 principal. That front-loading is amortization, and it is why extra principal early is so powerful: one extra $1,000 in year 1 stops accruing 7% for ~29 years and saves roughly $6,000 in interest.",
                        .olderTeen: "Leveraged return on equity: 20% down on $300k = $60k invested. House appreciates 5% = $15k gain. Return on your $60k = 25%. Leverage amplifies both gains and losses."
                       ]),
                Lesson(id: "re_05", title: "First Apartment Budget", subtitle: "Can you actually afford it?", xpReward: 125, coinReward: 30, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .budgetSlider,
                       contentByAge: [
                        .youngTeen: "Living on your own costs way more than just rent. Add utilities, food, transport, internet, and everything else, it adds up fast.",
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
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "Real estate investing means buying properties to rent out or sell for profit. REITs let you invest in real estate without buying property.",
                        .midTeen: "Rental properties, house hacking, REITs, real estate crowdfunding. REITs stand out: by law they must pay out 90% of taxable income as dividends, which is why their yields run high. Because those dividends are taxed as ordinary income, a Roth IRA or 401k is the smart place to hold them.",
                        .olderTeen: "Cap rate analysis, cash-on-cash return, 1% rule, NOI, DSCR. REITs: diversified, liquid, taxed as ordinary income. Direct ownership: tax advantages (depreciation, 1031 exchange), illiquid, management intensive."
                       ],
                       examplesByAge: [
                        .youngTeen: "Buy a REIT with $100 and earn dividends from hundreds of properties. No landlord headaches. Real estate returns without owning property.",
                        .midTeen: "House hacking: buy a duplex, live in one unit, rent the other. Renters pay your mortgage. You build equity while living nearly free.",
                        .olderTeen: "REITs must pay out 90% of taxable income as dividends, so most of that yield is non-qualified and taxed as ordinary income, up to 37%. Hold them in a Roth IRA and that tax is zero forever; in a 401k it is deferred. In a plain taxable account, you hand a big slice of a 3 to 8% yield straight to taxes."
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
            secondaryColor: Color(hex: "#B89DD6"),
            unlockLevel: 7,
            sceneType: .mindset,
            lessons: [
                Lesson(id: "mm_01", title: "Behavioral Finance", subtitle: "Why we make dumb money decisions", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "Our brains make us bad at money decisions. We're wired to want things NOW even when waiting is smarter.",
                        .midTeen: "Behavioral finance studies why people make irrational financial decisions. Loss aversion, recency bias, herd mentality, you need to know these.",
                        .olderTeen: "Kahneman's System 1 vs System 2 thinking applied to finance. Loss aversion (Tversky): losses feel 2x worse than equivalent gains feel good. Implications for portfolio management."
                       ],
                       examplesByAge: [
                        .youngTeen: "Why you'll pay $20 to not lose $20 but won't walk 10 minutes to save $20 on a purchase. Loss hurts more than gain feels good.",
                        .midTeen: "Panic selling during COVID crash (March 2020) then buying back at the top, classic recency bias. The market recovered 70% in one year.",
                        .olderTeen: "Disposition effect: holding losers too long (avoid realizing loss) selling winners too early (lock in gains). Exact opposite of tax-optimal strategy."
                       ]),
                Lesson(id: "mm_02", title: "Lifestyle Inflation", subtitle: "The trap nobody talks about", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .budgetSlider,
                       contentByAge: [
                        .youngTeen: "As people earn more, they spend more. The person earning $100k can be just as broke as someone earning $30k if they upgrade everything.",
                        .midTeen: "Lifestyle inflation: every raise gets eaten by a nicer apartment, better car, more expensive nights out. Net worth stays the same despite higher income.",
                        .olderTeen: "Parkinson's Law applied to income: expenses rise to meet income. Automate savings increases with every raise before lifestyle upgrades. Hedonic adaptation makes upgrades temporary happiness."
                       ],
                       examplesByAge: [
                        .youngTeen: "Get a raise from $12 to $15/hour? The temptation is to spend the extra $3/hour. Instead invest half of every raise automatically.",
                        .midTeen: "New job pays $20k more? Lifestyle creep: nicer apartment ($500 more/month), new car ($400/month), more eating out ($300/month) = $1,200/month extra spending. Net zero.",
                        .olderTeen: "50% rule: save/invest 50% of every raise or bonus automatically. You lived without it before, keep living without it. Frugality multiplied by income = wealth."
                       ]),
                Lesson(id: "mm_03", title: "Delayed Gratification", subtitle: "The one skill that predicts wealth", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "The ability to wait for a bigger reward instead of taking a smaller one now is the biggest predictor of financial success. Literally.",
                        .midTeen: "The Stanford marshmallow study: kids who waited had better life outcomes decades later. Financial success = waiting to spend, investing first.",
                        .olderTeen: "Hyperbolic discounting: humans irrationally overvalue present rewards vs future ones. Design your environment to make future-you the default (automation, removal of temptation, commitment devices)."
                       ],
                       examplesByAge: [
                        .youngTeen: "Spend $100 now on stuff vs invest $100. At 18, invested $100 becomes $2,500 by retirement. Same $100, completely different outcome based on waiting.",
                        .midTeen: "Delayed gratification isn't about suffering, it's about deciding consciously. Buy the cheaper version now, invest the difference, buy the premium version later with investment gains.",
                        .olderTeen: "Commitment devices (automated investing, separate high-yield accounts for goals, credit card cooling-off periods) make delayed gratification automatic rather than willpower-dependent."
                       ]),
                Lesson(id: "mm_04", title: "Financial Goal Setting", subtitle: "Dreams need numbers", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .budgetSlider,
                       contentByAge: [
                        .youngTeen: "A financial goal isn't 'I want to save money.' It's 'I will save $50/month to have $600 for a new phone in 12 months.' Specific goals work. Vague ones don't.",
                        .midTeen: "SMART goals are Specific, Measurable, Achievable, Relevant, and Time-bound, broken into monthly targets. Then lock them in with an implementation intention: an 'if this, then that' rule decided in advance. 'If it is the 1st, then I move $200 to savings' works 2 to 3x better than just 'I will save $200 a month,' because the decision is already made.",
                        .olderTeen: "Goal hierarchy: immediate (< 1yr, HYSA), short-term (1-5yr, bonds/CDs), long-term (5yr+, equities). Goal-based investing aligns risk tolerance with time horizon."
                       ],
                       examplesByAge: [
                        .youngTeen: "Bad goal: save money. Good goal: save $30/month for 8 months to buy AirPods Pro ($240) by Christmas.",
                        .midTeen: "Want $10k in 3 years? That's $278 a month. Now make it stick with an if-then rule: 'If it is payday, then $278 auto-transfers before I see it.' You never face the choice, so a tired or tempted version of you can't skip it. That pre-decision is why it beats willpower.",
                        .olderTeen: "Coast FIRE calculation: amount needed at target age where compound growth alone reaches retirement number. Minimum savings rate to coast = powerful motivator."
                       ]),
                Lesson(id: "mm_05", title: "Scarcity vs Abundance", subtitle: "How you think about money changes everything", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "Scarcity mindset: there's never enough. Abundance mindset: money is a skill you can learn and grow. One leads to fear, one leads to wealth.",
                        .midTeen: "People with scarcity mindset make worse financial decisions, tunnel vision on immediate needs. Abundance mindset allows for long-term planning.",
                        .olderTeen: "Mullainathan & Shafir 'Scarcity' research: cognitive bandwidth consumed by financial scarcity leads to worse decision-making across domains. Poverty is partially self-reinforcing through mental bandwidth depletion."
                       ],
                       examplesByAge: [
                        .youngTeen: "Fear of being broke makes people do things that keep them broke (payday loans, lottery, avoiding savings because 'what's the point'). Learning changes the cycle.",
                        .midTeen: "Abundance mindset: 'I don't have money now but I'm learning to build it.' Scarcity mindset: 'I'll never have money.' One is a plan, one is a prison.",
                        .olderTeen: "Financial education as bandwidth restoration: when people understand financial systems, they make better decisions independent of income level. That's literally what Ecily is designed to do."
                       ]),
                Lesson(id: "mm_07", title: "Know Your Consumer Rights", subtitle: "The agencies that protect your money", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .creditSimulator,
                       contentByAge: [
                        .youngTeen: "When a company cheats you financially, you have real power to fight back. There are government agencies designed specifically to protect people like you.",
                        .midTeen: "Three agencies protect your financial rights: CFPB (Consumer Financial Protection Bureau) for banking and credit, FTC (Federal Trade Commission) for fraud and scams, and your state's attorney general for local violations.",
                        .olderTeen: "CFPB jurisdiction: banks, credit unions, credit card companies, debt collectors, mortgage servicers. FCRA (Fair Credit Reporting Act) gives you the right to dispute inaccurate credit report items, bureaus have 30 days to investigate. FDCPA limits how debt collectors can contact you. Chargebacks via your card issuer are a powerful and underused consumer tool."
                       ],
                       examplesByAge: [
                        .youngTeen: "Company won't refund your money after a scam? File a complaint at cfpb.gov, companies respond because regulators are watching. It actually works, and it's free.",
                        .midTeen: "Inaccurate item on your credit report? Write a dispute letter to that bureau. They have 30 days to investigate and must remove it if they can't verify it. Free. Powerful. Required by federal law.",
                        .olderTeen: "Chargeback process: contact your card issuer, file dispute, issuer contacts merchant, merchant has 45 days to respond with evidence. Win rate for clear fraud: very high. For service disputes: document everything beforehand. Credit card chargebacks are a consumer protection right, not a favor the bank is doing you."
                       ]),
                Lesson(id: "mm_08", title: "How the Economy Affects Your Money", subtitle: "Inflation, interest rates, recessions, decoded", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "Big economic events affect your money even when you're not paying attention. Inflation means your money buys less. High interest rates mean borrowing costs more. This stuff matters to you personally.",
                        .midTeen: "The Federal Reserve controls interest rates to manage inflation. When inflation is high, the Fed raises rates, making borrowing expensive, slowing spending, cooling prices. This directly changes your savings APY and loan rates.",
                        .olderTeen: "Fed policy transmission mechanism: rate hikes → higher HYSA APY, higher mortgage rates, lower bond prices, lower stock valuations (via higher discount rate). Recession: two consecutive quarters of negative GDP growth. Personal finance recession playbook: build cash reserves, avoid new variable-rate debt, hold investments, don't panic sell."
                       ],
                       examplesByAge: [
                        .youngTeen: "When inflation hit 8% in 2022, $100 of groceries cost $108 one year later. Your savings had to earn 8% just to stay even. That's why inflation is called 'the silent tax', it steals from you without asking.",
                        .midTeen: "Fed raised rates 2022-2023: mortgage rates went from 3% to 7.5%. Someone buying a $300k house in 2023 paid $600 more per month than in 2021. Same house. Same loan. $600/month more just because of Fed policy.",
                        .olderTeen: "Yield curve inversion (short-term rates exceeding long-term) has preceded every US recession since the 1970s. Not a guarantee but a historically reliable signal. Dollar-cost averaging through recessions historically produces excellent long-term returns, investors who held through March 2020 COVID crash recovered fully within 12 months."
                       ]),
                Lesson(id: "mm_09", title: "Build Your Financial Plan", subtitle: "Connect all the dots", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .budgetSlider,
                       contentByAge: [
                        .youngTeen: "A financial plan puts all your money goals in one place, income, savings, investments, debt, insurance, all working together toward what you actually want in life.",
                        .midTeen: "A complete financial plan covers: income and budgeting, emergency fund, debt payoff strategy, insurance coverage, investment allocation, and retirement savings. Most people have maybe two of these in place.",
                        .olderTeen: "Financial planning components: net worth statement, cash flow analysis, insurance coverage audit, tax minimization strategy, investment policy statement, estate basics (beneficiaries, will). Fiduciary standard: a fiduciary advisor is legally required to act in your best interest, fee-only CFP vs commission-based broker are fundamentally different relationships."
                       ],
                       examplesByAge: [
                        .youngTeen: "The order of operations: (1) basic budget, (2) $1,000 emergency fund, (3) eliminate high-interest debt, (4) invest for retirement. In that exact order. Each step makes the next one possible.",
                        .midTeen: "Financial order of operations: employer 401k match first (instant 100% return), then high-interest debt, then Roth IRA max, then taxable investing. Most people skip to step 4 without doing 1-3, that's a mistake.",
                        .olderTeen: "When hiring a financial advisor, ask: 'Are you a fiduciary at all times?' If not, they can legally recommend products that benefit them at your expense. Fee-only fiduciary CFPs charge hourly or flat fee, no commissions, no hidden incentives."
                       ]),
                Lesson(id: "mm_10", title: "Finding Trustworthy Financial Info", subtitle: "Don't get played by FinTok", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .quickPractice,
                       contentByAge: [
                        .youngTeen: "Anyone can call themselves a financial expert on TikTok. Learning to spot trustworthy sources is how you protect your money from bad advice, and there is a lot of bad advice out there.",
                        .midTeen: "Evaluate financial information by: credentials (CFP, CPA, CFA), conflicts of interest (do they earn money if you follow their advice?), primary sources (IRS.gov, CFPB, SEC.gov) vs opinion, and track record.",
                        .olderTeen: "Conflict of interest audit: does this person profit if you follow their advice? Affiliate links, product placements, paid partnerships, and commission structures all create misaligned incentives. SEC EDGAR for public company filings, FINRA BrokerCheck for advisor registration and disciplinary history, IRS.gov for authoritative tax facts."
                       ],
                       examplesByAge: [
                        .youngTeen: "'Invest in this coin!' from someone with no credentials who earns commissions on referrals is marketing, not advice. IRS.gov is always more reliable than any financial influencer on any platform.",
                        .midTeen: "r/personalfinance and r/financialindependence on Reddit have heavily moderated wikis built on mainstream professional consensus. Far more reliable than random influencer videos. Always trace advice back to a primary source.",
                        .olderTeen: "Credential verification: CFP (Certified Financial Planner), check at cfp.net. CFA (Chartered Financial Analyst). CPA (Certified Public Accountant) for tax matters. Check FINRA BrokerCheck before any advisory relationship, it shows complaints, disciplinary history, and registration status."
                       ]),
                // Accuracy note: every number in this lesson is derivable from its own
                // setup (coin-flip parlays, -110 pricing, disclosed drop rates) or is a
                // hedged legal fact. No prevalence/loss statistics, per the content audit.
                Lesson(id: "mm_11", title: "The House Always Wins", subtitle: "Sports betting, parlays, and the math nobody runs", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .stockTrade,
                       contentByAge: [
                        .youngTeen: "A loot box is a bet: real money for a random shot at something rare. That's the same machine a casino slot runs, pay, spin, usually nothing, occasionally a hit big enough to keep you pulling. Run the math on a 1% drop rate: every pull misses 99 times out of 100, and the odds never build. You can open 100 boxes and still walk away empty, that happens about 1 time in 3. The game isn't broken when that happens. That IS the game.",
                        .midTeen: "Betting apps run on one engine: the house edge. A standard sports bet is priced -110, you put up $110 to win $100 on roughly a coin flip. Win half your bets and you still lose money, because wins pay less than losses cost. Parlays make it worse on purpose: every leg you add multiplies your chance of losing, while the payout grows slower than the true odds. Four coin-flip legs is a 1-in-16 shot, but the app pays about 13x instead of the fair 16x. That gap is why the app pushes parlays so hard. And when you're down, your brain whispers 'I'm due.' You're not, the next game doesn't know about the last five.",
                        .olderTeen: "Run the expected value once and betting apps never look the same. A -110 bet on a coin flip: half the time +$100, half the time −$110, an average of −$5 per bet, about 4.5 cents lost per dollar staked, forever. Stack four of those legs into a parlay and the edge compounds: true odds 1-in-16 (½ × ½ × ½ × ½), fair payout 16x, actual payout around 13x. Then the legal layer: sports betting requires 21+ in most states that allow it (18+ in a few), apps verify ID, and betting underage through someone else's account can void winnings entirely. Compare the signs: gambling's expected value is negative by construction. Broad-market investing's has been positive over every 20-year window in S&P 500 history. Same dopamine, opposite math."
                       ],
                       examplesByAge: [
                        .youngTeen: "A game banner shows a 1% rate for the top character. Your friend budgets $20, then adds 'just $10 more' four times, because every miss feels like getting closer. It isn't. The odds reset on every single pull, and the game never owes you a hit. The fix: decide the total before the first pull, and when it's gone, it's gone.",
                        .midTeen: "The group chat loves same-game parlays: '$5 to win $65!' Check it: five legs that each feel safe at 70% combine to 0.7 × 0.7 × 0.7 × 0.7 × 0.7, about 17%. You lose that bet five times out of six. And $5 'feels like nothing,' which is the point: small stakes are how the habit gets installed. The habit is the product.",
                        .olderTeen: "Price the habit, not the bet: $20 on a -110 line every week is about $1,040 a year through the app, and the pricing quietly keeps about 4.5% of everything you run through it, more if you parlay. Now run the alternative: $20 a week into an index fund at 7% compounds to roughly $200,000 over a 40-year working life. The real cost of betting isn't this week's $20, it's what the $20s could have become."
                       ]),
                // XP note: rewards track learning density, not position. This wrap-up pays
                // standard XP, the dense, actionable lessons (ws_05, ab_04, tt_08) pay the most.
                Lesson(id: "mm_06", title: "The Full Picture", subtitle: "You now know more than most adults", xpReward: 100, coinReward: 25, duration: 5, type: .special,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .budgetSlider,
                       contentByAge: [
                        .youngTeen: "You've learned what most adults never learn. Budgeting, investing, taxes, credit, jobs, crypto, real estate, and how to think about money. That's real power.",
                        .midTeen: "Most adults never received financial education like this. You're ahead of the game, now apply it consistently.",
                        .olderTeen: "You now understand the complete personal finance stack from behavioral psychology to tax optimization. The gap between knowledge and action is where wealth is built or lost."
                       ],
                       examplesByAge: [
                        .youngTeen: "Your mission: share at least one thing you learned with someone you care about. Knowledge multiplied is wealth multiplied.",
                        .midTeen: "Next steps: open a Roth IRA, check your credit, automate savings. Turn knowledge into action.",
                        .olderTeen: "The financial system is complex by design. You now understand it well enough to navigate it intelligently. Keep learning, tax law changes, markets evolve, new products emerge."
                       ])
            ]
        )
        
        // MARK: World 9 - Insurance & Risk
        static let insuranceRisk = World(
            id: "insurance_risk",
            name: "Insurance & Risk",
            subtitle: "Protect everything you build",
            accentColor: Color(hex: "#5F9E8E"),
            backgroundColor: Color(hex: "#021A10"),
            secondaryColor: Color(hex: "#7FB5A6"),
            unlockLevel: 5,
            sceneType: .insuranceRisk,
            lessons: [
                Lesson(id: "ir_01", title: "What Is Insurance?", subtitle: "The safety net most people ignore", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .quickPractice,
                       contentByAge: [
                        .youngTeen: "Insurance is paying a small amount every month so that if something huge goes wrong, car crash, hospital visit, apartment fire, you don't lose everything you've worked for.",
                        .midTeen: "Insurance transfers risk from you to an insurance company. You pay premiums. If a covered event happens, they pay the big bill. It's a mathematical tool that protects against catastrophic losses.",
                        .olderTeen: "Four risk management strategies: risk avoidance (don't do the risky thing), risk reduction (wear a seatbelt), risk retention (self-insuring via emergency fund), and risk transfer (insurance). Insurance is essential for high-severity, low-frequency events that exceed your ability to self-insure."
                       ],
                       examplesByAge: [
                        .youngTeen: "Phone insurance is $7/month. Crack your screen and the deductible (the part you pay first) is $50, then they cover the rest of the $300 repair. Pick a higher deductible, like $100, and your monthly drops. Pick a lower one and it rises. That seesaw, small steady cost to dodge a huge surprise one, is the whole idea.",
                        .midTeen: "Premium: what you pay monthly. Deductible: what you pay first before insurance covers the rest. Higher deductible = lower premium. Lower deductible = higher premium. Match your deductible to your emergency fund size.",
                        .olderTeen: "Expected value analysis: 1% chance of $100,000 loss = $1,000 expected cost. Insurance priced above EV is profitable for insurer. Rational to buy when: you can't absorb the worst-case loss, or the peace of mind has independent value beyond expected value math."
                       ]),
                Lesson(id: "ir_02", title: "Health Insurance Decoded", subtitle: "The most important insurance you'll ever have", xpReward: 175, coinReward: 45, duration: 10, type: .core,
                       slides: [], quiz: LessonQuizBank.quiz(for: "ir_02"),
                       hasInteractive: true, interactiveType: .quickPractice,
                       contentByAge: [
                        .youngTeen: "Health insurance pays for doctor visits and hospital bills. Without it, one ER visit can cost $10,000 or more. The number that protects you is the out-of-pocket maximum, your yearly ceiling (say $8,000). Once your own payments hit that, insurance covers 100% of the rest for the year. Most people have to pick their own coverage by 26, so knowing this before then matters.",
                        .midTeen: "Key terms: premium (monthly cost), deductible (you pay first before coverage kicks in), copay (flat fee per visit), coinsurance (% you pay after deductible), out-of-pocket maximum (most you'll ever pay in one year, your financial ceiling).",
                        .olderTeen: "HMO vs PPO vs HDHP: HMO requires primary care physician referrals, lower cost. PPO: any doctor, higher cost, more flexibility. HDHP: high deductible, low premium, pairs with HSA (triple tax advantage, pre-tax in, tax-free growth, tax-free withdrawal for medical). ACA marketplace tiers: Bronze (low premium, high deductible), Silver, Gold, Platinum (high premium, low deductible)."
                       ],
                       examplesByAge: [
                        .youngTeen: "Many people can stay on a parent's plan until 26, but lots of teens can't or don't have that option. Either way, the second you have to pick your own, your job's plan or healthcare.gov are your two starting points. Being uninsured is gambling everything on staying healthy.",
                        .midTeen: "HDHP + HSA strategy: low monthly premium, but you fund an HSA with pre-tax dollars. HSA triple tax benefit: contributions are pre-tax, money grows tax-free, withdrawals for medical expenses are tax-free. Unlike FSA, HSA rolls over every year, invest it like a Roth IRA for healthcare.",
                        .olderTeen: "ACA premium tax credits: if your income is 100-400% of the Federal Poverty Level, you qualify for subsidies on marketplace plans. Open enrollment: Nov 1-Jan 15. Qualifying life events trigger special enrollment (turning 26, job loss, marriage, having a child). Missing enrollment and going uninsured is a financially catastrophic risk."
                       ]),
                Lesson(id: "ir_03", title: "Car Insurance 101", subtitle: "Required by law, understand what you're buying", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .quickPractice,
                       contentByAge: [
                        .youngTeen: "Car insurance is required by law to drive. It covers damage to others if you cause an accident. Without it: illegal AND financially devastating if anything happens.",
                        .midTeen: "Coverage types: liability (required, pays others you harm), collision (pays repair to your car), comprehensive (theft, weather, non-collision damage). Limits written as 25/50/25 mean $25k per person, $50k per accident, $25k property damage.",
                        .olderTeen: "Coverage optimization: state minimums are often dangerously insufficient, a single medical bill can exceed $25k per person easily. Umbrella policy adds $1M+ liability coverage for roughly $200/year, one of the best insurance values available. Uninsured/underinsured motorist coverage is essential since 1 in 8 US drivers carry no insurance."
                       ],
                       examplesByAge: [
                        .youngTeen: "The part the law makes you buy is liability: if you dent someone else's car or hurt them, it pays their bill, not yours. Teen drivers pay more because teens crash more, so good grades, a defensive driving course, joining a family policy (if you can), and a higher deductible all bring the rate down a lot.",
                        .midTeen: "Compare at least 3 quotes before buying: Progressive, Geico, State Farm have different pricing models. Same exact coverage, wildly different prices. Takes 20 minutes and often saves $300-600/year.",
                        .olderTeen: "Credit score affects auto insurance rates in most states. Claims history follows you across carriers. Accident forgiveness policies exist, read terms carefully. Drop comprehensive and collision when your car's value falls below 10× your annual premium for those coverages."
                       ]),
                Lesson(id: "ir_04", title: "Renters Insurance", subtitle: "$15/month that saves you thousands", xpReward: 100, coinReward: 25, duration: 5, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .quickPractice,
                       contentByAge: [
                        .youngTeen: "Renters insurance protects your stuff, laptop, clothes, phone, if there's a fire, theft, or water damage. Costs about $15/month. Most people skip it and deeply regret it.",
                        .midTeen: "Renters insurance covers three things: personal property (your stuff), liability (if someone gets hurt in your apartment), and additional living expenses (hotel costs if your apartment becomes unlivable). Your landlord's insurance covers the building, never your belongings.",
                        .olderTeen: "Replacement cost vs actual cash value: replacement cost reimburses the full current cost to replace an item. ACV deducts depreciation, your 3-year-old $1,500 laptop gets its depreciated value (~$400), not what it costs to replace it. Pay the small premium difference for replacement cost coverage."
                       ],
                       examplesByAge: [
                        .youngTeen: "Apartment fire destroys your laptop ($1,200), clothes ($800), gaming setup ($600). Renters insurance replaces everything. Without it: you start completely over with nothing. $15/month is worth it.",
                        .midTeen: "Lemonade app: renters insurance as cheap as $5-15/month. Takes 90 seconds. Some landlords require it. Even if yours doesn't, get it. Your laptop alone is worth more than a year of premiums.",
                        .olderTeen: "Do a home inventory: photograph every item of value with a timestamp. Store in cloud, not on your phone (which might be stolen). This documentation is what makes claims fast and maximizes payout. Liability limit of $100k is standard and sufficient for most renter situations."
                       ]),
                Lesson(id: "ir_05", title: "Life Insurance Basics", subtitle: "When you need it and when you don't", xpReward: 100, coinReward: 25, duration: 6, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .compoundInterest,
                       contentByAge: [
                        .youngTeen: "Life insurance pays money to people who depend on you financially if you die. As a teen with no dependents, you probably don't need it yet, but understanding it now means you'll make the right call at 25.",
                        .midTeen: "Two main types: term life (coverage for a fixed period, affordable, pure protection) and whole life (permanent coverage with savings component, expensive, frequently oversold). Most financial advisors agree: buy term, invest the difference.",
                        .olderTeen: "Term life: pure death benefit, level premiums for the term, no cash value buildup. Best vehicle for income replacement during working years. Whole life premium is 5-10× term for the same death benefit. Insurance agents earn 50-100% of the first year's premium on whole life products, this creates enormous conflict of interest in what they recommend."
                       ],
                       examplesByAge: [
                        .youngTeen: "If nobody depends on your income, you don't need life insurance yet. When you do, there are two kinds: term (cheap, just a payout if you die, like $25/month) and whole life (way pricier, like $300/month, because a chunk pays the salesperson). The standard move is buy the cheap term and invest the difference yourself.",
                        .midTeen: "At 25 with a spouse and child: 20-year term, $500k coverage costs $25-30/month. Same death benefit in whole life: $300-400/month. Take term, invest the $270 monthly difference in a Roth IRA.",
                        .olderTeen: "Income replacement formula: 10-12× annual income in term coverage. DIME method: Debt + Income (years to retirement) + Mortgage balance + Education (kids' college costs). Get quotes from Policygenius, Haven Life, or Banner Life. Term life is a commodity, shop on price."
                       ]),
                Lesson(id: "ir_06", title: "Government Safety Nets", subtitle: "What you're actually paying for with every paycheck", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .paycheck,
                       contentByAge: [
                        .youngTeen: "The government has programs that help people who lose a job, get sick, or retire. You pay into some of them right now from every paycheck, here's what you're actually funding.",
                        .midTeen: "Social Security: retirement income based on lifetime earnings history. Medicare: health insurance for people 65+. Medicaid: health insurance for low-income individuals. Unemployment insurance: temporary income replacement if you're laid off through no fault of your own.",
                        .olderTeen: "Social Security: 40 quarters of work credits required for retirement benefits. Benefit calculated from highest 35 earning years. Full retirement age: 67 (born after 1960). Claim at 62: permanent 30% reduction. Claim at 70: maximum benefit, 24% higher than full retirement age. Medicare parts: A (hospital, premium-free), B (outpatient, monthly premium, adjusts yearly), C (Medicare Advantage), D (prescriptions)."
                       ],
                       examplesByAge: [
                        .youngTeen: "That 6.2% Social Security tax leaving your paycheck builds credits toward your future retirement check, and if you got disabled first, SSDI could replace part of your income. A separate 1.45% funds Medicare (health coverage once you turn 65). Easy way to keep two look-alikes straight: mediCARE is for the older and careworn (65+), medicAID aids people with low income at any age.",
                        .midTeen: "Unemployment insurance: if you're laid off (not fired for cause, not quit), you can collect 40-50% of your salary for up to 26 weeks while job hunting. Apply the same week, processing takes 2-3 weeks. Benefit amount and duration vary significantly by state.",
                        .olderTeen: "Social Security long-term solvency: trust fund projected to be depleted around 2035, which would trigger approximately a 21% automatic benefit cut without Congressional action. Prudent long-term financial planning should model reduced Social Security benefits. Medicaid expansion under ACA: 138% of FPL threshold in expansion states, covering millions who previously had no coverage option."
                       ])
            ]
        )

        // MARK: World 10 - Adulting Basics
        static let adultingBasics = World(
            id: "adulting_basics",
            name: "Adulting 101",
            subtitle: "Stuff they never taught you",
            accentColor: Color(hex: "#C4A06E"),
            backgroundColor: Color(hex: "#120A00"),
            secondaryColor: Color(hex: "#D6B888"),
            unlockLevel: 3,
            sceneType: .adultingBasics,
            lessons: [
                Lesson(id: "ab_01", title: "Your First Lease", subtitle: "Sign nothing without reading this first", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .budgetSlider,
                       contentByAge: [
                        .youngTeen: "A lease is a legal contract that locks you into paying rent for months or years. Breaking it early can cost thousands of dollars. Read every single line before you sign anything.",
                        .midTeen: "Lease basics: lease length (usually 12 months), security deposit (1-2 months rent, returned if no damage), subletting rules, pet policies, maintenance responsibilities split between you and landlord, and early termination penalties.",
                        .olderTeen: "Lease review checklist: rent amount and any escalation clauses, security deposit terms (state law dictates return timeline, usually 14-30 days after move-out), subletting rights, lease-break penalties, maintenance responsibility division, utility inclusions, guest policies. Tenant rights are state-specific, know yours before you sign."
                       ],
                       examplesByAge: [
                        .youngTeen: "Breaking a lease early typically costs 2 months rent minimum. On a $1,200/month apartment that's $2,400 to leave. Always understand the exit terms before you commit.",
                        .midTeen: "Document everything before move-in: take 100+ photos and video of every wall, appliance, carpet, and surface. Send them to your landlord via email on day one. This single step protects your entire security deposit when you move out.",
                        .olderTeen: "Tenant protections: landlord must give proper notice (24-48 hours in most states) before entering your unit. Right to habitable conditions, broken heat in winter, no hot water, active pest infestation, all legally actionable. Contact your state's tenant rights organization or law school clinic for free guidance before disputes escalate."
                       ]),
                Lesson(id: "ab_02", title: "Buy Now Pay Later Traps", subtitle: "The debt that doesn't feel like debt", xpReward: 125, coinReward: 30, duration: 7, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "Afterpay, Klarna, and Affirm let you buy now and pay later in installments. They feel free, but they're engineered to make you spend more and quietly stack up debt you don't see coming.",
                        .midTeen: "BNPL splits purchases into 4 payments and removes the psychological pain of spending. Research shows people spend 10-40% more with BNPL than with cash. Multiple BNPL plans stack invisibly. Missed payments damage your credit.",
                        .olderTeen: "BNPL business model: merchants subsidize consumer borrowing (paying 2-6% fee) to increase conversion rates. Consumer gets 0% interest as the draw. Deferred interest BNPL products are predatory, missing the payoff deadline or one payment triggers retroactive interest on the full original amount back to purchase date. CFPB is increasingly treating BNPL as credit cards for regulatory purposes."
                       ],
                       examplesByAge: [
                        .youngTeen: "You Afterpay a $200 jacket. Then Affirm a $150 gaming controller. Then Klarna $100 shoes. Suddenly you have $450 in upcoming payments you barely remember agreeing to. That's exactly how the trap works.",
                        .midTeen: "Missed BNPL payment: Klarna charges late fees, Afterpay freezes your account and may report to bureaus, Affirm has interest on longer-term plans. None of them are truly free, the cost is paid through your spending behavior.",
                        .olderTeen: "The deferred interest clause: some BNPL products advertise 0% APR for 12 months. Miss one payment or don't pay the full balance by the deadline: retroactive interest on the entire original balance charged back to day one. Use BNPL only if you have the cash earmarked and would pay it regardless, treat it as a payment scheduling tool, not a credit product."
                       ]),
                Lesson(id: "ab_03", title: "Credit at 18: Your Action Plan", subtitle: "Day-one guide to building from zero", xpReward: 150, coinReward: 40, duration: 8, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .budgetSlider,
                       contentByAge: [
                        .youngTeen: "When you turn 18, you can open real accounts in your name. The specific moves you make in the first year set your credit score trajectory for the next decade.",
                        .midTeen: "Credit-building action plan at 18: (1) Check if authorized user history transferred to your file. (2) Apply for one student or secured card. (3) Use it for one small recurring purchase monthly. (4) Set autopay for the full balance. Repeat for 12 months without variation.",
                        .olderTeen: "Credit velocity strategy: one secured or student card at 18. At 12-18 months with 700+ score, apply for one unsecured card (Discover it, Chase Freedom Student). At 24 months, consider a second card to optimize utilization across lines. Each hard inquiry causes 5-10 point temporary drop, space applications 6+ months apart to minimize impact."
                       ],
                       examplesByAge: [
                        .youngTeen: "Step 1: At 18, apply for Discover it Student or Capital One Quicksilver Student. Step 2: Use only for gas or one subscription. Step 3: Set autopay for full balance. Step 4: Never exceed 10% of your credit limit. In 12 months: 720+ score without ever paying a dollar in interest.",
                        .midTeen: "Secured card path: deposit $200-500 as collateral, spend under $30/month on it, autopay the full balance. After 6-12 months, issuers often 'graduate' you to an unsecured card and return your deposit. Your score is now real, established, and building automatically.",
                        .olderTeen: "Utilization optimization: keep each individual card AND your total utilization under 10% for maximum score impact (not 30% as commonly overstated). Having a $1,000 limit with a $90 balance is ideal. Multiple cards with small balances beats one card near its limit. Payment history is 35% of your FICO score, a single 30-day late payment can drop your score 60-110 points and stays on your report for 7 years."
                       ]),
                Lesson(id: "ab_04", title: "FAFSA and Student Loans", subtitle: "The most important financial decision of your life", xpReward: 200, coinReward: 60, duration: 12, type: .core,
                       slides: [], quiz: LessonQuizBank.quiz(for: "ab_04"),
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "FAFSA is a free form that unlocks college money, grants you never have to pay back, and loans at low interest rates. Fill it out no matter what your family's income is. Millions of dollars go unclaimed every year because people assume they won't qualify.",
                        .midTeen: "FAFSA opens October 1 each year, fill it out immediately, because some aid is first-come first-served. It uses your family's tax information to calculate your Student Aid Index (SAI), which determines the size of your financial aid package from every school.",
                        .olderTeen: "FAFSA determines access to: Pell Grants (over $7,000/yr at the maximum recently, never repaid; studentaid.gov has the current figure), subsidized federal loans (interest paused while enrolled), unsubsidized federal loans, work-study programs, and institutional merit/need aid. Federal loans carry protections private loans never will: income-driven repayment, public service forgiveness, deferment, and forbearance."
                       ],
                       examplesByAge: [
                        .youngTeen: "FAFSA can give you money for college you NEVER pay back. It's completely free to apply. Takes about 30 minutes. Most schools have February 1 priority deadlines. Don't leave thousands of dollars on the table because you didn't fill out one form.",
                        .midTeen: "Federal loan types: Subsidized (need-based, government pays interest while you're in school, the better deal), Unsubsidized (available to anyone, interest accrues from day one of disbursement), and PLUS loans (for parents). Private loans are the last resort, they have none of the federal protections and typically higher rates.",
                        .olderTeen: "Income-Driven Repayment: IDR plans cap payments at a percentage of your discretionary income and forgive the remaining balance after a set number of years, the specific plans keep changing, so check studentaid.gov for current options. PSLF (Public Service Loan Forgiveness): 120 qualifying payments while employed full-time by government or nonprofit = full forgiveness. Capitalization trap: unpaid interest added to principal, which then accrues interest, compounds powerfully against you. Never refinance federal loans to private, you permanently lose all federal protections."
                       ]),
                Lesson(id: "ab_05", title: "College vs Trade School: Run the Numbers", subtitle: "The decision nobody helps you calculate", xpReward: 175, coinReward: 45, duration: 10, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "College is not the only path to a good income. Licensed plumbers, electricians, and HVAC technicians earn $60-100k per year with zero student debt and immediate job placement. Run the numbers before you decide.",
                        .midTeen: "Education ROI formula: (lifetime earnings premium over no degree) minus (cost of education + opportunity cost of years not working). A $200k degree that raises your salary $10k/year takes 20 years to break even. Trade school at $15k that raises your income $30k/year breaks even in 6 months.",
                        .olderTeen: "Four-year degree ROI varies enormously by major AND institution. Engineering at an in-state school: strong positive ROI. Liberal arts at a private school: potentially negative NPV over a full career. BLS Occupational Outlook Handbook gives median wages for every occupation. Use data, not assumptions, to make this decision."
                       ],
                       examplesByAge: [
                        .youngTeen: "Electrician path: 4-year apprenticeship (earning $20-25/hr while training), licensed at 22, median salary $60-80k+, zero student debt. vs. 4-year liberal arts degree: $120k+ debt, entry salary $38-45k, 8+ years to break even financially. Numbers don't lie.",
                        .midTeen: "ROI comparison example, plumber ($65k) vs working retail without training ($35k): $30k/year income premium. Trade school cost: $15k. Payback period: 6 months. Social science degree ($120k cost, $43k starting salary vs $38k without degree): $5k premium, 24-year payback. Very different math.",
                        .olderTeen: "Use BLS Occupational Outlook Handbook for actual wage data and job growth projections by occupation. Community college then transfer to four-year saves $40-60k while earning the identical credential. In-state vs out-of-state: $30-50k cost difference for the same degree. High-paying fields without four-year degrees: aviation mechanic, dental hygienist, radiation therapist, plumber, electrician. Research the actual market before committing to any path."
                       ]),
                // Accuracy note: every dollar figure here is either derivable from the
                // lesson's own loan setup ($15,000 at the stated APR and term, standard
                // amortization) or hedged as a range that varies by state, insurer, and
                // model. No point statistics, per the content audit.
                Lesson(id: "ab_06", title: "Your First Car: The Real Price Tag", subtitle: "The sticker is where the costs begin", xpReward: 175, coinReward: 45, duration: 10, type: .core,
                       slides: [], quiz: [],
                       hasInteractive: true, interactiveType: .debtCalculator,
                       contentByAge: [
                        .youngTeen: "A car's price tag is only the entry fee. The real cost is the price PLUS insurance, gas, repairs, and the state's cut (sales tax, title, registration). The biggest shock for teens is insurance, young drivers pay the highest rates of anyone, commonly thousands per year, because new drivers have the most accidents. And new cars lose value fast, commonly around 20% in the first year alone. That's why the classic first-car move is a boring, reliable used car: someone else already paid the steepest part of the depreciation for you.",
                        .midTeen: "Total cost of ownership = price + loan interest + insurance + gas + maintenance + registration and taxes. Run a real loan: $15,000 at 9% APR for 60 months is about $311/month, roughly $18,700 total, so about $3,700 of pure interest. Insurance is the line teens underestimate most: adding a teen driver to a family policy commonly costs an extra $1,000-3,000+ per year, and a teen's own standalone policy usually costs more, the exact number varies widely by state, insurer, vehicle, and driving record. Get an insurance quote on the SPECIFIC car before you commit, because the model changes the premium.",
                        .olderTeen: "The dealership makes money in three rooms: the car, the financing, and the add-ons, and the last two are often more profitable than the first. Their favorite tool is the payment question: 'What monthly payment are you looking for?' Stretch a $15,000 loan at 9% from 60 to 72 months and the payment drops from about $311 to about $270, while total interest climbs from roughly $3,700 to $4,500. Same car, $800 more, sold as a discount. Credit score moves the math harder than anything: that same $15,000 over 60 months at 18% APR (a common thin-file teen rate) runs about $381/month and roughly $7,900 in interest, more than double the 9% cost. Paperwork layer: the TITLE is legal proof of ownership (your lender holds a lien on it until the loan is paid), REGISTRATION is the state's renewable permission to drive it, and sales tax plus title and registration fees vary by state, commonly several hundred to over a thousand dollars on top of the price."
                       ],
                       examplesByAge: [
                        .youngTeen: "You've saved $8,000 and found an $8,000 used car. You're not done: sales tax, title, and registration vary by state but commonly add several hundred to over a thousand dollars, insurance starts the day you drive it, and used cars need repairs on their own schedule. The move: buy a $6,500 car instead, keep the rest as your tax-title-registration money and the start of a repair fund.",
                        .midTeen: "The 60-vs-72-month trap, with real numbers: $15,000 at 9% APR. 60 months: about $311/month, roughly $3,700 in interest. 72 months: about $270/month, roughly $4,500 in interest. The dealer points at the $41/month 'savings', the math points at $800 more for the identical car, plus an extra year of owing more than the car is worth. Watch the total, never the payment.",
                        .olderTeen: "Walk in prepared and the playbook stops working: (1) Get pre-approved at a credit union or bank FIRST, now the dealer's financing has to beat a real number instead of anchoring you. (2) Negotiate the out-the-door price in writing, price with tax, title, and every fee, and ignore payment talk. (3) Decline the add-on menu (VIN etching, paint protection, nitrogen tires, high-margin extras priced into your loan). (4) Get the insurance quote before signing, not after. (5) Don't drive off until financing is final, 'come back in, your loan fell through' (yo-yo financing) only works on buyers who already feel like owners."
                       ])
            ]
        )

        // MARK: Quiz Questions (sample)
        // MARK: - Demo World (guest-only, never shown in Curriculum.worlds)
        static let demoWorld = World(
            id: "demo_world",
            name: "Money Basics",
            subtitle: "3 lessons. No sign-in required.",
            accentColor: Color(hex: "#8B94D4"),
            backgroundColor: Color(hex: "#0A0A1A"),
            secondaryColor: Color(hex: "#A8B0E0"),
            unlockLevel: 0,
            sceneType: .budgetCity,
            lessons: [
                Lesson(id: "dm_01", title: "What Is Money?", subtitle: "The 60-second version", xpReward: 0, coinReward: 0, duration: 3, type: .core,
                       slides: [], quiz: demoQuiz1,
                       hasInteractive: false, interactiveType: nil,
                       contentByAge: [
                        .youngTeen: "Money is just a tool we all agreed to use instead of trading stuff directly. It has three jobs: you can spend it, save it, and use it to measure how much things are worth.",
                        .midTeen: "Money is a medium of exchange, it replaced bartering and makes economies work. It stores value, measures prices, and moves between people as payment.",
                        .olderTeen: "Fiat currency functions as a medium of exchange, store of value, and unit of account. Its value is backed by government trust, not commodities like gold."
                       ],
                       examplesByAge: [
                        .youngTeen: "Without money, you'd need to trade sneakers for food. Money makes that swap instant.",
                        .midTeen: "Every time you Venmo a friend for pizza, you're using money as a medium of exchange.",
                        .olderTeen: "The Fed controls the money supply, printing more causes inflation, shrinking your purchasing power."
                       ]),
                Lesson(id: "dm_02", title: "Needs vs Wants", subtitle: "The decision that changes everything", xpReward: 0, coinReward: 0, duration: 3, type: .core,
                       slides: [], quiz: demoQuiz2,
                       hasInteractive: true, interactiveType: .dragAndDrop,
                       contentByAge: [
                        .youngTeen: "Needs are things you can't survive without, food, shelter, getting to school. Wants are everything else. Knowing the difference is the first money skill.",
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
                        .olderTeen: "The 50/30/20 framework is a starting point. High earners adjust toward 70/10/20 or switch to zero-based budgeting, every dollar assigned, nothing left untracked."
                       ],
                       examplesByAge: [
                        .youngTeen: "If you earn $200/month: $100 for needs, $60 for fun, $40 into savings. Small amounts compound huge over time.",
                        .midTeen: "On a $1,000/month job: $500 needs, $300 wants, $200 saved. That $200/month becomes $2,400/year, and earns interest.",
                        .olderTeen: "At $4,000/month: $2,000 needs, $1,200 wants, $800 invested. At 8% annual return, that's over $1.4M by retirement."
                       ])
            ]
        )

        static let demoQuiz1 = [
            QuizQuestion(id: "dq1_1", question: "What are the three jobs of money?", options: ["Earn, spend, borrow", "Medium of exchange, store of value, unit of account", "Save, invest, donate", "Cash, credit, crypto"], correctIndex: 1, explanation: "Money serves as a medium of exchange (for transactions), store of value (holds worth over time), and unit of account (measures the value of things).", difficulty: .easy)
        ]

        static let demoQuiz2 = [
            QuizQuestion(id: "dq2_1", question: "Which of these is a NEED?", options: ["Netflix", "New sneakers", "Groceries", "Gaming headset"], correctIndex: 2, explanation: "Groceries are a need, you need food to survive. The others are wants, even if they feel important in the moment.", difficulty: .easy)
        ]

        static let demoQuiz3 = [
            QuizQuestion(id: "dq3_1", question: "Using 50/30/20, how much of a $500 paycheck goes to savings?", options: ["$50", "$100", "$150", "$200"], correctIndex: 1, explanation: "20% of $500 = $100 to savings. $250 to needs, $150 to wants. That $100/month becomes $1,200/year working for you.", difficulty: .easy)
        ]

        static let budgetQuiz1 = [
            QuizQuestion(id: "bq1_1", question: "What are the three main functions of money?", options: ["Spend, save, invest", "Medium of exchange, store of value, unit of account", "Earn, spend, borrow", "Cash, credit, crypto"], correctIndex: 1, explanation: "Money serves as a medium of exchange (for buying/selling), store of value (holds worth over time), and unit of account (measures value of things).", difficulty: .medium),
            QuizQuestion(id: "bq1_2", question: "What backs the US dollar today?", options: ["Gold in Fort Knox", "Silver reserves", "Government trust and law", "Oil reserves"], correctIndex: 2, explanation: "Since 1971, the US dollar is fiat currency, it's backed by government trust and legal tender laws, not a physical commodity.", difficulty: .hard),
            QuizQuestion(id: "bq1_3", question: "If a product costs $100 today and inflation is 5%, what will it cost next year?", options: ["$95", "$100", "$105", "$110"], correctIndex: 2, explanation: "Inflation of 5% means prices rise 5%. $100 × 1.05 = $105. This is why saving cash long-term loses purchasing power.", difficulty: .easy)
        ]
        
        static let budgetQuiz2 = [
            QuizQuestion(id: "bq2_1", question: "Which of these is a NEED?", options: ["Netflix subscription", "Transportation to work", "New gaming headset", "Eating out with friends"], correctIndex: 1, explanation: "Transportation to work is a need, without it you can't earn income. The others are wants, even if they feel important.", difficulty: .easy),
            QuizQuestion(id: "bq2_2", question: "Using the 50/30/20 rule, how much should go to savings from a $1,000 paycheck?", options: ["$50", "$100", "$200", "$300"], correctIndex: 2, explanation: "20% of $1,000 = $200 to savings/investing. The other 80% goes to needs (50%) and wants (30%).", difficulty: .easy)
        ]
        
        static let budgetQuiz3 = [
            QuizQuestion(id: "bq3_1", question: "You earn $600/month. Using 50/30/20, how much should you spend on wants?", options: ["$120", "$180", "$240", "$300"], correctIndex: 1, explanation: "30% of $600 = $180 for wants. $300 for needs, $120 for savings.", difficulty: .easy),
            QuizQuestion(id: "bq3_2", question: "Two friends each invest $100/month at 7%. One starts at 18, the other at 30. Who has more at 65?", options: ["The one who started at 30", "They end up about equal", "The 18-year-old, with more than double the money", "Impossible to know"], correctIndex: 2, explanation: "Starting at 18 grows to roughly $440,000 by 65; starting at 30 reaches only about $180,000. Same $100/month, those 12 extra years of compounding more than double the result. Starting early means you need far less per month to hit the same goal.", difficulty: .medium)
        ]
    }

    // MARK: - World Prerequisites
    //
    // A light prerequisite order on top of the existing unlockLevel mechanics
    // (unlockLevel is untouched, this layers concept readiness over it):
    //
    //     Budget City ──► Wall Street
    //     Budget City ──► Crypto Zone
    //     First Job   ──► Tax Town
    //
    // "Unlocked" means: the world has no prerequisite, OR the prerequisite
    // world's core lessons are all complete, OR the learner already started
    // the world (grandfather clause, nobody gets locked out mid-progress).
    // Views consult `isWorldUnlocked` for gating and `lockReason` for the
    // copy explaining why a locked world is locked.
    extension Curriculum {

        /// worldID → (prerequisite worldID, the reason shown on the lock).
        static let worldPrerequisites: [String: (worldID: String, reason: String)] = [
            "wall_street": ("budget_city",
                "Finish Budget City first, you'll need the 50/30/20 muscle before you put money to work."),
            "crypto_zone": ("budget_city",
                "Finish Budget City first, crypto punishes anyone who skipped the 50/30/20 muscle."),
            "tax_town": ("first_job",
                "Finish First Job first, taxes only click once you've watched a paycheck get taxed.")
        ]

        /// The lock copy for a world, or nil when it has no prerequisite.
        static func lockReason(for worldID: String) -> String? {
            worldPrerequisites[worldID]?.reason
        }

        /// Whether the prerequisite layer allows entry into `world`.
        /// Callers still apply their existing unlockLevel rules on top.
        static func isWorldUnlocked(_ world: World, completedLessonIDs: [String]) -> Bool {
            guard let prereq = worldPrerequisites[world.id] else { return true }

            // Grandfather clause: a world the learner already made progress
            // in stays unlocked forever, never break someone mid-journey.
            let completed = Set(completedLessonIDs)
            if world.lessons.contains(where: { completed.contains($0.id) }) { return true }

            guard let prereqWorld = worlds.first(where: { $0.id == prereq.worldID })
            else { return true }
            let coreLessons = prereqWorld.lessons.filter { $0.type == .core }
            return coreLessons.allSatisfy { completed.contains($0.id) }
        }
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
