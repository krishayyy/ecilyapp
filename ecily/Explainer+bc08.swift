//
//  Explainer+bc08.swift
//  ecily
//
//  Teach-through-animation for bc_08 (Budget Challenge, zero-based budgeting).
//  Mirrors the bc_01 flagship and bc_03's money-splitting allocation bar: a single
//  income amount drains into labeled category buckets until 'Left: $0', two variable
//  categories flex month to month, and a category coming in under sends the surplus
//  to savings on purpose. Three scenes, three captions, EcilyDesign colors only.
//

import SwiftUI

enum Bc08Explainer {
    static let title = "Give every dollar a job"

    static let captions: [String] = [
        "Start with $500. Hand it out until 'Left' hits $0. Every dollar has a job.",
        "Food and gas swing month to month, so give them room: maybe $80, maybe $110.",
        "Gas came in $25 under. Send that $25 straight to savings on purpose."
    ]

    @ViewBuilder
    static func canvas(step: Int, accent: Color) -> some View {
        switch step {
        case 0: AssignScene(accent: accent)
        case 1: VariableScene(accent: accent)
        default: SurplusScene(accent: accent)
        }
    }
}

// Scene 0: $500 of income drains into four labeled buckets until 'Left' is $0.
private struct AssignScene: View {
    let accent: Color
    @State private var on = false

    private let cats: [(label: String, icon: String, amount: String, fraction: CGFloat, color: Color)] = [
        ("Rent", "house.fill", "$250", 1.0, EcilyDesign.Colors.success),
        ("Food", "fork.knife", "$120", 0.48, EcilyDesign.Colors.warning),
        ("Gas", "fuelpump.fill", "$80", 0.32, EcilyDesign.Colors.error),
        ("Save", "banknote.fill", "$50", 0.20, EcilyDesign.Colors.gold)
    ]

    var body: some View {
        VStack(spacing: 14) {
            // Income at the top, dimming as it gets handed out.
            HStack(spacing: 6) {
                Text("Income")
                    .font(EcilyDesign.Fonts.display(12, weight: .bold))
                    .foregroundColor(Color(.tertiaryLabel))
                Text("$500")
                    .font(EcilyDesign.Fonts.display(20, weight: .black))
                    .foregroundColor(Color(.label))
                    .opacity(on ? 0.45 : 1)
            }

            // The category buckets fill in one by one.
            VStack(spacing: 7) {
                ForEach(Array(cats.enumerated()), id: \.offset) { idx, cat in
                    bar(cat: cat, index: idx)
                }
            }

            // The zero-based payoff: Left lands on $0.
            HStack(spacing: 7) {
                Image(systemName: on ? "checkmark.circle.fill" : "circle")
                    .font(EcilyDesign.Fonts.sans(14, weight: .bold))
                    .foregroundColor(on ? EcilyDesign.Colors.success : Color(.tertiaryLabel))
                Text("Left: ")
                    .font(EcilyDesign.Fonts.display(13, weight: .bold))
                    .foregroundColor(Color(.secondaryLabel))
                Text(on ? "$0" : "$500")
                    .font(EcilyDesign.Fonts.display(16, weight: .black))
                    .foregroundColor(on ? EcilyDesign.Colors.success : Color(.label))
            }
            .padding(.top, 2)
        }
        .padding(.horizontal, 10)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).delay(0.3)) { on = true }
        }
    }

    private func bar(cat: (label: String, icon: String, amount: String, fraction: CGFloat, color: Color), index: Int) -> some View {
        HStack(spacing: 9) {
            Image(systemName: cat.icon)
                .font(EcilyDesign.Fonts.sans(12, weight: .semibold))
                .foregroundColor(cat.color)
                .frame(width: 18)
            Text(cat.label)
                .font(EcilyDesign.Fonts.display(12, weight: .bold))
                .foregroundColor(Color(.secondaryLabel))
                .frame(width: 44, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(cat.color.opacity(0.12)).frame(height: 26)
                    Capsule().fill(cat.color)
                        .frame(width: max(46, geo.size.width * (on ? cat.fraction : 0.04)), height: 26)
                        .overlay(
                            Text(cat.amount)
                                .font(EcilyDesign.Fonts.display(12, weight: .black))
                                .foregroundColor(.white)
                                .padding(.leading, 11),
                            alignment: .leading
                        )
                        .animation(.easeOut(duration: 0.6).delay(0.3 + Double(index) * 0.18), value: on)
                }
            }
            .frame(height: 26)
        }
    }
}

// Scene 1: food and gas are variable, shown as ranges that swing month to month.
private struct VariableScene: View {
    let accent: Color
    @State private var on = false

