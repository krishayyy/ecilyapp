// ChallengeTradingSheet.swift
// ecily — Shared buy/sell UI for challenges and leagues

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
    @State private var side: TradeSide = .buy
    @State private var shares: Double  = 1
    @State private var isExecuting     = false
    @State private var tradeError: String? = nil
    @State private var tradeDone       = false
    @FocusState private var searchFocused: Bool

    private var isDark: Bool { colorScheme == .dark }
    private var portfolio: ChallengePortfolio { context.portfolio }

    enum TradeSide { case buy, sell }

    private var tradeTotal: Double { (quote?.price ?? 0) * shares }
    private var canTrade: Bool {
        guard let q = quote else { return false }
        if side == .buy  { return portfolio.cash >= q.price * shares && shares > 0 }
        if side == .sell {
            return (portfolio.holdings.first { $0.symbol == q.symbol }?.shares ?? 0) >= shares
        }
        return false
    }

    private var ownedShares: Double {
        guard let sym = selectedSymbol else { return 0 }
        return portfolio.holdings.first { $0.symbol == sym }?.shares ?? 0
    }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase).ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        searchBar
                            .padding(.horizontal, 20)
                            .padding(.top, 8)

                        if searchText.isEmpty && selectedSymbol == nil {
                            popularGrid
                                .padding(.horizontal, 20)
                        }

                        if let sym = selectedSymbol {
                            quoteCard(symbol: sym)
                                .padding(.horizontal, 20)
                            tradePanel
                                .padding(.horizontal, 20)
                        }

                        Spacer(minLength: 40)
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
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
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
            TextField("Search stocks…", text: $searchText)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                .autocapitalization(.allCharacters)
                .disableAutocorrection(true)
                .focused($searchFocused)
            if isSearching { ProgressView().scaleEffect(0.8) }
            if !searchText.isEmpty {
                Button { searchText = ""; searchResults = []; selectedSymbol = nil; quote = nil } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(isDark ? Color.white.opacity(0.30) : Color(hex: "#1A1A1A").opacity(0.30))
                }
            }
        }
        .padding(13)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(isDark ? Color(hex: "#141414") : Color.white)
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isDark ? Color.white.opacity(0.09) : Color(hex: "#E0DEDB"), lineWidth: 1))
        )
        .overlay(alignment: .bottom) {
            if !searchResults.isEmpty {
                searchDropdown.offset(y: 52)
            }
        }
        .zIndex(10)
    }

    private var searchDropdown: some View {
        VStack(spacing: 0) {
            ForEach(searchResults.prefix(5)) { result in
                Button {
                    searchFocused = false
                    searchText = result.symbol
                    searchResults = []
                    selectSymbol(result.symbol)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(result.symbol)
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                            Text(result.name)
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundStyle(isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40))
                                .lineLimit(1)
                        }
                        Spacer()
                        Text(result.exchange)
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundStyle(isDark ? Color.white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25))
                    }
                    .padding(.horizontal, 14).padding(.vertical, 10)
                }
                if result.id != searchResults.prefix(5).last?.id {
                    Divider().padding(.leading, 14)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(isDark ? Color(hex: "#1C1C1C") : Color.white)
                .shadow(color: Color.black.opacity(isDark ? 0.4 : 0.12), radius: 12, y: 4)
        )
        .padding(.horizontal, 0)
    }

    // MARK: - Popular Grid

    private var popularGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("POPULAR")
                .font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundStyle(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                .tracking(2)

            let cols = Array(repeating: GridItem(.flexible(), spacing: 10), count: 4)
            LazyVGrid(columns: cols, spacing: 10) {
                ForEach(StockService.popularSymbols.prefix(16), id: \.self) { sym in
                    let q = stockService.quotes[sym]
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        selectSymbol(sym)
                    } label: {
                        VStack(spacing: 4) {
                            Text(sym)
                                .font(.system(size: 11, weight: .black, design: .rounded))
                                .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                            if let q {
                                Text(q.changePercentString)
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundStyle(q.isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                            } else {
                                Text("—")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundStyle(isDark ? Color.white.opacity(0.20) : Color(hex: "#1A1A1A").opacity(0.20))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(isDark ? Color(hex: "#141414") : Color.white)
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(isDark ? Color.white.opacity(0.07) : Color(hex: "#E0DEDB"), lineWidth: 1))
                        )
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
        }
    }

    // MARK: - Quote Card

    private func quoteCard(symbol: String) -> some View {
        VStack(spacing: 14) {
            if isFetchingQuote {
                HStack { Spacer(); ProgressView(); Spacer() }.padding(.vertical, 20)
            } else if let q = quote {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(q.symbol)
                            .font(.system(size: 20, weight: .black, design: .rounded))
                            .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                        Text(q.name)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40))
                            .lineLimit(1)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(q.priceString)
                            .font(.system(size: 22, weight: .black, design: .monospaced))
                            .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                        Text("\(q.changeString)  \(q.changePercentString)")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(q.isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                    }
                }

                // Context info
                HStack(spacing: 16) {
                    infoChip("Cash: \(EcilyFormat.currency(portfolio.cash))", color: EcilyDesign.Colors.wallStreetGreen)
                    if ownedShares > 0 {
                        infoChip("Owned: \(String(format: "%.4g", ownedShares)) shs", color: EcilyDesign.Colors.xpBlue)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(isDark ? Color(hex: "#111111") : Color.white)
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isDark ? Color.white.opacity(0.08) : Color(hex: "#E0DEDB"), lineWidth: 1))
        )
    }

    // MARK: - Trade Panel

    private var tradePanel: some View {
        VStack(spacing: 16) {
            // Buy / Sell toggle
            HStack(spacing: 0) {
                ForEach([TradeSide.buy, .sell], id: \.self) { s in
                    let isActive = side == s
                    Button { withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) { side = s; tradeError = nil }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        Text(s == .buy ? "BUY" : "SELL")
                            .font(.system(size: 13, weight: .black, design: .rounded))
                            .foregroundStyle(isActive ? (s == .buy ? Color(hex: "#050508") : .white) : (isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40)))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(isActive
                                        ? (s == .buy ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                                        : Color.clear
                                    )
                            )
                    }
                }
            }
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isDark ? Color(hex: "#1A1A1A") : Color(hex: "#F0F0EE"))
            )

            // Shares input
            VStack(spacing: 8) {
                Text("SHARES")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                    .tracking(1.5)
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 16) {
                    Button {
                        if shares > 0.5 { shares = max(0.1, shares - (shares >= 1 ? 1 : 0.1)) }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        Image(systemName: "minus")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(isDark ? Color.white.opacity(0.08) : Color(hex: "#E8E8E8")))
                    }

                    VStack(spacing: 2) {
                        Text(String(format: shares.truncatingRemainder(dividingBy: 1) == 0 ? "%.0f" : "%.2f", shares))
                            .font(.system(size: 26, weight: .black, design: .monospaced))
                            .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                        Text("shares")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundStyle(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                    }
                    .frame(maxWidth: .infinity)

                    Button {
                        shares += shares >= 1 ? 1 : 0.1
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(isDark ? Color.white.opacity(0.08) : Color(hex: "#E8E8E8")))
                    }
                }
            }

            // Total
            if let q = quote {
                HStack {
                    Text("TOTAL")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                        .tracking(1.5)
                    Spacer()
                    Text(EcilyFormat.currency(q.price * shares))
                        .font(.system(size: 16, weight: .black, design: .monospaced))
                        .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                }
            }

            // Error
            if let err = tradeError {
                Text(err)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(EcilyDesign.Colors.error)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

            // Execute button
            Button {
                executeTradeAction()
            } label: {
                ZStack {
                    if isExecuting {
                        ProgressView().tint(side == .buy ? Color(hex: "#050508") : .white)
                    } else if tradeDone {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark")
                            Text("DONE")
                        }.font(.system(size: 14, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                    } else {
                        Text(side == .buy ? "EXECUTE BUY" : "EXECUTE SELL")
                            .font(.system(size: 14, weight: .black, design: .rounded))
                            .foregroundStyle(side == .buy ? Color(hex: "#050508") : .white)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(tradeDone
                            ? EcilyDesign.Colors.wallStreetGreen
                            : (side == .buy ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                        )
                        .opacity(canTrade ? 1 : 0.45)
                )
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(!canTrade || isExecuting || tradeDone)
            .animation(.easeInOut(duration: 0.18), value: canTrade)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(isDark ? Color(hex: "#111111") : Color.white)
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isDark ? Color.white.opacity(0.08) : Color(hex: "#E0DEDB"), lineWidth: 1))
        )
    }

    // MARK: - Helpers

    private func infoChip(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundStyle(color)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(Capsule().fill(color.opacity(0.12)))
    }

    private func selectSymbol(_ symbol: String) {
        selectedSymbol = symbol
        isFetchingQuote = true
        tradeError = nil
        tradeDone = false
        Task {
            let q = try? await stockService.fetchQuote(symbol: symbol)
            quote = q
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

    private func executeTradeAction() {
        guard let q = quote, canTrade else { return }
        isExecuting = true
        tradeError  = nil
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        Task {
            do {
                switch context {
                case .challenge(let c, let isCreator):
                    guard let cid = c.id else { return }
                    if side == .buy {
                        try await socialService.challengeBuy(
                            challengeID: cid, uid: uid, isCreator: isCreator,
                            symbol: q.symbol, shares: shares, price: q.price
                        )
                    } else {
                        try await socialService.challengeSell(
                            challengeID: cid, uid: uid, isCreator: isCreator,
                            symbol: q.symbol, shares: shares, price: q.price
                        )
                    }
                case .league(let lid, _):
                    if side == .buy {
                        try await socialService.leagueBuy(
                            leagueID: lid, uid: uid,
                            symbol: q.symbol, shares: shares, price: q.price
                        )
                    } else {
                        try await socialService.leagueSell(
                            leagueID: lid, uid: uid,
                            symbol: q.symbol, shares: shares, price: q.price
                        )
                    }
                }
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                tradeDone = true
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                dismiss()
            } catch {
                tradeError = error.localizedDescription
            }
            isExecuting = false
        }
    }
}
