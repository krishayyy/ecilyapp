//
//  EcilyShaders.swift
//  ecily
//
//  SwiftUI view modifiers backed by EcilyShaders.metal.
//
//  iOS 17+ required — SwiftUI Shader API (View.colorEffect, ShaderLibrary) is iOS 17+.
//
//  Three public modifiers:
//    .ecilyGlow(color:intensity:)        — pulsing radial bloom
//    .ecilyLiquidGradient(colorA:colorB:speed:)  — flowing domain-warped gradient
//    .ecilyShimmer(active:color:width:speed:)    — diagonal premium sheen sweep
//
//  Performance note (read before adding to new surfaces):
//    These shaders run on the GPU every frame when a TimelineView is active.
//    Reserve them for hero moments: reward cards, level-up screens, shop highlights.
//    Do NOT apply to every cell in LazyVStack/LazyVGrid — that defeats the "hero"
//    impression and burns GPU unnecessarily. Aim for ≤3 active shaders on screen
//    simultaneously on iPhone 12 and below.
//
//  Accessibility:
//    All time-based effects respect @Environment(\.accessibilityReduceMotion).
//    When reduce motion is on, time is frozen at 0.0 — effects render a static frame.
//

import SwiftUI

// MARK: - iOS 17 availability guard
// All public API in this file is gated at the call site via @available.
// The internal TimelineView wrappers are iOS 17+ implicitly because
// ShaderLibrary itself requires iOS 17.


// ─────────────────────────────────────────────────────────────────────────────
// MARK: 1 — Glow / Bloom
// ─────────────────────────────────────────────────────────────────────────────

/// Wraps the `ecilyGlow` Metal shader as a SwiftUI colorEffect.
/// The glow pulses at ~1 Hz. On reduce-motion it renders the t=0 static glow.
///
/// Uses `.visualEffect` (iOS 17+) which provides a GeometryProxy so the shader
/// receives the correct view size without a separate GeometryReader.
@available(iOS 17.0, *)
private struct EcilyGlowModifier: ViewModifier {
    let color: Color
    let intensity: Float
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if reduceMotion {
            // Static frame — visualEffect with time frozen at 0
            content.visualEffect { vc, geo in
                vc.colorEffect(
                    ShaderLibrary.ecilyGlow(
                        .float2(geo.size),
                        .float(0.0),
                        .color(color),
                        .float(intensity)
                    )
                )
            }
        } else {
            TimelineView(.animation) { timeline in
                let t = Float(timeline.date.timeIntervalSinceReferenceDate)
                content.visualEffect { vc, geo in
                    vc.colorEffect(
                        ShaderLibrary.ecilyGlow(
                            .float2(geo.size),
                            .float(t),
                            .color(color),
                            .float(intensity)
                        )
                    )
                }
            }
        }
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: 2 — Liquid Gradient
// ─────────────────────────────────────────────────────────────────────────────

/// Wraps the `ecilyLiquidGrad` Metal shader as a SwiftUI colorEffect.
/// This replaces the view's pixel content with a flowing gradient. Use on a
/// plain Rectangle or RoundedRectangle background layer, not over rich content.
///
/// Uses `.visualEffect` (iOS 17+) to pass view size to the shader.
@available(iOS 17.0, *)
private struct EcilyLiquidGradientModifier: ViewModifier {
    let colorA: Color
    let colorB: Color
    let speed: Float
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if reduceMotion {
            // Frozen at t=0 — static gradient pose
            content.visualEffect { vc, geo in
                vc.colorEffect(
                    ShaderLibrary.ecilyLiquidGrad(
                        .float2(geo.size),
                        .float(0.0),
                        .color(colorA),
                        .color(colorB),
                        .float(speed)
                    )
                )
            }
        } else {
            TimelineView(.animation) { timeline in
                let t = Float(timeline.date.timeIntervalSinceReferenceDate)
                content.visualEffect { vc, geo in
                    vc.colorEffect(
                        ShaderLibrary.ecilyLiquidGrad(
                            .float2(geo.size),
                            .float(t),
                            .color(colorA),
                            .color(colorB),
                            .float(speed)
                        )
                    )
                }
            }
        }
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: 3 — Shimmer / Sheen
// ─────────────────────────────────────────────────────────────────────────────

/// Wraps the `ecilyShimmer` Metal shader as a SwiftUI colorEffect.
/// The sheen sweeps left-to-right every ~3.2 seconds.
/// When `active` is false the modifier is a no-op (no GPU work at all).
///
/// Uses `.visualEffect` (iOS 17+) to pass view size to the shader.
@available(iOS 17.0, *)
private struct EcilyShimmerModifier: ViewModifier {
    let active: Bool
    let color: Color
    let width: Float
    let speed: Float
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if !active || reduceMotion {
            // No-op when inactive or reduce-motion — zero GPU cost, zero TimelineView
            content
        } else {
            TimelineView(.animation) { timeline in
                let t = Float(timeline.date.timeIntervalSinceReferenceDate)
                content.visualEffect { vc, geo in
                    vc.colorEffect(
                        ShaderLibrary.ecilyShimmer(
                            .float2(geo.size),
                            .float(t),
                            .color(color),
                            .float(width),
                            .float(speed)
                        )
                    )
                }
            }
        }
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: — Public View extension
// ─────────────────────────────────────────────────────────────────────────────

@available(iOS 17.0, *)
extension View {

