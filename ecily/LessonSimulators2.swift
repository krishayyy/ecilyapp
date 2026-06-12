// LessonSimulators2.swift
// ecily — Budget, Stock, Tax, Resume, and Interview simulators

import SwiftUI
import Charts

// MARK: - Budget Slider Simulator

struct BudgetSliderView: View {
    /// True when hosted inside a lesson beat — the beat owns the title/close
    /// chrome, so the simulator's own header (and its dismiss) is hidden.
    var isEmbedded: Bool = false
    @Environment(\.dismiss) var dismiss

    @State private var housing:       Double = 700
    @State private var food:          Double = 250
    @State private var transport:     Double = 150
    @State private var savings:       Double = 200
    @State private var entertainment: Double = 100
    @State private var clothing:      Double = 80

    private let income: Double = 2_000

    private var spent: Double { housing + food + transport + savings + entertainment + clothing }
    private var remaining: Double { income - spent }
    private var isOver: Bool { remaining < 0 }

    // 50/30/20 buckets
    private var needsTotal: Double { housing + food + transport }
    private var wantsTotal: Double { entertainment + clothing }
    private var savingsTotal: Double { savings }
    private var needsPct: Double  { needsTotal / income * 100 }
    private var wantsPct: Double  { wantsTotal / income * 100 }
    private var savingsPct: Double { savingsTotal / income * 100 }

    private var budgetGrade: String {
        if savingsPct >= 20 && needsPct <= 50 && wantsPct <= 30 { return "A" }
        if savingsPct >= 15 && needsPct <= 55 { return "B" }
        if savingsPct >= 10 { return "C" }
        return "D"
    }
    private var gradeColor: Color {
        switch budgetGrade {
        case "A": return EcilyDesign.Colors.success
        case "B": return EcilyDesign.Colors.wallStreetGreen
        case "C": return EcilyDesign.Colors.warning
        default:  return EcilyDesign.Colors.error
        }
    }

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()
            ScrollView {
                VStack(spacing: EcilyDesign.Spacing.md) {
                    if !isEmbedded {
                        SimulatorHeader(title: "Budget Simulator", dismiss: dismiss)
                    }

                    // Income + remaining
                    SimCard {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Monthly Income").font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.5))
                                Text("$2,000").font(EcilyDesign.Fonts.display(28)).foregroundColor(.white)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("Remaining").font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.5))
                                Text(String(format: "%@$%.0f", remaining < 0 ? "-" : "", abs(remaining)))
                                    .font(EcilyDesign.Fonts.display(28))
                                    .foregroundColor(isOver ? EcilyDesign.Colors.error : EcilyDesign.Colors.success)
                                    .contentTransition(.numericText())
                                    .animation(.spring(response: 0.3), value: remaining)
                            }
                        }
                        // Spend bar
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4).fill(Color.white.opacity(0.08)).frame(height: 8)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(isOver ? EcilyDesign.Colors.error : EcilyDesign.Colors.success)
                                    .frame(width: geo.size.width * min(spent / income, 1.0), height: 8)
                                    .animation(.spring(response: 0.3), value: spent)
                            }
                        }.frame(height: 8)
                    }

                    // Category sliders
                    SimCard {
                        VStack(spacing: 14) {
                            BudgetSliderRow(label: "Housing", value: $housing,   range: 0...1400, color: EcilyDesign.Colors.xpBlue)
                            BudgetSliderRow(label: "Food",    value: $food,      range: 0...600,  color: EcilyDesign.Colors.success)
                            BudgetSliderRow(label: "Transport", value: $transport, range: 0...400, color: EcilyDesign.Colors.warning)
                            BudgetSliderRow(label: "Savings", value: $savings,   range: 0...800,  color: EcilyDesign.Colors.gold)
                            BudgetSliderRow(label: "Fun",     value: $entertainment, range: 0...400, color: Color(hex: "#A78BFA"))
                            BudgetSliderRow(label: "Clothing", value: $clothing, range: 0...300,  color: Color(hex: "#F472B6"))
                        }
                    }

                    // 50/30/20 scorecard
                    SimCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("50/30/20 Rule").font(EcilyDesign.Fonts.body(13, weight: .semibold)).foregroundColor(.white)
                                Spacer()
                                Text("Grade \(budgetGrade)")
                                    .font(EcilyDesign.Fonts.display(20))
                                    .foregroundColor(gradeColor)
                                    .animation(.spring(response: 0.3), value: budgetGrade)
                            }
                            RuleBar(label: "Needs ≤ 50%",   target: 50, actual: needsPct,   color: EcilyDesign.Colors.xpBlue)
                            RuleBar(label: "Wants ≤ 30%",   target: 30, actual: wantsPct,   color: Color(hex: "#A78BFA"))
                            RuleBar(label: "Savings ≥ 20%", target: 20, actual: savingsPct, color: EcilyDesign.Colors.gold, isMinTarget: true)
                        }
                    }

                    // Tip
                    SimCard {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "lightbulb.fill")
                                .font(.title3)
                                .foregroundColor(EcilyDesign.Colors.gold)
                            Text("Every dollar saved now grows through compound interest. At 7% annual return, $200/month from age 17 becomes over $1M by retirement.")
                                .font(EcilyDesign.Fonts.body(13)).foregroundColor(.white.opacity(0.8))
                                .fixedSize(horizontal: false, vertical: true)
                        }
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

