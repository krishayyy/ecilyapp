// LessonSimulators.swift
// ecily — Premium interactive financial lesson simulators

import SwiftUI
import Charts

// MARK: - Launcher

struct SimulatorLauncher: View {
    let simulatorID: String
    @Environment(\.dismiss) var dismiss
    var body: some View {
        switch simulatorID {
        case "paycheck":  PaycheckCalculatorView()
        case "compound":  CompoundInterestView()
        case "credit":    CreditScoreSimulatorView()
        case "loan":      LoanAmortizationView()
        default:          Text("Coming soon").foregroundColor(.white)
        }
    }
}

// MARK: - Simulator 1: Paycheck Calculator

struct PaycheckCalculatorView: View {
    /// True when hosted inside a lesson beat — the beat owns the title/close
    /// chrome, so the simulator's own header (and its dismiss) is hidden.
    var isEmbedded: Bool = false
    @Environment(\.dismiss) var dismiss
    @State private var hourlyWage: Double = 15
    @State private var hoursPerWeek: Double = 20
    @State private var stateTaxRate: Double = 0.05
    @State private var federalTaxRate: Double = 0.12
    @State private var factIndex: Int = 0

    private let ficaRate: Double = 0.0765
    private let facts = [
        "Your employer matches your FICA contribution — they pay another 7.65% on top.",
        "Federal withholding is an estimate; you settle up when you file taxes each April.",
        "Pre-tax benefits like a 401(k) reduce your taxable income before taxes are applied."
    ]

    private var grossWeekly: Double { hourlyWage * hoursPerWeek }
    private var federal: Double { grossWeekly * federalTaxRate }
    private var state: Double { grossWeekly * stateTaxRate }
    private var fica: Double { grossWeekly * ficaRate }
    private var netWeekly: Double { grossWeekly - federal - state - fica }
    private var annualNet: Double { netWeekly * 52 }

    private var slices: [(Double, Color)] {
        let total = grossWeekly
        guard total > 0 else { return [] }
        return [
            (netWeekly / total, EcilyDesign.Colors.success),
            (federal / total, EcilyDesign.Colors.error),
            (state / total, EcilyDesign.Colors.warning),
            (fica / total, EcilyDesign.Colors.xpBlue)
        ]
    }

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()   // Simulators are intentionally always-dark immersive surfaces
            ScrollView {
                VStack(spacing: EcilyDesign.Spacing.md) {
                    if !isEmbedded {
                        SimulatorHeader(title: "Paycheck Calculator", dismiss: dismiss)
                    }

                    // Sliders
                    SimCard {
                        VStack(spacing: EcilyDesign.Spacing.md) {
                            SimSlider(label: "Hourly Wage", value: $hourlyWage, range: 7.25...50, format: "$%.2f")
                            SimSlider(label: "Hours/Week", value: $hoursPerWeek, range: 5...60, format: "%.0f hrs")
                            SimSlider(label: "Federal Tax", value: $federalTaxRate, range: 0.10...0.37, format: "%.0f%%", scale: 100)
                            SimSlider(label: "State Tax", value: $stateTaxRate, range: 0...0.13, format: "%.1f%%", scale: 100)
                        }
                    }

                    // Donut chart + breakdown
                    SimCard {
                        HStack(spacing: EcilyDesign.Spacing.lg) {
                            DonutChart(slices: slices, size: 110)
                            VStack(alignment: .leading, spacing: 6) {
                                PayRow(label: "Gross", value: grossWeekly, color: .white)
                                PayRow(label: "Federal", value: -federal, color: EcilyDesign.Colors.error)
                                PayRow(label: "State", value: -state, color: EcilyDesign.Colors.warning)
                                PayRow(label: "FICA", value: -fica, color: EcilyDesign.Colors.xpBlue)
                                Divider().background(EcilyDesign.Colors.darkBorder)
                                PayRow(label: "Take-Home", value: netWeekly, color: EcilyDesign.Colors.success)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    // Big net
                    SimCard {
                        VStack(spacing: 4) {
                            Text("Annual Take-Home")
                                .font(EcilyDesign.Fonts.body(13))
                                .foregroundColor(.white.opacity(0.6))
                            Text(annualNet, format: .currency(code: "USD").precision(.fractionLength(0)))
                                .font(EcilyDesign.Fonts.display(36))
                                .foregroundColor(EcilyDesign.Colors.success)
                                .contentTransition(.numericText())
                                .animation(.spring(response: 0.4), value: annualNet)
                        }
                        .frame(maxWidth: .infinity)
                    }

                    // Fact card
                    SimCard {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "lightbulb.fill")
                                .font(.title3)
                                .foregroundColor(EcilyDesign.Colors.gold)
                            Text(facts[factIndex])
                                .font(EcilyDesign.Fonts.body(13))
                                .foregroundColor(.white.opacity(0.85))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .onTapGesture { withAnimation { factIndex = (factIndex + 1) % facts.count } }
                    }
                }
                .padding(EcilyDesign.Spacing.md)
            }
        }
        // Canvas is always-dark, so pin the scheme — adaptive chrome (SimCard,
        // SimSlider, SimulatorHeader) then agrees with it in light mode too.
        .environment(\.colorScheme, .dark)
    }
}

