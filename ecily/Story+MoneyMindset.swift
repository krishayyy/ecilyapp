//
//  Story+MoneyMindset.swift
//  ecily
//
//  Story episodes for Money Mindset. Keys must match Lesson.id values in
//  World.swift (Curriculum.mindset). Season arc: "Mind Games" — Maya's raise,
//  the drop, the someday car, the scam, the guru, and the plan that ties it
//  all together. Episode order follows the world's lesson order:
//  mm_01…mm_05, mm_07, mm_08, mm_09, mm_10, then mm_06 (the finale).
//

import SwiftUI

enum MoneyMindsetStories {

    static let episodes: [String: StoryEpisode] = [
        "mm_01": brainGlitch,
        "mm_02": invisibleRaise,
        "mm_03": theDrop,
        "mm_04": somedayCar,
        "mm_05": neverEnoughVoice,
        "mm_07": noRefundPolicy,
        "mm_08": silentTax,
        "mm_09": bigBoard,
        "mm_10": finTokGuru,
        "mm_06": fullPicture
    ]

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 1 — mm_01 "Behavioral Finance"
    // Loss aversion: Maya's practice portfolio dips and her brain screams
    // SELL. The concept that resolves it: losses feel 2x worse than gains.
    // ─────────────────────────────────────────────────────────────────────
    private static let brainGlitch = StoryEpisode(
        lessonID: "mm_01",
        episodeNumber: 1,
        title: "{Name} vs. The Brain Glitch",
        tagline: "Your brain is lying to you about money. Right now.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Tuesday. 9:31 AM.\nThe practice portfolios you and Maya built are up 6%.",
                    variants: [
                        .money(.noIncomeYet):    "Tuesday. 9:31 AM.\nMaya's practice portfolio is up 6%. She won't stop talking about it.",
                        .money(.allowanceGifts): "Tuesday. 9:31 AM.\nMaya put her birthday money logic into a practice portfolio. Up 6%.",
                        .money(.partTimeJob):    "Tuesday. 9:31 AM.\nThe practice portfolio you built from shift-money math is up 6%."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tick, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "ITS RED. ITS ALL RED.\nWe're down 8% since lunch??\nSELL. SELL EVERYTHING.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Same screen. Same numbers.\nBut something in her head just flipped a switch.",
                mood: .mystery, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "-8%", label: "and her brain says it's an emergency")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "It's called loss aversion.\nLosing $20 hurts about twice as much\nas finding $20 feels good.",
                    variants: [
                        .age(.youngTeen): "It's called loss aversion.\nLosing $20 stings way harder\nthan finding $20 feels good.",
                        .age(.olderTeen): "Loss aversion — Kahneman and Tversky.\nLosses register roughly 2x stronger than gains.\nYour portfolio app exploits that daily."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My first year investing, I sold the first dip.\nWatched it recover the next month — without me.\nThe fear was real. The emergency wasn't.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .cily,
                text: "Fear isn't information.\nIt's a 200,000-year-old alarm going off\nin a market that's existed for 400.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Maya's thumb is hovering over the sell button. The dip is at -8%. What do you tell her?",
            optionA: StoryChoiceOption(
                icon: "arrow.down.right.circle",
                label: "\"Sell. Stop the bleeding.\"",
                sublabel: "Obey the alarm in your head",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Maya sells everything at the bottom.\nThree weeks later the dip fully recovers.\nHer loss is the only permanent thing.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's loss aversion winning.\nThe dip was temporary. Selling made it forever.\nName the feeling, and it loses its grip.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "brain.head.profile",
                label: "\"Feel the fear. Don't obey it.\"",
                sublabel: "Name the bias before acting",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "ok so my brain is just... dramatic.\nThree weeks later: fully recovered.\nI almost paid real fake money for that panic.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push, celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "You just caught your brain mid-glitch, {name}.\nMost adults never learn that move.",
                    variants: [
                        .money(.noIncomeYet):    "You spotted the glitch before Maya did, {name}.\nWhen real money shows up, you'll already be immune.",
                        .money(.partTimeJob):    "You earn real money, {name} — which means\nyour brain will run this exact glitch on you. Now you'll see it coming."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift, celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: Maya gets a raise.\nWatch the extra money vanish without a single bad decision.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 2 — mm_02 "Lifestyle Inflation"
    // Maya's raise from $12 to $15/hr evaporates into upgrades. The 50%
    // rule resolves it: save half of every raise automatically.
    // ─────────────────────────────────────────────────────────────────────
    private static let invisibleRaise = StoryEpisode(
        lessonID: "mm_02",
        episodeNumber: 2,
        title: "{Name} vs. The Invisible Raise",
        tagline: "She makes more money than ever. She has less than before.",
        stateFact: .minimumWage,
        coldOpen: [
            StoryBeat(
                speaker: .maya,
                text: StoryText(
                    "GUESS WHO GOT A RAISE.\n$12 to $15 an hour. I'm basically rich.\nFirst stop: better everything.",
                    variants: [
                        .money(.partTimeJob): "GUESS WHO GOT A RAISE.\n$12 to $15 an hour — same week as your bump.\nFirst stop: better everything."
                    ]
                ),
                mood: .hype, cily: .hype, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: "One month later.\nMaya checks her savings.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .push
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Bigger paychecks. Same balance.\nNothing was stolen. Everything was upgraded.",
                mood: .dread, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "+$0.00", label: "saved since the raise")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Lifestyle inflation. Expenses rise to meet income.\nNew phone plan, daily boba, premium everything —\nthe raise got spent before she noticed.",
                    variants: [
                        .age(.youngTeen): "It's called lifestyle inflation.\nMore money came in, so more money went out.\nThe raise got eaten by tiny upgrades.",
                        .age(.olderTeen): "Parkinson's Law, income edition:\nexpenses expand to fill the paycheck.\nHigher income, identical net worth."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Quick {state} check: {statefact}\nRaises above that floor are where wealth starts —\nif they don't evaporate.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My first big raise, I upgraded my apartment,\nmy car, my food. Net result: same broke, nicer couch.\nA person making six figures can still live check to check.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "Maya's next raise is coming in the fall. She asks you how to handle it this time.",
            optionA: StoryChoiceOption(
                icon: "sparkles",
                label: "\"Upgrade your life. You earned it.\"",
                sublabel: "Let spending grow with income",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Premium plan, new case, extra takeout.\nSix months later: bigger income, zero progress.\nThe couch is nicer, though.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Upgrades feel amazing for about two weeks —\nthen they're just the new normal.\nThat's hedonic adaptation. The raise deserved better.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "arrow.triangle.branch",
                label: "\"Auto-save half, enjoy half.\"",
                sublabel: "Split every raise before you feel it",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "Half auto-saves the day it hits.\nI literally don't see it. Can't spend invisible money.\nAnd I STILL get more boba than before??",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push, celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "You lived without the raise yesterday, {name}.\nKeep living without half of it — forever.\nThat's the whole trick.",
                    variants: [
                        .money(.noIncomeYet):    "Your first raise hasn't happened yet, {name} —\nwhich means you get to set the rule before the money arrives.\nHalf saved, automatically. Forever.",
                        .money(.allowanceGifts): "Allowance bump, birthday cash, first paycheck —\nsame rule works for all of it, {name}.\nHalf saved before you feel it."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift, celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Friday: the sneaker restock drops at 10 AM sharp.\nMaya has exactly $100 and exactly one decision.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 3 — mm_03 "Delayed Gratification"
    // The sneaker drop vs. the $100 that could become $2,500. Waiting —
    // made automatic, not willpower-based — resolves the tension.
    // ─────────────────────────────────────────────────────────────────────
    private static let theDrop = StoryEpisode(
        lessonID: "mm_03",
        episodeNumber: 3,
        title: "{Name} vs. The Drop",
        tagline: "Ten minutes until the restock. A lifetime in the balance.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Friday. 9:50 AM.\nTen minutes to the restock everyone's been waiting on.",
                    variants: [
                        .money(.noIncomeYet):    "Friday. 9:50 AM.\nThe restock drops in ten. Maya's been refreshing since 9.",
                        .money(.allowanceGifts): "Friday. 9:50 AM.\nYou've got birthday money burning. The restock drops in ten.",
                        .money(.partTimeJob):    "Friday. 9:50 AM.\nA week of shifts in your account. The restock drops in ten."
                    ]
                ),
                mood: .hype, cily: .hype, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "I NEED them. Need. Not want.\nThey're $100 and they will complete me\nas a person.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert,
                stat: StoryStat(value: "$100", label: "or, invested at {age}, $2,500+ by retirement")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "That $2,500 number isn't a trick.\nIt's the same $100 — you just let time work on it.\nWaiting is the one skill that predicts wealth.",
                    variants: [
                        .age(.youngTeen): "Same $100, two endings:\nspent today, or grown 25x by the time you retire.\nThe only difference is waiting.",
                        .age(.olderTeen): "Hyperbolic discounting — your brain overprices NOW.\nThe marshmallow study tracked it for decades:\nthe kids who could wait kept winning."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Waiting isn't suffering.\nIt's deciding on purpose instead of on impulse.\nYou can still buy the shoes — consciously.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "I use a 48-hour rule for anything over $50.\nHalf the time the want just... evaporates.\nThe other half, I buy it guilt-free. Win either way.",
                mood: .calm, cily: .thinking, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "9:59 AM. Maya's card is loaded in checkout. She looks at you: \"Smash buy or...?\"",
            optionA: StoryChoiceOption(
                icon: "bolt.fill",
                label: "\"Smash buy. YOLO.\"",
                sublabel: "Take the now-reward, every time",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Three weeks later: scuffed, in the closet,\nnext to the hoodie from last month's drop.\nThe hype had a shorter life than the laces.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "No shame — your brain is built to want NOW.\nThat's exactly why the 48-hour rule exists:\nit makes waiting automatic instead of heroic.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "hourglass",
                label: "\"48-hour rule. Then decide.\"",
                sublabel: "Make future-you the default",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "update: it's Sunday and i forgot they existed.\nThe $100 went to my car fund instead.\nwho even AM i.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push, celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "You didn't beat the impulse with willpower, {name}.\nYou beat it with a rule. Rules don't get tired.",
                    variants: [
                        .money(.noIncomeYet): "When your own money starts flowing, {name},\nthe 48-hour rule will already be installed.\nRules don't get tired. Willpower does.",
                        .money(.partTimeJob): "Every shift you work earns a choice, {name}:\nspend it on impulse, or spend it on purpose.\nThe rule makes 'on purpose' the default."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift, celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Maya's car fund has $100 and zero plan.\nNext episode: why 'saving for a car' isn't actually a goal.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 4 — mm_04 "Financial Goal Setting"
    // "Saving for a car" vs. a number, a deadline, and a monthly target.
    // Reverse-engineering the goal resolves the episode.
    // ─────────────────────────────────────────────────────────────────────
    private static let somedayCar = StoryEpisode(
        lessonID: "mm_04",
        episodeNumber: 4,
        title: "{Name} vs. The Someday Car",
        tagline: "A dream without a number is just a wish with a steering wheel.",
        coldOpen: [
            StoryBeat(
                speaker: .maya,
                text: "Official announcement: I'm saving for a car.\nIt's going to be SO clean.\nThis is my whole personality now.",
                mood: .hype, cily: .hype, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .dev,
                text: "Cool. How much does it cost?\nBy when? How much per month?",
                mood: .tension, cily: .thinking, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Maya's answer, verbatim:\n\"...vibes?\"",
                mood: .mystery, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$0/mo", label: "the official savings rate of 'vibes'")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "'Save money' isn't a goal — it's a mood.\nA goal has a number, a deadline,\nand a monthly target you can actually hit.",
                    variants: [
                        .money(.noIncomeYet):    "'Save money' isn't a goal — it's a mood.\nA real goal has a number and a deadline,\neven before the income shows up.",
                        .money(.allowanceGifts): "'Save money' isn't a goal — it's a mood.\nA real goal turns allowance and birthday cash\ninto a number with a deadline."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Reverse-engineer it.\n$2,400 car in 12 months = $200 a month.\nCan't hit $200? Change the car or the timeline — not the math.",
                    variants: [
                        .age(.youngTeen): "Work backwards.\n$240 AirPods by Christmas = $30 a month for 8 months.\nSuddenly the dream has instructions.",
                        .age(.olderTeen): "Reverse-engineer with the horizon in mind:\nunder a year, it lives in a high-yield savings account.\nDivide the target by the months. That's the whole plan."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My car took 14 months to buy.\nI knew it would — month one, I did the division.\nA deadline you chose never feels like a punishment.",
                mood: .calm, cily: .happy, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "Maya has to pick a savings strategy for the car fund. Which one do you back?",
            optionA: StoryChoiceOption(
                icon: "tray",
                label: "\"Save whatever's left over.\"",
                sublabel: "No target, no schedule, pure hope",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Three months of 'whatever's left over.'\nTotal saved: $19. There's never anything left over.\nLeftovers are where goals go to nap.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's not a Maya problem — it's a design problem.\nPay the goal first, on a schedule,\nand 'left over' becomes the fun money instead.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "target",
                label: "\"Number ÷ months. Automate it.\"",
                sublabel: "Specific, measurable, time-boxed",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "$200 a month, auto-moved on payday.\nMonth three: $600 and a countdown I can SEE.\nThe car has a date now. It's real.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push, celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Dreams need numbers, {name}.\nThe moment you divide by months,\na wish turns into a schedule.",
                    variants: [
                        .money(.noIncomeYet): "Dreams need numbers, {name} —\nand you can run the math before the income exists.\nThat's how you'll know exactly what your first job buys.",
                        .money(.partTimeJob): "Your paycheck already shows up on a schedule, {name}.\nGive your goals one too,\nand the two schedules do the work for you."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift, celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Jordan's roommate just said the quiet thing out loud:\n\"Why bother? People like us never have money anyway.\"",
            mood: .mystery, cily: .worried, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 5 — mm_05 "Scarcity vs Abundance"
    // The "never enough" voice. The reframe — money is a learnable skill,
    // not a fixed sentence — resolves the episode.
    // ─────────────────────────────────────────────────────────────────────
    private static let neverEnoughVoice = StoryEpisode(
        lessonID: "mm_05",
        episodeNumber: 5,
        title: "{Name} vs. The Never-Enough Voice",
        tagline: "The most expensive thing you can own is a belief.",
        coldOpen: [
            StoryBeat(
                speaker: .jordan,
                text: "My roommate said something last night\nthat I can't stop thinking about:\n\"Why bother saving? People like us never have money.\"",
                mood: .tension, cily: .worried, haptic: .warning, animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "You've heard that voice before.\nMaybe in a kitchen. Maybe in your own head.",
                    variants: [
                        .money(.noIncomeYet):    "You've heard that voice before.\nIt sounds reasonable. It's also a trap with good manners.",
                        .money(.partTimeJob):    "You've heard that voice before —\nusually right after a paycheck that vanished too fast."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .heavy, animation: .slam
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "That's scarcity mindset — and it's not a character flaw.\nResearch shows money stress eats the very brainpower\nyou'd use to fix the money stress.",
                    variants: [
                        .age(.youngTeen): "That's called scarcity mindset.\nWorrying about money actually uses up the brainpower\nyou'd need to fix the money problem. It's a loop.",
                        .age(.olderTeen): "Mullainathan and Shafir measured it:\nfinancial scarcity consumes cognitive bandwidth,\nwhich degrades every decision after it. The loop is real — and breakable."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: "Scarcity thinking makes expensive choices feel safe.\nLottery tickets. Payday loans. Never opening the bill.\nThe fear of being broke keeps people broke.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Here's the flip side: 'I don't have money YET,\nbut I'm learning how it works.'\nSame bank account. Completely different future.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "The roommate doubles down at dinner: \"Saving is pointless on our kind of money.\" Jordan looks at you. Your move?",
            optionA: StoryChoiceOption(
                icon: "cloud.rain",
                label: "\"Honestly... they're right.\"",
                sublabel: "Accept the sentence as final",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Believe nothing can change, and nothing does.\nNo plan gets made. No skill gets learned.\nThe prediction quietly grades itself correct.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Scarcity isn't wrong about today —\nit's wrong about tomorrow.\nOne is a fact. The other is a choice.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "leaf",
                label: "\"Money's a skill, not a salary.\"",
                sublabel: "Treat it as learnable, not fated",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "The roommate got quiet. Then: \"...a skill?\"\nWe spent an hour on goals at the kitchen table.\nFirst auto-save got set up at 11 PM.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push, celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Every lesson you finish here, {name},\nhands brainpower back to you.\n'Not yet' is a plan. 'Never' is a prison. You picked the plan.",
                    variants: [
                        .money(.noIncomeYet):    "No income yet, {name} — and it doesn't matter.\nThe mindset gets built before the money arrives.\n'Not yet' is a plan. 'Never' is a prison.",
                        .money(.allowanceGifts): "Small money plus the right mindset, {name},\nbeats big money plus the wrong one.\n'Not yet' is a plan. 'Never' is a prison."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift, celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Meanwhile, Maya's phone buzzes: \"$59.99 charged.\"\nA company she's never heard of just told her 'no refunds.'\nThey picked the wrong teen.",
            mood: .mystery, cily: .worried, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 6 — mm_07 "Know Your Consumer Rights"
    // A sketchy 'free trial' charges Maya $59.99 and refuses a refund.
    // The chargeback + CFPB complaint resolve it.
    // ─────────────────────────────────────────────────────────────────────
    private static let noRefundPolicy = StoryEpisode(
        lessonID: "mm_07",
        episodeNumber: 6,
        title: "{Name} vs. The No-Refund Policy",
        tagline: "The company said no. The federal government says ask again.",
        coldOpen: [
            StoryBeat(
                speaker: .maya,
                text: "A 'free trial' I cancelled WEEKS ago\njust charged me $59.99??\nSupport says 'no refunds.' Then they stopped replying.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert,
                stat: StoryStat(value: "-$59.99", label: "from Maya's car fund")
            ),
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "That money came out of the car fund.\nMost people would eat the loss right here.\nMost people don't know what you're about to learn.",
                    variants: [
                        .money(.allowanceGifts): "That's three months of allowance, gone in one charge.\nMost people would eat the loss right here.\nMost people don't know what you're about to learn.",
                        .money(.partTimeJob):    "That's most of a shift, gone in one charge.\nMost people would eat the loss right here.\nMost people don't know what you're about to learn."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .heavy, animation: .slam
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: "Three referees protect your money:\nthe CFPB for banks and credit, the FTC for scams,\nand your state's attorney general for local stuff. All free.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "And there's a faster weapon: the chargeback.\nCall the card issuer, dispute the charge,\nand suddenly the company has to prove its case.",
                    variants: [
                        .age(.youngTeen): "And there's a faster move: the chargeback.\nThe card company can pull the money back\nand make the merchant explain itself.",
                        .age(.olderTeen): "Faster weapon: the chargeback.\nFile with the issuer, merchant gets 45 days to respond.\nFor clear fraud, the win rate is very high — it's a right, not a favor."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "A wrong item sat on my credit report for a year\nbecause I assumed fighting it was hopeless.\nOne dispute letter. Thirty days. Gone. Federal law, baby.",
                mood: .calm, cily: .happy, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "Maya's drafting an angry one-star review and calling it done. What's the actual play?",
            optionA: StoryChoiceOption(
                icon: "hand.wave",
                label: "\"Eat the $60. Move on.\"",
                sublabel: "Rant in the reviews, keep the loss",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The review gets four likes.\nThe company keeps the $59.99 —\nand keeps running the same trial on the next kid.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Reviews vent. Regulators act.\nA complaint at cfpb.gov is free, takes ten minutes,\nand companies answer because the referee is watching.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "shield.lefthalf.filled",
                label: "\"Chargeback. Then CFPB complaint.\"",
                sublabel: "Use the rights you already have",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "UPDATE: chargeback filed in ten minutes.\nTwo weeks later — $59.99 back in the car fund.\nI feel like a federal agent.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push, celebration: .sparkle,
                        stat: StoryStat(value: "+$59.99", label: "recovered — for free")
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Companies count on people not knowing the rules, {name}.\nYou know them now. That changes every fight you'll ever have.",
                    variants: [
                        .money(.noIncomeYet): "You haven't been charged wrongly yet, {name} —\nbut the day it happens, you'll already know the playbook.\nThat's ten minutes that protects you for life.",
                        .money(.partTimeJob): "You work real hours for that money, {name}.\nNobody gets to take it with a fake 'no refunds' policy.\nNow you know exactly who to call."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift, celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: Maya's usual boba order just got pricier.\nNobody at the shop raised the price. Something bigger did.",
            mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 7 — mm_08 "How the Economy Affects Your Money"
    // Inflation hits the boba budget; a scary recession headline tempts a
    // panic move. The Fed/inflation playbook resolves the episode.
    // ─────────────────────────────────────────────────────────────────────
    private static let silentTax = StoryEpisode(
        lessonID: "mm_08",
        episodeNumber: 7,
        title: "{Name} vs. The Silent Tax",
        tagline: "Nobody voted for it. Everybody pays it.",
        stateFact: .incomeTax,
        coldOpen: [
            StoryBeat(
                speaker: .maya,
                text: "My EXACT same boba order\nis $1.25 more than last year.\nSame cup. Same straw. WHO did this.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Nobody at the shop raised the price. Not really.\nSomething much bigger reached into the menu —\nand into every wallet in the country at once.",
                    variants: [
                        .money(.allowanceGifts): "Your allowance didn't shrink. It buys less anyway.\nSomething much bigger reached into the menu —\nand into every wallet in the country at once.",
                        .money(.partTimeJob):    "Your wage didn't drop. It buys less anyway.\nSomething much bigger reached into the menu —\nand into every paycheck in the country at once."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$108", label: "what last year's $100 of groceries cost at 8% inflation")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "That's inflation — the silent tax.\nWhen it runs hot, the Federal Reserve raises rates:\nborrowing gets pricier, spending cools, prices calm down.",
                    variants: [
                        .age(.youngTeen): "That's inflation — the silent tax.\nPrices creep up, so the same money buys less.\nThe Federal Reserve raises rates to cool it down.",
                        .age(.olderTeen): "Inflation — the silent tax.\nThe Fed hikes rates to fight it, and everything moves:\nsavings APY up, mortgage rates up, stock valuations squeezed."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "It cuts both ways: higher rates also mean\nyour savings account finally pays real interest.\nAnd a {state} bonus: {statefact}",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "When rates jumped, my friend's dream-house payment\nwent up $600 a month. Same house, same loan size.\nThe economy is personal — it just doesn't text first.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "A headline screams RECESSION COMING. Maya wants to yank her whole car fund and practice portfolio 'to be safe.' Call it.",
            optionA: StoryChoiceOption(
                icon: "figure.run",
                label: "\"Pull everything. Hide.\"",
                sublabel: "Panic now, regret on schedule",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "She sells low and goes full mattress-mode.\nThe recovery comes — they always have —\nand inflation quietly eats the hidden cash the whole time.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Headlines are sirens, not instructions.\nThe playbook is boring on purpose:\ncash cushion, no panic-selling, keep investing through it.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "shield.checkered",
                label: "\"Cushion up. Hold steady.\"",
                sublabel: "The boring recession playbook",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "Cash cushion: built. Investments: untouched.\nInvestors who held through the 2020 crash\nwere whole within a year. The siren lied. AGAIN.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push, celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "The economy was never background noise, {name} —\nit was always in your cup, your wage, your savings rate.\nNow you can read it instead of just paying it.",
                    variants: [
                        .money(.noIncomeYet): "The economy already touches you, {name} —\nthe cup, the prices, the family budget.\nNow you can read it instead of just feeling it.",
                        .money(.partTimeJob): "Every shift you work, the economy sets the terms, {name} —\nyour wage, your prices, your savings APY.\nNow you can read the field instead of just playing on it."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift, celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Jordan just dumped every bill, stub, and goal onto one table.\nNext episode: turning seven lessons into one plan.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 8 — mm_09 "Build Your Financial Plan"
    // Jordan's kitchen-table reckoning. The financial order of operations
    // turns scattered pieces into one working plan.
    // ─────────────────────────────────────────────────────────────────────
    private static let bigBoard = StoryEpisode(
        lessonID: "mm_09",
        episodeNumber: 8,
        title: "{Name} vs. The Big Board",
        tagline: "Every piece is on the table. Time to make them one machine.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Sunday night. Jordan's kitchen table.\nPay stubs. A credit card statement. The goal list.\nEverything you've all learned — in a pile, not a plan.",
                    variants: [
                        .money(.noIncomeYet):    "Sunday night. Jordan's kitchen table.\nPay stubs, a card statement, the goal list.\nJordan called you over because you 'know this stuff now.'",
                        .money(.partTimeJob):    "Sunday night. Jordan's kitchen table.\nJordan's pile — and next to it, your own pay stubs.\nEverything you've learned, in a pile. Not yet a plan."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .jordan,
                text: "I've got pieces. Good pieces, even.\nSavings here, a goal there, the card... over there.\nNone of it talks to each other.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .push,
                stat: StoryStat(value: "0 of 6", label: "plan pieces actually connected")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "A plan is just an order of operations:\nbudget first, then a $1,000 emergency fund,\nthen kill high-interest debt, then invest. In that order.",
                    variants: [
                        .age(.youngTeen): "A plan is just steps in order:\nbasic budget, then a $1,000 emergency fund,\nthen pay off expensive debt, then invest. Each step unlocks the next.",
                        .age(.olderTeen): "Order of operations: budget, $1k emergency fund,\nemployer match (instant 100% return), high-interest debt,\nthen Roth IRA. Skipping steps is how plans collapse."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: "The order isn't a vibe — it's math.\nThe emergency fund is what stops one cracked phone screen\nfrom torching the whole investment plan.",
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Jordan wants to skip straight to investing — \"that's where the growth is.\" Emergency fund: $0. What do you say?",
            optionA: StoryChoiceOption(
                icon: "chart.line.uptrend.xyaxis",
                label: "\"Skip ahead. Invest it all.\"",
                sublabel: "Growth first, safety net never",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Month two: Jordan's phone screen shatters.\nNo cushion — so the repair goes on the card at 24%,\nand the shiny new investments get sold at a loss to cover it.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's why the order exists.\nEach step is armor for the one after it.\nBoring steps first — so the exciting ones survive.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "list.number",
                label: "\"Steps in order. No skipping.\"",
                sublabel: "Budget, cushion, debt, then invest",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "Cushion funded by month three.\nThen the screen cracked — and it was an errand, not a crisis.\nPaid cash. Plan didn't even flinch.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push, celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Look at the table now, {name}.\nSame pieces — but they're connected, in order, automatic.\nThat's not a pile anymore. That's a machine.",
                    variants: [
                        .money(.noIncomeYet):    "You just helped build a real plan, {name} —\nbefore you've earned your first paycheck.\nWhen the income starts, the machine is already waiting.",
                        .money(.allowanceGifts): "Your money may be small today, {name},\nbut the machine you just learned scales with it.\nSame order of operations at $20 a month or $2,000."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift, celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "11:58 PM. The group chat lights up.\nA stranger with 2M followers: \"My students make $10k a MONTH.\"\nMaya is already typing \"should we??\"",
            mood: .mystery, cily: .worried, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 9 — mm_10 "Finding Trustworthy Financial Info"
    // The FinTok guru. The conflict-of-interest check and primary sources
    // resolve the episode.
    // ─────────────────────────────────────────────────────────────────────
    private static let finTokGuru = StoryEpisode(
        lessonID: "mm_10",
        episodeNumber: 9,
        title: "{Name} vs. The FinTok Guru",
        tagline: "Two million followers. Zero credentials. One question that ends it.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "The video has 2 million views.\nRented sports car. Stacks of cash. A countdown timer.\n\"Banks HATE this. Course closes at midnight.\"",
                    variants: [
                        .money(.allowanceGifts): "The video has 2 million views.\nRented sports car. Stacks of cash. A countdown timer.\nThe course costs five months of your allowance.",
                        .money(.partTimeJob):    "The video has 2 million views.\nRented sports car. Stacks of cash. A countdown timer.\nThe course costs more than your last paycheck."
                    ]
                ),
                mood: .mystery, cily: .worried, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "ok but what if it's REAL though.\nHe says his students make $10k a month.\nIt's only $97. that's basically free money math.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert,
                stat: StoryStat(value: "$97", label: "for advice with a countdown timer on it")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "One question kills most of these:\ndoes this person make money when YOU follow the advice?\nAffiliate links, referral codes, course sales — that's marketing, not advice.",
                    variants: [
                        .age(.youngTeen): "One question kills most of these:\ndoes he get paid when YOU click?\nIf yes, that's an ad wearing an advice costume.",
                        .age(.olderTeen): "Run the conflict-of-interest audit:\naffiliate links, paid placements, commissions on referrals.\nThen check FINRA BrokerCheck — real advisors have a paper trail."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Real sources don't need countdown timers.\nIRS.gov, CFPB, SEC.gov — boring, free, and accountable.\nCredentials you can verify: CFP, CPA, CFA.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "A guy from my old job bought a $200 'wealth course.'\nIt was recycled free advice plus links that paid the guru.\nThe only student getting rich was the teacher.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "The timer says 00:14:59. Maya's finger is on the buy button. What's the move?",
            optionA: StoryChoiceOption(
                icon: "timer",
                label: "\"Buy it before it closes!\"",
                sublabel: "Trust the urgency, skip the check",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The course: twelve videos of free-online basics,\nplus 'exclusive' referral links that pay him, not her.\nThe countdown? Reset at midnight. It always resets.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Urgency is a sales tool, not a fact.\nReal knowledge doesn't expire at midnight —\nand the $97 lesson is one you only need once.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "magnifyingglass",
                label: "\"Run the guru check first.\"",
                sublabel: "Credentials, conflicts, primary sources",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "Credentials: none. Income: course sales + referral codes.\nHis 'strategy' is on a government site. For free.\nI almost paid $97 to get advertised at.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push, celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Three questions, {name} — who profits, what credentials,\nwhere's the primary source. Ask them every time,\nand no guru on any app can touch your money.",
                    variants: [
                        .money(.noIncomeYet): "Your money is coming, {name} — and the gurus know it.\nThree questions: who profits, what credentials, where's the source.\nArmor up before the income arrives.",
                        .money(.partTimeJob): "You work real shifts for that money, {name}.\nThree questions protect every dollar of it:\nwho profits, what credentials, where's the primary source."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift, celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "One episode left this season.\nTime to lay out everything you've learned —\nand see exactly how far ahead you really are.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 10 — mm_06 "The Full Picture" (season finale, special lesson)
    // The crew looks back at the whole arc. Knowledge → action resolves
    // the season; the cliffhanger teases the next world generically.
    // ─────────────────────────────────────────────────────────────────────
    private static let fullPicture = StoryEpisode(
        lessonID: "mm_06",
        episodeNumber: 10,
        title: "{Name} vs. The Full Picture",
        tagline: "Season finale. No villain left — except the gap between knowing and doing.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: "One season ago: a red screen, a vanishing raise,\na $97 guru, and a kitchen table covered in pieces.\nLook who's still standing.",
                mood: .mystery, cily: .happy, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: StoryText(
                    "Status report: car fund ON schedule.\nI caught my own brain glitch at a flash sale yesterday.\nCaught it. Named it. Walked away. WHO AM I.",
                    variants: [
                        .money(.noIncomeYet):    "Status report: car fund ON schedule —\nand you called every play this season before I saw it.\nYou don't even have income yet. That's actually scary.",
                        .money(.partTimeJob):    "Status report: car fund ON schedule.\nAnd your auto-save has been running since episode two.\nWe're both catching brain glitches now. WHO ARE WE."
                    ]
                ),
                mood: .hype, cily: .hype, haptic: .medium, animation: .push
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Most adults never get taught any of this.\nYou just finished all of it.",
                mood: .triumph, cily: .celebrating, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "10/10", label: "Money Mindset episodes — the whole season")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Biases, lifestyle creep, real goals, your rights,\nthe economy, the plan, the guru filter.\nThat's the full stack. Most adults have maybe two pieces.",
                    variants: [
                        .age(.youngTeen): "Brain glitches, the raise trap, real goals,\nyour rights, the economy, the plan, the guru check.\nYou know things most adults were never taught.",
                        .age(.olderTeen): "Behavioral biases through fiduciary standards —\nthe complete stack, behavioral to structural.\nThe remaining variable is execution."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Real talk: the kitchen-table plan is still running.\nCushion funded. Card shrinking. First investment in.\nA year ago I'd have called that impossible.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .push
            ),
            StoryBeat(
                speaker: .cily,
                text: "One warning before the credits:\nknowing and doing are different muscles.\nThe gap between them is where wealth is built — or lost.",
                mood: .tension, cily: .thinking, haptic: .tap, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Season's over. The crew asks what you're doing with everything you now know.",
            optionA: StoryChoiceOption(
                icon: "checkmark.seal",
                label: "\"I know it all now. Done.\"",
                sublabel: "Shelve the knowledge, skip the action",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Knowledge with no reps fades like an unused password.\nMarkets shift, rules change, new traps launch weekly —\nand 'I learned that once' quietly stops being true.",
                        mood: .dread, cily: .worried, haptic: .warning, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Knowing was season one.\nDoing is every season after.\nOne small automatic action beats a head full of trivia.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "person.2.wave.2",
                label: "\"Act on one. Teach one.\"",
                sublabel: "Turn knowledge into motion — and pass it on",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "You set up one automatic move TONIGHT —\nthen explained the 48-hour rule to your group chat.\nTwo people set it up on the spot. It's spreading.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push, celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "You came in with questions, {name}.\nYou're leaving with a system — and people who learned from you.\nThat's the full picture. Roll credits.",
                    variants: [
                        .money(.noIncomeYet):    "No income yet, {name} — and you're already ahead\nof most adults who've worked for decades.\nWhen the money comes, the mindset will be waiting. Roll credits.",
                        .money(.allowanceGifts): "You turned allowance-sized money into adult-sized skills, {name}.\nThe amounts will grow. The system already works.\nRoll credits."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift, celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Somewhere past the credits, a new world is loading —\nnew streets, new stakes, new things nobody taught the adults.\nSee you there.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )
}
