// BudgetCityGames.swift
// ecily — Handcrafted games for Budget City episodes 1–4.
// Each game teaches one financial truth through play, not text.

import SwiftUI

// MARK: - Swipe Card Item

private struct SwipeItem: Identifiable {
    let id = UUID()
    let icon: String
    let name: String
    let amount: String
    let isNeed: Bool
    // Shown briefly after a wrong swipe — one plain sentence explaining the concept.
    let whyExplanation: String
}

// Mix of clear needs, clear wants, and genuinely debatable items teens actually argue about.
private let swipeItems: [SwipeItem] = [
    SwipeItem(icon: "house.fill",          name: "Rent",              amount: "$650", isNeed: true,
              whyExplanation: "Shelter is non-negotiable — miss rent and everything else falls apart."),
    SwipeItem(icon: "cart.fill",           name: "Groceries",         amount: "$80",  isNeed: true,
              whyExplanation: "Food is a need. Cooking at home is the cheapest way to meet it."),
    SwipeItem(icon: "cross.case.fill",     name: "Prescriptions",     amount: "$30",  isNeed: true,
              whyExplanation: "Prescribed medication isn't optional — skipping it has real consequences."),
    SwipeItem(icon: "bolt.fill",           name: "Electric Bill",     amount: "$60",  isNeed: true,
              whyExplanation: "You can't live without power. Utilities are a basic need."),
    // These two trip people up — both are needs, but feel optional at first glance
    SwipeItem(icon: "wifi",                name: "Home Internet",     amount: "$50",  isNeed: true,
              whyExplanation: "Job applications, school, emergencies — internet is a modern basic need."),
    SwipeItem(icon: "phone.fill",          name: "Basic Phone Plan",  amount: "$35",  isNeed: true,
              whyExplanation: "A phone for emergencies and work calls is a need. The latest model isn't."),
    // Clear wants
    SwipeItem(icon: "headphones",          name: "AirPods Pro",       amount: "$249", isNeed: false,
              whyExplanation: "You can hear music without $249 earbuds — that's the definition of a want."),
    SwipeItem(icon: "play.rectangle.fill", name: "Streaming Bundle",  amount: "$24",  isNeed: false,
              whyExplanation: "Entertainment is a want — the library has free movies, music, and books."),
    // Gray areas that force real thinking
    SwipeItem(icon: "figure.run",          name: "Gym Membership",    amount: "$35",  isNeed: false,
              whyExplanation: "Exercise matters, but parks and YouTube workouts are free. Not a need yet."),
    SwipeItem(icon: "bag.fill",            name: "DoorDash DashPass", amount: "$10",  isNeed: false,
              whyExplanation: "A delivery discount subscription is pure convenience — textbook want."),
]

// MARK: - Game 1: Wants vs Needs Swipe (bc_apartment)

struct WantsNeedsSwipeGame: View {
    let accent: Color
    let startingBalance: Double
    let onResult: (Bool, Double) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var deck: [SwipeItem] = []
    @State private var currentIndex = 0
    @State private var dragX: CGFloat = 0
    @State private var sortedCorrect = 0
    @State private var rentCorrect = false
    @State private var showSummary = false
    @State private var appeared = false
    @State private var swipeResult: Bool? = nil
    @State private var liveBalance: Double = 0
    @State private var wrongExplanation: String? = nil
    @State private var advanceTask: Task<Void, Never>? = nil

    private let wrongPenalty: Double = 15

    private var isDark: Bool         { colorScheme == .dark }
    private var tp: Color            { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var ts: Color            { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }
    private var dragPct: CGFloat     { dragX / 120 }    // –1 to 1

    var body: some View {
        VStack(spacing: 0) {
            header
            balancePill.padding(.top, 10)
            progressDots.padding(.top, 10)
            Spacer()

            ZStack {
                // Depth cards
                if currentIndex + 2 < deck.count {
                    swipeCard(deck[currentIndex + 2], active: false)
                        .scaleEffect(0.91).offset(y: 16).opacity(0.45)
                }
                if currentIndex + 1 < deck.count {
                    swipeCard(deck[currentIndex + 1], active: false)
                        .scaleEffect(0.96).offset(y: 8).opacity(0.70)
                }
                // Active card
                if currentIndex < deck.count && !showSummary {
                    swipeCard(deck[currentIndex], active: true)
                        .offset(x: dragX)
                        .rotationEffect(.degrees(Double(dragX / 22)))
                        .gesture(swipeDrag)
                        .overlay(swipeDirectionLabel)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(deck[currentIndex].name), \(deck[currentIndex].amount)")
                        .accessibilityValue("Item \(currentIndex + 1) of \(deck.count)")
                        .accessibilityHint("Sort this item as a need or a want")
                        .accessibilityAction(named: "Sort as Need") { commitSwipe(true) }
                        .accessibilityAction(named: "Sort as Want") { commitSwipe(false) }
                }
                if showSummary {
                    summaryOverlay
                        .transition(.opacity.combined(with: .offset(y: -10)))
                }
            }
            .frame(height: 295)
            .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 20)
            .animation(.spring(response: 0.45, dampingFraction: 0.82), value: appeared)

            if !showSummary {
                sortButtons
                    .padding(.horizontal, 40)
                    .padding(.top, EcilyDesign.Spacing.md)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.30).delay(0.22), value: appeared)
            }

