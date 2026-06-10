//
//  ImmersiveLessonView.swift
//  ecily
//
//  The cinematic lesson experience. Full screen. No words longer than needed.
//  You don't read this. You feel it.
//

import SwiftUI
import CoreHaptics

// MARK: - Phase

private enum LessonPhase: Equatable {
    case briefing        // mission card, dark screen
    case beats           // animation sequence
    case decision        // choose A or B (legacy/concept quizzes)
    case game            // unique game per episode
    case consequence     // result plays out
    case complete        // XP awarded, done
}

struct ImmersiveLessonView: View {
    let scenario: ScenarioLesson
    let world: World
    var nextLessonTitle: String? = nil      // shown as "UP NEXT" card on complete screen
    var personalizedIntro: String? = nil    // Groq-generated 1-sentence lesson hook
    var onComplete: (Int, Int) -> Void  // (xp, coins)
    var onDecision: ((ScenarioOption) -> Void)? = nil  // story store hook — fired when player chooses

    @StateObject private var haptics = HapticOrchestrator()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    // Phase state
    @State private var phase: LessonPhase = .briefing
    @State private var currentBeatIndex = 0
    @State private var briefingVisible = false
    @State private var startVisible = false

    // Beat animation triggers
    @State private var beatVisible = false
    @State private var isShaking = false
    @State private var isFlashing = false
    @State private var vignetteIntensity = 0.0

    // Decision state
    @State private var selectedOption: ScenarioOption? = nil
    @State private var decisionCardsVisible = false
    @State private var timerSeconds = 12
    @State private var timerTask: Task<Void, Never>? = nil

    // Consequence
    @State private var consequenceVisible = false
    @State private var showConfetti = false
    @State private var xpVisible = false

    // Complete
    @State private var completeScale: CGFloat = 0.7
    @State private var completeOpacity: Double = 0
    // Complete — beat-by-beat choreography (trophy → title → grade → stats → up next → CTA)
    @State private var trophyIn = false
    @State private var titleIn = false
    @State private var gradeIn = false
    @State private var statsIn = false
    @State private var upNextIn = false
    @State private var ctaIn = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Game
    @State private var gameResult: GameResult? = nil

    private var accent: Color { scenario.accentColor }
    private var isDark: Bool { colorScheme == .dark }

    // Adaptive palette — all lesson text/surfaces key off these
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var cardSurface: Color   { isDark ? .white.opacity(0.07) : Color(hex: "#1A1A1A").opacity(0.04) }
    private var cardBorder: Color    { isDark ? .white.opacity(0.12) : Color(hex: "#1A1A1A").opacity(0.10) }

    private var currentBeat: ScenarioBeat? {
        guard currentBeatIndex < scenario.beats.count else { return nil }
        return scenario.beats[currentBeatIndex]
    }

    private var currentDecision: ScenarioDecision? {
        if case .decision(let d) = scenario.challenge { return d }
        return nil
    }

    private var earnedXP: Int {
        if let result = gameResult {
            return Int(Double(scenario.xpReward) * result.xpMultiplier)
        }
        return scenario.xpReward
    }

