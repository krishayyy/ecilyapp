//
//  ImagicaChatView.swift
//  ecily
//
//  Cily, reimagined as a voice-first agentic assistant (Imagica-style):
//  grey question, your words in ink, honest agentic status ("Reading Yahoo
//  Finance" — true, that's where prices come from), a rich answer, and real
//  live stock cards (real price + change, not images) with a Buy hook.
//
//  Voice is an option: tap the orb to speak (real on-device SpeechRecognizer)
//  or the keyboard to type. Light = iridescent, dark = black-&-gold.
//

import SwiftUI

struct ImagicaChatView: View {
    /// Injected by MainTabView when the user taps "Ask Cily about [STOCK]".
    var pendingMessage: Binding<String?> = .constant(nil)

    @EnvironmentObject private var groq: GroqService
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @StateObject private var speech = SpeechRecognizer()
    @State private var inputText = ""
    @State private var voiceMode = true
    @State private var status: String? = nil          // honest agentic status line
    @State private var tickersByMessage: [UUID: [String]] = [:]
    @State private var sourcesByMessage: [UUID: [NewsArticle]] = [:]   // real Yahoo citations
    @State private var chartsBySymbol: [String: [Double]] = [:]        // real sparkline data
    @State private var conceptByMessage: [UUID: ConceptKind] = [:]     // detected concept → diagram
    @State private var tradeQuote: StockQuote? = nil                   // Buy → real trade sheet
    @State private var lastQuery = ""
    @FocusState private var typing: Bool

    private var palette: MeetYouPalette { MeetYouPalette(scheme: colorScheme) }
    private var isDark: Bool { colorScheme == .dark }

    private var suggestions: [String] {
        ["I want recession-proof stocks",
         "How do I start investing with $100?",
         "Explain compound interest with my money",
         "Is now a good time to buy?"]
    }

    var body: some View {
        ZStack {
            palette.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                conversation
                inputBar
            }
        }
        .onChange(of: groq.messages.count) { _, _ in handleNewMessage() }
        .onChange(of: speech.transcript) { _, t in if speech.isListening { inputText = t } }
        .onAppear {
            if let msg = pendingMessage.wrappedValue, !msg.isEmpty {
                pendingMessage.wrappedValue = nil
                send(msg)
                return
            }
            let args = ProcessInfo.processInfo.arguments
            guard groq.messages.isEmpty else { return }
            if args.contains("-cily-concept") { seedConcept() }
            else if args.contains("-cily-demo") { seedDemo() }
            else if args.contains("-cily-debt") {
                seedText("How do I pay off debt — avalanche or snowball?",
                         "The fastest math is the **avalanche**: attack the highest interest rate first. The **snowball** (smallest balance first) is slower but the quick wins keep you going. Pick the one you'll actually stick with.")
            }
            else if args.contains("-cily-divers") {
                seedText("Why should I diversify my investments?",
                         "**Diversifying** means spreading your money across many investments, so no single loser sinks you. One index fund can hold hundreds of companies at once.")
            }
            else if args.contains("-cily-ef") {
                seedText("How big should my emergency fund be?",
                         "An **emergency fund** is cash for surprises — aim for **3 to 6 months** of expenses. Start with one month and build from there.")
            }
        }
        .onChange(of: pendingMessage.wrappedValue) { _, msg in
            if let msg, !msg.isEmpty { pendingMessage.wrappedValue = nil; send(msg) }
        }
        .sheet(item: $tradeQuote) { q in
            StockDetailSheet(quote: q)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
        .preferredColorScheme(colorScheme)
    }

    // MARK: Header