private struct BudgetSliderRow: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let color: Color
    var body: some View {
        VStack(spacing: 3) {
            HStack {
                Circle().fill(color).frame(width: 8, height: 8)
                Text(label).font(EcilyDesign.Fonts.body(13)).foregroundColor(.white.opacity(0.8))
                Spacer()
                Text(String(format: "$%.0f", value))
                    .font(EcilyDesign.Fonts.mono(13)).foregroundColor(color)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.2), value: value)
            }
            Slider(value: $value, in: range, step: 10).tint(color)
        }
    }
}

private struct RuleBar: View {
    let label: String
    let target: Double
    let actual: Double
    let color: Color
    var isMinTarget: Bool = false

    private var met: Bool { isMinTarget ? actual >= target : actual <= target }

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(label).font(EcilyDesign.Fonts.body(11)).foregroundColor(.white.opacity(0.55))
                Spacer()
                Text(String(format: "%.0f%%", actual))
                    .font(EcilyDesign.Fonts.mono(11))
                    .foregroundColor(met ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
                    .animation(.spring(response: 0.3), value: actual)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3).fill(Color.white.opacity(0.07)).frame(height: 6)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(met ? color : EcilyDesign.Colors.error)
                        .frame(width: geo.size.width * min(actual / 100, 1), height: 6)
                        .animation(.spring(response: 0.35), value: actual)
                    // Target marker
                    Rectangle()
                        .fill(Color.white.opacity(0.4))
                        .frame(width: 1.5, height: 10)
                        .offset(x: geo.size.width * (target / 100) - 0.75, y: -2)
                }
            }.frame(height: 6)
        }
    }
}

// MARK: - Stock Trade Simulator

struct StockTradeSimulatorView: View {
    /// True when hosted inside a lesson beat — hides the duplicate header chrome.
    var isEmbedded: Bool = false
    @Environment(\.dismiss) var dismiss

    struct MockStock: Identifiable {
        let id = UUID()
        let symbol: String
        let name: String
        var price: Double
        var history: [Double]
        var held: Int = 0
    }

    @State private var cash: Double = 5_000
    @State private var day: Int = 1
    @State private var stocks: [MockStock] = [
        MockStock(symbol: "APLE", name: "Applyx",       price: 182.50, history: [178, 181, 182.50]),
        MockStock(symbol: "NVDA", name: "NovaDrive",    price: 74.20,  history: [70, 72, 74.20]),
        MockStock(symbol: "TSLO", name: "TeslaMore",    price: 201.80, history: [210, 205, 201.80]),
        MockStock(symbol: "GOOG", name: "Googleish",    price: 155.40, history: [148, 152, 155.40]),
        MockStock(symbol: "AMZX", name: "Amazeon",      price: 188.60, history: [185, 187, 188.60]),
    ]
    @State private var selectedIdx: Int = 0
    @State private var shareQty: Int = 1
    @State private var flashGreen: Bool = false
    @State private var flashRed: Bool = false
    @State private var newsLine: String = "Markets open. Choose a stock to start trading."

    private let newsFeed = [
        "AI chips flying off shelves — tech stocks up.",
        "Supply chain concerns hit auto sector.",
        "Strong jobs report boosts market sentiment.",
        "Inflation data higher than expected — sell off begins.",
        "Fed holds rates steady — stocks rally.",
        "Earnings beat for consumer tech. Buyers rush in.",
        "Geopolitical tensions weigh on global markets.",
        "Clean energy bill passed — green stocks surge.",
    ]

