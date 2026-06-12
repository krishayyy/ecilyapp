//
//  PaycheckTearCanvas.swift — tt_04 "FICA & Paycheck Deductions" — TEAR IT OPEN.
//  Stage 1 tear deductions off a pay stub · Stage 2 flip pieces to see where
//  the money goes · Stage 3 scale gross pay until deductions pass $100.
//

import SwiftUI

struct PaycheckTearCanvas: View {
    let context: BespokeCanvasContext

    // MARK: Fixed lesson data (no Date, no random — fully scripted)

    private struct Deduction: Identifiable {
        let id: Int
        let name: String
        let rate: String
        let amount: Double
        let icon: String
        let destination: String
    }

    private let deductions: [Deduction] = [
        .init(id: 0, name: "SOCIAL SECURITY", rate: "6.2%", amount: 37.20,
              icon: "person.2.fill",
              destination: "Pays today's retirees' checks right now — and every dollar earns you credits toward your own check someday."),
        .init(id: 1, name: "MEDICARE", rate: "1.45%", amount: 8.70,
              icon: "cross.case.fill",
              destination: "Hospital insurance waiting for you at 65. You're pre-paying the premium with every check."),
        .init(id: 2, name: "FED WITHHOLDING", rate: "~9%", amount: 54.00,
              icon: "building.columns.fill",
              destination: "Just an estimate of your income tax. File in April and whatever was over-collected comes back as a refund.")
    ]

    private let grossPay: Double = 600.00
    private let tearThreshold: CGFloat = 96
    private let grossRange: ClosedRange<Double> = 200...2000

    // MARK: Stage state

    @State private var torn: Set<Int> = []
    @State private var dragOffsets: [Int: CGFloat] = [:]
    @State private var tearDetents: [Int: Int] = [:]
    @State private var flipped: Set<Int> = []
    @State private var gross: Double = 200
    @State private var sliderDetent = 0
    @State private var sliderActive = false

    // One-shot completion guards
    @State private var stage1Done = false
    @State private var stage2Done = false
    @State private var allDone = false
    @State private var showStage2 = false
    @State private var showStage3 = false

    // MARK: Derived math

    private var netReadout: Double {
        grossPay - deductions.filter { torn.contains($0.id) }.reduce(0) { $0 + $1.amount }
    }
    private func fica(_ g: Double) -> Double { g * 0.0765 }
    private func withholding(_ g: Double) -> Double { g >= 500 ? g * 0.09 : 0 }
    private func totalDeductions(_ g: Double) -> Double { fica(g) + withholding(g) }
    private func money(_ v: Double) -> String { String(format: "$%.2f", v) }

