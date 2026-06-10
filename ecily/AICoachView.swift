//
//  AICoachView.swift
//  ecily

import SwiftUI

struct AICoachView: View {
    /// Injected by MainTabView when user taps "Ask Cily about [STOCK]". Consumed on first appear.
    var pendingMessage: Binding<String?> = .constant(nil)

    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var groq: GroqService
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var inputText = ""
    @State private var cilyExpression: CilyExpression = .happy
    @FocusState private var isFocused: Bool
    @State private var keyboardHeight: CGFloat = 0
    @State private var confirmClear = false
    @State private var showSaved = false
    @State private var emptyAppeared = false

    // Bottom padding: sit above keyboard when visible, above tab bar otherwise
    private var bottomPad: CGFloat { keyboardHeight > 0 ? keyboardHeight : 88 }

    private var isDark: Bool { colorScheme == .dark }
    private var bgColor: Color { isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase }
    private var surfaceColor: Color { isDark ? EcilyDesign.Colors.darkSurface : Color(hex: "#F5F3F0") }
    private var cardColor: Color { isDark ? EcilyDesign.Colors.darkCard : .white }
    private var borderColor: Color { isDark ? EcilyDesign.Colors.darkBorder : Color(hex: "#E4E2DF") }
    private var textPrimary: Color { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.40) }

    private var quickPrompts: [String] {
        guard let user = userVM.user else {
            return ["What's a budget?", "How do I invest?",
                    "What's compound interest?", "How do taxes work?",
                    "Build savings fast", "What is a credit score?"]
        }

        var prompts: [String] = []

        // Situation-specific (most urgent question for their reality)
        switch user.moneySituation {
        case .noIncomeYet:
            prompts.append("How do I start saving with zero income?")
        case .allowanceGifts:
            prompts.append("Best way to grow $\(user.state.displayName == "California" ? "50" : "40") allowance?")
        case .partTimeJob:
            prompts.append("Why did taxes come out of my paycheck in \(user.state.displayName)?")
        case .fullTimeJob:
            prompts.append("How do I maximize my \(user.state.displayName) take-home pay?")
        }

        // Goal-specific
        if let goal = user.goals.first {
            switch goal {
            case .buildSavings:
                prompts.append("How fast can I build a $1,000 emergency fund?")
            case .startInvesting:
                prompts.append("How do I buy my first stock with $\(user.moneySituation == .partTimeJob ? "50" : "100")?")
            case .budgeting:
                prompts.append("What's the 50/30/20 rule for my income?")
            case .buildCredit:
                prompts.append("How do I build credit as a teen in \(user.state.displayName)?")
            case .payForCollege:
                prompts.append("FAFSA vs scholarships — which should I focus on?")
            case .ownAHome:
                prompts.append("How much do I need saved to buy a house in \(user.state.displayName)?")
            case .buyACar:
                prompts.append("How long to save for a car on my income?")
            case .killDebt:
                prompts.append("Avalanche vs snowball — which clears debt faster?")
            }
        }

        // State-specific insight
        if !user.state.hasStateIncomeTax {
            prompts.append("How does no state income tax in \(user.state.displayName) help me?")
        } else {
            prompts.append("How much is deducted for \(user.state.displayName) state taxes?")
        }

        // Lesson-aware followup
        if user.completedLessons.count >= 3 {
            prompts.append("What's the biggest money mistake at my age?")
        } else if !user.completedLessons.isEmpty {
            prompts.append("What should I learn about money first?")
        } else {
            prompts.append("Where do I even start with money?")
        }

        // Fill remaining slots with depth-matched universals
        let deepFills = ["What is a Roth IRA?", "How does compound interest actually work?",
                         "What's a good credit score to aim for?", "How do I negotiate my first raise?"]
        let simpleFills = ["What's compound interest?", "What is a credit score?",
                           "How do taxes work?", "What's a 401k?"]
        let fills = user.explanationStyle == .simple ? simpleFills : deepFills
        for f in fills where prompts.count < 6 { prompts.append(f) }

        return Array(prompts.prefix(6))
    }

    private let charLimit = 500

    var body: some View {
        ZStack {
            // Standard atmospheric accent gradient — every full-screen view
            // carries the diagonal accent wash so chrome can be translucent.
            ZStack {
                bgColor
                LinearGradient(
                    colors: [
                        userVM.accentColor.opacity(isDark ? 0.45 : 0.22),
                        userVM.accentColor.opacity(isDark ? 0.05 : 0.02),
                        .clear
                    ],
                    startPoint: .topLeading,
                    endPoint: UnitPoint(x: 0.88, y: 0.75)
                )
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                header.zIndex(1)
                messageList
                inputBar
            }
            .padding(.bottom, bottomPad)
            .animation(.easeOut(duration: 0.28), value: bottomPad)
        }
        // Track real keyboard frame — needed because MainTabView ignores bottom safe area,
        // which disables SwiftUI's automatic keyboard avoidance.
        .onReceive(NotificationCenter.default.publisher(
            for: UIResponder.keyboardWillChangeFrameNotification)) { notif in
            guard let endFrame = notif.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
                  let duration = notif.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double
            else { return }
            let screenHeight = (UIApplication.shared.connectedScenes
                .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene)?
                .screen.bounds.height ?? UIScreen.main.bounds.height
            let newHeight = max(0, screenHeight - endFrame.minY)
            withAnimation(.easeOut(duration: max(duration, 0.22))) {
                keyboardHeight = newHeight
            }
        }
        .onAppear {
            if let msg = pendingMessage.wrappedValue, !msg.isEmpty {
                // Arrived via "Ask Cily about [STOCK]" — skip generic greeting,
                // fire the stock question directly after a short settle delay.
                pendingMessage.wrappedValue = nil
                Task {
                    try? await Task.sleep(nanoseconds: 450_000_000)
                    await MainActor.run { send(msg) }
                }
            } else {
                groq.greet(user: userVM.user)
            }
        }
        .onChange(of: groq.isTyping) { _, typing in
            cilyExpression = typing ? .thinking : .happy
        }
        .sheet(isPresented: $showSaved) {
            SavedMessagesView()
                .environmentObject(userVM)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                CilyMascotView(size: 38, expression: cilyExpression, animated: false)
                    .animation(.spring(response: 0.38, dampingFraction: 0.72), value: cilyExpression)

                VStack(alignment: .leading, spacing: 1) {
                    Text("Cily")
                        .font(EcilyDesign.Fonts.display(17, weight: .bold))
                        .foregroundColor(textPrimary)
                    HStack(spacing: 5) {
                        OnlineDot(isTyping: groq.isTyping)
                        Text(groq.isTyping ? "Typing..." : "Here for your money questions")
                            .font(EcilyDesign.Fonts.body(11))
                            .foregroundColor(textSecondary)
                            .animation(.easeInOut(duration: 0.2), value: groq.isTyping)
                    }
                }

                Spacer()

                HStack(spacing: 6) {
                    // Saved
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        showSaved = true
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bookmark")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(textSecondary)
                                .frame(width: 36, height: 36)
                            if let count = userVM.user?.savedCilyMessages.count, count > 0 {
                                Circle()
                                    .fill(userVM.accentColor)
                                    .frame(width: 8, height: 8)
                                    .offset(x: 2, y: -2)
                                    .transition(.scale(scale: 0.5).combined(with: .opacity))
                            }
                        }
                    }
                    .buttonStyle(PressableButtonStyle())

                    // Clear
                    Button {
                        guard !groq.messages.isEmpty else { return }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        confirmClear = true
                    } label: {
                        Image(systemName: "square.and.pencil")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(textSecondary)
                            .frame(width: 36, height: 36)
                    }
                    .buttonStyle(PressableButtonStyle())
                    .confirmationDialog("Start a new chat?", isPresented: $confirmClear, titleVisibility: .visible) {
                        Button("Clear chat", role: .destructive) {
                            withAnimation(.easeOut(duration: 0.22)) { groq.clearChat() }
                            UINotificationFeedbackGenerator().notificationOccurred(.warning)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                groq.greet(user: userVM.user)
                            }
                        }
                        Button("Cancel", role: .cancel) {}
                    } message: {
                        Text("Wipes this conversation. Your bookmarks stay put.")
                    }
                }
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.vertical, 12)
            .background {
                // Material chrome — the accent gradient glows through (tab bar recipe)
                ZStack {
                    Rectangle().fill(.ultraThinMaterial)
                    surfaceColor.opacity(0.55)
                }
                .ignoresSafeArea(edges: .top)
            }

            Rectangle()
                .fill(borderColor)
                .frame(height: 0.5)
        }
    }

    // MARK: - Message List

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    if groq.messages.isEmpty {
                        emptyState.padding(.top, 40)
                    } else {
                        Color.clear.frame(height: 10)
                        ForEach(Array(groq.messages.enumerated()), id: \.element.id) { idx, msg in
                            let prev = idx > 0 ? groq.messages[idx - 1] : nil
                            let next = idx + 1 < groq.messages.count ? groq.messages[idx + 1] : nil
                            let isFirstInCluster = prev == nil || prev!.isUser != msg.isUser
                            let isLastInCluster  = next == nil || next!.isUser != msg.isUser
                            // Tight within a cluster, breathe between clusters
                            let topPad: CGFloat = isFirstInCluster ? 6 : 2

                            MessageBubble(
                                message: msg,
                                isFirstInCluster: isFirstInCluster,
                                isLastInCluster: isLastInCluster
                            )
                            .id(msg.id)
                            .padding(.top, topPad)
                        }
                        if groq.isTyping {
                            TypingIndicator()
                                .id("typing")
                                .padding(.horizontal, EcilyDesign.Spacing.md)
                                .padding(.top, 6)
                        }
                        Color.clear.frame(height: 8)
                    }
                }
                .padding(.bottom, 4)
            }
            // Drag the message list down → keyboard follows your finger (iMessage feel)
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: groq.messages.count) { _, _ in
                withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                    proxy.scrollTo(groq.messages.last?.id, anchor: .bottom)
                }
            }
            .onChange(of: groq.isTyping) { _, typing in
                if typing {
                    withAnimation(.easeOut(duration: 0.25)) {
                        proxy.scrollTo("typing", anchor: .bottom)
                    }
                }
            }
            .onChange(of: keyboardHeight) { _, h in
                // Scroll to latest message when keyboard appears
                if h > 0, let lastID = groq.messages.last?.id {
                    withAnimation(.easeOut(duration: 0.22)) {
                        proxy.scrollTo(lastID, anchor: .bottom)
                    }
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 32) {
            VStack(spacing: 14) {
                CilyMascotView(size: 80, expression: .happy)
                    .shadow(color: EcilyDesign.Colors.gold.opacity(0.18), radius: 20, x: 0, y: 6)

                VStack(spacing: 5) {
                    Text("Ask me anything")
                        .font(EcilyDesign.Fonts.display(22, weight: .bold))
                        .foregroundColor(textPrimary)
                    Text("Money, saving, investing — no dumb questions, I promise.")
                        .font(EcilyDesign.Fonts.body(14))
                        .foregroundColor(textSecondary)
                }
                .multilineTextAlignment(.center)
            }
            .opacity(emptyAppeared ? 1 : 0)
            .offset(y: (emptyAppeared || reduceMotion) ? 0 : 10)
            .animation(EcilyMotion.flow, value: emptyAppeared)

            promptGrid
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .onAppear { emptyAppeared = true }
    }

    private var promptGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            ForEach(Array(quickPrompts.enumerated()), id: \.offset) { idx, prompt in
                Button {
                    send(prompt)
                } label: {
                    Text(prompt)
                        .font(EcilyDesign.Fonts.body(13, weight: .medium))
                        .foregroundColor(textPrimary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 11)
                        .background(
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                                .fill(cardColor)
                                .overlay(
                                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                                        .stroke(borderColor, lineWidth: 0.75)
                                )
                        )
                }
                .buttonStyle(PressableButtonStyle())
                .opacity(emptyAppeared ? 1 : 0)
                .offset(y: (emptyAppeared || reduceMotion) ? 0 : 10)
                .animation(EcilyMotion.entry(at: idx), value: emptyAppeared)
            }
        }
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(borderColor)
                .frame(height: 0.5)

            HStack(alignment: .bottom, spacing: 10) {
                TextField("Message Cily...", text: $inputText, axis: .vertical)
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundColor(textPrimary)
                    .tint(userVM.accentColor)
                    .lineLimit(1...5)
                    .focused($isFocused)
                    .onChange(of: inputText) { _, newVal in
                        if newVal.count > charLimit {
                            inputText = String(newVal.prefix(charLimit))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .background(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.full, style: .continuous)
                            .fill(cardColor)
                            .overlay(
                                RoundedRectangle(cornerRadius: EcilyDesign.Radius.full, style: .continuous)
                                    .stroke(
                                        isFocused ? userVM.accentColor.opacity(0.45) : borderColor,
                                        lineWidth: 1
                                    )
                            )
                    )
                    .animation(.easeInOut(duration: 0.18), value: isFocused)
                    .onSubmit { sendIfNotEmpty() }

                // Send / Stop button
                Button {
                    if groq.isTyping {
                        groq.cancelRequest()
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } else {
                        sendIfNotEmpty()
                    }
                } label: {
                    let canSend = !inputText.trimmingCharacters(in: .whitespaces).isEmpty
                    let active = canSend || groq.isTyping

                    let sendAccent = userVM.accentColor
                    ZStack {
                        Circle()
                            .fill(active ? AnyShapeStyle(sendAccent) : AnyShapeStyle(cardColor))
                            .overlay(Circle().stroke(active ? Color.clear : borderColor, lineWidth: 1))
                            .frame(width: 40, height: 40)
                            .shadow(color: active ? sendAccent.opacity(0.35) : .clear,
                                   radius: 8, y: 2)

                        Image(systemName: groq.isTyping ? "stop.fill" : "arrow.up")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(active ? .white : textSecondary)
                            .contentTransition(.symbolEffect(.replace))
                    }
                    .scaleEffect(active ? 1.0 : 0.88)
                    .animation(.spring(response: 0.28, dampingFraction: 0.72), value: active)
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(inputText.trimmingCharacters(in: .whitespaces).isEmpty && !groq.isTyping)
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.vertical, 10)
            .background {
                ZStack {
                    Rectangle().fill(.ultraThinMaterial)
                    surfaceColor.opacity(0.55)
                }
            }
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
        cilyExpression = .thinking
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        EcilyEvent.coachMessageSent()
        groq.send(text, user: userVM.user)
        // Defer dismiss so message animation leads, not trails, the keyboard collapse
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) { isFocused = false }
    }
}

