//
//  CompoundCurveCanvas.swift
//  ecily
//
//  ws_05 "Roth IRA", SKETCH THE CURVE.
//  Stage 1: the learner draws their guess of how $100/mo grows over 30 years,
//  then reality sweeps in over the sketch. Stage 2: drag the start age and
//  watch the 16-vs-26 wealth gap open. Stage 3: find the monthly contribution
//  that hits $1,000,000 by 66. All values computed live from the annuity
//  future-value formula, nothing is a lookup table.
//

import SwiftUI
import UIKit

struct CompoundCurveCanvas: View {
    let context: BespokeCanvasContext

    // MARK: Stage flow
    @State private var stage = 0
    @State private var stage1Landed = false
    @State private var stage2Landed = false
    @State private var stage3Landed = false

    // MARK: Stage 1, sketch
    private static let buckets = 40
    @State private var guess: [CGFloat?] = Array(repeating: nil, count: buckets + 1)
    @State private var sketchCommitted = false
    @State private var revealProgress: Double = 0
    @State private var sketchDetent = -1

    // MARK: Stage 2, start age
    @State private var startAge: Double = 16
    @State private var ageDetent = -1

    // MARK: Stage 3, contribution
    @State private var monthly: Double = 50
    @State private var payDetent = -1

    @StateObject private var choreo = ChoreoBag()

    // MARK: Constants
    private let ratePct: Double = 7
    private let yMax1: Double = 140_000
    private let yMax2: Double = 600_000
    private let yMax3: Double = 2_000_000
    private let canvasHeight: CGFloat = 188

    private var accent: Color { context.accent }
    private var fg: Color { context.fg }
    private var strokeStyle: StrokeStyle {
        StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
    }

    // MARK: - Growth Curve Aesthetic (Dribbble-inspired accent flow)
    //
    // The curve flows from the user's accent at the base into `flowColor`, a
    // lighter, warmer sibling of that same accent, at the rising tip. Derived
    // per-theme so every accent stays harmonious: sage → soft lime, periwinkle
    // → soft lavender, gold → warm peach. No fixed lime, no neon.

    /// A lighter, warm-shifted sibling of `accent`, used at the curve's tip.
    private var flowColor: Color { Self.flowingTip(of: accent) }

    /// Hue-shifts a color a fraction of the way toward a warm gold-lime anchor
    /// (shortest path around the wheel), then lightens it. Beautiful for any accent.
    private static func flowingTip(of color: Color) -> Color {
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard UIColor(color).getHue(&h, saturation: &s, brightness: &b, alpha: &a) else { return color }
        let anchor: CGFloat = 0.13          // warm gold-lime
        var delta = anchor - h
        if delta > 0.5 { delta -= 1 } else if delta < -0.5 { delta += 1 }
        let newHue = (h + delta * 0.40 + 1).truncatingRemainder(dividingBy: 1)
        return Color(hue: Double(newHue),
                     saturation: Double(min(max(s * 0.92, 0), 1)),
                     brightness: Double(min(b * 1.12 + 0.12, 1)))
    }

    /// Diagonal area fill, faint accent at the base concentrating into a
    /// brighter `flowColor` at the upper-right tip, mirroring the reference.
    private var growthFill: LinearGradient {
        LinearGradient(
            colors: [accent.opacity(0.04), accent.opacity(0.20), flowColor.opacity(0.42)],
            startPoint: .bottomLeading, endPoint: .topTrailing
        )
    }

