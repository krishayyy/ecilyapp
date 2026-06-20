//
//  TradingPortfolioTab.swift
//  ecily
//
//  Portfolio tab of the trading surface, chart card, stat row, positions,
//  starter list, and playlists section.
//  Extracted from TradingView.swift (mechanical split, no redesign).

import SwiftUI

struct PortfolioTab: View {
    let onGoToDiscover: () -> Void
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color    { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color  { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var textTertiary: Color   { isDark ? .white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.28) }

    var body: some View {
        ScrollView {
            if let user = userVM.user {
                VStack(spacing: EcilyDesign.Spacing.md) {
                    PortfolioChartCard(
                        holdings: user.portfolio.holdings,
                        totalValue: user.portfolio.totalValue,
                        cashBalance: user.portfolio.balance,
                        startingValue: AppConstants.startingPortfolioValue,
                        snapshots: user.portfolio.snapshots
                    )
                    .opacity(appeared ? 1 : 0)
                    .scaleEffect(appeared ? 1.0 : 0.97)
                    .offset(y: appeared ? 0 : 8)
                    .animation(EcilyMotion.flow.delay(0.05), value: appeared)

                    if !user.portfolio.holdings.isEmpty {
                        statRow(user: user)
                    }

                    holdingsSection(user: user)

                    PlaylistsSection()
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 8)
                        .animation(EcilyMotion.stagger.delay(0.28), value: appeared)
                }
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.top, EcilyDesign.Spacing.sm)
                .padding(.bottom, kTabBarInset)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            withAnimation(EcilyMotion.flow) { appeared = true }
        }
        .task {
            guard var u = userVM.user, !u.portfolio.holdings.isEmpty else { return }
            await stockService.refreshHoldings(in: &u.portfolio)
            await userVM.savePortfolioOnly(u.portfolio)
        }
    }

    private func statRow(user: EcilyUser) -> some View {
        let invested = user.portfolio.holdings.reduce(0.0) { $0 + $1.currentValue }
        let gain     = user.portfolio.totalValue - AppConstants.startingPortfolioValue
        let pct      = AppConstants.startingPortfolioValue > 0 ? (gain / AppConstants.startingPortfolioValue) * 100 : 0
        let divider  = isDark ? Color.white.opacity(0.08) : Color(hex: "#1A1A1A").opacity(0.08)

        return HStack(spacing: 0) {
            statItem(
                label: "CASH",
                value: EcilyFormat.currency(user.portfolio.balance),
                color: textPrimary
            )
            Rectangle().fill(divider).frame(width: 1, height: 30)
            statItem(
                label: "INVESTED",
                value: EcilyFormat.currency(invested),
                color: textPrimary
            )
            Rectangle().fill(divider).frame(width: 1, height: 30)
            statItem(
                label: "RETURN",
                value: String(format: "%@%.2f%%", gain >= 0 ? "+" : "", pct),
                color: gain >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
            )
        }
        .padding(.vertical, 18)
        // Open editorial stat strip, bracketed by hairlines instead of a boxy
        // filled card, so the screen breathes like the lesson surfaces.
        .overlay(alignment: .top)    { Rectangle().fill(divider).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(divider).frame(height: 1) }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 8)
        .animation(EcilyMotion.stagger.delay(0.12), value: appeared)
    }

    private func statItem(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(EcilyDesign.Fonts.mono(11, weight: .semibold))
                .foregroundColor(textSecondary)
                .tracking(1.4)
            Text(value)
                .font(EcilyDesign.Fonts.mono(14, weight: .bold))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func holdingsSection(user: EcilyUser) -> some View {
        let isEmpty = user.portfolio.holdings.isEmpty
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.sm) {
            HStack {
                Text(isEmpty ? "START HERE" : "POSITIONS")
                    .font(EcilyDesign.Fonts.mono(11, weight: .bold))
                    .foregroundColor(textSecondary)
                    .tracking(1.4)
                Spacer()
                if isEmpty {
                    Button { onGoToDiscover() } label: {
                        HStack(spacing: 4) {
                            Text("Browse all")
                            Image(systemName: "arrow.right")
                        }
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                    }
                } else {
                    Button {
                        Task {
                            guard var u = userVM.user else { return }
                            await stockService.refreshHoldings(in: &u.portfolio)
                            await userVM.savePortfolioOnly(u.portfolio)
                        }
                    } label: {
                        Label("Refresh", systemImage: "arrow.clockwise")
                            .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                            .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                    }
                }
            }
            .padding(.top, EcilyDesign.Spacing.xs)
            .opacity(appeared ? 1 : 0)
            .animation(EcilyMotion.stagger.delay(0.22), value: appeared)

            if isEmpty {
                startHereList
            } else {
                // Flat rows with hairline dividers, no per-row card chrome.
                VStack(spacing: 0) {
                    ForEach(Array(user.portfolio.holdings.enumerated()), id: \.element.id) { index, holding in
                        HoldingRow(holding: holding, index: index)
                    }
                }
            }
        }
    }

    // Curated movers shown on an empty portfolio, the screen is never barren.
    private static let starterSymbols = ["AAPL", "NVDA", "TSLA", "AMZN", "META", "MSFT"]

    @ViewBuilder
    private var startHereList: some View {
        let quotes = Self.starterSymbols.compactMap { stockService.quotes[$0] }
        if quotes.isEmpty {
            if let error = stockService.lastError, !stockService.isLoading {
                // Load failed, say so and offer a way back, never a blank list.
                TradingErrorCard(message: error) {
                    Task { await stockService.fetchPopular() }
                }
                .opacity(appeared ? 1 : 0)
                .animation(EcilyMotion.stagger.delay(0.26), value: appeared)
            } else {
                // Still loading quotes, row-shaped skeletons so layout never jumps.
                VStack(spacing: 0) {
                    ForEach(0..<6, id: \.self) { i in
                        StockRowSkeleton(index: i)
                    }
                }
                .transition(.opacity)
                .opacity(appeared ? 1 : 0)
                .animation(EcilyMotion.stagger.delay(0.26), value: appeared)
            }
        } else {
            VStack(spacing: 0) {
                ForEach(Array(quotes.enumerated()), id: \.element.id) { index, q in
                    StockListRow(quote: q, listIndex: index)
                }
            }
            Text("Fake money, real reps, zero risk. Tap any stock to start.")
                .font(EcilyDesign.Fonts.display(12, weight: .medium))
                .foregroundColor(textTertiary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, EcilyDesign.Spacing.sm)
                .opacity(appeared ? 1 : 0)
                .animation(EcilyMotion.stagger.delay(0.30), value: appeared)
        }
    }

    private var emptyHoldings: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.xyaxis.line")
                .font(EcilyDesign.Fonts.display(40))
                .foregroundColor(textTertiary)
            VStack(spacing: 6) {
                Text("NOTHING HERE YET")
                    .font(EcilyDesign.Fonts.mono(11, weight: .bold))
                    .foregroundColor(textSecondary)
                    .tracking(1.4)
                Text("Pick your first stock. Fake money, real reps, zero risk.")
                    .font(EcilyDesign.Fonts.display(12, weight: .regular))
                    .foregroundColor(textTertiary)
                    .multilineTextAlignment(.center)
            }
            Button {
                onGoToDiscover()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                    Text("Find a stock")
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                }
                .foregroundColor(TradingPalette.void)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .fill(EcilyDesign.Colors.wallStreetGreen)
                        .shadow(color: EcilyDesign.Colors.wallStreetGreen.opacity(0.35), radius: 10, y: 4)
                )
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 8)
        .animation(EcilyMotion.stagger.delay(0.24), value: appeared)
    }
}