// MARK: - Simulator 2: Compound Interest

struct CompoundInterestView: View {
    /// True when hosted inside a lesson beat — hides the duplicate header chrome.
    var isEmbedded: Bool = false
    @Environment(\.dismiss) var dismiss
    @State private var principal: Double = 1000
    @State private var monthly: Double = 100
    @State private var rate: Double = 0.07
    @State private var years: Double = 10

    private var result: (balance: Double, contributed: Double, interest: Double) {
        let r = rate / 12
        let n = Int(years) * 12
        var bal = principal
        var contrib = principal
        for _ in 0..<n {
            bal = bal * (1 + r) + monthly
            contrib += monthly
        }
        return (bal, contrib, max(0, bal - contrib))
    }

    private var chartData: [(year: Int, interest: Double, contributions: Double)] {
        let r = rate / 12
        var bal = principal
        var contrib = principal
        var data: [(Int, Double, Double)] = [(0, 0, principal)]
        for m in 1...(Int(years) * 12) {
            bal = bal * (1 + r) + monthly
            contrib += monthly
            if m % 12 == 0 { data.append((m / 12, max(0, bal - contrib), contrib)) }
        }
        return data
    }

    private var ruleOf72: Double { rate > 0 ? 72 / (rate * 100) : 0 }

    private var at16: Double {
        let r = rate / 12; let n = 9 * 12 // invest for 9 extra years (age 16–25)
        var bal = principal
        for _ in 0..<n { bal = bal * (1 + r) + monthly }
        let extraN = Int(years) * 12
        for _ in 0..<extraN { bal = bal * (1 + r) + monthly }
        return bal
    }

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()   // Simulators are intentionally always-dark immersive surfaces
            ScrollView {
                VStack(spacing: EcilyDesign.Spacing.md) {
                    if !isEmbedded {
                        SimulatorHeader(title: "Compound Interest", dismiss: dismiss)
                    }
                    SimCard {
                        VStack(spacing: EcilyDesign.Spacing.md) {
                            SimSlider(label: "Starting $", value: $principal, range: 100...10000, step: 100, format: "$%.0f")
                            SimSlider(label: "Monthly +", value: $monthly, range: 0...500, step: 10, format: "$%.0f")
                            SimSlider(label: "Annual Rate", value: $rate, range: 0.01...0.15, step: 0.005, format: "%.1f%%", scale: 100)
                            SimSlider(label: "Years", value: $years, range: 1...40, step: 1, format: "%.0f yrs")
                        }
                    }

                    // Big balance
                    SimCard {
                        VStack(spacing: 4) {
                            Text("End Balance")
                                .font(EcilyDesign.Fonts.body(13)).foregroundColor(.white.opacity(0.6))
                            Text(result.balance, format: .currency(code: "USD").precision(.fractionLength(0)))
                                .font(EcilyDesign.Fonts.display(36))
                                .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                                .contentTransition(.numericText())
                                .animation(.spring(response: 0.4), value: result.balance)
                            // Split bar
                            GeometryReader { geo in
                                HStack(spacing: 2) {
                                    let total = result.balance
                                    let cFrac = total > 0 ? result.contributed / total : 1
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(EcilyDesign.Colors.xpBlue)
                                        .frame(width: geo.size.width * cFrac)
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(EcilyDesign.Colors.wallStreetGreen)
                                }
                                .frame(height: 10)
                            }
                            .frame(height: 10)
                            HStack {
                                Label(String(format: "$%.0f contributed", result.contributed), systemImage: "square.fill")
                                    .foregroundColor(EcilyDesign.Colors.xpBlue)
                                Spacer()
                                Label(String(format: "$%.0f interest", result.interest), systemImage: "square.fill")
                                    .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                            }
                            .font(EcilyDesign.Fonts.body(11))
                        }
                        .frame(maxWidth: .infinity)
                    }

                    // Chart
                    SimCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Growth Over Time")
                                .font(EcilyDesign.Fonts.body(13, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                            Chart {
                                ForEach(chartData, id: \.year) { d in
                                    LineMark(x: .value("Year", d.year),
                                             y: .value("Balance", d.contributions + d.interest))
                                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                                        .lineStyle(StrokeStyle(lineWidth: 2))
                                    LineMark(x: .value("Year", d.year),
                                             y: .value("Contrib", d.contributions))
                                        .foregroundStyle(EcilyDesign.Colors.xpBlue.opacity(0.7))
                                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                                }
                            }
                            .chartXAxis {
                                AxisMarks(values: .automatic) {
                                    AxisValueLabel().foregroundStyle(Color.white.opacity(0.5))
                                }
                            }
                            .chartYAxis {
                                AxisMarks(values: .automatic) {
                                    AxisValueLabel(format: .currency(code: "USD").precision(.fractionLength(0)))
                                        .foregroundStyle(Color.white.opacity(0.5))
                                }
                            }
                            .frame(height: 160)
                        }
                    }

                    // Rule of 72 + age comparison
                    HStack(spacing: EcilyDesign.Spacing.sm) {
                        SimCard {
                            VStack(spacing: 4) {
                                Text("Rule of 72").font(EcilyDesign.Fonts.body(11)).foregroundColor(.white.opacity(0.5))
                                Text(String(format: "%.1f yrs", ruleOf72))
                                    .font(EcilyDesign.Fonts.display(22)).foregroundColor(EcilyDesign.Colors.gold)
                                Text("to double").font(EcilyDesign.Fonts.body(10)).foregroundColor(.white.opacity(0.4))
                            }.frame(maxWidth: .infinity)
                        }
                        SimCard {
                            VStack(spacing: 4) {
                                Text("Start at 16").font(EcilyDesign.Fonts.body(11)).foregroundColor(.white.opacity(0.5))
                                Text(at16, format: .currency(code: "USD").precision(.fractionLength(0)))
                                    .font(EcilyDesign.Fonts.display(18)).foregroundColor(EcilyDesign.Colors.success)
                                Text("vs starting at 25").font(EcilyDesign.Fonts.body(10)).foregroundColor(.white.opacity(0.4))
                            }.frame(maxWidth: .infinity)
                        }
                    }
                }
                .padding(EcilyDesign.Spacing.md)
            }
        }
        // Pin dark — the canvas never adapts, so the chrome shouldn't either.
        .environment(\.colorScheme, .dark)
    }
}

