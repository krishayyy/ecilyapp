import SwiftUI

struct SplashCinematicView: View {
    @Binding var isComplete: Bool
    @StateObject private var choreo = ChoreoBag()
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var cilyScale: CGFloat = 0.4
    @State private var cilyOpacity: Double = 0
    @State private var cilyY: CGFloat = -100
    @State private var cilyExpression: CilyExpression = .happy

    @State private var glowOpacity: Double = 0
    @State private var glowRadius: CGFloat = 0

    @State private var letterOffsets: [CGFloat] = [24, 24, 24, 24, 24]
    @State private var letterOpacities: [Double] = [0, 0, 0, 0, 0]

    @State private var taglineOpacity: Double = 0
    @State private var starsVisible = false

    private let letters = ["E", "C", "I", "L", "Y"]

    /// Returning users see their picked accent (cached to UserDefaults by
    /// onboarding — the splash runs pre-auth, before the Firestore user
    /// loads). First launch falls back to brand gold.
    private var splashAccent: Color {
        if let raw = UserDefaults.standard.string(forKey: "ecily_splash_accent"),
           let theme = AccentTheme(rawValue: raw) {
            return theme.color
        }
        return EcilyDesign.Colors.gold
    }

    var body: some View {
        ZStack {
            EcilyDesign.Colors.void.ignoresSafeArea()

            // Atmospheric glow behind Cily
            RadialGradient(
                colors: [
                    splashAccent.opacity(glowOpacity * 0.22),
                    splashAccent.opacity(glowOpacity * 0.08),
                    .clear
                ],
                center: UnitPoint(x: 0.5, y: 0.38),
                startRadius: 0,
                endRadius: 260
            )
            .blur(radius: 30)
            .ignoresSafeArea()

            // Star field
            if starsVisible {
                SplashStarFieldView()
                    .transition(.opacity)
                    .opacity(0.55)
            }

            VStack(spacing: 0) {
                Spacer()

                // Cily — the star of the show
                CilyMascotView(size: 118, expression: cilyExpression)
                    .scaleEffect(cilyScale)
                    .opacity(cilyOpacity)
                    .offset(y: cilyY)
                    // Soft tinted shadow, not a neon halo — opacity ≤0.28.
                    .shadow(
                        color: splashAccent.opacity(glowOpacity * 0.28),
                        radius: glowRadius, x: 0, y: 8
                    )

                Spacer().frame(height: 44)

                // Staggered "ECILY" letters
                HStack(spacing: 2) {
                    ForEach(Array(letters.enumerated()), id: \.offset) { i, letter in
                        Text(letter)
                            .font(EcilyDesign.Fonts.display(54, weight: .black))
                            .foregroundStyle(splashAccent)
                            .opacity(letterOpacities[i])
                            .offset(y: letterOffsets[i])
                    }
                }
                .shadow(color: splashAccent.opacity(glowOpacity * 0.22), radius: 16)

                Spacer().frame(height: 10)

                Text("Your money. Your future.")
                    .font(EcilyDesign.Fonts.display(15, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.40))
                    .tracking(2)
                    .opacity(taglineOpacity)

                Spacer()
                Spacer()
            }
        }
        .onAppear { runSequence() }
        .onDisappear { choreo.cancelAll() }
    }

    private func runSequence() {
        // Reduce Motion: opacity-only choreography — no drops, offsets or scaling.
        if reduceMotion {
            cilyScale = 1.0
            cilyY = 0
            letterOffsets = [0, 0, 0, 0, 0]
            withAnimation(.easeOut(duration: 0.4)) {
                starsVisible = true
                cilyOpacity = 1.0
                glowOpacity = 1.0
                glowRadius = 22
            }
            withAnimation(.easeOut(duration: 0.4).delay(0.3)) {
                letterOpacities = [1, 1, 1, 1, 1]
                taglineOpacity = 1.0
            }
            choreo.run(after: 1.6) {
                withAnimation(.easeOut(duration: 0.3)) {
                    letterOpacities = [0, 0, 0, 0, 0]
                    taglineOpacity = 0
                }
                choreo.run(after: 0.32) {
                    withAnimation(.easeInOut(duration: 0.3)) { isComplete = false }
                }
            }
            return
        }

        // Stars fade in immediately
        withAnimation(.easeOut(duration: 0.6)) { starsVisible = true }

        // Cily drops in with dramatic spring overshoot
        withAnimation(EcilyMotion.heroDrop.delay(0.25)) {
            cilyScale = 1.0
            cilyOpacity = 1.0
            cilyY = 0
        }

        // Glow blooms on landing
        withAnimation(EcilyMotion.flow.delay(0.62)) {
            glowOpacity = 1.0
            glowRadius = 22
        }

        // Cily celebrates on landing
        choreo.run(after: 0.65) {
            withAnimation(EcilyMotion.snap) {
                cilyExpression = .celebrating
            }
        }

        // Letters stagger in
        for i in 0..<5 {
            withAnimation(EcilyMotion.slam.delay(0.75 + Double(i) * EcilyMotion.staggerStep)) {
                letterOpacities[i] = 1.0
                letterOffsets[i] = 0
            }
        }

        // Tagline fades in
        withAnimation(.easeOut(duration: 0.55).delay(1.18)) {
            taglineOpacity = 1.0
        }

        // Cily settles to happy
        choreo.run(after: 1.35) {
            withAnimation(EcilyMotion.flow) {
                cilyExpression = .happy
            }
        }

        // Exit choreography — letters/tagline fade and the mascot settles to 0.92
        // so RootView's crossfade lands on a near-empty frame and the mascot can
        // carry through to EcilyLoadingView (same gold, same void, ~96pt scale).
        choreo.run(after: 2.3) {
            withAnimation(.easeOut(duration: 0.3)) {
                letterOpacities = [0, 0, 0, 0, 0]
                taglineOpacity = 0
                glowOpacity = 0.4
            }
            withAnimation(EcilyMotion.transition) {
                cilyScale = 0.92
            }
            choreo.run(after: 0.32) {
                withAnimation(.easeInOut(duration: 0.45)) {
                    isComplete = false
                }
            }
        }
    }
}

// MARK: - Star Field

struct SplashStarFieldView: View {
    private let stars: [SplashStar] = (0..<70).map { _ in SplashStar() }

    var body: some View {
        GeometryReader { geo in
            ForEach(stars) { star in
                Circle()
                    .fill(Color.white.opacity(star.opacity))
                    .frame(width: star.size, height: star.size)
                    .position(
                        x: star.x * geo.size.width,
                        y: star.y * geo.size.height
                    )
                    .blur(radius: star.size > 2 ? 0.5 : 0)
            }
        }
        .ignoresSafeArea()
    }
}

struct SplashStar: Identifiable {
    let id = UUID()
    let x       = CGFloat.random(in: 0...1)
    let y       = CGFloat.random(in: 0...1)
    let size    = CGFloat.random(in: 0.8...2.8)
    let opacity = Double.random(in: 0.08...0.55)
}
