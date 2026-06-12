//
//  ExploreControls.swift
//  ecily
//
//  Slider-driven explore controls: the dial canvas (one input, one gauge)
//  and the drag-to-guess slider for the guess beat.
//

import SwiftUI

// MARK: - Dial

/// One input slider drives an arc gauge. Pushing the output into the goal
/// zone — finding where it cracks — completes the beat. Internal so the
/// canvas router in ExploreBeatVisuals can reach it.
struct DialCanvas: View {
    let spec: ExploreChallenge.DialSpec
    let accent: Color
    let fg: Color
    let onGoalMet: () -> Void

    @State private var input: Double = 0
    @State private var lastDetent = 0

    private var output: Double { spec.output(input) }
    private var inZone: Bool { spec.goalZone.contains(output) }
    private var outputT: Double {
        (output - spec.outputRange.lowerBound) /
        (spec.outputRange.upperBound - spec.outputRange.lowerBound)
    }
    private var inputT: Double {
        (input - spec.inputRange.lowerBound) /
        (spec.inputRange.upperBound - spec.inputRange.lowerBound)
    }

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                arc(trim: 0.75, color: fg.opacity(0.1), width: 10)
                arc(trim: 0.75 * outputT,
                    color: inZone ? EcilyDesign.Colors.error : EcilyDesign.Colors.success,
                    width: 10)
                VStack(spacing: 2) {
                    Text("\(Int(output.rounded()))")
                        .font(.system(size: 38, weight: .bold, design: .monospaced))
                        .foregroundColor(inZone ? EcilyDesign.Colors.error : fg)
                        .contentTransition(.numericText())
                        .animation(EcilyMotion.tap, value: Int(output.rounded()))
                    Text(inZone ? spec.zoneLabel : "SCORE")
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .tracking(1.5)
                        .foregroundColor(inZone ? EcilyDesign.Colors.error : fg.opacity(0.4))
                }
            }
            .frame(height: 150)
            .animation(EcilyMotion.snap, value: inZone)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(spec.inputLabel)
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                        .tracking(1.5)
                        .foregroundColor(fg.opacity(0.5))
                    Spacer()
                    Text(spec.inputFormat(input))
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(accent)
                        .contentTransition(.numericText())
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(fg.opacity(0.08))
                        Capsule().fill(accent)
                            .frame(width: max(geo.size.width * inputT, 12))
                        Circle()
                            .fill(.white)
                            .frame(width: 24, height: 24)
                            .shadow(color: .black.opacity(0.25), radius: 4, y: 1)
                            .position(x: max(geo.size.width * inputT, 12), y: geo.size.height / 2)
                    }
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { drag in
                                let t = min(max(drag.location.x / geo.size.width, 0), 1)
                                input = spec.inputRange.lowerBound +
                                        t * (spec.inputRange.upperBound - spec.inputRange.lowerBound)
                                tickDetent(t: t)
                                if inZone { onGoalMet() }
                            }
                    )
                }
                .frame(height: 28)
                .accessibilityElement()
                .accessibilityLabel(spec.inputLabel)
                .accessibilityValue(spec.inputFormat(input))
                .accessibilityAdjustableAction { direction in
                    let step = (spec.inputRange.upperBound - spec.inputRange.lowerBound) / 10
                    input = min(max(input + (direction == .increment ? step : -step),
                                    spec.inputRange.lowerBound), spec.inputRange.upperBound)
                    if inZone { onGoalMet() }
                }
            }
        }
    }

    private func arc(trim: Double, color: Color, width: CGFloat) -> some View {
        Circle()
            .trim(from: 0, to: trim)
            .stroke(color, style: .init(lineWidth: width, lineCap: .round))
            .rotationEffect(.degrees(135))
    }

    private func tickDetent(t: Double) {
        let detent = Int(t * 12)
        if detent != lastDetent {
            lastDetent = detent
            Haptics.tick()
        }
    }
}

// MARK: - Guess Slider

/// Commit an estimate before any explanation. After locking in, the real
/// answer sweeps to its position and the reveal copy lands.
struct GuessSliderView: View {
    let config: GuessConfig
    let accent: Color
    let fg: Color
    let isDark: Bool
    let reduceMotion: Bool
    @Binding var committed: Bool
    /// One-shot: the learner moved the slider — the parent keeps "Lock it in"
    /// disabled until then so the midpoint default can't be mailed in.
    let onEngaged: () -> Void

