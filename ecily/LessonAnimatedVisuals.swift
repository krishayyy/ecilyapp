//  LessonAnimatedVisuals.swift
//  ecily

import SwiftUI
import Charts

// MARK: - Adaptive Chart Ink
// These visuals render inside LearningPhaseView, which fully adapts to light mode —
// every label/track/border must resolve through these tiers, never hardcoded .white.

private enum ChartInk {
    static func primary(_ isDark: Bool) -> Color   { isDark ? .white.opacity(0.92) : Color(hex: "#1A1A1A") }
    static func secondary(_ isDark: Bool) -> Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50) }
    static func tertiary(_ isDark: Bool) -> Color  { isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35) }
    static func border(_ isDark: Bool) -> Color    { isDark ? Color.white.opacity(0.15) : Color.black.opacity(0.10) }
    static func track(_ isDark: Bool) -> Color     { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.07) }
}

// MARK: - Compound Growth Chart

struct AnimatedCompoundGrowthView: View {
    let accentColor: Color
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    @State private var progress: Double = 0

    private struct DataPoint: Identifiable {
        let id = UUID()
        let year: Int
        let compound: Double
        let simple: Double
    }

    private var data: [DataPoint] {
        (0...30).map { year in
            let compound = 100.0 * pow(1.07, Double(year))
            let simple = 100.0 + Double(year) * 7.0
            return DataPoint(year: year, compound: compound, simple: simple)
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            Chart {
                ForEach(data) { point in
                    LineMark(
                        x: .value("Year", point.year),
                        y: .value("Value", point.compound * progress)
                    )
                    .foregroundStyle(accentColor)
                    .lineStyle(StrokeStyle(lineWidth: 2.5))

                    AreaMark(
                        x: .value("Year", point.year),
                        y: .value("Value", point.compound * progress)
                    )
                    .foregroundStyle(accentColor.opacity(0.12))

                    LineMark(
                        x: .value("Year", point.year),
                        y: .value("Value", point.simple * progress)
                    )
                    .foregroundStyle(ChartInk.tertiary(isDark))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                }
            }
            .chartXAxis {
                AxisMarks(values: [0, 10, 20, 30]) { value in
                    AxisValueLabel {
                        if let v = value.as(Int.self) {
                            Text("Yr \(v)")
                                .font(EcilyDesign.Fonts.display(9, weight: .medium))
                                .foregroundColor(ChartInk.tertiary(isDark))
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text("$\(Int(v))")
                                .font(EcilyDesign.Fonts.display(9, weight: .medium))
                                .foregroundColor(ChartInk.tertiary(isDark))
                        }
                    }
                }
            }
            .frame(height: 180)

            HStack(spacing: 20) {
                legendItem(color: accentColor, label: "Compound Growth", dashed: false)
                legendItem(color: ChartInk.tertiary(isDark), label: "Simple Savings", dashed: true)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8)) {
                progress = 1.0
            }
        }
    }

    private func legendItem(color: Color, label: String, dashed: Bool) -> some View {
        HStack(spacing: 6) {
            if dashed {
                HStack(spacing: 2) {
                    ForEach(0..<3, id: \.self) { _ in
                        Rectangle().fill(color).frame(width: 4, height: 2)
                    }
                }
            } else {
                Rectangle().fill(color).frame(width: 16, height: 2)
            }
            Text(label)
                .font(EcilyDesign.Fonts.display(10, weight: .medium))
                .foregroundColor(ChartInk.secondary(isDark))
        }
    }
}

// MARK: - Budget Pie 50/30/20

struct AnimatedBudgetPieView: View {
    let accentColor: Color
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    @State private var animProgress: Double = 0

    private var segments: [(label: String, pct: Double, color: Color)] {
        [
            ("Needs 50%", 0.50, accentColor),
            ("Wants 30%", 0.30, EcilyDesign.Colors.warning),
            ("Savings 20%", 0.20, EcilyDesign.Colors.mindsetViolet)
        ]
    }

