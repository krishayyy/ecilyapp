//
//  TradingDiscoverTab.swift
//  ecily
//
//  Discover and Watchlist tabs of the trading surface — search, category
//  browsing, trending playlists, market news, and the starred-symbols list.
//  Extracted from TradingView.swift (mechanical split, no redesign).

import SwiftUI

// MARK: - Category Data

private struct DiscoverCategory: Hashable {
    let name: String
    let symbols: [String]
}

private let discoverCategories: [DiscoverCategory] = [
    DiscoverCategory(name: "Trending", symbols: ["AAPL","NVDA","TSLA","META","PLTR","COIN","AMD"]),
    DiscoverCategory(name: "Tech",     symbols: ["AAPL","MSFT","GOOGL","NVDA","AMD","META","NFLX","ORCL","CRM","ADBE","INTC","QCOM"]),
    DiscoverCategory(name: "Finance",  symbols: ["JPM","BAC","GS","MS","V","MA","BRK.B","WFC","C","AXP"]),
    DiscoverCategory(name: "ETFs",     symbols: ["SPY","QQQ","VTI","IWM","GLD","TLT","ARKK","VOO","DIA","XLK"]),
    DiscoverCategory(name: "Energy",   symbols: ["XOM","CVX","COP","SLB","OXY","PSX","MPC"]),
    DiscoverCategory(name: "Consumer", symbols: ["AMZN","WMT","TGT","COST","MCD","SBUX","NKE","DIS","HD"])
]

// MARK: - Discover Tab

struct DiscoverTab: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @State private var searchText = ""
    @State private var searchResults: [TickerSearchResult] = []
    @State private var isSearching = false
    @State private var selectedCategory = "Trending"
    @State private var searchTask: Task<Void, Never>?
    @FocusState private var searchFocused: Bool
    @Namespace private var categoryNamespace

    private var isDark: Bool { colorScheme == .dark }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        VStack(spacing: 0) {
            searchBar
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.bottom, EcilyDesign.Spacing.sm)
                .background(isDark ? TradingPalette.void : EcilyDesign.Colors.lightBase)
            if searchText.isEmpty { browseList } else { searchList }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(EcilyDesign.Fonts.display(13, weight: .medium))
                .foregroundColor(textSecondary)
            TextField("", text: $searchText,
                      prompt: Text("Search symbol or company")
                          .font(EcilyDesign.Fonts.display(14, weight: .regular))
                          .foregroundColor(isDark ? Color.white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.28)))
                .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                .tint(EcilyDesign.Colors.wallStreetGreen)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.characters)
                .focused($searchFocused)
                .submitLabel(.search)
                .onChange(of: searchText) { _, v in debouncedSearch(v) }
            if !searchText.isEmpty {
                Button { searchText = ""; searchResults = [] } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(textSecondary)
                        .font(EcilyDesign.Fonts.display(14))
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(tradingCard(isDark))
    }

    private var browseList: some View {
        // Three deliberate zones — stocks, playlists, news — each with a
        // matching section header and a generous 32pt gap between them.
        ScrollView {
            VStack(spacing: EcilyDesign.Spacing.xl) {
                stocksZone
                TrendingPlaylistsRow()
                MarketNewsFeed(query: "stock market finance investing")
                    .padding(.horizontal, EcilyDesign.Spacing.md)
            }
            .padding(.bottom, kTabBarInset)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var stocksZone: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("STOCKS")
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.top, EcilyDesign.Spacing.sm)

            // Category pills — teen opened this to browse stocks
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(discoverCategories, id: \.name) { cat in
                        categoryPill(cat.name)
                    }
                }
                .padding(.horizontal, EcilyDesign.Spacing.md)
            }

            stocksList
                .padding(.horizontal, EcilyDesign.Spacing.md)
        }
    }

    private var stocksList: some View {
        LazyVStack(spacing: 0) {
            let symbols = discoverCategories.first(where: { $0.name == selectedCategory })?.symbols ?? []
            let quotes  = symbols.compactMap { stockService.quotes[$0] }
            if stockService.isLoading && quotes.isEmpty {
                // Row-shaped skeletons — rows replace placeholders in place.
                ForEach(0..<6, id: \.self) { i in
                    StockRowSkeleton(index: i)
                        .transition(.opacity)
                }
            } else if quotes.isEmpty, let error = stockService.lastError {
                // Load failed — inline error with retry, never a blank list.
                TradingErrorCard(message: error) {
                    Task { await stockService.fetchPopular() }
                }
                .padding(.top, EcilyDesign.Spacing.sm)
            } else {
                ForEach(Array(quotes.enumerated()), id: \.element.id) { index, q in
                    StockListRow(quote: q, listIndex: index)
                }
            }
        }
    }

    /// Section header matching TrendingPlaylistsRow / MarketNewsFeed treatment.
    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(EcilyDesign.Fonts.display(10, weight: .black))
            .foregroundColor(isDark ? Color.white.opacity(0.32) : Color(hex: "#1A1A1A").opacity(0.38))
            .tracking(2)
    }

    private var searchList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                if isSearching && searchResults.isEmpty {
                    ForEach(0..<6, id: \.self) { i in
                        StockRowSkeleton(index: i)
                            .transition(.opacity)
                    }
                } else if searchResults.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(EcilyDesign.Fonts.display(28))
                            .foregroundColor(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.08))
                        Text("NO RESULTS FOR \"\(searchText)\"")
                            .font(EcilyDesign.Fonts.mono(11, weight: .semibold))
                            .foregroundColor(textSecondary)
                            .tracking(1.4)
                        Text("Try the ticker symbol — like AAPL for Apple")
                            .font(EcilyDesign.Fonts.display(12, weight: .regular))
                            .foregroundColor(isDark ? Color.white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.30))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 48)
                } else {
                    ForEach(Array(searchResults.enumerated()), id: \.element.id) { index, r in
                        SearchResultRow(result: r, listIndex: index)
                    }
                }
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.top, EcilyDesign.Spacing.sm)
            .padding(.bottom, kTabBarInset)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func categoryPill(_ name: String) -> some View {
        let isSel = selectedCategory == name
        return Button {
            withAnimation(EcilyMotion.snap) {
                selectedCategory = name
            }
            Haptics.tap()
        } label: {
            ZStack {
                if isSel {
                    Capsule()
                        .fill(EcilyDesign.Colors.wallStreetGreen)
                        .matchedGeometryEffect(id: "categoryPill", in: categoryNamespace)
                } else {
                    Capsule()
                        .fill(isDark ? TradingPalette.surface : Color(hex: "#F0EFEA"))
                }
                // Sentence case — allcaps+tracking is reserved for section labels.
                Text(name)
                    .font(EcilyDesign.Typography.caption(isSel ? .bold : .semibold))
                    .foregroundColor(
                        isSel
                            ? TradingPalette.void
                            : (isDark ? Color.white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.55))
                    )
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
            }
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func debouncedSearch(_ query: String) {
        searchTask?.cancel()
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { searchResults = []; isSearching = false; return }
        isSearching = true
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled else { return }
            let results = await stockService.searchTickers(query: q)
            guard !Task.isCancelled else { return }
            await MainActor.run { searchResults = results; isSearching = false }
        }
    }
}

