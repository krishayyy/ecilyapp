//
//  AICoachView.swift
//  ecily

import SwiftUI

struct AICoachView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var groq: GroqService
    @State private var inputText = ""
    @State private var cilyExpression: CilyExpression = .happy
    @FocusState private var isFocused: Bool

    private let quickPrompts = [
        "What's a budget?",
        "How do I start investing?",
        "What's a credit score?",
        "How do taxes work?",
        "What is compound interest?",
        "How do I build savings fast?"
    ]

    private var charCount: Int { inputText.count }
    private let charLimit = 500

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()

            VStack(spacing: 0) {
                header.zIndex(1)
                messageList
            }
            .padding(.bottom, isFocused ? 0 : 100)
            .animation(.easeOut(duration: 0.25), value: isFocused)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            inputBar
                .padding(.bottom, isFocused ? 0 : 100)
                .animation(.easeOut(duration: 0.25), value: isFocused)
        }
        .onChange(of: groq.isTyping) { _, typing in
            cilyExpression = typing ? .thinking : .happy
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 0) {
            ZStack {
                EcilyDesign.Colors.darkSurface.ignoresSafeArea(edges: .top)

                HStack(spacing: 12) {
                    CilyMascotView(size: 46, expression: cilyExpression)
                        .animation(.spring(response: 0.4), value: cilyExpression)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Cily")
                            .font(EcilyDesign.Fonts.display(20, weight: .bold))
                            .foregroundColor(.white)
                        HStack(spacing: 6) {
                            OnlineDot(isTyping: groq.isTyping)
                            Text(groq.isTyping ? "Typing..." : "Online · Your money coach")
                                .font(EcilyDesign.Fonts.body(12))
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }

                    Spacer()

                    Button {
                        groq.clearChat()
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white.opacity(0.35))
                            .frame(width: 34, height: 34)
                            .background(
                                Circle().fill(EcilyDesign.Colors.darkCard)
                            )
                            .overlay(
                                Circle().stroke(EcilyDesign.Colors.darkBorder, lineWidth: 0.5)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.vertical, EcilyDesign.Spacing.sm)
            }
            .frame(height: 68)

            Rectangle()
                .fill(EcilyDesign.Colors.darkBorder)
                .frame(height: 0.5)
        }
    }

    // MARK: - Message List

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: EcilyDesign.Spacing.sm) {
                    if groq.messages.isEmpty {
                        emptyState
                            .padding(.top, 32)
                    } else {
                        ForEach(groq.messages) { msg in
                            MessageBubble(message: msg)
                                .id(msg.id)
                        }
                        if groq.isTyping {
                            TypingIndicator()
                                .id("typing")
                        }
                    }
                }
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.top, EcilyDesign.Spacing.md)
                .padding(.bottom, 12)
            }
            .onChange(of: groq.messages.count) { _, _ in
                withAnimation(.easeOut(duration: 0.3)) {
                    if let lastID = groq.messages.last?.id {
                        proxy.scrollTo(lastID, anchor: .bottom)
                    }
                }
            }
            .onChange(of: groq.isTyping) { _, typing in
                if typing {
                    withAnimation(.easeOut(duration: 0.3)) {
                        proxy.scrollTo("typing", anchor: .bottom)
                    }
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: EcilyDesign.Spacing.lg) {
            CilyMascotView(size: 96, expression: .happy)
                .shadow(color: EcilyDesign.Colors.gold.opacity(0.2), radius: 24, x: 0, y: 8)

            VStack(spacing: 6) {
                Text("Ask me anything about money")
                    .font(EcilyDesign.Fonts.display(19, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text("I'll keep it real, practical, and teen-friendly.")
                    .font(EcilyDesign.Fonts.body(14))
                    .foregroundColor(.white.opacity(0.45))
                    .multilineTextAlignment(.center)
            }

            quickPromptChips
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
    }

    private var quickPromptChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(quickPrompts, id: \.self) { prompt in
                    Button {
                        send(prompt)
                    } label: {
                        Text(prompt)
                            .font(EcilyDesign.Fonts.body(13, weight: .medium))
                            .foregroundColor(EcilyDesign.Colors.gold)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(
                                Capsule()
                                    .fill(EcilyDesign.Colors.gold.opacity(0.08))
                            )
                            .overlay(
                                Capsule()
                                    .stroke(EcilyDesign.Colors.gold.opacity(0.35), lineWidth: 0.8)
                            )
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 2)
        }
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(EcilyDesign.Colors.darkBorder)
                .frame(height: 0.5)

            VStack(spacing: 6) {
                HStack(alignment: .bottom, spacing: 10) {
                    ZStack(alignment: .trailing) {
                        TextField("Ask Cily anything...", text: $inputText, axis: .vertical)
                            .font(EcilyDesign.Fonts.body(15))
                            .foregroundColor(.white)
                            .tint(EcilyDesign.Colors.gold)
                            .lineLimit(1...5)
                            .focused($isFocused)
                            .onChange(of: inputText) { _, newVal in
                                if newVal.count > charLimit {
                                    inputText = String(newVal.prefix(charLimit))
                                }
                            }
                            .padding(.leading, 16)
                            .padding(.trailing, 12)
                            .padding(.vertical, 11)
                            .onSubmit { sendIfNotEmpty() }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.full, style: .continuous)
                            .fill(EcilyDesign.Colors.darkCard)
                            .overlay(
                                RoundedRectangle(cornerRadius: EcilyDesign.Radius.full, style: .continuous)
                                    .stroke(
                                        isFocused
                                            ? EcilyDesign.Colors.gold.opacity(0.5)
                                            : EcilyDesign.Colors.darkBorder,
                                        lineWidth: 1
                                    )
                            )
                    )
                    .animation(.easeInOut(duration: 0.2), value: isFocused)

                    Button {
                        if groq.isTyping {
                            groq.cancelRequest()
                        } else {
                            sendIfNotEmpty()
                        }
                    } label: {
                        let isEmpty = inputText.trimmingCharacters(in: .whitespaces).isEmpty
                        ZStack {
                            Circle()
                                .fill(
                                    (isEmpty && !groq.isTyping)
                                        ? AnyShapeStyle(EcilyDesign.Colors.darkCard)
                                        : AnyShapeStyle(LinearGradient(
                                            colors: [EcilyDesign.Colors.gold, EcilyDesign.Colors.goldDeep],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                          ))
                                )
                                .frame(width: 42, height: 42)
                            Image(systemName: groq.isTyping ? "stop.fill" : "arrow.up")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(
                                    (isEmpty && !groq.isTyping)
                                        ? .white.opacity(0.25)
                                        : EcilyDesign.Colors.darkBase
                                )
                        }
                    }
                    .disabled(inputText.trimmingCharacters(in: .whitespaces).isEmpty && !groq.isTyping)
                    .animation(.spring(response: 0.25), value: groq.isTyping)
                    .animation(.spring(response: 0.3), value: inputText.isEmpty)
                }

                if charCount > 400 {
                    HStack {
                        Spacer()
                        Text("\(charCount)/\(charLimit)")
                            .font(EcilyDesign.Fonts.mono(10, weight: .regular))
                            .foregroundColor(charCount >= charLimit
                                ? EcilyDesign.Colors.error
                                : .white.opacity(0.35))
                    }
                    .padding(.horizontal, 4)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.vertical, 10)
            .background(EcilyDesign.Colors.darkSurface)
            .animation(.easeInOut(duration: 0.15), value: charCount > 400)
        }
    }

    // MARK: - Actions

    private func sendIfNotEmpty() {
        let trimmed = inputText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        send(trimmed)
    }

    private func send(_ text: String) {
        inputText = ""
        isFocused = false
        cilyExpression = .thinking
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        groq.send(text, user: userVM.user)
    }
}