    var body: some View {
        VStack(spacing: 16) {
            Canvas { ctx, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius = min(size.width, size.height) / 2 - 4
                var startAngle: Double = -90

                for (idx, seg) in segments.enumerated() {
                    let sweep = seg.pct * 360 * animProgress
                    let endAngle = startAngle + sweep

                    var path = Path()
                    path.move(to: center)
                    path.addArc(center: center, radius: radius,
                                startAngle: .degrees(startAngle),
                                endAngle: .degrees(endAngle),
                                clockwise: false)
                    path.closeSubpath()

                    ctx.fill(path, with: .color(seg.color.opacity(0.85)))

                    // White separator
                    var sep = Path()
                    sep.move(to: center)
                    sep.addLine(to: CGPoint(
                        x: center.x + radius * cos((endAngle) * .pi / 180),
                        y: center.y + radius * sin((endAngle) * .pi / 180)
                    ))
                    ctx.stroke(sep, with: .color(isDark ? Color.black.opacity(0.3) : Color.white.opacity(0.9)), lineWidth: 2)

                    startAngle = endAngle
                    _ = idx
                }

                // Inner circle cutout — matches the surface in both modes
                var inner = Path()
                inner.addEllipse(in: CGRect(x: center.x - radius * 0.5, y: center.y - radius * 0.5,
                                            width: radius, height: radius))
                ctx.fill(inner, with: .color(isDark ? EcilyDesign.Colors.darkSurface : EcilyDesign.Colors.lightCard))
            }
            .frame(width: 160, height: 160)

            HStack(spacing: 16) {
                ForEach(segments, id: \.label) { seg in
                    HStack(spacing: 5) {
                        Circle().fill(seg.color).frame(width: 8, height: 8)
                        Text(seg.label)
                            .font(EcilyDesign.Fonts.display(11, weight: .medium))
                            .foregroundColor(ChartInk.secondary(isDark))
                    }
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5)) {
                animProgress = 1.0
            }
        }
    }
}

// MARK: - Paycheck Breakdown

struct AnimatedPaycheckView: View {
    let accentColor: Color
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    @State private var animProgress: Double = 0

    private let items: [(String, Double, Color)] = [
        ("Gross Pay", 1.0, EcilyDesign.Colors.success),
        ("Federal Tax (12%)", -0.12, EcilyDesign.Colors.error),
        ("FICA (7.65%)", -0.0765, EcilyDesign.Colors.warning),
        ("State Tax (~3%)", -0.03, EcilyDesign.Colors.mindsetViolet)
    ]

    private var netPercent: Double { 1.0 + items.dropFirst().map(\.1).reduce(0, +) }

    var body: some View {
        VStack(spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                let isGross = idx == 0
                let barWidth = abs(item.1) * animProgress

                HStack(spacing: 10) {
                    Text(item.0)
                        .font(EcilyDesign.Fonts.display(11, weight: .medium))
                        .foregroundColor(ChartInk.secondary(isDark))
                        .frame(width: 120, alignment: .leading)

                    GeometryReader { geo in
                        if isGross {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(item.2.opacity(0.8))
                                .frame(width: geo.size.width * barWidth)
                        } else {
                            HStack {
                                Spacer()
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(item.2.opacity(0.8))
                                    .frame(width: geo.size.width * abs(item.1) * animProgress)
                            }
                        }
                    }
                    .frame(height: 22)

                    Text(isGross ? "+100%" : "\(Int(item.1 * 100))%")
                        .font(EcilyDesign.Fonts.display(10, weight: .bold))
                        .foregroundColor(item.2)
                        .frame(width: 40, alignment: .trailing)
                }
                .animation(.easeInOut(duration: 0.8).delay(Double(idx) * 0.2), value: animProgress)
            }

            Rectangle().fill(ChartInk.border(isDark)).frame(height: 1).padding(.vertical, 4)

            HStack(spacing: 10) {
                Text("Take-Home Pay")
                    .font(EcilyDesign.Fonts.display(13, weight: .black))
                    .foregroundColor(ChartInk.primary(isDark))
                    .frame(width: 120, alignment: .leading)
                Spacer()
                Text("~\(Int(netPercent * 100))%")
                    .font(EcilyDesign.Fonts.display(13, weight: .black))
                    .foregroundColor(accentColor)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2)) {
                animProgress = 1.0
            }
        }
    }
}

// MARK: - Credit Score Arc

struct AnimatedCreditScoreArcView: View {
    let accentColor: Color
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    @State private var scoreProgress: Double = 0

    private let targetScore: Double = 720
    private let minScore: Double = 300
    private let maxScore: Double = 850

