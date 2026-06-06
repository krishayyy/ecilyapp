// HabitCalculatorGameView.swift
// ecily — Episode 5: The Latte Effect.
// Drag the slider. Watch the numbers explode. Then guess which habit costs most.

import SwiftUI

struct HabitCalculatorGameView: View {
    let challenge: HabitCalculatorChallenge
    let accentColor: Color
    let onComplete: (GameResult) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var dailySpend: Double
    @State private var showQuiz = false
    @State private var selectedOption: HabitCalculatorChallenge.QuizOption? = nil
    @State private var quizAnswered = false
    @State private var appeared = false
    @State private var numbersPulsed = false

    init(challenge: HabitCalculatorChallenge, accentColor: Color, onComplete: @escaping (GameResult) -> Void) {
        self.challenge = challenge
        self.accentColor = accentColor
        self.onComplete = onComplete
        self._dailySpend = State(initialValue: challenge.defaultDailySpend)
    }

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var cardSurface: Color   { isDark ? .white.opacity(0.07) : Color.white }
    private var cardBorder: Color    { isDark ? .white.opacity(0.12) : Color(hex: "#1A1A1A").opacity(0.08) }

    private var monthly: Double  { dailySpend * 30 }
    private var yearly: Double   { dailySpend * 365 }
    private var tenYear: Double  { dailySpend * 365 * 10 }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.top, 20)
                .padding(.horizontal, 24)
            habitSlider
                .padding(.top, 28)
                .padding(.horizontal, 24)
            countersGrid
                .padding(.top, 24)
                .padding(.horizontal, 24)
            Spacer()
            if showQuiz {
                quizSection
                    .transition(.opacity.combined(with: .offset(y: 20)))
                    .padding(.horizontal, 24)
                    .padding(.bottom, 52)
            } else {
                seeQuizButton
                    .padding(.bottom, 52)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.80).delay(0.1)) { appeared = true }
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 6) {
            Text("THE LATTE EFFECT")
                .font(.system(size: 11, weight: .black))
                .tracking(2.2)
                .foregroundStyle(accentColor.opacity(0.75))
            HStack(spacing: 8) {
                Image(systemName: challenge.habitIcon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(accentColor)
                Text(challenge.habitLabel)
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundStyle(textPrimary)
            }
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 10)
        .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.1), value: appeared)
    }

    // MARK: - Slider

    private var habitSlider: some View {
        VStack(spacing: 16) {
            HStack {
                Text("DAILY SPEND")
                    .font(.system(size: 11, weight: .black))
                    .tracking(2.0)
                    .foregroundStyle(textSecondary)
                Spacer()
                Text(String(format: "$%.0f/day", dailySpend))
                    .font(.system(size: 22, weight: .black, design: .monospaced))
                    .foregroundStyle(accentColor)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.25, dampingFraction: 0.80), value: dailySpend)
            }

            Slider(
                value: $dailySpend,
                in: 1...challenge.maxDailySpend,
                step: 1
            )
            .tint(accentColor)
            .onChange(of: dailySpend) { _ in
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }

            HStack {
                Text("$1")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(textSecondary)
                Spacer()
                Text("$\(Int(challenge.maxDailySpend))")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(textSecondary)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(cardSurface)
                .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(cardBorder, lineWidth: 1))
        )
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 10)
        .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.18), value: appeared)
    }

    // MARK: - Counters

    private var countersGrid: some View {
        HStack(spacing: 12) {
            counterCard(label: "MONTHLY", value: monthly, color: Color(hex: "#7B8FD4"), delay: 0.22)
            counterCard(label: "YEARLY",  value: yearly,  color: Color(hex: "#C9A96E"), delay: 0.29)
            counterCard(label: "10 YEARS", value: tenYear, color: Color(hex: "#C46E6E"), delay: 0.36)
        }
    }

    private func counterCard(label: String, value: Double, color: Color, delay: Double) -> some View {
        VStack(spacing: 6) {
            Text(label)
                .font(.system(size: 9, weight: .black))
                .tracking(1.8)
                .foregroundStyle(color.opacity(0.70))
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text(formatCurrency(value))
                .font(.system(size: value >= 10000 ? 16 : 19, weight: .black, design: .monospaced))
                .foregroundStyle(color)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.35, dampingFraction: 0.82), value: value)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(color.opacity(isDark ? 0.10 : 0.07))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(color.opacity(0.22), lineWidth: 1))
        )
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 10)
        .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(delay), value: appeared)
    }

    // MARK: - Quiz

    private var seeQuizButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) { showQuiz = true }
        } label: {
            Text("TEST YOUR KNOWLEDGE")
                .font(.system(size: 15, weight: .black))
                .tracking(2.0)
                .foregroundColor(.black)
                .padding(.horizontal, 40)
                .padding(.vertical, 16)
                .background(
                    Capsule()
                        .fill(accentColor)
                        .shadow(color: accentColor.opacity(0.35), radius: 14, y: 5)
                )
        }
        .buttonStyle(PressableButtonStyle())
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.40), value: appeared)
    }

    private var quizSection: some View {
        VStack(spacing: 16) {
            Text("Which habit costs the MOST per year?")
                .font(.system(size: 16, weight: .black, design: .rounded))
                .foregroundStyle(textPrimary)
                .multilineTextAlignment(.center)

            VStack(spacing: 10) {
                ForEach(challenge.quizOptions) { option in
                    quizOptionRow(option)
                }
            }
        }
    }

    private func quizOptionRow(_ option: HabitCalculatorChallenge.QuizOption) -> some View {
        let isSelected = selectedOption?.id == option.id
        let answered = quizAnswered
        let isCorrect = option.isCorrect

        return Button { if !answered { answerQuiz(option) } } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(option.label)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(isSelected ? .black : textPrimary)
                    Text(option.sublabel)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(isSelected ? .black.opacity(0.65) : textSecondary)
                }
                Spacer()
                Text(formatCurrency(option.annualCost))
                    .font(.system(size: 15, weight: .black, design: .monospaced))
                    .foregroundStyle(isSelected
                                     ? .black
                                     : (answered && isCorrect
                                        ? Color(hex: "#5EA88A")
                                        : accentColor))

                if answered {
                    Image(systemName: isCorrect ? "checkmark.circle.fill" : (isSelected ? "xmark.circle.fill" : ""))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(isCorrect ? Color(hex: "#5EA88A") : Color(hex: "#C46E6E"))
                        .opacity((isCorrect || isSelected) ? 1 : 0)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? accentColor : cardSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(answered && isCorrect
                                          ? Color(hex: "#5EA88A")
                                          : (isSelected ? Color.clear : cardBorder), lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(answered)
        .animation(.spring(response: 0.30, dampingFraction: 0.82), value: isSelected)
    }

    // MARK: - Actions

    private func answerQuiz(_ option: HabitCalculatorChallenge.QuizOption) {
        UIImpactFeedbackGenerator(style: option.isCorrect ? .heavy : .medium).impactOccurred()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            selectedOption = option
            quizAnswered = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            let score = option.isCorrect ? 95 : 60
            onComplete(GameResult(score: score, bestCombo: 0, totalCorrect: option.isCorrect ? 1 : 0, totalItems: 1))
        }
    }

    private func formatCurrency(_ value: Double) -> String {
        if value >= 10000 {
            return String(format: "$%.0fK", value / 1000)
        }
        if value >= 1000 {
            return String(format: "$%.0f", value)
        }
        return String(format: "$%.0f", value)
    }
}
