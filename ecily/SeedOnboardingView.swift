//
//  SeedOnboardingView.swift
//  ecily
//
//  The "plant" prologue, a cinematic that runs BEFORE the auth/welcome flow.
//  Cold open (plant the seed) → Cily intro → a short reaction quiz → an honest
//  compound-interest payoff (loss → gain mirror, real math from the user's age)
//  → plant commitment. One seed grows across the whole sequence; Cily reacts to
//  every answer. On finish it hands the collected age + monthly forward.
//
//  Lives in OnboardingFlowView, shown once (gated by AppStorage). Honors the
//  ecily-design bans: no emoji, no gradient text, no pure black, no neon glow.
//

import SwiftUI

struct SeedOnboardingView: View {
    var initialAge: Int = 16
    /// Called once the user plants their seed, passes the data the auth flow reuses.
    var onComplete: (_ age: Int, _ monthly: Int) -> Void
    /// Debug-only: start at a specific beat for visual verification (0 = cold open).
    var debugStartBeat: Int = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var beat: Beat = .coldOpen
    @State private var age: Int
    @State private var monthly: Int = 25
    @State private var feeling: Int? = nil
    @State private var stage: SeedStage = .seed
    @State private var cily: CilyExpression = .happy
    @State private var cilyHop = 0
    @State private var answered = false
    @State private var waterProgress: CGFloat = 0
    @State private var coldTextIn = false

    private let accent = EcilyDesign.Colors.gold
    private let worldColors: [Color] = [
        EcilyDesign.Colors.gold, EcilyDesign.Colors.wallStreetGreen,
        EcilyDesign.Colors.taxBlue, EcilyDesign.Colors.creditPink,
        EcilyDesign.Colors.jobOrange
    ]

    init(initialAge: Int = 16, debugStartBeat: Int = 0, onComplete: @escaping (Int, Int) -> Void) {
        self.initialAge = initialAge
        self.debugStartBeat = debugStartBeat
        self.onComplete = onComplete
        _age = State(initialValue: max(13, min(initialAge, 99)))
        _beat = State(initialValue: Beat(rawValue: debugStartBeat) ?? .coldOpen)
    }

    enum Beat: Int {
        case coldOpen, cilyIntro, qFeeling, qAge, qMonthly, calculating, payoffLoss, payoffGain, plant
    }

