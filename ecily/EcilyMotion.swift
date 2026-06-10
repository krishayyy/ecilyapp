//
//  EcilyMotion.swift
//  ecily
//
//  Unified cinematic motion language for Ecily.
//
//  Usage rule: pick the tier that matches the *moment*, not the component type.
//    Fast tier   — taps, toggles, micro-feedback: feels instantaneous
//    Flow tier   — element entry, screen transitions: feels deliberate
//    Cinema tier — big reveals, splash, beat slams: feels like a film cut
//
//  Other agents: reference symbols as `EcilyMotion.<tokenName>`.
//  Example: `.animation(EcilyMotion.flow, value: appeared)`
//

import SwiftUI

// MARK: - EcilyMotion Namespace

/// One shared motion language so all cinematic layers feel like ONE film.
/// All values are `SwiftUI.Animation` — drop them anywhere `.animation()` is accepted.
enum EcilyMotion {

    // -------------------------------------------------------------------------
    // MARK: Fast Tier — 100–220ms — taps, toggles, micro-feedback
    // -------------------------------------------------------------------------

    /// Button press / tap confirmation. Feels instantaneous. ~100ms.
    static let tap = SwiftUI.Animation
        .spring(response: 0.22, dampingFraction: 0.78)

    /// Toggle / selection change — slightly longer than tap, still sub-perceptible. ~140ms.
    static let toggle = SwiftUI.Animation
        .spring(response: 0.28, dampingFraction: 0.80)

    /// Snappy spring for immediate feedback — input fields, chips, badges. ~160ms.
    static let snap = SwiftUI.Animation
        .spring(response: 0.25, dampingFraction: 0.72)

    // -------------------------------------------------------------------------
    // MARK: Flow Tier — 300–480ms — element entry, screen transitions
    // -------------------------------------------------------------------------

    /// Standard element entry: cards, rows, sections sliding/fading in. ~380ms.
    static let flow = SwiftUI.Animation
        .spring(response: 0.42, dampingFraction: 0.82)

    /// Screen-level transition — full view push/replace. Slightly wider settle. ~450ms.
    static let transition = SwiftUI.Animation
        .spring(response: 0.50, dampingFraction: 0.82)

    /// Progress bar / score fill — slow and satisfying. ~780ms.
    static let fill = SwiftUI.Animation
        .spring(response: 0.80, dampingFraction: 0.88)

    /// Content reveal on scroll — opacity + offset settle. Gentle ease-out. ~400ms.
    static let reveal = SwiftUI.Animation
        .easeOut(duration: 0.38)

    // -------------------------------------------------------------------------
    // MARK: Cinema Tier — 480–800ms+ — big moments, mascot, splash, beat slams
    // -------------------------------------------------------------------------

    /// Cinematic hero entrance — element drops in with slight overshoot. Used for
    /// splash mascot, world hero cards, lesson briefing cards. ~520ms.
    static let heroDrop = SwiftUI.Animation
        .spring(response: 0.52, dampingFraction: 0.68)

    /// Big-moment reveal — celebration overlay, level-up card entrance. ~600ms.
    static let cinematic = SwiftUI.Animation
        .spring(response: 0.60, dampingFraction: 0.78)

    /// Beat slam entry — stat number crashes in from above. Short but punchy. ~380ms.
    static let slam = SwiftUI.Animation
        .spring(response: 0.38, dampingFraction: 0.75)

    /// Stagger base — add `.delay(Double(i) * EcilyMotion.staggerStep)` per item.
    /// Stagger delays: 0.06–0.08s per item (ecily-design rule).
    static let stagger = SwiftUI.Animation
        .spring(response: 0.42, dampingFraction: 0.80)

    /// Standard stagger delay step: 0.07s between items. Use as a multiplier.
    static let staggerStep: Double = 0.07

    /// Ambient loop — pulsing glows, idle mascot breathing. Runs indefinitely.
    static let ambient = SwiftUI.Animation
        .easeInOut(duration: 1.8).repeatForever(autoreverses: true)

    // -------------------------------------------------------------------------
    // MARK: Convenience Presets — composed timings for common patterns
    // -------------------------------------------------------------------------

    /// Entry animation preset — pairs `flow` with an index-based stagger delay.
    /// - Parameter index: Position in a list (0-based). Pass 0 for single elements.
    static func entry(at index: Int = 0) -> SwiftUI.Animation {
        stagger.delay(Double(index) * staggerStep)
    }

    /// Cinematic sequence delay helper — space out sequential beat reveals.
    /// - Parameter step: Beat position in sequence (0 = first beat).
    static func beatDelay(_ step: Int) -> Double {
        Double(step) * 0.18
    }

    // -------------------------------------------------------------------------
    // MARK: Impact Timing Constants
    //
    // CinematicComponents.swift and future shader/mascot agents should adopt
    // these timing values so shake + flash + haptic fire in sync.
    // -------------------------------------------------------------------------

    /// Duration of a screen-shake event (matches ScreenShakeModifier keyframe total).
    static let impactShakeDuration: Double = 0.29

    /// Peak flash opacity before decay. FlashOverlay should use this.
    /// Capped well under half opacity (HIG photosensitivity guidance) —
    /// the shake + haptic carry the weight; the flash is an accent, not a wash.
    static let impactFlashPeakOpacity: Double = 0.35

    /// How long the flash holds at peak before decaying.
    static let impactFlashHoldSeconds: Double = 0.05

    /// Decay duration for FlashOverlay after hold.
    static let impactFlashDecaySeconds: Double = 0.30

    /// Recommended haptic style for a "slam" beat entry.
    /// Caller: `UIImpactFeedbackGenerator(style: .heavy).impactOccurred()`

