//
//  LessonContentSlides.swift
//  ecily
//
//  Content slides — hook, concept, example, takeaway, interactive prompt, reflection.
//  Extracted from LessonView.swift (pure relocation — no behavior change).
//

import SwiftUI

struct HookSlideView: View {
    let world: World
    let title: String
    let hookFact: String
    let ageGroup: AgeGroup
    @State private var appeared = false
    @State private var visibleWords: Int = 0

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }

    private var words: [String] { hookFact.components(separatedBy: " ") }

    private var hookLabel: String {
        switch ageGroup {
        case .youngTeen: return "WAIT—"
        case .midTeen:   return "REAL TALK:"
        case .olderTeen: return "HERE'S WHAT THEY DON'T TEACH:"
        }
    }

    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle().fill(world.accentColor.opacity(0.1)).frame(width: 90, height: 90).blur(radius: 10)
                Circle()
                    .fill(world.accentColor.opacity(0.08))
                    .frame(width: 70, height: 70)
                    .overlay(Circle().stroke(world.accentColor.opacity(0.2), lineWidth: 1))
                Image(systemName: world.icon)
                    .font(EcilyDesign.Fonts.display(32, weight: .semibold))
                    .foregroundColor(world.accentColor)
                    .symbolRenderingMode(.hierarchical)
            }
            .scaleEffect(appeared ? 1 : 0.92)
            .offset(y: appeared ? 0 : 8)
            .opacity(appeared ? 1 : 0)

            VStack(spacing: 8) {
                Text(hookLabel)
                    .font(EcilyDesign.Fonts.display(10, weight: .bold))
                    .foregroundColor(world.accentColor)
                    .tracking(2)
                    .opacity(appeared ? 1 : 0)

                // Word-by-word animated text
                let wordArray = words
                FlowLayout(alignment: .center, spacing: 4) {
                    ForEach(Array(wordArray.enumerated()), id: \.offset) { i, word in
                        Text(word)
                            .font(EcilyDesign.Fonts.display(17, weight: .semibold))
                            .foregroundColor(textPrimary)
                            .opacity(i < visibleWords ? 1 : 0)
                            .animation(.easeOut(duration: 0.15).delay(Double(i) * 0.05), value: visibleWords)
                    }
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
            }
        }
        .onAppear {
            withAnimation(EcilyMotion.heroDrop.delay(0.1)) { appeared = true }
        }
        .task {
            // Word-by-word reveal after the icon appears.
            // `.task` is auto-cancelled on disappear — no leaked timer.
            try? await Task.sleep(nanoseconds: 400_000_000)
            while !Task.isCancelled && visibleWords < words.count {
                visibleWords += 1
                try? await Task.sleep(nanoseconds: 50_000_000)
            }
        }
    }
}

// Simple flow layout for word-by-word text
private struct FlowLayout: Layout {
    var alignment: HorizontalAlignment = .leading
    var spacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var height: CGFloat = 0
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        var isFirst = true

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if rowWidth + size.width + (isFirst ? 0 : spacing) > maxWidth && !isFirst {
                height += rowHeight + spacing
                rowWidth = size.width
                rowHeight = size.height
            } else {
                rowWidth += size.width + (isFirst ? 0 : spacing)
                rowHeight = max(rowHeight, size.height)
                isFirst = false
            }
        }
        height += rowHeight
        return CGSize(width: maxWidth, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let maxWidth = bounds.width
        var rowViews: [(view: LayoutSubview, size: CGSize)] = []
        var rowWidth: CGFloat = 0
        var rows: [[(LayoutSubview, CGSize)]] = []

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if rowWidth + size.width + (rowViews.isEmpty ? 0 : spacing) > maxWidth && !rowViews.isEmpty {
                rows.append(rowViews)
                rowViews = [(view, size)]
                rowWidth = size.width
            } else {
                rowWidth += size.width + (rowViews.isEmpty ? 0 : spacing)
                rowViews.append((view, size))
            }
        }
        if !rowViews.isEmpty { rows.append(rowViews) }

        var y = bounds.minY
        for row in rows {
            let rowTotalWidth = row.reduce(0) { $0 + $1.1.width } + CGFloat(max(0, row.count - 1)) * spacing
            var x = bounds.minX + (maxWidth - rowTotalWidth) / 2
            let rowHeight = row.map(\.1.height).max() ?? 0
            for (view, size) in row {
                view.place(at: CGPoint(x: x, y: y + (rowHeight - size.height) / 2), proposal: .unspecified)
                x += size.width + spacing
            }
            y += rowHeight + spacing
        }
    }
}