    @State private var guess: Double = 0
    @State private var hasDragged = false
    @State private var revealT: Double? = nil   // answer marker sweep target
    @State private var lastDetent = 0

    private var range: ClosedRange<Double> { config.range }
    private var guessT: Double { (guess - range.lowerBound) / (range.upperBound - range.lowerBound) }
    private var answerT: Double { (config.answer - range.lowerBound) / (range.upperBound - range.lowerBound) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(committed ? config.format(config.answer) : config.format(guess))
                .font(.system(size: 44, weight: .bold, design: .monospaced))
                .foregroundColor(committed ? EcilyDesign.Colors.success : fg)
                .contentTransition(.numericText())
                .animation(committed ? EcilyMotion.fill : EcilyMotion.tap,
                           value: committed ? config.format(config.answer) : config.format(guess))

            GeometryReader { geo in
                let w = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(fg.opacity(0.08)).frame(height: 10)
                        .frame(maxHeight: .infinity)
                    Capsule().fill(accent.opacity(committed ? 0.35 : 1))
                        .frame(width: max(w * guessT, 12), height: 10)
                        .frame(maxHeight: .infinity)
                    // Learner's marker
                    markerDot(color: accent)
                        .position(x: max(w * guessT, 12), y: geo.size.height / 2)
                    // Reality, swept in after commit
                    if let t = revealT {
                        markerDot(color: EcilyDesign.Colors.success)
                            .position(x: w * t, y: geo.size.height / 2)
                            .transition(.opacity)
                    }
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            guard !committed else { return }
                            registerDrag()
                            let t = min(max(drag.location.x / w, 0), 1)
                            guess = range.lowerBound + t * (range.upperBound - range.lowerBound)
                            let detent = Int(t * 12)
                            if detent != lastDetent { lastDetent = detent; Haptics.tick() }
                        }
                )
            }
            .frame(height: 44)
            .accessibilityElement()
            .accessibilityLabel("Your guess")
            .accessibilityValue(config.format(guess))
            .accessibilityAdjustableAction { direction in
                guard !committed else { return }
                registerDrag()
                let step = (range.upperBound - range.lowerBound) / 20
                guess = min(max(guess + (direction == .increment ? step : -step),
                                range.lowerBound), range.upperBound)
            }

            HStack {
                Text(config.format(range.lowerBound))
                Spacer()
                Text(config.format(range.upperBound))
            }
            .font(.system(size: 11, weight: .semibold, design: .monospaced))
            .foregroundColor(fg.opacity(0.35))

            if committed {
                revealPanel
                    .transition(.opacity.combined(with: .offset(y: 10)))
            } else if !hasDragged {
                Label("Drag to guess", systemImage: "arrow.left.and.right")
                    .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                    .foregroundColor(accent.opacity(0.8))
            }
        }
        .animation(EcilyMotion.snap, value: committed)
        .onAppear { guess = (range.lowerBound + range.upperBound) / 2 }
        .onChange(of: committed) { _, isCommitted in
            guard isCommitted else { return }
            withAnimation(reduceMotion ? nil : EcilyMotion.fill.delay(0.15)) {
                revealT = answerT
            }
        }
    }

    private func registerDrag() {
        guard !hasDragged else { return }
        hasDragged = true
        onEngaged()
    }

    private func markerDot(color: Color) -> some View {
        Circle()
            .fill(color)
            .frame(width: 22, height: 22)
            .overlay(Circle().strokeBorder(.white.opacity(0.85), lineWidth: 2))
            .shadow(color: color.opacity(0.4), radius: 5)
    }

    private var revealPanel: some View {
        let off = abs(guess - config.answer) / (range.upperBound - range.lowerBound)
        let verdict = off < 0.08 ? "Dead on." : (off < 0.25 ? "Close." : "Way off — most people are.")
        return VStack(alignment: .leading, spacing: 6) {
            Text(verdict)
                .font(EcilyDesign.Fonts.display(13, weight: .black))
                .foregroundColor(off < 0.25 ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning)
            Text(config.reveal)
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(fg.opacity(0.8))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(fg.opacity(isDark ? 0.07 : 0.05))
        )
        .accessibilityElement(children: .combine)
    }
}
