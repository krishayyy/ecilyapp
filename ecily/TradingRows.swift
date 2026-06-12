//
//  TradingRows.swift
//  ecily
//
//  Reusable row components for the trading lists — symbol badge, holding,
//  quote, search-result, and watchlist-stub rows.
//  Extracted from TradingView.swift (mechanical split, no redesign).

import SwiftUI

// MARK: - Watchlist Stub Row

struct WatchlistStubRow: View {
    let symbol: String
    let listIndex: Int
    var hasResolved: Bool = false
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @State private var appeared = false
    @State private var isRetrying = false

    private var isDark: Bool { colorScheme == .dark }
    private var showsSpinner: Bool { isRetrying || !hasResolved }

    var body: some View {
        HStack {
            SymbolBadge(symbol: symbol)
            VStack(alignment: .leading, spacing: 2) {
                Text(symbol)
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                Text(stockDescriptions[symbol] ?? (showsSpinner ? "Loading..." : "Couldn't load quote"))
                    .font(EcilyDesign.Fonts.display(11, weight: .regular))
                    .foregroundColor(isDark ? Color.white.opacity(0.3) : Color(hex: "#1A1A1A").opacity(0.35))
                    .lineLimit(1)
            }
            Spacer()
            // Never an infinite spinner — once the fetch pass resolves, a dead
            // ticker shows a quiet terminal state with an inline retry.
            ZStack {
                if showsSpinner {
                    ProgressView().tint(EcilyDesign.Colors.wallStreetGreen.opacity(0.6))
                        .transition(.opacity)
                } else {
                    HStack(spacing: 10) {
                        Text("—")
                            .font(EcilyDesign.Fonts.mono(13, weight: .semibold))
                            .foregroundColor(isDark ? Color.white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.28))
                        Button {
                            Haptics.tap()
                            isRetrying = true
                            Task {
                                await stockService.fetchMultiple(symbols: [symbol])
                                isRetrying = false
                            }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .font(EcilyDesign.Fonts.sans(11, weight: .bold))
                                .foregroundColor(EcilyDesign.Colors.wallStreetGreen.opacity(0.6))
                                .padding(4)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(PressableButtonStyle())
                        .accessibilityLabel("Retry loading \(symbol)")
                    }
                    .transition(.opacity)
                }
            }
            .animation(EcilyMotion.toggle, value: showsSpinner)
        }
        .padding(EcilyDesign.Spacing.md)
        .background(tradingCard(isDark))
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 8)
        .animation(
            EcilyMotion.stagger.delay(Double(listIndex) * 0.04),
            value: appeared
        )
        .onAppear { appeared = true }
    }
}

// MARK: - Symbol Badge

/// Universal company logo. Cascades through multiple sources so *any* ticker
/// resolves to a real mark — Clearbit (known domains) → Parqet (by symbol,
/// covers thousands of US tickers without a domain map) → letter tile.
struct SymbolBadge: View {
    let symbol: String
    var size: CGFloat = 40
    var circular: Bool = false

    @Environment(\.colorScheme) private var colorScheme
    @State private var sourceIndex = 0

    private var isDark: Bool { colorScheme == .dark }
    private var radius: CGFloat { circular ? size / 2 : size * 0.26 }
    private var tile: Color { isDark ? Color(hex: "#1F1F2A") : Color(hex: "#F0EFEA") }