    var body: some View {
        ZStack {
            // ── Background ───────────────────────────────────────────────
            cinematicBackground

            // ── Confetti (win only) ───────────────────────────────────────
            if showConfetti {
                ImmersiveConfettiView()
                    .transition(.opacity)
            }

            // ── Vignette ─────────────────────────────────────────────────
            VignetteOverlay(intensity: vignetteIntensity)
                .animation(.easeInOut(duration: 0.6), value: vignetteIntensity)

            // ── Flash ────────────────────────────────────────────────────
            FlashOverlay(isFlashing: $isFlashing, color: .white)

            // ── Content ──────────────────────────────────────────────────
            ZStack {
                switch phase {
                case .briefing:   briefingPhase
                case .beats:      beatsPhase
                case .decision:   decisionPhase
                case .game:       gamePhase
                case .consequence: consequencePhase
                case .complete:   completePhase
                }
            }
            .screenShake(trigger: isShaking)

            // ── X Button (always visible) ─────────────────────────────────
            VStack {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50))
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(isDark ? .white.opacity(0.10) : Color(hex: "#1A1A1A").opacity(0.08)))
                    }
                    .padding(.leading, 20)
                    .padding(.top, safeTopInset + 12)   // lands below Dynamic Island / notch on every device
                    Spacer()
                }
                Spacer()
            }
        }
        .ignoresSafeArea()
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .onAppear { startBriefing() }
    }

    /// Window safe-area top inset — the ZStack ignores the safe area, so the
    /// close button reads the real device inset instead of a hardcoded 60.
    private var safeTopInset: CGFloat {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
            ?? UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        return scene?.keyWindow?.safeAreaInsets.top ?? 59
    }

    // MARK: - Background

    private var cinematicBackground: some View {
        ZStack {
            // Base — adapts to color scheme
            (isDark ? Color(hex: "#080808") : Color(hex: "#FAFAF8"))

            // Top atmospheric glow
            RadialGradient(
                colors: [accent.opacity(isDark ? 0.28 : 0.14), Color.clear],
                center: .topLeading,
                startRadius: 0,
                endRadius: 420
            )

            // Bottom accent warmth
            RadialGradient(
                colors: [accent.opacity(isDark ? 0.10 : 0.05), Color.clear],
                center: .bottomTrailing,
                startRadius: 0,
                endRadius: 300
            )
        }
    }

    // MARK: ── Phase: Briefing ──────────────────────────────────────────

    private var briefingPhase: some View {
        VStack(spacing: 0) {
            Spacer()

            // Building icon — large, accent colored
            Image(systemName: scenario.icon)
                .font(.system(size: 72, weight: .semibold))
                .foregroundStyle(accent)
                .opacity(briefingVisible ? 1 : 0)
                .scaleEffect(briefingVisible ? 1 : 0.75)
                .animation(.spring(response: 0.45, dampingFraction: 0.78), value: briefingVisible)
                .padding(.bottom, 28)

            // Lesson title — once, large, confident
            Text(scenario.lessonTitle)
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundStyle(textPrimary)
                .multilineTextAlignment(.center)
                .tracking(-0.5)
                .opacity(briefingVisible ? 1 : 0)
                .offset(y: briefingVisible ? 0 : 16)
                .animation(.spring(response: 0.45, dampingFraction: 0.78).delay(0.08), value: briefingVisible)
                .padding(.horizontal, 32)

            // Mission title — subtle label below
            Text(scenario.missionTitle)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(accent.opacity(0.75))
                .tracking(2.0)
                .opacity(briefingVisible ? 1 : 0)
                .animation(.easeOut(duration: 0.30).delay(0.18), value: briefingVisible)
                .padding(.top, 8)

            // Personalized intro (Groq-generated, arrives async)
            if let intro = personalizedIntro {
                Text(intro)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
                    .padding(.top, 12)
                    .transition(.opacity.combined(with: .offset(y: 6)))
            }

            Spacer().frame(height: 28)

            // Rewards
            HStack(spacing: 24) {
                rewardChip(value: "+\(scenario.xpReward)", label: "XP",
                           icon: "bolt.fill", color: Color(hex: "#8B94D4"))
                rewardChip(value: "+\(scenario.coinReward)", label: "COINS",
                           icon: "circle.hexagongrid.fill", color: Color(hex: "#C9A96E"))
            }
            .opacity(briefingVisible ? 1 : 0)
            .animation(.easeOut(duration: 0.30).delay(0.26), value: briefingVisible)

            Spacer()

            // Start button — sentence case, one CTA recipe across the lesson surface
            Button { startBeats() } label: {
                Text("Start")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(.black)
                    .padding(.horizontal, 64)
                    .padding(.vertical, 18)
                    .background(
                        Capsule()
                            .fill(accent)
                            .shadow(color: accent.opacity(0.45), radius: 14, y: 5)
                    )
            }
            .buttonStyle(PressableButtonStyle())
            .scaleEffect(startVisible ? 1 : 0.88)
            .opacity(startVisible ? 1 : 0)
            .animation(.spring(response: 0.45, dampingFraction: 0.78).delay(0.35), value: startVisible)
            .padding(.bottom, 60)
        }
    }

    private func rewardChip(value: String, label: String, icon: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 16, weight: .black, design: .monospaced))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 11, weight: .bold))
                .tracking(1.5)
                .foregroundStyle(color.opacity(0.65))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(color.opacity(0.12))
                .overlay(Capsule().strokeBorder(color.opacity(0.25), lineWidth: 1))
        )
    }

    // MARK: ── Phase: Beats ────────────────────────────────────────────

    @ViewBuilder
    private var beatsPhase: some View {
        if let beat = currentBeat {
            VStack(spacing: 0) {
                // Beat index dots
                HStack(spacing: 6) {
                    ForEach(0..<scenario.beats.count, id: \.self) { i in
                        Capsule()
                            .fill(i <= currentBeatIndex ? accent : (isDark ? Color.white.opacity(0.18) : Color(hex: "#1A1A1A").opacity(0.15)))
                            .frame(width: i == currentBeatIndex ? 20 : 6, height: 6)
                            .animation(.spring(response: 0.30), value: currentBeatIndex)
                    }
                }
                .padding(.top, 64)
                .padding(.bottom, 40)

                Spacer()

                // Beat content
                beatContent(beat)
                    .id(beat.id)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .offset(y: 30)),
                        removal: .opacity.combined(with: .offset(y: -20))
                    ))

                Spacer()

                // Tap to continue
                Text("TAP TO CONTINUE")
                    .font(.system(size: 11, weight: .black))
                    .tracking(2.5)
                    .foregroundStyle(textPrimary.opacity(0.25))
                    .padding(.bottom, 50)
            }
            .contentShape(Rectangle())
            .onTapGesture { advanceBeat() }
        }
    }

    @ViewBuilder
    private func beatContent(_ beat: ScenarioBeat) -> some View {
        switch beat.type {
        case .slam, .drift, .reveal:
            BeatSlamView(beat: beat, accentColor: accent, isActive: beatVisible)

        case .counter(let from, let to, let prefix, let suffix):
            VStack(spacing: 12) {
                NumberCounter(
                    from: from, to: to,
                    prefix: prefix, suffix: suffix,
                    duration: beat.duration * 0.85,
                    color: textPrimary
                )
                Text(beat.headline)
                    .font(.system(size: 20, weight: .black))
                    .foregroundStyle(textPrimary)
                    .tracking(0.5)
                    .multilineTextAlignment(.center)
                    .opacity(beatVisible ? 1 : 0)
                    .animation(.easeOut(duration: 0.35).delay(0.15), value: beatVisible)

                if let sub = beat.subtext {
                    Text(sub)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(textSecondary)
                        .multilineTextAlignment(.center)
                        .opacity(beatVisible ? 1 : 0)
                        .animation(.easeOut(duration: 0.35).delay(0.25), value: beatVisible)
                }
            }
            .padding(.horizontal, 24)

        case .alert:
            BeatAlertView(beat: beat, isActive: beatVisible)

        case .split(let left, let right, let leftColor, let rightColor):
            BeatSplitView(
                left: left, right: right,
                leftColor: leftColor, rightColor: rightColor,
                headline: beat.headline,
                subtext: beat.subtext,
                isActive: beatVisible
            )
        }
    }

    // MARK: ── Phase: Decision ─────────────────────────────────────────

    private var decisionPhase: some View {
        Group {
            if let dec = currentDecision {
                decisionContent(dec)
            } else {
                EmptyView()
            }
        }
    }

    @ViewBuilder
    private func decisionContent(_ dec: ScenarioDecision) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)

            // Prompt
            VStack(spacing: 10) {
                Text("CHOOSE.")
                    .font(.system(size: 13, weight: .black))
                    .tracking(4)
                    .foregroundStyle(accent.opacity(0.9))

                Text(dec.prompt)
                    .font(.system(size: 24, weight: .black))
                    .foregroundStyle(textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }

            // Timer if needed
            if case .timed(let seconds) = dec.urgency {
                TensionTimerBar(
                    totalSeconds: seconds,
                    secondsRemaining: $timerSeconds,
                    accentColor: accent
                )
                .padding(.horizontal, 40)
                .padding(.top, 24)
            }

            Spacer(minLength: 40).frame(maxHeight: 100)

            // Cards
            HStack(spacing: 14) {
                DecisionCard(
                    option: dec.optionA,
                    isSelected: selectedOption?.id == dec.optionA.id,
                    isDisabled: selectedOption != nil
                ) { choose(dec.optionA) }

                DecisionCard(
                    option: dec.optionB,
                    isSelected: selectedOption?.id == dec.optionB.id,
                    isDisabled: selectedOption != nil
                ) { choose(dec.optionB) }
            }
            .padding(.horizontal, 20)
            .offset(y: decisionCardsVisible ? 0 : 120)
            .opacity(decisionCardsVisible ? 1 : 0)
            .animation(.spring(response: 0.50, dampingFraction: 0.72), value: decisionCardsVisible)

            Spacer(minLength: 0)
        }
    }

    // MARK: ── Phase: Game ────────────────────────────────────────────

    @ViewBuilder
    private var gamePhase: some View {
        switch scenario.challenge {
        case .swipeSort(let c):
            SwipeSortGameView(challenge: c, accentColor: accent) { result in
                gameResult = result
                haptics.play(.success)
                goToComplete()
            }
        case .moneyRace(let c):
            MoneyRaceGameView(challenge: c, accentColor: accent) { result in
                gameResult = result
                haptics.play(.success)
                goToComplete()
            }
        case .paycheckDecoder(let c):
            PaycheckDecoderGameView(challenge: c, accentColor: accent) { result in
                gameResult = result
                haptics.play(.success)
                goToComplete()
            }
        case .habitCalculator(let c):
            HabitCalculatorGameView(challenge: c, accentColor: accent) { result in
                gameResult = result
                haptics.play(.success)
                goToComplete()
            }
        case .tacticSpotter(let c):
            TacticSpotterGameView(challenge: c, accentColor: accent) { result in
                gameResult = result
                haptics.play(.success)
                goToComplete()
            }
        case .decision:
            EmptyView()
        }
    }

    // MARK: ── Phase: Consequence ──────────────────────────────────────

    private var consequencePhase: some View {
        guard let opt = selectedOption else { return AnyView(EmptyView()) }
        let c = opt.consequence
        let isWin = c.type == .win
        let resultColor = isWin ? EcilyDesign.Colors.success : EcilyDesign.Colors.error

        return AnyView(
            ZStack {
                // Win: warm accent atmosphere
                if isWin {
                    RadialGradient(
                        colors: [accent.opacity(isDark ? 0.30 : 0.18), .clear],
                        center: .top, startRadius: 0, endRadius: 450
                    )
                    .opacity(consequenceVisible ? 1 : 0)
                    .animation(.easeOut(duration: 0.9).delay(0.25), value: consequenceVisible)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                }

                VStack(spacing: 0) {
                    Spacer()

                    // Result icon — animated (larger win checkmark)
                    Group {
                        if isWin {
                            AnimatedCheckmark(color: resultColor)
                        } else {
                            AnimatedXMark(color: resultColor)
                        }
                    }
                    .opacity(consequenceVisible ? 1 : 0)
                    .scaleEffect(consequenceVisible ? 1 : 0.65)
                    .animation(.spring(response: 0.42, dampingFraction: 0.75), value: consequenceVisible)
                    .padding(.bottom, isWin ? 24 : 20)

                    // Headline
                    Text(c.headline)
                        .font(.system(size: isWin ? 40 : 36, weight: .black))
                        .foregroundStyle(isWin ? resultColor : textPrimary)
                        .tracking(isWin ? 1.5 : 0.5)
                        .multilineTextAlignment(.center)
                        .opacity(consequenceVisible ? 1 : 0)
                        .offset(y: consequenceVisible ? 0 : 20)
                        .animation(.spring(response: 0.45, dampingFraction: 0.75).delay(0.10), value: consequenceVisible)
                        .padding(.bottom, 14)

                    // Body
                    Text(c.bodyText)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, 32)
                        .opacity(consequenceVisible ? 1 : 0)
                        .offset(y: consequenceVisible ? 0 : 12)
                        .animation(.spring(response: 0.45, dampingFraction: 0.80).delay(0.22), value: consequenceVisible)
                        .padding(.bottom, 20)

                    // XP gain
                    if isWin {
                        XPExplosionLabel(xp: c.xpGain, isVisible: xpVisible)
                    } else {
                        Text("+\(c.xpGain) XP for trying")
                            .font(.system(size: 15, weight: .semibold, design: .monospaced))
                            .foregroundStyle(textPrimary.opacity(0.38))
                            .opacity(consequenceVisible ? 1 : 0)
                            .animation(.easeOut(duration: 0.30).delay(0.30), value: consequenceVisible)
                    }

                    Spacer()

                    // CTA
                    Button {
                        if isWin { goToComplete() } else { retry() }
                    } label: {
                        Text(isWin ? "Continue" : "Try again")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundColor(isWin ? .black : textPrimary)
                            .padding(.horizontal, 40)
                            .padding(.vertical, 18)
                            .background(
                                Capsule()
                                    .fill(isWin ? accent : cardSurface)
                                    .overlay(Capsule().strokeBorder(isWin ? Color.clear : cardBorder, lineWidth: 1))
                                    .shadow(color: isWin ? accent.opacity(0.45) : .clear, radius: 14, y: 5)
                            )
                    }
                    .buttonStyle(PressableButtonStyle())
                    .opacity(consequenceVisible ? 1 : 0)
                    .animation(.easeOut(duration: 0.30).delay(0.45), value: consequenceVisible)
                    .padding(.bottom, 60)
                }
            }
        )
    }

    // MARK: ── Phase: Complete ─────────────────────────────────────────

    private var completePhase: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "trophy.fill")
                .font(.system(size: 64))
                .foregroundStyle(EcilyDesign.Colors.gold)
                .scaleEffect(completeScale)
                .animation(.spring(response: 0.55, dampingFraction: 0.80), value: completeScale)

            Text("MISSION\nCOMPLETE")
                .font(.system(size: 44, weight: .black))
                .foregroundStyle(textPrimary)
                .tracking(1.5)
                .multilineTextAlignment(.center)

            Text(scenario.lessonTitle)
                .font(.system(size: 16, weight: .semibold))
                .tracking(2.0)
                .foregroundStyle(accent.opacity(0.8))

            // Grade badge (game challenges only)
            if let result = gameResult {
                VStack(spacing: 4) {
                    Text(result.grade.rawValue)
                        .font(.system(size: 56, weight: .black, design: .monospaced))
                        .foregroundStyle(result.grade.color)
                    Text(result.grade.label)
                        .font(.system(size: 12, weight: .black))
                        .tracking(2.5)
                        .foregroundStyle(result.grade.color.opacity(0.80))
                    Text(result.grade.subtitle)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(textSecondary)
                }
                .padding(.vertical, 8)
            }

            HStack(spacing: 28) {
                completeStat(value: "+\(earnedXP)", label: "XP",
                             icon: "bolt.fill", color: Color(hex: "#8B94D4"))
                completeStat(value: "+\(scenario.coinReward)", label: "COINS",
                             icon: "circle.hexagongrid.fill", color: Color(hex: "#C9A96E"))
            }
            .padding(.top, 8)

            // UP NEXT card (Netflix-style)
            if let next = nextLessonTitle {
                VStack(spacing: 5) {
                    Text("UP NEXT")
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .tracking(2.5)
                        .foregroundStyle(accent.opacity(0.55))
                    Text(next)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(textPrimary.opacity(0.90))
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 14)
                .padding(.horizontal, 24)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(cardSurface)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .strokeBorder(cardBorder, lineWidth: 1)
                        )
                )
                .padding(.top, 4)
            }

            Spacer()

            VStack(spacing: 14) {
                Button {
                    onComplete(earnedXP, scenario.coinReward)
                    dismiss()
                } label: {
                    HStack(spacing: 10) {
                        Text(nextLessonTitle != nil ? "NEXT EPISODE" : "CONTINUE")
                            .font(.system(size: 16, weight: .black))
                            .tracking(2.0)
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 18, weight: .bold))
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 48)
                    .padding(.vertical, 18)
                    .background(
                        Capsule()
                            .fill(accent)
                            .shadow(color: accent.opacity(0.30), radius: 14, y: 5)
                    )
                }
                .buttonStyle(PressableButtonStyle())

                Button {
                    dismiss()
                } label: {
                    Text("Back to Map")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(textSecondary)
                }
                .buttonStyle(PressableButtonStyle())
            }
            .padding(.bottom, 60)
        }
        .opacity(completeOpacity)
    }

    private func completeStat(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 28, weight: .black, design: .monospaced))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 10, weight: .black))
                .tracking(2)
                .foregroundStyle(color.opacity(0.6))
        }
    }

    // MARK: - Flow Control

    private func startBriefing() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            haptics.play(.heavyImpact)
            withAnimation(.spring(response: 0.42, dampingFraction: 0.80)) {
                briefingVisible = true
            }
            withAnimation(.spring(response: 0.45, dampingFraction: 0.78).delay(0.25)) {
                startVisible = true
            }
        }
    }

    private func startBeats() {
        haptics.play(.heavyImpact)
        withAnimation(.easeInOut(duration: 0.30)) {
            phase = .beats
        }
        currentBeatIndex = 0
        showCurrentBeat()
    }

    private func showCurrentBeat() {
        guard let beat = currentBeat else {
            startChallenge()
            return
        }
        beatVisible = false

        // Entry effect
        switch beat.entry {
        case .shake:
            isShaking.toggle()
        case .flash:
            isFlashing = true
        case .vignette:
            withAnimation { vignetteIntensity = 0.85 }
        case .normal:
            withAnimation { vignetteIntensity = 0.25 }
        }

        // Haptic
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            haptics.play(beat.haptic)
        }

        withAnimation(.spring(response: 0.35, dampingFraction: 0.75).delay(0.06)) {
            beatVisible = true
        }
    }

    private func advanceBeat() {
        guard beatVisible else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        withAnimation(.easeOut(duration: 0.22)) {
            beatVisible = false
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            if currentBeatIndex < scenario.beats.count - 1 {
                currentBeatIndex += 1
                showCurrentBeat()
            } else {
                startChallenge()
            }
        }
    }

    private func startChallenge() {
        haptics.play(.collision)
        switch scenario.challenge {
        case .decision(let dec):
            withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                phase = .decision
                vignetteIntensity = 0.5
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation { decisionCardsVisible = true }
                if case .timed(let s) = dec.urgency {
                    timerSeconds = s
                    startTimer(total: s)
                }
            }
        default:
            withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                phase = .game
                vignetteIntensity = 0.15
            }
        }
    }

    private func startTimer(total: Int) {
        timerTask?.cancel()
        timerTask = Task {
            for i in stride(from: total, through: 1, by: -1) {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if Task.isCancelled { return }
                await MainActor.run {
                    timerSeconds = i - 1
                    if i <= 4 { haptics.play(.tension) }
                }
            }
            await MainActor.run {
                if selectedOption == nil, let dec = currentDecision {
                    // Time's up — pick wrong
                    choose(dec.optionB.isCorrect ? dec.optionA : dec.optionB)
                }
            }
        }
    }

    private func choose(_ option: ScenarioOption) {
        timerTask?.cancel()
        selectedOption = option
        onDecision?(option)

        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            showConsequence(for: option)
        }
    }

    private func showConsequence(for option: ScenarioOption) {
        let c = option.consequence

        if c.type == .win {
            haptics.play(.success)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                haptics.play(.success)
            }
        } else {
            haptics.play(.error)
            withAnimation { vignetteIntensity = 1.0 }
        }

        withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
            phase = .consequence
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation { consequenceVisible = true }
        }

        if c.type == .win {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                withAnimation { showConfetti = true }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation { xpVisible = true }
                haptics.play(.success)
            }
        }
    }

    private func retry() {
        selectedOption = nil
        consequenceVisible = false
        xpVisible = false
        showConfetti = false

        withAnimation(.easeInOut(duration: 0.40)) {
            phase = .decision
            vignetteIntensity = 0.5
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            withAnimation { decisionCardsVisible = true }
            if let dec = currentDecision, case .timed(let s) = dec.urgency {
                timerSeconds = s
                startTimer(total: s)
            }
        }
    }

    private func goToComplete() {
        withAnimation(.easeInOut(duration: 0.50)) {
            phase = .complete
            vignetteIntensity = 0.15
        }

        withAnimation(.spring(response: 0.55, dampingFraction: 0.80).delay(0.3)) {
            completeScale = 1.0
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.2)) {
            completeOpacity = 1.0
        }

        haptics.play(.success)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            haptics.play(.success)
        }
    }
}

// MARK: - Entry Point: Lesson → Immersive Bridge

extension LessonView {
    /// Returns a ScenarioLesson if this lesson has an immersive version.
    static func immersiveScenario(for lesson: Lesson, world: World) -> ScenarioLesson? {
        ScenarioLibrary.scenario(for: lesson.id.lowercased(), world: world)
    }
}