    private var header: some View {
        HStack {
            Text("Cily")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(palette.ink)
            Spacer()
            if !groq.messages.isEmpty {
                Button {
                    Haptics.soft(); groq.messages.removeAll(); tickersByMessage.removeAll()
                } label: {
                    Image(systemName: "square.and.pencil")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(palette.soft)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 14)
        .padding(.bottom, 6)
    }

    // MARK: Conversation

    private var conversation: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                if groq.messages.isEmpty {
                    emptyState
                } else {
                    VStack(alignment: .leading, spacing: 26) {
                        ForEach(groq.messages) { msg in
                            messageView(msg)
                        }
                        if let status {
                            statusPill(status)
                        }
                        Color.clear.frame(height: 1).id("bottom")
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                }
            }
            .onChange(of: groq.messages.count) { _, _ in
                withAnimation(.easeOut(duration: 0.3)) { proxy.scrollTo("bottom", anchor: .bottom) }
            }
            .onChange(of: status) { _, _ in
                withAnimation(.easeOut(duration: 0.3)) { proxy.scrollTo("bottom", anchor: .bottom) }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 28) {
            Spacer().frame(height: 40)
            Text("What can I help you\nwith today?")
                .font(.system(size: 30, weight: .regular))
                .tracking(-0.3)
                .foregroundColor(palette.ink.opacity(isDark ? 0.62 : 0.52))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 18) {
                ForEach(suggestions, id: \.self) { s in
                    Button {
                        send(s)
                    } label: {
                        Text(s)
                            .font(.system(size: 21, weight: .medium))
                            .foregroundStyle(palette.tintTextGradient)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    @ViewBuilder
    private func messageView(_ msg: ChatMessage) -> some View {
        if msg.isUser {
            Text(msg.content)
                .font(.system(size: 22, weight: .semibold))
                .tracking(-0.3)
                .foregroundColor(palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            VStack(alignment: .leading, spacing: 18) {
                Text("Answer")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(palette.ink)
                Text(markdown(msg.content))
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(palette.ink.opacity(0.9))
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)

                if let concept = conceptByMessage[msg.id], concept.hasDiagram {
                    ConceptDiagram(kind: concept, palette: palette)
                }
                if let tickers = tickersByMessage[msg.id], !tickers.isEmpty {
                    stockGrid(tickers)
                }
                if let sources = sourcesByMessage[msg.id], !sources.isEmpty {
                    sourcesView(sources)
                } else if tickersByMessage[msg.id] != nil {
                    sourceLine
                }
            }
        }
    }

    // MARK: Real citations (tappable Yahoo Finance articles)

    private func sourcesView(_ articles: [NewsArticle]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 5) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 10, weight: .bold)).foregroundColor(palette.tintSolid)
                Text("Sources")
                    .font(.system(size: 12, weight: .semibold)).foregroundColor(palette.soft)
            }
            ForEach(Array(articles.enumerated()), id: \.element.id) { i, a in
                Link(destination: URL(string: a.link) ?? URL(string: "https://finance.yahoo.com")!) {
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(i + 1)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(palette.tintSolid)
                            .frame(width: 16, height: 16)
                            .background(Circle().fill(palette.tintSolid.opacity(0.14)))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(a.title)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(palette.ink.opacity(0.85))
                                .lineLimit(2).multilineTextAlignment(.leading)
                            Text(a.publisher)
                                .font(.system(size: 11, weight: .regular))
                                .foregroundColor(palette.soft)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 10, weight: .semibold)).foregroundColor(palette.soft)
                    }
                }
                .buttonStyle(PressableButtonStyle())
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(palette.isDark ? Color.white.opacity(0.04) : Color.black.opacity(0.025))
        )
    }

    // MARK: Stock grid (airy, circular monogram, real data — no heavy boxes)

    private func stockGrid(_ tickers: [String]) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 16),
                            GridItem(.flexible(), spacing: 16)], spacing: 22) {
            ForEach(tickers, id: \.self) { sym in
                StockChip(symbol: sym,
                          quote: stockService.quotes[sym],
                          closes: chartsBySymbol[sym] ?? [],
                          palette: palette) {
                    Haptics.medium()
                    tradeQuote = stockService.quotes[sym]
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var sourceLine: some View {
        HStack(spacing: 5) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(palette.tintSolid)
            Text("Live data · Yahoo Finance")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(palette.soft)
        }
    }

    private func statusPill(_ text: String) -> some View {
        HStack(spacing: 8) {
            ProgressView().scaleEffect(0.7).tint(palette.tintSolid)
            Text(text)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(palette.soft)
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(Capsule().fill(palette.isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04)))
        .transition(.opacity)
    }

    // MARK: Input bar (voice or text)

    private var inputBar: some View {
        VStack(spacing: 12) {
            if voiceMode {
                voiceBar
            } else {
                textBar
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 14)
        .padding(.top, 8)
    }

    private var voiceBar: some View {
        HStack(spacing: 14) {
            Button {
                voiceMode = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { typing = true }
            } label: {
                Image(systemName: "keyboard")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(palette.soft)
                    .frame(width: 44, height: 44)
            }

            Spacer()

            VStack(spacing: 4) {
                VoiceOrb(active: speech.isListening, scheme: colorScheme)
                Text(speech.isListening ? "Listening…" : "Tap to speak")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(palette.soft)
            }
            .onTapGesture { toggleListening() }

            Spacer()

            // Send appears once there's a transcript.
            Button {
                if speech.isListening { speech.stop() }
                send(inputText)
            } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(inputText.isEmpty ? AnyShapeStyle(palette.soft.opacity(0.4)) : AnyShapeStyle(palette.tintGradient)))
            }
            .disabled(inputText.isEmpty)
        }
    }

    private var textBar: some View {
        HStack(spacing: 10) {
            Button {
                typing = false; inputText = ""; voiceMode = true
            } label: {
                Image(systemName: "waveform")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(palette.soft)
                    .frame(width: 40, height: 40)
            }

            TextField("Ask Cily anything", text: $inputText, axis: .vertical)
                .font(.system(size: 16))
                .foregroundColor(palette.ink)
                .focused($typing)
                .lineLimit(1...4)
                .padding(.horizontal, 16).padding(.vertical, 11)
                .background(
                    Capsule(style: .continuous)
                        .fill(palette.isDark ? Color.white.opacity(0.07) : Color.white)
                        .overlay(Capsule().strokeBorder(palette.pillStroke, lineWidth: 1))
                )

            Button { send(inputText) } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(inputText.isEmpty ? AnyShapeStyle(palette.soft.opacity(0.4)) : AnyShapeStyle(palette.tintGradient)))
            }
            .disabled(inputText.isEmpty)
        }
    }

    // MARK: Actions

    private func toggleListening() {
        if speech.isListening { speech.stop(); return }
        speech.requestPermission { ok in
            if ok { Haptics.medium(); speech.start() }
        }
    }

    private func send(_ text: String) {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        Haptics.medium()
        if speech.isListening { speech.stop() }
        inputText = ""
        typing = false
        lastQuery = t
        withAnimation(.easeOut(duration: 0.25)) { status = "Thinking…" }
        groq.send(t, user: userVM.user)
    }

    /// When a new assistant reply lands, find any tickers it names, pull REAL
    /// quotes from Yahoo, and attach live cards. Honest status the whole way.
    private func handleNewMessage() {
        guard let last = groq.messages.last, !last.isUser else {
            if groq.isTyping { status = "Thinking…" }
            return
        }
        let tickers = StockTickers.detect(in: last.content)
        let query = lastQuery.isEmpty ? last.content : lastQuery
        let concept = ConceptKit.detect(in: query + " " + last.content)
        if let concept { conceptByMessage[last.id] = concept }
        Task { @MainActor in
            withAnimation(.easeOut(duration: 0.25)) {
                status = !tickers.isEmpty ? "Reading Yahoo Finance…"
                       : (concept != nil ? "Looking it up…" : "Reading sources…")
            }
            var sources: [NewsArticle] = []
            // Live prices + sparkline history for any named stocks.
            if !tickers.isEmpty {
                await stockService.fetchMultiple(symbols: tickers)
                tickersByMessage[last.id] = tickers
                for sym in tickers where chartsBySymbol[sym] == nil {
                    if let pts = try? await stockService.fetchChart(symbol: sym, range: .month) {
                        chartsBySymbol[sym] = pts.map { $0.close }
                    }
                }
                // Company names give far more relevant news than raw tickers.
                let newsQuery = tickers.prefix(2).map { StockTickers.name($0) }.joined(separator: " ")
                sources += await stockService.fetchNews(query: newsQuery, count: 3)
            }
            // Concept citation (free, keyless: DuckDuckGo → Wikipedia).
            if let concept, let cs = await ConceptSources.fetch(term: concept.sourceTerm) {
                sources.insert(cs, at: 0)
            }
            // Fallback: general news for the question.
            if sources.isEmpty {
                sources = await stockService.fetchNews(query: query, count: 3)
            }
            withAnimation(.easeOut(duration: 0.3)) {
                if !sources.isEmpty { sourcesByMessage[last.id] = sources }
                status = nil
            }
        }
    }

    private func markdown(_ s: String) -> AttributedString {
        (try? AttributedString(markdown: s,
            options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(s)
    }

    // Demo seed for screenshot verification (real quotes still fetched).
    private func seedDemo() {
        groq.messages = [
            ChatMessage(role: .user, content: "I want recession-proof stocks"),
            ChatMessage(role: .assistant, content: "Several names tend to hold up in a downturn because people buy their products no matter what. Two classic **defensive** examples are **KO** (Coca-Cola) and **PG** (Procter & Gamble) — staples with steady demand. **AAPL** is more cyclical but has a huge cash cushion. None of this is a recommendation — it's how *defensive* stocks work.")
        ]
        handleNewMessage()
    }

    private func seedText(_ q: String, _ reply: String) {
        lastQuery = q
        groq.messages = [
            ChatMessage(role: .user, content: q),
            ChatMessage(role: .assistant, content: reply)
        ]
        handleNewMessage()
    }

    private func seedConcept() {
        groq.messages = [
            ChatMessage(role: .user, content: "Explain compound interest with my money"),
            ChatMessage(role: .assistant, content: "**Compound interest** is when your money earns returns — and then those returns earn returns too. Put in **$100 a month** and leave it alone, and the growth snowballs: the curve bends upward the longer you wait. The earlier you start, the more time compounding has to work for you.")
        ]
        handleNewMessage()
    }
}

// MARK: - Stock chip (airy, circular monogram, real data — matches the ref)

private struct StockChip: View {
    let symbol: String
    let quote: StockQuote?
    let closes: [Double]
    let palette: MeetYouPalette
    let onBuy: () -> Void

    private var up: Bool { (quote?.changePercent ?? 0) >= 0 }
    private var trendColor: Color { up ? EcilyDesign.Colors.success : EcilyDesign.Colors.error }

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            logo
            Text(symbol)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(palette.ink)
            Text(StockTickers.name(symbol))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(palette.soft)
                .lineLimit(1)

            if closes.count > 1 {
                Sparkline(points: closes, color: trendColor)
                    .frame(height: 26)
            }

            if let q = quote {
                HStack(spacing: 6) {
                    Text(q.priceString)
                        .font(.system(size: 14, weight: .semibold).monospacedDigit())
                        .foregroundColor(palette.ink)
                    HStack(spacing: 2) {
                        Image(systemName: up ? "arrow.up.right" : "arrow.down.right")
                            .font(.system(size: 8, weight: .bold))
                        Text(q.changePercentString)
                            .font(.system(size: 11, weight: .semibold).monospacedDigit())
                    }
                    .foregroundColor(trendColor)
                }
            } else {
                ProgressView().scaleEffect(0.7).frame(height: 17)
            }

            Button(action: onBuy) {
                Text("Buy")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20).padding(.vertical, 7)
                    .background(Capsule().fill(palette.tintGradient))
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // Real brand logo (DuckDuckGo icons) on a clean white circle; monogram fallback.
    private var logo: some View {
        ZStack {
            Circle().fill(Color.white)
            if let url = StockTickers.logoURL(symbol) {
                AsyncImage(url: url) { phase in
                    if let img = phase.image {
                        img.resizable().scaledToFit().padding(9)
                    } else {
                        monogram
                    }
                }
            } else {
                monogram
            }
        }
        .frame(width: 46, height: 46)
        .clipShape(Circle())
        .overlay(Circle().strokeBorder(palette.pillStroke, lineWidth: 1))
        .shadow(color: .black.opacity(0.12), radius: 6, y: 2)
    }

    private var monogram: some View {
        ZStack {
            Circle().fill(palette.tintGradient)
            Text(symbol.prefix(2))
                .font(.system(size: 14, weight: .heavy))
                .foregroundColor(.white)
        }
    }
}

// MARK: - Sparkline (real price history, lightweight Path)

private struct Sparkline: View {
    let points: [Double]
    let color: Color

    var body: some View {
        GeometryReader { geo in
            let lo = points.min() ?? 0
            let hi = points.max() ?? 1
            let range = max(hi - lo, 0.0001)
            let w = geo.size.width, h = geo.size.height
            ZStack {
                // soft area under the line
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h))
                    for (i, v) in points.enumerated() {
                        let x = w * CGFloat(i) / CGFloat(max(points.count - 1, 1))
                        let y = h * (1 - CGFloat((v - lo) / range))
                        p.addLine(to: CGPoint(x: x, y: y))
                    }
                    p.addLine(to: CGPoint(x: w, y: h))
                    p.closeSubpath()
                }
                .fill(LinearGradient(colors: [color.opacity(0.22), color.opacity(0.0)],
                                     startPoint: .top, endPoint: .bottom))
                // the line
                Path { p in
                    for (i, v) in points.enumerated() {
                        let x = w * CGFloat(i) / CGFloat(max(points.count - 1, 1))
                        let y = h * (1 - CGFloat((v - lo) / range))
                        if i == 0 { p.move(to: CGPoint(x: x, y: y)) }
                        else { p.addLine(to: CGPoint(x: x, y: y)) }
                    }
                }
                .stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            }
        }
    }
}