// MARK: - Online Dot

private struct OnlineDot: View {
    let isTyping: Bool
    @State private var pulsing = false

    var body: some View {
        Circle()
            .fill(isTyping ? EcilyDesign.Colors.warning : EcilyDesign.Colors.success)
            .frame(width: 7, height: 7)
            .scaleEffect(pulsing ? 1.25 : 0.9)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                    pulsing = true
                }
            }
    }
}

// MARK: - Message Bubble

struct MessageBubble: View {
    let message: ChatMessage

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        return f
    }()

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.isUser {
                Spacer(minLength: 60)
                VStack(alignment: .trailing, spacing: 3) {
                    Text(message.content)
                        .font(EcilyDesign.Fonts.body(15))
                        .foregroundColor(EcilyDesign.Colors.darkBase)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(LinearGradient(
                                    colors: [EcilyDesign.Colors.gold, EcilyDesign.Colors.goldDeep],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                        )
                    Text(Self.timeFormatter.string(from: message.timestamp))
                        .font(EcilyDesign.Fonts.mono(9))
                        .foregroundColor(.white.opacity(0.25))
                        .padding(.trailing, 4)
                }
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    CilyAvatarBadge()
                }
                .padding(.bottom, 18)

                VStack(alignment: .leading, spacing: 3) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(parsedBody)
                            .font(EcilyDesign.Fonts.body(15))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(EcilyDesign.Colors.darkCard)
                            .overlay(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 2, style: .continuous)
                                    .fill(EcilyDesign.Colors.xpBlue.opacity(0.7))
                                    .frame(width: 3)
                                    .clipShape(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    )
                            }
                    )
                    Text(Self.timeFormatter.string(from: message.timestamp))
                        .font(EcilyDesign.Fonts.mono(9))
                        .foregroundColor(.white.opacity(0.25))
                        .padding(.leading, 4)
                }
                .frame(maxWidth: UIScreen.main.bounds.width * 0.82, alignment: .leading)
                Spacer(minLength: 60)
            }
        }
        .transition(.asymmetric(
            insertion: .move(edge: message.isUser ? .trailing : .leading).combined(with: .opacity),
            removal: .opacity
        ))
    }

    /// Parses **bold** markdown patterns into an AttributedString.
    private var parsedBody: AttributedString {
        var result = AttributedString()
        let raw = message.content
        var remaining = raw[raw.startIndex...]

        while !remaining.isEmpty {
            if let open = remaining.range(of: "**"),
               let close = remaining[open.upperBound...].range(of: "**") {
                // Text before the bold marker
                let before = String(remaining[remaining.startIndex..<open.lowerBound])
                if !before.isEmpty {
                    result += AttributedString(before)
                }
                // Bold text
                let boldText = String(remaining[open.upperBound..<close.lowerBound])
                var boldPart = AttributedString(boldText)
                boldPart.font = EcilyDesign.Fonts.body(15, weight: .bold)
                result += boldPart
                remaining = remaining[close.upperBound...]
            } else {
                result += AttributedString(String(remaining))
                break
            }
        }
        return result
    }
}

// MARK: - Cily Avatar Badge

private struct CilyAvatarBadge: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(EcilyDesign.Colors.darkCard)
                .frame(width: 30, height: 30)
            Text("C")
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundColor(EcilyDesign.Colors.gold)
        }
    }
}

// MARK: - Typing Indicator

struct TypingIndicator: View {
    @State private var offsets: [CGFloat] = [0, 0, 0]

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            CilyAvatarBadge()

            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(EcilyDesign.Colors.gold.opacity(0.65))
                        .frame(width: 7, height: 7)
                        .offset(y: offsets[i])
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(EcilyDesign.Colors.darkCard)
            )

            Spacer()
        }
        .onAppear {
            for i in 0..<3 {
                withAnimation(
                    .interpolatingSpring(stiffness: 160, damping: 8)
                        .repeatForever(autoreverses: true)
                        .delay(Double(i) * 0.18)
                ) {
                    offsets[i] = -5
                }
            }
        }
    }
}
