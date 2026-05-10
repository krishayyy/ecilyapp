//
//  TradingView.swift
//  ecily
//
//  Bloomberg Terminal x Robinhood — premium paper trading interface.

import SwiftUI
import Charts

private let kTabBarInset: CGFloat = 100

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

// MARK: - Root Trading View

struct TradingView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @State private var selectedTab: TradeTab = .portfolio

    enum TradeTab: String, CaseIterable {
        case portfolio = "Portfolio"
        case discover  = "Discover"
        case watchlist = "Watchlist"
    }

    var body: some View {
        ZStack {
            Color(hex: "#050508").ignoresSafeArea()
            VStack(spacing: 0) {
                terminalTabBar
                    .padding(.horizontal, EcilyDesign.Spacing.md)
                    .padding(.top, EcilyDesign.Spacing.md)
                    .padding(.bottom, EcilyDesign.Spacing.sm)
                ZStack {
                    switch selectedTab {
                    case .portfolio:  PortfolioTab()
                    case .discover:   DiscoverTab()
                    case .watchlist:  WatchlistTab()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task { await stockService.fetchPopular() }
    }

    private var terminalTabBar: some View {
        HStack(spacing: 0) {
            ForEach(TradeTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.75)) { selectedTab = tab }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    VStack(spacing: 5) {
                        Text(tab.rawValue.uppercased())
                            .font(.system(size: 11, weight: selectedTab == tab ? .bold : .medium, design: .monospaced))
                            .foregroundColor(selectedTab == tab ? EcilyDesign.Colors.wallStreetGreen : Color.white.opacity(0.35))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                        Rectangle()
                            .fill(selectedTab == tab ? EcilyDesign.Colors.wallStreetGreen : Color.clear)
                            .frame(height: 2)
                    }
                }
            }
        }
        .background(Color(hex: "#0A0A0F"))
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color(hex: "#1A1A26")).frame(height: 1)
        }
    }
}

// MARK: - Portfolio Tab

private struct PortfolioTab: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @State private var animatedValue: Double = 0

    var body: some View {
        ScrollView {
            if let user = userVM.user {
                VStack(spacing: EcilyDesign.Spacing.md) {
                    portfolioHero(user: user)
                    PortfolioChartCard(holdings: user.portfolio.holdings)
                    statRow(user: user)
                    holdingsSection(user: user)
                }
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.top, EcilyDesign.Spacing.sm)
                .padding(.bottom, kTabBarInset)
            }
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func portfolioHero(user: EcilyUser) -> some View {
        let gain = user.portfolio.totalValue - AppConstants.startingPortfolioValue
        let pct = AppConstants.startingPortfolioValue > 0 ? (gain / AppConstants.startingPortfolioValue) * 100 : 0
        let isUp = gain >= 0

        return VStack(spacing: 6) {
            Text("TOTAL VALUE")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.35))
                .tracking(1.5)
            Text(String(format: "$%.2f", user.portfolio.totalValue))
                .font(.system(size: 42, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            HStack(spacing: 6) {
                Image(systemName: isUp ? "arrow.up.right" : "arrow.down.right")
                    .font(.system(size: 12, weight: .bold))
                Text(String(format: "%@$%.2f  (%@%.2f%%)",
                            isUp ? "+" : "", gain,
                            isUp ? "+" : "", pct))
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
            }
            .foregroundColor(isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
        }
        .padding(.top, EcilyDesign.Spacing.md)
        .frame(maxWidth: .infinity)
    }

    private func statRow(user: EcilyUser) -> some View {
        let invested = user.portfolio.holdings.reduce(0.0) { $0 + $1.currentValue }
        let gain = user.portfolio.totalValue - AppConstants.startingPortfolioValue
        let pct = AppConstants.startingPortfolioValue > 0 ? (gain / AppConstants.startingPortfolioValue) * 100 : 0

        return HStack(spacing: EcilyDesign.Spacing.sm) {
            terminalStatChip(label: "BUYING POWER",
                             value: String(format: "$%.2f", user.portfolio.balance),
                             valueColor: .white)
            terminalStatChip(label: "INVESTED",
                             value: String(format: "$%.2f", invested),
                             valueColor: EcilyDesign.Colors.xpBlue)
            terminalStatChip(label: "ALL-TIME",
                             value: String(format: "%@%.2f%%", gain >= 0 ? "+" : "", pct),
                             valueColor: gain >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
        }
    }

    private func terminalStatChip(label: String, value: String, valueColor: Color) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.35))
                .tracking(0.8)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(value)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, EcilyDesign.Spacing.sm)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                .fill(Color(hex: "#1A1A26"))
                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                    .stroke(Color(hex: "#2A2A3A"), lineWidth: 1))
        )
    }

    @ViewBuilder
    private func holdingsSection(user: EcilyUser) -> some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.sm) {
            HStack {
                Text("POSITIONS")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.white.opacity(0.45))
                    .tracking(1.5)
                Spacer()
                if !user.portfolio.holdings.isEmpty {
                    Button {
                        Task {
                            guard var u = userVM.user else { return }
                            await stockService.refreshHoldings(in: &u.portfolio)
                            await userVM.saveUser(u)
                        }
                    } label: {
                        Label("REFRESH", systemImage: "arrow.clockwise")
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                    }
                }
            }
            .padding(.top, EcilyDesign.Spacing.xs)

            if user.portfolio.holdings.isEmpty {
                emptyHoldings
            } else {
                ForEach(user.portfolio.holdings) { h in
                    HoldingRow(holding: h)
                }
            }
        }
    }

    private var emptyHoldings: some View {
        VStack(spacing: 14) {
            Image(systemName: "chart.xyaxis.line")
                .font(.system(size: 36))
                .foregroundColor(Color.white.opacity(0.1))
            Text("NO OPEN POSITIONS")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.3))
                .tracking(1.2)
            Text("Navigate to Discover to execute your first trade")
                .font(.system(size: 12, weight: .regular, design: .rounded))
                .foregroundColor(Color.white.opacity(0.2))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 52)
    }
}