    private var sweepFraction: Double {
        (targetScore - minScore) / (maxScore - minScore)
    }

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                // Background arc
                Arc(startAngle: .degrees(150), endAngle: .degrees(30), clockwise: false)
                    .stroke(ChartInk.track(isDark), style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .frame(width: 180, height: 180)

                // Colored score arc (gradient: red → yellow → green)
                Arc(startAngle: .degrees(150),
                    endAngle: .degrees(150 + (240 * sweepFraction * scoreProgress) - 360 * 0),
                    clockwise: false)
                    .stroke(
                        AngularGradient(
                            colors: [EcilyDesign.Colors.error, EcilyDesign.Colors.warning, EcilyDesign.Colors.success],
                            center: .center,
                            startAngle: .degrees(150),
                            endAngle: .degrees(30)
                        ),
                        style: StrokeStyle(lineWidth: 14, lineCap: .round)
                    )
                    .frame(width: 180, height: 180)

                // Score number
                VStack(spacing: 2) {
                    Text("\(Int(minScore + (maxScore - minScore) * sweepFraction * scoreProgress))")
                        .font(EcilyDesign.Fonts.display(36, weight: .black))
                        .foregroundColor(ChartInk.primary(isDark))
                        .monospacedDigit()
                    Text("CREDIT SCORE")
                        .font(EcilyDesign.Fonts.display(9, weight: .black))
                        .foregroundColor(ChartInk.tertiary(isDark))
                        .tracking(2)
                }
            }

            HStack(spacing: 0) {
                ForEach(["Poor\n300", "Fair\n580", "Good\n670", "Very Good\n740", "Excellent\n800"], id: \.self) { label in
                    Text(label)
                        .font(EcilyDesign.Fonts.display(8, weight: .medium))
                        .foregroundColor(ChartInk.tertiary(isDark))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0)) {
                scoreProgress = 1.0
            }
        }
    }
}

private struct Arc: Shape {
    var startAngle: Angle
    var endAngle: Angle
    let clockwise: Bool

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(startAngle.degrees, endAngle.degrees) }
        set { startAngle = .degrees(newValue.first); endAngle = .degrees(newValue.second) }
    }

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.addArc(center: CGPoint(x: rect.midX, y: rect.midY),
                 radius: rect.width / 2,
                 startAngle: startAngle, endAngle: endAngle, clockwise: clockwise)
        return p
    }
}

// MARK: - Stock Market Line

struct AnimatedStockLineView: View {
    let accentColor: Color
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    @State private var trimEnd: Double = 0

    // Realistic S&P 500 shape: volatile, two major crashes, long-run uptrend
    private let points: [CGFloat] = [
        0.38, 0.41, 0.39, 0.43, 0.40, 0.45, 0.42, 0.47, 0.44, 0.49,
        0.46, 0.43, 0.39, 0.34, 0.29, 0.24, 0.21, 0.26, 0.23, 0.28,
        0.32, 0.36, 0.34, 0.39, 0.37, 0.43, 0.41, 0.47, 0.45, 0.51,
        0.49, 0.55, 0.53, 0.58, 0.55, 0.61, 0.59, 0.64, 0.62, 0.66,
        0.63, 0.58, 0.52, 0.46, 0.43, 0.49, 0.54, 0.58, 0.62, 0.67,
        0.71, 0.75, 0.72, 0.77, 0.74, 0.79, 0.76, 0.82, 0.79, 0.84,
        0.81, 0.86, 0.84, 0.89, 0.87, 0.91, 0.89, 0.93, 0.91, 0.95
    ]

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geo in
                ZStack {
                    // Fill
                    Path { path in
                        let w = geo.size.width
                        let h = geo.size.height
                        let step = w / CGFloat(points.count - 1)
                        path.move(to: CGPoint(x: 0, y: h))
                        for (i, p) in points.enumerated() {
                            path.addLine(to: CGPoint(x: CGFloat(i) * step, y: h - p * h * 0.85))
                        }
                        path.addLine(to: CGPoint(x: w, y: h))
                        path.closeSubpath()
                    }
                    .fill(accentColor.opacity(0.1))

                    // Line
                    Path { path in
                        let w = geo.size.width
                        let h = geo.size.height
                        let step = w / CGFloat(points.count - 1)
                        path.move(to: CGPoint(x: 0, y: h - points[0] * h * 0.85))
                        for (i, p) in points.enumerated() {
                            path.addLine(to: CGPoint(x: CGFloat(i) * step, y: h - p * h * 0.85))
                        }
                    }
                    .trim(from: 0, to: trimEnd)
                    .stroke(accentColor, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                }
            }
            .frame(height: 140)