// MARK: - Online Dot

private struct OnlineDot: View {
    let isTyping: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulsing = false

    var body: some View {
        Circle()
            .fill(isTyping ? EcilyDesign.Colors.warning : EcilyDesign.Colors.success)
            .frame(width: 6, height: 6)
            .scaleEffect(pulsing ? 1.3 : 0.85)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    pulsing = true
                }
            }
    }
}

// MARK: - Bubble Tail Shape

private struct BubbleTail: Shape {
    let isUser: Bool
    func path(in rect: CGRect) -> Path {
        var p = Path()
        if isUser {
            // Tail points bottom-right
            p.move(to:    CGPoint(x: rect.minX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.addQuadCurve(to:   CGPoint(x: rect.minX, y: rect.minY),
                           control: CGPoint(x: rect.maxX - 2, y: rect.midY))
        } else {
            // Tail points bottom-left
            p.move(to:    CGPoint(x: rect.maxX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.addQuadCurve(to:   CGPoint(x: rect.maxX, y: rect.minY),
                           control: CGPoint(x: rect.minX + 2, y: rect.midY))
        }
        p.closeSubpath()
        return p
    }
}

// MARK: - Message Bubble

struct MessageBubble: View {
    let message: ChatMessage
    var isFirstInCluster: Bool = true
    var isLastInCluster: Bool  = true

    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }
    private var aiSurface: Color { isDark ? EcilyDesign.Colors.darkCard : Color(hex: "#EEECE9") }
    private var textPrimary: Color { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var timeColor: Color { isDark ? .white.opacity(0.22) : Color(hex: "#1A1A1A").opacity(0.24) }
    /// The user's chosen accent — their bubble color
    private var accent: Color { userVM.accentColor }

    private var isSaved: Bool {
        userVM.user?.savedCilyMessages.contains(where: { $0.content == message.content }) ?? false
    }

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        return f
    }()

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            if message.isUser {
                Spacer(minLength: 60)
                userBubble
                    .padding(.trailing, isLastInCluster ? 0 : 10) // space for tail
            } else {
                aiBubble
                    .padding(.leading, isLastInCluster ? 0 : 10)
                Spacer(minLength: 60)
            }
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .transition(.asymmetric(
            insertion: .opacity
                .combined(with: .scale(scale: 0.94,
                    anchor: message.isUser ? .bottomTrailing : .bottomLeading))
                .combined(with: .offset(y: 5)),
            removal: .opacity
        ))
    }

    // MARK: User bubble

    private var userBubble: some View {
        VStack(alignment: .trailing, spacing: 2) {
            HStack(alignment: .bottom, spacing: 0) {
                Text(message.content)
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(userBubbleShape)

                // Tail — only last in cluster
                if isLastInCluster {
                    BubbleTail(isUser: true)
                        .fill(accent)
                        .frame(width: 8, height: 12)
                        .offset(x: -1, y: 0)
                        .alignmentGuide(.bottom) { d in d[.bottom] }
                }
            }

            if isLastInCluster {
                Text(Self.timeFormatter.string(from: message.timestamp))
                    .font(EcilyDesign.Fonts.mono(9))
                    .foregroundColor(timeColor)
                    .padding(.trailing, isLastInCluster ? 12 : 4)
            }
        }
    }

    private var userBubbleShape: some View {
        let tl: CGFloat = 18
        let tr: CGFloat = isFirstInCluster ? 18 : 6
        let bl: CGFloat = 18
        let br: CGFloat = isLastInCluster  ? 4  : 6
        return RoundedCornerRect(tl: tl, tr: tr, bl: bl, br: br)
            .fill(accent)
    }

    // MARK: AI bubble

    private var aiBubble: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .bottom, spacing: 0) {
                // Tail — only last in cluster
                if isLastInCluster {
                    BubbleTail(isUser: false)
                        .fill(aiSurface)
                        .frame(width: 8, height: 12)
                        .offset(x: 1, y: 0)
                        .alignmentGuide(.bottom) { d in d[.bottom] }
                }

                Text(parsedBody)
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundColor(textPrimary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(aiBubbleShape)
                    // Context menu lifts the bubble itself (system blur + haptic),
                    // clipped to the bubble's own corner geometry.
                    .contentShape(.contextMenuPreview, aiBubbleClipShape)
                    .contextMenu {
                        Button {
                            if isSaved {
                                if let id = userVM.user?.savedCilyMessages
                                    .first(where: { $0.content == message.content })?.id {
                                    Task { await userVM.unsaveCilyMessage(id: id) }
                                }
                            } else {
                                Task { await userVM.saveCilyMessage(message.content) }
                            }
                        } label: {
                            Label(isSaved ? "Remove Bookmark" : "Bookmark",
                                  systemImage: isSaved ? "bookmark.slash" : "bookmark")
                        }
                        Button {
                            UIPasteboard.general.string = message.content
                        } label: {
                            Label("Copy", systemImage: "doc.on.doc")
                        }
                    }
            }

            if isLastInCluster {
                HStack(spacing: 5) {
                    Text(Self.timeFormatter.string(from: message.timestamp))
                        .font(EcilyDesign.Fonts.mono(9))
                        .foregroundColor(timeColor)
                    if isSaved {
                        Image(systemName: "bookmark.fill")
                            .font(.system(size: 9))
                            .foregroundColor(EcilyDesign.Colors.gold)
                            .transition(.scale(scale: 0.4).combined(with: .opacity))
                    }
                }
                .animation(.spring(response: 0.25), value: isSaved)
                .padding(.leading, isLastInCluster ? 12 : 4)
            }
        }
    }