    /// Applies a pulsing radial glow/bloom effect using the `ecilyGlow` Metal shader.
    ///
    /// - Parameters:
    ///   - color:     Tint color for the glow ring. Defaults to Ecily gold.
    ///   - intensity: Glow strength 0–1. 0 = invisible, 1 = maximum. Defaults to 0.55.
    ///
    /// Usage:
    /// ```swift
    /// rewardCard
    ///     .ecilyGlow(color: EcilyDesign.Colors.gold, intensity: 0.6)
    /// ```
    ///
    /// Performance: GPU O(1)/pixel. Safe for a single hero card per screen.
    func ecilyGlow(
        color: Color = EcilyDesign.Colors.gold,
        intensity: Float = 0.55
    ) -> some View {
        self.modifier(EcilyGlowModifier(color: color, intensity: intensity))
    }

    /// Replaces the view's pixels with a time-driven domain-warped flowing gradient.
    ///
    /// Apply this to a plain background layer (Rectangle, RoundedRectangle).
    /// The underlying pixel color is synthesised — content behind will not show through
    /// unless you layer on top with `.overlay`.
    ///
    /// - Parameters:
    ///   - colorA: First gradient pole. Defaults to Ecily gold.
    ///   - colorB: Second gradient pole. Defaults to wallStreetGreen.
    ///   - speed:  Animation speed multiplier. 1.0 = moderate. Range 0.1–5.0.
    ///
    /// Usage:
    /// ```swift
    /// RoundedRectangle(cornerRadius: EcilyDesign.Radius.card)
    ///     .fill(.clear)
    ///     .ecilyLiquidGradient(
    ///         colorA: EcilyDesign.Colors.gold,
    ///         colorB: EcilyDesign.Colors.xpBlue,
    ///         speed: 0.7
    ///     )
    ///     .frame(height: 160)
    /// ```
    ///
    /// Performance: 2 noise evaluations + trig per pixel. Do not apply to >3 views at once.
    func ecilyLiquidGradient(
        colorA: Color = EcilyDesign.Colors.gold,
        colorB: Color = EcilyDesign.Colors.wallStreetGreen,
        speed: Float = 1.0
    ) -> some View {
        self.modifier(EcilyLiquidGradientModifier(colorA: colorA, colorB: colorB, speed: speed))
    }

