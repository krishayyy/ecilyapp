//
//  UtilizationDialCanvas.swift
//  ecily
//
//  cc_03 "Building Credit as a Teen" — THE 30% DIAL.
//  Stage 1: drag spending on a $1,000-limit card and watch a credit-score
//  dial respond live — max it first to feel the damage, then land it in the
//  optimal zone (under 30% is the rule of thumb, under 10% is optimal).
//  Stage 2: the statement-date trick — same spending, different reported
//  utilization. The score model is a deterministic teaching gauge, labeled
//  as modeled; the zones and direction are the real FICO mechanics.
//

import SwiftUI

struct UtilizationDialCanvas: View {
    let context: BespokeCanvasContext

    // MARK: Constants
    private let limit: Double = 1_000
    private let statementSpend: Double = 600

    // MARK: State
    @State private var stage = 0
    @State private var stage1Landed = false
    @State private var stage2Landed = false

    // Stage 1 — spend slider; the learner must max it before optimizing.
    @State private var spend: Double = 300
    @State private var maxedOnce = false
    @State private var spendDetent = -1

    // Stage 2 — pay-before-statement slider
    @State private var paidEarly: Double = 0
    @State private var payDetent = -1

    @StateObject private var choreo = ChoreoBag()

    private var accent: Color { context.accent }
    private var fg: Color { context.fg }
    private var stageTransition: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 8))
    }

    // MARK: - Body

    var body: some View {
        ExploreCanvasChrome(accent: accent, fg: fg, isDark: context.isDark, succeeded: stage2Landed) {
            VStack(alignment: .leading, spacing: 16) {
                header

                Text(instruction)
                    .font(EcilyDesign.Fonts.display(14, weight: .medium))
                    .foregroundColor(fg.opacity(0.7))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .id("ud-instruction-\(stage)-\(maxedOnce)")
                    .transition(stageTransition)

                switch stage {
                case 0: stageOne.transition(stageTransition)
                default: stageTwo.transition(stageTransition)
                }

                if let insight = latestInsight {
                    StageInsight(text: insight, fg: fg)
                        .id("ud-insight-\(insightIndex)")
                }

                Text("Modeled score — real scoring varies, but the utilization zones are the real rule.")
                    .font(EcilyDesign.Fonts.display(11, weight: .medium))
                    .foregroundColor(fg.opacity(0.4))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onDisappear { choreo.cancelAll() }
    }

    // MARK: - Copy

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            capLabel("THE 30% DIAL", size: 10, tracking: 1.8, color: accent)
            Spacer()
            capLabel(stage == 0 ? "$1,000 LIMIT" : "STATEMENT TRICK",
                     size: 10, tracking: 1.2, color: fg.opacity(0.4))
        }
    }

    private var instruction: String {
        if stage == 0 {
            return maxedOnce
                ? "Felt that drop? Now bring it back: under 30% is the rule of thumb, under 10% is optimal. Land the dial in the green."
                : "Run the card up past $900 first — watch what near-maxed utilization does to the score."
        }
        return "You spent $600 this month either way. The card reports whatever you owe on the statement date — drag how much you pay BEFORE the 15th and watch what the bureaus see."
    }

    private var insightIndex: Int {
        if stage2Landed { return 2 }
        if stage1Landed { return 1 }
        return 0
    }

    private var latestInsight: String? {
        switch insightIndex {
        case 2:
            "Same $600 of spending — but paying $500 before the statement closed means the bureaus see 10%, not 60%. Utilization isn't what you spend. It's what gets REPORTED."
        case 1:
            "The dial only cares about the ratio: under 30% of your limit is the rule of thumb, under 10% is optimal. Spending $90 on a $1,000 limit builds credit faster than spending $900 ever could."
        default: nil
        }
    }

    // MARK: - Stage 1 · Drag the Spending

    private var stageOne: some View {
        let u = spend / limit
        let s = score(forUtilization: u)
        let landedColor = stage1Landed ? EcilyDesign.Colors.success : accent

        return VStack(alignment: .leading, spacing: 14) {
            scoreDial(score: s, accent: landedColor)

            HStack(spacing: 10) {
                ValuePill(label: "SPENT", value: money(spend), color: accent, fg: fg)
                ValuePill(label: "UTILIZATION", value: "\(Int((u * 100).rounded()))%",
                          color: zoneColor(u), fg: fg)
                ValuePill(label: "SCORE", value: "\(Int(s.rounded()))",
                          color: zoneColor(u), fg: fg, isActive: stage1Landed)
                Spacer()
            }

            utilizationSlider(
                value: $spend, range: 0...limit, detent: $spendDetent,
                label: "Card spending, zero to one thousand dollars",
                valueText: "\(money(spend)), utilization \(Int((u * 100).rounded())) percent, score \(Int(s.rounded()))",
                step: 50, locked: stage1Landed
            ) { checkStageOne() }
        }
    }

    private func checkStageOne() {
        if !maxedOnce, spend >= 900 {
            maxedOnce = true
            Haptics.warning()
            return
        }
        guard maxedOnce, !stage1Landed, spend <= 100 else { return }
        withAnimation(EcilyMotion.snap) { stage1Landed = true; spend = min(spend, 100) }
        Haptics.success()
        context.onStageComplete(0)
        choreo.run(after: 1.2) {
            withAnimation(context.reduceMotion ? .easeOut(duration: 0.25) : EcilyMotion.flow) {
                stage = 1
            }
        }
    }

    // MARK: - Stage 2 · The Statement-Date Trick

    private var stageTwo: some View {
        let reported = (statementSpend - paidEarly) / limit
        let s = score(forUtilization: reported)
        let landedColor = stage2Landed ? EcilyDesign.Colors.success : accent

        return VStack(alignment: .leading, spacing: 14) {
            scoreDial(score: s, accent: landedColor)

            HStack(spacing: 10) {
                ValuePill(label: "PAID BY THE 15TH", value: money(paidEarly), color: accent, fg: fg)
                ValuePill(label: "BUREAUS SEE", value: "\(Int((reported * 100).rounded()))%",
                          color: zoneColor(reported), fg: fg, isActive: stage2Landed)
                Spacer()
            }

            utilizationSlider(
                value: $paidEarly, range: 0...statementSpend, detent: $payDetent,
                label: "Payment before the statement date, zero to six hundred dollars",
                valueText: "\(money(paidEarly)) paid early, reported utilization \(Int((reported * 100).rounded())) percent",
                step: 50, locked: stage2Landed
            ) { checkStageTwo() }
        }
    }

    private func checkStageTwo() {
        let reported = (statementSpend - paidEarly) / limit
        guard !stage2Landed, reported <= 0.10 else { return }
        withAnimation(EcilyMotion.snap) { stage2Landed = true; paidEarly = max(paidEarly, 500) }
        Haptics.success()
        context.onAllComplete()
    }

    // MARK: - Score Model

    /// Deterministic teaching gauge: piecewise-linear on utilization.
    /// Direction and zone boundaries mirror the real rule of thumb.
    private func score(forUtilization u: Double) -> Double {
        let c = min(max(u, 0), 1)
        switch c {
        case ..<0.10: return 750
        case ..<0.30: return 750 - (c - 0.10) / 0.20 * 35     // 750 → 715
        case ..<0.50: return 715 - (c - 0.30) / 0.20 * 45     // 715 → 670
        default:      return 670 - (c - 0.50) / 0.50 * 80     // 670 → 590
        }
    }

    private func zoneColor(_ u: Double) -> Color {
        switch u {
        case ..<0.10: EcilyDesign.Colors.success
        case ..<0.30: accent
        case ..<0.50: EcilyDesign.Colors.warning
        default:      EcilyDesign.Colors.error
        }
    }

    // MARK: - Dial

    private func scoreDial(score: Double, accent dialAccent: Color) -> some View {
        let t = (score - 550) / 250          // 550–800 sweep
        return ZStack {
            // Zone arcs: red → amber → accent → green, left to right.
            dialArc(from: 0.00, to: 0.28, color: EcilyDesign.Colors.error)
            dialArc(from: 0.28, to: 0.52, color: EcilyDesign.Colors.warning)
            dialArc(from: 0.52, to: 0.78, color: accent)
            dialArc(from: 0.78, to: 1.00, color: EcilyDesign.Colors.success)

            // Needle
            Capsule()
                .fill(fg)
                .frame(width: 3, height: 62)
                .offset(y: -31)
                .rotationEffect(.degrees(-90 + 180 * min(max(t, 0), 1)))
                .animation(context.reduceMotion ? nil : EcilyMotion.flow, value: score)
            Circle().fill(fg).frame(width: 12, height: 12)

            VStack(spacing: 0) {
                Spacer()
                Text("\(Int(score.rounded()))")
                    .font(EcilyDesign.Fonts.mono(26, weight: .black))
                    .foregroundColor(dialAccent)
                    .contentTransition(.numericText())
                    .animation(EcilyMotion.tap, value: Int(score.rounded()))
                capLabel("MODELED SCORE", size: 8, tracking: 1.4, color: fg.opacity(0.4))
            }
            .offset(y: 26)
        }
        .frame(height: 120)
        .frame(maxWidth: .infinity)
        .accessibilityElement()
        .accessibilityLabel("Credit score dial")
        .accessibilityValue("Score \(Int(score.rounded()))")
    }

    private func dialArc(from: CGFloat, to: CGFloat, color: Color) -> some View {
        Circle()
            .trim(from: 0.5 + from * 0.5, to: 0.5 + to * 0.5)
            .stroke(color.opacity(0.55), style: StrokeStyle(lineWidth: 12, lineCap: .butt))
            .frame(width: 170, height: 170)
            .offset(y: 42)
    }

    // MARK: - Slider

    private func utilizationSlider(
        value: Binding<Double>, range: ClosedRange<Double>, detent: Binding<Int>,
        label: String, valueText: String, step: Double, locked: Bool,
        onChange: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                let span = range.upperBound - range.lowerBound
                let t = (value.wrappedValue - range.lowerBound) / span
                ZStack(alignment: .leading) {
                    Capsule().fill(fg.opacity(0.08))
                    // Zone ticks on stage 1's spend axis: 10% and 30% of the limit.
                    if stage == 0 {
                        zoneTick(at: 0.10, width: geo.size.width, color: EcilyDesign.Colors.success)
                        zoneTick(at: 0.30, width: geo.size.width, color: accent)
                    }
                    Capsule().fill(accent).frame(width: max(geo.size.width * t, 12))
                    Circle().fill(.white)
                        .frame(width: 24, height: 24)
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 1)
                        .position(x: max(geo.size.width * t, 12), y: geo.size.height / 2)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0).onChanged { drag in
                        guard !locked else { return }
                        let dt = min(max(drag.location.x / geo.size.width, 0), 1)
                        value.wrappedValue = range.lowerBound + dt * span
                        let d = Int(dt * 10)
                        if d != detent.wrappedValue { detent.wrappedValue = d; Haptics.tick() }
                        onChange()
                    }
                )
            }
            .frame(height: 28)
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityValue(valueText)
            .accessibilityAdjustableAction { direction in
                guard !locked else { return }
                let delta = direction == .increment ? step : -step
                value.wrappedValue = min(max(value.wrappedValue + delta,
                                             range.lowerBound), range.upperBound)
                onChange()
            }

            HStack {
                Text(money(range.lowerBound))
                Spacer()
                if stage == 0 {
                    capLabel("10% · OPTIMAL", size: 9, tracking: 1.0,
                             color: EcilyDesign.Colors.success)
                    Spacer()
                    capLabel("30% · RULE OF THUMB", size: 9, tracking: 1.0, color: accent)
                    Spacer()
                }
                Text(money(range.upperBound))
            }
            .font(EcilyDesign.Fonts.mono(10, weight: .semibold))
            .foregroundColor(fg.opacity(0.35))
        }
    }

    private func zoneTick(at fraction: CGFloat, width: CGFloat, color: Color) -> some View {
        Rectangle()
            .fill(color.opacity(0.7))
            .frame(width: 2, height: 18)
            .position(x: width * fraction, y: 14)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    // MARK: - Helpers

    private func capLabel(_ text: String, size: CGFloat, tracking: CGFloat, color: Color) -> some View {
        Text(text)
            .font(EcilyDesign.Fonts.mono(size, weight: .black))
            .tracking(tracking)
            .foregroundColor(color)
    }

    private func money(_ v: Double) -> String {
        "$" + Int(v.rounded()).formatted(.number.grouping(.automatic))
    }
}
