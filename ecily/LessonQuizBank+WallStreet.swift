//  LessonQuizBank+WallStreet.swift
//  ecily
//
//  Quiz questions for Wall Street. Split out of LessonQuizBank.swift
//  (one file per world; main file keeps the lookup + registry).

import Foundation

extension LessonQuizBank {

    // MARK: - Wall Street

    static let ws01: [QuizQuestion] = [
        QuizQuestion(id: "ws_01_q1", question: "What do you actually own when you buy a stock?",
            options: ["A loan you made to the company", "A tiny ownership share of the company", "A promise of guaranteed future profits", "A right to a job at the company"],
            correctIndex: 1,
            explanation: "A stock is ownership. Buy one share of Apple and you own a tiny fraction of Apple. You share its assets, its earnings, and its future. If Apple grows, your piece is worth more.",
            difficulty: .easy,
            optionExplanations: [
                "Lending is what bonds do, and that makes you a creditor. A stock makes you an owner instead, tiny but real.",
                "Right. A share is a slice of the actual company: its assets, its earnings, its future. The company grows, your slice grows with it.",
                "No guarantee comes with a share. Profits may show up as growth or dividends, or not at all. Owning means sharing the risk too.",
                "Owning shares gets you zero job rights. Shareholders and employees are different roles. You own a piece, you don't work there."
            ]),
        QuizQuestion(id: "ws_01_q2", question: "The S&P 500 has averaged about what annual return since 1957?",
            options: ["3%", "7-10%", "15-20%", "25%"],
            correctIndex: 1,
            explanation: "The S&P 500's long-run average is roughly 10% nominal, about 7% after inflation. This is why long-term stock investing beats savings accounts, bonds, and most alternatives.",
            difficulty: .medium,
            optionExplanations: [
                "3% is closer to what bonds or a good savings account pay. Stocks have rewarded the extra risk with roughly triple that over the long run.",
                "Right. About 10% nominal, roughly 7% after inflation, averaged across decades. That average includes crashes, and patience is the price of the return.",
                "15 to 20% a year sustained would make everyone a billionaire on autopilot. Individual great years hit that. The long-run average is 7 to 10%.",
                "25% a year is hedge-fund-legend territory, not a market average. Even the best investors in history averaged around 20%. The index does 7 to 10%."
            ]),
        QuizQuestion(id: "ws_01_q3", question: "What's the difference between a stock's price and its intrinsic value?",
            options: ["They are always exactly equal", "Price is today's mood, value is real worth", "Intrinsic value is set by the government", "Price always sits above intrinsic value"],
            correctIndex: 1,
            explanation: "Price is market sentiment, what buyers and sellers agree on today. Intrinsic value is what the business is fundamentally worth based on earnings, assets, and growth. Great investors buy when price sits below value.",
            difficulty: .hard,
            optionExplanations: [
                "If they were always equal, bargains and bubbles couldn't exist. The gap between price and value is where all of investing happens.",
                "Right. Price is today's mood, intrinsic value is the business's actual worth. Buying when price sits below value is the core of value investing.",
                "No one sets intrinsic value, not the government, not the exchange. It's an estimate built from earnings, assets, and growth prospects.",
                "Markets overshoot in both directions. Panics drag prices below value, manias push them above. Neither side is permanent."
            ]),
    ]

    static let ws02: [QuizQuestion] = [
        QuizQuestion(id: "ws_02_q1", question: "What primarily determines a stock's price in the market?",
            options: ["The government sets prices each night", "Supply and demand, buyers versus sellers", "The company simply picks its own price", "The price stays frozen after the IPO"],
            correctIndex: 1,
            explanation: "Stock prices are set by supply and demand in real time. Good news means more buyers and the price rises. Bad news means more sellers and the price falls. The market is a continuous auction.",
            difficulty: .easy,
            optionExplanations: [
                "No government sets stock prices, or markets would have nothing to do. Prices come from the live auction between buyers and sellers.",
                "Right. More eager buyers than sellers pushes price up, and the reverse pushes it down. The market is a nonstop auction, repricing every second.",
                "Companies set their IPO price once. After that the market owns the number. Apple can't decree its own share price.",
                "Prices move every trading second after the IPO, and that's the whole spectacle. A frozen price would mean no one was trading at all."
            ]),
        QuizQuestion(id: "ws_02_q2", question: "It's 7 PM and you place a market order to buy a stock. What actually happens?",
            options: ["It fills instantly at the price you saw", "It waits for the open and may fill higher or lower", "It gets cancelled automatically at midnight", "It routes to overseas markets and fills at that same price"],
            correctIndex: 1,
            explanation: "US markets trade 9:30 AM to 4:00 PM ET. An overnight market order fills at the next open, where news can gap the price away from what you saw. After-hours trading exists but is thin. That's one reason limit orders beat market orders outside market hours.",
            difficulty: .medium,
            optionExplanations: [
                "Markets are closed at 7 PM, so nothing fills instantly. Your order sits in line for the 9:30 AM open, whatever price that brings.",
                "Right. It queues for the open, and overnight news can gap the price far from what you saw. That's why limit orders beat market orders after hours.",
                "Orders don't expire at midnight. An open market order waits for the bell. The risk isn't cancellation, it's filling at a surprise price.",
                "Your US stock order doesn't tour foreign exchanges. It waits for the US open, and the open price owes nothing to last night's quote."
            ]),
        QuizQuestion(id: "ws_02_q3", question: "A company reports earnings that beat expectations by 20%, but the stock drops 5%. What likely happened?",
            options: ["The reported earnings were probably faked somewhere", "The good news was priced in and hopes were higher", "The market simply made a pricing error", "The company must have broken some law"],
            correctIndex: 1,
            explanation: "Markets are forward-looking. If everyone already expected great earnings, the price already reflected that. When even great news disappoints versus expectations, stocks fall. People call it buy the rumor, sell the news.",
            difficulty: .hard,
            optionExplanations: [
                "Fake earnings is the rare, dramatic explanation. The boring, common one is that everyone expected great numbers, so great numbers changed nothing.",
                "Right. Markets price the future, so known good news is already in the price. Beating estimates by less than the whisper number still disappoints.",
                "The market isn't making an error, it's recalibrating expectations. The price reflected hope, and the report told it exactly how much was justified.",
                "Nothing illegal needed, this happens constantly. Buy the rumor, sell the news is normal market behavior, not a crime scene."
            ]),
    ]

