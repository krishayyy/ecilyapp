//
//  BudgetBuilderCanvas.swift
//  ecily
//
//  bc_03 "Your First Budget (50/30/20)" — BUILD THE BUDGET.
//  Stage 1 sorts real expenses into buckets, stage 2 drags the $500 bar into
//  the 50/30/20 shape, stage 3 routes surprise expenses to the right pocket.
//

import SwiftUI

// MARK: - Shake Effect

/// Horizontal wrong-answer wobble — each wrong tap replays the full sine sweep.
private struct BudgetShakeEffect: GeometryEffect {
    var animatableData: CGFloat
    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 7 * sin(animatableData * .pi * 6), y: 0))
    }
}

// MARK: - Budget Builder Canvas

struct BudgetBuilderCanvas: View {
    let context: BespokeCanvasContext

    // MARK: Model

    private enum Bucket: Int, CaseIterable, Hashable {
        case needs, wants, savings
        var label: String {
            switch self {
            case .needs: "NEEDS"
            case .wants: "WANTS"
            case .savings: "SAVINGS"
            }
        }
    }

    private struct SortItem { let name: String, icon: String, amount: Int, bucket: Bucket, wrongHint: String }
    private struct Surprise { let title: String, icon: String, amount: Int, answer: Bucket, whyNot: [Bucket: String] }

    private static let sortItems: [SortItem] = [
        .init(name: "Phone bill", icon: "iphone", amount: 40, bucket: .needs, wrongHint: "No phone, no boss texting you shifts. This one keeps tomorrow working."),
        .init(name: "Bus pass", icon: "bus.fill", amount: 45, bucket: .needs, wrongHint: "It gets you to school and work — tomorrow breaks without it."),
        .init(name: "Streaming", icon: "play.tv.fill", amount: 15, bucket: .wants, wrongHint: "Fun, not survival. Cancel it and life still runs."),
        .init(name: "Eating out", icon: "fork.knife", amount: 60, bucket: .wants, wrongHint: "Tasty, but the kitchen exists. This is today-fun money."),
        .init(name: "Concert fund", icon: "music.mic", amount: 50, bucket: .wants, wrongHint: "Pure joy — and 100% optional. That's the definition of a want.")
    ]

    private static let surprises: [Surprise] = [
        .init(title: "Phone screen cracks", icon: "iphone.slash", amount: 90, answer: .savings,
              whyNot: [.needs: "Needs money is already promised to the phone bill and bus pass — it doesn't flex.", .wants: "A cracked screen isn't fun money. A true emergency is exactly what savings is for."]),
        .init(title: "Friend's birthday", icon: "gift.fill", amount: 25, answer: .wants,
              whyNot: [.needs: "Needs money is spoken for — rent-level stuff only.", .savings: "Don't raid the emergency pocket for cake. Social life lives in wants."]),
        .init(title: "Shoes die", icon: "shoeprints.fill", amount: 55, answer: .wants,
              whyNot: [.needs: "Needs is budgeted to the dollar — it can't absorb surprises.", .savings: "Worn-out shoes are lifestyle, not catastrophe. Bend the wants pocket instead."])
    ]

    private static let insight1 = "Needs keep tomorrow working. Wants make today fun. Both are fine — the trap is not knowing which is which."
    private static let insight2 = "50/30/20 is a shape, not a law. Your needs are small now — that's the one time in life saving 20% is EASY. Lock the habit while it's cheap."
    private static let insight3 = "A budget isn't a cage — it's knowing which pocket pays when life happens. The wants pocket bends so the savings pocket doesn't break."

    // MARK: State

    @State private var stage = 0                      // 0,1,2 active · 3 = all done
    // Stage 1 — sort (sortIndex: 0..4 tappable, 5 = savings card)
    @State private var sortIndex = 0; @State private var sortedAmounts: [Int] = [0, 0, 0]
    @State private var savingsRevealed = false; @State private var sortShake: CGFloat = 0
    @State private var sortHint: String? = nil; @State private var stage1Fired = false
    // Stage 2 — shape
    @State private var needsEnd: Double = 0.17; @State private var wantsEnd: Double = 0.42
    @State private var detentA = 1; @State private var detentB = 4
    @State private var activeDivider: Int? = nil; @State private var stage2Fired = false
    // Stage 3 — survive
    @State private var eventIndex = 0; @State private var pockets: [Int] = [250, 150, 100]
    @State private var eventShake: CGFloat = 0; @State private var eventHint: String? = nil
    @State private var allFired = false

    // MARK: Body

