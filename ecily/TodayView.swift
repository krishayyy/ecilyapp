//
//  TodayView.swift
//  ecily
//
//  The never-ending surface. It does not play a playlist — it asks the engine
//  for the single next beat for THIS person, you act on it, the outcome folds
//  back into your state, and it asks again. Forever. The "why this" line shows
//  the engine meeting you where you are.
//

import SwiftUI

struct TodayView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var state: LearnerState
    @State private var beat: EngineBeat
    @State private var phase: Phase = .predict
    @State private var chosen: Int? = nil
    @State private var bloomBeat: CGFloat = 1
    @State private var revealed = false

    private enum Phase { case predict, reveal }
    private var palette: MeetYouPalette { MeetYouPalette(scheme: colorScheme) }

    init(seed: LearnerStateSeed) {
        let s = LearnerState(seed: seed)
        _state = State(initialValue: s)
        _beat = State(initialValue: FinanceEngine.next(s))
    }

    var body: some View {
        ZStack {
            palette.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                Spacer(minLength: 8)
                IridescentBloom(scheme: colorScheme, intensity: bloomBeat)
                    .frame(width: 132, height: 132)
                Spacer().frame(height: 26)
                beatBody
                    .id(beat.id)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 14)),
                                            removal: .opacity.combined(with: .offset(y: -10))))
                Spacer(minLength: 16)
            }
            .padding(.horizontal, 28)
        }
        .preferredColorScheme(colorScheme)
    }

    // MARK: Header — "why this", so the meeting-you-where-you-are is visible

    private var header: some View {
        VStack(spacing: 6) {
            Text("FOR YOU, \(state.name.uppercased())")
                .font(.system(size: 11, weight: .bold)).tracking(2)
                .foregroundColor(palette.soft)
            Text(beat.reason)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(palette.reaction)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .id("reason-\(beat.id)")
                .transition(.opacity)
        }
        .padding(.top, 14)
    }

    // MARK: Beat

    @ViewBuilder private var beatBody: some View {
        if phase == .predict {
            VStack(spacing: 22) {
                TypewriterText(text: beat.reaction,
                               font: .system(size: 18, weight: .regular),
                               color: palette.reaction, speed: 0.016)
                Text(beat.prompt)
                    .font(.system(size: 26, weight: .regular))
                    .tracking(-0.3)
                    .foregroundColor(palette.ink.opacity(palette.isDark ? 0.92 : 0.85))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: 16) {
                    ForEach(Array(beat.options.enumerated()), id: \.offset) { i, opt in
                        Button { commit(i) } label: {
                            Text(opt)
                                .font(.system(size: 21, weight: .medium))
                                .foregroundStyle(palette.tintTextGradient)
                                .frame(maxWidth: .infinity)
                                .multilineTextAlignment(.center)
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }
                .padding(.top, 4)
            }
        } else {
            VStack(spacing: 18) {
                Text(chosen == beat.correctIndex ? "Nailed it." : "Good guess — watch.")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(palette.soft)
                Text(beat.revealHeadline)
                    .font(.system(size: 30, weight: .light))
                    .tracking(-0.4)
                    .foregroundStyle(palette.tintTextGradient)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .scaleEffect(revealed ? 1 : 0.96)
                    .opacity(revealed ? 1 : 0)
                Text(beat.revealBody)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(palette.ink.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                GlassPill(title: "Next", palette: palette) { advance() }
                    .padding(.top, 6)
            }
            .onAppear {
                revealed = false
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) { revealed = true }
                Haptics.success(); EcilySound.play(.star2)
            }
        }
    }

    // MARK: Loop

    private func commit(_ i: Int) {
        Haptics.soft(); EcilySound.play(.tap)
        chosen = i
        withAnimation(.spring(response: 0.5, dampingFraction: 0.86)) { phase = .reveal }
        pulseBloom()
    }

    private func advance() {
        Haptics.medium(); EcilySound.play(.water)
        let correct = chosen == beat.correctIndex
        FinanceEngine.record(beat, correct: correct, into: &state)
        let nextBeat = FinanceEngine.next(state)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.86)) {
            beat = nextBeat
            phase = .predict
            chosen = nil
        }
        pulseBloom()
    }

    private func pulseBloom() {
        guard !reduceMotion else { return }
        withAnimation(.easeOut(duration: 0.28)) { bloomBeat = 1.08 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeInOut(duration: 0.9)) { bloomBeat = 1 }
        }
    }

    // MARK: Debug seed (for -open-screen today -state broke|debt|invest)

    static func debugSeed() -> LearnerStateSeed {
        var s = LearnerStateSeed(); s.name = "Maya"
        let args = ProcessInfo.processInfo.arguments
        let kind = args.firstIndex(of: "-state").flatMap { args.indices.contains($0 + 1) ? args[$0 + 1] : nil } ?? "broke"
        switch kind {
        case "debt":
            s.stage = .fewYearsIn; s.income = .fullTime; s.feeling = .stressed; s.goal = .payOff; s.monthly = 400
        case "invest":
            s.stage = .justStarted; s.income = .partTime; s.feeling = .curious; s.goal = .invest; s.monthly = 300
        default: // broke student
            s.stage = .inSchool; s.income = .allowance; s.feeling = .stressed; s.goal = .saveMore; s.monthly = 40
        }
        return s
    }
}