    static let ws03: [QuizQuestion] = [
        QuizQuestion(id: "ws_03_q1", question: "An index fund tracks a market index. What does the S&P 500 index represent?",
            options: ["500 companies picked at random", "500 of the largest US companies by size", "500 US tech companies and nothing else", "The 500 cheapest US stocks by price"],
            correctIndex: 1,
            explanation: "The S&P 500 includes 500 of the largest US publicly traded companies, such as Apple, Microsoft, Amazon, and 497 others. One index fund buys you a tiny piece of all of them.",
            difficulty: .easy,
            optionExplanations: [
                "Nothing random about it. A committee selects large, profitable US companies. It's a curated list of giants, not a lottery.",
                "Right. 500 of the largest US companies across every industry. One fund, one purchase, and you own a sliver of all of them.",
                "Tech is the biggest slice but far from the whole pie. Healthcare, banks, energy, and retail are all in there. Tech-only is more the Nasdaq-100.",
                "Cheapest isn't a criterion at all. If anything it's the opposite: these are America's most valuable companies by size."
            ]),
        QuizQuestion(id: "ws_03_q2", question: "Over 15 years, roughly what % of actively managed funds fail to beat an S&P 500 index fund?",
            options: ["About 20%", "About 50%", "About 75%", "About 92%"],
            correctIndex: 3,
            explanation: "Per SPIVA research, about 92% of active funds underperform the S&P 500 over 15 years after fees. Index funds win because of lower costs and because it's extremely hard to consistently beat the market.",
            difficulty: .medium,
            optionExplanations: [
                "Flip it. 20% is closer to the share that occasionally wins over short stretches. Give it 15 years and the failure rate climbs past 90%.",
                "A coin flip would be 50%, but active managers do worse than chance after fees over time. The 15-year number is about 92%.",
                "75% is the right direction but still too kind. Stretch the window to 15 years and roughly 92% of active funds trail the index.",
                "Right. About 92% lose to the index over 15 years, per SPIVA. The pros' fees and trading costs eat whatever edge they have. That's the case for indexing."
            ]),
        QuizQuestion(id: "ws_03_q3", question: "Vanguard's VFIAX charges 0.04% annual expense ratio. An active fund charges 1%. On $10,000 over 30 years at 7% growth, roughly how much more do you keep with VFIAX?",
            options: ["About $100", "About $1,000", "About $20,000", "About $50,000"],
            correctIndex: 2,
            explanation: "A 1% fee drag on $10k over 30 years costs roughly $20,000 or more in lost compounding. The 0.04% versus 1% difference sounds small but compounds to a massive gap. Expense ratios matter enormously long-term.",
            difficulty: .hard,
            optionExplanations: [
                "$100 is roughly the fee difference in year one. Fees don't just add up, they compound against you for 30 years.",
                "$1,000 still treats fees as a flat charge. The real damage is compounding: every fee dollar also forfeits its future growth.",
                "Right. About $20,000 lost to a tiny 1% fee on $10k over 30 years. Fees cut your compounding rate, and compounding never forgets.",
                "$50,000 overshoots. The whole portfolio only grows to about $76k fee-free. The right answer is still shocking enough: roughly $20,000."
            ]),
    ]

