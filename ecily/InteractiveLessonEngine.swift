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
//    hook → predict → concept → interact → check → myth-predict → checks → takeaway
//
//  ~7 of 9 beats demand input. Story remains connective tissue elsewhere
//  (immersive scenarios, Budget City) — never the teaching mechanism here.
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

    /// Attempt BEFORE explanation — the core of the model. The reveal only
    /// arrives after the learner commits to an answer.
    case predict(prompt: String, options: [String], correctIndex: Int, reveal: String)

    /// One concept, staged line by line, led by its animated diagram when one
    /// exists. Only ever follows an attempt.
    case concept(title: String, body: String, visual: (type: LessonVisualType, caption: String)?)

    /// An existing simulator embedded inline as the primary teaching unit —
    /// not an optional sheet. Continue stays locked until the learner has
    /// actually touched the sim (plus a short dwell), so the one manipulable
    /// beat can't be zero-touch skipped.
    case interact(type: InteractiveType, prompt: String)

    /// Must answer to continue. Explanation shown after the attempt,
    /// targeted at the chosen answer.
    case check(QuizQuestion)

    /// Payoff: the takeaway plus the do-this-today steps, one screen.
    /// Steps carrying a destination render as tappable deep links.
    case takeaway(body: String, icon: String, steps: [TakeawayStep])
}

extension LessonBeat {
    /// Beats that require learner input before Continue unlocks — an answer
    /// for predict/check, real engagement (touch + dwell) for interact.
    var demandsInput: Bool {
        switch self {
        case .predict, .check, .interact: return true
        default: return false
        }
    }
}

// MARK: - Engine

enum InteractiveLessonEngine {

    /// Builds the beat sequence for any lesson in any world by harvesting the
    /// slide engine's personalized output and re-sequencing it attempt-first.
    ///
    /// `mythIsFact` grades the myth beat: false (the default, and true of the
    /// entire current bank) means the statement is a myth; true lets future
    /// content slip real facts in so "it's always false" never becomes the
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
                break // whyItMatters / example / story stay out: fewer words, more doing
            }
        }

        let quiz = activeQuiz(lesson: lesson, personalized: personalized)

        // ── Sequence: attempt before explanation, interact before checks ────
        var beats: [LessonBeat] = []

        beats.append(.hook(title: lesson.title, fact: hookFact, icon: hookIcon))

        if let r = reflection {
            beats.append(.predict(prompt: r.prompt, options: r.options,
                                  correctIndex: r.correctIndex, reveal: r.reveal))
        }

        if let body = conceptBody {
            beats.append(.concept(title: conceptTitle, body: body, visual: visual))
        }

        // Only lessons that declare a fitting simulator get a TRY IT beat —
        // the slide engine substitutes .quickPractice when none is declared,
        // and an off-topic interactive is worse than none.
        if lesson.interactiveType != nil, let i = interactive {
            beats.append(.interact(type: i.type, prompt: i.label))
        }

        if let first = quiz.first {
            beats.append(.check(first))
        }

        if let m = myth {
            // Graded by the flag, never by position: a stable per-lesson coin
            // flip decides the option order so the right answer doesn't live
            // in one slot across the curriculum. The reveal copy carries the
            // verdict tone from content ("Total myth…" busts; a fact entry
            // must lead with a confirming line and ship mythIsFact: true).
            let options = stableHash(lesson.id) % 2 == 0
                ? ["Myth", "Fact"] : ["Fact", "Myth"]
            let correctLabel = mythIsFact ? "Fact" : "Myth"
            beats.append(.predict(
                prompt: "Myth or fact?\n“\(m.myth)”",
                options: options,
                correctIndex: options.firstIndex(of: correctLabel) ?? 0,
                reveal: m.truth
            ))
        }

        for q in quiz.dropFirst() {
            beats.append(.check(q))
        }

        beats.append(.takeaway(
            body: takeawayBody ?? lesson.subtitle,
            icon: takeawayIcon,
            steps: steps.map { TakeawayStep(text: $0, destination: destination(for: $0)) }
        ))

        return beats
    }

    /// Seed-stable FNV-1a over the lesson ID — Swift's Hasher is randomized
    /// per launch, which would reshuffle the myth options between sessions.
    private static func stableHash(_ string: String) -> UInt64 {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in string.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01B3
        }
        return hash
    }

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

    /// The fact-checked bank is authoritative for checks. AI-generated quiz
    /// questions only fill in when the bank has nothing for this lesson —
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