    /// Ordered logo URLs. Each failure advances to the next source.
    private var candidates: [URL] {
        var urls: [URL] = []
        let px = Int(min(256, max(80, size * 3)))
        if let domain = stockDomains[symbol],
           let u = URL(string: "https://logo.clearbit.com/\(domain)?size=\(px)") {
            urls.append(u)
        }
        // Parqet resolves logos directly from the ticker — no domain needed.
        let clean = symbol.replacingOccurrences(of: ".", with: "-")
        if let u = URL(string: "https://assets.parqet.com/logos/symbol/\(clean)?format=png&size=\(px)") {
            urls.append(u)
        }
        return urls
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: radius, style: .continuous).fill(tile)
            if sourceIndex < candidates.count {
                AsyncImage(url: candidates[sourceIndex], transaction: .init(animation: .easeOut(duration: 0.18))) { phase in
                    switch phase {
                    case .success(let img):
                        // Fill the badge so logos that ship with their own background
                        // (Apple's black square, NVIDIA's green) get rounded by the clip
                        // instead of floating as a sharp-cornered square inside the circle.
                        img.resizable()
                            .scaledToFill()
                            .frame(width: size, height: size)
                            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                    case .failure:
                        // Advance to the next source on the next render.
                        Color.clear.onAppear { sourceIndex += 1 }
                    case .empty:
                        Color.clear
                    @unknown default:
                        Color.clear
                    }
                }
            } else {
                letterText
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05), lineWidth: 1)
        )
    }

    private var letterText: some View {
        Text(symbol.prefix(1).uppercased())
            .font(EcilyDesign.Fonts.display(size * 0.4, weight: .black))
            .foregroundColor(isDark ? .white.opacity(0.65) : Color(hex: "#1A1A1A").opacity(0.55))
    }
}

// MARK: - Holding Row

struct HoldingRow: View {
    let holding: Portfolio.Holding
    var index: Int = 0
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @State private var sheetQuote: StockQuote?
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        Button {
            // Open optimistically — 0ms tap-to-sheet with the held price;
            // StockDetailSheet refreshes the stale quote live once presented.
            sheetQuote = StockQuote(
                id: holding.symbol, symbol: holding.symbol, name: holding.symbol,
                price: holding.currentPrice, change: 0, changePercent: 0,
                previousClose: holding.currentPrice, fetchedAt: .distantPast
            )
        } label: {
            HStack(spacing: 12) {
                SymbolBadge(symbol: holding.symbol)
                VStack(alignment: .leading, spacing: 2) {
                    Text(holding.symbol)
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                    Text(stockDescriptions[holding.symbol] ?? String(format: "%.4g shares", holding.shares))
                        .font(EcilyDesign.Fonts.display(11, weight: .medium))
                        .foregroundColor(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.45))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text(String(format: "$%.2f", holding.currentValue))
                        .font(EcilyDesign.Fonts.mono(15, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                        .contentTransition(.numericText())
                    let up = holding.gainLoss >= 0
                    Text(String(format: "%@$%.2f", up ? "+" : "", holding.gainLoss))
                        .font(EcilyDesign.Fonts.mono(11, weight: .semibold))
                        .foregroundColor(up ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                        .contentTransition(.numericText())
                }
                Image(systemName: "chevron.right")
                    .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                    .foregroundColor(isDark ? Color.white.opacity(0.2) : Color(hex: "#1A1A1A").opacity(0.25))
            }
            .padding(EcilyDesign.Spacing.md)
            .background(tradingCard(isDark))
        }
        .buttonStyle(CardPressStyle())
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 8)
        .animation(
            EcilyMotion.stagger.delay(Double(index) * 0.05),
            value: appeared
        )
        .onAppear { appeared = true }
        .sheet(item: $sheetQuote) { q in
            StockDetailSheet(quote: q)
                .environmentObject(userVM)
                .environmentObject(stockService)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
                .presentationBackground(isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase)
        }
    }
}

// MARK: - Stock List Row