    static let ws04: [QuizQuestion] = [
        QuizQuestion(id: "ws_04_q1", question: "You invest $500 at 8% and never add another cent. About how long until it doubles to $1,000?",
            options: ["About 4 years", "About 9 years", "About 16 years", "About 25 years"],
            correctIndex: 1,
            explanation: "Rule of 72: divide 72 by the return rate to estimate doubling time. 72 ÷ 8 is about 9 years. At 10% it's about 7 years, and in a 1% savings account it's 72 years. The fastest mental math in investing.",
            difficulty: .easy,
            optionExplanations: [
                "Four years would need an 18% return, nearly double the market's best long-run averages. At 8%, use the Rule of 72: 72 ÷ 8 = 9.",
                "Right. Rule of 72: 72 ÷ 8 is about 9 years to double. The fastest mental math in investing, and it works at any rate.",
                "16 years at 8% gets you well past $1,500, more than one double. The Rule of 72 says one doubling needs only 72 ÷ 8, about 9 years.",
                "25 years at 8% would turn $500 into about $3,400, way past doubling. 72 ÷ 8 = 9 years for the first double."
            ]),
        QuizQuestion(id: "ws_04_q2", question: "$100/month invested at 7% from age 18 to 65 vs starting at 30. How much more does starting at 18 produce?",
            options: ["About $60,000 more", "About $120,000 more", "About $260,000 more", "Identical, same total invested"],
            correctIndex: 2,
            explanation: "Starting at 18 grows to roughly $440,000, and starting at 30 reaches about $180,000. That's about $260,000 more just from starting 12 years earlier, even though you invest the same amount per month. Time is the most powerful variable.",
            difficulty: .medium,
            optionExplanations: [
                "If returns merely added up, the gap would be small like this. But compounding multiplies, and those 12 early years are worth about $260,000.",
                "$120,000 is still thinking linearly. The 12 extra years don't add growth, they multiply it. The real gap is about $260,000.",
                "Right. Roughly $440k versus $180k. The 18-year-old's extra $14,400 of contributions buys about $260,000 of outcome. Early dollars are the heavyweights.",
                "Same monthly amount, wildly different totals, that's the point. Each dollar invested at 18 compounds for up to 47 years, at 30 only 35. Time does the work."
            ]),
        QuizQuestion(id: "ws_04_q3", question: "What's the difference between simple interest and compound interest?",
            options: ["Simple interest grows faster as time passes", "Compound earns on your past returns too", "They are identical over long periods", "Compound interest only exists at banks"],
            correctIndex: 1,
            explanation: "Simple interest is $1,000 times 7% = $70 a year, always on the original $1,000. Compound is $70 in year one, then 7% of $1,070 = $74.90 in year two, and so on. The difference explodes over decades.",
            difficulty: .hard,
            optionExplanations: [
                "Backwards. Simple interest is the slow lane. It pays only on the original principal forever, while compound interest snowballs.",
                "Right. Compound interest pays you on your principal and your past interest. Year by year the base grows, and growth on growth goes exponential.",
                "They start nearly identical and then diverge massively. Long periods are exactly where compounding runs away from simple interest.",
                "Compounding isn't a bank product, it's math. Any reinvested return compounds: stocks, index funds, retirement accounts, even reinvested dividends."
            ]),
    ]

    static let ws05: [QuizQuestion] = [
        QuizQuestion(id: "ws_05_q1", question: "What's the key tax advantage of a Roth IRA?",
            options: ["Your contributions are fully tax-deductible right now", "Your growth and withdrawals come out tax-free", "You skip tax on both ends, in and out", "The government matches what you put in"],
            correctIndex: 1,
            explanation: "With a Roth IRA you contribute after-tax money, it grows tax-free, and qualified withdrawals in retirement are tax-free. The government never taxes those gains again. That's the superpower.",
            difficulty: .easy,
            optionExplanations: [
                "That's the traditional IRA's perk: deduct now, pay taxes later. Roth flips it. You pay tax now and never again.",
                "Right. After-tax money goes in, then decades of growth come out completely tax-free in retirement. The IRS never touches those gains again.",
                "Too good to be true, no account skips taxes entirely. Roth contributions are taxed now. It's the growth and withdrawals that go free.",
                "No government match exists. You're thinking of an employer 401k match. The Roth's gift is tax-free growth, not free deposits."
            ]),
        QuizQuestion(id: "ws_05_q2", question: "Which statement about Roth IRA contribution limits is true?",
            options: ["No limit at all, put in as much as you want", "Yearly cap, and never more than what you earn", "The cap is over $20,000, just like a 401k", "Only people over age 21 are allowed in"],
            correctIndex: 1,
            explanation: "The IRS caps IRA contributions each year, recently around $7,000 to $7,500, adjusted for inflation. Check IRS.gov for this year's number. And your contribution can never exceed your earned income. Earn $3,000 from a summer job and $3,000 is your personal max.",
            difficulty: .medium,
            optionExplanations: [
                "Unlimited contributions would make the Roth a billionaire's tax dodge, which is exactly why the IRS caps it every year.",
                "Right. There's an annual cap, recently around $7,000 to $7,500, and earned income is a second ceiling. Earn $3,000, contribute at most $3,000.",
                "The $20,000 plus limit belongs to the 401k. IRAs run on a much smaller annual cap, recently around $7,000.",
                "No age-21 rule. Any age works with earned income. A 15-year-old with a W-2 job can fund a custodial Roth IRA."
            ]),
        QuizQuestion(id: "ws_05_q3", question: "You contribute $7,000/year to a Roth IRA from age 18 to 28 (10 years = $70k invested), then stop. Your friend starts at 28 and contributes $7,000/year until 65. Who likely has more at 65?",
            options: ["Your friend, they invested far more total", "You, the early compounding years win", "They end up roughly equal", "It depends on the market"],
            correctIndex: 1,
            explanation: "This is the power of compound interest. At about a 10% average return, your early $70k grows to roughly $3.8M by 65, while your friend's $259k invested over 37 years reaches roughly $2.3M. At lower returns the gap narrows, but starting a decade earlier is an enormous head start.",
            difficulty: .hard,
            optionExplanations: [
                "More money in, yes, $259k versus your $70k. But your dollars each compound for up to 47 years, and that head start outruns 27 extra years of deposits.",
                "Right. Your early $70k can outgrow their $259k because compounding rewards time more than amount. The first decade of investing is the most valuable one you'll ever get.",
                "Not even close to equal at higher returns. The early starter can finish a million plus ahead. Similar contributions don't mean equal outcomes, timing is a multiplier.",
                "Returns affect the size of the gap, not its direction. At typical long-run returns the early starter wins clearly. Only at very low returns does the race tighten."
            ]),
    ]