    var body: some View {
        VStack(spacing: 18) {
            Text("These swing every month")
                .font(EcilyDesign.Fonts.display(13, weight: .black))
                .foregroundColor(Color(.tertiaryLabel))
                .frame(maxWidth: .infinity, alignment: .center)

            rangeRow(label: "Food", icon: "fork.knife",
                     low: "$80", high: "$110", lowFrac: 0.42, highFrac: 0.78,
                     color: EcilyDesign.Colors.warning)
            rangeRow(label: "Gas", icon: "fuelpump.fill",
                     low: "$55", high: "$95", lowFrac: 0.30, highFrac: 0.66,
                     color: EcilyDesign.Colors.error)

            Text("So budget the high end. Room to spare beats coming up short.")
                .font(EcilyDesign.Fonts.display(12, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .multilineTextAlignment(.center)
                .opacity(on ? 1 : 0)
                .padding(.top, 2)
        }
        .padding(.horizontal, 10)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).delay(0.3)) { on = true }
        }
    }

    // A track with a floating range band that wobbles between low and high.
    private func rangeRow(label: String, icon: String, low: String, high: String, lowFrac: CGFloat, highFrac: CGFloat, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 7) {
                Image(systemName: icon)
                    .font(EcilyDesign.Fonts.sans(12, weight: .semibold))
                    .foregroundColor(color)
                Text(label)
                    .font(EcilyDesign.Fonts.display(12, weight: .bold))
                    .foregroundColor(Color(.secondaryLabel))
                Spacer()
                Text("\(low) to \(high)")
                    .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    .foregroundColor(color)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(color.opacity(0.10)).frame(height: 30)
                    // The range band sits between low and high, then breathes wider.
                    Capsule()
                        .fill(color.opacity(0.85))
                        .frame(width: max(40, geo.size.width * ((on ? highFrac : lowFrac) - lowFrac) + 14),
                               height: 30)
                        .offset(x: geo.size.width * lowFrac)
                }
            }
            .frame(height: 30)
        }
    }
}

// Scene 2: gas came in under budget, so the leftover $25 is sent to savings.
private struct SurplusScene: View {
    let accent: Color
    @State private var on = false

    private var gasColor: Color { EcilyDesign.Colors.error }
    private var saveColor: Color { EcilyDesign.Colors.gold }

    var body: some View {
        VStack(spacing: 16) {
            // Gas: budgeted $80, only spent $55, so $25 is left over.
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 7) {
                    Image(systemName: "fuelpump.fill")
                        .font(EcilyDesign.Fonts.sans(12, weight: .semibold))
                        .foregroundColor(gasColor)
                    Text("Gas budget $80")
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(Color(.secondaryLabel))
                    Spacer()
                    Text("spent $55")
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                        .foregroundColor(Color(.tertiaryLabel))
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(gasColor.opacity(0.12)).frame(height: 30)
                        // Spent portion shrinks back, revealing the $25 surplus tail.
                        Capsule().fill(gasColor)
                            .frame(width: max(46, geo.size.width * (on ? 0.69 : 1.0)), height: 30)
                            .overlay(
                                Text("$55")
                                    .font(EcilyDesign.Fonts.display(12, weight: .black))
                                    .foregroundColor(.white)
                                    .padding(.leading, 11),
                                alignment: .leading
                            )
                        Text("+$25")
                            .font(EcilyDesign.Fonts.display(12, weight: .black))
                            .foregroundColor(saveColor)
                            .padding(.trailing, 10)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .opacity(on ? 1 : 0)
                    }
                }
                .frame(height: 30)
            }

            // The surplus moves down on purpose.
            Image(systemName: "arrow.down")
                .font(EcilyDesign.Fonts.sans(15, weight: .bold))
                .foregroundColor(saveColor)
                .opacity(on ? 1 : 0)
                .offset(y: on ? 0 : -6)

            // Savings receives it.
            HStack(spacing: 9) {
                Image(systemName: "banknote.fill")
                    .font(EcilyDesign.Fonts.sans(15, weight: .bold))
                    .foregroundColor(.white)
                Text("Savings")
                    .font(EcilyDesign.Fonts.display(15, weight: .black))
                    .foregroundColor(.white)
                Spacer()
                Text(on ? "+$25" : "$0")
                    .font(EcilyDesign.Fonts.display(15, weight: .black))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 18)
            .frame(height: 50)
            .background(Capsule().fill(saveColor))
            .overlay(Capsule().stroke(.white.opacity(0.25), lineWidth: 1))
            .scaleEffect(on ? 1 : 0.94)
            .shadow(color: saveColor.opacity(on ? 0.4 : 0), radius: 12, x: 0, y: 4)

            Text("Surplus does not vanish. You decide where it goes.")
                .font(EcilyDesign.Fonts.display(12, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .multilineTextAlignment(.center)
                .opacity(on ? 1 : 0)
        }
        .padding(.horizontal, 10)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.72).delay(0.35)) { on = true }
        }
    }
}
