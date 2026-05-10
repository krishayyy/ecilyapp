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
    let world: World
    let lesson: Lesson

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

    enum LessonPhase: Equatable {
        case cinematic, learning, quiz, reward
    }

    // Quiz from bank (with fallback to embedded quiz)
    private var activeQuiz: [QuizQuestion] {
        let bank = LessonQuizBank.quiz(for: lesson.id)
        return bank.isEmpty ? lesson.quiz : bank
    }

    // Dynamically generated slides
    private var generatedSlides: [DynamicSlide] {
        LessonSlideEngine.build(lesson: lesson, world: world, ageGroup: userVM.user?.ageGroup ?? .midTeen)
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

    var body: some View {
        ZStack {
            world.backgroundColor.ignoresSafeArea()
            RadialGradient(
                colors: [world.accentColor.opacity(0.12), .clear],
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
                    showSimulator: $showSimulator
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
                    showWrong: $showWrong
                ) { advanceQuiz() }
                .transition(slideTransition)

            case .reward:
                RewardPhaseView(
                    world: world, lesson: lesson,
                    correctAnswers: correctAnswers,
                    totalQuestions: activeQuiz.count,
                    showConfetti: $showConfetti
                ) {
                    Task {
                        await userVM.markLessonComplete(
                            lessonID: lesson.id, worldID: world.id,
                            xp: lesson.xpReward, coins: lesson.coinReward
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
                        if accuracy >= 80,
                           let scene = await UIApplication.shared.connectedScenes
                               .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
                            SKStoreReviewController.requestReview(in: scene)
                        }
                    }
                    dismiss()
                }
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

            if showConfetti {
                ConfettiView().ignoresSafeArea().allowsHitTesting(false)
            }
            if showWrong {
                Color.red.opacity(0.08).ignoresSafeArea().allowsHitTesting(false)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: phase)
        .sheet(isPresented: $showSimulator) {
            InteractiveTypeSheet(type: lesson.interactiveType, world: world)
        }
        .onAppear {
            Task { await userVM.setCurrentLesson(lessonID: lesson.id, worldID: world.id) }
        }
        .onDisappear {
            Task { await userVM.setCurrentLesson(lessonID: nil, worldID: nil) }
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

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color.white.opacity(0.5))
                    .frame(width: 34, height: 34)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Circle())
            }

            HStack(spacing: 4) {
                ForEach(0..<max(totalSegments, 1), id: \.self) { i in
                    Capsule()
                        .fill(i < currentSegment
                              ? LinearGradient(colors: [world.accentColor, world.secondaryColor],
                                               startPoint: .leading, endPoint: .trailing)
                              : LinearGradient(colors: [Color.white.opacity(0.12), Color.white.opacity(0.12)],
                                               startPoint: .leading, endPoint: .trailing))
                        .frame(height: 5)
                        .overlay(alignment: .leading) {
                            if i == currentSegment {
                                GeometryReader { geo in
                                    Capsule()
                                        .fill(LinearGradient(
                                            colors: [world.accentColor, world.secondaryColor],
                                            startPoint: .leading, endPoint: .trailing))
                                        .frame(width: geo.size.width * 0.5)
                                        .shadow(color: world.accentColor.opacity(0.5), radius: 4)
                                }
                            }
                        }
                        .shadow(color: i < currentSegment ? world.accentColor.opacity(0.4) : .clear,
                                radius: 3)
                        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: currentSegment)
                }
            }

            Text("\(min(currentSegment + 1, totalSegments)) / \(totalSegments)")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(Color.white.opacity(0.4))
                .monospacedDigit()
                .frame(minWidth: 36, alignment: .trailing)

            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { i in
                    Image(systemName: i < hearts ? "heart.fill" : "heart")
                        .font(.system(size: 11))
                        .foregroundColor(i < hearts ? EcilyDesign.Colors.error : Color.white.opacity(0.2))
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: hearts)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 56)
        .padding(.bottom, 12)
        .background(
            LinearGradient(
                colors: [world.backgroundColor, world.backgroundColor.opacity(0)],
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

    @State private var titleScale: CGFloat = 0.7
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var iconScale: CGFloat = 0.3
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
                        .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: glowPulse)

                    Circle()
                        .fill(world.accentColor.opacity(0.14))
                        .frame(width: 100, height: 100)
                        .overlay(
                            Circle()
                                .strokeBorder(world.accentColor.opacity(0.35), lineWidth: 1.5)
                        )

                    Image(systemName: world.icon)
                        .font(.system(size: 40, weight: .semibold))
                        .foregroundColor(world.accentColor)
                        .symbolRenderingMode(.hierarchical)
                        .shadow(color: world.accentColor.opacity(0.8), radius: 12)
                }
                .scaleEffect(iconScale)
                .opacity(iconOpacity)
                .padding(.bottom, 32)

                Text("CHAPTER \(lesson.id.components(separatedBy: "_").last?.uppercased() ?? "1")")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundColor(world.accentColor)
                    .tracking(3)
                    .opacity(subtitleOpacity)

                Text(lesson.title)
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .shadow(color: world.accentColor.opacity(0.4), radius: 20)
                    .scaleEffect(titleScale)
                    .opacity(titleOpacity)
                    .padding(.horizontal, 32)
                    .padding(.top, 8)

                Text(lesson.subtitle)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .opacity(subtitleOpacity)
                    .padding(.top, 8)
                    .padding(.horizontal, 32)

                Spacer()

                Button(action: {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    onComplete()
                }) {
                    HStack(spacing: 12) {
                        Text("Start Learning")
                            .font(.system(size: 18, weight: .black, design: .rounded))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 15, weight: .black))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        LinearGradient(
                            colors: [world.accentColor, world.secondaryColor],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .cornerRadius(18)
                    .shadow(color: world.accentColor.opacity(0.5), radius: 16, y: 6)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(btnOpacity)
                .buttonStyle(PressableButtonStyle())
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8))                                     { bgOpacity = 1 }
            withAnimation(.spring(response: 0.7, dampingFraction: 0.6).delay(0.3))    { iconScale = 1; iconOpacity = 1 }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.6))    { titleScale = 1; titleOpacity = 1 }
            withAnimation(.easeOut(duration: 0.5).delay(0.9))                         { subtitleOpacity = 1 }
            withAnimation(.easeOut(duration: 0.5).delay(1.2))                         { btnOpacity = 1 }
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true).delay(0.5)) { glowPulse = true }
        }
    }
}

