//
//  Explainer+bc06.swift
//  ecily
//
//  Teach-through-animation for bc_06 (Opportunity Cost). Three staged scenes
//  that SHOW the idea that every dollar can only do one job, so spending it now
//  gives up the other timeline it could have become: one $15 forks into a game
//  skin worth $0 in 6 weeks vs $90 sneakers; $40/week diverges into $180 concert
//  tickets in 5 weeks vs a $6,000 car in 3 years; and $500 invested at 7% roughly
//  doubles each decade up a small step ladder. Reuses the bc_01 flagship patterns
//  and visual style (chip rows, diverging capsule bars with a value label inside,
//  stepped bars). Self-contained.
//

import SwiftUI

enum Bc06Explainer {
    static let title = "Every choice costs something"

    static let captions: [String] = [
        "One $15 picks a timeline. The game skin is worth $0 in six weeks. The sneaker fund is holding the shoes.",
        "$40 a week is either $180 concert tickets in five weeks, or a $6,000 car in three years.",
        "Invest $500 at 7% and it roughly doubles each decade, about $1,000 at 28, $2,000 at 38, $4,000 at 48."
    ]

    @ViewBuilder
    static func canvas(step: Int, accent: Color) -> some View {
        switch step {
        case 0:  ForkScene(accent: accent)
        case 1:  DivergeScene(accent: accent)
        default: LadderScene(accent: accent)
        }
    }
}

// MARK: - Scene 0: one $15 forks into two timelines

// A single $15 splits down two paths to two outcome chips: the skin (worth $0
// by week six) and the sneakers ($90 saved). The fork makes 'one dollar, one
// job' literal, in the TrustScene chip style.
private struct ForkScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var on = false

    var body: some View {
        VStack(spacing: 14) {
            VStack(spacing: 2) {
                Text("$15 TODAY")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .tracking(2)
                    .foregroundColor(Color(.tertiaryLabel))
                Image(systemName: "arrow.trianglehead.branch")
                    .font(EcilyDesign.Fonts.sans(20, weight: .bold))
                    .foregroundColor(accent.opacity(0.5))
                    .opacity(on ? 1 : 0)
            }

            HStack(spacing: 12) {
                outcomeChip(
                    icon: "gamecontroller.fill",
                    label: "Game skin",
                    detail: "Worth $0 in 6 weeks",
                    tint: EcilyDesign.Colors.error,
                    mark: "xmark.circle.fill",
                    delay: 0.2
                )
                outcomeChip(
                    icon: "shoe.fill",
                    label: "Sneaker fund",
                    detail: "$90 in 6 weeks",
                    tint: EcilyDesign.Colors.success,
                    mark: "checkmark.circle.fill",
                    delay: 0.34
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { withAnimation(.easeOut(duration: 0.6)) { on = true } }
    }

    private func outcomeChip(icon: String, label: String, detail: String, tint: Color, mark: String, delay: Double) -> some View {
        VStack(spacing: 10) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: icon)
                    .font(EcilyDesign.Fonts.sans(28, weight: .semibold))
                    .foregroundColor(tint)
                    .frame(width: 64, height: 64)
                    .background(Circle().fill(tint.opacity(0.12)))
                Image(systemName: mark)
                    .font(EcilyDesign.Fonts.sans(15, weight: .bold))
                    .foregroundColor(tint)
                    .background(Circle().fill(Color(.systemBackground)))
                    .offset(x: 4, y: -4)
            }
            Text(label)
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.label))
            Text(detail)
                .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                .foregroundColor(tint)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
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

// MARK: - Scene 1: $40/week diverges into two value bars

// The same $40/week becomes either $180 of tickets in 5 weeks or a $6,000 car
// in 3 years. Two diverging capsule bars, value label inside, in the GrowthScene
// style. The big bar dwarfs the small one so the cost of choosing reads instantly.
private struct DivergeScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var grown = false

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            bar(label: "Tickets in 5 weeks", icon: "music.note",
                amount: "$180", fraction: grown ? 0.18 : 0.03, color: EcilyDesign.Colors.warning)
            bar(label: "Car fund in 3 years", icon: "car.fill",
                amount: "$6,000", fraction: grown ? 1.0 : 0.03, color: accent)

            Text("Same $40 a week. Two very different futures.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
                .opacity(grown ? 1 : 0)
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).delay(0.3)) { grown = true }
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
                let inside = w > 96   // a short bar puts its label outside so it never clips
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

// MARK: - Scene 2: invest instead, doubling each decade up a step ladder

// $500 at 7% roughly doubles every ten years. Four stepped bars climb from age 18
// to 48, each taller than the last, so compounding reads as a staircase you build
// by giving up one purchase now.
private struct LadderScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var on = false

    private let rungs: [(age: String, amount: String, fraction: Double)] = [
        ("18", "$500",   0.30),
        ("28", "$1,000", 0.50),
        ("38", "$2,000", 0.72),
        ("48", "$4,000", 1.0)
    ]

    var body: some View {
        VStack(spacing: 14) {
            HStack(alignment: .bottom, spacing: 12) {
                ForEach(Array(rungs.enumerated()), id: \.offset) { idx, rung in
                    rungBar(rung: rung, index: idx)
                }
            }
            .frame(height: 150)

            Text("One $500 you didn't spend, doubling on its own.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .multilineTextAlignment(.center)
                .opacity(on ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { withAnimation(.easeOut(duration: 0.5)) { on = true } }
    }

    private func rungBar(rung: (age: String, amount: String, fraction: Double), index: Int) -> some View {
        let tint = index == rungs.count - 1 ? accent : EcilyDesign.Colors.success
        return VStack(spacing: 6) {
            Text(rung.amount)
                .font(EcilyDesign.Fonts.display(12, weight: .black))
                .foregroundColor(tint)
                .opacity(on ? 1 : 0)
            RoundedRectangle(cornerRadius: 8)
                .fill(tint.opacity(index == rungs.count - 1 ? 1.0 : 0.55))
                .frame(width: 40, height: on ? CGFloat(rung.fraction) * 120 : 6)
                .animation(.spring(response: 0.55, dampingFraction: 0.78).delay(0.2 + Double(index) * 0.14), value: on)
            Text("Age \(rung.age)")
                .font(EcilyDesign.Fonts.display(10, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
        }
    }
}
