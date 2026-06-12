//
//  TradeSheetComponents.swift
//  ecily
//
//  Shared pieces for the trade sheets (TradeOrderSheet / ChallengeTradingSheet)
//  so both speak one design language: the big mono amount field, detail rows,
//  quote-card skeleton, inline retry state, and the discover-style stock row.
//  Visual treatments mirror TradeOrderSheet / TradingComponents exactly.

import SwiftUI

// MARK: - Big Mono Amount Field (TradeOrderSheet's input treatment)

/// The 52pt centered monospaced amount field used by the order sheets.
/// Pass `hasValue` so the placeholder/value color flips like TradeOrderSheet.
struct TradeAmountField: View {
    @Binding var text: String
    let tint: Color
    let hasValue: Bool

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        TextField("0.000", text: $text)
            .font(EcilyDesign.Fonts.mono(52, weight: .black))
            .foregroundColor(hasValue ? textPrimary : textSecondary)
            .tint(tint)
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.center)
    }
}

// MARK: - Order Detail Row (label left, mono value right)

struct TradeDetailRow: View {
    let label: String
    let value: String
    var valueColor: Color? = nil

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        HStack {
            Text(label)
                .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                .foregroundColor(textSecondary)
            Spacer()
            Text(value)
                .font(EcilyDesign.Fonts.mono(11, weight: .bold))
                .foregroundColor(valueColor ?? textPrimary)
                .contentTransition(.numericText())
        }
    }
}

// MARK: - Quote Card (symbol header + price + context capsule chips)

struct TradeQuoteCard: View {
    let quote: StockQuote
    let cash: Double
    let ownedShares: Double

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        VStack(spacing: 14) {
            header
            HStack(spacing: 16) {
                chip("Cash: \(EcilyFormat.currency(cash))", color: EcilyDesign.Colors.wallStreetGreen)
                if ownedShares > 0 {
                    chip("Owned: \(String(format: "%.4g", ownedShares)) shs", color: EcilyDesign.Colors.xpBlue)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(EcilyDesign.Spacing.md)
        .background(tradingCard(isDark))
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(quote.symbol)
                    .font(EcilyDesign.Typography.headline(.black))
                    .foregroundStyle(textPrimary)
                Text(quote.name)
                    .font(EcilyDesign.Fonts.display(12, weight: .medium))
                    .foregroundStyle(textSecondary)
                    .lineLimit(1)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(quote.priceString)
                    .font(EcilyDesign.Fonts.mono(22, weight: .black))
                    .foregroundStyle(textPrimary)
                    .contentTransition(.numericText())
                Text("\(quote.changeString)  \(quote.changePercentString)")
                    .font(EcilyDesign.Fonts.mono(11, weight: .bold))
                    .foregroundStyle(quote.isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
            }
        }
    }

    private func chip(_ text: String, color: Color) -> some View {
        Text(text)
            .font(EcilyDesign.Typography.caption(.bold))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(color.opacity(0.12)))
    }
}

// MARK: - Quote Card Skeleton (holds quote-card geometry while fetching)

/// Pulsing placeholder matching the quote card's shape so the layout doesn't
/// jump when the quote arrives — same pattern as StockRowSkeleton.
struct TradeQuoteSkeleton: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulsing = false

    private var isDark: Bool { colorScheme == .dark }
    private var barFill: Color { isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    bar(width: 72, height: 16)
                    bar(width: 130, height: 10)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 6) {
                    bar(width: 88, height: 20)
                    bar(width: 60, height: 10)
                }
            }
            HStack(spacing: 10) {
                Capsule().fill(barFill).frame(width: 110, height: 22)
                Capsule().fill(barFill).frame(width: 90, height: 22)
            }
        }
        .padding(EcilyDesign.Spacing.md)
        .background(tradingCard(isDark))
        .opacity(reduceMotion ? 0.7 : (pulsing ? 0.55 : 1.0))
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                pulsing = true
            }
        }
        .accessibilityHidden(true)
    }

    private func bar(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(barFill)
            .frame(width: width, height: height)
    }
}

// MARK: - Retry Card (inline failure state with a retry capsule)

struct TradeRetryCard: View {
    let message: String
    let retry: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(EcilyDesign.Fonts.sans(16, weight: .semibold))
                .foregroundColor(EcilyDesign.Colors.warning)
            Text(message)
                .font(EcilyDesign.Fonts.display(12, weight: .medium))
                .foregroundColor(textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            retryButton
        }
        .padding(EcilyDesign.Spacing.md)
        .background(tradingCard(isDark))
    }

    private var retryButton: some View {
        Button {
            Haptics.tap()
            retry()
        } label: {
            Text("Retry")
                .font(EcilyDesign.Fonts.display(12, weight: .bold))
                .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(
                    Capsule()
                        .stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.35), lineWidth: 1)
                )
        }
        .buttonStyle(PressableButtonStyle())
    }
}

// MARK: - Ticker Search Result Row

