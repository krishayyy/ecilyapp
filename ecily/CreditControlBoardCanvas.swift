//
//  CreditControlBoardCanvas.swift
//  ecily
//
//  Lesson cc_02 "Credit Score" — CONTROL BOARD. Three inputs (utilization,
//  payment history, account age) drive one big score gauge across three
//  stages: crack the 30% cliff, miss a payment, rebuild past 700.
//

import SwiftUI

struct CreditControlBoardCanvas: View {
    let context: BespokeCanvasContext

    // MARK: - Fixed model constants

    private static let limit: Double = 1000
    private static let monthLabels = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN"]
    private static let monthNames = ["January", "February", "March",
                                     "April", "May", "June"]

    /// The whole score model in one pure function: base 850, minus a
    /// utilization penalty (0 below 10%, linear to −110 at 100%), minus 95
    /// per missed payment (max 2), plus an account-age bonus (+0 at 0yr →
    /// +40 at 8yr). Clamped to FICO's 300–850 band.
    private static func creditScore(utilization: Double,
                                    missedMonths: Int,
                                    ageYears: Double) -> Double {
        let utilizationPenalty = utilization <= 0.10
            ? 0 : (utilization - 0.10) / 0.90 * 110
        let missedPenalty = Double(min(missedMonths, 2)) * 95
        let ageBonus = ageYears / 8 * 40
        return min(max(850 - utilizationPenalty - missedPenalty + ageBonus, 300), 850)
    }

    // MARK: - State

    @State private var balance: Double = 0          // $0–$1,000 on a $1,000 limit
    @State private var missed: Set<Int> = []        // missed month indices (max 2)
    @State private var ageYears: Double = 0         // 0–8 years
    @State private var stage = 0                    // active stage, 0-based
    @State private var landed = [false, false, false]
    @State private var trail: [Double] = [850]      // score history sparkline

    // MARK: - Derived model

    private var utilization: Double { balance / Self.limit }
    private var score: Double {
        Self.creditScore(utilization: utilization,
                         missedMonths: missed.count,
                         ageYears: ageYears)
    }
    private var scoreInt: Int { Int(score.rounded()) }
    private var scoreT: Double { (score - 300) / 550 }

    private var utilizationPenalty: Double {
        utilization <= 0.10 ? 0 : (utilization - 0.10) / 0.90 * 110
    }
    private var missedPenalty: Double { Double(min(missed.count, 2)) * 95 }
    private var ageBonus: Double { ageYears / 8 * 40 }

    private var scoreColor: Color {
        if scoreInt >= 740 { return EcilyDesign.Colors.success }
        if scoreInt >= 670 { return context.accent }
        if scoreInt >= 580 { return EcilyDesign.Colors.warning }
        return EcilyDesign.Colors.error
    }
    private var bandLabel: String {
        if scoreInt >= 740 { return "EXCELLENT" }
        if scoreInt >= 670 { return "GOOD" }
        if scoreInt >= 580 { return "FAIR" }
        return "POOR"
    }

    // MARK: - Copy

    private let instructions = [
        "Drag the balance up. Push utilization past 30% and watch the gauge slide.",
        "Tap a month chip to miss that payment. Just one.",
        "The miss stays. Cut utilization under 10% and grow the account age until the score is back at 700+."
    ]
    private let insights = [
        "Past 30% of your limit the score slides fast — even if you pay in full. Utilization is measured the day the statement closes.",
        "One missed payment outweighs months of perfect behavior — payment history is 35% of the score and it bruises for years.",
        "You can't erase a miss — you outgrow it. Low utilization plus time beats any \u{201C}credit repair\u{201D} trick."
    ]

