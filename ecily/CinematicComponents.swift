//
//  CinematicComponents.swift
//  ecily
//
//  Reusable cinematic animation components: shake, counter, glitch, particles.
//

import SwiftUI

// MARK: - Screen Shake Modifier

struct ScreenShakeModifier: ViewModifier {
    let trigger: Bool

    @State private var shakeOffset = CGSize.zero

    func body(content: Content) -> some View {
        content
            .offset(shakeOffset)
            .keyframeAnimator(initialValue: CGSize.zero, trigger: trigger) { view, value in
                view.offset(value)
            } keyframes: { _ in
                KeyframeTrack(\.width) {
                    LinearKeyframe(0, duration: 0.01)
                    LinearKeyframe(-10, duration: 0.04)
                    LinearKeyframe(10, duration: 0.04)
                    LinearKeyframe(-8, duration: 0.04)
                    LinearKeyframe(8, duration: 0.04)
                    LinearKeyframe(-5, duration: 0.03)
                    LinearKeyframe(5, duration: 0.03)
                    LinearKeyframe(-2, duration: 0.03)
                    LinearKeyframe(0, duration: 0.03)
                }
                KeyframeTrack(\.height) {
                    LinearKeyframe(0, duration: 0.01)
                    LinearKeyframe(5, duration: 0.04)
                    LinearKeyframe(-5, duration: 0.04)
                    LinearKeyframe(4, duration: 0.04)
                    LinearKeyframe(-4, duration: 0.04)
                    LinearKeyframe(2, duration: 0.03)
                    LinearKeyframe(-2, duration: 0.03)
                    LinearKeyframe(0, duration: 0.06)
                }
            }
    }
}

extension View {
    func screenShake(trigger: Bool) -> some View {
        modifier(ScreenShakeModifier(trigger: trigger))
    }
}


// MARK: - Animated Number Counter

struct NumberCounter: View {
    let from: Double
    let to: Double
    let prefix: String
    let suffix: String
    let duration: Double
    let color: Color

    @State private var displayed: Double = 0
    @State private var appeared = false

    private var formatted: String {
        if abs(to) >= 100 {
            return prefix + String(format: "%.0f", displayed) + suffix
        } else {
            return prefix + String(format: "%.2f", displayed) + suffix
        }
    }

    var body: some View {
        Text(formatted)
            .font(EcilyDesign.Fonts.mono(72, weight: .black))
            .foregroundStyle(color)
            .contentTransition(.numericText(countsDown: to < from))
            .animation(
                .spring(response: duration * 0.88, dampingFraction: 0.92),
                value: displayed
            )
            .onAppear {
                guard !appeared else { return }
                appeared = true
                displayed = from
                withAnimation(.spring(response: duration * 0.88, dampingFraction: 0.92).delay(0.12)) {
                    displayed = to
                }
            }
    }
}

// MARK: - Vignette Overlay

struct VignetteOverlay: View {
    let intensity: Double  // 0 = none, 1 = full

    var body: some View {
        RadialGradient(
            colors: [
                .clear,
                .clear,
                .black.opacity(0.4 * intensity),
                .black.opacity(0.85 * intensity)
            ],
            center: .center,
            startRadius: 80,
            endRadius: 320
        )
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}


// MARK: - Flash Overlay

struct FlashOverlay: View {
    @Binding var isFlashing: Bool
    let color: Color

    var body: some View {
        color
            .opacity(isFlashing ? 0.85 : 0)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .animation(.easeOut(duration: 0.35), value: isFlashing)
            .onChange(of: isFlashing) { _, v in
                if v {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                        isFlashing = false
                    }
                }
            }
    }
}

// MARK: - Tension Timer Bar

struct TensionTimerBar: View {
    let totalSeconds: Int
    @Binding var secondsRemaining: Int
    let accentColor: Color

    @Environment(\.colorScheme) private var colorScheme
    @State private var digitPulse: CGFloat = 1.0
    @State private var barGlowing: Bool = false

    private var isDark: Bool { colorScheme == .dark }
    private var isUrgent: Bool { secondsRemaining <= 3 && secondsRemaining > 0 }

    private var fraction: Double {
        Double(secondsRemaining) / Double(max(totalSeconds, 1))
    }

    private var barColor: Color {
        if fraction > 0.5 { return accentColor }
        if fraction > 0.25 { return EcilyDesign.Colors.warning }
        return EcilyDesign.Colors.error
    }

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(isDark ? Color.white.opacity(0.12) : Color(hex: "#1A1A1A").opacity(0.10))

