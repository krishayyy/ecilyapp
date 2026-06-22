//
//  InteractiveLessonEngine.swift
//  ecily
//
//  The one lesson grammar, every world: interactive-first, one concept per
//  screen, attempt-before-explanation. Re-sequences existing lesson content
//  (slide engine output + quiz bank) into beats where the learner must DO
//  something before being told anything.
//
//  Beat sequence per lesson:
//    hook → predict → explore → concept → example → interact →
//    check → myth-predict → checks → takeaway
//
//  The learner still attempts before being told (predict/explore come first),
//  but the teaching block in the middle is now TWO beats, the concept AND a
//  worked example, so the idea is actually shown working before any check
//  grades it. An earlier "fewer words, more doing" pass had deleted the
//  example and the why-it-matters, which left lessons reading like a quiz with
//  a single paragraph stapled on. The words that show the idea working are the
//  ones that teach, so they're back. Story stays connective tissue elsewhere
//  (immersive scenarios, Budget City), never the teaching mechanism here.
//

import SwiftUI

// MARK: - Takeaway Deep Links

/// Where a "DO THIS TODAY" step can jump inside the app. nil destination →
/// the step lives in the outside world (talk to a parent, read a paystub)
/// and renders as plain text. Raw values travel through NotificationCenter
/// to MainTabView, which owns the tab switch.
enum AppDestination: String {
    case trade, save, budgetTracker, coach
}

/// One action step on the takeaway screen, optionally deep-linked.
struct TakeawayStep {
    let text: String
    let destination: AppDestination?
}

// MARK: - Beat Model

enum LessonBeat {
    /// Full-bleed cold open: one stat or stake, ≤2 sentences.
    case hook(title: String, fact: String, icon: String)

    /// Attempt BEFORE explanation, the core of the model. The reveal only
    /// arrives after the learner commits to an answer.
    case predict(prompt: String, options: [String], correctIndex: Int, reveal: String)

    /// Drag-to-guess: commit a numeric estimate on a slider before any
    /// teaching; the reveal sweeps reality in against the learner's marker.
    case guess(GuessConfig)

    /// The manipulable diagram with a goal, drag until the insight lands.
    /// Continue stays locked until the goal condition holds.
    case explore(ExploreChallenge)

    /// A flagship hand-built interactive: multiple chained goals inside one
    /// canvas (see BespokeCanvasRegistry). Continue unlocks only after the
    /// final stage lands.
    case bespoke(lessonID: String, eyebrow: String)

    /// One concept, staged line by line, led by its animated diagram when one
    /// exists. Only ever follows an attempt.
    case concept(title: String, body: String, visual: (type: LessonVisualType, caption: String)?)

    /// Teach-through-animation: the concept taught as a staged animated
    /// sequence (see ExplainerRegistry) instead of a paragraph. Gated like an
    /// interactive: Continue stays locked until the learner steps through every
    /// stage, so the animation actually teaches.
    case animatedTeach(lessonID: String, eyebrow: String, title: String)

    /// A concrete, worked example, the concept applied to real numbers or a
    /// real situation. Pure teaching, no input. Always placed AFTER the concept
    /// and BEFORE the check stack: it's the bridge that turns "I read it" into
    /// "I get it" before any question grades the learner. Renders through the
    /// concept view with its own eyebrow, so it reads as a second teaching
    /// screen, not a repeat of the idea.
    case example(eyebrow: String, title: String, body: String)

    /// Your-state fact: the concept grounded in the learner's REAL state data
    /// (wages, taxes, work law) with provenance. Pure info, no gate — teaches
    /// that these numbers are sourced, dated, and specific to where they live.
    case stateInsight(USState)

    /// An existing simulator embedded inline as the primary teaching unit, 
    /// not an optional sheet. Continue stays locked until the learner has
    /// actually touched the sim (plus a short dwell), so the one manipulable
    /// beat can't be zero-touch skipped.
    case interact(type: InteractiveType, prompt: String)

