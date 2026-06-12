//
//  LessonView.swift
//  ecily
//
//  Professional-grade lesson UI — multi-segment HUD, asymmetric transitions,
//  polished intro/example/quiz/completion slides, simulator integration.
//

import SwiftUI
import StoreKit

// MARK: - Lesson View

struct LessonView: View {
    @EnvironmentObject var userVM: UserViewModel
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme
    let world: World
    let lesson: Lesson
    let onWillNavigateNext: (() -> Void)?

    init(world: World, lesson: Lesson, onWillNavigateNext: (() -> Void)? = nil) {
        self.world = world
        self.lesson = lesson
        self.onWillNavigateNext = onWillNavigateNext
    }

    private var nextLesson: Lesson? {
        guard let idx = world.lessons.firstIndex(where: { $0.id == lesson.id }),
              idx + 1 < world.lessons.count else { return nil }
        return world.lessons[idx + 1]
    }

    private var isDark: Bool { colorScheme == .dark }
    private var bg: Color       { isDark ? EcilyDesign.Colors.darkBase    : EcilyDesign.Colors.lightBase }
    private var cardBg: Color   { isDark ? EcilyDesign.Colors.darkCard    : Color.white }
    private var surface: Color  { isDark ? EcilyDesign.Colors.darkSurface : Color(hex: "#EEECEA") }
    private var border: Color   { isDark ? EcilyDesign.Colors.darkBorder  : EcilyDesign.Colors.lightBorder }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50) }
    private var textTertiary: Color  { isDark ? .white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.30) }

    @State private var phase: LessonPhase = .cinematic
    @State private var currentSlide = 0
    @State private var currentQuiz = 0
    @State private var selectedAnswer: Int? = nil
    @State private var isAnswerRevealed = false
    @State private var correctAnswers = 0
    @State private var showConfetti = false
    @State private var slideDirection: Int = 1
    @State private var hearts = 3
    @State private var showWrong = false
    @State private var showSimulator = false
    @State private var showGameOver = false
    @State private var quizEpoch = 0   // Bumps on retry to force QuizPhaseView re-creation (fresh shuffle + clean state)
    @State private var showCilyChat = false
    @EnvironmentObject private var weeklyStore: WeeklyChallengesStore
    @StateObject private var engine = PersonalizationEngine.shared

    enum LessonPhase: Equatable {
        case cinematic, learning, quiz, reward
    }

    // The fact-checked bank is authoritative; AI-generated questions only fill
    // in when the bank and the embedded quiz have nothing for this lesson
    // (mirrors InteractiveLessonEngine.activeQuiz precedence).
    private var activeQuiz: [QuizQuestion] {
        let bank = LessonQuizBank.quiz(for: lesson.id)
        if !bank.isEmpty { return bank }
        if !lesson.quiz.isEmpty { return lesson.quiz }
        if let ai = engine.currentLessonContent?.quizQuestions, !ai.isEmpty {
            return ai.map {
                QuizQuestion(id: UUID().uuidString, question: $0.question,
                             options: $0.options, correctIndex: $0.correctIndex,
                             explanation: $0.explanation, difficulty: .medium)
            }
        }
        return []
    }

    // Dynamically generated slides — AI-personalized when available, static fallback
    private var generatedSlides: [DynamicSlide] {
        let name = userVM.user?.name.components(separatedBy: " ").first ?? ""
        return LessonSlideEngine.build(
            lesson: lesson, world: world,
            ageGroup: userVM.user?.ageGroup ?? .midTeen,
            firstName: name,
            personalized: engine.currentLessonContent,
            explanationStyle: userVM.user?.explanationStyle ?? .normal,
            primaryGoal: userVM.user?.goals.first?.rawValue,
            moneySituation: userVM.user?.moneySituation
        )
    }

    private var totalSegments: Int {
        generatedSlides.count + activeQuiz.count
    }

    private var currentSegmentIndex: Int {
        switch phase {
        case .cinematic: return 0
        case .learning:  return currentSlide
        case .quiz:      return generatedSlides.count + currentQuiz
        case .reward:    return totalSegments
        }
    }

    /// Best-effort text representation of what the student is looking at right now.
    /// Used to give Cily context when chat opens from inside a lesson.
    private var currentSlideTextForContext: String {
        switch phase {
        case .learning:
            if currentSlide < generatedSlides.count {
                return describeSlide(generatedSlides[currentSlide])
            }
            return lesson.title
        case .quiz:
            if currentQuiz < activeQuiz.count {
                return "Quiz question: \(activeQuiz[currentQuiz].question)"
            }
            return lesson.title
        default:
            return lesson.title
        }
    }

    /// Convert a DynamicSlide enum case into a readable string for Cily's context.
    private func describeSlide(_ slide: DynamicSlide) -> String {
        switch slide {
        case .hook(let t, let fact, _, _):
            return "Hook — \(t): \(fact)"
        case .whyItMatters(let r):
            return "Why it matters: \(r)"
        case .concept(let t, let body, _):
            return "\(t) — \(body)"
        case .visual(_, let caption):
            return "Visual: \(caption)"
        case .example(let label, let body):
            return "\(label): \(body)"
        case .mythBuster(let myth, let truth):
            return "Myth: \(myth) — Truth: \(truth)"
        case .reflection(let q, _, _, _):
            return "Reflection question: \(q)"
        case .keyTakeaway(let body, _, _):
            return "Key takeaway: \(body)"
        case .actionStep(let steps):
            return "Action steps: \(steps.joined(separator: "; "))"
        case .interactivePrompt(_, let label):
            return "Interactive prompt: \(label)"
        case .story(let stage):
            return stage.contextDescription
        }
    }

    var body: some View {
        ZStack {
            world.lessonBackground(isDark: isDark).ignoresSafeArea()
            RadialGradient(
                colors: [world.accentColor.opacity(isDark ? 0.12 : 0.08), .clear],
                center: .center, startRadius: 0, endRadius: 300
            )
            .ignoresSafeArea()

            switch phase {
            case .cinematic:
                CinematicIntroView(world: world, lesson: lesson) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                        slideDirection = 1
                        phase = .learning
                    }
                }
                .transition(slideTransition)

            case .learning:
                LearningPhaseView(
                    world: world, lesson: lesson,
                    currentSlide: $currentSlide,
                    direction: slideDirection,
                    slides: generatedSlides,
                    showSimulator: $showSimulator,
                    hearts: $hearts,
                    onAskCily: { UIImpactFeedbackGenerator(style: .medium).impactOccurred(); showCilyChat = true }
                ) { advanceLearning() }
                .transition(slideTransition)

            case .quiz:
                QuizPhaseView(
                    world: world, lesson: lesson,
                    quiz: activeQuiz,
                    currentQuiz: $currentQuiz,
                    selectedAnswer: $selectedAnswer,
                    isAnswerRevealed: $isAnswerRevealed,
                    correctAnswers: $correctAnswers,
                    hearts: $hearts,
                    showWrong: $showWrong,
                    onNext: { advanceQuiz() },
                    onAskCily: { UIImpactFeedbackGenerator(style: .medium).impactOccurred(); showCilyChat = true },
                    // Per-question celebration stays local to the answer button —
                    // full-screen confetti is reserved for the end-of-lesson reward
                    onCorrectAnswer: { weeklyStore.bump(.quizAccuracy) }
                )
                .id(quizEpoch)   // Retry bumps quizEpoch → fresh @State (shuffles options + clears consecutiveCorrect)
                .transition(slideTransition)

            case .reward:
                RewardPhaseView(
                    world: world, lesson: lesson,
                    nextLesson: nextLesson,
                    correctAnswers: correctAnswers,
                    totalQuestions: activeQuiz.count,
                    showConfetti: $showConfetti,
                    onWillNavigateNext: onWillNavigateNext,
                    onComplete: {
                    weeklyStore.bump(.completeLessons)
                    if let streak = userVM.user?.streak { weeklyStore.setExact(.streakDays, value: streak) }
                    Task {
                        await userVM.markLessonComplete(
                            lessonID: lesson.id, worldID: world.id,
                            xp: lesson.xpReward, coins: lesson.coinReward
                        )
                        let acc = activeQuiz.isEmpty
                            ? 100
                            : Int(Double(correctAnswers) / Double(activeQuiz.count) * 100)
                        EcilyEvent.lessonCompleted(
                            worldID: world.id, lessonID: lesson.id,
                            xp: lesson.xpReward, accuracy: acc
                        )
                        let notif = UINotificationFeedbackGenerator()
                        notif.notificationOccurred(.success)
                        let impact = UIImpactFeedbackGenerator(style: .heavy)
                        impact.impactOccurred()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            impact.impactOccurred(intensity: 0.5)
                        }
                        let accuracy = activeQuiz.isEmpty
                            ? 100
                            : Int(Double(correctAnswers) / Double(activeQuiz.count) * 100)
                        // Only prompt for review after 3+ lessons at 80%+ accuracy.
                        // Apple rejects apps that request reviews too eagerly.
                        let completedCount = userVM.user?.completedLessons.count ?? 0
                        let reviewMilestones = [3, 10, 25]
                        if accuracy >= 80,
                           reviewMilestones.contains(completedCount),
                           let scene = UIApplication.shared.connectedScenes
                               .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
                            SKStoreReviewController.requestReview(in: scene)
                        }
                        dismiss()
                        }
                    },
                    onRetry: {
                        // Re-run the quiz from a clean slate (quizEpoch reshuffles).
                        correctAnswers = 0
                        currentQuiz = 0
                        selectedAnswer = nil
                        isAnswerRevealed = false
                        hearts = 3
                        quizEpoch += 1
                        showConfetti = false
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            slideDirection = -1
                            phase = .quiz
                        }
                    },
                    onExit: { dismiss() }
                )
                .transition(slideTransition)
            }

            // HUD
            if phase == .learning || phase == .quiz {
                VStack {
                    SegmentedLessonHUD(
                        world: world,
                        totalSegments: totalSegments,
                        currentSegment: currentSegmentIndex,
                        hearts: hearts,
                        onClose: { dismiss() }
                    )
                    Spacer()
                }
            }

            // Loading pill — shown during cinematic while AI personalizes content
            if phase == .cinematic && engine.isLoadingLesson {
                VStack {
                    Spacer()
                    HStack(spacing: 8) {
                        ProgressView().tint(world.accentColor)
                        Text("Cily is making this lesson yours…")
                            .font(EcilyDesign.Fonts.display(13, weight: .medium))
                            .foregroundColor(isDark ? .white.opacity(0.7) : Color(hex: "#1A1A1A").opacity(0.65))
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(Capsule().fill(isDark ? Color.black.opacity(0.45) : Color.white.opacity(0.80)))
                    .shadow(color: .black.opacity(isDark ? 0 : 0.08), radius: 8, y: 2)
                    .padding(.bottom, 40)
                }
                .allowsHitTesting(false)
                .transition(.opacity)
                .animation(.easeInOut(duration: 0.4), value: engine.isLoadingLesson)
            }

            if showConfetti {
                ConfettiView(palette: [world.accentColor, EcilyDesign.Colors.gold, world.secondaryColor])
                    .ignoresSafeArea().allowsHitTesting(false)
            }
            if showWrong {
                // Edge vignette pulse in the brand error color — card shake +
                // vignette + error haptic is the complete, restrained trio
                RadialGradient(
                    colors: [.clear, EcilyDesign.Colors.error.opacity(0.22)],
                    center: .center, startRadius: 180, endRadius: 500
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .transition(.opacity)
            }
            if showGameOver {
                gameOverOverlay
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: phase)
        .onChange(of: hearts) { _, newVal in
            if newVal == 0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                    withAnimation(EcilyMotion.cinematic) {
                        showGameOver = true
                    }
                }
            }
        }
        .sheet(isPresented: $showSimulator) {
            InteractiveTypeSheet(type: lesson.interactiveType ?? .quickPractice, world: world, lessonID: lesson.id)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
        .sheet(isPresented: $showCilyChat) {
            LessonCilyChatSheet(
                worldName: world.name,
                lessonTitle: lesson.title,
                currentSlideText: currentSlideTextForContext
            )
            .environmentObject(userVM)
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(32)
            .presentationDetents([.medium, .large])
            .presentationBackgroundInteraction(.disabled)
        }
        .onChange(of: showSimulator) { _, shown in
            if shown {
                let t = lesson.interactiveType ?? .quickPractice
                EcilyEvent.simulatorOpened(type: t.rawValue, worldID: world.id)
            }
        }
        .onAppear {
            EcilyEvent.lessonStarted(worldID: world.id, lessonID: lesson.id)
            Task { await userVM.setCurrentLesson(lessonID: lesson.id, worldID: world.id) }
            Task {
                if let user = userVM.user {
                    await engine.loadLessonContent(lesson: lesson, world: world, user: user)
                }
            }
        }
        .onDisappear {
            Task { await userVM.setCurrentLesson(lessonID: nil, worldID: nil) }
        }
    }

    private var gameOverOverlay: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
                .transition(.opacity)
            VStack(spacing: 20) {
                Image(systemName: "heart.slash.fill")
                    .font(EcilyDesign.Fonts.display(48, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .symbolRenderingMode(.hierarchical)
                Text("Out of hearts")
                    .font(EcilyDesign.Fonts.display(24, weight: .bold))
                    .foregroundColor(textPrimary)
                Text("No worries — let's try the quiz again.")
                    .font(EcilyDesign.Fonts.display(15, weight: .regular))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                        hearts = 3
                        currentQuiz = 0
                        correctAnswers = 0      // Bug: was carrying over from failed run → wrong final accuracy
                        selectedAnswer = nil
                        isAnswerRevealed = false
                        showGameOver = false
                        quizEpoch += 1          // Force QuizPhaseView reshuffle even if currentQuiz stays at 0
                    }
                } label: {
                    Text("Try Again")
                        .font(EcilyDesign.Fonts.display(17, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Capsule().fill(world.accentColor))
                        .shadow(color: world.accentColor.opacity(0.45), radius: 14, y: 5)
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.top, 8)
            }
            .padding(28)
            .frame(maxWidth: 320)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(.regularMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(EcilyDesign.Colors.error.opacity(0.15), lineWidth: 1)
                    )
            )
            .transition(.scale(scale: 0.92).combined(with: .opacity))
        }
    }

    private var slideTransition: AnyTransition {
        .asymmetric(
            insertion: .move(edge: slideDirection >= 0 ? .trailing : .leading).combined(with: .opacity),
            removal:   .move(edge: slideDirection >= 0 ? .leading  : .trailing).combined(with: .opacity)
        )
    }

    private func advanceLearning() {
        if currentSlide < generatedSlides.count - 1 {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                slideDirection = 1; currentSlide += 1
            }
        } else if activeQuiz.isEmpty {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                slideDirection = 1; phase = .reward; showConfetti = true
            }
        } else {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                slideDirection = 1; phase = .quiz
            }
        }
    }

    private func advanceQuiz() {
        if currentQuiz < activeQuiz.count - 1 {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                slideDirection = 1; currentQuiz += 1
                selectedAnswer = nil; isAnswerRevealed = false
            }
        } else {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                slideDirection = 1; phase = .reward; showConfetti = true
            }
        }
    }
}

