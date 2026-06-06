//
//  PersonalizationEngine.swift
//  ecily
//
//  Superagent: generates AI-personalized content for every surface of the app.
//  Finance that meets you where you are.
//

import SwiftUI
import Combine
import FirebaseFirestore
import FirebaseAuth

// MARK: - Codable Models

struct PersonalizedLessonContent: Codable {
    let hookFact: String
    let conceptBody: String
    let exampleBody: String
    let reflectionQuestion: String
    let reflectionOptions: [String]
    let reflectionCorrectIndex: Int
    let reflectionReaction: String
    let keyTakeaway: String
    let lessonSummary: String           // stored to EcilyUser.lessonSummaries after completion
    let quizQuestions: [AIQuizQuestion]
    var cachedAt: Date
    var promptVersion: Int              // bump to bust cache when prompts change

    static let currentPromptVersion = 7 // v7: quiz option length parity, neutral placeholder labels

    init(hookFact: String, conceptBody: String, exampleBody: String,
         reflectionQuestion: String, reflectionOptions: [String],
         reflectionCorrectIndex: Int, reflectionReaction: String,
         keyTakeaway: String, lessonSummary: String,
         quizQuestions: [AIQuizQuestion]) {
        self.hookFact = hookFact
        self.conceptBody = conceptBody
        self.exampleBody = exampleBody
        self.reflectionQuestion = reflectionQuestion
        self.reflectionOptions = reflectionOptions
        self.reflectionCorrectIndex = reflectionCorrectIndex
        self.reflectionReaction = reflectionReaction
        self.keyTakeaway = keyTakeaway
        self.lessonSummary = lessonSummary
        self.quizQuestions = quizQuestions
        self.cachedAt = Date()
        self.promptVersion = PersonalizedLessonContent.currentPromptVersion
    }
}

struct AIQuizQuestion: Codable {
    let question: String
    let options: [String]
    let correctIndex: Int
    let explanation: String
}

// MARK: - Engine

@MainActor
class PersonalizationEngine: ObservableObject {

    static let shared = PersonalizationEngine()

    // Published state consumed by LessonView
    @Published var currentLessonContent: PersonalizedLessonContent?
    @Published var isLoadingLesson = false
    @Published var completionMsg: String?

    private let db = Firestore.firestore()
    private let cacheTTL: TimeInterval = 30 * 24 * 3600   // 30 days

    // MARK: - Rate limiting
    // Cap: 20 Groq calls per user per calendar day. Resets at midnight.
    // Stored in UserDefaults so it survives restarts.
    private let dailyCallLimit = 40
    private var callCountKey: String {
        let f = DateFormatter(); f.dateFormat = "yyyyMMdd"
        return "groq_calls_\(f.string(from: Date()))"
    }
    private var todayCallCount: Int {
        get { UserDefaults.standard.integer(forKey: callCountKey) }
        set { UserDefaults.standard.set(newValue, forKey: callCountKey) }
    }
    private var isRateLimited: Bool { todayCallCount >= dailyCallLimit }

    // In-flight deduplication — prevents double-calls if lesson is tapped twice rapidly
    private var inFlight: Set<String> = []

    private func incrementCallCount() { todayCallCount += 1 }

    // MARK: - Lesson Content

    func loadLessonContent(lesson: Lesson, world: World, user: EcilyUser) async {
        currentLessonContent = nil
        completionMsg = nil

        // 1. Firestore cache check — always free
        // Cache key includes explanation style so changing depth busts old cache
        if let cached = await readLessonCache(uid: user.uid, lessonID: lesson.id, style: user.explanationStyle) {
            currentLessonContent = cached
            return
        }

        // 2. Deduplication — don't fire if already generating this lesson
        let key = "\(user.uid)_\(lesson.id)_\(user.explanationStyle.rawValue)"
        guard !inFlight.contains(key) else { return }

        // 3. Rate limit check — fall back to static content silently
        guard !isRateLimited else { return }

        inFlight.insert(key)
        isLoadingLesson = true
        defer {
            isLoadingLesson = false
            inFlight.remove(key)
        }

        guard let generated = await generateLessonContent(lesson: lesson, world: world, user: user) else {
            return  // silent fail — slide engine falls back to static content
        }

        incrementCallCount()
        currentLessonContent = generated
        await writeLessonCache(uid: user.uid, lessonID: lesson.id, style: user.explanationStyle, content: generated)
    }

    // MARK: - World Intro

