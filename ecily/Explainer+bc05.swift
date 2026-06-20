//
//  Explainer+bc05.swift
//  ecily
//
//  Teach-through-animation for bc_05 (Banking Basics: checking vs savings).
//  Three staged scenes that SHOW the idea: checking is your spending wallet
//  while savings pays you; a high-yield account pays ~4% vs a big bank's 0.01%;
//  and $200 at 4% earns about $8 a year doing nothing. Same StagedExplainerView
//  patterns as the bc_01 flagship (diverging capsule bars, icon counts, chips).
//

import SwiftUI

enum Bc05Explainer {
    static let title = "Checking vs savings"

    static let captions: [String] = [
        "Checking is your spending wallet. Savings is the account that pays YOU while it sits.",
        "Big banks pay about 0.01%. A high-yield savings account pays around 4%, hundreds of times more.",
        "Put $200 in at 4% and it earns about $8 in a year, doing nothing at all."
    ]

    @ViewBuilder
    static func canvas(step: Int, accent: Color) -> some View {
        switch step {
        case 0:  AccountsScene(accent: accent)
        case 1:  RateGapScene(accent: accent)
        default: EarnScene(accent: accent)
        }
    }
}

// MARK: - Scene 0: two accounts side by side

// Checking spends out, savings sits and earns. Two cards make the roles obvious.
private struct AccountsScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var on = false

    var body: some View {
        HStack(spacing: 14) {
            card(
                title: "CHECKING",
                icon: "creditcard.fill",
                flowIcon: "arrow.up.right",
                flowLabel: "Money out",
                tint: Color(.secondaryLabel),
                delay: 0.15
            )
            card(
                title: "SAVINGS",
                icon: "banknote.fill",
                flowIcon: "arrow.down.left",
                flowLabel: "Earns 4%",
                tint: EcilyDesign.Colors.success,
                delay: 0.32
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { on = true } }
    }

    private func card(title: String, icon: String, flowIcon: String, flowLabel: String, tint: Color, delay: Double) -> some View {
        VStack(spacing: 12) {
            Text(title)
                .font(EcilyDesign.Fonts.display(11, weight: .black))
                .tracking(2)
                .foregroundColor(tint)

            Image(systemName: icon)
                .font(EcilyDesign.Fonts.sans(34, weight: .semibold))
                .foregroundColor(tint)
                .frame(width: 70, height: 70)
                .background(Circle().fill(tint.opacity(0.12)))

            HStack(spacing: 5) {
                Image(systemName: flowIcon)
                    .font(EcilyDesign.Fonts.sans(11, weight: .bold))
                Text(flowLabel)
                    .font(EcilyDesign.Fonts.display(12, weight: .bold))
            }
            .foregroundColor(tint)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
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

// MARK: - Scene 1: the rate gap, two diverging capsule bars

// 0.01% is a sliver, 4% is a long bar. The gap is the whole point.
private struct RateGapScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var grown = false

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            bar(label: "Big bank", amount: "0.01%", fraction: grown ? 0.05 : 0.02,
                color: EcilyDesign.Colors.error)
            bar(label: "High-yield savings", amount: "4%", fraction: grown ? 1.0 : 0.02,
                color: EcilyDesign.Colors.success)

            Text("Same money. Hundreds of times the payout.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .frame(maxWidth: .infinity, alignment: .center)
                .opacity(grown ? 1 : 0)
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).delay(0.3)) { grown = true }
        }
    }

    private func bar(label: String, amount: String, fraction: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .foregroundColor(Color(.secondaryLabel))
            GeometryReader { geo in
                let w = max(46, geo.size.width * fraction)
                let inside = w > 96   // a sliver bar shows its label outside so it never clips
                ZStack(alignment: .leading) {
                    Capsule().fill(color.opacity(0.12)).frame(height: 34)
                    Capsule().fill(color).frame(width: w, height: 34)
                    Text(amount)
                        .font(EcilyDesign.Fonts.display(15, weight: .black))
                        .foregroundColor(inside ? .white : color)
                        .padding(.leading, inside ? 14 : w + 10)
                }
            }
            .frame(height: 34)
        }
    }
}

// MARK: - Scene 2: $200 at 4% earns about $8 in a year

// A clean number reveal: the deposit sits, the interest counts up, doing nothing.
private struct EarnScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var on = false

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 4) {
                Text("YOU PUT IN")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .tracking(2)
                    .foregroundColor(Color(.tertiaryLabel))
                Text("$200")
                    .font(EcilyDesign.Fonts.display(40, weight: .black))
                    .foregroundColor(Color(.label))
            }

            Image(systemName: "arrow.down")
                .font(EcilyDesign.Fonts.sans(16, weight: .bold))
                .foregroundColor(accent.opacity(0.4))
                .opacity(on ? 1 : 0)

            VStack(spacing: 4) {
                Text("AT 4%, ONE YEAR LATER")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .tracking(2)
                    .foregroundColor(EcilyDesign.Colors.success)
                HStack(spacing: 6) {
                    Image(systemName: "plus.circle.fill")
                        .font(EcilyDesign.Fonts.sans(22, weight: .bold))
                    Text("$8")
                        .font(EcilyDesign.Fonts.display(40, weight: .black))
                }
                .foregroundColor(EcilyDesign.Colors.success)
                .scaleEffect(on ? 1 : 0.6)
                .opacity(on ? 1 : 0)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(EcilyDesign.Colors.success.opacity(colorScheme == .dark ? 0.12 : 0.08))
            )

            Text("Free money for doing nothing.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .opacity(on ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.7).delay(0.35)) { on = true }
        }
    }
}