// MARK: - Segmented HUD

private struct SegmentedLessonHUD: View {
    let world: World
    let totalSegments: Int
    let currentSegment: Int
    let hearts: Int
    let onClose: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50) }
    private var textTertiary: Color  { isDark ? .white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.30) }

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(EcilyDesign.Fonts.display(13, weight: .bold))
                    .foregroundColor(textSecondary)
                    .frame(width: 34, height: 34)
                    .background(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                    .clipShape(Circle())
            }
            .accessibilityLabel("Close lesson")

            // Flat fills, world accent, no gradients or glows — completed solid,
            // current at 35%, upcoming neutral
            HStack(spacing: 4) {
                ForEach(0..<max(totalSegments, 1), id: \.self) { i in
                    Capsule()
                        .fill(i < currentSegment
                              ? world.accentColor
                              : i == currentSegment
                                ? world.accentColor.opacity(0.35)
                                : (isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.10)))
                        .frame(height: 5)
                        .animation(EcilyMotion.fill, value: currentSegment)
                }
            }

            Text("\(min(currentSegment + 1, totalSegments)) / \(totalSegments)")
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .foregroundColor(textTertiary)
                .monospacedDigit()
                .frame(minWidth: 36, alignment: .trailing)

            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { i in
                    Image(systemName: i < hearts ? "heart.fill" : "heart")
                        .font(EcilyDesign.Fonts.display(11))
                        .foregroundColor(i < hearts ? EcilyDesign.Colors.error : textTertiary)
                        .animation(.spring(response: 0.3, dampingFraction: 0.72), value: hearts)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)   // container respects the safe area — no hardcoded status-bar offset
        .padding(.bottom, 12)
        .background(
            LinearGradient(
                colors: [world.lessonBackground(isDark: isDark), world.lessonBackground(isDark: isDark).opacity(0)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }
}

// MARK: - Cinematic Intro

struct CinematicIntroView: View {
    let world: World
    let lesson: Lesson
    let onComplete: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50) }

    @State private var titleScale: CGFloat = 0.94
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var iconScale: CGFloat = 0.92
    @State private var iconOffset: CGFloat = 14
    @State private var iconOpacity: Double = 0
    @State private var bgOpacity: Double = 0
    @State private var btnOpacity: Double = 0
    @State private var glowPulse = false

    var body: some View {
        ZStack {
            WorldCinematicBackground(world: world).opacity(bgOpacity)

            VStack(spacing: 0) {
                Spacer()

                // Glowing world icon
                ZStack {
                    Circle()
                        .fill(world.accentColor.opacity(glowPulse ? 0.22 : 0.10))
                        .frame(width: 130, height: 130)
                        .blur(radius: 20)
                        .animation(
                            EcilyMotion.adapted(.easeInOut(duration: 2).repeatForever(autoreverses: true), reduceMotion: reduceMotion),
                            value: glowPulse
                        )

                    Circle()
                        .fill(world.accentColor.opacity(0.14))
                        .frame(width: 100, height: 100)
                        .overlay(
                            Circle()
                                .strokeBorder(world.accentColor.opacity(0.35), lineWidth: 1.5)
                        )

                    Image(systemName: world.icon)
                        .font(EcilyDesign.Fonts.display(40, weight: .semibold))
                        .foregroundColor(world.accentColor)
                        .symbolRenderingMode(.hierarchical)
                        .shadow(color: world.accentColor.opacity(0.18), radius: 6)
                }
                .scaleEffect(iconScale)
                .offset(y: iconOffset)
                .opacity(iconOpacity)
                .padding(.bottom, 32)

                Text(lesson.id.components(separatedBy: "_").last?.uppercased() ?? "")
                    .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                    .foregroundColor(world.accentColor.opacity(0.7))
                    .tracking(2)
                    .opacity(subtitleOpacity)

                Text(lesson.title)
                    .font(EcilyDesign.Fonts.display(34, weight: .black))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                    .shadow(color: world.accentColor.opacity(isDark ? 0.4 : 0.15), radius: 20)
                    .scaleEffect(titleScale)
                    .opacity(titleOpacity)
                    .padding(.horizontal, 32)
                    .padding(.top, 8)

                Text(lesson.subtitle)
                    .font(EcilyDesign.Fonts.display(16, weight: .medium))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .opacity(subtitleOpacity)
                    .padding(.top, 8)
                    .padding(.horizontal, 32)

                Spacer()

                Button(action: {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    onComplete()
                }) {
                    HStack(spacing: 10) {
                        Text("Start")
                            .font(EcilyDesign.Fonts.display(17, weight: .bold))
                        Image(systemName: "arrow.right")
                            .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Capsule().fill(world.accentColor))
                    .shadow(color: world.accentColor.opacity(0.45), radius: 14, y: 5)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(btnOpacity)
                .buttonStyle(PressableButtonStyle())
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8))                                             { bgOpacity = 1 }
            withAnimation(.spring(response: 0.7, dampingFraction: 0.76).delay(0.3))          { iconScale = 1; iconOffset = 0; iconOpacity = 1 }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.76).delay(0.6))          { titleScale = 1; titleOpacity = 1 }
            withAnimation(.easeOut(duration: 0.5).delay(0.9))                         { subtitleOpacity = 1 }
            withAnimation(.easeOut(duration: 0.5).delay(1.2))                         { btnOpacity = 1 }
            // Reduce motion: settles into a static glow instead of pulsing
            withAnimation(
                EcilyMotion.adapted(.easeInOut(duration: 2).repeatForever(autoreverses: true).delay(0.5), reduceMotion: reduceMotion)
            ) { glowPulse = true }
        }
    }
}

