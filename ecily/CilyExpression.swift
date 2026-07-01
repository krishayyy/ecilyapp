//
//  CilyExpression.swift
//  ecily
//
//  Created by Krishay on 4/29/26.
//

import SwiftUI

// Sendable + Equatable conformance fixes "Main actor-isolated conformance to Equatable" warning
enum CilyExpression: Equatable, Sendable {
    case happy, hype, thinking, celebrating, sleeping, worried
}

enum CilyOutfit: String, Equatable, Sendable {
    case none
    case wallStreet    // suit tie + top hat
    case realEstate    // hard hat
    case moneyMindset  // graduation cap
    case crypto        // neon hood
    case firstJob      // name badge
    case taxTown       // glasses
    case creditCity    // pink crown
    case budgetCity    // calculator prop

    static func forWorld(_ worldID: String) -> CilyOutfit {
        switch worldID {
        case "wall_street":    return .wallStreet
        case "real_estate":    return .realEstate
        case "money_mindset":  return .moneyMindset
        case "crypto_zone":    return .crypto
        case "first_job":      return .firstJob
        case "tax_town":       return .taxTown
        case "credit_city":    return .creditCity
        case "budget_city":    return .budgetCity
        default:               return .none
        }
    }
}

// MARK: - Reaction Verbs (additive API, adopt freely from any call site)
//
// One-shot physical reactions for Cily. The existing API is untouched, 
// `CilyMascotView(size:expression:)`, `outfit:`, and `animated:` all keep
// working exactly as before. To fire a reaction, chain the fluent modifier
// and bump the trigger value:
//
//     @State private var hopCount = 0
//
//     CilyMascotView(size: 82, expression: .happy)
//         .cilyReaction(hopCount, .hop)   // re-fires whenever hopCount changes
//     ...
//     hopCount += 1                       // → Cily hops once (~450ms)
//
// (Equivalently: pass `reaction:` + `reactionTrigger:` to the initializer.)
//
// Verbs:
//   .hop, squash-stretch jump: anticipation squash → stretch up → spring landing
//   .wiggle, happy side-to-side shake (~450ms)
//   .peek, leans in slightly toward the viewer, holds, settles back
//
// All reactions are transform-only (scale/rotation/offset, no layout
// invalidation), volume-preserving (scaleX widens as scaleY compresses),
// and skipped entirely under Reduce Motion or when `animated == false`.
enum CilyReaction: Equatable, Sendable {
    case hop, wiggle, peek
}

struct CilyMascotView: View {
    let size: CGFloat
    let expression: CilyExpression
    var outfit: CilyOutfit = .none
    /// Pass `false` for chrome-embedded instances (toolbars, headers), 
    /// kills the ambient float/breath/look-around loops so toolbars stay still.
    /// (Blink still runs, it reads as alive without spatial motion.)
    var animated: Bool = true
    /// Optional one-shot reaction verb; fires each time `reactionTrigger` changes.
    /// Prefer the fluent `.cilyReaction(_:_:)` helper below.
    var reaction: CilyReaction? = nil
    var reactionTrigger: AnyHashable? = nil

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Idle-life state, all driven by transform/opacity only.
    @State private var blinkClosed = false
    @State private var floatOffset: CGFloat = 0
    @State private var rotateAngle: Double = 0
    @State private var breathScale: CGFloat = 1
    @State private var pupilOffset: CGSize = .zero
    // Expression-settle + reaction state.
    @State private var settleScale: CGFloat = 1
    @State private var reactionScaleX: CGFloat = 1
    @State private var reactionScaleY: CGFloat = 1
    @State private var reactionAngle: Double = 0
    @State private var reactionOffset: CGSize = .zero
    @State private var reactionTask: Task<Void, Never>?

    /// Detail LOD, below 48pt the ridge ticks, specular highlight, and ground
    /// shadow alias into noise, so they're skipped entirely.
    private var showsDetail: Bool { size >= 48 }

    /// The figure is bottom-heavy: the coin face is centered at y=0 but the
    /// sneakers hang to ~+0.68·size while the face top reaches only -0.5·size,
    /// so the figure's true vertical midpoint is ~+0.09·size below the face
    /// center. The body shifts the whole composition up by this much so coin +
    /// feet sit centered in the layout box — without it, a face-centered box
    /// leaves the feet pinned to the bottom edge, and any tight or circular
    /// container (toolbar badges, header chips) clips them / lets them spill.
    private var figureCenterOffset: CGFloat { size * 0.09 }

