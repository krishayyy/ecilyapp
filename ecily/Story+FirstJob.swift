//
//  Story+FirstJob.swift
//  ecily
//
//  Story episodes for First Job. Keys must match Lesson.id values in World.swift.
//
//  Season arc: Maya needs concert money, so she goes after her first real job.
//  Resume → interview → paycheck shock → wage rights → side hustle →
//  the raise ask → gig taxes. You are with her every step — or living it
//  yourself, depending on your money situation.
//

import SwiftUI

enum FirstJobStories {

    static let episodes: [String: StoryEpisode] = [
        "fj_01": resume,
        "fj_02": interview,
        "fj_03": firstPaycheck,
        "fj_04": minimumWage,
        "fj_05": sideHustles,
        "fj_06": negotiation,
        "fj_07": gigTaxes
    ]

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 1 — fj_01 "Resume That Gets Hired"
    // The smoothie shop is hiring. Maya's resume is one sad line.
    // ─────────────────────────────────────────────────────────────────────
    private static let resume = StoryEpisode(
        lessonID: "fj_01",
        episodeNumber: 1,
        title: "{Name} vs. The Blank Page",
        tagline: "Twenty minutes stand between Maya and her first yes.",
        stateFact: .minWorkAge,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Summer. The smoothie shop posts a sign:\nNOW HIRING. The whole crew sees it at once.",
                    variants: [
                        .money(.noIncomeYet):    "Summer. The smoothie shop posts: NOW HIRING.\nYour group chat lights up — Maya wants in.",
                        .money(.allowanceGifts): "Summer. Allowance only stretches so far.\nThen the smoothie shop posts: NOW HIRING.",
                        .money(.partTimeJob):    "Summer. The smoothie shop posts: NOW HIRING.\nBetter hours than your gig. Maya wants in too."
                    ]
                ),
                mood: .hype,
                cily: .hype,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "ok applying RIGHT NOW.\nwait. the form wants a RESUME??\nmine is literally just my name rn.",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "A manager spends about six seconds per resume.\nSix seconds. That's the whole audition.",
                mood: .mystery,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "6 sec", label: "average first look at a resume")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .jordan,
                text: "My first resume said 'good with people.'\nZero callbacks. I rewrote it with actual proof —\nthree interviews in a week. Proof beats vibes.",
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Quick check for {state}: {statefact}\nAnd no job history needed — clubs, volunteering,\nskills, awards. It all counts.",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "'Helped out sometimes' vs 'Tutored 12 kids weekly.'\nSame person. One gets read. One gets recycled.",
                    variants: [
                        .age(.youngTeen): "'Helped out' is invisible.\n'Tutored 12 kids every week' gets remembered.\nNumbers make you real.",
                        .age(.olderTeen): "Quantify everything. 'Ran social media' is filler.\n'Grew the club account 40% in a semester' is a hire."
                    ]
                ),
                mood: .tension,
                cily: .thinking,
                haptic: .tap,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya's resume is one line long and the page is staring back. What do you tell her?",
                variants: [
                    .money(.partTimeJob): "Maya's resume is one line long — and yours could use the same fix. What's the move?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "wand.and.stars",
                label: "\"Make it sound fancy.\"",
                sublabel: "Big words, vague claims, fill the page",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "'Dynamic self-starter with synergy.'\nThe manager skims six seconds, finds nothing real,\nand moves to the next one in the pile.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Fluff is invisible ink.\nOne page of real, specific things —\nthat's what survives the six seconds.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "list.bullet.rectangle",
                label: "\"List what you've DONE.\"",
                sublabel: "Real things, with numbers attached",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "wait. babysitting twice a week. art club.\ni speak two languages?? I HAVE A RESUME.\nsubmitted. oh no. SUBMITTED.",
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
                    "One page. Real things. Numbers where you can.\nThat's a resume that gets read, {name}.",
                    variants: [
                        .money(.noIncomeYet): "You just watched a blank page become a callback.\nWhen it's your turn, {name}, you already know the recipe.",
                        .money(.partTimeJob): "Yours deserves the same upgrade, {name}.\nReal things, numbers attached — that's the whole trick."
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
            text: "Maya's phone buzzes. 'Can you interview Tuesday?'\nNext episode: three questions, one sweaty handshake,\nand a method that turns rambling into hired.",
            mood: .mystery,
            cily: .hype,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 2 — fj_02 "Nail the Interview"
    // Tuesday, 4 PM. Maya faces the manager. STAR method saves the day.
    // ─────────────────────────────────────────────────────────────────────
    private static let interview = StoryEpisode(
        lessonID: "fj_02",
        episodeNumber: 2,
        title: "{Name} vs. The Three Questions",
        tagline: "Maya has nine minutes to stop rambling. Clock's running.",
        stateFact: .workPermit,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Tuesday. 3:51 PM.\nNine minutes to Maya's first interview.",
                    variants: [
                        .money(.noIncomeYet):    "Tuesday. 3:51 PM.\nMaya's first interview is in nine minutes —\nand she's pacing outside the shop.",
                        .money(.partTimeJob):    "Tuesday. 3:51 PM.\nYou remember this exact feeling.\nMaya's first interview is in nine minutes."
                    ]
                ),
                mood: .tension,
                cily: .worried,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "what if they ask WHY i want the job.\nbecause MONEY?? can i just say money??\nWHAT DO HUMANS SAY.",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            )
        ],
        rising: [
            StoryBeat(
                speaker: .jordan,
                text: "My first interview, they asked my biggest weakness.\nI said 'pizza.' Dead silence.\nLearn a structure. Trust me on this one.",
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "STAR. Situation, Task, Action, Result.\nOne real story, told with a spine.\nForty-five seconds beats a four-minute ramble.",
                    variants: [
                        .age(.youngTeen): "STAR: what happened, what you had to do,\nwhat you did, how it ended.\nOne short true story. That's it.",
                        .age(.olderTeen): "STAR with a number at the end.\n'Both projects shipped on time' lands harder\nthan five minutes of context."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "One more thing for {state}: {statefact}\nShowing up with the paperwork handled?\nThat reads as 'hire this person.'",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya texts from the parking lot: 'they're gonna ask about a challenge i handled. PLAN??' What do you send back?",
                variants: [
                    .money(.partTimeJob): "Maya texts: 'they'll ask about a challenge i handled. what did YOU do in yours??' What do you send back?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "face.smiling",
                label: "\"Wing it. Be yourself.\"",
                sublabel: "Vibes over preparation",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Maya is herself for four straight minutes.\nThe story involves three friends, two subplots,\nand zero point. The manager checks the clock.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .warning,
                        animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Being yourself works — inside a structure.\nSTAR isn't fake. It's your real story,\ntold so the good part actually lands.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "star.fill",
                label: "\"One story. STAR it.\"",
                sublabel: "Situation, task, action, result",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "told the bake-sale double-booking story.\nsituation, what i did, BOTH events worked out.\n45 seconds. she WROTE SOMETHING DOWN.",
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
                speaker: .maya,
                text: "I GOT IT. I START SATURDAY.\nfirst paycheck in two weeks!!!\nconcert fund is BACK ON.",
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .slam,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "A clean resume got the door open.\nA prepared answer walked through it.\nThat combo works everywhere, {name}.",
                    variants: [
                        .money(.noIncomeYet): "Notice the pattern, {name}: nothing lucky happened.\nPreparation got the door open —\nand it'll open yours too, when you're ready.",
                        .money(.partTimeJob): "Same playbook works for your next move, {name} —\nbetter shift, better gig, better pay.\nPreparation travels."
                    ]
                ),
                mood: .triumph,
                cily: .happy,
                haptic: .tap,
                animation: .drift
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Two weeks later, a piece of paper changes everything.\nNext: Maya's first paycheck —\nand the money that's missing from it.",
            mood: .mystery,
            cily: .thinking,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 3 — fj_03 "Your First Paycheck"
    // Gross vs net. Maya's $500 lands as $417.30 and she wants answers.
    // ─────────────────────────────────────────────────────────────────────
    private static let firstPaycheck = StoryEpisode(
        lessonID: "fj_03",
        episodeNumber: 3,
        title: "{Name} vs. The Vanishing Paycheck",
        tagline: "Somebody took a cut of Maya's money. Time to find out who.",
        stateFact: .incomeTax,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Friday. 3:47 PM.\nPayday — the one Maya's been counting down to.",
                    variants: [
                        .money(.noIncomeYet):    "Friday. 3:47 PM.\nThe group chat explodes —\nMaya's first paycheck just landed.",
                        .money(.allowanceGifts): "Friday. 3:47 PM.\nAllowance day for you —\nfirst real paycheck day for Maya.",
                        .money(.partTimeJob):    "Friday. 3:47 PM.\nYour check hits. So does Maya's first one.\nYours, you've seen before. Hers is about to surprise her."
                    ]
                ),
                mood: .hype,
                cily: .hype,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "HOLD ON.\nI earned $500. The deposit says $417.30??\ni counted my hours THREE TIMES.",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: "Nobody stole anything.\nBut something definitely took a cut.",
                mood: .mystery,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "-$82.70", label: "gone before Maya ever saw it")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Gross vs net. Gross is what you earn.\nNet is what survives the deductions.",
                    variants: [
                        .age(.youngTeen): "Gross pay = what you earned.\nNet pay = what's left after taxes take their slice.\nThe slice is automatic. Every check.",
                        .moneyAge(.partTimeJob, .olderTeen): "Gross is the number on the offer letter.\nNet is the number you can actually budget with.\nConfusing the two wrecks budgets."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "FICA — Social Security and Medicare — takes 7.65%.\nThen federal withholding. And in {state}? {statefact}",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My first job, I budgeted my whole month on gross.\nLast week of the month was... humbling.\nDon't be me. Budget on net.",
                mood: .tension,
                cily: .worried,
                haptic: .tap,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya wants to lock in the $89 concert ticket TONIGHT, math based on her $500. What do you tell her?",
                variants: [
                    .money(.partTimeJob): "Maya's pre-spending her $500 gross on the $89 ticket — and you've made this exact math mistake before. What do you say?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "music.note",
                label: "\"Send it. You earned $500.\"",
                sublabel: "Plan around the gross number",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Ticket, fees, the hoodie she 'deserved':\n$214. Planned against $500. Paid from $417.30.\nHer bus pass auto-reload declines on Tuesday.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam,
                        stat: StoryStat(value: "$417.30", label: "net — not the $500 gross")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "That's the gross-pay trap.\nBudget on net, and this never happens again.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "checklist",
                label: "\"Check your NET first.\"",
                sublabel: "Plan around what actually landed",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "ok. $417.30 real. ticket $89, bus pass $40,\nsave the rest for tour merch later.\nthe math... actually maths. ur a genius.",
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
                    "Now a paycheck can't surprise you, {name}.\nGross is the promise. Net is the reality.",
                    variants: [
                        .money(.noIncomeYet): "When your first paycheck comes, {name},\nyou'll already know the secret.\nGross is the promise. Net is the reality.",
                        .money(.allowanceGifts): "Allowance has no deductions — paychecks do.\nNow you know before it ever stings, {name}.\nGross is the promise. Net is the reality."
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
            text: "That night, Dev re-reads Maya's pay stub.\nFrowns. Reads it again.\nNext: her hourly rate doesn't match the law.",
            mood: .mystery,
            cily: .worried,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 4 — fj_04 "Minimum Wage in Your State"
    // Dev spots a pay-stub rate below the legal floor. Maya speaks up.
    // ─────────────────────────────────────────────────────────────────────
    private static let minimumWage = StoryEpisode(
        lessonID: "fj_04",
        episodeNumber: 4,
        title: "{Name} vs. The Number on the Stub",
        tagline: "The law sets a floor. Maya's paycheck is standing under it.",
        stateFact: .minimumWage,
        coldOpen: [
            StoryBeat(
                speaker: .dev,
                text: "Maya. Look at your stub. The hourly rate.\nThat's not what they said when they hired you.",
                mood: .tension,
                cily: .worried,
                haptic: .medium,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "they said it's a 'training rate' for new people??\nis that... a thing?\nthat doesn't sound like a thing.",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Every state has a wage floor.\nMost workers can't legally be paid below it.\nStep one is knowing yours.",
                    variants: [
                        .money(.noIncomeYet):    "Every state has a wage floor.\nMaya never checked hers.\nMost people never do — until it costs them.",
                        .money(.partTimeJob):    "Every state has a wage floor.\nQuick — do you know yours, without looking?\nMaya didn't either."
                    ]
                ),
                mood: .mystery,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "{minwage}/hr", label: "the legal floor in {state}")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .cily,
                text: "Here's the fact that matters: {statefact}\nA few narrow exceptions exist — tipped roles,\nshort training windows — but the floor is the rule.",
                mood: .calm,
                cily: .thinking,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "I got paid 'off the books' one summer.\nFelt easy — until my checks came short\nand I had zero proof. Know your rate. Keep stubs.",
                mood: .tension,
                cily: .worried,
                haptic: .tap,
                animation: .push
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Run the math: a small shortfall per hour,\ntimes every shift, times every week.\nIt's not pocket change. It compounds.",
                    variants: [
                        .age(.youngTeen): "Even $1 short per hour adds up fast.\nTen hours a week = $40 a month. Gone.\nThat's real money walking away.",
                        .age(.olderTeen): "Underpayment compounds like interest in reverse.\n$1/hr short on 15 hrs/week is $780 a year.\nYou'd notice $780 missing from anything else."
                    ]
                ),
                mood: .tension,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya's rate is below the floor and she knows it. She really needs this job. What do you tell her?",
                variants: [
                    .money(.partTimeJob): "Maya's rate is below the floor — and now you're side-eyeing your own stub. What's the move?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "zzz",
                label: "\"Let it slide.\"",
                sublabel: "Don't make it weird — you need this",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "Three weeks pass. The gap quietly adds up\nto $94 Maya earned and never saw.\nSilence has a price tag too.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .push,
                        stat: StoryStat(value: "$94", label: "earned, never paid — in 3 weeks")
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Knowing your rate isn't drama — it's protection.\nA calm question with the law behind it\nis still on the table. It's never too late to ask.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "doc.text.magnifyingglass",
                label: "\"Ask — with the number.\"",
                sublabel: "Polite, calm, state rate in hand",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "i said 'hey, my stub shows less than the state rate —\ncould you check it?' she looked it up. payroll error.\nFIXED. plus back pay?? being polite WITH RECEIPTS works.",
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
                    "Know your floor, keep your stubs, ask calmly.\nThat's not confrontation, {name} — that's competence.\nAnd if asking fails, the state labor board has your back.",
                    variants: [
                        .money(.noIncomeYet): "File this away for day one of YOUR first job, {name}:\nknow the floor, keep the stubs, ask calmly.\nThe labor board exists if asking ever fails.",
                        .money(.allowanceGifts): "No stubs to check yet, {name} — but now you'll\nwalk into your first job knowing the floor.\nMost people learn this the expensive way."
                    ]
                ),
                mood: .triumph,
                cily: .happy,
                haptic: .success,
                animation: .drift
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Back pay or not, the concert fund is still short.\nNext: Dev's been hiding a second income —\nand it pays better per hour than the shop.",
            mood: .mystery,
            cily: .hype,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 5 — fj_05 "Side Hustles"
    // The fund is $120 short with two weeks left. Skills beat schemes.
    // ─────────────────────────────────────────────────────────────────────
    private static let sideHustles = StoryEpisode(
        lessonID: "fj_05",
        episodeNumber: 5,
        title: "{Name} vs. The Two-Week Countdown",
        tagline: "Tour tickets drop in 14 days. The fund is $120 short.",
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Tickets go on sale in two weeks.\nThe fund is short, and shifts alone won't close it.",
                    variants: [
                        .money(.noIncomeYet):    "Tickets drop in two weeks.\nMaya's fund is short — and you're realizing\nincome doesn't have to wait for a job.",
                        .money(.allowanceGifts): "Tickets drop in two weeks.\nAllowance math says you're short too.\nTime for income that isn't a paycheck.",
                        .money(.partTimeJob):    "Tickets drop in two weeks.\nYour shifts are maxed. Maya's are too.\nOne paycheck can't be the whole plan."
                    ]
                ),
                mood: .tension,
                cily: .worried,
                haptic: .medium,
                animation: .reveal,
                stat: StoryStat(value: "-$120", label: "the gap, 14 days to close it")
            ),
            StoryBeat(
                speaker: .maya,
                text: "extra shifts are TAKEN.\nthere is no more job in the job.\nwe need money that isn't the job??",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .dev,
                text: "...confession.\nI tutor math on weekends. $25 an hour.\nThe shop pays me half that to mop.",
                mood: .mystery,
                cily: .thinking,
                haptic: .tap,
                animation: .reveal
            )
        ],
        rising: [
            StoryBeat(
                speaker: .jordan,
                text: "Sophomore year I pet-sat for the whole block.\nThat 'little' side money bought my first laptop.\nSide hustles aren't extra — they're a second engine.",
                mood: .calm,
                cily: .happy,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "The formula: a skill you already have,\nsomeone who'll pay for it, a fair price.\nThat's the whole business plan.",
                    variants: [
                        .age(.youngTeen): "Lawn care. Pet sitting. Tutoring. Selling your art.\nA side hustle is just a skill you already have,\npointed at someone who'll pay for it.",
                        .age(.olderTeen): "Skill → market → price. Tutoring runs $25-50/hr,\ndesign and social media scale even better.\nDiversified income is a hedge, not a hobby."
                    ]
                ),
                mood: .hype,
                cily: .hype,
                haptic: .tick,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya found a video: 'Buy mystery return pallets, resell, GET RICH.' It costs her last $200. Or... she does killer custom phone cases. What do you say?",
                variants: [
                    .money(.allowanceGifts): "Maya wants to sink $200 into 'mystery return pallets' from a get-rich video. You've seen her custom phone cases — they're genuinely good. What do you say?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "shippingbox.fill",
                label: "\"Pallets. Go big.\"",
                sublabel: "Bet the $200 on the video",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "The pallet arrives: cracked blenders,\na single left shoe, mystery cables.\nResale value: maybe $30. The $200 is gone.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "A side hustle sells real value — a skill, a service.\n'Send money first, get rich after' isn't a hustle.\nIt's a lottery ticket with shipping fees.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "paintpalette.fill",
                label: "\"Sell the phone cases.\"",
                sublabel: "Start small with a skill she has",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "posted three designs at lunch.\nFIVE ORDERS. $15 each. that's $75\nfrom a skill i already had?? WHAT.",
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
                    "One income is a tightrope. Two is a bridge.\nYou just watched the gap close, {name} —\nskills first, schemes never.",
                    variants: [
                        .money(.noIncomeYet): "Here's the part that matters, {name}:\nMaya's hustle needed zero job history.\nA skill you already have can be income TODAY.",
                        .money(.partTimeJob): "Your paycheck is engine one, {name}.\nWhat's your $25-an-hour skill?\nBecause you have one — everyone does."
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
                text: "Heads up though — hustle money has a catch.\nNobody withholds taxes on it.\nFile that thought away. You'll need it.",
                mood: .mystery,
                cily: .thinking,
                haptic: .tap,
                animation: .reveal
            )
        ],
        cliffhanger: StoryBeat(
            speaker: .narrator,
            text: "Saturday, Maya sees the new hire's schedule —\nand his pay rate. A dollar more than hers.\nNext: the conversation nobody wants to have.",
            mood: .mystery,
            cily: .worried,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 6 — fj_06 "Negotiating Your Pay"
    // The new hire makes more. Maya asks for a raise — the right way.
    // ─────────────────────────────────────────────────────────────────────
    private static let negotiation = StoryEpisode(
        lessonID: "fj_06",
        episodeNumber: 6,
        title: "{Name} vs. The Awkward Ask",
        tagline: "The raise nobody gets is the raise nobody asks for.",
        stateFact: .minimumWage,
        coldOpen: [
            StoryBeat(
                speaker: .maya,
                text: "the NEW GUY makes $13?? i make $12.\ni TRAINED him. i trained him YESTERDAY.\nthis is a CRIME (emotionally).",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .alert
            ),
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Here's the stat that should sting more:\nmost people never ask. Not once. Ever.",
                    variants: [
                        .money(.noIncomeYet):    "Watch closely — this is the skill\nmost adults never learn:\nasking for more, out loud, on purpose.",
                        .money(.partTimeJob):    "Quick gut check: have YOU ever asked\nfor more at your job?\nMost people never do. Not once."
                    ]
                ),
                mood: .mystery,
                cily: .thinking,
                haptic: .heavy,
                animation: .slam,
                stat: StoryStat(value: "$0", label: "the raise you get by staying silent")
            )
        ],
        rising: [
            StoryBeat(
                speaker: .jordan,
                text: "I waited two years for a raise to 'just happen.'\nIt didn't. Then I asked once — fifteen minutes,\nsome research, a number. Got it. TWO YEARS, gone.",
                mood: .tension,
                cily: .worried,
                haptic: .tap,
                animation: .push
            ),
            StoryBeat(
                speaker: .dev,
                text: StoryText(
                    "Worst case of a polite, researched ask? 'No.'\nWhich leaves you exactly where you are now.\nThe downside is literally nothing.",
                    variants: [
                        .age(.youngTeen): "What happens if she asks nicely and they say no?\nNothing. She keeps the job she has.\nAsking politely costs zero.",
                        .age(.olderTeen): "Asymmetric bet: downside is a polite no,\nupside compounds into every future paycheck\nand every future offer. Always ask."
                    ]
                ),
                mood: .calm,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Anchor on value, not the floor.\nFor the record in {state}: {statefact}\nMaya's case is built on what she DOES, not the minimum.",
                mood: .calm,
                cily: .happy,
                haptic: .tick,
                animation: .drift
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya's about to walk into the manager's office. What's the play you coach her on?",
                variants: [
                    .money(.partTimeJob): "Maya's walking into the office — and whatever you coach her to say, you know you'll have to use yourself someday. What's the play?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "flame.fill",
                label: "\"March in. Demand it.\"",
                sublabel: "Lead with the unfairness, loudly",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "'This is UNFAIR' lands like a complaint, not a case.\nThe manager goes defensive. Meeting over in 90 seconds.\nNothing changes — except the vibe at work.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .warning,
                        animation: .push
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "A raise ask isn't a confrontation — it's a business case.\nThe good news: she can re-ask the right way\nnext month. The door isn't closed, just dented.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "chart.bar.fill",
                label: "\"Data. Number. Calm.\"",
                sublabel: "Value first, then a specific ask",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "said: 'i love working here. six months in,\ni've trained two hires and run closing solo.\nwould $13.50 be possible?' ...she said YES??",
                        mood: .triumph,
                        cily: .celebrating,
                        haptic: .success,
                        animation: .push,
                        celebration: .sparkle
                    ),
                    StoryBeat(
                        speaker: .dev,
                        text: "$1.50 more an hour, 15 hours a week.\nThat's about $1,170 a year —\nfrom one professional, prepared question.",
                        mood: .triumph,
                        cily: .happy,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Research. Value. A specific number. Calm delivery.\nThat script works at 16 and at 36, {name}.\nThe first offer is the start, not the verdict.",
                    variants: [
                        .money(.noIncomeYet): "Save this script for your first offer, {name}:\nresearch, value, a specific number, calm.\nMost adults never learn it. You just did.",
                        .money(.allowanceGifts): "This works beyond jobs, {name} — negotiating\nyour allowance, a price, a deal.\nResearch, value, number, calm. Every time."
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
            text: "The fund is FULL. Tickets secured.\nThen Maya's delivery-gig app shows her summer total —\nand Jordan asks one terrifying question: 'taxes?'",
            mood: .mystery,
            cily: .worried,
            haptic: .medium,
            animation: .reveal
        )
    )

    // ─────────────────────────────────────────────────────────────────────
    // EPISODE 7 — fj_07 "Gig Economy Taxes" — SEASON FINALE
    // Maya's gig money has no withholding. The April trap — defused.
    // ─────────────────────────────────────────────────────────────────────
    private static let gigTaxes = StoryEpisode(
        lessonID: "fj_07",
        episodeNumber: 7,
        title: "{Name} vs. The April Surprise",
        tagline: "Nobody took taxes out of the gig money. That was the trap.",
        stateFact: .incomeTax,
        coldOpen: [
            StoryBeat(
                speaker: .narrator,
                text: StoryText(
                    "Season finale. The concert is in three weeks.\nMaya's gig app shows her summer total — and it's big.",
                    variants: [
                        .money(.noIncomeYet):    "Season finale. Concert in three weeks.\nMaya's delivery app shows her summer total.\nThe group chat is SCREAMING.",
                        .money(.partTimeJob):    "Season finale. Concert in three weeks.\nMaya's gig total is big — and unlike your paycheck,\nnot one cent of tax came out of it."
                    ]
                ),
                mood: .hype,
                cily: .hype,
                haptic: .medium,
                animation: .reveal,
                stat: StoryStat(value: "$3,000", label: "Maya's gig + case money, all summer")
            ),
            StoryBeat(
                speaker: .jordan,
                text: "Okay, proud of you. One question.\nHow much did you set aside for taxes?",
                mood: .tension,
                cily: .worried,
                haptic: .warning,
                animation: .reveal
            ),
            StoryBeat(
                speaker: .maya,
                text: "taxes??\nthe app never took taxes out??\nso there ARE no taxes????",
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
                    "Gig work means self-employed. 1099, not W-2.\nNo one withholds for you.\nYou ARE the payroll department now.",
                    variants: [
                        .age(.youngTeen): "Delivery apps and freelance gigs don't take taxes out.\nThat's YOUR job now.\nIgnore it and April sends a bill.",
                        .age(.olderTeen): "1099 income: 15.3% self-employment tax\nPLUS income tax, paid quarterly via 1040-ES.\nNobody withholds. Nobody warns you."
                    ]
                ),
                mood: .tension,
                cily: .thinking,
                haptic: .tap,
                animation: .drift
            ),
            StoryBeat(
                speaker: .cily,
                text: "Self-employment tax alone is 15.3% —\non $3,000, that's roughly $460 owed.\nAnd in {state}? {statefact}",
                mood: .tension,
                cily: .thinking,
                haptic: .tick,
                animation: .drift
            ),
            StoryBeat(
                speaker: .jordan,
                text: "My first 1099 spring, I owed $900\nI had already spent. Ate instant noodles till June.\nThe rule that saves you: stash 25-30% of every payout.",
                mood: .dread,
                cily: .worried,
                haptic: .tap,
                animation: .push
            )
        ],
        choice: StoryChoice(
            prompt: StoryText(
                "Maya's staring at her $3,000 like it's all spendable. The concert AND taxes both want this money. What's the call?",
                variants: [
                    .money(.allowanceGifts): "Maya thinks all $3,000 is spendable. You've never had a tax bill either — but you've seen this whole season. What's the call?",
                    .money(.partTimeJob): "Maya thinks all $3,000 is spendable. Your W-2 job withholds for you — her gig doesn't. What's the call?"
                ]
            ),
            optionA: StoryChoiceOption(
                icon: "eye.slash.fill",
                label: "\"It's teen money. Ignore it.\"",
                sublabel: "April is a future-Maya problem",
                isWise: false,
                consequence: [
                    StoryBeat(
                        speaker: .narrator,
                        text: "April arrives like a plot twist.\nSelf-employment tax plus income tax: $600+ due.\nThe account holds $112 and a refund from the merch store.",
                        mood: .dread,
                        cily: .worried,
                        haptic: .error,
                        animation: .slam
                    ),
                    StoryBeat(
                        speaker: .cily,
                        text: "Not a disaster — a payment plan exists — but rough.\nThe fix is boringly simple: 25-30% of every\ngig payout into a stash, the day it lands.",
                        mood: .calm,
                        cily: .thinking,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            ),
            optionB: StoryChoiceOption(
                icon: "archivebox.fill",
                label: "\"Stash 30% today.\"",
                sublabel: "Tax money was never yours to spend",
                isWise: true,
                consequence: [
                    StoryBeat(
                        speaker: .maya,
                        text: "moved $900 to a 'DO NOT TOUCH' stash.\ntracking my delivery miles too — dev says\nthey're deductible?? i'm basically a CFO now.",
                        mood: .triumph,
                        cily: .celebrating,
                        haptic: .success,
                        animation: .push,
                        celebration: .sparkle
                    ),
                    StoryBeat(
                        speaker: .narrator,
                        text: "April arrives. The bill comes — and bounces off.\nThe money was already sitting there, waiting.\nNo panic. No noodles. Just a paid bill.",
                        mood: .triumph,
                        cily: .happy,
                        haptic: .tap,
                        animation: .drift
                    )
                ]
            )
        ),
        payoff: [
            StoryBeat(
                speaker: .narrator,
                text: "Front row. Lights down. The crew made it —\ntickets paid, taxes stashed, nobody broke.\nThe whole season, paid for by knowing the rules.",
                mood: .triumph,
                cily: .celebrating,
                haptic: .success,
                animation: .reveal,
                celebration: .confetti
            ),
            StoryBeat(
                speaker: .cily,
                text: StoryText(
                    "Look at the season you just ran, {name}:\nresume, interview, paycheck, rights, hustle,\nthe raise, the taxes. That's the whole first-job game.",
                    variants: [
                        .money(.noIncomeYet): "You watched every trap this season, {name} —\nand now you'll walk into your first job\nalready knowing where they all are.",
                        .money(.partTimeJob): "You didn't just watch this season, {name} —\nyou're living it. Paycheck, rights, raise, taxes:\nyou now play this game better than most adults."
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
            text: "First Job: complete.\nBut earning money is only half the story.\nSomewhere out there, a whole new world is waiting.",
            mood: .mystery,
            cily: .hype,
            haptic: .medium,
            animation: .reveal
        )
    )
}
