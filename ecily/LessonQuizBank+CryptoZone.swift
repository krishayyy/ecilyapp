//  LessonQuizBank+CryptoZone.swift
//  ecily
//
//  Quiz questions for Crypto Zone. Split out of LessonQuizBank.swift
//  (one file per world; main file keeps the lookup + registry).

import Foundation

extension LessonQuizBank {

    // MARK: - Crypto Zone

    static let cz01: [QuizQuestion] = [
        QuizQuestion(id: "cz_01_q1", question: "What is a blockchain, in plain terms?",
            options: ["A digital ledger of transactions that nobody can edit or delete", "A bank app that stores your coins in one central place", "A type of coin you buy that gains value over time", "A password that unlocks your crypto wallet for you"],
            correctIndex: 0,
            explanation: "Think of a Google Doc that thousands of computers share but nobody can edit or delete. Every transaction is recorded across all of them at once, so no single bank or person owns it or can quietly change it.",
            difficulty: .easy,
            optionExplanations: [
                "Right. It's a shared record copied across thousands of computers, and once something is written, nobody can edit or delete it.",
                "There's no central place and no bank. The whole point is that thousands of computers hold the same record at once.",
                "A blockchain isn't a coin. It's the shared record the coins get tracked on. The coin runs on top of it.",
                "A password unlocks a wallet. The blockchain is the public record of transactions, not your login."
            ]),
        QuizQuestion(id: "cz_01_q2", question: "Why do scammers love being paid in crypto?",
            options: ["Because crypto payments are reversed automatically if you complain", "Because banks refund crypto faster than card payments", "Because blockchain transactions can't be reversed, so there's no chargeback or undo", "Because crypto is invisible and the police can never see it"],
            correctIndex: 2,
            explanation: "The same unchangeable record that makes blockchain trustworthy also means there's no bank, no chargeback, and no undo button. Send crypto to the wrong person and it is gone. The FTC logged over $1 billion in crypto scam losses in a single recent year for exactly this reason.",
            difficulty: .medium,
            optionExplanations: [
                "The opposite. Crypto payments are NOT reversed for you. That permanence is what scammers count on.",
                "No bank sits in the middle of a crypto transfer, so there's nobody to call for a refund at all.",
                "Right. No chargeback, no fraud department, no undo. Once it's sent, it stays gone, and scammers know it.",
                "Most blockchains are PUBLIC and traceable forever. It's not invisible. The problem is it can't be reversed."
            ]),
        QuizQuestion(id: "cz_01_q3", question: "A stranger online says 'send me 0.01 BTC and I'll send you back 0.02 BTC.' Why does this scam work on the blockchain specifically?",
            options: ["The blockchain forces them to send the bigger amount back to you", "Your transfer is instant and irreversible, so once you send, there's no getting it back", "The blockchain doubles small amounts as a built-in reward", "A government agency steps in to recover your coins"],
            correctIndex: 1,
            explanation: "The trick relies on two blockchain facts: your transfer is instant, and it's irreversible by design. You send your 0.01, they send back nothing, and there's no undo. The blockchain isn't the scam, but its permanence is the getaway car.",
            difficulty: .hard,
            optionExplanations: [
                "Nothing forces the other person to send anything. They just keep what you sent and disappear.",
                "Right. Instant plus irreversible means the moment you send, the coins are gone with no way back.",
                "The blockchain doesn't reward or double anything. That 'double your coins' line is the bait.",
                "No agency reverses a blockchain transfer. There's no bank or government in the middle to step in."
            ]),
    ]

