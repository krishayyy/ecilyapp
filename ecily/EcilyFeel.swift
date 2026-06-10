//
//  EcilyFeel.swift
//  ecily
//
//  Premium "feel" primitives — one haptic vocabulary + a count-up number,
//  shared across every surface so the app speaks a single tactile language.
//  Pair with EcilyMotion (timing) and EcilyDesign (color/space).
//

import SwiftUI
import UIKit

// MARK: - Haptics

/// Centralized haptic language. Use these instead of raw generators so the
/// whole app feels consistent — a tap is always a tap, a win is always a win.
/// WIP call sites (MainTabView, CelebrationOverlay) address the haptics
/// vocabulary by its file name — alias until the rename lands one way or the other.
typealias EcilyFeel = Haptics

enum Haptics {
    /// Crisp light tap — chip, range pick, row select, toggle on.
    static func tap() { impact(.light) }

    /// Slightly weightier — primary button press, sheet present.
    static func medium() { impact(.medium) }

    /// Heavy thud — a committed action landed (confirmed buy/sell).
    static func heavy() { impact(.heavy) }

    /// Soft cushion — scrubbing onto a value, gentle state change.
    static func soft() { impact(.soft) }

    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let g = UIImpactFeedbackGenerator(style: style)
        g.prepare()
        g.impactOccurred()
    }

    /// The win — order filled, lesson done, level up.
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func warning() { UINotificationFeedbackGenerator().notificationOccurred(.warning) }
    static func error()   { UINotificationFeedbackGenerator().notificationOccurred(.error) }

    /// Reusable selection generator for high-frequency ticks (chart scrubbing).
    /// Keeping one prepared instance makes each tick crisp and lag-free.
    private static let selection = UISelectionFeedbackGenerator()
    static func tick() {
        selection.prepare()
        selection.selectionChanged()
    }
}

// MARK: - Rolling Number

/// A number that counts up (or down) to its target with an ease-out curve.
/// Use for the *moments* — a confirmed buy, a portfolio reveal — not for
/// values the user sees 100×/day (that gets annoying; show those statically).
struct RollingNumber: View {
    let value: Double
    var duration: Double = 0.85
    var font: Font
    var color: Color
    /// Formats the live (interpolated) value into display text.
    var format: (Double) -> String

    @State private var shown: Double = 0
    @State private var tween: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Text(format(shown))
            .font(font)
            .foregroundColor(color)
            .monospacedDigit()
            .onAppear { roll(to: value) }
            .onChange(of: value) { _, new in roll(to: new) }
            .onDisappear { tween?.cancel() }
    }

    private func roll(to target: Double) {
        tween?.cancel()
        guard !reduceMotion else { shown = target; return }
        let start = shown
        let delta = target - start
        guard abs(delta) > 0.0001 else { shown = target; return }
        let steps = 36
        let stepNanos = UInt64((duration / Double(steps)) * 1_000_000_000)
        tween = Task { @MainActor in
            for i in 1...steps {
                if Task.isCancelled { return }
                let t = Double(i) / Double(steps)
                // Ease-out cubic — fast then settles (never ease-in, per Emil rules).
                let eased = 1 - pow(1 - t, 3)
                shown = start + delta * eased
                try? await Task.sleep(nanoseconds: stepNanos)
            }
            shown = target
        }
    }
}