struct StockListRow: View {
    let quote: StockQuote
    var listIndex: Int = 0
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @State private var showSheet = false
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        Button { showSheet = true } label: {
            HStack(spacing: 12) {
                SymbolBadge(symbol: quote.symbol)
                VStack(alignment: .leading, spacing: 2) {
                    Text(quote.symbol)
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                    Text(stockDescriptions[quote.symbol] ?? quote.name)
                        .font(EcilyDesign.Fonts.display(11, weight: .regular))
                        .foregroundColor(isDark ? Color.white.opacity(0.4) : Color(hex: "#1A1A1A").opacity(0.45))
                        .lineLimit(1)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text(quote.priceString)
                        .font(EcilyDesign.Fonts.mono(15, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                        .contentTransition(.numericText())
                    Text(quote.changePercentString)
                        .font(EcilyDesign.Fonts.mono(11, weight: .semibold))
                        .foregroundColor(quote.isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                        .contentTransition(.numericText())
                }
                Button {
                    Haptics.tap()
                    Task { await userVM.toggleWatchlist(symbol: quote.symbol) }
                } label: {
                    let watched = userVM.user?.watchlist.contains(quote.symbol) ?? false
                    Image(systemName: watched ? "star.fill" : "star")
                        .font(EcilyDesign.Fonts.display(13))
                        .foregroundColor(watched ? EcilyDesign.Colors.wallStreetGreen : (isDark ? Color.white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.28)))
                }
                .buttonStyle(PressableButtonStyle())
                .accessibilityLabel("Toggle watchlist")
                .padding(.leading, 4)
            }
            .padding(EcilyDesign.Spacing.md)
            .background(tradingCard(isDark))
        }
        .buttonStyle(CardPressStyle())
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 8)
        .animation(
            EcilyMotion.stagger.delay(Double(listIndex) * 0.04),
            value: appeared
        )
        .onAppear { appeared = true }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            let watched = userVM.user?.watchlist.contains(quote.symbol) ?? false
            Button {
                Task { await userVM.toggleWatchlist(symbol: quote.symbol) }
                Haptics.medium()
            } label: {
                Label(
                    watched ? "Unwatch" : "Watch",
                    systemImage: watched ? "star.slash.fill" : "star.fill"
                )
            }
            .tint(watched ? .gray : EcilyDesign.Colors.wallStreetGreen)
        }
        .sheet(isPresented: $showSheet) {
            StockDetailSheet(quote: quote)
                .environmentObject(userVM)
                .environmentObject(stockService)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
                .presentationBackground(isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase)
        }
    }
}

// MARK: - Search Result Row

struct SearchResultRow: View {
    let result: TickerSearchResult
    var listIndex: Int = 0
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @State private var sheetQuote: StockQuote?
    @State private var isLoading = false
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        Button {
            isLoading = true
            Task {
                if let q = try? await stockService.fetchQuote(symbol: result.symbol) {
                    sheetQuote = q
                } else {
                    // Quote fetch failed — say so tactilely instead of the
                    // spinner just vanishing into nothing.
                    Haptics.error()
                }
                isLoading = false
            }
        } label: {
            HStack(spacing: 12) {
                SymbolBadge(symbol: result.symbol)
                VStack(alignment: .leading, spacing: 3) {
                    Text(result.symbol)
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                    Text(result.name)
                        .font(EcilyDesign.Fonts.display(11, weight: .regular))
                        .foregroundColor(isDark ? Color.white.opacity(0.4) : Color(hex: "#1A1A1A").opacity(0.45))
                        .lineLimit(1)
                }
                Spacer()
                if isLoading {
                    ProgressView().tint(EcilyDesign.Colors.wallStreetGreen)
                } else {
                    Text(result.exchange)
                        .font(EcilyDesign.Fonts.display(10, weight: .bold))
                        .foregroundColor(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.40))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(isDark ? Color(hex: "#12121A") : Color(hex: "#F0EFEA")))
                }
            }
            .padding(EcilyDesign.Spacing.md)
            .background(tradingCard(isDark))
        }
        .buttonStyle(CardPressStyle())
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 8)
        .animation(
            EcilyMotion.stagger.delay(Double(listIndex) * 0.04),
            value: appeared
        )
        .onAppear { appeared = true }
        .sheet(item: $sheetQuote) { q in
            StockDetailSheet(quote: q)
                .environmentObject(userVM)
                .environmentObject(stockService)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
                .presentationBackground(isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase)
        }
    }
}