    static let ws06: [QuizQuestion] = [
        QuizQuestion(id: "ws_06_q1", question: "What is an employer 401k match?",
            options: ["Your employer picks the stocks for you", "Your employer adds free money when you save", "A bonus you only collect once you retire", "A loan repaid from your future paychecks"],
            correctIndex: 1,
            explanation: "An employer match is free money. If your employer matches 3% and you contribute 3%, they add another 3% for free. That's an instant 100% return on that portion. Never leave the match unclaimed.",
            difficulty: .easy,
            optionExplanations: [
                "They're not picking stocks for you, you still choose the investments. The match is simpler: contribute, and they add money on top.",
                "Right. Free money, conditional only on you contributing. Match 3% and contribute 3%, and you've doubled that slice of savings instantly.",
                "Not a retirement-day bonus. The match lands in your account with every paycheck and starts compounding immediately.",
                "Nothing to repay, a match is compensation, not a loan. The only catch is vesting: leave too early and unvested match money stays behind."
            ]),
        QuizQuestion(id: "ws_06_q2", question: "Traditional 401k vs Roth 401k: what's the key difference?",
            options: ["Traditional lets you contribute a lot more each year", "Traditional taxes you later, Roth taxes you now", "Roth 401k has no contribution limit", "They are basically the same product"],
            correctIndex: 1,
            explanation: "A traditional 401k reduces your taxable income now, which helps if you're in a high bracket. A Roth 401k is post-tax now but tax-free in retirement. Young people in low brackets often benefit more from Roth.",
            difficulty: .medium,
            optionExplanations: [
                "Limits are identical, both share the same annual 401k cap. The difference is purely when the tax bill arrives.",
                "Right. Traditional defers the tax (break now, bill later), Roth prepays it (bill now, tax-free later). Young, low-bracket earners often come out ahead with Roth.",
                "Roth 401k follows the same contribution limit as traditional. Don't confuse it with the Roth IRA's separate, smaller cap either.",
                "Identical until tax day, then completely different. One was taxed going in, the other gets taxed coming out. Decades of growth ride on that difference."
            ]),
        QuizQuestion(id: "ws_06_q3", question: "Your salary is $60k and your employer matches 50% of your 401k contributions up to 6% of salary. What's the maximum FREE money from your employer per year?",
            options: ["$1,800", "$3,600", "$3,000", "$1,380"],
            correctIndex: 0,
            explanation: "6% of $60k is $3,600 from you. The employer matches 50% of that, which is $1,800 free. To get the full match you contribute $3,600. The $1,800 employer contribution is a guaranteed 50% instant return.",
            difficulty: .hard,
            optionExplanations: [
                "Right. You put in 6% of $60k ($3,600), and the employer adds 50% of that: $1,800. A guaranteed 50% return just for participating.",
                "$3,600 is your contribution, the full 6%. The employer matches half of it: $1,800 in free money.",
                "$3,000 is 5% of salary, not a number in this formula. The match is 50% of $3,600, which is $1,800.",
                "$1,380 looks like a tax-style calculation, but no, it's simpler: half of your $3,600 contribution is $1,800."
            ]),
    ]

