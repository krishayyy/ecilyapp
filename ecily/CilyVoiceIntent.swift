//
//  CilyVoiceIntent.swift
//  ecily
//
//  Hands-free voice access to Cily, the money coach.
//
//  WHAT THIS UNLOCKS
//  • "Hey Siri, ask Ecily…"  → Siri asks what you want, you speak, Cily answers OUT LOUD.
//  • Action Button (iPhone 15 Pro+) → map to the "Ask Cily" shortcut for a one-press coach.
//  • Back Tap / Lock Screen / Spotlight → same shortcut, no setup beyond mapping.
//
//  The physical power/side button cannot be intercepted by any third-party app
//  (Apple reserves it for Siri / Emergency SOS / power-off), so this routes the
//  SAME Siri surface to Cily instead, which is as close as iOS allows.
//
//  HOW IT WORKS WITHOUT OPENING THE APP
//  `openAppWhenRun = false` means Siri runs this in a background launch of Ecily.
//  EcilyApp.init() still runs on that launch, so FirebaseApp.configure() has fired
//  and Firebase Auth has restored the signed-in user from the keychain, which is
//  all CilyVoice.ask needs to authenticate the proxy call. No UI is rendered.
//

import Foundation
import AppIntents
import FirebaseAuth

// MARK: - Cached Profile Slice (for personalized voice answers)

/// A tiny, privacy-safe snapshot of the signed-in user, mirrored to
/// `UserDefaults.standard` so the hands-free intent can personalize answers on a
/// background (Siri-triggered) launch, when the full Firestore profile isn't loaded.
///
/// Privacy: stores only what already leaves the device for coaching, first name,
/// state, age BAND (never the exact age), goals, money situation, explanation style.
/// No email, no exact age. Written by `UserViewModel.user.didSet`; cleared on sign-out.
struct CilyVoiceProfile: Codable {
    var firstName: String
    var stateName: String
    var stateAbbr: String
    var ageBand: String          // e.g. "15-16"
    var moneySituation: String   // friendly phrasing, e.g. "has a part-time job"
    var explanationStyle: String // "Simple" / "Normal" / "Deep"
    var goals: [String]          // e.g. ["Build savings", "Start investing"]

    private static let key = "cily_voice_profile_v1"

    /// Mirror (or clear) the slice whenever the app's current user changes.
    static func update(from user: EcilyUser?) {
        guard let u = user else {
            UserDefaults.standard.removeObject(forKey: key)
            return
        }
        let situation: String
        switch u.moneySituation {
        case .noIncomeYet:    situation = "no income yet"
        case .allowanceGifts: situation = "gets an allowance or gifts"
        case .partTimeJob:    situation = "has a part-time job"
        case .fullTimeJob:    situation = "works full-time"
        }
        let profile = CilyVoiceProfile(
            firstName: u.name.split(separator: " ").first.map(String.init) ?? u.name,
            stateName: u.state.displayName,
            stateAbbr: u.state.abbreviation,
            ageBand: u.ageGroup.label,
            moneySituation: situation,
            explanationStyle: u.explanationStyle.rawValue,
            goals: u.goals.map(\.rawValue)
        )
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    static func load() -> CilyVoiceProfile? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(CilyVoiceProfile.self, from: data)
    }

    /// A compact system-prompt block telling Cily who she's talking to.
    /// Empty string when no profile is cached (e.g. brand-new install).
    var promptBlock: String {
        var lines = ["WHO YOU'RE TALKING TO (use naturally, never recite this back):"]
        if !firstName.isEmpty { lines.append("• Name: \(firstName), address them by first name.") }
        if !stateName.isEmpty {
            lines.append("• State: \(stateName) (\(stateAbbr)), use real \(stateName) numbers, never national averages, when money specifics come up.")
        }
        if !ageBand.isEmpty { lines.append("• Age band: \(ageBand) (never state an exact age).") }
        if !moneySituation.isEmpty { lines.append("• Income: \(moneySituation).") }
        if !goals.isEmpty { lines.append("• Goals: \(goals.joined(separator: ", ")), tie answers back to these when it fits.") }
        if !explanationStyle.isEmpty { lines.append("• Preferred explanation style: \(explanationStyle).") }
        return lines.joined(separator: "\n")
    }
}

// MARK: - Voice Service (self-contained, UI-free)

/// One-shot, UI-free path to Cily for use inside an App Intent.
///
/// Deliberately independent of `GroqService` (which is `@MainActor` and carries
/// chat-view state): an intent may run in a background launch with no view tree,
/// so this keeps to plain `async` work, Firebase Auth + one proxy call.
enum CilyVoice {

    enum Failure: LocalizedError {
        case notSignedIn
        case network
        case rateLimited
        case empty

