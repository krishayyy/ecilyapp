//
//  GroqService.swift
//  ecily
//
//  Cily AI coach, personalized via state laws, JumpStart live standards,
//  explanation style, age group voice, and financial goals.
//

import Foundation
import SwiftUI
import Combine
import FirebaseAuth

struct ChatMessage: Identifiable {
    let id = UUID()
    let role: Role
    let content: String
    let timestamp = Date()

    enum Role { case user, assistant }

    var isUser: Bool { role == .user }
}

// MARK: - News Simplification

struct SimplifiedNews: Identifiable {
    let id: String
    let original: NewsArticle
    let simple: String   // teen-friendly headline
    let take: String     // one-sentence context
}

// MARK: - Groq Error

enum GroqError: LocalizedError {
    case cancelled
    case decodingFailed
    case emptyResponse
    case unauthenticated
    case rateLimited

    var errorDescription: String? {
        switch self {
        case .cancelled:       return "Request cancelled."
        case .decodingFailed:  return "Couldn't parse Cily's response."
        case .emptyResponse:   return "Cily returned an empty response."
        case .unauthenticated: return "Sign in to chat with Cily."
        case .rateLimited:     return "You've reached the hourly limit for Cily. Try again in a bit."
        }
    }
}

// MARK: - Groq Service

