// MoneyRaceGameView.swift
// ecily — Episode 2: Why Money Grows.
// Watch $500 race across 10 years. Pick the winner.

import SwiftUI

struct MoneyRaceGameView: View {
    let challenge: MoneyRaceChallenge
    let accentColor: Color
    let onComplete: (GameResult) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var currentYear = 0
    @State private var isRacing = false
    @State private var raceFinished = false
    @State private var showQuiz = false
    @State private var selectedAccount: MoneyRaceChallenge.Account? = nil
    @State private var quizAnswered = false
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var cardSurface: Color   { isDark ? .white.opacity(0.07) : Color.white }
    private var cardBorder: Color    { isDark ? .white.opacity(0.12) : Color(hex: "#1A1A1A").opacity(0.08) }

    private var maxBalance: Double {
        challenge.accounts.map { $0.balance(startAmount: challenge.startAmount, after: challenge.totalYears) }.max() ?? 1
    }

    var body: some View {
        VStack(spacing: 0) {
            raceHeader
                .padding(.top, 20)
            yearCounter
                .padding(.top, 24)
            raceTrack
                .padding(.top, 28)
            Spacer()
            if showQuiz {
                quizSection
                    .transition(.opacity.combined(with: .offset(y: 20)))
            } else if !raceFinished {
                startButton
                    .padding(.bottom, 52)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.80).delay(0.1)) { appeared = true }
        }
    }

    // MARK: - Header

    private var raceHeader: some View {
        VStack(spacing: 6) {
            Text("THE MONEY RACE")
                .font(.system(size: 11, weight: .black, design: .rounded))
                .tracking(2.5)
                .foregroundStyle(accentColor.opacity(0.75))
            Text("Where does $\(Int(challenge.startAmount)) go in \(challenge.totalYears) years?")
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundStyle(textPrimary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 24)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 10)
        .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.1), value: appeared)
    }

    private var yearCounter: some View {
        HStack(spacing: 4) {
            Text("YEAR")
                .font(.system(size: 13, weight: .black))
                .tracking(2)
                .foregroundStyle(textSecondary)
            Text("\(currentYear)")
                .font(.system(size: 48, weight: .black, design: .monospaced))
                .foregroundStyle(textPrimary)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.35, dampingFraction: 0.80), value: currentYear)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Year")
        .accessibilityValue("\(currentYear) of \(challenge.totalYears)")
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.15), value: appeared)
    }

    // MARK: - Race Track

    private var raceTrack: some View {
        VStack(spacing: 12) {
            ForEach(Array(challenge.accounts.enumerated()), id: \.element.id) { idx, account in
                accountRow(account: account, idx: idx)
            }
        }
        .padding(.horizontal, 24)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.2), value: appeared)
    }

    private func accountRow(account: MoneyRaceChallenge.Account, idx: Int) -> some View {
        let balance = account.balance(startAmount: challenge.startAmount, after: currentYear)
        let barFraction = balance / maxBalance

        return VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(account.name)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(textPrimary)
                    Text(account.sublabel)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(textSecondary)
                }
                Spacer()
                Text(formatCurrency(balance))
                    .font(.system(size: 18, weight: .black, design: .monospaced))
                    .foregroundStyle(account.color)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.45, dampingFraction: 0.85), value: currentYear)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(isDark ? Color.white.opacity(0.08) : Color(hex: "#1A1A1A").opacity(0.07))
                        .frame(height: 10)
                    Capsule()
                        .fill(account.color)
                        .frame(width: geo.size.width * barFraction, height: 10)
                        .animation(.spring(response: 0.55, dampingFraction: 0.85), value: currentYear)
                }
            }
            .frame(height: 10)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(cardSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(raceFinished && account.isCorrect
                                      ? account.color.opacity(0.45)
                                      : cardBorder, lineWidth: 1)
                )
        )
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 10)
        .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(Double(idx) * 0.07 + 0.22), value: appeared)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(account.name), \(account.sublabel)")
        .accessibilityValue(raceFinished
                            ? "\(formatCurrency(balance)) after \(challenge.totalYears) years"
                            : "\(formatCurrency(balance)) at year \(currentYear)")
    }

    // MARK: - Start / Quiz

    private var startButton: some View {
        Button { startRace() } label: {
            HStack(spacing: 8) {
                Image(systemName: "play.fill")
                    .font(.system(size: 15, weight: .bold))
                Text("RACE")
                    .font(.system(size: 16, weight: .black))
                    .tracking(2.5)
            }
            .foregroundColor(.black)
            .padding(.horizontal, 52)
            .padding(.vertical, 18)
            .background(
                Capsule()
                    .fill(accentColor)
                    .shadow(color: accentColor.opacity(0.35), radius: 16, y: 5)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Start the race")
        .accessibilityHint("Watch $\(Int(challenge.startAmount)) grow in each account over \(challenge.totalYears) years. Final balances are read out at the finish line.")
        .accessibilityInputLabels(["Race", "Start the race"])
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.35), value: appeared)
        .padding(.bottom, 52)
    }

    @ViewBuilder
    private var quizSection: some View {
        VStack(spacing: 16) {
            Text(challenge.quizPrompt)
                .font(.system(size: 16, weight: .black, design: .rounded))
                .foregroundStyle(textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            HStack(spacing: 12) {
                ForEach(challenge.accounts) { account in
                    quizCard(account: account)
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 20)
    }

    private func quizCard(account: MoneyRaceChallenge.Account) -> some View {
        let isSelected = selectedAccount?.id == account.id
        let answered = quizAnswered

        return Button {
            if !answered { answerQuiz(account) }
        } label: {
            VStack(spacing: 6) {
                Text(account.name)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(isSelected ? .black : textPrimary)
                    .lineLimit(2)
                if answered {
                    Image(systemName: account.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(account.isCorrect
                                         ? Color(hex: "#5EA88A")
                                         : (isSelected ? Color.white.opacity(0.60) : textSecondary.opacity(0.40)))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .padding(.horizontal, 8)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? account.color : cardSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(answered && account.isCorrect
                                          ? account.color
                                          : (isSelected ? Color.clear : cardBorder), lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(answered)
        .accessibilityValue(answered
                            ? (account.isCorrect ? "Winner" : "Not the winner")
                            : "")
        .accessibilityHint(answered ? "" : "Picks this account as your answer")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: - Actions

    private func startRace() {
        isRacing = true
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        for year in 1...challenge.totalYears {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(year) * 0.42) {
                withAnimation { currentYear = year }
                if year <= 3 { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
            }
        }

        let totalDelay = Double(challenge.totalYears) * 0.42 + 0.5
        DispatchQueue.main.asyncAfter(deadline: .now() + totalDelay) {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            raceFinished = true
            withAnimation(.spring(response: 0.45, dampingFraction: 0.80)) {
                showQuiz = true
            }
            announceRaceResults()
        }
    }

    // VoiceOver: read out every final balance once the race ends, so the quiz
    // is answerable without ever seeing the bars move.
    private func announceRaceResults() {
        let results = challenge.accounts
            .map { "\($0.name): \(formatCurrency($0.balance(startAmount: challenge.startAmount, after: challenge.totalYears)))" }
            .joined(separator: ". ")
        UIAccessibility.post(
            notification: .announcement,
            argument: "Race finished after \(challenge.totalYears) years. \(results). \(challenge.quizPrompt)"
        )
    }

    private func answerQuiz(_ account: MoneyRaceChallenge.Account) {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        selectedAccount = account
        quizAnswered = true

        let correctName = challenge.accounts.first(where: { $0.isCorrect })?.name ?? ""
        UIAccessibility.post(
            notification: .announcement,
            argument: account.isCorrect
                ? "Correct. \(account.name) wins the race."
                : "Not quite. The winner was \(correctName)."
        )

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            let score = account.isCorrect ? 95 : 55
            onComplete(GameResult(score: score, bestCombo: 0, totalCorrect: account.isCorrect ? 1 : 0, totalItems: 1))
        }
    }

    private func formatCurrency(_ value: Double) -> String {
        if value >= 1000 {
            return String(format: "$%.0f", value)
        }
        return String(format: "$%.2f", value)
    }
}