// MARK: - Voice orb

private struct VoiceOrb: View {
    var active: Bool
    var scheme: ColorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var colors: [Color] {
        scheme == .dark
            ? [Color(hex: "#E8CE95"), Color(hex: "#C9A96E"), Color(hex: "#E0C28A"), Color(hex: "#B8924E")]
            : [Color(hex: "#8FA0F0"), Color(hex: "#9FE0C6"), Color(hex: "#EBA6CB"), Color(hex: "#8FA0F0")]
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !active || reduceMotion)) { tl in
            let t = (active && !reduceMotion) ? tl.date.timeIntervalSinceReferenceDate : 0
            let pulse = active ? 1 + sin(t * 4) * 0.08 : 1
            ZStack {
                Circle()
                    .fill(AngularGradient(colors: colors, center: .center, angle: .degrees(t * 40)))
                Circle()
                    .fill(RadialGradient(colors: [.white.opacity(0.9), .clear], center: .center, startRadius: 0, endRadius: 22))
            }
            .frame(width: 58, height: 58)
            .blur(radius: 2)
            .scaleEffect(pulse)
            .shadow(color: colors[0].opacity(active ? 0.6 : 0.3), radius: active ? 18 : 8)
        }
    }
}

// MARK: - Ticker detection (curated, so we never invent a symbol)

