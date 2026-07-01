//
//  Explainer+bc11.swift
//  ecily
//
//  Teach-through-animation for bc_11 (Venmo, Cash App, and the scams that live
//  there). Three staged scenes that SHOW the idea: a credit card can claw money
//  back while a P2P Send has no undo; a fake 'payment pending' screenshot is free
//  to fake so only a real balance counts; and the universal tell is anyone
//  rushing you to send RIGHT NOW. Reuses the bc_01 flagship patterns and style
//  (two-option cards, icon chips, a hero reveal). Self-contained.
//

import SwiftUI

enum Bc11Explainer {
    static let title = "Instant money has no undo"

    static let captions: [String] = [
        "A credit card can claw money back. A P2P Send like Venmo or Cash App is instant and gone.",
        "A 'payment pending, ship it and it'll clear' screenshot is free to fake. Only a real balance counts.",
        "Every scam is a trick to make you press Send first. Anyone rushing you to send RIGHT NOW is running a script."
    ]

    @ViewBuilder
    static func canvas(step: Int, accent: Color) -> some View {
        switch step {
        case 0:  UndoVsSendScene(accent: accent)
        case 1:  FakePendingScene(accent: accent)
        default: RightNowTellScene(accent: accent)
        }
    }
}

// MARK: - Scene 0: credit card (undo) vs P2P Send (no undo)

// Two cards side by side. The credit card carries a green 'Undo / chargeback'
// badge, the P2P Send carries a red 'No undo' badge. The key difference reads at
// a glance, in the bc_05 AccountsScene card style.
private struct UndoVsSendScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var on = false

    var body: some View {
        HStack(spacing: 14) {
            card(
                title: "CREDIT CARD",
                icon: "creditcard.fill",
                badgeIcon: "arrow.uturn.backward",
                badgeLabel: "Undo / chargeback",
                tint: EcilyDesign.Colors.success,
                delay: 0.15
            )
            card(
                title: "P2P SEND",
                icon: "paperplane.fill",
                badgeIcon: "xmark",
                badgeLabel: "No undo",
                tint: EcilyDesign.Colors.error,
                delay: 0.32
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { on = true } }
    }

    private func card(title: String, icon: String, badgeIcon: String, badgeLabel: String, tint: Color, delay: Double) -> some View {
        VStack(spacing: 12) {
            Text(title)
                .font(EcilyDesign.Fonts.display(11, weight: .black))
                .tracking(1.5)
                .foregroundColor(tint)

            Image(systemName: icon)
                .font(EcilyDesign.Fonts.sans(32, weight: .semibold))
                .foregroundColor(tint)
                .frame(width: 70, height: 70)
                .background(Circle().fill(tint.opacity(0.12)))

            HStack(spacing: 5) {
                Image(systemName: badgeIcon)
                    .font(EcilyDesign.Fonts.sans(11, weight: .bold))
                Text(badgeLabel)
                    .font(EcilyDesign.Fonts.display(12, weight: .bold))
                    .multilineTextAlignment(.center)
            }
            .foregroundColor(tint)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 6)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(tint.opacity(colorScheme == .dark ? 0.10 : 0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(tint.opacity(0.18), lineWidth: 1)
        )
        .scaleEffect(on ? 1 : 0.85)
        .opacity(on ? 1 : 0)
        .animation(.spring(response: 0.5, dampingFraction: 0.78).delay(delay), value: on)
    }
}

// MARK: - Scene 1: the fake 'payment pending' screenshot

// A chat bubble shows a 'Payment pending, ship it and it'll clear' message, then
// a red 'Free to fake' flag stamps over it. Below, the rule: only money already
// in your real balance counts.
private struct FakePendingScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var flagged = false

    var body: some View {
        VStack(spacing: 18) {
            ZStack(alignment: .topTrailing) {
                // The faked screenshot bubble.
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "clock.fill")
                            .font(EcilyDesign.Fonts.sans(12, weight: .bold))
                        Text("Payment pending")
                            .font(EcilyDesign.Fonts.display(13, weight: .black))
                    }
                    .foregroundColor(EcilyDesign.Colors.warning)
                    Text("Ship it and it'll clear")
                        .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                        .foregroundColor(Color(.secondaryLabel))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.tertiarySystemBackground))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(.separator).opacity(0.5), lineWidth: 1)
                )

                // The flag that lands on it.
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(EcilyDesign.Fonts.sans(10, weight: .bold))
                    Text("Free to fake")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(Capsule().fill(EcilyDesign.Colors.error))
                .rotationEffect(.degrees(-8))
                .offset(x: 14, y: -12)
                .scaleEffect(flagged ? 1 : 0.4)
                .opacity(flagged ? 1 : 0)
            }

            HStack(spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                    .font(EcilyDesign.Fonts.sans(15, weight: .bold))
                    .foregroundColor(EcilyDesign.Colors.success)
                Text("Only a real balance counts")
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundColor(Color(.label))
            }
            .opacity(flagged ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.65).delay(0.5)) { flagged = true }
        }
    }
}

// MARK: - Scene 2: the universal tell, pressure to send RIGHT NOW

// A 'send right now' urgency banner pulses at the top, flagged as a script, with
// the takeaway underneath: slow down. The gold accent caps the one line that
// sticks.
private struct RightNowTellScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var on = false

    var body: some View {
        VStack(spacing: 16) {
            // The pressure message, the thing every scam has in common.
            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.bubble.fill")
                    .font(EcilyDesign.Fonts.sans(20, weight: .bold))
                    .foregroundColor(EcilyDesign.Colors.error)
                Text("Send it RIGHT NOW")
                    .font(EcilyDesign.Fonts.display(18, weight: .black))
                    .foregroundColor(EcilyDesign.Colors.error)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(EcilyDesign.Colors.error.opacity(colorScheme == .dark ? 0.14 : 0.08))
            )
            .scaleEffect(on ? 1.04 : 0.92)
            .opacity(on ? 1 : 0)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.8).repeatForever(autoreverses: true).delay(0.3), value: on)

            HStack(spacing: 6) {
                Image(systemName: "theatermasks.fill")
                    .font(EcilyDesign.Fonts.sans(12, weight: .bold))
                Text("That pressure is the script")
                    .font(EcilyDesign.Fonts.display(13, weight: .bold))
            }
            .foregroundColor(Color(.tertiaryLabel))
            .opacity(on ? 1 : 0)

            Text("Slow down")
                .font(EcilyDesign.Fonts.display(28, weight: .black))
                .foregroundColor(accent)
                .padding(.top, 4)
                .scaleEffect(on ? 1 : 0.9)
                .opacity(on ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.5), value: on)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { withAnimation(.easeOut(duration: 0.6)) { on = true } }
    }
}
