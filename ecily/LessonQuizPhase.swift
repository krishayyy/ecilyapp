//
//  LessonQuizPhase.swift
//  ecily
//
//  Quiz phase container + enhanced answer button + confetti particle.
//  Extracted from LessonView.swift (pure relocation — no behavior change).
//

import SwiftUI

// MARK: - Quiz Phase

struct QuizPhaseView: View {
    let world: World
    let lesson: Lesson
    let quiz: [QuizQuestion]
    @Binding var currentQuiz: Int
    @Binding var selectedAnswer: Int?
    @Binding var isAnswerRevealed: Bool
    @Binding var correctAnswers: Int
    @Binding var hearts: Int
    @Binding var showWrong: Bool
    let onNext: () -> Void
    let onAskCily: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50) }

    // Shuffled options per question — keyed by currentQuiz index
    @State private var shuffledOptions: [String] = []
    @State private var shuffledCorrectIndex: Int = 0

    @State private var celebrateScale: CGFloat = 1.0
    @State private var correctCardIndex: Int? = nil
    @State private var wrongCardIndex: Int? = nil
    @State private var consecutiveCorrect = 0
    @State private var heartPulse = false

    var question: QuizQuestion { quiz[currentQuiz] }
    var isCorrect: Bool { selectedAnswer == shuffledCorrectIndex }

    private func refreshShuffle() {
        guard currentQuiz < quiz.count else { return }
        let q = quiz[currentQuiz]
        let indexed = q.options.enumerated().map { ($0, $1) }
        let shuffled = indexed.shuffled()
        shuffledOptions = shuffled.map { $0.1 }
        shuffledCorrectIndex = shuffled.firstIndex(where: { $0.0 == q.correctIndex }) ?? q.correctIndex
    }

    var onCorrectAnswer: (() -> Void)? = nil

    var cilyExpression: CilyExpression {
        guard isAnswerRevealed else { return .thinking }
        return isCorrect ? .celebrating : .worried
    }

    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    Spacer().frame(height: 100)

                    // (Quiz-local progress row removed — the segmented HUD above
                    // already shows position; duplicated chrome reads indie.)

                    VStack(spacing: 16) {
                        CilyMascotView(size: 70, expression: cilyExpression)
                            .scaleEffect(celebrateScale)

                        Text(question.question)
                            .font(EcilyDesign.Fonts.display(21, weight: .black))
                            .foregroundColor(textPrimary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                            .padding(.horizontal, 4)
                    }
                    .padding(.horizontal, 20)

                    VStack(spacing: 10) {
                        ForEach(Array(shuffledOptions.enumerated()), id: \.element) { index, option in
                            EnhancedAnswerButton(
                                text: option, index: index,
                                selected: selectedAnswer == index,
                                isRevealed: isAnswerRevealed,
                                isCorrect: index == shuffledCorrectIndex,
                                world: world,
                                showParticles: correctCardIndex == index,
                                shakeCard: wrongCardIndex == index
                            ) {
                                guard !isAnswerRevealed else { return }
                                handleAnswer(index)
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    if !isAnswerRevealed {
                        Button(action: onAskCily) {
                            HStack(spacing: 5) {
                                Image(systemName: "bubble.left.fill")
                                    .font(.system(size: 11, weight: .semibold))
                                Text("Ask Cily for a hint")
                                    .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                            }
                            .foregroundColor(world.accentColor.opacity(0.75))
                        }
                        .buttonStyle(SoftPressStyle())
                        .padding(.top, 4)
                        .padding(.horizontal, 20)
                    }

                    Spacer().frame(height: isAnswerRevealed ? 270 : 100)
                }
            }

            // Explanation panel slides up from bottom
            if isAnswerRevealed {
                VStack {
                    Spacer()
                    QuizExplanationPanel(
                        isCorrect: isCorrect,
                        explanation: question.explanation,
                        world: world,
                        currentQuiz: currentQuiz,
                        totalQuiz: quiz.count,
                        onNext: {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            onNext()
                        },
                        onAskCily: { onAskCily() }
                    )
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .onAppear { refreshShuffle() }
        .onChange(of: currentQuiz) { _, _ in refreshShuffle() }
    }

    private func handleAnswer(_ index: Int) {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        selectedAnswer = index
        withAnimation(EcilyMotion.transition) { isAnswerRevealed = true }

        if index == shuffledCorrectIndex {
            correctAnswers += 1
            consecutiveCorrect += 1

            // Progressive haptics — harder the longer the streak
            let hapticStyle: UIImpactFeedbackGenerator.FeedbackStyle = consecutiveCorrect >= 3 ? .heavy : .medium
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                UIImpactFeedbackGenerator(style: hapticStyle).impactOccurred()
                if consecutiveCorrect >= 3 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    }
                }
            }

            correctCardIndex = index
            // Cily springs up then settles
            withAnimation(.spring(response: 0.28, dampingFraction: 0.68)) { celebrateScale = 1.30 }
            withAnimation(.spring(response: 0.40, dampingFraction: 0.76).delay(0.22)) { celebrateScale = 1.0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { correctCardIndex = nil }

            // Full-screen confetti burst
            onCorrectAnswer?()

        } else {
            consecutiveCorrect = 0
            hearts = max(0, hearts - 1)

            // Double haptic for wrong
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            }

            wrongCardIndex = index
            withAnimation(.easeIn(duration: 0.10)) { showWrong = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                withAnimation(.easeOut(duration: 0.35)) { showWrong = false }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) { wrongCardIndex = nil }

            // Urgent pulse when down to last heart
            if hearts == 1 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.68)) { heartPulse = true }
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.72).delay(0.2)) { heartPulse = false }
                    UINotificationFeedbackGenerator().notificationOccurred(.warning)
                }
            }
        }
    }
}

