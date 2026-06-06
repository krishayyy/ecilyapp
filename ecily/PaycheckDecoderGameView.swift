// PaycheckDecoderGameView.swift
// ecily — Episode 4: Where Your Money Goes.
// Tap each deduction to reveal what it is and why it exists.
// Budget from NET. Only ever NET.

import SwiftUI

struct PaycheckDecoderGameView: View {
    let challenge: PaycheckDecoderChallenge
    let accentColor: Color
    let onComplete: (GameResult) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var revealedIDs: Set<UUID> = []
    @State private var selectedDeduction: PaycheckDecoderChallenge.Deduction? = nil
    @State private var showNetReveal = false
    @State private var appeared = false
    @State private var netPulse = false

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var cardSurface: Color   { isDark ? .white.opacity(0.07) : Color.white }
    private var cardBorder: Color    { isDark ? .white.opacity(0.12) : Color(hex: "#1A1A1A").opacity(0.08) }

    private var allRevealed: Bool { revealedIDs.count == challenge.deductions.count }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 0) {
                paycheckHeader
                    .padding(.top, 20)
                    .padding(.horizontal, 24)
                grossRow
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                deductionsSection
                    .padding(.top, 4)
                    .padding(.horizontal, 24)
                netSection
                    .padding(.top, 12)
                    .padding(.horizontal, 24)
                if allRevealed && !showNetReveal {
                    ruleCard
                        .padding(.top, 20)
                        .padding(.horizontal, 24)
                        .transition(.opacity.combined(with: .offset(y: 12)))
                }
                Color.clear.frame(height: 80)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.80).delay(0.1)) { appeared = true }
        }
    }

    // MARK: - Header

    private var paycheckHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("PAYCHECK DECODER")
                    .font(.system(size: 11, weight: .black))
                    .tracking(2.2)
                    .foregroundStyle(accentColor.opacity(0.75))
                Text(challenge.employer)
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(textPrimary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text("TAP EACH ROW")
                    .font(.system(size: 10, weight: .black))
                    .tracking(1.8)
                    .foregroundStyle(textSecondary)
                Text("to unlock")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(textSecondary)
            }
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 10)
        .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.1), value: appeared)
    }

    // MARK: - Gross

    private var grossRow: some View {
        HStack {
            Label("GROSS PAY", systemImage: "briefcase.fill")
                .font(.system(size: 13, weight: .black))
                .tracking(1.5)
                .foregroundStyle(textPrimary)
            Spacer()
            Text(format(challenge.grossPay))
                .font(.system(size: 24, weight: .black, design: .monospaced))
                .foregroundStyle(Color(hex: "#C9A96E"))
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "#C9A96E").opacity(isDark ? 0.10 : 0.07))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color(hex: "#C9A96E").opacity(0.25), lineWidth: 1))
        )
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 10)
        .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.18), value: appeared)
    }

    // MARK: - Deductions

    private var deductionsSection: some View {
        VStack(spacing: 0) {
            ForEach(Array(challenge.deductions.enumerated()), id: \.element.id) { idx, ded in
                deductionRow(ded, idx: idx)
                if idx < challenge.deductions.count - 1 {
                    Divider()
                        .background(cardBorder)
                        .padding(.leading, 52)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(cardSurface)
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(cardBorder, lineWidth: 1))
        )
    }

    private func deductionRow(_ ded: PaycheckDecoderChallenge.Deduction, idx: Int) -> some View {
        let isRevealed = revealedIDs.contains(ded.id)

        return Button { revealDeduction(ded) } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    // Color dot
                    Circle()
                        .fill(ded.color)
                        .frame(width: 10, height: 10)

                    VStack(alignment: .leading, spacing: 2) {
                        if isRevealed {
                            Text(ded.name)
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundStyle(textPrimary)
                                .transition(.opacity)
                        } else {
                            // Blurred placeholder
                            RoundedRectangle(cornerRadius: 4)
                                .fill(isDark ? Color.white.opacity(0.15) : Color(hex: "#1A1A1A").opacity(0.12))
                                .frame(width: 120, height: 14)
                                .transition(.opacity)
                        }
                    }

                    Spacer()

                    if isRevealed {
                        Text("−\(format(ded.amount))")
                            .font(.system(size: 16, weight: .black, design: .monospaced))
                            .foregroundStyle(ded.color)
                            .transition(.opacity.combined(with: .scale(scale: 0.94)))
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(textSecondary.opacity(0.50))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .animation(.spring(response: 0.35, dampingFraction: 0.80), value: isRevealed)

                // Explanation (revealed only)
                if isRevealed, let sel = selectedDeduction, sel.id == ded.id {
                    Text(ded.explanation)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(textSecondary)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)
                        .transition(.opacity.combined(with: .offset(y: -4)))
                }
            }
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(isRevealed)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 8)
        .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(Double(idx) * 0.07 + 0.25), value: appeared)
    }

    // MARK: - Net Pay

    private var netSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("YOUR NET PAY")
                    .font(.system(size: 11, weight: .black))
                    .tracking(2.0)
                    .foregroundStyle(allRevealed
                                     ? Color(hex: "#5EA88A").opacity(0.80)
                                     : textSecondary.opacity(0.50))
                if allRevealed {
                    Text("What actually hits your account")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(textSecondary)
                        .transition(.opacity)
                }
            }
            Spacer()
            if allRevealed {
                Text(format(challenge.netPay))
                    .font(.system(size: 28, weight: .black, design: .monospaced))
                    .foregroundStyle(Color(hex: "#5EA88A"))
                    .scaleEffect(netPulse ? 1.06 : 1.0)
                    .animation(.spring(response: 0.35, dampingFraction: 0.70), value: netPulse)
                    .transition(.opacity.combined(with: .scale(scale: 0.88)))
            } else {
                RoundedRectangle(cornerRadius: 6)
                    .fill(isDark ? Color.white.opacity(0.10) : Color(hex: "#1A1A1A").opacity(0.08))
                    .frame(width: 80, height: 28)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(allRevealed
                      ? Color(hex: "#5EA88A").opacity(isDark ? 0.10 : 0.07)
                      : cardSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(allRevealed
                                      ? Color(hex: "#5EA88A").opacity(0.30)
                                      : cardBorder, lineWidth: 1)
                )
        )
        .animation(.spring(response: 0.45, dampingFraction: 0.82), value: allRevealed)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.40), value: appeared)
    }

    // MARK: - The Rule Card

    private var ruleCard: some View {
        VStack(spacing: 14) {
            Text("THE RULE")
                .font(.system(size: 11, weight: .black))
                .tracking(2.5)
                .foregroundStyle(accentColor.opacity(0.75))

            Text("BUDGET FROM NET.\nONLY EVER NET.")
                .font(.system(size: 26, weight: .black, design: .rounded))
                .foregroundStyle(textPrimary)
                .multilineTextAlignment(.center)
                .tracking(-0.3)

            Text("Gross is a lie. Your rent, food, and savings all come from NET. Budgeting from gross is how people run out of money before the month ends.")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.horizontal, 8)

            Button { finishGame() } label: {
                Text("GOT IT")
                    .font(.system(size: 15, weight: .black))
                    .tracking(2.5)
                    .foregroundColor(.black)
                    .padding(.horizontal, 48)
                    .padding(.vertical, 16)
                    .background(
                        Capsule()
                            .fill(accentColor)
                            .shadow(color: accentColor.opacity(0.35), radius: 14, y: 5)
                    )
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.top, 4)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(cardSurface)
                .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(cardBorder, lineWidth: 1))
        )
    }

    // MARK: - Actions

    private func revealDeduction(_ ded: PaycheckDecoderChallenge.Deduction) {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
            revealedIDs.insert(ded.id)
            selectedDeduction = ded
        }

        // Hide explanation after 2.2s
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            withAnimation(.easeOut(duration: 0.25)) {
                if selectedDeduction?.id == ded.id { selectedDeduction = nil }
            }
        }

        if revealedIDs.count == challenge.deductions.count {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                netPulse = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { netPulse = false }
            }
        }
    }

    private func finishGame() {
        let score = 90 + min(revealedIDs.count * 2, 10)
        onComplete(GameResult(
            score: score,
            bestCombo: 0,
            totalCorrect: revealedIDs.count,
            totalItems: challenge.deductions.count
        ))
    }

    private func format(_ value: Double) -> String {
        String(format: "$%.0f", value)
    }
}
