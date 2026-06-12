//
//  ExploreBeatVisuals.swift
//  ecily
//
//  The manipulable canvases behind the explore beat. Fingers first: every
//  canvas responds to a drag within one frame, ticks haptic detents at
//  milestones, and settles when the goal lands. Slider-driven controls
//  (dial, guess) live in ExploreControls.swift.
//

import SwiftUI

// MARK: - Explore Canvas (router)

struct ExploreCanvasView: View {
    let challenge: ExploreChallenge
    let accent: Color
    let fg: Color
    let isDark: Bool
    let reduceMotion: Bool
    /// One-shot: the goal landed. Unlocks Continue upstream.
    let onGoalMet: () -> Void

    @State private var goalMet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            canvas
                .frame(maxWidth: .infinity)
                .padding(18)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(fg.opacity(isDark ? 0.05 : 0.03))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .strokeBorder(
                                    goalMet ? EcilyDesign.Colors.success.opacity(0.55) : fg.opacity(0.10),
                                    lineWidth: goalMet ? 1.5 : 1
                                )
                        )
                )
                .animation(EcilyMotion.snap, value: goalMet)

            goalPill
        }
    }

    @ViewBuilder
    private var canvas: some View {
        if let spec = challenge.curve {
            CurveScrubCanvas(spec: spec, accent: accent, fg: fg,
                             reduceMotion: reduceMotion, onGoalMet: markGoal)
        } else if let spec = challenge.allocation {
            AllocationCanvas(spec: spec, accent: accent, fg: fg,
                             isDark: isDark, onGoalMet: markGoal)
        } else if let spec = challenge.dial {
            DialCanvas(spec: spec, accent: accent, fg: fg, onGoalMet: markGoal)
        } else if let spec = challenge.buckets {
            BucketSortCanvas(spec: spec, accent: accent, fg: fg,
                             isDark: isDark, reduceMotion: reduceMotion, onGoalMet: markGoal)
        }
    }

    /// Goal → insight swap: the instruction dissolves and the payoff line
    /// lands in its place, so the canvas itself delivers the teaching moment.
    private var goalPill: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: goalMet ? "checkmark.circle.fill" : "hand.draw.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(goalMet ? EcilyDesign.Colors.success : accent)
                .padding(.top, 1)
            Text(goalMet ? challenge.insight : challenge.goal)
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(fg.opacity(goalMet ? 0.85 : 0.7))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(EcilyMotion.snap, value: goalMet)
        .accessibilityElement(children: .combine)
    }

    private func markGoal() {
        guard !goalMet else { return }
        withAnimation(EcilyMotion.snap) { goalMet = true }
        Haptics.success()
        onGoalMet()
    }
}

// MARK: - Curve Scrub

/// Drag anywhere to scrub time; the marker rides the curve and the readout
/// follows. Crossing the dashed target line completes the goal.
private struct CurveScrubCanvas: View {
    let spec: ExploreChallenge.CurveSpec
    let accent: Color
    let fg: Color
    let reduceMotion: Bool
    let onGoalMet: () -> Void

    @State private var x: Double = 0          // current scrub position (domain units)
    @State private var lastDetent = 0
    @State private var hasScrubbed = false