            if let explanation = wrongExplanation {
                Text(explanation)
                    .font(EcilyDesign.Typography.label(.medium))
                    .foregroundStyle(EcilyDesign.Colors.error.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
                    .transition(.opacity.combined(with: .offset(y: 4)))
                    .animation(.spring(response: 0.38, dampingFraction: 0.82), value: wrongExplanation)
            }

            Spacer()
            directionHints.padding(.horizontal, 40).padding(.bottom, 60)
                .opacity(appeared ? 1 : 0)
                .animation(.easeOut(duration: 0.30).delay(0.22), value: appeared)
        }
        .onAppear {
            deck = swipeItems.shuffled()
            liveBalance = startingBalance
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.12)) { appeared = true }
        }
        .onDisappear { advanceTask?.cancel() }
    }

    private var header: some View {
        VStack(spacing: 5) {
            Text("NEEDS vs WANTS")
                .font(EcilyDesign.Typography.caption(.black)).tracking(3.2)
                .foregroundStyle(accent.opacity(0.75))
            Text("Swipe right for NEED · left for WANT")
                .font(EcilyDesign.Fonts.body(14, weight: .medium))
                .foregroundStyle(ts)
        }.padding(.top, 88)
    }

    private var balancePill: some View {
        let isHurt = liveBalance < startingBalance
        return HStack(spacing: 5) {
            Image(systemName: isHurt ? "exclamationmark.triangle.fill" : "dollarsign.circle.fill")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(isHurt ? EcilyDesign.Colors.error : EcilyDesign.Colors.wallStreetGreen)
            Text(EcilyFormat.currency(liveBalance))
                .font(EcilyDesign.Fonts.mono(13, weight: .black))
                .foregroundStyle(isHurt ? EcilyDesign.Colors.error : tp)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.35, dampingFraction: 0.80), value: liveBalance)
            if isHurt {
                Text("−\(EcilyFormat.currency(startingBalance - liveBalance))")
                    .font(EcilyDesign.Fonts.mono(11, weight: .semibold))
                    .foregroundStyle(EcilyDesign.Colors.error.opacity(0.65))
                    .transition(.opacity.combined(with: .offset(x: 6)))
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 8)
        .background(
            Capsule()
                .fill(isHurt
                      ? EcilyDesign.Colors.error.opacity(isDark ? 0.12 : 0.07)
                      : EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.10 : 0.06))
                .overlay(Capsule().stroke(
                    isHurt ? EcilyDesign.Colors.error.opacity(0.25) : EcilyDesign.Colors.wallStreetGreen.opacity(0.20),
                    lineWidth: 1))
        )
        .animation(.spring(response: 0.35, dampingFraction: 0.80), value: isHurt)
        .opacity(appeared ? 1 : 0)
        .animation(.easeOut(duration: 0.28).delay(0.18), value: appeared)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Balance")
        .accessibilityValue(EcilyFormat.currency(liveBalance))
    }

    private var progressDots: some View {
        HStack(spacing: 8) {
            ForEach(0..<deck.count, id: \.self) { i in
                Circle()
                    .fill(i < currentIndex ? accent : (isDark ? Color.white.opacity(0.15) : Color.black.opacity(0.12)))
                    .frame(width: 7, height: 7)
                    .animation(.spring(response: 0.28), value: currentIndex)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Progress")
        .accessibilityValue("\(min(currentIndex, deck.count)) of \(deck.count) sorted")
    }

    @ViewBuilder
    private func swipeCard(_ item: SwipeItem, active: Bool) -> some View {
        let feedbackColor: Color = {
            guard active, let r = swipeResult else { return .clear }
            return r ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
        }()

        ZStack {
            VStack(spacing: 16) {
                Image(systemName: item.icon)
                    .font(.system(size: 46, weight: .semibold))
                    .foregroundStyle(active && swipeResult != nil ? feedbackColor : accent)
                    .symbolRenderingMode(.hierarchical)
                    .animation(.easeOut(duration: 0.15), value: swipeResult != nil)
                Text(item.name)
                    .font(EcilyDesign.Fonts.body(21, weight: .bold))
                    .foregroundStyle(tp).multilineTextAlignment(.center)
                Text(item.amount)
                    .font(EcilyDesign.Fonts.mono(32, weight: .black))
                    .foregroundStyle(tp)
            }
            .opacity(active && swipeResult != nil ? 0.35 : 1)
            .animation(.easeOut(duration: 0.15), value: swipeResult != nil)

            // Feedback overlay — flashes briefly on commit
            if active, let result = swipeResult {
                VStack(spacing: 8) {
                    Image(systemName: result ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 44, weight: .bold))
                        .foregroundStyle(result ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                    Text(result ? "CORRECT" : "WRONG")
                        .font(EcilyDesign.Fonts.body(14, weight: .black))
                        .tracking(3.0)
                        .foregroundStyle(result ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                }
                .transition(.opacity.combined(with: .scale(scale: 0.80)))
            }
        }
        .frame(width: 278, height: 268)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(isDark ? Color.white.opacity(0.07) : Color.white.opacity(0.92))
                .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(
                        active && swipeResult != nil ? feedbackColor.opacity(0.55) : EcilyDesign.Colors.adaptiveBorder(colorScheme),
                        lineWidth: active && swipeResult != nil ? 2.5 : 1))
                .shadow(color: active ? (swipeResult != nil ? feedbackColor.opacity(0.22) : accent.opacity(isDark ? 0.18 : 0.10)) : .clear, radius: 22, y: 8)
        )
        .animation(.spring(response: 0.22, dampingFraction: 0.85), value: swipeResult != nil)
    }

    @ViewBuilder
    private var swipeDirectionLabel: some View {
        HStack {
            if dragPct < -0.22 {
                dirLabel("WANT", EcilyDesign.Colors.error, min(1, (-dragPct - 0.22) * 3.5))
                    .padding(.leading, 18)
            }
            Spacer()
            if dragPct > 0.22 {
                dirLabel("NEED", EcilyDesign.Colors.wallStreetGreen, min(1, (dragPct - 0.22) * 3.5))
                    .padding(.trailing, 18)
            }
        }
    }

    private func dirLabel(_ text: String, _ col: Color, _ opacity: Double) -> some View {
        Text(text)
            .font(EcilyDesign.Typography.headline(.black)).tracking(2.5)
            .foregroundStyle(col)
            .padding(.horizontal, 12).padding(.vertical, 7)
            .background(RoundedRectangle(cornerRadius: 9).fill(col.opacity(0.14))
                .overlay(RoundedRectangle(cornerRadius: 9).stroke(col.opacity(0.35), lineWidth: 1.5)))
            .opacity(opacity)
    }

    private var summaryOverlay: some View {
        let passed = sortedCorrect >= 6 && rentCorrect
        let resultColor = passed ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
        let lost = startingBalance - liveBalance
        return VStack(spacing: 10) {
            Image(systemName: passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 38, weight: .bold))
                .foregroundStyle(resultColor)
            Text("\(sortedCorrect)/\(deck.count)")
                .font(EcilyDesign.Fonts.mono(48, weight: .black))
                .foregroundStyle(resultColor)
            Text(passed ? "NEEDS BEFORE WANTS" : (!rentCorrect ? "RENT IS ALWAYS A NEED" : "KEEP PRACTICING"))
                .font(EcilyDesign.Typography.caption(.black)).tracking(2.5)
                .foregroundStyle(ts)
            if lost > 0 {
                Text("Misclicks cost you \(EcilyFormat.currency(lost)) this round.")
                    .font(EcilyDesign.Typography.caption(.medium))
                    .foregroundStyle(EcilyDesign.Colors.error.opacity(0.70))
            }
        }
    }

    private var directionHints: some View {
        HStack {
            HStack(spacing: 5) {
                Image(systemName: "arrow.left").font(.system(size: 12, weight: .bold))
                Text("WANT").font(EcilyDesign.Fonts.body(12, weight: .black)).tracking(1.5)
            }.foregroundStyle(EcilyDesign.Colors.error.opacity(0.65))
            Spacer()
            HStack(spacing: 5) {
                Text("NEED").font(EcilyDesign.Fonts.body(12, weight: .black)).tracking(1.5)
                Image(systemName: "arrow.right").font(.system(size: 12, weight: .bold))
            }.foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.65))
        }
    }

    // MARK: Tap sorting — universal alternative to swiping. Same commitSwipe
    // handler as the drag gesture and the VoiceOver custom actions.

    private var sortButtons: some View {
        HStack(spacing: EcilyDesign.Spacing.md) {
            sortButton("Want", color: EcilyDesign.Colors.error, right: false)
            sortButton("Need", color: EcilyDesign.Colors.wallStreetGreen, right: true)
        }
    }

    private func sortButton(_ title: String, color: Color, right: Bool) -> some View {
        Button { commitSwipe(right) } label: {
            Text(title.uppercased())
                .font(EcilyDesign.Typography.label(.black))
                .tracking(1.5)
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(
                    Capsule()
                        .fill(color.opacity(isDark ? 0.14 : 0.09))
                        .overlay(Capsule().strokeBorder(color.opacity(0.30), lineWidth: 1))
                )
                .contentShape(Capsule())
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(currentIndex >= deck.count || swipeResult != nil || showSummary)
        .accessibilityLabel("Sort as \(title)")
        .accessibilityInputLabels([title, "Sort as \(title)"])
    }

    private var swipeDrag: some Gesture {
        DragGesture()
            .onChanged { v in dragX = v.translation.width }
            .onEnded { v in
                if abs(v.translation.width) > 80 {
                    commitSwipe(v.translation.width > 0)
                } else {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.80)) { dragX = 0 }
                }
            }
    }

    private func commitSwipe(_ right: Bool) {
        // A non-nil swipeResult means the current card is already graded and
        // waiting on the advance delay — ignore re-commits (gesture or a11y).
        guard currentIndex < deck.count, swipeResult == nil else { return }
        let item = deck[currentIndex]
        let correct = right == item.isNeed
        if item.icon == "house.fill" { rentCorrect = correct }
        if correct {
            sortedCorrect += 1
        } else {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.80)) {
                liveBalance = max(0, liveBalance - wrongPenalty)
            }
            withAnimation { wrongExplanation = item.whyExplanation }
        }

        withAnimation(.spring(response: 0.22, dampingFraction: 0.85)) { swipeResult = correct }
        UIImpactFeedbackGenerator(style: correct ? .heavy : .medium).impactOccurred()
        if !correct { UINotificationFeedbackGenerator().notificationOccurred(.error) }

        // VoiceOver: result, running score, and balance impact — one announcement,
        // identical for swipe, tap button, and custom-action commits.
        let outcome = correct
            ? "Correct. \(item.name) is a \(item.isNeed ? "need" : "want")."
            : "Incorrect. \(item.whyExplanation) Lost \(EcilyFormat.currency(wrongPenalty))."
        UIAccessibility.post(
            notification: .announcement,
            argument: "\(outcome) \(sortedCorrect) of \(currentIndex + 1) correct. Balance \(EcilyFormat.currency(liveBalance))."
        )

        // Reduce Motion: skip the card fly-off — the correct/wrong overlay and
        // the deck advance carry the feedback without spatial movement.
        if !reduceMotion {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.82).delay(0.20)) {
                dragX = right ? 520 : -520
            }
        }

        advanceTask?.cancel()
        let delayMs = correct ? 550 : 1400
        advanceTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(delayMs))
            guard !Task.isCancelled else { return }
            swipeResult = nil
            dragX = 0
            withAnimation { wrongExplanation = nil }
            currentIndex += 1
            if currentIndex >= deck.count {
                withAnimation { showSummary = true }
                let passed = sortedCorrect >= 6 && rentCorrect
                UIAccessibility.post(
                    notification: .announcement,
                    argument: "Round complete. \(sortedCorrect) of \(deck.count) correct. \(passed ? "Passed — needs before wants." : "Not passed — keep practicing.")"
                )
                let quality = min(1.0, max(0.0, Double(sortedCorrect) / Double(deck.count)))
                try? await Task.sleep(for: .milliseconds(1800))
                guard !Task.isCancelled else { return }
                onResult(passed, quality)
            }
        }
    }
}