// MARK: - World Cinematic Background

struct WorldCinematicBackground: View {
    let world: World
    @State private var buildingOffset: CGFloat = 100
    @State private var glowPulse = false

    var body: some View {
        ZStack {
            world.backgroundColor.ignoresSafeArea()
            RadialGradient(
                colors: [world.accentColor.opacity(glowPulse ? 0.2 : 0.1), .clear],
                center: .center, startRadius: 0, endRadius: 300
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: glowPulse)

            switch world.sceneType {
            case .wallStreet:
                NYCSkylineView(accentColor: world.accentColor).offset(y: buildingOffset)
            case .cryptoZone:
                CryptoGridView(accentColor: world.accentColor)
            default:
                GenericWorldBG(accentColor: world.accentColor)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 1.2, dampingFraction: 0.8)) { buildingOffset = 0 }
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) { glowPulse = true }
        }
    }
}

// MARK: - NYC Skyline

struct NYCSkylineView: View {
    let accentColor: Color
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
                                colors: [Color(hex: "#0D1B3E"), Color(hex: "#050F1A")],
                                startPoint: .top, endPoint: .bottom
                            ))
                            .frame(width: b.0, height: b.1)
                            .overlay(WindowsOverlay(color: accentColor))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .bottom)

                Text("▲ AAPL +2.3%  ▼ META -0.8%  ▲ NVDA +5.1%  ▲ TSLA +1.4%  ▼ GOOGL -0.3%  ▲ MSFT +1.9%  ")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(accentColor)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity).frame(height: 24)
                    .background(Color(hex: "#050F0A").opacity(0.9))
                    .offset(y: -24)
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .ignoresSafeArea()
    }
}

struct WindowsOverlay: View {
    let color: Color
    var body: some View {
        GeometryReader { geo in
            let cols = max(1, Int(geo.size.width / 8))
            let rows = max(1, Int(geo.size.height / 12))
            VStack(spacing: 4) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: 4) {
                        ForEach(0..<cols, id: \.self) { col in
                            let isLit = (row * 7 + col * 13) % 3 != 0
                            let opacity = isLit ? Double((row * 3 + col * 5) % 5) * 0.15 + 0.4 : 0.0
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
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) { pulse = true }
        }
    }
}

