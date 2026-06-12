//
//  InterestSnowballCanvas.swift
//  ecily
//
//  cc_08 "Getting Out of Debt" — KILL THE DEBT.
//  Three debts, $300 a month, and a drag bar that splits the extra $150.
//  Payoff timelines and total interest recompute live from a real month-by-
//  month amortization sim on every drag. The learner runs all three classic
//  strategies by hand — spread it thin, snowball the smallest, avalanche the
//  highest rate — and the numbers teach the trade-off.
//

import SwiftUI

struct InterestSnowballCanvas: View {
    let context: BespokeCanvasContext

    // MARK: Debt model

    private struct Debt {
        let name: String
        let icon: String
        let balance: Double
        let apr: Double          // annual, e.g. 0.2699
        let minimum: Double
    }

    private static let debts: [Debt] = [
        Debt(name: "STORE CARD",  icon: "bag.fill",        balance: 500,   apr: 0.1799, minimum: 25),
        Debt(name: "CREDIT CARD", icon: "creditcard.fill", balance: 2_500, apr: 0.2699, minimum: 50),
        Debt(name: "CAR LOAN",    icon: "car.fill",        balance: 4_000, apr: 0.079,  minimum: 75)
    ]

    private let extraBudget: Double = 150     // on top of $150 of minimums

    private struct SimResult {
        let months: Int
        let totalInterest: Double
        let firstPayoffMonth: Int
    }

    // MARK: State

    @State private var stage = 0               // 0 spread · 1 snowball · 2 avalanche
    @State private var stage1Landed = false
    @State private var stage2Landed = false
    @State private var stage3Landed = false

    // Allocation bar: two dividers split the $150 extra across the 3 debts.
    @State private var d1: Double = 0.20
    @State private var d2: Double = 0.55
    @State private var activeDivider: Int? = nil
    @State private var detentA = 2
    @State private var detentB = 5

    // Recorded strategy results for the comparison copy.
    @State private var spreadResult: SimResult? = nil
    @State private var snowballResult: SimResult? = nil
    @State private var avalancheResult: SimResult? = nil

    @StateObject private var choreo = ChoreoBag()

