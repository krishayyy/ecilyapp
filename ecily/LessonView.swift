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
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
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
                    withAnimation(EcilyMotion.flow) {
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
                        // Follow-up "da-dum" haptic lands 0.15s after the first,
                        // during the dismissal animation — structured (this Task),
                        // so it can never outlive the app's expectations.
                        try? await Task.sleep(nanoseconds: 150_000_000)
                        if !Task.isCancelled { impact.impactOccurred(intensity: 0.5) }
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
                        withAnimation(EcilyMotion.flow) {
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
                // Slide the HUD away with the content instead of cutting it —
                // keeps learning → quiz → reward feeling like one space.
                .transition(.move(edge: .top).combined(with: .opacity))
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
        .animation(EcilyMotion.flow, value: phase)
        // Cancellable game-over beat: `.task(id:)` restarts on every hearts
        // change and is torn down with the view, so the overlay can never pop
        // after the lesson is dismissed mid-grace-period.
        .task(id: hearts) {
            guard hearts == 0 else { return }
            try? await Task.sleep(nanoseconds: 700_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(EcilyMotion.cinematic) {
                showGameOver = true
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
                    withAnimation(EcilyMotion.flow) {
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
            withAnimation(EcilyMotion.flow) {
                slideDirection = 1; currentSlide += 1
            }
        } else if activeQuiz.isEmpty {
            withAnimation(EcilyMotion.flow) {
                slideDirection = 1; phase = .reward; showConfetti = true
            }
        } else {
            withAnimation(EcilyMotion.flow) {
                slideDirection = 1; phase = .quiz
            }
        }
    }

    private func advanceQuiz() {
        if currentQuiz < activeQuiz.count - 1 {
            withAnimation(EcilyMotion.flow) {
                slideDirection = 1; currentQuiz += 1
                selectedAnswer = nil; isAnswerRevealed = false
            }
        } else {
            withAnimation(EcilyMotion.flow) {
                slideDirection = 1; phase = .reward; showConfetti = true
            }
        }
    }
}