// MARK: - Game 2: Three Jars — Pay Yourself First (bc_bank)

struct ThreeJarsGame: View {
    let accent: Color
    let onResult: (Bool, Double) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var savePct: Double = 0.05      // savings as a fraction of the whole paycheck
    @State private var billsPct: Double = 0.50     // bills   as a fraction of the whole paycheck
    @State private var appeared = false
    @State private var dragging = false
    @State private var startSave: Double = 0.05
    @State private var startBills: Double = 0.50
    @State private var lastFeedbackPct: Double = -1

    private let jarHeight: CGFloat = 140

    private var isDark: Bool { colorScheme == .dark }
    private var tp: Color    { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var ts: Color    { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }

    // $300/week × biweekly = $600 gross; ~$480 net after 12% federal + 7.65% FICA
    // Consistent with bc_jobcenter's $15/hr × 20hr/week paycheck story.
    private let paycheck: Double = 480
    private var funPct: Double     { max(0, 1 - billsPct - savePct) }
    private var bills: Double      { paycheck * billsPct }
    private var savingsAmt: Double { paycheck * savePct }
    private var funAmt: Double     { paycheck * funPct }
    private var tenYear: Double    { savingsAmt * pow(1.07, 10) }
    private var isPassing: Bool    { savePct >= 0.20 }

    private enum JarKind { case bills, fun, savings }

    // All three jars are draggable and always sum to one full paycheck.
    // Dragging BILLS or SAVINGS pulls from FUN; dragging FUN trades against SAVINGS.
    private func applyDrag(_ kind: JarKind, translationHeight: CGFloat) {
        if !dragging { dragging = true; startBills = billsPct; startSave = savePct }
        let delta = Double(-translationHeight / 160)   // full jar travel ≈ 100% of the paycheck
        switch kind {
        case .savings:
            savePct = min(1 - billsPct, max(0, startSave + delta))
        case .bills:
            billsPct = min(1 - savePct, max(0, startBills + delta))
        case .fun:
            let startFun = max(0, 1 - startBills - startSave)
            let newFun = min(1 - billsPct, max(0, startFun + delta))
            savePct = min(1, max(0, 1 - billsPct - newFun))
        }
        let feedbackVal: Double = (kind == .bills) ? billsPct : (kind == .fun ? funPct : savePct)
        let rounded = (feedbackVal * 10).rounded() / 10
        if rounded != lastFeedbackPct {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            lastFeedbackPct = rounded
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 5) {
                Text("PAY YOURSELF FIRST")
                    .font(EcilyDesign.Typography.caption(.black)).tracking(3.0)
                    .foregroundStyle(accent.opacity(0.75))
                Text("Biweekly net: $480. Drag a jar or tap − and + — pay SAVINGS first.")
                    .font(EcilyDesign.Fonts.body(14, weight: .medium))
                    .foregroundStyle(ts).multilineTextAlignment(.center).padding(.horizontal, 32)
            }.padding(.top, 88)

            Spacer()

            // Jars — all three are draggable; they always sum to one paycheck
            HStack(alignment: .bottom, spacing: 16) {
                jar("BILLS", "$\(Int(bills))", "doc.text.fill", EcilyDesign.Colors.error, billsPct,
                    kind: .bills, draggable: true)
                jar("FUN", "$\(Int(funAmt))", "gamecontroller.fill", EcilyDesign.Colors.warning,
                    funPct, kind: .fun, draggable: true)
                jar("SAVINGS", "$\(Int(savingsAmt))", "banknote.fill", EcilyDesign.Colors.wallStreetGreen,
                    savePct, kind: .savings, draggable: true)
            }
            .padding(.horizontal, 32)
            .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 18)
            .animation(.spring(response: 0.45, dampingFraction: 0.82), value: appeared)

            if savingsAmt > 0 {
                VStack(spacing: 4) {
                    Text("IN 10 YEARS AT 7%")
                        .font(EcilyDesign.Fonts.body(10, weight: .black)).tracking(2.2)
                        .foregroundStyle(ts)
                    Text("$\(Int(tenYear))")
                        .font(EcilyDesign.Fonts.mono(28, weight: .black))
                        .foregroundStyle(isPassing ? EcilyDesign.Colors.wallStreetGreen : ts)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.35, dampingFraction: 0.80), value: tenYear)
                    Text(MoneyTranslator.equivalent(tenYear))
                        .font(EcilyDesign.Typography.caption(.medium))
                        .foregroundStyle(ts.opacity(0.60))
                        .animation(.spring(response: 0.35, dampingFraction: 0.80), value: tenYear)
                }
                .padding(.top, 20)
                .transition(.opacity.combined(with: .offset(y: 6)))
                .animation(.spring(response: 0.42, dampingFraction: 0.82), value: savingsAmt)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Compound growth")
                .accessibilityValue("$\(Int(tenYear)) in 10 years at 7 percent")
            }

            Spacer()

            VStack(spacing: 6) {
                Text(savePct >= 0.30 ? "That's aggressive. It compounds fast." :
                     savePct >= 0.20 ? "Now you're protecting yourself." :
                     savePct >= 0.10 ? "Getting there. Watch the 10-year number." :
                     "Raise SAVINGS — drag the jar or tap plus.")
                    .font(EcilyDesign.Fonts.body(12, weight: savePct >= 0.20 ? .black : .medium))
                    .foregroundStyle(isPassing ? EcilyDesign.Colors.wallStreetGreen : ts)
                    .tracking(isPassing ? 1.5 : 0)
                    .animation(.easeOut(duration: 0.20), value: savePct)
                if savePct < 0.20 {
                    Text("20% RULE: Advisors say save at least 20% of every take-home paycheck.")
                        .font(EcilyDesign.Typography.caption(.medium))
                        .foregroundStyle(ts.opacity(0.65))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .transition(.opacity)
                }
            }
            .padding(.top, 8)
            .animation(.easeOut(duration: 0.20), value: savePct < 0.20)

            Button { onResult(isPassing, savePct) } label: {
                Text(savePct < 0.10 ? "RAISE SAVINGS HIGHER" : "LOCK IT IN")
                    .font(EcilyDesign.Typography.body(.black)).tracking(2.2)
                    .foregroundColor(isPassing ? .black : tp)
                    .padding(.horizontal, 52).padding(.vertical, 18)
                    .background(Capsule()
                        .fill(isPassing ? accent : EcilyDesign.Colors.adaptiveCardFill(colorScheme))
                        .overlay(Capsule().strokeBorder(isPassing ? .clear : EcilyDesign.Colors.adaptiveBorder(colorScheme), lineWidth: 1))
                        .shadow(color: isPassing ? accent.opacity(0.38) : .clear, radius: 18, y: 6))
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(savePct < 0.10)
            .opacity(savePct < 0.10 ? 0.42 : 1.0)
            .padding(.top, 16).padding(.bottom, 56)
            .animation(.spring(response: 0.35, dampingFraction: 0.80), value: isPassing)
            .animation(.spring(response: 0.35, dampingFraction: 0.80), value: savePct < 0.10)
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.12)) { appeared = true }
        }
    }

    private func jar(_ label: String, _ amount: String, _ icon: String,
                     _ col: Color, _ fill: Double, kind: JarKind, draggable: Bool) -> some View {
        let fillH = CGFloat(max(0.08, fill)) * jarHeight
        let dragGesture = DragGesture(minimumDistance: 4)
            .onChanged { v in applyDrag(kind, translationHeight: v.translation.height) }
            .onEnded { _ in dragging = false }
        let highlight = kind == .savings && isPassing

        let jarStack = VStack(spacing: 8) {
            if draggable {
                HStack(spacing: 3) {
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(col.opacity(0.55))
                    Text("DRAG")
                        .font(EcilyDesign.Fonts.body(9, weight: .black))
                        .foregroundStyle(col.opacity(0.55))
                        .tracking(1.2)
                }
            } else {
                Color.clear.frame(height: 14)
            }
            Image(systemName: icon).font(.system(size: 18, weight: .semibold)).foregroundStyle(col)
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 12).fill(col.opacity(isDark ? 0.10 : 0.07))
                    .frame(width: 72, height: jarHeight)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(highlight ? col : col.opacity(0.25),
                                    lineWidth: highlight ? 1.5 : 1)
                    )
                RoundedRectangle(cornerRadius: 10).fill(col.opacity(isDark ? 0.55 : 0.45))
                    .frame(width: 68, height: fillH)
                    .animation(.spring(response: 0.28, dampingFraction: 0.80), value: fill)
            }
            .contentShape(Rectangle())
            .gesture(draggable ? dragGesture : nil)
            .scaleEffect(draggable ? 1.04 : 1.0)
            .animation(.spring(response: 0.30, dampingFraction: 0.80), value: highlight)
            Text(amount)
                .font(EcilyDesign.Fonts.mono(13, weight: .black)).foregroundStyle(col)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.20, dampingFraction: 0.80), value: amount)
            Text(label)
                .font(EcilyDesign.Fonts.body(10, weight: .bold)).tracking(1.5)
                .foregroundStyle(ts)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label.capitalized) jar")
        .accessibilityValue("\(pctText(fill)) — \(amount)")
        .accessibilityHint("Swipe up or down with one finger to adjust by 5 percent")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: nudge(kind, up: true)
            case .decrement: nudge(kind, up: false)
            @unknown default: break
            }
        }

        // Jar + always-visible − / + steppers — the universal alternative to
        // dragging. Drag, adjustable action, and buttons share one mutation path.
        return VStack(spacing: EcilyDesign.Spacing.sm) {
            jarStack
            HStack(spacing: EcilyDesign.Spacing.sm) {
                stepperButton("minus", color: col, a11yLabel: "Decrease \(label.lowercased())") { nudge(kind, up: false) }
                stepperButton("plus", color: col, a11yLabel: "Increase \(label.lowercased())") { nudge(kind, up: true) }
            }
        }
    }

    // MARK: Shared allocation mutation — drag, VoiceOver adjustable actions,
    // and the − / + buttons all funnel through here.

    private func nudge(_ kind: JarKind, up: Bool) {
        let step: Double = up ? 0.05 : -0.05
        switch kind {
        case .savings:
            savePct = min(1 - billsPct, max(0, savePct + step))
        case .bills:
            billsPct = min(1 - savePct, max(0, billsPct + step))
        case .fun:
            let newFun = min(1 - billsPct, max(0, funPct + step))
            savePct = min(1, max(0, 1 - billsPct - newFun))
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        announceAllocation(changed: kind)
    }

    private func pctText(_ fraction: Double) -> String {
        "\(Int((fraction * 100).rounded())) percent"
    }

    // Announce the new value AND where the remainder now sits, so non-visual
    // users always hear the full paycheck split after every adjustment.
    private func announceAllocation(changed kind: JarKind) {
        let changedText: String
        switch kind {
        case .savings: changedText = "Savings jar, \(pctText(savePct))"
        case .bills:   changedText = "Bills jar, \(pctText(billsPct))"
        case .fun:     changedText = "Fun jar, \(pctText(funPct))"
        }
        let remainder = kind == .fun
            ? "Savings at \(pctText(savePct))."
            : "Fun money remaining, \(pctText(funPct))."
        UIAccessibility.post(notification: .announcement, argument: "\(changedText). \(remainder)")
    }

    private func stepperButton(_ symbol: String, color: Color,
                               a11yLabel: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(color)
                .frame(width: 34, height: 34)
                .background(
                    Circle()
                        .fill(color.opacity(isDark ? 0.14 : 0.09))
                        .overlay(Circle().strokeBorder(color.opacity(0.30), lineWidth: 1))
                )
                .contentShape(Circle())
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel(a11yLabel)
    }
}