    private var accent: Color { context.accent }
    private var fg: Color { context.fg }
    private var stageTransition: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 8))
    }

    private var shares: [Double] {
        [extraBudget * d1, extraBudget * (d2 - d1), extraBudget * (1 - d2)]
    }

    // MARK: - Body

    var body: some View {
        let result = simulate(extraShares: shares)

        return ExploreCanvasChrome(accent: accent, fg: fg, isDark: context.isDark, succeeded: stage3Landed) {
            VStack(alignment: .leading, spacing: 16) {
                header

                Text(instruction)
                    .font(EcilyDesign.Fonts.display(14, weight: .medium))
                    .foregroundColor(fg.opacity(0.7))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .id("is-instruction-\(stage)")
                    .transition(stageTransition)

                debtRows
                allocationBar

                HStack(spacing: 10) {
                    ValuePill(label: "DEBT-FREE IN", value: "\(result.months) MO",
                              color: accent, fg: fg)
                    ValuePill(label: "TOTAL INTEREST", value: money(result.totalInterest),
                              color: interestColor(result.totalInterest), fg: fg,
                              isActive: stage3Landed)
                    ValuePill(label: "FIRST WIN", value: "MO \(result.firstPayoffMonth)",
                              color: fg.opacity(0.75), fg: fg)
                    Spacer()
                }

                if let insight = latestInsight {
                    StageInsight(text: insight, fg: fg)
                        .id("is-insight-\(insightIndex)")
                }
            }
        }
        .onDisappear { choreo.cancelAll() }
    }

    // MARK: - Copy

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            capLabel("KILL THE DEBT", size: 10, tracking: 1.8, color: accent)
            Spacer()
            capLabel("$300/MO BUDGET", size: 10, tracking: 1.2, color: fg.opacity(0.4))
        }
    }

    private var instruction: String {
        switch stage {
        case 0:
            "Three debts, $150 of minimums, $150 extra to aim. First: spread the extra evenly across all three and read the damage."
        case 1:
            "Now try the SNOWBALL: drag almost all the extra onto the smallest debt — the $500 store card — and watch how fast you get your first win."
        default:
            "Last: the AVALANCHE. Aim the extra at the highest rate — the 26.99% credit card — and watch what happens to total interest."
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
            if let s = snowballResult, let a = avalancheResult {
                return "Avalanche pays \(money(max(s.totalInterest - a.totalInterest, 0))) less interest than snowball — math favors the highest rate. But snowball's first win came in month \(s.firstPayoffMonth). The best plan is the one you'll actually stick with."
            }
            return nil
        case 2:
            if let s = snowballResult {
                return "First debt dead in month \(s.firstPayoffMonth) — that's the snowball's superpower: a fast win, then its whole payment rolls onto the next debt. Momentum you can feel."
            }
            return nil
        case 1:
            if let e = spreadResult {
                return "Spread thin, every debt survives for years: \(e.months) months and \(money(e.totalInterest)) of interest. Watering three plants with one cup keeps them all barely alive. Now focus the stream."
            }
            return nil
        default: return nil
        }
    }

    // MARK: - Debt Rows

    private var debtRows: some View {
        VStack(spacing: 8) {
            ForEach(Self.debts.indices, id: \.self) { i in
                let debt = Self.debts[i]
                HStack(spacing: 10) {
                    Image(systemName: debt.icon)
                        .font(EcilyDesign.Fonts.sans(13, weight: .semibold))
                        .foregroundStyle(debtColor(i))
                        .frame(width: 28, height: 28)
                        .background(RoundedRectangle(cornerRadius: 8).fill(debtColor(i).opacity(0.12)))
                    VStack(alignment: .leading, spacing: 2) {
                        capLabel(debt.name, size: 10, tracking: 1.2, color: fg.opacity(0.6))
                        capLabel(String(format: "%.2f%% APR · MIN $%.0f", debt.apr * 100, debt.minimum),
                                 size: 9, tracking: 0.8, color: debtColor(i).opacity(0.9))
                    }
                    Spacer()
                    Text(money(debt.balance))
                        .font(EcilyDesign.Fonts.mono(14, weight: .bold))
                        .foregroundColor(fg)
                    Text("+\(money(shares[i]))/mo")
                        .font(EcilyDesign.Fonts.mono(11, weight: .bold))
                        .foregroundColor(debtColor(i))
                        .contentTransition(.numericText())
                        .frame(width: 84, alignment: .trailing)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(debt.name), balance \(money(debt.balance)), \(String(format: "%.2f", debt.apr * 100)) percent APR, extra payment \(money(shares[i])) per month")
            }
        }
    }

    private func debtColor(_ i: Int) -> Color {
        switch i {
        case 0: EcilyDesign.Colors.success
        case 1: EcilyDesign.Colors.error
        default: accent
        }
    }

    // MARK: - Allocation Bar

    private var allocationBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            capLabel("AIM THE EXTRA $150", size: 9, tracking: 1.4, color: fg.opacity(0.4))
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                ZStack(alignment: .leading) {
                    HStack(spacing: 0) {
                        barSegment(0).frame(width: w * d1)
                        barSegment(1).frame(width: w * (d2 - d1))
                        barSegment(2)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    dividerHandle(h: h)
                        .position(x: w * d1, y: h / 2)
                        .accessibilityElement()
                        .accessibilityLabel("Store card and credit card divider")
                        .accessibilityValue("Store card extra \(money(shares[0])) per month")
                        .accessibilityAdjustableAction { direction in
                            let step = direction == .increment ? 0.04 : -0.04
                            d1 = min(max(d1 + step, 0), d2 - 0.04)
                            checkAllocation()
                        }
                    dividerHandle(h: h)
                        .position(x: w * d2, y: h / 2)
                        .accessibilityElement()
                        .accessibilityLabel("Credit card and car loan divider")
                        .accessibilityValue("Car loan extra \(money(shares[2])) per month")
                        .accessibilityAdjustableAction { direction in
                            let step = direction == .increment ? 0.04 : -0.04
                            d2 = min(max(d2 + step, d1 + 0.04), 1)
                            checkAllocation()
                        }
                }
                .contentShape(Rectangle())
                .gesture(barDrag(width: w))
            }
            .frame(height: 48)
            HStack {
                capLabel("STORE", size: 9, tracking: 1.0, color: debtColor(0))
                Spacer()
                capLabel("CREDIT", size: 9, tracking: 1.0, color: debtColor(1))
                Spacer()
                capLabel("CAR", size: 9, tracking: 1.0, color: debtColor(2))
            }
        }
    }

    private func barSegment(_ i: Int) -> some View {
        Rectangle().fill(LinearGradient(
            colors: [debtColor(i).opacity(0.85), debtColor(i).opacity(0.55)],
            startPoint: .top, endPoint: .bottom))
    }

    private func dividerHandle(h: CGFloat) -> some View {
        Capsule()
            .fill(.white).frame(width: 6, height: h - 12)
            .shadow(color: .black.opacity(0.3), radius: 4, y: 1)
            .frame(width: 44, height: h).contentShape(Rectangle())
    }

    private func barDrag(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { drag in
                guard !stage3Landed else { return }
                let t = min(max(drag.location.x / width, 0), 1)
                if activeDivider == nil {
                    activeDivider = abs(t - d1) <= abs(t - d2) ? 0 : 1
                }
                if activeDivider == 0 {
                    d1 = min(max(t, 0), d2 - 0.04)
                    tickDetent(&detentA, d1)
                } else {
                    d2 = min(max(t, d1 + 0.04), 1)
                    tickDetent(&detentB, d2)
                }
                checkAllocation()
            }
            .onEnded { _ in activeDivider = nil }
    }

    private func tickDetent(_ last: inout Int, _ value: Double) {
        let detent = Int(value * 10)
        if detent != last { last = detent; Haptics.tick() }
    }

    // MARK: - Stage Goals

    private func checkAllocation() {
        let s = shares
        switch stage {
        case 0:
            // Even split: every debt gets $50 ± $15.
            guard !stage1Landed, s.allSatisfy({ abs($0 - 50) <= 15 }) else { return }
            stage1Landed = true
            spreadResult = simulate(extraShares: [50, 50, 50])
            land(snapTo: (1.0 / 3.0, 2.0 / 3.0), stageIndex: 0, next: 1)
        case 1:
            // Snowball: nearly all extra on the smallest balance.
            guard !stage2Landed, s[0] >= 120 else { return }
            stage2Landed = true
            snowballResult = simulate(extraShares: [150, 0, 0])
            land(snapTo: (1.0, 1.0), stageIndex: 1, next: 2)
        default:
            // Avalanche: nearly all extra on the highest APR.
            guard !stage3Landed, s[1] >= 120 else { return }
            stage3Landed = true
            avalancheResult = simulate(extraShares: [0, 150, 0])
            activeDivider = nil
            withAnimation(EcilyMotion.fill) { d1 = 0; d2 = 1 }
            Haptics.success()
            context.onAllComplete()
        }
    }

    private func land(snapTo: (Double, Double), stageIndex: Int, next: Int) {
        activeDivider = nil
        Haptics.success()
        withAnimation(EcilyMotion.fill) { d1 = snapTo.0; d2 = snapTo.1 }
        context.onStageComplete(stageIndex)
        choreo.run(after: 1.2) {
            withAnimation(context.reduceMotion ? .easeOut(duration: 0.25) : EcilyMotion.flow) {
                stage = next
            }
        }
    }

    // MARK: - Amortization Sim

    /// Month-by-month payoff: interest accrues, $300 of budget lands every
    /// month until all balances die, freed payments roll forward. The user's
    /// extra shares steer where the surplus aims; dead debts release their
    /// money to the remaining ones proportionally.
    private func simulate(extraShares: [Double]) -> SimResult {
        var balances = Self.debts.map { $0.balance }
        let budget = Self.debts.reduce(0) { $0 + $1.minimum } + extraBudget   // $300
        var totalInterest = 0.0
        var month = 0
        var firstPayoff = 0

        while balances.contains(where: { $0 > 0.005 }) && month < 600 {
            month += 1

            // 1. Interest accrues on living balances.
            for i in balances.indices where balances[i] > 0.005 {
                let interest = balances[i] * Self.debts[i].apr / 12
                balances[i] += interest
                totalInterest += interest
            }

            // 2. Schedule payments: minimums for the living, then the surplus
            //    split by the user's aim (renormalized over living debts).
            let alive = balances.indices.filter { balances[$0] > 0.005 }
            let minTotal = alive.reduce(0.0) { $0 + Self.debts[$1].minimum }
            let surplus = budget - minTotal
            let aimTotal = alive.reduce(0.0) { $0 + extraShares[$1] }

            var payments = [Double](repeating: 0, count: balances.count)
            for i in alive {
                let aim = aimTotal > 0
                    ? surplus * extraShares[i] / aimTotal
                    : surplus / Double(alive.count)
                payments[i] = Self.debts[i].minimum + aim
            }

            // 3. Apply, capping at balance; overflow rolls to the debt with
            //    the strongest aim (then lowest index) still alive.
            var leftover = 0.0
            for i in alive {
                let pay = min(payments[i], balances[i])
                leftover += payments[i] - pay
                balances[i] -= pay
            }
            while leftover > 0.005 {
                let stillAlive = balances.indices.filter { balances[$0] > 0.005 }
                guard let target = stillAlive.max(by: { extraShares[$0] < extraShares[$1] })
                else { break }
                let pay = min(leftover, balances[target])
                balances[target] -= pay
                leftover -= pay
            }

            if firstPayoff == 0, balances.contains(where: { $0 <= 0.005 }) {
                firstPayoff = month
            }
        }
        return SimResult(months: month, totalInterest: totalInterest,
                         firstPayoffMonth: max(firstPayoff, 1))
    }

    private func interestColor(_ interest: Double) -> Color {
        guard let a = avalancheResult else { return accent }
        return interest <= a.totalInterest + 1 ? EcilyDesign.Colors.success : accent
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