    private var domain: ClosedRange<Double> { spec.years }
    private var currentValue: Double { spec.value(x) }
    private var goalReached: Bool {
        spec.rising ? currentValue >= spec.targetValue : currentValue <= spec.targetValue
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Readout — the number IS the headline
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(spec.format(currentValue))
                    .font(.system(size: 40, weight: .bold, design: .monospaced))
                    .foregroundColor(goalReached ? EcilyDesign.Colors.success : fg)
                    .contentTransition(.numericText())
                    .animation(EcilyMotion.tap, value: spec.format(currentValue))
                Text("\(Int(x.rounded())) \(spec.axisUnit)")
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundColor(fg.opacity(0.45))
                    .contentTransition(.numericText())
            }
            Text(spec.startLabel.uppercased())
                .font(EcilyDesign.Fonts.display(10, weight: .bold))
                .tracking(1.5)
                .foregroundColor(fg.opacity(0.4))

            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                ZStack {
                    // Target line
                    targetLine(width: w, height: h)
                    // Curve up to scrub position, then ghost of the rest
                    curvePath(width: w, height: h, through: domain.upperBound)
                        .stroke(fg.opacity(0.12), style: .init(lineWidth: 2, lineCap: .round))
                    curvePath(width: w, height: h, through: x)
                        .stroke(goalReached ? EcilyDesign.Colors.success : accent,
                                style: .init(lineWidth: 3, lineCap: .round))
                    // Marker
                    Circle()
                        .fill(goalReached ? EcilyDesign.Colors.success : accent)
                        .frame(width: 14, height: 14)
                        .overlay(Circle().strokeBorder(.white.opacity(0.8), lineWidth: 2))
                        .position(point(for: x, width: w, height: h))
                        .shadow(color: accent.opacity(0.4), radius: 6)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            hasScrubbed = true
                            let t = min(max(drag.location.x / w, 0), 1)
                            x = domain.lowerBound + t * (domain.upperBound - domain.lowerBound)
                            tickDetent(t: t)
                            if goalReached { onGoalMet() }
                        }
                )
            }
            .frame(height: 150)
            .accessibilityElement()
            .accessibilityLabel("Time scrubber")
            .accessibilityValue("\(Int(x.rounded())) \(spec.axisUnit), \(spec.format(currentValue))")
            .accessibilityAdjustableAction { direction in
                let step = (domain.upperBound - domain.lowerBound) / 10
                x = min(max(x + (direction == .increment ? step : -step),
                            domain.lowerBound), domain.upperBound)
                if goalReached { onGoalMet() }
            }

            if !hasScrubbed {
                Label("Drag across the chart", systemImage: "arrow.left.and.right")
                    .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                    .foregroundColor(accent.opacity(0.8))
                    .transition(.opacity)
            }
        }
        .animation(EcilyMotion.snap, value: hasScrubbed)
    }

    private var valueBounds: (lo: Double, hi: Double) {
        let samples = stride(from: domain.lowerBound, through: domain.upperBound,
                             by: (domain.upperBound - domain.lowerBound) / 40)
            .map(spec.value)
        let lo = min(samples.min() ?? 0, spec.targetValue)
        let hi = max(samples.max() ?? 1, spec.targetValue)
        return (lo - (hi - lo) * 0.06, hi + (hi - lo) * 0.06)
    }

    private func point(for px: Double, width: CGFloat, height: CGFloat) -> CGPoint {
        let (lo, hi) = valueBounds
        let t = (px - domain.lowerBound) / (domain.upperBound - domain.lowerBound)
        let vy = (spec.value(px) - lo) / (hi - lo)
        return CGPoint(x: t * width, y: height * (1 - vy))
    }

    private func curvePath(width: CGFloat, height: CGFloat, through end: Double) -> Path {
        Path { p in
            let steps = 60
            for i in 0...steps {
                let px = domain.lowerBound + Double(i) / Double(steps) * (end - domain.lowerBound)
                let pt = point(for: px, width: width, height: height)
                i == 0 ? p.move(to: pt) : p.addLine(to: pt)
            }
        }
    }

    private func targetLine(width: CGFloat, height: CGFloat) -> some View {
        let (lo, hi) = valueBounds
        let y = height * (1 - (spec.targetValue - lo) / (hi - lo))
        return ZStack(alignment: .topTrailing) {
            Path { p in
                p.move(to: CGPoint(x: 0, y: y))
                p.addLine(to: CGPoint(x: width, y: y))
            }
            .stroke(fg.opacity(0.3), style: .init(lineWidth: 1, dash: [4, 4]))
            Text(spec.targetLabel)
                .font(.system(size: 9, weight: .black, design: .monospaced))
                .tracking(1.2)
                .foregroundColor(goalReached ? EcilyDesign.Colors.success : fg.opacity(0.45))
                .position(x: width - 50, y: max(y - 12, 8))
        }
    }

    /// Haptic detent every tenth of the domain — the scrub feels notched.
    private func tickDetent(t: Double) {
        let detent = Int(t * 10)
        if detent != lastDetent {
            lastDetent = detent
            Haptics.tick()
        }
    }
}

// MARK: - Allocation

/// Drag each row to set its share; the others rebalance to keep 100%.
/// All rows inside tolerance of their targets → goal.
private struct AllocationCanvas: View {
    let spec: ExploreChallenge.AllocationSpec
    let accent: Color
    let fg: Color
    let isDark: Bool
    let onGoalMet: () -> Void

    @State private var values: [Double] = []
    @State private var lastTick: [Int] = []