// MARK: - Grocery Item Model (used by CartBuilderGame)

struct GroceryItem: Identifiable {
    let id = UUID()
    let icon: String
    let name: String
    let price: Double
    let isEssential: Bool
}

private let groceryItems: [GroceryItem] = [
    // Essentials — $28 total
    GroceryItem(icon: "leaf.fill",              name: "Eggs + Bread",       price: 7,  isEssential: true),
    GroceryItem(icon: "drop.fill",              name: "Milk + OJ",          price: 8,  isEssential: true),
    GroceryItem(icon: "fork.knife",             name: "Rice + Beans",       price: 6,  isEssential: true),
    GroceryItem(icon: "pills.fill",             name: "Ibuprofen",          price: 7,  isEssential: true),
    // Wants — any 2 blows the budget
    GroceryItem(icon: "popcorn.fill",           name: "Snack Haul",         price: 14, isEssential: false),
    GroceryItem(icon: "bolt.fill",              name: "Energy Drinks ×6",   price: 12, isEssential: false),
    GroceryItem(icon: "cup.and.saucer.fill",    name: "Starbucks Run",      price: 8,  isEssential: false),
    GroceryItem(icon: "birthday.cake.fill",     name: "Dessert Stash",      price: 10, isEssential: false),
    GroceryItem(icon: "bag.fill",               name: "Name Brand Everything", price: 15, isEssential: false),
    GroceryItem(icon: "flame.fill",             name: "Frozen Meals ×4",    price: 16, isEssential: false),
]

