//
//  Story+WallStreet.swift
//  ecily
//
//  Story episodes for Wall Street. Keys must match Lesson.id values in World.swift.
//
//  Season arc: Maya gets $500 of gift money and wants to get rich by Friday.
//  Dev runs the numbers, Jordan has the scars and the proof, Cily lands every
//  lesson — and it all builds to the $10K paper-trading showdown (ws_10) and
//  the market-dip finale where Grandma's bonds save the season (ws_11).
//

import SwiftUI

enum WallStreetStories {

    static let episodes: [String: StoryEpisode] = [
        "ws_01": secretOwners,
        "ws_02": redTuesday,
        "ws_03": oneStockBet,
        "ws_04": timeMachine,
        "ws_05": taxFreeVault,
        "ws_06": freeMoneyEmail,
        "ws_07": fundMenu,
        "ws_08": perfectMoment,
        "ws_09": guaranteedWin,
        "ws_10": tenKShowdown,
        "ws_11": calmMoney
    ]

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 1 — ws_01 "What Is a Stock?"
    // A freshman owns part of Nike. The crew discovers ownership.
    // ─────────────────────────────────────────────────────────────────────
    private static let secretOwners = StoryEpisode(
        lessonID: "ws_01",
        episodeNumber: 1,
        title: "{Name} vs. The Secret Owners",
        tagline: "Somebody at your school owns a piece of Nike. Seriously.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Monday. Lunch table.\nMaya slams her tray down with breaking news.",
                    variants: [
                        .money(.allowanceGifts): "Monday. Lunch table.\nMaya — $500 of birthday money burning in her pocket —\nslams her tray down with breaking news.",
                        .money(.partTimeJob):    "Monday. Lunch table.\nYou're still tired from your weekend shift\nwhen Maya slams her tray down with breaking news."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya, text: "A FRESHMAN owns part of NIKE.\nLike. legally. OWNS it.\nHow is that even allowed??",
                mood: .hype, cily: .hype, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator, text: "He's not rich. He's not lying.\nHe bought one share. And one share makes you an owner.",
                mood: .mystery, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "1 share", label: "a real slice of a real company")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Companies get sliced into millions of pieces.\nEach piece is a stock. Buy one, you own that slice.",
                    variants: [
                        .age(.youngTeen): "Picture Nike cut into a billion tiny pieces.\nBuy one piece = you own a tiny bit of Nike.\nThat's a stock. That's the whole trick.",
                        .age(.olderTeen): "Equity is fractional ownership — a claim on earnings.\nThe company grows, your slice grows with it."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan, text: "I thought stocks were for guys in suits.\nThen I bought my first share at 18. From my phone.\nIn pajamas.",
                mood: .calm, cily: .happy, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .cily, text: "Here's the part nobody tells teens:\nshareholders aren't customers. They're OWNERS.\nWhen the company wins, owners win with it.",
                mood: .hype, cily: .hype, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Maya sighs: \"Cool for him, but stocks are for millionaires. I've got like $40.\" What do you tell her?",
            optionA: StoryChoiceOption(
                icon: "banknote", label: "\"Yeah, save up thousands first.\"", sublabel: "Investing is a rich-people door", isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator, text: "Maya shrugs and gives up on the whole idea.\nMonths pass. The door was open the entire time.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily, text: "That's the oldest myth in money.\nFractional shares mean $5 can make you an owner.\nThe door has no height requirement.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "chart.pie", label: "\"$40 can make you an owner.\"", sublabel: "Fractional shares — ownership starts small", isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya, text: "wait. WAIT.\nI can own a piece of the brands I already love??\nthis changes everything.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "You just crossed a line most people never do, {name} —\nfrom buying what companies sell\nto owning a piece of the companies.",
                    variants: [
                        .money(.noIncomeYet):    "No income yet, {name}? Doesn't matter.\nYou now know the secret most adults learn at 40:\nownership is a door, and it opens small.",
                        .money(.partTimeJob):    "Every shift you work earns dollars, {name}.\nNow you know dollars can buy ownership —\nand ownership can work shifts for YOU."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .dev, text: "One question though.\nWHERE do you buy a share? Who's selling?\nAnd who decides what it costs?",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator, text: "Next episode: the place where billions trade hands\nevery single day — and why prices never sit still.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 2 — ws_02 "The Stock Market"
    // Maya's first red day. Supply, demand, and not panicking.
    // ─────────────────────────────────────────────────────────────────────
    private static let redTuesday = StoryEpisode(
        lessonID: "ws_02",
        episodeNumber: 2,
        title: "{Name} vs. The Red Tuesday",
        tagline: "Prices move every second. Today they moved the wrong way.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Tuesday. 10:02 AM.\nMaya's brand-new share opens the day... red.",
                    variants: [
                        .money(.noIncomeYet):    "Tuesday. 10:02 AM.\nMaya's brand-new share — her whole birthday-money bet —\nopens the day... red.",
                        .money(.partTimeJob):    "Tuesday. 10:02 AM.\nThe share you and Maya both bought\nopens the day... red."
                    ]
                ),
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .maya, text: "MY SHARE IS DOWN 4%??\nWHO DO I CALL. IS THERE A MANAGER.\nI'VE OWNED IT FOR ONE DAY.",
                mood: .dread, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "-4.2%", label: "one perfectly ordinary Tuesday")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Nobody set that price. Everybody did.\nThe market is one giant auction —\nmore buyers push up, more sellers push down.",
                    variants: [
                        .age(.youngTeen): "Think of the school store.\nIf everyone wants the last cookie, the price climbs.\nIf nobody does, it drops. The market is that, with companies.",
                        .age(.olderTeen): "Exchanges like the NYSE run a continuous auction.\nEvery tick is buyers and sellers finding a price.\nNo villain. Just supply and demand."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily, text: "The auction runs 9:30 to 4, New York time.\nMillions of trades. Prices breathe in and out all day.\nA red morning is the market doing its job.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan, text: "My first red day, I panic-sold everything.\nThe price drifted right back within a month.\nMy loss was the only permanent part.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "Maya's thumb is hovering over the SELL button. What do you say?",
            optionA: StoryChoiceOption(
                icon: "figure.run", label: "\"Sell before it hits zero!\"", sublabel: "Trust the panic", isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator, text: "Maya sells. The dip was just noise —\nsellers outnumbered buyers for a few hours.\nHer loss is now the only thing that's locked in.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily, text: "That's the panic-sell trap.\nA falling price isn't an emergency —\nit's a question: did anything REAL change?",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "magnifyingglass", label: "\"Check the news, not the panic.\"", sublabel: "Prices are buyers vs. sellers, not verdicts", isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya, text: "ok so... no bad news. company's fine.\njust more sellers than buyers today.\nI'm. going. back. to. class.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "The market is a crowd, not a casino, {name}.\nOnce you know WHY prices move,\nred days lose their teeth.",
                    variants: [
                        .money(.allowanceGifts): "Gift money feels extra precious, {name} —\nbut now you know a dip isn't a theft.\nIt's just the crowd changing its mind for an afternoon.",
                        .money(.partTimeJob):    "You worked real shifts for that money, {name}.\nThat's exactly why this matters:\nknowing why prices move protects what you earned."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .dev, text: "Real talk though — picking WHICH company wins?\nEven the pros get that wrong constantly.\nWhat if you just... didn't have to pick?",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator, text: "Next episode: the lazy-genius move —\nowning 500 companies with a single purchase.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 3 — ws_03 "Index Funds"
    // Maya's "sure thing" vs. owning the whole market.
    // ─────────────────────────────────────────────────────────────────────
    private static let oneStockBet = StoryEpisode(
        lessonID: "ws_03",
        episodeNumber: 3,
        title: "{Name} vs. The One-Stock Bet",
        tagline: "Maya found a \"sure thing.\" There's no such thing.",
        coldOpen: [
            StoryBeat(
                speaker: .maya, text: "ok NEW PLAN.\neveryone at school is buying ONE stock.\nit literally cannot lose. I'm going all in.",
                mood: .hype, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Maya's entire savings.\nOne company. One ticket. No seatbelt.",
                    variants: [
                        .money(.noIncomeYet):    "Maya's entire birthday fund.\nOne company. One ticket. No seatbelt.\nYou've got a front-row seat to this one.",
                        .money(.partTimeJob):    "Two months of Maya's shift money.\nOne company. One ticket. No seatbelt.\nAnd she wants you to match her bet."
                    ]
                ),
                mood: .tension, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$200", label: "all of it, on one company")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Counter-offer: an index fund.\nOne purchase, you own ~500 companies at once.\nApple, Microsoft, Amazon... plus 497 backups.",
                    variants: [
                        .age(.youngTeen): "Counter-offer: an index fund.\nInstead of betting $100 on one horse,\nyou bet $1 on a hundred horses. Way safer.",
                        .age(.olderTeen): "Counter-offer: an S&P 500 index fund.\nInstant diversification, expense ratios near 0.04% —\nversus ~1% for the average stock-picking fund."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan, text: "I had a one-stock phase too.\nMy 'sure thing' missed earnings and dropped 30%.\nOne bad afternoon erased six months of saving.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .cily, text: "Here's the plot twist the pros hate:\nover 20+ years, most professional stock-pickers\nLOSE to the boring index. Boring wins.",
                mood: .mystery, cily: .thinking, haptic: .tick, animation: .reveal
            )
        ],
        choice: StoryChoice(
            prompt: "Maya's finger is on the buy button: $200 on the hype stock, or the index fund?",
            optionA: StoryChoiceOption(
                icon: "flame", label: "\"All in. It can't lose.\"", sublabel: "One company carries everything", isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator, text: "Three weeks later: bad earnings report.\nThe \"sure thing\" drops 30% in one afternoon.\nMaya's $200 is now $140.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam,
                        stat: StoryStat(value: "-$60", label: "one company's bad day = your bad day")
                    ),
                    StoryBeat(
                        speaker: .cily, text: "That's concentration risk.\nWhen you own one company, its problems are YOUR problems.\nOwn 500, and one bad day barely registers.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "square.grid.3x3.fill", label: "\"Own all 500 instead.\"", sublabel: "Diversify — no single company sinks you", isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya, text: "so I own Apple AND Microsoft AND Amazon\nAND like 497 other companies??\nwith ONE purchase?? why was I gambling.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "You don't have to find the needle, {name}.\nBuy the whole haystack —\nthat's the move billionaires tell their families to make.",
                    variants: [
                        .money(.noIncomeYet):    "First dollar you ever invest, {name},\nnow has a destination: the whole haystack.\nNo lucky guesses required.",
                        .money(.allowanceGifts): "Gift money doesn't come often, {name}.\nThe haystack move means you never\nhave to gamble it on one lucky guess."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift
            ),
            StoryBeat(
                speaker: .dev, text: "Wanna see something weirder than diversification?\nWhat 7% a year does to a teenager.\nBring a calculator. And maybe sit down.",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator, text: "Next episode: the time machine hiding in the math —\nwhy starting at {age} is a superpower.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 4 — ws_04 "Compound Interest"
    // The snowball. Time is the ingredient you can't buy back.
    // ─────────────────────────────────────────────────────────────────────
    private static let timeMachine = StoryEpisode(
        lessonID: "ws_04",
        episodeNumber: 4,
        title: "{Name} vs. The Time Machine",
        tagline: "The most powerful force in money is just... waiting.",
        stateFact: .minimumWage,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Thursday night. Dev has been quiet for an hour.\nThat's never good. Or it's VERY good.",
                    variants: [
                        .money(.allowanceGifts): "Thursday night. Dev has been quiet for an hour,\nrunning numbers on what your allowance\ncould secretly turn into.",
                        .money(.partTimeJob):    "Thursday night. Dev has been quiet for an hour,\nrunning numbers on one single hour of your wages."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .dev, text: "Found it. The cheat code.\n$100 a month from 18 to 65 at 7% average growth.\nGuess the ending. You won't.",
                mood: .hype, cily: .hype, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator, text: "Not a typo. Not a lottery.\nJust returns earning returns, for decades.",
                mood: .hype, cily: .hype, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$440,000", label: "$100/month, 18 to 65, at 7%")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "It snowballs. $1,000 at 7% earns $70.\nNext year you earn 7% on $1,070. Then on $1,144.\nThe snowball feeds itself.",
                    variants: [
                        .age(.youngTeen): "It's a snowball rolling downhill.\nYour money earns money. Then THAT money earns money.\nThe hill is long when you're {age}.",
                        .age(.olderTeen): "Rule of 72: divide 72 by your return rate.\nAt 7%, money doubles every ~10 years.\nAt {age}, you've got four or five doublings ahead."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily, text: "Quick {state} reality check: {statefact}\nA few hours of work, invested young,\ncan outgrow a whole paycheck invested late.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan, text: "My coworker started investing at 30 instead of 18.\nSame $100 a month. He ends up ~$260,000 behind.\nTwelve years of waiting. Quarter million gone.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "Maya: \"I'll start investing when I have REAL money. Like, adult money.\" What's the move?",
            optionA: StoryChoiceOption(
                icon: "clock.arrow.circlepath", label: "\"Yeah, wait for real money.\"", sublabel: "Small amounts can't matter... right?", isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator, text: "Fast-forward. \"Real money\" keeps moving the goalposts.\nEvery year of waiting deletes the snowball's\nBIGGEST years — the last ones.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily, text: "Starting small beats starting later. Every time.\nTime is the one ingredient\nno amount of money can buy back.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "tortoise.fill", label: "\"Start tiny. Start NOW.\"", sublabel: "Time multiplies small money into big money", isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya, text: "$10 a week. that's like... skipping one snack run.\nand the snowball gets my WHOLE life to roll??\nok teenage me is officially rich-people math.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "{Name}, you own the one thing\nbillionaires would pay anything for: decades.\nCompound interest turns your age into an unfair advantage.",
                    variants: [
                        .money(.noIncomeYet):    "{Name}, you don't even have income yet —\nwhich means your snowball gets the longest hill\nof anyone you know. That's the whole edge.",
                        .money(.partTimeJob):    "Every hour you work, {name}, you're not just earning —\nyou're buying snowball fuel\nwith the longest hill it will ever have."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .dev, text: "One problem with the snowball.\nThe tax man takes a scoop of the growth...\nunless you know about a certain account.",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator, text: "Next episode: the vault the tax man can't open —\nand yes, teens qualify.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 5 — ws_05 "Roth IRA"
    // Jordan discovers tax-free growth. The teen wealth cheat code.
    // ─────────────────────────────────────────────────────────────────────
    private static let taxFreeVault = StoryEpisode(
        lessonID: "ws_05",
        episodeNumber: 5,
        title: "{Name} vs. The Tax-Free Vault",
        tagline: "There's an account the tax man can't touch. Teens qualify.",
        stateFact: .incomeTax,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Sunday. Jordan shows up holding tax paperwork\nlike it personally insulted him.",
                    variants: [
                        .money(.noIncomeYet):    "Sunday. Jordan shows up holding tax paperwork\nlike it personally insulted him.\nYou haven't met taxes yet. Today you meet their nemesis.",
                        .money(.partTimeJob):    "Sunday. Jordan shows up holding tax paperwork —\nand you've seen those deduction lines\non your own pay stub."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .jordan, text: "So they tax my paycheck when I EARN it.\nThen they tax my investment gains when they GROW?\nTwice?? On the same money??",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator, text: "Then Dev slides one phone across the table.\nOn the screen: an account where the answer is...",
                mood: .mystery, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$0", label: "taxes on Roth IRA growth. Forever.")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "It's called a Roth IRA.\nYou put in money you already paid taxes on —\nand it grows tax-free for the rest of your life.",
                    variants: [
                        .money(.noIncomeYet):    "It's called a Roth IRA.\nIt needs EARNED income — so it unlocks with your first job.\nKnowing about it now puts you years ahead.",
                        .money(.partTimeJob):    "It's called a Roth IRA — and your job income\nis literally the key. Earned income is the requirement,\nand you already have it."
                    ]
                ),
                mood: .hype, cily: .hype, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "The math is rude. $1,000 in at 15,\ngrows to roughly $50,000 by retirement —\nand the tax man's share of that growth is zero.",
                    variants: [
                        .age(.olderTeen): "There's an annual contribution cap — IRS.gov has\nthe current number. And your contributions\ncan come back out penalty-free. It's not a money jail."
                    ]
                ),
                mood: .hype, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily, text: "Meanwhile, in {state}: {statefact}\nA Roth can't fix your paycheck —\nbut it makes your GROWTH untouchable.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Jordan has $500 of job money to invest. Regular brokerage account, or the Roth IRA?",
            optionA: StoryChoiceOption(
                icon: "rectangle.stack", label: "\"Regular account. Keep it simple.\"", sublabel: "Skip the special account", isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator, text: "It works... but every dollar of growth\nnow has a tax bill attached for life.\nDecades of compounding, with a permanent toll.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily, text: "Nothing broke — regular accounts are fine tools.\nBut with earned income and decades of runway,\nskipping the tax-free vault leaves real money behind.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "lock.shield", label: "\"Roth. Lock in tax-free.\"", sublabel: "Pay tax once, never on the growth", isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan, text: "Opened it in ten minutes. From my phone.\nFuture me just inherited a vault\nthe tax man doesn't have keys to.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Most adults discover the Roth at 35, {name}.\nYou found it at {age}.\nThat head start is worth more than any stock tip.",
                    variants: [
                        .money(.noIncomeYet):    "The day you earn your first dollar, {name},\nyou'll know exactly where it can live.\nMost adults take decades to learn that.",
                        .money(.allowanceGifts): "Allowance can't go in yet, {name} — earned income only.\nBut the day you get your first job,\nyou'll be ready before your first paycheck clears."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .jordan, text: "Oh — weird thing. My new job keeps emailing me\nabout a '401k match.' Sounds fake.\nNothing in life is free, right?",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator, text: "Next episode: the email Jordan almost deleted —\nand the free money hiding inside it.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 6 — ws_06 "401k & Employer Match"
    // Jordan almost deletes a 100% return.
    // ─────────────────────────────────────────────────────────────────────
    private static let freeMoneyEmail = StoryEpisode(
        lessonID: "ws_06",
        episodeNumber: 6,
        title: "{Name} vs. The Free Money Email",
        tagline: "Jordan almost deleted a 100% return.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Wednesday. Jordan's phone buzzes.\nSubject line: \"Enroll in your 401k — we match 4%.\"",
                    variants: [
                        .money(.noIncomeYet):    "Wednesday. Jordan's phone buzzes.\nSubject: \"Enroll in your 401k — we match 4%.\"\nOne day this email lands in YOUR inbox. Watch closely.",
                        .money(.partTimeJob):    "Wednesday. Jordan's phone buzzes.\nSubject: \"Enroll in your 401k — we match 4%.\"\nFull-time jobs come with fine print. Some of it pays YOU."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .medium, animation: .alert
            ),
            StoryBeat(
                speaker: .jordan, text: "\"We MATCH your contributions\"?\nNothing in this world is free.\nDeleting. Obvious scam.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .push
            ),
            StoryBeat(
                speaker: .dev, text: "DON'T. Jordan makes $40k.\nA 4% match is the company adding $1,600 a year —\nfree — just for him saving his own money.",
                mood: .hype, cily: .hype, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$1,600", label: "free money per year, almost deleted")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "A 401k is investing through your job —\nmoney goes in before taxes, grows for decades.\nAnd the match? That's part of your pay. Unclaimed.",
                    variants: [
                        .age(.youngTeen): "A 401k is a savings account through your job\nwhere the boss adds extra money for free.\nThe only rule: you have to save first.",
                        .age(.olderTeen): "Pre-tax contributions lower your taxable income now.\nThe match is a 100% instant return —\nno investment on Earth guarantees that."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .maya, text: "hold on. HOLD ON.\njobs just GIVE you investing money??\nand people say no to this?? on purpose??",
                mood: .hype, cily: .hype, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev, text: "People say no every day. \"Can't afford it.\"\nBut skipping the match is a pay cut\nyou volunteer for.",
                mood: .tension, cily: .worried, haptic: .tick, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "Jordan's enrollment form is open. Skip it for a bigger take-home check, or contribute enough to get the full match?",
            optionA: StoryChoiceOption(
                icon: "dollarsign.circle", label: "\"Skip it. Bigger paycheck now.\"", sublabel: "Take-home today beats retirement someday", isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator, text: "Jordan keeps a little more each month.\nAnd quietly leaves $1,600 a year on the table —\nplus every dollar it would've compounded into.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily, text: "That's the match trap — invisible money is easy to skip.\nRule of thumb: ALWAYS grab the full match first.\nIt's a 100% return before the market even moves.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "hands.clap", label: "\"Take every cent of the match.\"", sublabel: "Free money first, always", isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan, text: "Enrolled. 4% in, 4% matched.\nI just gave myself a raise\nby clicking a button. Wild.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "File this one away, {name}:\nwhen your job offer comes, read the benefits page\nbefore the salary line. The match is hidden pay.",
                    variants: [
                        .money(.noIncomeYet):    "Your first job offer is coming someday, {name}.\nNow you'll read it like an investor:\nsalary PLUS match. Most people only see the salary.",
                        .money(.partTimeJob):    "Part-time gigs rarely match, {name} —\nbut your first full-time offer will.\nNow you'll spot the hidden pay on page two."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .jordan, text: "Okay, enrolled. But now it wants me to PICK funds.\n\"ETF\"? \"Mutual fund\"? Expense ratios?\nThese are words designed to make me give up.",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator, text: "Next episode: two baskets, the same stocks inside —\nand a price difference that costs thousands.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 7 — ws_07 "ETFs vs Mutual Funds"
    // The fund menu. Same stocks, wildly different price tags.
    // ─────────────────────────────────────────────────────────────────────
    private static let fundMenu = StoryEpisode(
        lessonID: "ws_07",
        episodeNumber: 7,
        title: "{Name} vs. The Fund Menu",
        tagline: "Two baskets. Same stocks. Wildly different price tags.",
        coldOpen: [
            StoryBeat(
                speaker: .jordan, text: "This fund menu has FORTY options.\nHalf say ETF, half say mutual fund,\nand they all claim to be the smart one.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Dev finds two funds holding the SAME 500 companies.\nIdentical stocks. One charges 22 times more to hold them.",
                    variants: [
                        .money(.noIncomeYet):    "Dev finds two funds holding the SAME 500 companies.\nIdentical stocks — one charges 22x more.\nThis is the test every future investor faces.",
                        .money(.partTimeJob):    "Dev finds two funds holding the SAME 500 companies.\nIdentical stocks — one charges 22x more.\nThat difference comes out of YOUR shift money."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "0.03% vs 0.68%", label: "yearly fees — same stocks inside")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Both are baskets of stocks.\nETFs trade all day like a stock and run cheap.\nMutual funds trade once daily, often with higher fees.",
                    variants: [
                        .age(.youngTeen): "ETF = a pizza you can sell any slice of, anytime.\nMutual fund = whole pizza, sold once a day at closing.\nSame toppings. Different rules. Different price.",
                        .age(.olderTeen): "ETFs: intraday trading, low expense ratios, tax-efficient.\nMutual funds: auto-invest and fractional shares,\nbut watch for load fees and 0.5%+ expense ratios."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .maya, text: "so the basket is the same\nbut one basket has a TOLL BOOTH on it??\nwho's collecting the toll??",
                mood: .tension, cily: .worried, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily, text: "Fees compound exactly like returns do —\njust against you. A 1% fee sounds tiny.\nOver 30 years it can eat a chunk of your snowball.",
                mood: .tension, cily: .worried, haptic: .tick, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "Jordan narrows it to two: a famous manager's active fund charging 1%, or a broad index ETF charging 0.03%. Which gets his money?",
            optionA: StoryChoiceOption(
                icon: "star.circle", label: "\"The 5-star manager fund.\"", sublabel: "Pay for the famous name", isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator, text: "The manager is brilliant. The fee doesn't care.\nAfter costs, most active funds trail the index —\nand the 1% toll collects every single year, win or lose.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily, text: "That's the star-manager trap.\nYou can't control returns — you CAN control fees.\nCheck the expense ratio before the star rating.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "scissors", label: "\"Low-cost ETF. Cut the toll.\"", sublabel: "Same market, keep the fees", isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan, text: "0.03%. That's basically free.\nSame 500 companies, no toll booth.\nThe boring choice wins AGAIN. I'm sensing a theme.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Now you can read a fund menu, {name} —\nlook INSIDE the basket, then check the price tag.\nMost adults never learn to do either.",
                    variants: [
                        .money(.allowanceGifts): "Small money deserves low fees most of all, {name} —\na toll booth on $50 hurts more than on $50,000.\nYou now shop for funds like a pro.",
                        .money(.partTimeJob):    "You compare prices on everything else, {name} —\nshoes, tickets, food. Funds work the same way.\nSame stocks? Take the cheaper basket. Every time."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift
            ),
            StoryBeat(
                speaker: .dev, text: "You know WHAT to buy now. But WHEN?\nMarket's near a high... or about to drop?\nSpoiler: literally nobody knows. Not even the pros.",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator, text: "Next episode: the trick that beats waiting\nfor the \"perfect moment\" — because it never texts first.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 8 — ws_08 "Dollar Cost Averaging"
    // Everyone's waiting for the dip. The dip doesn't text first.
    // ─────────────────────────────────────────────────────────────────────
    private static let perfectMoment = StoryEpisode(
        lessonID: "ws_08",
        episodeNumber: 8,
        title: "{Name} vs. The Perfect Moment",
        tagline: "Everyone's waiting for the dip. The dip doesn't text first.",
        coldOpen: [
            StoryBeat(
                speaker: .maya, text: "I'm not buying yet. I'm WAITING.\nThe second the market crashes, I pounce.\nAny day now. Aaaany day.",
                mood: .tension, cily: .thinking, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "She said that three months ago.\nThe market drifted up the whole time she waited.\nThe pounce never came.",
                    variants: [
                        .money(.noIncomeYet):    "She said that three months ago.\nThe market drifted up while she waited.\nHer cash sat on the sidelines, doing nothing.",
                        .money(.partTimeJob):    "She said that three months ago.\nSix of your paychecks have landed since then.\nThe market drifted up while her cash sat still."
                    ]
                ),
                mood: .dread, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "3 months", label: "of waiting for a dip that didn't come")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "The fix is dollar cost averaging.\nSame amount, every month, no matter the price.\nPrices low? You buy MORE shares. High? Fewer. Automatic.",
                    variants: [
                        .age(.youngTeen): "The fix: invest the same small amount every month.\nWhen prices drop, your $20 buys more shares.\nWhen they rise, it buys fewer. The math averages out.",
                        .age(.olderTeen): "DCA removes timing risk entirely.\nFixed amount, fixed schedule — you automatically buy\nmore shares when cheap. No forecasting required."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan, text: "I tried timing the market once.\nBought the top, panic-sold the bottom.\nA robot on autopilot would've beaten me. Easily.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .cily, text: "Here's the secret: DCA isn't really math strategy.\nIt's FEELINGS strategy. It deletes the scariest question\nin investing — \"is now a good time?\"",
                mood: .calm, cily: .happy, haptic: .tick, animation: .reveal
            )
        ],
        choice: StoryChoice(
            prompt: "The market wobbles and drops 5%. Maya wants to pause her plan \"until it feels safe.\" What's the call?",
            optionA: StoryChoiceOption(
                icon: "pause.circle", label: "\"Pause until it feels safe.\"", sublabel: "Wait out the scary part", isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator, text: "\"Safe\" never sends a notification.\nMaya skips the months when shares were cheapest —\nthe exact months her plan was built for.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily, text: "That's the timing trap — even pros fail at it.\nA dip is when your fixed $50 buys MORE.\nThe plan only works if it runs through the weather.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "arrow.triangle.2.circlepath", label: "\"Let the autopilot run.\"", sublabel: "Dips mean your money buys more", isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya, text: "wait... the dip I was WAITING for is here\nand my auto-invest just bought the sale prices\nWITHOUT me touching anything?? autopilot supremacy.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "You just retired the worst question in investing, {name}.\nNot \"when do I buy?\" — just \"did my auto-invest run?\"\nBoring. Repeatable. Unbeatable for regular humans.",
                    variants: [
                        .money(.allowanceGifts): "Even allowance works on autopilot, {name} —\na fixed slice, every time, rain or shine.\nThe habit matters more than the amount.",
                        .money(.partTimeJob):    "Your paycheck already arrives on a schedule, {name}.\nNow your investing matches it — every payday,\na fixed slice goes in before you can overthink it."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator, text: "Then Maya's phone buzzes. Unknown account:\n\"GUARANTEED 20% monthly returns. Zero risk. Limited spots.\"",
            mood: .mystery, cily: .worried, haptic: .medium, animation: .alert
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 9 — ws_09 "Risk vs Reward"
    // The "guaranteed win" DM. Risk and reward are glued together.
    // ─────────────────────────────────────────────────────────────────────
    private static let guaranteedWin = StoryEpisode(
        lessonID: "ws_09",
        episodeNumber: 9,
        title: "{Name} vs. The Guaranteed Win",
        tagline: "Zero risk, huge returns. One of those is a lie. (Both.)",
        coldOpen: [
            StoryBeat(
                speaker: .maya, text: "GUYS. this account DMed me.\n\"guaranteed 20% returns EVERY MONTH.\"\nthis is it. this is my villain-origin wealth moment.",
                mood: .hype, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "For scale: the S&P 500 averages about 10%...\nper YEAR. This stranger promises double that monthly.\nGuaranteed. To a teenager. In her DMs.",
                    variants: [
                        .money(.noIncomeYet):    "For scale: the S&P 500 averages ~10% per YEAR.\nThis stranger promises double that monthly —\nto teens who haven't even gotten their first paycheck.",
                        .money(.partTimeJob):    "For scale: the S&P 500 averages ~10% per YEAR.\nThis stranger wants your actual shift money —\nand promises double the market's yearly return, monthly."
                    ]
                ),
                mood: .mystery, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "20%/month", label: "\"guaranteed.\" the market: ~10%/YEAR")
            ),
            StoryBeat(
                speaker: .dev, text: "\"Guaranteed\" and \"20%\" in the same sentence\nis how scams introduce themselves.\nIt's basically their handshake.",
                mood: .tension, cily: .thinking, haptic: .tap, animation: .push
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Here's the iron rule of money:\nrisk and reward are glued together.\nBig possible reward ALWAYS means big possible loss.",
                    variants: [
                        .age(.youngTeen): "The iron rule: safe money grows slow.\nFast money can vanish fast.\nAnyone promising fast AND safe is selling a story.",
                        .age(.olderTeen): "Risk and return are correlated — always.\nSavings: safe, slow. Stocks: volatile, ~10%/yr long-term.\n\"High return, zero risk\" violates the laws of finance."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan, text: "My friend sent $300 to a \"trading guru\" last year.\nScreenshots of profits, testimonials, the works.\nThe account vanished the day after he paid.",
                mood: .dread, cily: .worried, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .dev, text: "Real risk isn't bad, by the way. At {age},\ntime is on your side — you can ride out stock dips.\nThe ladder is real: cash, bonds, stocks. Pick your rung.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Maya's torn. Send $50 to \"test it out\" — or reply with one question first?",
            optionA: StoryChoiceOption(
                icon: "paperplane", label: "\"Send $50. Just a test.\"", sublabel: "Small enough to risk... right?", isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator, text: "The $50 \"triples\" on a fake dashboard overnight.\nThen the account asks for $200 to \"unlock withdrawals.\"\nThen it blocks her. The $50 was never coming back.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily, text: "No shame — these scams fool adults every day.\nThe tell was there from word one:\nguaranteed + huge return = the math of a lie.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "questionmark.bubble", label: "\"Ask: where's the return FROM?\"", sublabel: "Real investments can answer that", isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya, text: "I asked where the 20% comes from.\nthey said \"proprietary algorithm\" then BLOCKED ME.\nblocked!! for one question!! case closed.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "That one question is armor for life, {name}.\nEvery real investment can explain its risk.\nEvery scam changes the subject.",
                    variants: [
                        .money(.allowanceGifts): "Scammers love teens with gift money, {name} —\nsmall amounts, big dreams, no paper trail.\nNow you've got the one question they can't survive.",
                        .money(.partTimeJob):    "You trade real hours for that money, {name}.\nAnyone asking for it owes you a real answer\nabout risk. No answer? No money. Ever."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .dev, text: "Okay. Nine episodes of theory.\nTalk is cheap — Ecily's handing us each\n$10,000 in paper money. Portfolio battle. You in?",
                mood: .hype, cily: .hype, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator, text: "Next episode: the $10K showdown.\nEverything you've learned — one portfolio. No mercy.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 10 — ws_10 "Paper Trading Challenge"
    // The season's showdown. Everything learned, one portfolio.
    // ─────────────────────────────────────────────────────────────────────
    private static let tenKShowdown = StoryEpisode(
        lessonID: "ws_10",
        episodeNumber: 10,
        title: "{Name} vs. The $10K Showdown",
        tagline: "Everything you've learned. One portfolio. No real losses — yet.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Saturday. The group chat is ON FIRE.\nThe challenge is live: build a portfolio. Beat the crew.",
                    variants: [
                        .money(.noIncomeYet):    "Saturday. The group chat is ON FIRE.\nNo job required for this one — everyone gets\nthe same paper $10K. Pure skill. Pure bragging rights.",
                        .money(.partTimeJob):    "Saturday. The group chat is ON FIRE.\nFor once your shift money stays safe —\nthis battle runs on paper. Skill only."
                    ]
                ),
                mood: .hype, cily: .hype, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .dev, text: "Ten. Thousand. Paper. Dollars. Each.\nSame rules, same market, zero excuses.\nMay the best allocation win.",
                mood: .hype, cily: .hype, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$10,000", label: "paper money — your moves, real prices")
            ),
            StoryBeat(
                speaker: .maya, text: "I've already picked my strategy:\nALL TEN THOUSAND on one rocket stock 🚀\nsee you all from my yacht (paper yacht)",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .jordan,
                text: StoryText(
                    "Quick advice from someone who's lost real money:\ntrade like it's real, or you'll learn nothing.\nPaper losses should still sting a little.",
                    variants: [
                        .age(.youngTeen): "Advice from someone who's lost real money:\npretend every paper dollar is a real one.\nThat's how the practice actually counts.",
                        .age(.olderTeen): "Trade it like a real account: thesis first,\nallocation percentages, a rule for when you'd sell.\nDiscipline is the entire skill being tested here."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily, text: "Everything from this season is on the field:\ndiversification, low fees, steady buying, real risk math.\nThe market doesn't know it's a game. Play it straight.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Your $10K is loaded. Follow Maya all-in on the rocket stock — or build the boring, diversified machine?",
            optionA: StoryChoiceOption(
                icon: "flame.fill", label: "\"All-in on the rocket.\"", sublabel: "One bet, maximum drama", isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator, text: "Week one: the rocket drops 18% on one bad headline.\nYour whole portfolio swings with a single company's mood.\nMaya hasn't slept. It's been four days.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam,
                        stat: StoryStat(value: "-18%", label: "one stock = your entire scoreboard")
                    ),
                    StoryBeat(
                        speaker: .cily, text: "Feel that whiplash? That's concentration risk —\nin a game, it costs sleep. With real money, it costs futures.\nGood thing you got to feel it on paper first.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "square.grid.3x3.fill", label: "\"Build the boring machine.\"", sublabel: "Index core, small picks, real risk math", isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev, text: "Index fund core, a couple of small picks on top.\nThe market wobbles all week — your portfolio shrugs.\nBoring is undefeated. ANNOYINGLY undefeated.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Look at what just happened, {name} —\nyou built a real portfolio with a real strategy.\nThis is the investor version of you. It fits.",
                    variants: [
                        .money(.noIncomeYet):    "No income yet, {name} — and you just out-built\nhalf the adults on the internet.\nWhen real money arrives, the skills are already here.",
                        .money(.allowanceGifts): "Today it's paper, {name}. But the strategy you built\nworks at $50 just like it works at $10,000.\nScale changes. Skill doesn't."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .narrator, text: "Then — week two. The WHOLE market drops 3% in a day.\nEvery portfolio in the chat bleeds red.\nEveryone's... except Jordan's grandma's?",
                mood: .mystery, cily: .worried, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator, text: "Season finale: the calm money.\nWhat does Grandma know that Wall Street forgot?",
            mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 11 — ws_11 "Bonds" — SEASON FINALE
    // The market shook. Grandma's bonds barely flinched.
    // ─────────────────────────────────────────────────────────────────────
    private static let calmMoney = StoryEpisode(
        lessonID: "ws_11",
        episodeNumber: 11,
        title: "{Name} vs. The Calm Money",
        tagline: "The market shook. One kind of investment barely flinched.",
        coldOpen: [
            StoryBeat(
                speaker: .maya, text: "EVERYTHING IS RED.\nmy paper portfolio. dev's. jordan's. yours.\nthe whole MARKET is having a moment.",
                mood: .dread, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .jordan, text: "Not everything. I checked Grandma's account for her.\nMarket's down 3%... she's barely down at all.\nShe's mostly in bonds. She's literally making tea.",
                mood: .mystery, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "-3.1%", label: "the market. Grandma's bonds: barely moved")
            ),
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "One question hangs over the season finale:\nwhat does Grandma know that the group chat doesn't?",
                    variants: [
                        .money(.noIncomeYet):    "One question hangs over the season finale:\nhow is the calmest investor in this story\nthe one who's never opened a trading app?",
                        .money(.partTimeJob):    "One question hangs over the season finale:\nyou work for every dollar — so why does Grandma's\nmoney sleep better than yours?"
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Bonds flip the script: instead of OWNING a company,\nyou LEND money — to a government or a business.\nThey pay you interest, then pay you back. That's the deal.",
                    variants: [
                        .age(.youngTeen): "A bond is an IOU you get PAID for.\nLend the US government $1,000 for ten years,\ncollect interest every year, get your $1,000 back.",
                        .age(.olderTeen): "Bond mechanics: face value, coupon rate, maturity.\nTreasuries are the safest asset on Earth.\nCredit ratings — AAA down to junk — price the default risk."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev, text: "Trade-off's the same iron rule as always:\nsafer than stocks, so they grow slower.\nNot better. Not worse. A different tool for a different job.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan, text: "And here's Grandma's actual secret:\nshe needs her money SOON. We don't.\nHer timeline picks her tools. Ours picks ours.",
                mood: .calm, cily: .thinking, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "Grandma asks the crew: she has savings she'll need in just 3 years. Stocks for growth — or keep it mostly in bonds?",
            optionA: StoryChoiceOption(
                icon: "chart.line.uptrend.xyaxis", label: "\"Stocks! Growth always wins.\"", sublabel: "More return is always better", isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator, text: "Stocks CAN drop 20% in a bad year —\nand stay down for a few more.\nGrandma's 3-year clock doesn't have \"a few more.\"",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily, text: "That's the timeline trap. Risk isn't one-size-fits-all —\nit depends on WHEN you need the money.\nAt {age}, decades absorb dips. At 70, bonds do.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "shield.checkered", label: "\"Bonds. Her clock is short.\"", sublabel: "Match the investment to the timeline", isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan, text: "Grandma approves. Steady interest, money there\nthe exact year she needs it. Meanwhile we stay in stocks —\nbecause our clock runs for decades. Everybody wins.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Season finale, {name}. Look how far you came —\nyou walked in asking what a stock even is.\nYou're walking out with a portfolio brain.",
                    variants: [
                        .money(.noIncomeYet):    "Season finale, {name} — and you did it all\nbefore your first paycheck even exists.\nWhen it arrives, it's joining a trained mind.",
                        .money(.partTimeJob):    "Season finale, {name}. Every shift you work now\nfeeds a system you actually understand —\nstocks for the long game, calm money for the short."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .dev, text: "Stocks, funds, snowballs, vaults, bonds.\nWall Street: completed it.\nSo... what's left to learn? (Oh, you sweet summer child.)",
                mood: .hype, cily: .hype, haptic: .tap, animation: .drift
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator, text: "Wall Street is conquered. But money has more worlds —\nand the next one is already loading...",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )
}