// MARK: - Simulator 3: Credit Score

struct CreditScoreSimulatorView: View {
    /// True when hosted inside a lesson beat — hides the duplicate header chrome.
    var isEmbedded: Bool = false
    @Environment(\.dismiss) var dismiss
    @State private var paymentHistory: Int = 0       // 0=ontime, 1=sometimes, 2=often
    @State private var utilization: Int = 0           // 0=<30, 1=30-50, 2=>50
    @State private var historyLength: Int = 0          // 0=5+, 1=2-5, 2=<2
    @State private var creditMix: Int = 0              // 0=diverse, 1=cards only, 2=none
    @State private var newCredit: Int = 0              // 0=none, 1=1-2, 2=3+

    private var score: Int {
        var s = 850
        s -= [0, 80, 175][paymentHistory]
        s -= [0, 60, 120][utilization]
        s -= [0, 25, 55][historyLength]
        s -= [0, 15, 25][creditMix]
        s -= [0, 20, 45][newCredit]
        return max(300, s)
    }

    private var scoreColor: Color {
        switch score {
        case 740...: return EcilyDesign.Colors.success
        case 670...: return EcilyDesign.Colors.gold
        case 580...: return EcilyDesign.Colors.warning
        default: return EcilyDesign.Colors.error
        }
    }

    private var scoreLabel: String {
        switch score {
        case 800...: return "Exceptional"
        case 740...: return "Very Good"
        case 670...: return "Good"
        case 580...: return "Fair"
        default: return "Poor"
        }
    }

