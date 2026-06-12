//
//  LessonNarrativeSlides.swift
//  ecily
//
//  Narrative slides — why-it-matters, myth buster, action step.
//  Extracted from LessonView.swift (pure relocation — no behavior change).
//

import SwiftUI

// MARK: - Why It Matters Slide

struct WhyItMattersSlideView: View {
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
            withAnimation(EcilyMotion.flow) { headerIn = true }
            withAnimation(EcilyMotion.cinematic.delay(0.1)) { iconPulse = true }
            withAnimation(EcilyMotion.transition.delay(0.18)) { cardIn = true }
            withAnimation(EcilyMotion.flow.delay(0.42)) { footerIn = true }
        }
    }
}

// MARK: - Myth Buster Slide

struct MythBusterSlideView: View {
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
                        // Token sweep: no EcilyMotion token within ~15% — intentional
                        // repeatCount micro-wiggle at the damping floor. Kept as authored.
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
            // Token sweep: no EcilyMotion token within ~15% — intentional
            // repeatCount shake at the damping floor. Kept as authored.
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
            withAnimation(EcilyMotion.flow) { headerIn = true }
            // 2. Myth card drops in
            withAnimation(EcilyMotion.heroDrop.delay(0.15)) { mythIn = true }
        }
        // 3–7: timed beats, cancellable — `.task` dies with the view, so haptics
        // and glow can never fire after the learner swipes away mid-sequence.
        .task {
            // 3. Myth shakes briefly (0.55s) — shake/wiggle are spatial movement,
            //    so they're skipped under reduce motion; the haptic still lands.
            try? await Task.sleep(nanoseconds: 550_000_000)
            guard !Task.isCancelled else { return }
            if !reduceMotion {
                mythShake.toggle()
                xWiggle.toggle()
            }
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()

            // 4. Strike through the myth (0.95s)
            try? await Task.sleep(nanoseconds: 400_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.35)) { struckThrough = true }

            // 5. Truth rises up (1.15s)
            try? await Task.sleep(nanoseconds: 200_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(EcilyMotion.heroDrop) { truthIn = true }
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()

            // 6. Check icon pops (1.35s)
            try? await Task.sleep(nanoseconds: 200_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(EcilyMotion.slam) { checkPop = true }

            // 7. Truth glow peaks once (1.6s), then decays to static (2.1s)
            try? await Task.sleep(nanoseconds: 250_000_000)
            guard !Task.isCancelled else { return }
            if reduceMotion {
                truthGlow = true
                truthSettled = true
            } else {
                withAnimation(.easeOut(duration: 0.35)) { truthGlow = true }
                try? await Task.sleep(nanoseconds: 500_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeOut(duration: 0.6)) { truthSettled = true }
            }
        }
    }
}

// MARK: - Action Step Slide ("do this today")

struct ActionStepSlideView: View {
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
                        RoundedRectangle(cornerRadius: 16)
                            .fill(cardFill)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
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
            withAnimation(EcilyMotion.flow) { headerIn = true }
            // Subtitle
            withAnimation(EcilyMotion.flow.delay(0.15)) { subtitleIn = true }
            // Steps stagger in via EcilyMotion.entry
            stepsIn = true
        }
        // Timed beats, cancellable — no haptic can land after the slide is gone.
        .task {
            // Bolt zaps once (0.18s), then sits still.
            // Token sweep: 0.15/0.65 repeatCount micro-zap has no EcilyMotion
            // token within ~15% — intentional wiggle, kept as authored.
            try? await Task.sleep(nanoseconds: 180_000_000)
            guard !Task.isCancelled else { return }
            if !reduceMotion {
                withAnimation(.spring(response: 0.15, dampingFraction: 0.65).repeatCount(3, autoreverses: true)) {
                    boltZap = true
                }
            }

            // One haptic when the first step lands (0.35s)…
            try? await Task.sleep(nanoseconds: 170_000_000)
            guard !Task.isCancelled else { return }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()

            // …one when the last lands (no per-step haptic spam)
            let lastDelay = Double(max(0, steps.count - 1)) * EcilyMotion.staggerStep
            try? await Task.sleep(nanoseconds: UInt64(lastDelay * 1_000_000_000))
            guard !Task.isCancelled else { return }
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
    }
}
