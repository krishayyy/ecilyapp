//
//  BudgetBattleGame.swift
//  ecily
//
//  Budget Battle mini-game: allocate a monthly income across 5 categories.
//  Score 80%+ on every scenario (count derived from `scenarios`) to earn 200 EC.

import SwiftUI

// MARK: - Data Model

struct BudgetScenario: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let accent: Color
    let monthlyIncome: Double
    let idealAllocations: IdealAllocation   // target percentages (0-1)
    let tips: [String]

    struct IdealAllocation {
        var housing: Double     // 0.30
        var food: Double        // 0.15
        var transport: Double   // 0.10
        var savings: Double     // 0.20
        var fun: Double         // 0.25 (everything else)

        var total: Double { housing + food + transport + savings + fun }
    }
}

private let scenarios: [BudgetScenario] = [
    BudgetScenario(
        id: "s1_no_rent",
        title: "No Rent Right Now",
        subtitle: "$1,800/month after tax. Housing's covered for now — could be family, a relative, or a friend's place.",
        icon: "briefcase.fill",
        accent: EcilyDesign.Colors.wallStreetGreen,
        monthlyIncome: 1800,
        idealAllocations: BudgetScenario.IdealAllocation(
            housing: 0.0,
            food: 0.12,
            transport: 0.15,
            savings: 0.30,
            fun: 0.43
        ),
        tips: [
            "No rent right now? That's a window — save aggressively while you can.",
            "Aim to save 20-30% to build a real cash buffer before life gets more expensive.",
            "Transport at this stage usually means gas, insurance, or a transit pass."
        ]
    ),
    BudgetScenario(
        id: "s2_shared_rent",
        title: "Splitting Rent",
        subtitle: "$1,200/month. Sharing a place — rent + utilities split with others.",
        icon: "person.2.fill",
        accent: EcilyDesign.Colors.mindsetViolet,
        monthlyIncome: 1200,
        idealAllocations: BudgetScenario.IdealAllocation(
            housing: 0.30,
            food: 0.18,
            transport: 0.08,
            savings: 0.15,
            fun: 0.29
        ),
        tips: [
            "Splitting housing is one of the biggest financial moves you can make at this stage.",
            "Cooking instead of eating out can cut food costs in half — meal prep helps.",
            "Even 15% to savings builds a real emergency cushion within a year."
        ]
    ),
    BudgetScenario(
        id: "s3_on_your_own",
        title: "On Your Own",
        subtitle: "Full-time job, all bills are yours — $3,400/month take-home.",
        icon: "building.2.fill",
        accent: EcilyDesign.Colors.gold,
        monthlyIncome: 3400,
        idealAllocations: BudgetScenario.IdealAllocation(
            housing: 0.28,
            food: 0.12,
            transport: 0.10,
            savings: 0.20,
            fun: 0.30
        ),
        tips: [
            "The 50/30/20 framework: 50% needs, 30% wants, 20% savings & debt.",
            "If housing eats more than 30%, that's a signal — roommates or a smaller place can free up real money.",
            "Automate your savings transfer on payday — pay yourself before you can spend it."
        ]
    ),
    BudgetScenario(
        id: "s4_supporting_family",
        title: "Helping Out at Home",
        subtitle: "$2,000/month. Part of what you earn goes toward the household — bills, groceries, or family.",
        icon: "heart.fill",
        accent: EcilyDesign.Colors.creditPink,
        monthlyIncome: 2000,
        idealAllocations: BudgetScenario.IdealAllocation(
            housing: 0.15,   // family contribution
            food: 0.15,
            transport: 0.12,
            savings: 0.18,
            fun: 0.40
        ),
        tips: [
            "Contributing to family is real — budget for it so it doesn't blow up your month.",
            "Aim to save SOMETHING even while supporting others. A small buffer protects you AND them.",
            "Set a fixed amount you give monthly. Open-ended generosity drains both wallets."
        ]
    )
]

// MARK: - Category Colors (shared by sliders + pie chart)