// MARK: - World Cinematic Background

struct WorldCinematicBackground: View {
    let world: World
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var isDark: Bool { colorScheme == .dark }
    @State private var buildingOffset: CGFloat = 100
    @State private var glowPulse = false

    var body: some View {
        ZStack {
            world.lessonBackground(isDark: isDark).ignoresSafeArea()
            RadialGradient(
                colors: [world.accentColor.opacity(glowPulse ? (isDark ? 0.20 : 0.12) : (isDark ? 0.10 : 0.06)), .clear],
                center: .center, startRadius: 0, endRadius: 300
            )
            .ignoresSafeArea()
            .animation(
                EcilyMotion.adapted(.easeInOut(duration: 2).repeatForever(autoreverses: true), reduceMotion: reduceMotion),
                value: glowPulse
            )

            switch world.sceneType {
            case .wallStreet:
                NYCSkylineView(accentColor: world.accentColor, isDark: isDark).offset(y: buildingOffset)
            case .cryptoZone:
                CryptoGridView(accentColor: world.accentColor)
            default:
                GenericWorldBG(accentColor: world.accentColor)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 1.2, dampingFraction: 0.8)) { buildingOffset = 0 }
            // Reduce motion: settles into a static glow instead of pulsing
            withAnimation(
                EcilyMotion.adapted(.easeInOut(duration: 2).repeatForever(autoreverses: true), reduceMotion: reduceMotion)
            ) { glowPulse = true }
        }
    }
}

// MARK: - NYC Skyline

struct NYCSkylineView: View {
    let accentColor: Color
    let isDark: Bool
    private let buildings: [(CGFloat, CGFloat)] = [
        (30, 180), (45, 250), (25, 150), (55, 320), (35, 200),
        (40, 280), (20, 120), (60, 350), (30, 160), (50, 290),
        (35, 220), (45, 260), (25, 140), (55, 300), (40, 190)
    ]
    var body: some View {
        GeometryReader { _ in
            ZStack(alignment: .bottom) {
                HStack(alignment: .bottom, spacing: 2) {
                    ForEach(Array(buildings.enumerated()), id: \.offset) { _, b in
                        Rectangle()
                            .fill(LinearGradient(
                                colors: isDark
                                    ? [Color(hex: "#0D1B3E"), Color(hex: "#050F1A")]
                                    : [Color(hex: "#7A8FA0"), Color(hex: "#5A7080")],
                                startPoint: .top, endPoint: .bottom
                            ))
                            .frame(width: b.0, height: b.1)
                            .overlay(WindowsOverlay(color: accentColor, isDark: isDark))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .bottom)

                StockTickerStrip()
                    .frame(maxWidth: .infinity).frame(height: 24)
                    .background(isDark ? Color(hex: "#050F0A").opacity(0.9) : Color(hex: "#0F1A28").opacity(0.88))
                    .offset(y: -24)
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .ignoresSafeArea()
    }
}

/// Looping marquee stock ticker — SF Symbol triangles, gainers in success,
/// losers in error. Holds still under reduce motion.
private struct StockTickerStrip: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var contentWidth: CGFloat = 0
    @State private var scroll = false

    private let entries: [(symbol: String, change: Double)] = [
        ("AAPL", 2.3), ("META", -0.8), ("NVDA", 5.1),
        ("TSLA", 1.4), ("GOOGL", -0.3), ("MSFT", 1.9)
    ]

    var body: some View {
        HStack(spacing: 0) {
            tickerContent
                .background(
                    GeometryReader { geo in
                        Color.clear.onAppear { contentWidth = geo.size.width }
                    }
                )
            tickerContent
        }
        .offset(x: scroll ? -contentWidth : 0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipped()
        .onChange(of: contentWidth) { _, w in
            guard w > 0, !reduceMotion, !scroll else { return }
            withAnimation(.linear(duration: 18).repeatForever(autoreverses: false)) {
                scroll = true
            }
        }
    }

    private var tickerContent: some View {
        HStack(spacing: 16) {
            ForEach(entries, id: \.symbol) { entry in
                HStack(spacing: 3) {
                    Image(systemName: entry.change >= 0 ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill")
                        .font(.system(size: 7, weight: .bold))
                    Text("\(entry.symbol) \(entry.change >= 0 ? "+" : "")\(String(format: "%.1f", entry.change))%")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                }
                .foregroundColor(entry.change >= 0 ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
            }
        }
        .padding(.horizontal, 8)
        .fixedSize()
    }
}

struct WindowsOverlay: View {
    let color: Color
    let isDark: Bool
    var body: some View {
        GeometryReader { geo in
            let cols = max(1, Int(geo.size.width / 8))
            let rows = max(1, Int(geo.size.height / 12))
            VStack(spacing: 4) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: 4) {
                        ForEach(0..<cols, id: \.self) { col in
                            let isLit = (row * 7 + col * 13) % 3 != 0
                            // Daytime: very dim windows; night: bright glow
                            let base: Double = isDark ? 0.4 : 0.12
                            let opacity = isLit ? Double((row * 3 + col * 5) % 5) * 0.1 + base : 0.0
                            Rectangle().fill(color.opacity(opacity)).frame(width: 3, height: 4)
                        }
                    }
                }
            }
            .padding(4)
        }
    }
}

struct CryptoGridView: View {
    let accentColor: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false
    private let nodeOffsets: [(CGFloat, CGFloat)] = [
        (-120, -180), (80, -150), (-60, -80), (130, 20),
        (-140, 60), (50, 140), (-30, 200), (110, -40)
    ]
    private let nodeSizes: [CGFloat] = [8, 12, 6, 14, 10, 7, 13, 9]
    var body: some View {
        ZStack {
            GeometryReader { geo in
                ForEach(0..<10, id: \.self) { i in
                    Path { p in
                        p.move(to: CGPoint(x: CGFloat(i) * geo.size.width / 10, y: 0))
                        p.addLine(to: CGPoint(x: CGFloat(i) * geo.size.width / 10, y: geo.size.height))
                    }
                    .stroke(accentColor.opacity(0.08), lineWidth: 1)
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: CGFloat(i) * geo.size.height / 10))
                        p.addLine(to: CGPoint(x: geo.size.width, y: CGFloat(i) * geo.size.height / 10))
                    }
                    .stroke(accentColor.opacity(0.08), lineWidth: 1)
                }
            }
            ForEach(0..<8, id: \.self) { i in
                Circle()
                    .fill(accentColor.opacity(pulse ? 0.6 : 0.3))
                    .frame(width: nodeSizes[i], height: nodeSizes[i])
                    .offset(x: nodeOffsets[i].0, y: nodeOffsets[i].1)
                    .blur(radius: 2)
            }
        }
        .onAppear {
            // Reduce motion: nodes settle at full brightness, no pulsing
            withAnimation(
                EcilyMotion.adapted(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), reduceMotion: reduceMotion)
            ) { pulse = true }
        }
    }
}

