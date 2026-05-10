//
//  GroqService.swift
//  ecily
//
//  Cily AI coach — personalized via state laws, JumpStart live standards,
//  explanation style, age group voice, and financial goals.
//

import Foundation
import SwiftUI
import Combine

struct ChatMessage: Identifiable {
    let id = UUID()
    let role: Role
    let content: String
    let timestamp = Date()

    enum Role { case user, assistant }

    var isUser: Bool { role == .user }
}

// MARK: - Groq Error

enum GroqError: LocalizedError {
    case cancelled
    case decodingFailed
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .cancelled:       return "Request cancelled."
        case .decodingFailed:  return "Couldn't parse Cily's response."
        case .emptyResponse:   return "Cily returned an empty response."
        }
    }
}

// MARK: - Groq Service

@MainActor
class GroqService: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var isTyping = false
    @Published var lastReply: String = ""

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
    /// The user-side message is suppressed — only Cily's reply appears.
    func greet(user: EcilyUser?) {
        guard messages.isEmpty else { return }   // don't double-greet
        cancelRequest()
        currentTask = Task {
            await _greet(user: user)
        }
    }

    private func _greet(user: EcilyUser?) async {
        // Hidden bootstrap message — not shown in chat UI.
        let bootstrap = """
        Greet the user by name and introduce yourself in 3-4 sentences.
        Mention something specific to their state (\(user?.state.displayName ?? "their state")), \
        their main goal, and what you can help them with first. End with one short, \
        actionable question that pulls them into a real conversation. \
        Do NOT use bullet points or headings.
        """
        history.append(["role": "user", "content": bootstrap])
        isTyping = true
        defer { isTyping = false }
        do {
            let reply = try await callAPI(user: user, overrideMessage: bootstrap, reExplainOnly: false)
            messages.append(ChatMessage(role: .assistant, content: reply))
            lastReply = reply
            history.append(["role": "assistant", "content": reply])
        } catch {
            // Friendly offline fallback
            let name = user?.name.split(separator: " ").first.map(String.init) ?? "there"
            let st = user?.state.displayName ?? "your state"
            messages.append(ChatMessage(role: .assistant,
                content: "Hey \(name)! I'm Cily — your money coach. I already know you're in \(st), so every tip I give you will use real \(st) numbers. Want to start with a quick budget, your first paycheck, or something you've been curious about?"))
        }
    }

    /// Re-explains the most recent lesson slide using the user's preferred style.
    func sendForReExplain(_ slideText: String, user: EcilyUser?) async -> String {
        let prompt = "Re-explain this to me in a completely different way using my preferred style: \"\(slideText)\""
        do {
            let reply = try await callAPI(user: user, overrideMessage: prompt, reExplainOnly: true)
            return reply
        } catch {
            return "Let me try a different angle — \(slideText.prefix(60))... Think of it like this: every dollar you don't spend is a dollar that can work for you instead."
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

    // MARK: - Personalized Course Generation

    /// Called once after onboarding. Returns (orderedWorldIDs, welcomeMessage).
    func generatePersonalizedPath(user: EcilyUser) async -> ([String], String) {
        let allWorldIDs = ["budget_city", "wall_street", "tax_town", "credit_city",
                           "first_job", "crypto_zone", "real_estate", "money_mindset"]

        let prompt = """
        You are a financial education AI. Based on this student's profile, rank the 8 learning worlds from MOST to LEAST relevant for them right now.

        Worlds (use these exact IDs only):
        budget_city, wall_street, tax_town, credit_city, first_job, crypto_zone, real_estate, money_mindset

        Student profile:
        - Name: \(user.name.split(separator: " ").first.map(String.init) ?? "there")
        - Age: \(user.age), State: \(user.state.displayName)
        - Money situation: \(user.moneySituation.rawValue)
        - Goals: \(user.goals.isEmpty ? "none specified" : user.goals.map(\.rawValue).joined(separator: ", "))
        - Learning style: \(user.explanationStyle.rawValue)
        - Role: \(user.role.rawValue)

        Respond with ONLY valid JSON, no markdown, no explanation:
        {"order":["id1","id2","id3","id4","id5","id6","id7","id8"],"message":"One warm encouraging sentence (under 20 words) about their personalized path."}
        """

        var req = URLRequest(url: URL(string: AppConstants.groqAPIURL)!)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(AppConstants.groqAPIKey)", forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 15

        let body: [String: Any] = [
            "model": AppConstants.groqModel,
            "messages": [
                ["role": "user", "content": prompt]
            ],
            "max_tokens": 180,
            "temperature": 0.4
        ]

        guard let httpBody = try? JSONSerialization.data(withJSONObject: body) else {
            return (allWorldIDs, "Your personalized finance journey is ready.")
        }
        req.httpBody = httpBody

        guard let (data, _) = try? await URLSession.shared.data(for: req),
              let raw = String(data: data, encoding: .utf8) else {
            return (allWorldIDs, "Your personalized finance journey is ready.")
        }

        // Extract the JSON content from the Groq response envelope
        struct Resp: Decodable {
            struct Choice: Decodable {
                struct Msg: Decodable { let content: String }
                let message: Msg
            }
            let choices: [Choice]
        }
        guard let envelope = try? JSONDecoder().decode(Resp.self, from: data),
              let content = envelope.choices.first?.message.content,
              let jsonData = content.data(using: .utf8) else {
            return (allWorldIDs, "Your personalized finance journey is ready.")
        }

        struct PathResponse: Decodable {
            let order: [String]
            let message: String
        }
        guard let parsed = try? JSONDecoder().decode(PathResponse.self, from: jsonData) else {
            return (allWorldIDs, "Your personalized finance journey is ready.")
        }

        // Only keep valid IDs, append any missing ones at the end
        let validOrder = parsed.order.filter { allWorldIDs.contains($0) }
        let missing = allWorldIDs.filter { !validOrder.contains($0) }
        return (validOrder + missing, parsed.message)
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
            let reply = try await callAPI(user: user, overrideMessage: overrideMessage, reExplainOnly: false)
            if Task.isCancelled { return }
            let botMsg = ChatMessage(role: .assistant, content: reply)
            messages.append(botMsg)
            lastReply = reply
            history.append(["role": "assistant", "content": reply])
            if history.count > 24 { history.removeFirst(2) }
        } catch GroqError.cancelled {
            // silently cancel — user tapped stop
        } catch {
            messages.append(ChatMessage(role: .assistant,
                content: "Having trouble connecting right now — try again in a sec!"))
        }
    }

    // MARK: - System Prompt Builder

    func buildSystemPrompt(user: EcilyUser?) -> String {
        var prompt = AppConstants.coachSystemPrompt

        guard let u = user else { return prompt }

        // ── Explanation style ──────────────────────────────────────────────
        let styleBlock: String
        switch u.explanationStyle {
        case .simple:
            styleBlock = """
            EXPLANATION STYLE — SIMPLE:
            • Short sentences only (max 12 words)
            • Zero jargon. If you must use a term, define it immediately after.
            • Use everyday analogies: gaming, snacks, sports, social media, allowance.
            • Never use "compound interest" without saying "interest on top of interest."
            """
        case .normal:
            styleBlock = """
            EXPLANATION STYLE — NORMAL:
            • Balanced casual tone. Relatable teen examples.
            • Introduce terms naturally. One concept per message.
            """
        case .deep:
            styleBlock = """
            EXPLANATION STYLE — DEEP:
            • Full technical depth welcomed. Use real formulas and numbers.
            • Show the math. Explain WHY rules exist, not just what they are.
            • Reference actual government websites and regulatory bodies.
            • Treat the student as a smart adult who can handle complexity.
            """
        }

        // ── Age group voice ────────────────────────────────────────────────
        let ageBlock = """
        AGE CONTEXT — \(u.ageGroup.label):
        \(u.ageGroup.voiceTone)
        """

        // ── State-specific laws + PFL profile ─────────────────────────────
        let st = u.state
        let profile = st.pflProfile
        let taxLine = st.hasStateIncomeTax
            ? "State income tax: \(st.stateIncomeTaxRate)"
            : "NO state income tax — a major financial advantage for \(st.displayName) residents."

        let topFacts = profile.aiCoachFacts.prefix(3)
            .map { "• \($0)" }.joined(separator: "\n")

        let permitLine = profile.teenWorkPermitRequired
            ? "Work permit required until \(profile.minWorkAge < 18 ? "16" : "18")"
            : "No work permit required (federal FLSA age docs still apply)"

        let pflLine = profile.pflMandatory
            ? "\(st.displayName) mandates personal finance as a graduation requirement (\(profile.pflGrades))"
            : "PF education is embedded in economics — not a standalone mandate"

        let stateBlock = """
        STUDENT'S STATE — \(st.displayName) (\(st.abbreviation)):
        • Minimum wage: $\(String(format: "%.2f", st.minimumWage))/hr
        • \(taxLine)
        • Sales tax: \(st.salesTaxRate)
        • \(permitLine) | Min work age: \(profile.minWorkAge)
        • School-year work limit (under 16): \(Int(profile.weeklyHoursLimitSchoolYear)) hrs/week, \(Int(profile.schoolDayHoursLimit)) hrs/school day
        • PFL curriculum: \(pflLine)
        • Required topics in \(st.displayName): \(profile.requiredTopics.prefix(4).joined(separator: ", "))

        KEY STATE FACTS (use these when relevant):
        \(topFacts)

        CRITICAL: Always use exact \(st.displayName) figures. Never substitute national averages.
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
            situationBlock = "INCOME: No income yet — focus on concepts, not paycheck mechanics."
        case .allowanceGifts:
            situationBlock = "INCOME: Allowance/gifts — use amounts in the $20-$200/month range for examples."
        case .partTimeJob:
            situationBlock = "INCOME: Part-time job — paycheck math, withholding, and first-job tips are highly relevant."
        case .fullTimeJob:
            situationBlock = "INCOME: Full-time job — treat them with full adult financial complexity."
        }

        // ── Live JumpStart standards ───────────────────────────────────────
        let liveStandards = JumpStartStandards.liveStandards(for: u)
        let standardsBlock: String
        if liveStandards.isEmpty {
            standardsBlock = ""
        } else {
            let top5 = liveStandards.prefix(5).map { "• \($0.id): \($0.competencyStatement)" }.joined(separator: "\n")
            standardsBlock = """
            ACTIVE CURRICULUM STANDARDS (Jump$tart aligned — weave these in naturally):
            \(top5)
            These are the financial literacy standards this student is currently working toward.
            Your coaching should reinforce them without being didactic.
            """
        }

        // ── Combine all blocks ─────────────────────────────────────────────
        prompt += "\n\n---\n"
        prompt += [styleBlock, ageBlock, stateBlock, situationBlock, goalsBlock, standardsBlock]
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")

        return prompt
    }

    // MARK: - API Call

    private func callAPI(user: EcilyUser?, overrideMessage: String?, reExplainOnly: Bool) async throws -> String {
        var req = URLRequest(url: URL(string: AppConstants.groqAPIURL)!)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(AppConstants.groqAPIKey)", forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 20

        let sysPrompt = buildSystemPrompt(user: user)

        var msgs: [[String: String]] = [["role": "system", "content": sysPrompt]]

        if reExplainOnly, let override = overrideMessage {
            // Single-turn re-explain — no history pollution
            msgs.append(["role": "user", "content": override])
        } else {
            msgs.append(contentsOf: history.suffix(12))
            if let override = overrideMessage {
                msgs.append(["role": "user", "content": override])
            }
        }

        let body: [String: Any] = [
            "model": AppConstants.groqModel,
            "messages": msgs,
            "max_tokens": reExplainOnly ? 320 : 280,
            "temperature": 0.75
        ]
        req.httpBody = try JSONSerialization.data(withJSONObject: body)

        if Task.isCancelled { throw GroqError.cancelled }

        let (data, _) = try await URLSession.shared.data(for: req)

        if Task.isCancelled { throw GroqError.cancelled }

        struct Resp: Decodable {
            struct Choice: Decodable {
                struct Msg: Decodable { let content: String }
                let message: Msg
            }
            let choices: [Choice]
        }

        guard let r = try? JSONDecoder().decode(Resp.self, from: data) else {
            throw GroqError.decodingFailed
        }
        guard let content = r.choices.first?.message.content else {
            throw GroqError.emptyResponse
        }
        return content
    }
}