// MARK: - Portfolio Chart Card

struct PortfolioChartCard: View {
    let holdings: [Portfolio.Holding]
    @EnvironmentObject private var stockService: StockService

    @State private var selectedRange: ChartRange = .day
    @State private var chartPoints: [ChartPoint] = []
    @State private var isChartLoading = false
    @State private var draggedPoint: ChartPoint?
    @State private var dragRevertTask: Task<Void, Never>?

    private var firstClose: Double { chartPoints.first?.close ?? 0 }
    private var lastClose: Double { chartPoints.last?.close ?? 0 }
    private var change: Double { lastClose - firstClose }
    private var changePct: Double { firstClose > 0 ? (change / firstClose) * 100 : 0 }
    private var isUp: Bool { change >= 0 }
    private var lineColor: Color { isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error }

    var body: some View {
        VStack(spacing: EcilyDesign.Spacing.sm) {
            chartHeader
            chartCanvas.frame(height: 180)
            RangePicker(selectedRange: $selectedRange, onChange: triggerLoad)
        }
        .padding(EcilyDesign.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(Color(hex: "#1A1A26"))
                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .stroke(Color(hex: "#2A2A3A"), lineWidth: 1))
        )
        .task { await doLoad() }
    }

    @ViewBuilder
    private var chartHeader: some View {
        if let dp = draggedPoint {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(String(format: "$%.2f", dp.close))
                        .font(.system(size: 28, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    Text(formatDate(dp.timestamp))
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.45))
                }
                Spacer()
            }
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: isUp ? "arrow.up.right" : "arrow.down.right")
                    .font(.system(size: 14, weight: .bold))
                Text(String(format: "%@%.2f%%", isUp ? "+" : "", changePct))
                    .font(.system(size: 28, weight: .bold, design: .monospaced))
                Text(selectedRange.rawValue)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundColor(Color.white.opacity(0.4))
                Spacer()
            }
            .foregroundColor(lineColor)
        }
    }

    @ViewBuilder
    private var chartCanvas: some View {
        ZStack {
            if chartPoints.count >= 2 {
                Chart {
                    ForEach(chartPoints) { pt in
                        LineMark(x: .value("T", pt.timestamp), y: .value("V", pt.close))
                            .foregroundStyle(lineColor)
                            .interpolationMethod(.catmullRom)
                            .lineStyle(StrokeStyle(lineWidth: 2.2, lineCap: .round))
                        AreaMark(x: .value("T", pt.timestamp), y: .value("V", pt.close))
                            .foregroundStyle(LinearGradient(
                                colors: [lineColor.opacity(0.25), Color.clear],
                                startPoint: .top, endPoint: .bottom))
                            .interpolationMethod(.catmullRom)
                    }
                    if let dp = draggedPoint {
                        RuleMark(x: .value("T", dp.timestamp))
                            .foregroundStyle(Color.white.opacity(0.25))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        PointMark(x: .value("T", dp.timestamp), y: .value("V", dp.close))
                            .foregroundStyle(lineColor)
                            .symbolSize(72)
                    }
                }
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .chartPlotStyle { $0.background(Color.clear) }
                .chartOverlay { proxy in
                    GeometryReader { geo in
                        Rectangle().fill(Color.clear).contentShape(Rectangle())
                            .gesture(DragGesture(minimumDistance: 0)
                                .onChanged { v in scrub(at: v.location, proxy: proxy, geo: geo) }
                                .onEnded { _ in scheduleRevert() })
                    }
                }
                .opacity(isChartLoading ? 0.35 : 1.0)
                .animation(.easeInOut(duration: 0.3), value: chartPoints.count)
            } else if !isChartLoading {
                VStack(spacing: 8) {
                    Image(systemName: "chart.line.flattrend.xyaxis")
                        .font(.system(size: 24))
                        .foregroundColor(Color.white.opacity(0.12))
                    Text("AWAITING DATA")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.2))
                        .tracking(1.2)
                }
            }
            if isChartLoading {
                ProgressView().tint(EcilyDesign.Colors.wallStreetGreen)
            }
        }
    }

    private func scrub(at location: CGPoint, proxy: ChartProxy, geo: GeometryProxy) {
        let plot = geo[proxy.plotAreaFrame]
        let x = location.x - plot.origin.x
        guard x >= 0, x <= plot.size.width else { return }
        guard let date: Date = proxy.value(atX: x) else { return }
        let nearest = chartPoints.min(by: {
            abs($0.timestamp.timeIntervalSince(date)) < abs($1.timestamp.timeIntervalSince(date))
        })
        if let nearest = nearest, nearest.id != draggedPoint?.id {
            draggedPoint = nearest
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        }
    }

    private func scheduleRevert() {
        dragRevertTask?.cancel()
        dragRevertTask = Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation(.easeOut(duration: 0.2)) { draggedPoint = nil }
            }
        }
    }

    private func triggerLoad() { Task { await doLoad() } }

    private func doLoad() async {
        isChartLoading = true
        defer { isChartLoading = false }
        do {
            let pts = try await stockService.fetchPortfolioChart(holdings: holdings, range: selectedRange)
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.35)) {
                    chartPoints = pts
                    draggedPoint = nil
                }
            }
        } catch {
            await MainActor.run { chartPoints = [] }
        }
    }

    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        switch selectedRange {
        case .day:              f.dateFormat = "h:mm a"
        case .week:             f.dateFormat = "EEE h:mm a"
        case .month, .threeMonth: f.dateFormat = "MMM d"
        case .year:             f.dateFormat = "MMM d, yyyy"
        case .fiveYear:         f.dateFormat = "MMM yyyy"
        }
        return f.string(from: date)
    }
}

