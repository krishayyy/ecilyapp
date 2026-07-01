import SwiftUI

/// The loading screen, Opal-style: the brand mark — a slim italic serif "e"
/// (Euler's number, the constant behind compound growth) — appears dead center,
/// holds a beat, then "cily" fades in to its right while the "e" glides left,
/// the two settling into the wordmark "ecily." Pure typography on the void.
struct SplashCinematicView: View {
    @Binding var isComplete: Bool
    @StateObject private var choreo = ChoreoBag()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // The hero "e"
    @State private var eOpacity: Double = 0
    @State private var eScale: CGFloat = 0.74
    @State private var eDrift: CGFloat = 10        // tiny settle from below

    // The tail "cily"
    @State private var cilyOpacity: Double = 0
    @State private var cilySlide: CGFloat = 12     // slides in from the right
    @State private var cilyWidth: CGFloat = 0      // measured, to re-center the "e"

    // Word assembled? false = "e" parked at screen center; true = full word centered.
    @State private var assembled = false

    @State private var glowOpacity: Double = 0
    @State private var glowRadius: CGFloat = 0
    @State private var starsVisible = false

    private let wordSize: CGFloat = 98
    private let kern: CGFloat = 1                   // gap between "e" and "cily"

    /// How far right to shove the centered word so ONLY the "e" sits dead center.
    /// = half of everything that isn't the "e" (the tail + the gap).
    private var recenterShift: CGFloat { (cilyWidth + kern) / 2 }

    /// Returning users see their picked accent (cached to UserDefaults by
    /// onboarding; the splash runs pre-auth, before Firestore loads). First
    /// launch falls back to brand gold.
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

            // Soft accent bloom behind the wordmark
            RadialGradient(
                colors: [
                    splashAccent.opacity(glowOpacity * 0.20),
                    splashAccent.opacity(glowOpacity * 0.06),
                    .clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: 240
            )
            .blur(radius: 32)
            .ignoresSafeArea()

            // Faint celestial dust (brand continuity, kept low so the word leads)
            if starsVisible {
                SplashStarFieldView()
                    .transition(.opacity)
                    .opacity(0.40)
            }

            // The wordmark. Laid out as the full word "ecily"; in phase one the
            // whole row is shoved right so the "e" lands dead center, then it
            // glides back to 0 (the "e" slides left) as "cily" appears.
            HStack(alignment: .firstTextBaseline, spacing: kern) {
                Text("e")
                    .font(.system(size: wordSize, weight: .regular, design: .serif))
                    .italic()
                    .foregroundStyle(splashAccent)
                    .opacity(eOpacity)
                    .scaleEffect(eScale)
                    .offset(y: eDrift)

                Text("cily")
                    .font(.system(size: wordSize, weight: .regular, design: .serif))
                    .foregroundStyle(splashAccent)
                    .opacity(cilyOpacity)
                    .offset(x: cilySlide)
                    .background(
                        GeometryReader { g in
                            Color.clear.preference(key: CilyWidthKey.self, value: g.size.width)
                        }
                    )
            }
            .shadow(color: splashAccent.opacity(glowOpacity * 0.30), radius: glowRadius)
            .offset(x: assembled ? 0 : recenterShift)
            .onPreferenceChange(CilyWidthKey.self) { cilyWidth = $0 }
        }
        .onAppear { runSequence() }
        .onDisappear { choreo.cancelAll() }
    }

    private func runSequence() {
        // Debug holds (match the app's launch-arg convention): freeze a phase so
        // it can be screenshot-verified without racing the animation.
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-splash-e") {            // just the "e", dead center
            starsVisible = true; eOpacity = 1; eScale = 1; eDrift = 0
            glowOpacity = 0.55; glowRadius = 14; assembled = false
            return
        }
        if args.contains("-splash-word") {         // assembled "ecily", held
            starsVisible = true; eOpacity = 1; eScale = 1; eDrift = 0
            cilyOpacity = 1; cilySlide = 0; assembled = true
            glowOpacity = 1; glowRadius = 24
            return
        }

        // Reduce Motion: no glides, drops or scaling — the word is just there.
        if reduceMotion {
            eScale = 1; eDrift = 0; cilySlide = 0; assembled = true
            withAnimation(.easeOut(duration: 0.4)) {
                starsVisible = true
                eOpacity = 1; cilyOpacity = 1
                glowOpacity = 1; glowRadius = 20
            }
            choreo.run(after: 1.7) {
                withAnimation(.easeOut(duration: 0.32)) {
                    eOpacity = 0; cilyOpacity = 0; glowOpacity = 0
                }
                choreo.run(after: 0.34) {
                    withAnimation(.easeInOut(duration: 0.4)) { isComplete = false }
                }
            }
            return
        }

        // Dust drifts in
        withAnimation(.easeOut(duration: 0.7)) { starsVisible = true }

        // The "e" arrives, dead center, with a gentle settle
        choreo.run(after: 0.18) {
            Haptics.soft()
            withAnimation(EcilyMotion.cinematic) {
                eOpacity = 1; eScale = 1; eDrift = 0
            }
            withAnimation(EcilyMotion.flow.delay(0.05)) {
                glowOpacity = 0.55; glowRadius = 14
            }
        }

        // Assemble: "e" glides left, "cily" fades + slides in beside it
        choreo.run(after: 0.95) {
            Haptics.tick()
            withAnimation(.spring(response: 0.62, dampingFraction: 0.82)) {
                assembled = true
                cilySlide = 0
            }
            withAnimation(.easeOut(duration: 0.5)) { cilyOpacity = 1 }
            withAnimation(EcilyMotion.flow.delay(0.1)) {
                glowOpacity = 1; glowRadius = 24
            }
        }

        // Hold, then exit — fade the word, hand off to RootView's crossfade
        choreo.run(after: 2.5) {
            withAnimation(.easeOut(duration: 0.35)) {
                eOpacity = 0; cilyOpacity = 0; glowOpacity = 0.3; glowRadius = 14
            }
            choreo.run(after: 0.32) {
                withAnimation(.easeInOut(duration: 0.45)) { isComplete = false }
            }
        }
    }
}

/// The static "ecily" wordmark — an italic serif "e" (Euler's number) joined to
/// "cily". Shared by the loading screen so the boot reads as one moment.
struct EcilyWordmark: View {
    var size: CGFloat = 84
    var accent: Color = EcilyDesign.Colors.gold

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 1) {
            Text("e")
                .font(.system(size: size, weight: .regular, design: .serif))
                .italic()
            Text("cily")
                .font(.system(size: size, weight: .regular, design: .serif))
        }
        .foregroundStyle(accent)
    }
}

/// Measures the rendered width of "cily" so we know exactly how far to shift the
/// row to park the "e" at screen center before the word assembles.
private struct CilyWidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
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
