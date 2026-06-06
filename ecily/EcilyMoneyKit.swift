//
//  EcilyMoneyKit.swift
//  ecily
//
//  The VISUAL-MONEY foundation kit. Teens want to SEE money — stacks, coins,
//  growth — not read a spreadsheet. Every primitive here shows money first and
//  keeps the literal amount as a quiet subtitle.
//
//  These are PRIMITIVES. Other agents wire them into screens; this file only
//  defines reusable, self-contained components styled with EcilyDesign tokens
//  and animated with EcilyMotion. All respect accessibilityReduceMotion.
//
//  Components:
//    • CoinView(size:)                       — one juicy gradient coin
//    • CoinStackView(amount:)                — pile that scales with the amount
//    • MoneyRainView(isActive:)              — falling-coin celebration burst
//    • CountUpMoneyText(value:)              — amount that ticks up/down
//    • MoneyDrainView(isActive:)             — coins dripping away (fees/leaks)
//
//  Note: UIImpactFeedbackGenerator works with only `import SwiftUI` here
//  (codebase convention). Do not add `import UIKit`.
//

import SwiftUI

// MARK: - Coin Geometry / Shared Tokens

/// Internal shared styling for the money kit so every coin reads as the SAME coin.
private enum MoneyKit {
    /// Coins are Ecily gold — the one currency color across the app.
    static let coinFace = LinearGradient(
        colors: [EcilyDesign.Colors.goldGlow,
                 EcilyDesign.Colors.gold,
                 EcilyDesign.Colors.goldDeep],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let coinRim = LinearGradient(
        colors: [EcilyDesign.Colors.goldGlow.opacity(0.9),
                 EcilyDesign.Colors.goldDeep.opacity(0.9)],
        startPoint: .top,
        endPoint: .bottom
    )

    /// Formats an amount the way money should look — no decimals on whole values.
    static func currency(_ value: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = "USD"
        f.maximumFractionDigits = (value.rounded() == value) ? 0 : 2
        f.minimumFractionDigits = 0
        return f.string(from: NSNumber(value: value)) ?? "$\(Int(value))"
    }
}

// MARK: - 1. CoinView

/// A single juicy coin: gradient face, soft rim, and a subtle moving shine.
/// Sizable via `size`. Self-contained — drop it anywhere.
struct CoinView: View {
    var size: CGFloat = 44
    /// Optional glyph stamped on the face. Defaults to a dollar sign.
    var symbol: String = "dollarsign"
    /// Set false to hold the shine still (e.g. inside dense stacks).
    var animatesShine: Bool = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shinePhase: CGFloat = -1