// MARK: - Discover Tab

private struct DiscoverTab: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @State private var searchText = ""
    @State private var searchResults: [TickerSearchResult] = []
    @State private var isSearching = false
    @State private var selectedCategory = "Trending"
    @State private var searchTask: Task<Void, Never>?
    @FocusState private var searchFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            searchBar
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.bottom, EcilyDesign.Spacing.sm)
                .background(Color(hex: "#0A0A0F"))
            if searchText.isEmpty { browseList } else { searchList }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Color.white.opacity(0.35))
            TextField("", text: $searchText,
                      prompt: Text("SEARCH SYMBOL OR COMPANY")
                          .font(.system(size: 12, weight: .medium, design: .monospaced))
                          .foregroundColor(Color.white.opacity(0.25)))
                .font(.system(size: 14, weight: .semibold, design: .monospaced))
                .foregroundColor(.white)
                .tint(EcilyDesign.Colors.wallStreetGreen)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.characters)
                .focused($searchFocused)
                .submitLabel(.search)
                .onChange(of: searchText) { _, v in debouncedSearch(v) }
            if !searchText.isEmpty {
                Button { searchText = ""; searchResults = [] } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color.white.opacity(0.3))
                        .font(.system(size: 14))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                .fill(Color(hex: "#1A1A26"))
                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                    .stroke(Color(hex: "#2A2A3A"), lineWidth: 1))
        )
    }

    private var browseList: some View {
        ScrollView {
            VStack(spacing: EcilyDesign.Spacing.md) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(discoverCategories, id: \.name) { cat in
                            categoryPill(cat.name)
                        }
                    }
                    .padding(.horizontal, EcilyDesign.Spacing.md)
                }
                LazyVStack(spacing: 6) {
                    let symbols = discoverCategories.first(where: { $0.name == selectedCategory })?.symbols ?? []
                    let quotes = symbols.compactMap { stockService.quotes[$0] }
                    if stockService.isLoading && quotes.isEmpty {
                        ProgressView().tint(EcilyDesign.Colors.wallStreetGreen).padding(.top, 60)
                    } else {
                        ForEach(quotes) { q in StockListRow(quote: q) }
                    }
                }
                .padding(.horizontal, EcilyDesign.Spacing.md)
            }
            .padding(.bottom, kTabBarInset)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var searchList: some View {
        ScrollView {
            LazyVStack(spacing: 6) {
                if isSearching && searchResults.isEmpty {
                    ProgressView().tint(EcilyDesign.Colors.wallStreetGreen).padding(.top, 40)
                } else if searchResults.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 28))
                            .foregroundColor(Color.white.opacity(0.1))
                        Text("NO RESULTS FOR \"\(searchText)\"")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundColor(Color.white.opacity(0.25))
                            .tracking(0.8)
                    }
                    .padding(.top, 48)
                } else {
                    ForEach(searchResults) { r in SearchResultRow(result: r) }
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
            withAnimation(.spring(response: 0.25)) { selectedCategory = name }
        } label: {
            Text(name.uppercased())
                .font(.system(size: 11, weight: isSel ? .bold : .semibold, design: .monospaced))
                .foregroundColor(isSel ? Color(hex: "#050508") : Color.white.opacity(0.5))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(isSel ? EcilyDesign.Colors.wallStreetGreen : Color(hex: "#1A1A26")))
        }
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

private struct WatchlistTab: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                if let user = userVM.user, !user.watchlist.isEmpty {
                    ForEach(user.watchlist, id: \.self) { sym in
                        if let q = stockService.quotes[sym] {
                            StockListRow(quote: q)
                        } else {
                            WatchlistStubRow(symbol: sym)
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
        }
    }

    private var watchlistEmpty: some View {
        VStack(spacing: 12) {
            Image(systemName: "star.fill")
                .font(.system(size: 32))
                .foregroundColor(EcilyDesign.Colors.wallStreetGreen.opacity(0.2))
            Text("WATCHLIST EMPTY")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.3))
                .tracking(1.2)
            Text("Tap the star on any instrument to add it here")
                .font(.system(size: 12, weight: .regular, design: .rounded))
                .foregroundColor(Color.white.opacity(0.2))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 80)
    }
}

// MARK: - Reusable Row Components

private struct WatchlistStubRow: View {
    let symbol: String
    var body: some View {
        HStack {
            SymbolBadge(symbol: symbol)
            VStack(alignment: .leading, spacing: 2) {
                Text(symbol)
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                Text("LOADING")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(Color.white.opacity(0.3))
            }
            Spacer()
            ProgressView().tint(EcilyDesign.Colors.wallStreetGreen.opacity(0.6))
        }
        .padding(EcilyDesign.Spacing.md)
        .background(terminalCard)
    }
}

private struct SymbolBadge: View {
    let symbol: String
    var body: some View {
        let letter = symbol.first.map(String.init) ?? "?"
        let hue = Double(symbol.unicodeScalars.first?.value ?? 65) / 128.0
        let bg = Color(hue: hue.truncatingRemainder(dividingBy: 1.0), saturation: 0.5, brightness: 0.38)
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(bg)
                .frame(width: 40, height: 40)
            Text(letter)
                .font(.system(size: 16, weight: .black, design: .monospaced))
                .foregroundColor(.white)
        }
    }
}

struct HoldingRow: View {
    let holding: Portfolio.Holding
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @State private var sheetQuote: StockQuote?

