//
//  CilyIntelligence.swift
//  ecily
//
//  On-device intelligence layer for Cily, powered by Apple's Foundation Models
//  framework (iOS 26+, Apple-Intelligence-capable devices). This is purely
//  ADDITIVE: the cloud brain (GroqService) stays the universal default that
//  works on every phone. When a device is capable, two things become possible:
//
//    1. Fresh, on-device suggested questions (instant, free, private).
//    2. "Private Mode", the whole conversation answered on-device, so nothing
//       leaves the phone and it works offline.
//
//  Everything here is gated by `SystemLanguageModel.availability`. On older
//  phones (or iOS < 26) every method no-ops / returns nil and the caller falls
//  straight back to the cloud path. The framework import itself is wrapped in
//  `#if canImport` so the app still compiles against its iOS 17 deployment floor.
//

import Foundation
import SwiftUI
import Combine

#if canImport(FoundationModels)
import FoundationModels
#endif

// MARK: - Availability

/// Coarse, UI-facing status for on-device intelligence. Derived from
/// `SystemLanguageModel.availability` plus an OS-version floor.
enum OnDeviceStatus: Equatable {
    case ready                 // model is loaded and usable right now
    case appleIntelligenceOff  // capable device, user hasn't turned AI on
    case downloading           // model is still downloading / warming up
    case unsupportedDevice     // hardware can't run Apple Intelligence
    case unsupportedOS         // device is below iOS 26

    var isReady: Bool { self == .ready }

    /// Whether the Private-Mode control should even appear. We surface it for
    /// capable devices even when AI is toggled off, so we can nudge the user.
    var isCapable: Bool {
        switch self {
        case .ready, .appleIntelligenceOff, .downloading: return true
        case .unsupportedDevice, .unsupportedOS:          return false
        }
    }

    var headline: String {
        switch self {
        case .ready:              return "Private Mode is ready"
        case .appleIntelligenceOff: return "Turn on Apple Intelligence"
        case .downloading:        return "Getting things ready…"
        case .unsupportedDevice:  return "Not available on this iPhone"
        case .unsupportedOS:      return "Needs a newer iOS"
        }
    }

    var detail: String {
        switch self {
        case .ready:
            return "Cily answers right on your iPhone. Nothing is sent to a server, and it works offline."
        case .appleIntelligenceOff:
            return "Enable Apple Intelligence in Settings to let Cily answer privately on-device."
        case .downloading:
            return "Apple Intelligence is finishing its first-time setup. Try again in a little while."
        case .unsupportedDevice:
            return "On-device answers need an Apple-Intelligence-capable iPhone. Cily still has you covered through the cloud."
        case .unsupportedOS:
            return "On-device answers need iOS 26 or later. Cily still works great through the cloud."
        }
    }
}

// MARK: - CilyIntelligence

@MainActor
final class CilyIntelligence: ObservableObject {

    @Published private(set) var status: OnDeviceStatus = .unsupportedDevice

    /// Safety preface for the on-device path. The cloud path gets a
    /// non-overridable preamble from the proxy; on-device has no server in
    /// front of it, so we set guardrails here (the model also has its own).
    private static let safety = """
    You are Cily, a friendly money coach for a teenager learning personal finance. \
    Only discuss personal-finance education. Keep answers warm, concrete, and short. \
    Never give individualized investment, tax, or legal advice, teach the concept instead. \
    If a request is unsafe, harmful, or off-topic, gently steer back to money basics. \
    Do not use headings or bullet lists.
    """

    init() { refresh() }