    func worldIntro(world: World, user: EcilyUser) async -> String? {
        // Cache check
        if let cached = await readWorldCache(uid: user.uid, worldID: world.id) {
            return cached
        }

        let primaryGoal = user.goals.first?.rawValue ?? "building financial literacy"

        let moneyContext: String
        switch user.moneySituation {
        case .noIncomeYet:    moneyContext = "no income yet in \(user.state.displayName)"
        case .allowanceGifts: moneyContext = "allowance/gifts ~$20–80/mo in \(user.state.displayName)"
        case .partTimeJob:    moneyContext = "part-time at $\(String(format: "%.2f", user.state.minimumWage))/hr in \(user.state.displayName)"
        case .fullTimeJob:    moneyContext = "full-time ~$30k/yr in \(user.state.displayName)"
        }

        let worldIntroSystem = "Write like the blunt older sibling who figured out money the hard way. Second person, present tense, specific dollar amounts. Never write: \"Did you know\", \"Fun fact\", \"Let's\", \"It's important\", \"Smart move\", \"Great job\", \"Empower\", \"Journey\", \"Financial literacy\", \"Financial future\". Plain text only."

        let prompt = """
        STUDENT: \(user.age)yo, \(moneyContext). Goal: \(primaryGoal).
        They're about to open "\(world.name)" — \(world.subtitle).

        2 sentences max. Tell them exactly what changes for them specifically after this world — name one concrete thing they'll be able to do with their money that they can't do now. No preamble.
        """

        guard !isRateLimited else { return nil }
        let intro = try? await groqOneShot(prompt: prompt, maxTokens: 130, system: worldIntroSystem)
        if let intro = intro {
            incrementCallCount()
            await writeWorldCache(uid: user.uid, worldID: world.id, intro: intro)
        }
        return intro
    }

    // MARK: - Lesson Completion

    func recordLessonCompletion(lesson: Lesson, world: World, user: EcilyUser,
                                accuracy: Int, userVM: UserViewModel) async {
        let primaryGoal = user.goals.first?.rawValue ?? "building financial literacy"

        // Use cached summary from lesson content if available, otherwise generate
        let summary = currentLessonContent?.lessonSummary
            ?? "• Completed \(lesson.title)\n• Learned core concepts about \(world.name)"

        // Store summary on user
        await userVM.storeLessonSummary(lessonID: lesson.id, summary: summary)

        // Generate personalized completion message — second person, goal-connected, no name
        let completionSystem = "One blunt sentence. Second person. No praise, no name, no filler. Sound like the person who tells you what actually happens next — not a motivational poster. Plain text only."

        let completionCount = user.completedLessons.count + 1
        let prompt = """
        Lesson \(completionCount) done: "\(lesson.title)", \(accuracy)% accuracy. Goal: \(primaryGoal).
        What they learned: \(summary)

        One sentence, max 16 words — what specifically changes now toward \(primaryGoal). Start mid-thought, no preamble.
        """

        guard !isRateLimited else { return }
        let msg = try? await groqOneShot(prompt: prompt, maxTokens: 80, system: completionSystem)
        if msg != nil { incrementCallCount() }
        completionMsg = msg

        // Update learning arc (async, non-blocking)
        Task {
            await updateLearningArc(user: user, recentSummary: summary, userVM: userVM)
        }
    }

    // MARK: - Home Narrative

    func homeNarrative(user: EcilyUser) async -> String? {
        // Use cached learningArc if recent enough (last lesson completed)
        if let arc = user.learningArc, !arc.isEmpty,
           user.completedLessons.count > 0 {
            return arc
        }
        return nil  // fall through to static motivationLine until first lesson completed
    }

    // MARK: - Cache Invalidation (call when profile changes)

    func clearCache(uid: String) async {
        let ref = db.collection("users").document(uid).collection("personalization_cache")
        if let docs = try? await ref.getDocuments() {
            for doc in docs.documents {
                try? await doc.reference.delete()
            }
        }
        currentLessonContent = nil
    }

    // MARK: - Private: Generation