    static let cz02: [QuizQuestion] = [
        QuizQuestion(id: "cz_02_q1", question: "How are Bitcoin and Ethereum usually described?",
            options: ["Both are platforms people build apps on, with no real difference", "Bitcoin is digital gold you mostly hold, Ethereum is a platform people build apps on", "Bitcoin is for apps, Ethereum is purely for saving", "They are the exact same coin under two different names"],
            correctIndex: 1,
            explanation: "Bitcoin gets called digital gold, a store of value you mostly hold. Ethereum is more like a platform other apps and programs get built on. Different jobs, but as you'll see, both still swing hard.",
            difficulty: .easy,
            optionExplanations: [
                "They aren't the same. Bitcoin leans store of value, Ethereum leans platform for apps.",
                "Right. Bitcoin is the digital gold you mostly hold, Ethereum is the platform people build apps on.",
                "It's flipped. Ethereum is the one people build apps on. Bitcoin is the store of value.",
                "Two different coins with two different roles, not one coin with two names."
            ]),
        QuizQuestion(id: "cz_02_q2", question: "Bitcoin is capped at 21 million coins. What is that cap meant to create?",
            options: ["Faster transactions than a credit card", "Scarcity, which is the core 'digital gold' argument", "A guarantee that the price always goes up", "Free transfers with no fees ever"],
            correctIndex: 1,
            explanation: "Bitcoin is hard-capped at 21 million coins, and that limited supply is the whole 'digital gold' idea. Like gold, you can't just print more. Scarcity is the argument, but it is not a promise that the price rises.",
            difficulty: .medium,
            optionExplanations: [
                "The cap is about supply, not speed. It doesn't make transactions faster.",
                "Right. A fixed 21 million supply means built-in scarcity, which is the entire digital gold pitch.",
                "Scarcity is not a price guarantee. Bitcoin still crashed about 75% in 2022 with the cap fully in place.",
                "The cap limits how many coins exist. It says nothing about transfer fees."
            ]),
        QuizQuestion(id: "cz_02_q3", question: "During 2022, what happened to BOTH Bitcoin and Ethereum, the two 'established' coins?",
            options: ["Only Ethereum dropped while Bitcoin stayed flat", "Both held steady because they are the safe ones", "Both fell roughly 75% from peak to trough", "Both rose about 75% on their strong narratives"],
            correctIndex: 2,
            explanation: "Both Bitcoin and Ethereum fell roughly 75% peak to trough in 2022. $1,000 split across them at the November 2021 peak was worth about $250 a year later. The scarcity and platform stories did not soften the crash by a single percent.",
            difficulty: .hard,
            optionExplanations: [
                "Both fell hard, not just Ethereum. Being the bigger coin didn't spare Bitcoin.",
                "Neither held steady. 'Established' did not mean stable in 2022.",
                "Right. Both dropped about 75%, so $1,000 at the peak was worth roughly $250 a year later.",
                "They fell about 75%, they didn't rise. The narratives didn't prevent the crash."
            ]),
    ]

    static let cz03: [QuizQuestion] = [
        QuizQuestion(id: "cz_03_q1", question: "What backs the value of a stock that crypto usually does not have?",
            options: ["A real company with real earnings behind it", "A promise from a celebrity who owns it", "A guarantee from a crypto exchange", "Nothing, stocks and crypto are backed the same way"],
            correctIndex: 0,
            explanation: "A stock is a piece of a real company with real earnings, like Apple selling iPhones. Crypto has no earnings behind it. Its value depends mostly on what people believe it is worth, which is a big difference in what holds the price up.",
            difficulty: .easy,
            optionExplanations: [
                "Right. A stock is a slice of a real business with real earnings. Crypto has no earnings underneath it.",
                "A celebrity owning something doesn't back its value. Stocks are backed by company earnings.",
                "An exchange doesn't guarantee crypto's value. And stocks aren't backed by exchanges either, but by company earnings.",
                "They aren't the same. Stocks have earnings behind them, crypto runs more on belief."
            ]),
        QuizQuestion(id: "cz_03_q2", question: "In the same 2022 bear market, Apple stock fell about 30% while Bitcoin fell about 75%. What does that show?",
            options: ["Apple was the riskier of the two that year", "Crypto and stocks move identically in a downturn", "Crypto's swings can be much bigger than a stock's, even in the same market", "Bitcoin is safer than Apple because it's newer"],
            correctIndex: 2,
            explanation: "Same bear market, very different magnitude. Apple dropped about 30% while still selling iPhones the whole way down. Bitcoin dropped about 75%. That gap is the core risk difference between a stock and crypto.",
            difficulty: .medium,
            optionExplanations: [
                "Apple's 30% drop was milder than Bitcoin's 75%. Bitcoin was the riskier one that year.",
                "They didn't move identically. The whole point is Bitcoin fell more than twice as far.",
                "Right. Same market, but Bitcoin's 75% drop dwarfed Apple's 30%. Bigger swings are the risk difference.",
                "A 75% drop is not safer than a 30% drop. Newer and more volatile is not safer."
            ]),
        QuizQuestion(id: "cz_03_q3", question: "People hoped crypto would protect them when stocks fell. What did 2022 actually show about how crypto moved versus stocks?",
            options: ["Crypto rose every time stocks dropped, a perfect hedge", "Crypto increasingly fell alongside stocks, so it didn't act as protection", "Crypto stayed perfectly flat no matter what stocks did", "Crypto and stocks have no relationship at all"],
            correctIndex: 1,
            explanation: "Crypto's correlation to stocks has been increasing over time. In 2022 crypto tended to fall right alongside the stock market, so it didn't act as the safe hedge some hoped for. It often dropped when stocks dropped, just harder.",
            difficulty: .hard,
            optionExplanations: [
                "It didn't rise as stocks fell. In 2022 it fell with them, so it wasn't a hedge.",
                "Right. Crypto increasingly moved with stocks, dropping alongside them instead of protecting against the drop.",
                "Crypto didn't stay flat. It's one of the most volatile assets there is.",
                "There is a relationship, and it's been growing. Crypto and stocks have moved together more over time."
            ]),
    ]