    private var portfolioValue: Double {
        stocks.reduce(0) { $0 + Double($1.held) * $1.price }
    }
    private var totalValue: Double { cash + portfolioValue }
    private var pnl: Double { totalValue - 5_000 }
    private var selected: MockStock { stocks[selectedIdx] }
    private var canBuy: Bool { cash >= selected.price * Double(shareQty) && shareQty > 0 }
    private var canSell: Bool { selected.held >= shareQty && shareQty > 0 }

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()
            ScrollView {
                VStack(spacing: EcilyDesign.Spacing.md) {
                    if !isEmbedded {
                        SimulatorHeader(title: "Stock Trader", dismiss: dismiss)
                    }

                    // Portfolio summary
                    SimCard {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Portfolio").font(EcilyDesign.Fonts.body(11)).foregroundColor(.white.opacity(0.5))
                                Text(totalValue, format: .currency(code: "USD").precision(.fractionLength(2)))
                                    .font(EcilyDesign.Fonts.display(26)).foregroundColor(.white)
                                    .contentTransition(.numericText()).animation(.spring(response: 0.35), value: totalValue)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("P&L  Day \(day)").font(EcilyDesign.Fonts.body(11)).foregroundColor(.white.opacity(0.5))
                                Text(String(format: "%@$%.2f", pnl >= 0 ? "+" : "", pnl))
                                    .font(EcilyDesign.Fonts.display(20))
                                    .foregroundColor(pnl >= 0 ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
                                    .contentTransition(.numericText()).animation(.spring(response: 0.35), value: pnl)
                            }
                        }
                        HStack {
                            Text("Cash: " + String(format: "$%.2f", cash))
                                .font(EcilyDesign.Fonts.mono(11)).foregroundColor(EcilyDesign.Colors.gold)
                            Spacer()
                            Text("Holdings: " + String(format: "$%.2f", portfolioValue))
                                .font(EcilyDesign.Fonts.mono(11)).foregroundColor(EcilyDesign.Colors.xpBlue)
                        }
                    }

                    // News banner
                    SimCard {
                        HStack(spacing: 8) {
                            Image(systemName: "newspaper.fill")
                                .font(.body)
                                .foregroundColor(EcilyDesign.Colors.periwinkle)
                            Text(newsLine).font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.8))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    // Stock list + mini chart
                    SimCard {
                        VStack(spacing: 2) {
                            ForEach(stocks.indices, id: \.self) { i in
                                let s = stocks[i]
                                let chg = s.history.count > 1 ? ((s.price - s.history[0]) / s.history[0] * 100) : 0
                                Button { selectedIdx = i } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 1) {
                                            Text(s.symbol).font(EcilyDesign.Fonts.mono(13, weight: .bold)).foregroundColor(.white)
                                            Text(s.name).font(EcilyDesign.Fonts.body(10)).foregroundColor(.white.opacity(0.4))
                                        }
                                        Spacer()
                                        if s.held > 0 {
                                            Text("\(s.held) shares").font(EcilyDesign.Fonts.body(10)).foregroundColor(EcilyDesign.Colors.xpBlue)
                                                .padding(.horizontal, 6).padding(.vertical, 2)
                                                .background(EcilyDesign.Colors.xpBlue.opacity(0.12)).cornerRadius(4)
                                        }
                                        VStack(alignment: .trailing, spacing: 1) {
                                            Text(String(format: "$%.2f", s.price)).font(EcilyDesign.Fonts.mono(13)).foregroundColor(.white)
                                            Text(String(format: "%@%.1f%%", chg >= 0 ? "+" : "", chg))
                                                .font(EcilyDesign.Fonts.mono(10))
                                                .foregroundColor(chg >= 0 ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
                                        }
                                    }
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 10)
                                    .background(selectedIdx == i ? EcilyDesign.Colors.darkBorder.opacity(0.5) : Color.clear)
                                    .cornerRadius(EcilyDesign.Radius.sm)
                                }
                                if i < stocks.count - 1 {
                                    Divider().background(EcilyDesign.Colors.darkBorder)
                                }
                            }
                        }
                    }

                    // Trade controls
                    SimCard {
                        VStack(spacing: 12) {
                            HStack {
                                Text(selected.symbol).font(EcilyDesign.Fonts.display(18)).foregroundColor(.white)
                                Text("@ $" + String(format: "%.2f", selected.price)).font(EcilyDesign.Fonts.mono(14)).foregroundColor(.white.opacity(0.5))
                                Spacer()
                                Text("Held: \(selected.held)").font(EcilyDesign.Fonts.body(12)).foregroundColor(EcilyDesign.Colors.xpBlue)
                            }
                            HStack {
                                Text("Shares").font(EcilyDesign.Fonts.body(13)).foregroundColor(.white.opacity(0.6))
                                Spacer()
                                Button { if shareQty > 1 { shareQty -= 1 } } label: {
                                    Image(systemName: "minus.circle.fill").font(.title3).foregroundColor(.white.opacity(0.4))
                                }
                                .accessibilityLabel("Decrease shares")
                                Text("\(shareQty)").font(EcilyDesign.Fonts.mono(18, weight: .bold)).foregroundColor(.white).frame(width: 40)
                                Button { shareQty += 1 } label: {
                                    Image(systemName: "plus.circle.fill").font(.title3).foregroundColor(EcilyDesign.Colors.gold)
                                }
                                .accessibilityLabel("Increase shares")
                            }
                            Text(String(format: "Total: $%.2f", selected.price * Double(shareQty)))
                                .font(EcilyDesign.Fonts.mono(12)).foregroundColor(.white.opacity(0.4))
                                .frame(maxWidth: .infinity, alignment: .trailing)
                            HStack(spacing: 10) {
                                Button {
                                    guard canBuy else { return }
                                    cash -= selected.price * Double(shareQty)
                                    stocks[selectedIdx].held += shareQty
                                    withAnimation { flashGreen = true }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { flashGreen = false }
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                } label: {
                                    Text("BUY").font(EcilyDesign.Fonts.body(14, weight: .black))
                                        .frame(maxWidth: .infinity).frame(height: 44)
                                        .background(canBuy ? EcilyDesign.Colors.success : EcilyDesign.Colors.success.opacity(0.25))
                                        .foregroundColor(canBuy ? .black : .white.opacity(0.3))
                                        .cornerRadius(10)
                                }
                                Button {
                                    guard canSell else { return }
                                    cash += selected.price * Double(shareQty)
                                    stocks[selectedIdx].held -= shareQty
                                    withAnimation { flashRed = true }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { flashRed = false }
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                } label: {
                                    Text("SELL").font(EcilyDesign.Fonts.body(14, weight: .black))
                                        .frame(maxWidth: .infinity).frame(height: 44)
                                        .background(canSell ? EcilyDesign.Colors.error : EcilyDesign.Colors.error.opacity(0.25))
                                        .foregroundColor(canSell ? .white : .white.opacity(0.3))
                                        .cornerRadius(10)
                                }
                            }
                        }
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                            .fill(flashGreen ? EcilyDesign.Colors.success.opacity(0.15) : flashRed ? EcilyDesign.Colors.error.opacity(0.15) : Color.clear)
                            .allowsHitTesting(false)
                            .animation(.easeOut(duration: 0.35), value: flashGreen || flashRed)
                    )

                    // Next Day button
                    Button {
                        advanceDay()
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "forward.end.fill")
                            Text("Next Trading Day")
                        }
                        .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity).frame(height: 50)
                        .background(EcilyDesign.Colors.gold)
                        .cornerRadius(EcilyDesign.Radius.md)
                    }
                    .buttonStyle(PressableButtonStyle())

                    SimCard {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "pin.fill")
                                .font(.title3)
                                .foregroundColor(EcilyDesign.Colors.periwinkle)
                            Text("Real stock prices move based on company news, earnings reports, and market sentiment. Practice here builds intuition — always research before buying real stocks.")
                                .font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.75))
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

    private func advanceDay() {
        day += 1
        newsLine = newsFeed[(day - 1) % newsFeed.count]
        // Randomly move prices ±4%
        for i in stocks.indices {
            let move = Double.random(in: -0.04...0.04)
            let newPrice = max(10, stocks[i].price * (1 + move))
            stocks[i].history.append(newPrice)
            stocks[i].price = newPrice
        }
    }
}