private enum BudgetCategoryColor {
    static let housing   = EcilyDesign.Colors.realEstateBrown
    static let food      = EcilyDesign.Colors.warning
    static let transport = EcilyDesign.Colors.taxBlue
    static let savings   = EcilyDesign.Colors.success
    static let fun       = EcilyDesign.Colors.mindsetViolet
}

// MARK: - Main View

struct BudgetBattleView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var currentScenarioIndex = 0
    @State private var phase: GamePhase = .intro

    @State private var housing: Double = 0.20
    @State private var food: Double = 0.15
    @State private var transport: Double = 0.12
    @State private var savings: Double = 0.20
    // fun is derived: 1 - others

    @State private var scoreHistory: [Double] = []
    @State private var lastScore: Double = 0
    @State private var showTips = false
    @State private var coinRewardGiven = false

    /// Last haptic detent (5% steps) per slider, so drags only tick on
    /// crossing meaningful boundaries — not on every 1% change.
    @State private var sliderDetents: [String: Int] = [:]

    private var scenario: BudgetScenario { scenarios[currentScenarioIndex] }
    private var funSlice: Double { max(0, 1 - housing - food - transport - savings) }
    private var totalAllocated: Double { housing + food + transport + savings + funSlice }

    private var isDark: Bool { colorScheme == .dark }
    private var tp: Color    { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var ts: Color    { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }
    private var tt: Color    { EcilyDesign.Colors.adaptiveTextTertiary(colorScheme) }
    private var cardFill: Color { EcilyDesign.Colors.adaptiveCardFill(colorScheme) }
    private var userAccent: Color { userVM.accentColor }

    enum GamePhase {
        case intro, playing, result, summary
    }

    var body: some View {
        ZStack {
            (isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase)
                .ignoresSafeArea()

            // Atmospheric accent gradient (DESIGN.md)
            LinearGradient(
                colors: [
                    userAccent.opacity(isDark ? 0.30 : 0.16),
                    userAccent.opacity(isDark ? 0.05 : 0.02),
                    .clear
                ],
                startPoint: .topLeading,
                endPoint: UnitPoint(x: 0.9, y: 0.75)
            )
            .ignoresSafeArea()

            switch phase {
            case .intro:
                introScreen
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            case .playing:
                playingScreen
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            case .result:
                resultScreen
                    .transition(.asymmetric(insertion: .scale(scale: 0.96).combined(with: .opacity), removal: .move(edge: .leading)))
            case .summary:
                summaryScreen
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .opacity))
            }
        }
        .animation(EcilyMotion.flow, value: phase)
        .animation(EcilyMotion.flow, value: currentScenarioIndex)
        .onDisappear {
            // Save reward even if user swipes away from the summary screen
            if phase == .summary && !coinRewardGiven {
                let allPassed = scoreHistory.count == scenarios.count && scoreHistory.allSatisfy { $0 >= 0.8 }
                let ecEarned = allPassed ? 200 : scoreHistory.filter { $0 >= 0.8 }.count * 50
                if ecEarned > 0 { awardCoins(ecEarned) }
            }
        }
    }

    // MARK: - Intro

    private var introScreen: some View {
        VStack(spacing: 0) {
            headerBar(title: "Budget Battle")

            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Icon — flat accent-tinted circle
                    ZStack {
                        Circle()
                            .fill(userAccent.opacity(isDark ? 0.16 : 0.12))
                            .frame(width: 96, height: 96)
                        Image(systemName: "chart.pie.fill")
                            .font(EcilyDesign.Fonts.display(38, weight: .bold))
                            .foregroundColor(userAccent)
                    }
                    .padding(.top, 32)

                    VStack(spacing: 10) {
                        Text("Budget Battle")
                            .font(EcilyDesign.Fonts.display(30, weight: .black))
                            .foregroundColor(tp)
                        Text("Pick the scenario closest to your life. Split your income across 5 categories. Match the ideal split to score — crush all \(scenarios.count) rounds to earn 200 EC.")
                            .font(EcilyDesign.Fonts.display(14))
                            .foregroundColor(ts)
                            .multilineTextAlignment(.center)
                            .lineSpacing(5)
                            .padding(.horizontal, 24)
                    }

                    // How to play
                    VStack(spacing: 10) {
                        howToRow("1", "Read the scenario", "person.crop.circle.fill")
                        howToRow("2", "Drag sliders to split your income", "slider.horizontal.3")
                        howToRow("3", "Score 80%+ on all \(scenarios.count) for 200 EC", "star.fill")
                    }
                    .padding(.horizontal, 20)

                    // CTA
                    primaryCTA("Start Round 1 of \(scenarios.count)", fill: userAccent) {
                        resetSliders(for: scenario)
                        withAnimation { phase = .playing }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
        }
    }

    private func howToRow(_ num: String, _ text: String, _ icon: String) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(userAccent.opacity(isDark ? 0.15 : 0.10))
                    .frame(width: 36, height: 36)
                Text(num)
                    .font(EcilyDesign.Fonts.mono(14, weight: .black))
                    .foregroundColor(userAccent)
            }
            Text(text)
                .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                .foregroundColor(tp.opacity(0.8))
            Spacer()
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.display(13))
                .foregroundColor(tt)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(cardFill))
    }

    // MARK: - Playing

    private var playingScreen: some View {
        VStack(spacing: 0) {
            headerBar(title: "Round \(currentScenarioIndex + 1) of \(scenarios.count)")

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Scenario card
                    scenarioCard
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    // Pie preview
                    BudgetPieChart(
                        housing: housing, food: food,
                        transport: transport, savings: savings, fun: funSlice,
                        accent: scenario.accent
                    )
                    .frame(width: 180, height: 180)

                    // Sliders
                    VStack(spacing: 14) {
                        budgetSlider(
                            label: "Housing", icon: "house.fill",
                            color: BudgetCategoryColor.housing,
                            value: $housing,
                            maxValue: 0.55,
                            income: scenario.monthlyIncome
                        )
                        budgetSlider(
                            label: "Food", icon: "fork.knife",
                            color: BudgetCategoryColor.food,
                            value: $food,
                            maxValue: 0.35,
                            income: scenario.monthlyIncome
                        )
                        budgetSlider(
                            label: "Transport", icon: "car.fill",
                            color: BudgetCategoryColor.transport,
                            value: $transport,
                            maxValue: 0.30,
                            income: scenario.monthlyIncome
                        )
                        budgetSlider(
                            label: "Savings", icon: "banknote.fill",
                            color: BudgetCategoryColor.savings,
                            value: $savings,
                            maxValue: 0.50,
                            income: scenario.monthlyIncome
                        )

                        // Fun (derived)
                        HStack {
                            HStack(spacing: 8) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(BudgetCategoryColor.fun.opacity(isDark ? 0.2 : 0.12))
                                        .frame(width: 32, height: 32)
                                    Image(systemName: "gamecontroller.fill")
                                        .font(EcilyDesign.Fonts.display(13))
                                        .foregroundColor(BudgetCategoryColor.fun)
                                }
                                VStack(alignment: .leading, spacing: 1) {
                                    Text("Fun & Misc")
                                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                                        .foregroundColor(tp)
                                    Text("Auto-calculated")
                                        .font(EcilyDesign.Fonts.display(10))
                                        .foregroundColor(tt)
                                }
                            }
                            Spacer()
                            Text(EcilyFormat.currency(funSlice * scenario.monthlyIncome))
                                .font(EcilyDesign.Fonts.mono(14, weight: .black))
                                .foregroundColor(funSlice < 0 ? EcilyDesign.Colors.error : BudgetCategoryColor.fun)
                        }
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 14).fill(cardFill))
                    }
                    .padding(.horizontal, 20)

                    // Submit
                    if funSlice >= 0 {
                        primaryCTA("Submit Budget", fill: scenario.accent) {
                            submitAllocation()
                        }
                        .padding(.horizontal, 20)
                    } else {
                        Text("Over budget! Reduce some categories.")
                            .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                            .foregroundColor(EcilyDesign.Colors.error)
                            .padding(.horizontal, 20)
                    }

                    Spacer().frame(height: 40)
                }
            }
        }
    }

    private var scenarioCard: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(scenario.accent.opacity(isDark ? 0.15 : 0.10))
                    .frame(width: 48, height: 48)
                Image(systemName: scenario.icon)
                    .font(EcilyDesign.Fonts.display(20, weight: .semibold))
                    .foregroundColor(scenario.accent)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(scenario.title)
                    .font(EcilyDesign.Fonts.display(16, weight: .black))
                    .foregroundColor(tp)
                Text(scenario.subtitle)
                    .font(EcilyDesign.Fonts.display(12))
                    .foregroundColor(ts)
                    .lineLimit(2)
                Text("Monthly income: \(EcilyFormat.currency(scenario.monthlyIncome))")
                    .font(EcilyDesign.Fonts.mono(12, weight: .bold))
                    .foregroundColor(scenario.accent)
                    .padding(.top, 2)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(cardFill)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(scenario.accent.opacity(0.2), lineWidth: 1))
        )
    }

    private func budgetSlider(label: String, icon: String, color: Color, value: Binding<Double>, maxValue: Double, income: Double) -> some View {
        VStack(spacing: 8) {
            HStack {
                HStack(spacing: 8) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(color.opacity(isDark ? 0.2 : 0.12))
                            .frame(width: 32, height: 32)
                        Image(systemName: icon)
                            .font(EcilyDesign.Fonts.display(13))
                            .foregroundColor(color)
                    }
                    Text(label)
                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                        .foregroundColor(tp)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 1) {
                    Text(EcilyFormat.currency(value.wrappedValue * income))
                        .font(EcilyDesign.Fonts.mono(14, weight: .black))
                        .foregroundColor(color)
                    Text("\(Int(value.wrappedValue * 100))%")
                        .font(EcilyDesign.Fonts.mono(10))
                        .foregroundColor(tt)
                }
            }

            Slider(value: value, in: 0...maxValue, step: 0.01)
                .tint(color)
                .onChange(of: value.wrappedValue) { _, newValue in
                    // Tick only on crossing a 5% detent — not every 1% step.
                    // Same pattern as UtilizationDialCanvas detent sliders.
                    let detent = Int((newValue * 20).rounded())
                    if sliderDetents[label] != detent {
                        sliderDetents[label] = detent
                        Haptics.tick()
                    }
                }
                .accessibilityLabel(label)
                .accessibilityValue("\(Int(value.wrappedValue * 100)) percent, $\(Int(value.wrappedValue * income))")
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(cardFill))
    }

    // MARK: - Result

    private var resultScreen: some View {
        let score = lastScore
        let passed = score >= 0.8
        let ideal = scenario.idealAllocations

        return VStack(spacing: 0) {
            headerBar(title: "Results")

            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    // Score ring
                    ZStack {
                        Circle()
                            .stroke(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.07), lineWidth: 12)
                            .frame(width: 140, height: 140)
                        Circle()
                            .trim(from: 0, to: score)
                            .stroke(
                                passed ? EcilyDesign.Colors.success : EcilyDesign.Colors.error,
                                style: StrokeStyle(lineWidth: 12, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .frame(width: 140, height: 140)
                            .animation(EcilyMotion.fill, value: score)
                        VStack(spacing: 2) {
                            Text("\(Int(score * 100))%")
                                .font(EcilyDesign.Fonts.mono(32, weight: .black))
                                .foregroundColor(tp)
                            Text(passed ? "Passed!" : "Try again")
                                .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                                .foregroundColor(passed ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
                        }
                    }
                    .padding(.top, 24)

                    // Breakdown table
                    VStack(spacing: 0) {
                        resultRow("Housing", yours: housing, ideal: ideal.housing, income: scenario.monthlyIncome)
                        Divider().background(EcilyDesign.Colors.adaptiveBorder(colorScheme))
                        resultRow("Food", yours: food, ideal: ideal.food, income: scenario.monthlyIncome)
                        Divider().background(EcilyDesign.Colors.adaptiveBorder(colorScheme))
                        resultRow("Transport", yours: transport, ideal: ideal.transport, income: scenario.monthlyIncome)
                        Divider().background(EcilyDesign.Colors.adaptiveBorder(colorScheme))
                        resultRow("Savings", yours: savings, ideal: ideal.savings, income: scenario.monthlyIncome)
                        Divider().background(EcilyDesign.Colors.adaptiveBorder(colorScheme))
                        resultRow("Fun & Misc", yours: funSlice, ideal: ideal.fun, income: scenario.monthlyIncome)
                    }
                    .background(RoundedRectangle(cornerRadius: 16).fill(cardFill))
                    .padding(.horizontal, 20)

                    // Tips
                    VStack(alignment: .leading, spacing: 10) {
                        Text("CILY'S TIPS")
                            .font(EcilyDesign.Fonts.display(11, weight: .black))
                            .tracking(2)
                            .foregroundColor(tt)
                        ForEach(scenario.tips, id: \.self) { tip in
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "lightbulb.fill")
                                    .font(EcilyDesign.Fonts.display(11))
                                    .foregroundColor(EcilyDesign.Colors.gold)
                                    .padding(.top, 2)
                                Text(tip)
                                    .font(EcilyDesign.Fonts.display(13))
                                    .foregroundColor(tp.opacity(0.7))
                                    .lineSpacing(4)
                            }
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(EcilyDesign.Colors.gold.opacity(isDark ? 0.06 : 0.08)))
                        }
                    }
                    .padding(.horizontal, 20)

                    // CTA
                    primaryCTA(nextButtonLabel, fill: passed ? scenario.accent : EcilyDesign.Colors.error) {
                        advanceAfterResult()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
    }

    private func resultRow(_ label: String, yours: Double, ideal: Double, income: Double) -> some View {
        let diff = abs(yours - ideal)
        let close = diff <= 0.06
        let over = yours > ideal + 0.06

        return HStack {
            Text(label)
                .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                .foregroundColor(tp.opacity(0.8))
                .frame(width: 90, alignment: .leading)
            Spacer()
            VStack(alignment: .trailing, spacing: 1) {
                Text("You: \(Int(yours * 100))%")
                    .font(EcilyDesign.Fonts.mono(12, weight: .bold))
                    .foregroundColor(tp)
                Text("Ideal: \(Int(ideal * 100))%")
                    .font(EcilyDesign.Fonts.mono(11))
                    .foregroundColor(tt)
            }
            Image(systemName: close ? "checkmark.circle.fill" : over ? "arrow.up.circle.fill" : "arrow.down.circle.fill")
                .font(EcilyDesign.Fonts.display(18))
                .foregroundColor(close ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
                .frame(width: 24)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var nextButtonLabel: String {
        let isLast = currentScenarioIndex == scenarios.count - 1
        if lastScore < 0.8 {
            return "Try This Round Again"
        } else if isLast {
            return "See Final Results"
        } else {
            return "Next Round →"
        }
    }

    // MARK: - Summary

    private var summaryScreen: some View {
        let totalScore = scoreHistory.isEmpty ? 0 : scoreHistory.reduce(0, +) / Double(scoreHistory.count)
        let allPassed = scoreHistory.count == scenarios.count && scoreHistory.allSatisfy { $0 >= 0.8 }
        let ecEarned = allPassed ? 200 : scoreHistory.filter { $0 >= 0.8 }.count * 50

        return VStack(spacing: 0) {
            headerBar(title: "Battle Complete!")

            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Trophy — flat gold circle, no gradient
                    ZStack {
                        Circle()
                            .fill(allPassed ? EcilyDesign.Colors.gold : cardFill)
                            .frame(width: 110, height: 110)
                            .shadow(color: allPassed ? EcilyDesign.Colors.gold.opacity(0.30) : .clear, radius: 16, y: 6)
                        Image(systemName: allPassed ? "trophy.fill" : "chart.bar.fill")
                            .font(EcilyDesign.Fonts.display(44, weight: .bold))
                            .foregroundColor(allPassed ? .black : ts)
                    }
                    .padding(.top, 28)

                    VStack(spacing: 8) {
                        Text(allPassed ? "Budget Master!" : "Good Effort")
                            .font(EcilyDesign.Fonts.display(28, weight: .black))
                            .foregroundColor(tp)
                        Text("Average score: \(Int(totalScore * 100))%")
                            .font(EcilyDesign.Fonts.display(14))
                            .foregroundColor(ts)
                    }

                    // Per-round scores
                    VStack(spacing: 10) {
                        Text("YOUR SCORES")
                            .font(EcilyDesign.Fonts.display(11, weight: .black))
                            .tracking(2)
                            .foregroundColor(tt)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)

                        ForEach(Array(scoreHistory.enumerated()), id: \.offset) { i, s in
                            HStack {
                                Text("Round \(i + 1): \(scenarios[i].title)")
                                    .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                                    .foregroundColor(tp.opacity(0.8))
                                Spacer()
                                Text("\(Int(s * 100))%")
                                    .font(EcilyDesign.Fonts.mono(14, weight: .black))
                                    .foregroundColor(s >= 0.8 ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
                                Image(systemName: s >= 0.8 ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundColor(s >= 0.8 ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(cardFill))
                            .padding(.horizontal, 20)
                        }
                    }

                    // Real-money takeaway
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "banknote")
                            .font(EcilyDesign.Fonts.display(15, weight: .bold))
                            .foregroundColor(userAccent)
                            .padding(.top, 2)
                        Text("Here's the real-money version: the exact percentages will shift with your life, but people who decide where every dollar goes before the month starts keep more of it. A budget you only keep in your head will lie to you.")
                            .font(EcilyDesign.Fonts.display(13))
                            .foregroundColor(tp.opacity(0.65))
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(cardFill)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(userAccent.opacity(0.18), lineWidth: 1))
                    )
                    .padding(.horizontal, 20)

                    // EC reward
                    if ecEarned > 0 {
                        VStack(spacing: 8) {
                            Text("+\(ecEarned) EC")
                                .font(EcilyDesign.Fonts.mono(40, weight: .black))
                                .foregroundColor(EcilyDesign.Colors.gold)
                            Text("Ecily Coins earned!")
                                .font(EcilyDesign.Fonts.display(14))
                                .foregroundColor(ts)
                        }
                        .padding(.vertical, 20)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(EcilyDesign.Colors.gold.opacity(isDark ? 0.08 : 0.10))
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(EcilyDesign.Colors.gold.opacity(0.2), lineWidth: 1))
                        )
                        .padding(.horizontal, 20)
                    }

                    // Done button
                    primaryCTA("Claim & Close", fill: allPassed ? EcilyDesign.Colors.gold : userAccent) {
                        if ecEarned > 0 && !coinRewardGiven {
                            awardCoins(ecEarned)
                        }
                        dismiss()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
    }

    // MARK: - Shared CTA (Capsule + accent shadow, DESIGN.md recipe)

    private func primaryCTA(_ title: String, fill: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(EcilyDesign.Fonts.display(16, weight: .black))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    Capsule()
                        .fill(fill)
                        .shadow(color: fill.opacity(0.45), radius: 14, y: 5)
                )
        }
        .buttonStyle(PressableButtonStyle())
    }

    // MARK: - Header

    private func headerBar(title: String) -> some View {
        HStack {
            closeButton
            Spacer()
            Text(title)
                .font(EcilyDesign.Fonts.display(17, weight: .black))
                .foregroundColor(tp)
            Spacer()
            progressDots
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(isDark ? Color.white.opacity(0.03) : Color.black.opacity(0.02))
    }

    private var closeButton: some View {
        Button { dismiss() } label: {
            Image(systemName: "xmark")
                .font(EcilyDesign.Fonts.display(14, weight: .bold))
                .foregroundColor(tp)
                .frame(width: 36, height: 36)
                .background(Circle().fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05)))
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Close game")
    }

    private var progressDots: some View {
        let dotCount: Int = scenarios.count
        let rowWidth: CGFloat = CGFloat(dotCount) * 8 + CGFloat(dotCount - 1) * 5
        return HStack(spacing: 5) {
            ForEach(0..<dotCount, id: \.self) { i in
                Circle()
                    .fill(progressDotColor(i))
                    .frame(width: 8, height: 8)
            }
        }
        .frame(width: rowWidth, alignment: .trailing)
    }

    private func progressDotColor(_ i: Int) -> Color {
        guard i < scoreHistory.count else {
            return isDark ? Color.white.opacity(0.15) : Color.black.opacity(0.12)
        }
        return scoreHistory[i] >= 0.8 ? EcilyDesign.Colors.success : EcilyDesign.Colors.error
    }

    // MARK: - Logic

    private func resetSliders(for s: BudgetScenario) {
        housing   = s.idealAllocations.housing   * Double.random(in: 0.6...1.4)
        food      = s.idealAllocations.food      * Double.random(in: 0.6...1.4)
        transport = s.idealAllocations.transport * Double.random(in: 0.6...1.4)
        savings   = s.idealAllocations.savings   * Double.random(in: 0.6...1.4)
        // Clamp to valid ranges
        housing   = min(housing, 0.55)
        food      = min(food, 0.35)
        transport = min(transport, 0.30)
        savings   = min(savings, 0.50)
        // Re-seed haptic detents so the reset itself doesn't tick
        sliderDetents = [
            "Housing":   Int((housing * 20).rounded()),
            "Food":      Int((food * 20).rounded()),
            "Transport": Int((transport * 20).rounded()),
            "Savings":   Int((savings * 20).rounded())
        ]
    }

    private func submitAllocation() {
        let ideal = scenario.idealAllocations
        let diffs: [Double] = [
            abs(housing   - ideal.housing),
            abs(food      - ideal.food),
            abs(transport - ideal.transport),
            abs(savings   - ideal.savings),
            abs(funSlice  - ideal.fun)
        ]
        // Average deviation (0 = perfect, 0.2 = 20% off per category)
        let avgDiff = diffs.reduce(0, +) / Double(diffs.count)
        let score = max(0, 1.0 - avgDiff * 3.0)   // each 1% off costs 3% score
        lastScore = min(1.0, score)

        if lastScore >= 0.8 { Haptics.success() } else { Haptics.warning() }
        withAnimation { phase = .result }
    }

    private func advanceAfterResult() {
        if lastScore < 0.8 {
            // Retry same round
            resetSliders(for: scenario)
            withAnimation { phase = .playing }
        } else {
            scoreHistory.append(lastScore)
            if currentScenarioIndex < scenarios.count - 1 {
                currentScenarioIndex += 1
                resetSliders(for: scenario)
                withAnimation { phase = .playing }
            } else {
                withAnimation { phase = .summary }
            }
        }
    }

    private func awardCoins(_ amount: Int) {
        guard !coinRewardGiven, var u = userVM.user else { return }
        u.ecilyCoins += amount
        coinRewardGiven = true
        Task { await userVM.saveUser(u) }
    }
}

