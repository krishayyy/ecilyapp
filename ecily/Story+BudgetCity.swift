//
//  Story+BudgetCity.swift
//  ecily
//
//  Budget City episodes, keyed by Lesson.id. Season arc: ten weeks to
//  Solstice Fest — the crew builds every money skill to make the $180 ticket.
//

import SwiftUI

enum BudgetCityStories {

    static let episodes: [String: StoryEpisode] = [
        "bc_01": whatIsMoney,     "bc_02": needsVsWants,    "bc_03": firstBudget,
        "bc_04": emergencyFund,   "bc_05": bankingBasics,   "bc_06": opportunityCost,
        "bc_07": scamProtection,  "bc_08": budgetChallenge, "bc_09": chooseYourBank,
        "bc_10": adsHackYourBrain
    ]

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 1 — bc_01 "What Is Money?"
    // Barter chaos at the yard sale shows why money exists. Seeds the
    // season goal: Solstice Fest tickets, $180, ten weeks out.
    // ─────────────────────────────────────────────────────────────────────
    private static let whatIsMoney = StoryEpisode(
        lessonID: "bc_01",
        episodeNumber: 1,
        title: "{Name} vs. The Yard Sale Standoff",
        tagline: "Ten weeks to Solstice Fest. Zero dollars. One pile of old hoodies.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Saturday. 9:02 AM.\nSolstice Fest tickets drop in ten weeks. $180.\nMaya is selling everything she owns.",
                    variants: [
                        .money(.noIncomeYet):    "Saturday. 9:02 AM.\nSolstice Fest tickets drop in ten weeks. $180.\nNobody in the group chat has it. Yet.",
                        .money(.allowanceGifts): "Saturday. 9:02 AM.\nSolstice Fest tickets drop in ten weeks. $180.\nThat's a LOT of allowance. Maya has a plan.",
                        .money(.partTimeJob):    "Saturday. 9:02 AM.\nSolstice Fest tickets drop in ten weeks. $180.\nYou have shifts. Maya has... a yard sale."
                    ]
                ),
                mood: .hype, cily: .hype, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "Trade you this hoodie for your headphones?\nNo?? Ok the hoodie AND a candle.\nWHY IS NOBODY TRADING.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Two hours of haggling.\nA driveway full of almost-deals.",
                mood: .dread, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$0.00", label: "raised in two hours of trading")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Barter needs three miracles at once.\nSomeone who wants a hoodie, HAS headphones,\nand agrees a hoodie equals headphones.",
                    variants: [
                        .age(.youngTeen): "Trading stuff for stuff needs three miracles.\nThey want your thing. They have your thing.\nAnd you both agree it's a fair swap.",
                        .age(.olderTeen): "Barter has a coincidence-of-wants problem.\nMoney solved it — one thing everyone accepts,\nat a price everyone can read."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Money does three jobs at once:\nyou can SWAP it, SAVE it, and PRICE things with it.\nThat's the whole invention.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "I once helped a guy move for a box of old video games.\nMy phone bill did not accept video games.\nGet paid in money. Always.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "A kid offers Maya 2,000 coins in his favorite game for her speaker. Or $25 cash. She looks at you.",
                variants: [
                    .money(.partTimeJob): "A kid offers 2,000 game coins for the speaker you're helping Maya sell. Or $25 cash. Your call."
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "gamecontroller.fill",
                label: "\"Take the game coins!\"",
                sublabel: "2,000 sounds like more than 25",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The coins work in exactly one game.\nThe ticket site does not take game coins.\nNeither does the bus. Or anything.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam,
                        stat: StoryStat(value: "$0.00", label: "what 2,000 game coins buy out here")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's the trap — value that's stuck in one place.\nReal money works everywhere, and it keeps.\nNow you know why it won.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "dollarsign.circle.fill",
                label: "\"Cash. Take the cash.\"",
                sublabel: "Money works everywhere, forever",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "$25 that works at the ticket site,\nthe bus, AND the pizza place??\nok money is actually genius.",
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
                    "Money is the one trade everyone says yes to, {name}.\nSwap it, save it, price with it — three jobs, one tool.",
                    variants: [
                        .money(.partTimeJob): "Every hour you work turns into something\neveryone accepts, {name}. Swap it, save it, price with it.\nThat's the tool. Now we learn to aim it."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Yard sale total: $41.\nFirst dollars of the festival fund.",
                mood: .triumph, cily: .happy, haptic: .tick, animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next episode: Maya opens a shopping app\nwith eleven things in the cart.\nShe calls every single one \"essential.\"",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 2 — bc_02 "Needs vs Wants"
    // The cart of eleven "essentials" vs the festival fund.
    // ─────────────────────────────────────────────────────────────────────
    private static let needsVsWants = StoryEpisode(
        lessonID: "bc_02",
        episodeNumber: 2,
        title: "{Name} vs. The Cart of Eleven Wants",
        tagline: "Everything in the cart is \"essential.\" The math disagrees.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Tuesday. 11:23 PM.\nMaya sends a screenshot of her cart.\nEleven items. One caption: \"all essential.\"",
                    variants: [
                        .money(.allowanceGifts): "Tuesday. 11:23 PM.\nMaya's cart screenshot hits the chat.\nIt's three months of allowance. \"All essential.\"",
                        .money(.partTimeJob):    "Tuesday. 11:23 PM.\nMaya's cart screenshot hits the chat —\nand yours isn't exactly empty either."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Glow phone case. Mini projector.\nA hoodie that looks like her other hoodie.",
                mood: .tension, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$214.00", label: "cart total — fund balance: $41")
            ),
            StoryBeat(
                speaker: .maya,
                text: "before you say ANYTHING\nthe projector is for STUDYING",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "One test: could you get through the week without it?\nYes → want. No → need.\nThe projector is not surviving that test.",
                    variants: [
                        .age(.youngTeen): "Easy test: skip it and you're still fine? Want.\nSkip it and your week breaks? Need.\nFood: need. Glow case: want. See it?",
                        .age(.olderTeen): "Needs keep your life running — food, transport, bills.\nWants are upgrades. The skill is naming them honestly\nBEFORE checkout, not after."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "I bought a gaming chair the week rent was due once.\nGreat chair. Ate cereal for dinner for nine days.\nWants pretending to be needs are expensive.",
                mood: .tension, cily: .worried, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .cily,
                text: "Wants aren't the enemy — surprise is.\nName a want a want, and YOU choose it.\nLet it sneak in as a need, and it chooses you.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya's thumb is hovering over \"buy all.\" She'll listen to you — but only you.",
                variants: [
                    .money(.partTimeJob): "Maya's hovering over \"buy all\" — and honestly, so are you. Same cart energy. What's the move?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "cart.fill",
                label: "\"Buy it all. Treat yourself.\"",
                sublabel: "It's her money, eleven times over",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Friday: the bus pass needs renewing.\nThe cart took that money three days ago.\nMaya walks. It rains. Obviously.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's what happens when wants cut the line —\nthe needs still show up, just angrier.\nSort first, spend second. Every time.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "line.3.horizontal.decrease.circle.fill",
                label: "\"Sort it. Needs first.\"",
                sublabel: "Keep needs, pick ONE favorite want",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "Bus pass... charger... and ONE want. the glow case.\ncart went from $214 to $61.\nwhy does this feel like a cheat code.",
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
                    "That one question — need or want? — just saved $153, {name}.\nAsk it before every checkout and it never stops paying.",
                    variants: [
                        .money(.noIncomeYet): "You just talked Maya out of a $153 mistake, {name}.\nWhen your own money shows up, that question\nwill be the best habit you already have."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .dev,
            text: "Ok but sorting one cart isn't a system.\nThere's a rule — three numbers —\nthat runs your whole money life on autopilot.",
            mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 3 — bc_03 "Your First Budget" (50/30/20)
    // Maya's money vanishes weekly with no trace — until the three numbers.
    // ─────────────────────────────────────────────────────────────────────
    private static let firstBudget = StoryEpisode(
        lessonID: "bc_03",
        episodeNumber: 3,
        title: "{Name} vs. The Vanishing Twenties",
        tagline: "The money isn't stolen. It just has no instructions.",
        stateFact: .minimumWage,
        coldOpen: [
            StoryBeat(
                speaker: .maya,
                text: StoryText(
                    "ok genuine question.\nwhere does my money GO.\ni don't buy anything big and it's still gone??",
                    variants: [
                        .money(.partTimeJob): "ok genuine question.\nyou work actual shifts — where does YOUR money go?\nbecause mine evaporates and i need answers."
                    ]
                ),
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Snacks. Stickers. One \"tiny\" delivery fee.\nDeath by a dozen little yeses.",
                mood: .dread, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$0.00", label: "left at the end of every week — every week")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Three numbers: 50, 30, 20.\nHalf for needs. 30% for fun — yes, fun is IN the plan.\n20% straight to savings before you can blink.",
                    variants: [
                        .age(.youngTeen): "Split every dollar three ways:\n50% needs, 30% fun, 20% savings.\nThe fun part is built in. That's why it works.",
                        .moneyAge(.partTimeJob, .olderTeen): "50/30/20 on your actual net pay:\nhalf to needs, 30% discretionary,\n20% auto-saved the day the deposit lands."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Quick {state} check: {statefact}\nEvery hour you ever work, the 20% slice\nis the part future-you keeps.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "At 17 my budget was \"vibes.\" Saved nothing for two years.\nStarted 50/30/20 at 19 — first $1,000 ever, in months.\nThe rule isn't strict. It's freeing.",
                mood: .calm, cily: .happy, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya gets about $120 a month. Ticket's $180, nine weeks out. How should she run it?",
                variants: [
                    .money(.partTimeJob): "Your money and Maya's both need a system. Ticket's $180, nine weeks out. How do you run it?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "sparkles",
                label: "\"Spend first, save what's left.\"",
                sublabel: "Saving from leftovers — the vibes method",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Month's end. The leftovers method reports in:\n$3.40 saved. The little yeses ate the rest.\nNine weeks of this won't buy a ticket.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam,
                        stat: StoryStat(value: "$3.40", label: "saved by \"whatever's left over\"")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Leftovers never survive the month — that's the trap.\nFlip the order: savings comes OUT first.\nThen spend the rest guilt-free.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "chart.pie.fill",
                label: "\"20% off the top. First.\"",
                sublabel: "Pay the fund before anything else",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "$24 a month, gone before you miss it.\nPlus the yard sale $41 and the cart save...\nthe ticket math actually closes. On time.",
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
                    "Three numbers just turned chaos into a plan, {name}.\n50 keeps you alive, 30 keeps you happy,\n20 builds the life you're aiming at.",
                    variants: [
                        .money(.noIncomeYet): "Three numbers, {name} — and you knew them before\nyour first real income even showed up.\nThat's a head start most adults never get."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Then: a sound nobody wants to hear.\nMaya's phone, face-down on concrete.\nHer perfect new budget has no line for disasters.",
            mood: .mystery, cily: .worried, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 4 — bc_04 "Emergency Fund"
    // The cracked screen vs the festival fund. The cushion does its one job.
    // ─────────────────────────────────────────────────────────────────────
    private static let emergencyFund = StoryEpisode(
        lessonID: "bc_04",
        episodeNumber: 4,
        title: "{Name} vs. The Cracked Screen",
        tagline: "Disasters don't check your budget before they show up.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: "Thursday. 4:15 PM. Outside school.\nMaya's phone slips. Time slows.\nThe sound is exactly as bad as you think.",
                mood: .dread, cily: .worried, haptic: .warning, animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Spiderweb across the whole screen.\nThe repair shop doesn't do sympathy pricing.",
                    variants: [
                        .money(.noIncomeYet):    "Spiderweb across the whole screen.\nMaya has no income and a repair bill. Watch closely.",
                        .money(.partTimeJob):    "Spiderweb across the whole screen.\nThat's most of a paycheck, gone to bad luck."
                    ]
                ),
                mood: .dread, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$129.00", label: "screen repair — fund balance: $89")
            ),
            StoryBeat(
                speaker: .maya,
                text: "the fund. my FUND.\nnine weeks of being responsible\nand one sidewalk ends it??",
                mood: .tension, cily: .worried, haptic: .warning, animation: .push
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: "Good news: remember the boring jar I made you start?\n$10 a month, separate from the festival fund?\nThe emergency cushion. It has $60 in it.",
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "An emergency fund is money with ONE job:\ncatch you when something breaks.\nGrown-up target: 3–6 months of expenses. Start anywhere.",
                    variants: [
                        .age(.youngTeen): "An emergency fund is money you don't touch\nunless something actually breaks.\nEven $50 turns a disaster into an errand.",
                        .age(.olderTeen): "The adult target is 3–6 months of essential expenses,\nliquid and boring. But the habit starts now —\nany cushion beats no cushion."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Flat tire, first month in my apartment. $140.\nMy emergency fund covered it — rent never felt it.\nThat's the whole difference between a bad day and a crisis.",
                mood: .calm, cily: .happy, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Repair: $129. Cushion: $60. The shop also offers \"fix now, pay later — 4 easy payments!\" What's the play?",
                variants: [
                    .money(.partTimeJob): "Repair: $129. Cushion: $60, plus your next check is Friday. The shop pushes \"4 easy payments!\" What's the play?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "creditcard.fill",
                label: "\"4 easy payments. Keep the cash.\"",
                sublabel: "Don't touch the cushion — borrow instead",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "\"Easy\" payments haunt the next four budgets.\nMiss one and a late fee joins the party.\nThe cushion sat there, doing nothing, on purpose?",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Borrowing while your emergency money watches\nis paying extra to avoid the plan.\nThe cushion exists to be USED. That's not failure.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "shield.checkered",
                label: "\"Use the cushion. Now.\"",
                sublabel: "Emergencies are its entire job",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "$60 from the cushion, $20 from this month's fun money,\nDev found a $49 screen kit. Phone lives.\nFestival fund: completely untouched.",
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
                    "See what just happened, {name}? A disaster hit\nand the dream didn't even flinch.\nThat's what a safety net buys: your plans survive bad luck.",
                    variants: [
                        .money(.allowanceGifts): "A disaster hit and the dream didn't flinch, {name}.\nStart your own cushion with any amount —\nfuture-you will high-five you for it."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .dev,
                text: "Rule for next month: refill the cushion FIRST.\nIt only works if it's full when the sidewalk strikes again.",
                mood: .calm, cily: .thinking, haptic: .tick, animation: .drift
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next: Dev discovers where Maya keeps her cash.\nA sock drawer. An actual sock drawer.\nHe needs a minute.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 5 — bc_05 "Banking Basics"
    // The sock drawer pays 0%. Checking is the wallet, savings is the engine.
    // ─────────────────────────────────────────────────────────────────────
    private static let bankingBasics = StoryEpisode(
        lessonID: "bc_05",
        episodeNumber: 5,
        title: "{Name} vs. The Sock Drawer Bank",
        tagline: "Her money sleeps in a drawer. It could be working night shifts.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Sunday afternoon. Maya's room.\nShe pulls out the festival fund — from under the socks.",
                    variants: [
                        .money(.noIncomeYet):    "Sunday afternoon. Maya's room.\nThe festival fund lives under her socks.\nDev's eye starts twitching.",
                        .money(.partTimeJob):    "Sunday afternoon. Maya's room.\nHer fund is under the socks. Yours is...\nactually, where IS yours sitting right now?"
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Every dollar in that drawer earns the same thing.\nForever.",
                mood: .tension, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$0.00", label: "what the sock drawer pays. ever.")
            ),
            StoryBeat(
                speaker: .dev,
                text: "Maya. Banks PAY YOU to hold your money.\nIt's called interest. The drawer pays in lint.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Two accounts, two jobs.\nChecking is your wallet — spending flows through it.\nSavings is the engine — money sits there and GROWS.",
                    variants: [
                        .age(.youngTeen): "Checking = your wallet. Money in, money out.\nSavings = a piggy bank that pays YOU\njust for leaving it alone.",
                        .age(.olderTeen): "Checking for liquidity, savings for growth.\nA high-yield savings account can pay\nhundreds of times what big banks offer. Compare APYs."
                    ]
                ),
                mood: .calm, cily: .happy, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: "The number to know is APY — annual percentage yield.\nPark $1,000 at 4% APY, do absolutely nothing,\nand a year later it's $1,040. Free money for sleeping.",
                mood: .hype, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My first bank paid 0.01%. A penny a year per hundred.\nSwitched to an online savings account —\nsame money, actual interest. Took twenty minutes.",
                mood: .calm, cily: .happy, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya's torn: \"But I LIKE seeing my money.\" Drawer or savings account — where does the fund live?",
                variants: [
                    .money(.partTimeJob): "Same question for both of you: where should the money live — somewhere grabbable, or somewhere that grows?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "archivebox.fill",
                label: "\"Keep it in the drawer.\"",
                sublabel: "Visible, touchable, zero growth",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Two weeks later the drawer is $14 lighter.\nNo thief. Just late-night snack runs —\ndrawer money is too easy to grab.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Cash you can touch is cash you spend.\nA savings account adds two superpowers:\na little friction, and a little growth.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "building.columns.fill",
                label: "\"Savings account. Today.\"",
                sublabel: "Friction plus interest beats lint",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "ok the app shows a little number going UP.\nmy money earned four cents while we were AT LUNCH.\ni'm never going back to socks.",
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
                    "Your money just got a job of its own, {name}.\nChecking moves it, savings grows it —\nand interest never calls in sick.",
                    variants: [
                        .money(.noIncomeYet): "Now you know where money should live, {name} —\nbefore you've even earned your first paycheck.\nChecking moves it. Savings grows it."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Next: a hoodie drop. Limited. One hour only.\nDev says it costs way more than the price tag —\nand he can prove it with math.",
            mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 6 — bc_06 "Opportunity Cost"
    // The one-hour hoodie drop vs everything those dollars could become.
    // ─────────────────────────────────────────────────────────────────────
    private static let opportunityCost = StoryEpisode(
        lessonID: "bc_06",
        episodeNumber: 6,
        title: "{Name} vs. The One-Hour Hoodie",
        tagline: "Every yes is a no to something else. The hoodie won't tell you that.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: "Friday. 7:00 PM sharp.\nThe drop goes live. A 60-minute timer starts.\nMaya's group chat detonates.",
                mood: .hype, cily: .hype, haptic: .medium, animation: .alert
            ),
            StoryBeat(
                speaker: .maya,
                text: StoryText(
                    "THE HOODIE. THE one. $60.\nit sells out in an HOUR.\ntell me not to. actually don't tell me anything.",
                    variants: [
                        .money(.partTimeJob): "THE HOODIE. $60. one hour.\nthat's like a whole shift of your life —\nwait no don't do that math. DON'T."
                    ]
                ),
                mood: .tension, cily: .worried, haptic: .warning, animation: .slam,
                stat: StoryStat(value: "59:42", label: "until the drop \"sells out forever\"")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Price tags lie by omission.\n$60 isn't just $60 — it's everything else\nthose dollars could have become. That's opportunity cost.",
                    variants: [
                        .age(.youngTeen): "Here's the hidden price: spend $60 on the hoodie\nand you also spend the OTHER things\nthat $60 could've been. That's opportunity cost.",
                        .age(.olderTeen): "Opportunity cost: the value of the next-best thing\nyou give up. Every purchase quietly\noutbids something else you wanted more."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: "Real talk: at {minwage}/hr, $60 is most of a Saturday\nof somebody's life. Is the hoodie worth\na Saturday AND a third of a Solstice ticket?",
                mood: .tension, cily: .thinking, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .jordan,
                text: "I skipped a $500 phone upgrade at your age.\nThat money started my first investment account.\nThe phone would be in a landfill by now. The account isn't.",
                mood: .calm, cily: .happy, haptic: .tap, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "32 minutes left. Maya's finger is on checkout. The fund is SO close to the ticket. One word from you decides it.",
                variants: [
                    .money(.allowanceGifts): "32 minutes left. That $60 is two months of your allowance — and a third of Maya's ticket. One word decides it."
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "flame.fill",
                label: "\"It's iconic. Buy it.\"",
                sublabel: "The hoodie now, consequences later",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The hoodie arrives. It's fine.\nThe fund is now three weeks behind schedule —\nand the hoodie has been worn exactly twice.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "No shame — this is THE most human mistake.\nJust make the trade visible next time:\n\"this hoodie\" versus \"that ticket.\" Then choose on purpose.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "hourglass",
                label: "\"What's it really cost?\"",
                sublabel: "Make her say the trade out loud",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "\"a hoodie... or a third of Solstice.\"\nok when you say it like THAT.\ntimer can run out. i pick the ticket.",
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
                    "That's the most powerful question in money, {name}:\nnot \"can I afford it?\" but \"what am I trading for it?\"\nAsk it once per purchase. It never wears out.",
                    variants: [
                        .money(.partTimeJob): "You earn your money in hours, {name} —\nso every price is really a number of hours.\n\"What am I trading?\" Ask it. Every checkout."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "That night, a DM slides into Maya's requests.\n\"I turn $50 into $500 by Friday. Guaranteed. 🤫\"\nThe festival fund just became a target.",
            mood: .mystery, cily: .worried, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 7 — bc_07 "Scam Protection"
    // The money flipper comes for the festival fund. Red flags 101.
    // ─────────────────────────────────────────────────────────────────────
    private static let scamProtection = StoryEpisode(
        lessonID: "bc_07",
        episodeNumber: 7,
        title: "{Name} vs. The Money Flipper",
        tagline: "Urgent. Guaranteed. Secret. Three words that always mean run.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "11:48 PM. Maya's message requests.\nProfile pic: rented sports car.\nBio: \"helping the youth build wealth 💸\"",
                    variants: [
                        .money(.noIncomeYet):    "11:48 PM. Maya's message requests.\nProfile pic: rented sports car.\nThey target teens who haven't seen the trick yet.",
                        .money(.partTimeJob):    "11:48 PM. Maya forwards you the DM —\nbecause the same account just messaged YOU.\nThey found the kids with paychecks."
                    ]
                ),
                mood: .mystery, cily: .worried, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: "\"Send $50 tonight, get $500 Friday.\nGuaranteed. Don't tell anyone —\nspots are limited. ⏳\"",
                mood: .dread, cily: .worried, haptic: .heavy, animation: .alert,
                stat: StoryStat(value: "$500", label: "\"guaranteed\" — by a stranger with a timer")
            ),
            StoryBeat(
                speaker: .maya,
                text: "ok hear me out.\nIF it's real that's the whole ticket\nplus merch money. IF.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .push
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Scam checklist. Urgency: ⏳ check.\nGuaranteed returns: check. Secrecy: \"don't tell anyone.\"\nThree for three. That's not an opportunity, it's a script.",
                    variants: [
                        .age(.youngTeen): "Three red flags, every time:\nthey rush you, they \"guarantee\" money,\nand they say keep it secret. This has all three.",
                        .age(.olderTeen): "Urgency, guaranteed returns, secrecy —\nthe scam trifecta. Real investments survive\nquestions, time, and a search on FINRA BrokerCheck."
                    ]
                ),
                mood: .tension, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Here's the iron rule: nothing real NEEDS you\nto hurry, and nothing real needs you to hide it.\nMoney that can't wait until morning was never yours.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My coworker sent a \"flipper\" his whole first paycheck.\nGot blocked the second the money landed.\nNo bank to call, no refund. Cash apps don't undo.",
                mood: .dread, cily: .worried, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya's typing \"ok how do I start.\" You have about four seconds.",
                variants: [
                    .money(.partTimeJob): "The DM sits in YOUR inbox too — and you've got real money now. Four seconds. What happens?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "paperplane.fill",
                label: "\"Try $50. Just to see.\"",
                sublabel: "Small enough to risk... right?",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "$50 sent. Instantly: \"processing fee — $100 to unlock.\"\nThen the block. The $50 is simply gone.\nThere is no Friday. There never was.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "The \"small test amount\" IS the scam —\nthey run it on a thousand people at once.\nReport, block, and let the lesson cost $50, not $500.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "hand.raised.fill",
                label: "\"Screenshot. Block. Report.\"",
                sublabel: "Real money never begs at midnight",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Reported. By Sunday the account is deleted —\nit had messaged half the school.\nThe festival fund never even noticed the attack.",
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
                    "Defense is a money skill too, {name} —\nmaybe the most underrated one.\nEvery dollar you don't lose is a dollar you didn't have to earn twice.",
                    variants: [
                        .money(.allowanceGifts): "You just guarded money you worked weeks to gather, {name}.\nScammers count on teens not knowing the flags.\nNow you're the friend who does."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Two weeks until tickets drop.\nEvery skill from Budget City — one final exam.\nThe budget challenge starts now.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 8 — bc_08 "Budget Challenge"
    // The final two weeks. Every dollar gets a job — or the ticket slips.
    // ─────────────────────────────────────────────────────────────────────
    private static let budgetChallenge = StoryEpisode(
        lessonID: "bc_08",
        episodeNumber: 8,
        title: "{Name} vs. The Final Two Weeks",
        tagline: "Ten weeks of skills. Fourteen days. One number to hit.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Fourteen days until tickets drop.\nThe whiteboard in Maya's room reads like a heist plan.",
                    variants: [
                        .money(.noIncomeYet):    "Fourteen days until tickets drop.\nMaya's whiteboard is a heist plan —\nand you're the one who taught the crew everything.",
                        .money(.partTimeJob):    "Fourteen days until tickets drop.\nTwo more paychecks between you and the number.\nThe whiteboard knows exactly where each dollar goes."
                    ]
                ),
                mood: .hype, cily: .hype, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Ticket $180. Bus to the venue $14.\nFood money $25. Current fund: $171.",
                mood: .tension, cily: .thinking, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "$48.00", label: "still needed — in fourteen days")
            ),
            StoryBeat(
                speaker: .maya,
                text: "fourteen days. forty-eight dollars.\nand my cousin's birthday dinner is in there somewhere.\nthis is the boss level isn't it.",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Boss level rules: every dollar gets a job\nBEFORE the week starts. Needs, wants, savings —\nnothing wanders in unassigned.",
                    variants: [
                        .age(.youngTeen): "Boss level rule: give every dollar a job\nbefore the week starts.\nMoney without a job goes missing. Every time.",
                        .age(.olderTeen): "Two weeks of zero-based thinking:\nevery dollar assigned before the week starts —\nincome minus jobs equals exactly zero."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "This is game day. You don't learn new plays now —\nyou run the ones you drilled.\nSort, split, shield, skip. You know all four.",
                mood: .hype, cily: .happy, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .cily,
                text: "And the cushion stays OFF the table —\na concert is not an emergency.\nThe plan has to win this with regular money.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Two weeks. $48 to find. Run the full written plan — or trust the instincts you've built and wing it?",
                variants: [
                    .money(.partTimeJob): "Two paychecks. $48 to find. Full written plan for every dollar — or trust your instincts and wing it?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "wind",
                label: "\"We've got this. Wing it.\"",
                sublabel: "Instincts only, no written plan",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Day 9: the birthday dinner runs $22, not $10.\nDay 12: \"one small\" delivery order.\nTicket morning: $11 short. Eleven. Dollars.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam,
                        stat: StoryStat(value: "-$11.00", label: "short on ticket morning — winging it")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Instincts are great — but a written plan\ncatches the $22 dinner BEFORE it happens.\nPlans aren't cages. They're radar.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "list.bullet.clipboard.fill",
                label: "\"Write the whole plan.\"",
                sublabel: "Fourteen days, every dollar assigned",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .dev,
                        text: "Birthday dinner: budgeted. Skip two deliveries: +$19.\nMaya sells the projector she never opened: +$30.\nThe plan doesn't just close the gap. It clears it.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .narrator,
                text: "Ticket morning. Fund balance: $223.\nTicket, bus, food — covered. With change.",
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .reveal
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Ten weeks ago this was a yard sale and an empty jar, {name}.\nYou didn't get lucky. You built a system —\nand the system just bought a ticket.",
                    variants: [
                        .money(.noIncomeYet): "Ten weeks ago this was a yard sale and an empty jar, {name}.\nYou learned the whole system before your first paycheck —\nimagine what happens when real income shows up."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Then Maya actually reads her bank statement.\nA line item: \"monthly maintenance fee: −$12.00.\"\nHer own bank has been eating the fund.",
            mood: .mystery, cily: .worried, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 9 — bc_09 "Choose Your Bank"
    // The $12 leak. Fees, FDIC/NCUA, and firing a bank that doesn't earn you.
    // ─────────────────────────────────────────────────────────────────────
    private static let chooseYourBank = StoryEpisode(
        lessonID: "bc_09",
        episodeNumber: 9,
        title: "{Name} vs. The Twelve-Dollar Leak",
        tagline: "The scammer got blocked. The bank sent a statement.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Monday. Maya scrolls her bank statement for the first time ever.\nThere it is. Same day, every month. Quiet as a leak.",
                    variants: [
                        .money(.partTimeJob):    "Monday. Maya's statement — and yours.\nSame line, same day, every month.\nQuiet as a leak. Check yours. Seriously.",
                        .money(.allowanceGifts): "Monday. Maya reads her bank statement\nfor the first time ever. There it is —\nsame day, every month. Quiet as a leak."
                    ]
                ),
                mood: .mystery, cily: .thinking, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: "\"Monthly maintenance fee.\"\nMaintenance of WHAT, exactly?",
                mood: .dread, cily: .worried, haptic: .heavy, animation: .slam,
                stat: StoryStat(value: "-$12.00", label: "every month — $144 a year")
            ),
            StoryBeat(
                speaker: .maya,
                text: "I fought off a SCAMMER for this fund\nand my own bank was robbing me with PAPERWORK??",
                mood: .tension, cily: .worried, haptic: .warning, animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Banks are stores, and you're the customer.\nCompare them: monthly fees, minimum balances,\nAPY on savings, ATM access. They are NOT all the same.",
                    variants: [
                        .age(.youngTeen): "Banks are like stores — some charge you\njust for walking in. Compare fees and interest.\nThe good ones charge $0 and still pay you.",
                        .age(.olderTeen): "Selection criteria: fees, minimum balances,\noverdraft policy, APY, ATM network.\nBig banks often charge $12/month unless you park $1,500."
                    ]
                ),
                mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "I moved to a credit union at 19 — member-owned,\nso the profits flow back as lower fees and better rates.\nJoined through my school in one afternoon.",
                mood: .calm, cily: .happy, haptic: .tap, animation: .push
            ),
            StoryBeat(
                speaker: .cily,
                text: "One non-negotiable wherever you go:\nFDIC insurance at banks, NCUA at credit unions —\nyour money is protected up to $250,000. Look for the logo.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya groans: \"switching banks sounds SO hard though.\" Stay and eat the fee, or move the money?",
                variants: [
                    .money(.partTimeJob): "Your direct deposit makes switching feel scarier than it is. Stay and eat the fee, or move the money?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "zzz",
                label: "\"Eh, $12. Stay put.\"",
                sublabel: "Switching sounds like homework",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Twelve dollars, twelve months: $144 a year.\nThat's eighty percent of a Solstice ticket —\npaid annually, for the privilege of being ignored.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Laziness is the most expensive subscription.\nTwenty minutes of effort cancels it forever.\nBanks count on you never doing the math.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "arrow.left.arrow.right.circle.fill",
                label: "\"Fire the bank. Move it.\"",
                sublabel: "No-fee, insured, actually pays interest",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "twenty-two minutes. that's how long it took.\nnew account: $0 fees, real interest, insured.\nthe old bank sent a \"we miss you\" email. blocked.",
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
                    "You just learned the quietest money skill, {name}:\nreading the statement. Banks work for YOU —\nand the ones that don't can be fired in an afternoon.",
                    variants: [
                        .money(.noIncomeYet): "When you open your first account, {name},\nyou'll know exactly what to look for:\nno fees, real interest, insured. Most adults learn this late."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Friday. 10:00 AM. Tickets go live —\nand the ticket site has been studying you for weeks.\nCountdown timers. \"Only 12 left.\" It knows your weaknesses.",
            mood: .mystery, cily: .worried, haptic: .medium, animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 10 — bc_10 "How Ads Hack Your Brain" — SEASON FINALE
    // Checkout dark patterns vs ten weeks of skills. Then: Solstice.
    // ─────────────────────────────────────────────────────────────────────
    private static let adsHackYourBrain = StoryEpisode(
        lessonID: "bc_10",
        episodeNumber: 10,
        title: "{Name} vs. The Checkout Machine",
        tagline: "Season finale. The last boss isn't a scammer — it's the buy button.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Friday. 9:58 AM. The queue page loads.\nTen weeks of saving comes down to one checkout screen.",
                    variants: [
                        .money(.noIncomeYet):    "Friday. 9:58 AM. The queue page loads.\nMaya's ten weeks of saving — guarded by you —\ncomes down to one checkout screen.",
                        .money(.partTimeJob):    "Friday. 9:58 AM. The queue page loads.\nEvery shift you worked is in this fund.\nThe checkout screen knows that, somehow."
                    ]
                ),
                mood: .tension, cily: .hype, haptic: .medium, animation: .reveal
            ),
            StoryBeat(
                speaker: .narrator,
                text: "A red timer. \"87% SOLD.\" \"3,412 people viewing.\"\nA pre-checked box: \"Fan Bundle — BEST VALUE.\"",
                mood: .dread, cily: .worried, haptic: .heavy, animation: .alert,
                stat: StoryStat(value: "04:59", label: "\"cart expires\" — says the machine")
            ),
            StoryBeat(
                speaker: .maya,
                text: "the bundle has PRIORITY ENTRY and a poster\nand it says best value IN GOLD LETTERS\nwhy are my hands sweating",
                mood: .tension, cily: .worried, haptic: .warning, animation: .push
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Every pixel on this page has a name.\nFake timer: urgency. \"87% sold\": scarcity.\n\"3,412 viewing\": social proof. It's a feelings factory.",
                    variants: [
                        .age(.youngTeen): "Those tricks have names. The timer makes panic.\n\"Only 3 left\" makes fear. \"Everyone's buying\" makes FOMO.\nThey're manufactured feelings — not facts.",
                        .age(.olderTeen): "Urgency, scarcity, social proof, decoy pricing —\nbehavioral economics, weaponized.\nThe pre-checked box alone is worth millions to them."
                    ]
                ),
                mood: .tension, cily: .thinking, haptic: .tap, animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Here's the counter-spell: feelings aren't prices.\nWhen a page makes you FEEL rushed,\nthat's your cue to slow down and read the cart math.",
                mood: .calm, cily: .happy, haptic: .tick, animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Last year that same bundle got me. $80 extra.\n\"Priority entry\" was a different door, same field.\nThe poster's still in the shipping tube.",
                mood: .dread, cily: .worried, haptic: .tap, animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Timer's at 2:11. Plain ticket: $180. The glowing Fan Bundle: $260. The fund holds $223. Final answer?",
                variants: [
                    .money(.partTimeJob): "Timer's at 2:11. Plain ticket: $180 — or the $260 bundle, which costs you extra shifts you haven't worked yet. Final answer?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "crown.fill",
                label: "\"Best value! Bundle it!\"",
                sublabel: "Gold letters wouldn't lie... right?",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The bundle clears out the entire fund — and then some.\nBus money: gone. Food money: gone.\nThe \"exclusive poster\" retails for $9.",
                        mood: .dread, cily: .worried, haptic: .error, animation: .slam,
                        stat: StoryStat(value: "-$37.00", label: "overdrawn by gold letters")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "\"Best value\" is THEIR best value, not yours.\nThe machine won this round — but now you've seen\nits whole playbook. It only works on people who haven't.",
                        mood: .calm, cily: .thinking, haptic: .tap, animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "ticket.fill",
                label: "\"Uncheck the box. Plain ticket.\"",
                sublabel: "The plan decides — not the timer",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Box unchecked. Plain ticket: $180. Confirmed.\nThe timer hits zero... and quietly restarts.\nIt was never real. The ticket is.",
                        mood: .triumph, cily: .celebrating, haptic: .success, animation: .push,
                        celebration: .sparkle
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .narrator,
                text: "Three weeks later. Golden hour. Solstice Fest.\nMaya is screaming the bridge of her favorite song.\nBus money worked. Food money worked. The plan worked.",
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .reveal
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Ten weeks ago: a yard sale and an empty wallet.\nTonight exists because of every skill you stacked, {name}.\nThat's Budget City — cleared. The season is yours.",
                    variants: [
                        .money(.allowanceGifts): "Ten weeks ago: a yard sale and an empty wallet.\nYou built this on allowance and discipline, {name}.\nThat's Budget City — cleared. The season is yours.",
                        .money(.partTimeJob):    "Ten weeks ago: a yard sale and loose change.\nEvery shift, every skip, every plan led here, {name}.\nThat's Budget City — cleared. The season is yours."
                    ]
                ),
                mood: .triumph, cily: .celebrating, haptic: .success, animation: .drift,
                celebration: .confetti
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .dev,
            text: "So we've mastered KEEPING money.\nBut Jordan says there's a whole city\nwhere money learns to GROW. New skyline. New season.",
            mood: .mystery, cily: .hype, haptic: .medium, animation: .reveal
        )
    )
}