    var body: some View {
        ExploreCanvasChrome(accent: context.accent, fg: context.fg,
                            isDark: context.isDark, succeeded: stage >= 3) {
            VStack(alignment: .leading, spacing: 18) {
                paycheckHeader
                switch stage {
                case 0:
                    sortStage.transition(stageTransition)
                case 1:
                    StageInsight(text: Self.insight1, fg: context.fg)
                    shapeStage.transition(stageTransition)
                case 2:
                    StageInsight(text: Self.insight2, fg: context.fg)
                    surviveStage.transition(stageTransition)
                default:
                    StageInsight(text: Self.insight3, fg: context.fg)
                    finalPockets.transition(stageTransition)
                }
            }
            .animation(EcilyMotion.flow, value: stage)
        }
    }

    private var stageTransition: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 8))
    }

    private var cardTransition: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .offset(y: -10))
    }

    // MARK: Shared pieces

    private var paycheckHeader: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("MONTHLY PAYCHECK")
                .font(.system(size: 10, weight: .black, design: .monospaced))
                .tracking(1.6).foregroundColor(context.fg.opacity(0.45))
            Spacer()
            Text("$500")
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .foregroundColor(context.accent)
        }
    }

    private func bucketColor(_ bucket: Bucket) -> Color {
        switch bucket {
        case .needs: context.accent
        case .wants: EcilyDesign.Colors.xpBlue
        case .savings: EcilyDesign.Colors.success
        }
    }

    private func instruction(_ text: String) -> some View {
        Text(text)
            .font(EcilyDesign.Fonts.display(14, weight: .medium))
            .foregroundColor(context.fg.opacity(0.7))
            .fixedSize(horizontal: false, vertical: true)
    }

    private func hintLine(_ text: String) -> some View {
        Text(text)
            .font(EcilyDesign.Fonts.display(12, weight: .semibold))
            .foregroundColor(EcilyDesign.Colors.error)
            .fixedSize(horizontal: false, vertical: true)
            .transition(.opacity).accessibilityElement(children: .combine)
    }

    private func stackCard(icon: String, title: String, amount: String,
                           depth: Int, shake: CGFloat) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(context.accent)
                .frame(width: 36, height: 36)
                .background(RoundedRectangle(cornerRadius: 10).fill(context.accent.opacity(0.12)))
            Text(title)
                .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                .foregroundColor(context.fg)
            Spacer()
            Text(amount)
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .foregroundColor(context.fg)
                .contentTransition(.numericText())
        }
        // Cards behind are silhouettes — upcoming titles stay hidden so the
        // stack reads as depth, not as colliding text.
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
                    .strokeBorder(context.fg.opacity(depth == 0 ? 0.14 : 0.07), lineWidth: 1))
        )
        .shadow(color: context.accent.opacity(depth == 0 ? 0.14 : 0), radius: 10, y: 5)
        .offset(y: CGFloat(depth) * 9)
        .scaleEffect(1 - CGFloat(depth) * 0.03, anchor: .top)
        .opacity(depth == 0 ? 1 : depth == 1 ? 0.55 : 0.3)
        .modifier(BudgetShakeEffect(animatableData: depth == 0 ? shake : 0))
    }

    private func bucketButton(_ bucket: Bucket, value: String,
                              disabled: Bool, action: @escaping (Bucket) -> Void) -> some View {
        Button { action(bucket) } label: {
            VStack(spacing: 3) {
                Text(bucket.label)
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .tracking(1.5)
                    .foregroundColor(bucketColor(bucket))
                Text(value)
                    .font(.system(size: 15, weight: .bold, design: .monospaced))
                    .foregroundColor(context.fg)
                    .contentTransition(.numericText())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(bucketColor(bucket).opacity(0.10))
                    .overlay(RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(bucketColor(bucket).opacity(0.35), lineWidth: 1))
            )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(disabled)
        .accessibilityLabel("\(bucket.label) bucket, \(value)")
    }

    // MARK: Stage 1 — Sort the Life

    private var sortStage: some View {
        VStack(alignment: .leading, spacing: 14) {
            instruction("Tap the bucket where each expense belongs.")
            ZStack {
                ForEach((sortIndex..<min(sortIndex + 3, 6)).reversed(), id: \.self) { i in
                    Group {
                        if i < 5 {
                            stackCard(icon: Self.sortItems[i].icon, title: Self.sortItems[i].name,
                                      amount: "$\(Self.sortItems[i].amount)",
                                      depth: i - sortIndex, shake: sortShake)
                        } else {
                            stackCard(icon: "banknote.fill", title: "Savings",
                                      amount: savingsRevealed ? "$290" : "$?",
                                      depth: i - sortIndex, shake: 0)
                        }
                    }
                    .transition(cardTransition)
                }
            }
            .padding(.bottom, 18)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(sortIndex < 5
                ? "Current expense: \(Self.sortItems[sortIndex].name), $\(Self.sortItems[sortIndex].amount)"
                : "Whatever's left becomes savings")
            if let hint = sortHint { hintLine(hint) }
            HStack(spacing: 10) {
                ForEach(Bucket.allCases, id: \.self) { bucket in
                    bucketButton(bucket, value: "$\(sortedAmounts[bucket.rawValue])",
                                 disabled: sortIndex >= 5, action: handleSort)
                }
            }
        }
    }

    private func handleSort(_ bucket: Bucket) {
        guard sortIndex < 5, !stage1Fired else { return }
        let item = Self.sortItems[sortIndex]
        if bucket == item.bucket {
            Haptics.tap()
            withAnimation(EcilyMotion.snap) {
                sortedAmounts[bucket.rawValue] += item.amount
                sortHint = nil
                sortIndex += 1
            }
            if sortIndex == 5 { resolveSavingsCard() }
        } else {
            Haptics.error()
            if !context.reduceMotion {
                withAnimation(.easeOut(duration: 0.45)) { sortShake += 1 }
            }
            withAnimation(EcilyMotion.snap) { sortHint = item.wrongHint }
        }
    }

    private func resolveSavingsCard() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            Haptics.tick()
            withAnimation(EcilyMotion.fill) {
                savingsRevealed = true
                sortedAmounts[Bucket.savings.rawValue] = 290
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { completeStage1() }
        }
    }

    private func completeStage1() {
        guard !stage1Fired else { return }
        stage1Fired = true; Haptics.success()
        withAnimation(EcilyMotion.flow) { stage = 1 }
        context.onStageComplete(0)
    }

    // MARK: Stage 2 — Hit the Shape

    private var shapeStage: some View {
        VStack(alignment: .leading, spacing: 14) {
            instruction("Drag the two dividers until your bar matches the classic 50/30/20 shape — see what it allocates.")
            shapeReference
            budgetBar
            HStack(spacing: 8) {
                ValuePill(label: "NEEDS", value: pctDollar(needsEnd),
                          color: bucketColor(.needs), fg: context.fg, isActive: activeDivider == 0)
                ValuePill(label: "WANTS", value: pctDollar(wantsEnd - needsEnd),
                          color: bucketColor(.wants), fg: context.fg, isActive: activeDivider != nil)
                ValuePill(label: "SAVINGS", value: pctDollar(1 - wantsEnd),
                          color: bucketColor(.savings), fg: context.fg, isActive: activeDivider == 1)
            }
        }
    }

    private var shapeReference: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("THE SHAPE — 50 / 30 / 20")
                .font(.system(size: 9, weight: .black, design: .monospaced))
                .tracking(1.4).foregroundColor(context.fg.opacity(0.4))
            GeometryReader { geo in
                HStack(spacing: 2) {
                    RoundedRectangle(cornerRadius: 3).fill(bucketColor(.needs).opacity(0.3)).frame(width: geo.size.width * 0.5)
                    RoundedRectangle(cornerRadius: 3).fill(bucketColor(.wants).opacity(0.3)).frame(width: geo.size.width * 0.3)
                    RoundedRectangle(cornerRadius: 3).fill(bucketColor(.savings).opacity(0.3))
                }
            }
            .frame(height: 8)
        }
        .accessibilityHidden(true)
    }

    private func pctDollar(_ fraction: Double) -> String {
        "\(Int((fraction * 100).rounded()))% $\(Int((fraction * 100).rounded()) * 5)"
    }

    private var budgetBar: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .leading) {
                HStack(spacing: 0) {
                    barSegment(.needs).frame(width: w * needsEnd)
                    barSegment(.wants).frame(width: w * (wantsEnd - needsEnd))
                    barSegment(.savings)
                }
                .clipShape(RoundedRectangle(cornerRadius: 14))
                targetTick(x: w * 0.5, h: h)
                targetTick(x: w * 0.8, h: h)
                dividerHandle(h: h)
                    .position(x: w * needsEnd, y: h / 2)
                    .accessibilityElement()
                    .accessibilityLabel("Needs and wants divider")
                    .accessibilityValue("Needs \(Int((needsEnd * 100).rounded())) percent")
                    .accessibilityAdjustableAction { direction in
                        let step = direction == .increment ? 0.02 : -0.02
                        needsEnd = min(max(needsEnd + step, 0.06), wantsEnd - 0.08)
                        checkShape()
                    }
                dividerHandle(h: h)
                    .position(x: w * wantsEnd, y: h / 2)
                    .accessibilityElement()
                    .accessibilityLabel("Wants and savings divider")
                    .accessibilityValue("Savings \(Int(((1 - wantsEnd) * 100).rounded())) percent")
                    .accessibilityAdjustableAction { direction in
                        let step = direction == .increment ? 0.02 : -0.02
                        wantsEnd = min(max(wantsEnd + step, needsEnd + 0.08), 0.96)
                        checkShape()
                    }
            }
            .contentShape(Rectangle())
            .gesture(barDrag(width: w))
        }
        .frame(height: 56)
    }

    private func barSegment(_ bucket: Bucket) -> some View {
        Rectangle().fill(LinearGradient(
            colors: [bucketColor(bucket).opacity(0.85), bucketColor(bucket).opacity(0.55)],
            startPoint: .top, endPoint: .bottom))
    }

    private func targetTick(x: CGFloat, h: CGFloat) -> some View {
        Rectangle()
            .fill(context.fg.opacity(0.35)).frame(width: 1.5, height: h + 10)
            .position(x: x, y: h / 2)
            .allowsHitTesting(false).accessibilityHidden(true)
    }

    private func dividerHandle(h: CGFloat) -> some View {
        Capsule()
            .fill(.white).frame(width: 6, height: h - 12)
            .shadow(color: .black.opacity(0.3), radius: 4, y: 1)
            .frame(width: 44, height: h).contentShape(Rectangle())
    }

    private func barDrag(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { drag in
                guard !stage2Fired else { return }
                let t = min(max(drag.location.x / width, 0), 1)
                if activeDivider == nil {
                    activeDivider = abs(t - needsEnd) <= abs(t - wantsEnd) ? 0 : 1
                }
                if activeDivider == 0 {
                    needsEnd = min(max(t, 0.06), wantsEnd - 0.08)
                    tickDetent(&detentA, needsEnd)
                } else {
                    wantsEnd = min(max(t, needsEnd + 0.08), 0.96)
                    tickDetent(&detentB, wantsEnd)
                }
                checkShape()
            }
            .onEnded { _ in activeDivider = nil }
    }

    private func tickDetent(_ last: inout Int, _ value: Double) {
        let detent = Int(value * 10)   // a tick every 10% of the bar
        if detent != last { last = detent; Haptics.tick() }
    }

    private func checkShape() {
        guard !stage2Fired else { return }
        let needsPct = needsEnd * 100
        let wantsPct = (wantsEnd - needsEnd) * 100
        let savingsPct = (1 - wantsEnd) * 100
        guard abs(needsPct - 50) <= 4, abs(wantsPct - 30) <= 4, abs(savingsPct - 20) <= 4
        else { return }
        stage2Fired = true
        activeDivider = nil
        Haptics.success()
        withAnimation(EcilyMotion.fill) {
            needsEnd = 0.5
            wantsEnd = 0.8
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(EcilyMotion.flow) { stage = 2 }
            context.onStageComplete(1)
        }
    }

    // MARK: Stage 3 — Survive the Month

    private var surviveStage: some View {
        VStack(alignment: .leading, spacing: 14) {
            instruction("Life happened. Tap the pocket that should pay for each surprise.")
            ZStack {
                ForEach((eventIndex..<min(eventIndex + 2, Self.surprises.count)).reversed(),
                        id: \.self) { i in
                    stackCard(icon: Self.surprises[i].icon, title: Self.surprises[i].title,
                              amount: "−$\(Self.surprises[i].amount)",
                              depth: i - eventIndex, shake: eventShake)
                        .transition(cardTransition)
                }
            }
            .padding(.bottom, 12)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(eventIndex < Self.surprises.count
                ? "Surprise: \(Self.surprises[eventIndex].title), $\(Self.surprises[eventIndex].amount)"
                : "All surprises handled")
            if let hint = eventHint { hintLine(hint) }
            HStack(spacing: 10) {
                ForEach(Bucket.allCases, id: \.self) { bucket in
                    bucketButton(bucket, value: "$\(pockets[bucket.rawValue])",
                                 disabled: eventIndex >= Self.surprises.count, action: handleEvent)
                }
            }
        }
    }

    private func handleEvent(_ bucket: Bucket) {
        guard eventIndex < Self.surprises.count, !allFired else { return }
        let surprise = Self.surprises[eventIndex]
        if bucket == surprise.answer {
            Haptics.tap()
            withAnimation(EcilyMotion.snap) {
                pockets[bucket.rawValue] -= surprise.amount
                eventHint = nil
                eventIndex += 1
            }
            if eventIndex == Self.surprises.count { completeAll() }
        } else {
            Haptics.error()
            if !context.reduceMotion {
                withAnimation(.easeOut(duration: 0.45)) { eventShake += 1 }
            }
            withAnimation(EcilyMotion.snap) { eventHint = surprise.whyNot[bucket] }
        }
    }

    private func completeAll() {
        guard !allFired else { return }
        allFired = true; Haptics.success()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(EcilyMotion.flow) { stage = 3 }
            context.onAllComplete()
        }
    }

    // MARK: Final summary

    private var finalPockets: some View {
        HStack(spacing: 8) {
            ForEach(Bucket.allCases, id: \.self) { bucket in
                ValuePill(label: "\(bucket.label) LEFT", value: "$\(pockets[bucket.rawValue])",
                          color: bucketColor(bucket), fg: context.fg)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