struct GenericWorldBG: View {
    let accentColor: Color
    @State private var pulse = false
    var body: some View {
        ZStack {
            ForEach(0..<5, id: \.self) { i in
                Circle()
                    .fill(accentColor.opacity(0.04))
                    .frame(width: CGFloat(100 + i * 60))
                    .scaleEffect(pulse ? 1.1 : 1.0)
                    .animation(
                        .easeInOut(duration: 2 + Double(i) * 0.4).repeatForever(autoreverses: true),
                        value: pulse
                    )
            }
        }
        .onAppear { pulse = true }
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
    let onNext: () -> Void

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
                if case .interactivePrompt(let iType, let label) = currentDynamicSlide {
                    Button(action: { showSimulator = true }) {
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill").font(.system(size: 13, weight: .bold))
                            Text(label).font(.system(size: 15, weight: .black, design: .rounded))
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity).frame(height: 52)
                        .background(LinearGradient(colors: [world.accentColor, world.secondaryColor], startPoint: .leading, endPoint: .trailing))
                        .cornerRadius(16)
                        .shadow(color: world.accentColor.opacity(0.4), radius: 10, y: 4)
                    }
                    .buttonStyle(PressableButtonStyle())
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                }

                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onNext()
                }) {
                    Text(isLastSlide ? "Let's Quiz  →" : "Got It  →")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity).frame(height: 58)
                        .background(LinearGradient(colors: [world.accentColor, world.secondaryColor], startPoint: .leading, endPoint: .trailing))
                        .cornerRadius(18)
                        .shadow(color: world.accentColor.opacity(0.4), radius: 12, y: 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
                .buttonStyle(PressableButtonStyle())
            }
        }
    }

    private var currentDynamicSlide: DynamicSlide {
        guard currentSlide < slides.count else { return slides.last ?? .keyTakeaway(body: "Keep it up!", emoji: "⭐") }
        return slides[currentSlide]
    }

    private var isLastSlide: Bool { currentSlide >= slides.count - 1 }

    @ViewBuilder
    private var slideContent: some View {
        switch currentDynamicSlide {
        case .hook(let title, let hookFact, _):
            HookSlideView(world: world, title: title, hookFact: hookFact)
        case .concept(let title, let bodyText):
            ConceptSlideView(world: world, title: title, content: bodyText)
        case .visual(let vType, let caption):
            LessonVisualView(visualType: vType, accentColor: world.accentColor, caption: caption)
        case .example(let label, let bodyText):
            ExampleSlideView(world: world, label: label, content: bodyText)
        case .keyTakeaway(let bodyText, let emoji):
            TakeawaySlideView(world: world, content: bodyText, emoji: emoji)
        case .interactivePrompt(_, let label):
            InteractivePromptSlideView(world: world, label: label)
        }
    }
}

private struct HookSlideView: View {
    let world: World
    let title: String
    let hookFact: String
    @State private var appeared = false
    @State private var pulseRing = false
    @State private var visibleWords: Int = 0

    private var words: [String] { hookFact.components(separatedBy: " ") }

    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                // Pulsing ring behind icon
                Circle()
                    .stroke(world.accentColor.opacity(0.2), lineWidth: 2)
                    .frame(width: 100, height: 100)
                    .scaleEffect(pulseRing ? 1.15 : 1.0)
                    .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: pulseRing)

                Circle().fill(world.accentColor.opacity(0.1)).frame(width: 90, height: 90).blur(radius: 12)
                Circle().fill(world.accentColor.opacity(0.08)).frame(width: 70, height: 70)
                Image(systemName: world.icon)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(world.accentColor)
                    .symbolRenderingMode(.hierarchical)
            }
            .scaleEffect(appeared ? 1 : 0.6)
            .opacity(appeared ? 1 : 0)

            VStack(spacing: 8) {
                Text("DID YOU KNOW?")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundColor(world.accentColor)
                    .tracking(3)
                    .opacity(appeared ? 1 : 0)

                // Word-by-word animated text
                let wordArray = words
                FlowLayout(alignment: .center, spacing: 4) {
                    ForEach(Array(wordArray.enumerated()), id: \.offset) { i, word in
                        Text(word)
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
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
            pulseRing = true
            // Animate words after icon appears
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                let timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { t in
                    if visibleWords < words.count {
                        visibleWords += 1
                    } else {
                        t.invalidate()
                    }
                }
                RunLoop.main.add(timer, forMode: .common)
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

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text(title.uppercased())
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundColor(world.accentColor)
                    .tracking(2)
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

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(label)
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundColor(world.accentColor)
                    .tracking(2)
                Spacer()
            }

            HStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 3).fill(world.accentColor).frame(width: 3).padding(.vertical, 4)
                VStack(alignment: .leading, spacing: 8) {
                    Text(content)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.white).lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 16).padding(.vertical, 16)
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.05))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(world.accentColor.opacity(0.18), lineWidth: 1))
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