    private var balanced: Bool {
        guard values.count == spec.segments.count else { return false }
        return zip(values, spec.segments).allSatisfy { abs($0 - $1.target) <= spec.tolerance }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(spec.total.uppercased())
                .font(EcilyDesign.Fonts.display(10, weight: .bold))
                .tracking(1.5)
                .foregroundColor(fg.opacity(0.4))

            ForEach(Array(spec.segments.enumerated()), id: \.offset) { i, seg in
                segmentRow(index: i, segment: seg)
            }
        }
        .onAppear {
            guard values.isEmpty else { return }
            // Start deliberately wrong — even thirds — so there's a puzzle.
            let even = 100.0 / Double(spec.segments.count)
            values = Array(repeating: even, count: spec.segments.count)
            lastTick = Array(repeating: 0, count: spec.segments.count)
        }
    }

    private func segmentRow(index: Int, segment: (name: String, icon: String, target: Double)) -> some View {
        let value = values.indices.contains(index) ? values[index] : 0
        let onTarget = abs(value - segment.target) <= spec.tolerance
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label(segment.name, systemImage: segment.icon)
                    .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                    .foregroundColor(fg.opacity(0.8))
                Spacer()
                Text("\(Int(value.rounded()))%")
                    .font(.system(size: 15, weight: .bold, design: .monospaced))
                    .foregroundColor(onTarget ? EcilyDesign.Colors.success : fg)
                    .contentTransition(.numericText())
                if onTarget {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(EcilyDesign.Colors.success)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(fg.opacity(0.08))
                    Capsule()
                        .fill(onTarget ? EcilyDesign.Colors.success : accent)
                        .frame(width: max(geo.size.width * value / 100, 12))
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            set(index: index,
                                to: min(max(Double(drag.location.x / geo.size.width) * 100, 0), 100))
                        }
                )
            }
            .frame(height: 26)
            .accessibilityElement()
            .accessibilityLabel(segment.name)
            .accessibilityValue("\(Int(value.rounded())) percent")
            .accessibilityAdjustableAction { direction in
                set(index: index, to: value + (direction == .increment ? 5 : -5))
            }
        }
        .animation(EcilyMotion.tap, value: onTarget)
    }

    /// Pin the dragged row, scale the rest to absorb the remainder — the pie
    /// constraint (sum = 100) stays true without fighting the finger.
    private func set(index: Int, to newValue: Double) {
        guard values.indices.contains(index) else { return }
        let clamped = min(max(newValue, 0), 100)
        let othersTotal = values.enumerated().filter { $0.offset != index }.map(\.element).reduce(0, +)
        let remaining = 100 - clamped
        for i in values.indices where i != index {
            values[i] = othersTotal > 0 ? values[i] / othersTotal * remaining
                                        : remaining / Double(values.count - 1)
        }
        values[index] = clamped

        let tick = Int(clamped / 5)
        if lastTick.indices.contains(index), tick != lastTick[index] {
            lastTick[index] = tick
            Haptics.tick()
        }
        if balanced { onGoalMet() }
    }
}

// MARK: - Bucket Sort

/// One item at a time, two buckets. A wrong pick shakes and re-presents the
/// item; sorting all of them correctly completes the beat.
private struct BucketSortCanvas: View {
    let spec: ExploreChallenge.BucketSpec
    let accent: Color
    let fg: Color
    let isDark: Bool
    let reduceMotion: Bool
    let onGoalMet: () -> Void

    @State private var itemIndex = 0
    @State private var shakeTrigger = 0
    @State private var sortedCount = 0

    private var done: Bool { itemIndex >= spec.items.count }

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 5) {
                ForEach(0..<spec.items.count, id: \.self) { i in
                    Capsule()
                        .fill(i < sortedCount ? EcilyDesign.Colors.success : fg.opacity(0.12))
                        .frame(width: i < sortedCount ? 18 : 6, height: 5)
                        .animation(EcilyMotion.tap, value: sortedCount)
                }
            }

            if done {
                Label("All sorted", systemImage: "checkmark.seal.fill")
                    .font(EcilyDesign.Fonts.display(16, weight: .bold))
                    .foregroundColor(EcilyDesign.Colors.success)
                    .frame(height: 84)
                    .transition(.opacity)
            } else {
                let item = spec.items[itemIndex]
                VStack(spacing: 6) {
                    Image(systemName: item.icon)
                        .font(.system(size: 26, weight: .medium))
                        .foregroundStyle(accent)
                    Text(item.name)
                        .font(EcilyDesign.Fonts.display(17, weight: .bold))
                        .foregroundColor(fg)
                }
                .frame(height: 84)
                .id(itemIndex)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(y: 10)),
                    removal: .opacity
                ))
                .modifier(ShakeEffect(travel: 7, shakes: 3,
                                      animatableData: CGFloat(shakeTrigger)))
            }

            HStack(spacing: 12) {
                bucketButton(label: spec.leftLabel, isLeft: true,
                             color: EcilyDesign.Colors.success)
                bucketButton(label: spec.rightLabel, isLeft: false,
                             color: EcilyDesign.Colors.xpBlue)
            }
        }
        .animation(EcilyMotion.snap, value: itemIndex)
    }

    private func bucketButton(label: String, isLeft: Bool, color: Color) -> some View {
        Button {
            guard !done else { return }
            let item = spec.items[itemIndex]
            if item.isLeft == isLeft {
                Haptics.tap()
                sortedCount += 1
                withAnimation(EcilyMotion.snap) { itemIndex += 1 }
                if itemIndex >= spec.items.count { onGoalMet() }
            } else {
                Haptics.error()
                if !reduceMotion {
                    withAnimation(.linear(duration: 0.3)) { shakeTrigger += 1 }
                }
            }
        } label: {
            Text(label)
                .font(EcilyDesign.Fonts.display(13, weight: .black))
                .tracking(1.5)
                .foregroundColor(color)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(color.opacity(0.12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(color.opacity(0.35), lineWidth: 1)
                        )
                )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(done)
    }
}