struct GenericWorldBG: View {
    let accentColor: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false
    var body: some View {
        ZStack {
            ForEach(0..<5, id: \.self) { i in
                Circle()
                    .fill(accentColor.opacity(0.04))
                    .frame(width: CGFloat(100 + i * 60))
                    .scaleEffect(pulse ? 1.1 : 1.0)
                    .animation(
                        EcilyMotion.adapted(
                            .easeInOut(duration: 2 + Double(i) * 0.4).repeatForever(autoreverses: true),
                            reduceMotion: reduceMotion
                        ),
                        value: pulse
                    )
            }
        }
        // Reduce motion: circles stay at rest — no breathing scale loop
        .onAppear { if !reduceMotion { pulse = true } }
    }
}

// MARK: - Learning Phase

struct LearningPhaseView: View {
    let world: World
    let lesson: Lesson
    @Binding var currentSlide: Int
    let direction: Int
    let slides: [DynamicSlide]
    @Binding var showSimulator: Bool
    @Binding var hearts: Int
    let onAskCily: () -> Void
    let onNext: () -> Void

    @State private var simulatorOpened = false
    @State private var reflectionAnswered = false

    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    Spacer().frame(height: 100)
                    slideContent
                    Spacer().frame(height: 120)
                }
                .padding(.horizontal, 20)
            }

            VStack {
                Spacer()

                let isInteractive = { if case .interactivePrompt = currentDynamicSlide { return true }; return false }()
                let isReflection  = { if case .reflection = currentDynamicSlide { return true }; return false }()
                let isStoryChoice = { if case .story(.choice) = currentDynamicSlide { return true }; return false }()
                let blocked = (isInteractive && !simulatorOpened) || ((isReflection || isStoryChoice) && !reflectionAnswered)

                // Simulator CTA — only shown on interactive prompt slide
                if case .interactivePrompt(_, let label) = currentDynamicSlide {
                    Button(action: {
                        showSimulator = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            simulatorOpened = true
                        }
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill").font(EcilyDesign.Fonts.display(13, weight: .semibold))
                            Text(label).font(EcilyDesign.Fonts.display(17, weight: .bold))
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity).frame(height: 56)
                        .background(Capsule().fill(world.accentColor))
                        .shadow(color: world.accentColor.opacity(0.45), radius: 14, y: 5)
                    }
                    .buttonStyle(PressableButtonStyle())
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                }

                // Ask Cily — always visible so students can get help at any slide
                Button(action: onAskCily) {
                    HStack(spacing: 6) {
                        CilyMascotView(size: 20, expression: .hype)
                        Text("Ask Cily")
                            .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                            .foregroundColor(world.accentColor)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(world.accentColor.opacity(0.6))
                    }
                    .padding(.horizontal, 14).padding(.vertical, 12)
                    .background(world.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(world.accentColor.opacity(0.22), lineWidth: 1))
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.horizontal, 20)
                .padding(.bottom, blocked ? 40 : 8)

                // Main continue button — hidden on interactive prompt until simulator opened,
                // hidden on reflection until answered (then reveals so user taps Next themselves)
                if !blocked {
                    Button(action: {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        simulatorOpened = false
                        reflectionAnswered = false
                        onNext()
                    }) {
                        Text(isLastSlide ? "Quiz time →" : "Makes sense →")
                            .font(EcilyDesign.Fonts.display(17, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity).frame(height: 56)
                            .background(Capsule().fill(world.accentColor))
                            .shadow(color: world.accentColor.opacity(0.45), radius: 14, y: 5)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                    .buttonStyle(PressableButtonStyle())
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: simulatorOpened)
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: reflectionAnswered)
        }
        // Swipe-to-advance gesture
        .gesture(
            DragGesture(minimumDistance: 40)
                .onEnded { val in
                    let blocked = { if case .interactivePrompt = currentDynamicSlide { return !simulatorOpened }
                                    if case .reflection = currentDynamicSlide { return true }
                                    if case .story(.choice) = currentDynamicSlide { return !reflectionAnswered }
                                    return false }()
                    if val.translation.width < -40 && !blocked {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        simulatorOpened = false
                        reflectionAnswered = false
                        onNext()
                    } else if val.translation.width > 40 && currentSlide > 0 {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            currentSlide -= 1
                        }
                    }
                }
        )
    }

    private var currentDynamicSlide: DynamicSlide {
        guard currentSlide < slides.count else {
            return slides.last ?? .keyTakeaway(body: "Keep it up!", icon: "star.fill", ageGroup: .midTeen)
        }
        return slides[currentSlide]
    }

    private var isLastSlide: Bool { currentSlide >= slides.count - 1 }

    @ViewBuilder
    private var slideContent: some View {
        switch currentDynamicSlide {
        case .hook(let title, let hookFact, _, let ageGroup):
            HookSlideView(world: world, title: title, hookFact: hookFact, ageGroup: ageGroup)
        case .whyItMatters(let reason):
            WhyItMattersSlideView(world: world, reason: reason)
        case .concept(let title, let bodyText, let firstName):
            ConceptSlideView(world: world, title: title, content: bodyText, firstName: firstName)
        case .visual(let vType, let caption):
            LessonVisualView(visualType: vType, accentColor: world.accentColor, caption: caption)
        case .example(let label, let bodyText):
            ExampleSlideView(world: world, label: label, content: bodyText)
        case .mythBuster(let myth, let truth):
            MythBusterSlideView(world: world, myth: myth, truth: truth)
        case .reflection(let question, let options, let correctIndex, let reaction):
            ReflectionSlideView(world: world, question: question, options: options, correctIndex: correctIndex, reaction: reaction, onAnswered: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    reflectionAnswered = true
                }
            }, onWrong: {
                hearts = max(0, hearts - 1)
                UINotificationFeedbackGenerator().notificationOccurred(.error)
            })
        case .keyTakeaway(let bodyText, let icon, let ageGroup):
            TakeawaySlideView(world: world, content: bodyText, icon: icon, ageGroup: ageGroup)
        case .actionStep(let steps):
            ActionStepSlideView(world: world, steps: steps)
        case .interactivePrompt(_, let label):
            InteractivePromptSlideView(world: world, label: label)
        case .story(let stage):
            StorySlideView(stage: stage, world: world, onChoiceResolved: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    reflectionAnswered = true
                }
            })
        }
    }
}

// MARK: - Why It Matters Slide

private struct WhyItMattersSlideView: View {
    let world: World
    let reason: String
    @State private var headerIn = false
    @State private var iconPulse = false
    @State private var cardIn = false
    @State private var footerIn = false
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { isDark ? .white.opacity(0.95) : Color(hex: "#1A1A1A") }
    private var cardFill: Color { isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(world.accentColor.opacity(0.14))
                        .frame(width: 26, height: 26)
                    Image(systemName: "scope")
                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                        .foregroundColor(world.accentColor)
                        .scaleEffect(iconPulse ? 1.0 : 0.4)
                        .symbolEffect(.bounce, value: headerIn)
                }
                Text("WHY THIS MATTERS")
                    .font(EcilyDesign.Fonts.display(11, weight: .black))
                    .foregroundColor(world.accentColor)
                    .tracking(2.2)
                Spacer()
            }
            .opacity(headerIn ? 1 : 0)
            .offset(y: headerIn ? 0 : -10)

            Text(reason)
                .font(EcilyDesign.Fonts.display(17, weight: .semibold))
                .foregroundColor(textPrimary)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 22)
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    // Entrance is choreographed, then the surface goes still so the words can be read
                    RoundedRectangle(cornerRadius: 20)
                        .fill(cardFill)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(world.accentColor.opacity(0.30), lineWidth: 1)
                        )
                        .shadow(color: world.accentColor.opacity(0.10), radius: 14, y: 4)
                )
                .opacity(cardIn ? 1 : 0)
                .scaleEffect(cardIn ? 1.0 : 0.94)
                .offset(y: cardIn ? 0 : 18)

            HStack(spacing: 6) {
                Circle()
                    .fill(world.accentColor)
                    .frame(width: 4, height: 4)
                Text("Personal relevance, before any teaching")
                    .font(EcilyDesign.Fonts.display(11, weight: .medium))
                    .foregroundColor(textPrimary.opacity(0.5))
                Spacer()
            }
            .opacity(footerIn ? 1 : 0)
            .offset(y: footerIn ? 0 : 6)
        }
        .onAppear {
            // Choreographed entrance, then the slide settles to static
            withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) { headerIn = true }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.72).delay(0.1)) { iconPulse = true }
            withAnimation(.spring(response: 0.55, dampingFraction: 0.78).delay(0.18)) { cardIn = true }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.42)) { footerIn = true }
        }
    }
}

// MARK: - Myth Buster Slide