            HStack {
                Text("Time →")
                    .font(EcilyDesign.Fonts.display(9, weight: .medium))
                    .foregroundColor(ChartInk.tertiary(isDark))
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up")
                        .font(EcilyDesign.Fonts.display(9, weight: .bold))
                        .foregroundColor(accentColor)
                    Text("+\(Int(90 * trimEnd))%")
                        .font(EcilyDesign.Fonts.display(11, weight: .black))
                        .foregroundColor(accentColor)
                        .monospacedDigit()
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0)) {
                trimEnd = 1.0
            }
        }
    }
}

// MARK: - Tax Breakdown

struct AnimatedTaxBreakdownView: View {
    let accentColor: Color
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    @State private var animProgress: Double = 0

    private let brackets: [(String, Double, Color)] = [
        ("10% bracket\n$0 – $11,600", 0.10, EcilyDesign.Colors.success),
        ("12% bracket\n$11,600 – $47,150", 0.12, EcilyDesign.Colors.success),
        ("22% bracket\n$47,150 – $100,525", 0.22, EcilyDesign.Colors.warning),
        ("24% bracket\n$100,525+", 0.24, EcilyDesign.Colors.error)
    ]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(Array(brackets.enumerated()), id: \.offset) { idx, b in
                HStack(spacing: 10) {
                    Text(b.0)
                        .font(EcilyDesign.Fonts.display(9, weight: .medium))
                        .foregroundColor(ChartInk.secondary(isDark))
                        .frame(width: 110, alignment: .leading)
                        .multilineTextAlignment(.leading)

                    GeometryReader { geo in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(b.2.opacity(0.75))
                            .frame(width: geo.size.width * b.1 * 4 * animProgress)
                    }
                    .frame(height: 20)

                    Text("\(Int(b.1 * 100))%")
                        .font(EcilyDesign.Fonts.display(10, weight: .bold))
                        .foregroundColor(b.2)
                        .frame(width: 30, alignment: .trailing)
                }
                .animation(.easeInOut(duration: 0.6).delay(Double(idx) * 0.2), value: animProgress)
            }

            Text("Marginal rate ≠ what you pay on ALL income")
                .font(EcilyDesign.Fonts.display(9, weight: .medium))
                .foregroundColor(ChartInk.tertiary(isDark))
                .padding(.top, 6)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.4)) {
                animProgress = 1.0
            }
        }
    }
}

// MARK: - Debt Trap

struct AnimatedDebtTrapView: View {
    let accentColor: Color
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    @State private var animProgress: Double = 0

    var body: some View {
        VStack(spacing: 12) {
            Chart {
                let months = 0...36
                ForEach(months, id: \.self) { month in
                    let balance = 1000.0 * pow(1 + 0.24/12, Double(month)) - (25 * Double(month))
                    let safe = max(0, balance)
                    LineMark(
                        x: .value("Month", month),
                        y: .value("Balance", safe * animProgress + (1 - animProgress) * 1000)
                    )
                    .foregroundStyle(EcilyDesign.Colors.error)
                    .lineStyle(StrokeStyle(lineWidth: 2.5))
                }
            }
            .chartXAxisLabel("Months of minimum payments")
            .chartYAxisLabel("Balance ($)")
            .chartXAxis {
                AxisMarks(values: [0, 12, 24, 36]) { v in
                    AxisValueLabel {
                        if let i = v.as(Int.self) {
                            Text("Mo \(i)")
                                .font(EcilyDesign.Fonts.display(9))
                                .foregroundColor(ChartInk.tertiary(isDark))
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks { v in
                    AxisValueLabel {
                        if let d = v.as(Double.self) {
                            Text("$\(Int(d))")
                                .font(EcilyDesign.Fonts.display(9))
                                .foregroundColor(ChartInk.tertiary(isDark))
                        }
                    }
                }
            }
            .frame(height: 150)

            Text("$1,000 debt at 24% APR — minimum payments only")
                .font(EcilyDesign.Fonts.display(10, weight: .medium))
                .foregroundColor(ChartInk.tertiary(isDark))
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8)) {
                animProgress = 1.0
            }
        }
    }
}

// MARK: - Savings Goal Bar

struct AnimatedSavingsGoalView: View {
    let accentColor: Color
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    @State private var animProgress: Double = 0