    private var unlock: String {
        switch score {
        case 750...: return "Qualify for the best mortgage rates"
        case 700...: return "Most credit cards & auto loans approved"
        case 650...: return "Basic cards approved, higher rates"
        case 600...: return "Secured cards only, deposits required"
        default: return "Difficulty getting approved for most credit"
        }
    }

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()   // Simulators are intentionally always-dark immersive surfaces
            ScrollView {
                VStack(spacing: EcilyDesign.Spacing.md) {
                    if !isEmbedded {
                        SimulatorHeader(title: "Credit Score", dismiss: dismiss)
                    }
                    SimCard {
                        VStack(spacing: 8) {
                            CreditGauge(score: score, color: scoreColor)
                            Text(scoreLabel).font(EcilyDesign.Fonts.display(20)).foregroundColor(scoreColor)
                            HStack(spacing: 5) {
                                Image(systemName: "lock.open.fill")
                                    .font(EcilyDesign.Fonts.body(11))
                                    .foregroundColor(.white.opacity(0.55))
                                Text(unlock).font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.7))
                            }
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .animation(.spring(response: 0.5), value: score)
                    }
                    SimCard {
                        VStack(spacing: EcilyDesign.Spacing.sm) {
                            CreditFactor(label: "Payment History", weight: "35%",
                                         options: ["On time", "Sometimes late", "Often late"],
                                         selection: $paymentHistory)
                            CreditFactor(label: "Credit Utilization", weight: "30%",
                                         options: ["< 30%", "30–50%", "> 50%"],
                                         selection: $utilization)
                            CreditFactor(label: "History Length", weight: "15%",
                                         options: ["5+ yrs", "2–5 yrs", "< 2 yrs"],
                                         selection: $historyLength)
                            CreditFactor(label: "Credit Mix", weight: "10%",
                                         options: ["Diverse", "Cards only", "None"],
                                         selection: $creditMix)
                            CreditFactor(label: "New Credit", weight: "10%",
                                         options: ["None", "1–2 new", "3+ new"],
                                         selection: $newCredit)
                        }
                    }
                }
                .padding(EcilyDesign.Spacing.md)
            }
        }
        // Pin dark — the canvas never adapts, so the chrome shouldn't either.
        .environment(\.colorScheme, .dark)
    }
}

// MARK: - Simulator 4: Loan Amortization

struct LoanAmortizationView: View {
    /// True when hosted inside a lesson beat — hides the duplicate header chrome.
    var isEmbedded: Bool = false
    @Environment(\.dismiss) var dismiss
    @State private var loanAmount: Double = 25000
    @State private var annualRate: Double = 0.06
    @State private var termYears: Double = 5

    private var monthly: Double {
        let r = annualRate / 12
        let n = termYears * 12
        guard r > 0 else { return loanAmount / n }
        return loanAmount * (r * pow(1 + r, n)) / (pow(1 + r, n) - 1)
    }
    private var totalPaid: Double { monthly * termYears * 12 }
    private var totalInterest: Double { totalPaid - loanAmount }
    private var month1Interest: Double { loanAmount * annualRate / 12 }
    private var month1Principal: Double { monthly - month1Interest }

    private struct AmortPoint: Identifiable {
        let id: Int; let principalFrac: Double
    }

    private var amortData: [AmortPoint] {
        let r = annualRate / 12
        var bal = loanAmount
        let n = Int(termYears * 12)
        return (0..<n).map { i in
            let interest = bal * r
            let principal = min(monthly - interest, bal)
            bal -= principal
            return AmortPoint(id: i + 1, principalFrac: monthly > 0 ? principal / monthly : 0)
        }
    }

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()   // Simulators are intentionally always-dark immersive surfaces
            ScrollView {
                VStack(spacing: EcilyDesign.Spacing.md) {
                    if !isEmbedded {
                        SimulatorHeader(title: "Loan Amortization", dismiss: dismiss)
                    }
                    SimCard {
                        VStack(spacing: EcilyDesign.Spacing.md) {
                            SimSlider(label: "Loan Amount", value: $loanAmount, range: 1000...500000, step: 500, format: "$%.0f")
                            SimSlider(label: "Interest Rate", value: $annualRate, range: 0.01...0.30, step: 0.0025, format: "%.2f%%", scale: 100)
                            SimSlider(label: "Term", value: $termYears, range: 1...30, step: 1, format: "%.0f yrs")
                        }
                    }
                    SimCard {
                        VStack(spacing: 10) {
                            HStack {
                                StatBadge(label: "Monthly Payment", value: monthly, color: EcilyDesign.Colors.gold)
                                StatBadge(label: "Total Paid", value: totalPaid, color: .white)
                            }
                            StatBadge(label: "Total Interest (cost of debt)", value: totalInterest, color: EcilyDesign.Colors.error)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    SimCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Principal vs Interest Per Payment")
                                .font(EcilyDesign.Fonts.body(13, weight: .semibold)).foregroundColor(.white.opacity(0.7))
                            Canvas { ctx, size in
                                let count = amortData.count
                                guard count > 0 else { return }
                                let w = size.width / CGFloat(count)
                                for (i, point) in amortData.enumerated() {
                                    let pFrac = min(max(point.principalFrac, 0), 1)
                                    let iFrac = 1 - pFrac
                                    let x = CGFloat(i) * w
                                    let pHeight = size.height * CGFloat(pFrac)
                                    let iHeight = size.height * CGFloat(iFrac)
                                    // interest (red on top)
                                    ctx.fill(Path(CGRect(x: x + 1, y: 0, width: max(w - 2, 1), height: iHeight)),
                                             with: .color(EcilyDesign.Colors.error.opacity(0.75)))
                                    // principal (green on bottom)
                                    ctx.fill(Path(CGRect(x: x + 1, y: iHeight, width: max(w - 2, 1), height: pHeight)),
                                             with: .color(EcilyDesign.Colors.success.opacity(0.8)))
                                }
                            }
                            .frame(height: 120)
                            .clipShape(RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm))
                            HStack {
                                Label("Interest", systemImage: "square.fill").foregroundColor(EcilyDesign.Colors.error)
                                Label("Principal", systemImage: "square.fill").foregroundColor(EcilyDesign.Colors.success)
                                Spacer()
                            }.font(EcilyDesign.Fonts.body(11))
                        }
                    }
                    SimCard {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "pin.fill")
                                .font(.title3)
                                .foregroundColor(EcilyDesign.Colors.periwinkle)
                            Text(String(format: "In month 1, $%.0f goes to interest and only $%.0f reduces your balance.", month1Interest, month1Principal))
                                .font(EcilyDesign.Fonts.body(13)).foregroundColor(.white.opacity(0.85))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(EcilyDesign.Spacing.md)
            }
        }
        // Pin dark — the canvas never adapts, so the chrome shouldn't either.
        .environment(\.colorScheme, .dark)
    }
}