// MARK: - Enhanced Answer Button

private struct EnhancedAnswerButton: View {
    let text: String
    let index: Int
    let selected: Bool
    let isRevealed: Bool
    let isCorrect: Bool
    let world: World
    let showParticles: Bool
    let shakeCard: Bool
    let onTap: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var surface: Color  { isDark ? EcilyDesign.Colors.darkSurface : Color(hex: "#EEECEA") }
    private var border: Color   { isDark ? EcilyDesign.Colors.darkBorder  : EcilyDesign.Colors.lightBorder }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50) }

    @State private var shakeOffset: CGFloat = 0
    @State private var greenGlow: Bool = false
    @State private var particles: [ConfettiParticle] = []

    private let letters = ["A", "B", "C", "D"]

    // Whether this card is a "loser" — revealed, not correct, not the one the user picked
    private var isEliminated: Bool { isRevealed && !isCorrect && !selected }

    var bgColor: Color {
        if !isRevealed { return selected ? world.accentColor.opacity(0.15) : surface }
        if isCorrect   { return EcilyDesign.Colors.success.opacity(0.2) }
        if selected    { return EcilyDesign.Colors.error.opacity(0.15) }
        return surface  // eliminated: keep normal surface, overall opacity dims the card
    }

    var borderColor: Color {
        if !isRevealed { return selected ? world.accentColor.opacity(0.6) : border }
        if isCorrect   { return EcilyDesign.Colors.success }
        if selected    { return EcilyDesign.Colors.error }
        return border
    }

    var cardScale: CGFloat {
        if !isRevealed && selected { return 1.01 }
        return 1.0
    }

    var body: some View {
        ZStack {
            // Green glow behind card for correct answer
            if greenGlow {
                RoundedRectangle(cornerRadius: 16)
                    .fill(EcilyDesign.Colors.success.opacity(0.15))
                    .blur(radius: 8)
                    .padding(-4)
            }

            Button(action: onTap) {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(bgColor)
                            .frame(width: 34, height: 34)
                            .overlay(Circle().stroke(borderColor, lineWidth: 1.5))

                        if isRevealed && isCorrect {
                            Image(systemName: "checkmark")
                                .font(EcilyDesign.Fonts.display(13, weight: .black))
                                .foregroundColor(EcilyDesign.Colors.success)
                        } else if isRevealed && selected && !isCorrect {
                            Image(systemName: "xmark")
                                .font(EcilyDesign.Fonts.display(13, weight: .black))
                                .foregroundColor(EcilyDesign.Colors.error)
                        } else {
                            Text(letters[min(index, 3)])
                                .font(EcilyDesign.Fonts.display(13, weight: .black))
                                .foregroundColor(selected ? world.accentColor : textSecondary)
                        }
                    }

                    Text(text)
                        .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                        .foregroundColor(
                            isRevealed && isCorrect ? EcilyDesign.Colors.success :
                            isRevealed && selected  ? EcilyDesign.Colors.error : textPrimary
                        )
                        .multilineTextAlignment(.leading)

                    Spacer()

                    // Trailing icon for revealed state
                    if isRevealed && isCorrect {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(EcilyDesign.Colors.success)
                            .font(EcilyDesign.Fonts.display(18))
                    } else if isRevealed && selected && !isCorrect {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(EcilyDesign.Colors.error)
                            .font(EcilyDesign.Fonts.display(18))
                    }
                }
                .padding(16)
                .frame(minHeight: 60)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(bgColor)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(borderColor, lineWidth: 1.5))
                )
            }
            .buttonStyle(PressableButtonStyle())
            .scaleEffect(cardScale)
            .offset(x: shakeOffset)
            .opacity(isEliminated ? 0.38 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.75), value: isRevealed)
            .animation(.spring(response: 0.3, dampingFraction: 0.75), value: selected)

            // Confetti particles for correct answer
            ForEach(particles) { p in
                Circle()
                    .fill(world.accentColor)
                    .frame(width: p.size, height: p.size)
                    .offset(x: p.x, y: p.y)
                    .opacity(p.opacity)
            }
        }
        .onChange(of: showParticles) { _, show in
            if show { triggerCorrectEffect() }
        }
        .onChange(of: shakeCard) { _, shake in
            if shake { triggerShakeEffect() }
        }
    }

    private func triggerCorrectEffect() {
        withAnimation(.spring(response: 0.15, dampingFraction: 0.70)) { greenGlow = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.easeOut(duration: 0.25)) { greenGlow = false }
        }
        // 12 particles, wide spread
        particles = (0..<12).map { _ in ConfettiParticle() }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            for i in particles.indices {
                particles[i].y = -CGFloat.random(in: 50...110)
                particles[i].x = CGFloat.random(in: -55...55)
                particles[i].opacity = 0
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { particles = [] }
    }

    private func triggerShakeEffect() {
        let sequence: [CGFloat] = [0, -8, 8, -6, 6, -4, 4, 0]
        var delay: Double = 0
        for offset in sequence {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.easeInOut(duration: 0.05)) { shakeOffset = offset }
            }
            delay += 0.05
        }
    }
}

private struct ConfettiParticle: Identifiable {
    let id = UUID()
    let size: CGFloat = CGFloat.random(in: 5...9)
    var x: CGFloat = 0
    var y: CGFloat = 0
    var opacity: Double = 1.0
}