private struct TakeawaySlideView: View {
    let world: World
    let content: String
    let emoji: String
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 20) {
            Text(emoji).font(.system(size: 52)).scaleEffect(appeared ? 1 : 0.5).opacity(appeared ? 1 : 0)

            VStack(spacing: 8) {
                Text("KEY TAKEAWAY")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundColor(world.accentColor).tracking(2)
                Text(content)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white).multilineTextAlignment(.center).lineSpacing(5)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(world.accentColor.opacity(0.08))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(world.accentColor.opacity(0.25), lineWidth: 1))
            )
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

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "hand.tap.fill")
                .font(.system(size: 40, weight: .semibold))
                .foregroundColor(world.accentColor)
            Text("Now try it yourself")
                .font(.system(size: 18, weight: .black, design: .rounded))
                .foregroundColor(.white)
            Text("Use the interactive \(label.lowercased()) to practice what you just learned.")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.5))
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(world.accentColor.opacity(0.06))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(world.accentColor.opacity(0.2), lineWidth: 1))
        )
    }
}

// MARK: - Premium State Insight Card

private struct PremiumStateInsightCard: View {
    let state: USState
    let world: World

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
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(world.accentColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("In \(state.displayName)")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundColor(world.accentColor)
                    .tracking(2)
                    .textCase(.uppercase)
                Text(fact)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.88))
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

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.07))
                    .overlay(RoundedRectangle(cornerRadius: 20)
                        .stroke(world.accentColor.opacity(0.2), lineWidth: 1))

                Text(text)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .lineSpacing(4)
                    .padding(20)

                Path { path in
                    path.move(to: CGPoint(x: 30, y: 0))
                    path.addLine(to: CGPoint(x: 50, y: 0))
                    path.addLine(to: CGPoint(x: 30, y: 16))
                    path.closeSubpath()
                }
                .fill(Color.white.opacity(0.07))
                .frame(width: 50, height: 16)
                .offset(x: 30, y: 1)
                .rotationEffect(.degrees(180))
                .offset(y: 16)
            }
            .frame(maxWidth: .infinity)

            HStack {
                CilyMascotView(size: 70, expression: expression)
                    .padding(.leading, 20).padding(.top, 4)
                Spacer()
            }
        }
    }
}

// MARK: - Slide Visual Card

