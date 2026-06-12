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
        accent: Color(hex: "#4ECDC4"),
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
        accent: Color(hex: "#A78BFA"),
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
        accent: Color(hex: "#F59E0B"),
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

// MARK: - Main View

struct BudgetBattleView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss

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

    private var scenario: BudgetScenario { scenarios[currentScenarioIndex] }
    private var funSlice: Double { max(0, 1 - housing - food - transport - savings) }
    private var totalAllocated: Double { housing + food + transport + savings + funSlice }

    enum GamePhase {
        case intro, playing, result, summary
    }

    var body: some View {
        ZStack {
            Color(hex: "#050508").ignoresSafeArea()

            switch phase {
            case .intro:
                introScreen
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            case .playing:
                playingScreen
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            case .result:
                resultScreen
                    .transition(.asymmetric(insertion: .scale(scale: 0.92).combined(with: .opacity), removal: .move(edge: .leading)))
            case .summary:
                summaryScreen
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: phase)
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: currentScenarioIndex)
        .preferredColorScheme(.dark)   // Game is intentionally always-dark, like immersive game UIs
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
                    // Icon
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [Color(hex: "#4ECDC4"), Color(hex: "#A78BFA")],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ))
                            .frame(width: 96, height: 96)
                            .shadow(color: Color(hex: "#4ECDC4").opacity(0.4), radius: 24)
                        Image(systemName: "chart.pie.fill")
                            .font(EcilyDesign.Fonts.display(38, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(.top, 32)

                    VStack(spacing: 10) {
                        Text("Budget Battle")
                            .font(EcilyDesign.Fonts.display(30, weight: .black))
                            .foregroundColor(.white)
                        Text("Pick the scenario closest to your life. Split your income across 5 categories. Match the ideal split to score — crush all \(scenarios.count) rounds to earn 200 EC.")
                            .font(EcilyDesign.Fonts.display(14))
                            .foregroundColor(.white.opacity(0.55))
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
                    Button {
                        resetSliders(for: scenario)
                        withAnimation { phase = .playing }
                    } label: {
                        Text("Start Round 1 of \(scenarios.count)")
                            .font(EcilyDesign.Fonts.display(16, weight: .black))
                            .foregroundColor(Color(hex: "#050508"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(hex: "#4ECDC4"))
                            )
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
                    .fill(Color(hex: "#4ECDC4").opacity(0.15))
                    .frame(width: 36, height: 36)
                Text(num)
                    .font(EcilyDesign.Fonts.display(14, weight: .black))
                    .foregroundColor(Color(hex: "#4ECDC4"))
            }
            Text(text)
                .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                .foregroundColor(.white.opacity(0.8))
            Spacer()
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.display(13))
                .foregroundColor(.white.opacity(0.2))
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.05)))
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
                            color: Color(hex: "#FF6B6B"),
                            value: $housing,
                            maxValue: 0.55,
                            income: scenario.monthlyIncome
                        )
                        budgetSlider(
                            label: "Food", icon: "fork.knife",
                            color: Color(hex: "#FFE66D"),
                            value: $food,
                            maxValue: 0.35,
                            income: scenario.monthlyIncome
                        )
                        budgetSlider(
                            label: "Transport", icon: "car.fill",
                            color: Color(hex: "#4ECDC4"),
                            value: $transport,
                            maxValue: 0.30,
                            income: scenario.monthlyIncome
                        )
                        budgetSlider(
                            label: "Savings", icon: "banknote.fill",
                            color: Color(hex: "#95E1D3"),
                            value: $savings,
                            maxValue: 0.50,
                            income: scenario.monthlyIncome
                        )

                        // Fun (derived)
                        HStack {
                            HStack(spacing: 8) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color(hex: "#A78BFA").opacity(0.2))
                                        .frame(width: 32, height: 32)
                                    Image(systemName: "gamecontroller.fill")
                                        .font(EcilyDesign.Fonts.display(13))
                                        .foregroundColor(Color(hex: "#A78BFA"))
                                }
                                VStack(alignment: .leading, spacing: 1) {
                                    Text("Fun & Misc")
                                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                                        .foregroundColor(.white)
                                    Text("Auto-calculated")
                                        .font(EcilyDesign.Fonts.display(10))
                                        .foregroundColor(.white.opacity(0.4))
                                }
                            }
                            Spacer()
                            Text("$\(Int(funSlice * scenario.monthlyIncome))")
                                .font(EcilyDesign.Fonts.display(14, weight: .black))
                                .foregroundColor(funSlice < 0 ? Color(hex: "#FF6B6B") : Color(hex: "#A78BFA"))
                        }
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.05)))
                    }
                    .padding(.horizontal, 20)

                    // Submit
                    if funSlice >= 0 {
                        Button {
                            submitAllocation()
                        } label: {
                            Text("Submit Budget")
                                .font(EcilyDesign.Fonts.display(16, weight: .black))
                                .foregroundColor(Color(hex: "#050508"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(RoundedRectangle(cornerRadius: 16).fill(scenario.accent))
                        }
                        .padding(.horizontal, 20)
                    } else {
                        Text("Over budget! Reduce some categories.")
                            .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                            .foregroundColor(Color(hex: "#FF6B6B"))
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
                    .fill(scenario.accent.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: scenario.icon)
                    .font(EcilyDesign.Fonts.display(20, weight: .semibold))
                    .foregroundColor(scenario.accent)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(scenario.title)
                    .font(EcilyDesign.Fonts.display(16, weight: .black))
                    .foregroundColor(.white)
                Text(scenario.subtitle)
                    .font(EcilyDesign.Fonts.display(12))
                    .foregroundColor(.white.opacity(0.5))
                    .lineLimit(2)
                Text("Monthly income: $\(Int(scenario.monthlyIncome))")
                    .font(EcilyDesign.Fonts.display(12, weight: .bold))
                    .foregroundColor(scenario.accent)
                    .padding(.top, 2)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(scenario.accent.opacity(0.2), lineWidth: 1))
        )
    }

    private func budgetSlider(label: String, icon: String, color: Color, value: Binding<Double>, maxValue: Double, income: Double) -> some View {
        VStack(spacing: 8) {
            HStack {
                HStack(spacing: 8) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(color.opacity(0.2))
                            .frame(width: 32, height: 32)
                        Image(systemName: icon)
                            .font(EcilyDesign.Fonts.display(13))
                            .foregroundColor(color)
                    }
                    Text(label)
                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                        .foregroundColor(.white)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 1) {
                    Text("$\(Int(value.wrappedValue * income))")
                        .font(EcilyDesign.Fonts.display(14, weight: .black))
                        .foregroundColor(color)
                    Text("\(Int(value.wrappedValue * 100))%")
                        .font(EcilyDesign.Fonts.display(10))
                        .foregroundColor(.white.opacity(0.4))
                }
            }

            Slider(value: value, in: 0...maxValue, step: 0.01)
                .tint(color)
                .onChange(of: value.wrappedValue) { _, _ in
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
                .accessibilityLabel(label)
                .accessibilityValue("\(Int(value.wrappedValue * 100)) percent, $\(Int(value.wrappedValue * income))")
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.05)))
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
                            .stroke(Color.white.opacity(0.08), lineWidth: 12)
                            .frame(width: 140, height: 140)
                        Circle()
                            .trim(from: 0, to: score)
                            .stroke(
                                passed ? Color(hex: "#4ECDC4") : Color(hex: "#FF6B6B"),
                                style: StrokeStyle(lineWidth: 12, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .frame(width: 140, height: 140)
                            .animation(.spring(response: 1.0, dampingFraction: 0.7), value: score)
                        VStack(spacing: 2) {
                            Text("\(Int(score * 100))%")
                                .font(EcilyDesign.Fonts.display(32, weight: .black))
                                .foregroundColor(.white)
                            Text(passed ? "Passed!" : "Try again")
                                .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                                .foregroundColor(passed ? Color(hex: "#4ECDC4") : Color(hex: "#FF6B6B"))
                        }
                    }
                    .padding(.top, 24)

                    // Breakdown table
                    VStack(spacing: 0) {
                        resultRow("Housing", yours: housing, ideal: ideal.housing, income: scenario.monthlyIncome)
                        Divider().background(Color.white.opacity(0.06))
                        resultRow("Food", yours: food, ideal: ideal.food, income: scenario.monthlyIncome)
                        Divider().background(Color.white.opacity(0.06))
                        resultRow("Transport", yours: transport, ideal: ideal.transport, income: scenario.monthlyIncome)
                        Divider().background(Color.white.opacity(0.06))
                        resultRow("Savings", yours: savings, ideal: ideal.savings, income: scenario.monthlyIncome)
                        Divider().background(Color.white.opacity(0.06))
                        resultRow("Fun & Misc", yours: funSlice, ideal: ideal.fun, income: scenario.monthlyIncome)
                    }
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.05)))
                    .padding(.horizontal, 20)

                    // Tips
                    VStack(alignment: .leading, spacing: 10) {
                        Text("CILY'S TIPS")
                            .font(EcilyDesign.Fonts.display(11, weight: .black))
                            .tracking(2)
                            .foregroundColor(.white.opacity(0.35))
                        ForEach(scenario.tips, id: \.self) { tip in
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "lightbulb.fill")
                                    .font(EcilyDesign.Fonts.display(11))
                                    .foregroundColor(Color(hex: "#FFE066"))
                                    .padding(.top, 2)
                                Text(tip)
                                    .font(EcilyDesign.Fonts.display(13))
                                    .foregroundColor(.white.opacity(0.7))
                                    .lineSpacing(4)
                            }
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: "#FFE066").opacity(0.06)))
                        }
                    }
                    .padding(.horizontal, 20)

                    // CTA
                    Button {
                        advanceAfterResult()
                    } label: {
                        Text(nextButtonLabel)
                            .font(EcilyDesign.Fonts.display(16, weight: .black))
                            .foregroundColor(Color(hex: "#050508"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(passed ? scenario.accent : Color(hex: "#FF6B6B"))
                            )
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
                .foregroundColor(.white.opacity(0.8))
                .frame(width: 90, alignment: .leading)
            Spacer()
            VStack(alignment: .trailing, spacing: 1) {
                Text("You: \(Int(yours * 100))%")
                    .font(EcilyDesign.Fonts.display(12, weight: .bold))
                    .foregroundColor(.white)
                Text("Ideal: \(Int(ideal * 100))%")
                    .font(EcilyDesign.Fonts.display(11))
                    .foregroundColor(.white.opacity(0.4))
            }
            Image(systemName: close ? "checkmark.circle.fill" : over ? "arrow.up.circle.fill" : "arrow.down.circle.fill")
                .font(EcilyDesign.Fonts.display(18))
                .foregroundColor(close ? Color(hex: "#4ECDC4") : Color(hex: "#FF6B6B"))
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
                    // Trophy
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: allPassed
                                    ? [Color(hex: "#FFE066"), Color(hex: "#F59E0B")]
                                    : [Color.white.opacity(0.1), Color.white.opacity(0.05)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ))
                            .frame(width: 110, height: 110)
                            .shadow(color: allPassed ? Color(hex: "#FFE066").opacity(0.5) : .clear, radius: 24)
                        Image(systemName: allPassed ? "trophy.fill" : "chart.bar.fill")
                            .font(EcilyDesign.Fonts.display(44, weight: .bold))
                            .foregroundColor(allPassed ? Color(hex: "#050508") : .white.opacity(0.5))
                    }
                    .padding(.top, 28)

                    VStack(spacing: 8) {
                        Text(allPassed ? "Budget Master!" : "Good Effort")
                            .font(EcilyDesign.Fonts.display(28, weight: .black))
                            .foregroundColor(.white)
                        Text("Average score: \(Int(totalScore * 100))%")
                            .font(EcilyDesign.Fonts.display(14))
                            .foregroundColor(.white.opacity(0.5))
                    }

                    // Per-round scores
                    VStack(spacing: 10) {
                        Text("YOUR SCORES")
                            .font(EcilyDesign.Fonts.display(11, weight: .black))
                            .tracking(2)
                            .foregroundColor(.white.opacity(0.35))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)

                        ForEach(Array(scoreHistory.enumerated()), id: \.offset) { i, s in
                            HStack {
                                Text("Round \(i + 1): \(scenarios[i].title)")
                                    .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.8))
                                Spacer()
                                Text("\(Int(s * 100))%")
                                    .font(EcilyDesign.Fonts.display(14, weight: .black))
                                    .foregroundColor(s >= 0.8 ? Color(hex: "#4ECDC4") : Color(hex: "#FF6B6B"))
                                Image(systemName: s >= 0.8 ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundColor(s >= 0.8 ? Color(hex: "#4ECDC4") : Color(hex: "#FF6B6B"))
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.05)))
                            .padding(.horizontal, 20)
                        }
                    }

                    // Real-money takeaway
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "banknote")
                            .font(EcilyDesign.Fonts.display(15, weight: .bold))
                            .foregroundColor(Color(hex: "#4ECDC4"))
                            .padding(.top, 2)
                        Text("Here's the real-money version: the exact percentages will shift with your life, but people who decide where every dollar goes before the month starts keep more of it. A budget you only keep in your head will lie to you.")
                            .font(EcilyDesign.Fonts.display(13))
                            .foregroundColor(.white.opacity(0.65))
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.white.opacity(0.04))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(hex: "#4ECDC4").opacity(0.18), lineWidth: 1))
                    )
                    .padding(.horizontal, 20)

                    // EC reward
                    if ecEarned > 0 {
                        VStack(spacing: 8) {
                            Text("+\(ecEarned) EC")
                                .font(EcilyDesign.Fonts.display(40, weight: .black))
                                .foregroundColor(EcilyDesign.Colors.gold)
                                .shadow(color: EcilyDesign.Colors.gold.opacity(0.4), radius: 12)
                            Text("Ecily Coins earned!")
                                .font(EcilyDesign.Fonts.display(14))
                                .foregroundColor(.white.opacity(0.5))
                        }
                        .padding(.vertical, 20)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "#FFE066").opacity(0.08))
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "#FFE066").opacity(0.2), lineWidth: 1))
                        )
                        .padding(.horizontal, 20)
                    }

                    // Done button
                    Button {
                        if ecEarned > 0 && !coinRewardGiven {
                            awardCoins(ecEarned)
                        }
                        dismiss()
                    } label: {
                        Text("Claim & Close")
                            .font(EcilyDesign.Fonts.display(16, weight: .black))
                            .foregroundColor(Color(hex: "#050508"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(allPassed ? Color(hex: "#FFE066") : Color(hex: "#4ECDC4"))
                            )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
    }

    // MARK: - Header

    private func headerBar(title: String) -> some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Color.white.opacity(0.1)))
            }
            .accessibilityLabel("Close game")
            Spacer()
            Text(title)
                .font(EcilyDesign.Fonts.display(17, weight: .black))
                .foregroundColor(.white)
            Spacer()
            // progress dots
            HStack(spacing: 5) {
                ForEach(0..<scenarios.count, id: \.self) { i in
                    Circle()
                        .fill(i < scoreHistory.count
                              ? (scoreHistory[i] >= 0.8 ? Color(hex: "#4ECDC4") : Color(hex: "#FF6B6B"))
                              : Color.white.opacity(0.15))
                        .frame(width: 8, height: 8)
                }
            }
            .frame(width: CGFloat(scenarios.count * 8 + (scenarios.count - 1) * 5), alignment: .trailing)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(Color(hex: "#0A0A12"))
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

        UINotificationFeedbackGenerator().notificationOccurred(lastScore >= 0.8 ? .success : .warning)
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
            (housing,   Color(hex: "#FF6B6B")),
            (food,      Color(hex: "#FFE66D")),
            (transport, Color(hex: "#4ECDC4")),
            (savings,   Color(hex: "#95E1D3")),
            (fun,       Color(hex: "#A78BFA"))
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

            // Center cutout
            var cutout = Path()
            cutout.addEllipse(in: CGRect(
                x: center.x - radius * 0.52,
                y: center.y - radius * 0.52,
                width: radius * 1.04,
                height: radius * 1.04
            ))
            ctx.fill(cutout, with: .color(Color(hex: "#050508")))
        }
    }
}