// MARK: - Shared Sub-components

// MARK: - Adaptive color helpers (shared across all simulators)

enum SimPalette {
    static func bg(_ isDark: Bool) -> Color    { isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase }
    static func card(_ isDark: Bool) -> Color  { isDark ? EcilyDesign.Colors.darkCard : Color.white }
    static func border(_ isDark: Bool) -> Color { isDark ? EcilyDesign.Colors.darkBorder : EcilyDesign.Colors.lightBorder }
    static func textPrimary(_ isDark: Bool) -> Color   { isDark ? Color.white : Color(hex: "#1A1A1A") }
    static func textSecondary(_ isDark: Bool, opacity: Double = 0.7) -> Color {
        isDark ? Color.white.opacity(opacity) : Color(hex: "#1A1A1A").opacity(opacity * 0.85)
    }
}

struct SimulatorHeader: View {
    let title: String; let dismiss: DismissAction
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    var body: some View {
        HStack {
            Text(title).font(EcilyDesign.Fonts.display(22)).foregroundColor(SimPalette.textPrimary(isDark))
            Spacer()
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2).foregroundColor(SimPalette.textSecondary(isDark, opacity: 0.5))
            }
            .accessibilityLabel("Close simulator")
        }
    }
}

struct SimCard<Content: View>: View {
    @ViewBuilder let content: Content
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    var body: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.sm) { content }
            .padding(EcilyDesign.Spacing.md)
            .background(SimPalette.card(isDark))
            .cornerRadius(EcilyDesign.Radius.md)
            .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .stroke(SimPalette.border(isDark), lineWidth: 1))
            .shadow(color: isDark ? .clear : Color.black.opacity(0.04), radius: 8, y: 2)
    }
}

struct SimSlider: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    var step: Double = 0
    let format: String
    var scale: Double = 1.0

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        VStack(spacing: 2) {
            HStack {
                Text(label).font(EcilyDesign.Fonts.body(13)).foregroundColor(SimPalette.textSecondary(isDark))
                Spacer()
                Text(String(format: format, value * scale))
                    .font(EcilyDesign.Fonts.mono(13)).foregroundColor(EcilyDesign.Colors.gold)
            }
            if step > 0 {
                Slider(value: $value, in: range, step: step)
                    .tint(EcilyDesign.Colors.gold)
            } else {
                Slider(value: $value, in: range)
                    .tint(EcilyDesign.Colors.gold)
            }
        }
    }
}

private struct PayRow: View {
    let label: String; let value: Double; let color: Color
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    var body: some View {
        HStack {
            Text(label).font(EcilyDesign.Fonts.body(12)).foregroundColor(SimPalette.textSecondary(isDark, opacity: 0.65))
            Spacer()
            Text(value, format: .currency(code: "USD").precision(.fractionLength(2)))
                .font(EcilyDesign.Fonts.mono(12)).foregroundColor(color)
        }
    }
}