    /// True manipulation: commit a prediction, take a LOSABLE action, run it
    /// through real math, eat the felt cost of the gap. Graded for engagement +
    /// recap, but a miss never blocks completion (predict/check stay the
    /// accuracy spine). See StakesModels / DecisionLibrary.
    case decide(DecisionConfig)

    /// Must answer to continue. Explanation shown after the attempt,
    /// targeted at the chosen answer.
    case check(QuizQuestion)

    /// Payoff: the takeaway plus the do-this-today steps, one screen.
    /// Steps carrying a destination render as tappable deep links.
    case takeaway(body: String, icon: String, steps: [TakeawayStep])
}

extension LessonBeat {
    /// Beats that require learner input before Continue unlocks, an answer
    /// for predict/check, real engagement (touch + dwell) for interact, a
    /// committed estimate for guess, the goal landing for explore.
    var demandsInput: Bool {
        switch self {
        case .predict, .check, .interact, .guess, .explore, .bespoke, .animatedTeach, .decide: return true
        default: return false
        }
    }
}

// MARK: - Engine

enum InteractiveLessonEngine {

    /// Builds the beat sequence for any lesson in any world by harvesting the
    /// slide engine's personalized output and re-sequencing it attempt-first.
    ///
    /// `mythIsFact` grades the myth beat: false (the default) means the
    /// statement is a myth; true lets callers ship real facts directly. On
    /// top of that, the built-in `factFlips` table inverts a subset of bank
    /// myths into true statements so "it's always false" never becomes the
    /// pattern teens learn instead of the finance.
    static func build(
        lesson: Lesson,
        world: World,
        ageGroup: AgeGroup,
        firstName: String,
        personalized: PersonalizedLessonContent?,
        explanationStyle: ExplanationStyle,
        primaryGoal: String?,
        moneySituation: MoneySituation?,
        state: USState? = nil,
        mythIsFact: Bool = false
    ) -> [LessonBeat] {

        let slides = LessonSlideEngine.build(
            lesson: lesson, world: world,
            ageGroup: ageGroup,
            firstName: firstName,
            personalized: personalized,
            explanationStyle: explanationStyle,
            primaryGoal: primaryGoal,
            moneySituation: moneySituation
        )

        // ── Harvest the slide engine's content ──────────────────────────────
        var hookFact = lesson.subtitle
        var hookIcon = world.icon
        var conceptTitle = lesson.title
        var conceptBody: String?
        var exampleBody: String?
        var whyText: String?
        var visual: (type: LessonVisualType, caption: String)?
        var myth: (myth: String, truth: String)?
        var reflection: (prompt: String, options: [String], correctIndex: Int, reveal: String)?
        var takeawayBody: String?
        var takeawayIcon = "checkmark.seal.fill"
        var steps: [String] = []
        var interactive: (type: InteractiveType, label: String)?

        for slide in slides {
            switch slide {
            case .hook(_, let fact, let icon, _):
                hookFact = fact
                hookIcon = icon
            case .concept(let title, let body, _):
                conceptTitle = title
                conceptBody = body
            case .example(_, let body):
                exampleBody = body
            case .whyItMatters(let reason):
                whyText = reason
            case .visual(let type, let caption):
                visual = (type, caption)
            case .mythBuster(let m, let t):
                myth = (m, t)
            case .reflection(let q, let options, let correctIndex, let reaction):
                reflection = (q, options, correctIndex, reaction)
            case .keyTakeaway(let body, let icon, _):
                takeawayBody = body
                takeawayIcon = icon
            case .actionStep(let s):
                steps = s
            case .interactivePrompt(let type, let label):
                interactive = (type, label)
            default:
                break // story stays out here, it's connective tissue in the
                       // immersive layer, not the teaching mechanism for a lesson
            }
        }

        let quiz = activeQuiz(lesson: lesson, personalized: personalized)

        // ── Sequence: guess → explore → explain, hands on the diagram
        //    before a single line of teaching, Brilliant's grammar. ──────────
        var beats: [LessonBeat] = []

        // The hook leads with its stat, then the why-it-matters line gives the
        // learner a personal reason to care before any teaching begins, 
        // motivation up front, harvested from the slide engine rather than
        // dropped on the floor.
        let hookText: String
        if let why = whyText, !why.isEmpty {
            hookText = "\(hookFact)\n\n\(why)"
        } else {
            hookText = hookFact
        }
        beats.append(.hook(title: lesson.title, fact: hookText, icon: hookIcon))

        // Every lesson explores: the harvested visual when one is mapped,
        // the world's thematic default otherwise, no lesson ships hands-free.
        let exploreVisual = visual?.type
            ?? ExploreLibrary.defaultVisual(forWorldID: world.id)

        // Commit an estimate before any teaching. Visual types with a
        // canonical "most people get this wrong" number use the slider;
        // the rest keep the text predict so the attempt still comes first.
        if let g = ExploreLibrary.guess(for: exploreVisual) {
            beats.append(.guess(g))
        } else if let r = reflection {
            beats.append(.predict(prompt: r.prompt, options: r.options,
                                  correctIndex: r.correctIndex, reveal: r.reveal))
        }

        // Flagship lessons get their hand-built multi-stage interactive;
        // everything else gets the generic archetype for its visual type.
        // A lesson with an authored decision gets the graded, LOSABLE beat.
        // Otherwise it keeps its flagship canvas, else the generic archetype —
        // a missing config falls back cleanly, so the rollout never breaks a build.
        if let decision = DecisionLibrary.config(for: lesson.id, tier: ageGroup) {
            beats.append(.decide(decision))
        } else if BespokeCanvasRegistry.hasCanvas(for: lesson.id) {
            beats.append(.bespoke(
                lessonID: lesson.id,
                eyebrow: BespokeCanvasRegistry.eyebrow(for: lesson.id)
            ))
        } else {
            beats.append(.explore(ExploreLibrary.challenge(for: exploreVisual)))
        }

        // The concept is now the verbal lock-in of what the fingers just
        // learned, no visual, the explore diagram already owns it.
        // Lessons with a registered animated explainer teach the concept by
        // SHOWING it, staged, instead of a paragraph. The gated .animatedTeach
        // beat replaces the plain .concept beat for those lessons.
        if ExplainerRegistry.has(lesson.id) {
            beats.append(.animatedTeach(
                lessonID: lesson.id,
                eyebrow: "THE IDEA",
                title: ExplainerRegistry.title(for: lesson.id) ?? conceptTitle))
        } else if let body = conceptBody {
            beats.append(.concept(title: conceptTitle, body: body, visual: nil))
        }

        // The worked example: the concept made concrete in real numbers or a
        // real situation. This is the teaching beat the "fewer words" pass had
        // deleted, the single highest-leverage screen for actually learning,
        // because it shows the idea working before any check tests it. Lands
        // right after the concept and before the quiz stack.
        if let ex = exampleBody, !ex.isEmpty {
            beats.append(.example(eyebrow: "SEE IT IN ACTION",
                                  title: "How It Plays Out", body: ex))
        }

        // Ground the concept in the learner's REAL state, but only for the worlds
        // where the state actually changes the answer (wages, taxes, work law,
        // housing, benefits). The card carries its own provenance + fallback.
        let stateRelevantWorlds: Set<String> = [
            "budget_city", "first_job", "tax_town", "real_estate",
            "insurance_risk", "adulting_basics"
        ]
        if let state, stateRelevantWorlds.contains(world.id) {
            beats.append(.stateInsight(state))
        }

        // Only lessons that declare a fitting simulator get a TRY IT beat, 
        // the slide engine substitutes .quickPractice when none is declared,
        // and an off-topic interactive is worse than none.
        if lesson.interactiveType != nil, let i = interactive {
            beats.append(.interact(type: i.type, prompt: i.label))
        }

        if let first = quiz.first {
            beats.append(.check(shuffledForPresentation(first, lessonID: lesson.id)))
        }

        if let m = myth {
            // Graded by the flag, never by position: a stable per-lesson coin
            // flip decides the option order so the right answer doesn't live
            // in one slot across the curriculum. Lessons in `factFlips`
            // present the truthful inversion of their myth, so the correct
            // LABEL varies across the curriculum too. The reveal copy carries
            // the verdict tone from content ("Total myth…" busts; a fact
            // entry leads with a confirming line).
            let flip = factFlips[lesson.id]
            let isFact = mythIsFact || flip != nil
            let options = stableHash(lesson.id) % 2 == 0
                ? ["Myth", "Fact"] : ["Fact", "Myth"]
            let correctLabel = isFact ? "Fact" : "Myth"
            beats.append(.predict(
                prompt: "Myth or fact?\n“\(flip?.statement ?? m.myth)”",
                options: options,
                correctIndex: options.firstIndex(of: correctLabel) ?? 0,
                reveal: flip?.reveal ?? m.truth
            ))
        }

        for q in quiz.dropFirst() {
            beats.append(.check(shuffledForPresentation(q, lessonID: lesson.id)))
        }

        // ── Mandatory doing, guaranteed ─────────────────────────────────────
        // Every lesson must carry at least one beat the learner can't read
        // past: an explore goal, a bespoke canvas, a committed guess, an
        // answered predict/check, or an engaged interact. The sequencing
        // above always produces one (explore/bespoke is unconditional), but
        // this guard makes the invariant survive future re-sequencing, if
        // every demanding beat ever falls away, the world's default explore
        // challenge is re-inserted so Continue still has a real gate.
        if !beats.contains(where: { $0.demandsInput }) {
            beats.append(.explore(ExploreLibrary.challenge(for: exploreVisual)))
        }

        beats.append(.takeaway(
            body: takeawayBody ?? lesson.subtitle,
            icon: takeawayIcon,
            steps: steps.map { TakeawayStep(text: $0, destination: destination(for: $0)) }
        ))

        return beats
    }