    private var aiBubbleClipShape: RoundedCornerRect {
        RoundedCornerRect(
            tl: isFirstInCluster ? 18 : 6,
            tr: 18,
            bl: isLastInCluster ? 4 : 6,
            br: 18
        )
    }

    private var aiBubbleShape: some View {
        aiBubbleClipShape.fill(aiSurface)
    }

    // MARK: Markdown bold parser

    private var parsedBody: AttributedString {
        var result = AttributedString()
        let raw = message.content
        var remaining = raw[raw.startIndex...]
        while !remaining.isEmpty {
            if let open = remaining.range(of: "**"),
               let close = remaining[open.upperBound...].range(of: "**") {
                let before = String(remaining[remaining.startIndex..<open.lowerBound])
                if !before.isEmpty { result += AttributedString(before) }
                var bold = AttributedString(String(remaining[open.upperBound..<close.lowerBound]))
                bold.font = EcilyDesign.Fonts.body(15, weight: .bold)
                result += bold
                remaining = remaining[close.upperBound...]
            } else {
                result += AttributedString(String(remaining))
                break
            }
        }
        return result
    }
}

// MARK: - Per-corner rounded rectangle

private struct RoundedCornerRect: Shape {
    var tl, tr, bl, br: CGFloat
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + tl, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - tr, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + tr),
                       control: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - br))
        p.addQuadCurve(to: CGPoint(x: rect.maxX - br, y: rect.maxY),
                       control: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + bl, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - bl),
                       control: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + tl))
        p.addQuadCurve(to: CGPoint(x: rect.minX + tl, y: rect.minY),
                       control: CGPoint(x: rect.minX, y: rect.minY))
        p.closeSubpath()
        return p
    }
}

