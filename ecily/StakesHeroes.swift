//
//  StakesHeroes.swift
//  ecily
//
//  The concept hero for a `.decide` beat: a bespoke, animated visual that
//  anchors the QUESTION in its situation before the learner predicts. One hero
//  per archetype, data-driven off the DecisionConfig + the world accent, so the
//  predict screen reads as a crafted moment, not a multiple-choice poll.
//
//  House rules: no pure black, no neon glow, no gradient text, muted accents,
//  ease-out/spring entries only, full reduce-motion paths.
//

import SwiftUI

struct StakesHero: View {
    let config: DecisionConfig
    let accent: Color
    let fg: Color
    let isDark: Bool
    let reduceMotion: Bool

    @State private var appeared = false

    var body: some View {
        ZStack {
            switch config.archetype {
            case .timeline:        TimelineHero(accent: accent, fg: fg, t: appeared ? 1 : 0)
            case .allocate:        AllocateHero(config: config, accent: accent, fg: fg, t: appeared ? 1 : 0)
            case .wager:           WagerHero(accent: accent, fg: fg, t: appeared ? 1 : 0)
            case .fork:            ForkHero(config: config, accent: accent, fg: fg, t: appeared ? 1 : 0)
            case .sequence:        SequenceHero(config: config, accent: accent, fg: fg, t: appeared ? 1 : 0)
            case .dial, .custom:   TimelineHero(accent: accent, fg: fg, t: appeared ? 1 : 0)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 150)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(accent.opacity(isDark ? 0.08 : 0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(accent.opacity(isDark ? 0.16 : 0.12), lineWidth: 1)
                )
        )
        .onAppear {
            if reduceMotion { appeared = true }
            else { withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) { appeared = true } }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Timeline (dial / timeline-compound / spend-now-vs-later)
// Two diverging paths from a shared start: one that drifts flat/down (spend or
// wait), one that curves up and away (invest/compound). The gap IS the lesson.
private struct TimelineHero: View {
    let accent: Color
    let fg: Color
    let t: Double   // 0...1 draw progress

    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            let padX: CGFloat = 26, padY: CGFloat = 28
            let x0 = padX, x1 = w - padX
            let baseY = h - padY
            let topY = padY

            // Baseline
            var axis = Path()
            axis.move(to: CGPoint(x: x0, y: baseY))
            axis.addLine(to: CGPoint(x: x1, y: baseY))
            ctx.stroke(axis, with: .color(fg.opacity(0.12)), lineWidth: 1)

            let prog = max(0.001, t)
            // Rising (invested) curve — exponential-ish sweep up to the accent.
            var rise = Path()
            rise.move(to: CGPoint(x: x0, y: baseY))
            let steps = 40
            for i in 0...steps {
                let f = Double(i) / Double(steps)
                guard f <= prog else { break }
                let x = x0 + (x1 - x0) * CGFloat(f)
                let y = baseY - (baseY - topY) * CGFloat(pow(f, 1.9))
                rise.addLine(to: CGPoint(x: x, y: y))
            }
            ctx.stroke(rise, with: .color(accent), style: StrokeStyle(lineWidth: 3, lineCap: .round))

            // Idle (un-invested) line — a near-flat dashed run that drifts gently
            // down, the quiet loss next to the rising curve.
            var idle = Path()
            idle.move(to: CGPoint(x: x0, y: baseY - 2))
            idle.addLine(to: CGPoint(x: x0 + (x1 - x0) * CGFloat(prog), y: baseY - 2 + 12 * CGFloat(prog)))
            ctx.stroke(idle, with: .color(fg.opacity(0.30)),
                       style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [4, 4]))

            // Endpoint dot on the rising curve
            if prog > 0.96 {
                let dot = CGRect(x: x1 - 4, y: topY - 4, width: 8, height: 8)
                ctx.fill(Path(ellipseIn: dot), with: .color(accent))
            }
        }
        .padding(6)
    }
}

// MARK: - Allocate (allocate / budget-tradeoff)
// One whole pot up top, dividing into the lesson's real vaults below — "every
// dollar gets a job." Uses the config's actual bucket icons so it reads specific.
private struct AllocateHero: View {
    let config: DecisionConfig
    let accent: Color
    let fg: Color
    let t: Double

    private var icons: [String] {
        if case .allocate(let buckets, _) = config.choiceSpace {
            return buckets.prefix(4).map { $0.icon ?? "tray.fill" }
        }
        return ["tray.fill", "building.columns.fill", "lock.fill"]
    }

    var body: some View {
        VStack(spacing: 16) {
            // The pot: a single full bar.
            Capsule()
                .fill(accent.opacity(0.85))
                .frame(width: CGFloat(150 * t + 30), height: 12)
                .overlay(
                    Capsule().strokeBorder(.white.opacity(0.18), lineWidth: 1)
                )

            // Streams fanning down to the vaults.
            HStack(spacing: 22) {
                ForEach(icons.indices, id: \.self) { i in
                    VStack(spacing: 6) {
                        Rectangle()
                            .fill(accent.opacity(0.35))
                            .frame(width: 1.5, height: CGFloat(14 * t))
                        Image(systemName: icons[i])
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(fg.opacity(0.55))
                            .opacity(0.4 + 0.6 * t)
                    }
                }
            }
        }
    }
}

