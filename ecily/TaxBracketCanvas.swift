//
//  TaxBracketCanvas.swift
//  ecily
//
//  tt_01 "What Are Taxes?" — STACK THE SLICES.
//  Stage 1: stack $10,000 blocks of income into marginal bracket slices and
//  physically discover that only the dollars ABOVE a threshold get the higher
//  rate — the most expensive tax myth, killed by hand. Stage 2: predict the
//  take-home on a raise that crosses a bracket line, then drag to verify a
//  raise can never shrink a paycheck. Brackets come from FinancialFacts
//  (2026 figures) and every tax number is computed live, slice by slice.
//

import SwiftUI

// MARK: - Shake Effect

private struct TaxShakeEffect: GeometryEffect {
    var animatableData: CGFloat
    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 7 * sin(animatableData * .pi * 6), y: 0))
    }
}

// MARK: - Tax Bracket Canvas

struct TaxBracketCanvas: View {
    let context: BespokeCanvasContext

    // MARK: Bracket model — 2026 single-filer figures (taxable income).

    private struct Bracket { let top: Double; let rate: Double }
    private static let brackets: [Bracket] = [
        Bracket(top: FinancialFacts.bracket10Top, rate: 0.10),
        Bracket(top: FinancialFacts.bracket12Top, rate: 0.12),
        Bracket(top: FinancialFacts.bracket22Top, rate: 0.22)
    ]

    private let totalIncome: Double = 60_000
    private let blockSize: Double = 10_000

    // MARK: State

    @State private var stage = 0
    @State private var stage1Landed = false
    @State private var stage2Landed = false

    // Stage 1 — stack blocks
    @State private var stacked: Double = 0
    @State private var blockStamp: String? = nil

    // Stage 2 — predict, then verify
    @State private var predictionPicked: Int? = nil
    @State private var predictShake: CGFloat = 0
    @State private var predictHint: String? = nil
    @State private var raiseIncome: Double = 50_000
    @State private var raiseDetent = -1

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
                    .id("tb-instruction-\(stage)-\(predictionPicked != nil)")
                    .transition(stageTransition)

                switch stage {
                case 0: stageOne.transition(stageTransition)
                default: stageTwo.transition(stageTransition)
                }

                if let insight = latestInsight {
                    StageInsight(text: insight, fg: fg)
                        .id("tb-insight-\(insightIndex)")
                }