// MARK: - Watchlist Tab

struct WatchlistTab: View {
    /// Hands the empty state a real way forward — switches to the Discover tab.
    var onGoToDiscover: () -> Void = {}
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @State private var initialFetchDone = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if let user = userVM.user, !user.watchlist.isEmpty {
                    ForEach(Array(user.watchlist.enumerated()), id: \.element) { index, sym in
                        if let q = stockService.quotes[sym] {
                            StockListRow(quote: q, listIndex: index)
                        } else {
                            WatchlistStubRow(symbol: sym, listIndex: index, hasResolved: initialFetchDone)
                        }
                    }
                } else {
                    watchlistEmpty
                }
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.top, EcilyDesign.Spacing.sm)
            .padding(.bottom, kTabBarInset)
        }
        .task {
            if let user = userVM.user {
                let missing = user.watchlist.filter { stockService.quotes[$0] == nil }
                if !missing.isEmpty { await stockService.fetchMultiple(symbols: missing) }
            }
            initialFetchDone = true
        }
    }

    private var watchlistEmpty: some View {
        VStack(spacing: 12) {
            Image(systemName: "star.fill")
                .font(EcilyDesign.Fonts.display(32))
                .foregroundColor(EcilyDesign.Colors.wallStreetGreen.opacity(0.2))
            Text("NO WATCHLIST YET")
                .font(EcilyDesign.Fonts.mono(11, weight: .bold))
                .foregroundColor(isDark ? Color.white.opacity(0.3) : Color(hex: "#1A1A1A").opacity(0.35))
                .tracking(1.4)
            Text("Tap the star on any stock to keep an eye on it here")
                .font(EcilyDesign.Fonts.display(12, weight: .regular))
                .foregroundColor(isDark ? Color.white.opacity(0.2) : Color(hex: "#1A1A1A").opacity(0.28))
                .multilineTextAlignment(.center)
            // Clear way forward — same standard as the empty-portfolio CTA.
            Button {
                Haptics.tap()
                onGoToDiscover()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    Text("Browse stocks")
                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                }
                .foregroundColor(TradingPalette.void)
                .padding(.horizontal, 18)
                .padding(.vertical, 9)
                .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen))
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 80)
    }
}
