//
//  LearningTreeView.swift
//  ecily
//
//  The curriculum, as a tree you climb. Every branch IS a world: its color is
//  the world's color, its length and leaves are your progress in it, and its
//  place on the trunk is your path order. Tap a branch to enter that world.
//  No two students grow the same tree, the shape is earned, not chosen. The
//  whole tree wilts (leans + desaturates) when the streak breaks.
//
//  Reuses the brand's LeafShape and routes branch taps through the same
//  WorldDetailView portal as Home/Worlds, so a world opens identically
//  wherever you tap it.
//

import SwiftUI

// MARK: - Branch data

struct TreeBranchData: Identifiable {
    let world: World
    let progress: Double      // 0…1 lessons complete in this world
    let isCompleted: Bool
    let isActive: Bool        // the "now" world
    let isLocked: Bool

    var id: String { world.id }
    var color: Color { world.accentColor }
}

// MARK: - Layout

private struct TreeLayout {
    let width: CGFloat
    let count: Int

    let topMargin: CGFloat = 184
    let bottomMargin: CGFloat = 168
    let rowHeight: CGFloat = 146

    var height: CGFloat { topMargin + CGFloat(max(count - 1, 0)) * rowHeight + bottomMargin }
    var centerX: CGFloat { width / 2 }
    var baseY: CGFloat { height - bottomMargin }
    var topY: CGFloat { topMargin }

    func attach(_ i: Int) -> CGPoint { CGPoint(x: centerX, y: baseY - CGFloat(i) * rowHeight) }
    func side(_ i: Int) -> CGFloat { i % 2 == 0 ? -1 : 1 }

    func tip(_ i: Int, growth: Double) -> CGPoint {
        let len  = 70 + 52 * growth
        let rise = 44 + 26 * growth
        return CGPoint(x: centerX + side(i) * len, y: attach(i).y - rise)
    }
    /// Where the tappable world chip sits, just beyond the leaf cluster.
    func chip(_ i: Int, growth: Double) -> CGPoint {
        let t = tip(i, growth: growth)
        return CGPoint(x: t.x + side(i) * 14, y: t.y - 6)
    }
}

// MARK: - Container (reads state, presents world portals)

struct LearningTreeMapView: View {
    @EnvironmentObject var userVM: UserViewModel
    let onDismiss: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selectedWorld: World? = nil
    @State private var lockedWorld: World? = nil
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }
    private var accent: Color { userVM.accentColor }
    private var streak: Int { userVM.user?.streak ?? 0 }
    private var startedLessons: Int { userVM.user?.completedLessons.count ?? 0 }
    private var wilting: Bool { streak == 0 && startedLessons > 0 }

    // Worlds in the learner's path order, then any remaining in curriculum order.
    private var orderedWorlds: [World] {
        var result: [World] = []
        var seen = Set<String>()
        for id in userVM.user?.recommendedWorldOrder ?? [] {
            if let w = Curriculum.worlds.first(where: { $0.id == id }), !seen.contains(id) {
                result.append(w); seen.insert(id)
            }
        }
        for w in Curriculum.worlds where !seen.contains(w.id) { result.append(w) }
        return result
    }

    private func progress(_ w: World) -> Double {
        guard let wp = userVM.user?.worldProgress[w.id], !w.lessons.isEmpty else { return 0 }
        return Double(wp.completedLessons.count) / Double(w.lessons.count)
    }
    private func locked(_ w: World) -> Bool {
        !Curriculum.isWorldUnlocked(w, completedLessonIDs: userVM.user?.completedLessons ?? [])
    }

    private var activeID: String? {
        for w in orderedWorlds where !locked(w) && progress(w) < 1.0 { return w.id }
        return nil
    }

    private var branches: [TreeBranchData] {
        orderedWorlds.map { w in
            let p = progress(w)
            return TreeBranchData(
                world: w,
                progress: p,
                isCompleted: p >= 1.0,
                isActive: w.id == activeID,
                isLocked: locked(w)
            )
        }
    }

    private var grownCount: Int { branches.filter { $0.progress > 0 }.count }

    var body: some View {
        ZStack {
            background.ignoresSafeArea()

            GeometryReader { geo in
                ScrollView(showsIndicators: false) {
                    LearningTreeCanvas(
                        branches: branches,
                        layout: TreeLayout(width: geo.size.width, count: branches.count),
                        wilting: wilting,
                        isDark: isDark,
                        accent: accent,
                        reduceMotion: reduceMotion,
                        onTap: handleTap
                    )
                    .frame(width: geo.size.width,
                           height: TreeLayout(width: geo.size.width, count: branches.count).height)
                    .opacity(appeared ? 1 : 0)
                    .animation(EcilyMotion.flow, value: appeared)
                }
                .defaultScrollAnchor(.bottom) // start at the roots, you climb up
            }

            header

            // Same in-hierarchy world portal as Home/Worlds.
            if let world = selectedWorld {
                WorldDetailView(world: world, onDismiss: {
                    withAnimation(EcilyMotion.flow) { selectedWorld = nil }
                })
                .environmentObject(userVM)
                .ignoresSafeArea()
                .zIndex(10)
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.93).combined(with: .opacity),
                    removal:   .scale(scale: 1.04).combined(with: .opacity)
                ))
            }
        }
        .onAppear { appeared = true }
        .sheet(item: $lockedWorld) { world in
            WorldLockSheet(world: world)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
    }

    private func handleTap(_ branch: TreeBranchData) {
        if branch.isLocked {
            Haptics.warning()
            lockedWorld = branch.world
        } else {
            Haptics.medium()
            EcilySound.play(.water)
            withAnimation(EcilyMotion.transition) { selectedWorld = branch.world }
        }
    }

    // MARK: Chrome

    private var background: some View {
        ZStack {
            isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase
            LinearGradient(
                colors: [accent.opacity(isDark ? 0.18 : 0.12), .clear],
                startPoint: .top, endPoint: .center)
        }
    }

    private var header: some View {
        VStack {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("YOUR GROVE")
                        .font(EcilyDesign.Fonts.display(11, weight: .black))
                        .foregroundStyle(accent.opacity(0.8))
                        .tracking(2)
                    Text(wilting ? "Thirsty, climb to revive it"
                                 : "\(grownCount) of \(branches.count) worlds growing")
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundStyle(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                }
                Spacer()
                Button {
                    Haptics.tap(); onDismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundStyle(isDark ? .white.opacity(0.7) : Color(hex: "#1A1A1A").opacity(0.6))
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05)))
                }
                .buttonStyle(PressableButtonStyle())
            }
            .padding(.horizontal, 22)
            .padding(.top, 8)
            Spacer()
        }
    }
}