struct SlideVisualCard: View {
    let world: World
    let lesson: Lesson

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(world.accentColor.opacity(0.06))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(world.accentColor.opacity(0.15), lineWidth: 1))
                .frame(height: 140)

            HStack(spacing: 20) {
                Image(systemName: world.icon)
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundColor(world.accentColor)
                    .symbolRenderingMode(.hierarchical)
                    .shadow(color: world.accentColor.opacity(0.5), radius: 16)

                VStack(alignment: .leading, spacing: 6) {
                    Text(lesson.title)
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Label("+\(lesson.xpReward) XP on completion", systemImage: "bolt.fill")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(EcilyDesign.Colors.xpBlue)
                    Label("\(lesson.duration) min read", systemImage: "clock")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.4))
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

    @State private var celebrateScale: CGFloat = 1.0
    @State private var correctCardIndex: Int? = nil
    @State private var wrongCardIndex: Int? = nil

    var question: QuizQuestion { quiz[currentQuiz] }
    var isCorrect: Bool { selectedAnswer == question.correctIndex }

    var cilyExpression: CilyExpression {
        guard isAnswerRevealed else { return .thinking }
        return isCorrect ? .celebrating : .worried
    }

    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    Spacer().frame(height: 100)

                    // Quiz progress capsules
                    HStack(spacing: 6) {
                        Text("Question \(currentQuiz + 1) of \(quiz.count)")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.5))
                        Spacer()
                        HStack(spacing: 4) {
                            ForEach(0..<quiz.count, id: \.self) { i in
                                Capsule()
                                    .fill(i <= currentQuiz
                                          ? LinearGradient(colors: [world.accentColor, world.secondaryColor], startPoint: .leading, endPoint: .trailing)
                                          : LinearGradient(colors: [Color.white.opacity(0.12), Color.white.opacity(0.12)], startPoint: .leading, endPoint: .trailing))
                                    .frame(width: 24, height: 6)
                                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentQuiz)
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    VStack(spacing: 16) {
                        CilyMascotView(size: 70, expression: cilyExpression)
                            .scaleEffect(celebrateScale)

                        Text(question.question)
                            .font(.system(size: 21, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                            .padding(.horizontal, 4)
                    }
                    .padding(.horizontal, 20)

                    VStack(spacing: 10) {
                        ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                            EnhancedAnswerButton(
                                text: option, index: index,
                                selected: selectedAnswer == index,
                                isRevealed: isAnswerRevealed,
                                isCorrect: index == question.correctIndex,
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

                    Spacer().frame(height: isAnswerRevealed ? 260 : 120)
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
                        }
                    )
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    private func handleAnswer(_ index: Int) {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        selectedAnswer = index
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isAnswerRevealed = true
        }
        if index == question.correctIndex {
            correctAnswers += 1
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            correctCardIndex = index
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { celebrateScale = 1.18 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { celebrateScale = 1.0 }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { correctCardIndex = nil }
        } else {
            hearts = max(0, hearts - 1)
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            wrongCardIndex = index
            withAnimation(.easeInOut(duration: 0.15)) { showWrong = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation { showWrong = false }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { wrongCardIndex = nil }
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

    @State private var shakeOffset: CGFloat = 0
    @State private var greenGlow: Bool = false
    @State private var particles: [ConfettiParticle] = []

    private let letters = ["A", "B", "C", "D"]

    var bgColor: Color {
        if !isRevealed { return selected ? world.accentColor.opacity(0.15) : Color(hex: "#1A1A2E").opacity(0.9) }
        if isCorrect { return Color(hex: "#22C55E").opacity(0.2) }
        if selected { return Color(hex: "#EF4444").opacity(0.15) }
        return Color.white.opacity(0.04)
    }

    var borderColor: Color {
        if !isRevealed { return selected ? world.accentColor.opacity(0.6) : Color.white.opacity(0.08) }
        if isCorrect { return Color(hex: "#22C55E") }
        if selected { return Color(hex: "#EF4444") }
        return Color.white.opacity(0.05)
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
                    .fill(Color(hex: "#22C55E").opacity(0.15))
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
                                .font(.system(size: 13, weight: .black))
                                .foregroundColor(Color(hex: "#22C55E"))
                        } else if isRevealed && selected && !isCorrect {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .black))
                                .foregroundColor(Color(hex: "#EF4444"))
                        } else {
                            Text(letters[min(index, 3)])
                                .font(.system(size: 13, weight: .black, design: .rounded))
                                .foregroundColor(selected ? world.accentColor : Color.white.opacity(0.5))
                        }
                    }

                    Text(text)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(
                            isRevealed && isCorrect ? Color(hex: "#22C55E") :
                            isRevealed && selected  ? Color(hex: "#EF4444") : .white
                        )
                        .multilineTextAlignment(.leading)

                    Spacer()

                    // Trailing icon for revealed state
                    if isRevealed && isCorrect {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Color(hex: "#22C55E"))
                            .font(.system(size: 18))
                    } else if isRevealed && selected && !isCorrect {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Color(hex: "#EF4444"))
                            .font(.system(size: 18))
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
            .buttonStyle(PlainButtonStyle())
            .scaleEffect(cardScale)
            .offset(x: shakeOffset)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isRevealed)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selected)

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
        // Scale pulse
        // Green glow
        withAnimation(.easeOut(duration: 0.1)) { greenGlow = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.easeOut(duration: 0.2)) { greenGlow = false }
        }
        // Spawn 3 particles
        particles = (0..<3).map { _ in ConfettiParticle() }
        withAnimation(.easeOut(duration: 0.6)) {
            for i in particles.indices {
                particles[i].y = -CGFloat.random(in: 40...80)
                particles[i].x = CGFloat.random(in: -30...30)
                particles[i].opacity = 0
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { particles = [] }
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

    var body: some View {
        VStack(spacing: 0) {
            // Handle bar
            Capsule()
                .fill(Color.white.opacity(0.15))
                .frame(width: 36, height: 4)
                .padding(.top, 10)
                .padding(.bottom, 14)

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(isCorrect ? Color(hex: "#22C55E") : Color(hex: "#EF4444"))
                    Text(isCorrect ? "✓ CORRECT" : "✗ INCORRECT")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundColor(isCorrect ? Color(hex: "#22C55E") : Color(hex: "#EF4444"))
                        .tracking(1)
                    Spacer()
                }

                Text(explanation)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.75))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20)

            Spacer(minLength: 12)

            Button(action: onNext) {
                HStack(spacing: 8) {
                    Text(currentQuiz < totalQuiz - 1 ? "Continue" : "See Results")
                        .font(.system(size: 17, weight: .black, design: .rounded))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .black))
                }
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    isCorrect
                        ? LinearGradient(colors: [Color(hex: "#22C55E"), Color(hex: "#16A34A")], startPoint: .leading, endPoint: .trailing)
                        : LinearGradient(colors: [world.accentColor, world.secondaryColor], startPoint: .leading, endPoint: .trailing)
                )
                .cornerRadius(16)
                .shadow(color: (isCorrect ? Color(hex: "#22C55E") : world.accentColor).opacity(0.4), radius: 10, y: 4)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 36)
            .buttonStyle(PressableButtonStyle())
        }
        .frame(height: 220)
        .background(
            EcilyDesign.Colors.darkSurface
                .clipShape(RoundedCorner(radius: 20, corners: [.topLeft, .topRight]))
        )
        .overlay(
            RoundedCorner(radius: 20, corners: [.topLeft, .topRight])
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .ignoresSafeArea(edges: .bottom)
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
    let correctAnswers: Int
    let totalQuestions: Int
    @Binding var showConfetti: Bool
    let onComplete: () -> Void

    @State private var titleScale: CGFloat = 0.5
    @State private var titleOpacity: Double = 0
    @State private var cardsOpacity: Double = 0
    @State private var cardsOffset: CGFloat = 40
    @State private var cilyScale: CGFloat = 0.3
    @State private var xpCounterValue = 0

    var accuracy: Int {
        guard totalQuestions > 0 else { return 100 }
        return Int(Double(correctAnswers) / Double(totalQuestions) * 100)
    }

    var stars: Int {
        if accuracy >= 90 { return 3 }
        if accuracy >= 60 { return 2 }
        return 1
    }

    var titleText: String {
        if accuracy >= 80 { return "CRUSHED IT!" }
        if accuracy >= 50 { return "NICE WORK!" }
        return "KEEP GOING!"
    }

    var body: some View {
        ZStack {
            world.backgroundColor.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                CilyMascotView(size: 110, expression: .celebrating)
                    .scaleEffect(cilyScale)
                    .padding(.bottom, 20)

                VStack(spacing: 8) {
                    Text(titleText)
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: world.accentColor.opacity(0.5), radius: 20)
                        .scaleEffect(titleScale)
                        .opacity(titleOpacity)

                    // Stars
                    HStack(spacing: 6) {
                        ForEach(0..<3, id: \.self) { i in
                            Image(systemName: i < stars ? "star.fill" : "star")
                                .font(.system(size: 24))
                                .foregroundColor(i < stars ? EcilyDesign.Colors.gold : Color.white.opacity(0.2))
                                .shadow(color: i < stars ? EcilyDesign.Colors.gold.opacity(0.6) : .clear, radius: 6)
                        }
                    }
                    .opacity(titleOpacity)

                    Text(lesson.title + " complete")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.5))
                        .opacity(titleOpacity)
                }
                .padding(.bottom, 28)

                HStack(spacing: 10) {
                    RewardStatCard(icon: "bolt.fill",
                                   value: "+\(xpCounterValue)",
                                   label: "XP Earned",
                                   color: EcilyDesign.Colors.xpBlue)
                    RewardStatCard(icon: "target",
                                   value: "\(accuracy)%",
                                   label: "Accuracy",
                                   color: accuracy >= 80 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.warning)
                    RewardStatCard(icon: "dollarsign.circle.fill",
                                   value: "+\(lesson.coinReward)",
                                   label: "EC Coins",
                                   color: EcilyDesign.Colors.gold)
                }
                .padding(.horizontal, 20)
                .opacity(cardsOpacity)
                .offset(y: cardsOffset)

                Spacer()

                Button(action: {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    onComplete()
                }) {
                    Text("Back to World")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(LinearGradient(
                            colors: [world.accentColor, world.secondaryColor],
                            startPoint: .leading, endPoint: .trailing
                        ))
                        .cornerRadius(18)
                        .shadow(color: world.accentColor.opacity(0.5), radius: 16, y: 6)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 60)
                .buttonStyle(PressableButtonStyle())
                .opacity(cardsOpacity)
            }
        }
        .onAppear { animateIn() }
    }

    private func animateIn() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.1))  { cilyScale = 1 }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.4))  { titleScale = 1; titleOpacity = 1 }
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.6))  { cardsOpacity = 1; cardsOffset = 0 }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            let target = lesson.xpReward
            let steps = 20
            for i in 0...steps {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * (0.8 / Double(steps))) {
                    xpCounterValue = Int(Double(target) * Double(i) / Double(steps))
                }
            }
        }
    }
}

