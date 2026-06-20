//
//  Explainer+bc04.swift
//  ecily
//
//  Teach-through-animation for bc_04 (Emergency Fund). Three staged scenes that
//  SHOW the idea instead of telling it: a buffer filling to 3 to 6 months, a
//  surprise expense getting absorbed while the savings goal stays untouched, and
//  the math floor ($1,200 essentials times 3 = $3,600). Mirrors the bc_01
//  flagship patterns: diverging capsule bars with value labels, icon-count
//  columns, and a clean math reveal.
//

import SwiftUI

enum Bc04Explainer {
    static let title = "Your safety net"

    static let captions: [String] = [
        "An emergency fund is 3 to 6 months of essentials, just sitting in savings.",
        "When something breaks, the buffer takes the hit and your real goal stays untouched.",
        "Add up the essentials, times three. That number is your floor, not your goal."
    ]

    @ViewBuilder
    static func canvas(step: Int, accent: Color) -> some View {
        switch step {
        case 0:  BufferFillScene(accent: accent)
        case 1:  AbsorbScene(accent: accent)
        default: MathFloorScene(accent: accent)
        }
    }
}

// Scene 1: the buffer fills up to cover 3 to 6 months of essentials.
private struct BufferFillScene: View {
    let accent: Color
    @State private var on = false

    private let months: [(icon: String, label: String)] = [
        ("house.fill", "Rent"),
        ("fork.knife", "Food"),
        ("bus.fill", "Transit")
    ]

    var body: some View {
        VStack(spacing: 22) {
            // A shield with a fill level rising to cover the months.
            ZStack(alignment: .bottom) {
                Image(systemName: "shield.fill")
                    .font(EcilyDesign.Fonts.sans(96, weight: .regular))
                    .foregroundColor(accent.opacity(0.14))
                Image(systemName: "shield.fill")
                    .font(EcilyDesign.Fonts.sans(96, weight: .regular))
                    .foregroundColor(accent)
                    .mask(
                        VStack(spacing: 0) {
                            Spacer(minLength: 0)
                            Rectangle().frame(height: on ? 96 : 0)
                        }
                    )
                Image(systemName: "checkmark")
                    .font(EcilyDesign.Fonts.sans(30, weight: .black))
                    .foregroundColor(.white)
                    .offset(y: -32)
                    .opacity(on ? 1 : 0)
            }
            .frame(height: 100)

            Text("3 to 6 months")
                .font(EcilyDesign.Fonts.display(17, weight: .black))
                .foregroundColor(accent)
                .opacity(on ? 1 : 0)

            HStack(spacing: 12) {
                ForEach(Array(months.enumerated()), id: \.offset) { idx, m in
                    VStack(spacing: 6) {
                        Image(systemName: m.icon)
                            .font(EcilyDesign.Fonts.sans(18, weight: .semibold))
                            .foregroundColor(accent)
                            .frame(width: 46, height: 46)
                            .background(Circle().fill(accent.opacity(0.12)))
                        Text(m.label)
                            .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                            .foregroundColor(Color(.secondaryLabel))
                    }
                    .scaleEffect(on ? 1 : 0.8)
                    .opacity(on ? 1 : 0)
                    .animation(.spring(response: 0.45, dampingFraction: 0.7).delay(0.35 + Double(idx) * 0.16), value: on)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).delay(0.25)) { on = true }
        }
    }
}

// Scene 2: a surprise hits. The emergency buffer dips to absorb it while the
// separate savings goal bar stays full. Two diverging bars, bc_01 style.
private struct AbsorbScene: View {
    let accent: Color
    @State private var on = false

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // The surprise.
            HStack(spacing: 8) {
                Image(systemName: "bicycle")
                    .font(EcilyDesign.Fonts.sans(16, weight: .bold))
                    .foregroundColor(EcilyDesign.Colors.warning)
                Text("Bike repair")
                    .font(EcilyDesign.Fonts.display(13, weight: .bold))
                    .foregroundColor(Color(.secondaryLabel))
                Spacer()
                Text("-$100")
                    .font(EcilyDesign.Fonts.display(15, weight: .black))
                    .foregroundColor(EcilyDesign.Colors.error)
            }
            .opacity(on ? 1 : 0)
            .frame(maxWidth: .infinity)

            bar(label: "Emergency fund", icon: "shield.fill",
                amount: on ? "$3,500" : "$3,600",
                fraction: on ? 0.82 : 0.95, color: accent)
            bar(label: "Savings goal", icon: "target",
                amount: "$5,000",
                fraction: 0.95, color: EcilyDesign.Colors.success)

            Text("The buffer takes the hit. Your goal is safe.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .frame(maxWidth: .infinity, alignment: .center)
                .opacity(on ? 1 : 0)
        }
        .padding(.horizontal, 10)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).delay(0.4)) { on = true }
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
                ZStack(alignment: .leading) {
                    Capsule().fill(color.opacity(0.12)).frame(height: 34)
                    Capsule().fill(color)
                        .frame(width: max(54, geo.size.width * fraction), height: 34)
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

// Scene 3: the math. $1,200 essentials times 3 = $3,600, the floor.
private struct MathFloorScene: View {
    let accent: Color
    @State private var on = false

    var body: some View {
        VStack(spacing: 18) {
            HStack(alignment: .center, spacing: 14) {
                pill(top: "$1,200", bottom: "essentials", color: Color(.secondaryLabel))
                op("multiply")
                pill(top: "3", bottom: "months", color: Color(.secondaryLabel))
                op("equal")
                pill(top: "$3,600", bottom: "the floor", color: accent, hero: true)
            }
            .opacity(on ? 1 : 0)
            .scaleEffect(on ? 1 : 0.9)

            Text("That is the minimum, not the target.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .multilineTextAlignment(.center)
                .opacity(on ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.78).delay(0.25)) { on = true }
        }
    }

    private func pill(top: String, bottom: String, color: Color, hero: Bool = false) -> some View {
        VStack(spacing: 3) {
            Text(top)
                .font(EcilyDesign.Fonts.display(hero ? 20 : 16, weight: .black))
                .foregroundColor(hero ? .white : Color(.label))
            Text(bottom)
                .font(EcilyDesign.Fonts.display(9, weight: .bold))
                .foregroundColor(hero ? .white.opacity(0.85) : Color(.tertiaryLabel))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(hero ? color : color.opacity(0.12))
        )
    }

    private func op(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(EcilyDesign.Fonts.sans(13, weight: .black))
            .foregroundColor(Color(.tertiaryLabel))
    }
}
