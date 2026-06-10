import SwiftUI

struct SplashCinematicView: View {
    @Binding var isComplete: Bool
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

    var body: some View {
        ZStack {
            EcilyDesign.Colors.void.ignoresSafeArea()

            // Atmospheric glow behind Cily
            RadialGradient(
                colors: [
                    EcilyDesign.Colors.gold.opacity(glowOpacity * 0.22),
                    EcilyDesign.Colors.goldDeep.opacity(glowOpacity * 0.08),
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
                    .shadow(
                        color: EcilyDesign.Colors.gold.opacity(glowOpacity * 0.55),
                        radius: glowRadius, x: 0, y: 8
                    )

                Spacer().frame(height: 44)

                // Staggered "ECILY" letters
                HStack(spacing: 2) {
                    ForEach(Array(letters.enumerated()), id: \.offset) { i, letter in
                        Text(letter)
                            .font(.system(size: 54, weight: .black, design: .rounded))
                            .foregroundStyle(EcilyDesign.Colors.gold)
                            .opacity(letterOpacities[i])
                            .offset(y: letterOffsets[i])
                    }
                }
                .shadow(color: EcilyDesign.Colors.gold.opacity(glowOpacity * 0.45), radius: 24)

                Spacer().frame(height: 10)

                Text("Your money. Your future.")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.40))
                    .tracking(2)
                    .opacity(taglineOpacity)

                Spacer()
                Spacer()
            }
        }
        .onAppear { runSequence() }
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
                glowRadius = 55
            }
            withAnimation(.easeOut(duration: 0.4).delay(0.3)) {
                letterOpacities = [1, 1, 1, 1, 1]
                taglineOpacity = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                withAnimation(.easeOut(duration: 0.3)) {
                    letterOpacities = [0, 0, 0, 0, 0]
                    taglineOpacity = 0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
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
        withAnimation(.spring(response: 0.45, dampingFraction: 0.72).delay(0.62)) {
            glowOpacity = 1.0
            glowRadius = 55
        }

        // Cily celebrates on landing
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.68)) {
                cilyExpression = .celebrating
            }
        }

        // Letters stagger in
        for i in 0..<5 {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.70).delay(0.75 + Double(i) * 0.065)) {
                letterOpacities[i] = 1.0
                letterOffsets[i] = 0
            }
        }

        // Tagline fades in
        withAnimation(.easeOut(duration: 0.55).delay(1.18)) {
            taglineOpacity = 1.0
        }

        // Cily settles to happy
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.35) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.78)) {
                cilyExpression = .happy
            }
        }

        // Exit choreography — letters/tagline fade and the mascot settles to 0.92
        // so RootView's crossfade lands on a near-empty frame and the mascot can
        // carry through to EcilyLoadingView (same gold, same void, ~96pt scale).
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
            withAnimation(.easeOut(duration: 0.3)) {
                letterOpacities = [0, 0, 0, 0, 0]
                taglineOpacity = 0
                glowOpacity = 0.4
            }
            withAnimation(EcilyMotion.transition) {
                cilyScale = 0.92
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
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