    var body: some View {
        Button {
            Task {
                if let q = try? await stockService.fetchQuote(symbol: holding.symbol) {
                    sheetQuote = q
                } else {
                    sheetQuote = StockQuote(
                        id: holding.symbol, symbol: holding.symbol, name: holding.symbol,
                        price: holding.currentPrice, change: 0, changePercent: 0,
                        previousClose: holding.currentPrice, fetchedAt: Date()
                    )
                }
            }
        } label: {
            HStack(spacing: 12) {
                SymbolBadge(symbol: holding.symbol)
                VStack(alignment: .leading, spacing: 3) {
                    Text(holding.symbol)
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    Text(String(format: "%.4g SHS", holding.shares))
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.35))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text(String(format: "$%.2f", holding.currentValue))
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    let up = holding.gainLoss >= 0
                    Text(String(format: "%@$%.2f", up ? "+" : "", holding.gainLoss))
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(up ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(Color.white.opacity(0.2))
            }
            .padding(EcilyDesign.Spacing.md)
            .background(terminalCard)
        }
        .buttonStyle(PressableButtonStyle())
        .sheet(item: $sheetQuote) { q in
            StockDetailSheet(quote: q)
                .environmentObject(userVM)
                .environmentObject(stockService)
        }
    }
}

private struct StockListRow: View {
    let quote: StockQuote
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @State private var showSheet = false

    var body: some View {
        Button { showSheet = true } label: {
            HStack(spacing: 12) {
                SymbolBadge(symbol: quote.symbol)
                VStack(alignment: .leading, spacing: 3) {
                    Text(quote.symbol)
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    Text(quote.name)
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.4))
                        .lineLimit(1)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text(quote.priceString)
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    Text(quote.changePercentString)
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(quote.isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                }
                Button {
                    Task { await userVM.toggleWatchlist(symbol: quote.symbol) }
                } label: {
                    let watched = userVM.user?.watchlist.contains(quote.symbol) ?? false
                    Image(systemName: watched ? "star.fill" : "star")
                        .font(.system(size: 13))
                        .foregroundColor(watched ? EcilyDesign.Colors.wallStreetGreen : Color.white.opacity(0.25))
                }
                .buttonStyle(.plain)
                .padding(.leading, 4)
            }
            .padding(EcilyDesign.Spacing.md)
            .background(terminalCard)
        }
        .buttonStyle(PressableButtonStyle())
        .sheet(isPresented: $showSheet) {
            StockDetailSheet(quote: quote)
                .environmentObject(userVM)
                .environmentObject(stockService)
        }
    }
}

private struct SearchResultRow: View {
    let result: TickerSearchResult
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @State private var sheetQuote: StockQuote?
    @State private var isLoading = false

    var body: some View {
        Button {
            isLoading = true
            Task {
                if let q = try? await stockService.fetchQuote(symbol: result.symbol) {
                    sheetQuote = q
                }
                isLoading = false
            }
        } label: {
            HStack(spacing: 12) {
                SymbolBadge(symbol: result.symbol)
                VStack(alignment: .leading, spacing: 3) {
                    Text(result.symbol)
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    Text(result.name)
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.4))
                        .lineLimit(1)
                }
                Spacer()
                if isLoading {
                    ProgressView().tint(EcilyDesign.Colors.wallStreetGreen)
                } else {
                    Text(result.exchange)
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.35))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color(hex: "#12121A")))
                }
            }
            .padding(EcilyDesign.Spacing.md)
            .background(terminalCard)
        }
        .buttonStyle(PressableButtonStyle())
        .sheet(item: $sheetQuote) { q in
            StockDetailSheet(quote: q)
                .environmentObject(userVM)
                .environmentObject(stockService)
        }
    }
}

// MARK: - Terminal Card Style Helper

private var terminalCard: some View {
    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
        .fill(Color(hex: "#1A1A26"))
        .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
            .stroke(Color(hex: "#2A2A3A"), lineWidth: 1))
}

// MARK: - Stock Detail Sheet (Full Premium)