private struct MythBusterSlideView: View {
    let world: World
    let myth: String
    let truth: String
    @State private var headerIn = false
    @State private var mythIn = false
    @State private var mythShake = false
    @State private var struckThrough = false
    @State private var xWiggle = false
    @State private var truthIn = false
    @State private var checkPop = false
    @State private var truthGlow = false
    @State private var truthSettled = false
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { isDark ? .white.opacity(0.95) : Color(hex: "#1A1A1A") }
    private var mythBg: Color { isDark ? Color(hex: "#3A1818").opacity(0.4) : Color(hex: "#FFE8E8") }
    private var truthBg: Color { isDark ? Color(hex: "#15301F").opacity(0.5) : Color(hex: "#E6F4EB") }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.bubble.fill")
                    .font(EcilyDesign.Fonts.display(13, weight: .bold))
                    .foregroundColor(world.accentColor)
                    .symbolEffect(.pulse, options: .nonRepeating, value: headerIn)
                Text("MYTH BUSTER")
                    .font(EcilyDesign.Fonts.display(11, weight: .black))
                    .foregroundColor(world.accentColor)
                    .tracking(2.2)
                Spacer()
            }
            .opacity(headerIn ? 1 : 0)
            .offset(y: headerIn ? 0 : -8)

            // Myth card — shakes, then text gets struck through
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "xmark.circle.fill")
                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.error)
                        .rotationEffect(.degrees(xWiggle ? -8 : 8))
                        .animation(
                            .spring(response: 0.18, dampingFraction: 0.65)
                                .repeatCount(3, autoreverses: true),
                            value: xWiggle
                        )
                    Text("THE MYTH")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.error)
                        .tracking(1.6)
                }
                Text(myth)
                    .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                    .foregroundColor(textPrimary.opacity(struckThrough ? 0.55 : 0.85))
                    .strikethrough(struckThrough, color: EcilyDesign.Colors.error)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 16).fill(mythBg))
            .scaleEffect(mythIn ? 1.0 : 0.92)
            .opacity(mythIn ? 1 : 0)
            .offset(x: mythShake ? -6 : 0)
            .animation(
                .spring(response: 0.12, dampingFraction: 0.65)
                    .repeatCount(4, autoreverses: true),
                value: mythShake
            )

            // Truth card — rises with bounce + green glow
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.success)
                        .scaleEffect(checkPop ? 1.0 : 0.4)
                        .symbolEffect(.bounce, value: checkPop)
                    Text("THE TRUTH")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.success)
                        .tracking(1.6)
                }
                Text(truth)
                    .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                // Glow peaks once on reveal, then decays to a calm static state
                RoundedRectangle(cornerRadius: 16)
                    .fill(truthBg)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                EcilyDesign.Colors.success.opacity(truthSettled ? 0.35 : (truthGlow ? 0.55 : 0.0)),
                                lineWidth: 1
                            )
                    )
                    .shadow(
                        color: EcilyDesign.Colors.success.opacity(truthSettled ? 0.12 : (truthGlow ? 0.30 : 0.0)),
                        radius: truthSettled ? 14 : (truthGlow ? 22 : 0), y: 4
                    )
            )
            .scaleEffect(truthIn ? 1.0 : 0.88)
            .opacity(truthIn ? 1 : 0)
            .offset(y: truthIn ? 0 : 24)
        }
        .onAppear {
            // 1. Header
            withAnimation(.spring(response: 0.4, dampingFraction: 0.78)) { headerIn = true }
            // 2. Myth card drops in
            withAnimation(.spring(response: 0.5, dampingFraction: 0.72).delay(0.15)) { mythIn = true }
            // 3. Myth shakes briefly
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                mythShake.toggle()
                xWiggle.toggle()
                UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
            }
            // 4. Strike through the myth
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.95) {
                withAnimation(.easeInOut(duration: 0.35)) { struckThrough = true }
            }
            // 5. Truth rises up
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.15) {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.65)) { truthIn = true }
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
            // 6. Check icon pops
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.35) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.72)) { checkPop = true }
            }
            // 7. Truth glow peaks once, then decays to static so the words can be read
            if reduceMotion {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                    truthGlow = true
                    truthSettled = true
                }
            } else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                    withAnimation(.easeOut(duration: 0.35)) { truthGlow = true }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.1) {
                    withAnimation(.easeOut(duration: 0.6)) { truthSettled = true }
                }
            }
        }
    }
}

// MARK: - Action Step Slide ("do this today")

private struct ActionStepSlideView: View {
    let world: World
    let steps: [String]
    @State private var headerIn = false
    @State private var boltZap = false
    @State private var subtitleIn = false
    @State private var stepsIn = false
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { isDark ? .white.opacity(0.95) : Color(hex: "#1A1A1A") }
    private var cardFill: Color { isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04) }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(world.accentColor.opacity(0.14))
                            .frame(width: 28, height: 28)
                        Image(systemName: "bolt.fill")
                            .font(EcilyDesign.Fonts.display(14, weight: .bold))
                            .foregroundColor(world.accentColor)
                            .rotationEffect(.degrees(boltZap ? -8 : 8))
                            .scaleEffect(boltZap ? 1.18 : 1.0)
                    }
                    Text("DO THIS TODAY")
                        .font(EcilyDesign.Fonts.display(11, weight: .black))
                        .foregroundColor(world.accentColor)
                        .tracking(2.2)
                    Spacer()
                }
                .opacity(headerIn ? 1 : 0)
                .offset(y: headerIn ? 0 : -10)

                Text("Knowledge without action is just trivia.")
                    .font(EcilyDesign.Fonts.display(13, weight: .medium))
                    .foregroundColor(textPrimary.opacity(0.55))
                    .opacity(subtitleIn ? 1 : 0)
                    .offset(y: subtitleIn ? 0 : 4)
            }

            VStack(spacing: 10) {
                ForEach(Array(steps.enumerated()), id: \.offset) { idx, step in
                    HStack(alignment: .top, spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(world.accentColor)
                                .frame(width: 28, height: 28)
                            Text("\(idx + 1)")
                                .font(EcilyDesign.Fonts.display(14, weight: .black))
                                .foregroundColor(.black)
                                .scaleEffect(stepsIn ? 1.0 : 0.4)
                        }
                        .scaleEffect(stepsIn ? 1.0 : 0.6)
                        Text(step)
                            .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                            .foregroundColor(textPrimary)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 3)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(cardFill)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(world.accentColor.opacity(stepsIn ? 0.30 : 0), lineWidth: 1)
                            )
                    )
                    .opacity(stepsIn ? 1 : 0)
                    .scaleEffect(stepsIn ? 1.0 : 0.94)
                    .offset(x: stepsIn ? 0 : -24)
                    .animation(
                        reduceMotion
                            ? .easeOut(duration: 0.18)
                            : EcilyMotion.entry(at: idx).delay(0.35),
                        value: stepsIn
                    )
                }
            }
        }
        .onAppear {
            // Header drops in
            withAnimation(.spring(response: 0.4, dampingFraction: 0.78)) { headerIn = true }

            // Bolt zaps once, then sits still
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                withAnimation(.spring(response: 0.15, dampingFraction: 0.65).repeatCount(3, autoreverses: true)) {
                    boltZap = true
                }
            }
            // Subtitle
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.15)) { subtitleIn = true }

            // Steps stagger in via EcilyMotion.entry — one haptic when the first
            // step lands, one when the last lands (no per-step haptic spam)
            stepsIn = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35 + Double(max(0, steps.count - 1)) * EcilyMotion.staggerStep) {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
        }
    }
}

private struct HookSlideView: View {
    let world: World
    let title: String
    let hookFact: String
    let ageGroup: AgeGroup
    @State private var appeared = false
    @State private var visibleWords: Int = 0

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { isDark ? .white : Color(hex: "#1A1A1A") }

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
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.1)) { appeared = true }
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

private struct ConceptSlideView: View {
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

private struct ExampleSlideView: View {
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

private struct TakeawaySlideView: View {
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
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { appeared = true }
        }
    }
}

private struct InteractivePromptSlideView: View {
    let world: World
    let label: String

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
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

private struct ReflectionSlideView: View {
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
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }

    // Shuffled at view init so answer order varies each time
    @State private var shuffledOptions: [(text: String, originalIndex: Int)] = []
    @State private var shuffledCorrectPos: Int = 0
    @State private var selectedIndex: Int? = nil
    @State private var appeared = false
    @State private var reactionVisible = false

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
            withAnimation(.spring(response: 0.5, dampingFraction: 0.75).delay(0.1)) { appeared = true }
        }
    }

    @ViewBuilder
    private func reflectionChip(i: Int, text: String) -> some View {
        let isSelected = selectedIndex == i
        let isCorrect  = i == shuffledCorrectPos
        let isRevealed = selectedIndex != nil

        Button(action: {
            guard selectedIndex == nil else { return }
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedIndex = i
            }
            if i == shuffledCorrectPos {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            } else {
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                onWrong?()   // deduct heart
            }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.3)) {
                reactionVisible = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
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
        .buttonStyle(PressableButtonStyle())
        .disabled(selectedIndex != nil)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedIndex)
    }
}

// MARK: - Premium State Insight Card