// MARK: - Game 3: Cart Builder — Make it Last (bc_grocery)

struct CartBuilderGame: View {
    let accent: Color
    let onResult: (Bool, Double) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var selected: Set<UUID> = []
    @State private var appeared = false

    private let budget: Double = 40
    private var isDark: Bool   { colorScheme == .dark }
    private var tp: Color      { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var ts: Color      { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }
    private var total: Double  { groceryItems.filter { selected.contains($0.id) }.reduce(0) { $0 + $1.price } }
    private var isOver: Bool   { total > budget }
    private var essentialCount: Int { groceryItems.filter { $0.isEssential && selected.contains($0.id) }.count }
    private var totalEssentials: Int { groceryItems.filter(\.isEssential).count }

    var body: some View {
        VStack(spacing: 0) {
            // Budget bar
            VStack(spacing: 4) {
                Text("MAKE IT TO FRIDAY")
                    .font(EcilyDesign.Typography.caption(.black)).tracking(3.0)
                    .foregroundStyle(accent.opacity(0.75))
                HStack(spacing: 8) {
                    Text("$\(Int(total))")
                        .font(EcilyDesign.Fonts.mono(32, weight: .black))
                        .foregroundStyle(isOver ? EcilyDesign.Colors.error : tp)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.35, dampingFraction: 0.80), value: total)
                    Text("/ $\(Int(budget)) budget")
                        .font(EcilyDesign.Typography.body(.medium))
                        .foregroundStyle(ts)
                }
                // Progress bar
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(isOver
                            ? EcilyDesign.Colors.error.opacity(isDark ? 0.15 : 0.10)
                            : EcilyDesign.Colors.adaptiveCardFill(colorScheme))
                            .frame(height: 6)
                        Capsule()
                            .fill(isOver ? EcilyDesign.Colors.error : accent)
                            .frame(width: min(g.size.width, g.size.width * CGFloat(total / budget)), height: 6)
                            .animation(.spring(response: 0.45, dampingFraction: 0.82), value: total)
                    }
                }.frame(height: 6).padding(.horizontal, 32)
            }
            .padding(.top, 80).padding(.bottom, 16)

            // Grid — essentials first, extras below
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    sectionLabel("MUST HAVE", EcilyDesign.Colors.wallStreetGreen,
                                 "\(essentialCount)/\(groceryItems.filter(\.isEssential).count) covered")
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(groceryItems.filter(\.isEssential)) { item in groceryCell(item) }
                    }
                    .padding(.horizontal, 20).padding(.bottom, 20)

                    sectionLabel("EXTRAS", EcilyDesign.Colors.error, "watch the budget")
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(groceryItems.filter { !$0.isEssential }) { item in groceryCell(item) }
                    }
                    .padding(.horizontal, 20).padding(.bottom, 100)
                }
            }
            .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 16)
            .animation(.spring(response: 0.45, dampingFraction: 0.82), value: appeared)
        }
        .overlay(alignment: .bottom) {
            checkoutBar
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.12)) { appeared = true }
        }
    }

    private func sectionLabel(_ title: String, _ color: Color, _ sub: String) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(EcilyDesign.Fonts.body(10, weight: .black)).tracking(2.0)
                .foregroundStyle(color)
            Text("·")
                .foregroundStyle(color.opacity(0.40))
            Text(sub)
                .font(EcilyDesign.Fonts.body(10, weight: .medium))
                .foregroundStyle(EcilyDesign.Colors.adaptiveTextSecondary(colorScheme))
        }
        .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 8)
    }

    @ViewBuilder
    private func groceryCell(_ item: GroceryItem) -> some View {
        let sel = selected.contains(item.id)
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.30, dampingFraction: 0.78)) {
                if sel { selected.remove(item.id) } else { selected.insert(item.id) }
            }
            UIAccessibility.post(
                notification: .announcement,
                argument: "\(sel ? "Removed" : "Added") \(item.name). Total $\(Int(total)) of $\(Int(budget))\(isOver ? " — over budget" : "")."
            )
        } label: {
            VStack(spacing: 10) {
                Image(systemName: item.icon)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(sel ? accent : ts)
                    .symbolRenderingMode(.hierarchical)
                Text(item.name)
                    .font(EcilyDesign.Typography.label(.semibold))
                    .foregroundStyle(sel ? tp : ts).multilineTextAlignment(.center)
                Text("$\(Int(item.price))")
                    .font(EcilyDesign.Fonts.mono(16, weight: .black))
                    .foregroundStyle(sel ? accent : ts)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(sel
                        ? accent.opacity(isDark ? 0.14 : 0.08)
                        : EcilyDesign.Colors.adaptiveCardFill(colorScheme))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(sel ? accent.opacity(0.35) : EcilyDesign.Colors.adaptiveBorder(colorScheme), lineWidth: 1))
            )
            .scaleEffect(sel ? 1.0 : 0.97)
            .animation(.spring(response: 0.28, dampingFraction: 0.78), value: sel)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("\(item.name), $\(Int(item.price))")
        .accessibilityValue(sel ? "In cart" : "Not in cart")
        .accessibilityAddTraits(sel ? .isSelected : [])
    }

    private var checkoutBar: some View {
        let blocked = isOver || essentialCount < totalEssentials
        let statusMsg = isOver
            ? "Over budget — remove items."
            : essentialCount < totalEssentials
            ? "Add all \(totalEssentials) essentials first."
            : "All essentials covered."
        let statusColor: Color = isOver ? EcilyDesign.Colors.error
            : essentialCount < totalEssentials ? EcilyDesign.Colors.warning
            : EcilyDesign.Colors.wallStreetGreen
        return VStack(spacing: 0) {
            LinearGradient(
                colors: [.clear, isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase],
                startPoint: .top, endPoint: .bottom)
                .frame(height: 32).allowsHitTesting(false)
            VStack(spacing: 10) {
                if !selected.isEmpty {
                    Text(statusMsg)
                        .font(EcilyDesign.Fonts.body(12, weight: .semibold))
                        .foregroundStyle(statusColor)
                        .animation(.easeOut(duration: 0.20), value: blocked)
                }
                Button {
                    let passed = !isOver && essentialCount >= totalEssentials
                    let quality = passed ? max(0, (budget - total) / budget) : 0.0
                    onResult(passed, quality)
                } label: {
                    Text("CHECKOUT")
                        .font(EcilyDesign.Fonts.body(15, weight: .black)).tracking(1.5)
                        .foregroundColor(blocked || selected.isEmpty ? tp : .black)
                        .padding(.horizontal, 40).padding(.vertical, 18)
                        .frame(maxWidth: .infinity)
                        .background(
                            Capsule()
                                .fill(blocked || selected.isEmpty
                                    ? EcilyDesign.Colors.adaptiveCardFill(colorScheme) : accent)
                                .overlay(Capsule().strokeBorder(
                                    blocked || selected.isEmpty
                                    ? EcilyDesign.Colors.adaptiveBorder(colorScheme) : .clear, lineWidth: 1))
                                .shadow(color: (blocked || selected.isEmpty) ? .clear : accent.opacity(0.35), radius: 18, y: 6)
                        )
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(blocked || selected.isEmpty)
                .opacity(selected.isEmpty ? 0.40 : (blocked ? 0.55 : 1.0))
                .animation(.spring(response: 0.30, dampingFraction: 0.80), value: blocked)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 44)
            .background(isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase)
        }
    }
}

