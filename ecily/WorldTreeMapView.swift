//
//  WorldTreeMapView.swift
//  ecily
//
//  The learning map as a majestic WORLD TREE (Yggdrasil-for-money). A real
//  rendered tree (Assets: "WorldTree") floats in a living cosmic void; each
//  finance world hangs off it as a glowing realm you tap to enter. Pan + zoom
//  to explore. The realism is the rendered tree; the life is parallax stars,
//  glow, and motion, premium without being a generative line drawing.
//

import SwiftUI

struct WorldTreeMapView: View {
    var worlds: [World] = Curriculum.worlds
    /// Worlds whose unlockLevel exceeds this are shown dormant (locked).
    var unlockedLevel: Int = 99
    var onSelect: (World) -> Void = { _ in }
    var onDismiss: (() -> Void)? = nil

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    @State private var scale: CGFloat = 1
    @State private var steadyScale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var steadyOffset: CGSize = .zero
    @State private var appeared = false

    // Rendered tree image aspect (1560 × 2000).
    private let treeAspect: CGFloat = 1560.0 / 2000.0

    // Normalized anchor of each realm on the tree image (x→right, y→down).
    private let anchors: [String: CGPoint] = [
        "budget_city":     CGPoint(x: 0.22, y: 0.66),
        "wall_street":     CGPoint(x: 0.14, y: 0.44),
        "tax_town":        CGPoint(x: 0.28, y: 0.20),
        "credit_city":     CGPoint(x: 0.50, y: 0.11),
        "first_job":       CGPoint(x: 0.78, y: 0.66),
        "insurance_risk":  CGPoint(x: 0.70, y: 0.22),
        "crypto_zone":     CGPoint(x: 0.86, y: 0.14),
        "real_estate":     CGPoint(x: 0.88, y: 0.42),
        "adulting_basics": CGPoint(x: 0.38, y: 0.50),
        "mindset":         CGPoint(x: 0.62, y: 0.34),
    ]

    var body: some View {
        GeometryReader { geo in
            let treeH = geo.size.height * 0.92
            let treeW = treeH * treeAspect
            let treeSize = CGSize(width: treeW, height: treeH)

            ZStack {
                CosmicBackdrop(parallax: offset)
                    .ignoresSafeArea()

                // The tree + realms move together under pan/zoom.
                ZStack {
                    // warm halo behind the canopy
                    Circle()
                        .fill(RadialGradient(
                            colors: [EcilyDesign.Colors.gold.opacity(0.22), .clear],
                            center: .center, startRadius: 0, endRadius: treeW * 0.7))
                        .frame(width: treeW * 1.5, height: treeW * 1.5)
                        .offset(y: -treeH * 0.18)
                        .blendMode(.plusLighter)

                    Image("WorldTree")
                        .resizable()
                        .interpolation(.high)
                        .frame(width: treeW, height: treeH)

                    realmLayer(treeSize: treeSize)
                }
                .frame(width: treeW, height: treeH)
                .scaleEffect(scale)
                .offset(offset)
                .opacity(appeared ? 1 : 0)
                .animation(.easeOut(duration: 0.9), value: appeared)
                .gesture(magnify.simultaneously(with: drag))

                if let onDismiss { closeButton(onDismiss) }
            }
            .contentShape(Rectangle())
            .onAppear { appeared = true }
        }
        .background(EcilyDesign.Colors.void.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    // MARK: Realms

    @ViewBuilder
    private func realmLayer(treeSize: CGSize) -> some View {
        ForEach(worlds) { world in
            let a = anchors[world.id] ?? CGPoint(x: 0.5, y: 0.5)
            let locked = world.unlockLevel > unlockedLevel
            RealmOrb(world: world, locked: locked,
                     diameter: treeSize.width * 0.118,
                     pulse: appeared)
                .position(x: a.x * treeSize.width, y: a.y * treeSize.height)
                .onTapGesture { if !locked { onSelect(world) } }
        }
    }

    // MARK: Gestures

    private var magnify: some Gesture {
        MagnificationGesture()
            .onChanged { v in scale = min(3.5, max(0.85, steadyScale * v)) }
            .onEnded { _ in steadyScale = scale }
    }
    private var drag: some Gesture {
        DragGesture()
            .onChanged { v in
                offset = CGSize(width: steadyOffset.width + v.translation.width,
                                height: steadyOffset.height + v.translation.height)
            }
            .onEnded { _ in steadyOffset = offset }
    }

    private func closeButton(_ action: @escaping () -> Void) -> some View {
        VStack {
            HStack {
                Spacer()
                Button(action: action) {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white.opacity(0.8))
                        .frame(width: 38, height: 38)
                        .background(EcilyDesign.glass(.ultraThinMaterial, solid: EcilyDesign.Colors.adaptiveSurface(colorScheme), reduceTransparency: reduceTransparency), in: Circle())
                }
                .padding(.trailing, 20).padding(.top, 8)
            }
            Spacer()
        }
    }
}

// MARK: - Realm orb

private struct RealmOrb: View {
    let world: World
    let locked: Bool
    let diameter: CGFloat
    let pulse: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var glow = false