                Text("Taxable income, single filer, 2026 figures — bracket lines shift each year.")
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
            capLabel("STACK THE SLICES", size: 10, tracking: 1.8, color: accent)
            Spacer()
            capLabel(stage == 0 ? "$60,000 · SINGLE" : "THE RAISE TEST",
                     size: 10, tracking: 1.2, color: fg.opacity(0.4))
        }
    }

    private var instruction: String {
        if stage == 0 {
            return "Most people think reaching the 22% bracket means paying 22% on everything — that would be $13,200. Stack all six $10,000 blocks and find the real bill."
        }
        return predictionPicked == nil
            ? "You earn $50,000 and a $2,000 raise pushes you over the $50,400 line into the 22% bracket. How much MORE take-home do you get?"
            : "Now prove it. Drag your income up to $52,000 and watch the take-home line."
    }

    private var insightIndex: Int {
        if stage2Landed { return 2 }
        if stage1Landed { return 1 }
        return 0
    }

    private var latestInsight: String? {
        switch insightIndex {
        case 2:
            "Take-home went UP by $1,600 — only the $1,600 above the bracket line got taxed at 22%, and the $400 below it at 12%. A raise can never shrink your paycheck. That argument is now yours to win."
        case 1:
            "The whole $60,000 never touched 22% — only the last \(money(totalIncome - Self.brackets[1].top)) did. Total bill \(money(tax(on: totalIncome))): an effective \(effectiveRateString(totalIncome)), not 22%. \u{201C}In the 22% bracket\u{201D} never means \u{201C}pays 22%.\u{201D}"
        default: nil
        }
    }

    // MARK: - Stage 1 · Stack the Blocks

    private var stageOne: some View {
        VStack(alignment: .leading, spacing: 14) {
            incomeBar
            if let stamp = blockStamp {
                Text(stamp)
                    .font(EcilyDesign.Fonts.mono(12, weight: .bold))
                    .foregroundColor(accent)
                    .contentTransition(.numericText())
                    .transition(.opacity)
                    .accessibilityElement(children: .combine)
            }
            HStack(spacing: 10) {
                ValuePill(label: "TOTAL TAX", value: money(tax(on: stacked)),
                          color: stage1Landed ? EcilyDesign.Colors.success : accent,
                          fg: fg, isActive: stage1Landed)
                ValuePill(label: "EFFECTIVE RATE",
                          value: stacked > 0 ? effectiveRateString(stacked) : "0%",
                          color: fg.opacity(0.75), fg: fg)
                Spacer()
            }
            stackButton
        }
    }

    private var stackButton: some View {
        Button(action: stackNextBlock) {
            HStack(spacing: 8) {
                Image(systemName: "square.stack.3d.up.fill")
                    .font(EcilyDesign.Fonts.sans(14, weight: .semibold))
                Text(stacked < totalIncome
                     ? "STACK THE NEXT $10,000  ·  \(Int(stacked / blockSize) + 1) OF 6"
                     : "ALL STACKED")
                    .font(EcilyDesign.Fonts.mono(12, weight: .black))
                    .tracking(1.2)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(stacked < totalIncome ? accent : EcilyDesign.Colors.success)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(stacked >= totalIncome)
        .accessibilityLabel("Stack the next ten thousand dollars of income")
        .accessibilityValue("\(money(stacked)) of \(money(totalIncome)) stacked")
    }

    private var incomeBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                let w = geo.size.width
                let b1 = Self.brackets[0].top / totalIncome   // 10% line
                let b2 = Self.brackets[1].top / totalIncome   // 22% line
                let f = stacked / totalIncome

                ZStack(alignment: .leading) {
                    // Empty bracket bins behind, faint slice colors.
                    HStack(spacing: 0) {
                        Rectangle().fill(sliceColor(0).opacity(0.12)).frame(width: w * b1)
                        Rectangle().fill(sliceColor(1).opacity(0.12)).frame(width: w * (b2 - b1))
                        Rectangle().fill(sliceColor(2).opacity(0.12))
                    }
                    // The stacked income pours in, colored by the slice it lands in.
                    HStack(spacing: 0) {
                        Rectangle().fill(sliceColor(0)).frame(width: w * min(f, b1))
                        Rectangle().fill(sliceColor(1)).frame(width: w * max(min(f, b2) - b1, 0))
                        Rectangle().fill(sliceColor(2)).frame(width: w * max(f - b2, 0))
                    }
                    .animation(context.reduceMotion ? nil : EcilyMotion.fill, value: stacked)
                    bracketTick(x: w * b1, h: geo.size.height)
                    bracketTick(x: w * b2, h: geo.size.height)
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .frame(height: 52)
            .accessibilityElement()
            .accessibilityLabel("Income bar with bracket lines at \(money(Self.brackets[0].top)) and \(money(Self.brackets[1].top))")
            .accessibilityValue("\(money(stacked)) stacked, tax so far \(money(tax(on: stacked)))")

            HStack {
                capLabel("10% SLICE", size: 9, tracking: 1.0, color: sliceColor(0))
                Spacer()
                capLabel("12% ABOVE \(shortMoney(Self.brackets[0].top))", size: 9, tracking: 1.0, color: sliceColor(1))
                Spacer()
                capLabel("22% ABOVE \(shortMoney(Self.brackets[1].top))", size: 9, tracking: 1.0, color: sliceColor(2))
            }
        }
    }

    private func stackNextBlock() {
        guard stacked < totalIncome, !stage1Landed else { return }
        let lo = stacked
        let hi = min(stacked + blockSize, totalIncome)
        let blockTax = tax(on: hi) - tax(on: lo)
        Haptics.tick()
        withAnimation(EcilyMotion.snap) {
            stacked = hi
            blockStamp = "+\(money(blockTax)) tax  ·  \(sliceBreakdown(lo: lo, hi: hi))"
        }
        if stacked >= totalIncome { completeStageOne() }
    }

    private func completeStageOne() {
        guard !stage1Landed else { return }
        withAnimation(EcilyMotion.snap) { stage1Landed = true }
        Haptics.success()
        context.onStageComplete(0)
        choreo.run(after: 1.3) {
            withAnimation(context.reduceMotion ? .easeOut(duration: 0.25) : EcilyMotion.flow) {
                stage = 1
            }
        }
    }

    /// "  $2,400 at 10% · $7,600 at 12%" — how one block split across slices.
    private func sliceBreakdown(lo: Double, hi: Double) -> String {
        var parts: [String] = []
        var floorVal = 0.0
        for bracket in Self.brackets {
            let sliceLo = max(lo, floorVal)
            let sliceHi = min(hi, bracket.top)
            if sliceHi > sliceLo {
                parts.append("\(money(sliceHi - sliceLo)) at \(Int(bracket.rate * 100))%")
            }
            floorVal = bracket.top
        }
        return parts.joined(separator: " · ")
    }

    // MARK: - Stage 2 · The Raise Test

    private static let predictions = ["$0 — the bracket eats it", "+$1,600", "+$2,000"]
    private let correctPrediction = 1

    private var stageTwo: some View {
        VStack(alignment: .leading, spacing: 14) {
            if predictionPicked == nil {
                predictionPills
                if let hint = predictHint {
                    Text(hint)
                        .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                        .foregroundColor(EcilyDesign.Colors.error)
                        .fixedSize(horizontal: false, vertical: true)
                        .transition(.opacity)
                }
            } else {
                raiseVerifier
            }
        }
    }

    private var predictionPills: some View {
        VStack(spacing: 10) {
            ForEach(Self.predictions.indices, id: \.self) { i in
                Button {
                    handlePrediction(i)
                } label: {
                    Text(Self.predictions[i])
                        .font(EcilyDesign.Fonts.mono(14, weight: .bold))
                        .foregroundColor(fg)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(accent.opacity(0.10))
                                .overlay(RoundedRectangle(cornerRadius: 14)
                                    .strokeBorder(accent.opacity(0.35), lineWidth: 1))
                        )
                }
                .buttonStyle(PressableButtonStyle())
                .accessibilityLabel("Prediction: \(Self.predictions[i])")
            }
        }
        .modifier(TaxShakeEffect(animatableData: predictShake))
    }

    private func handlePrediction(_ i: Int) {
        if i == correctPrediction {
            Haptics.success()
            withAnimation(EcilyMotion.snap) { predictionPicked = i; predictHint = nil }
        } else {
            Haptics.error()
            if !context.reduceMotion {
                withAnimation(.easeOut(duration: 0.45)) { predictShake += 1 }
            }
            withAnimation(EcilyMotion.snap) {
                predictHint = i == 0
                    ? "That is the myth talking. Only dollars ABOVE $50,400 get the new rate — your old income does not get re-taxed."
                    : "Close — the raise IS yours, but the new dollars do get taxed. $400 of it at 12%, $1,600 at 22%."
            }
        }
    }

    private var raiseVerifier: some View {
        let baseNet = 50_000 - tax(on: 50_000)
        let net = raiseIncome - tax(on: raiseIncome)
        let extra = net - baseNet
        let landedColor = stage2Landed ? EcilyDesign.Colors.success : accent

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ValuePill(label: "TAXABLE INCOME", value: money(raiseIncome), color: accent, fg: fg)
                ValuePill(label: "EXTRA TAKE-HOME", value: "+" + money(extra),
                          color: landedColor, fg: fg, isActive: stage2Landed)
                Spacer()
            }

            GeometryReader { geo in
                let t = (raiseIncome - 50_000) / 2_000
                let crossT = (Self.brackets[1].top - 50_000) / 2_000   // the $50,400 line
                ZStack(alignment: .leading) {
                    Capsule().fill(fg.opacity(0.08))
                    Capsule().fill(landedColor).frame(width: max(geo.size.width * t, 12))
                    Rectangle().fill(EcilyDesign.Colors.warning.opacity(0.7))
                        .frame(width: 2, height: 22)
                        .position(x: geo.size.width * crossT, y: geo.size.height / 2)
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
                        raiseIncome = 50_000 + dt * 2_000
                        tick(detent: Int(dt * 10), last: &raiseDetent)
                        checkStageTwo()
                    }
                )
            }
            .frame(height: 28)
            .accessibilityElement()
            .accessibilityLabel("Income slider, fifty thousand to fifty-two thousand dollars")
            .accessibilityValue("\(money(raiseIncome)), extra take-home \(money(extra))")
            .accessibilityAdjustableAction { direction in
                guard !stage2Landed else { return }
                raiseIncome = min(max(raiseIncome + (direction == .increment ? 200 : -200), 50_000), 52_000)
                checkStageTwo()
            }

            HStack {
                Text("$50,000")
                Spacer()
                capLabel("22% LINE · $50,400", size: 9, tracking: 1.0,
                         color: EcilyDesign.Colors.warning)
                Spacer()
                Text("$52,000")
            }
            .font(EcilyDesign.Fonts.mono(10, weight: .semibold))
            .foregroundColor(fg.opacity(0.35))
        }
    }

    private func checkStageTwo() {
        guard !stage2Landed, raiseIncome >= 51_990 else { return }
        withAnimation(EcilyMotion.snap) { stage2Landed = true; raiseIncome = 52_000 }
        Haptics.success()
        context.onAllComplete()
    }

    // MARK: - Math

    /// Marginal tax, slice by slice — the whole lesson in one function.
    private func tax(on income: Double) -> Double {
        var owed = 0.0
        var floorVal = 0.0
        for bracket in Self.brackets {
            let slice = min(income, bracket.top) - floorVal
            if slice > 0 { owed += slice * bracket.rate }
            floorVal = bracket.top
            if income <= bracket.top { break }
        }
        return owed
    }

    private func effectiveRateString(_ income: Double) -> String {
        guard income > 0 else { return "0%" }
        return String(format: "%.1f%%", tax(on: income) / income * 100)
    }

    // MARK: - Shared Drawing

    private func sliceColor(_ index: Int) -> Color {
        switch index {
        case 0: EcilyDesign.Colors.success
        case 1: accent
        default: EcilyDesign.Colors.warning
        }
    }

    private func bracketTick(x: CGFloat, h: CGFloat) -> some View {
        Rectangle()
            .fill(fg.opacity(0.4)).frame(width: 1.5, height: h + 8)
            .position(x: x, y: h / 2)
            .allowsHitTesting(false).accessibilityHidden(true)
    }

    private func capLabel(_ text: String, size: CGFloat, tracking: CGFloat, color: Color) -> some View {
        Text(text)
            .font(EcilyDesign.Fonts.mono(size, weight: .black))
            .tracking(tracking)
            .foregroundColor(color)
    }

    private func money(_ v: Double) -> String {
        "$" + Int(v.rounded()).formatted(.number.grouping(.automatic))
    }

    private func shortMoney(_ v: Double) -> String {
        guard v >= 1_000 else { return money(v) }
        let k = v / 1_000
        return k == k.rounded(.down)
            ? "$\(Int(k))K"
            : "$" + String(format: "%.1f", k) + "K"
    }

    private func tick(detent: Int, last: inout Int) {
        guard detent != last else { return }
        last = detent
        Haptics.tick()
    }
}
