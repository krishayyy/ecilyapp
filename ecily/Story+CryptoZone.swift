//
//  Story+CryptoZone.swift
//  ecily
//
//  Story episodes for Crypto Zone. Keys must match Lesson.id values in World.swift.
//
//  SEASON ARC: Tyler from third period starts shilling a hype coin ("ROCKETZ")
//  in the group chat. Each episode arms the crew with one concept — the ledger,
//  the two giants, the stock difference, volatility, the NFT bubble — until the
//  coin finally launches in the finale and rug-pulls. The crew walks away clean
//  BECAUSE they understood. The learning IS the plot armor.
//

import SwiftUI

enum CryptoZoneStories {

    static let episodes: [String: StoryEpisode] = [
        "cz_01": theLedger,
        "cz_02": twoGiants,
        "cz_03": earningsQuestion,
        "cz_04": redCandle,
        "cz_05": hundredKJpeg,
        "cz_06": theLaunch
    ]

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 1 — cz_01 "What Is Blockchain?"
    // Tyler shills ROCKETZ in the chat. Nobody can explain what a blockchain
    // actually is — and that's exactly what the scam is counting on.
    // ─────────────────────────────────────────────────────────────────────
    private static let theLedger = StoryEpisode(
        lessonID: "cz_01",
        episodeNumber: 1,
        title: "{Name} vs. The Magic Internet Money",
        tagline: "A coin nobody can explain just hit the group chat.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Tuesday. 10:42 PM.\nThe group chat lights up with a rocket emoji.",
                    variants: [
                        .money(.noIncomeYet):    "Tuesday. 10:42 PM.\nThe group chat lights up — Tyler from third period found a 'coin.'",
                        .money(.allowanceGifts): "Tuesday. 10:42 PM.\nYou've got birthday money saved. The group chat just found out.",
                        .money(.partTimeJob):    "Tuesday. 10:42 PM.\nYour shift money's in the bank. The group chat has plans for it."
                    ]
                ),
                mood: .mystery,
                cily: .thinking,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "GUYS. Tyler says ROCKETZ is the next Bitcoin.\nHE SAID 100X.\nthat's literally free money??",
                mood: .hype,
                cily: .worried,
                haptic: .warning,
                animation: .alert,
                stat: StoryStat(value: "100x", label: "what Tyler's coin promises")
            ),
            StoryBeat(
                speaker: .dev,
                text: "Quick question for the chat.\nCan anyone here explain what a blockchain actually is?\n...that silence is the whole problem.",
                mood: .tension,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: "Here's the rule, {name}: never put money\nsomewhere you can't explain.\nThe explanation is your armor.",
                mood: .calm,
                cily: .happy,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: StoryText(
                    "I bought a coin in college because a guy was loud about it.\nCouldn't tell you what it did. Neither could he.\nThat's how I learned what a ledger was — the hard way.",
                    variants: [
                        .age(.youngTeen): "I once bought a coin because a loud guy said to.\nI couldn't explain it. Neither could he.\nLoud is not the same as right."
                    ]
                ),
                mood: .tension,
                cily: .worried,
                haptic: .tap,
                animation: .push
            ),
            StoryBeat(
                speaker: .dev,
                text: "Real crypto lives on a public record thousands\nof computers keep at once. Anyone can check it.\nSo... where does ROCKETZ live? Asking for Tyler.",
                mood: .mystery,
                cily: .thinking,
                haptic: .tick,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Tyler posts: 'send $20 to RESERVE your ROCKETZ before launch. spots almost gone.' Maya's thumb is hovering. What's the move?",
                variants: [
                    .money(.partTimeJob): "Tyler posts: 'send $20 to RESERVE your ROCKETZ before launch.' That's an hour of your shift. What's the move?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "bolt.fill",
                label: "\"Reserve it. Spots are going!\"",
                sublabel: "Trust the hype, beat the clock",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The $20 vanishes into Tyler's payment app.\nNo record. No receipt. No ledger.\nJust vibes and a rocket emoji.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam,
                        stat: StoryStat(value: "$0.00", label: "what a 'reservation' is worth off-ledger")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's the lesson, not a loss: real blockchains\ndon't take reservations. If it's not on the\npublic record, it doesn't exist. Now you know.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "magnifyingglass",
                label: "\"Where's it recorded, Tyler?\"",
                sublabel: "Make the ledger prove itself",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "tyler is typing...\ntyler is typing...\nok he just changed the subject. WOW.",
                        mood: .triumph,
                        cily: .celebrating,
                        haptic: .success,
                        animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "One question just protected the whole chat, {name}:\n'where is it written down?'\nA blockchain is a record nobody can secretly edit.",
                    variants: [
                        .money(.noIncomeYet):    "One question protected the whole chat, {name}.\nYou don't need money yet to have the armor:\n'where is it written down?'",
                        .money(.partTimeJob):    "One question just protected your shift money, {name}:\n'where is it written down?'\nA blockchain is a record nobody can secretly edit."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .maya,
            text: "ok but real talk...\nBitcoin and Ethereum are the same thing right?\n...why is Dev making that face.",
            mood: .mystery,
            cily: .hype,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 2 — cz_02 "Bitcoin vs Ethereum"
    // Maya's deep in research mode and about to fall for unit bias:
    // "cheaper per coin = better deal." Dev and Jordan untangle the giants.
    // ─────────────────────────────────────────────────────────────────────
    private static let twoGiants = StoryEpisode(
        lessonID: "cz_02",
        episodeNumber: 2,
        title: "{Name} and the Tale of Two Coins",
        tagline: "One is gold. One is a platform. Maya thinks they're twins.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Wednesday. Lunch table.\nMaya has been 'doing research' for eleven hours.",
                    variants: [
                        .money(.allowanceGifts): "Wednesday. Lunch table.\nMaya has 'research' open. Your saved-up gift money has a target on it.",
                        .money(.partTimeJob):    "Wednesday. Lunch table.\nMaya has 'research' open — and she wants you to co-invest your paycheck."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "OK SO. Ethereum is just Bitcoin 2.0\nbut it costs WAY less per coin.\nso it has to catch up. it's MATH.",
                mood: .hype,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .dev,
                text: "That's not math. That's a feeling with numbers near it.\nBitcoin will only ever have 21 million coins. Ever.\nThey're not twins. They're different species.",
                mood: .tension,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "21,000,000", label: "the only Bitcoin there will ever be")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .jordan,
                text: StoryText(
                    "I once bought a coin because it cost a fraction of a cent.\n'So much room to grow,' I said.\nThere were quadrillions of them. It grew nowhere.",
                    variants: [
                        .age(.youngTeen): "I once bought a coin because it was super cheap.\nCheap price doesn't mean good deal —\nthere were billions and billions of them.",
                        .age(.olderTeen): "I once bought a sub-cent coin for the 'upside.'\nSupply was in the quadrillions — market cap math\nsaid it was already bigger than it deserved."
                    ]
                ),
                mood: .tension,
                cily: .worried,
                haptic: .tap,
                animation: .push
            ),
            StoryBeat(
                speaker: .cily,
                text: "Price per coin tells you almost nothing.\nWhat a thing is FOR tells you almost everything.\nOne is digital gold. One is a platform people build on.",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Maya's picking between the two giants the only way she knows how: 'whichever costs less per coin.' What do you tell her?",
            optionA: StoryChoiceOption(
                icon: "tag.fill",
                label: "\"Cheaper coin, more upside.\"",
                sublabel: "Judge them by sticker price",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "By that logic a penny with a trillion copies\nbeats a rare gold bar.\nSticker price without supply is a trap with a bow on it.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That trap has a name — unit bias.\nNow that you can see it,\nit never gets to fool you again.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "scalemass.fill",
                label: "\"Compare what they're FOR.\"",
                sublabel: "A vault and a platform aren't rivals",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "wait. so Bitcoin is the thing you KEEP\nand Ethereum is the thing you BUILD on.\nthey're not even playing the same sport??",
                        mood: .triumph,
                        cily: .celebrating,
                        haptic: .success,
                        animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "You just leveled past most adults, {name}.\nBitcoin: scarce, simple, a vault.\nEthereum: programmable, busy, a city.",
                    variants: [
                        .money(.noIncomeYet):    "You just leveled past most adults, {name} —\nbefore your first dollar is even on the line.\nA vault and a city. Different jobs, both giants.",
                        .money(.partTimeJob):    "You just leveled past people with paychecks twice yours, {name}.\nBitcoin: scarce, simple, a vault.\nEthereum: programmable, busy, a city."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .dev,
            text: "Cool. Now the question Tyler never asks:\nhow do EITHER of them stack up against a real stock?\nTomorrow. Bring snacks.",
            mood: .mystery,
            cily: .hype,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 3 — cz_03 "Crypto vs Stocks"
    // Dev's showdown: a slice of a real company vs a bet on belief.
    // Maya wants to skip "boomer stocks" entirely.
    // ─────────────────────────────────────────────────────────────────────
    private static let earningsQuestion = StoryEpisode(
        lessonID: "cz_03",
        episodeNumber: 3,
        title: "{Name} vs. The Earnings Question",
        tagline: "One of these assets makes money. The other one IS the bet.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Thursday. Dev's kitchen table.\nTwo charts. One question. Snacks, as promised.",
                    variants: [
                        .money(.noIncomeYet):    "Thursday. Dev's kitchen table.\nTwo charts, one question — and Maya's allowance on the line.",
                        .money(.partTimeJob):    "Thursday. Dev's kitchen table.\nTwo charts, one question, and your next paycheck watching."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "stocks are for BOOMERS dev.\ncrypto is the future. why would I buy\na company when I could buy THE FUTURE.",
                mood: .hype,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .dev,
                text: "2022. Same storm, two boats.\nApple stock fell 30%. Rough.\nBitcoin fell 75%. That's not the same weather.",
                mood: .tension,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "-75%", label: "Bitcoin in 2022 — stocks fell 30% that year")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "A stock is a slice of a company that sells real things.\nEarnings catch the fall when belief wobbles.\nA coin is worth what the crowd believes. That's the whole floor.",
                    variants: [
                        .age(.youngTeen): "A stock is a piece of a real company\nthat makes real money selling real things.\nA coin is worth what people believe. That's it.",
                        .age(.olderTeen): "Stocks have earnings, dividends, book value —\na floor you can calculate.\nCrypto's floor is belief. Belief doesn't do math."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My roommate skipped stocks, went all-crypto in the boom.\nWhen belief dipped, nothing caught him.\nMy boring index fund? It just kept collecting earnings.",
                mood: .tension,
                cily: .worried,
                haptic: .tap,
                animation: .push
            ),
            StoryBeat(
                speaker: .cily,
                text: "Neither is 'good' or 'evil.'\nThey're different animals — one has a heartbeat\nof earnings, one runs on pure belief.",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya's got $60 of birthday money and a plan: 'all of it on crypto, zero on boring stuff.' She wants your blessing.",
                variants: [
                    .money(.partTimeJob): "Maya's got $60 and a plan: 'everything on crypto.' She wants you to match her with your paycheck. Blessing or brakes?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "flame.fill",
                label: "\"All in. Skip the boring stuff.\"",
                sublabel: "Bet everything on belief",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Month two: the belief wobbles. No earnings catch it.\nMaya's $60 is $31, and the concert is next week.\nThe 'boring stuff' would've barely flinched.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Nothing was stolen — that's just what all-belief\nportfolios do. Foundation first, rocket on top.\nNow it's a lesson instead of a habit.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "building.columns.fill",
                label: "\"Foundation first, rocket later.\"",
                sublabel: "Earnings as the base, belief as the topping",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "ugh. FINE.\nfoundation first, rocket later.\nwhy does the responsible version sound kind of cool.",
                        mood: .triumph,
                        cily: .celebrating,
                        haptic: .success,
                        animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Now you ask the question that sorts every asset, {name}:\ndoes this thing EARN, or does it just get believed in?\nThat one question is your compass.",
                    variants: [
                        .money(.noIncomeYet):    "You've got the question that sorts every asset, {name},\nready before your first dollar arrives:\ndoes it EARN, or does it just get believed in?",
                        .money(.allowanceGifts): "Next time gift money lands, {name}, you've got the compass:\ndoes this thing EARN,\nor does it just get believed in?"
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "That night, while everyone sleeps,\nthe crypto market drops 18% in six hours.\nTomorrow, the group chat learns what volatility means.",
            mood: .mystery,
            cily: .worried,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 4 — cz_04 "Volatility & Risk"
    // The overnight crash hits. Jordan's been-there story lands, Dev drops
    // the drawdown math, and "buy the dip" meets "money you can lose."
    // ─────────────────────────────────────────────────────────────────────
    private static let redCandle = StoryEpisode(
        lessonID: "cz_04",
        episodeNumber: 4,
        title: "{Name} vs. The Red Candle",
        tagline: "The market crashed while you were dreaming.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "6:12 AM. Your phone won't stop buzzing.\nEvery chart is red. Every group chat is screaming.",
                    variants: [
                        .money(.noIncomeYet):    "6:12 AM. Your phone won't stop buzzing.\nEvery chart is red — and Tyler bought in YESTERDAY.",
                        .money(.partTimeJob):    "6:12 AM. Your phone won't stop buzzing.\nEvery chart is red. You think about your savings and exhale — it's safe."
                    ]
                ),
                mood: .dread,
                cily: .worried,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "-18%", label: "overnight — while everyone slept")
            ),
            StoryBeat(
                speaker: .maya,
                text: "TYLER IS POSTING CRYING EMOJIS.\nhe put his whole paycheck in yesterday.\nis this... normal??",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .jordan,
                text: StoryText(
                    "2022. I had $1,200 of car savings in crypto.\nWatched it become $300. Needed the car anyway.\nSold at the bottom. Rode the bus for a year.",
                    variants: [
                        .age(.youngTeen): "I put my car savings into crypto once.\n$1,200 turned into $300 right when I needed it.\nI rode the bus for a year. True story."
                    ]
                ),
                mood: .dread,
                cily: .worried,
                haptic: .tap,
                animation: .push
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Here's the math nobody posts:\na 50% drop needs a 100% gain just to break even.\nDown is a faster elevator than up.",
                    variants: [
                        .age(.olderTeen): "The math nobody posts: a 50% drawdown needs\na 100% gain to break even. Bitcoin swings ~60%\nannualized. The S&P? About 15%. Different planet."
                    ]
                ),
                mood: .tension,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "This is the one rule that survives every crash:\nonly money you could lose completely —\nand never money you'll need in the next five years.",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Tyler's back: 'it's a SALE. buy the dip with everything you've got.' Maya's eyeing her savings. What's the call?",
                variants: [
                    .money(.allowanceGifts): "Tyler's back: 'it's a SALE. buy the dip.' Maya wants to throw in every gift dollar she's saved. What's the call?",
                    .money(.partTimeJob):    "Tyler's back: 'it's a SALE. buy the dip.' Your savings account is right there. What's the call?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "arrow.down.circle.fill",
                label: "\"Empty the savings. It's a sale!\"",
                sublabel: "Catch the falling knife",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Plot twist: the dip dips again.\nNow the savings are down 30% — and the phone screen\njust cracked. Repair money is trapped in a red chart.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam,
                        stat: StoryStat(value: "-30%", label: "the dip after the dip")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's why the rule isn't 'never buy' —\nit's 'never with money you NEED.'\nNeeding it back is how dips force you to sell low.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "shield.fill",
                label: "\"Only money I can lose.\"",
                sublabel: "Size the bet so crashes can't hurt",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "And THAT'S position sizing.\nThe crash didn't get smaller —\nyou just made sure it couldn't reach anything that matters.",
                        mood: .triumph,
                        cily: .celebrating,
                        haptic: .success,
                        animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Look at you, {name} — the market dropped 18%\nand your heart rate didn't.\nThat calm is what 'risk you can afford' feels like.",
                    variants: [
                        .money(.noIncomeYet):    "Look at you, {name} — you just watched a crash\nlike a scientist, not a victim.\nWhen your money arrives, the calm comes with it.",
                        .money(.partTimeJob):    "Look at you, {name} — the market dropped 18%\nand your paycheck plans didn't move an inch.\nThat calm is what 'risk you can afford' feels like."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Then Maya's DMs ping. An influencer she follows\njust dropped an 'exclusive' cartoon-ape collection.\nMaya is typing...",
            mood: .mystery,
            cily: .worried,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 5 — cz_05 "NFTs — What Went Wrong"
    // The influencer drop, the countdown timer, and the Greater Fool —
    // Maya nearly becomes someone's exit liquidity.
    // ─────────────────────────────────────────────────────────────────────
    private static let hundredKJpeg = StoryEpisode(
        lessonID: "cz_05",
        episodeNumber: 5,
        title: "{Name} vs. The $100,000 JPEG",
        tagline: "The countdown timer is fake urgency with a price tag.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Friday night. An influencer with 2 million followers\nposts a countdown: 'ONLY 500 LEFT. DON'T MISS THIS.'",
                    variants: [
                        .money(.noIncomeYet):    "Friday night. An influencer posts a countdown:\n'ONLY 500 LEFT.' Maya has gift-card money and a dream.",
                        .money(.partTimeJob):    "Friday night. An influencer posts a countdown:\n'ONLY 500 LEFT.' It costs exactly what you make in two hours."
                    ]
                ),
                mood: .mystery,
                cily: .thinking,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "ok hear me out. people paid $100K for these once.\nthis one is FORTY DOLLARS.\nthat's a 99.9% discount. that's just SHOPPING.",
                mood: .hype,
                cily: .worried,
                haptic: .warning,
                animation: .alert,
                stat: StoryStat(value: "$100,000", label: "what someone once paid for a cartoon ape")
            ),
            StoryBeat(
                speaker: .dev,
                text: "Fun fact about those $100K apes:\nmost are down 90% or more from the peak.\nA discount on a falling thing is just a slower fall.",
                mood: .tension,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "NFTs had no earnings. No rent. No interest.\nThe only plan was selling to someone MORE excited.\nThat plan has a name: the Greater Fool.",
                    variants: [
                        .age(.youngTeen): "Those ape pictures made no money on their own.\nThe only plan was finding someone MORE excited to buy.\nWhen excitement ran out, so did the buyers.",
                        .age(.olderTeen): "No cash flows, no utility for most holders —\nvalue depended entirely on the next buyer.\nTextbook Greater Fool Theory, with wash trading on top."
                    ]
                ),
                mood: .tension,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My friend minted one in the mania. Screenshot wealth.\n'I'm up $4K,' he said. Never sold.\nThe screenshot is all he has left.",
                mood: .dread,
                cily: .worried,
                haptic: .tap,
                animation: .push
            ),
            StoryBeat(
                speaker: .cily,
                text: "And here's the pattern to tattoo on your brain:\nwhen celebrities start promoting an investment,\nthe smart money is usually already heading for the exit.",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "The countdown hits five minutes. Maya: 'it's only $40 and it could be the next big one.' The buy button is glowing. What do you say?",
                variants: [
                    .money(.partTimeJob): "The countdown hits five minutes. $40 — two hours of your shift. Maya's already in line. What do you do?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "timer",
                label: "\"It's only $40. Send it.\"",
                sublabel: "Beat the countdown, ride the hype",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The drop 'sells out.' One week later,\nresale listings sit at $4 with zero buyers.\nThe influencer quietly deletes the post.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam,
                        stat: StoryStat(value: "$4.00", label: "the $40 'discount' one week later")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "You just bought a seat as someone's exit liquidity —\nthe person hype needs so insiders can leave.\nExpensive seat. Permanent lesson. Worth it once.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "person.fill.questionmark",
                label: "\"Who buys it AFTER me?\"",
                sublabel: "If the answer is 'nobody,' it's not an asset",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "...I asked the chat who'd buy it from me later.\ncrickets. CRICKETS.\nthe countdown was counting down to NOTHING.",
                        mood: .triumph,
                        cily: .celebrating,
                        haptic: .success,
                        animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Hype is not value, {name} — you just proved\nyou know the difference under a countdown timer.\nThat's harder than any quiz.",
                    variants: [
                        .money(.noIncomeYet):    "Hype is not value, {name} — and you spotted it\nwith zero dollars at risk. That instinct\nwill be worth real money someday soon.",
                        .money(.allowanceGifts): "Hype is not value, {name} — and your saved-up\nmoney is still yours because you knew it.\nThat's harder than any quiz."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Then the chat goes quiet. Tyler posts one line:\n'ROCKETZ launches Saturday. This is it.'\nSeason finale: everything you've learned, one decision.",
            mood: .mystery,
            cily: .worried,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 6 — cz_06 "Crypto Strategy" — SEASON FINALE
    // ROCKETZ launches and rug-pulls. The crew walks away clean because
    // five episodes of understanding became one calm decision.
    // ─────────────────────────────────────────────────────────────────────
    private static let theLaunch = StoryEpisode(
        lessonID: "cz_06",
        episodeNumber: 6,
        title: "{Name} vs. The Launch",
        tagline: "Six lessons. One coin. The finale Tyler didn't see coming.",
        stateFact: .incomeTax,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Saturday. 12:00 PM. ROCKETZ goes live.\nTyler went all in. The chat splits down the middle.",
                    variants: [
                        .money(.noIncomeYet):    "Saturday. 12:00 PM. ROCKETZ goes live.\nTyler went all in. Half the chat follows him. You don't.",
                        .money(.partTimeJob):    "Saturday. 12:00 PM. ROCKETZ goes live.\nTyler went all in — and he's asking for YOUR savings next."
                    ]
                ),
                mood: .tension,
                cily: .worried,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "+340%", label: "ROCKETZ, first 40 minutes — looking real")
            ),
            StoryBeat(
                speaker: .maya,
                text: "it's UP 340%. tyler is posting yacht emojis.\nok genius squad... are we actually wrong??\nbe honest. ARE WE???",
                mood: .tension,
                cily: .thinking,
                haptic: .warning,
                animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Deep breath. Here's the real strategy:\nunder 18, exchanges won't even open you an account —\nso your move is learning, and you're five episodes deep.",
                    variants: [
                        .age(.olderTeen): "Deep breath. The real strategy at 18+:\nsmall slice — 5% of a portfolio max — long-term hold,\nthe giants over hype coins. Never a Tyler special.",
                        .moneyAge(.partTimeJob, .olderTeen): "Deep breath. If you ever do this for real:\n5% of your portfolio max, long-term hold, BTC or ETH —\nnot a coin Tyler found forty minutes ago."
                    ]
                ),
                mood: .calm,
                cily: .happy,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Safety rules I learned the expensive way:\n2FA on everything. NEVER share a seed phrase.\nAnd 'guaranteed returns' is always — always — a scam.",
                mood: .tension,
                cily: .thinking,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: "Also, the part hype bros skip: winning isn't free.\nCrypto profits get taxed. And in {state}? {statefact}\nThe IRS sees every trade. Plan for it.",
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Tyler DMs you directly: 'you're under 18, but send me your savings and I'll buy ROCKETZ on MY account. trust.' The chart is still green. Decide.",
                variants: [
                    .money(.noIncomeYet):    "Tyler DMs you: 'get money from your parents, I'll buy ROCKETZ on MY account. trust.' The chart is still green. Decide.",
                    .money(.allowanceGifts): "Tyler DMs you: 'send your birthday stash, I'll buy ROCKETZ on MY account. trust.' The chart is still green. Decide."
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "paperplane.fill",
                label: "\"Fine. Don't miss the launch.\"",
                sublabel: "Your money, his account, pure trust",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "4:51 PM. ROCKETZ's creators sell everything and vanish.\nThe chart goes vertical — straight down.\nTyler's 'account' has no record you ever existed.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam,
                        stat: StoryStat(value: "-99.7%", label: "ROCKETZ, five hours after launch")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's a rug pull — and you saw every warning sign\nfrom episodes one through five. No shame:\nnow the pattern lives in you, not in your wallet.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "hand.raised.fill",
                label: "\"Pass. I'll paper trade it.\"",
                sublabel: "Watch with fake money, learn for free",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "4:51 PM. ROCKETZ's creators vanish with the money.\nYour pretend $100? Pretend-gone — for free.\nTyler's very real paycheck didn't get that deal.",
                        mood: .triumph,
                        cily: .celebrating,
                        haptic: .success,
                        animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Season over, {name} — and look what saved you.\nNot luck. The ledger question. The earnings question.\nPosition sizing. Hype radar. YOU did that.",
                    variants: [
                        .money(.noIncomeYet):    "Season over, {name} — and you beat it before\nyour first dollar even showed up. When money comes,\nthe knowledge will already be waiting.",
                        .money(.partTimeJob):    "Season over, {name} — your savings survived a whole\nhype cycle untouched. Not luck: the ledger question,\nposition sizing, hype radar. YOU did that."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .maya,
                text: "tyler just asked ME for advice.\nME. the character development is INSANE.\nwhat do we even study next, geniuses?",
                mood: .hype,
                cily: .hype,
                haptic: .tap,
                animation: .push
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Crypto Zone: cleared. But money has more worlds —\nand the next one is already unlocking.\nThe crew will be there. Will you?",
            mood: .mystery,
            cily: .hype,
            haptic: .medium,
            animation: .reveal
        )
    )
}