// MARK: - Wager (risk-bet)
// An odds bar: the slim accent slice is your edge, the long muted run is the
// house. Visually, the house owns most of the bar — the felt point of the lesson.
private struct WagerHero: View {
    let accent: Color
    let fg: Color
    let t: Double

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "dice.fill")
                .font(.system(size: 30, weight: .semibold))
                .foregroundColor(accent)
                .rotationEffect(.degrees(-12 + 12 * t))

            GeometryReader { geo in
                let yourShare = 0.18
                HStack(spacing: 3) {
                    Capsule().fill(accent)
                        .frame(width: max(0, geo.size.width * CGFloat(yourShare * t)))
                    Capsule().fill(fg.opacity(0.14))
                        .frame(width: max(0, geo.size.width * CGFloat((1 - yourShare) * t)))
                }
            }
            .frame(height: 12)
            .padding(.horizontal, 30)

            HStack {
                Text("YOU").font(EcilyDesign.Fonts.mono(9, weight: .black)).tracking(1.2).foregroundColor(accent)
                Spacer()
                Text("THE HOUSE").font(EcilyDesign.Fonts.mono(9, weight: .black)).tracking(1.2).foregroundColor(fg.opacity(0.4))
            }
            .padding(.horizontal, 30)
            .opacity(t)
        }
    }
}

// MARK: - Fork (choice-fork)
// Paths splitting from one point to the lesson's real choice icons — one
// decision, different destinations.
private struct ForkHero: View {
    let config: DecisionConfig
    let accent: Color
    let fg: Color
    let t: Double

    private var icons: [String] {
        if case .fork(let choices) = config.choiceSpace {
            return choices.prefix(3).map { $0.icon ?? "circle.fill" }
        }
        return ["arrow.up.right", "arrow.right", "arrow.down.right"]
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let start = CGPoint(x: 30, y: h / 2)
            let n = max(1, icons.count)
            ZStack {
                ForEach(0..<n, id: \.self) { i in
                    let frac = n == 1 ? 0.5 : Double(i) / Double(n - 1)
                    let endY = h * CGFloat(0.22 + 0.56 * frac)
                    let end = CGPoint(x: w - 44, y: endY)
                    Path { p in
                        p.move(to: start)
                        let mid = CGPoint(x: (start.x + end.x) / 2, y: start.y)
                        p.addQuadCurve(to: CGPoint(
                            x: start.x + (end.x - start.x) * CGFloat(t),
                            y: start.y + (end.y - start.y) * CGFloat(t)
                        ), control: mid)
                    }
                    .stroke(accent.opacity(0.6), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))

                    Image(systemName: icons[i])
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(fg.opacity(0.8))
                        .position(x: w - 26, y: endY)
                        .opacity(t)
                }
                Circle().fill(accent).frame(width: 9, height: 9).position(start)
            }
        }
        .padding(8)
    }
}

// MARK: - Sequence (inbox / calendar / route)
// A stack of inbound cards, the top one live — calls to make, one at a time.
private struct SequenceHero: View {
    let config: DecisionConfig
    let accent: Color
    let fg: Color
    let t: Double

    private var count: Int {
        if case .sequence(let rounds) = config.choiceSpace { return min(rounds.count, 4) }
        return 3
    }

    var body: some View {
        ZStack {
            ForEach(0..<count, id: \.self) { i in
                let depth = Double(count - 1 - i)
                let isTop = (i == count - 1)
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(fg.opacity(isTop ? 0.10 : 0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(isTop ? accent.opacity(0.55) : fg.opacity(0.10), lineWidth: 1)
                    )
                    .overlay {
                        HStack(spacing: 9) {
                            Image(systemName: isTop ? "envelope.badge.fill" : "envelope.fill")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(isTop ? accent : fg.opacity(0.32))
                            Text(isTop ? "New request" : "Waiting")
                                .font(EcilyDesign.Fonts.sans(11.5, weight: .semibold))
                                .foregroundColor(isTop ? fg.opacity(0.85) : fg.opacity(0.3))
                            Spacer()
                            if isTop {
                                Text("DECIDE")
                                    .font(EcilyDesign.Fonts.mono(8.5, weight: .black)).tracking(1)
                                    .foregroundColor(.white)
                                    .padding(.vertical, 3).padding(.horizontal, 7)
                                    .background(Capsule().fill(accent))
                            }
                        }
                        .padding(.horizontal, 14)
                    }
                    .frame(width: 220, height: 46)
                    .shadow(color: isTop ? accent.opacity(0.18) : .clear, radius: 8, y: 3)
                    .offset(x: CGFloat(depth) * 10, y: CGFloat(depth) * -11 * CGFloat(t))
                    .opacity(1 - depth * 0.16)
            }
        }
    }
}
