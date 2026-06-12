//
//  QuickPracticeView.swift
//  ecily
//
//  Universal interactive practice for any lesson — 3 mini scenarios with
//  immediate feedback. Used as a fallback when a lesson doesn't have a
//  custom simulator (BudgetSlider, StockTrade, etc).
//

import SwiftUI

// MARK: - Practice Scenario Model

struct PracticeScenario {
    let setup: String           // "You just got paid $200..."
    let choices: [String]       // ["Spend it all", "Save $40, spend $160", "Save it all"]
    let correctIndex: Int
    let feedback: String        // explanation shown after answering
}

// MARK: - Scenario Bank

enum QuickPracticeBank {

    /// Returns 3 scenarios for a given lesson ID, with a generic fallback if unknown.
    static func scenarios(for lessonID: String) -> [PracticeScenario] {
        if let s = scenarios[lessonID] { return s }
        return genericFallback
    }

    private static let scenarios: [String: [PracticeScenario]] = [
        // MARK: Budget City
        "bc_01": [
            PracticeScenario(
                setup: "You're paid in 'school points' instead of dollars. They only work at your school's cafeteria. The points are…",
                choices: ["A currency", "Not real money — they're useless", "Only useful if everyone agreed they have value"],
                correctIndex: 2,
                feedback: "Money only works because we all agree it does. Anything we agree has value can be money — even Pokémon cards."
            ),
            PracticeScenario(
                setup: "Your friend wants to trade their controller for your shoes. Without money, what's the problem?",
                choices: ["You both have to want exactly what the other has", "Trading is illegal", "Nothing — bartering is great"],
                correctIndex: 0,
                feedback: "This is the 'double coincidence of wants' problem. Money solves it because everyone accepts it for anything."
            ),
            PracticeScenario(
                setup: "Inflation is 3% per year. A $100 item next year will cost…",
                choices: ["$97", "$100 — money doesn't change", "$103"],
                correctIndex: 2,
                feedback: "Inflation means prices rise. Your money loses purchasing power if it just sits there. That's why investing matters."
            ),
        ],
        "bc_02": [
            PracticeScenario(
                setup: "You have $50. You're hungry. You want new sneakers. The smartest first move is…",
                choices: ["Buy sneakers — food can wait", "Get food first — that's the need", "Save the $50 and skip both"],
                correctIndex: 1,
                feedback: "Needs come before wants, always. The order matters more than the amount."
            ),
            PracticeScenario(
                setup: "Which of these is a NEED?",
                choices: ["Spotify Premium", "Bus fare to school", "Coffee from Starbucks"],
                correctIndex: 1,
                feedback: "Transportation to school = need. Spotify and coffee are upgrades, not essentials."
            ),
            PracticeScenario(
                setup: "Phone plan: $30 basic vs $80 with unlimited data. The $50 difference is…",
                choices: ["A need — I use my phone a lot", "A want — I could survive on the basic plan", "Depends on if I have wifi at home"],
                correctIndex: 1,
                feedback: "The upgrade is a want. Real needs are the BASE — anything beyond is preference."
            ),
        ],
        "bc_03": [
            PracticeScenario(
                setup: "You earn $500/month. Using 50/30/20, your wants budget is…",
                choices: ["$100", "$150", "$250"],
                correctIndex: 1,
                feedback: "30% × $500 = $150. The 50/30/20 rule splits your income into needs, wants, savings."
            ),
            PracticeScenario(
                setup: "You earn $1,000/month. How much should go to savings (using 50/30/20)?",
                choices: ["$100", "$200", "$500"],
                correctIndex: 1,
                feedback: "20% × $1,000 = $200/month. That's $2,400/year — a real emergency fund within a year."
            ),
            PracticeScenario(
                setup: "Your savings rate matters more than your income. Why?",
                choices: ["High earners always save more", "Habits compound; income doesn't always", "Income is what builds wealth"],
                correctIndex: 1,
                feedback: "People earning $300k who save 0% are broke. People earning $40k who save 20% become millionaires."
            ),
        ],
        "bc_04": [
            PracticeScenario(
                setup: "Your essentials cost $1,200/month. A 3-month emergency fund is…",
                choices: ["$3,600", "$1,200", "$10,000"],
                correctIndex: 0,
                feedback: "3 × $1,200 = $3,600. That's enough to survive 3 months without income."
            ),
            PracticeScenario(
                setup: "Your phone breaks. Emergency fund or credit card?",
                choices: ["Emergency fund — that's its job", "Credit card — keep cash safe", "Neither — borrow from a friend"],
                correctIndex: 0,
                feedback: "An emergency fund means a broken phone is annoying, not a financial crisis. Credit cards turn $500 into $1,500 with interest."
            ),
            PracticeScenario(
                setup: "Where should your emergency fund live?",
                choices: ["In stocks — to grow", "In a HYSA — safe and accessible", "In checking — easy to grab"],
                correctIndex: 1,
                feedback: "HYSA = around 4% interest (rates move with the Fed), liquid, FDIC insured. Stocks can drop 30% right when you need the money. Checking earns nothing."
            ),
        ],
        "bc_05": [
            PracticeScenario(
                setup: "You have $5,000 sitting in a big bank checking account at 0.01%. After 1 year, you earn…",
                choices: ["$0.50", "$50", "$250"],
                correctIndex: 0,
                feedback: "$5,000 × 0.0001 = $0.50. Half a dollar for a year. Move it to a 4% HYSA and you'd earn around $200 instead."
            ),
            PracticeScenario(
                setup: "HYSA at 4% vs checking at 0.01% on $10,000 for 10 years (just interest, no compounding)…",
                choices: ["$40 vs $10 — tiny difference", "$4,000 vs $10 — life-changing", "About the same"],
                correctIndex: 1,
                feedback: "4% × $10k × 10 = $4,000 (and more with compounding). 0.01% × $10k × 10 = $10. Your bank choice is a big deal."
            ),
            PracticeScenario(
                setup: "Best place to keep money you need next month?",
                choices: ["HYSA — earn interest while waiting", "Stocks — get growth", "Crypto — high yield"],
                correctIndex: 0,
                feedback: "Money you need soon goes in cash equivalents. HYSAs are perfect — interest, no risk, instantly accessible."
            ),
        ],
        "bc_06": [
            PracticeScenario(
                setup: "You spend $200 on something today. Invested at 10% for 40 years instead, that $200 becomes…",
                choices: ["$2,000", "$9,000", "$200 — it's just $200"],
                correctIndex: 1,
                feedback: "$200 at 10% × 40 years = ~$9,050. THAT'S opportunity cost — what your $200 could have become."
            ),
            PracticeScenario(
                setup: "$5 daily coffee for a year is…",
                choices: ["About $300", "About $1,825", "About $5,000"],
                correctIndex: 1,
                feedback: "$5 × 365 = $1,825/year. Invested at 10% for 30 years = ~$31,000. Coffee adds up."
            ),
            PracticeScenario(
                setup: "Opportunity cost teaches you to ask…",
                choices: ["Can I afford this?", "What else could this money do?", "Will I use this?"],
                correctIndex: 1,
                feedback: "Wealthy people think in alternatives. Every dollar spent is a dollar that can't grow. The question reframes the decision."
            ),
        ],
        "bc_07": [
            PracticeScenario(
                setup: "A DM offers 'guaranteed 50% returns in 24 hours.' You should…",
                choices: ["Check if it's legit first", "Block immediately — scam", "Try with a small amount"],
                correctIndex: 1,
                feedback: "Guaranteed + huge returns + urgency = always a scam. No real investment promises returns. Block, report, move on."
            ),
            PracticeScenario(
                setup: "A scammer's biggest psychological weapon is…",
                choices: ["Cool websites", "Urgency and FOMO", "Math you don't understand"],
                correctIndex: 1,
                feedback: "They rush you so you can't think. 'Limited time! Act now!' = step back, breathe, never decide under pressure."
            ),
            PracticeScenario(
                setup: "Someone you don't know asks you to send crypto for 'extra returns.' Smart move?",
                choices: ["Try a small amount", "Send it — crypto is irreversible if it works", "Don't — irreversible transactions are why scammers love crypto"],
                correctIndex: 2,
                feedback: "Crypto transactions can't be reversed. That's a feature for legitimate use AND a weapon for scammers. Stranger + crypto = run."
            ),
        ],

        // MARK: Wall Street
        "ws_01": [
            PracticeScenario(
                setup: "You buy 1 share of Apple. What do you actually own?",
                choices: ["A loan to Apple", "A tiny fraction of the company", "Apple products"],
                correctIndex: 1,
                feedback: "Stocks = ownership. Bonds = lending. You own a slice of Apple — including its profits, products, and future."
            ),
            PracticeScenario(
                setup: "$100 in Apple stock in 2004 would be worth roughly… today",
                choices: ["$300", "$2,000", "$17,000+"],
                correctIndex: 2,
                feedback: "That's the power of long-term ownership in great companies. 17,000% return over 20 years."
            ),
            PracticeScenario(
                setup: "Stocks have outperformed every other investment over any 20-year period in history. The catch is…",
                choices: ["You have to pick the right ones", "You have to actually stay invested for 20 years", "You need a lot of starting money"],
                correctIndex: 1,
                feedback: "Time IS the strategy. People who panic-sell or time the market underperform. Patient holders win."
            ),
        ],
        "ws_03": [
            PracticeScenario(
                setup: "92% of professional fund managers fail to beat the S&P 500 over 15 years. So you should…",
                choices: ["Find the top 8%", "Buy an S&P 500 index fund and beat 92% of pros", "Pick stocks yourself"],
                correctIndex: 1,
                feedback: "Index funds are how regular people beat professionals. Less work, lower fees, better results."
            ),
            PracticeScenario(
                setup: "An index fund holds…",
                choices: ["Just 1 stock", "Hundreds of stocks, weighted by size", "Whatever the manager picks today"],
                correctIndex: 1,
                feedback: "S&P 500 index = 500 biggest US companies, weighted by market cap. You own a piece of all of them."
            ),
            PracticeScenario(
                setup: "Two funds hold the same stocks. One charges 0.03%, the other 1%. After 30 years on $10,000, the difference is…",
                choices: ["A few hundred dollars", "About $5,000", "Over $25,000"],
                correctIndex: 2,
                feedback: "Fees compound just like returns. 1% sounds tiny but destroys tens of thousands over a lifetime. Low fees = more wealth."
            ),
        ],
        "ws_04": [
            PracticeScenario(
                setup: "$100 invested at 10% for 50 years becomes…",
                choices: ["$600 — 10% × 50 = 500%", "$5,000", "Over $11,000"],
                correctIndex: 2,
                feedback: "$11,739. Compound interest — earning interest on your interest — accelerates over time. The longer you wait, the more you miss."
            ),
            PracticeScenario(
                setup: "Starting at 18 vs 28 with $200/month at 10% — at age 65, the difference is roughly…",
                choices: ["$50,000", "$300,000", "Over $600,000"],
                correctIndex: 2,
                feedback: "Starting 10 years earlier = more than double the final amount. Time matters more than money invested."
            ),
            PracticeScenario(
                setup: "Compound interest works on…",
                choices: ["Just the original amount", "Original PLUS all accumulated interest", "Only deposits over $1,000"],
                correctIndex: 1,
                feedback: "Year 2's interest is calculated on year 1's principal AND year 1's interest. This snowball is why it's the 8th wonder."
            ),
        ],
        "ws_06": [
            PracticeScenario(
                setup: "Employer offers 100% 401k match up to 6% of salary. You contribute 3%. What just happened?",
                choices: ["You got the full match", "You left half the free money", "You can't get any match unless 6%"],
                correctIndex: 1,
                feedback: "100% match means they double what you put in — up to 6%. Contributing 3% gets you 3% match. You missed 3% extra."
            ),
            PracticeScenario(
                setup: "Your $50k salary employer offers 100% match up to 6%. The free money on the table if you fully match is…",
                choices: ["$500/year", "$3,000/year", "$5,000/year"],
                correctIndex: 1,
                feedback: "6% × $50k = $3,000 free dollars every year. Skipping it is the equivalent of working for $3k less."
            ),
            PracticeScenario(
                setup: "401k match is a guaranteed…",
                choices: ["10% return", "50% return", "100% return — instant double"],
                correctIndex: 2,
                feedback: "Match = instant 100% return on every matched dollar. NO other investment matches this. Always take the full match."
            ),
        ],

        // MARK: Tax Town
        "tt_03": [
            PracticeScenario(
                setup: "Your W-2 Box 1 says $30,000. Box 2 says $3,500. Box 2 is…",
                choices: ["Your bonus", "Federal tax already withheld", "Your state tax"],
                correctIndex: 1,
                feedback: "Box 2 = federal tax already taken from your checks. If your actual tax bill is less, you get the difference back as a refund."
            ),
            PracticeScenario(
                setup: "Box 1 on a W-2 shows…",
                choices: ["Your total earnings before tax", "Your take-home pay", "Your hourly rate"],
                correctIndex: 0,
                feedback: "Box 1 = gross wages for federal tax purposes. NOT what you take home — that's after taxes come out."
            ),
            PracticeScenario(
                setup: "If Box 1 = $30k and your tax bill is $2k but Box 2 = $3,500, you'll…",
                choices: ["Owe $1,500", "Get $1,500 refund", "Owe nothing"],
                correctIndex: 1,
                feedback: "You paid $3,500, owed $2,000. Difference = $1,500 refund. The IRS is just returning your overpayment."
            ),
        ],
        "tt_05": [
            PracticeScenario(
                setup: "You're 17, made $4,000 at a summer job. Should you file taxes?",
                choices: ["No — teens don't file", "Yes — you probably get a refund", "Only if you owe"],
                correctIndex: 1,
                feedback: "Most teens get money BACK when they file. Filing is how you claim your refund. Skipping = leaving money with the IRS."
            ),
            PracticeScenario(
                setup: "The cheapest way to file taxes for most teens is…",
                choices: ["Hire a CPA", "IRS Free File or FreeTaxUSA", "Pay $200 for TurboTax"],
                correctIndex: 1,
                feedback: "IRS Free File is FREE if your income is under ~$80k. FreeTaxUSA is $0 for federal. Save the CPA money."
            ),
            PracticeScenario(
                setup: "You're owed a refund but never file. What happens?",
                choices: ["After 3 years, the IRS keeps your refund forever", "The IRS sends you the refund automatically", "The IRS charges you penalties"],
                correctIndex: 0,
                feedback: "After 3 years, unclaimed refunds become the government's money permanently. File within 3 years or lose it."
            ),
        ],

        // MARK: Credit City
        "cc_01": [
            PracticeScenario(
                setup: "Credit scores affect…",
                choices: ["Only loans", "Loans, apartments, jobs, insurance rates", "Just credit cards"],
                correctIndex: 1,
                feedback: "Landlords check credit. Some employers check it. Auto insurers price based on it. It's woven through your whole adult life."
            ),
            PracticeScenario(
                setup: "Good credit (740+) vs poor credit (580) on a $300k mortgage over 30 years saves you roughly…",
                choices: ["$5,000", "$30,000", "$100,000+"],
                correctIndex: 2,
                feedback: "The rate difference is usually 2-3 percentage points. Over 30 years on $300k, that's tens of thousands per percentage point."
            ),
            PracticeScenario(
                setup: "Credit score range is…",
                choices: ["0-100", "1-1000", "300-850"],
                correctIndex: 2,
                feedback: "300 = poor. 850 = exceptional. Most people land 650-750. Above 740 unlocks the best rates."
            ),
        ],
        "cc_02": [
            PracticeScenario(
                setup: "The single biggest factor in your credit score is…",
                choices: ["How many cards you have", "Payment history (35%)", "Your income"],
                correctIndex: 1,
                feedback: "Payment history is 35% of your score. One late payment can drop you 100 points. Autopay everything."
            ),
            PracticeScenario(
                setup: "Credit utilization (balance ÷ limit) — where should you ideally keep it?",
                choices: ["Under 10% of the limit", "Right at 30%", "Anywhere under 80%"],
                correctIndex: 0,
                feedback: "30% is a ceiling, not a target. Under 30% keeps you out of trouble, but under 10% is where the best scores live. Maxing out cards tanks your score even if you pay on time."
            ),
            PracticeScenario(
                setup: "Checking your OWN credit score…",
                choices: ["Drops it by 5 points", "Has zero effect — it's a soft pull", "Costs $5"],
                correctIndex: 1,
                feedback: "Soft pull = no impact. Check yours monthly for free at Credit Karma. Hard pulls (loan applications) are what affect you slightly."
            ),
        ],
        "cc_05": [
            PracticeScenario(
                setup: "Credit card balance: $1,000. APR: 24%. You pay only the $25 minimum each month. Total payoff time?",
                choices: ["About 4 months", "Just over a year", "5+ years"],
                correctIndex: 2,
                feedback: "Minimum payments are designed to keep you paying forever. At a flat $25/month, payoff takes nearly 7 years and about $1,000 in interest. Pay in full, every month."
            ),
            PracticeScenario(
                setup: "If you pay your credit card in full every month, interest charged is…",
                choices: ["The minimum 18%", "Zero — full payment skips interest", "Half the APR"],
                correctIndex: 1,
                feedback: "Paying in full = $0 interest. The grace period is real. The credit card industry hates this fact — that's why they push minimums."
            ),
            PracticeScenario(
                setup: "Set up autopay for the…",
                choices: ["Minimum payment", "Full statement balance", "$50 each month"],
                correctIndex: 1,
                feedback: "Autopay for the full balance = no interest, no missed payments, automatic credit building. The one setting that protects you forever."
            ),
        ],

        // MARK: First Job
        "fj_01": [
            PracticeScenario(
                setup: "You're hired at $15/hour, 40 hours/week. Your take-home will be roughly…",
                choices: ["$600/week — the full amount", "$450-500/week after taxes", "$300/week"],
                correctIndex: 1,
                feedback: "Federal, state, and FICA taxes typically eat 20-30% of your check. Always budget on NET pay, not gross."
            ),
            PracticeScenario(
                setup: "Your gross is $2,000/month. Take-home is $1,500. You budget based on…",
                choices: ["$2,000 — what you earned", "$1,500 — what you actually receive", "Split the difference"],
                correctIndex: 1,
                feedback: "Always net. People who budget on gross run out of money the second week of every month."
            ),
            PracticeScenario(
                setup: "FICA tax rate that comes out of every paycheck is…",
                choices: ["3.5%", "7.65%", "15%"],
                correctIndex: 1,
                feedback: "7.65% (6.2% Social Security + 1.45% Medicare). It's mandatory and you can't opt out. Plan for it."
            ),
        ],
        "fj_02": [
            PracticeScenario(
                setup: "They offer $15/hr. Your research shows $17-19 for the role. You should…",
                choices: ["Accept gratefully — first job", "Counter with $18 + a reason", "Refuse and walk away"],
                correctIndex: 1,
                feedback: "Counter with a number + reason. Worst case: they say no, you accept the $15. Best case: $2-4/hour more for the same work."
            ),
            PracticeScenario(
                setup: "Not negotiating your first salary costs you over a career roughly…",
                choices: ["$5,000", "$50,000", "$500,000+"],
                correctIndex: 2,
                feedback: "Every raise compounds on your base. Starting $2k higher at 22 becomes $500k+ over 40 years. First salary matters most."
            ),
            PracticeScenario(
                setup: "Best line for negotiating?",
                choices: ["'I really need more money'", "'Based on the market and my skills, I was hoping for $X'", "'My friend makes more'"],
                correctIndex: 1,
                feedback: "Anchor in research and your value. Personal need is not the employer's problem — your value to them IS."
            ),
        ],

        // MARK: Money Mindset
        "mm_02": [
            PracticeScenario(
                setup: "You see something you want for $80 online. The smartest first move is…",
                choices: ["Buy it before it sells out", "Add to a 24-hour waitlist", "Ask a friend if they think it's worth it"],
                correctIndex: 1,
                feedback: "The 24-hour rule kills most impulse buys. Most things you 'must have' today, you don't care about tomorrow."
            ),
            PracticeScenario(
                setup: "Surveys put the average American's impulse spending around $200/month. Over a year, that's…",
                choices: ["$600", "$2,400", "$240"],
                correctIndex: 1,
                feedback: "$200 × 12 = $2,400 a year on stuff you never planned to buy. That's where the savings hide — not in skipping coffee, but in not buying random stuff."
            ),
            PracticeScenario(
                setup: "The brain trick that makes you buy on impulse is…",
                choices: ["You're hungry", "Dopamine spike from anticipation", "You actually need it"],
                correctIndex: 1,
                feedback: "Anticipation = dopamine. Buying = dopamine drop. Knowing this lets you wait — the urge fades fast once you do."
            ),
        ],
        "mm_05": [
            PracticeScenario(
                setup: "The most effective way to save is to…",
                choices: ["Try harder every month", "Automate it BEFORE you see the money", "Save whatever's left at month end"],
                correctIndex: 1,
                feedback: "'Pay yourself first' via automation. Money you don't see, you don't spend. Willpower always runs out — automation doesn't."
            ),
            PracticeScenario(
                setup: "Set up automatic transfer for…",
                choices: ["$1 — barely matters", "Any amount you won't miss, even $20", "At least $500 to make a difference"],
                correctIndex: 1,
                feedback: "Starting amount doesn't matter. The HABIT does. Start with $20. Increase $5 every month. In a year you're saving $80/mo automatically."
            ),
            PracticeScenario(
                setup: "Best time to schedule the automatic transfer?",
                choices: ["Same day as payday", "End of the month", "Whenever you remember"],
                correctIndex: 0,
                feedback: "Payday = before you can spend it. End of month = after you've already spent it. Automate on payday, always."
            ),
        ],

        // Demo
        "dm_01": [
            PracticeScenario(
                setup: "You give a cashier $10 and they give you change. Money just acted as a…",
                choices: ["Investment", "Medium of exchange", "Loan"],
                correctIndex: 1,
                feedback: "Money's main job: letting people trade things without bartering. You give it, they give you something. That's a medium of exchange."
            ),
            PracticeScenario(
                setup: "Money has value because…",
                choices: ["It's backed by gold", "Everyone agrees it does", "The government can print more"],
                correctIndex: 1,
                feedback: "Modern money (since 1971) isn't backed by gold. It works because we collectively trust it does. That trust IS the value."
            ),
            PracticeScenario(
                setup: "Inflation means your $100 today buys ___ next year.",
                choices: ["More", "Less", "The same"],
                correctIndex: 1,
                feedback: "Inflation = prices rise = your money's purchasing power falls. This is why money sitting still actually shrinks."
            ),
        ],
        "dm_02": [
            PracticeScenario(
                setup: "Which of these is the clearest NEED?",
                choices: ["Daily coffee", "Apartment rent", "Netflix"],
                correctIndex: 1,
                feedback: "Shelter is a need. Coffee and Netflix make life better but you survive without them."
            ),
            PracticeScenario(
                setup: "You're hungry. Eating at home for $5 vs DoorDash for $25. The $20 difference is…",
                choices: ["A need — food is food", "A want — paying for convenience", "Necessary if you're really hungry"],
                correctIndex: 1,
                feedback: "Eating = need. Delivery = want. The $20 is the upgrade. Multiplied across a week, that's $140 in pure wants."
            ),
            PracticeScenario(
                setup: "Identifying needs vs wants helps you…",
                choices: ["Stop spending entirely", "Spend with intention instead of reaction", "Always pick the cheapest option"],
                correctIndex: 1,
                feedback: "It's not about cutting fun — it's about CHOOSING. Knowing wants helps you say yes on purpose, no on purpose."
            ),
        ],
        "dm_03": [
            PracticeScenario(
                setup: "You earn $400 this month. Using 50/30/20, savings should be…",
                choices: ["$40", "$80", "$120"],
                correctIndex: 1,
                feedback: "20% × $400 = $80/month = $960 saved per year. Start small. The habit scales."
            ),
            PracticeScenario(
                setup: "Of the 50/30/20, 'needs' includes…",
                choices: ["Movies and Netflix", "Rent, food, transportation", "Travel and entertainment"],
                correctIndex: 1,
                feedback: "50% needs = the must-haves to live and work. 30% wants = the upgrades. 20% future = your future self."
            ),
            PracticeScenario(
                setup: "If your needs are more than 50% of your income, you should…",
                choices: ["Lower your wants to 0%", "Look for ways to reduce needs OR increase income", "Skip the savings"],
                correctIndex: 1,
                feedback: "The rule is a guide, not a cage. If needs eat 70%, either cut them (cheaper rent, roommates) or grow income. Don't skip savings."
            ),
        ],

        // MARK: Crypto Zone
        "cz_01": [
            PracticeScenario(
                setup: "Someone says crypto is 'guaranteed to go up.' Your response should be…",
                choices: ["Buy as much as possible", "Walk away — that's a red flag", "Ask how much they invested"],
                correctIndex: 1,
                feedback: "Nothing in markets is guaranteed. People who say that are either lying or about to lose money. Real assets carry real risk — accept that or don't invest."
            ),
            PracticeScenario(
                setup: "Bitcoin's price dropped 75% in 2022 and has been highly volatile since. That means…",
                choices: ["It's not a real investment", "It's an asset with high risk and high potential", "It's always going up long-term"],
                correctIndex: 1,
                feedback: "Crypto is volatile by nature. Some make money, some lose everything. Treat it like a high-risk slice — never the foundation."
            ),
            PracticeScenario(
                setup: "How much of your savings should be in crypto?",
                choices: ["100% — go big", "Whatever you can afford to lose entirely (often 1-5%)", "Half — split the risk"],
                correctIndex: 1,
                feedback: "Rule of thumb: only put money in crypto that you could light on fire and still be okay. For most people that's a small slice, not the bulk of their savings."
            ),
        ],
        "cz_02": [
            PracticeScenario(
                setup: "A 'cold wallet' is…",
                choices: ["A wallet kept in the freezer", "Hardware that stores your crypto keys offline", "An expired exchange account"],
                correctIndex: 1,
                feedback: "Cold wallets (Ledger, Trezor) keep your keys off the internet — so hackers can't reach them. If crypto is on an exchange, the exchange holds the keys, not you."
            ),
            PracticeScenario(
                setup: "FTX collapsed and millions lost crypto held there. The lesson is…",
                choices: ["Avoid all crypto", "'Not your keys, not your coins' — exchanges can fail", "Only use one exchange"],
                correctIndex: 1,
                feedback: "When crypto sits on an exchange, that company controls it. If they go bankrupt or get hacked, your money can vanish. Self-custody is safer for amounts you want to keep."
            ),
            PracticeScenario(
                setup: "Someone DMs you a 'free' NFT mint link. You should…",
                choices: ["Click it — free is free", "Ignore it — these drain wallets", "Connect and see what happens"],
                correctIndex: 1,
                feedback: "Crypto scams hide in 'free' offers. Connecting your wallet to a malicious site can drain it instantly. Anything unsolicited = ignore."
            ),
        ],
        "cz_03": [
            PracticeScenario(
                setup: "A friend says they're 'leveraged 10x' on a crypto trade. That means…",
                choices: ["They earn 10x more", "They can lose everything 10x faster", "Both — leverage cuts both ways"],
                correctIndex: 2,
                feedback: "Leverage multiplies BOTH gains and losses. A 10% drop with 10x leverage = your money is gone. Most retail traders who use leverage lose."
            ),
            PracticeScenario(
                setup: "DeFi yield farms promising 200%+ APY usually…",
                choices: ["Are great opportunities", "Are unsustainable and often collapse", "Need to be acted on fast"],
                correctIndex: 1,
                feedback: "If something promises 200% returns, ask what's actually generating that yield. Most can't sustain it — the early people get paid by the late people. Then it collapses."
            ),
            PracticeScenario(
                setup: "The safest way to invest in crypto for a beginner is…",
                choices: ["Pick the next big coin", "Buy Bitcoin/Ethereum slowly, hold, ignore noise", "Day trade meme coins"],
                correctIndex: 1,
                feedback: "Dollar-cost averaging into the most established assets and not touching it is how most successful crypto investors actually did it. Day-trading destroys most accounts."
            ),
        ],
        "cz_04": [
            PracticeScenario(
                setup: "You bought $500 of crypto. It's now worth $2,000. You should…",
                choices: ["Sell all of it", "Sell the original $500, let the gains ride", "Hold and hope"],
                correctIndex: 1,
                feedback: "Pulling your principal out means you can't lose money — the rest is 'house money'. This is how careful investors play volatile assets."
            ),
            PracticeScenario(
                setup: "When you sell crypto for a profit, you usually owe…",
                choices: ["Nothing — it's not real money", "Capital gains tax", "Only sales tax"],
                correctIndex: 1,
                feedback: "The IRS treats crypto like property. Sell at a profit, you owe capital gains tax. Many young investors get blindsided by this in April."
            ),
            PracticeScenario(
                setup: "Holding crypto for over a year before selling means…",
                choices: ["Nothing changes", "Lower tax rate (long-term capital gains)", "Higher tax rate"],
                correctIndex: 1,
                feedback: "Short-term (under 1 year) is taxed at your income rate. Long-term gains are taxed lower. Timing your sells matters for taxes."
            ),
        ],
        "cz_05": [
            PracticeScenario(
                setup: "An influencer with 2M followers is pumping a new coin hard. You should…",
                choices: ["Buy — they have inside info", "Be very skeptical — they're often paid promoters", "Wait for confirmation"],
                correctIndex: 1,
                feedback: "Many crypto influencers are paid to shill coins. By the time you hear about it on social media, insiders already bought low. You're the exit liquidity."
            ),
            PracticeScenario(
                setup: "A 'rug pull' is when…",
                choices: ["The price drops naturally", "Creators take the money and disappear", "You forget your password"],
                correctIndex: 1,
                feedback: "Rug pulls are coordinated scams — developers hype a coin, collect investments, then drain the pool. Common in meme coins and DeFi."
            ),
            PracticeScenario(
                setup: "Before buying any crypto, you should be able to answer…",
                choices: ["How fast can I get rich?", "What does this actually do?", "Who's promoting it on TikTok?"],
                correctIndex: 1,
                feedback: "If you can't explain in one sentence what a crypto project does, don't buy it. That's the simplest filter there is — and almost no scam survives it."
            ),
        ],
        "cz_06": [
            PracticeScenario(
                setup: "NFTs are basically…",
                choices: ["Magic art that always goes up", "Receipts proving ownership of a digital file", "A type of crypto coin"],
                correctIndex: 1,
                feedback: "NFTs are receipts on a blockchain. The art lives elsewhere. The receipt has value only if buyers agree it does — and most lost 90%+ from peak."
            ),
            PracticeScenario(
                setup: "The 2021 NFT boom (Bored Apes, etc.) ended with most NFTs losing…",
                choices: ["About 10%", "About 50%", "95%+ of their value"],
                correctIndex: 2,
                feedback: "Most 2021 NFTs are now worth almost nothing. The market was driven by hype, not real utility. If you can't tell what an NFT is FOR, it's speculation."
            ),
            PracticeScenario(
                setup: "Legitimate NFT use cases include…",
                choices: ["Nothing", "Concert tickets, game items, certifications", "Only digital art"],
                correctIndex: 1,
                feedback: "NFTs as proof-of-ownership for tickets, in-game items, and credentials make sense. NFTs as million-dollar profile pictures usually don't."
            ),
        ],

        // MARK: Real Estate
        "re_01": [
            PracticeScenario(
                setup: "The biggest cost of owning a home isn't the price — it's…",
                choices: ["Interest over 30 years", "Insurance", "HOA fees"],
                correctIndex: 0,
                feedback: "A $300k home at 7% for 30 years costs ~$419k in interest alone. The 'price' is less than half the total. Most people don't see this until they sign."
            ),
            PracticeScenario(
                setup: "Renting vs buying — renting is better when…",
                choices: ["Never, always buy", "You'll move within 5 years or can't afford 20% down", "Only if you're under 25"],
                correctIndex: 1,
                feedback: "Buying has huge upfront costs (down payment, closing fees, repairs). If you'll move soon or don't have the down payment saved, renting is mathematically smarter."
            ),
            PracticeScenario(
                setup: "Most first-time buyers underestimate ongoing costs. Rule of thumb: budget how much for maintenance?",
                choices: ["Nothing — it's all part of the mortgage", "1-3% of home value per year", "Whatever's left over"],
                correctIndex: 1,
                feedback: "Roof, HVAC, plumbing, appliances — they all fail eventually. Budgeting 1-3% of home value per year for maintenance is realistic. Most don't and get blindsided."
            ),
        ],
        "re_02": [
            PracticeScenario(
                setup: "On a $300k home, a 20% down payment is…",
                choices: ["$30,000", "$60,000", "$100,000"],
                correctIndex: 1,
                feedback: "$60k upfront just to buy. Plus closing costs (~3% = $9k). Plus an emergency fund. The 'starter home' requires real savings — that's why it takes years."
            ),
            PracticeScenario(
                setup: "FHA loans let you put down only 3.5%. The catch is…",
                choices: ["No catch — free money", "You pay mortgage insurance for years", "It's only for veterans"],
                correctIndex: 1,
                feedback: "Lower down payment means you pay PMI (private mortgage insurance) until you hit 20% equity. That's $100-300/month extra forever — until you refinance or pay down."
            ),
            PracticeScenario(
                setup: "A 15-year mortgage vs 30-year on the same home means…",
                choices: ["15-year is always worse — higher monthly", "15-year has higher monthly but saves $200k+ in interest", "They're basically the same"],
                correctIndex: 1,
                feedback: "30-year: lower monthly, way more total interest. 15-year: higher monthly, but you own it sooner and pay massively less. Tradeoff between cash flow and total cost."
            ),
        ],
        "re_03": [
            PracticeScenario(
                setup: "Your credit score affects your mortgage rate. The difference between 620 and 760 on $300k over 30 years is roughly…",
                choices: ["A few hundred dollars", "$10,000", "$50,000+"],
                correctIndex: 2,
                feedback: "A ~2% rate difference on $300k over 30 years is $50,000+ extra interest. Your credit score directly costs or saves you tens of thousands."
            ),
            PracticeScenario(
                setup: "The Debt-to-Income (DTI) ratio lenders care about should be below…",
                choices: ["10%", "36-43%", "60%"],
                correctIndex: 1,
                feedback: "Most lenders want your total monthly debt (including the new mortgage) under 43% of gross income. Over that and you won't qualify for the loan."
            ),
            PracticeScenario(
                setup: "Best move to qualify for a better mortgage rate is…",
                choices: ["Open new credit cards", "Pay down debt, don't open new accounts, build score", "Co-sign loans for friends"],
                correctIndex: 1,
                feedback: "Lower your utilization, pay everything on time, avoid hard pulls for 6+ months before applying. Boring but it works."
            ),
        ],
        "re_04": [
            PracticeScenario(
                setup: "Buying a rental property to live in is called…",
                choices: ["Flipping", "House hacking", "Speculating"],
                correctIndex: 1,
                feedback: "House hacking = live in one unit of a duplex/triplex while renting the others. Renters cover most of your mortgage. One of the fastest paths to real estate wealth."
            ),
            PracticeScenario(
                setup: "A property cash-flows when…",
                choices: ["Rent > total monthly costs (mortgage, taxes, insurance, maintenance)", "Rent > mortgage", "You break even"],
                correctIndex: 0,
                feedback: "True cash flow accounts for ALL costs including vacancy and maintenance. Many 'cash flow positive' properties on paper actually lose money once a tenant moves out or the AC breaks."
            ),
            PracticeScenario(
                setup: "The riskiest real estate move for a first-timer is…",
                choices: ["Buying primary residence", "House hacking with a duplex", "Buying out-of-state rentals sight-unseen"],
                correctIndex: 2,
                feedback: "Out-of-state rentals from real estate gurus' courses have wrecked many beginners. You can't manage what you can't see. Start local or skip rentals."
            ),
        ],
        "re_05": [
            PracticeScenario(
                setup: "Property values appreciate ~3-5% per year historically. So a $300k home is worth roughly what in 30 years?",
                choices: ["$330k", "$700k-1.3M", "$3M"],
                correctIndex: 1,
                feedback: "At 4% annual appreciation, $300k → ~$970k in 30 years. That's why real estate builds wealth — but the catch is you live IN your investment, so you can't easily access it."
            ),
            PracticeScenario(
                setup: "Equity is…",
                choices: ["Your monthly payment", "Home value minus what you owe", "The down payment only"],
                correctIndex: 1,
                feedback: "Equity = current value - mortgage balance. Every payment builds equity. Appreciation builds equity. After 5-10 years, equity can be 6 figures."
            ),
            PracticeScenario(
                setup: "Refinancing makes sense when…",
                choices: ["Always — get the best rate", "Rates drop 1%+ and you'll stay long enough to recoup costs", "Never — it costs money"],
                correctIndex: 1,
                feedback: "Refis cost $3-6k in fees. They only pay off if you'll stay long enough for the lower payment to make back the cost. Run the math, don't just chase rates."
            ),
        ],
        "re_06": [
            PracticeScenario(
                setup: "Property taxes vary wildly by state. On a $300k home, annual tax can range from…",
                choices: ["~$1,000 (low) to ~$10,000+ (high)", "$500 to $3,000", "It's federal — same everywhere"],
                correctIndex: 0,
                feedback: "New Jersey, Illinois, and Texas have 2-3% property tax. Hawaii, Alabama, Colorado are under 1%. On a $300k home that's a $5k+/year difference."
            ),
            PracticeScenario(
                setup: "Closing costs on a home purchase are typically…",
                choices: ["Nothing — included in mortgage", "2-5% of the price", "Just $500"],
                correctIndex: 1,
                feedback: "Closing fees, title insurance, lender fees, appraisal — add up to 2-5% of the home price. On $300k that's $6-15k. Most first-time buyers forget to save for this."
            ),
            PracticeScenario(
                setup: "Homeowners insurance protects you from…",
                choices: ["Falling home values", "Fire, theft, certain disasters", "Job loss"],
                correctIndex: 1,
                feedback: "Insurance covers the building and your stuff against named perils — usually NOT floods, earthquakes, or 'acts of God'. Read what's excluded BEFORE you sign."
            ),
        ],

        // MARK: Adulting Basics
        "ab_01": [
            PracticeScenario(
                setup: "Setting up direct deposit for your paycheck means…",
                choices: ["Slower access to your money", "Money hits your account automatically on payday", "You pay extra fees"],
                correctIndex: 1,
                feedback: "Direct deposit is faster than paper checks, free, and usually unlocks fee waivers. Set it up week one of any job."
            ),
            PracticeScenario(
                setup: "Important documents to keep safe (digital or paper) include…",
                choices: ["Just your driver's license", "Social Security card, birth certificate, tax returns, lease", "Whatever feels important"],
                correctIndex: 1,
                feedback: "Lose any of these and you're locked out of basic adult stuff. Scan to encrypted cloud storage AND keep originals somewhere fireproof."
            ),
            PracticeScenario(
                setup: "Your SSN should be given to…",
                choices: ["Anyone who asks", "Only employers, banks, tax preparers, government", "Never anyone"],
                correctIndex: 1,
                feedback: "Real institutions need it. Random callers, websites, and 'reps' don't. When in doubt, ask why they need it — legit ones will answer clearly."
            ),
        ],
        "ab_02": [
            PracticeScenario(
                setup: "The minimum you need at a doctor's appointment as an adult is…",
                choices: ["Nothing — they'll figure it out", "Insurance card + ID + payment method for copay", "Just your phone"],
                correctIndex: 1,
                feedback: "Insurance card proves coverage. ID proves who you are. Copay is your share (often $20-50). Showing up without any of these = rescheduled appointment."
            ),
            PracticeScenario(
                setup: "An ER visit without insurance can cost…",
                choices: ["About $100", "$1,000-10,000+", "Whatever you want to pay"],
                correctIndex: 1,
                feedback: "ER visits average $1,000-3,000 for routine issues, $10k+ for complex ones. This is why uninsured medical bills are the #1 cause of personal bankruptcy in the US."
            ),
            PracticeScenario(
                setup: "Cheapest legit way to get healthcare without an employer is…",
                choices: ["Skip it and hope", "ACA marketplace (healthcare.gov)", "Pay cash at the ER"],
                correctIndex: 1,
                feedback: "Healthcare.gov has plans subsidized by income — for many young adults that's often under a few hundred dollars a month, and the site shows your real price. Way better than gambling on never getting sick."
            ),
        ],
        "ab_03": [
            PracticeScenario(
                setup: "A lease usually requires…",
                choices: ["First month + security deposit (often = 1-3 months rent upfront)", "Just first month", "Nothing"],
                correctIndex: 0,
                feedback: "Most landlords want first month + security deposit + sometimes last month. On $1,000 rent that's $2-3k upfront. Save this before apartment hunting."
            ),
            PracticeScenario(
                setup: "Renters insurance costs about $15/month and covers…",
                choices: ["Nothing useful", "Your stuff if there's a fire, theft, or water damage", "The building itself"],
                correctIndex: 1,
                feedback: "Building = landlord's insurance. YOUR stuff (laptop, clothes, electronics) = renters insurance. $15/month for $20k+ coverage is one of the best deals in finance."
            ),
            PracticeScenario(
                setup: "Before signing a lease, you should always…",
                choices: ["Sign first, read later", "Read every clause, especially break-lease and pet policies", "Just trust the landlord"],
                correctIndex: 1,
                feedback: "Break-lease fees can be 2-3 months rent. Pet deposits can be non-refundable $500+. Hidden fees in 'normal-looking' leases catch people every month."
            ),
        ],
        "ab_04": [
            PracticeScenario(
                setup: "If your car gets a flat tire and you don't know how to change it, the best move is…",
                choices: ["Push through", "Call roadside assistance (often included with insurance)", "Drive on it slowly"],
                correctIndex: 1,
                feedback: "Most auto insurance includes free roadside. AAA membership is ~$60/year. Driving on a flat ruins the rim, costing $200+. Don't be a hero."
            ),
            PracticeScenario(
                setup: "DMV trips for licenses, registration, IDs work best when you…",
                choices: ["Show up unannounced", "Book an appointment online and bring every required document", "Hope for the best"],
                correctIndex: 1,
                feedback: "DMV without an appointment can mean 2-4 hour waits. Required docs vary by state — check before going. Wrong document = wasted day."
            ),
            PracticeScenario(
                setup: "Voter registration in most states requires…",
                choices: ["A ton of paperwork", "Filling out a short form, often online", "Being 21+"],
                correctIndex: 1,
                feedback: "Most states let you register online in 5 minutes at 18. Deadlines vary (often 15-30 days before an election). Skipping registration = no vote."
            ),
        ],
        "ab_05": [
            PracticeScenario(
                setup: "If you lose your debit card, the first thing to do is…",
                choices: ["Wait a day and see if it shows up", "Freeze the card in your bank app immediately", "Call the FBI"],
                correctIndex: 1,
                feedback: "Most banks let you freeze a card in their app with one tap. Even if it turns up, freezing prevents fraud while you look. Unfreeze in 2 seconds when found."
            ),
            PracticeScenario(
                setup: "Federal law limits your liability for credit card fraud to…",
                choices: ["The full amount", "$50 if reported promptly, often $0", "Half of the charges"],
                correctIndex: 1,
                feedback: "By law (Fair Credit Billing Act), your max liability is $50 if you report unauthorized charges. Most major card issuers waive even that. Way safer than debit cards."
            ),
            PracticeScenario(
                setup: "Identity theft warning signs include…",
                choices: ["Lower credit score for no reason, mystery accounts", "Spam emails", "Old passwords"],
                correctIndex: 0,
                feedback: "Check your credit reports yearly at annualcreditreport.com (free). New accounts you didn't open = identity theft. Faster you catch it, easier to fix."
            ),
        ],

        // MARK: Insurance & Risk
        "ir_01": [
            PracticeScenario(
                setup: "Insurance exists because…",
                choices: ["The government requires it", "Bad things happen and you can't always pay alone", "It's a way to invest"],
                correctIndex: 1,
                feedback: "Insurance is risk-pooling — many people pay small amounts so the unlucky few don't get wiped out. It's not investment, it's protection."
            ),
            PracticeScenario(
                setup: "The deductible is…",
                choices: ["Your monthly bill", "What you pay BEFORE insurance kicks in", "A tax write-off"],
                correctIndex: 1,
                feedback: "Higher deductible = lower monthly premium but bigger upfront cost when something happens. Match your deductible to what you could realistically pay in an emergency."
            ),
            PracticeScenario(
                setup: "Most young adults overpay for insurance by…",
                choices: ["Bundling policies", "Not shopping around every 1-2 years", "Paying annually"],
                correctIndex: 1,
                feedback: "Insurance companies raise rates on loyal customers (it's called 'price optimization'). Comparing quotes every year or two can save $200-1,000+ annually."
            ),
        ],
        // Keyed to the shipped curriculum: ir_02 = Health Insurance Decoded,
        // ir_03 = Car Insurance 101 (these two sets were previously swapped).
        "ir_03": [
            PracticeScenario(
                setup: "Liability insurance protects you when…",
                choices: ["Something happens to YOU", "You're responsible for harm to someone else", "You miss a payment"],
                correctIndex: 1,
                feedback: "Liability = covers others. If you crash into someone's car, your liability covers their damage. Most state minimums are dangerously low — get more than required."
            ),
            PracticeScenario(
                setup: "Comprehensive vs collision auto coverage — comprehensive covers…",
                choices: ["Crashes", "Theft, weather, animals, vandalism", "Your fault accidents"],
                correctIndex: 1,
                feedback: "Collision = crashes (your fault or otherwise). Comprehensive = everything else (theft, hail, deer hit). On older cars, sometimes comp/collision isn't worth the premium."
            ),
            PracticeScenario(
                setup: "Auto insurance gets cheaper around age…",
                choices: ["18", "25", "35"],
                correctIndex: 1,
                feedback: "Statistically, drivers under 25 cause more crashes. Insurance companies know this. Rates drop noticeably at 25 — sometimes 20-30%."
            ),
        ],
        "ir_02": [
            PracticeScenario(
                setup: "Health insurance premium vs deductible — high-deductible plans usually have…",
                choices: ["Higher monthly cost", "Lower monthly cost, bigger out-of-pocket when sick", "Same cost"],
                correctIndex: 1,
                feedback: "HDHP = bet you'll stay healthy. Cheaper monthly but if you get hit by a bus, you pay $5-10k first. Good for healthy young adults, bad for people with conditions."
            ),
            PracticeScenario(
                setup: "An HSA (Health Savings Account) is best because…",
                choices: ["It's required", "Triple tax advantage — contributions, growth, AND withdrawals tax-free for medical", "It's like a checking account"],
                correctIndex: 1,
                feedback: "HSA = the most powerful tax-advantaged account in America. Only available with HDHP. Many young adults max it and use it as a retirement account."
            ),
            PracticeScenario(
                setup: "If you skip health insurance entirely, the risk is…",
                choices: ["A small fine", "Medical bankruptcy if anything serious happens", "Nothing"],
                correctIndex: 1,
                feedback: "Medical bills are the #1 cause of bankruptcy in the US. One bad ER visit without insurance = financial ruin. Even cheap coverage protects against catastrophe."
            ),
        ],
        "ir_04": [
            PracticeScenario(
                setup: "Renters insurance for a $1,500/month apartment costs about…",
                choices: ["$200/month", "$15/month", "$100/month"],
                correctIndex: 1,
                feedback: "Renters insurance is shockingly cheap — $10-20/month for $20-30k in coverage. The cheapest financial protection you can buy."
            ),
            PracticeScenario(
                setup: "If your apartment floods and your laptop is destroyed, without renters insurance you…",
                choices: ["The landlord pays", "Pay out of pocket — landlord's insurance covers the building, not your stuff", "Get reimbursed by the state"],
                correctIndex: 1,
                feedback: "Landlord's policy covers walls/floors. YOUR stuff (laptop, clothes, electronics, furniture) is on you. People learn this expensive lesson constantly."
            ),
            PracticeScenario(
                setup: "Renters insurance ALSO covers you for…",
                choices: ["Nothing else", "Liability — if your dog bites someone or your sink floods a neighbor", "Just theft"],
                correctIndex: 1,
                feedback: "Most renters policies include $100k of liability. If you accidentally cause damage or injury, this protects you from a lawsuit. Huge value for $15/month."
            ),
        ],
        "ir_05": [
            PracticeScenario(
                setup: "Term life insurance vs whole life — term is usually…",
                choices: ["Much more expensive", "Way cheaper, just pure coverage with no investment", "The same"],
                correctIndex: 1,
                feedback: "20-year term for a healthy 25-year-old: ~$15/month for $500k. Whole life: $300-500/month. Whole life is mostly a sales product. Most people only need term."
            ),
            PracticeScenario(
                setup: "Most teens don't need life insurance because…",
                choices: ["It's illegal", "No one financially depends on them yet", "It's too expensive"],
                correctIndex: 1,
                feedback: "Life insurance replaces lost income for dependents. Single adults without kids or debt rarely need it. Save the money instead."
            ),
            PracticeScenario(
                setup: "If you DO get life insurance, the best time is…",
                choices: ["After you have a kid or take on a mortgage", "As a teen — premiums are lowest", "Never"],
                correctIndex: 0,
                feedback: "Buy when you actually need it — major debt, kids, family depending on you. Buying early 'because it's cheap' just gives insurance companies more years of premiums."
            ),
        ],
        "ir_06": [
            PracticeScenario(
                setup: "Disability insurance covers you when…",
                choices: ["You die", "You can't work due to illness or injury", "You get fired"],
                correctIndex: 1,
                feedback: "If you can't work for 6+ months due to disability, this replaces a chunk of your income. Statistically you're more likely to use this than life insurance before retirement."
            ),
            PracticeScenario(
                setup: "Employer-provided 'short-term disability' typically covers…",
                choices: ["Forever", "A few weeks to ~6 months of partial income", "Only minor injuries"],
                correctIndex: 1,
                feedback: "Short-term disability runs out fast. Long-term disability (often optional through work) takes over after. Many workers don't realize the gap until they're in it."
            ),
            PracticeScenario(
                setup: "Pet insurance is worth it when…",
                choices: ["Always", "You have a young animal and would face hard choices in an emergency", "Never"],
                correctIndex: 1,
                feedback: "Vet bills can hit $5-10k for emergencies. Pet insurance is $30-70/month. Worth it if you'd struggle to pay a $5k bill outright."
            ),
        ],

        // MARK: First Job (additional missing lessons)
        "fj_03": [
            PracticeScenario(
                setup: "Your boss asks you to work off the clock 'just this once.' You should…",
                choices: ["Do it — be a team player", "No — that's wage theft and illegal", "Negotiate for less time"],
                correctIndex: 1,
                feedback: "Working off the clock is illegal. It's wage theft. 'Just this once' becomes the norm fast. The FLSA protects you — you can report violations anonymously."
            ),
            PracticeScenario(
                setup: "Federal minimum wage is $7.25/hr, but many states have higher minimums. You should check…",
                choices: ["Federal only", "Your state's minimum — it might be higher", "Doesn't matter"],
                correctIndex: 1,
                feedback: "CA is $16+, WA is $16+, NY is $15+. Many states beat federal. If you're being paid less than your state's minimum, that's illegal."
            ),
            PracticeScenario(
                setup: "If you're under 18 and asked to work more than school-day limits, you should…",
                choices: ["Do whatever boss says", "Know the law — federal/state limit your hours", "Quit"],
                correctIndex: 1,
                feedback: "Federal law limits under-16 to 3hrs/school day, 18hrs/school week. Many states have stricter rules. Employers can be fined for breaking these — you have rights."
            ),
        ],
        "fj_04": [
            PracticeScenario(
                setup: "A workplace creates a hostile environment if…",
                choices: ["Boss is annoying", "Pattern of harassment, discrimination, or unsafe conditions", "Schedule changes weekly"],
                correctIndex: 1,
                feedback: "Hostile work environment has a legal definition — repeated discrimination based on race, gender, religion, etc. You can report to HR, then EEOC. Document everything."
            ),
            PracticeScenario(
                setup: "If your boss retaliates because you reported a problem, that's…",
                choices: ["Legal", "Illegal — retaliation is itself a violation", "Just business"],
                correctIndex: 1,
                feedback: "Retaliation for reporting harassment, safety violations, wage theft, etc. is illegal under federal law. If you can prove retaliation, the case usually gets stronger."
            ),
            PracticeScenario(
                setup: "Best move when starting a new job to protect yourself is…",
                choices: ["Keep your head down", "Read the employee handbook, save copies of policies and pay info", "Talk to nobody"],
                correctIndex: 1,
                feedback: "Knowing the policies protects you. Saving pay stubs and any written communication creates a paper trail if things go wrong. Quiet preparation, not paranoia."
            ),
        ],
        "fj_05": [
            PracticeScenario(
                setup: "An I-9 form is for…",
                choices: ["Withholding tax", "Proving you're legally allowed to work in the US", "Health insurance"],
                correctIndex: 1,
                feedback: "I-9 verifies work authorization. You'll need ID (passport OR driver's license + Social Security card). Required at every new job — keep your documents accessible."
            ),
            PracticeScenario(
                setup: "Your W-4 affects…",
                choices: ["Your health insurance", "How much federal tax gets withheld from each check", "Your hourly rate"],
                correctIndex: 1,
                feedback: "W-4 = you telling employer how much tax to take out. Wrong setting = big bill in April (too little withheld) OR giving IRS an interest-free loan (too much)."
            ),
            PracticeScenario(
                setup: "First paycheck arrives smaller than expected. The likely reason is…",
                choices: ["Boss took some", "Federal tax, state tax, and FICA come out before you see it", "You worked fewer hours"],
                correctIndex: 1,
                feedback: "Gross pay = what you earned. Net pay (take-home) = after federal + state + FICA. Expect 20-30% gone before you see it. Budget based on net, not gross."
            ),
        ],
        "fj_06": [
            PracticeScenario(
                setup: "Your job offers a 401(k) match of 100% up to 5%. If you contribute 0%, you're…",
                choices: ["Smart — keeping your money", "Leaving free money on the table", "Just getting started"],
                correctIndex: 1,
                feedback: "100% match up to 5% = free money. On $40k salary, that's $2,000/year FREE. Skipping the match is like working for 5% less and not noticing."
            ),
            PracticeScenario(
                setup: "Best move when starting your first 'real' job with benefits is…",
                choices: ["Ignore benefits — focus on the work", "Spend time understanding 401(k), health, and PTO policies week one", "Wait a year before enrolling"],
                correctIndex: 1,
                feedback: "Benefits = real money. A good 401(k) match, HSA, and health plan can be worth $10k+/year. Don't leave that on the table because you didn't read the packet."
            ),
            PracticeScenario(
                setup: "If you change jobs, your 401(k) money…",
                choices: ["Stays with the old company forever", "Can roll over to your new employer or an IRA", "Disappears"],
                correctIndex: 1,
                feedback: "Roll old 401(k)s into a single IRA to keep them organized and reduce fees. Cashing out costs huge taxes + 10% penalty if under 59½. Roll, don't cash."
            ),
        ],
        "fj_07": [
            PracticeScenario(
                setup: "A side hustle bringing in $300/month is…",
                choices: ["Not worth the time", "Real money — invested at 10% from age 18-30, becomes $60k+", "Just spending money"],
                correctIndex: 1,
                feedback: "Small side income compounds. $300/month invested at 10% for 12 years grows to roughly $77,000. Tiny side income, invested, becomes life-changing money."
            ),
            PracticeScenario(
                setup: "Side hustle income comes with…",
                choices: ["No taxes", "Self-employment taxes (15.3% on top of income tax)", "Bonus tax credits"],
                correctIndex: 1,
                feedback: "Self-employed pay BOTH halves of FICA (15.3%) plus income tax. Set aside ~25-30% of side income for taxes. Many freelancers get crushed in April by ignoring this."
            ),
            PracticeScenario(
                setup: "Best first side hustles for teens are usually…",
                choices: ["Crypto trading", "Tutoring, freelance skills (design, writing, code), babysitting, dog walking", "Day trading stocks"],
                correctIndex: 1,
                feedback: "Skill-based gigs (tutoring, freelance design, etc.) scale. Hour-based gigs (babysitting, walking dogs) are reliable. Trading anything is gambling for most people."
            ),
        ],

        // MARK: Credit City (additional missing lessons)
        "cc_03": [
            PracticeScenario(
                setup: "The fastest way to build credit history as a teen is…",
                choices: ["Open 5 cards at once", "Become an authorized user on a trusted adult's account OR get a secured card", "Wait until 25"],
                correctIndex: 1,
                feedback: "Authorized user = inherit the account's history. Secured card = small deposit (often $200), use small, pay full. Both start credit history without risk — and the secured card path works for anyone."
            ),
            PracticeScenario(
                setup: "A 'secured' credit card requires…",
                choices: ["Perfect credit", "A cash deposit (often equal to credit limit)", "Income proof"],
                correctIndex: 1,
                feedback: "Secured cards = you put down $200, your limit is $200. After 6-12 months of on-time payments, most convert to regular cards and you get the deposit back."
            ),
            PracticeScenario(
                setup: "Why does it take time to build good credit?",
                choices: ["Banks are slow", "Length of credit history is 15% of your score — time IS the asset", "You need to apply more"],
                correctIndex: 1,
                feedback: "Age of credit is a real factor. 5 years of on-time payments scores way better than 1 year, even with same balances. Start early and stay consistent."
            ),
        ],
        "cc_04": [
            PracticeScenario(
                setup: "Hard pull vs soft pull — applying for a credit card triggers…",
                choices: ["Soft pull only", "Hard pull (small temporary score drop)", "No pull"],
                correctIndex: 1,
                feedback: "Hard pulls drop your score ~5-10 points for ~6 months. Multiple in a short period (rate shopping) often count as one. Soft pulls (checking your own score, pre-approvals) don't affect you."
            ),
            PracticeScenario(
                setup: "Closing an old credit card usually…",
                choices: ["Helps your score", "Hurts your score (shortens history, raises utilization)", "Does nothing"],
                correctIndex: 1,
                feedback: "Closing = lose available credit + shorten history. Both hurt your score. Better to keep open with $0 balance, even if you never use it. Just check for annual fees."
            ),
            PracticeScenario(
                setup: "If your credit limit is $1,000 and you spend $200, your utilization is…",
                choices: ["10%", "20%", "50%"],
                correctIndex: 1,
                feedback: "$200/$1,000 = 20%. Aim for under 30% across all cards. Under 10% is even better. High utilization tanks your score even if you pay in full."
            ),
        ],
        "cc_06": [
            PracticeScenario(
                setup: "Avalanche vs snowball — avalanche pays off…",
                choices: ["Smallest debts first", "Highest-interest debts first (best math)", "Random debts"],
                correctIndex: 1,
                feedback: "Avalanche = highest APR first. Saves the most money mathematically. Snowball = smallest balance first. Slower mathematically, but psychologically motivating. Both work."
            ),
            PracticeScenario(
                setup: "Credit card APR of 24% means…",
                choices: ["You earn 24%", "You pay 24% per YEAR on unpaid balance", "It's 24% per month"],
                correctIndex: 1,
                feedback: "APR is annual. 24% APR = ~2% per month. On $1,000 balance, that's $20 in interest the first month. Carry that for years = thousands in pure interest."
            ),
            PracticeScenario(
                setup: "Best move when you can't afford your minimum payment is…",
                choices: ["Ignore the bill", "Call the card company — they often have hardship programs", "Take out another card"],
                correctIndex: 1,
                feedback: "Card companies hate write-offs. They'll often lower your APR, waive late fees, or restructure your debt — but only if you call. Avoidance makes it way worse."
            ),
        ],
        "cc_07": [
            PracticeScenario(
                setup: "If a scammer opens a credit card in your name, the fastest fix is…",
                choices: ["Ignore it", "Freeze credit at all 3 bureaus + file police report", "Pay the bill"],
                correctIndex: 1,
                feedback: "Free credit freeze at Equifax/Experian/TransUnion stops new accounts being opened. Police report + identitytheft.gov starts the cleanup. Act within days of finding out."
            ),
            PracticeScenario(
                setup: "How often should you check your credit reports?",
                choices: ["Never", "At least once a year at annualcreditreport.com (free)", "Daily"],
                correctIndex: 1,
                feedback: "Free weekly reports from annualcreditreport.com (the only legit site). Check for accounts you didn't open, errors in payment history, wrong addresses. Disputes are free."
            ),
            PracticeScenario(
                setup: "A credit freeze prevents…",
                choices: ["Anyone from looking at your credit", "New accounts being opened in your name", "Existing accounts from working"],
                correctIndex: 1,
                feedback: "Freeze blocks new credit applications. Existing accounts still work. Easy to lift temporarily when you actually want a loan. Most people should keep credit frozen by default."
            ),
        ],

        // MARK: Money Mindset (additional missing lessons)
        "mm_01": [
            PracticeScenario(
                setup: "The 'scarcity mindset' makes you…",
                choices: ["Save more", "Make worse short-term decisions when money is tight", "Earn more"],
                correctIndex: 1,
                feedback: "Research: when people are short on money, they focus narrowly on the now — and make worse long-term decisions. Awareness of this helps you fight it."
            ),
            PracticeScenario(
                setup: "An 'abundance mindset' isn't about being rich — it's about…",
                choices: ["Spending more freely", "Believing you can earn more / make different choices over time", "Buying what you want now"],
                correctIndex: 1,
                feedback: "Abundance = the belief that effort + time can change your situation. It's not naive optimism — it's the opposite of 'I'm stuck forever' thinking that traps people."
            ),
            PracticeScenario(
                setup: "Money beliefs often come from…",
                choices: ["The internet", "What you saw growing up — modeled by family", "Random chance"],
                correctIndex: 1,
                feedback: "Your relationship with money is mostly inherited. Awareness of this is step one — you can choose different beliefs than the ones you grew up with."
            ),
        ],
        "mm_03": [
            PracticeScenario(
                setup: "Lifestyle inflation is when…",
                choices: ["The cost of living rises", "Your spending grows every time you earn more, so you never get ahead", "You move to a more expensive city"],
                correctIndex: 1,
                feedback: "Raise to $60k? Suddenly need a nicer car. Hit $80k? Better apartment. This is why high earners can still feel broke. Keep lifestyle flat, save the raises."
            ),
            PracticeScenario(
                setup: "Smart way to handle a raise is to…",
                choices: ["Spend it all — you earned it", "Bank 50%+ before lifestyle adjusts to the new income", "Save 100%"],
                correctIndex: 1,
                feedback: "Within weeks, the new income feels normal — that's lifestyle inflation. Auto-direct half of any raise to savings BEFORE you see it. You won't miss what you don't see."
            ),
            PracticeScenario(
                setup: "People who avoid lifestyle inflation typically…",
                choices: ["Live miserably", "Reach financial independence earlier than higher earners", "Get fired"],
                correctIndex: 1,
                feedback: "Saving 30% of $50k beats earning $80k and saving 10%. The math is brutal — savings rate matters more than income for almost everyone."
            ),
        ],
        "mm_04": [
            PracticeScenario(
                setup: "Setting a financial goal works better when…",
                choices: ["It's vague — 'save more'", "It's specific with a number and deadline", "You don't tell anyone"],
                correctIndex: 1,
                feedback: "'Save more' = nothing happens. 'Save $1,500 for an emergency fund by next December' = a plan. Specific + deadline + visible. That's how goals turn into reality."
            ),
            PracticeScenario(
                setup: "The first financial goal almost everyone should hit is…",
                choices: ["Investing in stocks", "$1,000 starter emergency fund", "Paying off credit cards"],
                correctIndex: 1,
                feedback: "$1k emergency fund first — it stops minor surprises from becoming credit card debt. THEN tackle debt. THEN build to 3-6 months expenses. Sequence matters."
            ),
            PracticeScenario(
                setup: "Tracking your progress weekly is…",
                choices: ["Obsessive", "How you stay on goals when motivation fades", "Pointless"],
                correctIndex: 1,
                feedback: "Motivation always dies. Tracking = the system that runs without it. Even 30 seconds checking your savings number once a week keeps the goal alive."
            ),
        ],
        "mm_06": [
            PracticeScenario(
                setup: "The most overrated financial decision for young adults is…",
                choices: ["Picking the perfect investment", "Buying a new car", "Anything related to taxes"],
                correctIndex: 1,
                feedback: "New cars depreciate ~20% the first year. Buying used = save tens of thousands over a lifetime. Cars are tools, not assets. Most car spending is identity, not need."
            ),
            PracticeScenario(
                setup: "The most underrated financial habit is…",
                choices: ["Day trading", "Automating savings and never touching it", "Following finance influencers"],
                correctIndex: 1,
                feedback: "Automation > willpower, every time. Pay yourself first via auto-transfer, then forget about it. After 5 years you'll be shocked at the result."
            ),
            PracticeScenario(
                setup: "Most people who struggle with money struggle because…",
                choices: ["Don't earn enough", "Spend slightly more than they earn, every month", "Don't invest"],
                correctIndex: 1,
                feedback: "Income matters but the gap between earning and spending matters more. Someone earning $80k spending $82k is broke. Earning $40k saving $5k is winning."
            ),
        ],
        "mm_10": [
            PracticeScenario(
                setup: "A creator with 2M followers says a coin will '100x by summer' — and their bio has a referral link to the exchange. What are you actually watching?",
                choices: ["A hot tip from someone successful", "Marketing — they get paid when you sign up, whether or not the coin moves", "Insider information"],
                correctIndex: 1,
                feedback: "Follow the incentive: a referral link pays them for YOUR deposit, not for being right. A prediction plus a payout link is an ad wearing advice's clothes."
            ),
            PracticeScenario(
                setup: "You want to verify a tax rule you saw in a video. The most reliable source is…",
                choices: ["The video's comment section", "IRS.gov — the primary source", "A second video by a bigger creator"],
                correctIndex: 1,
                feedback: "Always trace advice to a primary source — for taxes, that's IRS.gov. A bigger following doesn't mean better facts; it means better marketing."
            ),
            PracticeScenario(
                setup: "Before trusting an online 'financial advisor,' the 60-second credibility check is…",
                choices: ["Count their followers", "Look for real credentials (CFP, CPA) and check FINRA BrokerCheck", "See if their lifestyle looks rich"],
                correctIndex: 1,
                feedback: "Credentials are verifiable; vibes aren't. CFPs at cfp.net, advisors at brokercheck.finra.org. Rented Lamborghinis don't show up in either database."
            ),
        ],
        "mm_07": [
            PracticeScenario(
                setup: "The 24-hour rule for purchases over $50 saves money because…",
                choices: ["Prices drop overnight", "Most 'urgent' wants fade within a day", "Companies email coupons"],
                correctIndex: 1,
                feedback: "Anticipation triggers dopamine. Once the urge passes (often within hours), the desire to buy fades. The 24-hour rule kills the majority of impulse buys."
            ),
            PracticeScenario(
                setup: "If you can't decide between two options, the smart move is to…",
                choices: ["Buy both", "Don't buy either — uncertainty is a 'no'", "Get the more expensive one"],
                correctIndex: 1,
                feedback: "'Hell yes or no' applies to spending too. If you're not excited, you're not going to use it enough to justify the cost. Default to no when uncertain."
            ),
            PracticeScenario(
                setup: "The hardest spending category to track is usually…",
                choices: ["Rent", "Small daily purchases — coffee, snacks, apps", "Insurance"],
                correctIndex: 1,
                feedback: "Big bills get attention. The 'small stuff' is where leaks happen — $7/day in random purchases = $2,555/year you didn't budget for."
            ),
        ],
    ]