// MARK: - Pie Chart

private struct BudgetPieChart: View {
    let housing: Double
    let food: Double
    let transport: Double
    let savings: Double
    let fun: Double
    let accent: Color

    private var slices: [(Double, Color)] {
        [
            (housing,   BudgetCategoryColor.housing),
            (food,      BudgetCategoryColor.food),
            (transport, BudgetCategoryColor.transport),
            (savings,   BudgetCategoryColor.savings),
            (fun,       BudgetCategoryColor.fun)
        ].filter { $0.0 > 0 }
    }

    var body: some View {
        Canvas { ctx, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2 - 8
            var startAngle = Angle.degrees(-90)
            let total = max(1e-6, housing + food + transport + savings + fun)

            for (value, color) in slices {
                let sweep = Angle.degrees(360 * value / total)
                var path = Path()
                path.move(to: center)
                path.addArc(center: center, radius: radius,
                            startAngle: startAngle, endAngle: startAngle + sweep,
                            clockwise: false)
                path.closeSubpath()
                ctx.fill(path, with: .color(color))
                startAngle += sweep
            }

            // Center cutout — punched out, so any background (dark, light,
            // atmospheric gradient) shows through instead of a hardcoded color.
            var cutout = Path()
            cutout.addEllipse(in: CGRect(
                x: center.x - radius * 0.52,
                y: center.y - radius * 0.52,
                width: radius * 1.04,
                height: radius * 1.04
            ))
            ctx.blendMode = .destinationOut
            ctx.fill(cutout, with: .color(.black))
        }
    }
}