    static let cz04: [QuizQuestion] = [
        QuizQuestion(id: "cz_04_q1", question: "How much can crypto realistically move in a single week?",
            options: ["A percent or two, like a savings account", "Never more than 10% in either direction", "Up 50% or down 50%, swings that big are normal", "It only ever goes up over a week"],
            correctIndex: 2,
            explanation: "Crypto can go up 50% or down 50% in a week. That kind of swing is normal here, which is exciting and dangerous at the same time. The rule that protects you: never invest money you can't afford to lose.",
            difficulty: .easy,
            optionExplanations: [
                "A savings account barely moves. Crypto can swing 50% in a week, nowhere near that calm.",
                "Crypto regularly moves far more than 10% in a week, in both directions.",
                "Right. Up 50% or down 50% in a week is normal for crypto. That's why you only risk what you can lose.",
                "It goes down too, often sharply. Bitcoin fell about 75% in 2022."
            ]),
        QuizQuestion(id: "cz_04_q2", question: "What is the safest rule about WHEN you'd need money you put into crypto?",
            options: ["Only invest money you need within the next month", "Never invest money you need in the next 5 years", "Invest money you need next week, since crypto is fast", "It doesn't matter when you need it"],
            correctIndex: 1,
            explanation: "Never put money into crypto that you'll need in the next 5 years. It might be down hard exactly when you need it, the way Bitcoin sat near $16k in 2022 after touching $69k in 2021. Money you need soon can't ride out a crash.",
            difficulty: .medium,
            optionExplanations: [
                "A month is far too short. A crash could easily catch you with the money down.",
                "Right. If you need it within 5 years, keep it out of crypto. It could be down right when you need it.",
                "Needing it next week is the worst case. A bad week could wipe out a big chunk.",
                "Timing matters a lot. Needing the money soon is exactly when crypto's swings can hurt you most."
            ]),
        QuizQuestion(id: "cz_04_q3", question: "Bitcoin's price swings roughly 60% annualized while the S&P 500 swings about 15%. Given that, what do most advisors suggest for crypto's share of a portfolio?",
            options: ["Under 5%, even for people who believe in it", "Most of your portfolio, to match the bigger swings", "Exactly half, to balance it out", "100%, since the swings cancel out over time"],
            correctIndex: 0,
            explanation: "Bitcoin's volatility runs around 60% a year versus about 15% for the S&P 500, so position sizing is critical. Most advisors recommend keeping crypto under 5% of a portfolio even for believers. A small slice limits the damage when a big swing goes the wrong way.",
            difficulty: .hard,
            optionExplanations: [
                "Right. Around 60% volatility versus 15% for the S&P 500 is why most advisors cap crypto under 5%.",
                "Bigger swings are a reason to hold less, not more. A huge position turns a 60% swing into real pain.",
                "Half a portfolio in something that swings 60% a year is far past what most advisors suggest.",
                "Swings don't cancel out. Going all in means a single bad year can gut your whole portfolio."
            ]),
    ]

