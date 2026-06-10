//
//  Story+TaxTown.swift
//  ecily
//
//  Story episodes for Tax Town. Keys must match Lesson.id values in World.swift.
//
//  Season arc: a government envelope sits unopened on Jordan's desk — he never
//  filed last year's return, and it turns out the IRS owes HIM money. Across
//  eight episodes the crew learns the system beat by beat (Maya gets her first
//  job and a W-4, the W-2s land in January, FICA gets unmasked, April arrives),
//  until the finale where YOU file a complete return and Jordan's refund —
//  one year late — finally comes home.
//

import SwiftUI

enum TaxTownStories {

    static let episodes: [String: StoryEpisode] = [
        "tt_01": theEnvelope,
        "tt_02": dayOnePaperwork,
        "tt_03": januaryCode,
        "tt_04": sevenPointSixFive,
        "tt_05": aprilFifteenth,
        "tt_06": legalCheatCode,
        "tt_07": fiftyRulebooks,
        "tt_08": finalReturn
    ]

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 1 — tt_01 "What Are Taxes?"
    // Season hook: Jordan's unopened IRS envelope. Concept: taxes fund the
    // world you use; fear costs money, knowledge refunds it.
    // ─────────────────────────────────────────────────────────────────────
    private static let theEnvelope = StoryEpisode(
        lessonID: "tt_01",
        episodeNumber: 1,
        title: "{Name} and the Letter Nobody Opens",
        tagline: "Jordan's been hiding something from the government.",
        stateFact: .incomeTax,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: "Saturday afternoon. Jordan's place.\nThere's an envelope on his desk. Government seal.\nIt's been sitting there for three weeks.",
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "ok why is jordan acting WEIRD\nhe won't even look at his own desk\nis he in TROUBLE??",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .jordan,
                text: "It's from the IRS. The tax people.\nI never filed last year. I just... didn't.",
                mood: .dread, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "21", label: "days Jordan has avoided this envelope")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Taxes aren't a monster — they're a membership fee.\nRoads, schools, fire trucks: somebody pays.\nThat somebody is everyone.",
                    variants: [
                        .money(.partTimeJob): "You already pay them — check your pay stub.\nRoads, schools, fire trucks: somebody pays.\nYou're officially a member now.",
                        .money(.allowanceGifts): "You don't pay them yet — but every road\nyou rode today? Somebody's taxes built it.\nSoon that somebody includes you."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "And no — a raise can't shrink your take-home.\nOnly the top slice of your money\never gets the top rate.",
                    variants: [
                        .age(.youngTeen): "Quick myth check: earning more\nnever means keeping less.\nThe math doesn't work that way.",
                        .age(.olderTeen): "Brackets work in slices: only the dollars\nINSIDE a slice get that slice's rate.\nMarginal rate ≠ effective rate. Big difference."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "And it's not just federal.\n{statefact}\nTwo systems, one paycheck.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Jordan grabs the envelope and heads for the shredder. \"If I can't see it, it can't see me.\" What do you say?",
            optionA: StoryChoiceOption(
                icon: "scissors",
                label: "\"Shred it. Problem gone.\"",
                sublabel: "What the IRS doesn't know...",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Plot twist: the IRS already knows.\nJordan's job reports his pay to them directly.\nShredding mail doesn't delete the record.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Tax fear feeds on mystery.\nOpen the letter — it's almost never\nas bad as the dark makes it.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "envelope.open",
                label: "\"Open it. Right now.\"",
                sublabel: "Facts beat fear every time",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "Wait. WAIT.\nIt says I might be OWED money.\nThey've been holding my refund this whole time??",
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
                    "That's the whole secret, {name}.\nTaxes reward the people who look.\nFear costs money. Knowledge refunds it.",
                    variants: [
                        .money(.noIncomeYet): "That's the whole secret, {name}.\nWhen your first paycheck comes, you'll look first.\nFear costs money. Knowledge refunds it."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .dev,
                text: "One catch: to claim that refund,\nJordan has to actually FILE.\nAlso — Maya, didn't you get the job?",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: Maya's first shift.\nDay one, they hand her a form called a W-4.\nShe has no idea what she's signing.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 2 — tt_02 "Your First W-4"
    // Maya's first shift at the smoothie bar. Concept: the W-4 is a dial for
    // withholding; "exempt" is a loan from April-you.
    // ─────────────────────────────────────────────────────────────────────
    private static let dayOnePaperwork = StoryEpisode(
        lessonID: "tt_02",
        episodeNumber: 2,
        title: "{Name} vs. The Day-One Paperwork",
        tagline: "One form decides how much of every paycheck you ever see.",
        stateFact: .workPermit,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Monday. 3:58 PM. Smooth Moves smoothie bar.\nMaya's first shift starts in two minutes.",
                    variants: [
                        .money(.noIncomeYet): "Monday. 3:58 PM. Smooth Moves smoothie bar.\nMaya's first shift — and your preview\nof what day one looks like.",
                        .money(.partTimeJob): "Monday. 3:58 PM. Smooth Moves smoothie bar.\nYou remember this feeling — first shift, new badge.\nMaya's about to live it."
                    ]
                ),
                mood: .hype, cily: .hype, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "EMERGENCY\nthey gave me a FORM. with STEPS.\n\"W-4\"?? am i being audited already",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "One signature.\nEvery paycheck after this gets shaped\nby what she writes in the next five minutes.",
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "The W-4 isn't a test — it's a dial.\nIt tells payroll how much tax to hold back\nfrom every single check.",
                    variants: [
                        .money(.partTimeJob): "You filled one of these too, remember?\nIt's a dial — it sets how much tax\ncomes out of every check you get.",
                        .age(.olderTeen): "No more 'allowances' — the form changed in 2020.\nStep 1 is filing status; for one simple job,\nfill it, sign it, and the default dial works."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Quick {state} check before she clocks in:\n{statefact}\nDay-one paperwork has local rules too.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "I set mine wrong once because a guy\nat work said to. April showed up\nwith a bill I did not have the money for.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "Maya's coworker whispers: \"Write EXEMPT. You keep your whole check. Everybody does it.\" Maya looks at you.",
            optionA: StoryChoiceOption(
                icon: "bolt.fill",
                label: "\"Exempt. Free money.\"",
                sublabel: "Bigger checks now, mystery bill later",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The checks DO feel bigger. For months.\nThen April does the real math.",
                        mood: .dread, cily: .worried, haptic: .heavy, animation: .slam,
                        stat: StoryStat(value: "$412", label: "owed next April — all at once")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "\"Exempt\" isn't a cheat code — it's a loan\nfrom April-you. If you don't truly qualify,\nApril-you pays it back with interest in stress.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "signature",
                label: "\"Step 1. Sign. Done.\"",
                sublabel: "Default withholding fits one simple job",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "name... address... single... signature...\nthat took NINETY SECONDS??\nwhy did that form have a reputation",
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
                    "Day-one paperwork: defeated, {name}.\nThe dial is set, the checks come out right,\nand April holds zero surprises.",
                    variants: [
                        .money(.noIncomeYet): "Now you'll walk into YOUR first day\nalready knowing the form, {name}.\nNinety seconds. Zero panic.",
                        .money(.allowanceGifts): "When your first job hands you this form, {name},\nyou'll be the calmest person in the room.\nNinety seconds. Zero panic."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .dev,
                text: "Fast-forward to January.\nA document shows up with your name on it\nand eight mysterious boxes.",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: the W-2 arrives.\nIt knows exactly what you earned.\nTime to learn to read its language.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 3 — tt_03 "Reading a W-2"
    // January: W-2s land. Jordan's old W-2 is the key to his missing refund.
    // Concept: Box 1 earned, Box 2 already paid — and guard the SSN on it.
    // ─────────────────────────────────────────────────────────────────────
    private static let januaryCode = StoryEpisode(
        lessonID: "tt_03",
        episodeNumber: 3,
        title: "{Name} and the January Code",
        tagline: "Eight boxes. One document. Your whole year in numbers.",
        stateFact: .incomeTax,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "January 28th. Group chat, 7:14 PM.\nThree W-2s land in three inboxes.",
                    variants: [
                        .money(.noIncomeYet): "January 28th. Group chat, 7:14 PM.\nMaya, Dev and Jordan all just received\nthe same mysterious document: a W-2.",
                        .money(.partTimeJob): "January 28th. 7:14 PM.\nYour W-2 just hit your inbox.\nSo did Maya's — and hers is causing problems."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "mine says box 1: $6,400\nbox 2: $512. box 4: $396.80??\nWHO ARE THESE BOXES",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Careful with that thing.\nMy old one is the key to my missing refund.\nTook me a YEAR to realize that.",
                mood: .tension, cily: .thinking, haptic: .tap, animation: .push
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Box 1: what you earned.\nBox 2: federal tax already sent in for you.\nThat's the whole plot, honestly.",
                    variants: [
                        .age(.olderTeen): "Box 1 wages, Box 2 federal withholding,\n4 and 6 are Social Security and Medicare,\n16 and 17 are the state's chapter."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Box 2 is money you ALREADY paid.\nIf it's more than you owe, the difference\ncomes back to you. That's all a refund is.",
                    variants: [
                        .money(.partTimeJob): "Go check your own Box 2 — that's money\nYOU already paid in. If it beats what you owe,\nthe difference comes back. That's a refund.",
                        .money(.allowanceGifts): "Box 2 is money Maya already paid.\nIf it's more than she owes, it comes back.\nA refund isn't a prize — it's change."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Boxes 16 and 17? That's {state}'s chapter.\n{statefact}",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Maya's thumb hovers: screenshot the whole W-2 and post it to the group chat so \"someone smart\" can explain it. Call?",
            optionA: StoryChoiceOption(
                icon: "camera.fill",
                label: "\"Post it. Crowd-source it.\"",
                sublabel: "The chat will explain the boxes",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "DELETE THAT.\nYour Social Security number is printed on it.\nThat screenshot is an identity-theft starter kit.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .alert
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "A W-2 carries your SSN — guard it like cash.\nBesides, you don't need the internet.\nYou can read it yourself. Watch.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "magnifyingglass",
                label: "\"We decode it ourselves.\"",
                sublabel: "Box 2 already knows your refund",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "wait. box 2 says $512 and I'll owe way less...\nso the difference comes BACK to me?\nthis box is my favorite box",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle,
                        stat: StoryStat(value: "$512", label: "Box 2 — already paid in for Maya")
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "You just read the year's scariest document, {name}.\nEight boxes, zero mystery left.",
                    variants: [
                        .money(.noIncomeYet): "When YOUR first W-2 shows up, {name},\nyou'll read it like a menu.\nEight boxes, zero mystery."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .sparkle
            ),
            StoryBeat(
                speaker: .dev,
                text: "Still bugs me, though. Boxes 4 and 6.\nWho exactly takes 7.65% of every check\nand never misses?",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: the case of the missing 7.65%.\nIts name is FICA.\nIt has never lost.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 4 — tt_04 "FICA Taxes"
    // Dev unmasks the 7.65%. Concept: Social Security + Medicare, employer
    // match, and why "off the books" costs more than it saves.
    // ─────────────────────────────────────────────────────────────────────
    private static let sevenPointSixFive = StoryEpisode(
        lessonID: "tt_04",
        episodeNumber: 4,
        title: "{Name} vs. The 7.65 Percent",
        tagline: "Every paycheck. Every time. No exceptions.",
        stateFact: .minimumWage,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: "Tuesday. Dev's lunch break.\nHe's got a calculator out\nand a detective look on his face.",
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Every check. EXACTLY 7.65% gone.\nNot income tax — that's a separate line.\nThis is something else.",
                    variants: [
                        .money(.partTimeJob): "Check your own stub — it's there too.\nEXACTLY 7.65%, every check.\nNot income tax. Something else."
                    ]
                ),
                mood: .tension, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "7.65%", label: "of every paycheck, every time")
            ),
            StoryBeat(
                speaker: .maya,
                text: "is it a SUBSCRIPTION?? did we get scammed\nhow do i cancel it",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Meet FICA: 6.2% Social Security, 1.45% Medicare.\nIt's not a fee — it's retirement checks and\nhealth care for people who clocked in before you.",
                    variants: [
                        .age(.youngTeen): "It's called FICA. It pays for grandparents'\nretirement checks and doctor visits.\nOne day it pays for yours too."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: "Plot twist: your boss matches every cent.\nFor each dollar FICA takes from you,\nthe company puts in another. Quietly.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "And it starts from dollar one.\n{statefact}\nFICA takes its slice even at the floor.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Maya's coworker says the manager will pay \"off the books — cash, no FICA, keep it all.\" Maya's tempted. Your call?",
            optionA: StoryChoiceOption(
                icon: "dollarsign.circle",
                label: "\"Cash. Skip the cut.\"",
                sublabel: "Keep the 7.65% — what could go wrong",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "No pay stub. No proof of income.\nNo Social Security credits banked.\nAnd the job itself? Now the illegal part.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Off the books means off the record.\nThe 7.65% buys you a paper trail —\nand a retirement check with your name on it.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "doc.text.fill",
                label: "\"On the books. Always.\"",
                sublabel: "The stub is proof you exist, financially",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "Real talk — my pay stubs got me approved\nfor my apartment. Proof of income is power.\nThe 7.65% is the price of being legit.",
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
                    "Now nothing on a pay stub can ambush you, {name}.\nYou know every line by name —\nand which ones are working for future-you.",
                    variants: [
                        .money(.noIncomeYet): "Your first stub won't ambush you, {name}.\nYou already know every line by name —\nincluding the one working for future-you.",
                        .money(.partTimeJob): "Your stub has no secrets left, {name}.\nEvery line, named and explained —\nincluding the one working for future-you."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .sparkle
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: April approaches.\nJordan's missing refund has a deadline.\nIt's finally time to FILE.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 5 — tt_05 "Filing Your First Return"
    // April crunch: Jordan files the missed return AND this year's. Concept:
    // filing is checking the math on money already paid; free tools exist.
    // ─────────────────────────────────────────────────────────────────────
    private static let aprilFifteenth = StoryEpisode(
        lessonID: "tt_05",
        episodeNumber: 5,
        title: "{Name} vs. April 15th",
        tagline: "Three days. Two returns. One shot at Jordan's refund.",
        stateFact: .incomeTax,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "April 12th. 8:02 PM.\nThree days until the filing deadline.\nJordan has never filed a return in his life.",
                    variants: [
                        .money(.partTimeJob): "April 12th. 8:02 PM.\nThree days until the deadline — and your own\nW-2 is sitting right there too.",
                        .money(.noIncomeYet): "April 12th. 8:02 PM.\nThree days until the deadline.\nTonight you watch Jordan face the form."
                    ]
                ),
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Two returns. Last year's AND this year's.\nThe letter says claim the refund\nor it's gone. GONE gone.",
                mood: .dread, cily: .worried, haptic: .heavy, animation: .slam
            ),
            StoryBeat(
                speaker: .dev,
                text: "Breathe. Refunds can be claimed up to\nthree years past the deadline.\nBut why give them a free loan any longer?",
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Filing is just telling the IRS what you earned\nand checking the math on what you already paid.\nMost first-timers get money BACK.",
                    variants: [
                        .age(.olderTeen): "The 1040 flow: income, minus deduction,\nequals taxable income. Tax on that,\nminus Box 2 — the leftover is yours or theirs."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "The IRS has free filing tools online.\nW-2 in hand, twenty minutes, done.\nNobody pays to file a simple return.",
                    variants: [
                        .money(.partTimeJob): "Your return would take twenty minutes flat:\none W-2, the IRS's free tools, submit.\nNobody pays to file a simple return."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "And remember the second chapter:\n{statefact}\nFederal isn't always the whole story.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "A storefront sign glows: \"WE FILE FOR YOU — $129. INSTANT REFUND ADVANCE.\" Jordan reaches for his wallet.",
            optionA: StoryChoiceOption(
                icon: "creditcard.fill",
                label: "\"$129? Worth it. Pay.\"",
                sublabel: "Let the pros handle the fear",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The \"pros\" type his one W-2 into\nthe same software he could use free.\nThe \"advance\"? A loan against his own refund.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push,
                        stat: StoryStat(value: "-$129", label: "for twenty minutes of typing")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "A refund advance is borrowing YOUR money\nback from yourself, with a fee on top.\nSimple W-2 return? Free tools. Every time.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "laptopcomputer",
                label: "\"Free file. Tonight. Us.\"",
                sublabel: "One W-2 at a time, together",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "Submitted. BOTH years. It's 9:40 PM.\nThe screen says refund: $738.\nI avoided this for a YEAR?",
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
                    "Filed with three days to spare, {name}.\nThe scariest monster in Tax Town\nturned out to be twenty minutes long.",
                    variants: [
                        .money(.noIncomeYet): "Filed with three days to spare.\nAnd when your turn comes, {name},\nyou'll file like you've done it for years."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .maya,
                text: "ok but the app asked about \"deductions\"\nand i just clicked the default??\ndid i leave money on the table",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: the standard deduction —\nthe legal cheat code\nmost teens don't know they're holding.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 6 — tt_06 "Tax Deductions 101"
    // A $149 "Tax Guru" ad vs the free shield everyone already has. Concept:
    // standard deduction wipes out most teen income — that's why refunds land.
    // ─────────────────────────────────────────────────────────────────────
    private static let legalCheatCode = StoryEpisode(
        lessonID: "tt_06",
        episodeNumber: 6,
        title: "{Name} and the Legal Cheat Code",
        tagline: "The government built you a shield. Most people never raise it.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: "Thursday night. Maya's feed.\nAn ad: \"TAX GURU PRO — unlock the SECRET\ndeductions they hide from you. $149.\"",
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "SECRET deductions??\nwhat if i've been OVERPAYING\nthis guy has a lamborghini in the thumbnail",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .dev,
                text: "Rule of thumb:\nthe louder the Lamborghini,\nthe quieter the math.",
                mood: .calm, cily: .thinking, haptic: .tick, animation: .drift
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: "Here's the real \"secret\": the standard deduction.\nAround $15,000 of income the feds don't tax —\nit adjusts every year. Everyone gets it. Free.",
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Maya made $6,400 this year.\nThat's UNDER the deduction.\nHer federal income tax is literally zero.",
                    variants: [
                        .money(.partTimeJob): "Most teen paychecks land under the deduction —\nyours probably does too. Federal income tax: zero.\nThat's why filing gets your withholding BACK.",
                        .age(.youngTeen): "Maya earned $6,400. The shield covers way more.\nSo the tax on her income? Zero.\nEvery dollar Box 2 held gets returned."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "That's why my refund was big.\nEverything Box 2 held back came home.\nThe shield did the work — FICA stays, though.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "The $149 \"Tax Guru\" promises Maya deductions \"the IRS doesn't want teens to know.\" Buy in, or trust the shield?",
            optionA: StoryChoiceOption(
                icon: "sparkles",
                label: "\"$149 for the secrets.\"",
                sublabel: "Lamborghini guy must know something",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The \"secrets\" arrive: a PDF telling her\nto take... the standard deduction.\nShe paid $149 for the thing she already had.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Anyone selling \"secret\" deductions to a teen\nis selling the standard deduction in a trench coat.\nKeep the $149. The shield was always yours.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "shield.fill",
                label: "\"Trust the shield.\"",
                sublabel: "Standard deduction — automatic, free, huge",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "so the government just... doesn't tax\nmy first $15k?? and the app applies it FOR me??\nrefund SECURED. guru BLOCKED.",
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
                    "Less taxable income means less tax —\nthat's the whole game, {name}.\nAnd your opening move is always free.",
                    variants: [
                        .money(.noIncomeYet): "When you start earning, {name},\nthe shield's already up — automatically.\nYour opening move is always free.",
                        .money(.allowanceGifts): "When real paychecks start, {name},\nthe shield's already up — automatically.\nYour opening move is always free."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .sparkle
            ),
            StoryBeat(
                speaker: .dev,
                text: "Federal's settled, then. But —\nhas anyone actually looked at\nthe STATE line on their stub?",
                mood: .mystery, cily: .thinking, haptic: .tap, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: fifty states, fifty rulebooks.\nWhat does {state} take —\nand what do the zero-tax states know?",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 7 — tt_07 "State Taxes Deep Dive"
    // Jordan weighs two identical job offers in different states. Concept:
    // salary is the headline, take-home is the story.
    // ─────────────────────────────────────────────────────────────────────
    private static let fiftyRulebooks = StoryEpisode(
        lessonID: "tt_07",
        episodeNumber: 7,
        title: "{Name} vs. The Fifty Rulebooks",
        tagline: "Same paycheck, different state, different number.",
        stateFact: .incomeTax,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: "Sunday night. Jordan has two job offers\non the table. Same pay.\nDifferent states.",
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Identical offers. $30k each.\nOne in Texas, one in California.\nDev says they are NOT identical.",
                mood: .tension, cily: .thinking, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .dev,
                text: "They're not.\nOne state takes a slice. One takes none.",
                mood: .tension, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$0 vs $600+", label: "state income tax on the same $30k")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Every state writes its own tax rulebook.\nTexas and Florida: zero income tax.\nCalifornia's top rate climbs to 13.3%.",
                    variants: [
                        .age(.youngTeen): "Each state picks its own slice.\nSome take nothing. Some take a lot.\nThe same job pays different in different states."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "So what about home?\n{statefact}\nThat's YOUR rulebook.",
                    variants: [
                        .money(.partTimeJob): "Your own stub already answers this —\nfind the state line. {statefact}\nThat's YOUR rulebook.",
                        .money(.allowanceGifts): "You'll meet this on your first stub.\n{statefact}\nThat's YOUR rulebook."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: "Heads up: zero-tax states aren't \"free.\"\nThey fund roads with sales and property taxes.\nThe rulebook just hides the slice elsewhere.",
                mood: .calm, cily: .thinking, haptic: .tick, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: "Jordan's thumb hovers over ACCEPT on the offer with the cooler city — zero math done. One sentence before he taps?",
            optionA: StoryChoiceOption(
                icon: "hand.thumbsup.fill",
                label: "\"Vibes. Take the cool city.\"",
                sublabel: "Pay is pay, right?",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Month one: the state line bites his check.\nSame salary as the other offer —\nhundreds less actually landing each year.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Salary is the headline.\nTake-home is the story.\nRun the state line BEFORE you sign.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "checkmark.seal.fill",
                label: "\"Compare TAKE-HOME first.\"",
                sublabel: "Salary minus state tax = the real offer",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "Ran both. The zero-tax one nets more,\nbut the cool city's close after rent math.\nNow it's a CHOICE, not a coin flip.",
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
                    "You can price a paycheck in any state now, {name}.\nThat one skill follows you for fifty years.",
                    variants: [
                        .money(.noIncomeYet): "One day a recruiter quotes you a number, {name} —\nand you'll know exactly which question to ask.\nThat skill follows you for fifty years.",
                        .money(.partTimeJob): "Every offer you ever get, {name},\nyou'll price in take-home, not headline.\nThat skill follows you for fifty years."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .sparkle
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: the season finale.\nA complete return. Every skill at once.\nThe Tax Master Challenge.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 8 — tt_08 "Tax Master Challenge" — SEASON FINALE
    // You file a complete mock return while the crew watches. Jordan's
    // year-late refund lands. The kid who feared the envelope runs Tax Town.
    // ─────────────────────────────────────────────────────────────────────
    private static let finalReturn = StoryEpisode(
        lessonID: "tt_08",
        episodeNumber: 8,
        title: "{Name} vs. The Final Return",
        tagline: "Everything Tax Town taught you, on one form.",
        stateFact: .incomeTax,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Season finale. Cily's place.\nOne mock W-2 with your name on it.\nOne blank return. The whole crew watching.",
                    variants: [
                        .money(.noIncomeYet): "Season finale. Cily's place.\nA practice W-2 with YOUR name on it —\nyour first return, before your first paycheck.",
                        .money(.partTimeJob): "Season finale. Cily's place.\nA mock W-2 with your name on it —\nand this time, you know every box on sight."
                    ]
                ),
                mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "you've GOT this.\nyou taught me the W-2 boxes last week.\navenge jordan's lost year.",
                mood: .hype, cily: .hype, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My refund hit yesterday, by the way.\nOne year late. Don't be me — be you.",
                mood: .triumph, cily: .happy, haptic: .medium, animation: .push,
                stat: StoryStat(value: "$738", label: "Jordan's refund — claimed, finally")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Run the flow: wages from Box 1,\nsubtract the standard deduction,\ntax the rest — minus Box 2 already paid.",
                    variants: [
                        .age(.olderTeen): "Full flow: income to AGI, minus the standard\ndeduction, tax the taxable income,\nsubtract withholding. The remainder settles it."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Then the second chapter:\n{statefact}\nFederal and state. Two returns, one story.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .maya,
                text: StoryText(
                    "and boxes 4 and 6 just sit there for info —\nFICA doesn't come back. i KNOW things now.",
                    variants: [
                        .money(.partTimeJob): "and boxes 4 and 6 just sit there for info —\nyour FICA doesn't come back. we KNOW things now.",
                        .money(.allowanceGifts): "and boxes 4 and 6 just sit there for info —\nFICA never comes back. we KNOW things now."
                    ]
                ),
                mood: .hype, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Last screen. The submit button glows. Dev asks: \"Did you check the numbers against the W-2... or are we vibing?\"",
            optionA: StoryChoiceOption(
                icon: "paperplane.fill",
                label: "\"Vibing. SUBMIT.\"",
                sublabel: "It's probably fine",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Box 1 typo: one extra zero.\nThe form now thinks you earned ten times more.\nYour refund flips into a four-figure bill.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Typos are the #1 first-timer mistake.\nThirty seconds of checking beats\nweeks of filing an amended return.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "checkmark.circle.fill",
                label: "\"Check every box. Then send.\"",
                sublabel: "W-2 in one hand, form in the other",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Box 1 matches. Box 2 matches.\nDeduction applied. Refund: $511.\nClean run. Send it.",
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
                    "Filed. Refund secured. Season complete.\n{Name} — the kid who feared the envelope\nis now who the group chat calls in April.",
                    variants: [
                        .money(.noIncomeYet): "Filed — before your first real paycheck even exists.\nWhen it finally lands, {name},\nTax Town will already live in your head.",
                        .money(.allowanceGifts): "Filed. Season complete.\n{Name} — the kid on allowance just out-taxed\nevery adult who pays $129 in a strip mall."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Tax Town goes quiet behind you.\nBut across the river, a new city glows —\nand it's been keeping a score on you all along.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )
}