// MARK: - Tax Calculator Simulator

struct TaxCalculatorView: View {
    /// True when hosted inside a lesson beat — hides the duplicate header chrome.
    var isEmbedded: Bool = false
    @Environment(\.dismiss) var dismiss

    @State private var grossIncome: Double = 45_000
    @State private var useStandardDeduction: Bool = true
    @State private var selectedStatus: Int = 0  // 0=single, 1=married
    @State private var isW2: Bool = true

    private let standardDeductions: [Double] = [16_100, 32_200]  // 2026 single / married — update annually
    private var taxableIncome: Double {
        max(0, grossIncome - (useStandardDeduction ? standardDeductions[selectedStatus] : 0))
    }

    // 2026 federal brackets (single / married) — update annually.
    // Single bracket tops for 10/12/22% mirror FinancialFacts in World.swift.
    private let brackets: [[(Double, Double, Double)]] = [
        // Single: (from, to, rate)
        [(0, 12_400, 0.10), (12_400, 50_400, 0.12), (50_400, 105_700, 0.22),
         (105_700, 201_775, 0.24), (201_775, 256_225, 0.32), (256_225, 640_600, 0.35), (640_600, .infinity, 0.37)],
        // Married: (from, to, rate)
        [(0, 24_800, 0.10), (24_800, 100_800, 0.12), (100_800, 211_400, 0.22),
         (211_400, 403_550, 0.24), (403_550, 512_450, 0.32), (512_450, 768_700, 0.35), (768_700, .infinity, 0.37)]
    ]

    private var federalTax: Double {
        var tax = 0.0
        for (from, to, rate) in brackets[selectedStatus] {
            if taxableIncome > from {
                tax += (min(taxableIncome, to) - from) * rate
            }
        }
        return tax
    }
    private var selfEmploymentTax: Double { isW2 ? 0 : grossIncome * 0.153 }
    private var ficaTax: Double { isW2 ? grossIncome * 0.0765 : 0 }
    private var totalTax: Double { federalTax + selfEmploymentTax + ficaTax }
    private var effectiveRate: Double { grossIncome > 0 ? totalTax / grossIncome * 100 : 0 }
    private var marginalRate: Double {
        for (from, _, rate) in brackets[selectedStatus].reversed() {
            if taxableIncome > from { return rate * 100 }
        }
        return 10
    }
    private var takeHome: Double { grossIncome - totalTax }

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()
            ScrollView {
                VStack(spacing: EcilyDesign.Spacing.md) {
                    if !isEmbedded {
                        SimulatorHeader(title: "Tax Calculator", dismiss: dismiss)
                    }

                    // Controls
                    SimCard {
                        VStack(spacing: EcilyDesign.Spacing.md) {
                            SimSlider(label: "Gross Income", value: $grossIncome,
                                      range: 10_000...250_000, step: 1_000, format: "$%.0f")
                            HStack(spacing: 8) {
                                ForEach(["Single", "Married"], id: \.self) { s in
                                    let i = s == "Single" ? 0 : 1
                                    Button { withAnimation { selectedStatus = i } } label: {
                                        Text(s).font(EcilyDesign.Fonts.body(12))
                                            .foregroundColor(selectedStatus == i ? .black : .white.opacity(0.55))
                                            .frame(maxWidth: .infinity).frame(height: 34)
                                            .background(selectedStatus == i ? EcilyDesign.Colors.gold : EcilyDesign.Colors.darkBorder)
                                            .cornerRadius(EcilyDesign.Radius.sm)
                                    }
                                }
                            }
                            HStack(spacing: 8) {
                                ForEach(["W-2 Employee", "Self-Employed"], id: \.self) { s in
                                    let isW = s == "W-2 Employee"
                                    Button { withAnimation { isW2 = isW } } label: {
                                        Text(s).font(EcilyDesign.Fonts.body(12))
                                            .foregroundColor((isW2 == isW) ? .black : .white.opacity(0.55))
                                            .frame(maxWidth: .infinity).frame(height: 34)
                                            .background((isW2 == isW) ? EcilyDesign.Colors.xpBlue : EcilyDesign.Colors.darkBorder)
                                            .cornerRadius(EcilyDesign.Radius.sm)
                                    }
                                }
                            }
                            Toggle(isOn: $useStandardDeduction) {
                                Text("Standard Deduction ($\(Int(standardDeductions[selectedStatus]).formatted()))")
                                    .font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.75))
                            }.tint(EcilyDesign.Colors.gold)
                        }
                    }

