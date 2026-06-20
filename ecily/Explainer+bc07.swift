//
//  Explainer+bc07.swift
//  ecily
//
//  Teach-through-animation for bc_07 (Scam Protection). Three staged scenes that
//  SHOW the idea: the red flags light up one by one (guaranteed return with zero
//  risk, paying a fee to claim it, act-now urgency); a fake 'you won a gift card,
//  just pay shipping' DM flagged red; and the universal tell, money or info wanted
//  upfront means walk away. Same StagedExplainerView patterns as the bc_01
//  flagship (status-icon chip rows, error/warning tints). Self-contained.
//

import SwiftUI

enum Bc07Explainer {
    static let title = "Spot the scam"

    static let captions: [String] = [
        "Three red flags catch almost every scam. A guaranteed big return with zero risk, a fee to claim it, and 'act NOW.'",
        "A DM says you won a $500 gift card, just pay $20 shipping first. Real prizes never ask you to pay to collect them.",
        "The one tell that beats them all: if money or info is wanted upfront, before anything is real, walk away."
    ]

    @ViewBuilder
    static func canvas(step: Int, accent: Color) -> some View {
        switch step {
        case 0:  RedFlagsScene(accent: accent)
        case 1:  FakeMessageScene(accent: accent)
        default: WalkAwayScene(accent: accent)
        }
    }
}

// MARK: - Scene 0: the red flags light up

// Three scam tells stack in as red chips, each with a warning icon. Staggered so
// the learner reads them one at a time, in the bc_01 status-chip style.
private struct RedFlagsScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var on = false

    private let flags: [String] = [
        "Guaranteed high return, zero risk",
        "Pay a fee to claim it",
        "Act NOW or lose it"
    ]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(Array(flags.enumerated()), id: \.offset) { idx, flag in
                HStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(EcilyDesign.Fonts.sans(18, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.error)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(EcilyDesign.Colors.error.opacity(0.14)))

                    Text(flag)
                        .font(EcilyDesign.Fonts.display(14, weight: .bold))
                        .foregroundColor(Color(.label))
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Image(systemName: "xmark.circle.fill")
                        .font(EcilyDesign.Fonts.sans(18, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.error)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(EcilyDesign.Colors.error.opacity(colorScheme == .dark ? 0.12 : 0.07))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(EcilyDesign.Colors.error.opacity(0.22), lineWidth: 1)
                )
                .scaleEffect(on ? 1 : 0.85)
                .opacity(on ? 1 : 0)
                .animation(.spring(response: 0.45, dampingFraction: 0.72).delay(0.18 + Double(idx) * 0.2), value: on)
            }
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { on = true } }
    }
}

// MARK: - Scene 1: a fake message, flagged

// A chat bubble that looks friendly until you read it. The 'pay $20 shipping'
// hook is the catch, and a red SCAM tag drops in to call it out.
private struct FakeMessageScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var on = false

    var body: some View {
        VStack(spacing: 16) {
            // The incoming DM, left-aligned like a real chat.
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "person.crop.circle.fill")
                    .font(EcilyDesign.Fonts.sans(34, weight: .regular))
                    .foregroundColor(Color(.tertiaryLabel))

                VStack(alignment: .leading, spacing: 6) {
                    Text("Unknown sender")
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                        .foregroundColor(Color(.tertiaryLabel))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("You won a $500 gift card!")
                            .font(EcilyDesign.Fonts.display(15, weight: .bold))
                            .foregroundColor(Color(.label))
                        Text("Just pay $20 shipping to claim it.")
                            .font(EcilyDesign.Fonts.display(14, weight: .medium))
                            .foregroundColor(Color(.secondaryLabel))
                    }
                    .frame(alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color(.secondarySystemBackground))
                    )
                }
                Spacer(minLength: 0)
            }

            // The verdict tag, dropped in red.
            HStack(spacing: 7) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(EcilyDesign.Fonts.sans(13, weight: .bold))
                Text("SCAM: pay to claim is the tell")
                    .font(EcilyDesign.Fonts.display(12, weight: .black))
                    .tracking(0.5)
            }
            .foregroundColor(EcilyDesign.Colors.error)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                Capsule().fill(EcilyDesign.Colors.error.opacity(colorScheme == .dark ? 0.16 : 0.10))
            )
            .scaleEffect(on ? 1 : 0.7)
            .opacity(on ? 1 : 0)
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.72).delay(0.4)) { on = true }
        }
    }
}

// MARK: - Scene 2: the universal tell, walk away

// One clean takeaway. Money or info wanted UPFRONT, before anything is real,
// is the line that catches every version. A calm, decisive close.
private struct WalkAwayScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var on = false

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(EcilyDesign.Colors.error.opacity(colorScheme == .dark ? 0.14 : 0.09))
                    .frame(width: 92, height: 92)
                Image(systemName: "hand.raised.fill")
                    .font(EcilyDesign.Fonts.sans(40, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.error)
            }
            .scaleEffect(on ? 1 : 0.6)
            .opacity(on ? 1 : 0)

            VStack(spacing: 6) {
                Text("MONEY OR INFO WANTED UPFRONT")
                    .font(EcilyDesign.Fonts.display(11, weight: .black))
                    .tracking(2)
                    .foregroundColor(EcilyDesign.Colors.error)
                    .multilineTextAlignment(.center)
                Text("Walk away.")
                    .font(EcilyDesign.Fonts.display(30, weight: .black))
                    .foregroundColor(Color(.label))
            }
            .opacity(on ? 1 : 0)

            Text("If it is real, it can wait. If it cannot wait, it is not real.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(on ? 1 : 0)
        }
        .padding(.horizontal, 18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.74).delay(0.3)) { on = true }
        }
    }
}