// MARK: - Game 4: Paycheck Reveal (bc_jobcenter)

struct PaycheckRevealGame: View {
    let accent: Color
    let user: EcilyUser?
    var storyWeeklyGross: Double = 300   // $15/hr × 20hrs — wired from story context
    let onResult: (Bool, Double) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var phase: RevealPhase = .offer
    @State private var revealedCount = 0
    @State private var appeared = false
    @State private var tappedAnswer: String? = nil

    private enum RevealPhase { case offer, revealing, quiz }

    private var isDark: Bool  { colorScheme == .dark }
    private var tp: Color     { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var ts: Color     { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }

    private var grossWeekly: Double         { storyWeeklyGross }
    private var federalAmt: Double          { grossWeekly * 0.12 }
    private var stateAmt: Double            { (user?.state.hasStateIncomeTax == true) ? grossWeekly * 0.05 : 0 }
    private var stateName: String           { user?.state.displayName ?? "Your State" }
    private var hasStateTax: Bool           { user?.state.hasStateIncomeTax == true }
    private var ficaAmt: Double             { grossWeekly * 0.0765 }
    private var netWeekly: Double           { grossWeekly - federalAmt - stateAmt - ficaAmt }

    private var deductions: [(String, Double, Color)] {
        var d: [(String, Double, Color)] = [
            ("Federal Tax (12%)", federalAmt, EcilyDesign.Colors.error),
            ("FICA / Social Security", ficaAmt, EcilyDesign.Colors.xpBlue),
        ]
        if hasStateTax {
            d.insert(("State Tax (\(stateName))", stateAmt, EcilyDesign.Colors.warning), at: 1)
        }
        return d
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 5) {
                Text("YOUR FIRST PAYCHECK")
                    .font(EcilyDesign.Typography.caption(.black)).tracking(3.0)
                    .foregroundStyle(accent.opacity(0.75))
                Text("$15/hr · 20 hours/week · \(stateName)")
                    .font(EcilyDesign.Fonts.body(14, weight: .medium)).foregroundStyle(ts)
            }.padding(.top, 88)

            Spacer()

            switch phase {
            case .offer:    offerView
            case .revealing: revealView
            case .quiz:      quizView
            }

            Spacer()
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.12)) { appeared = true }
        }
    }

    private var offerView: some View {
        VStack(spacing: 24) {
            VStack(spacing: 6) {
                Text("GROSS")
                    .font(EcilyDesign.Typography.caption(.black)).tracking(2.5)
                    .foregroundStyle(ts)
                Text("$\(Int(grossWeekly))")
                    .font(EcilyDesign.Fonts.mono(56, weight: .black))
                    .foregroundStyle(tp)
                Text("per week")
                    .font(EcilyDesign.Fonts.body(14, weight: .medium)).foregroundStyle(ts)
            }
            .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 14)
            .animation(.spring(response: 0.45, dampingFraction: 0.82), value: appeared)

            Button {
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                withAnimation { phase = .revealing }
                startReveal()
            } label: {
                Text("OPEN PAYCHECK")
                    .font(EcilyDesign.Typography.body(.black)).tracking(2.0)
                    .foregroundColor(.black)
                    .padding(.horizontal, 48).padding(.vertical, 18)
                    .background(Capsule().fill(accent)
                        .shadow(color: accent.opacity(0.38), radius: 18, y: 6))
            }
            .buttonStyle(PressableButtonStyle())
            .opacity(appeared ? 1 : 0)
            .animation(.easeOut(duration: 0.30).delay(0.20), value: appeared)
        }
    }

    private var revealView: some View {
        VStack(spacing: 0) {
            Text("$\(Int(grossWeekly))")
                .font(EcilyDesign.Fonts.mono(42, weight: .black))
                .foregroundStyle(tp).padding(.bottom, 20)

            VStack(spacing: 10) {
                ForEach(Array(deductions.prefix(revealedCount).enumerated()), id: \.offset) { i, d in
                    HStack {
                        Text("− \(d.0)")
                            .font(EcilyDesign.Fonts.body(14, weight: .medium))
                            .foregroundStyle(d.2)
                        Spacer()
                        Text("−$\(Int(d.1))")
                            .font(EcilyDesign.Fonts.mono(15, weight: .black))
                            .foregroundStyle(d.2)
                    }
                    .padding(.horizontal, 36)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .offset(y: -8)),
                        removal: .opacity))
                }
            }
            .animation(.spring(response: 0.42, dampingFraction: 0.82), value: revealedCount)

            if revealedCount >= deductions.count {
                Divider()
                    .background(EcilyDesign.Colors.adaptiveBorder(colorScheme))
                    .padding(.horizontal, 36).padding(.vertical, 16)
                    .transition(.opacity)

                HStack {
                    Text("NET PAY")
                        .font(EcilyDesign.Fonts.body(14, weight: .black)).tracking(1.5)
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                    Spacer()
                    Text("$\(Int(netWeekly))")
                        .font(EcilyDesign.Fonts.mono(28, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                }
                .padding(.horizontal, 36)
                .transition(.opacity.combined(with: .offset(y: -8)))

                Button {
                    withAnimation { phase = .quiz }
                } label: {
                    Text("I SEE IT")
                        .font(EcilyDesign.Typography.body(.black)).tracking(2.0)
                        .foregroundColor(.black)
                        .padding(.horizontal, 48).padding(.vertical, 16)
                        .background(Capsule().fill(accent)
                            .shadow(color: accent.opacity(0.35), radius: 16, y: 5))
                }
                .buttonStyle(PressableButtonStyle()).padding(.top, 24)
                .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.42, dampingFraction: 0.82), value: revealedCount)
    }

    private var quizView: some View {
        VStack(spacing: 20) {
            Text("You earned $\(Int(grossWeekly)) gross. You got $\(Int(netWeekly)). Where did the rest go?")
                .font(EcilyDesign.Fonts.body(17, weight: .bold))
                .foregroundStyle(tp).multilineTextAlignment(.center).padding(.horizontal, 28)
                .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 10)

            VStack(spacing: 10) {
                quizOption("Tips and overtime will make up the difference", false)
                quizOption("Taxes and FICA are deducted before you see it — always", true)
                quizOption("Only people with high salaries lose money to taxes", false)
            }
            .padding(.horizontal, 24)
        }
    }

    private func quizOption(_ text: String, _ correct: Bool) -> some View {
        let tapped = tappedAnswer == text
        let feedbackColor: Color = correct ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error

        return Button {
            guard tappedAnswer == nil else { return }
            withAnimation(.spring(response: 0.22, dampingFraction: 0.75)) {
                tappedAnswer = text
            }
            UIImpactFeedbackGenerator(style: correct ? .heavy : .medium).impactOccurred()
            if !correct { UINotificationFeedbackGenerator().notificationOccurred(.error) }
            UIAccessibility.post(notification: .announcement,
                                 argument: correct ? "Correct." : "Incorrect.")
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(550))
                onResult(correct, correct ? 1.0 : 0.0)
            }
        } label: {
            Text(text)
                .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                .foregroundStyle(tapped ? feedbackColor : tp)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20).padding(.vertical, 16)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(tapped
                              ? feedbackColor.opacity(isDark ? 0.14 : 0.08)
                              : EcilyDesign.Colors.adaptiveCardFill(colorScheme))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(tapped
                                    ? feedbackColor.opacity(0.40)
                                    : EcilyDesign.Colors.adaptiveBorder(colorScheme), lineWidth: 1))
                )
        }
        .buttonStyle(PressableButtonStyle())
        .animation(.spring(response: 0.25, dampingFraction: 0.80), value: tappedAnswer)
    }

    private func startReveal() {
        Task { @MainActor in
            for i in 1...deductions.count {
                try? await Task.sleep(for: .milliseconds(650))
                withAnimation { revealedCount = i }
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                let d = deductions[i - 1]
                UIAccessibility.post(notification: .announcement, argument: "\(d.0), minus $\(Int(d.1))")
            }
            UIAccessibility.post(
                notification: .announcement,
                argument: "Net pay: $\(Int(netWeekly)) of $\(Int(grossWeekly)) gross.")
        }
    }
}
