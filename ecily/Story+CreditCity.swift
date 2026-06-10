//
//  Story+CreditCity.swift
//  ecily
//
//  Story episodes for Credit City. Keys must match Lesson.id values in World.swift.
//
//  Season arc: Jordan gets denied his first apartment over an empty credit
//  file (cc_01), the crew decodes the score (cc_02), finds the teen head
//  start (cc_03), learns which debt builds and which eats (cc_04), dodges
//  card traps (cc_05) and predatory lenders (cc_06), locks down identity
//  (cc_07), wages Jordan's debt payoff war (cc_08), and faces the lenders'
//  real checklist in the finale — keys in hand (cc_09).
//

import SwiftUI

enum CreditCityStories {

    static let episodes: [String: StoryEpisode] = [
        "cc_01": invisibleNumber,
        "cc_02": the850Code,
        "cc_03": headStart,
        "cc_04": twoFacedLoan,
        "cc_05": minimumPayment,
        "cc_06": ezCashTrap,
        "cc_07": nameThief,
        "cc_08": debtShowdown,
        "cc_09": fiveJudges
    ]

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 1 — cc_01 "What Is Credit?"
    // Season opener: Jordan has the cash, gets denied anyway. Credit =
    // borrowed trust; the file you build before you need it.
    // ─────────────────────────────────────────────────────────────────────
    private static let invisibleNumber = StoryEpisode(
        lessonID: "cc_01",
        episodeNumber: 1,
        title: "{Name} vs. The Invisible Number",
        tagline: "Jordan found the perfect apartment. The apartment said no.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Saturday. Jordan sends the group chat\na video tour of his first apartment.",
                    variants: [
                        .money(.noIncomeYet):    "Saturday. Jordan sends the group chat\na video tour of his first apartment.\nYou've never borrowed a dollar. Neither has he.",
                        .money(.partTimeJob):    "Saturday. Jordan sends the group chat\na video tour of his first apartment.\nYou earn your own money. He figured that was enough."
                    ]
                ),
                mood: .hype, cily: .hype, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "WAIT they DENIED him??\nhe has the deposit. he SHOWED them the deposit.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "The landlord didn't doubt Jordan's cash.\nThey doubted something he didn't know he had.\nA file. With nothing in it.",
                mood: .mystery, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "0", label: "entries in Jordan's credit file")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Credit is borrowed trust.\nIt's your track record of paying things back.",
                    variants: [
                        .age(.youngTeen):  "Credit is borrowed trust.\nIt's proof you pay back what you borrow.",
                        .age(.olderTeen):  "Credit is borrowed trust — a track record.\nLenders, landlords, even insurers read it.\nNo record reads as risk."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "I had cash for everything. Didn't matter.\nNo history, no keys. They can't see trust\nthat was never written down.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Good credit follows you everywhere — apartments,\ncars, phone plans. Bad credit follows you too.",
                    variants: [
                        .money(.noIncomeYet):    "You haven't borrowed a dime yet — perfect.\nYour file is blank, not broken.\nBlank you can build.",
                        .money(.allowanceGifts): "You're not in the system yet — perfect.\nYour file is blank, not broken.\nBlank you can build.",
                        .money(.partTimeJob):    "You already earn. Soon you'll borrow.\nThe trust file starts being written\nlong before the first loan."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Jordan asks the chat: \"Should I even bother with credit? Cash has worked fine until now.\"",
            optionA: StoryChoiceOption(
                icon: "banknote",
                label: "\"Cash is king. Skip credit.\"",
                sublabel: "Stay out of the system entirely",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Six months later: car loan quotes.\nNo history → 14%. Dev's cousin with credit → 6%.\nSame car. Very different price.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam,
                        stat: StoryStat(value: "+$3,400", label: "extra interest for the same car")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Cash pays for today. Credit unlocks tomorrow.\nInvisible isn't safe — it's expensive.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "building.columns",
                label: "\"Start the file now.\"",
                sublabel: "Build trust before you need it",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "Opened a starter card today.\nOne tank of gas a month, paid in full.\nBoring. Boring is the strategy.",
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
                    "Now you know the secret adults learn too late, {name}:\ncredit is trust you build BEFORE you need it.",
                    variants: [
                        .money(.noIncomeYet): "You can't even borrow yet, {name} — which means\nzero mistakes on your file.\nYou're starting undefeated."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .dev,
                text: "So this 'score' everyone keeps mentioning.\nWho's scoring us? And what's the rubric?",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: the formula behind the number —\nfive levers, one score, everything priced by it.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 2 — cc_02 "Credit Score Breakdown"
    // The recipe gets decoded: payment history 35, owed 30, length 15,
    // new 10, mix 10. Maya's "max it out" plan gets corrected.
    // ─────────────────────────────────────────────────────────────────────
    private static let the850Code = StoryEpisode(
        lessonID: "cc_02",
        episodeNumber: 2,
        title: "{Name} and the 850 Code",
        tagline: "Five ingredients. One number. Everyone's guessing — except you.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "A number between 300 and 850.\nIt decides what you pay for almost everything.",
                    variants: [
                        .money(.noIncomeYet):    "A number between 300 and 850.\nIt will price your whole adult life —\nand right now it doesn't know you exist.",
                        .money(.partTimeJob):    "A number between 300 and 850.\nYou earn your own money now. Soon this number\ndecides what borrowing more will cost."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "jordan's score came back: 640??\nWHO decided that. based on WHAT.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .dev,
                text: "It's not a vibe. It's a recipe.\nAnd the biggest ingredient\nis embarrassingly simple.",
                mood: .tension, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "35%", label: "of the score = paying on time")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Payment history 35. Amounts owed 30.\nLength of history 15. New credit 10. Mix 10.\nThat's the whole code.",
                    variants: [
                        .age(.youngTeen): "Pay on time = the biggest slice.\nDon't max your cards = second biggest.\nStart early = third. That's the code.",
                        .age(.olderTeen): "History 35%, utilization 30%, age of file 15%,\nnew credit 10%, mix 10%.\nPro move: utilization under 10%, not 30."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Freshman year I forgot a $23 bill. ONE late payment.\nIt sits on my report for seven years.\nThat's where my 640 comes from.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Time heals a credit report — slowly.\nProtecting it is far cheaper than repairing it.",
                    variants: [
                        .money(.allowanceGifts): "You're not in the game yet — perfect timing.\nLearn the recipe now, never burn the dish.",
                        .money(.noIncomeYet):    "You're not in the game yet — perfect timing.\nLearn the recipe now, never burn the dish.",
                        .money(.partTimeJob):    "Your first card is coming, and now you know:\nautopay the bill, keep the balance tiny."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Maya's plan for her future first card: \"max it out, pay it back, BOOM — instant 800.\" Sound right?",
            optionA: StoryChoiceOption(
                icon: "gauge.high",
                label: "\"Yeah, use the whole limit.\"",
                sublabel: "More usage means more proof, right?",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "A maxed card reads as desperation, not skill.\n100% utilization can drop a good score\n50+ points overnight.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Utilization is 30% of the recipe.\nLow balances say 'in control.'\nMaxed out says 'in trouble.'",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "tortoise",
                label: "\"Tiny balance, paid in full.\"",
                sublabel: "Use a little, pay it all, repeat",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "so the flex is... barely using it??\nfine. one bubble tea a month, autopay,\nsee you in the 800 club.",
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
                    "Most adults never learn the recipe, {name}.\nYou just did — before your first card even exists.",
                    variants: [
                        .money(.partTimeJob): "You've got income AND the recipe now, {name}.\nThat combo is exactly how 800s get built."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .dev,
                text: "Knowing the recipe is step one.\nBut how do we even get ingredients\nbefore we turn 18?",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: the legal head starts —\nbuilding credit before you can even vote.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 3 — cc_03 "Building Credit as a Teen"
    // Authorized user + secured card. Jordan's coworker has a 740 at 19
    // because the clock started at 14. State minimum wage grounds the
    // secured-card deposit math.
    // ─────────────────────────────────────────────────────────────────────
    private static let headStart = StoryEpisode(
        lessonID: "cc_03",
        episodeNumber: 3,
        title: "{Name} and the Head Start",
        tagline: "Everyone else starts at 18. You're starting now.",
        stateFact: .minimumWage,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "There are two kinds of 18-year-olds:\nthe ones starting from zero —\nand the ones who started years ago.",
                    variants: [
                        .money(.noIncomeYet):    "There are two kinds of 18-year-olds:\nthe ones starting from zero —\nand the ones who started at your age.",
                        .money(.allowanceGifts): "There are two kinds of 18-year-olds:\nthe ones starting from zero —\nand the ones who started at your age."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My score's climbing, but slow.\nMy coworker is NINETEEN with a 740.\nHOW.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .dev,
                text: "Authorized user. Her mom added her at 14 —\nthe card's whole on-time history\ncounted as HERS.",
                mood: .hype, cily: .hype, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "740", label: "built before age 19")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Authorized user: a trusted adult adds you to their card.\nTheir on-time history becomes your head start.\nYou don't even have to spend.",
                    variants: [
                        .age(.youngTeen): "If a trusted adult adds you to their card,\nyou inherit their good history.\nYou don't even have to use it.",
                        .age(.olderTeen): "AU on their OLDEST card inherits the most history.\nAt 18: secured card, then unsecured\nafter 6–12 clean months."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "No adult with good credit to ask? Still fine.\nA secured card at 18 starts the clock all the same.\nSmall deposit, real history.",
                    variants: [
                        .money(.partTimeJob): "No adult to ask? Your job's got you covered.\nA secured card's deposit is usually $200 —\na few shifts for a permanent head start.",
                        .money(.noIncomeYet): "No adult to ask? Still fine.\nA secured card at 18 needs a small deposit.\nSaving a little now makes it nothing later."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Quick math for {state}: {statefact}\nA $200 deposit is about a weekend of work.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Maya wants credit NOW. Her plan: get co-signed onto a big card and \"build faster\" with big purchases. Better idea?",
            optionA: StoryChoiceOption(
                icon: "creditcard.fill",
                label: "\"Go big, build fast.\"",
                sublabel: "Bigger spending means faster history?",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Spending speed isn't a factor. Time is.\nBig balances just add risk — one slip\nstains the file for seven years.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "You can't rush the part of the score that's age.\nStart small, start now —\nthe clock does the heavy lifting.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "person.2.fill",
                label: "\"Authorized user, zero drama.\"",
                sublabel: "Inherit good history without the risk",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "mom said yes?? i'm ON the account??\ni don't even get a card. i'm just...\nquietly accruing. love that for me.",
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
                    "The strongest move in credit is starting early —\nand you literally cannot start earlier than now, {name}.",
                    variants: [
                        .money(.partTimeJob): "You've got income, a plan, and time, {name}.\nThat 740-at-19 story? That can be yours."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Heads up though — my coworker with the 740?\nShe just took out a LOAN. On purpose.\nIs she... okay?",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: the debt that builds your future —\nand the debt that quietly eats it.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 4 — cc_04 "Good Debt vs Bad Debt"
    // The coworker's $4,000 course loan vs Maya's merch payment plan.
    // The test: will it be worth MORE when the debt is gone?
    // ─────────────────────────────────────────────────────────────────────
    private static let twoFacedLoan = StoryEpisode(
        lessonID: "cc_04",
        episodeNumber: 4,
        title: "{Name} vs. The Two-Faced Loan",
        tagline: "Some debt buys your future. Some debt sells it.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Jordan's coworker borrowed $4,000 — on purpose.\nMaya put $300 of concert merch on a payment plan.\nOne of these is a problem.",
                    variants: [
                        .money(.partTimeJob): "Jordan's coworker borrowed $4,000 — on purpose.\nMaya split $300 of merch into 'easy payments.'\nYour paycheck could do either. One's a problem."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "ok but MINE has no interest for 6 months\nthat's basically free money??",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .dev,
                text: "Free until it isn't.\nDebt has two faces.\nLearn to tell them apart.",
                mood: .tension, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "24%", label: "typical credit card APR")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Good debt is cheap and buys something that grows —\na degree, a home. Bad debt is expensive\nand buys yesterday.",
                    variants: [
                        .age(.youngTeen): "Good debt helps you earn more later —\nlike a loan for school.\nBad debt is pricey borrowing for stuff that fades.",
                        .age(.olderTeen): "The math test: if borrowed money returns more\nthan it costs, it's good debt. 5% loan, higher pay — yes.\n24% card for clothes — never."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "The $4,000? A certification for her job.\nIt bumps her pay six bucks an hour.\nThat loan pays for ITSELF.",
                mood: .calm, cily: .thinking, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "The merch? Worth less the second it shipped.\nBorrowing at 24% for things that lose value —\nthat's the bad face.",
                    variants: [
                        .money(.allowanceGifts): "The merch? Worth less the second it shipped.\nIf your allowance can't buy it twice,\na payment plan won't save you.",
                        .money(.noIncomeYet):    "The merch? Worth less the second it shipped.\nA payment plan with no income behind it\nis just a countdown."
                    ]
                ),
                mood: .tension, cily: .worried, haptic: .tap, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Two offers, same week: 6% loan for a class that raises your pay — or 24% for a spring-break trip. Maya says both are \"investing in yourself.\" Is she right?",
            optionA: StoryChoiceOption(
                icon: "airplane",
                label: "\"Memories are priceless.\"",
                sublabel: "The trip counts as self-investment too",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The trip lasted five days.\nAt minimum payments,\nthe debt lasts three years.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam,
                        stat: StoryStat(value: "+$310", label: "interest on a $900 trip")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Memories are great — paying triple isn't.\nIf it loses value, save for it.\nBorrow only for what grows.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "graduationcap.fill",
                label: "\"Only debt that earns.\"",
                sublabel: "Borrow when the return beats the rate",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Return beats the rate — that's the whole test.\n6% loan, bigger paycheck forever?\nThe math says yes.",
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
                    "One question separates the two faces, {name}:\nwill this be worth MORE\nwhen the debt is gone?",
                    variants: [
                        .money(.noIncomeYet): "No income means no debt yet, {name} — good.\nWhen offers come, you'll have the one question ready:\nworth more when the debt is gone?"
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .maya,
                text: "speaking of borrowing... a REAL credit card\njust came for my cousin. 'PRE-APPROVED.'\nit's so shiny.",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: inside the glossy envelope —\nhow credit cards are designed to get you.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 5 — cc_05 "Credit Card Traps"
    // The minimum-payment trap, told through Maya's cousin's $1,000
    // balance that never shrinks. Grace period = the free escape hatch.
    // ─────────────────────────────────────────────────────────────────────
    private static let minimumPayment = StoryEpisode(
        lessonID: "cc_05",
        episodeNumber: 5,
        title: "{Name} vs. The Minimum Payment",
        tagline: "The card isn't the trap. The fine print is.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "The offer says 'just $25 a month.'\nIt doesn't say for how long.",
                    variants: [
                        .money(.partTimeJob):    "The offer says 'just $25 a month.'\nThat's barely two hours of your shift.\nIt doesn't say for how many YEARS.",
                        .money(.allowanceGifts): "The offer says 'just $25 a month.'\nThat's most of an allowance.\nIt doesn't say for how long."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "my cousin has owed $1,000 for like a YEAR\nshe pays every month??\nwhy won't it SHRINK??",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .dev,
                text: "Because minimums are designed not to shrink it.\n$25 a month at 24% APR —\nmost of that is pure interest.",
                mood: .dread, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "5 yrs", label: "to clear $1,000 at minimums")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: "Here's the escape hatch they don't advertise:\npay the FULL balance every month,\nand a card never charges a cent of interest.",
                mood: .calm, cily: .happy, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "The card is betting you'll carry a balance.\nPay in full and you're the customer\nthey lose money on. Be that customer.",
                    variants: [
                        .age(.olderTeen): "Watch the other traps too: intro APRs that expire,\ndeferred interest on 'no interest' deals,\nannual fees. The fine print IS the product."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "I carried $400 once. 'I'll clear it next month.'\nNext month had its own plans.\nTook me five.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "Maya's cousin can pay $25 — the minimum — or $120, which eats her fun budget for two months. She asks the chat what you'd do.",
            optionA: StoryChoiceOption(
                icon: "hourglass",
                label: "\"Minimum. Life's expensive.\"",
                sublabel: "Keep your cash now, pay it slowly",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Five years of $25 payments later,\nthe $1,000 of stuff\ncost nearly double.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam,
                        stat: StoryStat(value: "+$800", label: "interest on a $1,000 balance")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's the minimum-payment trap —\ncomfort now, interest forever.\nAttack the balance; the grace period does the rest.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "bolt.fill",
                label: "\"$120. Kill it fast.\"",
                sublabel: "Two tight months beat five slow years",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Nine months and it's gone —\ntotal interest under $100.\nEvery month after that? Free card, full points.",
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
                    "Cards aren't evil, {name} — they're a tool with teeth.\nPay in full, on time,\nand the teeth never touch you.",
                    variants: [
                        .money(.partTimeJob): "Your paycheck plus this rule, {name}:\nnever charge more than the account can pay in full.\nThe teeth never touch you."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .maya,
                text: "ok but the shop by school does 'EZ CASH NOW'\nno credit check!!\nthat's gotta be friendlier... right?",
                mood: .mystery, cily: .worried, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: loans built like traps —\nand why 'no credit check' is the biggest red flag in town.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 6 — cc_06 "Predatory Lending"
    // Payday loans at 400% APR, rent-to-own markups, BNPL. The state
    // minimum wage makes the rollover fee feel like real hours of work.
    // ─────────────────────────────────────────────────────────────────────
    private static let ezCashTrap = StoryEpisode(
        lessonID: "cc_06",
        episodeNumber: 6,
        title: "{Name} vs. The EZ Cash Trap",
        tagline: "No credit check. No questions. No way out.",
        stateFact: .minimumWage,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Bright yellow sign. 'CASH TODAY.'\nIt's placed exactly where paychecks run out.",
                    variants: [
                        .money(.partTimeJob): "Bright yellow sign. 'CASH TODAY.'\nIt's placed right between your job and your bank.\nThat location is not an accident.",
                        .money(.noIncomeYet): "Bright yellow sign. 'CASH TODAY.'\nYou pass it every day without looking.\nIt's waiting for your first paycheck."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My coworker borrowed $300 there before payday.\nThat was four months ago.\nHe's STILL paying.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .push
            ),
            StoryBeat(
                speaker: .dev,
                text: "Read the APR on that loan.\nNot 24. Not 40.\nFour. Hundred. Percent.",
                mood: .dread, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "400%", label: "typical payday loan APR")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Payday loans are built to be re-borrowed.\nMost get rolled over — and every rollover\nis a fresh fee on the same old debt.",
                    variants: [
                        .age(.youngTeen): "Payday loans look small and quick.\nBut most people can't pay them back in time —\nso the fees just keep stacking."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: "Real talk for {state}: {statefact}\nOne $60 rollover fee is most of\na full shift — vaporized.",
                mood: .tension, cily: .thinking, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .maya,
                text: StoryText(
                    "and the rent-to-own place!! a $500 TV\nat $50/month for 18 months = $900.\nthey just don't CALL it interest.",
                    variants: [
                        .money(.allowanceGifts): "and buy-now-pay-later on my fyp!!\n'four easy payments' on stuff i'd impulse buy.\nthey know EXACTLY who they're targeting.",
                        .money(.noIncomeYet):    "and buy-now-pay-later everywhere!!\n'four easy payments' — with no income??\nthey know EXACTLY who they're targeting."
                    ]
                ),
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            )
        ],
        choice: StoryChoice(
            prompt: "Emergency: Jordan's coworker needs $250 for a car repair before payday. The payday shop is instant. What should he actually do?",
            optionA: StoryChoiceOption(
                icon: "dollarsign.square.fill",
                label: "\"Instant cash. Sort it later.\"",
                sublabel: "It's only two weeks, right?",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Two weeks later he's $50 short — rollover.\nSix months of fees later,\nhe's paid more in fees than he borrowed.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's the design — the trap IS the product.\nThe first rollover is the door\nlocking behind you.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "building.columns.fill",
                label: "\"Credit union first.\"",
                sublabel: "Small loans without the trapdoor",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "Credit union did a small loan at 12%.\nSame $250 — costs him about five bucks.\nFIVE. Versus sixty, every two weeks.",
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
                    "Now you can spot a trap by its welcome mat, {name}:\nthe easier the money,\nthe harder the exit.",
                    variants: [
                        .money(.partTimeJob): "Your paycheck makes you their target market, {name}.\nNow you know the rule: the easier the money,\nthe harder the exit."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .dev,
                text: "One more predator we haven't covered.\nThis one doesn't want your money.\nIt wants your NAME.",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: someone opens a credit card\nin YOUR name — and you don't find out for years.",
            mood: .mystery, cily: .worried, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 7 — cc_07 "Identity Theft"
    // Teens are prime targets because nobody checks. The fix is a free
    // ten-minute credit freeze at all three bureaus.
    // ─────────────────────────────────────────────────────────────────────
    private static let nameThief = StoryEpisode(
        lessonID: "cc_07",
        episodeNumber: 7,
        title: "{Name} vs. The Name Thief",
        tagline: "Your credit can be ruined before you've ever used it.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Somewhere, a database leaks.\nA teen's clean credit file is worth more\nto a thief than a stolen card.",
                    variants: [
                        .money(.noIncomeYet):    "Somewhere, a database leaks.\nYou have no money to steal — doesn't matter.\nYour clean NAME is the prize.",
                        .money(.allowanceGifts): "Somewhere, a database leaks.\nYour allowance isn't the target.\nYour clean NAME is the prize."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My old teammate just got denied his first apartment.\nFive maxed cards on his report.\nHe's never owned ONE.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .dev,
                text: "Someone got his SSN years ago.\nNobody checked — teens never do.\nThat's exactly why they're the targets.",
                mood: .dread, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "5", label: "cards opened in his name — at 15")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "The shield is a credit freeze — at all 3 bureaus:\nEquifax, Experian, TransUnion.\nFree, online, reversible.",
                    variants: [
                        .age(.youngTeen): "The shield is a credit freeze.\nIt locks your file at all 3 credit bureaus —\nfree, and you can unlock it anytime."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Frozen file = nobody opens accounts in your name.\nNot a thief. Not anyone —\nuntil YOU unfreeze it.",
                    variants: [
                        .age(.olderTeen): "Freeze beats fraud alert — an alert only asks\nlenders to verify. A freeze blocks new accounts cold.\nAnd reports are free to check weekly."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .maya,
                text: "wait so my info is probably ALREADY out there\nfrom some random app breach??\nand i'd never even know??",
                mood: .tension, cily: .worried, haptic: .warning, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "Maya's spiraling. Freeze her credit tonight — a ten-minute chore — or wait until there's an actual sign of trouble?",
            optionA: StoryChoiceOption(
                icon: "clock.fill",
                label: "\"Wait for a red flag.\"",
                sublabel: "No signs of trouble yet",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The red flag arrives at 18 —\nas a debt collector calling about cards\nopened three years ago.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "By the time identity theft is visible, it's history —\nyears of cleanup. The freeze costs ten minutes.\nTonight beats someday.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "lock.shield.fill",
                label: "\"Freeze it tonight.\"",
                sublabel: "Lock the file before anyone else does",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "all 3 bureaus. FROZE. took 12 minutes.\nmy credit is a VAULT now.\ntry me, hackers.",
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
                    "Your name is your first financial asset, {name}.\nNow it's got a lock on it.",
                    variants: [
                        .money(.noIncomeYet): "You don't have money to steal yet, {name} —\nbut your name? Already valuable.\nNow it's got a lock on it."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Locks keep NEW trouble out.\nBut my old trouble — the debt I racked up —\nstill needs an exit plan.",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: Jordan declares war on his debt —\nand two strategies fight to lead the attack.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 8 — cc_08 "Getting Out of Debt"
    // Avalanche vs snowball, fought over Jordan's three debts. The real
    // mistake is spreading payments thin; the real win is focus.
    // ─────────────────────────────────────────────────────────────────────
    private static let debtShowdown = StoryEpisode(
        lessonID: "cc_08",
        episodeNumber: 8,
        title: "{Name} and the Debt Showdown",
        tagline: "Avalanche or snowball. Pick your weapon.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Jordan lays it all on the table.\nThree debts. One income.\nZero plan — until tonight.",
                    variants: [
                        .money(.partTimeJob):    "Jordan lays it all on the table.\nThree debts against one paycheck —\na paycheck about the size of yours.",
                        .money(.allowanceGifts): "Jordan lays it all on the table.\nThree debts. One income. Zero plan.\nThe group chat becomes a war room."
                    ]
                ),
                mood: .tension, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Card at 24%. Phone balance at 0%.\nAn old $300 bill in collections.\nWhere do I even START?",
                mood: .tension, cily: .worried, haptic: .warning, animation: .push
            ),
            StoryBeat(
                speaker: .dev,
                text: "Good news: this is a solved problem.\nTwo strategies. Both work.\nThey just fight different battles.",
                mood: .hype, cily: .hype, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "2", label: "proven payoff strategies")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Avalanche: minimums on everything,\nthen every spare dollar at the highest rate.\nMathematically unbeatable.",
                    variants: [
                        .age(.youngTeen): "Avalanche: pay the smallest amount on everything,\nthen attack the most expensive debt first.\nIt saves the most money."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .maya,
                text: "snowball: kill the SMALLEST balance first.\nquick win!! momentum!!\ndopamine is a strategy too.",
                mood: .hype, cily: .hype, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Math says avalanche. Behavior says snowball\noften wins anyway — because people\nactually stick with it.",
                    variants: [
                        .age(.olderTeen): "Avalanche minimizes interest. Snowball maximizes\nfollow-through — and research backs that up.\nThe hybrid: snowball for momentum, then switch."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Jordan's instinct: split his extra $150 a month evenly across all three debts, \"to be fair.\" Better plan?",
            optionA: StoryChoiceOption(
                icon: "equal.circle.fill",
                label: "\"Spread it evenly.\"",
                sublabel: "A little progress on everything",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Spread thin, nothing dies.\nThe 24% card out-grows the nibbles —\ninterest keeps winning the war.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Focus IS the strategy. Pick one target —\nhighest rate or smallest balance —\nand pour everything there.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "scope",
                label: "\"One target. Full force.\"",
                sublabel: "Avalanche the rate or snowball the small",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "Killed the $300 in month one — snowball style.\nNow that whole payment rolls onto the card.\nIt's waterfall season.",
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
                    "Avalanche saves the most. Snowball keeps you swinging.\nThe winner, {name}, is whichever one\nyou'll actually finish.",
                    variants: [
                        .money(.noIncomeYet): "You're watching this war debt-free, {name}.\nIf you ever fight it: avalanche saves most,\nsnowball keeps you swinging. Pick one. Finish it."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Debt's shrinking. Score's climbing.\nApartment hunt, round two —\nbut this time I'm studying the judges.",
                mood: .mystery, cily: .hype, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Season finale: inside the lender's head —\nthe five things they check before they say yes.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 9 — cc_09 "How Lenders Actually Decide" (SEASON FINALE)
    // The 5 Cs. Jordan re-applies armed with everything the season built —
    // and gets the keys. Cliffhanger teases the next world generically.
    // ─────────────────────────────────────────────────────────────────────
    private static let fiveJudges = StoryEpisode(
        lessonID: "cc_09",
        episodeNumber: 9,
        title: "{Name} and the Five Judges",
        tagline: "Season finale. Jordan faces the lenders — armed.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Behind every 'approved' is a checklist.\nMost people never see it.\nTonight, you do.",
                    variants: [
                        .money(.partTimeJob): "Behind every 'approved' is a checklist.\nOne day it reads YOUR paycheck stubs.\nTonight, you read it first.",
                        .money(.noIncomeYet): "Behind every 'approved' is a checklist.\nOne day it judges you.\nTonight, you learn it years early."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Same building that denied me in episode one.\nNew application. This time I want to know\nEXACTLY what they're reading.",
                mood: .tension, cily: .hype, haptic: .warning, animation: .push
            ),
            StoryBeat(
                speaker: .dev,
                text: "Character. Capacity. Capital.\nConditions. Collateral.\nThe score is just chapter one.",
                mood: .hype, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "5", label: "Cs every lender checks")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Character is your history. Capacity is your income.\nCapital is what you've saved.\nThey want the whole picture — not just a number.",
                    variants: [
                        .age(.youngTeen): "Character = your track record.\nCapacity = money coming in. Capital = savings.\nLenders look at the whole picture, not one number."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Capacity has a hard rule: debt-to-income.\nIf payments eat too much of your pay,\nit's a no — at ANY score.",
                    variants: [
                        .age(.olderTeen): "The hard rule is DTI — monthly debt over gross income.\nMost lenders cap it near 43%.\nA perfect score can't override that math."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .maya,
                text: StoryText(
                    "wait. jordan's been training all season??\nhistory: building. debt: dying. savings: growing.\nthis was his MONTAGE.",
                    variants: [
                        .money(.partTimeJob): "wait. jordan's been training all season??\nand so have you — income, no traps, locked file.\nthis was EVERYONE'S montage.",
                        .money(.allowanceGifts): "wait. jordan's been training all season??\nand we learned every move before our turn.\nthis was the whole point."
                    ]
                ),
                mood: .hype, cily: .hype, haptic: .tap, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Final boss. The application allows optional extras. Jordan can submit the bare minimum — or attach proof of savings and his on-time payment streak. Overkill?",
            optionA: StoryChoiceOption(
                icon: "doc",
                label: "\"Minimum. Don't oversell.\"",
                sublabel: "Let the score speak for itself",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The score speaks... and says\n'short history, recent collections.'\nThe judges fill every gap with doubt.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Lenders judge five things —\nso show all five.\nEvidence beats hope on every application.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "folder.fill.badge.plus",
                label: "\"Show every C you've got.\"",
                sublabel: "Savings, income, payment streak — full file",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The leasing office calls back within the hour.\n'Approved.'\nFirst try of the new era.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .jordan,
                text: "Keys. In my hand. KEYS.\nSame building. Same me — better file.\nGroup chat, WE DID IT.",
                mood: .triumph, cily: .hype, haptic: .success, animation: .push
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "From 'what even is credit' to keys in hand —\nthat's the whole game, {name}.\nAnd now you know it cold.",
                    variants: [
                        .money(.noIncomeYet):    "You learned the whole game before borrowing\na single dollar, {name}.\nWhen your turn comes, you're ready on day one.",
                        .money(.allowanceGifts): "You learned the whole game before borrowing\na single dollar, {name}.\nWhen your turn comes, you're ready on day one."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Credit City: cleared.\nSomewhere past the skyline, a new world\nis already lighting up. See you there.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )
}
