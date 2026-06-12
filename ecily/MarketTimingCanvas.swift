//
//  MarketTimingCanvas.swift
//  ecily
//
//  ws_08 "Time in the Market vs Timing" — BEAT THE MARKET.
//  Three stages on one scripted 24-month chart: place 3 lump buys,
//  meet DCA honestly, then erase the 3 best months and watch.
//

import SwiftUI

struct MarketTimingCanvas: View {
    let context: BespokeCanvasContext

    // MARK: - Scripted Series

    /// Fixed 24-month price path: 100 at month 1, panic bottom of 78 at
    /// month 8, choppy snapback to 131 by month 24. Never randomized.
    private static let prices: [Double] = [
        100, 102,  97,  92,  87,  83,  80,  78,
         92,  89, 104, 100, 117, 113, 116, 113,
        118, 115, 120, 117, 122, 125, 128, 131
    ]

    // Fixed y-axis bounds so overlays never rescale the chart.
    private static let yLo: Double = 64, yHi: Double = 138

    // MARK: - State

    @State private var stage = 0                 // 0 buys, 1 dca, 2 miss
    @State private var buyMonths: [Int] = []     // stage 1 marker months
    @State private var aimMonth: Int? = nil      // finger scrub position
    @State private var lastTickDetent = -1
    @State private var buysLocked = false
    @State private var dcaRevealed = false
    @State private var missBestMonths = false
    // One-shot guards
    @State private var firedStage1 = false
    @State private var firedStage2 = false
    @State private var firedAll = false

    @StateObject private var choreo = ChoreoBag()

    // MARK: - Math (all derived live from the array)

    private var finalPrice: Double { Self.prices[23] }

    /// Learner's three lump buys, valued at the final price.
    private var lumpValue: Double { buyMonths.reduce(0) { $0 + 400 / Self.prices[$1] } * finalPrice }

    /// $100/month for the first 12 months, valued at the final price.
    private var dcaValue: Double { (0..<12).reduce(0) { $0 + 100 / Self.prices[$1] } * finalPrice }

    /// Full $1,200 in at month 1, held to the end.
    private var buyHoldValue: Double { 1200 * finalPrice / Self.prices[0] }

    /// Segment start-indices of the three biggest single-month gains.
    private var bestMonthIndices: [Int] {
        let rets = (0..<23).map { Self.prices[$0 + 1] / Self.prices[$0] }
        return Array(rets.indices.sorted { rets[$0] > rets[$1] }.prefix(3)).sorted()
    }

    /// Buy-and-hold recompounded with the three best months zeroed out.
    private var missValue: Double {
        let best = Set(bestMonthIndices)
        return (0..<23).reduce(1200.0) { v, i in
            best.contains(i) ? v : v * Self.prices[i + 1] / Self.prices[i]
        }
    }

    /// The adjusted price path drawn when the best months are erased.
    private var missSeries: [Double] {
        let best = Set(bestMonthIndices)
        var out = [Self.prices[0]]
        for i in 0..<23 {
            out.append(out[i] * (best.contains(i) ? 1 : Self.prices[i + 1] / Self.prices[i]))
        }
        return out
    }

    // MARK: - Body

    var body: some View {
        ExploreCanvasChrome(accent: context.accent, fg: context.fg,
                            isDark: context.isDark, succeeded: firedAll) {
            VStack(alignment: .leading, spacing: 16) {
                instructionLine
                chart.frame(height: 176)
                pillRow

                switch stage {
                case 0: stageOneControls
                case 1: stageTwoControls
                default: stageThreeControls
                }

                if stage >= 1 && !dcaRevealed {
                    StageInsight(text: insightOne, fg: context.fg)
                } else if stage >= 2 && !firedAll {
                    StageInsight(text: insightTwo, fg: context.fg)
                } else if firedAll {
                    StageInsight(text: insightThree, fg: context.fg)
                }
            }
            .animation(motion(EcilyMotion.flow), value: stage)
            .animation(motion(EcilyMotion.flow), value: dcaRevealed)
            .animation(motion(EcilyMotion.flow), value: firedAll)
        }
        .onDisappear { choreo.cancelAll() }
    }

    // MARK: - Instruction

    private var instructionLine: some View {
        Text(instruction)
            .font(EcilyDesign.Fonts.display(14, weight: .medium))
            .foregroundColor(context.fg.opacity(0.7))
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
            .contentTransition(.opacity)
            .animation(motion(EcilyMotion.snap), value: instruction)
    }

    private var instruction: String {
        switch stage {
        case 0:  return "You have $1,200. Tap the chart to drop 3 buys of $400 each — tap a marker again to move it."
        case 1:  return "Now meet a robot that bought $100 every month for the first year. No chart-watching, no feelings."
        default: return "One last test — erase the 3 best months from a buy-and-hold and watch what happens."
        }
    }