    /// Idle spatial motion (float, breath, look-around) runs only for animated,
    /// motion-tolerant instances. Under Reduce Motion the mascot is static and
    /// the idle timers never start, zero cost.
    private var idleMotionActive: Bool { animated && !reduceMotion }

    var body: some View {
        ZStack {
            if showsDetail {
                Ellipse()
                    .fill(Color.black.opacity(colorScheme == .dark ? 0.35 : 0.15))
                    .frame(width: size * 0.8, height: size * 0.15)
                    .blur(radius: 5)
                    .offset(y: size * 0.52 + floatOffset * 0.3)
            }

            // Single transform wrapper: breath + settle + reactions compose on
            // one group, so the whole body (face, arms, feet, outfit) moves as
            // a unit. Transform-only, no per-frame layout invalidation.
            ZStack {
                face
                CilyArmsView(size: size, expression: expression)
                CilyFeetView(size: size)
                if outfit != .none {
                    CilyOutfitView(size: size, outfit: outfit)
                }
            }
            .scaleEffect(x: reactionScaleX, y: reactionScaleY * breathScale, anchor: .bottom)
            .scaleEffect(settleScale)
            .rotationEffect(.degrees(reactionAngle), anchor: .bottom)
            .offset(x: reactionOffset.width, y: reactionOffset.height + floatOffset)
        }
        // Re-center coin + feet in the box (see figureCenterOffset). Applied
        // before .frame so it shifts the visual content up *within* the box
        // (offset is layout-transparent) — the box itself doesn't move, so
        // sibling layout (HStack rows, alignment) is unchanged. Shadow rides
        // along, keeping its ground-contact offset to the feet intact.
        .offset(y: -figureCenterOffset)
        .frame(width: size, height: size * 1.5)
        .onAppear { startAnimations() }
        .onDisappear {
            reactionTask?.cancel()
            reactionTask = nil
        }
        .onChange(of: expression) { _, newValue in
            syncExpressionMotion(newValue)
            settleFeatures()
        }
        .onChange(of: reactionTrigger) { _, _ in
            if let reaction { performReaction(reaction) }
        }
        // Idle loops, `.task` auto-cancels on disappear, so no timer ever
        // outlives the view. Keyed so a Reduce Motion toggle restarts/stops them.
        .task(id: reduceMotion) { await blinkLoop() }
        .task(id: idleMotionActive) { await lookAroundLoop() }
    }

    // MARK: Face

