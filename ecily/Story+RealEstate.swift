//
//  Story+RealEstate.swift
//  ecily
//
//  Story episodes for Real Estate ("The Move-Out Season").
//  Season arc: Jordan announces he's moving out — and the crew gets pulled
//  into the whole housing ladder: rent vs buy → mortgages → down payments →
//  equity → his first apartment → thinking like the landlord.
//  Keys must match Lesson.id values in World.swift (re_01…re_06).
//

import SwiftUI

enum RealEstateStories {

    static let episodes: [String: StoryEpisode] = [
        "re_01": foreverQuestion,
        "re_02": halfMillionHouse,
        "re_03": sixtyThousandWall,
        "re_04": invisiblePiggyBank,
        "re_05": fourteenPageLease,
        "re_06": landlordsSecret
    ]

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 1 — re_01 "Renting vs Buying"
    // Concept: rent vs buy is math, not morals — time horizon decides.
    // Arc: Jordan announces he's moving out; the family chat goes to war.
    // ─────────────────────────────────────────────────────────────────────
    private static let foreverQuestion = StoryEpisode(
        lessonID: "re_01",
        episodeNumber: 1,
        title: "{Name} vs. The Forever Question",
        tagline: "\"Renting is throwing money away.\" Is it, though?",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Sunday. 6:12 PM. Family dinner.\nJordan drops the bomb: \"I'm moving out.\"",
                    variants: [
                        .money(.noIncomeYet):    "Sunday. 6:12 PM. Family dinner.\nYour cousin Jordan drops a bomb: \"I'm moving out.\"",
                        .money(.partTimeJob):    "Sunday. 6:12 PM.\nYou're counting shift money when Jordan drops it:\n\"I'm moving out.\""
                    ]
                ),
                mood: .hype,
                cily: .hype,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "DONT RENT. rent is THROWING MONEY AWAY.\nmy mom says buying is the only smart move.\neveryone knows this??",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "The whole table nods along.\nExcept one person, quietly doing the math.",
                mood: .mystery,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "$1,500/mo", label: "rent — \"wasted\"... or is it?")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Buying isn't free either.\nSelling a house costs 6-8% in fees.\nMove too soon and THAT'S the wasted money.",
                    variants: [
                        .age(.youngTeen): "Here's the secret nobody at the table knows:\nselling a house costs 6-8% in fees.\nBuy then move fast = you lose money.",
                        .age(.olderTeen): "Transaction costs run 6-8% of the price.\nThat's why buying usually needs 5+ years\njust to break even against renting."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Buying builds equity. Renting buys flexibility.\nNeither is \"throwing money away\" —\nthe real question is how long you'll stay.",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My coworker bought a place, then got\na job offer two cities away in year two.\nThe selling fees ate everything she'd built.",
                mood: .tension,
                cily: .worried,
                haptic: .tap,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Jordan figures he'll stay in this city about 3 years. The table is chanting \"BUY.\" What do you say?",
                variants: [
                    .money(.noIncomeYet): "Jordan figures he'll stay about 3 years. The whole family is chanting \"BUY.\" Everyone turns to you. What do you say?",
                    .money(.partTimeJob): "Jordan figures he'll stay about 3 years. The table chants \"BUY\" — and one day this will be YOUR call. What do you say?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "house.fill",
                label: "\"Buy. Rent is burning money.\"",
                sublabel: "Ownership always wins, right?",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Fast-forward the math: buy at $300k,\nmove in year 3. Selling fees alone: ~$21,000.\nMore than a year of rent — gone in one signature.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam,
                        stat: StoryStat(value: "-$21,000", label: "6-8% selling costs on a 3-year stay")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's the \"rent is wasted\" trap.\nShort stay? Renting was the smart money all along.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "calendar",
                label: "\"Three years? Rent.\"",
                sublabel: "Run the time math first",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Correct. Under ~5 years, fees beat equity.\nRent, invest the difference,\nand buy when you'll actually stay put.",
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
                    "Rent vs buy isn't morals, {name} — it's math.\nTime is the variable. You just out-argued the\nentire dinner table with one number.",
                    variants: [
                        .money(.noIncomeYet):    "Rent vs buy isn't morals, {name} — it's math.\nYou're years from this choice, and you already\nknow more than most of that dinner table.",
                        .money(.allowanceGifts): "Rent vs buy isn't morals, {name} — it's math.\nTime is the variable — and you'll walk into\nyour first lease already knowing it."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .jordan,
            text: "Okay but humor me... I opened a mortgage\ncalculator for a $250k house.\nWhy does it say HALF A MILLION DOLLARS?",
            mood: .mystery,
            cily: .thinking,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 2 — re_02 "How Mortgages Work"
    // Concept: PITI, amortization front-loads interest, rate sensitivity,
    // fixed vs ARM. Arc: Jordan's calculator screenshot breaks the chat.
    // ─────────────────────────────────────────────────────────────────────
    private static let halfMillionHouse = StoryEpisode(
        lessonID: "re_02",
        episodeNumber: 2,
        title: "{Name} vs. The Half-Million-Dollar House",
        tagline: "The sticker says $250k. The truth says $539,640.",
        stateFact: .incomeTax,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "11:48 PM. The group chat lights up.\nJordan sent one screenshot. No caption.",
                    variants: [
                        .money(.noIncomeYet):    "11:48 PM. The group chat lights up.\nJordan's mortgage screenshot. No caption.\nEveryone's waiting for someone to explain it.",
                        .money(.partTimeJob):    "11:48 PM. You're back from a closing shift\nwhen Jordan's screenshot hits the chat.\nNo caption. Just a horrifying number."
                    ]
                ),
                mood: .mystery,
                cily: .thinking,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: "A $250k house. 6% rate. 30 years.\nTotal paid by the end:",
                mood: .tension,
                cily: .worried,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "$539,640", label: "$289,640 of it is pure interest")
            ),
            StoryBeat(
                speaker: .maya,
                text: "THATS A SCAM RIGHT.\nthats literally DOUBLE the house.\nwho agreed to this system??",
                mood: .dread,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Not a scam — amortization.\nIn year one, 80%+ of each payment is interest.\nThe bank gets paid first. For years.",
                    variants: [
                        .age(.youngTeen): "It's called amortization.\nEarly on, most of each payment is interest —\nthe bank's slice comes out first, for years."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "And the payment isn't just the loan.\nPITI: Principal, Interest, Taxes, Insurance.\nHeads up for {state}: {statefact}",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Wildest part? Rate shopping.\nOne point higher on a $300k loan is\nhundreds more a month — for 30 straight years.",
                mood: .tension,
                cily: .thinking,
                haptic: .tap,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Jordan finds an ad: \"Slash your payment! Adjustable rate — way lower than fixed!\" He's tempted. What's your read?",
                variants: [
                    .money(.partTimeJob): "Jordan finds an ad: \"Slash your payment! Adjustable rate!\" You'll see this exact ad someday too. What's your read?",
                    .money(.noIncomeYet): "Jordan finds an ad: \"Slash your payment! Adjustable rate — way lower!\" He asks the chat. You answer first. What's your read?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "bolt.fill",
                label: "\"Lower payment! Take it.\"",
                sublabel: "Grab the cheaper teaser rate",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "ARM = Adjustable Rate Mortgage.\nThe \"low\" rate is temporary. When it adjusts up,\nthe payment jumps — ready or not.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "ARMs aren't evil — they're a bet on the future.\nJust never take one because the FIRST number\nlooked friendly. Read what it becomes.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "lock.fill",
                label: "\"What's it adjust TO?\"",
                sublabel: "Fixed = the payment never surprises you",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "Asked. The \"low\" rate lasts 5 years,\nthen floats with the market. Fixed it is —\nI'd rather know my number for 30 years.",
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
                    "A mortgage stops being scary once you can read it.\nThe bank bets most people never do the math.\nYou just did, {name}.",
                    variants: [
                        .money(.noIncomeYet): "A mortgage stops being scary once you can read it.\nMost adults sign without doing this math.\nYou did it at {age}, {name}.",
                        .money(.partTimeJob): "A mortgage stops being scary once you can read it.\nThe biggest loan of your life, decoded\nbefore you ever sign one, {name}."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .jordan,
            text: "One problem left. The down payment.\nWhere exactly do normal people\nget SIXTY THOUSAND DOLLARS?",
            mood: .mystery,
            cily: .thinking,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 3 — re_03 "Down Payments"
    // Concept: 20% is a lever not a law — 3% / 3.5% FHA / 0% options exist,
    // PMI is the tradeoff. Arc: the wall turns out to have doors in it.
    // ─────────────────────────────────────────────────────────────────────
    private static let sixtyThousandWall = StoryEpisode(
        lessonID: "re_03",
        episodeNumber: 3,
        title: "{Name} vs. The $60,000 Wall",
        tagline: "Everyone says you need 20% down. Almost nobody checks.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Jordan's notes app. One line, typed and deleted\nfour times: \"20% of $300k = ...\"",
                    variants: [
                        .money(.allowanceGifts): "Jordan's notes app. One line:\n\"20% of $300k = ...\"\nYour whole savings jar suddenly feels tiny.",
                        .money(.partTimeJob):    "Jordan's notes app. One line:\n\"20% of $300k = ...\"\nYou do the shifts-to-dollars math. It hurts."
                    ]
                ),
                mood: .tension,
                cily: .thinking,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: "He finishes the math.",
                mood: .dread,
                cily: .worried,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "$60,000", label: "20% down on a $300k house")
            ),
            StoryBeat(
                speaker: .maya,
                text: "sixty THOUSAND?? upfront??\nok dream over. nobody we know has that.\nhomeownership is canceled.",
                mood: .dread,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Plot twist: 20% isn't a law.\nConventional loans go down to 3%.\nFHA is 3.5%. VA and USDA can be 0%.",
                    variants: [
                        .age(.youngTeen): "Plot twist: 20% isn't a rule.\nSome loans need just 3% down.\n$9,000 instead of $60,000. Doors, not walls.",
                        .age(.olderTeen): "20% is a lever, not a law.\n3% conventional, 3.5% FHA, 0% VA/USDA.\nMany states even run first-time buyer assistance."
                    ]
                ),
                mood: .hype,
                cily: .hype,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "The catch is PMI — mortgage insurance.\nUnder 20% down, you pay roughly 0.5-1% extra\nper year until you build 20% equity.",
                mood: .calm,
                cily: .thinking,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My coworker did FHA: $8,750 down on $250k.\nShe pays the insurance premium, sure —\nbut she's IN, building equity instead of waiting.",
                mood: .calm,
                cily: .happy,
                haptic: .tap,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya's big idea: \"Drain your emergency fund to hit 20% and dodge PMI!\" Jordan looks at you. Smart or trap?",
                variants: [
                    .money(.partTimeJob): "Maya's big idea: \"Drain the emergency fund to hit 20% and dodge PMI!\" You know what an empty account feels like. Smart or trap?",
                    .money(.noIncomeYet): "Maya's big idea: \"Jordan should empty his emergency fund to hit 20% and dodge PMI!\" Sounds clever. Is it?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "arrow.down.circle.fill",
                label: "\"Yes — kill the PMI.\"",
                sublabel: "Empty every account for 20%",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Month two: the water heater dies.\nRepair bill: $1,800. Savings: $0.\nThe fix goes on a credit card at 24%.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam,
                        stat: StoryStat(value: "$0", label: "left when the water heater died")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "PMI is a known, smallish cost.\nAn empty emergency fund is an unknown, huge one.\nNever trade your cushion for a percentage.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "shield.fill",
                label: "\"Keep the cushion.\"",
                sublabel: "Smaller down, accept PMI, stay safe",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Right call. Houses break things on purpose,\nI'm pretty sure. PMI also drops off\nonce you hit 20% equity. The cushion doesn't.",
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
                    "The $60,000 wall has doors in it, {name}.\nMore down = cheaper loan. Less down = in sooner.\nKnowing the tradeoff IS the superpower.",
                    variants: [
                        .money(.allowanceGifts): "The $60,000 wall has doors in it, {name}.\nEvery dollar you save now is a brick\nthrough one of those doors later.",
                        .money(.partTimeJob): "The $60,000 wall has doors in it, {name}.\nStart a down-payment habit now and\nfuture-you walks through years early."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .dev,
            text: "Here's the part nobody told Maya:\nevery mortgage payment Jordan ever makes,\nhe's secretly paying... himself.",
            mood: .mystery,
            cily: .thinking,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 4 — re_04 "Building Equity"
    // Concept: equity = value − balance; forced savings + appreciation;
    // don't treat the house like an ATM. Arc: the coworker's exit check.
    // ─────────────────────────────────────────────────────────────────────
    private static let invisiblePiggyBank = StoryEpisode(
        lessonID: "re_04",
        episodeNumber: 4,
        title: "{Name} vs. The Invisible Piggy Bank",
        tagline: "She sold her condo and walked out with a check. From WHERE?",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Jordan's coworker — the FHA one — just sold.\nFive years in. She left the closing\nholding a check that didn't make sense.",
                    variants: [
                        .money(.noIncomeYet):    "Jordan's coworker just sold her condo.\nFive years in. She walked out with a check\nbigger than anything you've ever counted.",
                        .money(.partTimeJob):    "Jordan's coworker just sold her condo.\nFive years in. The check she walked out with?\nMore than years of your paychecks combined."
                    ]
                ),
                mood: .mystery,
                cily: .thinking,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Bought at $300k with $60k down.\nFive years of payments. Value now: $330k.\nHer slice of the building:",
                mood: .hype,
                cily: .hype,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "$90,000", label: "equity — up from $60k, while she just... lived there")
            ),
            StoryBeat(
                speaker: .maya,
                text: "WAIT. she made 30 GRAND by paying her own bills??\nis the house a piggy bank???\nwhy did nobody SAY this",
                mood: .hype,
                cily: .hype,
                haptic: .warning,
                animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Equity = home value minus mortgage balance.\nIt grows two ways: payments shrink the loan,\nappreciation grows the value. Both at once.",
                    variants: [
                        .age(.youngTeen): "Equity is the part of the home you truly own.\nEvery payment buys a little more of it.\nIf the home's value rises, it grows even faster."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Think of it as forced savings.\nRent leaves your hands forever — a mortgage\npayment partly boomerangs back as ownership.",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "It compounds quietly, too. On average,\nhomeowners end up with around 40x\nthe net worth of renters. Forty. Times.",
                mood: .hype,
                cily: .hype,
                haptic: .tap,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "The coworker's bank calls: \"Unlock your equity! Cash-out refinance — treat yourself!\" She asks Jordan's crew what you'd do.",
                variants: [
                    .money(.allowanceGifts): "Her bank calls: \"Unlock your equity! Cash out — treat yourself!\" Free money... right? She asks what you'd do.",
                    .money(.partTimeJob): "Her bank calls: \"Unlock your equity! Cash out — treat yourself!\" You know how hard money is to earn. What's your call?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "sparkles",
                label: "\"Cash out. Treat yourself!\"",
                sublabel: "The equity is just sitting there",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Cash-out refi: she borrows her equity back,\nresets the 30-year clock, and pays interest\non the vacation for decades.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's turning a piggy bank into an ATM.\nEquity can back real needs — but spending it\non wants un-saves years of forced savings.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "chart.line.uptrend.xyaxis",
                label: "\"Let it keep growing.\"",
                sublabel: "Equity works hardest left alone",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Yep. She let it ride — and it became\nthe down payment on her next place.\nEquity rolling into equity. That's the ladder.",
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
                    "That's the invisible piggy bank, {name}.\nOwnership pays you back slowly, then suddenly.\nNow you know where the check came from.",
                    variants: [
                        .money(.noIncomeYet): "That's the invisible piggy bank, {name}.\nYou can't open one yet — but you just learned\nwhere wealth quietly comes from.",
                        .money(.partTimeJob): "That's the invisible piggy bank, {name}.\nEvery dollar you save toward a future down\npayment is a deposit into it early."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Meanwhile: Jordan just got approved\nfor his first apartment.\nThe lease is fourteen pages long.",
            mood: .mystery,
            cily: .thinking,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 5 — re_05 "First Apartment Budget"
    // Concept: true cost = rent + everything else; 30% rule; deposits.
    // Arc: Jordan's signing day — pen hovering over page fourteen.
    // ─────────────────────────────────────────────────────────────────────
    private static let fourteenPageLease = StoryEpisode(
        lessonID: "re_05",
        episodeNumber: 5,
        title: "{Name} vs. The Fourteen-Page Lease",
        tagline: "The rent is $1,200. The apartment costs way more.",
        stateFact: .minimumWage,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Saturday. 10:02 AM. The apartment tour.\nExposed brick. Big windows. Jordan is GONE.",
                    variants: [
                        .money(.noIncomeYet):    "Saturday. 10:02 AM. The apartment tour.\nExposed brick. Big windows. Jordan is GONE.\nOne day this tour is yours — watch closely.",
                        .money(.partTimeJob):    "Saturday. 10:02 AM. The apartment tour.\nExposed brick. Big windows. You catch yourself\npicturing YOUR name on a lease like this."
                    ]
                ),
                mood: .hype,
                cily: .hype,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Rent's $1,200 and I bring home $1,800.\nSix hundred to spare, every month.\nEasy math. Where do I sign?",
                mood: .hype,
                cily: .worried,
                haptic: .tap,
                animation: .drift,
                stat: StoryStat(value: "$1,200", label: "the rent — but is that the COST?")
            ),
            StoryBeat(
                speaker: .dev,
                text: "Quick question before the pen comes out.\nDid you add... literally everything else?",
                mood: .tension,
                cily: .thinking,
                haptic: .warning,
                animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Utilities $100. Groceries $200. Phone $50.\nInternet $50. Transport $100. Fun $100.\nReal monthly cost: $1,800. Your ENTIRE check.",
                    variants: [
                        .age(.youngTeen): "Utilities. Groceries. Phone. Internet. Bus fare.\nAdd it all up: about $1,800 a month —\nJordan's whole paycheck. Not $1,200. All of it."
                    ]
                ),
                mood: .tension,
                cily: .worried,
                haptic: .tap,
                animation: .push
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "The 30% rule: rent should stay under\n~30% of gross income. {statefact}\nDo the hours-to-rent math before you sign.",
                    variants: [
                        .money(.partTimeJob): "The 30% rule: rent should stay under\n~30% of gross income. {statefact}\nCount how many of YOUR shifts equal one rent.",
                        .money(.allowanceGifts): "The 30% rule: rent should stay under\n~30% of gross income. {statefact}\nAt {minwage}/hr, rent like this is a LOT of hours."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .maya,
                text: "also page 9?? security deposit = TWO months rent.\nplus moving truck. plus renters insurance.\njordan u need like $3,000 just to get KEYS",
                mood: .tension,
                cily: .worried,
                haptic: .tap,
                animation: .alert
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "The landlord clicks her pen: \"Someone else wants it by noon.\" Jordan looks at you. Sign now, or budget first?",
                variants: [
                    .money(.partTimeJob): "The landlord clicks her pen: \"Someone else wants it by noon.\" One day this pressure is aimed at you. Sign now, or budget first?",
                    .money(.noIncomeYet): "The landlord clicks her pen: \"Someone else wants it by noon.\" Jordan freezes and looks at you. Sign now, or budget first?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "signature",
                label: "\"Sign! You'll figure it out.\"",
                sublabel: "Exposed brick waits for no one",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Month two. The 19th of the month.\nJordan's account: $11. Dinner: cereal.\nThe brick is still exposed. So is the budget.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam,
                        stat: StoryStat(value: "$11", label: "left — twelve days before payday")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Rent fit the paycheck. LIFE didn't.\nBudget the whole month, not just the lease —\nthen the 19th stops being scary.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "list.bullet.rectangle",
                label: "\"Run the FULL budget.\"",
                sublabel: "Every cost on paper before the pen",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "Ran it. Solo, this place eats 100% of my pay.\nWith a roommate? Totally works —\nAND I keep an emergency fund. Deal.",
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
                speaker: .narrator,
                text: StoryText(
                    "Two weeks later: keys. A roommate named Sam.\nA budget taped inside a kitchen cabinet —\nin {name}'s handwriting, technically.",
                    variants: [
                        .money(.noIncomeYet): "Two weeks later: keys. A roommate named Sam.\nA budget taped inside the cabinet — the one\n{name} helped build. Your first save of the season.",
                        .money(.partTimeJob): "Two weeks later: keys. A roommate named Sam.\nAnd in your notes app: a draft budget\nfor YOUR first place. {Name}'s turn is coming."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .jordan,
            text: "Housewarming thought: my landlord owns\nFOUR units in this building.\nSo... who's actually paying her mortgage?",
            mood: .mystery,
            cily: .thinking,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 6 — re_06 "Real Estate Investing" (SEASON FINALE)
    // Concept: REITs, house hacking, scam-spotting; the ladder completes.
    // Arc: the landlord's secret — tenants pay her mortgages. Season wraps.
    // ─────────────────────────────────────────────────────────────────────
    private static let landlordsSecret = StoryEpisode(
        lessonID: "re_06",
        episodeNumber: 6,
        title: "{Name} vs. The Landlord's Secret",
        tagline: "Four tenants. Four rent checks. Zero mystery — once you see it.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "First of the month. Four tenants hit \"send\"\non rent. The landlord's mortgage?\nPaid before she finishes her coffee.",
                    variants: [
                        .money(.noIncomeYet):    "First of the month. Four tenants hit \"send\"\non rent. Jordan watches it click into place:\nother people are paying her mortgage.",
                        .money(.partTimeJob):    "First of the month. Four rent payments land.\nYou know how long $1,200 takes to EARN.\nShe collects four of them — by 9 AM."
                    ]
                ),
                mood: .mystery,
                cily: .thinking,
                haptic: .medium,
                animation: .reveal,
                stat: StoryStat(value: "4×", label: "rent checks covering ONE owner's costs")
            ),
            StoryBeat(
                speaker: .jordan,
                text: "That's the whole secret, isn't it.\nWe pay rent. Rent pays her loans.\nThe building pays HER. Every month.",
                mood: .tension,
                cily: .thinking,
                haptic: .tap,
                animation: .push
            ),
            StoryBeat(
                speaker: .maya,
                text: "GUYS. we pool our money and BUY A BUILDING.\ni'm serious. i have $137 and a dream.\nwho's in??",
                mood: .hype,
                cily: .hype,
                haptic: .warning,
                animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Smaller version exists: house hacking.\nBuy a duplex, live in one unit, rent the other.\nYour tenant covers most of YOUR mortgage.",
                    variants: [
                        .age(.olderTeen): "House hacking: buy a duplex, live in half,\nrent the other half. Tenant covers most of the\nmortgage while you build equity nearly free."
                    ]
                ),
                mood: .hype,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Even smaller: a REIT. About $100 buys a slice\nof hundreds of properties — malls, towers,\nwarehouses. Dividends, zero clogged toilets.",
                    variants: [
                        .money(.allowanceGifts): "Even smaller: a REIT. Birthday-money sized —\naround $100 buys a slice of hundreds of\nproperties. Dividends, zero clogged toilets.",
                        .money(.partTimeJob): "Even smaller: a REIT. One shift's pay buys\na slice of hundreds of properties.\nDividends, zero clogged toilets."
                    ]
                ),
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "So the ladder's real: rent smart,\nbuy when the time math works, build equity,\nthen make property pay YOU. Whole season, one map.",
                mood: .hype,
                cily: .hype,
                haptic: .tap,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya found an ad: \"GUARANTEED 25% returns! Exclusive real estate fund — spots closing TONIGHT!\" Her finger is on \"invest.\" Say something.",
                variants: [
                    .money(.partTimeJob): "Maya found an ad: \"GUARANTEED 25% returns! Spots close TONIGHT!\" She's about to send real money — the kind you earn in shifts. Say something.",
                    .money(.noIncomeYet): "Maya found an ad: \"GUARANTEED 25% returns! Spots close TONIGHT!\" Her $137 is on the line and she's asking YOU. Say something."
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "flame.fill",
                label: "\"25%?! Get in NOW.\"",
                sublabel: "Guaranteed plus urgent = jackpot?",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Hold up — I read the fine print.\nNo company address. Withdrawals \"locked\nfor 24 months.\" Reviews: all posted this week.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "\"Guaranteed returns\" + a countdown clock\n= the oldest trap in money. Real investing\nnever needs you to panic. Scams always do.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "tortoise.fill",
                label: "\"Guaranteed = run.\"",
                sublabel: "Start small, boring, and real",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "ok deleting the app. DELETED.\nputting my $137 in a boring real REIT instead.\nfuture landlord maya: patient era.",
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
                speaker: .narrator,
                text: "Season finale. Jordan's apartment, pizza boxes,\nthe budget still taped in the cabinet.\nA toast — \"to paying ourselves first.\"",
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "You walked the whole ladder, {name}:\nrent smart → borrow smart → own → invest.\nMost adults never see the map. You drew it.",
                    variants: [
                        .money(.noIncomeYet): "You walked the whole ladder before earning\nyour first paycheck, {name}. When the money\ncomes, the map will already be in your pocket.",
                        .money(.partTimeJob): "You walked the whole ladder, {name} — and\nyou're already on rung one, earning and saving.\nThe rest is just time and the math you now know."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .tap,
                animation: .drift
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "But here's the thing about money...\nthe biggest moves never start in a bank account.\nThey start in your head. Next season: the mindset.",
            mood: .mystery,
            cily: .hype,
            haptic: .medium,
            animation: .reveal
        )
    )
}