    /// Generic 3-scenario fallback for any lesson we haven't custom-written.
    private static let genericFallback: [PracticeScenario] = [
        PracticeScenario(
            setup: "You just learned something new about money. The most effective next move is…",
            choices: ["Wait until you have more money to apply it", "Do one small thing this week using what you learned", "Tell yourself you'll act on it later"],
            correctIndex: 1,
            feedback: "Knowledge without action is trivia. Even tiny applied steps beat perfect-but-delayed plans."
        ),
        PracticeScenario(
            setup: "A new financial habit takes about ___ to feel natural.",
            choices: ["1 day", "21-66 days", "1 year"],
            correctIndex: 1,
            feedback: "Most habits feel automatic by day 30-60 of consistent practice. The hardest part is the first month."
        ),
        PracticeScenario(
            setup: "The biggest predictor of financial success is…",
            choices: ["Starting income", "Consistent small actions over time", "Inheriting money"],
            correctIndex: 1,
            feedback: "Consistency beats intensity. Small habits compound — that's true for both money and the skills that grow it."
        ),
    ]
}

// MARK: - Quick Practice View

struct QuickPracticeView: View {
    var lessonID: String = ""
    var accentColor: Color = EcilyDesign.Colors.gold
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var currentIndex = 0
    @State private var selectedChoice: Int?
    @State private var revealed = false
    @State private var correctCount = 0
    @State private var finished = false
    @State private var slideIn = true
    /// Per-question correctness, indexed by scenario position. nil = not yet answered.
    @State private var perQuestionCorrect: [Bool?] = []