    var body: some View {
        let c = locked ? Color.white.opacity(0.5) : world.accentColor
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [c.opacity(0.9), c.opacity(0.0)],
                                         center: .center, startRadius: 0, endRadius: diameter * 0.9))
                    .frame(width: diameter * 1.7, height: diameter * 1.7)
                    .blendMode(.plusLighter)
                    .opacity(glow ? 0.9 : 0.55)
                Circle()
                    .fill(c.opacity(locked ? 0.18 : 0.30))
                    .overlay(Circle().strokeBorder(c.opacity(0.85), lineWidth: 1.5))
                    .frame(width: diameter, height: diameter)
                    .shadow(color: c.opacity(0.6), radius: glow ? 14 : 8)
                Image(systemName: locked ? "lock.fill" : iconName)
                    .font(.system(size: diameter * 0.34, weight: .semibold))
                    .foregroundStyle(locked ? .white.opacity(0.7) : .white)
            }
            Text(world.name)
                .font(EcilyDesign.Fonts.display(12, weight: .bold))
                .foregroundStyle(.white.opacity(locked ? 0.5 : 0.92))
                .shadow(color: .black.opacity(0.8), radius: 3)
                .fixedSize()
        }
        .onAppear {
            guard !reduceMotion else { return }   // realm pulse rests when Reduce Motion is on
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { glow = true }
        }
    }

    private var iconName: String {
        switch world.id {
        case "budget_city":     return "wallet.bifold.fill"
        case "wall_street":     return "chart.line.uptrend.xyaxis"
        case "tax_town":        return "doc.text.fill"
        case "credit_city":     return "creditcard.fill"
        case "first_job":       return "briefcase.fill"
        case "insurance_risk":  return "shield.lefthalf.filled"
        case "crypto_zone":     return "bitcoinsign"
        case "real_estate":     return "house.fill"
        case "adulting_basics": return "key.fill"
        case "mindset":         return "brain.head.profile"
        default:                return "leaf.fill"
        }
    }
}

// MARK: - Living cosmic backdrop (gradient + parallax twinkling stars)

private struct CosmicBackdrop: View {
    var parallax: CGSize
    private let stars: [(CGPoint, CGFloat, Double)] = {
        var rng = SystemRandomLite(seed: 0xC05A05)
        return (0..<140).map { _ in
            (CGPoint(x: rng.unit(), y: rng.unit()),
             CGFloat(0.4 + rng.unit() * 1.6),    // radius
             rng.unit() * 6.283)                  // twinkle phase
        }
    }()

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.02, green: 0.02, blue: 0.05),
                                    EcilyDesign.Colors.void,
                                    Color(red: 0.03, green: 0.025, blue: 0.015)],
                           startPoint: .top, endPoint: .bottom)
            TimelineView(.animation) { tl in
                let t = tl.date.timeIntervalSinceReferenceDate
                Canvas { ctx, size in
                    for (p, r, ph) in stars {
                        let tw = 0.45 + 0.55 * (0.5 + 0.5 * sin(t * 0.8 + ph))
                        let x = p.x * size.width + parallax.width * 0.04
                        let y = p.y * size.height + parallax.height * 0.04
                        let rect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
                        ctx.fill(Path(ellipseIn: rect),
                                 with: .color(.white.opacity(0.75 * tw)))
                    }
                }
            }
            RadialGradient(colors: [EcilyDesign.Colors.gold.opacity(0.06), .clear],
                           center: .top, startRadius: 0, endRadius: 500)
        }
    }
}

// tiny deterministic RNG for the starfield
private struct SystemRandomLite {
    var s: UInt64
    init(seed: UInt64) { s = seed == 0 ? 1 : seed }
    mutating func unit() -> Double {
        s ^= s >> 12; s ^= s << 25; s ^= s >> 27
        return Double((s &* 0x2545F4914F6CDD1D) >> 11) / Double(UInt64(1) << 53)
    }
}

#Preview {
    WorldTreeMapView(onDismiss: {})
}
