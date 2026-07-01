//
//  LessonCilyChat.swift
//  ecily
//
//  Ask-Cily floating button + lesson-context Cily chat sheet.
//  Extracted from LessonView.swift (pure relocation, no behavior change).
//

import SwiftUI

// MARK: - Ask Cily Floating Button (in-lesson)

/// Pulsing floating Cily button. Lives in the bottom-right corner during a lesson
/// so students can get unstuck without leaving the lesson context.
struct AskCilyFloatingButton: View {
    let accent: Color
    let onTap: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse: Bool = false

    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.25))
                    .frame(width: 56, height: 56)
                    .scaleEffect(pulse ? 1.18 : 1.0)
                    .opacity(pulse ? 0 : 0.6)
                Circle()
                    .fill(accent)
                    .frame(width: 52, height: 52)
                    .shadow(color: accent.opacity(0.4), radius: 12, y: 4)
                VStack(spacing: 0) {
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                        .font(EcilyDesign.Fonts.sans(18, weight: .bold))
                        .foregroundColor(.white)
                }
            }
        }
        .buttonStyle(.plain)
        .onAppear {
            // Reduce motion: keep the halo as a static ring, no ping loop
            guard !reduceMotion else { return }
            withAnimation(.easeOut(duration: 1.6).repeatForever(autoreverses: false)) {
                pulse = true
            }
        }
        .accessibilityLabel("Ask Cily")
    }
}

// MARK: - Lesson-Context Cily Chat Sheet

/// Modal chat with Cily that knows exactly what slide/lesson the student is on.
/// Sets `groq.activeLessonContext` so the system prompt is enriched with lesson info.
struct LessonCilyChatSheet: View {
    let worldName: String
    let lessonTitle: String
    let currentSlideText: String

    @EnvironmentObject private var userVM: UserViewModel
    @StateObject private var groq = GroqService()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    @State private var input: String = ""
    @FocusState private var inputFocused: Bool

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Context bar, shows what Cily knows you're working on
                    HStack(spacing: 8) {
                        Image(systemName: "book.fill")
                            .font(EcilyDesign.Fonts.sans(11, weight: .bold))
                            .foregroundColor(EcilyDesign.Colors.gold)
                        Text("\(worldName) · \(lessonTitle)")
                            .font(EcilyDesign.Fonts.body(12, weight: .semibold))
                            .foregroundColor(isDark ? .white.opacity(0.7) : Color(hex: "#1A1A1A").opacity(0.65))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(EcilyDesign.Colors.gold.opacity(isDark ? 0.08 : 0.10))

                    // Messages
                    ScrollViewReader { proxy in
                        ScrollView {
                            VStack(alignment: .leading, spacing: 10) {
                                if groq.messages.isEmpty {
                                    emptyState
                                }
                                ForEach(groq.messages) { msg in
                                    chatBubble(msg)
                                        .id(msg.id)
                                }
                                if groq.isTyping {
                                    HStack(spacing: 6) {
                                        ProgressView().controlSize(.mini)
                                        Text("Cily is thinking…")
                                            .font(EcilyDesign.Fonts.body(12))
                                            .foregroundColor(.secondary)
                                    }
                                    .padding(.leading, 16)
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 16)
                        }
                        .onChange(of: groq.messages.count) { _, _ in
                            if let last = groq.messages.last {
                                withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                            }
                        }
                    }

                    // Composer
                    composer
                }
            }
            .navigationTitle("Ask Cily")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .onAppear {
            groq.activeLessonContext = GroqService.LessonContext(
                worldName: worldName,
                lessonTitle: lessonTitle,
                currentSlideContent: currentSlideText
            )
        }
        .onDisappear {
            groq.activeLessonContext = nil
            groq.cancelRequest()
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("I see what you're on. Ask me anything about it, I'll keep the answer focused on this lesson.")
                .font(EcilyDesign.Fonts.body(14))
                .foregroundColor(isDark ? .white.opacity(0.65) : Color(hex: "#1A1A1A").opacity(0.55))
                .padding(.vertical, 8)

            ForEach(suggestedPrompts, id: \.self) { prompt in
                Button {
                    send(prompt)
                } label: {
                    HStack {
                        Text(prompt)
                            .font(EcilyDesign.Fonts.body(13, weight: .semibold))
                            .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                            .multilineTextAlignment(.leading)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(EcilyDesign.Fonts.sans(11, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04))
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var suggestedPrompts: [String] {
        let text = currentSlideText.lowercased()
        if text.contains("quiz") || text.contains("question:") {
            return [
                "Give me a hint without spoiling it",
                "Why would someone pick the wrong answer?",
                "Walk me through the reasoning"
            ]
        } else if text.contains("example") || text.contains("you earn") || text.contains("you work") {
            return [
                "Show me with different numbers",
                "What if my situation is different?",
                "What's the fastest way to apply this?"
            ]
        } else if text.contains("myth") {
            return [
                "Why do people believe this?",
                "How common is this mistake?",
                "What should I do instead?"
            ]
        } else if text.contains("takeaway") || text.contains("remember") {
            return [
                "How do I actually use this today?",
                "What's the most common mistake here?",
                "Connect this to my goal"
            ]
        } else {
            return [
                "Break this down further",
                "Give me a concrete example",
                "How does this affect my situation?"
            ]
        }
    }

    private func chatBubble(_ msg: ChatMessage) -> some View {
        HStack {
            if msg.isUser { Spacer(minLength: 40) }
            Text(msg.content)
                .font(EcilyDesign.Fonts.body(14))
                .foregroundColor(msg.isUser
                                 ? .white
                                 : EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(msg.isUser
                              ? EcilyDesign.Colors.gold
                              : (isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04)))
                )
            if !msg.isUser { Spacer(minLength: 40) }
        }
    }

    private var composer: some View {
        HStack(spacing: 10) {
            TextField("Ask about this slide…", text: $input, axis: .vertical)
                .focused($inputFocused)
                .lineLimit(1...4)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05))
                )
            Button {
                send(input)
                input = ""
            } label: {
                Image(systemName: "arrow.up")
                    .font(EcilyDesign.Fonts.sans(14, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(
                        input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            ? Color.gray.opacity(0.3)
                            : EcilyDesign.Colors.gold
                    ))
            }
            .disabled(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || groq.isTyping)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(EcilyDesign.glass(.ultraThinMaterial, solid: EcilyDesign.Colors.adaptiveSurface(colorScheme), reduceTransparency: reduceTransparency))
    }

    private func send(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        groq.send(trimmed, user: userVM.user)
    }
}