                    // Summary numbers
                    SimCard {
                        VStack(spacing: 10) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Take-Home").font(EcilyDesign.Fonts.body(11)).foregroundColor(.white.opacity(0.5))
                                    Text(takeHome, format: .currency(code: "USD").precision(.fractionLength(0)))
                                        .font(EcilyDesign.Fonts.display(28)).foregroundColor(EcilyDesign.Colors.success)
                                        .contentTransition(.numericText()).animation(.spring(response: 0.35), value: takeHome)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("Total Tax").font(EcilyDesign.Fonts.body(11)).foregroundColor(.white.opacity(0.5))
                                    Text(totalTax, format: .currency(code: "USD").precision(.fractionLength(0)))
                                        .font(EcilyDesign.Fonts.display(22)).foregroundColor(EcilyDesign.Colors.error)
                                        .contentTransition(.numericText()).animation(.spring(response: 0.35), value: totalTax)
                                }
                            }
                            Divider().background(EcilyDesign.Colors.darkBorder)
                            HStack {
                                TaxStat(label: "Effective Rate", value: effectiveRate, suffix: "%", color: EcilyDesign.Colors.warning)
                                TaxStat(label: "Marginal Rate",  value: marginalRate,  suffix: "%", color: EcilyDesign.Colors.xpBlue)
                                if !isW2 {
                                    TaxStat(label: "SE Tax", value: selfEmploymentTax, prefix: "$", color: EcilyDesign.Colors.error)
                                }
                            }
                        }
                    }

                    // Tax bracket visualization
                    SimCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Tax Brackets (Federal)").font(EcilyDesign.Fonts.body(13, weight: .semibold)).foregroundColor(.white.opacity(0.7))
                            ForEach(brackets[selectedStatus], id: \.0) { from, to, rate in
                                if from < taxableIncome || from == 0 {
                                    let inBracket = min(taxableIncome, to) - from
                                    let active = taxableIncome > from
                                    HStack(spacing: 8) {
                                        Text("\(Int(rate * 100))%").font(EcilyDesign.Fonts.mono(11, weight: .bold))
                                            .foregroundColor(active ? EcilyDesign.Colors.gold : .white.opacity(0.25))
                                            .frame(width: 30)
                                        GeometryReader { geo in
                                            RoundedRectangle(cornerRadius: 3)
                                                .fill(active ? EcilyDesign.Colors.error.opacity(0.6) : Color.white.opacity(0.06))
                                                .frame(width: geo.size.width * min(inBracket / max(taxableIncome, 1), 1), height: 10)
                                                .animation(.spring(response: 0.4), value: inBracket)
                                        }.frame(height: 10)
                                        Text("≤$\(Int(to == .infinity ? 999_999 : to).abbreviated())")
                                            .font(EcilyDesign.Fonts.body(10)).foregroundColor(.white.opacity(0.25))
                                    }
                                }
                            }
                        }
                    }

                    SimCard {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "lightbulb.fill")
                                .font(.title3)
                                .foregroundColor(EcilyDesign.Colors.gold)
                            Text("Self-employed workers pay the full 15.3% FICA tax themselves. W-2 employees split it with their employer (7.65% each). That's a huge hidden cost of freelancing.")
                                .font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.8))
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

private struct TaxStat: View {
    let label: String; let value: Double; var suffix: String = ""; var prefix: String = ""; let color: Color
    var body: some View {
        VStack(spacing: 3) {
            Text(label).font(EcilyDesign.Fonts.body(10)).foregroundColor(.white.opacity(0.5))
            Text(String(format: "\(prefix)%.1f\(suffix)", value))
                .font(EcilyDesign.Fonts.display(16)).foregroundColor(color)
                .contentTransition(.numericText()).animation(.spring(response: 0.3), value: value)
        }.frame(maxWidth: .infinity)
    }
}

private extension Int {
    func abbreviated() -> String {
        if self >= 1_000_000 { return "\(self / 1_000_000)M" }
        if self >= 1_000     { return "\(self / 1_000)K" }
        return "\(self)"
    }
}

// MARK: - Resume Builder Simulator

struct ResumeBuilderView: View {
    /// True when hosted inside a lesson beat — hides the duplicate header chrome.
    var isEmbedded: Bool = false
    @Environment(\.dismiss) var dismiss

    @State private var fullName    = ""
    @State private var email       = ""
    @State private var phone       = ""
    @State private var summary     = ""
    @State private var jobTitle    = ""
    @State private var jobDesc     = ""
    @State private var school      = ""
    @State private var skills      = ""
    @State private var showPreview = false

    private var score: Int {
        var s = 0
        if fullName.count >= 2 { s += 15 }
        if email.contains("@") { s += 10 }
        if !phone.isEmpty { s += 5 }
        if summary.count >= 40 { s += 25 }
        if jobTitle.count >= 3 { s += 15 }
        if jobDesc.count >= 30 { s += 15 }
        if school.count >= 3   { s += 10 }
        if skills.count >= 10  { s += 5 }
        return min(s, 100)
    }
    private var scoreColor: Color {
        score >= 80 ? EcilyDesign.Colors.success : score >= 50 ? EcilyDesign.Colors.warning : EcilyDesign.Colors.error
    }
    private var scoreLabel: String {
        score >= 90 ? "Hire-Ready" : score >= 70 ? "Strong" : score >= 50 ? "Developing" : "Needs Work"
    }

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()
            ScrollView {
                VStack(spacing: EcilyDesign.Spacing.md) {
                    if !isEmbedded {
                        SimulatorHeader(title: "Resume Builder", dismiss: dismiss)
                    }

                    // Score bar
                    SimCard {
                        VStack(spacing: 6) {
                            HStack {
                                Text("Resume Score").font(EcilyDesign.Fonts.body(13)).foregroundColor(.white.opacity(0.6))
                                Spacer()
                                Text("\(score)%  \(scoreLabel)").font(EcilyDesign.Fonts.mono(13, weight: .bold)).foregroundColor(scoreColor)
                                    .contentTransition(.numericText()).animation(.spring(response: 0.35), value: score)
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 4).fill(Color.white.opacity(0.07)).frame(height: 8)
                                    RoundedRectangle(cornerRadius: 4).fill(scoreColor)
                                        .frame(width: geo.size.width * CGFloat(score) / 100, height: 8)
                                        .animation(.spring(response: 0.4), value: score)
                                }
                            }.frame(height: 8)
                        }
                    }