    // MARK: - Chart

    private var chart: some View {
        GeometryReader { geo in
            let size = geo.size
            let pts = points(for: Self.prices, in: size)
            ZStack(alignment: .topLeading) {
                // Erased best-month bands (stage 3, toggled on)
                if missBestMonths {
                    ForEach(bestMonthIndices, id: \.self) { i in
                        let x0 = pts[i].x, x1 = pts[i + 1].x
                        RoundedRectangle(cornerRadius: 4)
                            .fill(EcilyDesign.Colors.error.opacity(0.12))
                            .frame(width: max(x1 - x0, 6), height: size.height)
                            .offset(x: x0)
                            .transition(.opacity)
                    }
                }

                CurveAreaFill(points: pts, height: size.height, color: context.accent)

                linePath(pts)
                    .stroke(context.accent.opacity(missBestMonths ? 0.35 : 1),
                            style: .init(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

                // The crippled series, drawn when the best months vanish
                if missBestMonths {
                    let missPts = points(for: missSeries, in: size)
                    linePath(missPts)
                        .stroke(EcilyDesign.Colors.error,
                                style: .init(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                        .transition(.opacity)
                }

                // DCA's twelve small disciplined buys
                if dcaRevealed {
                    ForEach(0..<12, id: \.self) { m in
                        Circle()
                            .fill(EcilyDesign.Colors.success)
                            .frame(width: 7, height: 7)
                            .overlay(Circle().strokeBorder(.white.opacity(0.8), lineWidth: 1))
                            .position(pts[m])
                            .transition(markerTransition)
                    }
                }

                // Learner's lump-buy markers
                ForEach(buyMonths, id: \.self) { m in
                    buyMarker.position(pts[m]).transition(markerTransition)
                }

                // Finger scrub line while aiming a buy
                if let m = aimMonth, stage == 0 {
                    scrubLine(at: m, points: pts, height: size.height)
                }

                axisLabels(in: size)
            }
            .contentShape(Rectangle())
            .gesture(chartGesture(in: size))
            .animation(motion(EcilyMotion.snap), value: buyMonths)
            .animation(motion(EcilyMotion.fill), value: missBestMonths)
            .animation(motion(EcilyMotion.flow), value: dcaRevealed)
        }
        .accessibilityElement()
        .accessibilityLabel("Price chart, 24 months")
        .accessibilityValue(chartA11yValue)
        .accessibilityAdjustableAction { direction in
            guard stage == 0, !buysLocked else { return }
            aimMonth = min(max((aimMonth ?? 11) + (direction == .increment ? 1 : -1), 0), 23)
            Haptics.tick()
        }
        .accessibilityAction(named: "Place or remove buy") {
            guard stage == 0, !buysLocked else { return }
            placeOrRemove(at: aimMonth ?? 11)
        }
    }

    private var buyMarker: some View {
        ZStack {
            Circle()
                .fill(context.accent)
                .frame(width: 22, height: 22)
                .overlay(Circle().strokeBorder(.white.opacity(0.85), lineWidth: 2))
                .shadow(color: context.accent.opacity(0.4), radius: 5)
            Image(systemName: "plus")
                .font(EcilyDesign.Fonts.sans(10, weight: .black))
                .foregroundColor(.white)
        }
    }

    @ViewBuilder
    private func scrubLine(at month: Int, points: [CGPoint], height: CGFloat) -> some View {
        let p = points[month]
        Rectangle()
            .fill(context.fg.opacity(0.25))
            .frame(width: 1, height: height)
            .position(x: p.x, y: height / 2)
            .allowsHitTesting(false)
        Text("M\(month + 1) · $\(Int(Self.prices[month]))")
            .font(EcilyDesign.Fonts.mono(9, weight: .black))
            .tracking(1.2)
            .foregroundColor(context.fg.opacity(0.7))
            .padding(.horizontal, 6).padding(.vertical, 3)
            .background(Capsule().fill(context.fg.opacity(context.isDark ? 0.12 : 0.07)))
            .position(x: min(max(p.x, 40), points[23].x - 40), y: 10)
            .allowsHitTesting(false)
    }

    private func axisLabels(in size: CGSize) -> some View {
        HStack { Text("MONTH 1"); Spacer(); Text("MONTH 24") }
        .font(EcilyDesign.Fonts.mono(9, weight: .black))
        .tracking(1.5)
        .foregroundColor(context.fg.opacity(0.35))
        .frame(width: size.width)
        .offset(y: size.height - 12)
        .allowsHitTesting(false)
    }

    private func chartGesture(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { g in
                guard stage == 0, !buysLocked else { return }
                let m = month(atX: g.location.x, width: size.width)
                aimMonth = m
                let detent = m / 2                // every 2 months ≈ 8% of range
                if detent != lastTickDetent {     // guard against repeats
                    lastTickDetent = detent
                    Haptics.tick()
                }
            }
            .onEnded { g in
                guard stage == 0, !buysLocked else { return }
                let m = month(atX: g.location.x, width: size.width)
                aimMonth = nil
                lastTickDetent = -1
                placeOrRemove(at: m)
            }
    }

    // MARK: - Pills

    private var pillRow: some View {
        HStack(spacing: 10) {
            switch stage {
            case 0:
                ValuePill(label: "CASH LEFT", value: dollars(1200 - Double(buyMonths.count) * 400),
                          color: context.accent, fg: context.fg)
                ValuePill(label: "AT MONTH 24", value: buyMonths.isEmpty ? "—" : dollars(lumpValue),
                          color: context.fg.opacity(0.8), fg: context.fg, isActive: buyMonths.count == 3)
            case 1:
                ValuePill(label: "YOUR 3 BUYS", value: dollars(lumpValue), color: context.accent,
                          fg: context.fg, isActive: dcaRevealed && lumpValue > dcaValue)
                ValuePill(label: "DCA ROBOT", value: dcaRevealed ? dollars(dcaValue) : "????",
                          color: EcilyDesign.Colors.success, fg: context.fg,
                          isActive: dcaRevealed && dcaValue >= lumpValue)
            default:
                ValuePill(label: missBestMonths ? "MISSED BEST 3" : "BUY AND HOLD",
                          value: dollars(missBestMonths ? missValue : buyHoldValue),
                          color: missBestMonths ? EcilyDesign.Colors.error : EcilyDesign.Colors.success,
                          fg: context.fg, isActive: missBestMonths)
                ValuePill(label: "INVESTED", value: "$1,200",
                          color: context.fg.opacity(0.8), fg: context.fg)
            }
            Spacer(minLength: 0)
        }
        .animation(motion(EcilyMotion.snap), value: buyMonths.count)
        .animation(motion(EcilyMotion.snap), value: dcaRevealed)
        .animation(motion(EcilyMotion.snap), value: missBestMonths)
    }

    // MARK: - Stage Controls

    private var stageOneControls: some View {
        Button {
            completeStageOne()
        } label: {
            let ready = buyMonths.count == 3
            Text(ready ? "LOCK IN MY 3 BUYS" : "PLACE \(3 - buyMonths.count) MORE")
                .font(EcilyDesign.Fonts.mono(11, weight: .black))
                .tracking(1.5)
                .foregroundColor(ready ? .white : context.fg.opacity(0.4))
                .contentTransition(.numericText())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(Capsule().fill(ready ? context.accent : context.fg.opacity(0.08)))
                .shadow(color: ready ? context.accent.opacity(0.45) : .clear, radius: 14, y: 5)
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(buyMonths.count < 3)
        .animation(motion(EcilyMotion.snap), value: buyMonths.count)
        .transition(stageTransition)
    }

    @ViewBuilder
    private var stageTwoControls: some View {
        if !dcaRevealed {
            Button {
                completeStageTwo()
            } label: {
                Label("COMPARE WITH DCA", systemImage: "arrow.left.arrow.right")
                    .font(EcilyDesign.Fonts.mono(11, weight: .black))
                    .tracking(1.5)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(Capsule().fill(context.accent))
                    .shadow(color: context.accent.opacity(0.45), radius: 14, y: 5)
            }
            .buttonStyle(PressableButtonStyle())
            .transition(stageTransition)
        }
    }

    private var stageThreeControls: some View {
        Button {
            flipMissToggle()
        } label: {
            HStack(spacing: 10) {
                Text("ERASE THE 3 BEST MONTHS")
                    .font(EcilyDesign.Fonts.mono(11, weight: .black))
                    .tracking(1.5)
                    .foregroundColor(context.fg.opacity(0.8))
                Spacer()
                Capsule()
                    .fill(missBestMonths ? EcilyDesign.Colors.error.opacity(0.85)
                                         : context.fg.opacity(0.15))
                    .frame(width: 46, height: 26)
                    .overlay(
                        Circle()
                            .fill(.white)
                            .frame(width: 20, height: 20)
                            .shadow(color: .black.opacity(0.25), radius: 3, y: 1)
                            .offset(x: missBestMonths ? 10 : -10)
                    )
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(context.fg.opacity(context.isDark ? 0.07 : 0.05))
                    .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(
                        missBestMonths ? EcilyDesign.Colors.error.opacity(0.45)
                                       : context.fg.opacity(0.10), lineWidth: 1))
            )
        }
        .buttonStyle(PressableButtonStyle())
        .animation(motion(EcilyMotion.toggle), value: missBestMonths)
        .transition(stageTransition)
        .accessibilityLabel("Erase the 3 best months")
        .accessibilityValue(missBestMonths
                            ? "On. Portfolio worth \(dollars(missValue))"
                            : "Off. Portfolio worth \(dollars(buyHoldValue))")
    }

    // MARK: - Insights

    private var insightOne: String {
        "Your three picks turned $1,200 into \(dollars(lumpValue)). Hold that number — a robot with zero hindsight is about to show its hand."
    }

    private var insightTwo: String {
        let youWon = lumpValue > dcaValue
        let lead = youWon
            ? "You edged out DCA, \(dollars(lumpValue)) to \(dollars(dcaValue))."
            : "DCA wins, \(dollars(dcaValue)) to your \(dollars(lumpValue))."
        return lead + " You had perfect hindsight and three tries. DCA had a rule and no feelings. Over real decades, the rule usually wins because nobody calls the bottom on the way down."
    }

    private var insightThree: String {
        "Skip just 3 months and \(dollars(buyHoldValue)) becomes \(dollars(missValue)). The best days cluster right next to the worst ones. Sell during the panic and you miss the snapback — that's how market timers lose to the market."
    }

    // MARK: - Actions

    private func placeOrRemove(at m: Int) {
        if let hit = buyMonths.firstIndex(where: { abs($0 - m) <= 1 }) {
            buyMonths.remove(at: hit)
            Haptics.tap()
        } else if buyMonths.count < 3 {
            buyMonths.append(m)
            Haptics.medium()
        } else {
            Haptics.warning()        // all three placed — remove one first
        }
    }

    private func completeStageOne() {
        guard !firedStage1, buyMonths.count == 3 else { return }
        firedStage1 = true
        buysLocked = true
        Haptics.success()
        withAnimation(motion(EcilyMotion.flow)) { stage = 1 }
        context.onStageComplete(0)
    }

    private func completeStageTwo() {
        guard !firedStage2 else { return }
        firedStage2 = true
        Haptics.success()
        withAnimation(motion(EcilyMotion.flow)) { dcaRevealed = true }
        // Let the comparison land before the next stage's controls slide in.
        choreo.run(after: 1.6) {
            withAnimation(motion(EcilyMotion.flow)) { stage = 2 }
        }
        context.onStageComplete(1)
    }

    private func flipMissToggle() {
        withAnimation(motion(EcilyMotion.fill)) { missBestMonths.toggle() }
        if missBestMonths && !firedAll {
            firedAll = true
            Haptics.success()
            context.onAllComplete()       // final stage: onAllComplete ONLY
        } else {
            Haptics.tap()
        }
    }

    // MARK: - Helpers

    private var stageTransition: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 8))
    }

    private var markerTransition: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.94))
    }

    /// Springs pass through; reduce-motion swaps to a plain fade.
    private func motion(_ token: Animation) -> Animation {
        context.reduceMotion ? .easeOut(duration: 0.2) : token
    }

    private func points(for series: [Double], in size: CGSize) -> [CGPoint] {
        series.enumerated().map { i, v in
            CGPoint(
                x: size.width * CGFloat(i) / CGFloat(Self.prices.count - 1),
                y: size.height * (1 - CGFloat((v - Self.yLo) / (Self.yHi - Self.yLo)))
            )
        }
    }

    private func linePath(_ pts: [CGPoint]) -> Path {
        var path = Path()
        guard let first = pts.first else { return path }
        path.move(to: first)
        for p in pts.dropFirst() { path.addLine(to: p) }
        return path
    }

    private func month(atX x: CGFloat, width: CGFloat) -> Int {
        width > 0 ? min(max(Int((x / width * 23).rounded()), 0), 23) : 0
    }

    private func dollars(_ v: Double) -> String { "$" + Int(v.rounded()).formatted(.number.grouping(.automatic)) }

    private var chartA11yValue: String {
        switch stage {
        case 0:
            let placed = buyMonths.sorted().map { "month \($0 + 1)" }.joined(separator: ", ")
            let aim = "Aiming at month \((aimMonth ?? 11) + 1)."
            return buyMonths.isEmpty ? "No buys placed. \(aim)" : "Buys at \(placed). \(aim)"
        case 1:
            return "Your buys worth \(dollars(lumpValue))."
                + (dcaRevealed ? " DCA worth \(dollars(dcaValue))." : "")
        default:
            return missBestMonths
                ? "Best months erased. Buy and hold worth \(dollars(missValue))."
                : "Buy and hold worth \(dollars(buyHoldValue))."
        }
    }
}