                    RoundedRectangle(cornerRadius: 4)
                        .fill(barColor)
                        .frame(width: max(0, geo.size.width * fraction))
                        .animation(.linear(duration: 1.0), value: fraction)
                        .shadow(color: isUrgent ? barColor.opacity(barGlowing ? 0.75 : 0.30) : .clear,
                                radius: barGlowing ? 8 : 3)
                }
            }
            .frame(height: isUrgent ? 7 : 5)
            .animation(.spring(response: 0.28, dampingFraction: 0.75), value: isUrgent)

            Text("\(secondsRemaining)s")
                .font(.system(size: isUrgent ? 15 : 11, weight: .black, design: .monospaced))
                .foregroundStyle(barColor)
                .scaleEffect(digitPulse)
                .animation(.spring(response: 0.25, dampingFraction: 0.75), value: isUrgent)
        }
        .onChange(of: secondsRemaining) { _, val in
            guard val > 0 else { return }
            if val <= 3 {
                // Digit pop
                withAnimation(.spring(response: 0.10, dampingFraction: 0.58)) { digitPulse = 1.22 }
                withAnimation(.spring(response: 0.22, dampingFraction: 0.75).delay(0.10)) { digitPulse = 1.0 }
                // Bar glow flash
                withAnimation(.easeIn(duration: 0.06)) { barGlowing = true }
                withAnimation(.easeOut(duration: 0.35).delay(0.06)) { barGlowing = false }
                // Escalating haptics — each second gets heavier
                switch val {
                case 3: UIImpactFeedbackGenerator(style: .light).impactOccurred()
                case 2: UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                case 1: UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                default: break
                }
            }
        }
    }
}

// MARK: - Mission Briefing Card

struct MissionBriefingCard: View {
    let scenario: ScenarioLesson
    let isVisible: Bool

    var body: some View {
        VStack(spacing: 12) {
            // World tag
            Text("— MISSION —")
                .font(EcilyDesign.Fonts.sans(11, weight: .black))
                .tracking(3.5)
                .foregroundStyle(scenario.accentColor.opacity(0.8))

            // Mission name
            Text(scenario.missionTitle)
                .font(EcilyDesign.Fonts.sans(38, weight: .black))
                .foregroundStyle(.white)
                .tracking(-0.5)
                .multilineTextAlignment(.center)

            // Lesson name
            Text(scenario.lessonTitle.uppercased())
                .font(EcilyDesign.Fonts.sans(13, weight: .semibold))
                .tracking(2.8)
                .foregroundStyle(.white.opacity(0.55))

            // Reward row
            HStack(spacing: 20) {
                missionStat(value: "+\(scenario.xpReward) XP", icon: "bolt.fill",
                            color: EcilyDesign.Colors.periwinkle)
                missionStat(value: "+\(scenario.coinReward) EC", icon: "circle.hexagongrid.fill",
                            color: EcilyDesign.Colors.gold)
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 36)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(
                            LinearGradient(
                                colors: [scenario.accentColor.opacity(0.6), scenario.accentColor.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: scenario.accentColor.opacity(0.25), radius: 30, y: 10)
        .opacity(isVisible ? 1 : 0)
        .scaleEffect(isVisible ? 1 : 0.88)
        .offset(y: isVisible ? 0 : 30)
        .animation(.spring(response: 0.50, dampingFraction: 0.80), value: isVisible)
    }

    private func missionStat(value: String, icon: String, color: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.sans(11, weight: .bold))
                .foregroundStyle(color)
            Text(value)
                .font(EcilyDesign.Fonts.mono(13, weight: .bold))
                .foregroundStyle(color)
        }
    }
}

// MARK: - Beat Slam View

struct BeatSlamView: View {
    let beat: ScenarioBeat
    let accentColor: Color
    let isActive: Bool

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.60) : Color(hex: "#1A1A1A").opacity(0.50) }

    var body: some View {
        VStack(spacing: 16) {
            if let stat = beat.stat {
                Text(stat.value)
                    .font(EcilyDesign.Fonts.mono(80, weight: .black))
                    .foregroundStyle(stat.color)
                    .scaleEffect(isActive ? 1.0 : 0.94)
                    .opacity(isActive ? 1 : 0)
                    .animation(EcilyMotion.slam.delay(0.05), value: isActive)

                Text(stat.label.uppercased())
                    .font(EcilyDesign.Fonts.sans(11, weight: .black))
                    .tracking(2.5)
                    .foregroundStyle(stat.color.opacity(0.7))
                    .opacity(isActive ? 1 : 0)
                    .offset(y: isActive ? 0 : 10)
                    .animation(.spring(response: 0.40, dampingFraction: 0.80).delay(0.15), value: isActive)
            }

            Text(beat.headline)
                .font(EcilyDesign.Fonts.sans(28, weight: .black))
                .foregroundStyle(textPrimary)
                .multilineTextAlignment(.center)
                .tracking(0.5)
                .opacity(isActive ? 1 : 0)
                .offset(y: isActive ? 0 : 20)
                .animation(.spring(response: 0.45, dampingFraction: 0.75).delay(0.08), value: isActive)

            if let sub = beat.subtext {
                Text(sub)
                    .font(EcilyDesign.Fonts.sans(16, weight: .medium))
                    .foregroundStyle(textSecondary)
                    .multilineTextAlignment(.center)
                    .opacity(isActive ? 1 : 0)
                    .offset(y: isActive ? 0 : 8)
                    .animation(.spring(response: 0.40, dampingFraction: 0.80).delay(0.20), value: isActive)
            }
        }
        .padding(.horizontal, 28)
    }
}

