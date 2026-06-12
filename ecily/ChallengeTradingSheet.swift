// ChallengeTradingSheet.swift
// ecily — Shared buy/sell UI for challenges and leagues.
//
// Rebuilt on TradeOrderSheet's design language: terminal cards + capsule
// pills, the big mono amount field, a review → confirm → execute flow with
// the shared haptic ladder, skeleton loading, inline retry states, and the
// same TradeSuccessOverlay moment. Competitive-trade semantics unchanged —
// all fills resolve server-side via SocialService.

import SwiftUI

// MARK: - Trading Context

enum TradingContext {
    case challenge(StockChallenge, isCreator: Bool)
    case league(leagueID: String, portfolio: ChallengePortfolio)

    var portfolio: ChallengePortfolio {
        switch self {
        case .challenge(let c, let isCreator): return isCreator ? c.creatorPortfolio : c.opponentPortfolio
        case .league(_, let p): return p
        }
    }

    var contextLabel: String {
        switch self {
        case .challenge: return "CHALLENGE"
        case .league:    return "LEAGUE"
        }
    }
}

// MARK: - Sheet

struct ChallengeTradingSheet: View {
    let context: TradingContext
    let uid: String

    @EnvironmentObject private var socialService: SocialService
    @EnvironmentObject private var stockService:  StockService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var searchText    = ""
    @State private var searchResults: [TickerSearchResult] = []
    @State private var isSearching   = false
    @State private var selectedSymbol: String? = nil
    @State private var quote: StockQuote? = nil
    @State private var isFetchingQuote = false
    @State private var quoteFailed     = false
    @State private var side: TradeSide = .buy
    @State private var sharesText      = ""
    @State private var confirming      = false
    @State private var isExecuting     = false
    @State private var tradeError: String? = nil
    @State private var tradeSuccess    = false
    @State private var popularFailed   = false
    @FocusState private var searchFocused: Bool

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var portfolio: ChallengePortfolio { context.portfolio }

    enum TradeSide { case buy, sell }

    private var shares: Double { Double(sharesText) ?? 0 }
    private var tradeTotal: Double { (quote?.price ?? 0) * shares }
    private var sideColor: Color {
        side == .buy ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
    }
    private var canTrade: Bool {
        guard let q = quote, shares > 0 else { return false }
        if side == .buy { return portfolio.cash >= q.price * shares }
        return ownedShares >= shares
    }

    private var ownedShares: Double {
        guard let sym = selectedSymbol else { return 0 }
        return portfolio.holdings.first { $0.symbol == sym }?.shares ?? 0
    }