private struct DonutChart: View {
    let slices: [(Double, Color)]; let size: CGFloat
    var body: some View {
        Canvas { ctx, canvasSize in
            let center = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
            let r = min(canvasSize.width, canvasSize.height) / 2 - 4
            let inner = r * 0.58
            var startAngle = Angle(degrees: -90)
            for (fraction, color) in slices {
                guard fraction > 0 else { continue }
                let end = startAngle + .degrees(360 * fraction)
                var path = Path()
                path.addArc(center: center, radius: r, startAngle: startAngle, endAngle: end, clockwise: false)
                path.addArc(center: center, radius: inner, startAngle: end, endAngle: startAngle, clockwise: true)
                path.closeSubpath()
                ctx.fill(path, with: .color(color))
                startAngle = end
            }
        }
        .frame(width: size, height: size)
    }
}

private struct CreditGauge: View {
    let score: Int; let color: Color
    private let minScore: Double = 300; private let maxScore: Double = 850
    var angle: Double { ((Double(score) - minScore) / (maxScore - minScore)) * 180 - 90 }
    var body: some View {
        ZStack {
            Canvas { ctx, size in
                let cx = size.width / 2; let cy = size.height * 0.85
                let r = min(cx, cy) - 8
                let bands: [(Color, Double, Double)] = [
                    (EcilyDesign.Colors.error,   -90, -54),
                    (EcilyDesign.Colors.warning,  -54,  -9),
                    (EcilyDesign.Colors.gold,       -9,  27),
                    (Color(hex: "#14B8A6"),           27,  63),
                    (EcilyDesign.Colors.success,    63,  90)
                ]
                for (c, s, e) in bands {
                    var p = Path()
                    p.addArc(center: CGPoint(x: cx, y: cy), radius: r,
                             startAngle: .degrees(s), endAngle: .degrees(e), clockwise: false)
                    ctx.stroke(p, with: .color(c), style: StrokeStyle(lineWidth: 14, lineCap: .round))
                }
                // needle
                let rad = (angle - 90) * Double.pi / 180
                let nx = cx + cos(rad) * (r - 10)
                let ny = cy + sin(rad) * (r - 10)
                var needle = Path()
                needle.move(to: CGPoint(x: cx, y: cy))
                needle.addLine(to: CGPoint(x: nx, y: ny))
                ctx.stroke(needle, with: .color(.white), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            }
            .frame(width: 200, height: 110)
            VStack(spacing: 2) {
                Spacer()
                Text("\(score)").font(EcilyDesign.Fonts.display(32)).foregroundColor(color)
            }.frame(height: 110)
        }
    }
}

private struct CreditFactor: View {
    let label: String; let weight: String
    let options: [String]
    @Binding var selection: Int
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label).font(EcilyDesign.Fonts.body(13, weight: .semibold)).foregroundColor(.white)
                Spacer()
                Text(weight).font(EcilyDesign.Fonts.mono(11)).foregroundColor(EcilyDesign.Colors.gold)
            }
            HStack(spacing: 6) {
                ForEach(0..<options.count, id: \.self) { i in
                    Button {
                        withAnimation(.spring(response: 0.3)) { selection = i }
                    } label: {
                        Text(options[i]).font(EcilyDesign.Fonts.body(11))
                            .foregroundColor(selection == i ? EcilyDesign.Colors.darkBase : .white.opacity(0.6))
                            .padding(.horizontal, 8).padding(.vertical, 5)
                            .background(selection == i ? EcilyDesign.Colors.gold : EcilyDesign.Colors.darkBorder)
                            .cornerRadius(EcilyDesign.Radius.sm)
                    }
                }
            }
        }
    }
}

private struct StatBadge: View {
    let label: String; let value: Double; let color: Color
    var body: some View {
        VStack(spacing: 3) {
            Text(label).font(EcilyDesign.Fonts.body(11)).foregroundColor(.white.opacity(0.55))
            Text(value, format: .currency(code: "USD").precision(.fractionLength(0)))
                .font(EcilyDesign.Fonts.display(20)).foregroundColor(color)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.4), value: value)
        }
        .frame(maxWidth: .infinity)
        .padding(EcilyDesign.Spacing.sm)
        .background(EcilyDesign.Colors.darkBase.opacity(0.5))
        .cornerRadius(EcilyDesign.Radius.sm)
    }
}

// MARK: - Needs vs Wants Swipe Activity

struct NeedsWantsActivityView: View {
    /// True when hosted inside a lesson beat — hides the duplicate header chrome.
    var isEmbedded: Bool = false
    @Environment(\.dismiss) var dismiss