struct StockDetailSheet: View {
    let quote: StockQuote
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.dismiss) private var dismiss

    @State private var showBuy = false
    @State private var showSell = false

    private var isWatched: Bool { userVM.user?.watchlist.contains(quote.symbol) ?? false }
    private var ownedShares: Double {
        userVM.user?.portfolio.holdings.first(where: { $0.symbol == quote.symbol })?.shares ?? 0
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#050508").ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 0) {
                        priceHero
                        SymbolChartCard(symbol: quote.symbol, isUp: quote.isUp)
                            .padding(.horizontal, EcilyDesign.Spacing.md)
                            .padding(.top, EcilyDesign.Spacing.md)
                        companyInfoRow
                        if ownedShares > 0.0001 { positionCard }
                        askCilyRow
                        Spacer(minLength: 120)
                    }
                    .padding(.bottom, kTabBarInset)
                }
                VStack {
                    Spacer()
                    tradeBar
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("CLOSE") { dismiss() }
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        Task { await userVM.toggleWatchlist(symbol: quote.symbol) }
                    } label: {
                        Image(systemName: isWatched ? "star.fill" : "star")
                            .foregroundColor(isWatched ? EcilyDesign.Colors.wallStreetGreen : Color.white.opacity(0.4))
                    }
                }
            }
        }
        .sheet(isPresented: $showBuy) {
            BuyOrderSheet(quote: quote)
                .environmentObject(userVM)
                .environmentObject(stockService)
        }
        .sheet(isPresented: $showSell) {
            SellOrderSheet(quote: quote)
                .environmentObject(userVM)
                .environmentObject(stockService)
        }
    }

    private var priceHero: some View {
        VStack(spacing: 6) {
            Text(quote.symbol)
                .font(.system(size: 13, weight: .black, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.5))
                .tracking(2)
            Text(String(format: "$%.2f", quote.price))
                .font(.system(size: 48, weight: .black, design: .monospaced))
                .foregroundColor(.white)
            HStack(spacing: 8) {
                Image(systemName: quote.isUp ? "arrow.up.right" : "arrow.down.right")
                    .font(.system(size: 13, weight: .bold))
                Text("\(quote.changeString)  \(quote.changePercentString)")
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
            }
            .foregroundColor(quote.isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(Capsule().fill(
                (quote.isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error).opacity(0.1)
            ))
        }
        .padding(.top, EcilyDesign.Spacing.lg)
        .padding(.bottom, EcilyDesign.Spacing.sm)
        .frame(maxWidth: .infinity)
    }

    private var companyInfoRow: some View {
        HStack(spacing: 0) {
            infoCell(label: "COMPANY", value: quote.name)
            Divider().background(Color(hex: "#2A2A3A")).frame(height: 40)
            infoCell(label: "PREV CLOSE", value: String(format: "$%.2f", quote.previousClose))
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.md)
    }

    private func infoCell(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.35))
                .tracking(0.8)
            Text(value)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, EcilyDesign.Spacing.sm)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                .fill(Color(hex: "#1A1A26"))
                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                    .stroke(Color(hex: "#2A2A3A"), lineWidth: 1))
        )
    }

    private var positionCard: some View {
        let holding = userVM.user?.portfolio.holdings.first(where: { $0.symbol == quote.symbol })
        return VStack(spacing: 0) {
            HStack {
                Text("OPEN POSITION")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.white.opacity(0.35))
                    .tracking(1.2)
                Spacer()
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.top, EcilyDesign.Spacing.md)

            HStack(spacing: 0) {
                positionCell(label: "SHARES", value: String(format: "%.4g", holding?.shares ?? 0))
                positionCell(label: "AVG COST", value: String(format: "$%.2f", holding?.avgBuyPrice ?? 0))
                let gl = holding?.gainLoss ?? 0
                let up = gl >= 0
                positionCell(label: "UNREAL P&L",
                             value: String(format: "%@$%.2f", up ? "+" : "", gl),
                             valueColor: up ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.top, 8)
            .padding(.bottom, EcilyDesign.Spacing.md)
        }
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(Color(hex: "#1A1A26"))
                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .stroke(Color(hex: "#2A2A3A"), lineWidth: 1))
        )
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.md)
    }

    private func positionCell(label: String, value: String, valueColor: Color = .white) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.3))
                .tracking(0.6)
            Text(value)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    private var askCilyRow: some View {
        Button {
            NotificationCenter.default.post(
                name: Notification.Name("AskCilyAboutStock"),
                object: nil,
                userInfo: ["symbol": quote.symbol, "name": quote.name]
            )
            dismiss()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.system(size: 13))
                Text("ASK CILY ABOUT \(quote.symbol)")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .tracking(0.6)
            }
            .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.full)
                    .stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.3), lineWidth: 1)
            )
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.lg)
    }

    private var tradeBar: some View {
        HStack(spacing: 12) {
            Button { showBuy = true } label: {
                Text("BUY \(quote.symbol)")
                    .font(.system(size: 14, weight: .black, design: .monospaced))
                    .foregroundColor(Color(hex: "#050508"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                            .fill(EcilyDesign.Colors.wallStreetGreen)
                    )
            }
            if ownedShares > 0.0001 {
                Button { showSell = true } label: {
                    Text("SELL")
                        .font(.system(size: 14, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                                .fill(Color(hex: "#1A1A26"))
                                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                                    .stroke(EcilyDesign.Colors.error.opacity(0.6), lineWidth: 1.5))
                        )
                }
            }
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.vertical, EcilyDesign.Spacing.sm)
        .background(
            Color(hex: "#0A0A0F")
                .overlay(alignment: .top) {
                    Rectangle().fill(Color(hex: "#1A1A26")).frame(height: 1)
                }
        )
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Buy Order Sheet

struct BuyOrderSheet: View {
    let quote: StockQuote
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.dismiss) private var dismiss

    @State private var sharesText = ""
    @State private var confirming = false
    @State private var isTrading = false
    @State private var tradeError: String?
    @State private var tradeSuccess = false
    @FocusState private var fieldFocused: Bool

    private var shares: Double { Double(sharesText) ?? 0 }
    private var totalCost: Double { shares * quote.price }
    private var buyingPower: Double { userVM.user?.portfolio.balance ?? 0 }
    private var canConfirm: Bool { shares > 0 && totalCost <= buyingPower }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#050508").ignoresSafeArea()
                if tradeSuccess {
                    successOverlay
                } else {
                    VStack(spacing: 0) {
                        orderForm.padding(.horizontal, EcilyDesign.Spacing.md)
                        Spacer()
                        bottomBar
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("CANCEL") { dismiss() }
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.5))
                }
                ToolbarItem(placement: .principal) {
                    Text("BUY \(quote.symbol)")
                        .font(.system(size: 13, weight: .black, design: .monospaced))
                        .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                }
            }
        }
    }

    private var orderForm: some View {
        VStack(spacing: EcilyDesign.Spacing.lg) {
            VStack(spacing: EcilyDesign.Spacing.sm) {
                Text("SHARES")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.white.opacity(0.35))
                    .tracking(1.2)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    TextField("0.000", text: $sharesText)
                        .font(.system(size: 52, weight: .black, design: .monospaced))
                        .foregroundColor(shares > 0 ? .white : Color.white.opacity(0.2))
                        .tint(EcilyDesign.Colors.wallStreetGreen)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.center)
                        .focused($fieldFocused)
                }
                if shares > 0 {
                    Text(String(format: "TOTAL  $%.2f", totalCost))
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundColor(canConfirm ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                }
            }
            .padding(.top, EcilyDesign.Spacing.xl)

            quickSharesRow

            VStack(spacing: 8) {
                orderDetailRow(label: "PRICE", value: quote.priceString)
                orderDetailRow(label: "ESTIMATED TOTAL", value: String(format: "$%.2f", totalCost))
                Divider().background(Color(hex: "#2A2A3A"))
                orderDetailRow(label: "BUYING POWER AFTER",
                               value: String(format: "$%.2f", buyingPower - totalCost),
                               valueColor: canConfirm ? .white : EcilyDesign.Colors.error)
            }
            .padding(EcilyDesign.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .fill(Color(hex: "#1A1A26"))
                    .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                        .stroke(Color(hex: "#2A2A3A"), lineWidth: 1))
            )

            if let err = tradeError {
                Text(err)
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var quickSharesRow: some View {
        HStack(spacing: EcilyDesign.Spacing.sm) {
            ForEach([0.1, 0.5, 1.0, 5.0], id: \.self) { amt in
                Button { sharesText = amt == amt.rounded() ? String(Int(amt)) : String(amt) } label: {
                    Text(amt == amt.rounded() ? "\(Int(amt)) SH" : "\(amt) SH")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                                .stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.3), lineWidth: 1)
                        )
                }
            }
            Button {
                let maxShares = buyingPower / max(quote.price, 0.01)
                sharesText = String(format: "%.3f", maxShares)
            } label: {
                Text("MAX")
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.12)))
            }
        }
    }

    private func orderDetailRow(label: String, value: String, valueColor: Color = .white) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.4))
            Spacer()
            Text(value)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(valueColor)
        }
    }

    private var bottomBar: some View {
        VStack(spacing: 12) {
            if confirming {
                VStack(spacing: 8) {
                    Text("CONFIRM ORDER")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.45))
                        .tracking(1)
                    Text("Buy \(sharesText) shares of \(quote.symbol) for \(String(format: "$%.2f", totalCost))")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    HStack(spacing: 12) {
                        Button { confirming = false } label: {
                            Text("BACK")
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundColor(Color.white.opacity(0.6))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                                        .stroke(Color(hex: "#2A2A3A"), lineWidth: 1)
                                )
                        }
                        Button { executeBuy() } label: {
                            ZStack {
                                if isTrading {
                                    ProgressView().tint(Color(hex: "#050508"))
                                } else {
                                    Text("EXECUTE BUY")
                                        .font(.system(size: 13, weight: .black, design: .monospaced))
                                        .foregroundColor(Color(hex: "#050508"))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                                .fill(EcilyDesign.Colors.wallStreetGreen))
                        }
                        .disabled(isTrading)
                    }
                }
            } else {
                Button { confirming = true } label: {
                    Text("REVIEW ORDER")
                        .font(.system(size: 15, weight: .black, design: .monospaced))
                        .foregroundColor(Color(hex: "#050508"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                                .fill(canConfirm ? EcilyDesign.Colors.wallStreetGreen : Color.white.opacity(0.15))
                        )
                }
                .disabled(!canConfirm)
            }
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.vertical, EcilyDesign.Spacing.sm)
        .background(Color(hex: "#0A0A0F")
            .overlay(alignment: .top) { Rectangle().fill(Color(hex: "#1A1A26")).frame(height: 1) })
        .ignoresSafeArea(edges: .bottom)
    }

    private var successOverlay: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle()
                    .fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.12))
                    .frame(width: 100, height: 100)
                Image(systemName: "checkmark")
                    .font(.system(size: 44, weight: .black))
                    .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
            }
            Text("ORDER EXECUTED")
                .font(.system(size: 18, weight: .black, design: .monospaced))
                .foregroundColor(.white)
                .tracking(2)
            Text("Bought \(sharesText) shares of \(quote.symbol)")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(Color.white.opacity(0.5))
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .transition(.opacity.combined(with: .scale(scale: 0.95)))
    }

    private func executeBuy() {
        guard var user = userVM.user else { return }
        isTrading = true
        tradeError = nil
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        Task {
            do {
                try await stockService.buy(symbol: quote.symbol, shares: shares, portfolio: &user.portfolio)
                await userVM.saveUser(user)
                await MainActor.run {
                    withAnimation(.spring(response: 0.4)) { tradeSuccess = true }
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                }
                try? await Task.sleep(nanoseconds: 1_800_000_000)
                dismiss()
            } catch {
                await MainActor.run {
                    tradeError = error.localizedDescription
                    confirming = false
                    UINotificationFeedbackGenerator().notificationOccurred(.error)
                }
            }
            isTrading = false
        }
    }
}