// MARK: - Beat Alert View (notification drop)

struct BeatAlertView: View {
    let beat: ScenarioBeat
    let isActive: Bool

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var cardSurface: Color   { isDark ? .white.opacity(0.09) : Color(hex: "#1A1A1A").opacity(0.04) }
    private var cardBorder: Color    { isDark ? .white.opacity(0.15) : Color(hex: "#1A1A1A").opacity(0.12) }

    var body: some View {
        VStack(spacing: 20) {
            // Notification card
            HStack(spacing: 14) {
                if let stat = beat.stat {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(stat.color.opacity(0.20))
                            .frame(width: 48, height: 48)
                        Text(stat.value)
                            .font(EcilyDesign.Fonts.mono(14, weight: .black))
                            .foregroundStyle(stat.color)
                    }
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(beat.headline)
                        .font(EcilyDesign.Fonts.sans(16, weight: .black))
                        .foregroundStyle(textPrimary)
                    if let sub = beat.subtext {
                        Text(sub)
                            .font(EcilyDesign.Fonts.sans(13, weight: .medium))
                            .foregroundStyle(textSecondary)
                    }
                }
                Spacer()
                if let stat = beat.stat {
                    Text(stat.value)
                        .font(EcilyDesign.Fonts.mono(20, weight: .black))
                        .foregroundStyle(stat.color)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(cardSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(beat.stat?.color.opacity(0.35) ?? cardBorder, lineWidth: 1)
                    )
            )
            .offset(y: isActive ? 0 : -80)
            .opacity(isActive ? 1 : 0)
            .animation(.spring(response: 0.42, dampingFraction: 0.68), value: isActive)
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Beat Split View

struct BeatSplitView: View {
    let left: String
    let right: String
    let leftColor: Color
    let rightColor: Color
    let headline: String
    let subtext: String?
    let isActive: Bool

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        VStack(spacing: 20) {
            Text(headline)
                .font(EcilyDesign.Fonts.sans(22, weight: .black))
                .foregroundStyle(textPrimary)
                .tracking(0.5)
                .opacity(isActive ? 1 : 0)
                .animation(.easeOut(duration: 0.30).delay(0.10), value: isActive)

            HStack(spacing: 12) {
                splitCard(label: left, color: leftColor, delay: 0.05)
                splitCard(label: right, color: rightColor, delay: 0.18)
            }
            .padding(.horizontal, 20)

            if let sub = subtext {
                Text(sub)
                    .font(EcilyDesign.Fonts.sans(14, weight: .medium))
                    .foregroundStyle(textSecondary)
                    .multilineTextAlignment(.center)
                    .opacity(isActive ? 1 : 0)
                    .animation(.easeOut(duration: 0.30).delay(0.35), value: isActive)
            }
        }
    }

    private func splitCard(label: String, color: Color, delay: Double) -> some View {
        Text(label)
            .font(EcilyDesign.Fonts.sans(20, weight: .black))
            .tracking(1.5)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 22)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(color.opacity(0.14))
                    .overlay(RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.40), lineWidth: 1.5))
            )
            .scaleEffect(isActive ? 1 : 0.94)
            .opacity(isActive ? 1 : 0)
            .animation(.spring(response: 0.40, dampingFraction: 0.75).delay(delay), value: isActive)
    }
}