                    // Section: Contact
                    ResumeSectionCard(title: "Contact Info", hint: "Recruiters need to reach you fast — keep it clean.") {
                        ResumeField(label: "Full Name", text: $fullName, placeholder: "Jordan Rivera")
                        ResumeField(label: "Email", text: $email, placeholder: "jordan@email.com")
                        ResumeField(label: "Phone", text: $phone, placeholder: "(555) 867-5309")
                    }

                    // Section: Summary
                    ResumeSectionCard(title: "Professional Summary", hint: "2–3 sentences. Lead with who you are, what you offer, and your goal.") {
                        ResumeTextArea(label: "Summary", text: $summary,
                                       placeholder: "Motivated high school junior with customer service experience seeking a part-time retail position. Quick learner with strong communication skills and a 4.0 GPA.")
                    }

                    // Section: Experience
                    ResumeSectionCard(title: "Experience", hint: "Use action verbs: managed, created, increased, helped. Add numbers when you can.") {
                        ResumeField(label: "Job Title", text: $jobTitle, placeholder: "Cashier")
                        ResumeTextArea(label: "What you did", text: $jobDesc,
                                       placeholder: "Handled 80+ customer transactions daily, maintained accurate cash drawer, assisted with inventory restocking.")
                    }

                    // Section: Education
                    ResumeSectionCard(title: "Education", hint: "Always include GPA if it's above 3.5.") {
                        ResumeField(label: "School Name", text: $school, placeholder: "Lincoln High School, Class of 2026")
                    }

                    // Section: Skills
                    ResumeSectionCard(title: "Skills", hint: "List hard skills first (Microsoft Office, Python), then soft skills (leadership, teamwork).") {
                        ResumeField(label: "Skills (comma separated)", text: $skills,
                                    placeholder: "Microsoft Office, Python, Customer Service, Time Management")
                    }

                    // Preview toggle
                    Button {
                        withAnimation(.spring(response: 0.4)) { showPreview.toggle() }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: showPreview ? "eye.slash" : "eye.fill")
                            Text(showPreview ? "Hide Preview" : "Preview Resume")
                        }
                        .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity).frame(height: 50)
                        .background(EcilyDesign.Colors.gold)
                        .cornerRadius(EcilyDesign.Radius.md)
                    }.buttonStyle(PressableButtonStyle())

                    if showPreview { resumePreview }
                }
                .padding(EcilyDesign.Spacing.md)
            }
        }
        // Pin dark — the canvas never adapts, so the chrome shouldn't either.
        .environment(\.colorScheme, .dark)
    }

    private var resumePreview: some View {
        SimCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(fullName.isEmpty ? "Your Name" : fullName)
                    .font(EcilyDesign.Fonts.sans(22, weight: .bold)).foregroundColor(.white)
                if !email.isEmpty || !phone.isEmpty {
                    Text([email, phone].filter { !$0.isEmpty }.joined(separator: "  •  "))
                        .font(EcilyDesign.Fonts.body(11)).foregroundColor(.white.opacity(0.55))
                }
                Divider().background(EcilyDesign.Colors.darkBorder)
                if !summary.isEmpty {
                    Text("SUMMARY").font(EcilyDesign.Fonts.body(10, weight: .black)).foregroundColor(EcilyDesign.Colors.gold).tracking(2)
                    Text(summary).font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.8)).lineSpacing(3)
                    Divider().background(EcilyDesign.Colors.darkBorder)
                }
                if !jobTitle.isEmpty {
                    Text("EXPERIENCE").font(EcilyDesign.Fonts.body(10, weight: .black)).foregroundColor(EcilyDesign.Colors.gold).tracking(2)
                    Text(jobTitle).font(EcilyDesign.Fonts.body(13, weight: .semibold)).foregroundColor(.white)
                    if !jobDesc.isEmpty {
                        Text(jobDesc).font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.75)).lineSpacing(3)
                    }
                    Divider().background(EcilyDesign.Colors.darkBorder)
                }
                if !school.isEmpty {
                    Text("EDUCATION").font(EcilyDesign.Fonts.body(10, weight: .black)).foregroundColor(EcilyDesign.Colors.gold).tracking(2)
                    Text(school).font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.8))
                }
                if !skills.isEmpty {
                    Divider().background(EcilyDesign.Colors.darkBorder)
                    Text("SKILLS").font(EcilyDesign.Fonts.body(10, weight: .black)).foregroundColor(EcilyDesign.Colors.gold).tracking(2)
                    Text(skills).font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.8))
                }
            }
        }
    }
}

private struct ResumeSectionCard<Content: View>: View {
    let title: String; let hint: String
    @ViewBuilder let content: Content
    var body: some View {
        SimCard {
            Text(title).font(EcilyDesign.Fonts.body(13, weight: .semibold)).foregroundColor(.white)
            Text(hint).font(EcilyDesign.Fonts.body(11)).foregroundColor(.white.opacity(0.4)).fixedSize(horizontal: false, vertical: true)
            Divider().background(EcilyDesign.Colors.darkBorder)
            content
        }
    }
}

