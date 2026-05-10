//
//  StockService.swift
//  ecily

import Foundation
import SwiftUI
import Combine

struct StockQuote: Identifiable {
    let id: String    // symbol
    let symbol: String
    let name: String
    let price: Double
    let change: Double
    let changePercent: Double
    let previousClose: Double
    let fetchedAt: Date

    var isUp: Bool { change >= 0 }

    // Derived display helpers
    var priceString: String     { String(format: "$%.2f", price) }
    var changeString: String    { String(format: "%@$%.2f", change >= 0 ? "+" : "", change) }
    var changePercentString: String {
        String(format: "%@%.2f%%", changePercent >= 0 ? "+" : "", changePercent)
    }
}

struct TickerSearchResult: Identifiable, Hashable {
    let id: String
    let symbol: String
    let name: String
    let exchange: String
}

@MainActor
class StockService: ObservableObject {
    @Published var quotes: [String: StockQuote] = [:]
    @Published var isLoading = false
    @Published var lastError: String?

    static let popularSymbols = [
        "AAPL", "MSFT", "GOOGL", "NVDA", "TSLA", "AMZN", "META", "NFLX", "AMD", "PLTR",
        "COIN", "SPY", "QQQ", "JPM", "BAC", "GS", "V", "MA", "DIS", "SNAP",
        "UBER", "RBLX", "WMT", "TGT", "COST", "MCD", "SBUX", "NKE", "HD", "ORCL",
        "CRM", "ADBE", "INTC", "QCOM", "XOM", "CVX", "GLD", "VTI", "IWM", "BRK.B"
    ]

    static let categorySymbols: [String: [String]] = [
        "Trending":  ["AAPL", "NVDA", "TSLA", "META", "PLTR", "COIN", "AMD"],
        "Tech":      ["AAPL", "MSFT", "GOOGL", "NVDA", "AMD", "META", "NFLX", "ORCL", "CRM", "ADBE", "INTC", "QCOM"],
        "Finance":   ["JPM", "BAC", "GS", "MS", "V", "MA", "BRK.B", "WFC", "C", "AXP"],
        "ETFs":      ["SPY", "QQQ", "VTI", "IWM", "GLD", "TLT", "ARKK", "VOO", "DIA", "XLK"],
        "Energy":    ["XOM", "CVX", "COP", "SLB", "OXY", "PSX", "MPC"],
        "Consumer":  ["AMZN", "WMT", "TGT", "COST", "MCD", "SBUX", "NKE", "DIS", "HD"]
    ]

    private static let stockNames: [String: String] = [
        // popularSymbols (40)
        "AAPL":  "Apple",
        "MSFT":  "Microsoft",
        "GOOGL": "Alphabet",
        "NVDA":  "NVIDIA",
        "TSLA":  "Tesla",
        "AMZN":  "Amazon",
        "META":  "Meta Platforms",
        "NFLX":  "Netflix",
        "AMD":   "AMD",
        "PLTR":  "Palantir",
        "COIN":  "Coinbase",
        "SPY":   "S&P 500 ETF",
        "QQQ":   "Nasdaq 100 ETF",
        "JPM":   "JPMorgan Chase",
        "BAC":   "Bank of America",
        "GS":    "Goldman Sachs",
        "V":     "Visa",
        "MA":    "Mastercard",
        "DIS":   "Disney",
        "SNAP":  "Snap Inc.",
        "UBER":  "Uber",
        "RBLX":  "Roblox",
        "WMT":   "Walmart",
        "TGT":   "Target",
        "COST":  "Costco",
        "MCD":   "McDonald's",
        "SBUX":  "Starbucks",
        "NKE":   "Nike",
        "HD":    "Home Depot",
        "ORCL":  "Oracle",
        "CRM":   "Salesforce",
        "ADBE":  "Adobe",
        "INTC":  "Intel",
        "QCOM":  "Qualcomm",
        "XOM":   "ExxonMobil",
        "CVX":   "Chevron",
        "GLD":   "Gold ETF",
        "VTI":   "Total Market ETF",
        "IWM":   "Russell 2000 ETF",
        "BRK.B": "Berkshire Hathaway B",
        // extras (Finance)
        "MS":    "Morgan Stanley",
        "WFC":   "Wells Fargo",
        "C":     "Citigroup",
        "AXP":   "American Express",
        // extras (Energy)
        "COP":   "ConocoPhillips",
        "SLB":   "SLB Energy",
        "OXY":   "Occidental Petroleum",
        "PSX":   "Phillips 66",
        "MPC":   "Marathon Petroleum",
        // extras (ETFs)
        "ARKK":  "ARK Innovation ETF",
        "VOO":   "Vanguard S&P 500",
        "DIA":   "Dow Jones ETF",
        "TLT":   "20+ Year Treasury ETF",
        "XLK":   "Technology Select ETF"
    ]