    private func generateLessonContent(lesson: Lesson, world: World, user: EcilyUser) async -> PersonalizedLessonContent? {
        let primaryGoal = user.goals.first?.rawValue ?? "building financial literacy"

        // Use the 3 most recently completed lessons (completedLessons is append-ordered)
        // Strip bullet formatting so it reads cleanly inline
        let recentIDs = user.completedLessons.suffix(3).reversed()
        let priorContext = recentIDs
            .compactMap { user.lessonSummaries[$0] }
            .map { $0.replacingOccurrences(of: "• ", with: "").replacingOccurrences(of: "\n", with: ", ") }
            .joined(separator: "; ")
        let priorLine = priorContext.isEmpty ? "" : " Prior: \(priorContext)."

        let moneyFrame: String
        switch user.moneySituation {
        case .noIncomeYet:
            moneyFrame = "no income yet in \(user.state.displayName) — frame all examples as 'imagine you earn $13/hr' or 'when you get a job'"
        case .allowanceGifts:
            moneyFrame = "allowance/gifts ~$20–80/mo in \(user.state.displayName)"
        case .partTimeJob:
            moneyFrame = "part-time at $\(String(format: "%.2f", user.state.minimumWage))/hr in \(user.state.displayName), ~15 hrs/wk"
        case .fullTimeJob:
            moneyFrame = "full-time in \(user.state.displayName), ~$30k/yr, biweekly paychecks"
        }

        let depthGuide: String
        switch user.explanationStyle {
        case .simple: depthGuide = "Simple: no jargon, daily-life analogies."
        case .normal: depthGuide = "Normal: real terms explained inline, mix of concept and application."
        case .deep:   depthGuide = "Deep: proper terminology, show the math and the mechanism."
        }

        let system = """
        Write like the older sibling who figured out money the hard way — not a teacher, not a financial advisor. Blunt, present tense, second person. Name exact dollar amounts. Say what actually happens, not what "could" or "might."

        Never write: "Did you know", "Fun fact", "Let's", "Today we", "In this lesson", "It's important", "It's crucial", "As a teen", "As a young person", "Smart move", "Great job", "Well done", "Empower", "Journey", "Take control", "Financial literacy", "Financial future", "Remember that", "This means that", "As you can see", "In today's world", "One thing to note".

        Voice looks like this —
        hookFact: "Your $15.50/hr paycheck clears $12.87 after taxes. That $2.63/hr gap is $788/yr you never touch."
        conceptBody: "The government pulls Social Security and Medicare off every check — 7.65%, no exceptions. You can't opt out, you can't negotiate it, and it doesn't come back until you're 65."
        reflectionReaction: "Putting it in checking means it's gone by Thursday. That $80 in a HYSA earns $4 this year and $40 in ten. The checking version earns $0.01."

        Output only valid JSON.
        """

        let prompt = """
        STUDENT: \(user.age)yo, \(moneyFrame). Goal: \(primaryGoal). \(depthGuide)\(priorLine)
        LESSON: "\(lesson.title)" — \(lesson.subtitle). Every field connects to \(primaryGoal).

        hookFact: Start cold with the number. No preamble. 1-2 sentences max.
        conceptBody: State the mechanism — what it actually does to their money, not why it matters. 2 sentences. End with what changes for them.
        exampleBody: Their exact situation, real arithmetic. Start "You earn..." or "You work...". Show every step. End with the final dollar number and one sentence on what it means for \(primaryGoal).
        reflectionQuestion: A decision they could realistically face this week. Specific to their money situation.
        reflectionOptions: [0]=right move, [1][2]=tempting mistakes teens actually make.
        reflectionCorrectIndex: 0.
        reflectionReaction: Name the exact dollar amount or consequence of picking [1] or [2] instead of [0]. No softening.
        keyTakeaway: One sentence. Specific number or timeframe. Connects to \(primaryGoal).
        lessonSummary: 2 bullets (•). Skills they can now do — precise enough to personalize the next lesson.
        quizQuestions: 3 questions, "you/your" throughout, reasoning not recall. Correct answer first (correctIndex 0). Wrong options: equally specific, equally confident, same length as the correct answer — a student should not be able to guess the right answer by length or detail level alone. Explanation: why the right answer wins in dollars or real consequences.

        {"hookFact":"","conceptBody":"","exampleBody":"","reflectionQuestion":"","reflectionOptions":["","",""],"reflectionCorrectIndex":0,"reflectionReaction":"","keyTakeaway":"","lessonSummary":"• ...\\n• ...","quizQuestions":[{"question":"","options":["option A","option B","option C","option D"],"correctIndex":0,"explanation":""},{"question":"","options":["option A","option B","option C","option D"],"correctIndex":0,"explanation":""},{"question":"","options":["option A","option B","option C","option D"],"correctIndex":0,"explanation":""}]}
        """

        guard let raw = try? await groqOneShot(prompt: prompt, maxTokens: 1400, system: system) else { return nil }
        return parseLesson(from: raw)
    }

    private func updateLearningArc(user: EcilyUser, recentSummary: String, userVM: UserViewModel) async {
        let primaryGoal = user.goals.first?.rawValue ?? "building financial literacy"
        let worldNames = user.worldProgress.keys.joined(separator: ", ")

        let arcSystem = "One sentence for a home screen. Blunt, second person, present tense. Specific dollar or action. No praise, no filler, no generic motivation. Plain text only."

        let prompt = """
        Lesson \(user.completedLessons.count) done. Goal: \(primaryGoal). Worlds: \(worldNames.isEmpty ? "just starting" : worldNames).
        Learned: \(recentSummary)

        One sentence, max 18 words — what they can do with their money right now because of this lesson. Start with "You" or a number.
        """

        guard !isRateLimited else { return }
        if let arc = try? await groqOneShot(prompt: prompt, maxTokens: 65, system: arcSystem) {
            incrementCallCount()
            await userVM.updateLearningArc(arc)
        }
    }