    static let ws07: [QuizQuestion] = [
        QuizQuestion(id: "ws_07_q1", question: "What's a key practical difference between an ETF and a mutual fund?",
            options: ["ETFs can only hold technology stocks", "ETFs trade all day, mutual funds once at close", "Mutual funds are always the cheaper option", "ETFs require a flat $10,000 minimum to buy in"],
            correctIndex: 1,
            explanation: "ETFs trade intraday on exchanges, so you can buy or sell any time markets are open, just like a stock. Mutual funds price once at end of day. For long-term investors, this difference usually doesn't matter much.",
            difficulty: .easy,
            optionExplanations: [
                "ETFs hold anything an index or manager defines: bonds, energy, the whole market. Tech-only is one flavor, not the definition.",
                "Right. ETFs trade live all day like stocks, mutual funds settle once at the close. For buy-and-hold investors, the difference rarely matters.",
                "Sometimes, but not reliably. Plenty of index mutual funds are dirt cheap and plenty of ETFs aren't. Compare expense ratios, not categories.",
                "No five-figure gatekeeping. One share, or a fraction of one, gets you in. Minimums are actually more common on mutual funds."
            ]),
        QuizQuestion(id: "ws_07_q2", question: "SPY (S&P 500 ETF) has a 0.0945% expense ratio. An active mutual fund has 0.80%. On $50,000 over 20 years at 7%, roughly how much is lost to fees in the active fund?",
            options: ["About $1,000", "About $7,000", "About $24,000", "About $5,000"],
            correctIndex: 2,
            explanation: "The trap answer is $7,000 (0.7% times $50k times 20 years), and that ignores compounding, which is the whole point. Fees cut your growth rate: $50k at about 6.91% net grows to about $190k, at 6.20% net only about $166k. The gap is roughly $24,000, more than triple the naive estimate. Tiny percentages, huge compounded cost.",
            difficulty: .medium,
            optionExplanations: [
                "$1,000 wouldn't even cover the fee difference's first few years on $50k. Compounded over 20, the drag reaches about $24,000.",
                "$7,000 is the trap: 0.7% times $50k times 20 years, calculated flat. But fees compound, and each fee dollar also loses all its future growth. Real cost: about $24,000.",
                "Right. About $24,000, more than triple the naive flat estimate. Fees don't subtract from your money, they subtract from your growth rate.",
                "$5,000 still treats the fee as a simple subtraction. The compounding math lands near $24,000. Small percentages, decades, big number."
            ]),
        QuizQuestion(id: "ws_07_q3", question: "What is a 'load fee' on a mutual fund?",
            options: ["A surcharge for large purchases only", "A sales commission charged to buy or sell", "A penalty for withdrawing your money early", "A tax the fund charges on dividends"],
            correctIndex: 1,
            explanation: "Load fees are sales commissions. Front-end loads are charged when you buy, often 5% off the top. Back-end loads hit when you sell. No-load funds charge neither. Always choose no-load index funds when possible.",
            difficulty: .hard,
            optionExplanations: [
                "Loads hit purchases of every size, they're sales commissions, not big-spender surcharges. The cut comes out whether you invest $100 or $100,000.",
                "Right. It's a sales commission: front-end loads skim when you buy, back-end loads when you sell. No-load index funds skip both.",
                "Early-withdrawal penalties are a retirement-account concept. A load is charged for the transaction itself. It's how the fund pays its salespeople.",
                "Dividend taxes go to the IRS, loads go to whoever sold you the fund. Different pockets, both avoidable. Buy no-load funds."
            ]),
    ]

    static let ws08: [QuizQuestion] = [
        QuizQuestion(id: "ws_08_q1", question: "Dollar cost averaging means:",
            options: ["Pouring it all in at once when prices first dip", "Investing a fixed amount on a set schedule", "Tracking the average price of the dollar", "Waiting for the perfect time to invest"],
            correctIndex: 1,
            explanation: "Dollar cost averaging is investing the same amount, say $200 a month, on a schedule no matter what. When prices are low you buy more shares, when high you buy fewer. Over time this lowers your average cost per share.",
            difficulty: .easy,
            optionExplanations: [
                "Going all-in at the low assumes you can spot the low, and nobody reliably can. DCA is the opposite: fixed amount, fixed schedule, no predictions.",
                "Right. Same amount, every interval, regardless of price. Low prices buy you more shares, high prices fewer, and your average cost smooths out.",
                "Nothing to do with currency tracking. The dollar here is just your fixed contribution. It's a schedule for buying investments, not a forex strategy.",
                "Waiting for the perfect moment is market timing, the exact disease DCA cures. The point is investing on schedule precisely because timing fails."
            ]),
        QuizQuestion(id: "ws_08_q2", question: "Why do financial experts recommend DCA over trying to time the market?",
            options: ["DCA always beats putting it in as a lump sum", "Even pros fail at timing, and DCA removes the pressure", "DCA is required by law for every retirement account", "DCA earns you higher guaranteed returns"],
            correctIndex: 1,
            explanation: "Research shows even professional fund managers can't reliably time the market. Missing the 10 best market days per decade can cut returns nearly in half. DCA keeps you invested consistently.",
            difficulty: .medium,
            optionExplanations: [
                "It usually doesn't beat lump sum, actually, and that's not the argument. DCA wins on discipline and psychology, not raw returns.",
                "Right. Even professionals fail at timing, and missing just the 10 best days a decade can nearly halve returns. DCA keeps you invested without a crystal ball.",
                "No law requires DCA anywhere. It happens to be how 401k paycheck contributions work, but that's payroll convenience, not regulation.",
                "Nothing about DCA is guaranteed, it still rides the market. The promise is behavioral: no agonizing over entry points, no sitting in cash forever."
            ]),
        QuizQuestion(id: "ws_08_q3", question: "Lump sum investing vs DCA: historically, which strategy typically outperforms over long periods?",
            options: ["DCA wins almost every time", "Lump sum wins about two-thirds of the time", "They come out about equal", "DCA in bull markets, lump sum in bears"],
            correctIndex: 1,
            explanation: "Vanguard's research shows lump sum investing beats DCA about two-thirds of the time across historical periods, because more money is invested sooner and markets trend up over time. But DCA wins on risk-adjusted returns and psychological comfort for most investors.",
            difficulty: .hard,
            optionExplanations: [
                "DCA's edge is comfort, not performance. Historically it loses to lump sum most of the time. Always winning isn't true of any strategy.",
                "Right. About two-thirds of the time lump sum wins, per Vanguard, because money invested sooner compounds longer in a market that mostly rises.",
                "They can't be equal, they hold different amounts of stock at different times. Historically that difference favors lump sum roughly 2 times out of 3.",
                "A tidy theory, but markets aren't labeled bull or bear in advance, and the historical tally isn't conditional: lump sum wins about two-thirds overall."
            ]),
    ]