    // 1-hour cache
    private var cacheExpiry: [String: Date] = [:]
    private let cacheDuration: TimeInterval = 3600

    func fetchQuote(symbol: String) async throws -> StockQuote {
        let upper = symbol.uppercased()

        // Return cached if fresh
        if let cached = quotes[upper], let expiry = cacheExpiry[upper], expiry > Date() {
            return cached
        }

        let urlString = "https://query1.finance.yahoo.com/v8/finance/chart/\(upper)?interval=1d&range=1d"
        guard let url = URL(string: urlString) else { throw StockError.invalidURL }

        var request = URLRequest(url: url, timeoutInterval: 10)
        request.setValue(
            "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15",
            forHTTPHeaderField: "User-Agent"
        )

        let (data, _) = try await URLSession.shared.data(for: request)

        // Nested Decodable structs matching Yahoo Finance v8 chart response
        struct YMeta: Decodable {
            let regularMarketPrice: Double?
            let chartPreviousClose: Double?
            let regularMarketChange: Double?
            let regularMarketChangePercent: Double?
        }
        struct YResult: Decodable {
            let meta: YMeta
        }
        struct YChart: Decodable {
            let result: [YResult]?
        }
        struct YResponse: Decodable {
            let chart: YChart
        }

        let decoded = try JSONDecoder().decode(YResponse.self, from: data)

        guard let result = decoded.chart.result?.first else {
            throw StockError.parseError
        }

        let meta = result.meta

        guard let price = meta.regularMarketPrice,
              let prevClose = meta.chartPreviousClose else {
            throw StockError.parseError
        }

        // Prefer the fields Yahoo provides directly; fall back to calculation
        let change = meta.regularMarketChange ?? (price - prevClose)
        let changePct = meta.regularMarketChangePercent ?? (prevClose != 0 ? (change / prevClose) * 100 : 0)

        let quote = StockQuote(
            id: upper,
            symbol: upper,
            name: Self.stockNames[upper] ?? upper,
            price: price,
            change: change,
            changePercent: changePct,
            previousClose: prevClose,
            fetchedAt: Date()
        )

        quotes[upper] = quote
        cacheExpiry[upper] = Date().addingTimeInterval(cacheDuration)
        return quote
    }

    // Fetch multiple symbols concurrently — no rate-limit delays needed with Yahoo Finance
    func fetchMultiple(symbols: [String]) async {
        isLoading = true
        lastError = nil
        defer { isLoading = false }

        await withTaskGroup(of: Void.self) { group in
            for symbol in symbols {
                group.addTask {
                    do {
                        _ = try await self.fetchQuote(symbol: symbol)
                    } catch {
                        await MainActor.run { self.lastError = "Could not load \(symbol)" }
                    }
                }
            }
        }
    }

    // MARK: - Ticker Search (Yahoo Finance)
    func searchTickers(query: String) async -> [TickerSearchResult] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        guard let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://query1.finance.yahoo.com/v1/finance/search?q=\(encoded)&quotesCount=10&newsCount=0")
        else { return [] }

        var request = URLRequest(url: url, timeoutInterval: 10)
        request.setValue(
            "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15",
            forHTTPHeaderField: "User-Agent"
        )

        struct YQuote: Decodable {
            let symbol: String?
            let shortname: String?
            let longname: String?
            let exchDisp: String?
            let quoteType: String?
        }
        struct YSearch: Decodable { let quotes: [YQuote]? }

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let decoded = try JSONDecoder().decode(YSearch.self, from: data)
            let quotes = decoded.quotes ?? []
            return quotes.compactMap { q in
                guard let sym = q.symbol, !sym.isEmpty else { return nil }
                let name = q.shortname ?? q.longname ?? sym
                let exch = q.exchDisp ?? (q.quoteType ?? "")
                return TickerSearchResult(id: sym, symbol: sym, name: name, exchange: exch)
            }
        } catch {
            return []
        }
    }

    // Fetch all popular symbols concurrently — no chunking or delays required
    func fetchPopular() async {
        isLoading = true
        lastError = nil

        await withTaskGroup(of: Void.self) { group in
            for symbol in Self.popularSymbols {
                group.addTask {
                    _ = try? await self.fetchQuote(symbol: symbol)
                }
            }
        }

        isLoading = false
    }
}