    private var face: some View {
        ZStack {
                Circle()
                    .fill(AngularGradient(
                        colors: [Color(hex: "#FFE066"), Color(hex: "#F5C842"), Color(hex: "#D4A017"), Color(hex: "#FFE066")],
                        center: .center
                    ))
                    .frame(width: size, height: size)

                Circle()
                    .fill(RadialGradient(
                        colors: [Color(hex: "#FFE580"), Color(hex: "#F5C842"), Color(hex: "#D4A017")],
                        center: UnitPoint(x: 0.35, y: 0.3),
                        startRadius: 0,
                        endRadius: size * 0.5
                    ))
                    .frame(width: size * 0.88, height: size * 0.88)

                if showsDetail {
                    Ellipse()
                        .fill(Color.white.opacity(0.35))
                        .frame(width: size * 0.22, height: size * 0.1)
                        .rotationEffect(.degrees(-30))
                        .offset(x: -size * 0.2, y: -size * 0.28)
                        .blur(radius: 2)

                    ForEach(0..<12, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 1)
                            .fill(Color(hex: "#B8860B").opacity(0.6))
                            .frame(width: i % 3 == 0 ? 2 : 1, height: i % 3 == 0 ? size * 0.08 : size * 0.05)
                            .offset(y: -(size * 0.42))
                            .rotationEffect(.degrees(Double(i) * 30))
                    }
                }

                VStack(spacing: size * 0.06) {
                    HStack(spacing: size * 0.14) {
                        EyeView(size: size, closed: blinkClosed, expression: expression,
                                isLeft: true, pupilOffset: pupilOffset)
                        EyeView(size: size, closed: blinkClosed, expression: expression,
                                isLeft: false, pupilOffset: pupilOffset)
                    }
                    .offset(y: size * 0.02)
                    MouthView(size: size, expression: expression)
                }
                .offset(y: size * 0.04)

                if expression == .happy || expression == .celebrating {
                    HStack(spacing: size * 0.35) {
                        Circle().fill(Color(hex: "#FF9999").opacity(0.4)).frame(width: size * 0.15, height: size * 0.08).blur(radius: 3)
                        Circle().fill(Color(hex: "#FF9999").opacity(0.4)).frame(width: size * 0.15, height: size * 0.08).blur(radius: 3)
                    }
                    .offset(y: size * 0.12)
                    .transition(.opacity.combined(with: .scale(scale: 0.85)))
                }

                if expression == .worried {
                    // 4pt floor, at 36pt the raw 0.07 ratio (2.5pt) vanishes.
                    Circle()
                        .fill(EcilyDesign.Colors.taxBlue.opacity(0.8))
                        .frame(width: max(size * 0.07, 4), height: max(size * 0.07, 4))
                        .offset(x: size * 0.28, y: -size * 0.1)
                        .transition(.opacity.combined(with: .scale(scale: 0.85)))
                }

                if expression == .sleeping {
                    // 8pt floor keeps "z z z" legible at the 36pt top-bar size.
                    Text("z z z")
                        .font(EcilyDesign.Fonts.display(max(size * 0.12, 8), weight: .black))
                        .foregroundColor(EcilyDesign.Colors.xpBlue.opacity(0.8))
                        .offset(x: size * 0.25, y: -size * 0.3)
                        .transition(.opacity.combined(with: .scale(scale: 0.85)))
                }
            }
            // Expression swaps ease (crossfade + scale), never snap, degraded
            // to a plain crossfade under Reduce Motion.
            .animation(EcilyMotion.adapted(EcilyMotion.toggle, reduceMotion: reduceMotion),
                       value: expression)
            .rotation3DEffect(.degrees(rotateAngle * 0.5), axis: (x: 0, y: 1, z: 0))
    }

    // MARK: Idle Life

    private func startAnimations() {
        guard idleMotionActive else { return }
        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
            floatOffset = -size * 0.06
        }
        // Breath, gentle 1.5% vertical swell anchored at the feet, ~3s cycle.
        withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
            breathScale = 1.015
        }
        syncExpressionMotion(expression)
    }

    /// Blink loop, randomized 3–6s interval (with jitter) so the blink never
    /// reads as metronomic. `.task` auto-cancels on disappear, so the mascot
    /// never leaks a forever-firing timer. Gated off entirely under Reduce
    /// Motion (static mascot, zero timers).
    private func blinkLoop() async {
        guard !reduceMotion else { return }
        while !Task.isCancelled {
            let interval = Double.random(in: 3.0...6.0)
            try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
            guard !Task.isCancelled else { return }
            guard expression != .sleeping else { continue }
            withAnimation(.easeInOut(duration: 0.06)) { blinkClosed = true }
            try? await Task.sleep(nanoseconds: 120_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.08)) { blinkClosed = false }
        }
    }

    /// Micro look-around, every 8–15s the pupils drift up to ±2pt (scaled
    /// down for tiny instances), hold a beat, then return to center.
    /// Auto-cancelled on disappear; never starts when idle motion is off.
    private func lookAroundLoop() async {
        guard idleMotionActive else { return }
        let range = min(2.0, size * 0.035)
        while !Task.isCancelled {
            let interval = Double.random(in: 8.0...15.0)
            try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
            guard !Task.isCancelled else { break }
            guard expression != .sleeping else { continue }
            let glance = CGSize(width: CGFloat.random(in: -range...range),
                                height: CGFloat.random(in: -range * 0.5...range * 0.5))
            withAnimation(.easeOut(duration: 0.18)) { pupilOffset = glance }
            try? await Task.sleep(nanoseconds: 700_000_000)
            guard !Task.isCancelled else { break }
            withAnimation(.easeOut(duration: 0.22)) { pupilOffset = .zero }
        }
        pupilOffset = .zero
    }

    // MARK: Expression Transition Settle

    /// Soft physical settle when `expression` changes, features crossfade via
    /// the `.animation(value: expression)` on the face; this adds a one-shot
    /// 0.96 → 1.0 spring so the swap lands instead of teleporting.
    /// (0.96 respects the 0.94 minimum-scale rule.)
    private func settleFeatures() {
        guard idleMotionActive else { return }
        var snap = Transaction()
        snap.disablesAnimations = true
        withTransaction(snap) { settleScale = 0.96 }
        withAnimation(EcilyMotion.snap) { settleScale = 1.0 }
    }

    // MARK: Reactions

    private func performReaction(_ verb: CilyReaction) {
        guard idleMotionActive else { return }
        reactionTask?.cancel()
        resetReactionState()
        reactionTask = Task { @MainActor in
            switch verb {
            case .hop:    await runHop()
            case .wiggle: await runWiggle()
            case .peek:   await runPeek()
            }
            if !Task.isCancelled { reactionTask = nil }
        }
    }

    private func resetReactionState() {
        var snap = Transaction()
        snap.disablesAnimations = true
        withTransaction(snap) {
            reactionScaleX = 1
            reactionScaleY = 1
            reactionAngle = 0
            reactionOffset = .zero
        }
    }

    /// ~450ms squash-stretch hop. Volume-preserving: X widens as Y compresses
    /// (anticipation), then narrows as Y stretches (launch). Landing settles
    /// via spring overshoot, classic animation principles, all transform-only.
    private func runHop() async {
        withAnimation(.easeOut(duration: 0.09)) {
            reactionScaleX = 1.06
            reactionScaleY = 0.94
        }
        try? await Task.sleep(nanoseconds: 90_000_000)
        guard !Task.isCancelled else { return }
        withAnimation(.easeOut(duration: 0.17)) {
            reactionScaleX = 0.96
            reactionScaleY = 1.06
            reactionOffset.height = -size * 0.14
        }
        try? await Task.sleep(nanoseconds: 170_000_000)
        guard !Task.isCancelled else { return }
        withAnimation(.spring(response: 0.30, dampingFraction: 0.68)) {
            reactionScaleX = 1
            reactionScaleY = 1
            reactionOffset.height = 0
        }
    }

    /// ~450ms happy shake, five quick ±5° swings around the feet, then snap home.
    private func runWiggle() async {
        withAnimation(.easeInOut(duration: 0.09).repeatCount(5, autoreverses: true)) {
            reactionAngle = 5
        }
        try? await Task.sleep(nanoseconds: 450_000_000)
        guard !Task.isCancelled else { return }
        withAnimation(EcilyMotion.snap) { reactionAngle = 0 }
    }

    /// Lean-in peek, tilts toward the viewer with a slight grow, holds a beat,
    /// settles back. Scale stays within the 0.94–1.04 band.
    private func runPeek() async {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.80)) {
            reactionAngle = -4
            reactionOffset = CGSize(width: -size * 0.03, height: -size * 0.02)
            reactionScaleX = 1.03
            reactionScaleY = 1.03
        }
        try? await Task.sleep(nanoseconds: 480_000_000)
        guard !Task.isCancelled else { return }
        withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
            reactionAngle = 0
            reactionOffset = .zero
            reactionScaleX = 1
            reactionScaleY = 1
        }
    }

    /// Starts the hype wobble when entering hype/celebrating, and snaps it back
    /// to rest when leaving, so the loop never sticks after a state change.
    private func syncExpressionMotion(_ exp: CilyExpression) {
        guard animated, !reduceMotion else { return }
        if exp == .hype || exp == .celebrating {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                rotateAngle = 8
            }
        } else {
            withAnimation(EcilyMotion.snap) {
                rotateAngle = 0
            }
        }
    }

}