private struct PremiumStateInsightCard: View {
    let state: USState
    let world: World

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50) }

    private var fact: String {
        let facts = state.aiCoachFacts
        guard !facts.isEmpty else {
            return "\(state.displayName)'s minimum wage is $\(String(format: "%.2f", state.minimumWage))/hr."
        }
        let lower = world.id.lowercased()
        if lower.contains("tax"), let f = facts.first(where: { $0.lowercased().contains("tax") }) { return f }
        if (lower.contains("job") || lower.contains("first")),
           let f = facts.first(where: { $0.lowercased().contains("wage") || $0.lowercased().contains("permit") }) { return f }
        if lower.contains("budget"),
           let f = facts.first(where: { $0.lowercased().contains("sales") || $0.lowercased().contains("cost") }) { return f }
        return facts.randomElement() ?? facts[0]
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [world.accentColor.opacity(0.3), world.accentColor.opacity(0.1)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(world.accentColor.opacity(0.3), lineWidth: 1))
                Image(systemName: "mappin.and.ellipse")
                    .font(EcilyDesign.Fonts.display(16, weight: .bold))
                    .foregroundColor(world.accentColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("In \(state.displayName)")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .foregroundColor(world.accentColor)
                    .tracking(2)
                    .textCase(.uppercase)
                Text(fact)
                    .font(EcilyDesign.Fonts.display(14, weight: .medium))
                    .foregroundColor(textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(3)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(world.accentColor.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(
                            LinearGradient(
                                colors: [world.accentColor.opacity(0.4), world.accentColor.opacity(0.1)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.2
                        )
                )
        )
    }
}

// MARK: - Cily Speech Bubble

struct CilySpeechBubble: View {
    let world: World
    let expression: CilyExpression
    let text: String

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var cardBg: Color   { isDark ? EcilyDesign.Colors.darkCard    : Color.white }
    private var border: Color   { isDark ? EcilyDesign.Colors.darkBorder  : EcilyDesign.Colors.lightBorder }
    private var textPrimary: Color { isDark ? .white : Color(hex: "#1A1A1A") }

    var body: some View {
        VStack(spacing: 0) {
            // Bubble + tail drawn as ONE shape — one continuous outline, no broken contour
            Text(text)
                .font(EcilyDesign.Fonts.display(16, weight: .semibold))
                .foregroundColor(textPrimary)
                .lineSpacing(4)
                .padding(20)
                .padding(.bottom, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(SpeechBubbleShape().fill(cardBg))
                .overlay(SpeechBubbleShape().stroke(world.accentColor.opacity(0.2), lineWidth: 1))

            HStack {
                CilyMascotView(size: 70, expression: expression)
                    .padding(.leading, 20).padding(.top, 4)
                Spacer()
            }
        }
    }
}

/// Rounded speech bubble with the tail drawn as part of the same subpath,
/// so fill and stroke wrap bubble + tail in one continuous contour.
private struct SpeechBubbleShape: Shape {
    var cornerRadius: CGFloat = 20
    var tailWidth: CGFloat = 20
    var tailHeight: CGFloat = 14
    var tailX: CGFloat = 30

    func path(in rect: CGRect) -> Path {
        let r = cornerRadius
        let bodyBottom = rect.maxY - tailHeight
        var p = Path()

        p.move(to: CGPoint(x: rect.minX + r, y: rect.minY))
        // Top edge → top-right corner
        p.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + r),
                       control: CGPoint(x: rect.maxX, y: rect.minY))
        // Right edge → bottom-right corner
        p.addLine(to: CGPoint(x: rect.maxX, y: bodyBottom - r))
        p.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: bodyBottom),
                       control: CGPoint(x: rect.maxX, y: bodyBottom))
        // Bottom edge → tail (apex corners rounded via quad curves)
        p.addLine(to: CGPoint(x: tailX + tailWidth, y: bodyBottom))
        p.addLine(to: CGPoint(x: tailX + 2, y: bodyBottom + tailHeight - 2))
        p.addQuadCurve(to: CGPoint(x: tailX - 1, y: bodyBottom + tailHeight - 3),
                       control: CGPoint(x: tailX, y: bodyBottom + tailHeight))
        p.addLine(to: CGPoint(x: tailX, y: bodyBottom))
        // Bottom edge → bottom-left corner
        p.addLine(to: CGPoint(x: rect.minX + r, y: bodyBottom))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: bodyBottom - r),
                       control: CGPoint(x: rect.minX, y: bodyBottom))
        // Left edge → top-left corner
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        p.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY),
                       control: CGPoint(x: rect.minX, y: rect.minY))
        p.closeSubpath()
        return p
    }
}

// MARK: - Slide Visual Card

struct SlideVisualCard: View {
    let world: World
    let lesson: Lesson

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textTertiary: Color  { isDark ? .white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.30) }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(world.accentColor.opacity(0.06))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(world.accentColor.opacity(0.15), lineWidth: 1))
                .frame(height: 140)

            HStack(spacing: 20) {
                Image(systemName: world.icon)
                    .font(EcilyDesign.Fonts.display(44, weight: .semibold))
                    .foregroundColor(world.accentColor)
                    .symbolRenderingMode(.hierarchical)
                    .shadow(color: world.accentColor.opacity(0.5), radius: 16)

                VStack(alignment: .leading, spacing: 6) {
                    Text(lesson.title)
                        .font(EcilyDesign.Fonts.display(16, weight: .black))
                        .foregroundColor(textPrimary)
                    Label("+\(lesson.xpReward) XP on completion", systemImage: "bolt.fill")
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.xpBlue)
                    Label("\(lesson.duration) min read", systemImage: "clock")
                        .font(EcilyDesign.Fonts.display(12, weight: .medium))
                        .foregroundColor(textTertiary)
                }
                Spacer()
            }
            .padding(20)
        }
    }
}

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

// MARK: - Quiz Explanation Panel

private struct QuizExplanationPanel: View {
    let isCorrect: Bool
    let explanation: String
    let world: World
    let currentQuiz: Int
    let totalQuiz: Int
    let onNext: () -> Void
    let onAskCily: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }

    private var accent: Color    { isCorrect ? EcilyDesign.Colors.success : EcilyDesign.Colors.error }
    private var headerText: String { isCorrect ? "NAILED IT" : "NOT QUITE" }
    private var ctaLabel: String {
        currentQuiz >= totalQuiz - 1
            ? (isCorrect ? "See Results" : "Keep Going")
            : (isCorrect ? "Next Question" : "Keep Going")
    }

    @State private var appeared   = false
    @State private var xpVisible  = false

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                // ── Header ──────────────────────────────────────────────
                HStack(alignment: .center, spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(accent.opacity(isDark ? 0.18 : 0.13))
                            .frame(width: 44, height: 44)
                        Image(systemName: isCorrect ? "checkmark" : "xmark")
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundColor(accent)
                    }
                    .scaleEffect(appeared ? 1 : 0.72)
                    .animation(.spring(response: 0.32, dampingFraction: 0.68).delay(0.04), value: appeared)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(headerText)
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundColor(accent)
                            .tracking(0.4)

                        if isCorrect {
                            Text("Keep this streak alive")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(accent.opacity(0.65))
                        } else {
                            Text("You'll get it next time")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(accent.opacity(0.65))
                        }
                    }
                    .offset(x: appeared ? 0 : -8)
                    .animation(.spring(response: 0.38, dampingFraction: 0.78).delay(0.06), value: appeared)

                    Spacer()

                    // XP pill springs in only on correct
                    if isCorrect {
                        HStack(spacing: 3) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 10, weight: .bold))
                            Text("+XP")
                                .font(.system(size: 12, weight: .black, design: .rounded))
                        }
                        .foregroundColor(EcilyDesign.Colors.gold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(EcilyDesign.Colors.gold.opacity(isDark ? 0.16 : 0.12))
                                .overlay(Capsule().strokeBorder(EcilyDesign.Colors.gold.opacity(0.30), lineWidth: 1))
                        )
                        .scaleEffect(xpVisible ? 1.0 : 0.72)
                        .opacity(xpVisible ? 1 : 0)
                        .animation(.spring(response: 0.35, dampingFraction: 0.65).delay(0.18), value: xpVisible)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 16)

                // ── Divider ─────────────────────────────────────────────
                Rectangle()
                    .fill(accent.opacity(isDark ? 0.14 : 0.10))
                    .frame(height: 1)
                    .padding(.horizontal, 20)

                // ── Explanation ──────────────────────────────────────────
                Text(explanation)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(isDark ? Color.white.opacity(0.80) : Color(hex: "#1A1A1A").opacity(0.78))
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 6)
                    .animation(.spring(response: 0.40, dampingFraction: 0.82).delay(0.10), value: appeared)

                // ── Actions ──────────────────────────────────────────────
                HStack(spacing: 12) {
                    // Ask Cily — secondary action
                    Button(action: onAskCily) {
                        HStack(spacing: 5) {
                            Image(systemName: "bubble.left.fill")
                                .font(.system(size: 11, weight: .semibold))
                            Text("Ask Cily")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(isDark ? Color.white.opacity(0.65) : Color(hex: "#1A1A1A").opacity(0.60))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05))
                                .overlay(
                                    Capsule()
                                        .strokeBorder(isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.08), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(PressableButtonStyle())

                    // Primary CTA
                    Button(action: onNext) {
                        HStack(spacing: 6) {
                            Text(ctaLabel)
                                .font(.system(size: 16, weight: .black, design: .rounded))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 13, weight: .bold))
                        }
                        .foregroundColor(isDark ? Color(hex: "#050508") : .white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            Capsule()
                                .fill(accent)
                                .shadow(color: accent.opacity(0.45), radius: 14, y: 5)
                        )
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .background(
            // Material panel — underlying lesson content glows through, Apple Fitness style
            ZStack {
                RoundedCorner(radius: 32, corners: [.topLeft, .topRight])
                    .fill(.ultraThinMaterial)
                RoundedCorner(radius: 32, corners: [.topLeft, .topRight])
                    .fill(accent.opacity(isDark ? 0.06 : 0.04))
            }
            .overlay(
                RoundedCorner(radius: 32, corners: [.topLeft, .topRight])
                    .stroke(accent.opacity(isDark ? 0.18 : 0.12), lineWidth: 1)
            )
        )
        .shadow(color: accent.opacity(0.12), radius: 24, y: -4)
        .ignoresSafeArea(edges: .bottom)
        .onAppear {
            withAnimation { appeared = true }
            if isCorrect {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
                    withAnimation { xpVisible = true }
                }
            }
        }
    }
}

