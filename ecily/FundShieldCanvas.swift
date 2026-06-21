//
//  FundShieldCanvas.swift
//  ecily
//
//  Lesson bc_04 "Emergency Fund", STRESS TEST.
//  Stage 1, TAKE THE HITS: run three scripted shocks against any fund size.
//  Stage 2, FIND THE FLOOR: find the minimum fund ($570–$650) that survives.
//  Stage 3, BUILD IT: pick a weekly rate that crosses $600 within 9 months.
//

import SwiftUI

struct FundShieldCanvas: View {
    let context: BespokeCanvasContext

    // MARK: Stage state
    @State private var stage = 0
    @State private var stage1Fired = false
    @State private var stage2Fired = false
    @State private var allFired = false
    @State private var insight: String? = nil

    // MARK: Shock run state (stages 1 & 2)
    @State private var fundSize: Double = 200          // slider, $0–$1,500
    @State private var fund: Double = 200              // live balance during a run
    @State private var debt: Double = 0
    @State private var shockIndex = -1                 // last shock that landed
    @State private var isRunning = false
    @State private var runFeedback: String? = nil
    @State private var lastDetent = 0                  // shared, sliders never coexist
    @State private var runTask: Task<Void, Never>? = nil   // shock loop, cancelled on disappear

    // MARK: Build state (stage 3)
    @State private var weeklyRate: Double = 5          // slider, $5–$50

    // MARK: Scripted shocks (fixed, never random)
    private struct Shock: Identifiable {
        let id: Int; let icon: String; let label: String; let amount: Double
    }
    private let shocks: [Shock] = [
        Shock(id: 0, icon: "iphone.slash",    label: "CRACKED PHONE", amount: 150),
        Shock(id: 1, icon: "cross.case.fill", label: "ER COPAY",      amount: 300),
        Shock(id: 2, icon: "book.closed.fill", label: "CHARGER + TEXTBOOK", amount: 120)
    ]
    private let floorTarget: Double = 600

    // MARK: Derived (stage 3)
    /// Months until the $600 floor is crossed at the current weekly rate.
    private var monthsToFloor: Double? {
        guard weeklyRate > 0 else { return nil }
        let weeks = (floorTarget / weeklyRate).rounded(.up)
        let months = weeks * 12 / 52
        return months <= 12 ? months : nil
    }
    private var hitsGoalRate: Bool {
        if let m = monthsToFloor { return m <= 9 }
        return false
    }