// MARK: - Fluent Reaction Modifier

extension CilyMascotView {
    /// Attaches a one-shot reaction verb, purely additive, see the
    /// `CilyReaction` doc block above. Fires each time `trigger` changes,
    /// so bump a counter (or swap any Hashable id) to re-fire:
    ///
    ///     CilyMascotView(size: 96, expression: .celebrating)
    ///         .cilyReaction(streakCount, .hop)
    func cilyReaction(_ trigger: some Hashable, _ reaction: CilyReaction) -> CilyMascotView {
        var copy = self
        copy.reaction = reaction
        copy.reactionTrigger = AnyHashable(trigger)
        return copy
    }
}

// MARK: - Eye View

struct EyeView: View {
    let size: CGFloat
    let closed: Bool
    let expression: CilyExpression
    let isLeft: Bool
    /// Idle look-around drift (±2pt max), additive, defaults to centered.
    var pupilOffset: CGSize = .zero

    var body: some View {
        ZStack {
            if closed || expression == .sleeping {
                Path { path in
                    path.addArc(center: CGPoint(x: size * 0.055, y: 0),
                                radius: size * 0.055,
                                startAngle: .degrees(180),
                                endAngle: .degrees(0),
                                clockwise: false)
                }
                .stroke(Color(hex: "#3A2000"), lineWidth: 2)
                .frame(width: size * 0.11, height: size * 0.06)

            } else if expression == .hype || expression == .celebrating {
                Image(systemName: "star.fill")
                    .font(EcilyDesign.Fonts.sans(size * 0.13, weight: .black))
                    .foregroundColor(EcilyDesign.Colors.gold)
                    .transition(.opacity.combined(with: .scale(scale: 0.85)))

            } else {
                // Pupil + highlight drift together for the idle look-around.
                ZStack {
                    Circle()
                        .fill(Color(hex: "#3A2000"))
                        .frame(width: size * 0.12, height: size * 0.12)
                    Circle()
                        .fill(.white)
                        .frame(width: size * 0.04, height: size * 0.04)
                        .offset(x: size * 0.03, y: -size * 0.03)
                }
                .offset(pupilOffset)

                if expression == .worried {
                    // 5×2pt floor, the raw 0.1 ratio brow disappears at 36pt.
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color(hex: "#3A2000"))
                        .frame(width: max(size * 0.1, 5), height: max(2, size * 0.022))
                        .rotationEffect(.degrees(isLeft ? -15 : 15))
                        .offset(y: -size * 0.1)
                }
            }
        }
    }
}

