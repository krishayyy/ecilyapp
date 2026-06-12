//
//  LessonRewardPhase.swift
//  ecily
//
//  Reward phase + shimmer skeleton + reward stat card + interactive type sheet.
//  Extracted from LessonView.swift (pure relocation — no behavior change).
//

import SwiftUI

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
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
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
                                    .font(EcilyDesign.Fonts.sans(15, weight: .bold))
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
            animateInImmediate()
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
        // Timed reward beats (stars, cards, XP roll-up) run on an absolute clock,
        // cancellable — exiting mid-celebration kills every queued haptic.
        .task { await runRewardChoreography() }
    }

    /// The t = 0 beats — fire synchronously on appear, exactly as authored.
    private func animateInImmediate() {
        // Cily: spring up then settle — no bounce below 0.65.
        // Token sweep: 0.42/0.68 has no EcilyMotion token within ~15%
        // (heroDrop response is 0.52) — intentional mascot pop, kept as authored.
        withAnimation(.spring(response: 0.42, dampingFraction: 0.68).delay(0.05)) { cilyScale = 1.12 }
        withAnimation(EcilyMotion.flow.delay(0.38)) { cilyScale = 1.0 }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        // Title pop
        withAnimation(EcilyMotion.slam.delay(0.35)) {
            titleScale = 1.06; titleOpacity = 1
        }
        withAnimation(EcilyMotion.toggle.delay(0.55)) { titleScale = 1.0 }
    }

    /// Absolute-clock choreography — each beat keeps its exact authored time,
    /// regardless of how long earlier beats' work takes.
    @MainActor
    private func runRewardChoreography() async {
        let clock = ContinuousClock()
        let start = clock.now
        // Sleeps until `t` seconds after choreography start; false once cancelled.
        func beat(at t: Double) async -> Bool {
            try? await clock.sleep(until: start.advanced(by: .seconds(t)))
            return !Task.isCancelled
        }

        let target = lesson.xpReward
        let xpSteps = 6
        func xpStep(_ i: Int) {
            withAnimation(EcilyMotion.fill) {
                xpCounterValue = Int(Double(target) * Double(i) / Double(xpSteps))
            }
        }
        func star(_ i: Int) {
            withAnimation(EcilyMotion.slam) { starsVisible[i] = true }
            UIImpactFeedbackGenerator(style: i == 2 ? .heavy : .light).impactOccurred()
        }
        func statCard(_ i: Int) {
            withAnimation(EcilyMotion.transition) { cardsVisible[i] = true }
        }

        // Stars one by one with haptic each (0.55 / 0.73 / 0.91), interleaved
        // with the cards section (0.80), stat cards (0.85 / 0.97 / 1.09), and
        // the XP count-up (0.90 + 0.15 per step; .numericText() rolls digits).
        guard await beat(at: 0.55) else { return }
        star(0)
        guard await beat(at: 0.73) else { return }
        star(1)
        guard await beat(at: 0.80) else { return }
        withAnimation(EcilyMotion.flow) {
            cardsOpacity = 1
            cardsOffset = 0
        }
        guard await beat(at: 0.85) else { return }
        statCard(0)
        guard await beat(at: 0.90) else { return }
        xpStep(1)
        guard await beat(at: 0.91) else { return }
        star(2)
        guard await beat(at: 0.97) else { return }
        statCard(1)
        guard await beat(at: 1.05) else { return }
        xpStep(2)
        guard await beat(at: 1.09) else { return }
        statCard(2)
        for i in 3...xpSteps {
            guard await beat(at: 0.90 + Double(i - 1) * 0.15) else { return }
            xpStep(i)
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
    private var textPrimary: Color  { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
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

struct InteractiveTypeSheet: View {
    let type: InteractiveType?
    let world: World
    var lessonID: String = ""
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var sheetBg: Color   { isDark ? Color(hex: "#0A0A0F") : EcilyDesign.Colors.lightBase }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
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
