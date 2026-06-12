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

struct NewsArticle: Identifiable {
    let id: String
    let title: String
    let publisher: String
    let link: String
    let publishedAt: Date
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

    // MARK: - Networking helpers (run off the main actor)

    /// Builds a Yahoo Finance request with the shared mobile User-Agent.
    nonisolated private static func yahooRequest(_ url: URL, timeout: TimeInterval = 10) -> URLRequest {
        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.setValue(
            "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15",
            forHTTPHeaderField: "User-Agent"
        )
        return request
    }

    /// Fetches data and validates the HTTP status code. Retries 429s with
    /// capped exponential backoff (1s → 2s, 3 attempts) before giving up with
    /// `.rateLimited`; any other non-2xx surfaces as `.serverError` instead of
    /// falling through to a misleading parse error.
    nonisolated private static func validatedData(for request: URLRequest) async throws -> Data {
        var backoff: UInt64 = 1_000_000_000 // 1s, doubling, capped at 4s
        for attempt in 0..<3 {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else { return data }
            switch http.statusCode {
            case 200..<300:
                return data
            case 429:
                guard attempt < 2 else { throw StockError.rateLimited }
                try await Task.sleep(nanoseconds: min(backoff, 4_000_000_000))
                backoff *= 2
            default:
                throw StockError.serverError(http.statusCode)
            }
        }
        throw StockError.rateLimited
    }

    func fetchQuote(symbol: String) async throws -> StockQuote {
        let upper = symbol.uppercased()

        // Return cached if fresh
        if let cached = quotes[upper], let expiry = cacheExpiry[upper], expiry > Date() {
            return cached
        }

        let quote = try await Self.loadQuote(symbol: upper)

        quotes[upper] = quote
        cacheExpiry[upper] = Date().addingTimeInterval(cacheDuration)
        return quote
    }

    /// Builds a fully-formed quote for a symbol. `nonisolated` so the network
    /// round-trip and JSON decode of the (large) v8 chart payload run off the
    /// main actor — `StockService` itself is `@MainActor`.
    /// Internal (not private) so SocialService can fetch an authoritative,
    /// uncached price for competitive challenge trades — never trusting a
    /// client-supplied number for fills a peer's leaderboard depends on.
    nonisolated static func loadQuote(symbol: String) async throws -> StockQuote {
        let upper = symbol.uppercased()
        let urlString = "https://query1.finance.yahoo.com/v8/finance/chart/\(upper)?interval=1d&range=1d"
        guard let url = URL(string: urlString) else { throw StockError.invalidURL }

        let data = try await validatedData(for: yahooRequest(url))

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

        return StockQuote(
            id: upper,
            symbol: upper,
            name: stockNames[upper] ?? upper,
            price: price,
            change: change,
            changePercent: changePct,
            previousClose: prevClose,
            fetchedAt: Date()
        )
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

        do {
            return try await Self.loadTickerSearch(url: url)
        } catch {
            return []
        }
    }

    /// Decodes search results off the main actor.
    nonisolated private static func loadTickerSearch(url: URL) async throws -> [TickerSearchResult] {
        struct YQuote: Decodable {
            let symbol: String?
            let shortname: String?
            let longname: String?
            let exchDisp: String?
            let quoteType: String?
        }
        struct YSearch: Decodable { let quotes: [YQuote]? }

        let data = try await validatedData(for: yahooRequest(url))
        let decoded = try JSONDecoder().decode(YSearch.self, from: data)
        let quotes = decoded.quotes ?? []
        return quotes.compactMap { q in
            guard let sym = q.symbol, !sym.isEmpty else { return nil }
            let name = q.shortname ?? q.longname ?? sym
            let exch = q.exchDisp ?? (q.quoteType ?? "")
            return TickerSearchResult(id: sym, symbol: sym, name: name, exchange: exch)
        }
    }

    // MARK: - News (Yahoo Finance)

    func fetchNews(query: String, count: Int = 6) async -> [NewsArticle] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://query1.finance.yahoo.com/v1/finance/search?q=\(encoded)&quotesCount=0&newsCount=\(count)&enableFuzzyQuery=false")
        else { return [] }