    private struct NWItem: Identifiable {
        let id: Int; let label: String; let icon: String
        let isNeed: Bool; let hint: String
    }

    private let items: [NWItem] = [
        NWItem(id: 0, label: "Monthly Rent",   icon: "house.fill", isNeed: true,  hint: "Shelter is a basic need."),
        NWItem(id: 1, label: "Netflix",        icon: "play.tv.fill", isNeed: false, hint: "Entertainment is a want — free options exist."),
        NWItem(id: 2, label: "Groceries",      icon: "cart.fill", isNeed: true,  hint: "Food is essential."),
        NWItem(id: 3, label: "Air Jordans",    icon: "figure.walk", isNeed: false, hint: "Shoes are a need; designer ones are a want."),
        NWItem(id: 4, label: "Electricity",    icon: "bolt.fill", isNeed: true,  hint: "Utilities keep you alive and connected."),
        NWItem(id: 5, label: "Spotify",        icon: "music.note", isNeed: false, hint: "Music streaming is a want — free options exist."),
        NWItem(id: 6, label: "Medicine",       icon: "cross.case.fill", isNeed: true,  hint: "Healthcare is a core need."),
        NWItem(id: 7, label: "New iPhone",     icon: "iphone", isNeed: false, hint: "A working phone may be a need; the latest model is a want."),
        NWItem(id: 8, label: "Water Bill",     icon: "drop.fill", isNeed: true,  hint: "Clean water is non-negotiable."),
        NWItem(id: 9, label: "Eating Out",     icon: "fork.knife", isNeed: false, hint: "Food is a need; restaurants are a want."),
    ]

    @State private var currentIndex = 0
    @State private var dragOffset: CGFloat = 0
    @State private var feedbackCorrect: Bool? = nil
    @State private var correctCount = 0
    @State private var finished = false