    var body: some View {
        ZStack {
            backdrop
            content
                .id(beat)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(y: 10)),
                    removal: .opacity.combined(with: .offset(y: -10))))
        }
        .preferredColorScheme(.dark)
        .animation(EcilyMotion.transition, value: beat)
    }

    // MARK: - Backdrop

    private var backdrop: some View {
        ZStack {
            EcilyDesign.Colors.void.ignoresSafeArea()
            LinearGradient(
                colors: [accent.opacity(0.16), accent.opacity(0.03), .clear],
                startPoint: .topLeading, endPoint: UnitPoint(x: 0.9, y: 0.75))
            .ignoresSafeArea()
            // Living root system, appears once questions begin, then grows
            // deeper with every answer. Kept out of the pure cold-open moment.
            RootSystemView(depth: rootDepth, accent: accent)
                .ignoresSafeArea()
                .blur(radius: 1.4)                                   // soft, atmospheric, not crisp spaghetti
                .opacity(beat.rawValue >= Beat.qFeeling.rawValue ? 0.30 : 0)
                .animation(.easeInOut(duration: 0.8), value: beat)
                .mask(                                                // fade out before the answer area
                    LinearGradient(stops: [
                        .init(color: .white, location: 0.0),
                        .init(color: .white, location: 0.42),
                        .init(color: .clear, location: 0.72),
                    ], startPoint: .top, endPoint: .bottom))
            RadialGradient(colors: [accent.opacity(0.10), .clear],
                           center: .center, startRadius: 0, endRadius: 360)
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }

    /// Maps onboarding progress to how deep/branched the roots have grown.
    private var rootDepth: Double {
        switch beat {
        case .coldOpen:    return 0.05
        case .cilyIntro:   return 0.15
        case .qFeeling:    return 0.34
        case .qAge:        return 0.54
        case .qMonthly:    return 0.74
        case .calculating: return 0.84
        case .payoffLoss:  return 0.90
        case .payoffGain:  return 0.95
        case .plant:       return 1.0
        }
    }

    // MARK: - Router

    @ViewBuilder
    private var content: some View {
        switch beat {
        case .coldOpen:    coldOpenBeat
        case .cilyIntro:   cilyIntroBeat
        case .qFeeling:    feelingBeat
        case .qAge:        ageBeat
        case .qMonthly:    monthlyBeat
        case .calculating: calculatingBeat
        case .payoffLoss:  payoffLossBeat
        case .payoffGain:  payoffGainBeat
        case .plant:       plantBeat
        }
    }

    // MARK: - Beat 1: Cold open

    private var coldOpenBeat: some View {
        VStack(spacing: 0) {
            Spacer()
            LuminousSeedView(size: 158, accent: accent)
                .contentShape(Circle())
                .onTapGesture(perform: plantTap)
                .accessibilityLabel("Tap the seed to plant it")
                .scaleEffect(coldTextIn ? 1 : 0.94)
                .opacity(coldTextIn ? 1 : 0)
            Spacer().frame(height: 44)
            Text("Everyone your age is holding one of these.\nAlmost no one plants it.")
                .font(EcilyDesign.Typography.title(.bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 40)
                .opacity(coldTextIn ? 1 : 0)
                .offset(y: coldTextIn ? 0 : 8)
            Spacer()
            allcaps(stage == .seed ? "TAP TO BEGIN" : "GROWING…")
                .opacity(coldTextIn ? 0.55 : 0)
                .padding(.bottom, 60)
        }
        .onAppear {
            guard !coldTextIn else { return }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85).delay(0.12)) {
                coldTextIn = true
            }
        }
    }

    private func plantTap() {
        guard stage == .seed else { return }
        EcilySound.play(.plant)
        Haptics.medium()
        withAnimation(EcilyMotion.cinematic) { stage = .cracked }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 700_000_000)
            advance()
        }
    }

    // MARK: - Beat 2: Cily intro

    private var cilyIntroBeat: some View {
        VStack(spacing: 0) {
            Spacer()
            CilyMascotView(size: 104, expression: cily)
                .cilyReaction(cilyHop, .hop)
            Spacer().frame(height: 36)
            VStack(spacing: 12) {
                Text("Hey, I'm Cily.")
                    .font(EcilyDesign.Typography.title(.bold))
                    .foregroundColor(.white)
                Text("That seed? It's your money future.\nLet's grow it together.")
                    .font(EcilyDesign.Fonts.body(16, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
            }
            .padding(.horizontal, 28)
            Spacer()
            primaryButton("Let's grow it", action: advance)
        }
        .onAppear { cilyHop += 1 }
    }

    // MARK: - Beat 3: Feeling (reaction quiz)

    private var feelingBeat: some View {
        let options = [
            "Honestly, stressful", "Freedom, one day",
            "Kind of confusing", "I don't think about it"
        ]
        let reactions = [
            "Most people won't admit that. You just did.",
            "Exactly. That's what we're building toward.",
            "It is, until someone shows you. That's my job.",
            "You will. Way better to start now than at 30."
        ]
        return quizScaffold(
            title: "When you think about money,\nwhat comes up?",
            reaction: feeling.map { reactions[$0] }
        ) {
            VStack(spacing: 10) {
                ForEach(Array(options.enumerated()), id: \.offset) { idx, label in
                    optionRow(label: label, selected: feeling == idx) {
                        select { feeling = idx; cily = idx == 1 ? .happy : .thinking }
                    }
                }
            }
        }
    }

    // MARK: - Beat 4: Age

    private var ageBeat: some View {
        quizScaffold(
            title: "How old are you?",
            reaction: answered ? "You're early, and that head start is worth more than you'd guess." : nil
        ) {
            HStack(spacing: 28) {
                stepButton("minus") { if age > 13 { age -= 1; Haptics.tap(); markAnswered() } }
                Text("\(age)")
                    .font(EcilyDesign.Fonts.display(64, weight: .black))
                    .foregroundColor(.white)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .frame(minWidth: 96)
                    .animation(EcilyMotion.flow, value: age)
                stepButton("plus") { if age < 99 { age += 1; Haptics.tap(); markAnswered() } }
            }
        }
        .onAppear { markAnswered() }
    }

    // MARK: - Beat 5: Monthly

    private var monthlyBeat: some View {
        let amounts = [10, 25, 50, 100]
        return quizScaffold(
            title: "If you set aside a little each month,\nwhat feels doable?",
            reaction: answered ? "Small and steady beats big and never. Watch this." : nil
        ) {
            HStack(spacing: 10) {
                ForEach(amounts, id: \.self) { amt in
                    Button {
                        select { monthly = amt; cily = .happy }
                    } label: {
                        Text("$\(amt)")
                            .font(EcilyDesign.Fonts.display(20, weight: .black))
                            .monospacedDigit()
                            .foregroundColor(monthly == amt && answered ? .black : .white.opacity(0.7))
                            .frame(maxWidth: .infinity)
                            .frame(height: 58)
                            .background(
                                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                                    .fill(monthly == amt && answered ? accent : Color.white.opacity(0.05))
                                    .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.10), lineWidth: 1))
                            )
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
            .padding(.horizontal, 24)
        }
    }

    // MARK: - Beat 6: Calculating

    private var calculatingBeat: some View {
        VStack(spacing: 0) {
            Spacer()
            CilyMascotView(size: 92, expression: .thinking)
            Spacer().frame(height: 32)
            Text("Running your numbers…")
                .font(EcilyDesign.Typography.headline(.semibold))
                .foregroundColor(.white.opacity(0.75))
            Spacer().frame(height: 20)
            ProgressView()
                .tint(accent)
                .scaleEffect(1.1)
            Spacer()
        }
        .onAppear {
            EcilySound.play(.whoosh)
            withAnimation(EcilyMotion.cinematic) { stage = .sprout }
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 1_700_000_000)
                advance()
            }
        }
    }

    // MARK: - Beat 7: Payoff, loss

    private var payoffLossBeat: some View {
        VStack(spacing: 0) {
            Spacer()
            allcaps("THE HARD TRUTH")
            Spacer().frame(height: 18)
            RollingNumber(value: leftBehind, duration: 1.0,
                          font: EcilyDesign.Fonts.display(76, weight: .black),
                          color: EcilyDesign.Colors.error) { compactMoney($0) }
                .monospacedDigit()
            Spacer().frame(height: 18)
            Text("That's what waiting until \(waitAge) instead of starting now\ncould quietly cost you.")
                .font(EcilyDesign.Fonts.body(16, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .padding(.horizontal, 28)
            Spacer()
            primaryButton("But?", action: advance)
        }
        .onAppear {
            cily = .worried
            Haptics.warning()
        }
    }

    // MARK: - Beat 8: Payoff, gain (mirror)

    private var payoffGainBeat: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 24)
            allcaps("THE GOOD NEWS")
            Spacer().frame(height: 14)
            RollingNumber(value: startNowFV, duration: 1.1,
                          font: EcilyDesign.Fonts.display(72, weight: .black),
                          color: accent) { compactMoney($0) }
                .monospacedDigit()
            Text("yours by 65, from just $\(monthly)/mo")
                .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                .foregroundColor(.white.opacity(0.55))
                .padding(.top, 6)
            Spacer().frame(height: 22)
            GrowthCurve(monthly: monthly, startAge: age, accent: accent)
                .frame(height: 150)
                .padding(.horizontal, 24)
            Spacer().frame(height: 18)
            Text("Same you. Same money.\nYou just started early.")
                .font(EcilyDesign.Fonts.body(15, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
            Spacer().frame(height: 12)
            // Honest by design, match Cily's careful, no-hype coaching voice.
            Text("Estimate at 8%/yr, not a guarantee.")
                .font(EcilyDesign.Typography.caption())
                .foregroundColor(.white.opacity(0.32))
            Spacer()
            primaryButton("Plant my seed", action: advance)
        }
        .onAppear {
            cily = .happy
            Haptics.success()
        }
    }

    // MARK: - Beat 9: Plant commitment

    private var plantBeat: some View {
        VStack(spacing: 0) {
            Spacer()
            Text(stage == .sapling ? "It's growing." : "Hold to plant it.")
                .font(EcilyDesign.Typography.title(.bold))
                .foregroundColor(.white)
                .animation(EcilyMotion.flow, value: stage)
            Spacer().frame(height: 28)

            ZStack {
                Circle()
                    .trim(from: 0, to: waterProgress)
                    .stroke(accent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 220, height: 220)
                    .rotationEffect(.degrees(-90))
                    .opacity(stage == .sapling ? 0 : 1)
                SeedHeroView(stage: stage, accent: accent, branchColors: worldColors, size: 120)
            }
            .contentShape(Circle())
            .onLongPressGesture(minimumDuration: 1.1, maximumDistance: 60) {
                completeWatering()
            } onPressingChanged: { pressing in
                guard stage != .sapling else { return }
                if pressing {
                    EcilySound.play(.water)
                    withAnimation(.linear(duration: 1.1)) { waterProgress = 1 }
                } else if waterProgress < 1 {
                    withAnimation(.easeOut(duration: 0.3)) { waterProgress = 0 }
                }
            }

            Spacer().frame(height: 18)
            // Cily and the seed finally share the frame, she cheers it on as it roots.
            CilyMascotView(size: 50, expression: stage == .sapling ? .celebrating : .happy)
                .cilyReaction(stage == .sapling ? 1 : 0, .hop)

            Spacer()
            allcaps(stage == .sapling ? "ROOTED" : "PRESS & HOLD")
                .padding(.bottom, 56)
        }
    }

    private func completeWatering() {
        guard stage != .sapling else { return }
        Haptics.success()
        EcilySound.play(.lessonComplete)
        withAnimation(EcilyMotion.cinematic) { stage = .sapling }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_100_000_000)
            onComplete(age, monthly)
        }
    }

    // MARK: - Quiz scaffold

    @ViewBuilder
    private func quizScaffold<C: View>(title: String, reaction: String?,
                                       @ViewBuilder content: () -> C) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 14) {
                CilyMascotView(size: 56, expression: cily, animated: true)
                    .cilyReaction(cilyHop, .peek)
                Text(title)
                    .font(EcilyDesign.Typography.headline(.semibold))
                    .foregroundColor(.white)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24)
            .padding(.top, 72)

            Spacer()
            content()
            // Reaction line, the dopamine beat after answering.
            if let reaction {
                Text(reaction)
                    .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                    .foregroundColor(accent)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                    .padding(.top, 24)
                    .transition(.opacity.combined(with: .offset(y: 6)))
            }
            Spacer()
            primaryButton("Continue", enabled: answered, action: advance)
        }
    }

    // MARK: - Reusable bits

    private func optionRow(label: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .font(EcilyDesign.Fonts.body(16, weight: .semibold))
                    .foregroundColor(selected ? .white : .white.opacity(0.7))
                Spacer()
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(EcilyDesign.Fonts.sans(18))
                        .foregroundColor(accent)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, 18)
            .frame(minHeight: 56)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                    .fill(selected ? accent.opacity(0.12) : Color.white.opacity(0.05))
                    .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                        .strokeBorder(selected ? accent.opacity(0.5) : Color.white.opacity(0.10), lineWidth: 1))
            )
        }
        .buttonStyle(PressableButtonStyle())
        .padding(.horizontal, 24)
    }

    private func stepButton(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                Circle().fill(Color.white.opacity(0.07))
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.10), lineWidth: 1))
                    .frame(width: 52, height: 52)
                Image(systemName: icon)
                    .font(EcilyDesign.Fonts.display(18, weight: .bold))
                    .foregroundColor(.white.opacity(0.9))
            }
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func primaryButton(_ title: String, enabled: Bool = true, action: @escaping () -> Void) -> some View {
        EcilyPrimaryCTA(title: title, accent: accent, isEnabled: enabled, fg: .white, action: action)
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
    }

    private func allcaps(_ text: String) -> some View {
        Text(text)
            .font(EcilyDesign.Fonts.display(11, weight: .bold))
            .tracking(2)
            .foregroundColor(.white.opacity(0.4))
    }

    // MARK: - Flow

    private func select(_ mutate: () -> Void) {
        Haptics.tap()
        withAnimation(EcilyMotion.toggle) {
            mutate()
            answered = true
        }
        cilyHop += 1
    }

    private func markAnswered() {
        if !answered { withAnimation(EcilyMotion.toggle) { answered = true } }
    }

    private func advance() {
        Haptics.tap()
        let next = Beat(rawValue: beat.rawValue + 1) ?? beat
        withAnimation(EcilyMotion.transition) {
            beat = next
            answered = false
            cily = .happy
        }
    }

    // MARK: - Compound math (honest, real)

    private var waitAge: Int { age < 25 ? 25 : age + 10 }
    private var startNowFV: Double { futureValue(years: Double(65 - age)) }
    private var waitFV: Double { futureValue(years: Double(65 - waitAge)) }
    private var leftBehind: Double { max(0, startNowFV - waitFV) }

    private func futureValue(years: Double, rate: Double = 0.08) -> Double {
        let i = rate / 12.0
        let n = max(0, years * 12)
        guard n > 0 else { return 0 }
        return Double(monthly) * ((pow(1 + i, n) - 1) / i)
    }

    private func compactMoney(_ v: Double) -> String {
        if v >= 1_000_000 { return String(format: "$%.1fM", v / 1_000_000) }
        if v >= 1_000 { return "$\(Int((v / 1000).rounded()))K" }
        return "$\(Int(v.rounded()))"
    }
}