    static let cz05: [QuizQuestion] = [
        QuizQuestion(id: "cz_05_q1", question: "What happened to the NFT market after people paid millions for digital art files?",
            options: ["The market crashed about 97%", "The market kept climbing and never dropped", "The government bought all the NFTs", "Prices doubled and stayed there"],
            correctIndex: 0,
            explanation: "People paid huge sums for NFTs, even $100k for a picture of a cartoon ape, and then the market crashed about 97%. Bored Ape prices fell 90% or more. It's a textbook lesson in how fast a hype-driven market can collapse.",
            difficulty: .easy,
            optionExplanations: [
                "Right. After the mania, NFT volume crashed about 97% and big collections fell 90% or more.",
                "It didn't keep climbing. The market crashed about 97% from its peak.",
                "No government bought them. Buyers just stopped showing up.",
                "Prices collapsed, they didn't double and hold. Most NFTs lost almost all their value."
            ]),
        QuizQuestion(id: "cz_05_q2", question: "The NFT lesson in one line is 'hype is not value.' What does that mean?",
            options: ["Excitement and famous buyers make something worth more for good", "A price built on hype can vanish fast, because hype isn't real value", "If enough people want it, it can never crash", "Hype guarantees the price keeps rising"],
            correctIndex: 1,
            explanation: "People paid $100k for a cartoon ape, then nobody wanted them anymore. Hype can push a price way up, but hype is not value. When the excitement fades, a price with nothing real under it can fall almost to nothing.",
            difficulty: .medium,
            optionExplanations: [
                "Excitement can raise a price for a while, but it doesn't make it worth more for good. The NFT crash proved that.",
                "Right. Hype can lift a price fast and drop it just as fast, because excitement isn't the same as real value.",
                "Lots of people wanted NFTs, and it still crashed about 97%. Crowds don't prevent crashes.",
                "Hype guarantees nothing. NFTs were all hype, and the price collapsed."
            ]),
        QuizQuestion(id: "cz_05_q3", question: "When celebrities you follow start heavily promoting an investment, what does the NFT crash suggest that often means?",
            options: ["The investment is a sure thing now that famous people are in", "Celebrities only promote things that go up", "The smart money may already be out, and you'd be the exit liquidity", "It's the safest time to buy in"],
            correctIndex: 2,
            explanation: "When celebrities start pushing an investment, it often means the smart money is already getting out and new buyers like you become the exit liquidity, the people the early money sells to. That pattern showed up all over the NFT mania.",
            difficulty: .hard,
            optionExplanations: [
                "Famous backers don't make something a sure thing. NFTs had massive celebrity hype and still crashed.",
                "Celebrities promote things that pay them, not things guaranteed to rise. Many NFT promotions ended in losses.",
                "Right. By the time celebrities are promoting it, early money is often cashing out and selling to new buyers like you.",
                "Heavy celebrity hype is often a late, risky moment to buy, not the safest one."
            ]),
    ]

    static let cz06: [QuizQuestion] = [
        QuizQuestion(id: "cz_06_q1", question: "Can you legally open a crypto exchange account before you turn 18?",
            options: ["Yes, anyone of any age can sign up", "No, exchanges are required to verify age, so you have to be 18", "Yes, with a parent's password", "No, but only because crypto is banned everywhere"],
            correctIndex: 1,
            explanation: "You can't legally open a crypto exchange account until you're 18, because exchanges are required to verify age. And that's fine. The smart move now is learning how it works, so if you ever invest, you already know the risks before a dollar is at stake.",
            difficulty: .easy,
            optionExplanations: [
                "Not anyone. Exchanges check age and require you to be 18.",
                "Right. Exchanges have to verify age, so accounts start at 18. Use the time before then to learn the rules.",
                "A password workaround doesn't change the age rule. Exchanges verify your real age.",
                "Crypto isn't banned everywhere. The reason here is the age-verification requirement, not a ban."
            ]),
        QuizQuestion(id: "cz_06_q2", question: "If someone does invest in crypto, what is a common position-sizing rule from advisors?",
            options: ["Keep it to about 5% of a portfolio at most", "Put in everything you have for the biggest gain", "Put in exactly half of all your money", "Borrow money to buy more than you have"],
            correctIndex: 0,
            explanation: "Most advisors say crypto should be about 5% of a portfolio at most. That cap is on purpose: crypto swings hard, so a small slice means a bad crash dents you instead of wrecking you. Long-term holders tend to beat traders too.",
            difficulty: .medium,
            optionExplanations: [
                "Right. Around 5% max keeps crypto's upside while a crash dents you instead of wrecking you.",
                "Putting in everything is the opposite of position sizing. One crash could take it all.",
                "Half a portfolio is far past what advisors suggest for something this volatile.",
                "Borrowing to buy crypto magnifies the risk. A drop can leave you owing money you don't have."
            ]),
        QuizQuestion(id: "cz_06_q3", question: "Which of these is a real crypto safety rule worth learning before you ever trade?",
            options: ["Share your seed phrase with support if they ask", "Trust any offer of 'guaranteed returns'", "Keep large amounts on an exchange forever", "Never share your seed phrase, and use 2FA everywhere"],
            correctIndex: 3,
            explanation: "The core safety rules: never share your seed phrase with anyone, use 2FA everywhere, and treat 'guaranteed returns' as a guaranteed scam. Exchanges have collapsed and taken customer funds (FTX, Celsius), so big amounts belong in self-custody, not on an exchange.",
            difficulty: .hard,
            optionExplanations: [
                "Never share a seed phrase. Real support will never ask, and anyone who has it can take all your crypto.",
                "'Guaranteed returns' always means scam. Nothing in crypto is guaranteed.",
                "Exchanges have collapsed with customer funds (FTX, Celsius). Large amounts belong in self-custody, not parked there.",
                "Right. Never share your seed phrase and turn on 2FA everywhere. Those two habits stop most thefts."
            ]),
    ]