    private var currentItem: NWItem? { currentIndex < items.count ? items[currentIndex] : nil }
    private var isNeedZone: Bool { dragOffset > 80 }
    private var isWantZone: Bool { dragOffset < -80 }

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()   // Simulators are intentionally always-dark immersive surfaces
            if finished { finishedView } else { gameView }
        }
        // Pin dark — the canvas never adapts, so the chrome shouldn't either.
        .environment(\.colorScheme, .dark)
    }

    private var gameView: some View {
        VStack(spacing: 0) {
            if !isEmbedded {
                SimulatorHeader(title: "Needs vs Wants", dismiss: dismiss)
                    .padding([.horizontal, .top], EcilyDesign.Spacing.md)
            }

            // Progress bar
            HStack(spacing: 4) {
                ForEach(0..<items.count, id: \.self) { i in
                    Capsule()
                        .fill(i < currentIndex
                              ? LinearGradient(colors: [EcilyDesign.Colors.success, Color(hex: "#16A34A")],
                                               startPoint: .leading, endPoint: .trailing)
                              : LinearGradient(colors: [Color.white.opacity(0.1), Color.white.opacity(0.1)],
                                               startPoint: .leading, endPoint: .trailing))
                        .frame(height: 5)
                        .animation(.spring(response: 0.3), value: currentIndex)
                }
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.top, 12)

            // Swipe direction labels
            HStack {
                Label("NEED  →", systemImage: "checkmark.circle.fill")
                    .font(EcilyDesign.Fonts.body(12, weight: .black))
                    .foregroundColor(EcilyDesign.Colors.success)
                    .opacity(isNeedZone ? 1 : 0.3)
                    .animation(.easeOut(duration: 0.15), value: isNeedZone)
                Spacer()
                Label("←  WANT", systemImage: "heart.fill")
                    .font(EcilyDesign.Fonts.body(12, weight: .black))
                    .foregroundColor(EcilyDesign.Colors.gold)
                    .opacity(isWantZone ? 1 : 0.3)
                    .animation(.easeOut(duration: 0.15), value: isWantZone)
            }
            .padding(.horizontal, 28)
            .padding(.top, 20)

            Spacer()

            // Card stack
            ZStack {
                // Peek at next card behind
                if currentIndex + 1 < items.count {
                    let next = items[currentIndex + 1]
                    nwCard(label: next.label, icon: next.icon, offset: 0)
                        .scaleEffect(0.94).opacity(0.4).offset(y: 14)
                }
                if let item = currentItem {
                    nwCard(label: item.label, icon: item.icon, offset: dragOffset)
                        .offset(x: dragOffset)
                        .rotationEffect(.degrees(Double(dragOffset) / 18))
                        .gesture(
                            DragGesture()
                                .onChanged { v in
                                    withAnimation(.interactiveSpring()) { dragOffset = v.translation.width }
                                }
                                .onEnded { v in
                                    let pred = v.predictedEndTranslation.width
                                    if pred > 140 || dragOffset > 90 {
                                        commit(isNeed: true, item: item)
                                    } else if pred < -140 || dragOffset < -90 {
                                        commit(isNeed: false, item: item)
                                    } else {
                                        withAnimation(.spring(response: 0.4)) { dragOffset = 0 }
                                    }
                                }
                        )
                }
            }
            .frame(maxWidth: .infinity).frame(height: 240)
            .padding(.horizontal, 36)

            // Feedback line
            Group {
                if let fb = feedbackCorrect, let item = currentItem {
                    Text(item.hint)
                        .font(EcilyDesign.Fonts.body(13, weight: .medium))
                        .foregroundColor(fb ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
                        .multilineTextAlignment(.center)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                } else {
                    Text("Swipe right = NEED  ·  Swipe left = WANT")
                        .font(EcilyDesign.Fonts.body(12))
                        .foregroundColor(.white.opacity(0.3))
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 32).padding(.top, 18)
            .frame(height: 50)
            .animation(.easeOut(duration: 0.2), value: feedbackCorrect != nil)

            Spacer()
        }
    }

    @ViewBuilder
    private func nwCard(label: String, icon: String, offset: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(EcilyDesign.Colors.darkCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 24).stroke(
                        offset > 80  ? EcilyDesign.Colors.success :
                        offset < -80 ? EcilyDesign.Colors.gold :
                                       EcilyDesign.Colors.darkBorder,
                        lineWidth: 1.5
                    )
                )
                .shadow(color: offset > 80  ? EcilyDesign.Colors.success.opacity(0.35) :
                               offset < -80 ? EcilyDesign.Colors.gold.opacity(0.35) : .clear,
                        radius: 14)
            VStack(spacing: 14) {
                Image(systemName: icon)
                    .font(EcilyDesign.Fonts.display(48, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 76, height: 76)
                    .background(Circle().fill(Color.white.opacity(0.08)))
                Text(label)
                    .font(EcilyDesign.Fonts.display(20, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity).frame(height: 210)
    }

    private var finishedView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: correctCount >= 9 ? "dollarsign.circle.fill" : correctCount >= 7 ? "target" : "book.fill")
                .font(EcilyDesign.Fonts.display(52, weight: .semibold))
                .foregroundColor(correctCount >= 9 ? EcilyDesign.Colors.gold : EcilyDesign.Colors.wallStreetGreen)
                .symbolRenderingMode(.hierarchical)
            Text(correctCount >= 9 ? "You know a need when you see one." : correctCount >= 7 ? "Solid instincts — a few gray areas got you." : "The line's blurrier than it looks — run it back.")
                .font(EcilyDesign.Fonts.display(26, weight: .bold)).foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, EcilyDesign.Spacing.md)
            Text("\(correctCount) / \(items.count) correct")
                .font(EcilyDesign.Fonts.body(15)).foregroundColor(.white.opacity(0.55))

            SimCard {
                VStack(spacing: 6) {
                    Text("KEY RULE").font(EcilyDesign.Fonts.body(10, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.gold).tracking(2)
                    Text("Needs keep you alive and functional. Wants improve your quality of life. Budget for needs first — then use what's left for wants.")
                        .font(EcilyDesign.Fonts.body(13))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center).lineSpacing(3)
                }
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)

            Button("Try Again") {
                withAnimation(.spring(response: 0.4)) {
                    currentIndex = 0; correctCount = 0
                    dragOffset = 0; feedbackCorrect = nil; finished = false
                }
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
            .font(EcilyDesign.Fonts.body(16, weight: .bold))
            .foregroundColor(.black)
            .frame(maxWidth: .infinity).frame(height: 52)
            .background(EcilyDesign.Colors.gold).cornerRadius(16)
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .buttonStyle(PressableButtonStyle())

            Spacer()
        }
    }

    private func commit(isNeed: Bool, item: NWItem) {
        let correct = isNeed == item.isNeed
        if correct { correctCount += 1 }
        UINotificationFeedbackGenerator().notificationOccurred(correct ? .success : .error)
        withAnimation(.easeOut(duration: 0.22)) {
            dragOffset = isNeed ? 460 : -460
            feedbackCorrect = correct
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            withAnimation(.spring(response: 0.35)) { currentIndex += 1; dragOffset = 0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                withAnimation { feedbackCorrect = nil }
                if currentIndex >= items.count {
                    withAnimation(.spring(response: 0.5)) { finished = true }
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                }
            }
        }
    }
}