        var errorDescription: String? {
            switch self {
            case .notSignedIn: return "Open Ecily and sign in first, then I can help you out loud."
            case .network:     return "I couldn't reach the network just now. Try again in a moment."
            case .rateLimited: return "We've talked a lot this hour. Give me a little bit and ask again."
            case .empty:       return "I didn't catch that. Mind asking again?"
            }
        }
    }

    /// Ask Cily one question and get back a short, speakable answer.
    /// Routes through the same server proxy as the in-app chat
    /// (`AppConstants.groqFunctionURL`), so the Groq key never ships in the binary
    /// and the server's safety preamble still applies.
    static func ask(_ question: String) async throws -> String {
        let trimmed = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw Failure.empty }

        // Firebase persists auth in the keychain, so currentUser is restored even
        // on a Siri-triggered background launch (after EcilyApp.init configured it).
        guard let currentUser = Auth.auth().currentUser else { throw Failure.notSignedIn }
        let idToken = try await currentUser.getIDToken()

        // Personalization slice cached from the last foreground session (if any),
        // so voice Cily knows the student's name, state, age band, and goals even
        // though the full Firestore profile isn't loaded on a background launch.
        let personalization = CilyVoiceProfile.load().map { "\n\n---\n\($0.promptBlock)" } ?? ""

        // Answers here are SPOKEN, not read, constrain hard for the ear.
        let systemPrompt = AppConstants.coachSystemPrompt + personalization + """


        ---
        VOICE MODE, this reply will be SPOKEN ALOUD by Siri, never shown on screen:
        • 2-3 sentences, about 45 spoken words max. Lead with the answer.
        • Plain conversational language. NO markdown, bullet points, headings, or emojis.
        • No links, URLs, or ticker symbols. Say numbers the way you'd say them aloud.
        • If it truly needs the full app (a chart, a lesson, a trade), say so in one line
          and invite them to open Ecily.
        """

        let data: [String: Any] = [
            "messages": [["role": "user", "content": trimmed]],
            "systemPrompt": systemPrompt,
            "maxTokens": 160,
            "temperature": 0.7
        ]
        let payload: [String: Any] = ["data": data]   // Firebase callable contract

        guard let endpoint = URL(string: AppConstants.groqFunctionURL) else {
            throw Failure.network
        }
        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(idToken)", forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 20
        req.httpBody = try JSONSerialization.data(withJSONObject: payload)

        guard let (respData, response) = try? await URLSession.shared.data(for: req) else {
            throw Failure.network
        }

        if let http = response as? HTTPURLResponse {
            if http.statusCode == 429 { throw Failure.rateLimited }
            guard (200...299).contains(http.statusCode) else { throw Failure.network }
        }

        struct FnResponse: Decodable {
            struct Result: Decodable { let content: String }
            let result: Result
        }

        guard let fn = try? JSONDecoder().decode(FnResponse.self, from: respData) else {
            throw Failure.network
        }
        let answer = fn.result.content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !answer.isEmpty else { throw Failure.empty }
        return answer
    }
}

// MARK: - App Intent

/// "Ask Cily", the hands-free voice intent.
///
/// Invoked by "Hey Siri, ask Ecily", the Action Button, Back Tap, or Spotlight.
/// Siri prompts for the question (free-form speech), sends it to Cily, and speaks
/// the reply back without opening the app.
struct AskCilyIntent: AppIntent {
    static var title: LocalizedStringResource = "Ask Cily"
    static var description = IntentDescription(
        "Ask Cily, your money coach, a question and hear the answer out loud.",
        categoryName: "Cily"
    )

    /// Hands-free: stay out of the app and answer by voice.
    static var openAppWhenRun: Bool = false

    @Parameter(
        title: "Question",
        requestValueDialog: "What do you want to ask Cily?"
    )
    var question: String

    static var parameterSummary: some ParameterSummary {
        Summary("Ask Cily \(\.$question)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        do {
            let answer = try await CilyVoice.ask(question)
            return .result(dialog: IntentDialog(stringLiteral: answer))
        } catch let failure as CilyVoice.Failure {
            // Speak a friendly recovery line rather than Siri's generic error.
            return .result(dialog: IntentDialog(stringLiteral: failure.errorDescription ?? "Something went wrong."))
        } catch {
            return .result(dialog: "I ran into a problem reaching your coach. Try again in a moment.")
        }
    }
}

// MARK: - App Shortcuts (auto-discovered, no setup)

/// Registers the spoken phrases and makes "Ask Cily" appear automatically in the
/// Shortcuts app, Spotlight, and the Action Button picker, no user setup needed.
///
/// Every phrase must contain `\(.applicationName)`; the app's name is "Ecily".
struct EcilyAppShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: AskCilyIntent(),
            phrases: [
                "Ask \(.applicationName)",
                "Ask Cily in \(.applicationName)",
                "Talk to Cily in \(.applicationName)",
                "Ask my money coach in \(.applicationName)"
            ],
            shortTitle: "Ask Cily",
            systemImageName: "bubble.left.and.bubble.right.fill"
        )
    }
}