    static let ws09: [QuizQuestion] = [
        QuizQuestion(id: "ws_09_q1", question: "What is the fundamental relationship between risk and return in investing?",
            options: ["Lower risk reliably produces higher returns", "Higher potential returns ride on higher risk", "Risk and return have nothing to do with each other", "Government bonds are the highest-return bet"],
            correctIndex: 1,
            explanation: "Risk and return are directly linked, the core tradeoff in investing. Higher potential return means higher potential loss. Anyone promising high returns with zero risk is lying.",
            difficulty: .easy,
            optionExplanations: [
                "If low risk paid more, everyone would crowd in until it didn't. Markets price risk, and safety costs you return.",
                "Right. Higher potential return is compensation for accepting bigger possible losses. It's the core trade-off, and nobody pays you extra for taking no risk.",
                "They're tightly linked. That link is practically the first law of investing. Returns are the payment for bearing risk.",
                "Government bonds are nearly the lowest-returning major asset, and that's the price of their safety. The highest returns live where the risk does."
            ]),
        QuizQuestion(id: "ws_09_q2", question: "Why can a 17-year-old afford to take more investment risk than a 60-year-old?",
            options: ["Teens simply have more money to invest", "A teen has decades to recover, a 60-year-old does not", "Teens pay lower taxes on their investments", "No real difference, risk tolerance is just personality"],
            correctIndex: 1,
            explanation: "Time horizon is everything. A market crash hurts less when you have decades to recover. A 60-year-old who needs money in 5 years can't wait for a recovery. Time diversifies risk.",
            difficulty: .medium,
            optionExplanations: [
                "Most teens have less money, and it doesn't matter. The advantage is time: decades for compounding to repair any crash.",
                "Right. Time horizon is the whole story. A crash at 17 is a buying opportunity with 40 years of recovery ahead, a crash at 60 can wreck retirement plans.",
                "Tax rates don't depend on being a teen, and they're not the reason. The edge is having decades to ride out downturns.",
                "Personality matters, but it's not the only input. Time horizon is objective. Five years to recover versus forty changes the math for anyone."
            ]),
        QuizQuestion(id: "ws_09_q3", question: "Fund A returned 10% with stomach-churning swings. Fund B returned 9% with far smaller ones. Which was the better risk-adjusted investment?",
            options: ["Fund A, only the final return matters", "Fund B, almost the same return at far less risk", "Neither, you can't measure risk-adjusted returns", "Fund A, big swings mean bigger future returns"],
            correctIndex: 1,
            explanation: "This is what the Sharpe ratio measures: excess return per unit of volatility. Fund B delivered almost the same growth while risking much less, the mark of a better investment. Chasing raw returns while ignoring the risk taken is how portfolios blow up.",
            difficulty: .hard,
            optionExplanations: [
                "Final return ignores the ride, and the ride is where investors panic-sell and lock in losses. Return per unit of risk is the fairer scoreboard.",
                "Right. Nearly identical return for far less volatility is simply better investing. That's what the Sharpe ratio formalizes: excess return per unit of risk.",
                "It absolutely can be measured. The Sharpe ratio does exactly this, and it's standard across the industry.",
                "Volatility is not a promise of future returns, it's just risk you already endured. Paying more risk for the same return is a bad trade in any market."
            ]),
    ]