// Helper for selective corner rounding
private struct RoundedCorner: Shape {
    var radius: CGFloat; var corners: UIRectCorner
    func path(in rect: CGRect) -> Path {
        Path(UIBezierPath(roundedRect: rect, byRoundingCorners: corners,
                          cornerRadii: CGSize(width: radius, height: radius)).cgPath)
    }
}

// MARK: - Reward Phase

struct RewardPhaseView: View {
    let world: World
    let lesson: Lesson
    let nextLesson: Lesson?
    let correctAnswers: Int
    let totalQuestions: Int
    @Binding var showConfetti: Bool
    let onWillNavigateNext: (() -> Void)?
    let onComplete: () -> Void
    let onRetry: () -> Void
    let onExit: () -> Void

    @EnvironmentObject var userVM: UserViewModel
    @ObservedObject private var engine = PersonalizationEngine.shared

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50) }
    private var textTertiary: Color  { isDark ? .white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.30) }

    @State private var titleScale: CGFloat = 0.88
    @State private var titleOpacity: Double = 0
    @State private var cardsOpacity: Double = 0
    @State private var cardsOffset: CGFloat = 40
    @State private var cilyScale: CGFloat = 0.85
    @State private var xpCounterValue = 0
    @State private var starsVisible: [Bool] = [false, false, false]
    @State private var cardsVisible: [Bool] = [false, false, false]

    var accuracy: Int {
        guard totalQuestions > 0 else { return 100 }
        return Int(Double(correctAnswers) / Double(totalQuestions) * 100)
    }

    var stars: Int {
        if accuracy >= 90 { return 3 }
        if accuracy >= 60 { return 2 }
        return 1
    }

    /// A lesson only counts as complete when the learner clears this accuracy.
    /// Below it, the reward screen becomes a retry gate — no XP, no completion
    /// credit — so the quiz can't be skipped past by answering wrong.
    private let passThreshold = 60
    var passed: Bool { accuracy >= passThreshold }

    var titleText: String {
        if accuracy >= 80 { return "LOCKED IN." }
        if accuracy >= 50 { return "BUILDING." }
        return "NOT THERE YET."
    }

    var body: some View {
        ZStack {
            world.lessonBackground(isDark: isDark).ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                CilyMascotView(size: 110, expression: .celebrating)
                    .scaleEffect(cilyScale)
                    .padding(.bottom, 20)

                VStack(spacing: 8) {
                    Text(titleText)
                        .font(EcilyDesign.Fonts.display(34, weight: .black))
                        .foregroundColor(textPrimary)
                        .shadow(color: world.accentColor.opacity(0.5), radius: 20)
                        .scaleEffect(titleScale)
                        .opacity(titleOpacity)

                    // Stars — each pops in individually
                    HStack(spacing: 8) {
                        ForEach(0..<3, id: \.self) { i in
                            Image(systemName: i < stars ? "star.fill" : "star")
                                .font(EcilyDesign.Fonts.display(28, weight: .bold))
                                .foregroundColor(i < stars ? EcilyDesign.Colors.gold : textTertiary)
                                .shadow(color: i < stars ? EcilyDesign.Colors.gold.opacity(0.25) : .clear, radius: 4)
                                .scaleEffect(starsVisible[i] ? 1.0 : 0.2)
                                .opacity(starsVisible[i] ? 1.0 : 0.0)
                        }
                    }

                    Text(lesson.title + " complete")
                        .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                        .foregroundColor(textSecondary)
                        .opacity(titleOpacity)
                }
                .padding(.bottom, engine.completionMsg != nil ? 16 : 28)

                // Cily goal-connection message — shows message or a loading pulse while generating
                Group {
                    if let msg = engine.completionMsg {
                        HStack(spacing: 8) {
                            CilyMascotView(size: 22, expression: .celebrating)
                            Text(msg)
                                .font(EcilyDesign.Fonts.display(13, weight: .medium))
                                .foregroundStyle(textPrimary.opacity(0.85))
                                .multilineTextAlignment(.leading)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(Capsule().fill(world.accentColor.opacity(0.18)))
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    } else {
                        // Swept-highlight skeleton while the AI message generates
                        HStack(spacing: 8) {
                            CilyMascotView(size: 22, expression: .thinking)
                            ShimmerCapsule(accent: world.accentColor)
                                .frame(width: 180, height: 12)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(Capsule().fill(world.accentColor.opacity(0.10)))
                        .transition(.opacity)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
                .opacity(cardsOpacity)
                .animation(.easeInOut(duration: 0.4), value: engine.completionMsg != nil)

                HStack(spacing: 10) {
                    RewardStatCard(icon: "bolt.fill",
                                   value: "+\(xpCounterValue)",
                                   label: "XP Earned",
                                   color: EcilyDesign.Colors.xpBlue)
                        .scaleEffect(cardsVisible[0] ? 1.0 : 0.85)
                        .opacity(cardsVisible[0] ? 1.0 : 0.0)
                        .offset(y: cardsVisible[0] ? 0 : 20)
                    RewardStatCard(icon: "target",
                                   value: "\(accuracy)%",
                                   label: "Accuracy",
                                   color: accuracy >= 80 ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning)
                        .scaleEffect(cardsVisible[1] ? 1.0 : 0.85)
                        .opacity(cardsVisible[1] ? 1.0 : 0.0)
                        .offset(y: cardsVisible[1] ? 0 : 20)
                    RewardStatCard(icon: "dollarsign.circle.fill",
                                   value: "+\(lesson.coinReward)",
                                   label: "EC Coins",
                                   color: EcilyDesign.Colors.gold)
                        .scaleEffect(cardsVisible[2] ? 1.0 : 0.85)
                        .opacity(cardsVisible[2] ? 1.0 : 0.0)
                        .offset(y: cardsVisible[2] ? 0 : 20)
                }
                .padding(.horizontal, 20)

                Spacer()

                VStack(spacing: 12) {
                    if !passed {
                        // Didn't clear the bar — no completion credit. Force a retry
                        // so lessons can't be marked done by guessing through.
                        Button(action: {
                            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                            onRetry()
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 15, weight: .bold))
                                Text("Try Again")
                                    .font(EcilyDesign.Fonts.display(17, weight: .bold))
                            }
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Capsule().fill(world.accentColor))
                            .shadow(color: world.accentColor.opacity(0.45), radius: 14, y: 5)
                        }
                        .buttonStyle(PressableButtonStyle())

                        Text("Get \(passThreshold)% to pass — you scored \(accuracy)%")
                            .font(EcilyDesign.Fonts.display(12, weight: .medium))
                            .foregroundColor(textTertiary)

                        Button(action: {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            onExit()
                        }) {
                            Text("Back to map")
                                .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                                .foregroundColor(textSecondary)
                        }
                        .buttonStyle(SoftPressStyle())
                    } else {
                        // Passed — credit the lesson and return to the map. Lessons
                        // are started deliberately from the map, never auto-chained.
                        Button(action: {
                            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                            onComplete()
                        }) {
                            Text("Done")
                                .font(EcilyDesign.Fonts.display(17, weight: .bold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Capsule().fill(world.accentColor))
                                .shadow(color: world.accentColor.opacity(0.45), radius: 14, y: 5)
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }
                .padding(.horizontal, 24)
                .opacity(cardsOpacity)
                .offset(y: cardsOpacity < 1 ? cardsOffset : 0)

                // Financial disclaimer — required for App Store finance category
                Text("For educational purposes only. Not financial advice.")
                    .font(EcilyDesign.Fonts.display(11, weight: .regular))
                    .foregroundColor(textTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 52)
                    .opacity(cardsOpacity)
            }
        }
        .onAppear {
            // Confetti only celebrates an actual pass.
            if !passed { showConfetti = false }
            animateIn()
            // Only record a completion the learner actually earned.
            if passed {
                Task {
                    if let user = userVM.user {
                        await engine.recordLessonCompletion(
                            lesson: lesson, world: world, user: user,
                            accuracy: accuracy, userVM: userVM
                        )
                    }
                }
            }
        }
    }

    private func animateIn() {
        // Cily: spring up then settle — no bounce below 0.65
        withAnimation(.spring(response: 0.42, dampingFraction: 0.68).delay(0.05)) { cilyScale = 1.12 }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.76).delay(0.38)) { cilyScale = 1.0 }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        // Title pop
        withAnimation(.spring(response: 0.4, dampingFraction: 0.68).delay(0.35)) {
            titleScale = 1.06; titleOpacity = 1
        }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.78).delay(0.55)) { titleScale = 1.0 }

        // Stars one by one with haptic each
        for i in 0..<3 {
            let delay = 0.55 + Double(i) * 0.18
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.spring(response: 0.38, dampingFraction: 0.70)) { starsVisible[i] = true }
                UIImpactFeedbackGenerator(style: i == 2 ? .heavy : .light).impactOccurred()
            }
        }

        // Cards section (message + stat cards + CTA buttons) fades in together
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.80) {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.80)) {
                cardsOpacity = 1
                cardsOffset = 0
            }
        }

        // Stat cards staggered
        for i in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.85 + Double(i) * 0.12) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) { cardsVisible[i] = true }
            }
        }

        // XP count-up starting at 0.9s — coarse steps; .numericText() rolls the digits
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            let target = lesson.xpReward
            let steps = 6
            for i in 1...steps {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i - 1) * 0.15) {
                    withAnimation(EcilyMotion.fill) {
                        xpCounterValue = Int(Double(target) * Double(i) / Double(steps))
                    }
                }
            }
        }
    }
}

