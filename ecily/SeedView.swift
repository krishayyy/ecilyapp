//
//  SeedView.swift
//  ecily
//
//  The onboarding metaphor object, a single seed that grows across the whole
//  "plant" prologue: seed → cracked → sprout → sapling. Drawn entirely in
//  SwiftUI shapes (same hand-drawn approach as CilyMascotView, no 3D assets),
//  so it lives in the app's neutral-dark palette and the user's gold accent.
//  The sapling's branch leaves are tinted by the 10 Worlds, the metaphor and
//  the curriculum are the same object.
//

import SwiftUI

// MARK: - Growth Stage

enum SeedStage: Int, Comparable, Sendable {
    case seed, cracked, sprout, sapling
    static func < (l: SeedStage, r: SeedStage) -> Bool { l.rawValue < r.rawValue }
}

// MARK: - Seed View

struct SeedView: View {
    var stage: SeedStage
    var accent: Color = EcilyDesign.Colors.gold
    /// Branch-tip colors for the sapling stage, pass world accent colors.
    var branchColors: [Color] = []
    var size: CGFloat = 120
    var showsGlow: Bool = true
    /// Streak-broken state, the plant leans, desaturates, and dims its glow.
    /// It's never dead, only thirsty: one lesson brings it back upright.
    var wilting: Bool = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sway: Double = -1.6
    @State private var breathe: CGFloat = 1.0

    private var showsSeedBody: Bool { stage == .seed || stage == .cracked }

    /// Glow softens when thirsty, the plant reads as low-energy without going dark.
    private var glowStrength: Double {
        let base = stage >= .sprout ? 0.22 : 0.12
        return wilting ? base * 0.45 : base
    }

    private var stemHeight: CGFloat {
        switch stage {
        case .seed:    return 0
        case .cracked: return size * 0.06
        case .sprout:  return size * 0.52
        case .sapling: return size * 0.92
        }
    }

