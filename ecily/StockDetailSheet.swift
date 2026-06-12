//
//  StockDetailSheet.swift
//  ecily
//
//  Stock detail — price hero, live chart, buy/sell actions, and stats.
//  Section cards (information, about, risk, news disclosure) live in
//  StockDetailSheetSections.swift. Extracted from TradingView.swift
//  (mechanical split, no redesign).

import SwiftUI

struct StockDetailSheet: View {
    /// Seeded by the presenter; optimistic opens pass a stale quote
    /// (`fetchedAt: .distantPast`) that the sheet refreshes live below.
    @State var quote: StockQuote
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    @EnvironmentObject private var playlistService: PlaylistService

    @State var showBuy            = false
    @State var showSell           = false
    @State private var showAddToPlaylist  = false
    @State private var contentAppeared    = false
    @State var showMore           = false

    var isDark: Bool { colorScheme == .dark }
    var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    private var isWatched: Bool { userVM.user?.watchlist.contains(quote.symbol) ?? false }
    var ownedShares: Double {
        userVM.user?.portfolio.holdings.first(where: { $0.symbol == quote.symbol })?.shares ?? 0
    }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase).ignoresSafeArea()
                // Atmospheric direction tint — subtle emotional cue
                LinearGradient(
                    stops: [
                        .init(color: (quote.isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                                .opacity(isDark ? 0.09 : 0.05), location: 0),
                        .init(color: .clear, location: 0.40)
                    ],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)
                ScrollView {
                    VStack(spacing: 0) {
                        // Spine — the user's intent: understand it, then act on it.
                        Group {
                            priceHero
                                .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.04), value: contentAppeared)
                            SymbolChartCard(symbol: quote.symbol, isUp: quote.isUp)
                                .padding(.horizontal, EcilyDesign.Spacing.md)
                                .padding(.top, EcilyDesign.Spacing.md)
                                .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.08), value: contentAppeared)
                            actionRow
                                .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.12), value: contentAppeared)
                            quantityPriceRow
                                .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.16), value: contentAppeared)
                            informationCard
                                .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.20), value: contentAppeared)
                            askCilyCard
                                .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.24), value: contentAppeared)
                        }
                        .opacity(contentAppeared ? 1 : 0)
                        .offset(y: contentAppeared ? 0 : 10)

                        // Progressive disclosure — the deep dive is one tap away, not in the way.
                        moreDisclosure
                            .opacity(contentAppeared ? 1 : 0)
                            .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.28), value: contentAppeared)

                        Spacer(minLength: EcilyDesign.Spacing.xl)
                    }
                    .padding(.bottom, EcilyDesign.Spacing.xl)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("CLOSE") { dismiss() }
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                }
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            Task { await userVM.toggleWatchlist(symbol: quote.symbol) }
                        } label: {
                            Label(
                                isWatched ? "Remove from Watchlist" : "Add to Watchlist",
                                systemImage: isWatched ? "star.fill" : "star"
                            )
                        }
                        Button {
                            showAddToPlaylist = true
                        } label: {
                            Label("Add to Playlist", systemImage: "music.note.list")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(isDark ? Color.white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45))
                    }
                }
            }
        }
        .onAppear {
            withAnimation { contentAppeared = true }
        }
        .task {
            // Live-refresh stale quotes — the hero settles via .numericText().
            guard Date().timeIntervalSince(quote.fetchedAt) > 30 else { return }
            if let fresh = try? await stockService.fetchQuote(symbol: quote.symbol) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) { quote = fresh }
            }
        }
        .sheet(isPresented: $showBuy) {
            TradeOrderSheet(side: .buy, quote: quote)
                .environmentObject(userVM)
                .environmentObject(stockService)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
                .presentationBackground(isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase)
        }
        .sheet(isPresented: $showSell) {
            TradeOrderSheet(side: .sell, quote: quote)
                .environmentObject(userVM)
                .environmentObject(stockService)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
                .presentationBackground(isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase)
        }
        .sheet(isPresented: $showAddToPlaylist) {
            AddToPlaylistSheet(symbol: quote.symbol)
                .environmentObject(playlistService)
                .environmentObject(userVM)
                .presentationDragIndicator(.visible)
                .presentationDetents([.medium, .large])
                .presentationCornerRadius(32)
                .presentationBackground(isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase)
        }
    }

    // MARK: Price hero

    private var priceHero: some View {
        let trend = quote.isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
        return VStack(spacing: 14) {
            SymbolBadge(symbol: quote.symbol, size: 72, circular: true)
                .shadow(color: .black.opacity(isDark ? 0.5 : 0.12), radius: 16, y: 6)
            VStack(spacing: 8) {
                Text(String(format: "$%.2f", quote.price))
                    .font(.system(size: 48, weight: .heavy, design: .monospaced))
                    .foregroundColor(textPrimary)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.3, dampingFraction: 0.75), value: quote.price)
                Text("\(quote.changeString) (\(quote.changePercentString))")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(trend)
                    .contentTransition(.numericText())
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(trend.opacity(isDark ? 0.16 : 0.12)))
            }
        }
        .padding(.top, EcilyDesign.Spacing.lg)
        .padding(.bottom, EcilyDesign.Spacing.xs)
        .frame(maxWidth: .infinity)
    }

    // MARK: Buy / Sell — prominent, directly under the hero

    private var actionRow: some View {
        HStack(spacing: 12) {
            Button { showBuy = true } label: {
                actionLabel(title: "Buy", icon: "arrow.down.left",
                            fg: Color(hex: "#050508"),
                            bg: AnyView(Capsule().fill(EcilyDesign.Colors.wallStreetGreen)
                                .shadow(color: EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.4 : 0.3), radius: 12, y: 5)))
            }
            .buttonStyle(PressableButtonStyle())
            Button {
                if ownedShares > 0.0001 { showSell = true }
            } label: {
                actionLabel(title: "Sell", icon: "arrow.up.right",
                            fg: ownedShares > 0.0001 ? textPrimary : textSecondary,
                            bg: AnyView(
                                Capsule()
                                    .fill(isDark ? Color.white.opacity(0.05) : Color.white)
                                    .overlay(Capsule().strokeBorder(
                                        isDark ? Color.white.opacity(0.14) : EcilyDesign.Colors.lightBorder, lineWidth: 1))
                            ))
            }
            .buttonStyle(PressableButtonStyle())
            .opacity(ownedShares > 0.0001 ? 1 : 0.55)
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.lg)
    }

    private func actionLabel(title: String, icon: String, fg: Color, bg: AnyView) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(EcilyDesign.Fonts.display(15, weight: .bold))
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
        }
        .foregroundColor(fg)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 15)
        .background(bg)
    }

    // MARK: Quantity / Price-per-share pair

    private var quantityPriceRow: some View {
        let shares = ownedShares
        let qtyText = shares > 0.0001 ? EcilyFormat.trimShares(shares) : "—"
        return HStack(spacing: 12) {
            miniStatCard(label: "QUANTITY",
                         value: qtyText,
                         suffix: shares > 0.0001 ? "shares" : "none owned")
            miniStatCard(label: "PRICE PER SHARE",
                         value: String(format: "$%.2f", quote.price),
                         suffix: quote.changePercentString)
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.md)
    }

    private func miniStatCard(label: String, value: String, suffix: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(EcilyDesign.Fonts.display(10, weight: .black)).tracking(1.0)
                .foregroundColor(textSecondary)
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .monospaced))
                .foregroundColor(textPrimary)
                .lineLimit(1).minimumScaleFactor(0.6)
                .contentTransition(.numericText())
            Text(suffix)
                .font(EcilyDesign.Fonts.display(10, weight: .medium))
                .foregroundColor(textSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(EcilyDesign.Spacing.md)
        .background(tradingCard(isDark))
    }
}
