//
//  MeetYouPayoffBeat.swift
//  ecily
//
//  The number is not a question, it's the first lesson. You drag a slider for
//  "what I could set aside," and watch real compound growth roll up live. The
//  math is deterministic (FinanceMath), the model never guesses a figure. After
//  you commit, it types back "This is doable." then moves on.
//

import SwiftUI

struct MeetYouPayoffBeat: View {
    @Binding var monthly: Double
    let palette: MeetYouPalette
    let onContinue: () -> Void

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    private var fv5: Double { FinanceMath.futureValue(monthly: monthly, years: 5) }
    private var growth5: Double { fv5 - FinanceMath.contributed(monthly: monthly, years: 5) }
    private func dollars(_ v: Double) -> String { "$" + Int(v.rounded()).formatted() }

    var body: some View {
        // The committed amount echoes into the conversation transcript, and the
        // "that's doable" reaction types there too — so this widget just captures.
        content.transition(.opacity)
    }

    private var content: some View {
        VStack(spacing: 18) {
            VStack(spacing: 10) {
                Text("How much could you\nset aside a month?")
                    .font(.system(size: 26, weight: .regular))
                    .tracking(-0.3)
                    .foregroundColor(palette.ink.opacity(palette.isDark ? 0.60 : 0.50))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Rough is fine. Just drag it.")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(palette.soft)
            }

            // The live amount, big and elegant.
            Text(dollars(monthly))
                .font(.system(size: 46, weight: .light, design: .serif))
                .foregroundColor(palette.ink)
                .monospacedDigit()
                .contentTransition(.numericText(value: monthly))
                .animation(.snappy(duration: 0.18), value: monthly)

            MeetYouSlider(value: $monthly, range: 0...2000, step: 10, palette: palette)
                .padding(.horizontal, 4)

            // The payoff card, simple: just the 5-year number, rolling live.
            VStack(spacing: 4) {
                Text("in 5 years")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(palette.reaction)
                RollingNumber(
                    value: fv5,
                    duration: 0.7,
                    font: .system(size: 44, weight: .semibold, design: .rounded),
                    color: palette.ink,
                    format: dollars
                )
            }
            .padding(.vertical, 22)
            .frame(maxWidth: .infinity)
            .background(cardBackground)

            // How much of that is pure profit, right by the button.
            Text("\(dollars(growth5)) of that is pure profit")
                .font(.system(size: 14.5, weight: .medium))
                .foregroundColor(palette.reaction)

            GlassPill(title: "Keep going", palette: palette) {
                Haptics.success()
                onContinue()
            }
            .padding(.top, 2)
        }
    }

    /// Clean card to match the pills: white (light) / frosted glass (dark) with a
    /// faint iridescent sheen, never a flat grey slab.
    private var cardBackground: some View {
        let shape = RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
        return ZStack {
            shape.fill(palette.isDark
                       ? AnyShapeStyle(EcilyDesign.glass(.ultraThinMaterial, solid: palette.pillSolid,
                                                         reduceTransparency: reduceTransparency))
                       : AnyShapeStyle(Color.white))
            shape.fill(LinearGradient(colors: palette.tintFillColors.map { $0.opacity(0.45) },
                                      startPoint: .topLeading, endPoint: .bottomTrailing))
                .blendMode(palette.isDark ? .screen : .normal)
                .opacity(palette.isDark ? 0.6 : 0.15)
            shape.strokeBorder(palette.pillStroke, lineWidth: 1)
        }
        .compositingGroup()
        .shadow(color: .black.opacity(palette.isDark ? 0.28 : 0.06), radius: 14, y: 6)
    }
}