// MARK: - Mouth View

struct MouthView: View {
    let size: CGFloat
    let expression: CilyExpression

    /// Shared transition so mouth shapes crossfade-scale instead of teleporting.
    /// Driven by the `.animation(EcilyMotion.toggle, value: expression)` on the face.
    private var swap: AnyTransition { .opacity.combined(with: .scale(scale: 0.85)) }

    var body: some View {
        switch expression {
        case .happy, .hype:
            Path { path in
                path.move(to: CGPoint(x: 0, y: 0))
                path.addQuadCurve(to: CGPoint(x: size * 0.22, y: 0), control: CGPoint(x: size * 0.11, y: size * 0.1))
            }
            .stroke(Color(hex: "#3A2000"), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            .frame(width: size * 0.22, height: size * 0.12)
            .transition(swap)

        case .celebrating:
            Path { path in
                path.move(to: CGPoint(x: 0, y: 0))
                path.addQuadCurve(to: CGPoint(x: size * 0.25, y: 0), control: CGPoint(x: size * 0.125, y: size * 0.14))
                path.closeSubpath()
            }
            .fill(Color(hex: "#3A2000"))
            .frame(width: size * 0.25, height: size * 0.14)
            .transition(swap)

        case .sleeping:
            RoundedRectangle(cornerRadius: 2)
                .fill(Color(hex: "#3A2000"))
                .frame(width: size * 0.14, height: 2)
                .transition(swap)

        case .worried:
            Path { path in
                path.move(to: CGPoint(x: 0, y: size * 0.08))
                path.addQuadCurve(to: CGPoint(x: size * 0.18, y: size * 0.08), control: CGPoint(x: size * 0.09, y: 0))
            }
            .stroke(Color(hex: "#3A2000"), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            .frame(width: size * 0.18, height: size * 0.1)
            .transition(swap)

        case .thinking:
            Path { path in
                path.move(to: CGPoint(x: 0, y: size * 0.04))
                path.addQuadCurve(to: CGPoint(x: size * 0.18, y: 0), control: CGPoint(x: size * 0.12, y: size * 0.08))
            }
            .stroke(Color(hex: "#3A2000"), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            .frame(width: size * 0.18, height: size * 0.1)
            .transition(swap)
        }
    }
}

// MARK: - Outfit Accessories

struct CilyOutfitView: View {
    let size: CGFloat
    let outfit: CilyOutfit

    var body: some View {
        ZStack {
            switch outfit {
            case .wallStreet:
                // Tiny gold top hat
                ZStack {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(hex: "#1A1A1A"))
                        .frame(width: size * 0.42, height: size * 0.22)
                    Rectangle()
                        .fill(EcilyDesign.Colors.surface1)
                        .frame(width: size * 0.55, height: size * 0.05)
                        .offset(y: size * 0.085)
                    // Gold band
                    Rectangle()
                        .fill(EcilyDesign.Colors.gold)
                        .frame(width: size * 0.42, height: size * 0.04)
                        .offset(y: size * 0.06)
                }
                .offset(y: -(size * 0.64))
                // Suit tie
                ZStack {
                    Triangle()
                        .fill(EcilyDesign.Colors.gold)
                        .frame(width: size * 0.1, height: size * 0.18)
                    Triangle()
                        .fill(EcilyDesign.Colors.goldDeep)
                        .frame(width: size * 0.06, height: size * 0.08)
                        .offset(y: size * 0.04)
                }
                .offset(y: size * 0.35)

            case .realEstate:
                // Yellow hard hat
                ZStack {
                    HardHatShape()
                        .fill(Color(hex: "#FFD600"))
                        .frame(width: size * 0.72, height: size * 0.28)
                    Rectangle()
                        .fill(Color(hex: "#E6C000"))
                        .frame(width: size * 0.72, height: size * 0.05)
                        .offset(y: size * 0.115)
                }
                .offset(y: -(size * 0.58))

            case .moneyMindset:
                // Graduation cap
                ZStack {
                    Rectangle()
                        .fill(Color(hex: "#1A1A1A"))
                        .frame(width: size * 0.52, height: size * 0.06)
                        .offset(y: size * 0.02)
                    Rectangle()
                        .fill(EcilyDesign.Colors.surface1)
                        .frame(width: size * 0.38, height: size * 0.16)
                        .offset(y: -size * 0.06)
                    // Tassel
                    Rectangle()
                        .fill(EcilyDesign.Colors.gold)
                        .frame(width: 2, height: size * 0.18)
                        .offset(x: size * 0.22, y: size * 0.06)
                    Circle()
                        .fill(EcilyDesign.Colors.gold)
                        .frame(width: size * 0.06, height: size * 0.06)
                        .offset(x: size * 0.22, y: size * 0.16)
                }
                .offset(y: -(size * 0.62))

            case .crypto:
                // Neon hood outline
                ZStack {
                    Capsule()
                        .stroke(EcilyDesign.Colors.cryptoNeon, lineWidth: 2)
                        .frame(width: size * 0.72, height: size * 0.52)
                        .offset(y: -size * 0.18)
                    // Glow
                    Capsule()
                        .stroke(EcilyDesign.Colors.cryptoNeon.opacity(0.3), lineWidth: 6)
                        .frame(width: size * 0.72, height: size * 0.52)
                        .offset(y: -size * 0.18)
                        .blur(radius: 4)
                }

            case .firstJob:
                // Name badge
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white)
                        .frame(width: size * 0.28, height: size * 0.2)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(EcilyDesign.Colors.jobOrange)
                        .frame(width: size * 0.28, height: size * 0.07)
                        .offset(y: -size * 0.065)
                    Text("HI!")
                        .font(EcilyDesign.Fonts.display(size * 0.055, weight: .black))
                        .foregroundColor(.white)
                        .offset(y: -size * 0.065)
                    Rectangle()
                        .fill(EcilyDesign.Colors.goldDeep.opacity(0.7))
                        .frame(width: size * 0.22, height: 1.5)
                        .offset(y: size * 0.03)
                    Rectangle()
                        .fill(EcilyDesign.Colors.goldDeep.opacity(0.5))
                        .frame(width: size * 0.16, height: 1.5)
                        .offset(y: size * 0.05)
                }
                .offset(x: size * 0.22, y: size * 0.1)

            case .taxTown:
                // Glasses
                HStack(spacing: size * 0.03) {
                    RoundedRectangle(cornerRadius: 3)
                        .stroke(EcilyDesign.Colors.taxBlue, lineWidth: 2)
                        .frame(width: size * 0.14, height: size * 0.1)
                    RoundedRectangle(cornerRadius: 3)
                        .stroke(EcilyDesign.Colors.taxBlue, lineWidth: 2)
                        .frame(width: size * 0.14, height: size * 0.1)
                }
                .offset(y: -size * 0.06)

            case .creditCity:
                // Pink crown
                CrownShape()
                    .fill(EcilyDesign.Colors.creditPink)
                    .frame(width: size * 0.52, height: size * 0.24)
                    .overlay(
                        HStack(spacing: size * 0.12) {
                            Circle().fill(Color.white).frame(width: size * 0.06, height: size * 0.06)
                            Circle().fill(EcilyDesign.Colors.gold).frame(width: size * 0.06, height: size * 0.06)
                            Circle().fill(Color.white).frame(width: size * 0.06, height: size * 0.06)
                        }
                        .offset(y: -size * 0.05)
                    )
                    .offset(y: -(size * 0.62))

            case .budgetCity:
                // Tiny calculator
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(EcilyDesign.Colors.budgetTeal)
                        .frame(width: size * 0.2, height: size * 0.26)
                    VStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.white.opacity(0.9))
                            .frame(width: size * 0.14, height: size * 0.06)
                        HStack(spacing: 2) {
                            ForEach(0..<3) { _ in
                                Circle().fill(Color.white.opacity(0.7)).frame(width: 4, height: 4)
                            }
                        }
                        HStack(spacing: 2) {
                            ForEach(0..<3) { _ in
                                Circle().fill(Color.white.opacity(0.7)).frame(width: 4, height: 4)
                            }
                        }
                    }
                }
                .offset(x: size * 0.38, y: size * 0.05)

