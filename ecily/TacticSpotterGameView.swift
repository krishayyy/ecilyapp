// TacticSpotterGameView.swift
// ecily — Episode 6: The Impulse Trap.
// Read the message. Name the tactic. Go fast. S rank = manipulation-proof.

import SwiftUI

struct TacticSpotterGameView: View {
    let challenge: TacticSpotterChallenge
    let accentColor: Color
    let onComplete: (GameResult) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var phase: GamePhase = .intro
    @State private var roundIndex = 0
    @State private var correctCount = 0
    @State private var selectedIndex: Int? = nil
    @State private var showExplanation = false
    @State private var messageVisible = false
    @State private var optionsVisible = false
    @State private var roundAnswered = false
    @State private var answerStartTime = Date()
    @State private var totalTimeBonus = 0
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var cardSurface: Color   { isDark ? .white.opacity(0.07) : Color.white }
    private var cardBorder: Color    { isDark ? .white.opacity(0.12) : Color(hex: "#1A1A1A").opacity(0.08) }

    private enum GamePhase { case intro, playing, done }

    private var currentRound: TacticSpotterChallenge.Round? {
        guard roundIndex < challenge.rounds.count else { return nil }
        return challenge.rounds[roundIndex]
    }

    var body: some View {
        ZStack {
            switch phase {
            case .intro:  introView
            case .playing: playingView
            case .done:   EmptyView()
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.80).delay(0.1)) { appeared = true }
        }
    }

    // MARK: - Intro

    private var introView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "brain.head.profile")
                .font(EcilyDesign.Fonts.sans(60, weight: .semibold))
                .foregroundStyle(accentColor)
                .opacity(appeared ? 1 : 0)
                .scaleEffect(appeared ? 1 : 0.80)
                .animation(.spring(response: 0.45, dampingFraction: 0.78).delay(0.1), value: appeared)
                .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text("TACTIC SPOTTER")
                    .font(EcilyDesign.Fonts.sans(12, weight: .black))
                    .tracking(2.5)
                    .foregroundStyle(accentColor.opacity(0.75))

                Text("Name the manipulation.")
                    .font(EcilyDesign.Fonts.display(28, weight: .black))
                    .foregroundStyle(textPrimary)
                    .multilineTextAlignment(.center)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 10)
            .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.15), value: appeared)

            Text(challenge.intro)
                .font(EcilyDesign.Fonts.display(15, weight: .medium))
                .foregroundStyle(textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
                .opacity(appeared ? 1 : 0)
                .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.22), value: appeared)

            HStack(spacing: 20) {
                ForEach(0..<challenge.rounds.count, id: \.self) { i in
                    VStack(spacing: 4) {
                        Circle()
                            .fill(accentColor.opacity(0.25))
                            .frame(width: 36, height: 36)
                            .overlay(
                                Text("\(i + 1)")
                                    .font(EcilyDesign.Fonts.sans(14, weight: .black))
                                    .foregroundStyle(accentColor)
                            )
                        Text("ROUND \(i + 1)")
                            .font(EcilyDesign.Fonts.sans(9, weight: .black))
                            .tracking(1.5)
                            .foregroundStyle(textSecondary)
                    }
                }
            }
            .padding(.top, 8)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Rounds")
            .accessibilityValue("\(challenge.rounds.count) quick rounds")
            .opacity(appeared ? 1 : 0)
            .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.30), value: appeared)

            Spacer()

            Button { startPlaying() } label: {
                HStack(spacing: 8) {
                    Image(systemName: "bolt.fill")
                        .font(EcilyDesign.Fonts.sans(14, weight: .bold))
                    Text("START")
                        .font(EcilyDesign.Fonts.sans(16, weight: .black))
                        .tracking(2.5)
                }
                .foregroundColor(.black)
                .padding(.horizontal, 52)
                .padding(.vertical, 18)
                .background(
                    Capsule()
                        .fill(accentColor)
                        .shadow(color: accentColor.opacity(0.38), radius: 18, y: 6)
                )
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("Start")
            .accessibilityHint("\(challenge.rounds.count) rounds. Read the message, name the tactic. Answering fast earns bonus points.")
            .accessibilityInputLabels(["Start", "Start game"])
            .opacity(appeared ? 1 : 0)
            .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.38), value: appeared)
            .padding(.bottom, 60)
        }
        .padding(.horizontal, 28)
    }

    // MARK: - Playing

    @ViewBuilder
    private var playingView: some View {
        if let round = currentRound {
            VStack(spacing: 0) {
                roundHeader
                    .padding(.top, 20)
                    .padding(.horizontal, 24)
                Spacer()
                messageCard(round: round)
                    .padding(.horizontal, 24)
                Spacer()
                optionsSection(round: round)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 52)
            }
        }
    }

    private var roundHeader: some View {
        HStack {
            Text("ROUND \(roundIndex + 1) OF \(challenge.rounds.count)")
                .font(EcilyDesign.Fonts.sans(11, weight: .black))
                .tracking(2.2)
                .foregroundStyle(accentColor.opacity(0.75))
            Spacer()
            HStack(spacing: 3) {
                ForEach(0..<challenge.rounds.count, id: \.self) { i in
                    Circle()
                        .fill(i < roundIndex
                              ? (i < correctCount ? Color(hex: "#5EA88A") : Color(hex: "#C46E6E"))
                              : (i == roundIndex ? accentColor.opacity(0.50) : cardBorder))
                        .frame(width: 8, height: 8)
                        .animation(.spring(response: 0.28), value: roundIndex)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Score so far")
            .accessibilityValue("\(correctCount) of \(roundIndex) correct")
        }
    }

    private func messageCard(round: TacticSpotterChallenge.Round) -> some View {
        VStack(spacing: 12) {
            Text("The brand says:")
                .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                .foregroundStyle(textSecondary)

            Text(round.message)
                .font(EcilyDesign.Fonts.display(22, weight: .black))
                .foregroundStyle(textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            if showExplanation {
                Text(round.explanation)
                    .font(EcilyDesign.Fonts.display(13, weight: .medium))
                    .foregroundStyle(textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
                    .transition(.opacity.combined(with: .offset(y: 6)))
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(cardSurface)
                .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(cardBorder, lineWidth: 1))
                .shadow(color: accentColor.opacity(isDark ? 0.06 : 0.04), radius: 24, y: 8)
        )
        .accessibilityElement(children: .combine)
        .opacity(messageVisible ? 1 : 0)
        .offset(y: messageVisible ? 0 : 20)
        .animation(.spring(response: 0.42, dampingFraction: 0.80), value: messageVisible)
    }

    private func optionsSection(round: TacticSpotterChallenge.Round) -> some View {
        VStack(spacing: 10) {
            Text("WHAT IS THIS?")
                .font(EcilyDesign.Fonts.sans(10, weight: .black))
                .tracking(2.5)
                .foregroundStyle(textSecondary)
                .padding(.bottom, 4)

            ForEach(Array(round.options.enumerated()), id: \.offset) { idx, option in
                optionButton(label: option, idx: idx, correctIdx: round.correctIndex)
            }
        }
        .opacity(optionsVisible ? 1 : 0)
        .offset(y: optionsVisible ? 0 : 16)
        .animation(.spring(response: 0.45, dampingFraction: 0.80), value: optionsVisible)
    }

    private func optionButton(label: String, idx: Int, correctIdx: Int) -> some View {
        let isSelected = selectedIndex == idx
        let answered = roundAnswered
        let isCorrect = idx == correctIdx

        return Button { if !answered { selectAnswer(idx: idx, correctIdx: correctIdx) } } label: {
            HStack {
                Text(label)
                    .font(EcilyDesign.Fonts.display(14, weight: .black))
                    .tracking(0.5)
                    .foregroundStyle(isSelected ? .black : textPrimary)
                Spacer()
                if answered {
                    Image(systemName: isCorrect ? "checkmark.circle.fill" : (isSelected ? "xmark.circle.fill" : ""))
                        .font(EcilyDesign.Fonts.sans(16, weight: .bold))
                        .foregroundStyle(isCorrect ? Color(hex: "#5EA88A") : Color(hex: "#C46E6E"))
                        .opacity((isCorrect || isSelected) ? 1 : 0)
                } else {
                    Image(systemName: "arrow.right.circle")
                        .font(EcilyDesign.Fonts.sans(14, weight: .semibold))
                        .foregroundStyle(textSecondary.opacity(0.40))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(answered && isCorrect
                          ? Color(hex: "#5EA88A").opacity(isDark ? 0.15 : 0.10)
                          : (isSelected ? accentColor : cardSurface))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(answered && isCorrect
                                          ? Color(hex: "#5EA88A").opacity(0.50)
                                          : (isSelected ? Color.clear : cardBorder), lineWidth: 1.5)
                    )
            )
            .animation(.spring(response: 0.28, dampingFraction: 0.82), value: isSelected)
            .animation(.spring(response: 0.28, dampingFraction: 0.82), value: answered)
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(answered)
        // VoiceOver: the visible text is the label; the value carries the
        // verdict once the round locks so re-reading an option tells you
        // how it landed.
        .accessibilityValue(answered
                            ? (isCorrect ? "Correct answer" : (isSelected ? "Your pick — not it" : ""))
                            : "")
        .accessibilityHint(answered ? "" : "Locks in your answer")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: - Actions

    private func startPlaying() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        withAnimation(.easeInOut(duration: 0.30)) { phase = .playing }
        showRound()
    }

    private func showRound() {
        messageVisible = false
        optionsVisible = false
        roundAnswered = false
        selectedIndex = nil
        showExplanation = false

        withAnimation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.1)) {
            messageVisible = true
        }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.80).delay(0.25)) {
            optionsVisible = true
        }

        // VoiceOver: rounds advance on a timer, so announce the new message —
        // focus doesn't move on its own. Round 1 is skipped because the
        // freshly-presented screen is already read naturally.
        if roundIndex > 0, let round = currentRound {
            UIAccessibility.post(
                notification: .announcement,
                argument: "Round \(roundIndex + 1) of \(challenge.rounds.count). The brand says: \(round.message)"
            )
        }

        answerStartTime = Date()
    }

    private func selectAnswer(idx: Int, correctIdx: Int) {
        let elapsed = Date().timeIntervalSince(answerStartTime)
        let speedBonus = elapsed < 2.0 ? 3 : (elapsed < 4.0 ? 1 : 0)

        UIImpactFeedbackGenerator(style: idx == correctIdx ? .heavy : .medium).impactOccurred()

        withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
            selectedIndex = idx
            roundAnswered = true
        }

        if idx == correctIdx {
            correctCount += 1
            totalTimeBonus += speedBonus
        }

        withAnimation(.spring(response: 0.35, dampingFraction: 0.82).delay(0.35)) {
            showExplanation = true
        }

        // VoiceOver: result + explanation in one announcement, since the
        // explanation text appears mid-card after the answer locks in.
        if let round = currentRound {
            let outcome = idx == correctIdx
                ? "Correct. \(round.options[correctIdx])."
                : "Not quite. It was \(round.options[correctIdx])."
            UIAccessibility.post(notification: .announcement,
                                 argument: "\(outcome) \(round.explanation)")
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            advanceRound()
        }
    }

    private func advanceRound() {
        let nextIndex = roundIndex + 1

        if nextIndex >= challenge.rounds.count {
            finishGame()
        } else {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                roundIndex = nextIndex
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { showRound() }
        }
    }

    private func finishGame() {
        let baseScore = Int(Double(correctCount) / Double(challenge.rounds.count) * 80)
        let bonus = min(totalTimeBonus * 4, 20)
        let final = min(baseScore + bonus, 100)

        UIAccessibility.post(
            notification: .announcement,
            argument: "All rounds done. You spotted \(correctCount) of \(challenge.rounds.count) tactics."
        )

        withAnimation(.easeInOut(duration: 0.25)) { phase = .done }
        onComplete(GameResult(
            score: final,
            bestCombo: correctCount,
            totalCorrect: correctCount,
            totalItems: challenge.rounds.count
        ))
    }
}
