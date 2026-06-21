//
//  ExploreCanvasStyle.swift
//  ecily
//
//  The shared visual language for explore canvases, chrome, area fills,
//  success bursts, stage dots. Every interactive (generic archetype or
//  bespoke flagship) draws from this kit so the whole lesson layer feels
//  like one hand made it.
//

import SwiftUI

// MARK: - Bespoke Canvas Contract

/// Everything a bespoke multi-stage canvas needs from the lesson player.
/// Flagship canvases take exactly this and nothing else, so the fleet of
/// interactives stays drop-in interchangeable.
struct BespokeCanvasContext {
    let accent: Color
    let fg: Color
    let isDark: Bool
    let reduceMotion: Bool
    /// Fire after EACH stage goal lands (drives haptics + dots upstream).
    let onStageComplete: (Int) -> Void
    /// Fire once when the final stage lands, unlocks Continue.
    let onAllComplete: () -> Void
}

// MARK: - Canvas Chrome

/// The standard housing: layered surface (vertical depth gradient, not flat),
/// hairline top highlight, border that warms to success. One chrome for all
/// canvases, the variation lives inside.
struct ExploreCanvasChrome<Content: View>: View {
    let accent: Color
    let fg: Color
    let isDark: Bool
    let succeeded: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(18)
            .frame(maxWidth: .infinity)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(
                            LinearGradient(
                                colors: isDark
                                    ? [Color.white.opacity(0.07), Color.white.opacity(0.03)]
                                    : [Color.white.opacity(0.95), Color.white.opacity(0.75)],
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                    // Accent atmosphere pooled at the top of the canvas
                    RoundedRectangle(cornerRadius: 24)
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(isDark ? 0.10 : 0.06), .clear],
                                startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.55)
                            )
                        )
                    // Hairline top highlight, the "glass edge"
                    RoundedRectangle(cornerRadius: 24)
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(isDark ? 0.18 : 0.9),
                                         Color.white.opacity(0.0)],
                                startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.4)
                            ),
                            lineWidth: 1
                        )
                    RoundedRectangle(cornerRadius: 24)
                        .strokeBorder(
                            succeeded ? EcilyDesign.Colors.success.opacity(0.55)
                                      : fg.opacity(0.10),
                            lineWidth: succeeded ? 1.5 : 1
                        )
                }
            )
            .shadow(color: (succeeded ? EcilyDesign.Colors.success : accent)
                        .opacity(isDark ? 0.12 : 0.18),
                    radius: 18, y: 8)
            .animation(EcilyMotion.snap, value: succeeded)
    }
}

// MARK: - Stage Dots

/// Progress through a multi-stage interactive: done dots filled, the current
/// one stretched and breathing, the rest waiting.
struct ExploreStageDots: View {
    let total: Int
    let current: Int          // index of the active stage; == total when done
    let accent: Color
    let fg: Color
    let reduceMotion: Bool

    @State private var breathe = false

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { i in
                Capsule()
                    .fill(i < current ? EcilyDesign.Colors.success
                          : i == current ? accent : fg.opacity(0.15))
                    .frame(width: i == current ? 22 : 7, height: 7)
                    .opacity(i == current && breathe && !reduceMotion ? 0.55 : 1)
            }
            Spacer()
            Text(current >= total ? "DONE" : "STEP \(current + 1) OF \(total)")
                .font(EcilyDesign.Fonts.mono(10, weight: .black))
                .tracking(1.5)
                .foregroundColor(current >= total
                                 ? EcilyDesign.Colors.success : fg.opacity(0.4))
                .contentTransition(.numericText())
        }
        .animation(EcilyMotion.snap, value: current)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                breathe = true
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Stage progress")
        .accessibilityValue(current >= total ? "All steps complete"
                            : "Step \(current + 1) of \(total)")
    }
}

// MARK: - Area Fill

/// The gradient pooled under a curve, what separates "chart" from "alive."
/// Pass the same path points used for the stroke; this closes them to the
/// baseline and fills with a vertical accent fade.
struct CurveAreaFill: View {
    let points: [CGPoint]
    let height: CGFloat
    let color: Color

    var body: some View {
        guard points.count > 1 else { return AnyView(EmptyView()) }
        var path = Path()
        path.move(to: CGPoint(x: points[0].x, y: height))
        for p in points { path.addLine(to: p) }
        path.addLine(to: CGPoint(x: points[points.count - 1].x, y: height))
        path.closeSubpath()
        return AnyView(
            path.fill(
                LinearGradient(
                    colors: [color.opacity(0.30), color.opacity(0.02)],
                    startPoint: .top, endPoint: .bottom
                )
            )
        )
    }
}

// MARK: - Success Burst

/// A one-shot radial burst of motes when a goal lands. Seeded per-particle
/// physics (no Date/random at render), fades itself out, reduce-motion →
/// a single soft glow bloom instead.
struct SuccessBurst: View {
    let color: Color
    let trigger: Int               // increment to fire
    let reduceMotion: Bool

    @State private var firedAt: Int = 0
    @State private var animating = false

    private struct Mote: Identifiable {
        let id: Int
        let angle: Double
        let distance: CGFloat
        let size: CGFloat
        let delay: Double
    }