    /// The fact-checked bank parks the correct answer in one slot (~77% of
    /// questions key option B), so check beats present a seed-stable shuffle:
    /// the same lesson + question always renders the same order across
    /// launches (FNV-1a seed, not Swift's randomized Hasher), but the correct
    /// answer no longer lives at one position across the curriculum.
    /// `correctIndex` and the per-option rationales travel through the same
    /// permutation, so wrong-pick feedback still highlights the right row and
    /// explains the option the learner actually chose.
    static func shuffledForPresentation(_ q: QuizQuestion, lessonID: String) -> QuizQuestion {
        guard q.options.count > 1 else { return q }
        var rng = SplitMix64(seed: stableHash(lessonID + "::" + q.id + "::" + q.question))
        var order = Array(q.options.indices)
        // Fisher-Yates over the seeded generator.
        for i in stride(from: order.count - 1, through: 1, by: -1) {
            let j = Int(rng.next() % UInt64(i + 1))
            order.swapAt(i, j)
        }
        let options = order.map { q.options[$0] }
        // Ragged or short rationale arrays pad with "", the player treats an
        // empty entry as "fall back to the generic explanation".
        let explanations = q.optionExplanations.map { per in
            order.map { per.indices.contains($0) ? per[$0] : "" }
        }
        return QuizQuestion(
            id: q.id, question: q.question, options: options,
            correctIndex: order.firstIndex(of: q.correctIndex) ?? 0,
            explanation: q.explanation, difficulty: q.difficulty,
            optionExplanations: explanations
        )
    }