// MARK: - Reward Stat Card

struct RewardStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(color)
                .shadow(color: color.opacity(0.6), radius: 8)
            Text(value)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(Color.white.opacity(0.4))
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
    @Environment(\.dismiss) var dismiss

    var body: some View {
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
        default:
            comingSoonView
        }
    }

    private var comingSoonView: some View {
        ZStack {
            Color(hex: "#0A0A0F").ignoresSafeArea()
            VStack(spacing: 24) {
                HStack {
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white.opacity(0.5))
                            .frame(width: 34, height: 34)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 20)
                }
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: 56, weight: .semibold))
                    .foregroundColor(world.accentColor)
                    .shadow(color: world.accentColor.opacity(0.5), radius: 20)
                Text(typeLabel(type))
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                Text("Interactive simulator coming soon.\nYou'll be able to practice what you learned in real time.")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.5))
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
        case nil:                return "Simulator"
        }
    }
}

// MARK: - Confetti

struct ConfettiView: View {
    @State private var pieces: [ConfettiPiece] = (0..<80).map { _ in ConfettiPiece() }

    var body: some View {
        GeometryReader { geo in
            ForEach(pieces) { piece in
                RoundedRectangle(cornerRadius: piece.rounded ? piece.size / 2 : 2)
                    .fill(piece.color)
                    .frame(width: piece.size, height: piece.size * 0.6)
                    .rotationEffect(.degrees(piece.rotation))
                    .position(x: piece.x * geo.size.width, y: -20)
                    .modifier(FallingModifier(
                        screenHeight: geo.size.height,
                        duration: piece.duration,
                        delay: piece.delay
                    ))
            }
        }
    }
}