    private var stageTransition: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 8))
    }

    // MARK: Body

    var body: some View {
        ExploreCanvasChrome(accent: context.accent, fg: context.fg,
                            isDark: context.isDark, succeeded: allFired) {
            VStack(alignment: .leading, spacing: 18) {
                if stage < 2 {
                    shockStage.transition(stageTransition)
                } else {
                    buildStage.transition(stageTransition)
                }

                if let insight {
                    StageInsight(text: insight, fg: context.fg)
                }
            }
            .animation(EcilyMotion.flow, value: stage)
            .animation(EcilyMotion.flow, value: insight)
        }
        .onDisappear {
            runTask?.cancel()
            runTask = nil
        }
    }

    // MARK: - Stages 1 & 2, the stress test

    private var shockStage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(stage == 0
                 ? "Set a fund, then run one bad semester against it."
                 : "Find the smallest fund that survives all three shocks.")
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(context.fg.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)
                .id("instruction-\(stage)")
                .transition(stageTransition)

            fundTank
            shockChips
            fundSlider
            runButton

            if let runFeedback {
                Text(runFeedback)
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.warning)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(stageTransition)
            }
        }
    }

    /// The fund vessel, drains live as shocks land; debt slams in beneath.
    private var fundTank: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("FUND")
                        .font(EcilyDesign.Fonts.mono(9, weight: .black))
                        .tracking(1.5)
                        .foregroundColor(context.fg.opacity(0.45))
                    Text("$\(Int(fund))")
                        .font(EcilyDesign.Fonts.mono(34, weight: .bold))
                        .foregroundColor(fund > 0 ? context.accent : EcilyDesign.Colors.error)
                        .contentTransition(.numericText())
                }
                Spacer()
                if debt > 0 {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("-$\(Int(debt))")
                            .font(EcilyDesign.Fonts.mono(26, weight: .bold))
                            .foregroundColor(EcilyDesign.Colors.error)
                            .contentTransition(.numericText())
                        Text("DEBT \u{2022} 24% APR")
                            .font(EcilyDesign.Fonts.mono(9, weight: .black))
                            .tracking(1.2)
                            .foregroundColor(EcilyDesign.Colors.error.opacity(0.7))
                    }
                    .transition(context.reduceMotion
                                ? .opacity
                                : .scale(scale: 1.06).combined(with: .opacity))
                }
            }
            .animation(context.reduceMotion ? EcilyMotion.reveal : EcilyMotion.slam,
                       value: debt > 0)

            GeometryReader { geo in
                let fraction = fundSize > 0 ? max(fund / fundSize, 0) : 0
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(context.fg.opacity(0.08))
                    RoundedRectangle(cornerRadius: 14)
                        .fill(LinearGradient(colors: [context.accent, context.accent.opacity(0.55)],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(geo.size.width * fraction, fraction > 0 ? 12 : 0))
                        .shadow(color: context.accent.opacity(0.35), radius: 8, y: 2)
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(context.fg.opacity(0.10), lineWidth: 1)
                }
            }
            .frame(height: 44)
            .accessibilityElement()
            .accessibilityLabel("Emergency fund balance")
            .accessibilityValue(debt > 0 ? "Empty, \(Int(debt)) dollars in debt"
                                         : "\(Int(fund)) dollars remaining")
        }
    }

    /// The three scripted hits, dim while pending, flare as each lands.
    private var shockChips: some View {
        HStack(spacing: 8) {
            ForEach(shocks) { shock in
                let hit = shockIndex >= shock.id
                VStack(spacing: 4) {
                    Image(systemName: shock.icon)
                        .font(EcilyDesign.Fonts.sans(14, weight: .semibold))
                        .foregroundStyle(hit ? EcilyDesign.Colors.error : context.fg.opacity(0.5))
                    Text("-$\(Int(shock.amount))")
                        .font(EcilyDesign.Fonts.mono(13, weight: .bold))
                        .foregroundColor(hit ? EcilyDesign.Colors.error : context.fg.opacity(0.6))
                        .contentTransition(.numericText())
                    Text(shock.label)
                        .font(EcilyDesign.Fonts.mono(9, weight: .black))
                        .tracking(1.2)
                        .foregroundColor(context.fg.opacity(0.4))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(hit ? EcilyDesign.Colors.error.opacity(0.10) : context.fg.opacity(0.04))
                        .overlay(RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(hit ? EcilyDesign.Colors.error.opacity(0.4)
                                              : context.fg.opacity(0.08), lineWidth: 1))
                )
                .opacity(hit || !isRunning ? 1 : 0.45)
                .scaleEffect(hit ? 1.0 : 0.97)
                .animation(EcilyMotion.snap, value: hit)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(shock.label), minus \(Int(shock.amount)) dollars\(hit ? ", landed" : "")")
            }
        }
    }

    private var fundSlider: some View {
        sliderRow(
            label: "STARTING FUND",
            valueText: "$\(Int(fundSize))",
            t: fundSize / 1500,
            disabled: isRunning,
            a11yLabel: "Starting fund size",
            a11yValue: "\(Int(fundSize)) dollars",
            onDrag: { t in
                let snapped = (t * 1500 / 10).rounded() * 10
                guard snapped != fundSize else { return }
                fundSize = snapped
                resetRunDisplay()
                tickIfNeeded(t: t)
            },
            onStep: { dir in
                fundSize = min(max(fundSize + (dir == .increment ? 50 : -50), 0), 1500)
                resetRunDisplay()
            }
        )
    }

    private var runButton: some View {
        Button(action: runShocks) {
            Text(isRunning ? "RUNNING\u{2026}" : "RUN IT")
                .font(EcilyDesign.Fonts.mono(13, weight: .black))
                .tracking(2)
                .foregroundColor(EcilyDesign.Colors.void)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .fill(context.accent.opacity(isRunning ? 0.5 : 1))
                        .shadow(color: context.accent.opacity(isRunning ? 0 : 0.45),
                                radius: 14, y: 5)
                )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(isRunning)
        .animation(EcilyMotion.tap, value: isRunning)
    }

    // MARK: - Stage 3, build it

    private var buildStage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Pick a weekly amount that crosses the $600 floor inside 9 months.")
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(context.fg.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 10) {
                ValuePill(label: "PER WEEK", value: "$\(Int(weeklyRate))",
                          color: context.accent, fg: context.fg)
                ValuePill(label: "FLOOR HIT",
                          value: monthsToFloor.map { String(format: "%.1f MO", $0) } ?? "\u{2014}",
                          color: hitsGoalRate ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning,
                          fg: context.fg)
                Spacer()
            }

            growthChart

            sliderRow(
                label: "WEEKLY SAVING",
                valueText: "$\(Int(weeklyRate))/WK",
                t: (weeklyRate - 5) / 45,
                disabled: false,
                a11yLabel: "Weekly saving rate",
                a11yValue: "\(Int(weeklyRate)) dollars per week",
                onDrag: { t in
                    weeklyRate = (5 + t * 45).rounded()
                    tickIfNeeded(t: t)
                },
                onDragEnd: { evaluateBuild() },
                onStep: { dir in
                    weeklyRate = min(max(weeklyRate + (dir == .increment ? 1 : -1), 5), 50)
                    evaluateBuild()
                }
            )
        }
    }

    /// Twelve month-end bars growing toward the floor, gradient-filled with a
    /// soft area fill traced under the bar tops.
    private var growthChart: some View {
        let chartH: CGFloat = 110
        let scaleMax: Double = 900                       // $50/wk year-end ≈ $2,600 clips; show floor zone
        let monthly = weeklyRate * 52 / 12
        return GeometryReader { geo in
            let w = geo.size.width
            let slot = w / 12
            let tops: [CGPoint] = (1...12).map { m in
                let balance = min(monthly * Double(m), scaleMax)
                return CGPoint(x: slot * (CGFloat(m) - 0.5),
                               y: chartH * (1 - balance / scaleMax))
            }
            ZStack(alignment: .bottomLeading) {
                CurveAreaFill(points: tops, height: chartH, color: context.accent)
                    .opacity(0.5)

                HStack(alignment: .bottom, spacing: slot * 0.28) {
                    ForEach(1...12, id: \.self) { m in
                        let balance = monthly * Double(m)
                        let crossed = balance >= floorTarget
                        let barColor = crossed ? EcilyDesign.Colors.success : context.accent
                        RoundedRectangle(cornerRadius: 3)
                            .fill(LinearGradient(colors: [barColor, barColor.opacity(0.45)],
                                                 startPoint: .top, endPoint: .bottom))
                            .frame(height: max(chartH * min(balance / scaleMax, 1), 4))
                            .frame(maxWidth: .infinity)
                    }
                }

                // The $600 floor, dashed, labeled
                let floorY = chartH * (1 - floorTarget / scaleMax)
                Path { p in
                    p.move(to: CGPoint(x: 0, y: floorY))
                    p.addLine(to: CGPoint(x: w, y: floorY))
                }
                .stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                .foregroundStyle(context.fg.opacity(0.35))
                Text("FLOOR $600")
                    .font(EcilyDesign.Fonts.mono(9, weight: .black))
                    .tracking(1.2)
                    .foregroundColor(context.fg.opacity(0.45))
                    .offset(x: 2, y: floorY - chartH - 13)
            }
            .animation(EcilyMotion.snap, value: weeklyRate)
        }
        .frame(height: 110)
        .accessibilityElement()
        .accessibilityLabel("Twelve month savings growth")
        .accessibilityValue(monthsToFloor.map { "Floor reached in \(String(format: "%.1f", $0)) months" }
                            ?? "Floor not reached within twelve months")
    }

    // MARK: - Shared slider

    private func sliderRow(
        label: String,
        valueText: String,
        t: Double,
        disabled: Bool,
        a11yLabel: String,
        a11yValue: String,
        onDrag: @escaping (Double) -> Void,
        onDragEnd: (() -> Void)? = nil,
        onStep: @escaping (AccessibilityAdjustmentDirection) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label)
                    .font(EcilyDesign.Fonts.mono(10, weight: .black))
                    .tracking(1.5)
                    .foregroundColor(context.fg.opacity(0.5))
                Spacer()
                Text(valueText)
                    .font(EcilyDesign.Fonts.mono(14, weight: .bold))
                    .foregroundColor(context.accent)
                    .contentTransition(.numericText())
            }
            GeometryReader { geo in
                let clampedT = min(max(t, 0), 1)
                ZStack(alignment: .leading) {
                    Capsule().fill(context.fg.opacity(0.08))
                    Capsule().fill(context.accent)
                        .frame(width: max(geo.size.width * clampedT, 12))
                    Circle()
                        .fill(.white)
                        .frame(width: 24, height: 24)
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 1)
                        .position(x: max(geo.size.width * clampedT, 12),
                                  y: geo.size.height / 2)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            guard !disabled else { return }
                            onDrag(min(max(drag.location.x / geo.size.width, 0), 1))
                        }
                        .onEnded { _ in
                            guard !disabled else { return }
                            onDragEnd?()
                        }
                )
            }
            .frame(height: 28)
            .opacity(disabled ? 0.5 : 1)
            .animation(EcilyMotion.tap, value: disabled)
            .accessibilityElement()
            .accessibilityLabel(a11yLabel)
            .accessibilityValue(a11yValue)
            .accessibilityAdjustableAction { direction in
                guard !disabled else { return }
                onStep(direction)
            }
        }
    }

    private func tickIfNeeded(t: Double) {
        let detent = Int(t * 10)
        guard detent != lastDetent else { return }
        lastDetent = detent
        Haptics.tick()
    }

    // MARK: - Run engine

    private func resetRunDisplay() {
        fund = fundSize
        debt = 0
        shockIndex = -1
        runFeedback = nil
    }

    private func runShocks() {
        guard !isRunning else { return }
        isRunning = true
        withAnimation(EcilyMotion.snap) { resetRunDisplay() }
        let shockGapNs: UInt64 = context.reduceMotion ? 600_000_000 : 950_000_000
        runTask?.cancel()
        runTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 400_000_000)
            guard !Task.isCancelled else { return }
            for shock in shocks {
                Haptics.medium()
                let drained = min(fund, shock.amount)
                let overflow = shock.amount - drained
                let firstDebt = debt == 0 && overflow > 0
                withAnimation(EcilyMotion.fill) {
                    shockIndex = shock.id
                    fund -= drained
                }
                if overflow > 0 {
                    withAnimation(context.reduceMotion ? EcilyMotion.reveal : EcilyMotion.slam) {
                        debt += overflow
                    }
                    if firstDebt { Haptics.error() }
                }
                try? await Task.sleep(nanoseconds: shockGapNs)
                guard !Task.isCancelled else { return }
            }
            isRunning = false
            evaluateRun()
        }
    }

    private func evaluateRun() {
        if stage == 0 {
            guard !stage1Fired else { return }
            stage1Fired = true
            Haptics.success()
            context.onStageComplete(0)
            let line = debt > 0
                ? "At $\(Int(fundSize)) saved, one bad month put you $\(Int(debt)) in debt, and debt charges rent. The shocks weren't rare. That was just a semester."
                : "At $\(Int(fundSize)) you survived, but most people start near $200, and that ends $370 in the hole. The shocks weren't rare. That was just a semester."
            withAnimation(EcilyMotion.flow) {
                insight = line
                stage = 1
            }
        } else if stage == 1 {
            guard !stage2Fired else { return }
            if (570...650).contains(fundSize) && debt == 0 {
                stage2Fired = true
                Haptics.success()
                context.onStageComplete(1)
                withAnimation(EcilyMotion.flow) {
                    insight = "Your floor is real: about $600 covers a genuinely bad month. Not a million, a number you can actually hit."
                    stage = 2
                }
            } else {
                withAnimation(EcilyMotion.flow) {
                    if debt > 0 {
                        runFeedback = "Went $\(Int(debt)) into debt, raise the floor and run it again."
                    } else {
                        runFeedback = "Survived with $\(Int(fund)) left over, could a smaller fund still make it?"
                    }
                }
            }
        }
    }

    // MARK: - Build evaluation (final stage)

    private func evaluateBuild() {
        guard !allFired, hitsGoalRate else { return }
        allFired = true
        Haptics.success()
        context.onAllComplete()
        withAnimation(EcilyMotion.flow) {
            insight = "Fifteen bucks a week is one skipped takeout order. In nine months you're un-bankruptable by a bad day. That's the whole trick."
        }
    }
}