    private var reveal: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 8))
    }

    // MARK: Body

    var body: some View {
        ExploreCanvasChrome(accent: context.accent, fg: context.fg,
                            isDark: context.isDark, succeeded: allDone) {
            VStack(alignment: .leading, spacing: 18) {
                if !stage1Done {
                    instruction("Drag each deduction sideways to tear it off the stub.")
                }
                stubCard

                if stage1Done {
                    StageInsight(
                        text: "You never saw that $99.90. It was gone before the money touched your account — that's why it's called withholding.",
                        fg: context.fg)
                }
                if showStage2 { stageTwo.transition(reveal) }
                if stage2Done {
                    StageInsight(
                        text: "FICA is 7.65% of every check for life. Withholding is just an estimate — file in April and the extra comes back.",
                        fg: context.fg)
                }
                if showStage3 { stageThree.transition(reveal) }
                if allDone {
                    StageInsight(
                        text: "FICA never sleeps and never changes — 7.65% from your first dollar to your last. The income tax is the only part you control.",
                        fg: context.fg)
                }
            }
        }
    }

    // MARK: Shared bits

    private func instruction(_ text: String) -> some View {
        Text(text)
            .font(EcilyDesign.Fonts.display(14, weight: .medium))
            .foregroundColor(context.fg.opacity(0.7))
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Allcaps mono label — the document voice of the stub.
    private func tag(_ text: String, size: CGFloat = 10, tracking: Double = 1.5,
                     color: Color) -> some View {
        Text(text)
            .font(.system(size: size, weight: .black, design: .monospaced))
            .tracking(tracking)
            .foregroundColor(color)
    }

    /// Mono money figure with numeric roll built in.
    private func figure(_ text: String, size: CGFloat, color: Color) -> some View {
        Text(text)
            .font(.system(size: size, weight: .bold, design: .monospaced))
            .foregroundColor(color)
            .contentTransition(.numericText())
    }

    private func cardShape(fill: Color, stroke: Color, lineWidth: CGFloat = 1) -> some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(fill)
            .overlay(RoundedRectangle(cornerRadius: 16)
                .strokeBorder(stroke, lineWidth: lineWidth))
    }

    private var perforation: some View {
        PaycheckPerfLine()
            .stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            .foregroundColor(context.fg.opacity(0.15))
            .frame(height: 1)
    }

    // MARK: - Stage 1 — the pay stub

    private var stubCard: some View {
        VStack(spacing: 0) {
            HStack {
                tag("ECILY CO", color: context.accent.opacity(0.9))
                Spacer()
                tag("PAY STATEMENT", color: context.fg.opacity(0.35))
            }
            .padding(.bottom, 14)

            HStack(alignment: .firstTextBaseline) {
                tag("GROSS PAY", color: context.fg.opacity(0.45))
                Spacer()
                figure(money(grossPay), size: 30, color: context.fg)
            }
            .padding(.bottom, 14)

            perforation

            ForEach(deductions) { d in
                if !torn.contains(d.id) {
                    tearRow(d).transition(tearTransition(for: d.id))
                    perforation
                }
            }

            HStack(alignment: .firstTextBaseline) {
                tag("NET PAY", color: stage1Done
                    ? EcilyDesign.Colors.success : context.fg.opacity(0.45))
                Spacer()
                figure(money(netReadout), size: 24,
                       color: stage1Done ? EcilyDesign.Colors.success : context.fg)
            }
            .padding(.top, 14)
        }
        .padding(16)
        .background(
            cardShape(fill: context.isDark ? Color.white.opacity(0.06)
                                           : EcilyDesign.Colors.lightSurface,
                      stroke: context.fg.opacity(0.08))
                .shadow(color: context.accent.opacity(context.isDark ? 0.10 : 0.14),
                        radius: 12, y: 6)
        )
    }

    private func tearTransition(for id: Int) -> AnyTransition {
        if context.reduceMotion { return .opacity }
        let edge: Edge = (dragOffsets[id] ?? 0) >= 0 ? .trailing : .leading
        return .asymmetric(insertion: .opacity,
                           removal: .move(edge: edge).combined(with: .opacity))
    }

    private func tearRow(_ d: Deduction) -> some View {
        let offset = dragOffsets[d.id] ?? 0
        let progress = min(abs(offset) / tearThreshold, 1)

        return HStack(spacing: 10) {
            Image(systemName: d.icon)
                .font(EcilyDesign.Fonts.sans(12, weight: .semibold))
                .foregroundStyle(context.accent)
                .frame(width: 18)
            tag(d.name, size: 10, tracking: 1.2, color: context.fg.opacity(0.7))
            tag(d.rate, size: 9, tracking: 1.2, color: context.accent.opacity(0.8))
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background(Capsule().fill(context.accent.opacity(0.12)))
            Spacer(minLength: 4)
            figure("-\(money(d.amount))", size: 14,
                   color: EcilyDesign.Colors.error.opacity(0.9))
        }
        .padding(.vertical, 13)
        .contentShape(Rectangle())
        .offset(x: offset)
        .rotationEffect(.degrees(Double(offset) * 0.012))
        .opacity(1 - Double(progress) * 0.25)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { drag in
                    guard !torn.contains(d.id) else { return }
                    dragOffsets[d.id] = drag.translation.width
                    let detent = Int(min(abs(drag.translation.width) / tearThreshold, 1) * 4)
                    if detent != tearDetents[d.id] {
                        tearDetents[d.id] = detent
                        if detent > 0 { Haptics.tick() }
                    }
                }
                .onEnded { drag in
                    guard !torn.contains(d.id) else { return }
                    if abs(drag.translation.width) > tearThreshold {
                        tear(d)
                    } else {
                        withAnimation(EcilyMotion.snap) { dragOffsets[d.id] = 0 }
                    }
                }
        )
        .accessibilityElement()
        .accessibilityLabel("\(d.name) deduction, \(d.rate)")
        .accessibilityValue("\(money(d.amount)), attached to stub")
        .accessibilityHint("Adjust to tear this deduction off the paycheck")
        .accessibilityAdjustableAction { _ in tear(d) }
    }

    private func tear(_ d: Deduction) {
        guard !torn.contains(d.id) else { return }
        Haptics.medium()
        withAnimation(EcilyMotion.snap) {
            if (dragOffsets[d.id] ?? 0) == 0 { dragOffsets[d.id] = 1 }  // a11y path exits trailing
            _ = torn.insert(d.id)
        }
        if torn.count == deductions.count { completeStageOne() }
    }

    private func completeStageOne() {
        guard !stage1Done else { return }
        Haptics.success()
        withAnimation(EcilyMotion.snap) { stage1Done = true }
        withAnimation(EcilyMotion.flow.delay(0.45)) { showStage2 = true }
        context.onStageComplete(0)
    }

    // MARK: - Stage 2 — who gets it

    private var stageTwo: some View {
        VStack(alignment: .leading, spacing: 12) {
            tag("WHO GETS IT", color: context.accent)
            instruction("Tap each torn piece to see where the money went.")
            ForEach(deductions) { d in flipChip(d) }
        }
    }

    private func flipChip(_ d: Deduction) -> some View {
        let isFlipped = flipped.contains(d.id)
        return Button { flip(d) } label: {
            ZStack {
                chipFront(d).opacity(isFlipped ? 0 : 1)
                chipBack(d)
                    .opacity(isFlipped ? 1 : 0)
                    .rotation3DEffect(.degrees(context.reduceMotion ? 0 : 180),
                                      axis: (x: 0, y: 1, z: 0))
            }
            .rotation3DEffect(.degrees(isFlipped && !context.reduceMotion ? 180 : 0),
                              axis: (x: 0, y: 1, z: 0))
            .animation(EcilyMotion.flow, value: isFlipped)
        }
        .buttonStyle(.plain)
        .accessibilityElement()
        .accessibilityLabel("\(d.name), \(money(d.amount)) torn piece")
        .accessibilityValue(isFlipped ? d.destination
                            : "Hidden. Double tap to reveal where it goes.")
        .accessibilityAddTraits(.isButton)
    }

    private func chipFront(_ d: Deduction) -> some View {
        HStack(spacing: 10) {
            Image(systemName: d.icon)
                .font(EcilyDesign.Fonts.sans(13, weight: .semibold))
                .foregroundStyle(context.accent)
            tag(d.name, size: 10, tracking: 1.2, color: context.fg.opacity(0.7))
            Spacer()
            figure(money(d.amount), size: 14, color: context.fg)
            Image(systemName: "hand.tap.fill")
                .font(EcilyDesign.Fonts.sans(11, weight: .semibold))
                .foregroundStyle(context.accent.opacity(0.7))
        }
        .padding(.horizontal, 14).padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .background(cardShape(fill: context.fg.opacity(context.isDark ? 0.06 : 0.04),
                              stroke: context.fg.opacity(0.10)))
    }

    private func chipBack(_ d: Deduction) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "arrow.turn.down.right")
                .font(EcilyDesign.Fonts.sans(12, weight: .bold))
                .foregroundStyle(context.accent)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 4) {
                tag(d.name, size: 9, tracking: 1.2, color: context.accent)
                Text(d.destination)
                    .font(EcilyDesign.Fonts.display(13, weight: .medium))
                    .foregroundColor(context.fg.opacity(0.85))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(cardShape(fill: context.accent.opacity(0.10),
                              stroke: context.accent.opacity(0.35)))
    }

    private func flip(_ d: Deduction) {
        guard !flipped.contains(d.id) else { return }
        Haptics.tap()
        withAnimation(EcilyMotion.flow) { _ = flipped.insert(d.id) }
        if flipped.count == deductions.count { completeStageTwo() }
    }

    private func completeStageTwo() {
        guard !stage2Done else { return }
        Haptics.success()
        withAnimation(EcilyMotion.snap) { stage2Done = true }
        withAnimation(EcilyMotion.flow.delay(0.45)) { showStage3 = true }
        context.onStageComplete(1)
    }

    // MARK: - Stage 3 — scale it

    private var stageThree: some View {
        let deducted = totalDeductions(gross)
        let passed = deducted >= 100

        return VStack(alignment: .leading, spacing: 14) {
            tag("SCALE IT", color: context.accent)
            instruction("Slide your gross pay until total deductions first pass $100 a check.")

            deductionChart

            HStack(alignment: .firstTextBaseline) {
                figure(String(format: "$%.0f", gross), size: 30, color: context.fg)
                tag("GROSS / CHECK", color: context.fg.opacity(0.4))
                Spacer()
                figure("-\(money(deducted))", size: 15,
                       color: passed ? EcilyDesign.Colors.success
                                     : EcilyDesign.Colors.error.opacity(0.9))
            }
            .animation(EcilyMotion.tap, value: gross)

            grossSlider

            HStack(spacing: 10) {
                ValuePill(label: "FICA 7.65%", value: money(fica(gross)),
                          color: context.accent, fg: context.fg)
                ValuePill(label: "WITHHELD", value: money(withholding(gross)),
                          color: EcilyDesign.Colors.warning, fg: context.fg)
                ValuePill(label: "NET", value: money(gross - deducted),
                          color: EcilyDesign.Colors.success, fg: context.fg,
                          isActive: sliderActive)
            }
            .animation(EcilyMotion.tap, value: gross)
        }
    }

    private var deductionChart: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let points = curvePoints(width: w, height: h)
            let t = CGFloat((gross - grossRange.lowerBound) /
                            (grossRange.upperBound - grossRange.lowerBound))
            let maxDed = totalDeductions(grossRange.upperBound)
            let goalY = h - CGFloat(100 / maxDed) * h

            ZStack(alignment: .topLeading) {
                CurveAreaFill(points: points, height: h, color: context.accent)
                Path { p in
                    guard let first = points.first else { return }
                    p.move(to: first)
                    for pt in points.dropFirst() { p.addLine(to: pt) }
                }
                .stroke(context.accent, style: .init(lineWidth: 2, lineCap: .round))
                PaycheckPerfLine()
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .foregroundColor(context.fg.opacity(0.3))
                    .frame(height: 1)
                    .offset(y: goalY)
                tag("$100 LINE", size: 9, tracking: 1.2, color: context.fg.opacity(0.45))
                    .offset(x: 4, y: goalY - 14)
                Circle()
                    .fill(totalDeductions(gross) >= 100
                          ? EcilyDesign.Colors.success : context.accent)
                    .frame(width: 12, height: 12)
                    .overlay(Circle().strokeBorder(.white.opacity(0.85), lineWidth: 2))
                    .shadow(color: context.accent.opacity(0.4), radius: 5)
                    .position(x: t * w,
                              y: h - CGFloat(totalDeductions(gross) / maxDed) * h)
            }
            .animation(EcilyMotion.tap, value: gross)
        }
        .frame(height: 92)
        .accessibilityHidden(true)
    }

    private func curvePoints(width: CGFloat, height: CGFloat) -> [CGPoint] {
        let maxDed = totalDeductions(grossRange.upperBound)
        return (0...48).map { i in
            let t = Double(i) / 48
            let g = grossRange.lowerBound + t * (grossRange.upperBound - grossRange.lowerBound)
            return CGPoint(x: CGFloat(t) * width,
                           y: height - CGFloat(totalDeductions(g) / maxDed) * height)
        }
    }

    private var grossSlider: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let t = CGFloat((gross - grossRange.lowerBound) /
                            (grossRange.upperBound - grossRange.lowerBound))
            ZStack(alignment: .leading) {
                Capsule().fill(context.fg.opacity(0.08)).frame(height: 10)
                    .frame(maxHeight: .infinity)
                Capsule().fill(context.accent)
                    .frame(width: max(w * t, 12), height: 10)
                    .frame(maxHeight: .infinity)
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
                        sliderActive = true
                        let raw = min(max(drag.location.x / w, 0), 1)
                        setGross(grossRange.lowerBound +
                                 Double(raw) * (grossRange.upperBound - grossRange.lowerBound))
                        let detent = Int(raw * 10)
                        if detent != sliderDetent { sliderDetent = detent; Haptics.tick() }
                    }
                    .onEnded { _ in sliderActive = false }
            )
        }
        .frame(height: 32)
        .accessibilityElement()
        .accessibilityLabel("Gross pay per check")
        .accessibilityValue(String(format: "$%.0f, deductions %@", gross,
                                   money(totalDeductions(gross))))
        .accessibilityAdjustableAction { direction in
            setGross(gross + (direction == .increment ? 50 : -50))
        }
    }

    private func setGross(_ value: Double) {
        let snapped = (value / 10).rounded() * 10
        gross = min(max(snapped, grossRange.lowerBound), grossRange.upperBound)
        if totalDeductions(gross) >= 100 { completeAll() }
    }

    private func completeAll() {
        guard !allDone else { return }
        Haptics.success()
        withAnimation(EcilyMotion.snap) { allDone = true }
        context.onAllComplete()
    }
}

/// A straight horizontal line — dashed, it reads as the stub's perforation.
private struct PaycheckPerfLine: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.width, y: rect.midY))
        return p
    }
}
