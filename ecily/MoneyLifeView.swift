//
//  MoneyLifeView.swift
//  ecily
//
//  Your Money Life — the screen. Dark-first, terminal-meets-playful: a big
//  ticking mono net-worth number, glass choice cards, and a verdict band that
//  sweeps in on resolve. The funny is in the copy; the cool is in the motion.
//
//  Respects the house design laws: SF Symbols only (no emoji), mono for money,
//  solid accent (no gradient text), muted status colors, adaptive dark/light.
//
//  Verify:  -open-screen moneylife   (see DebugHarness)
//

import SwiftUI

struct MoneyLifeView: View {
    @StateObject private var engine = MoneyLifeEngine()
    @Environment(\.colorScheme) private var scheme

    private var accent: Color { EcilyDesign.Colors.gold }
    private var fg: Color { EcilyDesign.Colors.adaptiveTextPrimary(scheme) }
    private var fg2: Color { EcilyDesign.Colors.adaptiveTextSecondary(scheme) }

    var body: some View {
        ZStack {
            backdrop
            VStack(spacing: EcilyDesign.Spacing.lg) {
                header
                netWorthBlock
                Spacer(minLength: 0)
                content
                Spacer(minLength: 0)
            }
            .padding(.horizontal, EcilyDesign.Spacing.lg)
            .padding(.top, EcilyDesign.Spacing.md)
            .padding(.bottom, EcilyDesign.Spacing.xl)
        }
    }

    // MARK: Backdrop

    private var backdrop: some View {
        ZStack {
            (scheme == .dark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase)
            LinearGradient(
                colors: [accent.opacity(scheme == .dark ? 0.30 : 0.18), .clear],
                startPoint: .topLeading, endPoint: .bottom)
            .ignoresSafeArea()
        }
        .ignoresSafeArea()
    }

    // MARK: Header — day, streak, vibe

    private var header: some View {
        VStack(spacing: EcilyDesign.Spacing.sm) {
            HStack(alignment: .center) {
                Text("DAY \(engine.state.day)")
                    .font(EcilyDesign.Fonts.mono(13, weight: .bold))
                    .tracking(2)
                    .foregroundStyle(fg)
                Text("· age \(engine.state.age)")
                    .font(EcilyDesign.Fonts.mono(12, weight: .medium))
                    .foregroundStyle(fg2)
                Spacer()
                HStack(spacing: 5) {
                    Image(systemName: "flame.fill").font(.system(size: 12))
                    Text("\(engine.state.streak)")
                        .font(EcilyDesign.Fonts.mono(13, weight: .bold))
                }
                .foregroundStyle(EcilyDesign.Colors.streakFire)
            }
            vibeMeter
        }
    }

    private var vibeMeter: some View {
        HStack(spacing: 4) {
            ForEach(0..<LifeState.vibeMax, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(i < engine.state.vibe ? vibeColor : fg.opacity(0.10))
                    .frame(height: 5)
            }
        }
        .animation(EcilyMotion.flow, value: engine.state.vibe)
    }

    private var vibeColor: Color {
        switch engine.state.vibe {
        case 0...3: return EcilyDesign.Colors.error
        case 4...6: return EcilyDesign.Colors.warning
        default:    return EcilyDesign.Colors.success
        }
    }

    // MARK: Net worth ticker

    private var netWorthBlock: some View {
        VStack(spacing: 4) {
            Text("NET WORTH")
                .font(EcilyDesign.Fonts.mono(10, weight: .semibold))
                .tracking(2.4)
                .foregroundStyle(fg2)
            Text(EcilyFormat.currency(engine.state.netWorth))
                .font(EcilyDesign.Fonts.mono(46, weight: .heavy))
                .foregroundStyle(fg)
                .contentTransition(.numericText())
                .animation(EcilyMotion.snap, value: engine.state.netWorth)
            deltaPill
                .frame(height: 18)
        }
    }

