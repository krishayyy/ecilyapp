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
import CoreGraphics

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
                grain   // fine film dither: the single biggest "cheap gradient" tell is banding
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
            if isDark {
                mesh(phase: t)
                    .overlay(radialAccents(phase: t))   // keeps the legacy depth cue on top of the mesh
                    .blur(radius: 0.5)                  // melts any mesh seam without softening content
            } else {
                // Light mode is a clean pastel bloom on white. The legacy radial
                // (a warm key pool) only muddied it, so the mesh stands alone.
                mesh(phase: t)
                    .blur(radius: 0.5)
            }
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

        let colors: [Color]
        let blend: BlendMode

        if isDark {
            // Premium neutral-dark room: a soft cool-neutral glow pools high-and-
            // leading over a deep charcoal base. The user's accent threads only as
            // a faint warm kiss — gold lives on the content (buttons, progress,
            // coins), never as the ambient wash. `screen` = a glow on near-black.
            let amb  = Self.darkAmbient.opacity(0.20 * intensity)
            let ambS = Self.darkAmbient.opacity(0.10 * intensity)
            let acc  = accent.opacity(0.10 * intensity)
            let accS = accent.opacity(0.05 * intensity)
            let deep = base
            colors = [
                amb,  ambS, accS,
                acc,  accS, deep,
                deep, deep, deep
            ]
            blend = .screen
        } else {
            // Pastel bloom on white: a soft rose→lilac wash concentrated at the
            // top (where the hero card sits) and fading to clean white below.
            // `.normal` over the white base means it adds color, never darkens —
            // the airy, restrained look the reference gets from one hero zone.
            let rose  = Self.lightRose.opacity(0.55 * intensity)
            let roseS = Self.lightRose.opacity(0.30 * intensity)
            let lilac = Self.lightLilac.opacity(0.48 * intensity)
            let lilacS = Self.lightLilac.opacity(0.20 * intensity)
            let tint  = accent.opacity(0.10 * intensity)   // the user's theme threads through, faintly
            let fade  = Color.white.opacity(0)             // white-not-clear → fades to white, no dark fringe
            colors = [
                rose,  roseS, lilac,
                roseS, tint,  lilacS,
                fade,  fade,  fade
            ]
            blend = .normal
        }

        return MeshGradient(width: 3, height: 3, points: pts, colors: colors)
            .blendMode(blend)
    }

    /// Reference-matched pastels for the light bloom. Narrow hue range
    /// (rose → lilac), high lightness — the palette that reads "premium" rather
    /// than the muddy multi-hue washes that read "cheap".
    private static let lightRose  = Color(hex: "#F5B8D0")
    private static let lightLilac = Color(hex: "#CFC2EE")

    /// Neutral cool-charcoal ambient for the dark room. Near-neutral (a hair
    /// cool) so the glow reads as premium charcoal, never a warm/brown wash —
    /// the brand's gold stays an accent on content, not the room light.
    private static let darkAmbient = Color(hex: "#AEB1BE")

    // MARK: Radial pose (iOS 17 fallback + iOS 18 depth overlay)

    private func radialAccents(phase t: TimeInterval) -> some View {
        // A single slow orbit for the key pool; the counter-fill stays put.
        let ox = CGFloat(sin(t * 0.16)) * 0.05
        let oy = CGFloat(cos(t * 0.12)) * 0.03

        // Dark: a neutral-charcoal pool (matches the mesh ambient). Light:
        // the time-of-day key light, unchanged.
        let pool = isDark ? Self.darkAmbient : keyLight
        return ZStack {
            RadialGradient(
                colors: [
                    pool.opacity((isDark ? 0.16 : 0.22) * intensity),
                    pool.opacity((isDark ? 0.05 : 0.06) * intensity),
                    .clear
                ],
                center: UnitPoint(x: 0.30 + ox, y: 0.04 + oy),
                startRadius: 0,
                endRadius: 560
            )

            RadialGradient(
                colors: [accent.opacity((isDark ? 0.06 : 0.06) * intensity), .clear],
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

    // MARK: - Film grain

    /// A fine, static dither tiled over the whole field. Gradients — especially
    /// pale pinks and near-blacks — band hard on OLED; a sub-perceptual grain
    /// breaks the bands and gives the wash a "surface" instead of a flat fill.
    /// One cached 128px texture, GPU-tiled. No per-frame cost.
    private var grain: some View {
        GrainTexture.image
            .resizable(resizingMode: .tile)
            .blendMode(isDark ? .softLight : .overlay)
            .opacity(isDark ? 0.055 : 0.04)
            .allowsHitTesting(false)
            .ignoresSafeArea()
    }
}

/// Lazily-built, process-wide noise texture for ``EcilyAtmosphere/grain``.
/// Deterministic xorshift so it's stable across launches and never flickers.
private enum GrainTexture {
    static let image: Image = make()

    private static func make() -> Image {
        let size = 128
        let bpp = 4
        let bytesPerRow = size * bpp
        var data = [UInt8](repeating: 0, count: size * bytesPerRow)

        var s: UInt64 = 0x2545F4914F6CDD1D
        func nextGray() -> UInt8 {
            s ^= s >> 12; s ^= s << 25; s ^= s >> 27
            let r = (s &* 0x2545F4914F6CDD1D) >> 56
            return UInt8(108 + Int(r % 40))   // 108…147: tight band around mid-grey
        }

        for i in stride(from: 0, to: data.count, by: bpp) {
            let v = nextGray()
            data[i] = v; data[i + 1] = v; data[i + 2] = v; data[i + 3] = 255
        }

        let cs = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: &data, width: size, height: size,
            bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: cs,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ), let cg = ctx.makeImage() else {
            return Image(systemName: "circle.fill")   // unreachable; valid fallback
        }
        return Image(decorative: cg, scale: 1)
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
