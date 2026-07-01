//
//  MeetYouBloom.swift
//  ecily
//
//  The Opal-style centerpiece: a soft iridescent gradient bloom that drifts and
//  breathes, plus the light/dark palette and the frosted glass pill it sits with.
//  Pure SwiftUI (no assets) so it recolors instantly with the black/white toggle.
//

import SwiftUI

// MARK: - Palette (driven by the black/white toggle)

struct MeetYouPalette {
    let scheme: ColorScheme
    var isDark: Bool { scheme == .dark }

    /// Background the toggle controls. Soft warm white, true near-black.
    var bg: Color { isDark ? Color(hex: "#0A0A0B") : Color(hex: "#FAFAF8") }
    /// Base ink the text is tinted from.
    var ink: Color { isDark ? Color.white : Color(hex: "#16150F") }

    var reaction: Color { ink.opacity(isDark ? 0.50 : 0.46) }   // dimmed conversational line
    var prompt: Color   { ink.opacity(isDark ? 0.95 : 0.90) }   // the crisp question
    var soft: Color     { ink.opacity(isDark ? 0.38 : 0.34) }   // captions / reassurance

    /// Pill surface fill behind the frosted material (the Reduce-Transparency fallback too).
    var pillSolid: Color { isDark ? Color.white.opacity(0.07) : Color.white }
    var pillStroke: Color { isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.07) }
    var pillSelectedStroke: Color { ink.opacity(isDark ? 0.55 : 0.40) }

    // Scheme-aware accent: iridescent in light, black-&-gold in dark.
    // `tintFillColors` for fills/sheen, `tintTextColors` for the "premium"
    // interactive text (the rainbow/gold font).
    var tintFillColors: [Color] {
        isDark ? [Color(hex: "#A88850"), Color(hex: "#C9A96E"), Color(hex: "#E0C28A")]
               : [Color(hex: "#8FA0F0"), Color(hex: "#EBA6CB"), Color(hex: "#F6C89A")]
    }
    var tintTextColors: [Color] {
        isDark ? [Color(hex: "#E8CE95"), Color(hex: "#C9A96E")]
               : [Color(hex: "#6E79D6"), Color(hex: "#C56E9C"), Color(hex: "#C49A5E")]
    }
    var tintGradient: LinearGradient {
        LinearGradient(colors: tintFillColors, startPoint: .leading, endPoint: .trailing)
    }
    var tintTextGradient: LinearGradient {
        LinearGradient(colors: tintTextColors, startPoint: .leading, endPoint: .trailing)
    }
    var tintSolid: Color { isDark ? Color(hex: "#C9A96E") : Color(hex: "#8FA0F0") }
}

// MARK: - Iridescent bloom

/// Five offset pastel lobes around a luminous core, isolated in a compositing
/// group so the colors mix into one soft bloom and the edges melt into any
/// background. Drifts + breathes slowly; fully static under Reduce Motion.
struct IridescentBloom: View {
    var scheme: ColorScheme
    var intensity: CGFloat = 1.0   // a gentle pulse hook (answers can bump this)

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Light = iridescent pastels; dark = warm golds (black-&-gold premium).
    private var lobes: [Color] {
        scheme == .dark
            ? [Color(hex: "#E8CE95"), Color(hex: "#C9A96E"), Color(hex: "#D9A85E"),
               Color(hex: "#E0C28A"), Color(hex: "#B8924E")]
            : [Color(hex: "#8FA0F0"), Color(hex: "#EBA6CB"), Color(hex: "#F6C89A"),
               Color(hex: "#9FE0C6"), Color(hex: "#C7A6EC")]
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { timeline in
            let t = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
            let spin = t * 0.10                        // very slow rotation
            let breath = reduceMotion ? 0 : sin(t * 0.5) * 0.04
            let scale = (1.0 + breath) * intensity     // intensity = the answer-react pulse

            ZStack {
                ForEach(lobes.indices, id: \.self) { i in
                    let a = spin + Double(i) / Double(lobes.count) * 2 * .pi
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [lobes[i].opacity(0.95), lobes[i].opacity(0.0)],
                                center: .center, startRadius: 2, endRadius: 120)
                        )
                        .frame(width: 150, height: 240)
                        .offset(x: CGFloat(cos(a)) * 58, y: CGFloat(sin(a)) * 58)
                        .rotationEffect(.radians(a))
                }

                // luminous core
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.white.opacity(scheme == .dark ? 0.85 : 0.96),
                                     Color.white.opacity(0.0)],
                            center: .center, startRadius: 0, endRadius: 70)
                    )
                    .frame(width: 150, height: 150)
                    .blendMode(scheme == .dark ? .screen : .normal)
            }
            .compositingGroup()
            .blur(radius: 14)
            .saturation(1.05)
            .scaleEffect(scale)
            // a soft outer halo so it glows on black and floats on white
            .background(
                Circle()
                    .fill(RadialGradient(
                        colors: [lobes[2].opacity(scheme == .dark ? 0.22 : 0.16), .clear],
                        center: .center, startRadius: 30, endRadius: 200))
                    .blur(radius: 24)
                    .scaleEffect(1.3)
            )
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Frosted glass pill