        do {
            return try await Self.loadNews(url: url)
        } catch { return [] }
    }

    /// Decodes news payloads off the main actor.
    nonisolated private static func loadNews(url: URL) async throws -> [NewsArticle] {
        struct YNews: Decodable {
            let uuid: String?
            let title: String?
            let publisher: String?
            let link: String?
            let providerPublishTime: Int?
        }
        struct YSearchResponse: Decodable { let news: [YNews]? }

        let data = try await validatedData(for: yahooRequest(url))
        let decoded = try JSONDecoder().decode(YSearchResponse.self, from: data)
        return (decoded.news ?? []).compactMap { n in
            guard let title = n.title, !title.isEmpty, let link = n.link else { return nil }
            let ts = n.providerPublishTime.map { TimeInterval($0) } ?? 0
            let date = ts > 946_684_800 ? Date(timeIntervalSince1970: ts) : Date()
            return NewsArticle(
                id: n.uuid ?? UUID().uuidString,
                title: title,
                publisher: n.publisher ?? "News",
                link: link,
                publishedAt: date
            )
        }
    }

    // Fetch all popular symbols in polite chunks of 8. Each wave collects its
    // results in the task group and assigns the @Published dictionary ONCE —
    // one objectWillChange per wave instead of ~40 separate bursts.
    func fetchPopular() async {
        isLoading = true
        lastError = nil
        var successCount = 0
        var firstFailure: Error?

        for chunk in Self.popularSymbols.chunked(into: 8) {
            // Skip symbols whose cached quote is still fresh.
            let now = Date()
            let stale = chunk.filter { quotes[$0] == nil || (cacheExpiry[$0] ?? .distantPast) <= now }
            successCount += chunk.count - stale.count
            guard !stale.isEmpty else { continue }

            let wave: (quotes: [StockQuote], failure: Error?) = await withTaskGroup(
                of: Result<StockQuote, Error>.self
            ) { group in
                for symbol in stale {
                    group.addTask {
                        do    { return .success(try await Self.loadQuote(symbol: symbol)) }
                        catch { return .failure(error) }
                    }
                }
                var collected: [StockQuote] = []
                var failure: Error?
                for await outcome in group {
                    switch outcome {
                    case .success(let quote): collected.append(quote)
                    case .failure(let error): failure = error
                    }
                }
                return (collected, failure)
            }

            if firstFailure == nil { firstFailure = wave.failure }
            guard !wave.quotes.isEmpty else { continue }
            successCount += wave.quotes.count

            // Single dictionary assignment per wave.
            var updated = quotes
            let expiry = Date().addingTimeInterval(cacheDuration)
            for quote in wave.quotes {
                updated[quote.symbol] = quote
                cacheExpiry[quote.symbol] = expiry
            }
            quotes = updated
        }

        if successCount == 0 {
            lastError = (firstFailure as? StockError)?.errorDescription
                ?? "Couldn't load quotes. Check your connection and pull to refresh."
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

    var seconds: TimeInterval {
        switch self {
        case .day:        return 86_400
        case .week:       return 7 * 86_400
        case .month:      return 30 * 86_400
        case .threeMonth: return 90 * 86_400
        case .year:       return 365 * 86_400
        case .fiveYear:   return 5 * 365 * 86_400
        }
    }
}

nonisolated struct ChartPoint: Identifiable {
    let id = UUID()
    let timestamp: Date
    let close: Double
    var open: Double? = nil
    var high: Double? = nil
    var low: Double? = nil

    /// True when this point carries full candlestick data.
    var hasOHLC: Bool { open != nil && high != nil && low != nil }
}

nonisolated extension Array {
    /// Bounds-checked access — returns nil instead of crashing.
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }

    /// Splits the array into consecutive slices of at most `size` elements.
    func chunked(into size: Int) -> [[Element]] {
        guard size > 0 else { return [self] }
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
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

        let points = try await Self.loadChartPoints(url: url)

        await ChartCache.shared.set(cacheKey, points: points)
        return points
    }

    /// Fetches and decodes a v8 chart payload off the main actor — these
    /// responses are large and `StockService` is `@MainActor`.
    nonisolated private static func loadChartPoints(url: URL) async throws -> [ChartPoint] {
        let data = try await validatedData(for: yahooRequest(url, timeout: 15))

        struct YQuoteArr: Decodable {
            let close: [Double?]?
            let open:  [Double?]?
            let high:  [Double?]?
            let low:   [Double?]?
        }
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
              let q = result.indicators.quote?.first,
              let closes = q.close else {
            throw StockError.parseError
        }

        var points: [ChartPoint] = []
        let count = min(timestamps.count, closes.count)
        for i in 0..<count {
            guard let close = closes[i] else { continue }
            let date = Date(timeIntervalSince1970: TimeInterval(timestamps[i]))
            // Real OHLC from Yahoo — present for candlestick rendering.
            points.append(ChartPoint(
                timestamp: date,
                close: close,
                open: q.open?[safe: i] ?? nil,
                high: q.high?[safe: i] ?? nil,
                low:  q.low?[safe: i] ?? nil
            ))
        }

        return points
    }

    /// Aggregate chart for a portfolio: weighted sum of each holding's close per index.
    /// Falls back to SPY if holdings is empty.
    func fetchPortfolioChart(holdings: [Portfolio.Holding], cashBalance: Double = 0, range: ChartRange, snapshots: [PortfolioSnapshot] = []) async throws -> [ChartPoint] {
        let now = Date()

        // ── Use real snapshot history when available ──────────────────────────
        let filtered: [PortfolioSnapshot] = {
            guard !snapshots.isEmpty else { return [] }
            let cutoff = now.addingTimeInterval(-range.seconds)
            var pts = snapshots.filter { $0.timestamp >= cutoff }
            if let first = snapshots.first, (pts.first?.timestamp ?? now) > first.timestamp {
                pts.insert(first, at: 0)
            }
            return pts
        }()

        if filtered.count >= 2 {
            // Append a live point so the chart always ends at current value
            let liveValue = cashBalance + holdings.reduce(0) { $0 + $1.currentValue }
            var points = filtered.map { ChartPoint(timestamp: $0.timestamp, close: $0.totalValue) }
            points.append(ChartPoint(timestamp: now, close: liveValue))
            return points
        }

        // ── No snapshot history yet — show flat line at current value ─────────
        let currentValue = cashBalance + holdings.reduce(0) { $0 + $1.currentValue }
        let start = now.addingTimeInterval(-range.seconds)
        return [
            ChartPoint(timestamp: start, close: currentValue),
            ChartPoint(timestamp: now,   close: currentValue)
        ]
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
        portfolio.recordSnapshot()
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
        portfolio.recordSnapshot()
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
    case serverError(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:   return "Invalid stock symbol"
        case .parseError:   return "Couldn't load quote — market may be closed"
        case .rateLimited:  return "Too many requests — try again in a bit"
        case .serverError(let code):
            return "Market data isn't available right now (error \(code)) — try again."
        }
    }
}

enum TradeError: LocalizedError {
    case insufficientFunds
    case insufficientShares
    case notOwned
    case notSignedIn

    var errorDescription: String? {
        switch self {
        case .insufficientFunds:  return "Not enough cash in your portfolio"
        case .insufficientShares: return "You don't have that many shares"
        case .notOwned:           return "You don't own this stock"
        case .notSignedIn:        return "You must be signed in to trade"
        }
    }

    /// Turns ANY trade failure into something a teen can read. Backend errors
    /// (Firestore, network) must never reach the screen as raw Google text.
    static func friendlyMessage(_ error: Error) -> String {
        if let te = error as? TradeError { return te.errorDescription ?? "Couldn't place your trade." }
        let ns = error as NSError
        if ns.domain == NSURLErrorDomain {
            return "No internet connection — check your network and try again."
        }
        return "Couldn't place your trade right now. Please try again in a moment."
    }
}