struct FallingModifier: ViewModifier {
    let screenHeight: CGFloat
    let duration: Double
    let delay: Double
    @State private var y: CGFloat = -50

    func body(content: Content) -> some View {
        content
            .offset(y: y)
            .onAppear {
                withAnimation(.linear(duration: duration).delay(delay)) {
                    y = screenHeight + 100
                }
            }
    }
}

struct ConfettiPiece: Identifiable {
    let id       = UUID()
    let x        = CGFloat.random(in: 0...1)
    let size     = CGFloat.random(in: 8...14)
    let rotation = Double.random(in: 0...360)
    let duration = Double.random(in: 1.5...3.0)
    let delay    = Double.random(in: 0...0.8)
    let rounded  = Bool.random()
    let color: Color = [
        EcilyDesign.Colors.gold,
        EcilyDesign.Colors.wallStreetGreen,
        EcilyDesign.Colors.cryptoNeon,
        EcilyDesign.Colors.creditPink,
        EcilyDesign.Colors.xpBlue,
        Color.white,
        EcilyDesign.Colors.jobOrange
    ].randomElement()!
}

// MARK: - State Insight Card (legacy alias — kept for any external callers)

struct StateInsightCard: View {
    let state: USState
    let world: World

    var body: some View {
        PremiumStateInsightCard(state: state, world: world)
    }
}