    var body: some View {
        ZStack {
            // Drop shadow / grounding
            Circle()
                .fill(EcilyDesign.Colors.goldDeep.opacity(0.35))
                .blur(radius: size * 0.06)
                .offset(y: size * 0.06)

            // Coin body
            Circle()
                .fill(MoneyKit.coinFace)
                .overlay(
                    Circle().strokeBorder(MoneyKit.coinRim, lineWidth: max(1, size * 0.045))
                )

            // Inner bevel ring — gives the minted look
            Circle()
                .strokeBorder(Color.white.opacity(0.28), lineWidth: max(0.5, size * 0.03))
                .padding(size * 0.14)

            // Stamped glyph
            Image(systemName: symbol)
                .font(.system(size: size * 0.42, weight: .heavy, design: .rounded))
                .foregroundStyle(EcilyDesign.Colors.goldDeep.opacity(0.65))

            // Moving shine sweep — the bit that makes it feel alive
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.clear, Color.white.opacity(0.55), .clear],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .rotationEffect(.degrees(28))
                .offset(x: shinePhase * size)
                .blendMode(.screen)
                .mask(Circle())
                .allowsHitTesting(false)
        }
        .frame(width: size, height: size)
        .onAppear {
            guard animatesShine, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: false).delay(0.3)) {
                shinePhase = 1
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - 2. CoinStackView

/// A pile of coins whose visible height and density scale with `amount`.
/// Animates when the amount changes. Shows the literal amount as a quiet,
/// monospaced subtitle beneath (money first, number second).
struct CoinStackView: View {
    var amount: Double
    /// Diameter of each coin in the stack.
    var coinSize: CGFloat = 40
    /// Dollars represented by a single coin — tunes how tall stacks get.
    var dollarsPerCoin: Double = 25
    /// Max coins rendered so a huge balance doesn't blow the layout.
    var maxCoins: Int = 14
    /// Hide the monospaced amount subtitle if a screen shows it elsewhere.
    var showsAmountLabel: Bool = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var coinCount: Int {
        guard amount > 0 else { return 0 }
        let raw = Int((amount / max(dollarsPerCoin, 1)).rounded(.up))
        return min(max(raw, 1), maxCoins)
    }

    /// Vertical overlap so coins read as a stacked pile, not a column.
    private var step: CGFloat { coinSize * 0.34 }

    var body: some View {
        VStack(spacing: EcilyDesign.Spacing.sm) {
            ZStack(alignment: .bottom) {
                if coinCount == 0 {
                    // Empty wallet — a flat, dim coin so the slot still reads as "money".
                    CoinView(size: coinSize, animatesShine: false)
                        .opacity(0.18)
                        .grayscale(0.6)
                } else {
                    ForEach(0..<coinCount, id: \.self) { i in
                        CoinView(
                            size: coinSize,
                            // Only the top few coins shimmer — keeps it light.
                            animatesShine: i >= coinCount - 2
                        )
                        .offset(y: -CGFloat(i) * step)
                        // Tiny horizontal jitter so it looks hand-stacked, not CAD.
                        .offset(x: jitter(for: i))
                        .zIndex(Double(i))
                        .transition(.asymmetric(
                            insertion: .scale(scale: 0.4).combined(with: .opacity)
                                .combined(with: .offset(y: 14)),
                            removal: .scale(scale: 0.5).combined(with: .opacity)
                        ))
                    }
                }
            }
            .frame(
                height: coinSize + CGFloat(max(coinCount - 1, 0)) * step,
                alignment: .bottom
            )
            .animation(
                EcilyMotion.reducedIfNeeded(EcilyMotion.flow, reduceMotion: reduceMotion),
                value: coinCount
            )

            if showsAmountLabel {
                Text(MoneyKit.currency(amount))
                    .font(EcilyDesign.Fonts.mono(13, weight: .semibold))
                    .foregroundStyle(EcilyDesign.Colors.textSecondary)
                    .contentTransition(.numericText())
                    .animation(
                        EcilyMotion.reducedIfNeeded(EcilyMotion.snap, reduceMotion: reduceMotion),
                        value: amount
                    )
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Coin stack")
        .accessibilityValue(MoneyKit.currency(amount))
    }

    private func jitter(for i: Int) -> CGFloat {
        // Deterministic pseudo-jitter — stable across re-renders.
        let seeded = sin(Double(i) * 12.9898) * 43758.5453
        let frac = seeded - seeded.rounded(.down)
        return CGFloat(frac - 0.5) * (coinSize * 0.14)
    }
}

// MARK: - 3. MoneyRainView

/// Coins raining down for celebration moments. Pure SwiftUI `TimelineView`
/// particles — lightweight, no SpriteKit dependency. When `isActive` flips
/// true it seeds a fresh burst. Respects reduce motion (renders a calm fade).
struct MoneyRainView: View {
    var isActive: Bool
    var coinCount: Int = 26
    var coinSize: CGFloat = 30

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var seeds: [RainSeed] = []
    @State private var startDate = Date()

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if isActive {
                    if reduceMotion {
                        // Calm fallback: a few static glints, no falling motion.
                        ForEach(seeds.prefix(6)) { seed in
                            CoinView(size: coinSize * 0.8, animatesShine: false)
                                .position(
                                    x: seed.xFraction * geo.size.width,
                                    y: seed.startDelay / 1.2 * geo.size.height
                                )
                                .opacity(0.5)
                        }
                    } else {
                        TimelineView(.animation) { timeline in
                            let t = timeline.date.timeIntervalSince(startDate)
                            ForEach(seeds) { seed in
                                coin(seed: seed, time: t, in: geo.size)
                            }
                        }
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onChange(of: isActive) { _, active in
            if active { seedBurst() }
        }
        .onAppear { if isActive { seedBurst() } }
    }

    @ViewBuilder
    private func coin(seed: RainSeed, time: Double, in size: CGSize) -> some View {
        let local = max(0, time - seed.startDelay)
        let fallDistance = size.height + coinSize * 2
        let y = -coinSize + CGFloat(local / seed.duration) * fallDistance
        let progress = min(local / seed.duration, 1)
        let opacity = progress > 0.85 ? (1 - (progress - 0.85) / 0.15) : 1

        if local > 0 && progress < 1 {
            CoinView(size: coinSize * seed.scale, animatesShine: false)
                .rotationEffect(.degrees(seed.spin * local * 120))
                .position(x: seed.xFraction * size.width, y: y)
                .opacity(opacity)
        }
    }

    private func seedBurst() {
        startDate = Date()
        seeds = (0..<coinCount).map { _ in
            RainSeed(
                xFraction: .random(in: 0.05...0.95),
                startDelay: .random(in: 0...0.6),
                duration: .random(in: 1.1...2.0),
                scale: .random(in: 0.7...1.15),
                spin: .random(in: -1...1)
            )
        }
    }

    private struct RainSeed: Identifiable {
        let id = UUID()
        let xFraction: CGFloat
        let startDelay: Double
        let duration: Double
        let scale: CGFloat
        let spin: Double
    }
}

// MARK: - 4. CountUpMoneyText

/// An amount that animates ticking up or down using `.contentTransition(.numericText())`.
/// The big visual is the number itself; pass `showsCoinAccent` to add a tiny coin
/// so it reads as money, not just a stat. The literal value stays the subtitle role.
struct CountUpMoneyText: View {
    var value: Double
    var font: Font = EcilyDesign.Fonts.display(34, weight: .black)
    var color: Color = EcilyDesign.Colors.gold
    var showsCoinAccent: Bool = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: EcilyDesign.Spacing.sm) {
            if showsCoinAccent {
                CoinView(size: 26, animatesShine: !reduceMotion)
            }
            Text(MoneyKit.currency(value))
                .font(font)
                .foregroundStyle(color)
                .monospacedDigit()
                .contentTransition(.numericText(value: value))
        }
        .animation(
            EcilyMotion.reducedIfNeeded(EcilyMotion.fill, reduceMotion: reduceMotion),
            value: value
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(MoneyKit.currency(value))
    }
}

// MARK: - 5. MoneyDrainView

/// A leak effect: coins dripping away from a source. Built for "subscriptions /
/// fees are quietly draining you" lesson moments. When `isActive`, coins detach
/// from the top and slide down while fading — a slow, slightly sad drip (not a
/// celebration). Reduce motion shows a single static fading coin.
struct MoneyDrainView: View {
    var isActive: Bool
    var coinSize: CGFloat = 24
    /// Seconds between each dripping coin.
    var dripInterval: Double = 0.55

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startDate = Date()

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                // The "wallet mouth" the coins leak from.
                CoinView(size: coinSize * 1.3, animatesShine: false)
                    .opacity(isActive ? 0.9 : 0.4)
                    .position(x: geo.size.width / 2, y: coinSize)

                if isActive {
                    if reduceMotion {
                        CoinView(size: coinSize, animatesShine: false)
                            .position(x: geo.size.width / 2, y: geo.size.height * 0.6)
                            .opacity(0.4)
                    } else {
                        TimelineView(.animation) { timeline in
                            let t = timeline.date.timeIntervalSince(startDate)
                            ForEach(0..<5, id: \.self) { i in
                                drip(index: i, time: t, in: geo.size)
                            }
                        }
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onChange(of: isActive) { _, active in
            if active { startDate = Date() }
        }
        .onAppear { if isActive { startDate = Date() } }
    }

    @ViewBuilder
    private func drip(index: Int, time: Double, in size: CGSize) -> some View {
        let cycle = dripInterval * 5
        let phase = (time - Double(index) * dripInterval).truncatingRemainder(dividingBy: cycle)

        if phase >= 0 {
            let progress = min(phase / 1.8, 1)
            let y = coinSize + CGFloat(progress) * (size.height - coinSize * 2)
            // Slight side sway as it falls — like it's slipping away.
            let sway = CGFloat(sin(progress * .pi * 1.5)) * (coinSize * 0.5)
            let opacity = (1 - progress) * 0.9

            CoinView(size: coinSize, animatesShine: false)
                .grayscale(progress * 0.4) // dims as it escapes — it's gone
                .position(x: size.width / 2 + sway, y: y)
                .opacity(opacity)
        }
    }
}

// MARK: - Previews

#Preview("CoinView") {
    HStack(spacing: 20) {
        CoinView(size: 28)
        CoinView(size: 56)
        CoinView(size: 88, symbol: "bitcoinsign")
    }
    .padding(40)
    .background(EcilyDesign.Colors.darkBase)
}

#Preview("CoinStackView") {
    StackPreviewHarness()
        .padding(40)
        .background(EcilyDesign.Colors.darkBase)
}

private struct StackPreviewHarness: View {
    @State private var amount: Double = 75
    var body: some View {
        VStack(spacing: 32) {
            HStack(alignment: .bottom, spacing: 28) {
                CoinStackView(amount: 0)
                CoinStackView(amount: amount)
                CoinStackView(amount: 320)
            }
            Button("Add $50") {
                withAnimation(EcilyMotion.flow) { amount += 50 }
            }
            .font(EcilyDesign.Typography.label())
            .foregroundStyle(EcilyDesign.Colors.gold)
        }
    }
}

#Preview("MoneyRainView") {
    RainPreviewHarness()
        .background(EcilyDesign.Colors.darkBase)
}

private struct RainPreviewHarness: View {
    @State private var active = false
    var body: some View {
        ZStack {
            VStack(spacing: 16) {
                Text("Cha-ching")
                    .font(EcilyDesign.Fonts.display(28, weight: .black))
                    .foregroundStyle(EcilyDesign.Colors.gold)
                Button(active ? "Stop" : "Make it rain") {
                    active.toggle()
                }
                .font(EcilyDesign.Typography.label())
                .foregroundStyle(EcilyDesign.Colors.textPrimary)
            }
            MoneyRainView(isActive: active)
        }
    }
}

#Preview("CountUpMoneyText") {
    CountUpPreviewHarness()
        .padding(40)
        .background(EcilyDesign.Colors.darkBase)
}

private struct CountUpPreviewHarness: View {
    @State private var value: Double = 1240
    var body: some View {
        VStack(spacing: 24) {
            CountUpMoneyText(value: value)
            HStack(spacing: 16) {
                Button("-100") { value -= 100 }
                Button("+250") { value += 250 }
            }
            .font(EcilyDesign.Typography.label())
            .foregroundStyle(EcilyDesign.Colors.gold)
        }
    }
}

#Preview("MoneyDrainView") {
    DrainPreviewHarness()
        .background(EcilyDesign.Colors.darkBase)
}

private struct DrainPreviewHarness: View {
    @State private var leaking = true
    var body: some View {
        ZStack {
            MoneyDrainView(isActive: leaking)
            VStack {
                Spacer()
                Text("$11.99/mo you forgot about")
                    .font(EcilyDesign.Typography.caption())
                    .foregroundStyle(EcilyDesign.Colors.textSecondary)
                Button(leaking ? "Plug the leak" : "Spring a leak") {
                    leaking.toggle()
                }
                .font(EcilyDesign.Typography.label())
                .foregroundStyle(EcilyDesign.Colors.gold)
                .padding(.bottom, 40)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