private struct ResumeField: View {
    let label: String; @Binding var text: String; let placeholder: String
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(EcilyDesign.Fonts.body(11)).foregroundColor(.white.opacity(0.45))
            TextField(placeholder, text: $text)
                .font(EcilyDesign.Fonts.body(13))
                .foregroundColor(.white)
                .padding(.horizontal, 10).padding(.vertical, 8)
                .background(EcilyDesign.Colors.darkBase)
                .cornerRadius(EcilyDesign.Radius.sm)
                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                    .stroke(EcilyDesign.Colors.darkBorder, lineWidth: 1))
                .tint(EcilyDesign.Colors.gold)
        }
    }
}

private struct ResumeTextArea: View {
    let label: String; @Binding var text: String; let placeholder: String
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(EcilyDesign.Fonts.body(11)).foregroundColor(.white.opacity(0.45))
            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder).font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.2))
                        .padding(.horizontal, 10).padding(.top, 10)
                }
                TextEditor(text: $text)
                    .font(EcilyDesign.Fonts.body(12)).foregroundColor(.white)
                    .frame(minHeight: 80)
                    .padding(4)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .tint(EcilyDesign.Colors.gold)
            }
            .background(EcilyDesign.Colors.darkBase)
            .cornerRadius(EcilyDesign.Radius.sm)
            .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                .stroke(EcilyDesign.Colors.darkBorder, lineWidth: 1))
        }
    }
}

// MARK: - Mock Interview Simulator

struct MockInterviewView: View {
    /// True when hosted inside a lesson beat — hides the duplicate header chrome.
    var isEmbedded: Bool = false
    @Environment(\.dismiss) var dismiss

    struct InterviewQuestion {
        let category: String
        let question: String
        let framework: String
        let exampleBullets: [String]
    }

    private let questions: [InterviewQuestion] = [
        InterviewQuestion(
            category: "Behavioral",
            question: "Tell me about yourself.",
            framework: "Present → Past → Future",
            exampleBullets: [
                "Start with your current situation (student, school, year)",
                "Highlight 1–2 relevant experiences or skills",
                "End with why you want THIS job / company"
            ]
        ),
        InterviewQuestion(
            category: "Behavioral",
            question: "Describe a time you handled a difficult situation.",
            framework: "STAR Method",
            exampleBullets: [
                "Situation: set the scene briefly",
                "Task: what was your responsibility?",
                "Action: exactly what YOU did",
                "Result: what happened? Quantify if possible"
            ]
        ),
        InterviewQuestion(
            category: "Motivation",
            question: "Why do you want to work here?",
            framework: "Research → Connect → Contribute",
            exampleBullets: [
                "Mention something specific about the company",
                "Connect it to your values or goals",
                "Explain what you can bring to them"
            ]
        ),
        InterviewQuestion(
            category: "Behavioral",
            question: "Tell me about a time you worked in a team.",
            framework: "STAR Method",
            exampleBullets: [
                "Describe your specific role on the team",
                "Highlight how you communicated or collaborated",
                "Share what the team achieved together"
            ]
        ),
        InterviewQuestion(
            category: "Strengths",
            question: "What is your greatest strength?",
            framework: "Claim → Evidence → Relevance",
            exampleBullets: [
                "Name one genuine strength",
                "Back it up with a specific example",
                "Connect it to the job you're applying for"
            ]
        ),
        InterviewQuestion(
            category: "Strengths",
            question: "What is your greatest weakness?",
            framework: "Real → Action → Progress",
            exampleBullets: [
                "Be honest — don't say 'I'm a perfectionist'",
                "Show what you're actively doing to improve it",
                "End on a growth note, not a flaw note"
            ]
        ),
        InterviewQuestion(
            category: "Situational",
            question: "What would you do if a customer was rude to you?",
            framework: "Stay Calm → Empathize → Solve",
            exampleBullets: [
                "Stay professional — never match their energy",
                "Acknowledge their frustration without agreeing",
                "Focus on solving the problem, not winning the argument"
            ]
        ),
        InterviewQuestion(
            category: "Motivation",
            question: "Where do you see yourself in 5 years?",
            framework: "Grow → Contribute → Align",
            exampleBullets: [
                "Show ambition but stay realistic",
                "Tie your goals to skills this job helps build",
                "Don't say 'your job' — say what you want to be able to DO"
            ]
        ),
        InterviewQuestion(
            category: "Closing",
            question: "Do you have any questions for us?",
            framework: "Always Ask 2 Questions",
            exampleBullets: [
                "\"What does a typical day look like in this role?\"",
                "\"What does success look like in the first 90 days?\"",
                "Never say no — not asking shows low interest"
            ]
        ),
    ]

    @State private var currentIndex: Int = 0
    @State private var revealed: Bool = false
    @State private var confidence: [Int: Int] = [:]  // question index → 1-5 rating
    @State private var finished: Bool = false