// MARK: - Typing Indicator

struct TypingIndicator: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offsets: [CGFloat] = [0, 0, 0]

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(colorScheme == .dark ? Color.white.opacity(0.38) : Color(hex: "#1A1A1A").opacity(0.28))
                    .frame(width: 6, height: 6)
                    .offset(y: offsets[i])
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(colorScheme == .dark ? EcilyDesign.Colors.darkCard : Color(hex: "#EEECE9"))
        )
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            guard !reduceMotion else { return }
            // Smooth phase-offset wave — no underdamped bounce, can't desync
            for i in 0..<3 {
                withAnimation(
                    .easeInOut(duration: 0.5)
                        .repeatForever(autoreverses: true)
                        .delay(Double(i) * 0.16)
                ) {
                    offsets[i] = -4
                }
            }
        }
    }
}

// MARK: - Saved Messages View

struct SavedMessagesView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }
    private var bgColor: Color { isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase }
    private var surfaceColor: Color { isDark ? EcilyDesign.Colors.darkSurface : Color(hex: "#F5F3F0") }
    private var cardColor: Color { isDark ? EcilyDesign.Colors.darkCard : .white }
    private var borderColor: Color { isDark ? EcilyDesign.Colors.darkBorder : Color(hex: "#E4E2DF") }
    private var textPrimary: Color { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.40) }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    var body: some View {
        NavigationStack {
            ZStack {
                bgColor.ignoresSafeArea()

                let saved = userVM.user?.savedCilyMessages ?? []

                if saved.isEmpty {
                    emptyState
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 8) {
                            ForEach(saved) { msg in
                                SavedMessageCard(
                                    message: msg,
                                    cardColor: cardColor,
                                    borderColor: borderColor,
                                    textPrimary: textPrimary,
                                    textSecondary: textSecondary
                                ) {
                                    Task { await userVM.unsaveCilyMessage(id: msg.id) }
                                }
                            }
                        }
                        .padding(EcilyDesign.Spacing.md)
                    }
                }
            }
            .navigationTitle("Bookmarks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(surfaceColor, for: .navigationBar)
            .toolbarColorScheme(isDark ? .dark : .light, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                        .foregroundColor(userVM.accentColor)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "bookmark")
                .font(.system(size: 40, weight: .light))
                .foregroundColor(textSecondary)
            VStack(spacing: 4) {
                Text("Nothing saved yet")
                    .font(EcilyDesign.Fonts.display(17, weight: .bold))
                    .foregroundColor(textPrimary)
                Text("Hit a banger answer? Long-press it and I'll keep it here.")
                    .font(EcilyDesign.Fonts.body(13))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
        }
    }
}

private struct SavedMessageCard: View {
    let message: SavedCilyMessage
    let cardColor: Color
    let borderColor: Color
    let textPrimary: Color
    let textSecondary: Color
    let onUnsave: () -> Void

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(message.content)
                .font(EcilyDesign.Fonts.body(14))
                .foregroundColor(textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                Text(Self.dateFormatter.string(from: message.savedAt))
                    .font(EcilyDesign.Fonts.mono(10))
                    .foregroundColor(textSecondary)

                Spacer()

                Button(action: onUnsave) {
                    Image(systemName: "bookmark.fill")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(EcilyDesign.Colors.gold)
                }
                .buttonStyle(PressableButtonStyle())
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                .fill(cardColor)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                        .stroke(borderColor, lineWidth: 0.5)
                )
        )
    }
}