    /// The curve stroke itself flows accent → flowColor left to right.
    private var growthStroke: LinearGradient {
        LinearGradient(colors: [accent, flowColor], startPoint: .leading, endPoint: .trailing)
    }
    private var stageTransition: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 8))
    }

    // MARK: - Body

    var body: some View {
        ExploreCanvasChrome(accent: accent, fg: fg, isDark: context.isDark, succeeded: stage3Landed) {
            VStack(alignment: .leading, spacing: 16) {
                header

                Text(instruction)
                    .font(EcilyDesign.Fonts.display(14, weight: .medium))
                    .foregroundColor(fg.opacity(0.7))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .id("cc-instruction-\(stage)")
                    .transition(stageTransition)

                switch stage {
                case 0: stageOne.transition(stageTransition)
                case 1: stageTwo.transition(stageTransition)
                default: stageThree.transition(stageTransition)
                }

                if let insight = latestInsight {
                    StageInsight(text: insight, fg: fg)
                        .id("cc-insight-\(insightIndex)")
                }
            }
        }
        .onDisappear { choreo.cancelAll() }
    }

    // MARK: - Header & Copy

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            capLabel("SKETCH THE CURVE", size: 10, tracking: 1.8, color: accent)
            Spacer()
            capLabel(contextTag, size: 10, tracking: 1.2, color: fg.opacity(0.4))
                .contentTransition(.numericText())
        }
    }

    private var contextTag: String {
        switch stage {
        case 0:  "$100/MO · 7%/YR"
        case 1:  "$100/MO · TO AGE 66"
        default: "FROM AGE 18 · 7%/YR"
        }
    }

    private var instruction: String {
        switch stage {
        case 0:
            sketchCommitted
                ? "Reality, drawn over your sketch. Watch where the curve really lives."
                : "Drag across the chart to draw your guess: how does $100 a month grow over 30 years?"
        case 1:
            "Drag the start age. The teal saver starts at 16, see what waiting until 26 costs by age 66."
        default:
            "Slide the monthly contribution until the curve crosses $1,000,000 by age 66."
        }
    }

    private var insightIndex: Int {
        if stage3Landed { return 3 }
        if stage2Landed { return 2 }
        if stage1Landed { return 1 }
        return 0
    }

    private var latestInsight: String? {
        switch insightIndex {
        case 3:
            "About \(money(neededMonthly)) a month from age 18 reaches $1,000,000 by 66. Wait until 30 and the same goal costs about \(money(neededMonthlyFrom30)) a month. The price of a million drops the earlier you start."
        case 2:
            "Starting at 16 instead of 26 means putting in $12,000 more, and ending with about \(money(gap16vs26)) more. The decade you'd least miss $100 a month is the one worth the most."
        case 1:
            "$36,000 of deposits became about \(money(annuityFV(months: 360, monthly: 100))). Most people sketch a straight line, the real curve crawls for 15 years, then takes off. The last decade does the heavy lifting."
        default: nil
        }
    }

    // MARK: - Stage 1 · Sketch Your Guess

    private var stageOne: some View {
        let realFinal = annuityFV(months: 360, monthly: 100)

        return VStack(alignment: .leading, spacing: 14) {
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                ZStack(alignment: .topLeading) {
                    gridlines(in: geo.size)
                    targetLabel("$36,000 DEPOSITED", at: yPosition(for: 36_000, height: h, yMax: yMax1), width: w)

                    // The learner's sketch, dashed, in their own ink.
                    guessPath(in: geo.size)
                        .stroke(fg.opacity(sketchCommitted ? 0.35 : 0.75),
                                style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [5, 5]))

                    // Reality sweeps in after the commit.
                    if sketchCommitted {
                        AnnuityShape(progress: revealProgress, monthly: 100, months: 360,
                                     ratePct: ratePct, yMax: yMax1, closed: true)
                            .fill(growthFill)
                        AnnuityShape(progress: revealProgress, monthly: 100, months: 360,
                                     ratePct: ratePct, yMax: yMax1)
                            .stroke(stage1Landed
                                ? AnyShapeStyle(EcilyDesign.Colors.success)
                                : AnyShapeStyle(growthStroke), style: strokeStyle)
                    }
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            guard !sketchCommitted else { return }
                            let t = min(max(drag.location.x / w, 0), 1)
                            let yFrac = min(max(1 - drag.location.y / h, 0), 1)
                            let bucket = Int(t * CGFloat(Self.buckets))
                            guess[bucket] = yFrac
                            tick(detent: bucket / 4, last: &sketchDetent)
                        }
                        .onEnded { _ in
                            guard !sketchCommitted, sketchCoverage else { return }
                            commitSketch()
                        }
                )
            }
            .frame(height: canvasHeight)
            .accessibilityElement()
            .accessibilityLabel("Sketch area: draw your guess of thirty years of growth")
            .accessibilityValue(sketchCommitted
                ? "Real curve revealed: deposits of 36,000 dollars grow to \(money(realFinal))"
                : "Drag from left to right to sketch, or use the reveal action")
            .accessibilityAction(named: "Commit my estimate and reveal the real curve") {
                guard !sketchCommitted else { return }
                commitSketch()
            }

            HStack(spacing: 10) {
                ValuePill(label: "YOU PUT IN", value: "$36,000", color: fg.opacity(0.7), fg: fg)
                ValuePill(label: "IT BECOMES", value: sketchCommitted ? money(realFinal) : "$?",
                          color: stage1Landed ? EcilyDesign.Colors.success : accent,
                          fg: fg, isActive: stage1Landed)
                Spacer()
            }
        }
    }

    /// True once the sketch spans most of the timeline, the commitment bar.
    private var sketchCoverage: Bool {
        let filled = guess.compactMap { $0 }.count
        let reachedEnd = guess.suffix(6).contains { $0 != nil }
        return filled >= Self.buckets / 2 && reachedEnd
    }

    private func commitSketch() {
        sketchCommitted = true
        Haptics.tap()
        withAnimation(context.reduceMotion ? .easeOut(duration: 0.5) : .easeInOut(duration: 1.6)) {
            revealProgress = 1
        }
        choreo.run(after: context.reduceMotion ? 0.7 : 1.8) {
            guard !stage1Landed else { return }
            withAnimation(EcilyMotion.snap) { stage1Landed = true }
            Haptics.success()
            context.onStageComplete(0)
            advance(to: 1)
        }
    }

    private func guessPath(in size: CGSize) -> Path {
        var p = Path()
        var started = false
        for (i, y) in guess.enumerated() {
            guard let y else { continue }
            let pt = CGPoint(x: size.width * CGFloat(i) / CGFloat(Self.buckets),
                             y: size.height * (1 - y))
            if started { p.addLine(to: pt) } else { p.move(to: pt); started = true }
        }
        return p
    }

    // MARK: - Stage 2 · The Start-Age Gap

    private var stageTwo: some View {
        let earlyFinal = annuityFV(months: (66 - 16) * 12, monthly: 100)
        let lateFinal = annuityFV(months: max(66 - Int(startAge.rounded()), 0) * 12, monthly: 100)
        let warn = EcilyDesign.Colors.warning

        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    let startT = (startAge - 16) / 50
                    let early = annuityPoints(in: geo.size, totalYears: 50, startT: 0, yMax: yMax2)
                    let late = annuityPoints(in: geo.size, totalYears: 50, startT: startT, yMax: yMax2)

                    ZStack(alignment: .topLeading) {
                        gridlines(in: geo.size)
                        CurveAreaFill(points: early, height: h, color: accent)
                        curvePath(early).stroke(accent.opacity(0.9), style: strokeStyle)
                        CurveAreaFill(points: late, height: h, color: warn)
                        curvePath(late).stroke(warn, style: strokeStyle)
                        line(from: CGPoint(x: w * startT, y: 0), to: CGPoint(x: w * startT, y: h))
                            .stroke(warn.opacity(0.6), style: StrokeStyle(lineWidth: 1, dash: [3, 4]))
                        dividerHandle(color: warn).position(x: w * startT, y: 12)
                    }
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0).onChanged { drag in
                            guard !stage2Landed else { return }
                            let dt = min(max(drag.location.x / w, 0), 1)
                            startAge = min(max(16 + Double(dt) * 20, 16), 36)
                            tick(detent: Int((startAge - 16) / 2), last: &ageDetent)
                            checkStageTwo()
                        }
                    )
                }
                .frame(height: canvasHeight)
                .accessibilityElement()
                .accessibilityLabel("Second saver start age, sixteen to thirty-six")
                .accessibilityValue("Age \(Int(startAge.rounded())), gap \(money(earlyFinal - lateFinal))")
                .accessibilityAdjustableAction { direction in
                    guard !stage2Landed else { return }
                    startAge = min(max(startAge + (direction == .increment ? 1 : -1), 16), 36)
                    checkStageTwo()
                }

                HStack {
                    capLabel("AGE 16", size: 9, tracking: 1.2, color: fg.opacity(0.35))
                    Spacer()
                    capLabel("AGE 66", size: 9, tracking: 1.2, color: fg.opacity(0.35))
                }
            }

            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 7) {
                    legendRow(color: accent, label: "STARTS AT 16", value: money(earlyFinal))
                    legendRow(color: warn, label: "STARTS AT \(Int(startAge.rounded()))", value: money(lateFinal))
                }
                Spacer()
                ValuePill(label: "THE GAP", value: money(earlyFinal - lateFinal),
                          color: EcilyDesign.Colors.error, fg: fg, isActive: stage2Landed)
            }
        }
    }

    private func checkStageTwo() {
        guard !stage2Landed, Int(startAge.rounded()) == 26 else { return }
        withAnimation(EcilyMotion.snap) { stage2Landed = true; startAge = 26 }
        Haptics.success()
        context.onStageComplete(1)
        advance(to: 2)
    }

    // MARK: - Stage 3 · Hit the Goal

    private var stageThree: some View {
        let months = (66 - 18) * 12
        let final = annuityFV(months: months, monthly: monthly)
        let landedColor = stage3Landed ? EcilyDesign.Colors.success : accent

        return VStack(alignment: .leading, spacing: 14) {
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                ZStack(alignment: .topLeading) {
                    gridlines(in: geo.size)
                    AnnuityShape(progress: 1, monthly: monthly, months: months,
                                 ratePct: ratePct, yMax: yMax3, closed: true)
                        .fill(growthFill)
                    AnnuityShape(progress: 1, monthly: monthly, months: months,
                                 ratePct: ratePct, yMax: yMax3)
                        .stroke(stage3Landed
                            ? AnyShapeStyle(EcilyDesign.Colors.success)
                            : AnyShapeStyle(growthStroke), style: strokeStyle)
                    targetLabel("THE GOAL · $1,000,000",
                                at: yPosition(for: 1_000_000, height: h, yMax: yMax3), width: w,
                                color: landedColor)
                    markerDot(color: landedColor)
                        .position(x: w - 2, y: yPosition(for: final, height: h, yMax: yMax3))
                }
                .animation(context.reduceMotion ? nil : EcilyMotion.flow, value: monthly)
            }
            .frame(height: canvasHeight)

            HStack(spacing: 10) {
                ValuePill(label: "PER MONTH", value: money(monthly), color: accent, fg: fg)
                ValuePill(label: "AT AGE 66", value: money(final), color: landedColor, fg: fg,
                          isActive: stage3Landed)
                Spacer()
            }

            paySlider
        }
    }

    private var paySlider: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                let t = (monthly - 25) / 375
                ZStack(alignment: .leading) {
                    Capsule().fill(fg.opacity(0.08))
                    Capsule().fill(accent).frame(width: max(geo.size.width * t, 12))
                    Circle().fill(.white)
                        .frame(width: 24, height: 24)
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 1)
                        .position(x: max(geo.size.width * t, 12), y: geo.size.height / 2)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0).onChanged { drag in
                        guard !stage3Landed else { return }
                        let dt = min(max(drag.location.x / geo.size.width, 0), 1)
                        monthly = 25 + dt * 375
                        tick(detent: Int(dt * 12), last: &payDetent)
                        checkStageThree()
                    }
                )
            }
            .frame(height: 28)
            .accessibilityElement()
            .accessibilityLabel("Monthly contribution, twenty-five to four hundred dollars")
            .accessibilityValue("\(money(monthly)) per month")
            .accessibilityAdjustableAction { direction in
                guard !stage3Landed else { return }
                monthly = min(max(monthly + (direction == .increment ? 10 : -10), 25), 400)
                checkStageThree()
            }

            HStack {
                Text("$25")
                Spacer()
                Text("$400")
            }
            .font(EcilyDesign.Fonts.mono(10, weight: .semibold))
            .foregroundColor(fg.opacity(0.35))
        }
    }

    private func checkStageThree() {
        guard !stage3Landed, annuityFV(months: 576, monthly: monthly) >= 1_000_000 else { return }
        withAnimation(EcilyMotion.snap) { stage3Landed = true; monthly = neededMonthly }
        Haptics.success()
        context.onAllComplete()
    }

    // MARK: - Math

    /// Future value of a monthly annuity: PMT × ((1 + i)^n − 1) / i, i = r/12.
    private func annuityFV(months: Int, monthly: Double) -> Double {
        let i = ratePct / 100 / 12
        guard months > 0 else { return 0 }
        return monthly * (pow(1 + i, Double(months)) - 1) / i
    }

    /// Exact monthly needed to hit $1M by 66 from age 18, computed, not memorized.
    private var neededMonthly: Double {
        let i = ratePct / 100 / 12
        let factor = (pow(1 + i, 576) - 1) / i
        return (1_000_000 / factor).rounded(.up)
    }

    private var neededMonthlyFrom30: Double {
        let i = ratePct / 100 / 12
        let factor = (pow(1 + i, Double((66 - 30) * 12)) - 1) / i
        return (1_000_000 / factor).rounded(.up)
    }

    private var gap16vs26: Double {
        annuityFV(months: 600, monthly: 100) - annuityFV(months: 480, monthly: 100)
    }

    // MARK: - Shared Drawing

    private func capLabel(_ text: String, size: CGFloat, tracking: CGFloat, color: Color) -> some View {
        Text(text)
            .font(EcilyDesign.Fonts.mono(size, weight: .black))
            .tracking(tracking)
            .foregroundColor(color)
    }

    private func line(from a: CGPoint, to b: CGPoint) -> Path {
        var p = Path()
        p.move(to: a)
        p.addLine(to: b)
        return p
    }

    @ViewBuilder
    private func gridlines(in size: CGSize) -> some View {
        Path { p in
            for f in [0.25, 0.5, 0.75] {
                p.move(to: CGPoint(x: 0, y: size.height * f))
                p.addLine(to: CGPoint(x: size.width, y: size.height * f))
            }
        }
        .stroke(fg.opacity(0.06), lineWidth: 1)
        line(from: CGPoint(x: 0, y: size.height), to: CGPoint(x: size.width, y: size.height))
            .stroke(fg.opacity(0.14), lineWidth: 1)
    }

    private func targetLabel(_ label: String, at y: CGFloat, width: CGFloat,
                             color: Color? = nil) -> some View {
        let c = color ?? fg.opacity(0.5)
        return ZStack(alignment: .topLeading) {
            line(from: CGPoint(x: 0, y: y), to: CGPoint(x: width, y: y))
                .stroke(c.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            capLabel(label, size: 9, tracking: 1.2, color: c.opacity(0.85))
                .offset(x: 4, y: y - 15)
        }
    }

    /// Glowing concentric endpoint dot, soft layered halo rings (low-opacity,
    /// never a neon outer-glow shadow), with a bright core ringed in white.
    private func markerDot(color: Color) -> some View {
        ZStack {
            Circle().fill(flowColor.opacity(0.12)).frame(width: 42, height: 42)
            Circle().fill(flowColor.opacity(0.20)).frame(width: 26, height: 26)
            Circle().fill(color)
                .frame(width: 13, height: 13)
                .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1.5))
                .shadow(color: color.opacity(0.40), radius: 4)
        }
    }

    private func dividerHandle(color: Color) -> some View {
        ZStack {
            Capsule().fill(color).frame(width: 28, height: 18)
            Image(systemName: "arrow.left.and.right")
                .font(EcilyDesign.Fonts.sans(9, weight: .bold))
                .foregroundColor(.white.opacity(0.95))
        }
        .shadow(color: color.opacity(0.4), radius: 5, y: 1)
    }

    private func legendRow(color: Color, label: String, value: String) -> some View {
        HStack(spacing: 7) {
            Circle().fill(color).frame(width: 7, height: 7)
            capLabel(label, size: 9, tracking: 1.2, color: fg.opacity(0.5))
            Text(value)
                .font(EcilyDesign.Fonts.mono(12, weight: .bold))
                .foregroundColor(color)
                .contentTransition(.numericText())
                .animation(EcilyMotion.tap, value: value)
        }
    }

    private func yPosition(for value: Double, height: CGFloat, yMax: Double) -> CGFloat {
        height * (1 - min(value / yMax, 1))
    }

    /// $100/mo annuity curve sample points across a 50-year axis from startT.
    private func annuityPoints(in size: CGSize, totalYears: Double, startT: Double,
                               yMax: Double) -> [CGPoint] {
        (0...60).map { i in
            let u = Double(i) / 60
            let t = startT + (1 - startT) * u
            let months = Int(((t - startT) * totalYears * 12).rounded())
            let v = annuityFV(months: months, monthly: 100)
            return CGPoint(x: size.width * t, y: yPosition(for: v, height: size.height, yMax: yMax))
        }
    }

    private func curvePath(_ pts: [CGPoint]) -> Path {
        var p = Path()
        guard let first = pts.first else { return p }
        p.move(to: first)
        for pt in pts.dropFirst() { p.addLine(to: pt) }
        return p
    }

    private func money(_ v: Double) -> String {
        "$" + Int(v.rounded()).formatted(.number.grouping(.automatic))
    }

    private func tick(detent: Int, last: inout Int) {
        guard detent != last else { return }
        last = detent
        Haptics.tick()
    }

    private func advance(to next: Int) {
        choreo.run(after: 1.15) {
            withAnimation(context.reduceMotion ? .easeOut(duration: 0.25) : EcilyMotion.flow) {
                stage = next
            }
        }
    }
}