    private var question: InterviewQuestion { questions[currentIndex] }
    private var avgConfidence: Double {
        guard !confidence.isEmpty else { return 0 }
        return Double(confidence.values.reduce(0, +)) / Double(confidence.count)
    }

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()
            if finished { finishedView } else { practiceView }
        }
        // Pin dark — the canvas never adapts, so the chrome shouldn't either.
        .environment(\.colorScheme, .dark)
    }

    private var practiceView: some View {
        ScrollView {
            VStack(spacing: EcilyDesign.Spacing.md) {
                if !isEmbedded {
                    SimulatorHeader(title: "Mock Interview", dismiss: dismiss)
                }

                // Progress
                HStack(spacing: 4) {
                    ForEach(0..<questions.count, id: \.self) { i in
                        Capsule()
                            .fill(confidence[i] != nil ? EcilyDesign.Colors.success :
                                  i == currentIndex ? EcilyDesign.Colors.gold :
                                  Color.white.opacity(0.1))
                            .frame(height: 5)
                            .animation(.spring(response: 0.3), value: currentIndex)
                    }
                }

                Text("Question \(currentIndex + 1) of \(questions.count)")
                    .font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.4))
                    .frame(maxWidth: .infinity, alignment: .trailing)

                // Category badge
                Text(question.category.uppercased())
                    .font(EcilyDesign.Fonts.body(10, weight: .black))
                    .foregroundColor(EcilyDesign.Colors.gold)
                    .tracking(2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                // Question card
                SimCard {
                    Text(question.question)
                        .font(EcilyDesign.Fonts.display(20, weight: .bold))
                        .foregroundColor(.white)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Answer hints
                if !revealed {
                    Button {
                        withAnimation(.spring(response: 0.4)) { revealed = true }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "lightbulb.fill")
                            Text("Show Answer Framework")
                        }
                        .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                        .foregroundColor(EcilyDesign.Colors.gold)
                        .frame(maxWidth: .infinity).frame(height: 44)
                        .background(EcilyDesign.Colors.gold.opacity(0.12))
                        .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                            .stroke(EcilyDesign.Colors.gold.opacity(0.3), lineWidth: 1))
                        .cornerRadius(EcilyDesign.Radius.md)
                    }
                } else {
                    SimCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 6) {
                                Image(systemName: "lightbulb.fill").foregroundColor(EcilyDesign.Colors.gold)
                                Text(question.framework).font(EcilyDesign.Fonts.body(12, weight: .bold)).foregroundColor(EcilyDesign.Colors.gold)
                            }
                            ForEach(question.exampleBullets, id: \.self) { bullet in
                                HStack(alignment: .top, spacing: 8) {
                                    Circle().fill(EcilyDesign.Colors.gold).frame(width: 5, height: 5).offset(y: 6)
                                    Text(bullet).font(EcilyDesign.Fonts.body(13)).foregroundColor(.white.opacity(0.85))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))

                    // Confidence rating
                    VStack(spacing: 8) {
                        Text("How confident do you feel answering this?")
                            .font(EcilyDesign.Fonts.body(13)).foregroundColor(.white.opacity(0.6))
                        HStack(spacing: 10) {
                            ForEach(1...5, id: \.self) { n in
                                Button {
                                    withAnimation { confidence[currentIndex] = n }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { advanceQuestion() }
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                } label: {
                                    Text("\(n)")
                                        .font(EcilyDesign.Fonts.mono(16, weight: .bold))
                                        .foregroundColor(confidence[currentIndex] == n ? .black : .white.opacity(0.6))
                                        .frame(width: 46, height: 46)
                                        .background(confidence[currentIndex] == n ? EcilyDesign.Colors.gold : EcilyDesign.Colors.darkBorder)
                                        .cornerRadius(EcilyDesign.Radius.sm)
                                }
                            }
                        }
                        HStack {
                            Text("Not sure").font(EcilyDesign.Fonts.body(10)).foregroundColor(.white.opacity(0.25))
                            Spacer()
                            Text("Nailed it").font(EcilyDesign.Fonts.body(10)).foregroundColor(.white.opacity(0.25))
                        }
                    }
                }
            }
            .padding(EcilyDesign.Spacing.md)
        }
    }

    private var finishedView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: avgConfidence >= 4 ? "checkmark.seal.fill" : avgConfidence >= 3 ? "chart.line.uptrend.xyaxis" : "book.fill")
                .font(EcilyDesign.Fonts.display(52, weight: .semibold))
                .foregroundColor(avgConfidence >= 4 ? EcilyDesign.Colors.gold : EcilyDesign.Colors.wallStreetGreen)
                .symbolRenderingMode(.hierarchical)
            Text(avgConfidence >= 4 ? "You'd walk in ready." : avgConfidence >= 3 ? "You're getting there — drill the weak spots." : "Confidence is reps. Run the questions again.")
                .font(EcilyDesign.Fonts.display(26, weight: .bold)).foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, EcilyDesign.Spacing.md)
            Text(String(format: "Avg confidence: %.1f / 5", avgConfidence))
                .font(EcilyDesign.Fonts.body(15)).foregroundColor(.white.opacity(0.55))

            SimCard {
                VStack(spacing: 8) {
                    Text("WEAK SPOTS").font(EcilyDesign.Fonts.body(10, weight: .black)).foregroundColor(EcilyDesign.Colors.error).tracking(2)
                    let weak = confidence.filter { $0.value <= 2 }.sorted { $0.key < $1.key }
                    if weak.isEmpty {
                        Text("None — solid across the board!").font(EcilyDesign.Fonts.body(13)).foregroundColor(.white.opacity(0.7))
                    } else {
                        ForEach(weak, id: \.key) { idx, _ in
                            Text("• \(questions[idx].question)").font(EcilyDesign.Fonts.body(12)).foregroundColor(.white.opacity(0.75))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }.padding(.horizontal, EcilyDesign.Spacing.md)

            Button("Practice Again") {
                withAnimation(.spring(response: 0.4)) {
                    currentIndex = 0; revealed = false; confidence = [:]; finished = false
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

    private func advanceQuestion() {
        let next = currentIndex + 1
        if next >= questions.count {
            withAnimation(.spring(response: 0.5)) { finished = true }
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            withAnimation(.spring(response: 0.35)) { currentIndex = next; revealed = false }
        }
    }
}
