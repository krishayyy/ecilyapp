//
//  Explainer+bc02.swift
//  ecily
//
//  Teach-through-animation canvas for lesson bc_02 (Needs vs Wants).
//  Three staged scenes that SHOW the idea: a need keeps life running and a want
//  just makes it nicer (the test is function, not price); when a month gets
//  tight the wants get cut first while the needs stay covered; and the rule that
//  falls out of it, cut wants first.
//
//  Reuses the bc_01 scene patterns and visual style: SF Symbol icon columns with
//  green checkmark chips (TrustScene / InflationScene) and diverging capsule bars
//  with a value label inside each (ErosionScene / GrowthScene). Self-contained.
//

import SwiftUI

enum Bc02Explainer {
    static let title = "Needs vs wants"

    static let captions: [String] = [
        "A need keeps your life running. A want just makes it nicer. The test is function, not price.",
        "Tight month, less money in. Cut the wants first so rent and groceries stay covered.",
        "The rule is simple. When money gets tight, wants are the first thing you cut, not the gas."
    ]

    @ViewBuilder
    static func canvas(step: Int, accent: Color) -> some View {
        switch step {
        case 0:  NeedsVsWantsScene(accent: accent)
        case 1:  TightMonthScene(accent: accent)
        default: CutWantsRuleScene(accent: accent)
        }
    }
}

// Scene 1: two columns. NEEDS (food, home, the bus) keep life running, WANTS
// (AirPods, streaming, sneakers) just make it nicer. Green checkmark chips on the
// needs, amber on the wants, in the TrustScene / InflationScene icon-chip style.
private struct NeedsVsWantsScene: View {
    let accent: Color
    @State private var on = false

    private let needs: [(icon: String, label: String)] = [
        ("fork.knife", "Food"),
        ("house.fill", "Rent"),
        ("bus.fill", "Bus")
    ]
    private let wants: [(icon: String, label: String)] = [
        ("airpodspro", "AirPods"),
        ("play.tv.fill", "Streaming"),
        ("shoe.fill", "Sneakers")
    ]

    var body: some View {
        HStack(alignment: .top, spacing: 26) {
            column(title: "NEEDS", items: needs,
                   tint: EcilyDesign.Colors.success, mark: "checkmark.circle.fill")
            column(title: "WANTS", items: wants,
                   tint: EcilyDesign.Colors.warning, mark: "minus.circle.fill")
        }
        .onAppear { withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { on = true } }
    }

    private func column(title: String, items: [(icon: String, label: String)], tint: Color, mark: String) -> some View {
        VStack(spacing: 12) {
            Text(title)
                .font(EcilyDesign.Fonts.display(10, weight: .black))
                .tracking(2)
                .foregroundColor(tint)
            ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                HStack(spacing: 8) {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: item.icon)
                            .font(EcilyDesign.Fonts.sans(18, weight: .semibold))
                            .foregroundColor(tint)
                            .frame(width: 42, height: 42)
                            .background(Circle().fill(tint.opacity(0.12)))
                        Image(systemName: mark)
                            .font(EcilyDesign.Fonts.sans(12, weight: .bold))
                            .foregroundColor(tint)
                            .background(Circle().fill(Color(.systemBackground)))
                            .offset(x: 3, y: -3)
                    }
                    Text(item.label)
                        .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                        .foregroundColor(Color(.secondaryLabel))
                        .frame(width: 64, alignment: .leading)
                }
                .scaleEffect(on ? 1 : 0.8)
                .opacity(on ? 1 : 0)
                .animation(.spring(response: 0.45, dampingFraction: 0.7).delay(0.2 + Double(idx) * 0.14), value: on)
            }
        }
    }
}

// Scene 2: a tight month. Income shrinks, and the WANTS slice of the bar gets
// cut away first while the NEEDS slice stays put. Diverging capsule bars in the
// ErosionScene / GrowthScene style, value label inside each slice.
private struct TightMonthScene: View {
    let accent: Color
    @State private var tight = false

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            splitBar(label: "Good month", needsWidth: 0.42, wantsWidth: 0.44,
                     needsAmount: "Needs", wantsAmount: "Wants", showWants: true)
            splitBar(label: "Tight month", needsWidth: 0.42, wantsWidth: tight ? 0.0 : 0.44,
                     needsAmount: "Needs", wantsAmount: "Wants", showWants: !tight)

            Text("Less coming in. The wants go, the needs stay.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
                .opacity(tight ? 1 : 0)
        }
        .padding(.horizontal, 10)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.1).delay(0.4)) { tight = true }
        }
    }

    private func splitBar(label: String, needsWidth: Double, wantsWidth: Double,
                          needsAmount: String, wantsAmount: String, showWants: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
            GeometryReader { geo in
                HStack(spacing: 5) {
                    Capsule().fill(EcilyDesign.Colors.success)
                        .frame(width: max(46, geo.size.width * needsWidth), height: 34)
                        .overlay(
                            Text(needsAmount)
                                .font(EcilyDesign.Fonts.display(13, weight: .black))
                                .foregroundColor(.white)
                                .padding(.leading, 12),
                            alignment: .leading
                        )
                    Capsule().fill(EcilyDesign.Colors.warning)
                        .frame(width: geo.size.width * wantsWidth, height: 34)
                        .overlay(
                            Text(wantsAmount)
                                .font(EcilyDesign.Fonts.display(13, weight: .black))
                                .foregroundColor(.white)
                                .padding(.leading, 12)
                                .opacity(showWants ? 1 : 0),
                            alignment: .leading
                        )
                        .opacity(showWants ? 1 : 0)
                    Spacer(minLength: 0)
                }
            }
            .frame(height: 34)
        }
    }
}

// Scene 3: the takeaway rule. A clean stack with the needs locked (green) and the
// wants marked as the first to cut (amber, scissors), capped by the one line that
// sticks: cut wants first.
private struct CutWantsRuleScene: View {
    let accent: Color
    @State private var on = false

    var body: some View {
        VStack(spacing: 18) {
            ruleRow(icon: "lock.fill", text: "Needs stay",
                    tint: EcilyDesign.Colors.success, delay: 0.2)
            ruleRow(icon: "scissors", text: "Wants get cut first",
                    tint: EcilyDesign.Colors.warning, delay: 0.38)

            Text("Cut wants first")
                .font(EcilyDesign.Fonts.display(22, weight: .black))
                .foregroundColor(accent)
                .padding(.top, 6)
                .scaleEffect(on ? 1 : 0.9)
                .opacity(on ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.58), value: on)
        }
        .onAppear { withAnimation(.easeOut(duration: 0.6)) { on = true } }
    }

    private func ruleRow(icon: String, text: String, tint: Color, delay: Double) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.sans(18, weight: .bold))
                .foregroundColor(tint)
                .frame(width: 44, height: 44)
                .background(Circle().fill(tint.opacity(0.12)))
            Text(text)
                .font(EcilyDesign.Fonts.display(16, weight: .bold))
                .foregroundColor(Color(.label))
            Spacer(minLength: 0)
        }
        .frame(width: 220)
        .opacity(on ? 1 : 0)
        .offset(x: on ? 0 : -14)
        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(delay), value: on)
    }
}