    var body: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Emergency Fund Goal")
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(ChartInk.primary(isDark))
                    Spacer()
                    Text("$\(Int(1500 * animProgress)) / $3,000")
                        .font(EcilyDesign.Fonts.display(12, weight: .black))
                        .foregroundColor(accentColor)
                        .monospacedDigit()
                }

                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(ChartInk.track(isDark))
                        .frame(height: 20)

                    RoundedRectangle(cornerRadius: 8)
                        .fill(LinearGradient(colors: [accentColor, accentColor.opacity(0.7)],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(20, 200 * animProgress * 0.5), height: 20)
                }
            }

            HStack(spacing: 24) {
                statChip(label: "Month 1", value: "$150", color: accentColor)
                Image(systemName: "arrow.right")
                    .foregroundColor(ChartInk.tertiary(isDark))
                    .font(EcilyDesign.Fonts.display(12))
                statChip(label: "Month 12", value: "$1,800", color: accentColor)
                Image(systemName: "arrow.right")
                    .foregroundColor(ChartInk.tertiary(isDark))
                    .font(EcilyDesign.Fonts.display(12))
                statChip(label: "Month 20", value: "Goal!", color: accentColor)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5)) {
                animProgress = 1.0
            }
        }
    }

    private func statChip(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(EcilyDesign.Fonts.display(12, weight: .black))
                .foregroundColor(color)
            Text(label)
                .font(EcilyDesign.Fonts.display(9, weight: .medium))
                .foregroundColor(ChartInk.tertiary(isDark))
        }
    }
}

// MARK: - Needs vs Wants

struct AnimatedNeedsWantsView: View {
    let accentColor: Color
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    @State private var animProgress: Double = 0

    private let needs: [(icon: String, label: String)] = [
        ("fork.knife", "Food"), ("house.fill", "Rent"), ("bus.fill", "Transport"),
        ("pills.fill", "Medicine"), ("bolt.fill", "Utilities")
    ]
    private let wants: [(icon: String, label: String)] = [
        ("shoe.2.fill", "New Shoes"), ("iphone", "New Phone"), ("gamecontroller.fill", "Gaming"),
        ("cup.and.saucer.fill", "Starbucks"), ("music.note", "Concerts")
    ]

    var body: some View {
        HStack(spacing: 12) {
            categoryColumn(title: "NEEDS", icon: "checkmark.circle.fill", items: needs, color: EcilyDesign.Colors.success)
            categoryColumn(title: "WANTS", icon: "star.circle.fill", items: wants, color: EcilyDesign.Colors.warning)
        }
        .opacity(animProgress)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8)) {
                animProgress = 1.0
            }
        }
    }

    private func categoryColumn(title: String, icon: String, items: [(icon: String, label: String)], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(EcilyDesign.Fonts.sans(12, weight: .bold))
                    .foregroundColor(color)
                Text(title)
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .foregroundColor(color)
                    .tracking(2)
            }

            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                    HStack(spacing: 6) {
                        Image(systemName: item.icon)
                            .font(EcilyDesign.Fonts.sans(12, weight: .semibold))
                            .foregroundColor(color.opacity(0.8))
                        Text(item.label)
                            .font(EcilyDesign.Fonts.display(11, weight: .medium))
                            .foregroundColor(ChartInk.secondary(isDark))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(color.opacity(0.08))
                    )
                    .opacity(animProgress)
                    .animation(.easeOut(duration: 0.4).delay(Double(idx) * 0.12), value: animProgress)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Interest Rate Comparison

struct AnimatedInterestRateView: View {
    let accentColor: Color
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    @State private var animProgress: Double = 0

    private let rates: [(String, Double, Color, String)] = [
        ("Mortgage (home)", 0.065, EcilyDesign.Colors.success, "Good debt"),
        ("Student Loan", 0.055, EcilyDesign.Colors.success, "Depends"),
        ("Car Loan", 0.085, EcilyDesign.Colors.warning, "Be careful"),
        ("Credit Card", 0.240, EcilyDesign.Colors.error, "Danger zone"),
        ("Payday Loan", 3.91, EcilyDesign.Colors.error, "TRAP")
    ]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(Array(rates.enumerated()), id: \.offset) { idx, r in
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(r.0)
                            .font(EcilyDesign.Fonts.display(10, weight: .bold))
                            .foregroundColor(ChartInk.primary(isDark))
                        Text(r.3)
                            .font(EcilyDesign.Fonts.display(9))
                            .foregroundColor(ChartInk.tertiary(isDark))
                    }
                    .frame(width: 110, alignment: .leading)