    /// Tiny seeded PRNG (SplitMix64), deterministic across launches and
    /// devices, unlike SystemRandomNumberGenerator.
    private struct SplitMix64 {
        var state: UInt64
        init(seed: UInt64) { state = seed }
        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return z ^ (z >> 31)
        }
    }

    /// Seed-stable FNV-1a over the lesson ID, Swift's Hasher is randomized
    /// per launch, which would reshuffle the myth options between sessions.
    private static func stableHash(_ string: String) -> UInt64 {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in string.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01B3
        }
        return hash
    }

    /// Lessons whose myth beat presents the truthful inversion of the bank's
    /// myth instead of the myth itself. Without these, the correct answer is
    /// "Myth" for every lesson in the bank and students learn the pattern
    /// instead of the finance. Each statement is a verified fact; each reveal
    /// leads with a confirming line. The slide engine's mythBuster dict stays
    /// untouched, classic slides still render the myth/truth pair as-is.
    private static let factFlips: [String: (statement: String, reveal: String)] = [
        "bc_05": ("Big banks often pay 0.01% interest while the best online banks pay around 4%, a 400x difference.",
                  "Fact, on $10,000 that's the difference between $1 and about $400 a year. Banks are not the same, and rates move with the Fed. The account you pick is a real money decision."),
        "ws_03": ("Over 15 years, about 92% of professional fund managers fail to beat a simple S&P 500 index fund.",
                  "Fact, per SPIVA research, ~92% of active funds underperform the index after fees. Buying ONE low-cost index fund beats most professionals. Less work, better results."),
        "tt_06": ("A $1,000 tax credit saves you more money than a $1,000 tax deduction.",
                  "Fact, a credit cuts your tax bill dollar-for-dollar: $1,000 off. A deduction only reduces taxable income, saving maybe $220 of that $1,000. Credits are way more valuable."),
        "cc_02": ("Checking your own credit score never hurts it.",
                  "Fact, checking YOUR OWN score is a 'soft pull' and doesn't affect it at all. You can, and should, check it every month for free."),
        "cz_03": ("Bitcoin's supply is mathematically capped at 21 million coins.",
                  "Fact, the cap is hard-coded into the protocol and over 19.7 million are already mined. That built-in scarcity is why it's compared to gold."),
        "fj_05": ("Freelancers pay both halves of FICA, a 15.3% self-employment tax on top of regular income tax.",
                  "Fact, employees split FICA with their employer; freelancers ARE the employer, so they pay both halves. Set aside 25-30% of every freelance dollar for taxes."),
        "re_03": ("You can buy a home with as little as 3.5% down, 20% is not required.",
                  "Fact, FHA loans allow 3.5% down, and VA loans allow 0% down for veterans. 20% just avoids PMI; it isn't a requirement. Don't let that myth keep you renting."),
        "ir_06": ("About 1 in 4 of today's 20-year-olds will experience a disability before reaching retirement age.",
                  "Fact, that's the Social Security Administration's own estimate. Disability insurance protects your income, the engine of every other financial goal."),
        "mm_06": ("You tend to spend like the average of your closest friends.",
                  "Fact, studies show spending habits mirror your friend group. If they always order Uber Eats and DoorDash, odds are you will too. Choose deliberately."),
        "ab_03": ("A new car loses about 20% of its value in its first year.",
                  "Fact, that's why a 3-year-old car costs 30-40% less with the same safety features. It already took the biggest depreciation hit for someone else."),
    ]

    /// Maps an action step's wording onto an in-app destination by keyword.
    /// Outside-world steps (talk to a parent, read a paystub) stay nil and
    /// render as plain text.
    private static func destination(for step: String) -> AppDestination? {
        let text = step.lowercased()
        if text.contains("trade tab") || text.contains("paper") { return .trade }
        if text.contains("savings") || text.contains("save tab") { return .save }
        if text.contains("budget") { return .budgetTracker }
        if text.contains("cily") || text.contains("coach") { return .coach }
        return nil
    }

    /// The lesson that follows `lessonID` in the world's curriculum order, 
    /// powers the reward screen's "Next up" chaining teaser. nil at the end
    /// of a world, which simply hides the teaser.
    static func nextLesson(after lessonID: String, in world: World) -> Lesson? {
        guard let index = world.lessons.firstIndex(where: { $0.id == lessonID }),
              index + 1 < world.lessons.count else { return nil }
        return world.lessons[index + 1]
    }

    /// The fact-checked bank is authoritative for checks. AI-generated quiz
    /// questions only fill in when the bank has nothing for this lesson, 
    /// they pass only a JSON-shape check, and an unreviewed wrong answer in a
    /// check is worse than a less-personalized right one.
    static func activeQuiz(lesson: Lesson, personalized: PersonalizedLessonContent?) -> [QuizQuestion] {
        let bank = LessonQuizBank.quiz(for: lesson.id)
        if !bank.isEmpty { return bank }
        if !lesson.quiz.isEmpty { return lesson.quiz }
        if let ai = personalized?.quizQuestions, !ai.isEmpty {
            return ai.map {
                QuizQuestion(id: UUID().uuidString, question: $0.question,
                             options: $0.options, correctIndex: $0.correctIndex,
                             explanation: $0.explanation, difficulty: .medium)
            }
        }
        return []
    }
}