    private var leafGradient: LinearGradient {
        LinearGradient(colors: [Color(hex: "#86B97E"), Color(hex: "#4E7A4A")],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    private var stemGradient: LinearGradient {
        LinearGradient(colors: [accent.opacity(0.55), Color(hex: "#6B7A4E")],
                       startPoint: .top, endPoint: .bottom)
    }

    var body: some View {
        ZStack {
            if showsGlow {
                RadialGradient(
                    colors: [accent.opacity(glowStrength), .clear],
                    center: .center, startRadius: 0, endRadius: size * 0.95
                )
                .frame(width: size * 1.9, height: size * 1.9)
                .blendMode(.plusLighter)
                .allowsHitTesting(false)
            }

            ZStack(alignment: .bottom) {
                soil
                plant
                    // Wilt = a fixed lean on top of the idle sway, anchored at the
                    // soil so the stem bends rather than the whole plant sliding.
                    .rotationEffect(.degrees(sway + (wilting ? 13 : 0)), anchor: .bottom)
                    .scaleEffect(breathe, anchor: .bottom)
                    .saturation(wilting ? 0.42 : 1)
                    .opacity(wilting ? 0.82 : 1)
            }
            .frame(width: size * 1.5, height: size * 1.7, alignment: .bottom)
        }
        .frame(width: size * 1.9, height: size * 1.9)
        .animation(EcilyMotion.adapted(EcilyMotion.cinematic, reduceMotion: reduceMotion), value: stage)
        .animation(EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion), value: wilting)
        .onAppear(perform: startIdle)
    }

    // MARK: Soil

    private var soil: some View {
        Ellipse()
            .fill(LinearGradient(colors: [Color(hex: "#2A2018"), Color(hex: "#14100B")],
                                 startPoint: .top, endPoint: .bottom))
            .frame(width: size * 0.72, height: size * 0.16)
            .overlay(
                Ellipse().fill(accent.opacity(0.07))
                    .frame(width: size * 0.72, height: size * 0.16)
            )
    }

    // MARK: Plant

    private var plant: some View {
        ZStack(alignment: .bottom) {
            // Stem grows up from the soil.
            Capsule()
                .fill(stemGradient)
                .frame(width: max(3, size * 0.035), height: stemHeight)
                .offset(y: -size * 0.05)

            if showsSeedBody {
                seedBody
                    .offset(y: -size * 0.04)
                    .transition(.scale(scale: 0.7).combined(with: .opacity))
            }

            if stage == .sprout {
                leafPair
                    .offset(y: -(stemHeight) + size * 0.02)
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
            }

            if stage == .sapling {
                canopy
                    .offset(y: -(stemHeight) + size * 0.04)
                    .transition(.scale(scale: 0.7).combined(with: .opacity))
            }
        }
    }

    // MARK: Seed body

    private var seedBody: some View {
        ZStack {
            SeedShape()
                .fill(LinearGradient(
                    colors: [EcilyDesign.Colors.goldGlow, EcilyDesign.Colors.gold, EcilyDesign.Colors.goldDeep],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size * 0.34, height: size * 0.46)
                .overlay(
                    Ellipse().fill(Color.white.opacity(0.30))
                        .frame(width: size * 0.08, height: size * 0.05)
                        .blur(radius: 1.5)
                        .offset(x: -size * 0.06, y: -size * 0.12)
                )
                .overlay(
                    SeedShape().stroke(Color(hex: "#8A6A1E").opacity(0.5), lineWidth: 1)
                        .frame(width: size * 0.34, height: size * 0.46)
                )

            if stage == .cracked {
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color(hex: "#120E09").opacity(0.85))
                    .frame(width: 2, height: size * 0.32)
                    .rotationEffect(.degrees(9))
                    .transition(.opacity)
            }
        }
    }

    // MARK: Leaves

    private var leafPair: some View {
        HStack(spacing: -size * 0.015) {
            LeafShape().fill(leafGradient)
                .frame(width: size * 0.22, height: size * 0.13)
                .rotationEffect(.degrees(-36))
            LeafShape().fill(leafGradient)
                .frame(width: size * 0.22, height: size * 0.13)
                .scaleEffect(x: -1)
                .rotationEffect(.degrees(36))
        }
    }

    /// Sapling canopy: the central leaf pair, plus a fan of small branch twigs
    /// whose tips are tinted by the world accent colors passed in.
    private var canopy: some View {
        let tips = Array(branchColors.prefix(5))
        return ZStack {
            ForEach(Array(tips.enumerated()), id: \.offset) { idx, color in
                BranchTwig(length: size * 0.30, leafColor: color, size: size)
                    .rotationEffect(.degrees(fanAngle(idx, count: tips.count)), anchor: .bottom)
            }
            leafPair
                .scaleEffect(1.15)
        }
    }

    private func fanAngle(_ idx: Int, count: Int) -> Double {
        guard count > 1 else { return 0 }
        return (Double(idx) - Double(count - 1) / 2) * 30
    }

    // MARK: Idle life

    private func startIdle() {
        guard !reduceMotion else { return }
        withAnimation(.easeInOut(duration: 3.6).repeatForever(autoreverses: true)) { sway = 1.6 }
        withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) { breathe = 1.02 }
    }
}

// MARK: - Branch Twig

private struct BranchTwig: View {
    let length: CGFloat
    let leafColor: Color
    let size: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            LeafShape()
                .fill(leafColor.opacity(0.92))
                .frame(width: size * 0.15, height: size * 0.10)
            Capsule()
                .fill(Color(hex: "#6B7A4E"))
                .frame(width: max(2, size * 0.018), height: length)
        }
    }
}

// MARK: - Shapes

/// A teardrop seed, pointed at the top, rounded at the base.
struct SeedShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let h = rect.height
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.midY + h * 0.06),
                       control: CGPoint(x: rect.maxX, y: rect.minY + h * 0.18))
        p.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY),
                       control: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.midY + h * 0.06),
                       control: CGPoint(x: rect.minX, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY),
                       control: CGPoint(x: rect.minX, y: rect.minY + h * 0.18))
        p.closeSubpath()
        return p
    }
}

/// A simple leaf, two opposing quad curves meeting at a point.
struct LeafShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY),
                       control: CGPoint(x: rect.minX, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY),
                       control: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

// MARK: - Preview

#Preview("Seed stages") {
    let worlds: [Color] = [
        EcilyDesign.Colors.gold, EcilyDesign.Colors.wallStreetGreen,
        EcilyDesign.Colors.taxBlue, EcilyDesign.Colors.creditPink,
        EcilyDesign.Colors.jobOrange
    ]
    return ZStack {
        EcilyDesign.Colors.void.ignoresSafeArea()
        HStack(spacing: 0) {
            SeedView(stage: .seed, size: 70)
            SeedView(stage: .cracked, size: 70)
            SeedView(stage: .sprout, size: 70)
            SeedView(stage: .sapling, branchColors: worlds, size: 70)
        }
    }
}