    static let ws10: [QuizQuestion] = [
        QuizQuestion(id: "ws_10_q1", question: "You want to start investing but you've never placed a trade in your life. What's the smartest zero-cost first step?",
            options: ["Start with $50 real, stakes teach you fast", "Paper trade until your strategy survives a few weeks", "Watch finance influencers until you feel fully ready", "Wait until you've saved enough to start big"],
            correctIndex: 1,
            explanation: "Paper trading gives you real market movements with zero real losses. Your early mistakes, and everyone makes them, cost nothing. Pros test every new strategy on paper first, and confidence from watching videos is not a strategy.",
            difficulty: .easy,
            optionExplanations: [
                "Stakes do sharpen attention, and they also fund expensive rookie mistakes. Get the mistakes out free first, real money comes after the strategy survives.",
                "Right. Paper trading is real markets, fake money. Every beginner blunder happens at a cost of exactly zero, and pros test new strategies this way too.",
                "Watching builds vocabulary, not skill, and influencer confidence is not your competence. You learn markets by making decisions, even simulated ones.",
                "Waiting to start big just delays the learning, and starting big with no experience is the most expensive way to learn. Practice costs nothing, start now on paper."
            ]),
        QuizQuestion(id: "ws_10_q2", question: "Most new investors beat the market in paper trading but underperform with real money. Why?",
            options: ["Paper trading runs on different prices", "Real money triggers fear and greed over logic", "Paper trading is rigged to make you feel confident", "Real money simply earns better returns"],
            correctIndex: 1,
            explanation: "Emotions are the investor's biggest enemy. Paper trading has no fear of losing real money. With real stakes, people panic-sell at bottoms and chase tops, the classic behavioral finance traps.",
            difficulty: .medium,
            optionExplanations: [
                "Paper platforms mirror real market prices, the data is the same. What's missing is the fear, and fear turns out to be the variable that matters.",
                "Right. Real losses trigger panic-selling at bottoms and greedy chasing at tops. The market didn't change, the stakes did. Emotions are the gap between paper and reality.",
                "Paper trading isn't rigged, it's the same market. The overconfidence comes from inside: it's easy to be disciplined when nothing hurts.",
                "Money doesn't earn more by being real, returns don't know who owns them. Real money typically earns less because emotions sabotage the strategy."
            ]),
        QuizQuestion(id: "ws_10_q3", question: "What does a diversified paper portfolio typically include?",
            options: ["A pile of stocks from the same one industry", "A mix of stocks across sectors, plus bonds", "Only the top five performing stocks", "Nothing but crypto, all in one place"],
            correctIndex: 1,
            explanation: "Diversification spreads risk. A smart portfolio holds different sectors like tech, healthcare, and consumer, plus different asset types like stocks and bonds, and different sizes from large-cap to small-cap. When one falls, others may hold steady.",
            difficulty: .hard,
            optionExplanations: [
                "Same-industry stocks rise and fall together. When the sector sneezes, the whole portfolio catches it. That's concentration wearing a costume.",
                "Right. Different sectors, different asset classes, different sizes. When one piece falls, others can hold the line. That's the entire job of diversification.",
                "Yesterday's top five is a momentum bet, not a portfolio. Winners rotate constantly, and chasing them is one of the oldest ways to underperform.",
                "All-crypto is the opposite of diversified: one asset class, maximum volatility, everything correlated. Fine as a tiny slice, fatal as the whole plan."
            ]),
    ]