enum StockTickers {
    /// Common company → ticker (covers what Cily usually names). Curated so a
    /// stray uppercase word never becomes a fake card.
    static let map: [String: String] = [
        "apple": "AAPL", "microsoft": "MSFT", "google": "GOOGL", "alphabet": "GOOGL",
        "nvidia": "NVDA", "tesla": "TSLA", "amazon": "AMZN", "meta": "META",
        "facebook": "META", "netflix": "NFLX", "coca-cola": "KO", "coca cola": "KO",
        "coke": "KO", "pepsi": "PEP", "pepsico": "PEP", "procter & gamble": "PG",
        "procter and gamble": "PG", "johnson & johnson": "JNJ", "walmart": "WMT",
        "costco": "COST", "mcdonald's": "MCD", "mcdonalds": "MCD", "disney": "DIS",
        "visa": "V", "mastercard": "MA", "jpmorgan": "JPM", "berkshire": "BRK-B",
        "starbucks": "SBUX", "nike": "NKE", "intel": "INTC", "amd": "AMD",
        "palantir": "PLTR", "coinbase": "COIN", "ford": "F", "boeing": "BA",
        "pfizer": "PFE", "exxon": "XOM", "chevron": "CVX", "verizon": "VZ",
    ]
    static let symbols: Set<String> = Set(map.values + ["SPY", "VOO", "QQQ", "VTI"])
    private static let names: [String: String] = [
        "AAPL": "Apple", "MSFT": "Microsoft", "GOOGL": "Alphabet", "NVDA": "Nvidia",
        "TSLA": "Tesla", "AMZN": "Amazon", "META": "Meta", "NFLX": "Netflix",
        "KO": "Coca-Cola", "PEP": "PepsiCo", "PG": "Procter & Gamble", "JNJ": "Johnson & Johnson",
        "WMT": "Walmart", "COST": "Costco", "MCD": "McDonald's", "DIS": "Disney",
        "V": "Visa", "MA": "Mastercard", "JPM": "JPMorgan", "BRK-B": "Berkshire Hathaway",
        "SBUX": "Starbucks", "NKE": "Nike", "INTC": "Intel", "AMD": "AMD", "PLTR": "Palantir",
        "COIN": "Coinbase", "F": "Ford", "BA": "Boeing", "PFE": "Pfizer", "XOM": "Exxon",
        "CVX": "Chevron", "VZ": "Verizon", "SPY": "S&P 500 ETF", "VOO": "Vanguard S&P 500",
        "QQQ": "Nasdaq 100 ETF", "VTI": "Total Market ETF",
    ]
    static func name(_ symbol: String) -> String { names[symbol] ?? symbol }

