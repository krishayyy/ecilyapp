//
//  SeedHeroView.swift
//  ecily
//
//  The hero "seed" object for the plant onboarding. Plays PRE-RENDERED 3D
//  stills (Opal's approach: not real-time 3D, rendered frames shown as images)
//  with a code-driven idle float so it hovers like a real object. If the
//  rendered assets aren't present yet, it falls back automatically to the
//  hand-drawn SwiftUI `SeedView`, so the app always builds and runs.
//
//  ── RENDER ASSET SPEC (drop these into Assets.xcassets to activate 3D) ────────
//  Add an Image Set per growth stage, named EXACTLY:
//      seed_stage_seed, a dormant seed/pod (gold-amber shell)
//      seed_stage_cracked, same seed, a split/crack starting to open
//      seed_stage_sprout, a young green sprout rising from the seed
//      seed_stage_sapling, a small tree with a branched canopy
//
//  Each Image Set: @1x / @2x / @3x PNG with a TRANSPARENT background (alpha).
//  • Canvas: square. Target @3x ≈ 1800×1800 (so @1x = 600×600).
//  • Object centered horizontally, bottom-weighted (sitting in soil at ~70%
//    down); leave headroom at top for the sapling's canopy so no stage clips.
//  • Keep the object the SAME scale/anchor across all 4 frames so it reads as
//    ONE thing growing, not four separate props (this is what sells it).
//  • Lighting: soft KEY LIGHT FROM THE TOP (slightly upper-left) to match the
//    app's existing top-light + Cily's upper-left specular. Warm, ~3-point.
//  • Material: glassy/with-depth, real specular highlight + subtle subsurface,
//    so it catches light like Opal's gem. Amber/gold shell on the seed stages.
//  • Background TRANSPARENT, it sits on the app's dark gold gradient. (A
//    separate rendered cave/pedestal backdrop can be added later if wanted.)
//
//  Producing the render (pick one):
//   • Blender, model once, render the 4 growth states with Cycles + 3-pt light.
//   • AI-3D (Meshy / Tripo / Luma Genie) → import to Blender → render the states.
//   • Commission a 3D artist with this spec (it's complete enough to hand off).
//  For a richer morph later: add a frame sequence seed_grow_0001…000N and extend
//  this view to play it; the still-per-stage path below is the 80/20 first cut.
//  ─────────────────────────────────────────────────────────────────────────────
//

import SwiftUI
import UIKit

struct SeedHeroView: View {
    var stage: SeedStage
    var accent: Color = EcilyDesign.Colors.gold
    /// Only used by the SwiftUI fallback (rendered branches are baked into art).
    var branchColors: [Color] = []
    var size: CGFloat = 120
    var showsGlow: Bool = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var floatY: CGFloat = 0

    private var assetName: String {
        switch stage {
        case .seed:    return "seed_stage_seed"
        case .cracked: return "seed_stage_cracked"
        case .sprout:  return "seed_stage_sprout"
        case .sapling: return "seed_stage_sapling"
        }
    }

    /// True once the rendered art ships in the asset catalog. Until then we use
    /// the hand-drawn fallback, so there's never a broken/empty hero.
    private var hasRenderedAsset: Bool { UIImage(named: assetName) != nil }

    var body: some View {
        Group {
            if hasRenderedAsset {
                renderedHero
            } else {
                SeedView(stage: stage, accent: accent, branchColors: branchColors,
                         size: size, showsGlow: showsGlow)
            }
        }
    }

    private var renderedHero: some View {
        ZStack {
            if showsGlow {
                RadialGradient(
                    colors: [accent.opacity(stage >= .sprout ? 0.22 : 0.12), .clear],
                    center: .center, startRadius: 0, endRadius: size * 0.95)
                .frame(width: size * 1.9, height: size * 1.9)
                .blendMode(.plusLighter)
                .allowsHitTesting(false)
            }

            // Soft contact shadow grounds the floating object.
            Ellipse()
                .fill(Color.black.opacity(0.35))
                .frame(width: size * 0.7, height: size * 0.14)
                .blur(radius: 8)
                .offset(y: size * 0.78 + floatY * 0.25)

            Image(assetName)
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fit)
                .frame(width: size * 1.6, height: size * 1.6)
                .offset(y: floatY)
        }
        .frame(width: size * 1.9, height: size * 1.9)
        .animation(EcilyMotion.adapted(EcilyMotion.cinematic, reduceMotion: reduceMotion), value: stage)
        .onAppear(perform: startFloat)
    }

    private func startFloat() {
        guard !reduceMotion else { return }
        withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) {
            floatY = -size * 0.05
        }
    }
}

#Preview("Seed hero (fallback until 3D ships)") {
    ZStack {
        EcilyDesign.Colors.void.ignoresSafeArea()
        SeedHeroView(stage: .sprout, size: 130)
    }
}
