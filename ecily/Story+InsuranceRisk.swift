//
//  Story+InsuranceRisk.swift
//  ecily
//
//  Story episodes for Insurance & Risk. Keys must match Lesson.id values
//  in World.swift (ir_01…ir_06).
//
//  Season arc: Jordan (19) just moved into his first apartment with his
//  first car and his first real paycheck — and every episode, one more
//  thing tries to take it from him. The crew builds his protection stack
//  piece by piece, and you're the one who keeps seeing the math first.
//

import SwiftUI

enum InsuranceRiskStories {

    static let episodes: [String: StoryEpisode] = [
        "ir_01": whatIsInsurance,
        "ir_02": healthDecoded,
        "ir_03": carInsurance,
        "ir_04": rentersInsurance,
        "ir_05": lifeInsurance,
        "ir_06": safetyNets
    ]

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 1 — ir_01 "What Is Insurance?"
    // Concept: risk transfer — small certain cost beats huge rare loss.
    // Jordan's moving day; Maya finds the "$104/mo for nothing" line item.
    // ─────────────────────────────────────────────────────────────────────
    private static let whatIsInsurance = StoryEpisode(
        lessonID: "ir_01",
        episodeNumber: 1,
        title: "{Name} vs. The $30,000 Question",
        tagline: "Jordan pays $104 a month for nothing. Or for everything.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Saturday. Moving day.\nJordan's first apartment. Boxes everywhere.",
                    variants: [
                        .money(.noIncomeYet):    "Saturday. Moving day.\nJordan's first apartment — and you're on box duty.",
                        .money(.allowanceGifts): "Saturday. Moving day.\nJordan's first apartment. You carried the heavy box.",
                        .money(.partTimeJob):    "Saturday. Moving day.\nYou skipped a shift to help Jordan move in."
                    ]
                ),
                mood: .calm,
                cily: .happy,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "JORDAN. your budget app is open.\n\"insurance — $104/mo\"???\nthat's money for literally NOTHING.",
                mood: .tension,
                cily: .thinking,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Nothing — until the one day it's everything.\nHere's what one uninsured bad day costs.",
                mood: .mystery,
                cily: .worried,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "$30,000", label: "one at-fault accident, no coverage")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "It's a trade. You pay small and certain.\nThey pay huge and rare.\n$1,248 a year vs. maybe $30,000 in one second.",
                    variants: [
                        .age(.youngTeen): "It's a trade.\nYou pay a little every month, guaranteed.\nThey pay the giant bill if disaster hits.",
                        .moneyAge(.partTimeJob, .olderTeen): "It's risk transfer. Premiums are the certain cost.\nThe insurer absorbs the catastrophic one.\n$1,248/year vs. a $30,000 wipeout."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Two words to own: premium and deductible.\nPremium = your monthly side of the deal.\nDeductible = your share before they cover the rest.",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My coworker dropped his coverage to save cash.\nFender bender. $4,200. Out of his own pocket.\nHe's still paying it off.",
                mood: .tension,
                cily: .worried,
                haptic: .tap,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Jordan's first month is TIGHT. He could cancel the insurance and finally afford a couch. What do you tell him?",
                variants: [
                    .money(.partTimeJob): "Jordan's first month is TIGHT — and you know that feeling from your own paycheck. Cancel the insurance for a couch?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "sofa.fill",
                label: "\"Cancel it. Couch first.\"",
                sublabel: "Keep the cash, carry the risk",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Three weeks later. Parking garage pillar.\nCrunch. $1,900 bumper.\nNo coverage means no help.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam,
                        stat: StoryStat(value: "$1,900", label: "all his — coverage was $104")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's risk retention without a cushion.\nKeep insurance for losses you can't absorb —\nand this never wrecks a month again.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "shield.fill",
                label: "\"Keep it. Floor-sit a month.\"",
                sublabel: "Protect the downside, couch can wait",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "Hit that same pillar three weeks later.\nInsurance covered it past my $500 deductible.\nThe floor is honestly not that bad.",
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
                    "You saw it before anyone, {name}:\ninsurance isn't paying for nothing.\nIt's paying so one bad day can't take everything.",
                    variants: [
                        .money(.noIncomeYet):    "You saw it before anyone, {name}.\nWhen your stuff is on the line someday,\nyou'll already know this trade by heart.",
                        .money(.allowanceGifts): "You saw it before anyone, {name}.\nSmall certain cost, huge rare loss —\nyou'll make this trade for real someday soon."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .dev,
                text: "One thing bugs me though.\nA pole costs $1,900.\nWhat does a hospital cost?",
                mood: .mystery,
                cily: .thinking,
                haptic: .tap,
                animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: Dev slips in a stockroom —\nand meets the most expensive ice pack in town.",
            mood: .mystery,
            cily: .worried,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 2 — ir_02 "Health Insurance Decoded"
    // Concept: premium / deductible / copay / coinsurance / out-of-pocket
    // max. Dev's ER trip makes every term real.
    // ─────────────────────────────────────────────────────────────────────
    private static let healthDecoded = StoryEpisode(
        lessonID: "ir_02",
        episodeNumber: 2,
        title: "{Name} vs. The $9,000 Ice Pack",
        tagline: "Dev fell for half a second. The bill lasted four pages.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Tuesday. 6:12 PM.\nDev slips on a wet stockroom floor at work.\nWrist first. ER next.",
                    variants: [
                        .money(.noIncomeYet):    "Tuesday. 6:12 PM.\nDev slips at his job. Wrist first. ER next.\nYour group chat goes vertical.",
                        .money(.partTimeJob):    "Tuesday. 6:12 PM.\nDev slips at work — the same kind of shift you work.\nWrist first. ER next."
                    ]
                ),
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .maya,
                text: "DEV IS OK but the bill just came\nFOUR PAGES\nwho charges for an ICE PACK",
                mood: .dread,
                cily: .worried,
                haptic: .medium,
                animation: .push
            ),
            StoryBeat(
                speaker: .narrator,
                text: "X-ray. Splint. Two hours of waiting room.\nThe sticker price, before insurance:",
                mood: .mystery,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "$9,412", label: "one ER visit, pre-insurance")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: "Five words unlock every health plan:\npremium, deductible, copay, coinsurance —\nand out-of-pocket max: the most a year can cost you.",
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: StoryText(
                    "The out-of-pocket max is your ceiling.\nOnce you hit it, insurance pays the rest. All of it.\nThat number IS your worst-case year.",
                    variants: [
                        .age(.youngTeen): "Out-of-pocket max = the ceiling.\nThe most one bad year can ever cost you.\nAfter that, insurance pays everything.",
                        .age(.olderTeen): "The out-of-pocket max is your financial ceiling.\nBudget for THAT number, not the premium.\nIt's the worst case you're actually signing up for."
                    ]
                ),
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: "Reading my paperwork one-handed.\n\"THIS IS NOT A BILL.\"\nMost terrifying not-a-bill of my life.",
                mood: .tension,
                cily: .worried,
                haptic: .tap,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Jordan's job just offered him health plans. He's about to pick purely by the lowest monthly premium. What do you say?",
                variants: [
                    .money(.fullTimeJob): "Jordan's open enrollment packet looks just like yours will. He's picking by lowest premium alone. What do you say?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "tag.fill",
                label: "\"Cheapest premium. Easy.\"",
                sublabel: "Judge the plan by one number",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The cheap plan hid an $8,000 deductible.\nOne Dev-style ER trip later,\nJordan pays nearly all of it himself.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam,
                        stat: StoryStat(value: "$8,000", label: "deductible the low premium hid")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Premium is the price to play.\nDeductible and out-of-pocket max\nare what a bad year actually costs. Read all three.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "doc.text.magnifyingglass",
                label: "\"Check the whole picture.\"",
                sublabel: "Premium AND deductible AND the max",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "Slightly higher premium, way lower ceiling.\nIf I have a Dev year, I'm covered.\nIf I don't, I barely notice the difference.",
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
                    "Dev's $9,412 became a few hundred — because\nsomeone read the plan before the fall, {name}.\nMost people learn these words FROM the bill. Not you.",
                    variants: [
                        .money(.noIncomeYet):    "Dev's $9,412 became a few hundred.\nYou'll pick your own plan one day, {name} —\nand you'll read it like a pro before anything falls.",
                        .money(.allowanceGifts): "Dev's $9,412 became a few hundred.\nOne day a plan with your name on it shows up, {name}.\nNow you'll know exactly which numbers matter."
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
            text: "Next episode: Jordan finds a $3,500 car he loves.\nThen the insurance quote arrives —\nand it costs more than the car payment.",
            mood: .mystery,
            cily: .hype,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 3 — ir_03 "Car Insurance 101"
    // Concept: liability vs. collision vs. comprehensive, 25/50/25 limits,
    // why teen quotes are brutal, and why you ALWAYS compare three quotes.
    // ─────────────────────────────────────────────────────────────────────
    private static let carInsurance = StoryEpisode(
        lessonID: "ir_03",
        episodeNumber: 3,
        title: "{Name} vs. The Quote of Doom",
        tagline: "The car costs $3,500. Insuring a 19-year-old? Hold on.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Sunday. A used-car lot.\nJordan found it: silver, dented, perfect. $3,500.\nThen he opens the first insurance quote.",
                    variants: [
                        .money(.noIncomeYet):    "Sunday. A used-car lot.\nJordan found his car: silver, dented, perfect.\nYou're there when the insurance quote loads.",
                        .money(.partTimeJob):    "Sunday. A used-car lot.\nJordan's car fund and your paycheck math agree:\n$3,500 works. Then the insurance quote loads."
                    ]
                ),
                mood: .hype,
                cily: .hype,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: "His face does something complicated.",
                mood: .tension,
                cily: .worried,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "$310/mo", label: "first quote — more than the car payment")
            ),
            StoryBeat(
                speaker: .maya,
                text: "THREE HUNDRED TEN DOLLARS\na MONTH??\nfor a car that costs $3,500???",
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
                    "Young drivers crash more, so quotes run high.\nBut there are levers: good grades discount,\na defensive driving course, higher deductible.",
                    variants: [
                        .age(.youngTeen): "New drivers crash more, so quotes start high.\nGood grades can literally lower the price.\nSo can a defensive driving class.",
                        .age(.olderTeen): "Young drivers are priced as higher risk.\nLevers: good-student discount, defensive driving,\nhigher deductible, joining a family policy if you can."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Decode the numbers like 25/50/25:\n$25k per person, $50k per accident, $25k property.\nThat's liability — the part the law requires.",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Here's the part nobody told me:\nabout 1 in 8 drivers out there has NO insurance.\nUninsured motorist coverage exists because of them.",
                mood: .tension,
                cily: .worried,
                haptic: .tap,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Jordan finds a bargain quote: state-minimum coverage, no shopping around. \"It's legal, it counts.\" What do you tell him?",
                variants: [
                    .money(.partTimeJob): "Jordan finds one bargain quote: state-minimum coverage, done in two minutes between your shifts. What do you tell him?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "bolt.fill",
                label: "\"Take it. It's legal.\"",
                sublabel: "First quote, minimum limits, done",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Months later: a real accident, Jordan at fault.\nThe other driver's medical bills pass $25k —\nand everything past his limit lands on Jordan.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "State minimums are floors, not protection.\nLimits should match real-world bills.\nNow you know what those numbers are FOR.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "list.number",
                label: "\"Three quotes. Real limits.\"",
                sublabel: "Same coverage, let insurers compete",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Twenty minutes of comparing later:\nsame solid coverage, $48 a month cheaper.\nThat's almost $600 a year for doing homework.",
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
                    "Same driver, same car, wildly different prices —\nuntil someone made them compete, {name}.\nComparing quotes is the easiest money in insurance.",
                    variants: [
                        .money(.noIncomeYet):    "Same driver, same car, wildly different prices.\nWhen YOUR first quote loads someday, {name},\nyou'll already know: never take the first number.",
                        .money(.allowanceGifts): "Same driver, same car, wildly different prices.\nFile this one away, {name} —\nyour first car quote will try the same trick."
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
                text: "ok the CAR is protected.\nbut jordan's whole apartment is full of stuff\nand i just smelled smoke in his hallway. joking. mostly.",
                mood: .mystery,
                cily: .thinking,
                haptic: .tap,
                animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: a pipe two floors up,\na cousin who lost everything —\nand the $15 decision Jordan keeps postponing.",
            mood: .mystery,
            cily: .worried,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 4 — ir_04 "Renters Insurance"
    // Concept: landlord's policy covers the building, never your stuff;
    // replacement cost vs. actual cash value.
    // ─────────────────────────────────────────────────────────────────────
    private static let rentersInsurance = StoryEpisode(
        lessonID: "ir_04",
        episodeNumber: 4,
        title: "{Name} vs. The Fifteen-Dollar Force Field",
        tagline: "The landlord's insurance covers the walls. Not one sock inside them.",
        coldOpen: [
            StoryBeat(
                speaker: .maya,
                text: StoryText(
                    "guys. my cousin's apartment flooded last night.\nlaptop. clothes. everything.\nlandlord's insurance said: not our problem.",
                    variants: [
                        .money(.noIncomeYet):    "guys. my cousin's apartment flooded last night.\nlaptop, clothes, EVERYTHING gone.\nimagine your whole room, just... gone.",
                        .money(.partTimeJob):    "guys. my cousin's apartment flooded last night.\nlaptop, clothes, everything she'd bought with her checks.\nlandlord's insurance said: not our problem."
                    ]
                ),
                mood: .dread,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "She added it up at 2 AM.\nEverything she owned, gone in one night:",
                mood: .mystery,
                cily: .worried,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "$3,400", label: "laptop + clothes + everything else")
            ),
            StoryBeat(
                speaker: .jordan,
                text: "...I live two floors under a stranger's bathroom.\nAnd I've been postponing renters insurance\nsince the day I moved in.",
                mood: .tension,
                cily: .thinking,
                haptic: .medium,
                animation: .push
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: "Here's the trap: the landlord's policy\ncovers the BUILDING. Walls, pipes, roof.\nYour stuff inside it? That's all on you.",
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Renters insurance runs about $15 a month.\nIt covers your stuff, liability if someone's hurt,\nand a hotel if your place becomes unlivable.",
                    variants: [
                        .age(.youngTeen): "Renters insurance is about $15 a month.\nIt replaces your stuff after fire, theft, or floods —\nand even pays for a hotel if you can't stay home.",
                        .moneyAge(.partTimeJob, .olderTeen): "About $15/month — call it two hours of work.\nPersonal property, liability, additional living expenses.\nYour laptop alone outvalues a year of premiums."
                    ]
                ),
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Jordan's finger hovers over the renters insurance signup. \"Fifteen a month for stuff that'll never happen?\" What do you say?",
            optionA: StoryChoiceOption(
                icon: "hand.wave.fill",
                label: "\"Skip it. Odds are fine.\"",
                sublabel: "Bet everything on a quiet year",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Six weeks later: the upstairs pipe finally bursts.\nLaptop, mattress, clothes — soaked.\nThe landlord's policy fixes the ceiling. Only the ceiling.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's the gap nobody sees until they're in it.\nThe building was covered. His life inside it wasn't.\n$15 a month is what closes that gap.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "checkmark.shield.fill",
                label: "\"Sign up — replacement cost.\"",
                sublabel: "Full replace price, not depreciated value",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Smart catch on \"replacement cost\" too.\nActual cash value pays what old stuff is WORTH —\nyour aging laptop would've gotten $400, not $1,500.",
                        mood: .triumph,
                        cily: .celebrating,
                        haptic: .success,
                        animation: .push,
                        celebration: .sparkle,
                        stat: StoryStat(value: "$1,500", label: "replacement cost vs. $400 cash value")
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "When that pipe finally burst — and it did —\nJordan's claim covered everything, {name}.\nTwo lattes a month bought back his whole room.",
                    variants: [
                        .money(.noIncomeYet):    "When that pipe finally burst — and it did —\nJordan's claim covered everything, {name}.\nYour first apartment will come with this exact choice.",
                        .money(.allowanceGifts): "When that pipe finally burst — and it did —\nJordan's claim covered everything, {name}.\nRemember this one: it's the cheapest win in insurance."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .narrator,
                text: "That night, Jordan's phone buzzes.\nA DM from a \"financial advisor\":\n\"bro. one product. insurance that makes you RICH.\"",
                mood: .mystery,
                cily: .worried,
                haptic: .tap,
                animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: the smooth talker, the $300-a-month\n\"investment\" — and the question that unravels the pitch:\nwho actually depends on you?",
            mood: .mystery,
            cily: .thinking,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 5 — ir_05 "Life Insurance Basics"
    // Concept: term vs. whole life; you only need life insurance when
    // someone depends on your income. Jordan vs. the commission machine.
    // ─────────────────────────────────────────────────────────────────────
    private static let lifeInsurance = StoryEpisode(
        lessonID: "ir_05",
        episodeNumber: 5,
        title: "{Name} vs. The Smooth Talker",
        tagline: "He's got a nice watch, a friendly smile, and a $300-a-month product.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "A coffee shop. The DM guy showed up in person.\nNice watch. Big smile. One product to pitch:\nwhole life insurance. For a 19-year-old.",
                    variants: [
                        .money(.noIncomeYet):    "A coffee shop. The DM guy showed up in person.\nNice watch. Big smile. He's pitching Jordan —\nbut his eyes keep checking who else is at the table.",
                        .money(.partTimeJob):    "A coffee shop. The DM guy showed up in person.\nNice watch. Big smile. And when he hears\nyou have a job too, he pulls up a second chair."
                    ]
                ),
                mood: .tension,
                cily: .worried,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "\"it's not insurance, it's an INVESTMENT\"\n\"it builds CASH VALUE\"\nok i'm not gonna lie. he's kind of convincing??",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "The number on his glossy brochure:",
                mood: .mystery,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "$300/mo", label: "whole life, starting today, \"locked in\"")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: "First question before ANY life insurance:\ndoes someone depend on your income to live?\nNo dependents = no need yet. That's the whole test.",
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Ran the numbers. Two flavors exist:\nterm = pure protection, cheap.\nWhole life = same payout, 5 to 10 times the price.",
                    variants: [
                        .age(.youngTeen): "Two flavors of life insurance exist.\nTerm: simple protection, costs little.\nWhole life: same payout, way more money.",
                        .age(.olderTeen): "Term: level premiums, pure death benefit.\nWhole life: 5–10x the premium for the same benefit,\nplus a \"cash value\" that grows slower than investing."
                    ]
                ),
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Asked the guy what HE makes if I sign.\nLong pause. \"That's not really relevant—\"\nIt's most of my first year of payments, isn't it.",
                mood: .tension,
                cily: .worried,
                haptic: .tap,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "The pen is literally in Jordan's hand. Maya's whispering \"it's an investment though.\" What do you say?",
                variants: [
                    .money(.partTimeJob): "The pen is in Jordan's hand — and the guy says he can \"do a starter plan\" for you too. What do you say?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "signature",
                label: "\"It's investing. Sign it.\"",
                sublabel: "Lock in the whole life plan now",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Quick math on what just got signed:\nat 25, term with the SAME payout runs ~$25–30/mo.\nThe $270/mo difference, invested, builds real wealth.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "No shame — that pitch works on adults every day.\nThe rule that beats it: buy term when someone\ndepends on you, and invest the difference yourself.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "person.crop.circle.badge.questionmark",
                label: "\"Who depends on you?\"",
                sublabel: "No dependents = no need yet",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .jordan,
                        text: "...nobody. Nobody depends on my income.\nPen's down. When I have a family someday:\nterm policy, invest the difference. Thanks for the save.",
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
                    "One honest question beat a whole sales script, {name}.\nLife insurance is for the people who'd be stranded\nwithout your paycheck. Right now? Invest in YOU.",
                    variants: [
                        .money(.noIncomeYet):    "One honest question beat a whole sales script, {name}.\nSomeday a smooth talker will find you too —\nand you'll already know the question that ends the pitch.",
                        .money(.allowanceGifts): "One honest question beat a whole sales script, {name}.\nKeep it loaded for later: who depends on my income?\nThat answer decides everything."
                    ]
                ),
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .dev,
                text: "Wild realization while staring at my pay stub:\nwe've ALL been paying for insurance this whole time.\nLook. \"Social Security — 6.2%.\" Every. Single. Check.",
                mood: .mystery,
                cily: .thinking,
                haptic: .tap,
                animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Season finale: where that 6.2% actually goes,\nthe coworker who got laid off —\nand the safety net you've been funding all along.",
            mood: .mystery,
            cily: .hype,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 6 — ir_06 "Government Safety Nets" — SEASON FINALE
    // Concept: Social Security, Medicare, Medicaid, unemployment insurance —
    // the coverage already coming out of every paycheck. Resolves the season.
    // ─────────────────────────────────────────────────────────────────────
    private static let safetyNets = StoryEpisode(
        lessonID: "ir_06",
        episodeNumber: 6,
        title: "{Name} vs. The Mystery Deduction",
        tagline: "You've been paying for insurance since your first paycheck. Time to meet it.",
        stateFact: .incomeTax,
        coldOpen: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Okay, pay stub forensics. Every check, two lines:\nSocial Security, 6.2%. Medicare, 1.45%.\nWHERE does it go? Asking for all of us.",
                    variants: [
                        .money(.noIncomeYet):    "Okay, pay stub forensics on MY check.\nSocial Security, 6.2%. Medicare, 1.45%.\nWhen you start working, these find you too.",
                        .money(.partTimeJob):    "Okay, pull up your own pay stub. Same two lines:\nSocial Security, 6.2%. Medicare, 1.45%.\nWHERE does it go? Asking for both of us."
                    ]
                ),
                mood: .tension,
                cily: .thinking,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Before anyone can answer,\nJordan's phone lights up. His coworker Rosa:\n\"they laid off my whole shift today.\"",
                mood: .dread,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Two questions, one episode:\nwhere the money goes — and what it does\nwhen everything goes wrong.",
                mood: .mystery,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "6.2%", label: "of every paycheck, every time")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: "That 6.2% is insurance you're already buying.\nSocial Security builds your future retirement benefit —\nand covers you NOW if disability ever stops your income.",
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: StoryText(
                    "The full safety net, fast: Medicare = health\ncoverage at 65+. Medicaid = coverage if income's low.\nUnemployment = a bridge when you're laid off.",
                    variants: [
                        .age(.youngTeen): "The safety net, fast: Medicare helps older people\npay for healthcare. Medicaid helps people with low income.\nUnemployment helps when someone loses their job.",
                        .age(.olderTeen): "The stack: Medicare at 65+, Medicaid below income\nthresholds, SSDI if disability hits, and unemployment —\npartial income replacement while you job-hunt."
                    ]
                ),
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "And a {state} note while we're reading pay stubs:\n{statefact}",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: "Rosa won't file for unemployment. \"It's a handout. I'm too embarrassed.\" Jordan asks what you think. What do you say?",
            optionA: StoryChoiceOption(
                icon: "figure.walk",
                label: "\"Respect. Tough it out.\"",
                sublabel: "Skip the system, drain the savings",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Five weeks of job hunting on savings alone.\nRosa's emergency fund — gone.\nThe benefit she'd already paid for sat unclaimed.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Unemployment isn't a handout — it's insurance\nshe funded with every paycheck she ever earned.\nUsing it is the system working exactly as designed.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "checkmark.seal.fill",
                label: "\"File this week. It's YOURS.\"",
                sublabel: "Insurance she already paid for",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Rosa files that same week — smart, since\nprocessing takes two to three weeks anyway.\nRoughly 40–50% of her pay bridges the job hunt.",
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
                    "Look at what this crew built in six episodes, {name}:\ncar, health, home, future — covered, eyes open.\nThat mystery 6.2%? You know exactly what it buys now.",
                    variants: [
                        .money(.noIncomeYet):    "Look at what this crew built in six episodes, {name}.\nYour first paycheck will have those two lines on it —\nand you'll be the rare person who knows what they buy.",
                        .money(.allowanceGifts): "Look at what this crew built in six episodes, {name}.\nWhen paychecks start, the safety net starts with them —\nand you already know the whole map."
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
                text: "One year out on my own. Car, health, apartment,\nthe pitch I didn't sign, the net underneath it all.\nThe protection stack is COMPLETE. Crew did that.",
                mood: .triumph,
                cily: .happy,
                haptic: .tap,
                animation: .push
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Everything you build is protected now.\nNext world: the stuff nobody teaches —\nuntil life quizzes you on it first.",
            mood: .mystery,
            cily: .hype,
            haptic: .medium,
            animation: .reveal
        )
    )
}