    /// Domain per symbol, for real logos via DuckDuckGo icons.
    static let domains: [String: String] = [
        "AAPL": "apple.com", "MSFT": "microsoft.com", "GOOGL": "google.com", "NVDA": "nvidia.com",
        "TSLA": "tesla.com", "AMZN": "amazon.com", "META": "meta.com", "NFLX": "netflix.com",
        "KO": "coca-cola.com", "PEP": "pepsico.com", "PG": "pg.com", "JNJ": "jnj.com",
        "WMT": "walmart.com", "COST": "costco.com", "MCD": "mcdonalds.com", "DIS": "disney.com",
        "V": "visa.com", "MA": "mastercard.com", "JPM": "jpmorganchase.com", "BRK-B": "berkshirehathaway.com",
        "SBUX": "starbucks.com", "NKE": "nike.com", "INTC": "intel.com", "AMD": "amd.com",
        "PLTR": "palantir.com", "COIN": "coinbase.com", "F": "ford.com", "BA": "boeing.com",
        "PFE": "pfizer.com", "XOM": "exxonmobil.com", "CVX": "chevron.com", "VZ": "verizon.com",
    ]
    static func logoURL(_ symbol: String) -> URL? {
        guard let d = domains[symbol] else { return nil }
        return URL(string: "https://icons.duckduckgo.com/ip3/\(d).ico")
    }

    /// Detect up to 4 tickers: explicit symbols in our set + named companies.
    static func detect(in text: String) -> [String] {
        var found: [String] = []
        let lower = text.lowercased()
        // Symbols (whole-word, in our known set).
        let tokens = text.components(separatedBy: CharacterSet.alphanumerics.inverted)
        for tok in tokens where symbols.contains(tok) {
            if !found.contains(tok) { found.append(tok) }
        }
        // Company names.
        for (name, sym) in map where lower.contains(name) {
            if !found.contains(sym) { found.append(sym) }
        }
        return Array(found.prefix(4))
    }
}
