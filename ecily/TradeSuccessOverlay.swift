//
//  TradeSuccessOverlay.swift
//  ecily
//
//  Calm "order filled" confirmation shown by TradeOrderSheet — identical
//  ring/badge/rolling numbers for both sides; the sell moment is not a
//  cheaper sibling of the buy moment. Copy is parameterized per side.
//  Extracted from TradingView.swift (mechanical split, no redesign).

import SwiftUI

struct TradeSuccessOverlay: View {
    let side: TradeOrderSheet.Side
    let quote: StockQuote
    let shares: Double
    /// Total invested on a buy, proceeds on a sell — both shares × price.
    let amount: Double
    /// Drives the entrance choreography — pass the presenting sheet's
    /// `tradeSuccess` state so the spring fires on reveal.
    let shown: Bool

    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var isBuy: Bool { side == .buy }

    var body: some View {
        let green = EcilyDesign.Colors.wallStreetGreen
        return VStack(spacing: EcilyDesign.Spacing.lg) {
            Spacer()
            // Check ring — springs in from small, with a pulsing halo
            ZStack {
                Circle().fill(green.opacity(0.10)).frame(width: 116, height: 116)
                Circle().stroke(green.opacity(0.28), lineWidth: 2).frame(width: 116, height: 116)
                    .scaleEffect(shown ? 1.0 : 0.7)
                    .opacity(shown ? 1 : 0)
                SymbolBadge(symbol: quote.symbol, size: 64, circular: true)
                    .scaleEffect(shown ? 1 : 0.5)
                Image(systemName: "checkmark.circle.fill")
                    .font(EcilyDesign.Fonts.sans(30, weight: .black))
                    .foregroundColor(green)
                    .background(Circle().fill(isDark ? Color(hex: "#050508") : .white).frame(width: 26, height: 26))
                    .offset(x: 24, y: 24)
                    .scaleEffect(shown ? 1 : 0.2)
            }
            .animation(EcilyMotion.cinematic, value: shown)

            VStack(spacing: 6) {
                Text(isBuy ? "You own \(quote.name)" : "Sold \(quote.name)")
                    .font(EcilyDesign.Fonts.display(24, weight: .black))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                Text(isBuy
                     ? "Fake money, real reps. That's a piece of a real company."
                     : "Proceeds are back in your buying power.")
                    .font(EcilyDesign.Fonts.display(13, weight: .medium))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, EcilyDesign.Spacing.xl)

            // Position / proceeds summary — numbers roll up into place
            HStack(spacing: 0) {
                VStack(spacing: 5) {
                    Text(isBuy ? "SHARES" : "SHARES SOLD")
                        .font(EcilyDesign.Fonts.display(10, weight: .black)).tracking(1).foregroundColor(textSecondary)
                    RollingNumber(value: shares,
                                  font: EcilyDesign.Fonts.mono(22, weight: .bold),
                                  color: textPrimary,
                                  format: { EcilyFormat.trimShares($0) })
                }
                .frame(maxWidth: .infinity)
                Rectangle().fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.08)).frame(width: 1, height: 30)
                VStack(spacing: 5) {
                    Text(isBuy ? "INVESTED" : "PROCEEDS")
                        .font(EcilyDesign.Fonts.display(10, weight: .black)).tracking(1).foregroundColor(textSecondary)
                    RollingNumber(value: amount,
                                  font: EcilyDesign.Fonts.mono(22, weight: .bold),
                                  color: green,
                                  format: { EcilyFormat.currency($0) })
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.vertical, EcilyDesign.Spacing.md)
            .background(tradingCard(isDark))
            .padding(.horizontal, EcilyDesign.Spacing.xl)
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 10)
            .animation(EcilyMotion.flow.delay(0.18), value: shown)

            Spacer()
        }
        .frame(maxWidth: .infinity)
        // Subtle confirmation blip — money landed, not a jackpot.
        .onAppear { EcilySound.play(.correct) }
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .offset(y: 10)),
            removal: .opacity
        ))
    }
}
