//
//  NewsView.swift
//  ecily
//

import SwiftUI

// MARK: - Market News Feed (embeddable)

struct MarketNewsFeed: View {
    var query: String
    var maxArticles: Int = 5
    var sectionLabel: String = "MARKET NEWS"
    /// When false, real Yahoo headlines are shown verbatim (no LLM rewrite).
    /// Used for per-stock news where fidelity matters more than simplification.
    var simplify: Bool = true

    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var groq = GroqService()

    @State private var news: [SimplifiedNews] = []
    @State private var isLoading = false
    @State private var hasLoaded = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.sm) {
            headerRow

            if isLoading && news.isEmpty {
                skeletonCards
            } else if news.isEmpty && hasLoaded {
                emptyLabel
            } else {
                ForEach(Array(news.enumerated()), id: \.element.id) { index, item in
                    NewsArticleCard(item: item)
                        .opacity(hasLoaded ? 1 : 0)
                        .offset(y: hasLoaded ? 0 : 10)
                        .animation(
                            .spring(response: 0.45, dampingFraction: 0.82)
                                .delay(Double(index) * 0.055),
                            value: hasLoaded
                        )
                }
            }
        }
        // Crossfade the skeleton→content swap instead of a hard cut.
        .animation(EcilyMotion.reveal, value: isLoading)
        .animation(EcilyMotion.reveal, value: hasLoaded)
        .task {
            guard !hasLoaded else { return }
            await loadNews()
        }
    }

    // MARK: Sub-views

    private var headerRow: some View {
        HStack(spacing: 6) {
            Text(sectionLabel)
                .font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundColor(isDark
                    ? Color.white.opacity(0.32)
                    : Color(hex: "#1A1A1A").opacity(0.38))
                .tracking(2)
            Spacer()
            if isLoading {
                ProgressView()
                    .scaleEffect(0.65)
                    .tint(EcilyDesign.Colors.wallStreetGreen)
            }
        }
    }

    private var skeletonCards: some View {
        VStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { i in
                NewsCardSkeleton(index: i)
            }
        }
        .transition(.opacity)
    }

    private var emptyLabel: some View {
        HStack {
            Spacer()
            Text("No news right now — check back soon.")
                .font(.system(size: 12, weight: .regular, design: .rounded))
                .foregroundColor(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.33))
            Spacer()
        }
        .padding(.vertical, 18)
    }

    // MARK: Load

    private func loadNews() async {
        isLoading = true
        let articles = await stockService.fetchNews(query: query, count: maxArticles)
        if !articles.isEmpty {
            if simplify {
                news = await groq.simplifyNewsHeadlines(articles)
            } else {
                // Real headline, real source — no rewrite, no mismatch risk.
                news = articles.map {
                    SimplifiedNews(id: $0.id, original: $0, simple: $0.title, take: "")
                }
            }
        }
        isLoading = false
        withAnimation(.easeOut(duration: 0.2)) { hasLoaded = true }
    }
}

// MARK: - Stock News Section (used inside StockDetailSheet)

struct StockNewsSection: View {
    let symbol: String
    let name: String

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle()
                .fill(colorScheme == .dark
                    ? Color.white.opacity(0.05)
                    : Color(hex: "#E4E2DC"))
                .frame(height: 0.5)
                .padding(.bottom, EcilyDesign.Spacing.lg)

            MarketNewsFeed(
                query: symbol,
                maxArticles: 4,
                sectionLabel: "IN THE NEWS",
                simplify: false
            )
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.md)
    }
}

// MARK: - News Card Skeleton

/// Echoes NewsArticleCard's internal structure inside the same terminal card
/// recipe — two headline bars + a meta bar, pulsing with a per-index delay.
private struct NewsCardSkeleton: View {
    let index: Int
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulsing = false

    private var isDark: Bool { colorScheme == .dark }
    private var barFill: Color { isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            bar(height: 12)
                .frame(maxWidth: .infinity)
            bar(height: 12)
                .frame(width: 200)
            bar(height: 8)
                .frame(width: 96)
                .padding(.top, 2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                .fill(isDark ? Color(hex: "#1A1A26") : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                        .stroke(isDark ? Color(hex: "#2A2A3A") : Color(hex: "#E8E6E0"), lineWidth: 1)
                )
                .shadow(color: isDark ? .clear : .black.opacity(0.05), radius: 8, y: 2)
        )
        .opacity(reduceMotion ? 0.7 : (pulsing ? 0.55 : 1.0))
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(
                .easeInOut(duration: 1.1)
                    .repeatForever(autoreverses: true)
                    .delay(Double(index) * 0.08)
            ) { pulsing = true }
        }
        .accessibilityHidden(true)
    }

    private func bar(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(barFill)
            .frame(height: height)
    }
}

// MARK: - News Article Card

struct NewsArticleCard: View {
    let item: SimplifiedNews

    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }
    // Shared terminal card recipe — one material, one radius rhythm with the
    // stock cards in the same Discover scroll (matches tradingCard).
    private var bgColor: Color { isDark ? Color(hex: "#1A1A26") : .white }
    private var borderColor: Color {
        isDark ? Color(hex: "#2A2A3A") : Color(hex: "#E8E6E0")
    }

    var body: some View {
        Button {
            guard let url = URL(string: item.original.link) else { return }
            EcilyEvent.newsArticleTapped(publisher: item.original.publisher)
            UIApplication.shared.open(url)
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                // Simplified headline — most prominent
                Text(item.simple)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(isDark ? Color.white.opacity(0.92) : Color(hex: "#111111"))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)

                // One-line teen context (only when we have a real take — never a blank gap)
                if !item.take.isEmpty {
                    Text(item.take)
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(isDark ? Color.white.opacity(0.42) : Color(hex: "#1A1A1A").opacity(0.50))
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Meta: publisher · time · arrow
                HStack(spacing: 5) {
                    Text(item.original.publisher.uppercased())
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundColor(EcilyDesign.Colors.wallStreetGreen.opacity(0.75))
                        .tracking(0.4)
                        .lineLimit(1)

                    Circle()
                        .fill(isDark ? Color.white.opacity(0.18) : Color(hex: "#1A1A1A").opacity(0.22))
                        .frame(width: 2.5, height: 2.5)

                    Text(timeAgo(item.original.publishedAt))
                        .font(.system(size: 9, weight: .medium, design: .rounded))
                        .foregroundColor(isDark ? Color.white.opacity(0.22) : Color(hex: "#1A1A1A").opacity(0.28))

                    Spacer()

                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundColor(isDark ? Color.white.opacity(0.18) : Color(hex: "#1A1A1A").opacity(0.22))
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                    .fill(bgColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                            .strokeBorder(borderColor, lineWidth: 1)
                    )
                    .shadow(color: isDark ? .clear : .black.opacity(0.05), radius: 8, y: 2)
            )
        }
        .buttonStyle(CardPressStyle())
        .accessibilityLabel("\(item.simple). \(item.take). From \(item.original.publisher).")
        .accessibilityHint("Opens article in browser")
    }

    private func timeAgo(_ date: Date) -> String {
        let s = Int(Date().timeIntervalSince(date))
        guard s > 0 else { return "recently" }
        if s < 3600  { return "\(max(1, s / 60))m ago" }
        if s < 86400 { return "\(s / 3600)h ago" }
        if s < 172800 { return "yesterday" }
        return "\(s / 86400)d ago"
    }
}
