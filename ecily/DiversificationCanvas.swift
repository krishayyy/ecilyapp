//
//  DiversificationCanvas.swift
//  ecily
//
//  ws_03 "Index Funds" — SPREAD THE CHIPS.
//  Stage 1: allocate ten $100 chips across four assets, then run three
//  deterministic market years against an all-in-tech ghost portfolio and
//  watch concentration lose to spread. Stage 2: the crash just hit — move
//  money INTO the fallen index fund and discover what rebalancing buys.
//  Scenario years are fixed (boom, crash, recovery), never random, so the
//  lesson is repeatable and the math is honest.
//

import SwiftUI

struct DiversificationCanvas: View {
    let context: BespokeCanvasContext

    // MARK: Market model — deterministic scenario years.

    private struct Asset {
        let name: String
        let icon: String
        let years: [Double]     // growth factor per scenario year
    }

    private static let assets: [Asset] = [
        Asset(name: "TECH STOCK", icon: "flame.fill",            years: [1.40, 0.55, 1.25]),
        Asset(name: "INDEX FUND", icon: "chart.pie.fill",        years: [1.18, 0.80, 1.22]),
        Asset(name: "BONDS",      icon: "building.columns.fill", years: [1.03, 1.05, 1.02]),
        Asset(name: "SAVINGS",    icon: "banknote.fill",         years: [1.04, 1.04, 1.04])
    ]

    private static let yearNames = ["BOOM YEAR", "CRASH YEAR", "RECOVERY"]
    private let chipValue: Double = 100
    private let totalChips = 10

    /// The ghost: all ten chips in tech, same three years. $1,000 → $962.50.
    private var ghostFinal: Double {
        Self.assets[0].years.reduce(1_000.0) { $0 * $1 }
    }

    // MARK: State

    @State private var stage = 0
    @State private var stage1Landed = false
    @State private var stage2Landed = false

    // Stage 1 — allocate and run
    @State private var chips: [Int] = [0, 0, 0, 0]
    @State private var balances: [Double] = [0, 0, 0, 0]
    @State private var ghostBalance: Double = 1_000
    @State private var yearIndex = -1          // -1 = not running, 0..2 played
    @State private var running = false
    @State private var runFeedback: String? = nil

    // Stage 2 — rebalance after the crash (fixed 2/4/2/2 round)
    @State private var crashBalances: [Double] = []
    @State private var untouchedSnapshot: [Double] = []
    @State private var movedIntoIndex: Double = 0
    @State private var stage2Ran = false
    @State private var stage2Feedback: String? = nil