    private var popularQuotes: [StockQuote] {
        StockService.popularSymbols.prefix(16).compactMap { stockService.quotes[$0] }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase).ignoresSafeArea()
                if tradeSuccess, let q = quote {
                    TradeSuccessOverlay(
                        side: side == .buy ? .buy : .sell,
                        quote: q, shares: shares, amount: tradeTotal,
                        shown: tradeSuccess
                    )
                } else {
                    mainScroll
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(textSecondary)
                }
                ToolbarItem(placement: .principal) {
                    Text("TRADE · \(context.contextLabel)")
                        .font(EcilyDesign.Fonts.display(11, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        .tracking(1.5)
                }
            }
        }
        .onChange(of: searchText) { _, val in
            guard val.count >= 1 else { searchResults = []; return }
            runSearch(val)
        }
        .task { await loadPopularIfNeeded() }
    }

    // MARK: - Layout

    private var mainScroll: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: EcilyDesign.Spacing.lg) {
                searchBar
                if !searchResults.isEmpty {
                    searchResultsList
                }
                if searchText.isEmpty && selectedSymbol == nil {
                    popularSection
                }
                if let sym = selectedSymbol {
                    quoteSection(symbol: sym)
                }
                if quote != nil && !isFetchingQuote {
                    tradePanel
                }
                Spacer(minLength: 24)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .safeAreaInset(edge: .bottom) {
            if quote != nil && !isFetchingQuote {
                bottomBar
            }
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(EcilyDesign.Fonts.sans(14, weight: .semibold))
                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
            TextField("Search stocks…", text: $searchText)
                .font(EcilyDesign.Fonts.display(15, weight: .medium))
                .foregroundStyle(textPrimary)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled(true)
                .focused($searchFocused)
            if isSearching { ProgressView().scaleEffect(0.8) }
            if !searchText.isEmpty { clearSearchButton }
        }
        .padding(13)
        .background(tradingCard(isDark))
    }

    private var clearSearchButton: some View {
        Button {
            searchText = ""; searchResults = []; selectedSymbol = nil; quote = nil
        } label: {
            Image(systemName: "xmark.circle.fill")
                .foregroundStyle(isDark ? Color.white.opacity(0.30) : Color(hex: "#1A1A1A").opacity(0.30))
        }
    }

    // MARK: - Search Results (inline list below the field)

    private var searchResultsList: some View {
        let top = Array(searchResults.prefix(5))
        return VStack(spacing: 0) {
            ForEach(top) { result in
                searchResultRow(result)
                if result.id != top.last?.id {
                    Divider().padding(.leading, 14)
                }
            }
        }
        .background(tradingCard(isDark))
        .transition(.opacity.combined(with: .offset(y: 6)))
    }

    private func searchResultRow(_ result: TickerSearchResult) -> some View {
        TickerResultRow(result: result) {
            Haptics.tap()
            searchFocused = false
            searchText = result.symbol
            searchResults = []
            selectSymbol(result.symbol)
        }
    }

    // MARK: - Popular (discover-style row list)

    private var popularSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("POPULAR")
                .font(EcilyDesign.Fonts.display(10, weight: .black))
                .foregroundStyle(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                .tracking(2)
            popularBody
        }
    }

    @ViewBuilder
    private var popularBody: some View {
        if popularFailed {
            TradeRetryCard(message: "Couldn't load market prices.") {
                Task { await loadPopularIfNeeded() }
            }
        } else if popularQuotes.isEmpty {
            VStack(spacing: 10) {
                ForEach(0..<6, id: \.self) { i in
                    StockRowSkeleton(index: i)
                }
            }
        } else {
            popularRows
        }
    }

    private var popularRows: some View {
        VStack(spacing: 10) {
            ForEach(Array(popularQuotes.enumerated()), id: \.element.symbol) { index, q in
                PopularStockRow(quote: q, index: index) {
                    Haptics.tap()
                    selectSymbol(q.symbol)
                }
            }
        }
    }

    // MARK: - Quote Card (skeleton while fetching, retry on failure)

    @ViewBuilder
    private func quoteSection(symbol: String) -> some View {
        if isFetchingQuote {
            TradeQuoteSkeleton()
        } else if quoteFailed {
            TradeRetryCard(message: "Couldn't load \(symbol).") {
                selectSymbol(symbol)
            }
        } else if let q = quote {
            TradeQuoteCard(quote: q, cash: portfolio.cash, ownedShares: ownedShares)
        }
    }

    // MARK: - Trade Panel

    private var tradePanel: some View {
        VStack(spacing: EcilyDesign.Spacing.lg) {
            sideToggle
            amountSection
            detailCard
            if let err = tradeError {
                Text(err)
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundStyle(EcilyDesign.Colors.error)
                    .multilineTextAlignment(.center)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
            }
        }
    }

    // Buy / Sell capsule pill toggle (TradeOrderSheet's mode-pill treatment)
    private var sideToggle: some View {
        HStack(spacing: 0) {
            sidePill(.buy)
            sidePill(.sell)
        }
        .padding(3)
        .background(Capsule().fill(isDark ? Color(hex: "#1A1A26") : Color(hex: "#EEECEA")))
        .frame(maxWidth: .infinity)
    }

    private func sidePill(_ s: TradeSide) -> some View {
        let isActive = side == s
        let fill = s == .buy ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
        return Button {
            guard !isActive else { return }
            withAnimation(EcilyMotion.toggle) {
                side = s
                tradeError = nil
                confirming = false
            }
            Haptics.tap()
        } label: {
            Text(s == .buy ? "BUY" : "SELL")
                .font(EcilyDesign.Typography.caption(isActive ? .black : .semibold))
                .tracking(1.2)
                .foregroundStyle(activePillLabel(s, isActive: isActive))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 7)
                .background(Capsule().fill(isActive ? fill : Color.clear))
        }
        .buttonStyle(.plain)
    }

    private func activePillLabel(_ s: TradeSide, isActive: Bool) -> Color {
        guard isActive else { return textSecondary }
        return s == .buy ? Color(hex: "#050508") : .white
    }

    // Big mono amount field (TradeOrderSheet's input treatment)
    private var amountSection: some View {
        VStack(spacing: EcilyDesign.Spacing.sm) {
            Text(side == .buy ? "SHARES TO BUY" : "SHARES TO SELL")
                .font(EcilyDesign.Fonts.display(10, weight: .bold))
                .foregroundStyle(textSecondary)
                .tracking(1.2)
            TradeAmountField(text: $sharesText, tint: sideColor, hasValue: shares > 0)
            if shares > 0 {
                Text((side == .buy ? "TOTAL  " : "PROCEEDS  ") + EcilyFormat.currency(tradeTotal))
                    .font(EcilyDesign.Fonts.mono(13, weight: .bold))
                    .foregroundStyle(canTrade ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                    .contentTransition(.numericText())
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
            }
            if !canTrade && shares > 0 {
                Text(side == .buy ? "Not enough cash" : "You don't own that many shares")
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundStyle(EcilyDesign.Colors.error)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
            }
        }
    }

    @ViewBuilder
    private var detailCard: some View {
        if let q = quote {
            VStack(spacing: 8) {
                TradeDetailRow(label: "MARKET PRICE", value: q.priceString)
                if side == .buy {
                    TradeDetailRow(label: "ESTIMATED TOTAL", value: EcilyFormat.currency(tradeTotal))
                    Divider()
                    TradeDetailRow(label: "CASH AFTER",
                                   value: EcilyFormat.currency(portfolio.cash - tradeTotal),
                                   valueColor: (canTrade || shares == 0) ? textPrimary : EcilyDesign.Colors.error)
                } else {
                    TradeDetailRow(label: "OWNED", value: String(format: "%.4g SHS", ownedShares))
                    TradeDetailRow(label: "ESTIMATED PROCEEDS", value: EcilyFormat.currency(tradeTotal))
                }
            }
            .padding(EcilyDesign.Spacing.md)
            .background(tradingCard(isDark))
        }
    }

    // MARK: - Bottom Bar (review → confirm → execute)

    private var bottomBar: some View {
        TradeConfirmBar(
            isBuy: side == .buy,
            canTrade: canTrade,
            isExecuting: isExecuting,
            summary: confirmSummary,
            confirming: $confirming,
            execute: executeTradeAction
        )
    }

    private var confirmSummary: String {
        let sym = quote?.symbol ?? ""
        let shs = String(format: "%.4g", shares)
        return side == .buy
            ? "Buy \(shs) shares of \(sym) for \(EcilyFormat.currency(tradeTotal))"
            : "Sell \(shs) shares of \(sym) at market"
    }

    // MARK: - Helpers

    private func selectSymbol(_ symbol: String) {
        selectedSymbol = symbol
        isFetchingQuote = true
        quoteFailed = false
        tradeError = nil
        confirming = false
        tradeSuccess = false
        Task {
            do {
                quote = try await stockService.fetchQuote(symbol: symbol)
            } catch {
                quote = nil
                quoteFailed = true
            }
            isFetchingQuote = false
        }
    }

    private func runSearch(_ query: String) {
        isSearching = true
        Task {
            let results = await stockService.searchTickers(query: query)
            searchResults = results
            isSearching = false
        }
    }

    private func loadPopularIfNeeded() async {
        guard popularQuotes.isEmpty else { return }
        popularFailed = false
        await stockService.fetchPopular()
        popularFailed = popularQuotes.isEmpty
    }

    private func executeTradeAction() {
        guard let q = quote, canTrade else { return }
        isExecuting = true
        tradeError  = nil
        // Heavy thud — a committed action landed (haptic ladder step 2).
        Haptics.heavy()
        Task {
            do {
                // No price is sent: the executeTrade Cloud Function resolves
                // the authoritative fill price server-side. The quote here is
                // display-only, so a tampered client can't fabricate fills.
                switch context {
                case .challenge(let c, _):
                    guard let cid = c.id else { return }
                    if side == .buy {
                        try await socialService.challengeBuy(
                            challengeID: cid, symbol: q.symbol, shares: shares
                        )
                    } else {
                        try await socialService.challengeSell(
                            challengeID: cid, symbol: q.symbol, shares: shares
                        )
                    }
                case .league(let lid, _):
                    if side == .buy {
                        try await socialService.leagueBuy(
                            leagueID: lid, symbol: q.symbol, shares: shares
                        )
                    } else {
                        try await socialService.leagueSell(
                            leagueID: lid, symbol: q.symbol, shares: shares
                        )
                    }
                }
                // Calm "order filled" confirmation — checkmark + success haptic.
                withAnimation(EcilyMotion.cinematic) { tradeSuccess = true }
                Haptics.success()
                try? await Task.sleep(nanoseconds: 2_600_000_000)
                dismiss()
            } catch {
                withAnimation { tradeError = error.localizedDescription }
                confirming = false
                Haptics.error()
            }
            isExecuting = false
        }
    }
}