// MARK: - Sell Order Sheet

struct SellOrderSheet: View {
    let quote: StockQuote
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.dismiss) private var dismiss

    @State private var sharesText = ""
    @State private var confirming = false
    @State private var isTrading = false
    @State private var tradeError: String?
    @State private var tradeSuccess = false
    @FocusState private var fieldFocused: Bool

    private var shares: Double { Double(sharesText) ?? 0 }
    private var proceeds: Double { shares * quote.price }
    private var ownedShares: Double {
        userVM.user?.portfolio.holdings.first(where: { $0.symbol == quote.symbol })?.shares ?? 0
    }
    private var canConfirm: Bool { shares > 0 && shares <= ownedShares }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#050508").ignoresSafeArea()
                if tradeSuccess {
                    successOverlay
                } else {
                    VStack(spacing: 0) {
                        orderForm.padding(.horizontal, EcilyDesign.Spacing.md)
                        Spacer()
                        bottomBar
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("CANCEL") { dismiss() }
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.5))
                }
                ToolbarItem(placement: .principal) {
                    Text("SELL \(quote.symbol)")
                        .font(.system(size: 13, weight: .black, design: .monospaced))
                        .foregroundColor(EcilyDesign.Colors.error)
                }
            }
        }
    }

    private var orderForm: some View {
        VStack(spacing: EcilyDesign.Spacing.lg) {
            VStack(spacing: EcilyDesign.Spacing.sm) {
                Text("SHARES TO SELL")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.white.opacity(0.35))
                    .tracking(1.2)
                TextField("0.000", text: $sharesText)
                    .font(.system(size: 52, weight: .black, design: .monospaced))
                    .foregroundColor(shares > 0 ? .white : Color.white.opacity(0.2))
                    .tint(EcilyDesign.Colors.error)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .focused($fieldFocused)
                if shares > 0 {
                    Text(String(format: "PROCEEDS  $%.2f", proceeds))
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundColor(canConfirm ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                }
            }
            .padding(.top, EcilyDesign.Spacing.xl)

            HStack(spacing: EcilyDesign.Spacing.sm) {
                ForEach([0.25, 0.5, 0.75], id: \.self) { pct in
                    Button {
                        sharesText = String(format: "%.3f", ownedShares * pct)
                    } label: {
                        Text("\(Int(pct * 100))%")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(EcilyDesign.Colors.error)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                                    .stroke(EcilyDesign.Colors.error.opacity(0.3), lineWidth: 1)
                            )
                    }
                }
                Button { sharesText = String(format: "%.3f", ownedShares) } label: {
                    Text("ALL")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .foregroundColor(EcilyDesign.Colors.error)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(EcilyDesign.Colors.error.opacity(0.12)))
                }
            }

            VStack(spacing: 8) {
                orderDetailRow(label: "OWNED", value: String(format: "%.4g SHS", ownedShares))
                orderDetailRow(label: "MARKET PRICE", value: quote.priceString)
                orderDetailRow(label: "ESTIMATED PROCEEDS", value: String(format: "$%.2f", proceeds))
            }
            .padding(EcilyDesign.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .fill(Color(hex: "#1A1A26"))
                    .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                        .stroke(Color(hex: "#2A2A3A"), lineWidth: 1))
            )

            if let err = tradeError {
                Text(err)
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func orderDetailRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.4))
            Spacer()
            Text(value)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
        }
    }

    private var bottomBar: some View {
        VStack(spacing: 12) {
            if confirming {
                VStack(spacing: 8) {
                    Text("CONFIRM SELL ORDER")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.45))
                        .tracking(1)
                    Text("Sell \(sharesText) shares of \(quote.symbol) at market")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    HStack(spacing: 12) {
                        Button { confirming = false } label: {
                            Text("BACK")
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundColor(Color.white.opacity(0.6))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                                        .stroke(Color(hex: "#2A2A3A"), lineWidth: 1)
                                )
                        }
                        Button { executeSell() } label: {
                            ZStack {
                                if isTrading {
                                    ProgressView().tint(.white)
                                } else {
                                    Text("EXECUTE SELL")
                                        .font(.system(size: 13, weight: .black, design: .monospaced))
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                                .fill(EcilyDesign.Colors.error))
                        }
                        .disabled(isTrading)
                    }
                }
            } else {
                Button { confirming = true } label: {
                    Text("REVIEW SELL ORDER")
                        .font(.system(size: 15, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm)
                                .fill(canConfirm ? EcilyDesign.Colors.error : Color.white.opacity(0.12))
                        )
                }
                .disabled(!canConfirm)
            }
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.vertical, EcilyDesign.Spacing.sm)
        .background(Color(hex: "#0A0A0F")
            .overlay(alignment: .top) { Rectangle().fill(Color(hex: "#1A1A26")).frame(height: 1) })
        .ignoresSafeArea(edges: .bottom)
    }

    private var successOverlay: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle()
                    .fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.1))
                    .frame(width: 100, height: 100)
                Image(systemName: "checkmark")
                    .font(.system(size: 44, weight: .black))
                    .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
            }
            Text("ORDER EXECUTED")
                .font(.system(size: 18, weight: .black, design: .monospaced))
                .foregroundColor(.white)
                .tracking(2)
            Text("Sold \(sharesText) shares of \(quote.symbol)")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(Color.white.opacity(0.5))
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .transition(.opacity.combined(with: .scale(scale: 0.95)))
    }

    private func executeSell() {
        guard var user = userVM.user else { return }
        isTrading = true
        tradeError = nil
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        Task {
            do {
                try await stockService.sell(symbol: quote.symbol, shares: shares, portfolio: &user.portfolio)
                await userVM.saveUser(user)
                await MainActor.run {
                    withAnimation(.spring(response: 0.4)) { tradeSuccess = true }
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                }
                try? await Task.sleep(nanoseconds: 1_800_000_000)
                dismiss()
            } catch {
                await MainActor.run {
                    tradeError = error.localizedDescription
                    confirming = false
                    UINotificationFeedbackGenerator().notificationOccurred(.error)
                }
            }
            isTrading = false
        }
    }
}

