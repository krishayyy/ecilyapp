//
//  TimeMachineCanvas.swift
//  ecily
//
//  ws_04 "Compound Interest" — TIME MACHINE.
//  Three stages: scrub time, bend the curve, the cost of waiting.
//  The learner discovers that time beats contribution. All values are
//  computed live with pow() — nothing is a lookup table.
//

import SwiftUI

struct TimeMachineCanvas: View {
    let context: BespokeCanvasContext

    // MARK: Stage flow
    @State private var stage = 0                // 0, 1, 2
    @State private var stage1Landed = false     // one-shot guards
    @State private var stage2Landed = false
    @State private var stage3Landed = false

    // MARK: Stage 1 — scrub time
    @State private var scrubYears: Double = 0
    @State private var scrubDetent = -1

    // MARK: Stage 2 — bend the curve
    @State private var rate: Double = 4.0
    @State private var rateDetent = -1

    // MARK: Stage 3 — cost of waiting
    @State private var lateAge: Double = 16
    @State private var ageDetent = -1

    @StateObject private var choreo = ChoreoBag()

    // MARK: Constants
    private let principal: Double = 1_000
    private let baseRate: Double = 7
    private let yMax: Double = 32_000
    private let canvasHeight: CGFloat = 188

    private var accent: Color { context.accent }
    private var fg: Color { context.fg }
    private var strokeStyle: StrokeStyle {
        StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
    }
    private var stageTransition: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 8))
    }
    private var stageAnimation: Animation {
        context.reduceMotion ? .easeOut(duration: 0.25) : EcilyMotion.flow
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
                    .id("tm-instruction-\(stage)")
                    .transition(stageTransition)

                switch stage {
                case 0: stageOne.transition(stageTransition)
                case 1: stageTwo.transition(stageTransition)
                default: stageThree.transition(stageTransition)
                }

                if let insight = latestInsight {
                    StageInsight(text: insight, fg: fg)
                        .id("tm-insight-\(insightIndex)")
                }
            }
        }
        .onDisappear { choreo.cancelAll() }
    }

    // MARK: - Header & Copy

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            capLabel("TIME MACHINE", size: 10, tracking: 1.8, color: accent)
            Spacer()
            capLabel(contextTag, size: 10, tracking: 1.2, color: fg.opacity(0.4))
                .contentTransition(.numericText())
        }
    }

    private var contextTag: String {
        switch stage {
        case 0:  "$1,000 · 7%/YR"
        case 1:  "$1,000 · 30 YRS"
        default: "7%/YR · TO AGE 66"
        }
    }

    private var instruction: String {
        switch stage {
        case 0:  "Drag across the chart to travel through time. Find the year $1,000 becomes $4,000."
        case 1:  "Slide the rate and watch the curve bend. Find the rate that pushes $1,000 past $10,000 by year 30."
        default: "Drag the divider to delay the second saver's start. See what waiting until 26 costs."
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
        case 3: "Waiting 10 years cost $14,500 — and you never invested a cent more. Time is the only ingredient you can't buy back."
        case 2: "One percentage point is the difference between a vacation and a down payment. Fees that eat 1% eat exactly this."
        case 1: "Doubling once took 10 years. Doubling AGAIN took 10 more — growth feeds on itself."
        default: nil
        }
    }

    // MARK: - Stage 1 · Scrub Time

    private var stageOne: some View {
        let value = compound(years: scrubYears, at: baseRate)
        let landedColor = stage1Landed ? EcilyDesign.Colors.success : accent

        return VStack(alignment: .leading, spacing: 14) {
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                let pts = samplePoints(in: geo.size, spanYears: 50, growthRate: baseRate, startT: 0)
                let t = scrubYears / 50
                let markerY = yPosition(for: value, height: h)

                ZStack(alignment: .topLeading) {
                    gridlines(in: geo.size)
                    CurveAreaFill(points: pts, height: h, color: accent)
                    curvePath(pts).stroke(accent, style: strokeStyle)
                    targetLine(at: yPosition(for: 4_000, height: h), width: w, label: "4X · $4,000", color: landedColor)
                    line(from: CGPoint(x: w * t, y: markerY), to: CGPoint(x: w * t, y: h))
                        .stroke(fg.opacity(0.18), lineWidth: 1)
                    markerDot(color: landedColor).position(x: w * t, y: markerY)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0).onChanged { drag in
                        guard !stage1Landed else { return }
                        let dt = min(max(drag.location.x / w, 0), 1)
                        scrubYears = dt * 50
                        tick(detent: Int(dt * 10), last: &scrubDetent)
                        checkStageOne()
                    }
                )
            }
            .frame(height: canvasHeight)
            .accessibilityElement()
            .accessibilityLabel("Time scrubber, zero to fifty years")
            .accessibilityValue("Year \(Int(scrubYears.rounded())), balance \(money(value))")
            .accessibilityAdjustableAction { direction in
                guard !stage1Landed else { return }
                scrubYears = min(max(scrubYears + (direction == .increment ? 5 : -5), 0), 50)
                checkStageOne()
            }

            HStack(spacing: 10) {
                ValuePill(label: "YEAR", value: "\(Int(scrubYears.rounded()))", color: accent, fg: fg)
                ValuePill(label: "BALANCE", value: money(value), color: landedColor, fg: fg, isActive: stage1Landed)
                Spacer()
            }
        }
    }

    private func checkStageOne() {
        guard !stage1Landed, compound(years: scrubYears, at: baseRate) >= 4_000 else { return }
        withAnimation(EcilyMotion.snap) { stage1Landed = true; scrubYears = 21 }
        Haptics.success()
        context.onStageComplete(0)
        advance(to: 1)
    }

    // MARK: - Stage 2 · Bend the Curve

    private var stageTwo: some View {
        let value30 = compound(years: 30, at: rate)
        let landedColor = stage2Landed ? EcilyDesign.Colors.success : accent

        return VStack(alignment: .leading, spacing: 14) {
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                ZStack(alignment: .topLeading) {
                    gridlines(in: geo.size)
                    GrowthCurveShape(growthRate: rate, spanYears: 30, principal: principal, yMax: yMax, closed: true)
                        .fill(LinearGradient(colors: [accent.opacity(0.30), accent.opacity(0.02)],
                                             startPoint: .top, endPoint: .bottom))
                    GrowthCurveShape(growthRate: rate, spanYears: 30, principal: principal, yMax: yMax)
                        .stroke(landedColor, style: strokeStyle)
                    targetLine(at: yPosition(for: 10_000, height: h), width: w, label: "10X · $10,000", color: landedColor)
                    markerDot(color: landedColor).position(x: w - 2, y: yPosition(for: value30, height: h))
                }
                .animation(context.reduceMotion ? nil : EcilyMotion.flow, value: rate)
            }
            .frame(height: canvasHeight)

            HStack(spacing: 10) {
                ValuePill(label: "RATE", value: String(format: "%.1f%%", rate), color: accent, fg: fg)
                ValuePill(label: "AT YEAR 30", value: money(value30), color: landedColor, fg: fg, isActive: stage2Landed)
                Spacer()
            }

            rateSlider
        }
    }

    private var rateSlider: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                capLabel("ANNUAL RATE", size: 10, tracking: 1.5, color: fg.opacity(0.5))
                Spacer()
                Text(String(format: "%.1f%%", rate))
                    .font(EcilyDesign.Fonts.mono(14, weight: .bold))
                    .foregroundColor(accent)
                    .contentTransition(.numericText())
            }
            GeometryReader { geo in
                let t = (rate - 1) / 11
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
                        guard !stage2Landed else { return }
                        let dt = min(max(drag.location.x / geo.size.width, 0), 1)
                        rate = 1 + dt * 11
                        tick(detent: Int(dt * 10), last: &rateDetent)
                        checkStageTwo()
                    }
                )
            }
            .frame(height: 28)
            .accessibilityElement()
            .accessibilityLabel("Annual rate, one to twelve percent")
            .accessibilityValue(String(format: "%.1f percent", rate))
            .accessibilityAdjustableAction { direction in
                guard !stage2Landed else { return }
                rate = min(max(rate + (direction == .increment ? 0.5 : -0.5), 1), 12)
                checkStageTwo()
            }

            HStack {
                Text("1%")
                Spacer()
                Text("12%")
            }
            .font(EcilyDesign.Fonts.mono(10, weight: .semibold))
            .foregroundColor(fg.opacity(0.35))
        }
    }

    private func checkStageTwo() {
        guard !stage2Landed, compound(years: 30, at: rate) >= 10_000 else { return }
        withAnimation(EcilyMotion.snap) { stage2Landed = true; rate = 8.0 }
        Haptics.success()
        context.onStageComplete(1)
        advance(to: 2)
    }

    // MARK: - Stage 3 · The Cost of Waiting

    private var stageThree: some View {
        let earlyFinal = compound(years: 50, at: baseRate)
        let lateFinal = compound(years: 66 - lateAge, at: baseRate)
        let gap = earlyFinal - lateFinal
        let warn = EcilyDesign.Colors.warning

        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    let startT = (lateAge - 16) / 50
                    let early = samplePoints(in: geo.size, spanYears: 50, growthRate: baseRate, startT: 0)
                    let late = samplePoints(in: geo.size, spanYears: 50, growthRate: baseRate, startT: startT)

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
                            guard !stage3Landed else { return }
                            let dt = min(max(drag.location.x / w, 0), 1)
                            // Full drag width maps onto the 16–36 age range.
                            lateAge = min(max(16 + Double(dt) * 20, 16), 36)
                            tick(detent: Int((lateAge - 16) / 2), last: &ageDetent)
                            checkStageThree()
                        }
                    )
                }
                .frame(height: canvasHeight)
                .accessibilityElement()
                .accessibilityLabel("Second saver start age, sixteen to thirty-six")
                .accessibilityValue("Age \(Int(lateAge.rounded())), gap \(money(gap))")
                .accessibilityAdjustableAction { direction in
                    guard !stage3Landed else { return }
                    lateAge = min(max(lateAge + (direction == .increment ? 1 : -1), 16), 36)
                    checkStageThree()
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
                    legendRow(color: warn, label: "STARTS AT \(Int(lateAge.rounded()))", value: money(lateFinal))
                }
                Spacer()
                ValuePill(label: "THE GAP", value: money(gap), color: EcilyDesign.Colors.error, fg: fg, isActive: stage3Landed)
            }
        }
    }

    private func checkStageThree() {
        guard !stage3Landed, Int(lateAge.rounded()) == 26 else { return }
        withAnimation(EcilyMotion.snap) { stage3Landed = true; lateAge = 26 }
        Haptics.success()
        context.onAllComplete()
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

    private func targetLine(at y: CGFloat, width: CGFloat, label: String, color: Color) -> some View {
        ZStack(alignment: .topLeading) {
            line(from: CGPoint(x: 0, y: y), to: CGPoint(x: width, y: y))
                .stroke(color.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            capLabel(label, size: 9, tracking: 1.2, color: color.opacity(0.85))
                .offset(x: 4, y: y - 15)
        }
    }

    private func markerDot(color: Color) -> some View {
        Circle().fill(color)
            .frame(width: 16, height: 16)
            .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 2))
            .shadow(color: color.opacity(0.45), radius: 5)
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

    // MARK: - Math & Helpers

    /// Live compound growth: principal × (1 + r/100)^years.
    private func compound(years: Double, at growthRate: Double) -> Double {
        principal * pow(1 + growthRate / 100, max(years, 0))
    }

    private func yPosition(for value: Double, height: CGFloat) -> CGFloat {
        height * (1 - min(value / yMax, 1))
    }

    /// 60 evenly-spaced samples across the visible span, starting at startT.
    private func samplePoints(in size: CGSize, spanYears: Double, growthRate: Double, startT: Double) -> [CGPoint] {
        (0...60).map { i in
            let u = Double(i) / 60
            let t = startT + (1 - startT) * u
            let v = compound(years: (t - startT) * spanYears, at: growthRate)
            return CGPoint(x: size.width * t, y: yPosition(for: v, height: size.height))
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
            withAnimation(stageAnimation) { stage = next }
        }
    }
}

// MARK: - Animatable Growth Curve

/// The compound curve as an animatable Shape — `growthRate` interpolates so
/// the whole curve bends live under EcilyMotion.flow when the rate slider moves.
private struct GrowthCurveShape: Shape {
    var growthRate: Double
    let spanYears: Double
    let principal: Double
    let yMax: Double
    var closed = false

    var animatableData: Double {
        get { growthRate }
        set { growthRate = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let pts = (0...60).map { i in
            let t = Double(i) / 60
            let v = principal * pow(1 + growthRate / 100, t * spanYears)
            return CGPoint(x: rect.width * t,
                           y: rect.height * (1 - min(v / yMax, 1)))
        }
        var p = Path()
        if closed {
            p.move(to: CGPoint(x: 0, y: rect.height))
            for pt in pts { p.addLine(to: pt) }
            p.addLine(to: CGPoint(x: rect.width, y: rect.height))
            p.closeSubpath()
        } else {
            p.move(to: pts[0])
            for pt in pts.dropFirst() { p.addLine(to: pt) }
        }
        return p
    }
}