// MARK: - Growth Curve (honest compound projection)

private struct GrowthCurve: View {
    let monthly: Int
    let startAge: Int
    let accent: Color

    var body: some View {
        Canvas { context, size in
            let years = max(1, 65 - startAge)
            let i = 0.08 / 12.0
            var vals: [Double] = []
            for s in 0...years {
                let n = Double(s) * 12
                vals.append(n > 0 ? Double(monthly) * ((pow(1 + i, n) - 1) / i) : 0)
            }
            let maxV = max(vals.max() ?? 1, 1)
            let stepX = size.width / CGFloat(years)
            func pt(_ idx: Int) -> CGPoint {
                CGPoint(x: CGFloat(idx) * stepX,
                        y: size.height - CGFloat(vals[idx] / maxV) * size.height)
            }

            var line = Path()
            line.move(to: pt(0))
            for idx in 1...years { line.addLine(to: pt(idx)) }

            var area = line
            area.addLine(to: CGPoint(x: size.width, y: size.height))
            area.addLine(to: CGPoint(x: 0, y: size.height))
            area.closeSubpath()

            context.fill(area, with: .linearGradient(
                Gradient(colors: [accent.opacity(0.28), accent.opacity(0.02)]),
                startPoint: CGPoint(x: 0, y: 0),
                endPoint: CGPoint(x: 0, y: size.height)))
            context.stroke(line, with: .linearGradient(
                Gradient(colors: [accent, accent.flowingTip]),
                startPoint: CGPoint(x: 0, y: size.height),
                endPoint: CGPoint(x: size.width, y: 0)),
                lineWidth: 3)

            let end = pt(years)
            context.fill(Path(ellipseIn: CGRect(x: end.x - 5, y: end.y - 5, width: 10, height: 10)),
                         with: .color(accent.flowingTip))
        }
    }
}

// MARK: - Preview

#Preview("Plant prologue") {
    SeedOnboardingView(initialAge: 16) { _, _ in }
}