// MARK: - Decision Card

struct DecisionCard: View {
    let option: ScenarioOption
    let isSelected: Bool
    let isDisabled: Bool
    let onTap: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var iconCircle: Color    { isDark ? .white.opacity(0.08) : Color(hex: "#1A1A1A").opacity(0.06) }
    private var cardSurface: Color   { isDark ? .white.opacity(0.07) : Color(hex: "#1A1A1A").opacity(0.04) }
    private var cardSurfaceSel: Color { isDark ? .white.opacity(0.14) : .white }
    private var cardBorder: Color    { isDark ? .white.opacity(0.15) : Color(hex: "#1A1A1A").opacity(0.12) }
    private var cardBorderSel: Color { isDark ? .white.opacity(0.70) : Color(hex: "#1A1A1A").opacity(0.50) }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 10) {
                Image(systemName: option.icon)
                    .font(EcilyDesign.Fonts.display(34, weight: .semibold))
                    .foregroundStyle(textPrimary)
                    .frame(width: 58, height: 58)
                    .background(Circle().fill(iconCircle))
                    .scaleEffect(isSelected ? 1.15 : 1.0)
                    .animation(.spring(response: 0.30, dampingFraction: 0.75), value: isSelected)

                Text(option.label)
                    .font(EcilyDesign.Fonts.sans(18, weight: .black))
                    .foregroundStyle(textPrimary)

                Text(option.sublabel)
                    .font(EcilyDesign.Fonts.sans(12, weight: .medium))
                    .foregroundStyle(textSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(isSelected ? cardSurfaceSel : cardSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(isSelected ? cardBorderSel : cardBorder,
                                    lineWidth: isSelected ? 2 : 1)
                    )
            )
            .shadow(color: isSelected ? (isDark ? .white.opacity(0.08) : .black.opacity(0.08)) : .clear,
                    radius: 16, y: 4)
            .opacity(isDisabled && !isSelected ? 0.35 : 1.0)
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(isDisabled)
    }
}

// MARK: - XP Explosion Label

struct XPExplosionLabel: View {
    let xp: Int
    let isVisible: Bool

    var body: some View {
        Text("+\(xp) XP")
            .font(EcilyDesign.Fonts.mono(52, weight: .black))
            .foregroundStyle(EcilyDesign.Colors.gold)
            .shadow(color: EcilyDesign.Colors.gold.opacity(0.20), radius: 4, y: 0)
            .opacity(isVisible ? 1 : 0)
            .offset(y: isVisible ? 0 : 12)
            .animation(.spring(response: 0.45, dampingFraction: 0.80), value: isVisible)
    }
}

// MARK: - Animated Checkmark (Win)

struct AnimatedCheckmark: View {
    let color: Color
    @State private var progress: CGFloat = 0
    @State private var innerScale: CGFloat = 0.5
    @State private var innerOpacity: Double = 0
    @State private var outerScale: CGFloat = 0.4
    @State private var outerOpacity: Double = 0
    @State private var ringPulse: Bool = false

    var body: some View {
        ZStack {
            // Outer ambient glow (pulsing)
            Circle()
                .fill(color.opacity(0.10))
                .frame(width: 160, height: 160)
                .scaleEffect(ringPulse ? 1.08 : 1.0)
                .opacity(outerOpacity)
                .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: ringPulse)

            // Mid fill ring
            Circle()
                .fill(color.opacity(0.20))
                .frame(width: 116, height: 116)
                .scaleEffect(outerScale)
                .opacity(outerOpacity)

            // Inner fill circle
            Circle()
                .fill(color.opacity(0.28))
                .frame(width: 86, height: 86)
                .scaleEffect(innerScale)
                .opacity(innerOpacity)

            // Checkmark stroke — larger
            CheckmarkShape()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: 5.5, lineCap: .round, lineJoin: .round))
                .frame(width: 46, height: 46)
                .animation(.easeOut(duration: 0.40).delay(0.18), value: progress)
        }
        .onAppear {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                innerScale = 1.0
                innerOpacity = 1.0
            }
            withAnimation(.spring(response: 0.46, dampingFraction: 0.70).delay(0.06)) {
                outerScale = 1.0
                outerOpacity = 1.0
            }
            withAnimation(.easeOut(duration: 0.35).delay(0.12)) {
                ringPulse = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                progress = 1.0
            }
        }
    }
}

