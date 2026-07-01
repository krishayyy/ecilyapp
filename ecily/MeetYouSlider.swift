//
//  MeetYouSlider.swift
//  ecily
//
//  Custom premium slider for the payoff beat: thin track, iridescent fill, a
//  soft white knob, step snapping, haptic ticks, and VoiceOver-adjustable.
//

import SwiftUI

struct MeetYouSlider: View {
    @Binding var value: Double
    var range: ClosedRange<Double> = 0...2000
    var step: Double = 10
    let palette: MeetYouPalette

    @State private var lastTick: Double = -1

    private let knob: CGFloat = 26
    private let trackH: CGFloat = 6

    var body: some View {
        GeometryReader { geo in
            let usable = max(geo.size.width - knob, 1)
            let span = range.upperBound - range.lowerBound
            let frac = CGFloat((value - range.lowerBound) / span)
            let x = frac * usable

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(palette.isDark ? Color.white.opacity(0.13) : Color.black.opacity(0.08))
                    .frame(height: trackH)
                Capsule()
                    .fill(LinearGradient(colors: palette.tintFillColors,
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: x + knob / 2, height: trackH)
                Circle()
                    .fill(.white)
                    .frame(width: knob, height: knob)
                    .overlay(Circle().strokeBorder(Color.black.opacity(0.06), lineWidth: 0.5))
                    .shadow(color: .black.opacity(0.22), radius: 6, y: 2)
                    .offset(x: x)
            }
            .frame(height: knob)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { g in update(to: g.location.x, usable: usable, span: span) }
            )
            .accessibilityElement()
            .accessibilityLabel("Monthly amount")
            .accessibilityValue("\(Int(value)) dollars")
            .accessibilityAdjustableAction { dir in
                switch dir {
                case .increment: value = min(value + step * 5, range.upperBound)
                case .decrement: value = max(value - step * 5, range.lowerBound)
                default: break
                }
                Haptics.tick()
            }
        }
        .frame(height: 28)
    }

    private func update(to locX: CGFloat, usable: CGFloat, span: Double) {
        let p = max(0, min(usable, locX - knob / 2))
        let f = Double(p / usable)
        let raw = range.lowerBound + f * span
        let stepped = (raw / step).rounded() * step
        let clamped = min(max(stepped, range.lowerBound), range.upperBound)
        guard clamped != value else { return }
        value = clamped
        if abs(clamped - lastTick) >= step { Haptics.tick(); lastTick = clamped }
    }
}