    @ViewBuilder private var deltaPill: some View {
        if case .revealing(let r) = engine.phase, r.netDelta != 0 {
            let up = r.netDelta > 0
            Text("\(up ? "+" : "−")\(EcilyFormat.currency(abs(r.netDelta)))")
                .font(EcilyDesign.Fonts.mono(13, weight: .bold))
                .foregroundStyle(up ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
                .transition(.move(edge: .top).combined(with: .opacity))
        }
    }

    // MARK: Phase content

    @ViewBuilder private var content: some View {
        switch engine.phase {
        case .deciding(let event):  eventCard(event)
        case .revealing(let reveal): revealCard(reveal)
        case .cooked:               endCard(cooked: true)
        case .weekComplete:         endCard(cooked: false)
        }
    }

    // MARK: Event

    private func eventCard(_ event: LifeEvent) -> some View {
        VStack(spacing: EcilyDesign.Spacing.md) {
            VStack(spacing: EcilyDesign.Spacing.sm) {
                HStack(spacing: 8) {
                    Image(systemName: event.icon).font(.system(size: 14, weight: .semibold))
                    Text(event.eyebrow)
                        .font(EcilyDesign.Fonts.mono(11, weight: .semibold)).tracking(2)
                }
                .foregroundStyle(accent)

                Text(event.title)
                    .font(EcilyDesign.Fonts.sans(23, weight: .bold))
                    .foregroundStyle(fg)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Text(event.body)
                    .font(EcilyDesign.Fonts.sans(15, weight: .regular))
                    .foregroundStyle(fg2)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(2)
            }
            .padding(.horizontal, EcilyDesign.Spacing.sm)

            VStack(spacing: EcilyDesign.Spacing.sm) {
                ForEach(Array(event.choices.enumerated()), id: \.element.id) { idx, choice in
                    choiceButton(choice, event: event)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .animation(EcilyMotion.entry(at: idx), value: event.id)
                }
            }
        }
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)))
    }

    private func choiceButton(_ choice: LifeChoice, event: LifeEvent) -> some View {
        Button {
            EcilyFeel.medium()
            EcilySound.play(.tap)
            withAnimation(EcilyMotion.heroDrop) {
                engine.commit(choice, in: event)
            }
            afterReveal()
        } label: {
            HStack(spacing: EcilyDesign.Spacing.md) {
                if let icon = choice.icon {
                    Image(systemName: icon)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(accent)
                        .frame(width: 26)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(choice.label)
                        .font(EcilyDesign.Fonts.sans(16, weight: .semibold))
                        .foregroundStyle(fg)
                        .multilineTextAlignment(.leading)
                    if let fine = choice.fine {
                        Text(fine)
                            .font(EcilyDesign.Fonts.sans(12, weight: .regular))
                            .foregroundStyle(fg2)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(fg2.opacity(0.6))
            }
            .padding(EcilyDesign.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(card)
        }
        .buttonStyle(LifePressStyle())
    }

    // MARK: Reveal

    private func revealCard(_ r: LifeReveal) -> some View {
        let c = r.verdict.color()
        return VStack(spacing: EcilyDesign.Spacing.md) {
            HStack(spacing: 8) {
                Text(r.verdict.tag)
                    .font(EcilyDesign.Fonts.mono(12, weight: .heavy)).tracking(1)
                    .foregroundStyle(c)
                    .padding(.horizontal, 9).padding(.vertical, 3)
                    .background(Capsule().fill(c.opacity(0.16)))
                Text(r.eyebrow)
                    .font(EcilyDesign.Fonts.mono(11, weight: .semibold)).tracking(2)
                    .foregroundStyle(fg2)
                Spacer()
                if r.isPayoff {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(accent)
                }
            }

            Text(r.title)
                .font(EcilyDesign.Fonts.sans(20, weight: .bold))
                .foregroundStyle(fg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            Text(r.result)
                .font(EcilyDesign.Fonts.sans(15, weight: .regular))
                .foregroundStyle(fg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(3)

            HStack(alignment: .top, spacing: 8) {
                Rectangle().fill(c).frame(width: 3).cornerRadius(2)
                Text(r.lesson)
                    .font(EcilyDesign.Fonts.sans(14, weight: .medium))
                    .foregroundStyle(fg2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                EcilyFeel.tap()
                EcilySound.play(.whoosh)
                withAnimation(EcilyMotion.transition) { engine.advance() }
                afterReveal()
            } label: {
                Text(nextLabel)
                    .font(EcilyDesign.Fonts.sans(16, weight: .bold))
                    .foregroundStyle(scheme == .dark ? .black : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(Capsule().fill(accent))
            }
            .buttonStyle(LifePressStyle())
            .padding(.top, 2)
        }
        .padding(EcilyDesign.Spacing.lg)
        .background(card)
        .overlay(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
                .stroke(c.opacity(0.35), lineWidth: 1))
        .transition(.asymmetric(
            insertion: .scale(scale: 0.96).combined(with: .opacity),
            removal: .opacity))
    }

    private var nextLabel: String {
        if engine.state.isCooked { return "See the damage" }
        if engine.state.day >= LifeState.finalDay { return "Finish the week" }
        return "Next day"
    }

    // MARK: End screens

    private func endCard(cooked: Bool) -> some View {
        VStack(spacing: EcilyDesign.Spacing.lg) {
            Image(systemName: cooked ? "exclamationmark.triangle.fill" : "trophy.fill")
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(cooked ? EcilyDesign.Colors.error : accent)

            Text(cooked ? "You're cooked." : "You survived the week.")
                .font(EcilyDesign.Fonts.sans(24, weight: .bold))
                .foregroundStyle(fg)
                .multilineTextAlignment(.center)

            Text(cooked
                 ? "Vibe hit zero. The money stress won. Happens. Run it back smarter."
                 : "Seven days, a fake economy, and a real net worth of \(EcilyFormat.currency(engine.state.netWorth)). Not bad.")
                .font(EcilyDesign.Fonts.sans(15, weight: .regular))
                .foregroundStyle(fg2)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            if !cooked { netWorthLine.frame(height: 70).padding(.vertical, 4) }

            Button {
                EcilyFeel.success()
                EcilySound.play(.streak)
                withAnimation(EcilyMotion.heroDrop) { engine.start() }
                afterReveal()
            } label: {
                Text(cooked ? "Run it back" : "New week")
                    .font(EcilyDesign.Fonts.sans(16, weight: .bold))
                    .foregroundStyle(scheme == .dark ? .black : .white)
                    .frame(maxWidth: .infinity).padding(.vertical, 15)
                    .background(Capsule().fill(accent))
            }
            .buttonStyle(LifePressStyle())
        }
        .padding(EcilyDesign.Spacing.lg)
        .background(card)
        .transition(.scale(scale: 0.96).combined(with: .opacity))
    }

    private var netWorthLine: some View {
        GeometryReader { geo in
            let pts = engine.state.history
            let maxV = max(pts.max() ?? 1, 1)
            let minV = min(pts.min() ?? 0, 0)
            let range = max(maxV - minV, 1)
            Path { p in
                for (i, v) in pts.enumerated() {
                    let x = pts.count <= 1 ? 0 : geo.size.width * CGFloat(i) / CGFloat(pts.count - 1)
                    let y = geo.size.height * (1 - CGFloat((v - minV) / range))
                    if i == 0 { p.move(to: CGPoint(x: x, y: y)) }
                    else { p.addLine(to: CGPoint(x: x, y: y)) }
                }
            }
            .stroke(accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
        }
    }

    // MARK: Shared

    private var card: some View {
        RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
            .fill(EcilyDesign.Colors.adaptiveCard(scheme))
            .overlay(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
                    .stroke(EcilyDesign.Colors.adaptiveBorder(scheme), lineWidth: 1))
    }

    /// Tiny success/loss feedback after a state change settles.
    private func afterReveal() {
        if case .revealing(let r) = engine.phase {
            switch r.verdict {
            case .win:  EcilySound.play(.correct)
            case .loss: EcilyFeel.warning()
            case .mid:  break
            }
        }
        if engine.state.isCooked { EcilyFeel.error() }
    }
}

// MARK: - Press style

struct LifePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .brightness(configuration.isPressed ? -0.02 : 0)
            .animation(EcilyMotion.snap, value: configuration.isPressed)
    }
}

#if DEBUG
#Preview {
    MoneyLifeView().preferredColorScheme(.dark)
}
#endif