    static let cz07: [QuizQuestion] = [
        QuizQuestion(id: "cz_07_q1", question: "In the US, how is cryptocurrency taxed by the IRS?",
            options: ["As normal currency, so transactions are never taxed at all", "As property, so each sale, trade, or use can be taxed", "Only taxed when you withdraw funds off an exchange", "Only taxed once you earn more than $10,000 total"],
            correctIndex: 1,
            explanation: "The IRS treats crypto as property, not currency. Every time you sell, swap crypto for crypto, or buy something with crypto, it's a taxable event. Gains are capital gains, and losses can offset gains.",
            difficulty: .easy,
            optionExplanations: [
                "Crypto acting like 'currency' is exactly what the IRS rejected. It's property, so spending or trading it triggers capital gains math.",
                "Right. Property treatment means every sale, swap, or purchase with crypto is a potential taxable event.",
                "The withdrawal myth has cost people real penalties. The taxable moment is the TRADE, not when dollars touch your bank account.",
                "No $10,000 floor exists. Gains are reportable from the first dollar. Small trades still go on your return."
            ]),
        QuizQuestion(id: "cz_07_q2", question: "You bought 1 ETH for $1,000 and swapped it for SOL when ETH was worth $2,000. Is this taxable?",
            options: ["No, because you never actually converted it to cash", "Yes, the swap locks in a $1,000 taxable capital gain", "Only if you convert that SOL into USD sometime later", "Only if the gain on the trade ends up over $10,000"],
            correctIndex: 1,
            explanation: "The IRS treats a crypto-to-crypto swap as selling the first asset and buying the second. Your $1,000 ETH gain is realized and taxable the moment you swap, even though you never touched USD. This surprises a lot of crypto holders.",
            difficulty: .medium,
            optionExplanations: [
                "'No cash, no tax' is the most expensive crypto myth. The IRS sees a swap as selling your ETH at $2,000, full stop.",
                "Right. The swap realizes your $1,000 gain instantly. What SOL does later is a separate tax story.",
                "Waiting for a USD conversion doesn't defer anything. The gain locked in the moment you traded the ETH away.",
                "There's no $10,000 threshold for capital gains. A $1,000 gain is taxable income in the year you realize it."
            ]),
        QuizQuestion(id: "cz_07_q3", question: "What is the HIFO (Highest In, First Out) accounting method and why might it benefit crypto investors?",
            options: ["It's an illegal way to dodge the capital gains you owe", "Selling your highest-cost lots first to shrink gains", "It maximizes your reported gains to please the IRS", "It only works for Bitcoin and not for any altcoins"],
            correctIndex: 1,
            explanation: "If you bought ETH at several prices, HIFO reports the highest-cost lots as sold first, shrinking your gain (or growing your loss) on each sale. FIFO would use your oldest, lowest-cost lots, making gains bigger. HIFO is IRS-allowed and can save real taxes.",
            difficulty: .hard,
            optionExplanations: [
                "It sounds too clever to be legal, but it isn't. HIFO is an accepted accounting method as long as you keep proper per-lot records.",
                "Right. Selling your priciest lots first shrinks each reported gain, which is exactly why record-keeping pays in crypto.",
                "Backwards. HIFO MINIMIZES reported gains. The IRS doesn't make you maximize your own tax bill, just be accurate and consistent.",
                "HIFO is asset-agnostic. It works for any crypto (or stock lots) where you track cost basis per purchase."
            ]),
    ]

}
