//
//  Explainer+bc10.swift
//  ecily
//
//  Teach-through-animation canvas for lesson bc_10 (How Ads Hack Your Brain).
//  Three staged scenes that SHOW the idea: a product card screaming 'Only 3 left!'
//  with an urgent red countdown to manufacture panic; the reveal that the warehouse
//  is actually full of the same item, so the scarcity was fake; and the named
//  tricks as chips with the one move that beats them all, pause before you buy.
//
//  Reuses the bc_01 / bc_02 scene patterns and visual style: SF Symbol icon grids,
//  a hero stat reveal, and pill-shaped chip rows with tinted backgrounds. Uses the
//  accent, EcilyDesign.Colors error/warning/success/gold, and secondary/tertiary
//  label colors for muted text. Self-contained.
//

import SwiftUI

enum Bc10Explainer {
    static let title = "How ads hack your brain"

    static let captions: [String] = [
        "'Only 3 left!' is built to make you panic and buy before you think.",
        "Look closer. The warehouse is full. The shortage was never real.",
        "Name the trick and it loses its grip. Pause before you buy."
    ]

    @ViewBuilder
    static func canvas(step: Int, accent: Color) -> some View {
        switch step {
        case 0:  ScarcityPanicScene(accent: accent)
        case 1:  WarehouseRevealScene(accent: accent)
        default: NameTheTrickScene(accent: accent)
        }
    }
}

// Scene 1: a product card screaming 'Only 3 left!' with a red countdown ticking
// down, the manufactured panic the trick creates. The urgent badge and timer pulse
// in to sell the false pressure.
private struct ScarcityPanicScene: View {
    let accent: Color
    @State private var on = false

    var body: some View {
        VStack(spacing: 16) {
            // The product card.
            VStack(spacing: 12) {
                Image(systemName: "shippingbox.fill")
                    .font(EcilyDesign.Fonts.sans(40, weight: .semibold))
                    .foregroundColor(accent)
                    .frame(width: 88, height: 88)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(accent.opacity(0.12))
                    )

                // The scarcity badge, screaming red.
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(EcilyDesign.Fonts.sans(12, weight: .bold))
                    Text("Only 3 left!")
                        .font(EcilyDesign.Fonts.display(15, weight: .black))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Capsule().fill(EcilyDesign.Colors.error))
                .scaleEffect(on ? 1 : 0.7)
                .opacity(on ? 1 : 0)
                .animation(.spring(response: 0.4, dampingFraction: 0.55).delay(0.2), value: on)

                // The countdown, urgent red.
                HStack(spacing: 6) {
                    Image(systemName: "clock.fill")
                        .font(EcilyDesign.Fonts.sans(12, weight: .bold))
                    Text("Sale ends in 02:14")
                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                }
                .foregroundColor(EcilyDesign.Colors.error)
                .opacity(on ? 1 : 0)
                .animation(.easeOut(duration: 0.4).delay(0.42), value: on)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 22)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(EcilyDesign.Colors.error.opacity(on ? 0.5 : 0), lineWidth: 2)
            )

            // The feeling it creates.
            Text("Buy NOW or miss out")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(EcilyDesign.Colors.error)
                .opacity(on ? 1 : 0)
                .animation(.easeOut(duration: 0.4).delay(0.6), value: on)
        }
        .onAppear { withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { on = true } }
    }
}

// Scene 2: the reveal. The same box, but a grid of identical items shows the
// warehouse is actually full, so the scarcity was fake. The boxes pop in and the
// red 'Only 3 left!' gets struck through.
private struct WarehouseRevealScene: View {
    let accent: Color
    @State private var revealed = false

    private let columns = [
        GridItem(.fixed(40), spacing: 10),
        GridItem(.fixed(40), spacing: 10),
        GridItem(.fixed(40), spacing: 10),
        GridItem(.fixed(40), spacing: 10),
        GridItem(.fixed(40), spacing: 10)
    ]

    var body: some View {
        VStack(spacing: 18) {
            // The full shelf.
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(0..<15, id: \.self) { i in
                    Image(systemName: "shippingbox.fill")
                        .font(EcilyDesign.Fonts.sans(20, weight: .semibold))
                        .foregroundColor(accent)
                        .frame(width: 40, height: 40)
                        .background(RoundedRectangle(cornerRadius: 9).fill(accent.opacity(0.12)))
                        .scaleEffect(revealed ? 1 : 0.4)
                        .opacity(revealed ? 1 : 0)
                        .animation(.spring(response: 0.4, dampingFraction: 0.7)
                            .delay(0.25 + Double(i) * 0.04), value: revealed)
                }
            }

            // The fake claim, struck through.
            HStack(spacing: 8) {
                Text("Only 3 left!")
                    .font(EcilyDesign.Fonts.display(15, weight: .black))
                    .foregroundColor(Color(.tertiaryLabel))
                    .strikethrough(revealed, color: EcilyDesign.Colors.error)
                Image(systemName: "xmark.circle.fill")
                    .font(EcilyDesign.Fonts.sans(15, weight: .bold))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .opacity(revealed ? 1 : 0)
            }

            Text("The shelf was full the whole time.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(EcilyDesign.Colors.success)
                .opacity(revealed ? 1 : 0)
        }
        .padding(.horizontal, 10)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.2)) { revealed = true }
        }
    }
}

// Scene 3: name the tricks as chips (fake scarcity, social proof, pre-checked
// add-ons) and the move that beats them all, pause before you buy. Pill-shaped
// chip rows in the bc_03 style, capped by the hero takeaway line.
private struct NameTheTrickScene: View {
    let accent: Color
    @State private var on = false

    private let tricks: [(icon: String, label: String)] = [
        ("flame.fill", "Fake scarcity"),
        ("person.3.fill", "Social proof"),
        ("checklist", "Pre-checked add-ons")
    ]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(Array(tricks.enumerated()), id: \.offset) { idx, trick in
                chip(icon: trick.icon, label: trick.label, delay: 0.2 + Double(idx) * 0.14)
            }

            // The move.
            HStack(spacing: 8) {
                Image(systemName: "hand.raised.fill")
                    .font(EcilyDesign.Fonts.sans(16, weight: .bold))
                Text("Pause before you buy")
                    .font(EcilyDesign.Fonts.display(18, weight: .black))
            }
            .foregroundColor(accent)
            .padding(.top, 8)
            .scaleEffect(on ? 1 : 0.9)
            .opacity(on ? 1 : 0)
            .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.66), value: on)
        }
        .padding(.horizontal, 10)
        .onAppear { withAnimation(.easeOut(duration: 0.6)) { on = true } }
    }

    private func chip(icon: String, label: String, delay: Double) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.sans(14, weight: .semibold))
                .foregroundColor(EcilyDesign.Colors.warning)
            Text(label)
                .font(EcilyDesign.Fonts.display(14, weight: .bold))
                .foregroundColor(Color(.secondaryLabel))
            Spacer()
            Image(systemName: "eye.fill")
                .font(EcilyDesign.Fonts.sans(11, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
        }
        .padding(.horizontal, 16)
        .frame(width: 240, height: 44)
        .background(Capsule().fill(EcilyDesign.Colors.warning.opacity(0.12)))
        .opacity(on ? 1 : 0)
        .offset(x: on ? 0 : -14)
        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(delay), value: on)
    }
}