    static let ws11: [QuizQuestion] = [
        QuizQuestion(id: "ws_11_q1", question: "When you buy a bond, what are you actually doing?",
            options: ["Buying part-ownership in a company", "Lending money in return for interest payments", "Betting on which way interest rates will move next", "Buying a type of insurance policy"],
            correctIndex: 1,
            explanation: "A bond is a loan from you. You lend $1,000, collect interest payments along the way, and get your $1,000 back at maturity. Stocks make you an owner, bonds make you a lender. Lenders take less risk and earn lower but steadier returns.",
            difficulty: .easy,
            optionExplanations: [
                "Ownership is the stock side of the street. A bond makes you the lender. You hand over money and collect interest, no ownership involved.",
                "Right. You're the bank: lend the money, collect interest, get the principal back at maturity. Less upside than stocks, far steadier ride.",
                "Rate speculation is a trading strategy, not the instrument itself. At its core a bond is just a loan with a schedule.",
                "Insurance pays when bad things happen, bonds pay on a calendar. The only resemblance is that both feel boring, which for bonds is the point."
            ]),
        QuizQuestion(id: "ws_11_q2", question: "Interest rates rise sharply. What happens to the price of bonds people already own?",
            options: ["They rise right along with the rates", "They fall, prices and rates move opposite ways", "Nothing changes, prices stay put", "The government refunds you the whole difference"],
            correctIndex: 1,
            explanation: "If new bonds pay 5% and your old bond pays 3%, nobody will buy yours at full price, so its price drops until its yield is competitive. This inverse relationship is the core mechanic of bond markets, and it's why bond funds lost money when rates spiked in 2022.",
            difficulty: .medium,
            optionExplanations: [
                "Intuitive but inverted. New bonds paying 5% make your old 3% bond look stale, so its price must drop to compete.",
                "Right. Rates and bond prices are a seesaw. When new bonds pay more, existing lower-rate bonds sell at a discount. It's why bond funds fell hard in 2022.",
                "Existing bonds can't ignore the new competition. Nobody pays full price for 3% when 5% is on the shelf. The market reprices them immediately.",
                "No refunds in bond markets, the government doesn't compensate holders when rates move. The adjustment happens in the bond's price, at your expense."
            ]),
        QuizQuestion(id: "ws_11_q3", question: "What does a bond's credit rating (AAA down to D) measure?",
            options: ["How many more years until the bond matures", "The risk the issuer fails to pay you back", "The interest rate the bond pays out", "How quickly the bond can be sold"],
            correctIndex: 1,
            explanation: "Rating agencies grade default risk. US Treasuries sit at the top, backed by the US government. High-yield, or junk, bonds pay more interest precisely because the issuer might not pay you back. Higher yield is compensation for risk, never free money.",
            difficulty: .hard,
            optionExplanations: [
                "Time to maturity is printed on the bond itself, no agency needed. Ratings answer a scarier question: will you get paid back at all?",
                "Right. Ratings grade default risk, AAA (safest) down to D (already defaulted). Junk bonds pay more interest precisely because repayment is less certain.",
                "The interest rate is set when the bond is issued. The rating helps determine it, but it measures something else: the odds the issuer pays you back.",
                "Ease of selling is liquidity, a real concern but a different measurement. Ratings are about the issuer's ability to honor the debt."
            ]),
    ]

    static let ws12: [QuizQuestion] = [
        QuizQuestion(id: "ws_12_q1", question: "You sell a stock for a $1,000 profit. What decides whether it's taxed at your regular income rate or a lower rate?",
            options: ["How much you originally invested", "How long you held it before selling", "Which app you used to buy it", "Whether the company paid a dividend"],
            correctIndex: 1,
            explanation: "Holding period decides it. Held one year or less is short-term, taxed at your ordinary income rate. Held more than a year is long-term, taxed at the lower 0/15/20% rates.",
            difficulty: .medium,
            optionExplanations: [
                "The amount invested changes the size of the gain, not the rate. The rate is set by how long you held it.",
                "Right. One year or less is short-term (ordinary rates); more than a year is long-term (0/15/20%). The calendar sets the rate.",
                "The brokerage you use doesn't affect the tax. The holding period does: over a year earns the lower long-term rate.",
                "Dividends are taxed on their own. For the gain on a sale, what matters is how long you held before selling."
            ]),
        QuizQuestion(id: "ws_12_q2", question: "You held an ETF 13 months and sold for a $1,000 gain. Your taxable income is low (under about $48,000). What's your federal tax on that long-term gain?",
            options: ["$220, at the 22% rate", "$150, at the 15% rate", "$0, the long-term rate at low income is 0%", "$1,000, the whole gain"],
            correctIndex: 2,
            explanation: "Long-term capital gains have a 0% bracket for single filers with taxable income up to about $48,350 (2026). At a low income, a long-term gain can be completely tax-free.",
            difficulty: .hard,
            optionExplanations: [
                "22% is the short-term, ordinary-income treatment. You held over a year, so it's long-term, and at low income that rate is 0%.",
                "15% is the long-term rate for middle incomes. Below about $48,350 of taxable income, the long-term rate drops to 0%.",
                "Right. The 0% long-term bracket covers taxable income up to about $48,350 (single, 2026), so this gain is tax-free.",
                "You're taxed only on the gain at the applicable rate, never the whole amount. At low income, long-term means 0%."
            ]),
        QuizQuestion(id: "ws_12_q3", question: "You're up $1,000 on a stock you've held 11 months. A friend says 'sell now and lock it in.' What's the tax catch?",
            options: ["No catch, gains are tax-free until you retire", "Selling at 11 months is short-term, taxed at your full ordinary rate", "You can never sell without a penalty", "Holding longer would increase the tax"],
            correctIndex: 1,
            explanation: "Selling before the one-year mark makes it a short-term gain, taxed at your ordinary income rate. Waiting just past a year turns it long-term and often drops the rate sharply, sometimes to 0%.",
            difficulty: .medium,
            optionExplanations: [
                "Gains in a regular brokerage are taxed the year you sell, not deferred to retirement. A Roth is the tax-free exception.",
                "Right. Eleven months is short-term, taxed like a paycheck. Crossing one year makes it long-term at 0/15/20%, usually much less.",
                "You can sell anytime with no penalty. The only consequence is the tax rate, which depends on your holding period.",
                "Holding longer LOWERS the tax once you pass a year (short-term becomes long-term). Patience helps here, it doesn't hurt."
            ]),
    ]

}