// MARK: - Symbol Chart Card (single-symbol, used in StockDetailSheet)

struct SymbolChartCard: View {
    let symbol: String
    let isUp: Bool
    @EnvironmentObject private var stockService: StockService

    @State private var selectedRange: ChartRange = .day
    @State private var chartPoints: [ChartPoint] = []
    @State private var isChartLoading = false
    @State private var draggedPoint: ChartPoint?
    @State private var dragRevertTask: Task<Void, Never>?

    private var firstClose: Double { chartPoints.first?.close ?? 0 }
    private var lastClose: Double { chartPoints.last?.close ?? 0 }
    private var change: Double { lastClose - firstClose }
    private var changePct: Double { firstClose > 0 ? (change / firstClose) * 100 : 0 }
    private var rangeIsUp: Bool { change >= 0 }
    private var lineColor: Color { rangeIsUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error }

    var body: some View {
        VStack(spacing: EcilyDesign.Spacing.sm) {
            chartHeader
            chartCanvas.frame(height: 200)
            RangePicker(selectedRange: $selectedRange, onChange: triggerLoad)
        }
        .padding(EcilyDesign.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(Color(hex: "#1A1A26"))
                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .stroke(Color(hex: "#2A2A3A"), lineWidth: 1))
        )
        .task { await doLoad() }
    }

    @ViewBuilder
    private var chartHeader: some View {
        if let dp = draggedPoint {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(String(format: "$%.2f", dp.close))
                        .font(.system(size: 22, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    Text(formatDate(dp.timestamp))
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.4))
                }
                Spacer()
                Image(systemName: "hand.draw")
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.2))
            }
        } else if chartPoints.count >= 2 {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: rangeIsUp ? "arrow.up.right" : "arrow.down.right")
                    .font(.system(size: 12, weight: .bold))
                Text(String(format: "%@%.2f%%", rangeIsUp ? "+" : "", changePct))
                    .font(.system(size: 22, weight: .bold, design: .monospaced))
                Text(selectedRange.rawValue)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(Color.white.opacity(0.35))
                Spacer()
            }
            .foregroundColor(lineColor)
        }
    }

    @ViewBuilder
    private var chartCanvas: some View {
        ZStack {
            if chartPoints.count >= 2 {
                Chart {
                    ForEach(chartPoints) { pt in
                        LineMark(x: .value("T", pt.timestamp), y: .value("V", pt.close))
                            .foregroundStyle(lineColor)
                            .interpolationMethod(.catmullRom)
                            .lineStyle(StrokeStyle(lineWidth: 2.2, lineCap: .round))
                        AreaMark(x: .value("T", pt.timestamp), y: .value("V", pt.close))
                            .foregroundStyle(LinearGradient(
                                colors: [lineColor.opacity(0.25), Color.clear],
                                startPoint: .top, endPoint: .bottom))
                            .interpolationMethod(.catmullRom)
                    }
                    if let dp = draggedPoint {
                        RuleMark(x: .value("T", dp.timestamp))
                            .foregroundStyle(Color.white.opacity(0.25))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        PointMark(x: .value("T", dp.timestamp), y: .value("V", dp.close))
                            .foregroundStyle(lineColor)
                            .symbolSize(72)
                    }
                }
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .chartPlotStyle { $0.background(Color.clear) }
                .chartOverlay { proxy in
                    GeometryReader { geo in
                        Rectangle().fill(Color.clear).contentShape(Rectangle())
                            .gesture(DragGesture(minimumDistance: 0)
                                .onChanged { v in scrub(at: v.location, proxy: proxy, geo: geo) }
                                .onEnded { _ in scheduleRevert() })
                    }
                }
                .opacity(isChartLoading ? 0.35 : 1.0)
            } else if !isChartLoading {
                VStack(spacing: 8) {
                    Image(systemName: "chart.line.flattrend.xyaxis")
                        .font(.system(size: 28))
                        .foregroundColor(Color.white.opacity(0.1))
                    Text("AWAITING MARKET DATA")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.2))
                        .tracking(1.2)
                }
            }
            if isChartLoading {
                ProgressView().tint(EcilyDesign.Colors.wallStreetGreen)
            }
        }
    }

    private func scrub(at location: CGPoint, proxy: ChartProxy, geo: GeometryProxy) {
        let plot = geo[proxy.plotAreaFrame]
        let x = location.x - plot.origin.x
        guard x >= 0, x <= plot.size.width else { return }
        guard let date: Date = proxy.value(atX: x) else { return }
        let nearest = chartPoints.min(by: {
            abs($0.timestamp.timeIntervalSince(date)) < abs($1.timestamp.timeIntervalSince(date))
        })
        if let nearest = nearest, nearest.id != draggedPoint?.id {
            draggedPoint = nearest
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        }
    }

    private func scheduleRevert() {
        dragRevertTask?.cancel()
        dragRevertTask = Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation(.easeOut(duration: 0.2)) { draggedPoint = nil }
            }
        }
    }

    private func triggerLoad() { Task { await doLoad() } }

    private func doLoad() async {
        isChartLoading = true
        defer { isChartLoading = false }
        do {
            let pts = try await stockService.fetchChart(symbol: symbol, range: selectedRange)
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.35)) {
                    chartPoints = pts
                    draggedPoint = nil
                }
            }
        } catch {
            await MainActor.run { chartPoints = [] }
        }
    }

    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        switch selectedRange {
        case .day:              f.dateFormat = "h:mm a"
        case .week:             f.dateFormat = "EEE h:mm a"
        case .month, .threeMonth: f.dateFormat = "MMM d"
        case .year:             f.dateFormat = "MMM d, yyyy"
        case .fiveYear:         f.dateFormat = "MMM yyyy"
        }
        return f.string(from: date)
    }
}

// MARK: - Range Picker

struct RangePicker: View {
    @Binding var selectedRange: ChartRange
    var onChange: () -> Void

    var body: some View {
        HStack(spacing: 2) {
            ForEach(ChartRange.allCases) { range in
                let isSel = range == selectedRange
                Button {
                    guard range != selectedRange else { return }
                    withAnimation(.spring(response: 0.28)) { selectedRange = range }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onChange()
                } label: {
                    Text(range.rawValue)
                        .font(.system(size: 11, weight: isSel ? .black : .medium, design: .monospaced))
                        .foregroundColor(isSel ? Color(hex: "#050508") : Color.white.opacity(0.4))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(
                            isSel ? Capsule().fill(EcilyDesign.Colors.wallStreetGreen) : nil
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}