    private var revealTransition: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 8))
    }
    private var advanceAnimation: Animation {
        context.reduceMotion ? .easeOut(duration: 0.25) : EcilyMotion.flow
    }

    // MARK: - Body

    var body: some View {
        ExploreCanvasChrome(accent: context.accent,
                            fg: context.fg,
                            isDark: context.isDark,
                            succeeded: landed[2]) {
            VStack(spacing: 18) {
                gauge
                factorBoard
                trailStrip

                if !landed[stage] {
                    Text(instructions[stage])
                        .font(EcilyDesign.Fonts.display(14, weight: .medium))
                        .foregroundColor(context.fg.opacity(0.7))
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .transition(revealTransition)
                        .id("instruction-\(stage)")
                }

                controls

                if let latest = landed.lastIndex(of: true) {
                    StageInsight(text: insights[latest], fg: context.fg)
                        .id("insight-\(latest)")
                }
            }
        }
    }

    // MARK: - Gauge

    private var gauge: some View {
        ZStack {
            gaugeArc(to: 0.75, color: context.fg.opacity(0.10))
            gaugeArc(to: 0.75 * scoreT, color: scoreColor)
                .animation(EcilyMotion.flow, value: scoreInt)

            // Needle tip riding the arc
            Circle()
                .fill(scoreColor)
                .frame(width: 13, height: 13)
                .overlay(Circle().strokeBorder(.white.opacity(0.85), lineWidth: 2))
                .shadow(color: scoreColor.opacity(0.4), radius: 5)
                .offset(y: -75)
                .rotationEffect(.degrees(270 * scoreT - 135))
                .animation(EcilyMotion.flow, value: scoreInt)

            VStack(spacing: 2) {
                Text("\(scoreInt)")
                    .font(.system(size: 40, weight: .bold, design: .monospaced))
                    .foregroundColor(scoreColor)
                    .contentTransition(.numericText())
                    .animation(EcilyMotion.flow, value: scoreInt)
                Text(bandLabel)
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .tracking(1.5)
                    .foregroundColor(scoreColor.opacity(0.85))
                    .animation(EcilyMotion.snap, value: bandLabel)
            }

            VStack {
                Spacer()
                HStack {
                    Text("300")
                    Spacer()
                    Text("850")
                }
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(context.fg.opacity(0.35))
                .frame(width: 138)
            }
        }
        .frame(width: 200, height: 162)
        .accessibilityElement()
        .accessibilityLabel("Credit score gauge")
        .accessibilityValue("\(scoreInt), \(bandLabel.lowercased())")
    }

    private func gaugeArc(to trim: Double, color: Color) -> some View {
        Circle()
            .trim(from: 0, to: trim)
            .stroke(color, style: .init(lineWidth: 11, lineCap: .round))
            .rotationEffect(.degrees(135))
            .frame(width: 150, height: 150)
    }

    // MARK: - Factor board (the model, itemized live)

    private var factorBoard: some View {
        HStack(spacing: 10) {
            factorTile("UTILIZATION", delta: -Int(utilizationPenalty.rounded()))
            factorTile("PAYMENTS", delta: -Int(missedPenalty.rounded()))
            factorTile("ACCOUNT AGE", delta: Int(ageBonus.rounded()))
        }
    }

    private func factorTile(_ label: String, delta: Int) -> some View {
        let color: Color = delta > 0 ? EcilyDesign.Colors.success
            : delta < 0 ? EcilyDesign.Colors.error
            : context.fg.opacity(0.35)
        return VStack(spacing: 3) {
            Text(delta > 0 ? "+\(delta)" : delta < 0 ? "\u{2212}\(abs(delta))" : "0")
                .font(.system(size: 16, weight: .bold, design: .monospaced))
                .foregroundColor(color)
                .contentTransition(.numericText())
                .animation(EcilyMotion.snap, value: delta)
            Text(label)
                .font(.system(size: 9, weight: .black, design: .monospaced))
                .tracking(1.2)
                .foregroundColor(context.fg.opacity(0.45))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(context.fg.opacity(context.isDark ? 0.05 : 0.04))
        )
        .accessibilityElement(children: .combine)
    }

    // MARK: - Score history sparkline

    private var trailStrip: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("SCORE HISTORY")
                .font(.system(size: 9, weight: .black, design: .monospaced))
                .tracking(1.2)
                .foregroundColor(context.fg.opacity(0.4))
            ScoreTrail(trail: trail, color: scoreColor)
                .frame(height: 36)
        }
        .accessibilityHidden(true)
    }

    // MARK: - Controls

    private var controls: some View {
        VStack(spacing: 16) {
            BoardSlider(
                label: "CARD BALANCE",
                valueText: "$\(Int(balance)) \u{00B7} \(Int((utilization * 100).rounded()))%",
                value: $balance,
                range: 0...Self.limit,
                accent: context.accent,
                fg: context.fg,
                enabled: stage != 1 && !landed[2],
                a11yLabel: "Card balance, of a one thousand dollar limit",
                markers: [(0.10, EcilyDesign.Colors.success.opacity(0.5)),
                          (0.30, EcilyDesign.Colors.warning.opacity(0.6))],
                onMoved: registerChange
            )

            if stage >= 1 {
                monthRow
                    .transition(revealTransition)
            }

            if stage >= 2 {
                BoardSlider(
                    label: "ACCOUNT AGE",
                    valueText: String(format: "%.1f YR", ageYears),
                    value: $ageYears,
                    range: 0...8,
                    accent: context.accent,
                    fg: context.fg,
                    enabled: !landed[2],
                    a11yLabel: "Account age in years",
                    markers: [(0.75, EcilyDesign.Colors.success.opacity(0.5))],
                    onMoved: registerChange
                )
                .transition(revealTransition)
            }
        }
    }

    private var monthRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("LAST 6 STATEMENTS")
                .font(.system(size: 9, weight: .black, design: .monospaced))
                .tracking(1.2)
                .foregroundColor(context.fg.opacity(0.4))
            HStack(spacing: 8) {
                ForEach(0..<6, id: \.self) { i in
                    monthChip(i)
                }
            }
        }
    }

    private func monthChip(_ i: Int) -> some View {
        let isMissed = missed.contains(i)
        let tint = isMissed ? EcilyDesign.Colors.error : EcilyDesign.Colors.success
        return VStack(spacing: 5) {
            Text(Self.monthLabels[i])
                .font(.system(size: 9, weight: .black, design: .monospaced))
                .tracking(1.2)
                .foregroundColor(isMissed ? tint : context.fg.opacity(0.45))
            Image(systemName: isMissed ? "xmark" : "checkmark")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(isMissed ? tint : tint.opacity(0.75))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(tint.opacity(isMissed ? 0.14 : 0.07))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(tint.opacity(isMissed ? 0.55 : 0.25), lineWidth: 1)
                )
        )
        .contentShape(Rectangle())
        .onTapGesture { missMonth(i) }
        .animation(EcilyMotion.snap, value: isMissed)
        .accessibilityElement()
        .accessibilityLabel("\(Self.monthNames[i]) payment")
        .accessibilityValue(isMissed ? "missed" : "paid on time")
        .accessibilityHint(isMissed ? "A miss cannot be undone"
                           : "Double tap to miss this payment")
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - Interaction plumbing

    private func missMonth(_ i: Int) {
        guard stage >= 1, !landed[2], !missed.contains(i), missed.count < 2 else {
            return
        }
        withAnimation(EcilyMotion.snap) { _ = missed.insert(i) }
        Haptics.error()
        registerChange()
    }

    /// Any input moved: record the score on the trail, then test the active goal.
    private func registerChange() {
        if Int(trail.last?.rounded() ?? 0) != scoreInt {
            trail.append(score)
            if trail.count > 60 { trail.removeFirst(trail.count - 60) }
        }
        evaluate()
    }

    private func evaluate() {
        switch stage {
        case 0 where utilization > 0.30:
            land(0)
        case 1 where !missed.isEmpty:
            land(1)
        case 2 where utilization < 0.10 && scoreInt >= 700:
            land(2)
        default:
            break
        }
    }

    /// One-shot per stage: success haptic, insight reveal, upstream callback,
    /// then the next controls slide in. Final stage fires onAllComplete ONLY.
    private func land(_ i: Int) {
        guard stage == i, !landed[i] else { return }
        Haptics.success()
        withAnimation(advanceAnimation) { landed[i] = true }
        if i == 2 {
            context.onAllComplete()
        } else {
            context.onStageComplete(i)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                withAnimation(advanceAnimation) { stage = i + 1 }
            }
        }
    }
}