// MARK: - Canvas (draws trunk + branches + leaves, overlays tappable chips)

private struct LearningTreeCanvas: View {
    let branches: [TreeBranchData]
    let layout: TreeLayout
    let wilting: Bool
    let isDark: Bool
    let accent: Color
    let reduceMotion: Bool
    let onTap: (TreeBranchData) -> Void

    private var barkTop: Color { Color(hex: "#6B5036") }
    private var barkBottom: Color { Color(hex: "#3A2A1B") }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Canvas { ctx, size in draw(ctx, size: size) }
            chips
        }
        // Wilt = a fixed lean + desaturation on the whole tree, anchored at the soil.
        .rotationEffect(.degrees(wilting ? 4.5 : 0), anchor: .bottom)
        .saturation(wilting ? 0.5 : 1)
        .animation(reduceMotion ? nil : EcilyMotion.flow, value: wilting)
    }

    // MARK: Draw

    private func draw(_ ctx: GraphicsContext, size: CGSize) {
        drawSoil(ctx)
        drawTrunk(ctx)
        for (i, b) in branches.enumerated() { drawBranch(ctx, i: i, b: b) }
    }

    private func drawSoil(_ ctx: GraphicsContext) {
        let r = CGRect(x: layout.centerX - 70, y: layout.baseY - 8, width: 140, height: 26)
        ctx.fill(Path(ellipseIn: r), with: .linearGradient(
            Gradient(colors: [barkTop.opacity(0.5), barkBottom]),
            startPoint: CGPoint(x: r.midX, y: r.minY),
            endPoint: CGPoint(x: r.midX, y: r.maxY)))
    }

    private func drawTrunk(_ ctx: GraphicsContext) {
        let cx = layout.centerX
        let topY = layout.topY - 6
        let baseY = layout.baseY + 4
        let wBase: CGFloat = 17, wTop: CGFloat = 5
        var p = Path()
        p.move(to: CGPoint(x: cx - wBase, y: baseY))
        p.addQuadCurve(to: CGPoint(x: cx - wTop, y: topY),
                       control: CGPoint(x: cx - wBase * 0.5, y: (baseY + topY) / 2))
        p.addLine(to: CGPoint(x: cx + wTop, y: topY))
        p.addQuadCurve(to: CGPoint(x: cx + wBase, y: baseY),
                       control: CGPoint(x: cx + wBase * 0.5, y: (baseY + topY) / 2))
        p.closeSubpath()
        ctx.fill(p, with: .linearGradient(
            Gradient(colors: [barkTop, barkBottom]),
            startPoint: CGPoint(x: cx, y: topY),
            endPoint: CGPoint(x: cx, y: baseY)))
    }

    private func drawBranch(_ ctx: GraphicsContext, i: Int, b: TreeBranchData) {
        let growth = b.isLocked ? 0.0 : max(0.12, b.progress)
        let attach = layout.attach(i)
        let tip = layout.tip(i, growth: growth)
        let side = layout.side(i)

        var path = Path()
        path.move(to: attach)
        path.addQuadCurve(to: tip, control: CGPoint(x: attach.x + side * 22, y: attach.y - 30))

        let baseColor = b.isLocked ? Color.gray.opacity(0.35) : b.color
        let w = CGFloat(4 + 7 * growth)
        // Dark underlay reads as bark depth, color rides on top.
        ctx.stroke(path, with: .color(barkBottom.opacity(b.isLocked ? 0.4 : 0.9)),
                   style: StrokeStyle(lineWidth: w + 2.5, lineCap: .round))
        ctx.stroke(path, with: .color(baseColor),
                   style: StrokeStyle(lineWidth: w, lineCap: .round))

        guard !b.isLocked else { return }
        drawLeaves(ctx, tip: tip, side: side, b: b, growth: growth)
    }

    private func drawLeaves(_ ctx: GraphicsContext, tip: CGPoint, side: CGFloat,
                            b: TreeBranchData, growth: Double) {
        let count = max(1, Int((growth * 5).rounded()))
        let leafColor = b.color.opacity(b.isCompleted ? 1.0 : 0.85)
        let spread = 0.55
        let base = side > 0 ? -0.4 : (.pi + 0.4)
        for k in 0..<count {
            let ang = base + (Double(k) - Double(count - 1) / 2) * spread
            let dist: CGFloat = 14
            let c = CGPoint(x: tip.x + CGFloat(cos(ang)) * dist, y: tip.y - CGFloat(sin(ang)) * dist)
            ctx.fill(leafPath(center: c, length: 22, angle: ang), with: .color(leafColor))
        }
        // A completed world bears one bright "fruit".
        if b.isCompleted {
            let f = CGRect(x: tip.x - 4, y: tip.y - 4, width: 9, height: 9)
            ctx.fill(Path(ellipseIn: f), with: .color(.white.opacity(0.9)))
            ctx.fill(Path(ellipseIn: f.insetBy(dx: 1.5, dy: 1.5)), with: .color(b.color))
        }
    }

    private func leafPath(center: CGPoint, length: CGFloat, angle: Double) -> Path {
        let rect = CGRect(x: -length / 2, y: -length * 0.32, width: length, height: length * 0.64)
        var p = LeafShape().path(in: rect)
        p = p.applying(CGAffineTransform(rotationAngle: angle - .pi / 2))
        p = p.applying(CGAffineTransform(translationX: center.x, y: center.y))
        return p
    }

    // MARK: Tappable world chips

    private var chips: some View {
        ForEach(Array(branches.enumerated()), id: \.element.id) { i, b in
            let growth = b.isLocked ? 0.0 : max(0.12, b.progress)
            BranchChip(branch: b, isDark: isDark, accent: accent, reduceMotion: reduceMotion) {
                onTap(b)
            }
            .position(layout.chip(i, growth: growth))
        }
    }
}

