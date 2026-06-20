//
//  Explainer+bc03.swift
//  ecily
//
//  Teach-through-animation for bc_03 (Your First Budget, the 50/30/20 rule).
//  Mirrors the bc_01 flagship: diverging capsule bars with a value label inside,
//  distinct EcilyDesign colors, per-scene entrance animations, three captions for
//  three scenes. Teaches: 50% needs, 30% wants, 20% save, and that the 20% save is
//  the floor you never cut.
//

import SwiftUI

enum Bc03Explainer {
    static let title = "The 50/30/20 rule"

    static let captions: [String] = [
        "Every paycheck splits three ways: 50% needs, 30% wants, 20% save.",
        "A $2,000 month means $1,000 needs, $600 wants, $400 straight to savings.",
        "Cut wants when money is tight. The 20% you save is the floor you never touch."
    ]

    @ViewBuilder
    static func canvas(step: Int, accent: Color) -> some View {
        switch step {
        case 0: SplitScene(accent: accent)
        case 1: ExampleScene(accent: accent)
        default: FloorScene(accent: accent)
        }
    }
}

// Scene 0: one full $100 bar splits into three labeled segments.
private struct SplitScene: View {
    let accent: Color
    @State private var on = false

    private var needsColor: Color { EcilyDesign.Colors.success }
    private var wantsColor: Color { EcilyDesign.Colors.warning }
    private var saveColor: Color { EcilyDesign.Colors.gold }

    var body: some View {
        VStack(spacing: 22) {
            Text("$100")
                .font(EcilyDesign.Fonts.display(22, weight: .black))
                .foregroundColor(Color(.label))
                .opacity(on ? 0.5 : 1)

            Image(systemName: "arrow.down")
                .font(EcilyDesign.Fonts.sans(15, weight: .bold))
                .foregroundColor(accent.opacity(0.4))
                .opacity(on ? 1 : 0)

            // The single bar that becomes three segments.
            GeometryReader { geo in
                HStack(spacing: on ? 5 : 0) {
                    segment(color: needsColor, fraction: 0.50, label: "50%", caption: "Needs", width: geo.size.width)
                    segment(color: wantsColor, fraction: 0.30, label: "30%", caption: "Wants", width: geo.size.width)
                    segment(color: saveColor, fraction: 0.20, label: "20%", caption: "Save", width: geo.size.width)
                }
            }
            .frame(height: 78)
        }
        .padding(.horizontal, 10)
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.82).delay(0.3)) { on = true }
        }
    }

    private func segment(color: Color, fraction: CGFloat, label: String, caption: String, width: CGFloat) -> some View {
        let gap: CGFloat = on ? 10 : 0
        return VStack(spacing: 7) {
            Capsule()
                .fill(color)
                .frame(width: max(34, width * fraction - gap), height: 44)
                .overlay(
                    Text(label)
                        .font(EcilyDesign.Fonts.display(15, weight: .black))
                        .foregroundColor(.white)
                )
            Text(caption)
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .foregroundColor(color)
                .opacity(on ? 1 : 0)
        }
    }
}

// Scene 1: a real $2,000 month, shown as three value bars.
private struct ExampleScene: View {
    let accent: Color
    @State private var on = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("$2,000 / month")
                .font(EcilyDesign.Fonts.display(13, weight: .black))
                .foregroundColor(Color(.tertiaryLabel))
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.bottom, 2)

            bar(label: "Needs", amount: "$1,000", fraction: 1.0, color: EcilyDesign.Colors.success)
            bar(label: "Wants", amount: "$600", fraction: 0.6, color: EcilyDesign.Colors.warning)
            bar(label: "Save", amount: "$400", fraction: 0.4, color: EcilyDesign.Colors.gold)
        }
        .padding(.horizontal, 10)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).delay(0.3)) { on = true }
        }
    }

    private func bar(label: String, amount: String, fraction: CGFloat, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .foregroundColor(Color(.secondaryLabel))
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(color.opacity(0.12)).frame(height: 32)
                    Capsule().fill(color)
                        .frame(width: max(48, geo.size.width * (on ? fraction : 0.04)), height: 32)
                        .overlay(
                            Text(amount)
                                .font(EcilyDesign.Fonts.display(14, weight: .black))
                                .foregroundColor(.white)
                                .padding(.leading, 13),
                            alignment: .leading
                        )
                }
            }
            .frame(height: 32)
        }
    }
}

// Scene 2: the 20% save is the floor, the part you never cut.
private struct FloorScene: View {
    let accent: Color
    @State private var on = false

    private var saveColor: Color { EcilyDesign.Colors.gold }

    var body: some View {
        VStack(spacing: 18) {
            // Needs and wants flex, save holds firm underneath.
            VStack(spacing: 9) {
                flexRow(label: "Needs", icon: "house.fill", color: EcilyDesign.Colors.success)
                flexRow(label: "Wants", icon: "bag.fill", color: EcilyDesign.Colors.warning)
            }
            .opacity(on ? 0.45 : 1)

            // The floor: 20% save, locked.
            HStack(spacing: 9) {
                Image(systemName: "lock.fill")
                    .font(EcilyDesign.Fonts.sans(15, weight: .bold))
                    .foregroundColor(.white)
                Text("Save 20%")
                    .font(EcilyDesign.Fonts.display(16, weight: .black))
                    .foregroundColor(.white)
                Spacer()
                Text("the floor")
                    .font(EcilyDesign.Fonts.display(12, weight: .bold))
                    .foregroundColor(.white.opacity(0.85))
            }
            .padding(.horizontal, 18)
            .frame(height: 52)
            .background(Capsule().fill(saveColor))
            .overlay(Capsule().stroke(.white.opacity(0.25), lineWidth: 1))
            .scaleEffect(on ? 1 : 0.92)
            .shadow(color: saveColor.opacity(on ? 0.4 : 0), radius: 12, x: 0, y: 4)

            Text("Wants get cut first. Savings never.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .opacity(on ? 1 : 0)
        }
        .padding(.horizontal, 10)
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.7).delay(0.35)) { on = true }
        }
    }

    private func flexRow(label: String, icon: String, color: Color) -> some View {
        HStack(spacing: 9) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.sans(13, weight: .semibold))
                .foregroundColor(color)
            Text(label)
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.secondaryLabel))
            Spacer()
            Image(systemName: "arrow.up.arrow.down")
                .font(EcilyDesign.Fonts.sans(11, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
            Text("flexes")
                .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                .foregroundColor(Color(.tertiaryLabel))
        }
        .padding(.horizontal, 16)
        .frame(height: 40)
        .background(Capsule().fill(color.opacity(0.12)))
    }
}