// MARK: - Shimmer Skeleton

/// Swept-highlight skeleton bar — premium loading is a shimmer, not a blink.
/// Reduce motion: settles to a static tinted capsule.
struct ShimmerCapsule: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sweep = false
    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        Capsule()
            .fill(accent.opacity(reduceMotion ? 0.20 : 0.16))
            .overlay {
                if !reduceMotion {
                    LinearGradient(
                        colors: [.clear, .white.opacity(isDark ? 0.18 : 0.45), .clear],
                        startPoint: .leading, endPoint: .trailing
                    )
                    .frame(width: 60)
                    .offset(x: sweep ? 220 : -120)
                }
            }
            .clipShape(Capsule())
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: 1.1).repeatForever(autoreverses: false)) { sweep = true }
            }
    }
}

// MARK: - Reward Stat Card

struct RewardStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color  { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textTertiary: Color { isDark ? .white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.30) }

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.display(20, weight: .bold))
                .foregroundColor(color)
                .shadow(color: color.opacity(0.20), radius: 5)
            Text(value)
                .font(EcilyDesign.Fonts.display(22, weight: .black))
                .foregroundColor(textPrimary)
                .monospacedDigit()
                .contentTransition(.numericText())
            Text(label)
                .font(EcilyDesign.Fonts.display(11, weight: .medium))
                .foregroundColor(textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(color.opacity(0.08))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(color.opacity(0.2), lineWidth: 1))
        )
    }
}

// MARK: - Interactive Type Sheet

private struct InteractiveTypeSheet: View {
    let type: InteractiveType?
    let world: World
    var lessonID: String = ""
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var sheetBg: Color   { isDark ? Color(hex: "#0A0A0F") : EcilyDesign.Colors.lightBase }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50) }

    var body: some View {
        // Immersive simulators are intentionally always-dark — same pattern Apple uses
        // for Now Playing, AirPods modal, etc. Locks the whole sheet to dark regardless of system mode.
        Group {
            switch type {
            case .dragAndDrop:
                NeedsWantsActivityView()
            case .paycheck:
                PaycheckCalculatorView()
            case .compoundInterest:
                CompoundInterestView()
            case .creditSimulator:
                CreditScoreSimulatorView()
            case .debtCalculator:
                LoanAmortizationView()
            case .budgetSlider:
                BudgetSliderView()
            case .stockTrade:
                StockTradeSimulatorView()
            case .taxCalculator:
                TaxCalculatorView()
            case .resumeBuilder:
                ResumeBuilderView()
            case .mockInterview:
                MockInterviewView()
            case .quickPractice:
                QuickPracticeView(lessonID: lessonID, accentColor: world.accentColor)
            case .none:
                QuickPracticeView(lessonID: lessonID, accentColor: world.accentColor)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var comingSoonView: some View {
        ZStack {
            sheetBg.ignoresSafeArea()
            VStack(spacing: 24) {
                HStack {
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(EcilyDesign.Fonts.display(14, weight: .bold))
                            .foregroundColor(textSecondary)
                            .frame(width: 34, height: 34)
                            .background(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                            .clipShape(Circle())
                    }
                    .accessibilityLabel("Close simulator")
                    .padding(.trailing, 20)
                    .padding(.top, 20)
                }
                Image(systemName: "gamecontroller.fill")
                    .font(EcilyDesign.Fonts.display(56, weight: .semibold))
                    .foregroundColor(world.accentColor)
                    .shadow(color: world.accentColor.opacity(0.5), radius: 20)
                Text("Practice Mode")
                    .font(EcilyDesign.Fonts.display(24, weight: .black))
                    .foregroundColor(textPrimary)
                Text("Finish more lessons to unlock this challenge.\nKeep going — you're building real skills.")
                    .font(EcilyDesign.Fonts.display(15, weight: .medium))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                Spacer()
            }
        }
    }

    private func typeLabel(_ t: InteractiveType?) -> String {
        switch t {
        case .budgetSlider:      return "Budget Simulator"
        case .stockTrade:        return "Stock Trader"
        case .taxCalculator:     return "Tax Calculator"
        case .creditSimulator:   return "Credit Simulator"
        case .resumeBuilder:     return "Resume Builder"
        case .mockInterview:     return "Mock Interview"
        case .paycheck:          return "Paycheck Decoder"
        case .debtCalculator:    return "Debt Calculator"
        case .compoundInterest:  return "Compound Interest"
        case .dragAndDrop:       return "Interactive Exercise"
        case .quickPractice:     return "Quick Practice"
        case nil:                return "Quick Practice"
        }
    }
}

// MARK: - Confetti

struct ConfettiView: View {
    var burst: Bool = false
    /// Celebration palette — keep to 2-3 tones tied to the context color,
    /// with white at ~10% frequency. Carnival rainbows read cheap.
    var palette: [Color] = [EcilyDesign.Colors.gold, EcilyDesign.Colors.success, EcilyDesign.Colors.xpBlue]
    @State private var pieces: [ConfettiPiece] = []

    var body: some View {
        GeometryReader { geo in
            ForEach(pieces) { piece in
                RoundedRectangle(cornerRadius: piece.rounded ? piece.size / 2 : 2)
                    .fill(piece.color)
                    .frame(width: piece.size, height: piece.size * 0.6)
                    .rotationEffect(.degrees(piece.rotation))
                    .position(
                        x: burst ? geo.size.width * 0.5 : piece.x * geo.size.width,
                        y: burst ? geo.size.height * 0.45 : -20
                    )
                    .modifier(FallingModifier(
                        screenHeight: geo.size.height,
                        duration: burst ? piece.duration * 0.65 : piece.duration,
                        delay: burst ? piece.delay * 0.3 : piece.delay,
                        burst: burst,
                        burstX: piece.burstX
                    ))
            }
        }
        .onAppear {
            pieces = (0..<(burst ? 55 : 80)).map { _ in ConfettiPiece(palette: palette) }
        }
    }
}

struct FallingModifier: ViewModifier {
    let screenHeight: CGFloat
    let duration: Double
    let delay: Double
    var burst: Bool = false
    var burstX: CGFloat = 0
    @State private var y: CGFloat = 0
    @State private var x: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .offset(x: x, y: y)
            .onAppear {
                if burst {
                    withAnimation(.spring(response: 0.55, dampingFraction: 0.62).delay(delay)) {
                        x = burstX
                        y = screenHeight * 0.5
                    }
                } else {
                    withAnimation(.linear(duration: duration).delay(delay)) {
                        y = screenHeight + 100
                    }
                }
            }
    }
}

struct ConfettiPiece: Identifiable {
    let id       = UUID()
    let x        = CGFloat.random(in: 0...1)
    let burstX   = CGFloat.random(in: -160...160)
    let size     = CGFloat.random(in: 8...14)
    let rotation = Double.random(in: 0...360)
    let duration = Double.random(in: 1.5...3.0)
    let delay    = Double.random(in: 0...0.8)
    let rounded  = Bool.random()
    let color: Color

    init(palette: [Color] = [EcilyDesign.Colors.gold, EcilyDesign.Colors.success, EcilyDesign.Colors.xpBlue]) {
        // White sparkle at ~10% frequency; everything else stays on-palette
        if Int.random(in: 0..<10) == 0 {
            color = .white
        } else {
            color = palette.randomElement() ?? EcilyDesign.Colors.gold
        }
    }
}

// MARK: - State Insight Card (legacy alias — kept for any external callers)

struct StateInsightCard: View {
    let state: USState
    let world: World

    var body: some View {
        PremiumStateInsightCard(state: state, world: world)
    }
}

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
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                }
            }
        }
        .buttonStyle(.plain)
        .onAppear {
            // Reduce motion: keep the halo as a static ring — no ping loop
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

    @State private var input: String = ""
    @FocusState private var inputFocused: Bool

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Context bar — shows what Cily knows you're working on
                    HStack(spacing: 8) {
                        Image(systemName: "book.fill")
                            .font(.system(size: 11, weight: .bold))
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
            Text("I see what you're on. Ask me anything about it — I'll keep the answer focused on this lesson.")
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
                            .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                            .multilineTextAlignment(.leading)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 11, weight: .bold))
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
                                 : (isDark ? .white : Color(hex: "#1A1A1A")))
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
                    RoundedRectangle(cornerRadius: 18)
                        .fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05))
                )
            Button {
                send(input)
                input = ""
            } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 14, weight: .bold))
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
        .background(.ultraThinMaterial)
    }

    private func send(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        groq.send(trimmed, user: userVM.user)
    }
}