    // MARK: - Private: Groq API

    /// Routes through Firebase Cloud Function — Groq key never touches the binary.
    private func groqOneShot(prompt: String, maxTokens: Int, system: String? = nil) async throws -> String {
        guard let currentUser = Auth.auth().currentUser else {
            throw URLError(.userAuthenticationRequired)
        }
        let idToken = try await currentUser.getIDToken()

        var messages: [[String: String]] = []
        if let system { messages.append(["role": "system", "content": system]) }
        messages.append(["role": "user", "content": prompt])

        let payload: [String: Any] = [
            "data": [
                "messages":    messages,
                "maxTokens":   maxTokens,
                "temperature": 0.7
            ]
        ]

        guard let url = URL(string: AppConstants.groqFunctionURL) else { throw URLError(.badURL) }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(idToken)", forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 25
        req.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, response) = try await URLSession.shared.data(for: req)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }

        struct FunctionResponse: Decodable {
            struct Result: Decodable { let content: String }
            let result: Result
        }
        let decoded = try JSONDecoder().decode(FunctionResponse.self, from: data)
        return decoded.result.content.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Private: JSON Parsing

    private func parseLesson(from raw: String) -> PersonalizedLessonContent? {
        // Strip markdown code fences if present
        var cleaned = raw
        if cleaned.hasPrefix("```") {
            cleaned = cleaned
                .replacingOccurrences(of: "```json", with: "")
                .replacingOccurrences(of: "```", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }

        guard let data = cleaned.data(using: .utf8),
              let obj = try? JSONDecoder().decode(LessonJSON.self, from: data) else {
            return nil
        }

        return PersonalizedLessonContent(
            hookFact: obj.hookFact,
            conceptBody: obj.conceptBody,
            exampleBody: obj.exampleBody,
            reflectionQuestion: obj.reflectionQuestion,
            reflectionOptions: obj.reflectionOptions,
            reflectionCorrectIndex: max(0, min(obj.reflectionCorrectIndex, obj.reflectionOptions.count - 1)),
            reflectionReaction: obj.reflectionReaction,
            keyTakeaway: obj.keyTakeaway,
            lessonSummary: obj.lessonSummary,
            quizQuestions: obj.quizQuestions.map {
                AIQuizQuestion(question: $0.question, options: $0.options,
                               correctIndex: $0.correctIndex, explanation: $0.explanation)
            }
        )
    }

    // MARK: - Private: Firestore Cache

    private func readLessonCache(uid: String, lessonID: String, style: ExplanationStyle) async -> PersonalizedLessonContent? {
        let docID = "lesson_\(lessonID)_\(style.rawValue)"
        let ref = db.collection("users").document(uid)
            .collection("personalization_cache").document(docID)
        guard let doc = try? await ref.getDocument(),
              let content = try? doc.data(as: PersonalizedLessonContent.self) else { return nil }
        // Reject stale TTL or old prompt version
        guard Date().timeIntervalSince(content.cachedAt) < cacheTTL else { return nil }
        guard content.promptVersion >= PersonalizedLessonContent.currentPromptVersion else { return nil }
        return content
    }

    private func writeLessonCache(uid: String, lessonID: String, style: ExplanationStyle, content: PersonalizedLessonContent) async {
        let docID = "lesson_\(lessonID)_\(style.rawValue)"
        let ref = db.collection("users").document(uid)
            .collection("personalization_cache").document(docID)
        try? ref.setData(from: content)
    }

    private func readWorldCache(uid: String, worldID: String) async -> String? {
        let ref = db.collection("users").document(uid)
            .collection("personalization_cache").document("world_\(worldID)")
        guard let doc = try? await ref.getDocument(),
              let data = doc.data(),
              let intro = data["intro"] as? String,
              let cachedAt = (data["cachedAt"] as? Timestamp)?.dateValue() else { return nil }
        guard Date().timeIntervalSince(cachedAt) < cacheTTL else { return nil }
        return intro
    }

    private func writeWorldCache(uid: String, worldID: String, intro: String) async {
        let ref = db.collection("users").document(uid)
            .collection("personalization_cache").document("world_\(worldID)")
        try? await ref.setData(["intro": intro, "cachedAt": FieldValue.serverTimestamp()])
    }
}

// MARK: - Private JSON Decodable Shim

private struct LessonJSON: Decodable {
    let hookFact: String
    let conceptBody: String
    let exampleBody: String
    let reflectionQuestion: String
    let reflectionOptions: [String]
    let reflectionCorrectIndex: Int
    let reflectionReaction: String
    let keyTakeaway: String
    let lessonSummary: String
    let quizQuestions: [QuizJSON]

    struct QuizJSON: Decodable {
        let question: String
        let options: [String]
        let correctIndex: Int
        let explanation: String
    }
}
