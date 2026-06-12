//
//  RiskLadderCanvas.swift
//  ecily
//
//  ws_09 "Risk vs Reward" — MATCH THE MONEY.
//  Savings goals come off a card stack and the learner places each on a rung
//  of the risk ladder: checking, HYSA, index funds. Mismatches teach through
//  consequences — concert money in stocks meets a 20% dip the week of the
//  show. Stage 2 reruns the ladder with harder horizons. Tap-to-place keeps
//  every placement fully accessible; no drag-only paths.
//

import SwiftUI

// MARK: - Shake Effect

private struct LadderShakeEffect: GeometryEffect {
    var animatableData: CGFloat
    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 7 * sin(animatableData * .pi * 6), y: 0))
    }
}

// MARK: - Risk Ladder Canvas

struct RiskLadderCanvas: View {
    let context: BespokeCanvasContext

    // MARK: Model

    private enum Rung: Int, CaseIterable {
        case checking, hysa, index
        var label: String {
            switch self {
            case .checking: "CHECKING"
            case .hysa: "HYSA"
            case .index: "INDEX FUNDS"
            }
        }
        var sub: String {
            switch self {
            case .checking: "0% · instant"
            case .hysa: "~4% · days"
            case .index: "~7% avg · years"
            }
        }
    }

    private struct Goal {
        let title: String
        let icon: String
        let amount: String
        let answer: Rung
        let whyNot: [Rung: String]
    }

    private static let round1: [Goal] = [
        .init(title: "Concert next month", icon: "music.mic", amount: "$150", answer: .checking,
              whyNot: [
                .hysa: "One month is too short even for a HYSA — a transfer delay or hold and you're buying tickets with hope. Next-month money lives in checking.",
                .index: "A normal 20% dip turns $150 into $120 the week of the show. The market does not care about your tickets."
              ]),
        .init(title: "Car in 2 years", icon: "car.fill", amount: "$6,000", answer: .hysa,
              whyNot: [
                .checking: "Two years at 0% leaves hundreds of dollars of free interest on the table. Short-term goals wait in a HYSA, earning while they wait.",
                .index: "A 2022-style year turns $6,000 into $4,800 right when you need the keys. Two years is too short for stocks."
              ]),
        .init(title: "Retirement in 50 years", icon: "sunrise.fill", amount: "$100/mo", answer: .index,
              whyNot: [
                .checking: "Fifty years at 0% is a slow-motion disaster — 3% inflation cuts buying power by more than three quarters.",
                .hysa: "Safe, but at 4% vs 7%, $100 a month for 50 years lands near $190,000 instead of roughly $545,000. Decades-long money can afford the dips."
              ])
    ]

    private static let round2: [Goal] = [
        .init(title: "Emergency fund", icon: "cross.case.fill", amount: "3 months", answer: .hysa,
              whyNot: [
                .checking: "Close — it must stay liquid. But emergencies are rare, and a HYSA stays reachable in days while paying ~4% the whole time it waits.",
                .index: "Emergencies and crashes love arriving together — that's selling at the bottom, the one move that locks losses in."
              ]),
        .init(title: "Spring break in 6 months", icon: "sun.max.fill", amount: "$400", answer: .hysa,
              whyNot: [
                .checking: "Six months is long enough to get paid for the patience — a HYSA earns while it waits and a transfer takes days, not weeks.",
                .index: "Six months is one bad headline away from a smaller trip. Too short for stocks."
              ]),
        .init(title: "House fund in 12+ years", icon: "house.fill", amount: "$40,000 goal", answer: .index,
              whyNot: [
                .checking: "Twelve years at 0% means inflation quietly shrinks the fund every single year.",
                .hysa: "Safe, but twelve years is long enough to ride out the dips — at 4% instead of 7% you leave tens of thousands of growth behind."
              ])
    ]

    private static let insight1 = "The ladder rule: match the rung to the deadline. Months away → checking. A few years → HYSA. Decades → index funds. Risk isn't good or bad — it's a tool with a time requirement."
    private static let insight2 = "Harder calls, same rule — and you made them. When the money and the deadline match, a market crash is an inconvenience, not a catastrophe."

    // MARK: State

