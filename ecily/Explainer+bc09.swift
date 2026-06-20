//
//  Explainer+bc09.swift
//  ecily
//
//  Teach-through-animation for bc_09 (Choose Your Bank: not all banks are equal).
//  Three staged scenes that SHOW the idea: the same $200 at two banks a year
//  later, one quietly fee'd down to $56 while the other grows to $208; the fee
//  math, $12 a month times 12 is $144 a year eaten; and the one move, ask what
//  ALL the fees are before opening. Same StagedExplainerView patterns as the
//  bc_01 flagship and bc_05 (diverging capsule bars, clean number reveals).
//

import SwiftUI

enum Bc09Explainer {
    static let title = "Not all banks are equal"

    static let captions: [String] = [
        "Same $200, two banks, one year later. Bank A fee'd it down to $56. Bank B grew it to $208.",
        "The trap is small: $12 a month in fees times 12 is $144 a year, more than half your money gone.",
        "Before you open any account, ask one question: 'what are ALL the fees?'"
    ]

    @ViewBuilder
    static func canvas(step: Int, accent: Color) -> some View {
        switch step {
        case 0:  TwoBanksScene(accent: accent)
        case 1:  FeeMathScene(accent: accent)
        default: AskScene(accent: accent)
        }
    }
}

// MARK: - Scene 0: same $200, two banks, two endings

// Two diverging value bars from the same start. Bank A shrinks red, Bank B grows
// green. The split is the whole point: same money, opposite stories.
private struct TwoBanksScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var split = false

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("BOTH START AT $200")
                .font(EcilyDesign.Fonts.display(10, weight: .black))
                .tracking(2)
                .foregroundColor(Color(.tertiaryLabel))
                .frame(maxWidth: .infinity, alignment: .center)

            bar(label: "Bank A, fees", icon: "arrow.down.right",
                amount: "$56", fraction: split ? 0.27 : 1.0,
                color: EcilyDesign.Colors.error)
            bar(label: "Bank B, no fees", icon: "arrow.up.right",
                amount: "$208", fraction: split ? 1.0 : 1.0,
                color: EcilyDesign.Colors.success)

            Text("Same money. Opposite endings.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .frame(maxWidth: .infinity, alignment: .center)
                .opacity(split ? 1 : 0)
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).delay(0.3)) { split = true }
        }
    }

    private func bar(label: String, icon: String, amount: String, fraction: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(EcilyDesign.Fonts.sans(11, weight: .bold))
                    .foregroundColor(color)
                Text(label)
                    .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    .foregroundColor(Color(.secondaryLabel))
            }
            GeometryReader { geo in
                let w = max(46, geo.size.width * fraction)
                ZStack(alignment: .leading) {
                    Capsule().fill(color.opacity(0.12)).frame(height: 34)
                    Capsule().fill(color).frame(width: w, height: 34)
                        .overlay(
                            Text(amount)
                                .font(EcilyDesign.Fonts.display(15, weight: .black))
                                .foregroundColor(.white)
                                .padding(.leading, 14),
                            alignment: .leading
                        )
                }
            }
            .frame(height: 34)
        }
    }
}

// MARK: - Scene 1: the fee math, $12 a month is $144 a year

// Twelve small fee marks add up to one big number. The drip looks harmless until
// you total it: $144 a year out of a $200 start.
private struct FeeMathScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var on = false

    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 4) {
                Text("$12 A MONTH IN FEES")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .tracking(2)
                    .foregroundColor(EcilyDesign.Colors.error)
                // Twelve months of quiet $12 charges, one per drip.
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(28), spacing: 8), count: 6), spacing: 8) {
                    ForEach(0..<12, id: \.self) { i in
                        Image(systemName: "minus.circle.fill")
                            .font(EcilyDesign.Fonts.sans(20, weight: .bold))
                            .foregroundColor(EcilyDesign.Colors.error)
                            .opacity(on ? 1 : 0)
                            .scaleEffect(on ? 1 : 0.5)
                            .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(0.2 + Double(i) * 0.06), value: on)
                    }
                }
                .frame(width: 208)
            }

            Image(systemName: "equal")
                .font(EcilyDesign.Fonts.sans(15, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .opacity(on ? 1 : 0)

            VStack(spacing: 4) {
                Text("EATEN IN ONE YEAR")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .tracking(2)
                    .foregroundColor(EcilyDesign.Colors.error)
                Text("-$144")
                    .font(EcilyDesign.Fonts.display(40, weight: .black))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .scaleEffect(on ? 1 : 0.6)
                    .opacity(on ? 1 : 0)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(EcilyDesign.Colors.error.opacity(colorScheme == .dark ? 0.12 : 0.08))
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.75).delay(1.0)) { on = true }
        }
    }
}

// MARK: - Scene 2: the move, ask what ALL the fees are

// A clean takeaway card. One question, asked before you open, is the whole skill.
private struct AskScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var on = false

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "hand.raised.fill")
                .font(EcilyDesign.Fonts.sans(34, weight: .semibold))
                .foregroundColor(EcilyDesign.Colors.gold)
                .frame(width: 76, height: 76)
                .background(Circle().fill(EcilyDesign.Colors.gold.opacity(0.14)))
                .scaleEffect(on ? 1 : 0.7)
                .opacity(on ? 1 : 0)

            VStack(spacing: 6) {
                Text("ASK BEFORE YOU OPEN")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .tracking(2)
                    .foregroundColor(Color(.tertiaryLabel))
                Text("'What are ALL the fees?'")
                    .font(EcilyDesign.Fonts.display(20, weight: .bold))
                    .foregroundColor(Color(.label))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(EcilyDesign.Colors.gold.opacity(colorScheme == .dark ? 0.12 : 0.07))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(EcilyDesign.Colors.gold.opacity(0.22), lineWidth: 1)
            )
            .scaleEffect(on ? 1 : 0.9)
            .opacity(on ? 1 : 0)

            Text("A no-fee account keeps every dollar yours.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .multilineTextAlignment(.center)
                .opacity(on ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.72).delay(0.3)) { on = true }
        }
    }
}