struct ConceptSlideView: View {
    let world: World
    let title: String
    let content: String
    let firstName: String

    private var label: String {
        firstName.isEmpty ? "for you" : "for you, \(firstName.lowercased())"
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text(label)
                    .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                    .foregroundColor(world.accentColor.opacity(0.8))
                Spacer()
            }
            CilySpeechBubble(world: world, expression: .hype, text: content)
        }
    }
}

struct ExampleSlideView: View {
    let world: World
    let label: String
    let content: String

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { isDark ? .white.opacity(0.92) : Color(hex: "#1A1A1A") }
    private var cardFill: Color    { isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.04) }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(label)
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .foregroundColor(world.accentColor)
                    .tracking(2)
                Spacer()
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(content)
                    .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                    .foregroundColor(textPrimary).lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 16).padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(cardFill)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(world.accentColor.opacity(0.35), lineWidth: 1.5))
            )
        }
    }
}

struct TakeawaySlideView: View {
    let world: World
    let content: String
    let icon: String
    let ageGroup: AgeGroup
    @State private var appeared = false

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { isDark ? .white.opacity(0.92) : Color(hex: "#1A1A1A") }
    private var cardFill: Color    { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.04) }

    private var label: String {
        switch ageGroup {
        case .youngTeen: return "REMEMBER THIS"
        case .midTeen:   return "THE MOVE:"
        case .olderTeen: return "BOTTOM LINE:"
        }
    }

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.display(44, weight: .semibold))
                .foregroundStyle(world.accentColor)
                .shadow(color: world.accentColor.opacity(0.28), radius: 14)
                .scaleEffect(appeared ? 1 : 0.94)
                .opacity(appeared ? 1 : 0)

            VStack(spacing: 8) {
                Text(label)
                    .font(EcilyDesign.Fonts.display(10, weight: .bold))
                    .foregroundColor(world.accentColor).tracking(2)
                Text(content)
                    .font(EcilyDesign.Fonts.display(16, weight: .semibold))
                    .foregroundColor(textPrimary).multilineTextAlignment(.center).lineSpacing(5)
            }
            .padding(20)
            .background(cardFill, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(world.accentColor.opacity(0.25), lineWidth: 1))
            .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 16)
        }
        .onAppear {
            withAnimation(EcilyMotion.heroDrop) { appeared = true }
        }
    }
}

struct InteractivePromptSlideView: View {
    let world: World
    let label: String

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50) }
    private var cardFill: Color      { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.04) }

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "hand.tap.fill")
                .font(EcilyDesign.Fonts.display(40, weight: .semibold))
                .foregroundColor(world.accentColor)
            Text("Now try it yourself")
                .font(EcilyDesign.Fonts.display(18, weight: .bold))
                .foregroundColor(textPrimary)
            Text("Use the \(label.lowercased()) below to practice what you just learned. Can't advance until you try it.")
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .background(cardFill, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(world.accentColor.opacity(0.2), lineWidth: 1))
    }
}

// MARK: - Reflection Slide (retrieval practice)

