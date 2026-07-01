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
            if stage == .sapling {
                // A real, recursively-branching tree: a trunk that forks into
                // limbs and sub-limbs with leaf clusters at the tips. Drawn
                // procedurally (not a baked render) so it can grow and wilt
                // with state. Branch tips are tinted by completed worlds.
                BranchingTreeView(
                    size: size * 1.4,
                    growth: 1.0,
                    leafColors: branchColors,
                    accent: accent,
                    wilting: wilting
                )
                .transition(.scale(scale: 0.7).combined(with: .opacity))
            } else {
                // Seed / cracked / sprout: a single stem rising from the soil.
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

    // MARK: Idle life

    private func startIdle() {
        guard !reduceMotion else { return }
        withAnimation(.easeInOut(duration: 3.6).repeatForever(autoreverses: true)) { sway = 1.6 }
        withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) { breathe = 1.02 }
    }
}

// MARK: - Branching Tree

/// A real tree, grown procedurally: a trunk that forks into limbs, each limb
/// into smaller limbs, with leaf clusters at the tips. Drawn in a single Canvas
/// for performance, with a seeded RNG so the shape is organic but stable across
/// redraws (no flicker). `growth` (0...1) controls how many branch generations
/// and how much foliage appear, so the same view can grow with a status value
/// and wilt when neglected.
struct BranchingTreeView: View {
    var size: CGFloat
    /// 0 = a few sparse limbs, 1 = a full, deep canopy.
    var growth: Double = 1.0
    /// Per-cluster leaf tints (pass completed-world colors). Empty = green.
    var leafColors: [Color] = []
    var accent: Color = EcilyDesign.Colors.gold
    /// Thirsty: leaves droop and thin out. Desaturation is left to the caller.
    var wilting: Bool = false
    /// Fixed seed keeps the silhouette stable; vary it for a different tree.
    var seed: UInt64 = 0xECE7155EED

    private var maxDepth: Int { 4 + Int((growth.clampedUnit) * 2.0 + 0.5) } // 4...6

    private struct Seg { var a: CGPoint; var b: CGPoint; var c: CGPoint; var width: CGFloat; var depth: Int }
    private struct Leaf { var p: CGPoint; var r: CGFloat; var color: Color; var angle: Double }

    var body: some View {
        Canvas { ctx, sz in
            let built = build(in: sz)

            // Branches: trunk first (lowest depth), so forks sit on top of it.
            for s in built.segs.sorted(by: { $0.depth < $1.depth }) {
                var path = Path()
                path.move(to: s.a)
                path.addQuadCurve(to: s.b, control: s.c)
                ctx.stroke(
                    path,
                    with: .linearGradient(
                        Gradient(colors: [bark(s.depth, dark: true), bark(s.depth, dark: false)]),
                        startPoint: s.a, endPoint: s.b),
                    style: StrokeStyle(lineWidth: s.width, lineCap: .round, lineJoin: .round)
                )
            }

            // Leaf clusters on top of the canopy.
            for lf in built.leaves {
                var lc = ctx
                lc.translateBy(x: lf.p.x, y: lf.p.y)
                lc.rotate(by: .degrees(lf.angle))
                lc.fill(leafPath(lf.r), with: .color(lf.color))
                // Soft highlight so the foliage has a touch of depth.
                lc.fill(leafPath(lf.r * 0.55), with: .color(.white.opacity(0.10)))
            }
        }
        .frame(width: size, height: size)
    }

    // MARK: Generation

    private func build(in sz: CGSize) -> (segs: [Seg], leaves: [Leaf]) {
        var rng = SeededGenerator(seed: seed)
        var segs: [Seg] = []
        var leaves: [Leaf] = []
        let base = CGPoint(x: sz.width * 0.5, y: sz.height)
        let trunkLen = sz.height * 0.26
        let trunkW = max(2.5, sz.width * 0.055)
        branch(from: base, angleDeg: -90, length: trunkLen, width: trunkW,
               depth: 0, sz: sz, rng: &rng, segs: &segs, leaves: &leaves)
        // Scale the finished silhouette to fit the frame so the canopy never
        // clips against the top edge, whatever the random spread turned out to be.
        return fit(segs: segs, leaves: leaves, in: sz)
    }