    /// Sweeps a diagonal sheen highlight across the view — "premium" card effect.
    ///
    /// The highlight is a soft anti-aliased band at ~30° that sweeps left-to-right
    /// with a pause between passes (~3.2 s period at speed 1.0).
    ///
    /// - Parameters:
    ///   - active:  Pass `false` to fully disable the shader (zero GPU cost). Use to
    ///              gate the effect on reward/premium state.
    ///   - color:   Highlight color. Defaults to near-white (goldGlow).
    ///   - width:   Band width as a fraction of view width (0.05–0.40). Default 0.25.
    ///   - speed:   Sweep speed multiplier. Default 1.0 (~3.2 s per sweep at default width).
    ///
    /// Usage:
    /// ```swift
    /// premiumCard
    ///     .ecilyShimmer(active: item.isPremium)
    ///
    /// // Custom tint for a gold card:
    /// goldCard
    ///     .ecilyShimmer(active: true, color: EcilyDesign.Colors.goldGlow, width: 0.20)
    /// ```
    ///
    /// Performance: cheapest of the three — single smoothstep blend per pixel.
    /// Safe for every visible premium card simultaneously.
    func ecilyShimmer(
        active: Bool = true,
        color: Color = EcilyDesign.Colors.goldGlow,
        width: Float = 0.25,
        speed: Float = 1.0
    ) -> some View {
        self.modifier(EcilyShimmerModifier(active: active, color: color, width: width, speed: speed))
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: — Previews
// ─────────────────────────────────────────────────────────────────────────────

#Preview("Glow — Gold") {
    if #available(iOS 17.0, *) {
        ZStack {
            EcilyDesign.Colors.void.ignoresSafeArea()

            VStack(spacing: 24) {
                // Hero card with pulsing gold glow
                VStack(alignment: .leading, spacing: 8) {
                    Text("LEVEL UP")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .tracking(2)
                        .foregroundColor(EcilyDesign.Colors.gold)

                    Text("$12,450")
                        .font(.system(size: 32, weight: .black, design: .rounded).monospacedDigit())
                        .foregroundColor(.white)

                    Text("Portfolio value")
                        .font(EcilyDesign.Typography.label())
                        .foregroundColor(EcilyDesign.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(EcilyDesign.Spacing.lg)
                .background(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                        .fill(EcilyDesign.Colors.darkCard)
                        .overlay(
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                                .strokeBorder(EcilyDesign.Colors.gold.opacity(0.25), lineWidth: 0.5)
                        )
                )
                .ecilyGlow(color: EcilyDesign.Colors.gold, intensity: 0.65)
                .padding(.horizontal, 20)

                // Green variant
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                    .fill(EcilyDesign.Colors.darkCard)
                    .frame(height: 80)
                    .overlay(
                        Text("Investing World")
                            .font(EcilyDesign.Typography.headline())
                            .foregroundColor(.white)
                    )
                    .ecilyGlow(color: EcilyDesign.Colors.wallStreetGreen, intensity: 0.5)
                    .padding(.horizontal, 20)
            }
        }
    } else {
        Text("Requires iOS 17+")
    }
}

#Preview("Liquid Gradient") {
    if #available(iOS 17.0, *) {
        ZStack {
            EcilyDesign.Colors.void.ignoresSafeArea()

            VStack(spacing: 20) {
                // Gold → xpBlue (good for XP reward moments)
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                    .fill(Color.clear)
                    .ecilyLiquidGradient(
                        colorA: EcilyDesign.Colors.gold,
                        colorB: EcilyDesign.Colors.xpBlue,
                        speed: 0.6
                    )
                    .frame(height: 140)
                    .overlay(
                        VStack(spacing: 4) {
                            Text("XP EARNED")
                                .font(.system(size: 11, weight: .black, design: .rounded))
                                .tracking(2)
                                .foregroundColor(.white.opacity(0.7))
                            Text("+250 XP")
                                .font(.system(size: 28, weight: .black, design: .rounded).monospacedDigit())
                                .foregroundColor(.white)
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous))
                    .padding(.horizontal, 20)

                // Gold → wallStreetGreen (investing world hero)
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                    .fill(Color.clear)
                    .ecilyLiquidGradient(
                        colorA: EcilyDesign.Colors.wallStreetGreen,
                        colorB: EcilyDesign.Colors.goldDeep,
                        speed: 0.8
                    )
                    .frame(height: 100)
                    .overlay(
                        Text("Wall Street World")
                            .font(EcilyDesign.Typography.headline())
                            .foregroundColor(.white)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous))
                    .padding(.horizontal, 20)
            }
        }
    } else {
        Text("Requires iOS 17+")
    }
}

#Preview("Shimmer — Premium Card") {
    if #available(iOS 17.0, *) {
        ZStack {
            EcilyDesign.Colors.void.ignoresSafeArea()

            VStack(spacing: 24) {
                // Standard shimmer on a premium reward card
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("PREMIUM")
                            .font(.system(size: 11, weight: .black, design: .rounded))
                            .tracking(2)
                            .foregroundColor(EcilyDesign.Colors.gold)
                        Spacer()
                        Image(systemName: "star.fill")
                            .foregroundColor(EcilyDesign.Colors.gold)
                            .font(.system(size: 14))
                    }
                    Text("Streak Shield")
                        .font(EcilyDesign.Typography.headline())
                        .foregroundColor(.white)
                    Text("Protect your streak for one missed day.")
                        .font(EcilyDesign.Typography.body())
                        .foregroundColor(EcilyDesign.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(EcilyDesign.Spacing.lg)
                .background(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                        .fill(EcilyDesign.Colors.surface2)
                        .overlay(
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                                .strokeBorder(EcilyDesign.Colors.gold.opacity(0.2), lineWidth: 0.5)
                        )
                )
                .ecilyShimmer(active: true, color: EcilyDesign.Colors.goldGlow, width: 0.22, speed: 0.9)
                .padding(.horizontal, 20)

                // Non-premium card — shimmer off
                VStack(alignment: .leading, spacing: 8) {
                    Text("Standard Lesson")
                        .font(EcilyDesign.Typography.headline())
                        .foregroundColor(.white)
                    Text("No shimmer — active: false")
                        .font(EcilyDesign.Typography.body())
                        .foregroundColor(EcilyDesign.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(EcilyDesign.Spacing.lg)
                .background(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                        .fill(EcilyDesign.Colors.darkCard)
                )
                .ecilyShimmer(active: false)   // No-op — zero GPU cost
                .padding(.horizontal, 20)
            }
        }
    } else {
        Text("Requires iOS 17+")
    }
}
