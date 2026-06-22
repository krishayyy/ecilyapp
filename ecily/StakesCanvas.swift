//
//  StakesCanvas.swift
//  ecily
//
//  The renderer for the one graded, LOSABLE beat (`.decide`). It hosts the
//  three-phase true-manipulation loop every lesson plugs into:
//
//    1) PREDICT — commit a belief (pin a marker you can't un-see).
//    2) ACT     — manipulate a LOSABLE input (a fork pick, a dial value, an
//                 allocation split, or a sequence of verdicts).
//    3) REVEAL  — real math runs the committed action forward; the frozen
//                 prediction sits next to reality, and the GAP is the lesson.
//
//  Contract (stakes_spec §1.3/§1.4, §6):
//    • The gate opens on RESOLVE, never on correctness — a wrong-but-resolved
//      choice still continues; the learner is allowed to fail and feel it.
//    • A miss is honest amber + a felt cost + a LossBurst, never a green flash.
//    • `simulate` runs real math; this view never decides right/wrong itself.
//    • House style only: EcilyMotion (+ adapted), Haptics, EcilySound, ChoreoBag
//      (cancelled on disappear), EcilyDesign tokens, reduce-motion everywhere.
//
//  The renderer dispatches on `config.choiceSpace` (the input mechanic), so the
//  fleet earns true manipulation for a lesson by authoring a `DecisionConfig`
//  in a per-world `DecisionLibrary` partial — not by writing a new SwiftUI view.
//

import SwiftUI

struct DecideBeat: View {
    let config: DecisionConfig
    let accent: Color
    let fg: Color
    let isDark: Bool
    let reduceMotion: Bool
    /// Fires once when the prediction is locked.
    let onCommit: () -> Void
    /// Fires once after the real math runs, carrying the felt outcome.
    let onResolve: (DecisionOutcome) -> Void
    /// Debug-only: jump straight to the act phase so the losable action surface
    /// can be screenshot-verified without committing a prediction first.
    var debugStartInAct: Bool = false
    /// Debug-only: fill a default (losing) action and run it, landing in reveal.
    var debugStartInReveal: Bool = false

    private enum Phase { case predict, act, reveal }
    @State private var phase: Phase = .predict

    // Prediction
    @State private var predictionPick: Int? = nil
    @State private var committedPrediction: Int? = nil

    // Action state (only the one matching the choiceSpace is used)
    @State private var forkPick: String? = nil
    @State private var dialValue: Double = 0
    @State private var dialStarted = false
    @State private var allocation: [String: Double] = [:]
    @State private var verdicts: [Int?] = []

    // Outcome
    @State private var outcome: DecisionOutcome? = nil
    @State private var reported = false
    @State private var winBurst = 0
    @State private var lossBurst = 0
    @State private var impactTick = false

    @StateObject private var choreo = ChoreoBag()

