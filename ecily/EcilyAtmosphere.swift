//
//  EcilyAtmosphere.swift
//  ecily
//
//  The shared "lit room" behind premium surfaces. Replaces flat radial-gradient
//  washes with a real sense of a moving light source: a MeshGradient (iOS 18+)
//  whose interior points drift on a slow ~20s breath, a time-of-day key light
//  that warms at dawn and cools at night, a counter-fill for depth, and a film
//  vignette that settles the eye. iOS 17 degrades to a richer multi-radial pose;
//  Reduce Motion freezes everything at a static frame.
//
//  Design law (do not break):
//   • it DRIFTS, it never pulses or pops, sub-perceptual motion only
//   • muted/pastel light only, never neon (taste rule), never pure black base
//   • the user's accent always threads through, so the screen stays "theirs"
//   • cheap: one mesh + two gradients + a vignette. No per-pixel shaders here.
//
//  Usage:
//      ScrollView { ... }.background(EcilyAtmosphere(accent: accent, isDark: isDark))
//
//  This is the canonical full-screen backdrop. Prefer it over hand-rolled
//  LinearGradient/RadialGradient stacks on any new full-screen view.
//

import SwiftUI

struct EcilyAtmosphere: View {
    /// The user's (or world's) accent, threads through the light so the room
    /// is tinted toward their theme.
    var accent: Color
    var isDark: Bool
    /// Overall light strength. 1.0 = standard hub. Lower for content-dense
    /// screens that need the chrome to recede.
    var intensity: CGFloat = 1.0
    /// Set false to fully disable drift even when Reduce Motion is off (e.g. a
    /// screen that's already visually busy).
    var animated: Bool = true
    /// Injectable for previews/tests; defaults to the real clock.
    var hour: Int = Calendar.current.component(.hour, from: Date())

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var motionOn: Bool { animated && !reduceMotion }

    /// Time-of-day key light, warm dawn, neutral midday, cool dusk, deep night.
    /// Kept muted so it reads as light temperature, not a color filter.
    private var keyLight: Color {
        switch hour {
        case 5..<11:  return Color(hex: "#E6B17C")   // warm morning sun
        case 11..<17: return accent                   // neutral, the user's own light
        case 17..<21: return Color(hex: "#C79AD2")   // cool dusk lavender
        default:      return Color(hex: "#8089C9")   // night periwinkle
        }
    }

    private var base: Color { isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase }

    var body: some View {
        GeometryReader { _ in
            ZStack {
                base

                if motionOn {
                    TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                        let t = timeline.date.timeIntervalSinceReferenceDate
                        lightField(phase: t)
                    }
                } else {
                    lightField(phase: 0)
                }

                vignette
            }
            .ignoresSafeArea()
        }
        .ignoresSafeArea()
    }

    // MARK: - Light field

    /// The moving light. MeshGradient on iOS 18+ (true 2D light), a layered
    /// radial pose on iOS 17. `phase` is wall-clock seconds; 0 = static frame.
    @ViewBuilder
    private func lightField(phase t: TimeInterval) -> some View {
        if #available(iOS 18.0, *) {
            mesh(phase: t)
                .overlay(radialAccents(phase: t))   // keeps the legacy depth cue on top of the mesh
                .blur(radius: 0.5)                   // melts any mesh seam without softening content
        } else {
            radialAccents(phase: t)
        }
    }

    // MARK: MeshGradient (iOS 18+)

    @available(iOS 18.0, *)
    private func mesh(phase t: TimeInterval) -> some View {
        // Two incommensurate sine waves → the drift never visibly loops.
        let dx = CGFloat(sin(t * 0.18)) * 0.05
        let dy = CGFloat(cos(t * 0.13)) * 0.05
        let dx2 = CGFloat(sin(t * 0.11 + 1.7)) * 0.04

        // 3×3 control grid. Corners pinned; the interior + edge-mids breathe so
        // the lit region wanders like sun through a window.
        let pts: [SIMD2<Float>] = [
            SIMD2(0, 0),                                  SIMD2(Float(0.5 + dx2), 0),                 SIMD2(1, 0),
            SIMD2(0, Float(0.5 + dy)),                    SIMD2(Float(0.5 + dx), Float(0.5 + dy)),    SIMD2(1, Float(0.5 - dy)),
            SIMD2(0, 1),                                  SIMD2(Float(0.5 - dx2), 1),                 SIMD2(1, 1)
        ]

        // Light pools high-and-leading (top-left), falls off to the deep base in
        // the far corners. All values stay dark in dark mode → a lit room, not a
        // wash. `screen`/opacity keeps it tinted, never opaque.
        let lift = isDark ? 0.34 : 0.22
        let key  = keyLight.opacity(lift * intensity)
        let acc  = accent.opacity((isDark ? 0.16 : 0.10) * intensity)
        let deep = base

        let colors: [Color] = [
            key,  key.opacity(lift * 0.5),  deep,
            acc,  acc,                      deep,
            deep, deep,                     deep
        ]

        return MeshGradient(width: 3, height: 3, points: pts, colors: colors)
            .blendMode(isDark ? .screen : .plusDarker)
    }

    // MARK: Radial pose (iOS 17 fallback + iOS 18 depth overlay)

    private func radialAccents(phase t: TimeInterval) -> some View {
        // A single slow orbit for the key pool; the counter-fill stays put.
        let ox = CGFloat(sin(t * 0.16)) * 0.05
        let oy = CGFloat(cos(t * 0.12)) * 0.03

        return ZStack {
            RadialGradient(
                colors: [
                    keyLight.opacity((isDark ? 0.34 : 0.22) * intensity),
                    keyLight.opacity((isDark ? 0.10 : 0.06) * intensity),
                    .clear
                ],
                center: UnitPoint(x: 0.30 + ox, y: 0.04 + oy),
                startRadius: 0,
                endRadius: 560
            )

            RadialGradient(
                colors: [accent.opacity((isDark ? 0.12 : 0.06) * intensity), .clear],
                center: UnitPoint(x: 0.94, y: 0.32),
                startRadius: 0,
                endRadius: 460
            )
        }
        .blendMode(isDark ? .screen : .normal)
    }

    // MARK: Vignette

    private var vignette: some View {
        RadialGradient(
            colors: [.clear, .clear, Color.black.opacity(isDark ? 0.50 : 0.05)],
            center: UnitPoint(x: 0.5, y: 0.42),
            startRadius: 220,
            endRadius: 760
        )
        .blendMode(.multiply)
        .allowsHitTesting(false)
    }
}

#Preview("Atmosphere, dark, times of day") {
    VStack(spacing: 0) {
        EcilyAtmosphere(accent: EcilyDesign.Colors.gold, isDark: true, hour: 8)
        EcilyAtmosphere(accent: EcilyDesign.Colors.periwinkle, isDark: true, hour: 19)
        EcilyAtmosphere(accent: EcilyDesign.Colors.wallStreetGreen, isDark: true, hour: 1)
    }
    .ignoresSafeArea()
}

#Preview("Atmosphere, light") {
    EcilyAtmosphere(accent: EcilyDesign.Colors.periwinkle, isDark: false, hour: 10)
        .ignoresSafeArea()
}