            case .none:
                EmptyView()
            }
        }
    }
}

// MARK: - Shape Helpers

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct HardHatShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX * 0.9, y: rect.midY))
        path.addCurve(
            to: CGPoint(x: rect.maxX * 0.1, y: rect.midY),
            control1: CGPoint(x: rect.maxX * 0.75, y: rect.minY),
            control2: CGPoint(x: rect.maxX * 0.25, y: rect.minY)
        )
        path.closeSubpath()
        return path
    }
}

struct CrownShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY * 0.4))
        path.addLine(to: CGPoint(x: rect.maxX * 0.25, y: rect.maxY * 0.7))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX * 0.75, y: rect.maxY * 0.7))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY * 0.4))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Arms View

struct CilyArmsView: View {
    let size: CGFloat
    let expression: CilyExpression
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var armWave = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.05)
                .fill(EcilyDesign.Colors.goldDeep)
                .frame(width: size * 0.08, height: size * 0.3)
                .rotationEffect(
                    .degrees(expression == .celebrating || expression == .hype ? (armWave ? -140 : -130) : -70),
                    anchor: .top
                )
                .offset(x: -(size * 0.48), y: size * 0.05)

            RoundedRectangle(cornerRadius: size * 0.05)
                .fill(EcilyDesign.Colors.goldDeep)
                .frame(width: size * 0.08, height: size * 0.3)
                .rotationEffect(
                    .degrees(expression == .celebrating || expression == .hype ? (armWave ? 140 : 130) : 70),
                    anchor: .top
                )
                .offset(x: size * 0.48, y: size * 0.05)
        }
        .animation(EcilyMotion.adapted(EcilyMotion.toggle, reduceMotion: reduceMotion),
                   value: expression)
        .onAppear { syncWave(expression) }
        .onChange(of: expression) { _, newValue in
            syncWave(newValue)
        }
    }

    /// Starts the wave loop on hype/celebrating and cancels it (snapping arms
    /// back) when the expression changes away, no stuck forever-loops.
    private func syncWave(_ exp: CilyExpression) {
        guard !reduceMotion else { return }
        if exp == .celebrating || exp == .hype {
            withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
                armWave = true
            }
        } else if armWave {
            withAnimation(EcilyMotion.snap) {
                armWave = false
            }
        }
    }
}

// MARK: - Feet View

struct CilyFeetView: View {
    let size: CGFloat

    var body: some View {
        HStack(spacing: size * 0.14) {
            SneakerView(size: size, isLeft: true)
            SneakerView(size: size, isLeft: false)
        }
        .offset(y: size * 0.62)
    }
}

// MARK: - Sneaker View

struct SneakerView: View {
    let size: CGFloat
    let isLeft: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.04)
                .fill(Color(hex: "#1A1A1A"))
                .frame(width: size * 0.2, height: size * 0.12)

            RoundedRectangle(cornerRadius: size * 0.03)
                .fill(Color.white)
                .frame(width: size * 0.2, height: size * 0.04)
                .offset(y: size * 0.04)

            RoundedRectangle(cornerRadius: 1)
                .fill(EcilyDesign.Colors.gold.opacity(0.8))
                .frame(width: size * 0.12, height: 2)
                .offset(y: -size * 0.01)
        }
        .scaleEffect(x: isLeft ? 1 : -1)
    }
}