    @State private var stage = 0                 // 0, 1 active · 2 = done
    @State private var goalIndex = 0
    @State private var placed: [Int] = [0, 0, 0] // goals resting on each rung
    @State private var shake: CGFloat = 0
    @State private var hint: String? = nil
    @State private var stage1Fired = false
    @State private var allFired = false
    @StateObject private var choreo = ChoreoBag()

    private var accent: Color { context.accent }
    private var fg: Color { context.fg }
    private var stageTransition: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 8))
    }
    private var cardTransition: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .offset(y: -10))
    }

    private var goals: [Goal] { stage == 0 ? Self.round1 : Self.round2 }

    // MARK: - Body

    var body: some View {
        ExploreCanvasChrome(accent: accent, fg: fg, isDark: context.isDark, succeeded: stage >= 2) {
            VStack(alignment: .leading, spacing: 16) {
                header

                if stage < 2 {
                    Text(stage == 0
                         ? "Tap the rung where each goal's money should live. Wrong rung, real consequence."
                         : "Round two — trickier deadlines. Same rule: the deadline picks the rung.")
                        .font(EcilyDesign.Fonts.display(14, weight: .medium))
                        .foregroundColor(fg.opacity(0.7))
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .id("rl-instruction-\(stage)")
                        .transition(stageTransition)
                }

                switch stage {
                case 0:
                    roundStage.transition(stageTransition)
                case 1:
                    StageInsight(text: Self.insight1, fg: fg)
                    roundStage.transition(stageTransition)
                default:
                    StageInsight(text: Self.insight2, fg: fg)
                    finalLadder.transition(stageTransition)
                }
            }
            .animation(EcilyMotion.flow, value: stage)
        }
        .onDisappear { choreo.cancelAll() }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            capLabel("MATCH THE MONEY", size: 10, tracking: 1.8, color: accent)
            Spacer()
            capLabel(stage >= 2 ? "LADDER COMPLETE" : "ROUND \(stage + 1) OF 2",
                     size: 10, tracking: 1.2, color: fg.opacity(0.4))
                .contentTransition(.numericText())
        }
    }

    // MARK: - Round Stage

    private var roundStage: some View {
        VStack(alignment: .leading, spacing: 14) {
            ZStack {
                ForEach((goalIndex..<min(goalIndex + 2, goals.count)).reversed(), id: \.self) { i in
                    goalCard(goals[i], depth: i - goalIndex)
                        .transition(cardTransition)
                }
            }
            .padding(.bottom, 14)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(goalIndex < goals.count
                ? "Current goal: \(goals[goalIndex].title), \(goals[goalIndex].amount)"
                : "All goals placed")

            if let hint {
                Text(hint)
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity)
                    .accessibilityElement(children: .combine)
            }

            ladder
        }
    }

    private func goalCard(_ goal: Goal, depth: Int) -> some View {
        HStack(spacing: 12) {
            Image(systemName: goal.icon)
                .font(EcilyDesign.Fonts.sans(16, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 36, height: 36)
                .background(RoundedRectangle(cornerRadius: 10).fill(accent.opacity(0.12)))
            Text(goal.title)
                .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                .foregroundColor(fg)
            Spacer()
            Text(goal.amount)
                .font(EcilyDesign.Fonts.mono(15, weight: .bold))
                .foregroundColor(fg)
        }
        .opacity(depth == 0 ? 1 : 0)
        .padding(.horizontal, 14)
        .frame(height: 64)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(context.isDark
                      ? Color.white.opacity(depth == 0 ? 0.10 : 0.05)
                      : Color.white.opacity(depth == 0 ? 0.96 : 0.65))
                .overlay(RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(fg.opacity(depth == 0 ? 0.14 : 0.07), lineWidth: 1))
        )
        .shadow(color: accent.opacity(depth == 0 ? 0.14 : 0), radius: 10, y: 5)
        .offset(y: CGFloat(depth) * 9)
        .scaleEffect(1 - CGFloat(depth) * 0.03, anchor: .top)
        .opacity(depth == 0 ? 1 : 0.55)
        .modifier(LadderShakeEffect(animatableData: depth == 0 ? shake : 0))
    }

    // MARK: - The Ladder

    private var ladder: some View {
        VStack(spacing: 8) {
            // Top rung = most growth, most risk; reads as a ladder.
            ForEach([Rung.index, Rung.hysa, Rung.checking], id: \.rawValue) { rung in
                rungButton(rung)
            }
        }
    }

    private func rungButton(_ rung: Rung) -> some View {
        let count = placed[rung.rawValue]
        let done = goalIndex >= goals.count

        return Button {
            handlePlacement(rung)
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    capLabel(rung.label, size: 11, tracking: 1.5, color: rungColor(rung))
                    capLabel(rung.sub.uppercased(), size: 8, tracking: 1.0, color: fg.opacity(0.4))
                }
                Spacer()
                HStack(spacing: 4) {
                    ForEach(0..<count, id: \.self) { _ in
                        Image(systemName: "checkmark.circle.fill")
                            .font(EcilyDesign.Fonts.sans(13, weight: .semibold))
                            .foregroundStyle(EcilyDesign.Colors.success)
                    }
                }
                riskMeter(rung)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(rungColor(rung).opacity(0.08))
                    .overlay(RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(rungColor(rung).opacity(0.35), lineWidth: 1))
            )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(done)
        .accessibilityLabel("\(rung.label) rung, \(rung.sub), \(count) goals placed")
    }

    private func rungColor(_ rung: Rung) -> Color {
        switch rung {
        case .checking: accent
        case .hysa: EcilyDesign.Colors.success
        case .index: EcilyDesign.Colors.warning
        }
    }

    private func riskMeter(_ rung: Rung) -> some View {
        HStack(spacing: 2) {
            ForEach(0..<3, id: \.self) { i in
                Capsule()
                    .fill(i <= rung.rawValue ? rungColor(rung) : fg.opacity(0.12))
                    .frame(width: 4, height: 6 + CGFloat(i) * 4)
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: - Placement

    private func handlePlacement(_ rung: Rung) {
        guard goalIndex < goals.count, !allFired else { return }
        let goal = goals[goalIndex]
        if rung == goal.answer {
            Haptics.tap()
            withAnimation(EcilyMotion.snap) {
                placed[rung.rawValue] += 1
                hint = nil
                goalIndex += 1
            }
            if goalIndex == goals.count { completeRound() }
        } else {
            Haptics.error()
            if !context.reduceMotion {
                withAnimation(.easeOut(duration: 0.45)) { shake += 1 }
            }
            withAnimation(EcilyMotion.snap) { hint = goal.whyNot[rung] }
        }
    }

    private func completeRound() {
        if stage == 0 {
            guard !stage1Fired else { return }
            stage1Fired = true
            Haptics.success()
            context.onStageComplete(0)
            choreo.run(after: 1.1) {
                withAnimation(EcilyMotion.flow) {
                    stage = 1
                    goalIndex = 0
                    placed = [0, 0, 0]
                }
            }
        } else {
            guard !allFired else { return }
            allFired = true
            Haptics.success()
            choreo.run(after: 0.5) {
                withAnimation(EcilyMotion.flow) { stage = 2 }
                context.onAllComplete()
            }
        }
    }

    // MARK: - Final Ladder Summary

    private var finalLadder: some View {
        VStack(spacing: 8) {
            summaryRow(rung: .index, names: ["Retirement", "House fund"])
            summaryRow(rung: .hysa, names: ["Car", "Emergency fund", "Spring break"])
            summaryRow(rung: .checking, names: ["Concert"])
        }
    }

    private func summaryRow(rung: Rung, names: [String]) -> some View {
        HStack(spacing: 10) {
            capLabel(rung.label, size: 10, tracking: 1.2, color: rungColor(rung))
                .frame(width: 96, alignment: .leading)
            Text(names.joined(separator: " · "))
                .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                .foregroundColor(fg.opacity(0.75))
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 12).fill(rungColor(rung).opacity(0.08)))
        .accessibilityElement(children: .combine)
    }

    // MARK: - Helpers

    private func capLabel(_ text: String, size: CGFloat, tracking: CGFloat, color: Color) -> some View {
        Text(text)
            .font(EcilyDesign.Fonts.mono(size, weight: .black))
            .tracking(tracking)
            .foregroundColor(color)
    }
}