    private var scenarios: [PracticeScenario] { QuickPracticeBank.scenarios(for: lessonID) }
    private var scenario: PracticeScenario { scenarios[currentIndex] }
    private var progress: Double { Double(currentIndex + (revealed ? 1 : 0)) / Double(scenarios.count) }

    // Adaptive surfaces — follows the BudgetCityGames pattern (tp/ts + adaptive fills).
    private var isDark: Bool      { colorScheme == .dark }
    private var tp: Color         { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var ts: Color         { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }
    private var surfaceFill: Color { isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04) }
    private var trackFill: Color   { isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.08) }

    var body: some View {
        ZStack {
            (isDark ? Color(hex: "#0A0A0F") : EcilyDesign.Colors.lightBase).ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar
                HStack(spacing: 14) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(EcilyDesign.Fonts.sans(14, weight: .bold))
                            .foregroundColor(tp.opacity(0.6))
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06)))
                    }
                    .accessibilityLabel("Close practice")

                    // Progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(trackFill)
                            Capsule()
                                .fill(accentColor)
                                .frame(width: max(8, geo.size.width * progress))
                                .animation(EcilyMotion.transition, value: progress)
                        }
                    }
                    .frame(height: 8)
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)

                if finished {
                    finishedView
                } else {
                    scenarioView
                        .id(currentIndex)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(x: 24)),
                            removal:   .opacity.combined(with: .offset(x: -24))
                        ))
                }

                Spacer(minLength: 0)
            }
            .animation(EcilyMotion.flow, value: currentIndex)
            .animation(EcilyMotion.flow, value: finished)
        }
    }

    // MARK: Scenario

    private var scenarioView: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 10) {
                Text("SCENARIO \(currentIndex + 1) OF \(scenarios.count)")
                    .font(EcilyDesign.Typography.caption(.black))
                    .foregroundColor(accentColor)
                    .tracking(2.4)
                Text(scenario.setup)
                    .font(EcilyDesign.Fonts.display(21, weight: .bold))
                    .foregroundColor(tp)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 24)
            .padding(.top, 32)

            VStack(spacing: 12) {
                ForEach(0..<scenario.choices.count, id: \.self) { idx in
                    choiceButton(idx)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            if revealed {
                feedbackCard
                    .padding(.horizontal, 20)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .offset(y: 12)).combined(with: .scale(scale: 0.96)),
                        removal: .opacity
                    ))
            }

            Spacer(minLength: 0)

            if revealed {
                Button { advance() } label: {
                    Text(currentIndex == scenarios.count - 1 ? "See My Score" : "Next Scenario →")
                        .font(EcilyDesign.Fonts.display(17, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(accentColor)
                                .shadow(color: accentColor.opacity(0.4), radius: 14, y: 5)
                        )
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
                .transition(.opacity.combined(with: .offset(y: 16)))
            } else {
                // Submit button — locks in answer, prevents accidental taps from auto-revealing
                Button { submitChoice() } label: {
                    Text("Submit Answer")
                        .font(EcilyDesign.Fonts.display(17, weight: .bold))
                        .foregroundColor(selectedChoice == nil ? ts : .black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(selectedChoice == nil
                                      ? (isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                                      : accentColor)
                                .shadow(color: selectedChoice == nil ? .clear : accentColor.opacity(0.4),
                                        radius: 14, y: 5)
                        )
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(selectedChoice == nil)
                .animation(EcilyMotion.toggle, value: selectedChoice)
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
                .transition(.opacity)
            }
        }
        .animation(EcilyMotion.flow, value: revealed)
    }

    private func choiceButton(_ idx: Int) -> some View {
        let isSelected = selectedChoice == idx
        let isCorrect = idx == scenario.correctIndex
        let showResult = revealed
        let bg: Color = {
            if showResult && isCorrect {
                return isDark ? Color(hex: "#1E4F38") : EcilyDesign.Colors.success.opacity(0.16)
            }
            if showResult && isSelected && !isCorrect {
                return isDark ? Color(hex: "#522020") : EcilyDesign.Colors.error.opacity(0.14)
            }
            if isSelected { return accentColor.opacity(0.18) }
            return surfaceFill
        }()
        let border: Color = {
            if showResult && isCorrect { return EcilyDesign.Colors.success }
            if showResult && isSelected && !isCorrect { return EcilyDesign.Colors.error }
            if isSelected { return accentColor.opacity(0.6) }
            return EcilyDesign.Colors.adaptiveBorder(colorScheme)
        }()

        return Button {
            guard !revealed else { return }
            Haptics.tap()
            selectedChoice = idx
        } label: {
            HStack(spacing: 12) {
                Text(scenario.choices[idx])
                    .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                    .foregroundColor(tp)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if showResult {
                    if isCorrect {
                        Image(systemName: "checkmark.circle.fill")
                            .font(EcilyDesign.Fonts.sans(18, weight: .bold))
                            .foregroundColor(EcilyDesign.Colors.success)
                            .transition(.scale.combined(with: .opacity))
                    } else if isSelected {
                        Image(systemName: "xmark.circle.fill")
                            .font(EcilyDesign.Fonts.sans(18, weight: .bold))
                            .foregroundColor(EcilyDesign.Colors.error)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(bg)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(border, lineWidth: 1.5)
                    )
            )
            .scaleEffect(isSelected && !showResult ? 1.02 : 1.0)
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(revealed)
        .animation(EcilyMotion.toggle, value: selectedChoice)
        .animation(EcilyMotion.slam, value: revealed)
    }

    /// Locks in the user's choice and reveals feedback. Triggered by submit button.
    private func submitChoice() {
        guard let choice = selectedChoice, !revealed else { return }
        let isCorrect = choice == scenario.correctIndex
        if isCorrect { correctCount += 1 }
        // Resize per-question array if needed, then record this question's result.
        while perQuestionCorrect.count < scenarios.count {
            perQuestionCorrect.append(nil)
        }
        if currentIndex < perQuestionCorrect.count {
            perQuestionCorrect[currentIndex] = isCorrect
        }
        withAnimation(EcilyMotion.transition) {
            revealed = true
        }
        if isCorrect { Haptics.success() } else { Haptics.warning() }
    }

    private var feedbackCard: some View {
        let isCorrect = selectedChoice == scenario.correctIndex
        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: isCorrect ? "checkmark.seal.fill" : "lightbulb.fill")
                .font(EcilyDesign.Fonts.sans(18, weight: .bold))
                .foregroundColor(isCorrect ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 6) {
                Text(isCorrect ? "EXACTLY" : "HERE'S THE THING")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .foregroundColor(isCorrect ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning)
                    .tracking(1.8)
                Text(scenario.feedback)
                    .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                    .foregroundColor(tp.opacity(0.92))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(surfaceFill)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            (isCorrect ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning).opacity(0.3),
                            lineWidth: 1
                        )
                )
        )
    }

    // MARK: Finished

    private var finishedView: some View {
        let scoreStr = "\(correctCount) / \(scenarios.count)"
        let pct = Double(correctCount) / Double(scenarios.count)
        let allRight = correctCount == scenarios.count
        return VStack(spacing: 24) {
            Spacer()
            ZStack {
                Circle()
                    .fill(accentColor.opacity(0.18))
                    .frame(width: 130, height: 130)
                Image(systemName: allRight ? "trophy.fill" : "checkmark.seal.fill")
                    .font(EcilyDesign.Fonts.sans(52, weight: .black))
                    .foregroundColor(accentColor)
            }
            VStack(spacing: 8) {
                Text(allRight ? "Perfect!" : "Practice Complete")
                    .font(EcilyDesign.Typography.title(.black))
                    .foregroundColor(tp)
                Text("You got \(scoreStr) right")
                    .font(EcilyDesign.Typography.body(.semibold))
                    .foregroundColor(ts)
            }

            // Score bar — shows which specific questions were right vs wrong (not count-based)
            HStack(spacing: 6) {
                ForEach(0..<scenarios.count, id: \.self) { idx in
                    let result = idx < perQuestionCorrect.count ? perQuestionCorrect[idx] : nil
                    RoundedRectangle(cornerRadius: 6)
                        .fill(result == true ? EcilyDesign.Colors.success
                              : result == false ? EcilyDesign.Colors.error
                              : trackFill)
                        .frame(height: 8)
                }
            }
            .padding(.horizontal, 60)

            Text(allRight
                 ? "You nailed every scenario. This stuff is sticking."
                 : pct >= 0.66
                    ? "Solid practice. The misses are where the real learning happens."
                    : "Don't sweat the score — scrolling back through is how it locks in.")
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(ts)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()

            Button { dismiss() } label: {
                Text("Done")
                    .font(EcilyDesign.Fonts.display(17, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(accentColor)
                            .shadow(color: accentColor.opacity(0.4), radius: 14, y: 5)
                    )
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .onAppear {
            Haptics.success()
        }
    }

    // MARK: Advance

    private func advance() {
        Haptics.tap()
        if currentIndex == scenarios.count - 1 {
            withAnimation(EcilyMotion.cinematic) {
                finished = true
            }
        } else {
            withAnimation(EcilyMotion.flow) {
                currentIndex += 1
                selectedChoice = nil
                revealed = false
            }
        }
    }
}