    private var accent: Color { context.accent }
    private var fg: Color { context.fg }
    private var stageTransition: AnyTransition {
        context.reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 8))
    }

    // MARK: - Body

    var body: some View {
        ExploreCanvasChrome(accent: accent, fg: fg, isDark: context.isDark, succeeded: stage2Landed) {
            VStack(alignment: .leading, spacing: 16) {
                header

                Text(instruction)
                    .font(EcilyDesign.Fonts.display(14, weight: .medium))
                    .foregroundColor(fg.opacity(0.7))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .id("dv-instruction-\(stage)")
                    .transition(stageTransition)

                switch stage {
                case 0: stageOne.transition(stageTransition)
                default: stageTwo.transition(stageTransition)
                }

                if let insight = latestInsight {
                    StageInsight(text: insight, fg: fg)
                        .id("dv-insight-\(insightIndex)")
                }
            }
        }
    }

    // MARK: - Copy

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            capLabel("SPREAD THE CHIPS", size: 10, tracking: 1.8, color: accent)
            Spacer()
            capLabel(yearIndex >= 0 && yearIndex < 3 && stage == 0
                     ? Self.yearNames[yearIndex]
                     : stage == 0 ? "$1,000 · 3 YEARS" : "AFTER THE CRASH",
                     size: 10, tracking: 1.2, color: fg.opacity(0.4))
                .contentTransition(.numericText())
        }
    }

    private var instruction: String {
        stage == 0
            ? "Place all ten $100 chips, then run three market years. Beat the ghost portfolio that bet everything on one hot stock — spread across at least three assets."
            : "Fresh round: $1,000 spread 2/4/2/2, and the crash year just hit. The index fund is on sale. Move at least $200 of boring money into it, then run the recovery."
    }

    private var insightIndex: Int {
        if stage2Landed { return 2 }
        if stage1Landed { return 1 }
        return 0
    }

    private var latestInsight: String? {
        switch insightIndex {
        case 2:
            "Buying the dip with boring money beat doing nothing — same crash, more recovery. Rebalancing forces you to buy low without needing courage in the moment."
        case 1:
            "The all-in bet rode the boom higher than you — and still finished behind. One bad year undid it. Spreading means no single story can take you down."
        default: nil
        }
    }

    // MARK: - Stage 1 · Allocate and Run

    private var placedChips: Int { chips.reduce(0, +) }

    private var stageOne: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Self.assets.indices, id: \.self) { i in
                assetRow(i)
            }
            ghostRow
            HStack(spacing: 10) {
                ValuePill(label: "PLACED", value: "\(placedChips)/10 CHIPS",
                          color: placedChips == totalChips ? EcilyDesign.Colors.success : accent, fg: fg)
                ValuePill(label: "YOUR TOTAL", value: money(currentTotal),
                          color: stage1Landed ? EcilyDesign.Colors.success : fg.opacity(0.75),
                          fg: fg, isActive: stage1Landed)
                Spacer()
            }
            if let feedback = runFeedback {
                Text(feedback)
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity)
            }
            runButton
        }
    }

    private var currentTotal: Double {
        yearIndex >= 0 ? balances.reduce(0, +) : Double(placedChips) * chipValue
    }

    private func assetRow(_ i: Int) -> some View {
        let asset = Self.assets[i]
        let showBalance = yearIndex >= 0
        let value = showBalance ? balances[i] : Double(chips[i]) * chipValue

        return HStack(spacing: 10) {
            Image(systemName: asset.icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 30, height: 30)
                .background(RoundedRectangle(cornerRadius: 9).fill(accent.opacity(0.12)))
            VStack(alignment: .leading, spacing: 3) {
                capLabel(asset.name, size: 10, tracking: 1.2, color: fg.opacity(0.6))
                HStack(spacing: 3) {
                    ForEach(0..<chips[i], id: \.self) { _ in
                        Circle().fill(accent).frame(width: 8, height: 8)
                    }
                    if chips[i] == 0 {
                        capLabel("—", size: 10, tracking: 0, color: fg.opacity(0.25))
                    }
                }
            }
            Spacer()
            Text(money(value))
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(showBalance && value < Double(chips[i]) * chipValue
                                 ? EcilyDesign.Colors.error : fg)
                .contentTransition(.numericText())
            stepper(i)
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(asset.name), \(chips[i]) chips, \(money(value))")
    }

    private func stepper(_ i: Int) -> some View {
        HStack(spacing: 6) {
            stepButton("minus", enabled: chips[i] > 0 && !running && yearIndex < 0) {
                chips[i] -= 1
            }
            stepButton("plus", enabled: placedChips < totalChips && !running && yearIndex < 0) {
                chips[i] += 1
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func stepButton(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            withAnimation(EcilyMotion.tap) { action() }
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(enabled ? accent : fg.opacity(0.2))
                .frame(width: 30, height: 30)
                .background(Circle().fill(accent.opacity(enabled ? 0.12 : 0.04)))
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(!enabled)
        .accessibilityLabel(symbol == "plus" ? "Add a chip" : "Remove a chip")
    }

    private var ghostRow: some View {
        HStack(spacing: 10) {
            Image(systemName: "eye.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(EcilyDesign.Colors.warning)
                .frame(width: 30, height: 30)
                .background(RoundedRectangle(cornerRadius: 9)
                    .fill(EcilyDesign.Colors.warning.opacity(0.12)))
            capLabel("GHOST · ALL-IN ONE STOCK", size: 10, tracking: 1.2,
                     color: EcilyDesign.Colors.warning)
            Spacer()
            Text(money(ghostBalance))
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(EcilyDesign.Colors.warning)
                .contentTransition(.numericText())
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12)
            .strokeBorder(EcilyDesign.Colors.warning.opacity(0.3),
                          style: StrokeStyle(lineWidth: 1, dash: [4, 4])))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Ghost portfolio, all in one stock, \(money(ghostBalance))")
    }

    private var runButton: some View {
        Button(action: runYears) {
            Text(yearIndex >= 2 && !stage1Landed ? "RESET AND TRY AGAIN" : "RUN 3 MARKET YEARS")
                .font(.system(size: 12, weight: .black, design: .monospaced))
                .tracking(1.2)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(RoundedRectangle(cornerRadius: 14)
                    .fill(placedChips == totalChips && !running ? accent : fg.opacity(0.2)))
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(placedChips != totalChips || running || stage1Landed)
        .accessibilityLabel(yearIndex >= 2 && !stage1Landed
                            ? "Reset chips and try again" : "Run three market years")
    }

    private func runYears() {
        // A finished, failed run resets for another attempt.
        if yearIndex >= 2 && !stage1Landed {
            withAnimation(EcilyMotion.snap) {
                yearIndex = -1
                ghostBalance = 1_000
                runFeedback = nil
            }
            return
        }
        guard placedChips == totalChips, !running else { return }
        running = true
        balances = chips.map { Double($0) * chipValue }
        ghostBalance = 1_000
        playYear(0)
    }

    private func playYear(_ y: Int) {
        let delay = context.reduceMotion ? 0.35 : 0.95
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            Haptics.tick()
            withAnimation(context.reduceMotion ? .easeOut(duration: 0.25) : EcilyMotion.fill) {
                yearIndex = y
                for i in balances.indices { balances[i] *= Self.assets[i].years[y] }
                ghostBalance *= Self.assets[0].years[y]
            }
            if y < 2 {
                playYear(y + 1)
            } else {
                running = false
                evaluateStageOne()
            }
        }
    }

    private func evaluateStageOne() {
        let spread = chips.filter { $0 > 0 }.count
        let total = balances.reduce(0, +)
        if spread >= 3 && total > ghostFinal {
            withAnimation(EcilyMotion.snap) { stage1Landed = true; runFeedback = nil }
            Haptics.success()
            context.onStageComplete(0)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                prepareStageTwo()
                withAnimation(context.reduceMotion ? .easeOut(duration: 0.25) : EcilyMotion.flow) {
                    stage = 1
                }
            }
        } else {
            Haptics.error()
            withAnimation(EcilyMotion.snap) {
                runFeedback = spread < 3
                    ? "You ended at \(money(total)) — but with everything riding on \(spread == 1 ? "one asset" : "two assets"), one bad year can take it all down. Spread across at least three and run it again."
                    : "You ended at \(money(total)) — the ghost finished at \(money(ghostFinal)). Shift the mix and run it again."
            }
        }
    }

    // MARK: - Stage 2 · Rebalance After the Crash

    private func prepareStageTwo() {
        // Fixed 2/4/2/2 round played through boom + crash — deterministic start.
        var b = [2.0, 4.0, 2.0, 2.0].map { $0 * chipValue }
        for y in 0...1 {
            for i in b.indices { b[i] *= Self.assets[i].years[y] }
        }
        crashBalances = b
        untouchedSnapshot = b
        movedIntoIndex = 0
        stage2Ran = false
    }

    private var stageTwo: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Self.assets.indices, id: \.self) { i in
                rebalanceRow(i)
            }
            HStack(spacing: 10) {
                ValuePill(label: "MOVED IN", value: money(movedIntoIndex),
                          color: movedIntoIndex >= 200 ? EcilyDesign.Colors.success : accent, fg: fg)
                ValuePill(label: "PORTFOLIO", value: money(crashBalances.reduce(0, +)),
                          color: stage2Landed ? EcilyDesign.Colors.success : fg.opacity(0.75),
                          fg: fg, isActive: stage2Landed)
                Spacer()
            }
            if stage2Ran {
                Text("If you had done nothing: \(money(untouchedSnapshot.reduce(0, +))).")
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundColor(fg.opacity(0.6))
                    .transition(.opacity)
            }
            if let feedback = stage2Feedback {
                Text(feedback)
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity)
            }
            recoveryButton
        }
    }

    private func rebalanceRow(_ i: Int) -> some View {
        let asset = Self.assets[i]
        let crashed = !crashBalances.isEmpty && crashBalances[i] < startingValue(i)

        return HStack(spacing: 10) {
            Image(systemName: asset.icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(i == 1 ? EcilyDesign.Colors.success : accent)
                .frame(width: 30, height: 30)
                .background(RoundedRectangle(cornerRadius: 9)
                    .fill((i == 1 ? EcilyDesign.Colors.success : accent).opacity(0.12)))
            VStack(alignment: .leading, spacing: 2) {
                capLabel(asset.name + (i == 1 ? " · ON SALE" : ""), size: 10, tracking: 1.2,
                         color: i == 1 ? EcilyDesign.Colors.success : fg.opacity(0.6))
                Text(crashBalances.isEmpty ? "—" : money(crashBalances[i]))
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(crashed && !stage2Ran ? EcilyDesign.Colors.error : fg)
                    .contentTransition(.numericText())
            }
            Spacer()
            if i != 1 && !stage2Ran {
                Button {
                    moveIntoIndex(from: i)
                } label: {
                    Text("MOVE $100")
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .tracking(1.0)
                        .foregroundColor(canMove(from: i) ? accent : fg.opacity(0.25))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(accent.opacity(canMove(from: i) ? 0.12 : 0.04)))
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(!canMove(from: i))
                .accessibilityLabel("Move one hundred dollars from \(asset.name) into the index fund")
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }

    private func startingValue(_ i: Int) -> Double {
        [2.0, 4.0, 2.0, 2.0][i] * chipValue
    }

    private func canMove(from i: Int) -> Bool {
        !crashBalances.isEmpty && crashBalances[i] >= 100 && !stage2Ran
    }

    private func moveIntoIndex(from i: Int) {
        guard canMove(from: i) else { return }
        Haptics.tick()
        withAnimation(EcilyMotion.snap) {
            crashBalances[i] -= 100
            crashBalances[1] += 100
            movedIntoIndex += 100
        }
    }

    private var recoveryButton: some View {
        Button(action: runRecovery) {
            Text(stage2Ran && !stage2Landed ? "RESET THE CRASH ROUND" : "RUN THE RECOVERY YEAR")
                .font(.system(size: 12, weight: .black, design: .monospaced))
                .tracking(1.2)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(RoundedRectangle(cornerRadius: 14)
                    .fill(movedIntoIndex >= 200 || stage2Ran ? accent : fg.opacity(0.2)))
        }
        .buttonStyle(PressableButtonStyle())
        .disabled((movedIntoIndex < 200 && !stage2Ran) || stage2Landed)
        .accessibilityLabel(stage2Ran && !stage2Landed
                            ? "Reset the crash round" : "Run the recovery year")
    }

    private func runRecovery() {
        if stage2Ran && !stage2Landed {
            withAnimation(EcilyMotion.snap) {
                prepareStageTwo()
                stage2Feedback = nil
            }
            return
        }
        guard movedIntoIndex >= 200, !stage2Ran else { return }
        withAnimation(context.reduceMotion ? .easeOut(duration: 0.25) : EcilyMotion.fill) {
            stage2Ran = true
            for i in crashBalances.indices { crashBalances[i] *= Self.assets[i].years[2] }
            for i in untouchedSnapshot.indices { untouchedSnapshot[i] *= Self.assets[i].years[2] }
        }
        let rebalanced = crashBalances.reduce(0, +)
        let untouched = untouchedSnapshot.reduce(0, +)
        if rebalanced > untouched {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                withAnimation(EcilyMotion.snap) { stage2Landed = true; stage2Feedback = nil }
                Haptics.success()
                context.onAllComplete()
            }
        } else {
            Haptics.error()
            withAnimation(EcilyMotion.snap) {
                stage2Feedback = "You funded the dip by selling the OTHER risky asset — classic rebalancing pulls from the safe pile instead. Reset and move boring money."
            }
        }
    }

    // MARK: - Shared Drawing

    private func capLabel(_ text: String, size: CGFloat, tracking: CGFloat, color: Color) -> some View {
        Text(text)
            .font(.system(size: size, weight: .black, design: .monospaced))
            .tracking(tracking)
            .foregroundColor(color)
    }

    private func money(_ v: Double) -> String {
        "$" + Int(v.rounded()).formatted(.number.grouping(.automatic))
    }
}