// MARK: - Chart Data

enum ChartRange: String, CaseIterable, Identifiable {
    case day        = "1D"
    case week       = "1W"
    case month      = "1M"
    case threeMonth = "3M"
    case year       = "1Y"
    case fiveYear   = "5Y"

    var id: String { rawValue }

    var yahooRange: String {
        switch self {
        case .day:        return "1d"
        case .week:       return "5d"
        case .month:      return "1mo"
        case .threeMonth: return "3mo"
        case .year:       return "1y"
        case .fiveYear:   return "5y"
        }
    }

    var yahooInterval: String {
        switch self {
        case .day:        return "5m"
        case .week:       return "30m"
        case .month:      return "1d"
        case .threeMonth: return "1d"
        case .year:       return "1wk"
        case .fiveYear:   return "1wk"
        }
    }
}

struct ChartPoint: Identifiable {
    let id = UUID()
    let timestamp: Date
    let close: Double
}

// In-memory chart cache, keyed by "SYMBOL|range"
private actor ChartCache {
    static let shared = ChartCache()
    private var store: [String: (points: [ChartPoint], expiry: Date)] = [:]
    private let ttl: TimeInterval = 300 // 5 minutes

    func get(_ key: String) -> [ChartPoint]? {
        if let entry = store[key], entry.expiry > Date() {
            return entry.points
        }
        return nil
    }

    func set(_ key: String, points: [ChartPoint]) {
        store[key] = (points, Date().addingTimeInterval(ttl))
    }
}

extension StockService {
    func fetchChart(symbol: String, range: ChartRange) async throws -> [ChartPoint] {
        let upper = symbol.uppercased()
        let cacheKey = "\(upper)|\(range.rawValue)"

        if let cached = await ChartCache.shared.get(cacheKey) {
            return cached
        }

        let urlString = "https://query1.finance.yahoo.com/v8/finance/chart/\(upper)?interval=\(range.yahooInterval)&range=\(range.yahooRange)"
        guard let url = URL(string: urlString) else { throw StockError.invalidURL }

        var request = URLRequest(url: url, timeoutInterval: 15)
        request.setValue(
            "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15",
            forHTTPHeaderField: "User-Agent"
        )

        let (data, _) = try await URLSession.shared.data(for: request)

        struct YQuoteArr: Decodable { let close: [Double?]? }
        struct YIndicators: Decodable { let quote: [YQuoteArr]? }
        struct YResult: Decodable {
            let timestamp: [Int]?
            let indicators: YIndicators
        }
        struct YChart: Decodable { let result: [YResult]? }
        struct YResponse: Decodable { let chart: YChart }

        let decoded = try JSONDecoder().decode(YResponse.self, from: data)

        guard let result = decoded.chart.result?.first,
              let timestamps = result.timestamp,
              let closes = result.indicators.quote?.first?.close else {
            throw StockError.parseError
        }

        var points: [ChartPoint] = []
        let count = min(timestamps.count, closes.count)
        for i in 0..<count {
            guard let close = closes[i] else { continue }
            let date = Date(timeIntervalSince1970: TimeInterval(timestamps[i]))
            points.append(ChartPoint(timestamp: date, close: close))
        }

        await ChartCache.shared.set(cacheKey, points: points)
        return points
    }