struct TickerResultRow: View {
    let result: TickerSearchResult
    let action: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(result.symbol)
                        .font(EcilyDesign.Fonts.display(14, weight: .black))
                        .foregroundStyle(textPrimary)
                    Text(result.name)
                        .font(EcilyDesign.Typography.caption(.medium))
                        .foregroundStyle(textSecondary)
                        .lineLimit(1)
                }
                Spacer()
                Text(result.exchange)
                    .font(EcilyDesign.Fonts.mono(10, weight: .semibold))
                    .foregroundStyle(isDark ? Color.white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Review → Confirm Bottom Bar (TradeOrderSheet's two-step flow)

/// Pinned bottom bar implementing the review → confirm → execute ladder with
/// sentence-case capsule CTAs. The presenting sheet owns the haptic ladder:
/// it fires the heavy thud inside `execute`; this bar fires the review tap.
struct TradeConfirmBar: View {
    let isBuy: Bool
    let canTrade: Bool
    let isExecuting: Bool
    let summary: String
    @Binding var confirming: Bool
    let execute: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var sideColor: Color {
        isBuy ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
    }

    var body: some View {
        VStack(spacing: 12) {
            if confirming {
                confirmStack
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
            } else {
                reviewButton
            }
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.vertical, EcilyDesign.Spacing.sm)
        .animation(EcilyMotion.toggle, value: confirming)
        .background(barBackground)
    }

    private var barBackground: some View {
        (isDark ? Color(hex: "#0A0A0F") : EcilyDesign.Colors.lightBase)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(isDark ? Color(hex: "#1A1A26") : EcilyDesign.Colors.lightBorder)
                    .frame(height: 1)
            }
    }

    private var reviewButton: some View {
        Button {
            guard canTrade else { return }
            // Haptic ladder: review = light tap → execute = heavy thud
            // → filled = success notification / failed = error notification.
            Haptics.tap()
            withAnimation(EcilyMotion.toggle) { confirming = true }
        } label: {
            Text(isBuy ? "Review buy order" : "Review sell order")
                .font(EcilyDesign.Fonts.display(15, weight: .black))
                .foregroundStyle(reviewLabelColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(reviewCapsule)
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(!canTrade)
    }

    private var reviewLabelColor: Color {
        if isBuy { return Color(hex: "#050508") }
        if canTrade { return .white }
        return isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35)
    }

    private var reviewCapsule: some View {
        Capsule()
            .fill(canTrade
                ? sideColor
                : (isDark ? Color.white.opacity(isBuy ? 0.15 : 0.12) : EcilyDesign.Colors.lightBorder))
            .shadow(color: canTrade ? sideColor.opacity(0.45) : .clear, radius: 14, y: 5)
    }

    private var confirmStack: some View {
        VStack(spacing: 8) {
            Text("CONFIRM ORDER")
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .foregroundStyle(textSecondary)
                .tracking(1)
            Text(summary)
                .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                .foregroundStyle(textPrimary)
                .multilineTextAlignment(.center)
            HStack(spacing: 12) {
                backButton
                executeButton
            }
        }
    }

    private var backButton: some View {
        Button {
            withAnimation(EcilyMotion.toggle) { confirming = false }
        } label: {
            Text("Back")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundStyle(textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .stroke(isDark ? Color(hex: "#2A2A3A") : EcilyDesign.Colors.lightBorder, lineWidth: 1)
                )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var executeButton: some View {
        Button(action: execute) {
            ZStack {
                if isExecuting {
                    ProgressView().tint(isBuy ? Color(hex: "#050508") : .white)
                } else {
                    Text(isBuy ? "Execute buy" : "Execute sell")
                        .font(EcilyDesign.Fonts.display(13, weight: .black))
                        .foregroundStyle(isBuy ? Color(hex: "#050508") : .white)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                Capsule()
                    .fill(sideColor)
                    .shadow(color: sideColor.opacity(0.45), radius: 14, y: 5)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(isExecuting)
    }
}

// MARK: - Popular Stock Row (discover-list row treatment)

/// Row matching StockListRow's visual language — badge, name, mono price —
/// minus the watchlist affordance (not applicable in competitive trading).
struct PopularStockRow: View {
    let quote: StockQuote
    var index: Int = 0
    let action: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var appeared = false
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }

    var body: some View {
        Button(action: action) {
            rowContent
        }
        .buttonStyle(CardPressStyle())
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 8)
        .animation(EcilyMotion.stagger.delay(Double(index) * 0.04), value: appeared)
        .onAppear { appeared = true }
    }

    private var rowContent: some View {
        HStack(spacing: 12) {
            SymbolBadge(symbol: quote.symbol)
            VStack(alignment: .leading, spacing: 2) {
                Text(quote.symbol)
                    .font(EcilyDesign.Fonts.display(15, weight: .bold))
                    .foregroundColor(textPrimary)
                Text(quote.name)
                    .font(EcilyDesign.Fonts.display(11, weight: .regular))
                    .foregroundColor(isDark ? Color.white.opacity(0.4) : Color(hex: "#1A1A1A").opacity(0.45))
                    .lineLimit(1)
            }
            Spacer()
            priceColumn
        }
        .padding(EcilyDesign.Spacing.md)
        .background(tradingCard(isDark))
    }

    private var priceColumn: some View {
        VStack(alignment: .trailing, spacing: 3) {
            Text(quote.priceString)
                .font(EcilyDesign.Fonts.mono(15, weight: .bold))
                .foregroundColor(textPrimary)
                .contentTransition(.numericText())
            Text(quote.changePercentString)
                .font(EcilyDesign.Fonts.mono(11, weight: .semibold))
                .foregroundColor(quote.isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                .contentTransition(.numericText())
        }
    }
}
