//
//  GrowthBackgroundView.swift
//  ecily
//
//  The living world behind onboarding. A pre-rendered, photoreal Blender seed→
//  sprout sequence (tools/blender/render_cinematic.py) shown full-screen BEHIND
//  the questions. It grows because the user answered, each onboarding beat
//  advances one keyframe, crossfading gently.
//
//  Design law (do not break): it SETTLES, it doesn't POP.
//   • the resting state only *breathes* (a barely-there sway), never animates hard
//   • stage changes crossfade slowly (~1.1s), never cut
//   • one warm world; a scrim keeps the UI readable without flattening the image
//   • reduced-motion → fully static
//
//  Keyframe assets (Image Sets in Assets.xcassets, full-bleed 9:16, NOT transparent):
//      grow_planted · grow_cracked · grow_sprout_early · grow_sprout · grow_young
//  Missing assets fall back to the previous available stage, so it never breaks.
//

import SwiftUI
import UIKit

/// Ordered growth keyframes rendered in the locked cinematic look.
enum GrowthKeyframe: Int, CaseIterable {
    case planted, cracked, sproutEarly, sprout, young

    var asset: String {
        switch self {
        case .planted:     return "grow_seed_hero"
        case .cracked:     return "grow_seed_crack"
        case .sproutEarly: return "grow_seed_sprout"
        case .sprout:      return "grow_seed_sprout"
        case .young:       return "grow_seed_sprout"
        }
    }

    /// The nearest stage at or below this one that actually ships in the catalog,
    /// so a not-yet-rendered keyframe degrades to the last real one (never blank).
    var resolvedAsset: String {
        var k = self
        while UIImage(named: k.asset) == nil, let prev = GrowthKeyframe(rawValue: k.rawValue - 1) {
            k = prev
        }
        return k.asset
    }
}

struct GrowthBackgroundView: View {
    /// Current growth stage. Bind to onboarding progress; bump it as they answer.
    var stage: GrowthKeyframe
    /// A short pulse (0→1) fired on each answer for the micro-reward (subtle bloom).
    var rewardPulse: CGFloat = 0
    /// Scales the answer bloom so the climax flash reflects the chosen topic (no new assets).
    var bloomSpread: CGFloat = 1.0
    /// The user's first name, etched low on the scene once it has grown, the plant is literally theirs.
    var nameTag: String = ""
    /// The answer bloom's hue, set to the chosen path's color so the growth glows "their" color (kept in the warm/gold family).
    var bloomColor: Color = EcilyDesign.Colors.gold

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            // slow "breath": ~14s cycle, sub-degree, the premium calm
            let breath = reduceMotion ? 0 : sin(t * 0.45)

            ZStack {
                EcilyDesign.Colors.void // base so a crossfade never flashes white

                Image(stage.resolvedAsset)
                    .resizable()
                    .scaledToFill()
                    .scaleEffect(1.06 + CGFloat(breath) * 0.010 + rewardPulse * 0.012)
                    .offset(y: CGFloat(breath) * 5)
                    .id(stage)                                   // identity change → crossfade
                    .transition(.scale(scale: 0.88, anchor: .bottom).combined(with: .opacity))   // rises from the soil = emergence, not a dissolve
                    .animation(.spring(response: 1.15, dampingFraction: 0.7), value: stage)   // organic emergence: slow start, confident rise, gentle settle
                    .allowsHitTesting(false)

                // a warm micro-bloom on answer (fades itself out via rewardPulse)
                RadialGradient(
                    colors: [bloomColor.opacity(0.26 * rewardPulse), .clear],
                    center: UnitPoint(x: 0.5, y: 0.34), startRadius: 0, endRadius: 380 * bloomSpread)
                    .blendMode(.screen)
                    .allowsHitTesting(false)

                // readability scrim, dark at the edges/bottom, clear over the plant
                LinearGradient(
                    colors: [.black.opacity(0.30), .black.opacity(0.04), .black.opacity(0.42), .black.opacity(0.66)],
                    startPoint: .top, endPoint: .bottom)
                    .allowsHitTesting(false)

                // the user's name, etched into the scene once it has grown, "this is yours"
                if !nameTag.isEmpty {
                    GeometryReader { geo in
                        Text(nameTag)
                            .font(.system(size: 14, weight: .semibold, design: .serif))
                            .tracking(2.5)
                            .foregroundColor(EcilyDesign.Colors.gold.opacity(0.82))
                            .shadow(color: .black.opacity(0.55), radius: 6, y: 2)
                            .frame(width: geo.size.width)
                            .position(x: geo.size.width / 2, y: geo.size.height * 0.60)
                    }
                    .allowsHitTesting(false)
                    .transition(.opacity)
                }
            }
            .ignoresSafeArea()
        }
    }
}