@MainActor
class GroqService: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var isTyping = false
    @Published var lastReply: String = ""

    /// On-device intelligence (Apple Foundation Models). Additive: the cloud
    /// path below stays the universal default. See CilyIntelligence.swift.
    let ai = CilyIntelligence()

    /// When true AND the device is capable, the ongoing chat is answered
    /// on-device (private, offline). Falls back to cloud automatically if the
    /// on-device model declines or fails. Never settable on incapable devices
    /// (the toggle that flips it is only shown when `ai.status.isCapable`).
    @Published var privateMode = false

    /// Set when the user opens Cily from inside a lesson. Cleared when chat closes.
    /// When set, the system prompt includes this context so Cily knows exactly
    /// what the student is working on and can answer in that frame.
    @Published var activeLessonContext: LessonContext? = nil

    struct LessonContext {
        let worldName: String
        let lessonTitle: String
        let currentSlideContent: String   // text of slide the student is looking at
    }

    private var history: [[String: String]] = []
    private var currentTask: Task<Void, Never>?

    // MARK: - Public API

    func send(_ text: String, user: EcilyUser?) {
        cancelRequest()
        currentTask = Task {
            await _send(text, user: user, overrideMessage: nil)
        }
    }

    /// Personalized first-launch greeting. Sends a hidden prompt that asks Cily
    /// to introduce herself using everything she knows about the user
    /// (age, state, goals, money situation, explanation style).
    /// The user-side message is suppressed, only Cily's reply appears.
    func greet(user: EcilyUser?) {
        guard messages.isEmpty else { return }   // don't double-greet
        cancelRequest()
        currentTask = Task {
            await _greet(user: user)
        }
    }

    private func _greet(user: EcilyUser?) async {
        // Hidden bootstrap message, not shown in chat UI. When the journey
        // digest has material (it's already in the system prompt), steer the
        // opener toward one specific callback instead of a generic intro.
        let hasJourney = !EcilyMemory.shared.coachDigest().isEmpty
            || CoachConversationLog.shared.lastTopic != nil
        let bootstrap: String
        if hasJourney {
            bootstrap = """
            Greet the user by name in 2-3 sentences. Open with ONE specific, natural \
            callback to the most recent item in WHAT YOU KNOW ABOUT THIS STUDENT'S \
            JOURNEY or LAST COACH CONVERSATIONS, a lesson they aced or wrestled with, \
            their streak, a paper trade, or what you two talked about last time. \
            Like a friend who noticed, not a report. End with one short, actionable \
            question that builds on that callback. Do NOT recite the whole journey. \
            Do NOT use bullet points or headings.
            """
        } else {
            bootstrap = """
            Greet the user by name and introduce yourself in 3-4 sentences.
            Mention something specific to their state (\(user?.state.displayName ?? "their state")), \
            their main goal, and what you can help them with first. End with one short, \
            actionable question that pulls them into a real conversation. \
            Do NOT use bullet points or headings.
            """
        }
        history.append(["role": "user", "content": bootstrap])
        isTyping = true
        defer { isTyping = false }
        do {
            let reply = try await callAPI(user: user, overrideMessage: bootstrap, reExplainOnly: false)
            messages.append(ChatMessage(role: .assistant, content: reply))
            lastReply = reply
            history.append(["role": "assistant", "content": reply])
        } catch {
            // Friendly offline fallback, template-based on the local digest,
            // so even offline greetings feel personal.
            messages.append(ChatMessage(role: .assistant, content: offlineGreeting(user: user)))
        }
    }

    /// Offline greeting built from local memory, no network required.
    /// Mirrors the proactive opener using the most recent recorded moment,
    /// then the last chat topic, then the original generic fallback.
    private func offlineGreeting(user: EcilyUser?) -> String {
        let name = user?.name.split(separator: " ").first.map(String.init) ?? "there"

        if let last = EcilyMemory.shared.lastMoment {
            switch last.tag {
            case .lessonAced:
                return "Hey \(name)! \(last.headline), nice work. Want to put it to use, or tackle something new?"
            case .lessonStruggled:
                return "Hey \(name)! That last lesson put up a fight, want to take another run at it together?"
            case .worldCompleted:
                return "Hey \(name)! \(last.headline), that's a big one. Ready for the next world, or got questions first?"
            case .streakHit:
                return "Hey \(name)! \(last.headline) and counting, what should we dig into today?"
            case .streakBroken:
                return "Hey \(name)! Streaks reset, skills don't. Want to jump back in with something quick?"
            case .tradeWin:
                return "Hey \(name)! \(last.headline), solid paper trade. Want to break down what worked?"
            case .tradeLoss:
                return "Hey \(name)! \(last.headline) on that paper trade, happens to every investor. Want to unpack it?"
            default:
                break
            }
        }
        if let topic = CoachConversationLog.shared.lastTopic {
            return "Hey \(name)! Last time we talked about \"\(topic.question)\", want to pick that back up, or start something new?"
        }
        let st = user?.state.displayName ?? "your state"
        return "Hey \(name)! I'm Cily, your money coach. I already know you're in \(st), so every tip I give you will use real \(st) numbers. Want to start with a quick budget, your first paycheck, or something you've been curious about?"
    }

    /// Re-explains the most recent lesson slide using the user's preferred style.
    func sendForReExplain(_ slideText: String, user: EcilyUser?) async -> String {
        let prompt = "Re-explain this to me in a completely different way using my preferred style: \"\(slideText)\""
        do {
            let reply = try await callAPI(user: user, overrideMessage: prompt, reExplainOnly: true)
            return reply
        } catch {
            return "Let me try a different angle, \(slideText.prefix(60))... Think of it like this: every dollar you don't spend is a dollar that can work for you instead."
        }
    }

    func cancelRequest() {
        currentTask?.cancel()
        currentTask = nil
        isTyping = false
    }

    func clearChat() {
        messages = []
        history = []
    }

    // MARK: - Age Band (privacy)

    /// Age-band phrasing for prompts sent to Groq. The exact age never leaves
    /// the device, only the three-tier band, matching the Privacy Policy
    /// disclosure ("age group, never your exact age"). Phrases are chosen so
    /// "A \(band) student" reads naturally and keeps coaching quality.
    private func ageBandDescriptor(_ group: AgeGroup) -> String {
        switch group {
        case .youngTeen: return "young high-school-age (13-14)"
        case .midTeen:   return "mid-high-school-age (15-16)"
        case .olderTeen: return "late-teen (17+)"
        }
    }

    // MARK: - Personalized Lesson Intro

    /// Returns a single sentence (≤15 words) connecting the lesson to the user's specific situation.
    /// Lightweight call (~150 tokens). Falls back silently if Groq is unavailable.
    func generateLessonIntro(lessonTitle: String, missionTitle: String, user: EcilyUser) async -> String? {
        let situationLabel: String
        switch user.moneySituation {
        case .noIncomeYet:    situationLabel = "no income yet"
        case .allowanceGifts: situationLabel = "gets an allowance or gifts"
        case .partTimeJob:    situationLabel = "has a part-time job"
        case .fullTimeJob:    situationLabel = "works full-time"
        }
        let goalsLabel = user.goals.isEmpty ? "building financial skills" : user.goals.prefix(2).map(\.rawValue).joined(separator: " and ")

        let prompt = """
        A \(ageBandDescriptor(user.ageGroup)) student who \(situationLabel) (focused on \(goalsLabel)) is about to do the "\(lessonTitle)" lesson.
        Write ONE sentence (max 15 words) that connects this lesson to their specific situation.
        Casual teen voice. No "Hey!" or emojis. No quotes around the sentence. Just the sentence.
        """

        do {
            let reply = try await callGroqFunction(
                messages: [["role": "user", "content": prompt]],
                systemPrompt: nil,
                maxTokens: 60,
                temperature: 0.70
            )
            let cleaned = reply.trimmingCharacters(in: .whitespacesAndNewlines)
            return cleaned.isEmpty ? nil : cleaned
        } catch {
            return nil
        }
    }

    // MARK: - Post-Lesson Coach Context

    /// Injects a lesson completion event into the coach's conversation history so
    /// the AI Coach naturally knows what the user just did when they open the coach tab.
    func notifyLessonComplete(lessonTitle: String, buildingName: String, won: Bool) {
        let outcome = won ? "made the right financial decision" : "got it wrong but learned why"
        let contextLine = "[The student just completed the \"\(lessonTitle)\" lesson at \(buildingName) and \(outcome).]"
        // Inject as a hidden system context message, not shown in chat UI
        history.append(["role": "user", "content": contextLine])
        history.append(["role": "assistant", "content": "Got it, I'll keep that in mind when you have questions."])
    }

    // MARK: - Personalized Course Generation

    /// Called once after onboarding. Returns (orderedWorldIDs, welcomeMessage).
    func generatePersonalizedPath(user: EcilyUser) async -> ([String], String) {
        let allWorldIDs = ["budget_city", "wall_street", "tax_town", "credit_city",
                           "first_job", "insurance_risk", "crypto_zone", "real_estate",
                           "adulting_basics", "money_mindset"]

        let prompt = """
        Rank these 10 worlds from most to least relevant for this student right now.

        Worlds (exact IDs): budget_city, wall_street, tax_town, credit_city, first_job, insurance_risk, crypto_zone, real_estate, adulting_basics, money_mindset

        Student: \(ageBandDescriptor(user.ageGroup)), in \(user.state.displayName), \(user.moneySituation.rawValue). Goals: \(user.goals.isEmpty ? "none" : user.goals.map(\.rawValue).joined(separator: ", ")).

        Also write one sentence (under 18 words) for their home screen, second person, specific to their situation, no praise, no filler. Start with "You" or a dollar amount.

        JSON only: {"order":["id1","id2","id3","id4","id5","id6","id7","id8","id9","id10"],"message":"..."}
        """

        guard let content = try? await callGroqFunction(
            messages: [["role": "user", "content": prompt]],
            systemPrompt: nil,
            maxTokens: 250,
            temperature: 0.3
        ) else {
            return (allWorldIDs, "You've got the right starting point, build from here.")
        }

        guard let jsonData = content.data(using: .utf8) else {
            return (allWorldIDs, "Your personalized finance journey is ready.")
        }

        struct PathResponse: Decodable {
            let order: [String]
            let message: String
        }
        guard let parsed = try? JSONDecoder().decode(PathResponse.self, from: jsonData) else {
            return (allWorldIDs, "You've got the right starting point, build from here.")
        }

        // Only keep valid IDs, append any missing ones at the end
        let validOrder = parsed.order.filter { allWorldIDs.contains($0) }
        let missing = allWorldIDs.filter { !validOrder.contains($0) }
        return (validOrder + missing, parsed.message)
    }

    // MARK: - Personalized Episode Content

    struct PersonalizedEpisodeContent: Codable {
        let opening: String      // "Marcus, you just moved to Austin."
        let stakes: String       // "Rent runs $1,100 here. You've got $800."
        let prompt: String       // "Due tomorrow. Your boy just texted, Jordans dropped."
        let correct: String      // "Smart. Tight but the roof's yours."
        let wrong: String        // "Austin eviction filings take 3 days. Yours just started."
        let cliffhanger: String  // "$150 in Austin. Grocery run is going to hurt."
    }

    @Published var episodeCache: [String: PersonalizedEpisodeContent] = [:]
    private var generatingEpisodes: Set<String> = []

    func isGenerating(_ episodeID: String) -> Bool { generatingEpisodes.contains(episodeID) }
    func content(for episodeID: String) -> PersonalizedEpisodeContent? { episodeCache[episodeID] }

    /// Pre-fetch current + next episode content in the background.
    /// Call on trail appear, player will never wait.
    func preFetchBudgetCity(store: BudgetStoryStore, user: EcilyUser?) async {
        let remaining = BudgetStory.episodes.filter { !store.completedEpisodes.contains($0.id) }
        let toFetch = Array(remaining.prefix(2))
        let cash = store.cash
        let savings = store.savings
        await withTaskGroup(of: Void.self) { group in
            for ep in toFetch where episodeCache[ep.id] == nil && !generatingEpisodes.contains(ep.id) {
                group.addTask { await self.generatePersonalizedEpisode(ep, user: user, cash: cash, savings: savings) }
            }
        }
    }

    /// Generate personalized content for a single episode and store in cache.
    func generatePersonalizedEpisode(_ episode: BudgetEpisode, user: EcilyUser?,
                                     cash: Double = 800, savings: Double = 0) async {
        guard !generatingEpisodes.contains(episode.id),
              episodeCache[episode.id] == nil else { return }

        generatingEpisodes.insert(episode.id)
        defer { generatingEpisodes.remove(episode.id) }

        let name      = user?.name.components(separatedBy: " ").first ?? "you"
        let state     = user?.state.displayName ?? "your state"
        let ageBand   = (user?.ageGroup ?? .midTeen).label   // "13-14"/"15-16"/"17+", never the exact age
        let style     = user?.explanationStyle.rawValue ?? "Normal"
        let situation = user?.moneySituation.rawValue ?? "learning"

        let systemPrompt = """
        You are Cily, a sharp financial coach for teens. Return ONLY valid JSON, no extra text, no markdown.
        Max 15 words per field. Use the teen's real name, state, and local cost context.
        Tone: direct, real, no fluff. Style: \(style.lowercased()). Make it feel like it's happening to them.
        """

        let userMessage = """
        {"name":"\(name)","state":"\(state)","ageBand":"\(ageBand)","situation":"\(situation)",\
        "cash":\(Int(cash)),"savings":\(Int(savings)),"episode":"\(episode.title)",\
        "lesson":"\(episode.lessonName)","chapter":\(episode.chapter)}
        Return JSON: {"opening":"...","stakes":"...","prompt":"...","correct":"...","wrong":"...","cliffhanger":"..."}
        """

        guard let raw = try? await callGroqFunction(
            messages: [["role": "user", "content": userMessage]],
            systemPrompt: systemPrompt,
            maxTokens: 220,
            temperature: 0.65
        ) else { return }

        // Strip markdown fences if model wraps anyway
        let cleaned = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = cleaned.data(using: .utf8),
              let parsed = try? JSONDecoder().decode(PersonalizedEpisodeContent.self, from: data)
        else { return }

        episodeCache[episode.id] = parsed
    }

    // MARK: - Internal Send

    private func _send(_ text: String, user: EcilyUser?, overrideMessage: String?) async {
        let userMsg = ChatMessage(role: .user, content: text)
        messages.append(userMsg)
        history.append(["role": "user", "content": text])
        isTyping = true
        defer { isTyping = false }

        do {
            if Task.isCancelled { throw GroqError.cancelled }
            // Private Mode: answer on-device when capable. `history` already ends
            // with this turn's user message. If the on-device model declines or
            // fails (returns nil), fall straight through to the cloud path so the
            // user always gets an answer.
            let reply: String
            if privateMode, overrideMessage == nil,
               let onDevice = await ai.answer(persona: buildSystemPrompt(user: user), recent: history) {
                reply = onDevice
            } else {
                reply = try await callAPI(user: user, overrideMessage: overrideMessage, reExplainOnly: false)
            }
            if Task.isCancelled { return }
            let botMsg = ChatMessage(role: .assistant, content: reply)
            messages.append(botMsg)
            lastReply = reply
            history.append(["role": "assistant", "content": reply])
            if history.count > 24 { history.removeFirst(2) }
            // Roll the continuity log so the next session can pick up the thread.
            CoachConversationLog.shared.recordExchange(question: text, reply: reply)
        } catch GroqError.cancelled {
            // silently cancel, user tapped stop
        } catch GroqError.rateLimited {
            messages.append(ChatMessage(role: .assistant,
                content: "You've hit the hourly limit for Cily, she needs a quick break! Try again in a bit."))
        } catch GroqError.unauthenticated {
            messages.append(ChatMessage(role: .assistant,
                content: "Sign in to chat with Cily!"))
        } catch {
            #if DEBUG
            print("[Groq] Send error: \(error)")
            #endif
            messages.append(ChatMessage(role: .assistant,
                content: "Having trouble connecting right now, try again in a sec!"))
        }
    }

    // MARK: - System Prompt Builder

    /// Builds the PERSONALIZATION layer of the system prompt only, style,
    /// age group, state laws, goals, lesson context. The safety layer is owned
    /// by the server: the proxy (cloudflare-worker/index.js, mirrored in
    /// functions/index.js) always prepends a non-overridable safety preamble
    /// ahead of this prompt, clamps it to 8,000 characters, and rejects the
    /// request (HTTP 400) if it contains role-override / jailbreak phrasing.
    /// Never add wording here that tries to redefine the assistant's role or
    /// relax safety rules, the server will refuse the call.
    func buildSystemPrompt(user: EcilyUser?) -> String {
        var prompt = AppConstants.coachSystemPrompt

        guard let u = user else { return prompt }

        // ── Explanation style ──────────────────────────────────────────────
        let styleBlock: String
        switch u.explanationStyle {
        case .simple:
            styleBlock = """
            EXPLANATION STYLE, SIMPLE:
            • Short sentences only (max 12 words)
            • Zero jargon. If you must use a term, define it immediately after.
            • Use everyday analogies: gaming, snacks, sports, social media, allowance.
            • Never use "compound interest" without saying "interest on top of interest."
            """
        case .normal:
            styleBlock = """
            EXPLANATION STYLE, NORMAL:
            • Balanced casual tone. Relatable teen examples.
            • Introduce terms naturally. One concept per message.
            """
        case .deep:
            styleBlock = """
            EXPLANATION STYLE, DEEP:
            • Full technical depth welcomed. Use real formulas and numbers.
            • Show the math. Explain WHY rules exist, not just what they are.
            • Reference actual government websites and regulatory bodies.
            • Treat the student as a smart adult who can handle complexity.
            """
        }

        // ── Age group voice ────────────────────────────────────────────────
        let ageBlock = """
        AGE CONTEXT, \(u.ageGroup.label):
        \(u.ageGroup.voiceTone)
        """

        // ── State-specific laws + PFL profile ─────────────────────────────
        let st = u.state
        let profile = st.pflProfile
        let taxLine = st.hasStateIncomeTax
            ? "State income tax: \(st.liveStateIncomeTaxRate)"
            : "NO state income tax, a major financial advantage for \(st.displayName) residents."

        let topFacts = profile.aiCoachFacts.prefix(3)
            .map { "• \($0)" }.joined(separator: "\n")

        let permitLine = profile.teenWorkPermitRequired
            ? "Work permit required until \(profile.minWorkAge < 18 ? "16" : "18")"
            : "No work permit required (federal FLSA age docs still apply)"

        let pflLine = profile.pflMandatory
            ? "\(st.displayName) mandates personal finance as a graduation requirement (\(profile.pflGrades))"
            : "PF education is embedded in economics, not a standalone mandate"

        let stateBlock = """
        STUDENT'S STATE, \(st.displayName) (\(st.abbreviation)):
        • Minimum wage: $\(String(format: "%.2f", st.liveMinimumWage))/hr
        • \(taxLine)
        • Sales tax: \(st.liveSalesTaxRate)
        • \(permitLine) | Min work age: \(profile.minWorkAge)
        • School-year work limit (under 16): \(Int(profile.weeklyHoursLimitSchoolYear)) hrs/week, \(Int(profile.schoolDayHoursLimit)) hrs/school day
        • PFL curriculum: \(pflLine)
        • Required topics in \(st.displayName): \(profile.requiredTopics.prefix(4).joined(separator: ", "))

        KEY STATE FACTS (use these when relevant):
        \(topFacts)

        These \(st.displayName) figures were verified as of \(StateDataRemote.shared.verifiedAsOf). When a student asks for current rates, present them as "as of \(StateDataRemote.shared.verifiedAsOf)" and suggest they confirm the latest numbers on \(st.displayName)'s official labor or revenue website (minimum wages and tax thresholds in many states adjust every year). Never invent figures that are not listed here, and never substitute national averages for \(st.displayName) data.
        """

        // ── Financial goals ────────────────────────────────────────────────
        let goalsBlock = u.goals.isEmpty ? "" : """
        STUDENT'S STATED GOALS: \(u.goals.map(\.rawValue).joined(separator: ", "))
        Connect your answers to these goals whenever it makes sense.
        """

        // ── Money situation ────────────────────────────────────────────────
        let situationBlock: String
        switch u.moneySituation {
        case .noIncomeYet:
            situationBlock = "INCOME: No income yet, focus on concepts, not paycheck mechanics."
        case .allowanceGifts:
            situationBlock = "INCOME: Allowance/gifts, use amounts in the $20-$200/month range for examples."
        case .partTimeJob:
            situationBlock = "INCOME: Part-time job, paycheck math, withholding, and first-job tips are highly relevant."
        case .fullTimeJob:
            situationBlock = "INCOME: Full-time job, treat them with full adult financial complexity."
        }

        // ── Live JumpStart standards ───────────────────────────────────────
        let liveStandards = JumpStartStandards.liveStandards(for: u)
        let standardsBlock: String
        if liveStandards.isEmpty {
            standardsBlock = ""
        } else {
            let top5 = liveStandards.prefix(5).map { "• \($0.id): \($0.competencyStatement)" }.joined(separator: "\n")
            standardsBlock = """
            ACTIVE CURRICULUM STANDARDS (Jump$tart aligned, weave these in naturally):
            \(top5)
            These are the financial literacy standards this student is currently working toward.
            Your coaching should reinforce them without being didactic.
            """
        }

        // ── Journey memory (EcilyMemory digest + chat continuity) ─────────
        // Budget: digest ≤ 600 chars, continuity ≤ 5 one-liners, instructions
        // ~340 chars, the whole section stays under ~1,100 chars so the full
        // prompt remains well inside the server's 8,000-char clamp.
        // Privacy: no PII beyond what this prompt already carries (first name,
        // state); all trades referenced are in-app paper trades.
        let journey = EcilyMemory.shared.coachDigest()
        let continuity = CoachConversationLog.shared.continuityDigest()
        let memoryBlock: String
        if journey.isEmpty && continuity.isEmpty {
            memoryBlock = ""
        } else {
            var block = "WHAT YOU KNOW ABOUT THIS STUDENT'S JOURNEY:\n"
            block += journey.isEmpty ? "(no recorded activity yet)" : journey
            if !continuity.isEmpty {
                block += "\n\nLAST COACH CONVERSATIONS (newest first):\n\(continuity)"
            }
            block += """
            \n
            Using this memory: reference their journey naturally when it's relevant, \
            never recite the list back. Connect new questions to lessons they've done. \
            Acknowledge struggles with encouragement, never condescension. Trades are \
            practice (paper) trades inside the app, not real money. Never claim to \
            remember anything beyond what's listed above.
            """
            memoryBlock = block
        }

        // ── Lesson context (set when chat is opened from within a lesson) ──
        let lessonBlock: String
        if let ctx = activeLessonContext {
            lessonBlock = """
            CURRENT LESSON CONTEXT, the student is right now in the middle of a lesson:
            • World: \(ctx.worldName)
            • Lesson: \(ctx.lessonTitle)
            • What's on their screen: \"\(ctx.currentSlideContent)\"

            Treat this as the conversational anchor. Reference the lesson directly when
            it helps. If they ask something off-topic, briefly answer but tie it back to
            what they're learning. Do not act like a generic chatbot, you are tutoring
            them through THIS specific moment.
            """
        } else {
            lessonBlock = ""
        }

        // ── Combine all blocks ─────────────────────────────────────────────
        prompt += "\n\n---\n"
        prompt += [styleBlock, ageBlock, stateBlock, situationBlock, goalsBlock, standardsBlock, memoryBlock, lessonBlock]
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")

        return prompt
    }

    // MARK: - API Call (via Firebase Cloud Function)

    private func callAPI(user: EcilyUser?, overrideMessage: String?, reExplainOnly: Bool) async throws -> String {
        let sysPrompt = buildSystemPrompt(user: user)

        var msgs: [[String: String]]
        if reExplainOnly, let override = overrideMessage {
            msgs = [["role": "user", "content": override]]
        } else {
            msgs = Array(history.suffix(12))
            if let override = overrideMessage {
                msgs.append(["role": "user", "content": override])
            }
        }

        return try await callGroqFunction(
            messages: msgs,
            systemPrompt: sysPrompt,
            maxTokens: 400,
            temperature: 0.75
        )
    }

    // MARK: - News Simplification (batch, one Groq call for all headlines)

    /// Translates news headlines into teen-friendly language via the Cloudflare Worker.
    /// Falls back to original titles if the user is not signed in or on any error.
    func simplifyNewsHeadlines(_ articles: [NewsArticle]) async -> [SimplifiedNews] {
        guard !articles.isEmpty else { return [] }

        let fallback = articles.map {
            SimplifiedNews(id: $0.id, original: $0, simple: $0.title, take: "Via \($0.publisher).")
        }

        guard let currentUser = Auth.auth().currentUser,
              let idToken = try? await currentUser.getIDToken() else { return fallback }

        let numbered = articles.enumerated()
            .map { "\($0.offset + 1). \($0.element.title)" }
            .joined(separator: "\n")

        let prompt = """
        Translate these financial news headlines into plain language for teens (ages 13-19). No jargon, no ticker symbols, no unexplained numbers.

        For each headline respond with:
        - "simple": max 12 words, plain English summary of what happened
        - "take": max 18 words, one sentence on why a teen might care

        Headlines:
        \(numbered)

        Reply ONLY with a JSON array in the same order, no markdown:
        [{"simple":"...","take":"..."},...]
        """

        let payload: [String: Any] = ["data": [
            "messages": [["role": "user", "content": prompt]] as [[String: String]],
            "maxTokens": 700,
            "temperature": 0.35
        ] as [String: Any]]

        guard let endpoint = URL(string: AppConstants.groqFunctionURL) else { return fallback }
        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(idToken)", forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 25
        req.httpBody = try? JSONSerialization.data(withJSONObject: payload)

        guard let (data, _) = try? await URLSession.shared.data(for: req) else { return fallback }

        struct FnResponse: Decodable {
            struct R: Decodable { let content: String }
            let result: R
        }
        struct ParsedItem: Decodable { let simple: String; let take: String }

        guard let fn  = try? JSONDecoder().decode(FnResponse.self, from: data),
              let raw = fn.result.content.data(using: .utf8),
              let parsed = try? JSONDecoder().decode([ParsedItem].self, from: raw)
        else { return fallback }

        return zip(articles, parsed).map { a, p in
            SimplifiedNews(id: a.id, original: a, simple: p.simple, take: p.take)
        }
    }

    /// Routes through the server proxy (AppConstants.groqFunctionURL), the
    /// Groq key never touches the client binary. Contract: `systemPrompt` is
    /// optional personalization only; the server prepends its own safety
    /// preamble first, caps messages (last 30, 4,000 chars each), clamps
    /// maxTokens/temperature, and rejects prompts that attempt to redefine
    /// the assistant's role.
    private func callGroqFunction(
        messages: [[String: String]],
        systemPrompt: String?,
        maxTokens: Int = 280,
        temperature: Double = 0.75
    ) async throws -> String {
        // Firebase Auth ID token, proves the user is signed in; function rejects without it
        guard let currentUser = Auth.auth().currentUser else { throw GroqError.unauthenticated }
        let idToken = try await currentUser.getIDToken()

        var data: [String: Any] = [
            "messages":    messages,
            "maxTokens":   maxTokens,
            "temperature": temperature
        ]
        if let sp = systemPrompt, !sp.isEmpty { data["systemPrompt"] = sp }

        // Firebase callable protocol: POST body = {"data": {...}}
        let payload: [String: Any] = ["data": data]

        guard let endpoint = URL(string: AppConstants.groqFunctionURL) else {
            throw GroqError.decodingFailed
        }
        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(idToken)", forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 30
        req.httpBody = try JSONSerialization.data(withJSONObject: payload)

        if Task.isCancelled { throw GroqError.cancelled }

        let (responseData, response) = try await URLSession.shared.data(for: req)

        if Task.isCancelled { throw GroqError.cancelled }

        if let http = response as? HTTPURLResponse {
            if http.statusCode == 429 { throw GroqError.rateLimited }
            if !(200...299).contains(http.statusCode) {
                #if DEBUG
                print("[Groq] HTTP \(http.statusCode): \(String(data: responseData, encoding: .utf8) ?? "")")
                #endif
                throw GroqError.decodingFailed
            }
        }

        // Firebase callable response: {"result": {"content": "..."}}
        struct FunctionResponse: Decodable {
            struct Result: Decodable { let content: String }
            let result: Result
        }

        guard let r = try? JSONDecoder().decode(FunctionResponse.self, from: responseData),
              !r.result.content.isEmpty else {
            #if DEBUG
            print("[Groq] Decode failed. Raw: \(String(data: responseData, encoding: .utf8) ?? "")")
            #endif
            throw GroqError.decodingFailed
        }

        return r.result.content
    }
}