                    GeometryReader { geo in
                        let maxRate = 1.0
                        let normalized = min(r.1, maxRate) / maxRate
                        RoundedRectangle(cornerRadius: 4)
                            .fill(r.2.opacity(0.8))
                            .frame(width: geo.size.width * normalized * animProgress)
                    }
                    .frame(height: 18)

                    Text("\(Int(r.1 * 100))%")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundColor(r.2)
                        .frame(width: 40, alignment: .trailing)
                }
                .animation(.easeInOut(duration: 0.7).delay(Double(idx) * 0.15), value: animProgress)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5)) {
                animProgress = 1.0
            }
        }
    }
}

// MARK: - Visual Dispatcher

struct LessonVisualView: View {
    let visualType: LessonVisualType
    let accentColor: Color
    let caption: String
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        VStack(spacing: 12) {
            Group {
                switch visualType {
                case .compoundGrowth:
                    AnimatedCompoundGrowthView(accentColor: accentColor)
                case .budgetPie503020:
                    AnimatedBudgetPieView(accentColor: accentColor)
                case .paycheckBreakdown:
                    AnimatedPaycheckView(accentColor: accentColor)
                case .creditScoreArc:
                    AnimatedCreditScoreArcView(accentColor: accentColor)
                case .stockMarketLine:
                    AnimatedStockLineView(accentColor: accentColor)
                case .taxBreakdown:
                    AnimatedTaxBreakdownView(accentColor: accentColor)
                case .debtTrap:
                    AnimatedDebtTrapView(accentColor: accentColor)
                case .savingsGoal:
                    AnimatedSavingsGoalView(accentColor: accentColor)
                case .needsVsWants:
                    AnimatedNeedsWantsView(accentColor: accentColor)
                case .interestRate:
                    AnimatedInterestRateView(accentColor: accentColor)
                case .inflationErosion:
                    AnimatedInflationView(accentColor: accentColor)
                }
            }

            Text(caption)
                .font(EcilyDesign.Fonts.display(11, weight: .medium))
                .foregroundColor(ChartInk.tertiary(isDark))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isDark ? Color.white.opacity(0.04) : Color.black.opacity(0.03))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(accentColor.opacity(0.12), lineWidth: 1))
        )
    }
}

// MARK: - Inflation Erosion

struct AnimatedInflationView: View {
    let accentColor: Color
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    @State private var animProgress: Double = 0

    var body: some View {
        VStack(spacing: 12) {
            Chart {
                ForEach(0..<31, id: \.self) { year in
                    let cashValue = 100.0 * pow(0.97, Double(year)) * animProgress + (1.0 - animProgress) * 100.0
                    let investedValue = 100.0 * pow(1.07, Double(year)) * animProgress + (1.0 - animProgress) * 100.0

                    LineMark(x: .value("Year", year), y: .value("$", cashValue))
                        .foregroundStyle(EcilyDesign.Colors.error)

                    LineMark(x: .value("Year", year), y: .value("$", investedValue))
                        .foregroundStyle(accentColor)
                }
            }
            .chartXAxis {
                AxisMarks(values: [0, 10, 20, 30]) { v in
                    AxisValueLabel {
                        if let i = v.as(Int.self) {
                            Text("Yr \(i)")
                                .font(EcilyDesign.Fonts.display(9))
                                .foregroundColor(ChartInk.tertiary(isDark))
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks { v in
                    AxisValueLabel {
                        if let d = v.as(Double.self) {
                            Text("$\(Int(d))")
                                .font(EcilyDesign.Fonts.display(9))
                                .foregroundColor(ChartInk.tertiary(isDark))
                        }
                    }
                }
            }
            .frame(height: 150)

            HStack(spacing: 16) {
                HStack(spacing: 5) {
                    Rectangle().fill(accentColor).frame(width: 16, height: 2)
                    Text("Invested (7%)")
                        .font(EcilyDesign.Fonts.display(10))
                        .foregroundColor(ChartInk.secondary(isDark))
                }
                HStack(spacing: 5) {
                    Rectangle().fill(EcilyDesign.Colors.error).frame(width: 16, height: 2)
                    Text("Cash (-3% inflation)")
                        .font(EcilyDesign.Fonts.display(10))
                        .foregroundColor(ChartInk.secondary(isDark))
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8)) { animProgress = 1.0 }
        }
    }
}