    private var motion: Animation { EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion) }
    private var snap: Animation { EcilyMotion.adapted(EcilyMotion.snap, reduceMotion: reduceMotion) }

    var body: some View {
        VStack(spacing: 18) {
            header
            switch phase {
            case .predict: predictPhase
            case .act:     actPhase
            case .reveal:  revealPhase
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            setup()
            if debugStartInAct { committedPrediction = 0; phase = .act }
            if debugStartInReveal { committedPrediction = 0; debugFillDefault(); run() }
        }
        .onDisappear { choreo.cancelAll() }
        .animation(motion, value: phase)
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 8) {
            Text(config.eyebrow)
                .font(EcilyDesign.Fonts.mono(11, weight: .black))
                .tracking(1.6)
                .foregroundColor(accent)
            Spacer()
            phaseDots
        }
    }

    private var phaseDots: some View {
        HStack(spacing: 5) {
            ForEach(0..<3, id: \.self) { i in
                Capsule()
                    .fill(i <= phaseIndex ? accent : fg.opacity(0.15))
                    .frame(width: i == phaseIndex ? 16 : 6, height: 6)
            }
        }
        .animation(motion, value: phaseIndex)
    }

    private var phaseIndex: Int {
        switch phase { case .predict: return 0; case .act: return 1; case .reveal: return 2 }
    }

    // MARK: - Phase 1: Predict

    private var predictPhase: some View {
        VStack(alignment: .leading, spacing: 20) {
            StakesHero(config: config, accent: accent, fg: fg,
                       isDark: isDark, reduceMotion: reduceMotion)

            VStack(alignment: .leading, spacing: 6) {
                Text("YOUR CALL")
                    .font(EcilyDesign.Fonts.mono(10, weight: .black)).tracking(2.0)
                    .foregroundColor(accent.opacity(0.9))
                Text(config.predictionPrompt)
                    .font(EcilyDesign.Fonts.display(22, weight: .bold))
                    .foregroundColor(fg)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(spacing: 10) {
                ForEach(config.predictionOptions.indices, id: \.self) { i in
                    predictionChip(i)
                }
            }

            if let note = config.honestyNote { honestyTag(note) }

            EcilyPrimaryCTA(
                title: "Lock it in", accent: accent,
                isEnabled: predictionPick != nil, fg: fg
            ) { commit() }
            .padding(.top, 4)
        }
    }

    /// Map a directional prediction ("buys more" / "stays the same" / "buys less")
    /// to an arrow, so the very common up/same/down prediction reads at a glance.
    private func directionIcon(_ text: String) -> String? {
        let t = text.lowercased()
        if t.contains("more") || t.contains(" up") || t.contains("grow") || t.contains("higher") || t.contains("rise") || t.contains("most") { return "arrow.up.forward" }
        if t.contains("less") || t.contains("down") || t.contains("lose") || t.contains("lower") || t.contains("shrink") || t.contains("drop") || t.contains("none") || t.contains("almost no") { return "arrow.down.forward" }
        if t.contains("same") || t.contains("even") || t.contains("flat") || t.contains("half") || t.contains("break") { return "arrow.right" }
        return nil
    }

    private func predictionChip(_ i: Int) -> some View {
        let isPicked = predictionPick == i
        let dir = directionIcon(config.predictionOptions[i])
        return Button {
            Haptics.tap()
            withAnimation(snap) { predictionPick = i }
        } label: {
            HStack(spacing: 14) {
                if let dir {
                    Image(systemName: dir)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(isPicked ? accent : fg.opacity(0.40))
                        .frame(width: 22)
                }
                Text(config.predictionOptions[i])
                    .font(EcilyDesign.Fonts.display(16, weight: .semibold))
                    .foregroundColor(fg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Circle()
                    .strokeBorder(isPicked ? accent : fg.opacity(0.22),
                                  lineWidth: isPicked ? 6 : 1.5)
                    .frame(width: 20, height: 20)
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isPicked ? accent.opacity(isDark ? 0.16 : 0.12) : fg.opacity(isDark ? 0.05 : 0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(isPicked ? accent.opacity(0.7) : fg.opacity(0.10),
                                          lineWidth: isPicked ? 1.5 : 1)
                    )
            )
            .shadow(color: isPicked ? accent.opacity(isDark ? 0.20 : 0.14) : .clear, radius: 10, y: 4)
        }
        .buttonStyle(PressableButtonStyle())
    }

    // MARK: - Phase 2: Act

    private var actPhase: some View {
        VStack(alignment: .leading, spacing: 14) {
            committedPredictionPill

            Text(config.actionPrompt)
                .font(EcilyDesign.Fonts.display(18, weight: .bold))
                .foregroundColor(fg)
                .fixedSize(horizontal: false, vertical: true)

            ExploreCanvasChrome(accent: accent, fg: fg, isDark: isDark, succeeded: false) {
                actionSurface
            }

            EcilyPrimaryCTA(
                title: "Run it", accent: accent,
                isEnabled: canRun, fg: fg
            ) { run() }
        }
    }

    private var committedPredictionPill: some View {
        Group {
            if let p = committedPrediction {
                HStack(spacing: 6) {
                    Image(systemName: "pin.fill").font(.system(size: 10))
                    Text("Your call: ").font(EcilyDesign.Fonts.sans(12.5, weight: .medium))
                    + Text(config.predictionOptions[p]).font(EcilyDesign.Fonts.sans(12.5, weight: .bold))
                }
                .foregroundColor(fg.opacity(0.6))
            }
        }
    }

    @ViewBuilder private var actionSurface: some View {
        switch config.choiceSpace {
        case .fork(let choices):              forkSurface(choices)
        case .dial(let r, let s, _, let f):   dialSurface(range: r, step: s, format: f)
        case .allocate(let buckets, let t):   allocateSurface(buckets, total: t)
        case .sequence(let rounds):           sequenceSurface(rounds)
        }
    }

    // Fork: discrete options, ≥1 loses.
    private func forkSurface(_ choices: [Choice]) -> some View {
        VStack(spacing: 10) {
            ForEach(choices) { c in
                let isPicked = forkPick == c.id
                Button {
                    Haptics.tick()
                    withAnimation(snap) { forkPick = c.id }
                } label: {
                    HStack(spacing: 12) {
                        if let icon = c.icon {
                            Image(systemName: icon).foregroundColor(isPicked ? accent : fg.opacity(0.5))
                                .frame(width: 22)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(c.label)
                                .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                                .foregroundColor(fg)
                            if let sub = c.subtitle {
                                Text(sub)
                                    .font(EcilyDesign.Fonts.sans(11.5, weight: .medium))
                                    .foregroundColor(fg.opacity(0.5))
                            }
                        }
                        Spacer()
                        Image(systemName: isPicked ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(isPicked ? accent : fg.opacity(0.25))
                    }
                    .padding(.vertical, 14).padding(.horizontal, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(isPicked ? accent.opacity(isDark ? 0.14 : 0.10) : fg.opacity(isDark ? 0.05 : 0.04))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(isPicked ? accent.opacity(0.6) : fg.opacity(0.08),
                                              lineWidth: isPicked ? 1.5 : 1))
                    )
                    .shadow(color: isPicked ? accent.opacity(isDark ? 0.18 : 0.12) : .clear, radius: 8, y: 3)
                }
                .buttonStyle(PressableButtonStyle())
            }
        }
    }

    // Dial: commit a number; off-optimum bleeds a meter.
    private func dialSurface(range: ClosedRange<Double>, step: Double, format: ValueFormat) -> some View {
        VStack(spacing: 16) {
            ValuePill(label: "YOUR CALL", value: format.string(dialValue),
                      color: accent, fg: fg, isActive: dialStarted)
            Slider(value: $dialValue, in: range, step: step) { editing in
                if editing { dialStarted = true }
            }
            .tint(accent)
            .onChange(of: dialValue) { _, _ in
                dialStarted = true
                Haptics.tick()
            }
            HStack {
                Text(format.string(range.lowerBound))
                Spacer()
                Text(format.string(range.upperBound))
            }
            .font(EcilyDesign.Fonts.mono(10, weight: .medium))
            .foregroundColor(fg.opacity(0.4))
        }
    }

    // Allocate: pour a fixed pot into buckets in chunks; every dollar gets a job.
    private func allocateSurface(_ buckets: [Bucket], total: Double) -> some View {
        let chunk = total / 20.0   // finer than /10 so specific per-bucket targets are reachable
        let placed = allocation.values.reduce(0, +)
        let remaining = max(0, total - placed)
        return VStack(spacing: 12) {
            HStack {
                Text("LEFT TO PLACE")
                    .font(EcilyDesign.Fonts.mono(10, weight: .black)).tracking(1.2)
                    .foregroundColor(fg.opacity(0.5))
                Spacer()
                Text(EcilyFormat.currency(remaining))
                    .font(EcilyDesign.Fonts.mono(16, weight: .bold))
                    .foregroundColor(remaining > 0.01 ? accent : EcilyDesign.Colors.success)
                    .contentTransition(.numericText())
            }
            ForEach(buckets) { b in
                allocateRow(b, chunk: chunk, total: total, remaining: remaining)
            }
        }
    }

    private func allocateRow(_ b: Bucket, chunk: Double, total: Double, remaining: Double) -> some View {
        let amount = allocation[b.id] ?? 0
        let frac = total > 0 ? amount / total : 0
        return VStack(spacing: 6) {
            HStack(spacing: 10) {
                if let icon = b.icon {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(accent.opacity(0.8))
                        .frame(width: 22)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(b.label)
                        .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                        .foregroundColor(fg)
                    if let sub = b.subtitle {
                        Text(sub)
                            .font(EcilyDesign.Fonts.sans(11, weight: .medium))
                            .foregroundColor(fg.opacity(0.5))
                    }
                }
                Spacer()
                Text(EcilyFormat.currency(amount))
                    .font(EcilyDesign.Fonts.mono(14, weight: .bold))
                    .foregroundColor(accent)
                    .contentTransition(.numericText())
                stepButton("minus", enabled: amount > 0.01) {
                    allocation[b.id] = max(0, amount - chunk)
                    Haptics.tick()
                }
                stepButton("plus", enabled: remaining > 0.01) {
                    allocation[b.id] = amount + min(chunk, remaining)
                    Haptics.tick(); EcilySound.play(.coinTick)
                }
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(fg.opacity(0.08))
                    Capsule().fill(accent.opacity(0.7))
                        .frame(width: max(0, geo.size.width * frac))
                }
            }
            .frame(height: 7)
            .animation(EcilyMotion.adapted(EcilyMotion.fill, reduceMotion: reduceMotion), value: amount)
        }
    }

    private func stepButton(_ symbol: String, enabled: Bool, _ action: @escaping () -> Void) -> some View {
        Button { withAnimation(snap) { action() } } label: {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(enabled ? fg : fg.opacity(0.25))
                .frame(width: 34, height: 34)
                .background(Circle().fill(enabled ? accent.opacity(0.12) : fg.opacity(0.05)))
                .contentShape(Circle())
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(!enabled)
    }

    // Sequence: N committed verdicts, each can be wrong.
    private func sequenceSurface(_ rounds: [Round]) -> some View {
        VStack(spacing: 14) {
            ForEach(rounds.indices, id: \.self) { i in
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(i + 1). \(rounds[i].prompt)")
                        .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                        .foregroundColor(fg)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 8) {
                        ForEach(rounds[i].options.indices, id: \.self) { j in
                            let picked = (i < verdicts.count) && verdicts[i] == j
                            Button {
                                Haptics.tick()
                                if i < verdicts.count {
                                    withAnimation(snap) { verdicts[i] = j }
                                }
                            } label: {
                                Text(rounds[i].options[j])
                                    .font(EcilyDesign.Fonts.sans(12.5, weight: .semibold))
                                    .foregroundColor(picked ? .white : fg)
                                    .padding(.vertical, 9).padding(.horizontal, 14)
                                    .background(
                                        Capsule().fill(picked ? accent : fg.opacity(0.06))
                                    )
                            }
                            .buttonStyle(PressableButtonStyle())
                        }
                    }
                }
            }
        }
    }

    // MARK: - Phase 3: Reveal

    @ViewBuilder private var revealPhase: some View {
        if let o = outcome {
            let resultColor = o.met ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning
            VStack(alignment: .leading, spacing: 18) {
                Text(o.met ? "YOU BEAT IT" : "THAT COST YOU")
                    .font(EcilyDesign.Fonts.mono(11, weight: .black)).tracking(2.0)
                    .foregroundColor(resultColor)

                // The gut-punch: where you started vs what reality produced, shown
                // as a bar that fell short (or grew past) the start.
                gapHero(o, resultColor: resultColor)
                    .overlay(alignment: .topTrailing) {
                        if o.met {
                            SuccessBurst(color: EcilyDesign.Colors.success, trigger: winBurst, reduceMotion: reduceMotion)
                        } else {
                            LossBurst(trigger: lossBurst, reduceMotion: reduceMotion)
                        }
                    }

                // The single prominent verdict sentence (the felt cost).
                Text(o.feltCostString)
                    .font(EcilyDesign.Fonts.display(17, weight: .semibold))
                    .foregroundColor(resultColor)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                // Your committed belief vs reality — struck through if you were wrong.
                if let p = committedPrediction {
                    HStack(spacing: 8) {
                        Image(systemName: predictionWasRight ? "checkmark.circle.fill" : "xmark.circle")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(predictionWasRight ? EcilyDesign.Colors.success : fg.opacity(0.4))
                        Text("You said \u{201C}\(config.predictionOptions[p])\u{201D}")
                            .font(EcilyDesign.Fonts.sans(13, weight: .medium))
                            .foregroundColor(fg.opacity(0.6))
                            .strikethrough(!predictionWasRight, color: fg.opacity(0.45))
                    }
                }

                // The lesson, in neutral so it doesn't compete with the verdict.
                insightRow(config.teach(o), met: o.met)

                if o.choiceLabel != o.bestLabel {
                    Text("You picked \(o.choiceLabel). Best play: \(o.bestLabel).")
                        .font(EcilyDesign.Fonts.sans(12.5, weight: .medium))
                        .foregroundColor(fg.opacity(0.5))
                        .fixedSize(horizontal: false, vertical: true)
                }

                if let note = config.honestyNote { honestyTag(note) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .ecilyImpact(trigger: impactTick, flashColor: EcilyDesign.Colors.error, hapticStyle: .heavy)
            .transition(.opacity.combined(with: .offset(y: 10)))
        }
    }

    private func gapHero(_ o: DecisionOutcome, resultColor: Color) -> some View {
        let denom = max(o.predicted, o.actual, 0.0001)
        let predFrac = CGFloat(min(1, max(0, o.predicted / denom)))
        let actFrac  = CGFloat(min(1, max(0, o.actual / denom)))
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("YOU STARTED")
                        .font(EcilyDesign.Fonts.mono(9, weight: .black)).tracking(1.4)
                        .foregroundColor(fg.opacity(0.4))
                    Text(o.actualFormat.string(o.predicted))
                        .font(EcilyDesign.Fonts.mono(15, weight: .bold))
                        .foregroundColor(fg.opacity(0.6))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text(o.met ? "YOU ENDED" : "NOW WORTH")
                        .font(EcilyDesign.Fonts.mono(9, weight: .black)).tracking(1.4)
                        .foregroundColor(resultColor)
                    RollingNumber(value: o.actual,
                                  font: EcilyDesign.Fonts.mono(30, weight: .bold),
                                  color: resultColor,
                                  format: { o.actualString ?? o.actualFormat.string($0) })
                }
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(fg.opacity(0.10))
                    Capsule().fill(fg.opacity(0.18)).frame(width: geo.size.width * predFrac)   // ghost of the start
                    Capsule().fill(resultColor).frame(width: geo.size.width * actFrac)          // where it landed
                }
            }
            .frame(height: 12)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(resultColor.opacity(isDark ? 0.08 : 0.06))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(resultColor.opacity(0.20), lineWidth: 1))
        )
    }

    private func insightRow(_ text: String, met: Bool) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: met ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .font(EcilyDesign.Fonts.sans(15, weight: .semibold))
                .foregroundStyle(met ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning)
                .padding(.top, 1)
            Text(text)
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(fg.opacity(0.85))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func honestyTag(_ note: String) -> some View {
        HStack(alignment: .top, spacing: 7) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 11))
                .foregroundColor(accent.opacity(0.65))
                .padding(.top, 1)
            Text(note)
                .font(EcilyDesign.Fonts.sans(11.5, weight: .medium))
                .foregroundColor(fg.opacity(0.5))
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Logic

    private var predictionWasRight: Bool {
        guard config.predictionAnswerIndex >= 0, let p = committedPrediction else { return false }
        return p == config.predictionAnswerIndex
    }

    private var canRun: Bool {
        switch config.choiceSpace {
        case .fork:                       return forkPick != nil
        case .dial:                       return dialStarted
        case .allocate(_, let total):     return abs(total - allocation.values.reduce(0, +)) < 0.5
        case .sequence(let rounds):       return verdicts.count == rounds.count && !verdicts.contains(nil)
        }
    }

    private func currentAction() -> DecisionAction? {
        switch config.choiceSpace {
        case .fork(let choices):
            guard let id = forkPick, let c = choices.first(where: { $0.id == id }) else { return nil }
            return .pick(c)
        case .dial:
            guard dialStarted else { return nil }
            return .value(dialValue)
        case .allocate:
            return .split(allocation)
        case .sequence(let rounds):
            guard verdicts.count == rounds.count, !verdicts.contains(nil) else { return nil }
            return .verdicts(verdicts.compactMap { $0 })
        }
    }

    private func setup() {
        switch config.choiceSpace {
        case .dial(_, _, let initial, _):
            dialValue = initial
        case .allocate(let buckets, _):
            for b in buckets where allocation[b.id] == nil { allocation[b.id] = 0 }
        case .sequence(let rounds):
            if verdicts.isEmpty { verdicts = Array(repeating: nil, count: rounds.count) }
        case .fork:
            break
        }
    }

    /// Debug-only: populate a plausible (often losing) action so the reveal can
    /// be screenshot-verified.
    private func debugFillDefault() {
        switch config.choiceSpace {
        case .fork(let choices):          forkPick = choices.first?.id
        case .dial(_, _, let initial, _): dialValue = initial; dialStarted = true
        case .allocate(let buckets, let total):
            if let first = buckets.first { allocation[first.id] = total }   // all in one vault
        case .sequence(let rounds):       verdicts = Array(repeating: 0, count: rounds.count)
        }
    }

    private func commit() {
        guard let pick = predictionPick, committedPrediction == nil else { return }
        committedPrediction = pick
        Haptics.heavy()
        EcilySound.play(.tap)
        onCommit()
        withAnimation(motion) { phase = .act }
    }

    private func run() {
        guard !reported, let action = currentAction() else { return }
        let o = config.simulate(action)
        outcome = o
        reported = true
        if o.met {
            winBurst += 1
            Haptics.success(); EcilySound.play(.correct)
        } else {
            lossBurst += 1
            impactTick.toggle()
            Haptics.error(); EcilySound.play(.incorrect)
        }
        withAnimation(EcilyMotion.adapted(EcilyMotion.reveal, reduceMotion: reduceMotion)) { phase = .reveal }
        // Hand the felt outcome up: scoring + recap + gate-open live in the player.
        onResolve(o)
    }
}