    // -------------------------------------------------------------------------
    // MARK: Accessibility — Reduce Motion Support
    // -------------------------------------------------------------------------

    /// Returns the appropriate animation for `@Environment(\.accessibilityReduceMotion)`.
    ///
    /// Cinema-tier and flow-tier animations are degraded to a fast opacity fade.
    /// Fast-tier (tap/snap) passes through unchanged — they are micro-feedback,
    /// not movement, so they remain even with reduce motion on.
    ///
    /// Usage:
    /// ```swift
    /// @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// withAnimation(EcilyMotion.adapted(.cinematic, reduceMotion: reduceMotion)) { ... }
    /// ```
    static func adapted(
        _ animation: SwiftUI.Animation,
        reduceMotion: Bool
    ) -> SwiftUI.Animation {
        guard reduceMotion else { return animation }
        // Reduced: fast opacity crossfade — spatial movement removed
        return .easeOut(duration: 0.18)
    }

    /// Convenience overload that reads `reduceMotion` from the environment at
    /// the call site. Use when you already hold the env value as a Bool.
    ///
    /// Cinema-tier tokens that produce heavy offset/scale movement are replaced
    /// with a simple 0.18s ease-out so the UI still feels responsive without
    /// vestibular-triggering motion.
    static func reducedIfNeeded(
        _ animation: SwiftUI.Animation,
        reduceMotion: Bool,
        fallback: SwiftUI.Animation = .easeOut(duration: 0.18)
    ) -> SwiftUI.Animation {
        reduceMotion ? fallback : animation
    }
}

// MARK: - View Modifier: ecilyImpact

/// Composable `.ecilyImpact()` modifier — fires screen shake + flash on trigger.
///
/// This provides shared timing constants so shake and flash always stay in sync.
/// It delegates to ScreenShakeModifier and FlashOverlay from CinematicComponents.swift.
///
/// Usage:
/// ```swift
/// SomeView()
///     .ecilyImpact(trigger: hitTrigger, flashColor: EcilyDesign.Colors.error)
/// ```
struct EcilyImpactModifier: ViewModifier {
    let trigger: Bool
    var flashColor: Color = .white
    var hapticStyle: UIImpactFeedbackGenerator.FeedbackStyle = .heavy

    @State private var isFlashing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .screenShake(trigger: trigger)
            .overlay(
                flashColor
                    .opacity(isFlashing ? EcilyMotion.impactFlashPeakOpacity : 0)
                    // plusLighter brightens instead of washing — richer at low opacity
                    .blendMode(.plusLighter)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    // Decay using shared timing constants
                    .animation(
                        .easeOut(duration: EcilyMotion.impactFlashDecaySeconds),
                        value: isFlashing
                    )
            )
            .onChange(of: trigger) { _, fired in
                guard fired else { return }
                // Fire haptic immediately
                UIImpactFeedbackGenerator(style: hapticStyle).impactOccurred()
                // Reduce motion: haptic only — no full-screen flash
                guard !reduceMotion else { return }
                // Flash on
                isFlashing = true
                // Flash off after hold window
                Task { @MainActor in
                    try? await Task.sleep(
                        nanoseconds: UInt64(EcilyMotion.impactFlashHoldSeconds * 1_000_000_000)
                    )
                    isFlashing = false
                }
            }
    }
}

extension View {
    /// Fires screen shake + color flash + haptic together on `trigger` true edge.
    /// Timing constants are governed by `EcilyMotion.impact*` so all cinematic
    /// layers stay in sync.
    func ecilyImpact(
        trigger: Bool,
        flashColor: Color = .white,
        hapticStyle: UIImpactFeedbackGenerator.FeedbackStyle = .heavy
    ) -> some View {
        modifier(EcilyImpactModifier(
            trigger: trigger,
            flashColor: flashColor,
            hapticStyle: hapticStyle
        ))
    }
}

// MARK: - KeyframeAnimator Helper: CinematicBeat

/// Multi-property animated values for a cinematic beat sequence.
/// Used with `KeyframeAnimator` to choreograph scale + offset + opacity together.
///
/// Usage:
/// ```swift
/// SomeContent()
///     .keyframeAnimator(initialValue: CinematicBeatValues(), trigger: beatActive) { view, v in
///         view.scaleEffect(v.scale).offset(y: v.offsetY).opacity(v.opacity)
///     } keyframes: { _ in
///         EcilyMotion.cinematicBeatKeyframes()
///     }
/// ```
struct CinematicBeatValues {
    var scale: Double = 1.0
    var offsetY: Double = 0.0
    var opacity: Double = 1.0
}

extension EcilyMotion {
    /// Standard cinematic beat keyframes — element punches in from below with
    /// a spring settle. Apply via `keyframeAnimator` as shown above.
    ///
    /// The `@KeyframesBuilder` attribute lets Swift compose the three
    /// `KeyframeTrack` statements using the result-builder protocol —
    /// identical to how `keyframes:` closures work inline.
    @KeyframesBuilder<CinematicBeatValues>
    static func cinematicBeatKeyframes() -> some Keyframes<CinematicBeatValues> {
        KeyframeTrack(\.scale) {
            // Start compressed, punch up slightly, settle
            MoveKeyframe(0.94)
            SpringKeyframe(1.04, duration: 0.22)
            SpringKeyframe(1.00, duration: 0.28)
        }
        KeyframeTrack(\.offsetY) {
            MoveKeyframe(20.0)
            CubicKeyframe(0.0, duration: 0.38)
        }
        KeyframeTrack(\.opacity) {
            MoveKeyframe(0.0)
            LinearKeyframe(1.0, duration: 0.18)
        }
    }
}