// MARK: - Reward Theme (seed-stable variety)

/// Per-lesson, per-day styling for the reward screen so the climax never
/// reads as a stamped template: title copy, confetti palette, and star
/// cadence all vary, but deterministically, so re-opening the same reward
/// today looks identical (no slot-machine flicker between renders).
struct LessonRewardTheme {
    /// Accuracy-tiered verdict copy, picked from per-tier pools.
    let titleHigh: String   // accuracy >= 80
    let titleMid: String    // 50..<80
    let titleLow: String    // < 50
    let confettiPalette: [Color]
    /// Star reveal clock, classic or rapid-fire choreography.
    let starTimes: [Double]

    func title(forAccuracy accuracy: Int) -> String {
        if accuracy >= 80 { return titleHigh }
        if accuracy >= 50 { return titleMid }
        return titleLow
    }
}

extension InteractiveLessonEngine {

    // Verdict pools, same dry, confident teen register as the original
    // "LOCKED IN." / "BUILDING." copy. No exclamation spam, no cheerleading.
    private static let highTitles = [
        "LOCKED IN.", "DIALED.", "YOU KNEW THAT.", "CLEAN RUN."
    ]
    private static let midTitles = [
        "BUILDING.", "GETTING THERE.", "ALMOST HAD IT.", "CLOSE."
    ]
    private static let lowTitles = [
        "NOT THERE YET.", "RUN IT BACK.", "ROUGH ONE.", "NOT YET."
    ]

    /// Seeded by lesson + local day (the SplitMix64/stableHash pattern the
    /// check shuffle already uses), so the reward varies across lessons and
    /// across days without ever flickering within a session.
    static func rewardTheme(lessonID: String, worldAccent: Color) -> LessonRewardTheme {
        let day = Int(Date().timeIntervalSince1970 / 86_400)
        var rng = SplitMix64(seed: stableHash("\(lessonID)::reward::\(day)"))
        func pick<T>(_ pool: [T]) -> T { pool[Int(rng.next() % UInt64(pool.count))] }

        let palettes: [[Color]] = [
            [worldAccent, EcilyDesign.Colors.gold],
            [worldAccent, EcilyDesign.Colors.success],
            [worldAccent, worldAccent.opacity(0.65), worldAccent.opacity(0.4)],
        ]
        let cadences: [[Double]] = [
            [0.55, 0.73, 0.91],   // classic
            [0.50, 0.62, 0.74],   // rapid-fire
        ]
        return LessonRewardTheme(
            titleHigh: pick(highTitles),
            titleMid: pick(midTitles),
            titleLow: pick(lowTitles),
            confettiPalette: pick(palettes),
            starTimes: pick(cadences)
        )
    }
}