// MARK: - Board Slider

/// A control-board slider: allcaps label, mono readout, guide markers on the
/// track (the 10% / 30% utilization lines), detent ticks while scrubbing.
private struct BoardSlider: View {
    let label: String
    let valueText: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let accent: Color
    let fg: Color
    let enabled: Bool
    let a11yLabel: String
    var markers: [(t: Double, color: Color)] = []
    let onMoved: () -> Void

    @State private var lastDetent = -1

    private var t: Double {
        (value - range.lowerBound) / (range.upperBound - range.lowerBound)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label)
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .tracking(1.5)
                    .foregroundColor(fg.opacity(0.5))
                Spacer()
                Text(valueText)
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(accent)
                    .contentTransition(.numericText())
            }
            GeometryReader { geo in
                let w = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(fg.opacity(0.08))
                        .frame(height: 10).frame(maxHeight: .infinity)
                    Capsule().fill(accent)
                        .frame(width: max(w * t, 12), height: 10)
                        .frame(maxHeight: .infinity)
                    ForEach(0..<markers.count, id: \.self) { m in
                        Capsule()
                            .fill(markers[m].color)
                            .frame(width: 2, height: 16)
                            .position(x: w * markers[m].t, y: geo.size.height / 2)
                    }
                    Circle()
                        .fill(.white)
                        .frame(width: 24, height: 24)
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 1)
                        .position(x: max(w * t, 12), y: geo.size.height / 2)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            guard enabled else { return }
                            let nt = min(max(drag.location.x / w, 0), 1)
                            value = range.lowerBound +
                                nt * (range.upperBound - range.lowerBound)
                            tick(at: nt)
                            onMoved()
                        }
                )
            }
            .frame(height: 28)
        }
        .opacity(enabled ? 1 : 0.45)
        .animation(EcilyMotion.snap, value: enabled)
        .accessibilityElement()
        .accessibilityLabel(a11yLabel)
        .accessibilityValue(valueText)
        .accessibilityAdjustableAction { direction in
            guard enabled else { return }
            let step = (range.upperBound - range.lowerBound) / 10
            value = min(max(value + (direction == .increment ? step : -step),
                            range.lowerBound), range.upperBound)
            onMoved()
        }
    }

    private func tick(at t: Double) {
        let detent = Int(t * 10)
        if detent != lastDetent {
            lastDetent = detent
            Haptics.tick()
        }
    }
}

// MARK: - Score Trail

/// A small sparkline of the score over every move — the −95 miss reads as a
/// cliff, the rebuild as a slow climb. Area pooled with CurveAreaFill.
private struct ScoreTrail: View {
    let trail: [Double]
    let color: Color

    var body: some View {
        GeometryReader { geo in
            let pts = points(in: geo.size)
            ZStack(alignment: .topLeading) {
                CurveAreaFill(points: pts, height: geo.size.height, color: color)
                Path { path in
                    guard let first = pts.first else { return }
                    path.move(to: first)
                    for pt in pts.dropFirst() { path.addLine(to: pt) }
                }
                .stroke(color.opacity(0.85),
                        style: .init(lineWidth: 2, lineCap: .round,
                                     lineJoin: .round))
            }
        }
    }

    private func points(in size: CGSize) -> [CGPoint] {
        let values = trail.count > 1 ? trail : trail + trail
        return values.enumerated().map { i, s in
            CGPoint(
                x: size.width * CGFloat(i) / CGFloat(values.count - 1),
                y: 3 + (size.height - 6) * (1 - CGFloat((s - 300) / 550))
            )
        }
    }
}