// MARK: - Branch chip (world icon + name + tap target)

private struct BranchChip: View {
    let branch: TreeBranchData
    let isDark: Bool
    let accent: Color
    let reduceMotion: Bool
    let onTap: () -> Void

    @State private var pulse = false

    private var iconName: String {
        branch.isLocked ? "lock.fill" : (branch.isCompleted ? "checkmark" : branch.world.icon)
    }
    private var tint: Color {
        branch.isLocked ? Color.gray : branch.color
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(isDark ? Color(hex: "#14141C") : .white)
                        .frame(width: 40, height: 40)
                        .overlay(Circle().strokeBorder(tint.opacity(branch.isLocked ? 0.4 : 0.9), lineWidth: 2))
                        .shadow(color: tint.opacity(branch.isLocked ? 0 : 0.35), radius: 6, y: 2)
                    Image(systemName: iconName)
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundStyle(branch.isLocked ? Color.gray : tint)
                    if branch.isActive {
                        Circle()
                            .strokeBorder(tint, lineWidth: 2)
                            .frame(width: 52, height: 52)
                            .opacity(pulse ? 0.0 : 0.9)
                            .scaleEffect(pulse ? 1.25 : 1.0)
                    }
                }
                Text(branch.world.name)
                    .font(EcilyDesign.Fonts.display(9, weight: .bold))
                    .foregroundStyle(isDark ? .white.opacity(0.7) : Color(hex: "#1A1A1A").opacity(0.65))
                    .lineLimit(1)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(isDark ? Color.black.opacity(0.4) : Color.white.opacity(0.85)))
            }
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel(branch.world.name)
        .accessibilityValue(
            branch.isLocked ? "Locked"
            : branch.isCompleted ? "Complete"
            : "\(Int((branch.progress * 100).rounded())) percent grown")
        .onAppear {
            guard branch.isActive, !reduceMotion else { return }
            withAnimation(.easeOut(duration: 1.6).repeatForever(autoreverses: false)) { pulse = true }
        }
    }
}