// MARK: - Animatable Annuity Shape

/// The annuity curve as one animatable Shape, `progress` sweeps the reveal
/// left-to-right (stage 1) and `monthly` bends the curve live under the
/// contribution slider (stage 3).
private struct AnnuityShape: Shape {
    var progress: Double
    var monthly: Double
    let months: Int
    let ratePct: Double
    let yMax: Double
    var closed = false

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(progress, monthly) }
        set { progress = newValue.first; monthly = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        let i = ratePct / 100 / 12
        let steps = max(Int(60 * min(max(progress, 0), 1)), 1)
        let pts = (0...steps).map { s -> CGPoint in
            let t = Double(s) / 60
            let m = Double(months) * t
            let v = m > 0 ? monthly * (pow(1 + i, m) - 1) / i : 0
            return CGPoint(x: rect.width * t, y: rect.height * (1 - min(v / yMax, 1)))
        }
        var p = Path()
        if closed {
            p.move(to: CGPoint(x: 0, y: rect.height))
            for pt in pts { p.addLine(to: pt) }
            p.addLine(to: CGPoint(x: pts.last?.x ?? 0, y: rect.height))
            p.closeSubpath()
        } else {
            p.move(to: pts[0])
            for pt in pts.dropFirst() { p.addLine(to: pt) }
        }
        return p
    }
}