    /// Measures the tree's bounding box (leaves included) and maps it into the
    /// frame, bottom-anchored and horizontally centered, with a little padding.
    private func fit(segs: [Seg], leaves: [Leaf], in sz: CGSize) -> (segs: [Seg], leaves: [Leaf]) {
        guard !segs.isEmpty else { return (segs, leaves) }
        var minX = CGFloat.greatestFiniteMagnitude, maxX = -CGFloat.greatestFiniteMagnitude
        var minY = CGFloat.greatestFiniteMagnitude, maxY = -CGFloat.greatestFiniteMagnitude
        func expand(_ x: CGFloat, _ y: CGFloat, _ pad: CGFloat = 0) {
            minX = Swift.min(minX, x - pad); maxX = Swift.max(maxX, x + pad)
            minY = Swift.min(minY, y - pad); maxY = Swift.max(maxY, y + pad)
        }
        for s in segs { expand(s.a.x, s.a.y); expand(s.b.x, s.b.y); expand(s.c.x, s.c.y) }
        for l in leaves { expand(l.p.x, l.p.y, l.r * 1.9) }

        let padX = sz.width * 0.06
        let padTop = sz.height * 0.05
        let padBottom = sz.height * 0.02
        let bw = Swift.max(1, maxX - minX), bh = Swift.max(1, maxY - minY)
        let s = Swift.min((sz.width - 2 * padX) / bw, (sz.height - padTop - padBottom) / bh)
        let cx = (minX + maxX) / 2
        func tx(_ p: CGPoint) -> CGPoint {
            CGPoint(x: sz.width / 2 + (p.x - cx) * s,
                    y: (sz.height - padBottom) - (maxY - p.y) * s)
        }
        let ns = segs.map { Seg(a: tx($0.a), b: tx($0.b), c: tx($0.c), width: $0.width * s, depth: $0.depth) }
        let nl = leaves.map { Leaf(p: tx($0.p), r: $0.r * s, color: $0.color, angle: $0.angle) }
        return (ns, nl)
    }

    private func branch(from start: CGPoint, angleDeg: Double, length: CGFloat,
                        width: CGFloat, depth: Int, sz: CGSize,
                        rng: inout SeededGenerator, segs: inout [Seg], leaves: inout [Leaf]) {
        let a = angleDeg * .pi / 180
        let end = CGPoint(x: start.x + CGFloat(cos(a)) * length,
                          y: start.y + CGFloat(sin(a)) * length)
        // A gentle bend so limbs curve instead of running dead straight.
        let mid = CGPoint(x: (start.x + end.x) / 2, y: (start.y + end.y) / 2)
        let bend = length * CGFloat.random(in: -0.14...0.14, using: &rng)
        let perp = a + .pi / 2
        let ctrl = CGPoint(x: mid.x + CGFloat(cos(perp)) * bend,
                           y: mid.y + CGFloat(sin(perp)) * bend)
        segs.append(Seg(a: start, b: end, c: ctrl, width: width, depth: depth))

        if depth >= maxDepth || length < sz.height * 0.04 {
            addCluster(at: end, sz: sz, rng: &rng, leaves: &leaves)
            return
        }

        // 2 limbs usually, occasionally 3 on the lower trunk for a fuller crown.
        let childCount = depth == 0 ? 2 : (depth <= 2 && Int.random(in: 0...9, using: &rng) < 3 ? 3 : 2)
        let spread = Double.random(in: 34...48, using: &rng)
        for i in 0..<childCount {
            let t = childCount == 1 ? 0.5 : Double(i) / Double(childCount - 1)
            var childAngle = angleDeg - spread / 2 + spread * t
            childAngle += Double.random(in: -7...7, using: &rng)
            // Gravitropism: nudge limbs back toward vertical so it grows up.
            childAngle = childAngle * 0.88 + (-90) * 0.12
            let childLen = length * CGFloat.random(in: 0.70...0.80, using: &rng)
            let childW = max(1.0, width * 0.66)
            branch(from: end, angleDeg: childAngle, length: childLen, width: childW,
                   depth: depth + 1, sz: sz, rng: &rng, segs: &segs, leaves: &leaves)
        }

        // Tuck a little foliage into the upper forks too, not just the tips.
        if depth >= maxDepth - 1 {
            addCluster(at: end, sz: sz, rng: &rng, leaves: &leaves)
        }
    }