struct CheckmarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.18, y: rect.height * 0.52))
        path.addLine(to: CGPoint(x: rect.width * 0.42, y: rect.height * 0.76))
        path.addLine(to: CGPoint(x: rect.width * 0.82, y: rect.height * 0.26))
        return path
    }
}

// MARK: - Animated X Mark (Lose)

struct AnimatedXMark: View {
    let color: Color
    @State private var firstArmScale: CGFloat = 0
    @State private var secondArmScale: CGFloat = 0
    @State private var circleScale: CGFloat = 0.6
    @State private var circleOpacity: Double = 0
    @State private var shaking = false

    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.18))
                .frame(width: 96, height: 96)
                .scaleEffect(circleScale)
                .opacity(circleOpacity)

            ZStack {
                Capsule()
                    .fill(color)
                    .frame(width: 4, height: 34)
                    .rotationEffect(.degrees(45))
                    .scaleEffect(y: firstArmScale)

                Capsule()
                    .fill(color)
                    .frame(width: 4, height: 34)
                    .rotationEffect(.degrees(-45))
                    .scaleEffect(y: secondArmScale)
            }
        }
        .screenShake(trigger: shaking)
        .onAppear {
            withAnimation(.spring(response: 0.40, dampingFraction: 0.75)) {
                circleScale = 1.0
                circleOpacity = 1.0
            }
            withAnimation(.easeOut(duration: 0.20).delay(0.12)) { firstArmScale = 1.0 }
            withAnimation(.easeOut(duration: 0.20).delay(0.22)) { secondArmScale = 1.0 }
            withAnimation(EcilyMotion.slam.delay(0.55)) {
                shaking.toggle()
            }
        }
    }
}

// MARK: - SwiftUI Confetti (Win)

struct ImmersiveConfettiView: View {
    @State private var pieces: [ImmersiveConfettiPiece] = (0..<32).map { _ in ImmersiveConfettiPiece() }
    @State private var active = false

    var body: some View {
        GeometryReader { geo in
            ForEach(pieces) { piece in
                RoundedRectangle(cornerRadius: 2)
                    .fill(piece.color)
                    .frame(width: piece.width, height: piece.height)
                    .rotationEffect(.degrees(piece.rotation))
                    .position(
                        x: piece.x * geo.size.width,
                        y: active
                            ? geo.size.height + 60
                            : piece.startY * geo.size.height * 0.45
                    )
                    .animation(
                        .spring(response: piece.duration, dampingFraction: 0.92).delay(piece.delay),
                        value: active
                    )
                    .opacity(active ? 0 : 1)
                    .animation(
                        .easeOut(duration: 0.28).delay(piece.delay + piece.duration * 0.72),
                        value: active
                    )
            }
        }
        .onAppear { active = true }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}

struct ImmersiveConfettiPiece: Identifiable {
    let id = UUID()
    let x: CGFloat = CGFloat.random(in: 0.05...0.95)
    let startY: CGFloat = CGFloat.random(in: -0.05...0.25)
    let width: CGFloat = CGFloat.random(in: 5...11)
    let height: CGFloat = CGFloat.random(in: 9...18)
    let rotation: Double = Double.random(in: 0...360)
    let duration: Double = Double.random(in: 1.1...2.0)
    let delay: Double = Double.random(in: 0...0.5)
    let color: Color = [
        EcilyDesign.Colors.gold,
        EcilyDesign.Colors.wallStreetGreen,
        EcilyDesign.Colors.periwinkle,
        EcilyDesign.Colors.error,
        Color.white.opacity(0.9)
    ].randomElement() ?? Color.white.opacity(0.9)
}

// MARK: - Lesson Cinematic Container

/// State-machine wrapper: shows CinematicIntroView (defined in LessonView.swift)
/// first, then transitions to LessonView when the user taps "DROP IN".
struct LessonCinematicContainer: View {
    let world: World
    let lesson: Lesson
    var onWillNavigateNext: (() -> Void)? = nil

    @EnvironmentObject private var userVM: UserViewModel
    @State private var droppedIn = false

    var body: some View {
        Group {
            if droppedIn {
                InteractiveLessonView(
                    world: world,
                    lesson: lesson,
                    onWillNavigateNext: onWillNavigateNext
                )
                .environmentObject(userVM)
                .transition(.opacity)
            } else {
                CinematicIntroView(world: world, lesson: lesson) {
                    withAnimation(.easeOut(duration: 0.35)) {
                        droppedIn = true
                    }
                }
                .transition(.opacity)
            }
        }
    }
}