struct ReflectionSlideView: View {
    let world: World
    let question: String
    let options: [String]
    let correctIndex: Int
    let reaction: String
    let onAnswered: () -> Void
    var onWrong: (() -> Void)? = nil   // deducts a heart

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var surface: Color       { isDark ? EcilyDesign.Colors.darkSurface : Color(hex: "#EEECEA") }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }

    // Shuffled at view init so answer order varies each time
    @State private var shuffledOptions: [(text: String, originalIndex: Int)] = []
    @State private var shuffledCorrectPos: Int = 0
    @State private var selectedIndex: Int? = nil
    @State private var appeared = false
    @State private var reactionVisible = false
    // Auto-advance after answering — held so it can be cancelled if the
    // learner leaves the slide before the 1.5s read-the-reaction window ends.
    @State private var advanceTask: Task<Void, Never>? = nil

    /// Per-distractor feedback, index-aligned with `options` (original order).
    /// Nil for AI-personalized/fallback reflections — then `reaction` shows.
    private var perOptionExplanation: String? {
        guard let picked = selectedIndex,
              let perOption = LessonSlideEngine.reflectionOptionExplanations(forQuestion: question),
              perOption.indices.contains(picked)
        else { return nil }
        return perOption[picked]
    }

    /// Mirrors the chips' correctness check so the feedback tint always
    /// matches the chip state the learner is looking at.
    private var selectedWasCorrect: Bool { selectedIndex == shuffledCorrectPos }

    var body: some View {
        VStack(spacing: 24) {
            // Cily mascot
            CilyMascotView(size: 64, expression: selectedIndex == nil ? .thinking : (selectedIndex == correctIndex ? .celebrating : .worried))
                .scaleEffect(appeared ? 1 : 0.7)
                .opacity(appeared ? 1 : 0)

            // Question
            Text(question)
                .font(EcilyDesign.Fonts.display(18, weight: .bold))
                .foregroundColor(textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 12)

            // Option chips
            VStack(spacing: 10) {
                ForEach(shuffledOptions, id: \.originalIndex) { option in
                    reflectionChip(i: option.originalIndex, text: option.text)
                }
            }
            .opacity(appeared ? 1 : 0)

            // Cily's reaction — per-distractor explanation when the slide bank
            // has one (styled like the quiz's per-option feedback), otherwise
            // the generic reaction string exactly as before.
            if reactionVisible {
                if let explanation = perOptionExplanation {
                    let tint = selectedWasCorrect ? EcilyDesign.Colors.success : EcilyDesign.Colors.error
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: selectedWasCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .font(EcilyDesign.Fonts.display(15, weight: .bold))
                            .foregroundColor(tint)
                            .padding(.top, 1)
                        Text(explanation)
                            .font(EcilyDesign.Fonts.display(14, weight: .medium))
                            .foregroundColor(isDark ? Color.white.opacity(0.80) : Color(hex: "#1A1A1A").opacity(0.78))
                            .multilineTextAlignment(.leading)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(tint.opacity(selectedWasCorrect ? 0.12 : 0.10))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(tint.opacity(selectedWasCorrect ? 0.5 : 0.4), lineWidth: 1.2)
                            )
                    )
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(selectedWasCorrect ? "Correct" : "Not quite"). \(explanation)")
                } else {
                    Text(reaction)
                        .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                        .foregroundColor(world.accentColor)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.horizontal, 8)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
        }
        .onAppear {
            // Shuffle once on appear
            let indexed = options.enumerated().map { (text: $1, originalIndex: $0) }
            let shuffled = indexed.shuffled()
            shuffledOptions = shuffled
            shuffledCorrectPos = shuffled.firstIndex(where: { $0.originalIndex == correctIndex }) ?? correctIndex
            withAnimation(EcilyMotion.transition.delay(0.1)) { appeared = true }
        }
        .onDisappear {
            advanceTask?.cancel()
            advanceTask = nil
        }
    }

    @ViewBuilder
    private func reflectionChip(i: Int, text: String) -> some View {
        let isSelected = selectedIndex == i
        let isCorrect  = i == shuffledCorrectPos
        let isRevealed = selectedIndex != nil

        Button(action: {
            guard selectedIndex == nil else { return }
            withAnimation(EcilyMotion.toggle) {
                selectedIndex = i
            }
            if i == shuffledCorrectPos {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            } else {
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                onWrong?()   // deduct heart
            }
            withAnimation(EcilyMotion.flow.delay(0.3)) {
                reactionVisible = true
            }
            advanceTask?.cancel()
            advanceTask = Task { @MainActor in
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                guard !Task.isCancelled else { return }
                onAnswered()
            }
        }) {
            HStack {
                Text(text)
                    .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                    .foregroundColor(
                        isRevealed && isCorrect ? EcilyDesign.Colors.success :
                        isRevealed && isSelected ? EcilyDesign.Colors.error :
                        .primary
                    )
                    .multilineTextAlignment(.leading)
                Spacer()
                if isRevealed && isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(EcilyDesign.Colors.success)
                } else if isRevealed && isSelected && !isCorrect {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(EcilyDesign.Colors.error)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        isRevealed && isCorrect ? EcilyDesign.Colors.success.opacity(0.12) :
                        isRevealed && isSelected ? EcilyDesign.Colors.error.opacity(0.10) :
                        surface
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(
                                isRevealed && isCorrect ? EcilyDesign.Colors.success.opacity(0.5) :
                                isRevealed && isSelected ? EcilyDesign.Colors.error.opacity(0.4) :
                                isSelected ? world.accentColor.opacity(0.5) :
                                Color(.separator),
                                lineWidth: 1.2
                            )
                    )
            )
        }
        // Touch-down haptic: selection acknowledges the finger landing, not lifting —
        // the success/error verdict haptic then follows on release.
        .buttonStyle(TouchDownFeedbackButtonStyle(enabled: selectedIndex == nil))
        .disabled(selectedIndex != nil)
        .animation(EcilyMotion.toggle, value: selectedIndex)
    }
}