/// The one button the screenshot lives on: frosted, capsule, faint iridescent
/// sheen, scheme-aware. Used for primary actions and for multiple-choice options.
struct GlassPill: View {
    let title: String
    var selected: Bool = false
    var enabled: Bool = true
    let palette: MeetYouPalette
    let action: () -> Void

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        Button {
            guard enabled else { return }
            Haptics.soft(); EcilySound.play(.tap)
            action()
        } label: {
            Text(title)
                .font(.system(size: 17, weight: .medium, design: .default))
                .foregroundColor(palette.ink.opacity(enabled ? 0.92 : 0.3))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .padding(.horizontal, 24)
                .background(pillBackground)
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(!enabled)
    }

    /// Clean premium pill: solid white (light) or frosted glass (dark), with a
    /// faint iridescent sheen so it never reads as a flat grey slab.
    private var pillBackground: some View {
        ZStack {
            Capsule(style: .continuous)
                .fill(palette.isDark
                      ? AnyShapeStyle(EcilyDesign.glass(.ultraThinMaterial, solid: palette.pillSolid,
                                                        reduceTransparency: reduceTransparency))
                      : AnyShapeStyle(Color.white))
            Capsule(style: .continuous)
                .fill(LinearGradient(
                    colors: palette.tintFillColors.map { $0.opacity(0.5) },
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                .blendMode(palette.isDark ? .screen : .normal)
                .opacity(palette.isDark ? 0.8 : (selected ? 0.42 : 0.20))
            Capsule(style: .continuous)
                .strokeBorder(selected ? palette.pillSelectedStroke : palette.pillStroke,
                              lineWidth: selected ? 1.4 : 1)
        }
        .compositingGroup()
        .shadow(color: .black.opacity(palette.isDark ? 0.30 : 0.07), radius: 13, y: 5)
    }
}

// MARK: - Typewriter text

/// Types a line out character by character so a reaction feels like the tutor is
/// answering YOU in the moment, not a label that was already there. Calls onDone
/// when finished (the caller fades it away). Instant under Reduce Motion.
struct TypewriterText: View {
    let text: String
    var font: Font
    var color: Color
    /// Text + frame alignment. Defaults to centered (the original behavior); the
    /// chat transcript passes `.leading` so lines read as a real conversation.
    var alignment: TextAlignment = .center
    var speed: Double = 0.02
    /// A soft selection tick as it types — makes the line feel like it's being
    /// keyed out to YOU. Throttled so it's a gentle stutter, never a buzz.
    var haptics: Bool = false
    /// Fired periodically as the line grows (every few chars). Lets a parent
    /// scroll view keep the growing line pinned in view while it types.
    var onTick: (() -> Void)? = nil
    var onDone: (() -> Void)? = nil

    @State private var shown = 0
    @State private var job: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Text(String(text.prefix(shown)))
            .font(font)
            .foregroundColor(color)
            .multilineTextAlignment(alignment)
            .lineSpacing(5)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: frameAlignment)
            .onAppear { run() }
            .onDisappear { job?.cancel() }
    }

    private var frameAlignment: Alignment {
        switch alignment {
        case .leading:  return .leading
        case .trailing: return .trailing
        default:        return .center
        }
    }

    private func run() {
        job?.cancel()
        guard !reduceMotion else { shown = text.count; onDone?(); return }
        shown = 0
        let chars = Array(text)
        job = Task { @MainActor in
            for i in 1...max(chars.count, 1) {
                if Task.isCancelled { return }
                shown = i
                // Tick on every other visible character — a soft typed cadence.
                if haptics, i <= chars.count, i % 2 == 0, !chars[i - 1].isWhitespace {
                    Haptics.tick()
                }
                // Nudge the scroll view every few chars as the line grows.
                if i % 4 == 0 { onTick?() }
                try? await Task.sleep(nanoseconds: UInt64(speed * 1_000_000_000))
            }
            onDone?()
        }
    }
}
