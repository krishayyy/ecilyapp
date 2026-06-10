//
//  Story+AdultingBasics.swift
//  ecily
//
//  Story episodes for Adulting 101. Keys must match Lesson.id values in World.swift.
//
//  Season arc: Jordan (19) signs a first apartment lease, and the whole crew
//  gets a crash course in the stuff school never taught — lease fine print,
//  BNPL traps while furnishing the place, the invisible credit file that
//  almost sank the application, the FAFSA rumor that nearly cost Dev
//  thousands, and the finale where Maya runs the college-vs-trade numbers
//  in Jordan's finished living room.
//

import SwiftUI

enum AdultingBasicsStories {

    static let episodes: [String: StoryEpisode] = [
        "ab_01": firstLease,
        "ab_02": bnplTraps,
        "ab_03": creditAt18,
        "ab_04": fafsa,
        "ab_05": collegeVsTrade
    ]

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 1 — ab_01 "Your First Lease"
    // Jordan found the apartment. The landlord wants a signature TODAY.
    // The concept that saves the day: read the contract before you sign it.
    // ─────────────────────────────────────────────────────────────────────
    private static let firstLease = StoryEpisode(
        lessonID: "ab_01",
        episodeNumber: 1,
        title: "{Name} vs. The 14-Page Contract",
        tagline: "Jordan's dream apartment has a catch on page nine.",
        stateFact: .coachFact(0),
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Saturday morning. Jordan found THE apartment.\nThird floor, good light, close to everything.",
                    variants: [
                        .money(.noIncomeYet):    "Saturday morning. Jordan video-calls the crew:\n\"I FOUND IT.\" First apartment. Third floor, good light.",
                        .money(.allowanceGifts): "Saturday morning. Jordan video-calls the crew:\n\"I FOUND IT.\" An actual first apartment.",
                        .money(.partTimeJob):    "Saturday morning. You've been saving for a place\nsomeday. Jordan just found theirs — and needs backup."
                    ]
                ),
                mood: .hype,
                cily: .hype,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Landlord says someone else wants it.\nIf I don't sign TODAY, it's gone.\nThe pen is literally in my hand.",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "The lease is fourteen pages of legal language.\nJordan has read exactly none of them.",
                mood: .mystery,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "14 pages", label: "read so far: zero")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "A lease is a legal contract, not a vibe.\nPage nine: leave early, you owe two months' rent.\nOn this place, that's $2,400 to change your mind.",
                    variants: [
                        .age(.youngTeen): "A lease locks you in for months — legally.\nLeave early and you can owe TWO months' rent.\nHere, that's $2,400 just to walk away.",
                        .moneyAge(.partTimeJob, .olderTeen): "Lease-break clause, page nine: two months' rent.\nAnd check page four — an escalation clause\nmeans the rent can climb at renewal."
                    ]
                ),
                mood: .tension,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Deposits, notice rules, repair rights —\nall of it changes by state.\nWorth knowing for {state}: {statefact}",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My friend lost her whole $1,800 deposit last year.\nNo move-in photos. Zero proof of the old damage.\nThe landlord kept every dollar.",
                mood: .dread,
                cily: .worried,
                haptic: .warning,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Jordan's pen hovers over the signature line. The landlord checks his watch. What do you say?",
                variants: [
                    .money(.partTimeJob): "Jordan's pen hovers over the signature line — and someday this will be YOUR pen. What do you say?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "signature",
                label: "\"Sign it. Don't lose the place.\"",
                sublabel: "Pressure beats paperwork",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Month four: Jordan's job moves across town.\nPage nine wakes up. Two months' rent to leave.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam,
                        stat: StoryStat(value: "$2,400", label: "the clause nobody read")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "\"Sign today or lose it\" is a sales tactic.\nAny deal that can't survive one careful hour\nwas never a deal at all.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "doc.text.magnifyingglass",
                label: "\"Read it. Every page.\"",
                sublabel: "One hour now beats $2,400 later",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "Found it — page nine. Two months' rent to break it.\nAnd the deposit return deadline, in writing.\nOkay. NOW I'll sign.",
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
                    "Move-in day: a hundred photos. Every wall, every scratch,\nemailed to the landlord before the first box.\nThat's how deposits come home, {name}.",
                    variants: [
                        .money(.noIncomeYet):    "When it's your turn someday, {name}, you'll know:\nread every page, then photograph every wall.\nThat's how deposits come home.",
                        .money(.allowanceGifts): "When it's your turn someday, {name}, you'll know:\nread every page, then photograph every wall.\nThat's how deposits come home."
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
            text: "Next episode: the apartment is empty.\nMaya found a couch — \"only four easy payments.\"\nNothing about that sentence is easy.",
            mood: .mystery,
            cily: .hype,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 2 — ab_02 "Buy Now Pay Later Traps"
    // Furnishing Jordan's place, Maya discovers debt that doesn't feel like
    // debt. The math that resolves it: stacked plans + spending inflation.
    // ─────────────────────────────────────────────────────────────────────
    private static let bnplTraps = StoryEpisode(
        lessonID: "ab_02",
        episodeNumber: 2,
        title: "{Name} vs. The Four Easy Payments",
        tagline: "It doesn't feel like debt. That's the whole trick.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Jordan's new place: one mattress, zero everything else.\nThe crew goes furniture hunting online.",
                    variants: [
                        .money(.allowanceGifts): "Jordan's new place: one mattress, zero everything else.\nThe crew pools ideas — Maya pools payment plans.",
                        .money(.partTimeJob):    "Jordan's new place: one mattress, zero everything else.\nYou've got real money to chip in. Maya has... apps."
                    ]
                ),
                mood: .calm,
                cily: .happy,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "GUYS. this lamp. this rug. this mirror.\nand it's basically FREE??\nfour payments of $12. that's not even money.",
                mood: .hype,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Maya opens her payment apps to check.\nThree other plans are already quietly running.",
                mood: .dread,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "$418", label: "of \"not even money\" already due")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "BNPL removes the ouch of paying — on purpose.\nPeople spend 10 to 40 percent more this way.\n\"Free for you\" means \"profitable off you.\"",
                    variants: [
                        .age(.youngTeen): "Pay-later apps hide the ouch of spending.\nPeople buy WAY more when it doesn't hurt.\nThat's the business model. You're the product.",
                        .age(.olderTeen): "Merchants pay BNPL firms 2-6% per sale\nbecause shoppers convert more and spend 10-40% more.\nThe \"0% for you\" is the bait, not the business."
                    ]
                ),
                mood: .tension,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "I did \"0% for 12 months\" on headphones once.\nMissed the final payment by two days —\nthey charged interest back to day ONE. The full amount.",
                mood: .dread,
                cily: .worried,
                haptic: .warning,
                animation: .push
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Debt that doesn't feel like debt is still debt.\nMissed payments can hit your credit, too.\nThe quiet ones do the most damage.",
                    variants: [
                        .money(.partTimeJob): "Your paycheck is real money — BNPL is real debt.\nMissed payments can hit your credit, too.\nThe quiet ones do the most damage."
                    ]
                ),
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya's cart: a $96 mirror, split into four. She has $25 in cash right now. What's the call?",
                variants: [
                    .money(.partTimeJob): "Maya's cart: a $96 mirror, split into four. Your next paycheck is a week out and she's asking YOU. What's the call?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "cart.fill",
                label: "\"Split it. It's only $24 now.\"",
                sublabel: "Future Maya's problem",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Two weeks later: four apps auto-pull the same Friday.\nGym payment declined. Phone bill declined.\nThe mirror reflects a very stressed Maya.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .alert
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Each plan felt tiny. Together they ate the month.\nAdd up EVERY plan before you tap \"split it\" —\nand this never happens again.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "clock.badge.checkmark",
                label: "\"Wait till you have the $96.\"",
                sublabel: "If it's not cash, it's a loan",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "ugh FINE.\n...ok the mirror just went on sale for $60??\nwaiting literally PAID me $36.",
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
                    "Your rule now, {name}: if you wouldn't buy it in cash,\nfour payments don't make it cheaper.\nJust quieter.",
                    variants: [
                        .money(.noIncomeYet): "File this away for your first paycheck, {name}:\nif you wouldn't buy it in cash,\nfour payments don't make it cheaper. Just quieter.",
                        .money(.partTimeJob): "You earn your money in real shifts, {name}.\nSpend it in real dollars — if it's not cash today,\nfour payments don't make it cheaper. Just quieter."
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
            text: "Next episode: Jordan admits the apartment almost\nfell through — not the money. The credit check.\nAt 18, your file starts blank... unless you start it.",
            mood: .mystery,
            cily: .thinking,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 3 — ab_03 "Credit at 18: Your Action Plan"
    // Jordan's confession: an invisible credit file nearly cost the lease.
    // The concept that wins: the boring 12-month build plan.
    // ─────────────────────────────────────────────────────────────────────
    private static let creditAt18 = StoryEpisode(
        lessonID: "ab_03",
        episodeNumber: 3,
        title: "{Name} vs. The Invisible Score",
        tagline: "Jordan almost lost the apartment over a number that didn't exist.",
        coldOpen: [
            StoryBeat(
                speaker: .jordan,
                text: StoryText(
                    "Confession time. The landlord nearly rejected me.\nNot the income — the credit check came back blank.\nEighteen years old. Zero history. Invisible.",
                    variants: [
                        .money(.partTimeJob): "Confession time. The landlord nearly rejected me.\nMy job income was fine — the credit check came back blank.\nEighteen years old. Zero history. Invisible."
                    ]
                ),
                mood: .mystery,
                cily: .worried,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: "No card. No loan. No record at all.\nTo every lender in America, Jordan didn't exist.",
                mood: .dread,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "FILE NOT FOUND", label: "Jordan's credit history at 18")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "The day you turn 18: one student or secured card.\nOne small purchase a month. Autopay the FULL balance.\nThat's it. That's the whole cheat code.",
                    variants: [
                        .age(.youngTeen): "When you turn 18: get ONE starter card.\nBuy one small thing a month — like a subscription.\nAutopay the whole bill. Repeat. That's the plan.",
                        .moneyAge(.partTimeJob, .olderTeen): "At 18: one student or secured card, one recurring\ncharge, autopay in full. 12-18 months later, with a\n700+ score, add an unsecured card. Space inquiries out."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Keep the card under 10% of its limit —\nabout $90 on a $1,000 line is the sweet spot.\nPaying interest is never part of the plan.",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "One warning before anyone gets cocky:\na single 30-day late payment can drop you 60-110 points.\nAnd it haunts your report for seven years.",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya: \"Credit cards wrecked my uncle. When I'm 18 I'm never touching one.\" What do you tell her?",
                variants: [
                    .money(.partTimeJob): "Maya: \"Credit cards wrecked my uncle. I'm never touching one.\" You're already planning your first card. What do you tell her?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "hand.raised.fill",
                label: "\"Smart. Avoid them forever.\"",
                sublabel: "No card, no risk... right?",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Fast-forward: Maya, 19, first apartment application.\nCredit check: blank. Just like Jordan's.\nCosigner or double deposit — the no-file tax.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .warning,
                        animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Avoiding credit doesn't protect you — it hides you.\nOne card on autopay builds proof, not debt.\nThe trap is the balance, never the card.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "creditcard.fill",
                label: "\"One card. One bill. Autopay.\"",
                sublabel: "Build the file, skip the interest",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Twelve boring months of exactly that\nequals a real score in the 700s.\nBoring is the strategy. Boring WINS.",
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
                    "Start the clock at 18, {name}, and by 20\ndoors open without a cosigner.\nThe best credit story is an uneventful one.",
                    variants: [
                        .money(.noIncomeYet):    "Your clock starts at 18, {name} — and you'll be ready.\nOne card, autopay, under 10%. By 20,\ndoors open without a cosigner.",
                        .money(.allowanceGifts): "Your clock starts at 18, {name} — and you'll be ready.\nOne card, autopay, under 10%. By 20,\ndoors open without a cosigner."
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
            text: "Next episode: a 30-minute form worth thousands.\nDev's about to skip it because of a rumor.\nDon't let him.",
            mood: .mystery,
            cily: .hype,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 4 — ab_04 "FAFSA and Student Loans"
    // Dev almost skips the FAFSA on a rumor. The concept that saves him:
    // free aid first, federal loans second, private loans last.
    // ─────────────────────────────────────────────────────────────────────
    private static let fafsa = StoryEpisode(
        lessonID: "ab_04",
        episodeNumber: 4,
        title: "{Name} vs. The Free Money Rumor",
        tagline: "Dev almost skipped a 30-minute form worth thousands.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "College mail season. Dev's kitchen table\nhas disappeared under glossy brochures.",
                    variants: [
                        .money(.allowanceGifts): "College mail season. Dev's kitchen table\nis buried in brochures — every one with a price tag.",
                        .money(.partTimeJob):    "College mail season. You've been saving for months —\nbut tuition laughs at savings. Dev's table is buried."
                    ]
                ),
                mood: .calm,
                cily: .happy,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .dev,
                text: "My cousin said don't bother with the FAFSA.\n\"Your family makes too much. You won't qualify.\"\nSo... I'm just not filing it.",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Every year, billions in aid goes unclaimed\nby people who assumed they wouldn't qualify.",
                mood: .dread,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "$7,000+", label: "max Pell Grant per year — never repaid")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "The FAFSA is free and it unlocks everything:\ngrants you never pay back, work-study,\nand the safest student loans that exist.",
                    variants: [
                        .age(.youngTeen): "The FAFSA is one free form, about 30 minutes.\nIt unlocks college money you never pay back.\nEveryone should file it — no matter the income."
                    ]
                ),
                mood: .calm,
                cily: .happy,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: StoryText(
                    "Loan ranking, learned the hard way:\ngrants first. Subsidized federal — interest paused\nin school. Then unsubsidized. Private? Last. Always.",
                    variants: [
                        .money(.partTimeJob): "You know how hard a paycheck is to earn —\nso rank the debt: grants, then subsidized federal\n(interest paused in school), then unsubsidized. Private last.",
                        .money(.noIncomeYet):  "Write this order down before you ever need it:\ngrants first. Subsidized federal — interest paused\nin school. Then unsubsidized. Private? Last. Always."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Federal loans come with parachutes:\nincome-driven payments, forgiveness paths, pause buttons.\nRefinance to private and the parachutes vanish forever.",
                mood: .tension,
                cily: .worried,
                haptic: .tick,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "A private lender's ad targets Dev: \"Skip the FAFSA — instant approval, money this week.\" What's the move?",
            optionA: StoryChoiceOption(
                icon: "bolt.fill",
                label: "\"Instant approval. Easy.\"",
                sublabel: "Skip the form, take the loan",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Same dollars, very different debt.\nNo income-driven payments. No forgiveness. No pause.\nOne rough year after graduation — no parachute.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Private loans aren't evil — they're just LAST.\nFree money first. Federal second.\nPrivate only when everything else runs out.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "doc.text.fill",
                label: "\"FAFSA first. Thirty minutes.\"",
                sublabel: "Check the free money before any loan",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Filed it. Grant money I never pay back,\nwork-study, AND a subsidized loan offer.\nMy cousin owes me an apology.",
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
                    "A rule worth thousands, {name}:\nnever pay for college money\nbefore checking the free kind. File early — some aid runs out.",
                    variants: [
                        .money(.noIncomeYet): "Years before you need it, you already know it, {name}:\nnever pay for college money before checking the free kind.\nFile early — some aid is first-come, first-served.",
                        .money(.partTimeJob): "Every shift you work is worth more now, {name}:\nnever pay for college money before checking the free kind.\nFile early — some aid is first-come, first-served."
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
            text: "Season finale: Maya stares down two futures —\na campus and a toolbox.\nTime to run the numbers nobody else will.",
            mood: .mystery,
            cily: .thinking,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 5 — ab_05 "College vs Trade School: Run the Numbers" (FINALE)
    // The crew gathers in Jordan's finished apartment. Maya's future gets
    // decided by ROI math, not by vibes. Season resolves.
    // ─────────────────────────────────────────────────────────────────────
    private static let collegeVsTrade = StoryEpisode(
        lessonID: "ab_05",
        episodeNumber: 5,
        title: "{Name} vs. The Fork in the Road",
        tagline: "Campus or toolbox — the crew runs the real numbers.",
        stateFact: .minimumWage,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Jordan's apartment, finally furnished. Pizza boxes.\nThe whole crew. And one very big question.",
                    variants: [
                        .money(.allowanceGifts): "Jordan's apartment, finally furnished — no payment\nplans harmed. Pizza boxes. The crew. One big question.",
                        .money(.partTimeJob):    "Jordan's apartment, finally furnished. Pizza you\nactually chipped in for. And one very big question."
                    ]
                ),
                mood: .calm,
                cily: .happy,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "everyone keeps asking what I'm doing after school\nlike there's ONE right answer??\ncollege? trade school? HELP.",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Nobody helped me calculate it either.\nSo tonight, we do the math nobody teaches.",
                mood: .mystery,
                cily: .thinking,
                haptic: .tap,
                animation: .reveal
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Education ROI: what a path earns you, minus what\nit costs — including the years you're not working.\nA $15k trade cert adding $30k a year? Six-month payback.",
                    variants: [
                        .age(.youngTeen): "Think of school like a purchase:\nwhat it costs vs. how much more it pays you.\nA $15k trade program can pay for itself in months.",
                        .age(.olderTeen): "ROI = lifetime earnings premium minus total cost\nplus opportunity cost. Some degrees are strongly positive.\nSome are negative NPV over an entire career. Major matters."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Here's the floor in {state}: {statefact}\nThat's roughly what no-training work pays.\nEvery path you pick should beat that — by a lot.",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: StoryText(
                    "Electrician apprentices EARN while they train —\n$20-25 an hour, licensed by 22, zero debt.\nMy friend's private-degree debt costs more than this building.",
                    variants: [
                        .money(.partTimeJob): "You know what $20-25 an hour means — apprentices\nearn that WHILE training. Licensed by 22, zero debt.\nMy friend's degree debt costs more than this building."
                    ]
                ),
                mood: .tension,
                cily: .thinking,
                haptic: .tap,
                animation: .push
            ),
            StoryBeat(
                speaker: .dev,
                text: "And if college IS your path: community college\nthen transfer saves $40-60k for the identical diploma.\nThe wage data's public — BLS Occupational Outlook.",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya's leaning toward a famous, expensive school \"because it's THE school.\" What do you tell her?",
                variants: [
                    .money(.allowanceGifts): "Maya's leaning toward a famous, expensive school \"because it's THE school.\" The crew looks at you. What do you tell her?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "sparkles",
                label: "\"Go famous. It'll work out.\"",
                sublabel: "Choose the name, skip the math",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Sticker price: $120k. Starting salary in her field: $43k.\nThe brochure never shows the payback timeline.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam,
                        stat: StoryStat(value: "24 yrs", label: "to break even on the dream school")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "A school isn't wrong because it's pricey —\nit's wrong when the math never recovers.\nRun the numbers FIRST, then choose with open eyes.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "function",
                label: "\"Run YOUR numbers first.\"",
                sublabel: "Median wage, total cost, payback time",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "ok so radiology tech: two years, great pay,\nactual jobs waiting?? why did NOBODY lead with this.\ni have... an actual plan??",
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
                    "And that's the season, {name}.\nLease read. Trap dodged. Credit started.\nAid claimed. Future calculated — by YOU.",
                    variants: [
                        .money(.noIncomeYet): "And that's the season, {name} — all of it banked\nbefore your first paycheck even exists.\nLease, traps, credit, aid, future: you're ready early.",
                        .money(.partTimeJob): "And that's the season, {name} — and unlike most\npeople twice your age, you did it with real\nmoney already in motion. Lease to future: handled."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .jordan,
                text: "A year ago I couldn't read a lease.\nTonight five people planned their futures in my living room.\nAdulting isn't magic. It's just math plus receipts.",
                mood: .triumph,
                cily: .happy,
                haptic: .tap,
                animation: .push
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Adulting 101: complete.\nBut past this city, new worlds are lighting up —\nand your money is finally ready to explore them.",
            mood: .mystery,
            cily: .hype,
            haptic: .medium,
            animation: .reveal
        )
    )
}