    private func addCluster(at p: CGPoint, sz: CGSize,
                            rng: inout SeededGenerator, leaves: inout [Leaf]) {
        let full = Int.random(in: 3...6, using: &rng)
        let count = wilting ? max(1, full - 2) : full
        let baseR = sz.width * CGFloat.random(in: 0.032...0.046, using: &rng)
        let off = sz.width * 0.055
        for _ in 0..<count {
            let jp = CGPoint(x: p.x + CGFloat.random(in: -off...off, using: &rng),
                             y: p.y + CGFloat.random(in: -off...(off * 0.6), using: &rng))
            let droop = wilting ? Double.random(in: 24...42, using: &rng) : 0
            let angle = Double.random(in: -55...55, using: &rng) + droop
            let r = baseR * CGFloat.random(in: 0.8...1.2, using: &rng)
            leaves.append(Leaf(p: jp, r: r, color: leafColorFor(rng: &rng), angle: angle))
        }
    }

    // MARK: Palette

    /// Mostly foliage green; about a third of leaves carry a world's color, so
    /// the canopy reads as a leafy tree flecked with the worlds, not confetti.
    private func leafColorFor(rng: inout SeededGenerator) -> Color {
        let greens = [Color(hex: "#86B97E"), Color(hex: "#5E9156"), Color(hex: "#6FA866")]
        let green = greens[Int.random(in: 0..<greens.count, using: &rng)]
        guard !leafColors.isEmpty else { return green }
        if Double.random(in: 0...1, using: &rng) < 0.35 {
            return leafColors[Int.random(in: 0..<leafColors.count, using: &rng)].opacity(0.95)
        }
        return green
    }

    private func bark(_ depth: Int, dark: Bool) -> Color {
        // Trunk is the darkest/warmest brown; limbs read a touch lighter as
        // they thin out toward the canopy.
        switch depth {
        case 0:  return dark ? Color(hex: "#4A3621") : Color(hex: "#7A5A38")
        case 1:  return dark ? Color(hex: "#52402A") : Color(hex: "#866441")
        default: return dark ? Color(hex: "#5E4A30") : Color(hex: "#8F6E48")
        }
    }

    private func leafPath(_ r: CGFloat) -> Path {
        // A leaf pointing "up" (-y), anchored at the origin so rotation reads
        // as the leaf swinging from its stem.
        var p = Path()
        p.move(to: CGPoint(x: 0, y: 0))
        p.addQuadCurve(to: CGPoint(x: 0, y: -r * 1.9), control: CGPoint(x: r, y: -r))
        p.addQuadCurve(to: CGPoint(x: 0, y: 0), control: CGPoint(x: -r, y: -r))
        p.closeSubpath()
        return p
    }
}

// MARK: - Seeded RNG

/// SplitMix64: a tiny deterministic generator so the tree's silhouette is
/// organic but identical every redraw (otherwise it would shimmer each frame).
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }
    mutating func next() -> UInt64 {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

private extension Double {
    /// Clamped to 0...1.
    var clampedUnit: Double { Swift.max(0, Swift.min(1, self)) }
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