    /// Recompute availability. Cheap, safe to call on appear.
    func refresh() {
        #if DEBUG
        // Simulators report Apple Intelligence as unavailable, so the on-device
        // UI never shows there. `-force-ondevice ready|off|none` lets the harness
        // screenshot the capsule/sheet. Generation still falls back to cloud
        // (no model in the sim), which is exactly the production safety path.
        switch DebugHarness.value(after: "-force-ondevice") {
        case "ready": status = .ready;             return
        case "off":   status = .appleIntelligenceOff; return
        case "none":  status = .unsupportedDevice; return
        default:      break
        }
        #endif
        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, *) {
            switch SystemLanguageModel.default.availability {
            case .available:
                status = .ready
            case .unavailable(let reason):
                switch reason {
                case .appleIntelligenceNotEnabled: status = .appleIntelligenceOff
                case .modelNotReady:               status = .downloading
                case .deviceNotEligible:           status = .unsupportedDevice
                @unknown default:                  status = .unsupportedDevice
                }
            }
            return
        }
        #endif
        status = .unsupportedOS
    }

    // MARK: On-device suggestions

    /// Four fresh, tailored opener questions generated on-device from the
    /// student's profile (`persona` is GroqService.buildSystemPrompt output).
    /// Returns nil when on-device isn't ready, the caller uses its static set.
    func freshSuggestions(persona: String) async -> [String]? {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, *), status.isReady {
            do {
                let session = LanguageModelSession(instructions: Self.safety + "\n\n" + persona)
                let prompt = """
                List exactly 4 short money questions THIS student is most likely to want to \
                ask next, based on what you know about them. Each under 8 words, phrased in \
                their voice. One per line. No numbering, no quotes, no extra text.
                """
                let raw = try await session.respond(to: prompt).content
                let cleaned = raw
                    .split(separator: "\n")
                    .map { Self.tidy(String($0)) }
                    .filter { !$0.isEmpty && $0.count <= 60 }
                var seen = Set<String>()
                let unique = cleaned.filter { seen.insert($0.lowercased()).inserted }
                let four = Array(unique.prefix(4))
                return four.count >= 3 ? four : nil
            } catch {
                return nil
            }
        }
        #endif
        return nil
    }

    // MARK: On-device answer (Private Mode)

    /// Full on-device answer for the ongoing chat. `recent` is GroqService's
    /// rolling history (role/content dicts); its last entry is the user's new
    /// question. Returns nil on any failure so the caller can fall back to cloud.
    func answer(persona: String, recent: [[String: String]]) async -> String? {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, *), status.isReady {
            do {
                let session = LanguageModelSession(instructions: Self.safety + "\n\n" + persona)
                var transcript = ""
                for turn in recent.suffix(8) {
                    let who = turn["role"] == "assistant" ? "Cily" : "Student"
                    let content = turn["content"] ?? ""
                    if !content.isEmpty { transcript += "\(who): \(content)\n" }
                }
                let prompt = transcript.isEmpty
                    ? "Answer warmly in 2-4 sentences."
                    : transcript + "\nReply as Cily in 2-4 sentences. No headings or bullet lists."
                let reply = try await session.respond(to: prompt).content
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                return reply.isEmpty ? nil : reply
            } catch {
                return nil
            }
        }
        #endif
        return nil
    }

    // MARK: Helpers

    /// Strips list markers, surrounding quotes and trailing punctuation noise
    /// from a model-emitted line.
    private static func tidy(_ s: String) -> String {
        var t = s.trimmingCharacters(in: .whitespaces)
        // leading "1.", "1)", "-", "•", "*"
        while let first = t.first, first.isNumber || ".)-•*".contains(first) {
            t.removeFirst()
            t = t.trimmingCharacters(in: .whitespaces)
        }
        t = t.trimmingCharacters(in: CharacterSet(charactersIn: "\"'“”"))
        return t.trimmingCharacters(in: .whitespaces)
    }
}

// MARK: - Private-Mode Sheet

/// Premium explainer + toggle for on-device Private Mode. Presented from the
/// Cily header capsule. Honest about the tradeoff (shorter answers, falls back
/// to cloud automatically) so it never feels like a downgrade trap.
struct CilyPrivacySheet: View {
    @Binding var enabled: Bool
    let status: OnDeviceStatus
    let accent: Color
    let isDark: Bool

    @Environment(\.dismiss) private var dismiss

    private var fg: Color { isDark ? .white : Color(hex: "#141414") }
    private var fgSoft: Color { fg.opacity(0.6) }
    private var card: Color { isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.035) }

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(fg.opacity(0.18))
                .frame(width: 38, height: 5)
                .padding(.top, 10)

            ScrollView {
                VStack(spacing: 22) {
                    // Glyph
                    ZStack {
                        Circle()
                            .fill(accent.opacity(isDark ? 0.16 : 0.12))
                            .frame(width: 78, height: 78)
                        Image(systemName: status.isReady ? "lock.fill" : "sparkles")
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundStyle(accent)
                    }
                    .padding(.top, 26)

                    VStack(spacing: 7) {
                        Text("Private Mode")
                            .font(EcilyDesign.Fonts.display(24, weight: .bold))
                            .foregroundColor(fg)
                        Text("Powered by Apple Intelligence")
                            .font(EcilyDesign.Fonts.body(13, weight: .medium))
                            .foregroundColor(accent)
                    }

                    Text(status.detail)
                        .font(EcilyDesign.Fonts.body(15))
                        .foregroundColor(fgSoft)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.horizontal, 8)

                    // Feature rows
                    VStack(spacing: 0) {
                        privacyRow("iphone", "On your iPhone", "Answers are generated on-device.")
                        divider
                        privacyRow("wifi.slash", "Works offline", "No connection needed for Cily to think.")
                        divider
                        privacyRow("hand.raised.fill", "Nothing leaves", "Your questions aren't sent to any server.")
                    }
                    .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(card))

                    if status.isCapable {
                        // The actual control, only meaningful on capable devices.
                        Toggle(isOn: $enabled) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Answer on-device")
                                    .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                                    .foregroundColor(fg)
                                Text(status.isReady
                                     ? "On-device answers are shorter. Off uses Cily's full cloud brain."
                                     : status.headline)
                                    .font(EcilyDesign.Fonts.body(12))
                                    .foregroundColor(fgSoft)
                            }
                        }
                        .tint(accent)
                        .disabled(!status.isReady)
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(card))
                    }

                    Button {
                        Haptics.tap()
                        dismiss()
                    } label: {
                        Text("Done")
                            .font(EcilyDesign.Fonts.body(16, weight: .bold))
                            .foregroundColor(isDark ? .black : .white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(Capsule().fill(accent))
                    }
                    .buttonStyle(PressableButtonStyle())
                    .padding(.top, 4)
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 28)
            }
        }
        .background((isDark ? EcilyDesign.Colors.void : Color(hex: "#F6F5F2")).ignoresSafeArea())
    }

    private var divider: some View {
        Rectangle().fill(fg.opacity(0.07)).frame(height: 1).padding(.leading, 56)
    }

    private func privacyRow(_ icon: String, _ title: String, _ sub: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                    .foregroundColor(fg)
                Text(sub)
                    .font(EcilyDesign.Fonts.body(12))
                    .foregroundColor(fgSoft)
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
    }
}