    /// Aggregate chart for a portfolio: weighted sum of each holding's close per index.
    /// Falls back to SPY if holdings is empty.
    func fetchPortfolioChart(holdings: [Portfolio.Holding], range: ChartRange) async throws -> [ChartPoint] {
        guard !holdings.isEmpty else {
            return try await fetchChart(symbol: "SPY", range: range)
        }

        // Fetch all holdings concurrently
        var seriesBySymbol: [String: [ChartPoint]] = [:]
        try await withThrowingTaskGroup(of: (String, [ChartPoint]).self) { group in
            for h in holdings {
                let sym = h.symbol
                group.addTask {
                    let pts = try await self.fetchChart(symbol: sym, range: range)
                    return (sym, pts)
                }
            }
            for try await (sym, pts) in group {
                seriesBySymbol[sym] = pts
            }
        }

        // Find shortest non-empty series length to align indices
        let lengths = seriesBySymbol.values.map { $0.count }.filter { $0 > 0 }
        guard let minLen = lengths.min(), minLen > 0 else {
            return try await fetchChart(symbol: "SPY", range: range)
        }

        // Use timestamps of first series as the X-axis
        let referenceSymbol = holdings.first(where: { (seriesBySymbol[$0.symbol]?.count ?? 0) >= minLen })?.symbol
            ?? holdings.first!.symbol
        guard let reference = seriesBySymbol[referenceSymbol], reference.count >= minLen else {
            return try await fetchChart(symbol: "SPY", range: range)
        }

        var blended: [ChartPoint] = []
        blended.reserveCapacity(minLen)
        for i in 0..<minLen {
            var total: Double = 0
            for h in holdings {
                guard let series = seriesBySymbol[h.symbol], i < series.count else { continue }
                total += series[i].close * h.shares
            }
            blended.append(ChartPoint(timestamp: reference[i].timestamp, close: total))
        }
        return blended
    }
}

// MARK: - Paper Trading

extension StockService {

    /// Buy shares of a stock for the given portfolio. Returns updated portfolio or throws.
    func buy(symbol: String, shares: Double, portfolio: inout Portfolio) async throws {
        let quote = try await fetchQuote(symbol: symbol)
        let cost = quote.price * shares

        guard portfolio.balance >= cost else { throw TradeError.insufficientFunds }

        portfolio.balance -= cost

        if let idx = portfolio.holdings.firstIndex(where: { $0.symbol == symbol }) {
            let existing = portfolio.holdings[idx]
            let totalShares = existing.shares + shares
            let newAvg = ((existing.avgBuyPrice * existing.shares) + (quote.price * shares)) / totalShares
            portfolio.holdings[idx].shares = totalShares
            portfolio.holdings[idx].avgBuyPrice = newAvg
            portfolio.holdings[idx].currentPrice = quote.price
        } else {
            portfolio.holdings.append(Portfolio.Holding(
                symbol: symbol,
                shares: shares,
                avgBuyPrice: quote.price,
                currentPrice: quote.price
            ))
        }
    }

    /// Sell shares of a stock from the given portfolio.
    func sell(symbol: String, shares: Double, portfolio: inout Portfolio) async throws {
        let quote = try await fetchQuote(symbol: symbol)

        guard let idx = portfolio.holdings.firstIndex(where: { $0.symbol == symbol }) else {
            throw TradeError.notOwned
        }
        guard portfolio.holdings[idx].shares >= shares else {
            throw TradeError.insufficientShares
        }

        let proceeds = quote.price * shares
        portfolio.balance += proceeds
        portfolio.holdings[idx].shares -= shares
        portfolio.holdings[idx].currentPrice = quote.price

        if portfolio.holdings[idx].shares < 0.0001 {
            portfolio.holdings.remove(at: idx)
        }
    }

    /// Refresh current prices for all holdings in a portfolio.
    func refreshHoldings(in portfolio: inout Portfolio) async {
        let symbols = portfolio.holdings.map { $0.symbol }
        for symbol in symbols {
            if let quote = try? await fetchQuote(symbol: symbol),
               let idx = portfolio.holdings.firstIndex(where: { $0.symbol == symbol }) {
                portfolio.holdings[idx].currentPrice = quote.price
            }
        }
    }
}

// MARK: - Errors

enum StockError: LocalizedError {
    case invalidURL
    case parseError
    case rateLimited

    var errorDescription: String? {
        switch self {
        case .invalidURL:   return "Invalid stock symbol"
        case .parseError:   return "Couldn't load quote — market may be closed"
        case .rateLimited:  return "Too many requests — try again in a bit"
        }
    }
}

enum TradeError: LocalizedError {
    case insufficientFunds
    case insufficientShares
    case notOwned

    var errorDescription: String? {
        switch self {
        case .insufficientFunds:   return "Not enough cash in your portfolio"
        case .insufficientShares:  return "You don't have that many shares"
        case .notOwned:            return "You don't own this stock"
        }
    }
}