    private var motes: [Mote] {
        (0..<14).map { i in
            let golden = Double(i) * 2.399963        // golden-angle spread
            return Mote(
                id: i,
                angle: golden,
                distance: 46 + CGFloat((i * 13) % 34),
                size: 4 + CGFloat((i * 7) % 5),
                delay: Double((i * 5) % 10) * 0.012
            )
        }
    }

    var body: some View {
        ZStack {
            // Invisible until first triggered, motes start at the center the
            // instant a burst fires, then fly out and fade.
            if reduceMotion {
                Circle()
                    .fill(color.opacity(animating || firedAt == 0 ? 0 : 0.35))
                    .frame(width: 80, height: 80)
                    .blur(radius: 18)
            } else {
                ForEach(motes) { mote in
                    Circle()
                        .fill(color)
                        .frame(width: mote.size, height: mote.size)
                        .offset(
                            x: animating ? cos(mote.angle) * mote.distance : 0,
                            y: animating ? sin(mote.angle) * mote.distance : 0
                        )
                        .opacity(animating || firedAt == 0 ? 0 : 0.9)
                        .animation(
                            .easeOut(duration: 0.7).delay(mote.delay),
                            value: animating
                        )
                }
            }
        }
        .allowsHitTesting(false)
        .onChange(of: trigger) { _, newValue in
            guard newValue != firedAt else { return }
            firedAt = newValue
            animating = false
            withAnimation(reduceMotion ? .easeOut(duration: 0.6) : nil) {
                animating = true
            }
        }
    }
}

// MARK: - Loss Burst

/// The honest counterpart to `SuccessBurst`, fired when a decision goes WRONG.
/// Motes DRAIN inward and fall (a contraction, never a celebration), in the
/// warning amber the whole stakes layer uses for a survivable loss, so the
/// flourish never biases the fleet toward "always pretty." Seeded per-particle
/// physics (no Date/random at render); reduce-motion → a single soft amber
/// dim-pulse instead of moving particles.
struct LossBurst: View {
    /// Defaults to the honest amber a survivable loss reads in, callers can
    /// pass `.dangerRed` for a harder, money-lost sting.
    var color: Color = EcilyDesign.Colors.warning
    let trigger: Int               // increment to fire
    let reduceMotion: Bool

    @State private var firedAt: Int = 0
    @State private var animating = false

    private struct Mote: Identifiable {
        let id: Int
        let angle: Double
        let distance: CGFloat
        let size: CGFloat
        let delay: Double
    }

    private var motes: [Mote] {
        (0..<12).map { i in
            let golden = Double(i) * 2.399963        // golden-angle spread
            return Mote(
                id: i,
                angle: golden,
                distance: 40 + CGFloat((i * 11) % 30),
                size: 3 + CGFloat((i * 5) % 4),
                delay: Double((i * 5) % 10) * 0.012
            )
        }
    }

    var body: some View {
        ZStack {
            if reduceMotion {
                // A single amber dim-pulse: the loss reads without motion.
                Circle()
                    .fill(color.opacity(animating || firedAt == 0 ? 0 : 0.30))
                    .frame(width: 80, height: 80)
                    .blur(radius: 18)
            } else {
                ForEach(motes) { mote in
                    Circle()
                        .fill(color)
                        .frame(width: mote.size, height: mote.size)
                        // Start flung OUT, then drain back to center and sink:
                        // the opposite gesture to SuccessBurst's bloom.
                        .offset(
                            x: animating ? 0 : cos(mote.angle) * mote.distance,
                            y: animating ? 16 : sin(mote.angle) * mote.distance
                        )
                        .opacity(animating || firedAt == 0 ? 0 : 0.85)
                        .animation(
                            .easeIn(duration: 0.6).delay(mote.delay),
                            value: animating
                        )
                }
            }
        }
        .allowsHitTesting(false)
        .onChange(of: trigger) { _, newValue in
            guard newValue != firedAt else { return }
            firedAt = newValue
            animating = false
            withAnimation(reduceMotion ? .easeOut(duration: 0.6) : nil) {
                animating = true
            }
        }
    }
}

// MARK: - Insight Reveal

/// The payoff line that lands when a stage completes, slides up under the
/// canvas with the success check. Shared so every interactive's "aha" reads
/// identically.
struct StageInsight: View {
    let text: String
    let fg: Color

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(EcilyDesign.Fonts.sans(15, weight: .semibold))
                .foregroundStyle(EcilyDesign.Colors.success)
                .padding(.top, 1)
            Text(text)
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(fg.opacity(0.85))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .transition(.opacity.combined(with: .offset(y: 8)))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Draggable Value Pill

/// A grabbable readout used across canvases, mono value, accent border,
/// scales slightly while dragging so the finger knows it owns it.
struct ValuePill: View {
    let label: String
    let value: String
    let color: Color
    let fg: Color
    var isActive: Bool = false

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(EcilyDesign.Fonts.mono(9, weight: .black))
                .tracking(1.2)
                .foregroundColor(fg.opacity(0.45))
            Text(value)
                .font(EcilyDesign.Fonts.mono(17, weight: .bold))
                .foregroundColor(color)
                .contentTransition(.numericText())
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(color.opacity(0.10))
                .overlay(Capsule().strokeBorder(color.opacity(isActive ? 0.7 : 0.3),
                                                lineWidth: isActive ? 1.5 : 1))
        )
        .scaleEffect(isActive ? 1.05 : 1.0)
        .animation(EcilyMotion.tap, value: isActive)
    }
}
