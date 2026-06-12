//
//  TradingComponents.swift
//  ecily
//
//  Shared visual primitives for the trading surfaces — card chrome, press
//  styles, skeletons, loading indicators, and inline error states.
//  Extracted from TradingView.swift (mechanical split, no redesign).

import SwiftUI

/// Bottom inset so trading scroll views clear the floating tab bar.
let kTabBarInset: CGFloat = 100

// MARK: - Trading Palette (single source for the terminal near-blacks)

/// The documented terminal surfaces — every near-black in the trading cluster
/// resolves to one of these three. No ad-hoc hexes.
enum TradingPalette {
    /// Deepest background — screens, sheets, and text on accent fills.
    static let void = Color(hex: "#080808")
    /// Terminal card / raised surface (DESIGN.md terminal card).
    static let surface = Color(hex: "#1A1A26")
    /// Hairline borders and dividers on dark.
    static let hairline = Color.white.opacity(0.07)
}

// MARK: - Terminal Card Style Helper (shared across the trading files)

func tradingCard(_ isDark: Bool) -> some View {
    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
        .fill(isDark ? TradingPalette.surface : Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .stroke(isDark ? TradingPalette.hairline : EcilyDesign.Colors.lightBorder, lineWidth: 1)
        )
        .shadow(color: isDark ? .clear : .black.opacity(0.05), radius: 8, y: 2)
}

// MARK: - Flat Row Chrome (list rows sit on the base background)

/// Flat list-row treatment — no card fill/border/shadow per row. Rows sit
/// directly on the base background, separated by a hairline divider inset to
/// the text column. The terminal card is reserved for true groupings (chart
/// card, stat strip, info panels).
private struct FlatRowChrome: ViewModifier {
    let isDark: Bool

    func body(content: Content) -> some View {
        content
            // Uniform row height — keeps skeletons, quote rows (44pt star),
            // and plain rows on the same rhythm so swaps never shift the list.
            .frame(minHeight: 44)
            .padding(.vertical, 14)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(isDark ? TradingPalette.hairline : Color.black.opacity(0.06))
                    .frame(height: 1)
                    .padding(.leading, 52) // badge (40) + gap (12)
            }
    }
}

extension View {
    /// Apply the flat trading-list row treatment (vertical rhythm + hairline divider).
    func flatTradingRow(_ isDark: Bool) -> some View {
        modifier(FlatRowChrome(isDark: isDark))
    }
}

// MARK: - Card Press Style (real button semantics — slide-off cancels)

/// Press feedback via ButtonStyle.isPressed: correct UIKit touch-cancel and
/// scroll discrimination for free — a card never sticks pressed while the
/// list scrolls, and sliding a finger off cancels the action.
struct CardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(EcilyMotion.tap, value: configuration.isPressed)
    }
}

// MARK: - Stock Row Skeleton (loading placeholder, matches StockListRow geometry)

/// Row-shaped skeleton so loading lists keep their layout — quotes crossfade
/// in place instead of popping into an empty void.
struct StockRowSkeleton: View {
    let index: Int
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulsing = false

    private var isDark: Bool { colorScheme == .dark }
    private var barFill: Color { isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05) }

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 10.4, style: .continuous)
                .fill(barFill)
                .frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 6) {
                bar(width: 64, height: 12)
                bar(width: 120, height: 9)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                bar(width: 56, height: 12)
                bar(width: 40, height: 9)
            }
        }
        .flatTradingRow(isDark)
        .opacity(reduceMotion ? 0.7 : (pulsing ? 0.55 : 1.0))
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(
                .easeInOut(duration: 1.1)
                    .repeatForever(autoreverses: true)
                    .delay(Double(index) * 0.08)
            ) { pulsing = true }
        }
        .accessibilityHidden(true)
    }

    private func bar(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(barFill)
            .frame(width: width, height: height)
    }
}

// MARK: - Live Price Dot (chart endpoint — halo breathes, core stays static)

struct LivePriceDot: View {
    let color: Color
    var paused: Bool = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        ZStack {
            // Only the halo layer animates — the 'live data' breath.
            Circle()
                .fill(color.opacity(pulse ? 0.10 : 0.30))
                .frame(width: 26, height: 26)
                .blur(radius: 5)
                .scaleEffect(pulse ? 1.35 : 1.0)
            Circle().fill(color).frame(width: 10, height: 10)
            Circle().strokeBorder(Color.white.opacity(0.9), lineWidth: 1.5).frame(width: 10, height: 10)
        }
        .onAppear { startIfNeeded() }
        .onChange(of: paused) { _, isPaused in
            if isPaused {
                withAnimation(.easeOut(duration: 0.2)) { pulse = false }
            } else {
                startIfNeeded()
            }
        }
    }

    private func startIfNeeded() {
        guard !reduceMotion, !paused else { return }
        withAnimation(EcilyMotion.ambient) { pulse = true }
    }
}

// MARK: - Chart Loading Bar (quiet indeterminate pulse, replaces the spinner)

/// Appears only after 600ms — fast loads never show chrome. Sits bottom-center,
/// on-axis with the data, instead of a spinner over the live chart.
struct ChartLoadingBar: View {
    let color: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible = false
    @State private var pulsing = false

    var body: some View {
        Capsule()
            .fill(color.opacity(0.5))
            .frame(width: 48, height: 3)
            .opacity(visible ? (reduceMotion ? 1.0 : (pulsing ? 0.45 : 1.0)) : 0)
            .task {
                try? await Task.sleep(nanoseconds: 600_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.25)) { visible = true }
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { pulsing = true }
            }
            .accessibilityHidden(true)
    }
}

// MARK: - Risk Bar (single-tier fill on a quiet track)

struct RiskBar: View {
    let risk: Double
    let color: Color
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var filled = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.07))
                Capsule()
                    .fill(color)
                    .frame(width: geo.size.width * (filled ? risk : 0))
            }
        }
        .frame(height: 6)
        .onAppear {
            if reduceMotion {
                filled = true
            } else {
                withAnimation(EcilyMotion.fill) { filled = true }
            }
        }
    }
}

// MARK: - Inline Error Card (Discover / Portfolio load failures)

/// Quiet, on-brand failure state with a retry action — failures must never
/// render as a silently empty screen.
struct TradingErrorCard: View {
    let message: String
    let onRetry: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        VStack(spacing: EcilyDesign.Spacing.sm) {
            Image(systemName: "wifi.exclamationmark")
                .font(EcilyDesign.Fonts.display(24))
                .foregroundColor(EcilyDesign.Colors.error.opacity(0.75))
            VStack(spacing: 4) {
                Text("COULDN'T LOAD QUOTES")
                    .font(EcilyDesign.Fonts.mono(11, weight: .bold))
                    .foregroundColor(textSecondary)
                    .tracking(1.4)
                Text(message)
                    .font(EcilyDesign.Fonts.display(12, weight: .medium))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button {
                Haptics.tap()
                onRetry()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "arrow.clockwise")
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    Text("Retry")
                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                }
                .foregroundColor(TradingPalette.void)
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen))
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, EcilyDesign.Spacing.lg)
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .background(tradingCard(isDark))
    }
}
