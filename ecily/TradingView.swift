//
//  TradingView.swift
//  ecily
//
//  Bloomberg Terminal x Robinhood — premium paper trading interface.
//  Design: Emil Kowalski spring-first philosophy applied to SwiftUI.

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

// Note: stockDomains, stockDescriptions, stockSectors moved to StockMetadata.swift

// MARK: - Terminal Card Style Helper (file-private, used across the file)

private func tradingCard(_ isDark: Bool) -> some View {
    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
        .fill(isDark ? Color(hex: "#1A1A26") : Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .stroke(isDark ? Color(hex: "#2A2A3A") : Color(hex: "#E8E6E0"), lineWidth: 1)
        )
        .shadow(color: isDark ? .clear : .black.opacity(0.05), radius: 8, y: 2)
}

// MARK: - Card Press Style (real button semantics — slide-off cancels)

/// Press feedback via ButtonStyle.isPressed: correct UIKit touch-cancel and
/// scroll discrimination for free — a card never sticks pressed while the
/// list scrolls, and sliding a finger off cancels the action.
struct CardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.78), value: configuration.isPressed)
    }
}

// MARK: - Stock Row Skeleton (loading placeholder, matches StockListRow geometry)

/// Row-shaped skeleton so loading lists keep their layout — quotes crossfade
/// in place instead of popping into an empty void.
private struct StockRowSkeleton: View {
    let index: Int
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulsing = false

    private var isDark: Bool { colorScheme == .dark }
    private var barFill: Color { isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05) }

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 10.4, style: .continuous)
                .fill(barFill)
                .frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 6) {
                bar(width: 64, height: 12)
                bar(width: 120, height: 9)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                bar(width: 56, height: 12)
                bar(width: 40, height: 9)
            }
        }
        .padding(EcilyDesign.Spacing.md)
        .background(tradingCard(isDark))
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

    private func bar(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(barFill)
            .frame(width: width, height: height)
    }
}

// MARK: - Live Price Dot (chart endpoint — halo breathes, core stays static)

private struct LivePriceDot: View {
    let color: Color
    var paused: Bool = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        ZStack {
            // Only the halo layer animates — the 'live data' breath.
            Circle()
                .fill(color.opacity(pulse ? 0.10 : 0.30))
                .frame(width: 26, height: 26)
                .blur(radius: 5)
                .scaleEffect(pulse ? 1.35 : 1.0)
            Circle().fill(color).frame(width: 10, height: 10)
            Circle().strokeBorder(Color.white.opacity(0.9), lineWidth: 1.5).frame(width: 10, height: 10)
        }
        .onAppear { startIfNeeded() }
        .onChange(of: paused) { _, isPaused in
            if isPaused {
                withAnimation(.easeOut(duration: 0.2)) { pulse = false }
            } else {
                startIfNeeded()
            }
        }
    }

    private func startIfNeeded() {
        guard !reduceMotion, !paused else { return }
        withAnimation(EcilyMotion.ambient) { pulse = true }
    }
}

// MARK: - Chart Loading Bar (quiet indeterminate pulse, replaces the spinner)

/// Appears only after 600ms — fast loads never show chrome. Sits bottom-center,
/// on-axis with the data, instead of a spinner over the live chart.
private struct ChartLoadingBar: View {
    let color: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible = false
    @State private var pulsing = false

    var body: some View {
        Capsule()
            .fill(color.opacity(0.5))
            .frame(width: 48, height: 3)
            .opacity(visible ? (reduceMotion ? 1.0 : (pulsing ? 0.45 : 1.0)) : 0)
            .task {
                try? await Task.sleep(nanoseconds: 600_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.25)) { visible = true }
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { pulsing = true }
            }
            .accessibilityHidden(true)
    }
}

// MARK: - Risk Bar (single-tier fill on a quiet track)

private struct RiskBar: View {
    let risk: Double
    let color: Color
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var filled = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.07))
                Capsule()
                    .fill(color)
                    .frame(width: geo.size.width * (filled ? risk : 0))
            }
        }
        .frame(height: 6)
        .onAppear {
            if reduceMotion {
                filled = true
            } else {
                withAnimation(EcilyMotion.fill) { filled = true }
            }
        }
    }
}

// MARK: - Inline Error Card (Discover / Portfolio load failures)

/// Quiet, on-brand failure state with a retry action — failures must never
/// render as a silently empty screen.
private struct TradingErrorCard: View {
    let message: String
    let onRetry: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        VStack(spacing: EcilyDesign.Spacing.sm) {
            Image(systemName: "wifi.exclamationmark")
                .font(EcilyDesign.Fonts.display(24))
                .foregroundColor(EcilyDesign.Colors.error.opacity(0.75))
            VStack(spacing: 4) {
                Text("COULDN'T LOAD QUOTES")
                    .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    .foregroundColor(textSecondary)
                    .tracking(1.2)
                Text(message)
                    .font(EcilyDesign.Fonts.display(12, weight: .medium))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                onRetry()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "arrow.clockwise")
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    Text("RETRY")
                        .font(EcilyDesign.Fonts.display(11, weight: .black))
                        .tracking(1)
                }
                .foregroundColor(Color(hex: "#050508"))
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen))
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, EcilyDesign.Spacing.lg)
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .background(tradingCard(isDark))
    }
}

// MARK: - Root Trading View

struct TradingView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @EnvironmentObject private var socialService: SocialService
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedTab: TradeTab = .portfolio
    @Namespace private var tabNamespace

    private var isDark: Bool { colorScheme == .dark }

    enum TradeTab: String, CaseIterable {
        case portfolio = "Portfolio"
        case discover  = "Discover"
        case watchlist = "Watchlist"
        case league    = "League"
    }

    var body: some View {
        ZStack {
            (isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase).ignoresSafeArea()
            VStack(spacing: 0) {
                terminalTabBar
                    .padding(.horizontal, EcilyDesign.Spacing.md)
                    .padding(.top, EcilyDesign.Spacing.md)
                    .padding(.bottom, EcilyDesign.Spacing.sm)

                ZStack {
                    switch selectedTab {
                    case .portfolio:
                        PortfolioTab(onGoToDiscover: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) { selectedTab = .discover }
                        })
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .offset(y: 6)),
                                removal: .opacity
                            ))
                    case .discover:
                        DiscoverTab()
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .offset(y: 6)),
                                removal: .opacity
                            ))
                    case .watchlist:
                        WatchlistTab()
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .offset(y: 6)),
                                removal: .opacity
                            ))
                    case .league:
                        LeagueView()
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .offset(y: 6)),
                                removal: .opacity
                            ))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(.spring(response: 0.3, dampingFraction: 0.85), value: selectedTab)
            }
        }
        .task { await stockService.fetchPopular() }
    }

    // MARK: Tab Bar — matchedGeometryEffect sliding indicator

    private var terminalTabBar: some View {
        HStack(spacing: 0) {
            ForEach(TradeTab.allCases, id: \.self) { tab in
                let isSelected = selectedTab == tab
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                        selectedTab = tab
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    VStack(spacing: 0) {
                        ZStack(alignment: .topTrailing) {
                            Text(tab.rawValue.uppercased())
                                .font(.system(size: 11, weight: isSelected ? .bold : .medium, design: .rounded))
                                .foregroundColor(
                                    isSelected
                                        ? EcilyDesign.Colors.wallStreetGreen
                                        : (isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.40))
                                )
                                .animation(.spring(response: 0.25, dampingFraction: 0.8), value: isSelected)

                            // Pending badge — only on League tab
                            if tab == .league && socialService.pendingCount > 0 {
                                // Muted error tone (no neon on dark) — the bg-colored ring
                                // gives optical separation without raising saturation.
                                Circle()
                                    .fill(EcilyDesign.Colors.error)
                                    .frame(width: 6, height: 6)
                                    .overlay(
                                        Circle().stroke(
                                            isDark ? Color(hex: "#0A0A0F") : EcilyDesign.Colors.lightBase,
                                            lineWidth: 1.5
                                        )
                                    )
                                    .offset(x: 5, y: -3)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)

                        // Sliding underline via matchedGeometryEffect
                        ZStack {
                            if isSelected {
                                Capsule()
                                    .fill(EcilyDesign.Colors.wallStreetGreen)
                                    .frame(height: 2)
                                    .matchedGeometryEffect(id: "tabIndicator", in: tabNamespace)
                            } else {
                                Color.clear.frame(height: 2)
                            }
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .background(isDark ? Color(hex: "#0A0A0F") : EcilyDesign.Colors.lightBase)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(isDark ? Color(hex: "#1A1A26") : EcilyDesign.Colors.lightBorder)
                .frame(height: 1)
        }
    }
}

// MARK: - Portfolio Tab

private struct PortfolioTab: View {
    let onGoToDiscover: () -> Void
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color    { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color  { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var textTertiary: Color   { isDark ? .white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.28) }

    var body: some View {
        ScrollView {
            if let user = userVM.user {
                VStack(spacing: EcilyDesign.Spacing.md) {
                    PortfolioChartCard(
                        holdings: user.portfolio.holdings,
                        totalValue: user.portfolio.totalValue,
                        cashBalance: user.portfolio.balance,
                        startingValue: AppConstants.startingPortfolioValue,
                        snapshots: user.portfolio.snapshots
                    )
                    .opacity(appeared ? 1 : 0)
                    .scaleEffect(appeared ? 1.0 : 0.97)
                    .offset(y: appeared ? 0 : 8)
                    .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.05), value: appeared)

                    if !user.portfolio.holdings.isEmpty {
                        statRow(user: user)
                    }

                    holdingsSection(user: user)

                    PlaylistsSection()
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 8)
                        .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.28), value: appeared)
                }
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.top, EcilyDesign.Spacing.sm)
                .padding(.bottom, kTabBarInset)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) { appeared = true }
        }
        .task {
            guard var u = userVM.user, !u.portfolio.holdings.isEmpty else { return }
            await stockService.refreshHoldings(in: &u.portfolio)
            await userVM.savePortfolioOnly(u.portfolio)
        }
    }

    private func statRow(user: EcilyUser) -> some View {
        let invested = user.portfolio.holdings.reduce(0.0) { $0 + $1.currentValue }
        let gain     = user.portfolio.totalValue - AppConstants.startingPortfolioValue
        let pct      = AppConstants.startingPortfolioValue > 0 ? (gain / AppConstants.startingPortfolioValue) * 100 : 0
        let divider  = isDark ? Color.white.opacity(0.08) : Color(hex: "#1A1A1A").opacity(0.08)

        return HStack(spacing: 0) {
            statItem(
                label: "CASH",
                value: EcilyFormat.currency(user.portfolio.balance),
                color: textPrimary
            )
            Rectangle().fill(divider).frame(width: 1, height: 28)
            statItem(
                label: "INVESTED",
                value: EcilyFormat.currency(invested),
                color: EcilyDesign.Colors.xpBlue
            )
            Rectangle().fill(divider).frame(width: 1, height: 28)
            statItem(
                label: "RETURN",
                value: String(format: "%@%.2f%%", gain >= 0 ? "+" : "", pct),
                color: gain >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
            )
        }
        .padding(.vertical, 14)
        .background(tradingCard(isDark))
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 8)
        .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.12), value: appeared)
    }

    private func statItem(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                .foregroundColor(textSecondary)
                .tracking(0.8)
            Text(value)
                .font(EcilyDesign.Fonts.display(14, weight: .bold))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func holdingsSection(user: EcilyUser) -> some View {
        let isEmpty = user.portfolio.holdings.isEmpty
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.sm) {
            HStack {
                Text(isEmpty ? "START HERE" : "POSITIONS")
                    .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    .foregroundColor(textSecondary)
                    .tracking(1.5)
                Spacer()
                if isEmpty {
                    Button { onGoToDiscover() } label: {
                        HStack(spacing: 4) {
                            Text("BROWSE ALL")
                            Image(systemName: "arrow.right")
                        }
                        .font(EcilyDesign.Fonts.display(10, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                    }
                } else {
                    Button {
                        Task {
                            guard var u = userVM.user else { return }
                            await stockService.refreshHoldings(in: &u.portfolio)
                            await userVM.savePortfolioOnly(u.portfolio)
                        }
                    } label: {
                        Label("REFRESH", systemImage: "arrow.clockwise")
                            .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                            .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                    }
                }
            }
            .padding(.top, EcilyDesign.Spacing.xs)
            .opacity(appeared ? 1 : 0)
            .animation(.spring(response: 0.35, dampingFraction: 0.8).delay(0.22), value: appeared)

            if isEmpty {
                startHereList
            } else {
                ForEach(Array(user.portfolio.holdings.enumerated()), id: \.element.id) { index, holding in
                    HoldingRow(holding: holding, index: index)
                }
            }
        }
    }

    // Curated movers shown on an empty portfolio — the screen is never barren.
    private static let starterSymbols = ["AAPL", "NVDA", "TSLA", "AMZN", "META", "MSFT"]

    @ViewBuilder
    private var startHereList: some View {
        let quotes = Self.starterSymbols.compactMap { stockService.quotes[$0] }
        if quotes.isEmpty {
            if let error = stockService.lastError, !stockService.isLoading {
                // Load failed — say so and offer a way back, never a blank list.
                TradingErrorCard(message: error) {
                    Task { await stockService.fetchPopular() }
                }
                .opacity(appeared ? 1 : 0)
                .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.26), value: appeared)
            } else {
                // Still loading quotes — row-shaped skeletons so layout never jumps.
                VStack(spacing: 6) {
                    ForEach(0..<6, id: \.self) { i in
                        StockRowSkeleton(index: i)
                    }
                }
                .transition(.opacity)
                .opacity(appeared ? 1 : 0)
                .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.26), value: appeared)
            }
        } else {
            VStack(spacing: 6) {
                ForEach(Array(quotes.enumerated()), id: \.element.id) { index, q in
                    StockListRow(quote: q, listIndex: index)
                }
            }
            Text("Fake money, real reps — zero risk. Tap any stock to start.")
                .font(EcilyDesign.Fonts.display(12, weight: .medium))
                .foregroundColor(textTertiary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, EcilyDesign.Spacing.sm)
                .opacity(appeared ? 1 : 0)
                .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.30), value: appeared)
        }
    }

    private var emptyHoldings: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.xyaxis.line")
                .font(EcilyDesign.Fonts.display(40))
                .foregroundColor(textTertiary)
            VStack(spacing: 6) {
                Text("NOTHING HERE YET")
                    .font(EcilyDesign.Fonts.display(13, weight: .bold))
                    .foregroundColor(textSecondary)
                    .tracking(1.2)
                Text("Pick your first stock. Fake money, real reps — zero risk.")
                    .font(EcilyDesign.Fonts.display(12, weight: .regular))
                    .foregroundColor(textTertiary)
                    .multilineTextAlignment(.center)
            }
            Button {
                onGoToDiscover()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                    Text("FIND A STOCK")
                        .font(EcilyDesign.Fonts.display(13, weight: .black))
                }
                .foregroundColor(Color(hex: "#050508"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .fill(EcilyDesign.Colors.wallStreetGreen)
                        .shadow(color: EcilyDesign.Colors.wallStreetGreen.opacity(0.35), radius: 10, y: 4)
                )
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 8)
        .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.24), value: appeared)
    }
}

// MARK: - Portfolio Chart Card

struct PortfolioChartCard: View {
    let holdings: [Portfolio.Holding]
    let totalValue: Double      // cash + invested (full account value)
    let cashBalance: Double     // cash only — added to chart points
    let startingValue: Double   // original starting balance for % calc
    let snapshots: [PortfolioSnapshot]
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @Namespace private var rangeNamespace

    @State private var selectedRange: ChartRange = .week
    @State private var chartPoints: [ChartPoint] = []
    @State private var isChartLoading = false
    @State private var draggedPoint: ChartPoint?
    @State private var dragRevertTask: Task<Void, Never>?
    @State private var scrubHaptic = UISelectionFeedbackGenerator()

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    private var firstClose: Double  { chartPoints.first?.close ?? startingValue }
    private var lastClose: Double   { chartPoints.last?.close ?? totalValue }
    // Header dollar: scrubbing → chart point; idle → full account value
    private var displayValue: Double { draggedPoint?.close ?? totalValue }
    // Header %: scrubbing → change from range start; idle → range-relative (or all-time for 5Y)
    private var changePct: Double {
        if let dp = draggedPoint {
            return firstClose > 0 ? ((dp.close - firstClose) / firstClose) * 100 : 0
        }
        // For non-5Y ranges with loaded chart data, show range-relative return
        if chartPoints.count >= 2 && selectedRange != .fiveYear {
            return firstClose > 0 ? ((lastClose - firstClose) / firstClose) * 100 : 0
        }
        return startingValue > 0 ? ((totalValue - startingValue) / startingValue) * 100 : 0
    }

    private var rangeLabel: String {
        switch selectedRange {
        case .day:        return "TODAY"
        case .week:       return "THIS WEEK"
        case .month:      return "THIS MONTH"
        case .threeMonth: return "3 MONTHS"
        case .year:       return "1 YEAR"
        case .fiveYear:   return "ALL TIME"
        }
    }
    private var isUp: Bool { changePct >= 0 }
    private var lineColor: Color { isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error }

    private var chartYMin: Double {
        let lo = chartPoints.min(by: { $0.close < $1.close })?.close ?? totalValue
        return min(lo, startingValue) * 0.97
    }
    private var chartYMax: Double {
        let hi = chartPoints.max(by: { $0.close < $1.close })?.close ?? totalValue
        return max(hi, startingValue) * 1.03
    }

    var body: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.md) {
            chartHeader
            if holdings.isEmpty {
                emptyChartState
            } else {
                chartCanvas
                    .frame(height: 210)
                rangePicker
            }
        }
        .padding(.top, EcilyDesign.Spacing.sm)
        .task { await doLoad() }
    }

    private var emptyChartState: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 24, weight: .regular))
                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.85))
                .frame(width: 56, height: 56)
                .background(Circle().fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.12)))
                .overlay(Circle().stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.25), lineWidth: 1))
            VStack(spacing: 4) {
                Text("Ready to grow")
                    .font(EcilyDesign.Fonts.display(16, weight: .bold))
                    .foregroundColor(textPrimary)
                Text("Buy your first stock — your performance charts here.")
                    .font(EcilyDesign.Fonts.display(12, weight: .medium))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 168)
        .padding(.horizontal, 16)
    }

    // MARK: Chart header

    @ViewBuilder
    private var chartHeader: some View {
        if let dp = draggedPoint {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(String(format: "$%.2f", dp.close))
                        .font(EcilyDesign.Fonts.display(28, weight: .bold))
                        .foregroundColor(textPrimary)
                        .contentTransition(.numericText())
                    Text(formatDate(dp.timestamp))
                        .font(EcilyDesign.Fonts.display(11, weight: .medium))
                        .foregroundColor(textSecondary)
                }
                Spacer()
            }
            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
        } else {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(EcilyFormat.currency(displayValue))
                        .font(EcilyDesign.Fonts.display(34, weight: .bold))
                        .foregroundColor(textPrimary)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.3, dampingFraction: 0.75), value: displayValue)
                    if holdings.isEmpty {
                        Text("BUYING POWER")
                            .font(EcilyDesign.Fonts.display(11, weight: .black)).tracking(1.6)
                            .foregroundColor(textSecondary)
                    } else {
                        HStack(spacing: 5) {
                            Image(systemName: isUp ? "arrow.up.right" : "arrow.down.right")
                                .font(EcilyDesign.Fonts.display(12, weight: .bold))
                            Text(String(format: "%@%.2f%%", isUp ? "+" : "", changePct))
                                .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                                .contentTransition(.numericText())
                            Text(rangeLabel)
                                .font(EcilyDesign.Fonts.display(11, weight: .medium))
                                .foregroundColor(textSecondary)
                        }
                        .foregroundColor(lineColor)
                    }
                }
                Spacer()
            }
            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
        }
    }

    // MARK: Chart canvas

    @ViewBuilder
    private var chartCanvas: some View {
        ZStack {
            if chartPoints.count >= 2 {
                Chart {
                    // $10K starting baseline — only visible when domain includes it
                    if chartYMin < AppConstants.startingPortfolioValue && AppConstants.startingPortfolioValue < chartYMax {
                        RuleMark(y: .value("Start", AppConstants.startingPortfolioValue))
                            .foregroundStyle(isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.10))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 5]))
                    }
                    ForEach(chartPoints) { pt in
                        LineMark(x: .value("T", pt.timestamp), y: .value("V", pt.close))
                            .foregroundStyle(lineColor)
                            .interpolationMethod(.catmullRom)
                            .lineStyle(StrokeStyle(lineWidth: 2.2, lineCap: .round))
                        AreaMark(x: .value("T", pt.timestamp), y: .value("V", pt.close))
                            .foregroundStyle(LinearGradient(
                                colors: [lineColor.opacity(0.18), Color.clear],
                                startPoint: .top, endPoint: .bottom))
                            .interpolationMethod(.catmullRom)
                    }
                    if let dp = draggedPoint {
                        RuleMark(x: .value("T", dp.timestamp))
                            .foregroundStyle(isDark ? Color.white.opacity(0.25) : Color.black.opacity(0.18))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        PointMark(x: .value("T", dp.timestamp), y: .value("V", dp.close))
                            .foregroundStyle(lineColor)
                            .symbolSize(72)
                    }
                }
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .chartYScale(domain: chartYMin...chartYMax)
                .chartPlotStyle { $0.background(Color.clear) }
                .chartOverlay { proxy in
                    GeometryReader { geo in
                        // Glowing current-price dot (matches the reference)
                        if draggedPoint == nil, let last = chartPoints.last,
                           let plotFrame = proxy.plotFrame,
                           let xPos = proxy.position(forX: last.timestamp),
                           let yPos = proxy.position(forY: last.close) {
                            let plot = geo[plotFrame]
                            LivePriceDot(color: lineColor, paused: isChartLoading)
                                .position(x: plot.origin.x + xPos, y: plot.origin.y + yPos)
                                .allowsHitTesting(false)
                        }
                        Rectangle().fill(Color.clear).contentShape(Rectangle())
                            .gesture(DragGesture(minimumDistance: 0)
                                .onChanged { v in scrub(at: v.location, proxy: proxy, geo: geo) }
                                .onEnded { _ in scheduleRevert() })
                    }
                }
                .shadow(color: lineColor.opacity(isDark ? 0.45 : 0.0), radius: 9, y: 1)
                .opacity(isChartLoading ? 0.45 : 1.0)
                .saturation(isChartLoading ? 0.6 : 1.0)
                .animation(.easeInOut(duration: 0.25), value: isChartLoading)
                .animation(.easeInOut(duration: 0.3), value: chartPoints.count)
            } else if !isChartLoading {
                VStack(spacing: 8) {
                    Image(systemName: "chart.line.flattrend.xyaxis")
                        .font(EcilyDesign.Fonts.display(24))
                        .foregroundColor(isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.10))
                    Text("AWAITING DATA")
                        .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                        .foregroundColor(textSecondary)
                        .tracking(1.2)
                }
            }
            if isChartLoading {
                // Old data stays rendered at full strength minus a gentle dim;
                // a quiet pulse bar replaces the spinner after 600ms.
                VStack {
                    Spacer()
                    ChartLoadingBar(color: lineColor)
                }
                .padding(.bottom, 6)
                .allowsHitTesting(false)
            }
        }
    }

    // MARK: Range picker — matchedGeometryEffect sliding pill

    private var rangePicker: some View {
        HStack(spacing: 2) {
            ForEach(ChartRange.allCases) { range in
                let isSel = range == selectedRange
                Button {
                    guard range != selectedRange else { return }
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.75)) {
                        selectedRange = range
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    triggerLoad()
                } label: {
                    ZStack {
                        if isSel {
                            Capsule()
                                .fill(EcilyDesign.Colors.wallStreetGreen)
                                .matchedGeometryEffect(id: "chartRangePill", in: rangeNamespace)
                        }
                        Text(range.rawValue)
                            .font(.system(size: 11, weight: isSel ? .black : .medium, design: .rounded))
                            .foregroundColor(
                                isSel
                                    ? Color(hex: "#050508")
                                    : (isDark ? Color.white.opacity(0.4) : Color(hex: "#1A1A1A").opacity(0.45))
                            )
                            .padding(.vertical, 7)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: Scrub / revert

    private func scrub(at location: CGPoint, proxy: ChartProxy, geo: GeometryProxy) {
        guard let plotFrame = proxy.plotFrame else { return }
        let plot = geo[plotFrame]
        let x = location.x - plot.origin.x
        guard x >= 0, x <= plot.size.width else { return }
        guard let date: Date = proxy.value(atX: x) else { return }
        let nearest = chartPoints.min(by: {
            abs($0.timestamp.timeIntervalSince(date)) < abs($1.timestamp.timeIntervalSince(date))
        })
        if let nearest = nearest, nearest.id != draggedPoint?.id {
            let previous = draggedPoint
            withAnimation(.spring(response: 0.2, dampingFraction: 0.75)) {
                draggedPoint = nearest
            }
            // Selection feedback — the Taptic Engine rate-limits it into discrete
            // ticks. Skip ticks when points sit closer than 4pt so dense ranges
            // tick at a perceivable cadence instead of a continuous buzz.
            if let prev = previous {
                if let newX = proxy.position(forX: nearest.timestamp),
                   let oldX = proxy.position(forX: prev.timestamp),
                   abs(newX - oldX) >= 4 {
                    scrubHaptic.selectionChanged()
                }
            } else {
                scrubHaptic.prepare()
                scrubHaptic.selectionChanged()
            }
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
            let pts = try await stockService.fetchPortfolioChart(holdings: holdings, cashBalance: cashBalance, range: selectedRange, snapshots: snapshots)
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

    private static let dateFormatters: [String: DateFormatter] = {
        var d = [String: DateFormatter]()
        for fmt in ["h:mm a", "EEE h:mm a", "MMM d", "MMM d, yyyy", "MMM yyyy"] {
            let f = DateFormatter()
            f.dateFormat = fmt
            d[fmt] = f
        }
        return d
    }()

    private func formatDate(_ date: Date) -> String {
        let format: String
        switch selectedRange {
        case .day:                format = "h:mm a"
        case .week:               format = "EEE h:mm a"
        case .month, .threeMonth: format = "MMM d"
        case .year:               format = "MMM d, yyyy"
        case .fiveYear:           format = "MMM yyyy"
        }
        return Self.dateFormatters[format]?.string(from: date) ?? ""
    }
}

// MARK: - Discover Tab

private struct DiscoverTab: View {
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
                .background(isDark ? Color(hex: "#0A0A0F") : EcilyDesign.Colors.lightBase)
            if searchText.isEmpty { browseList } else { searchList }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(EcilyDesign.Fonts.display(13, weight: .medium))
                .foregroundColor(textSecondary)
            TextField("", text: $searchText,
                      prompt: Text("SEARCH SYMBOL OR COMPANY")
                          .font(EcilyDesign.Fonts.display(12, weight: .medium))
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
        ScrollView {
            VStack(spacing: EcilyDesign.Spacing.md) {
                // Category pills first — teen opened this to browse stocks
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(discoverCategories, id: \.name) { cat in
                            categoryPill(cat.name)
                        }
                    }
                    .padding(.horizontal, EcilyDesign.Spacing.md)
                }
                .padding(.top, EcilyDesign.Spacing.sm)

                LazyVStack(spacing: 6) {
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
                .padding(.horizontal, EcilyDesign.Spacing.md)

                // Trending playlists from the community
                TrendingPlaylistsRow()
                    .padding(.top, EcilyDesign.Spacing.xs)

                // Market news — below the stocks so it doesn't block browsing
                MarketNewsFeed(query: "stock market finance investing")
                    .padding(.horizontal, EcilyDesign.Spacing.md)
                    .padding(.top, EcilyDesign.Spacing.sm)
            }
            .padding(.bottom, kTabBarInset)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var searchList: some View {
        ScrollView {
            LazyVStack(spacing: 6) {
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
                            .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                            .foregroundColor(textSecondary)
                            .tracking(0.8)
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
            withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                selectedCategory = name
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            ZStack {
                if isSel {
                    Capsule()
                        .fill(EcilyDesign.Colors.wallStreetGreen)
                        .matchedGeometryEffect(id: "categoryPill", in: categoryNamespace)
                } else {
                    Capsule()
                        .fill(isDark ? Color(hex: "#1A1A26") : Color(hex: "#F0EFEA"))
                }
                Text(name.uppercased())
                    .font(.system(size: 11, weight: isSel ? .bold : .semibold, design: .rounded))
                    .foregroundColor(
                        isSel
                            ? Color(hex: "#050508")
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

private struct WatchlistTab: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @State private var initialFetchDone = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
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
                .font(EcilyDesign.Fonts.display(12, weight: .bold))
                .foregroundColor(isDark ? Color.white.opacity(0.3) : Color(hex: "#1A1A1A").opacity(0.35))
                .tracking(1.2)
            Text("Tap the star on any stock to keep an eye on it here")
                .font(EcilyDesign.Fonts.display(12, weight: .regular))
                .foregroundColor(isDark ? Color.white.opacity(0.2) : Color(hex: "#1A1A1A").opacity(0.28))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 80)
    }
}

// MARK: - Reusable Row Components

private struct WatchlistStubRow: View {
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
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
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
                                .font(.system(size: 11, weight: .bold))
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
            .spring(response: 0.4, dampingFraction: 0.8).delay(Double(listIndex) * 0.04),
            value: appeared
        )
        .onAppear { appeared = true }
    }
}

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
            .font(.system(size: size * 0.4, weight: .black, design: .rounded))
            .foregroundColor(isDark ? .white.opacity(0.65) : Color(hex: "#1A1A1A").opacity(0.55))
    }
}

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
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                        .contentTransition(.numericText())
                    let up = holding.gainLoss >= 0
                    Text(String(format: "%@$%.2f", up ? "+" : "", holding.gainLoss))
                        .font(EcilyDesign.Fonts.display(11, weight: .semibold))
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
            .spring(response: 0.4, dampingFraction: 0.8).delay(Double(index) * 0.05),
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

private struct StockListRow: View {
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
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                        .contentTransition(.numericText())
                    Text(quote.changePercentString)
                        .font(EcilyDesign.Fonts.display(11, weight: .semibold))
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
            .spring(response: 0.4, dampingFraction: 0.8).delay(Double(listIndex) * 0.04),
            value: appeared
        )
        .onAppear { appeared = true }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            let watched = userVM.user?.watchlist.contains(quote.symbol) ?? false
            Button {
                Task { await userVM.toggleWatchlist(symbol: quote.symbol) }
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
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

private struct SearchResultRow: View {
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
            .spring(response: 0.4, dampingFraction: 0.8).delay(Double(listIndex) * 0.04),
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

// MARK: - Stock Detail Sheet

struct StockDetailSheet: View {
    /// Seeded by the presenter; optimistic opens pass a stale quote
    /// (`fetchedAt: .distantPast`) that the sheet refreshes live below.
    @State var quote: StockQuote
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @EnvironmentObject private var playlistService: PlaylistService

    @State private var showBuy            = false
    @State private var showSell           = false
    @State private var showAddToPlaylist  = false
    @State private var contentAppeared    = false
    @State private var showMore           = false

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    private var isWatched: Bool { userVM.user?.watchlist.contains(quote.symbol) ?? false }
    private var ownedShares: Double {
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
            BuyOrderSheet(quote: quote)
                .environmentObject(userVM)
                .environmentObject(stockService)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
                .presentationBackground(isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase)
        }
        .sheet(isPresented: $showSell) {
            SellOrderSheet(quote: quote)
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

    // MARK: Risk meter (educational volatility estimate)

    private var riskCard: some View {
        let risk = riskFraction(for: quote.symbol)
        let labels = ["Low", "Average", "Medium", "High"]
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("RISK")
                    .font(EcilyDesign.Fonts.display(11, weight: .black)).tracking(1.6)
                    .foregroundColor(textSecondary)
                Spacer()
                Text("\(Int(risk * 100))%")
                    .font(.system(size: 16, weight: .black, design: .monospaced))
                    .foregroundColor(riskColor(risk))
            }
            // Quiet two-layer bar — one tier color, no gauge clichés. The
            // percentage above carries the precise value.
            RiskBar(risk: risk, color: riskColor(risk))
            HStack(spacing: 0) {
                ForEach(Array(labels.enumerated()), id: \.offset) { idx, l in
                    Text(l)
                        .font(EcilyDesign.Fonts.display(9, weight: .semibold))
                        .foregroundColor(textSecondary)
                    if idx != labels.count - 1 { Spacer() }
                }
            }
        }
        .padding(EcilyDesign.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tradingCard(isDark))
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.md)
    }

    private func riskColor(_ r: Double) -> Color {
        if r < 0.4 { return EcilyDesign.Colors.wallStreetGreen }
        if r < 0.7 { return EcilyDesign.Colors.warning }
        return EcilyDesign.Colors.error
    }

    private func riskFraction(for symbol: String) -> Double {
        // Educational volatility estimate by sector — not investment advice.
        let sector = stockSectors[symbol]?.lowercased() ?? ""
        switch sector {
        case let s where s.contains("crypto"):                    return 0.92
        case let s where s.contains("tech") || s.contains("communication"): return 0.68
        case let s where s.contains("discretion"):                return 0.60
        case let s where s.contains("energy") || s.contains("industrial"): return 0.55
        case let s where s.contains("financ"):                    return 0.50
        case let s where s.contains("real estate"):               return 0.48
        case let s where s.contains("health"):                    return 0.45
        case let s where s.contains("staple") || s.contains("utilit"): return 0.28
        default:                                                  return 0.50
        }
    }

    // MARK: Price hero

    // MARK: Progressive disclosure — "More on {company}"

    @ViewBuilder
    private var moreDisclosure: some View {
        let firstName = quote.name.split(separator: " ").first.map(String.init) ?? quote.name
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) { showMore.toggle() }
                Haptics.tap()
            } label: {
                HStack {
                    Text(showMore ? "LESS" : "MORE ON \(firstName.uppercased())")
                        .font(EcilyDesign.Fonts.display(11, weight: .black)).tracking(1.4)
                        .foregroundColor(textSecondary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(textSecondary)
                        .rotationEffect(.degrees(showMore ? 180 : 0))
                }
                .padding(EcilyDesign.Spacing.md)
                .background(tradingCard(isDark))
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.top, EcilyDesign.Spacing.md)
            }
            .buttonStyle(SoftPressStyle())

            if showMore {
                VStack(spacing: 0) {
                    aboutCard
                    riskCard
                    StockNewsSection(symbol: quote.symbol, name: quote.name)
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(y: 8)),
                    removal: .opacity
                ))
            }
        }
    }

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
                                        isDark ? Color.white.opacity(0.14) : Color(hex: "#E8E6E0"), lineWidth: 1))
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

    // MARK: Information panel

    private var informationCard: some View {
        let holding = userVM.user?.portfolio.holdings.first(where: { $0.symbol == quote.symbol })
        let owned   = (holding?.shares ?? 0) > 0.0001
        return VStack(alignment: .leading, spacing: 0) {
            Text("INFORMATION")
                .font(EcilyDesign.Fonts.display(11, weight: .black)).tracking(1.4)
                .foregroundColor(textSecondary)
                .padding(.bottom, 12)

            if owned, let h = holding {
                let stake = portfolioStake(for: h)
                let bookValue = h.shares * h.avgBuyPrice
                infoRow("Stake in portfolio", String(format: "%.2f%%", stake), accent: true)
                infoDivider
                infoRow("Entry point", String(format: "$%.2f", h.avgBuyPrice))
                infoDivider
                infoRow("Book value", String(format: "$%.2f", bookValue))
                infoDivider
                let gl = h.gainLoss
                infoRow("Profit / loss",
                        String(format: "%@$%.2f", gl >= 0 ? "+" : "", gl),
                        valueColor: gl >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
            } else {
                infoRow("Previous close", String(format: "$%.2f", quote.previousClose))
                infoDivider
                infoRow("Today",
                        "\(quote.changeString) (\(quote.changePercentString))",
                        valueColor: quote.isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                if let sector = stockSectors[quote.symbol] {
                    infoDivider
                    infoRow("Sector", sector)
                }
            }
        }
        .padding(EcilyDesign.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tradingCard(isDark))
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.md)
    }

    private func portfolioStake(for h: Portfolio.Holding) -> Double {
        let total = userVM.user?.portfolio.totalValue ?? 0
        return total > 0 ? (h.currentValue / total) * 100 : 0
    }

    private func infoRow(_ label: String, _ value: String, accent: Bool = false, valueColor: Color? = nil) -> some View {
        HStack {
            Text(label)
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(isDark ? .white.opacity(0.62) : Color(hex: "#1A1A1A").opacity(0.6))
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .foregroundColor(valueColor ?? (accent ? EcilyDesign.Colors.wallStreetGreen : textPrimary))
                .contentTransition(.numericText())
        }
        .padding(.vertical, 11)
    }

    private var infoDivider: some View {
        Rectangle()
            .fill(isDark ? Color.white.opacity(0.06) : Color(hex: "#1A1A1A").opacity(0.06))
            .frame(height: 1)
    }

    // MARK: About card — logo, sector chip, teen description

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                SymbolBadge(symbol: quote.symbol, size: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text(quote.name)
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundColor(textPrimary)
                        .lineLimit(2)
                    if let sector = stockSectors[quote.symbol] {
                        Text(sector.uppercased())
                            .font(EcilyDesign.Fonts.display(9, weight: .black))
                            .foregroundColor(EcilyDesign.Colors.xpBlue)
                            .tracking(0.8)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(EcilyDesign.Colors.xpBlue.opacity(0.12)))
                    }
                }
                Spacer()
            }
            if let desc = stockDescriptions[quote.symbol] {
                Text(desc)
                    .font(EcilyDesign.Fonts.display(14, weight: .medium))
                    .foregroundColor(isDark ? .white.opacity(0.72) : Color(hex: "#1A1A1A").opacity(0.68))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(EcilyDesign.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tradingCard(isDark))
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.md)
    }

    // MARK: Key stats strip — prev close, today's change, day %

    private var statsCard: some View {
        let divider = isDark ? Color.white.opacity(0.08) : Color(hex: "#1A1A1A").opacity(0.08)
        let up = quote.change >= 0
        let changeColor = up ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
        return HStack(spacing: 0) {
            statCell(label: "PREV CLOSE", value: String(format: "$%.2f", quote.previousClose))
            Rectangle().fill(divider).frame(width: 1, height: 32)
            statCell(label: "TODAY",
                     value: String(format: "%@$%.2f", up ? "+" : "", quote.change),
                     color: changeColor)
            Rectangle().fill(divider).frame(width: 1, height: 32)
            statCell(label: "DAY %",
                     value: quote.changePercentString,
                     color: changeColor)
        }
        .padding(.vertical, 14)
        .background(tradingCard(isDark))
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.sm)
    }

    private func statCell(label: String, value: String, color: Color? = nil) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(EcilyDesign.Fonts.display(9, weight: .bold))
                .foregroundColor(textSecondary)
                .tracking(0.8)
            Text(value)
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(color ?? textPrimary)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    private var positionCard: some View {
        let holding = userVM.user?.portfolio.holdings.first(where: { $0.symbol == quote.symbol })
        return VStack(spacing: 0) {
            HStack {
                Text("OPEN POSITION")
                    .font(EcilyDesign.Fonts.display(10, weight: .bold))
                    .foregroundColor(textSecondary)
                    .tracking(1.2)
                Spacer()
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.top, EcilyDesign.Spacing.md)

            HStack(spacing: 0) {
                positionCell(label: "SHARES",    value: String(format: "%.4g", holding?.shares ?? 0))
                positionCell(label: "AVG COST",  value: String(format: "$%.2f", holding?.avgBuyPrice ?? 0))
                let gl = holding?.gainLoss ?? 0
                let up = gl >= 0
                positionCell(label: "PROFIT / LOSS",
                             value: String(format: "%@$%.2f", up ? "+" : "", gl),
                             valueColor: up ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.top, 8)
            .padding(.bottom, EcilyDesign.Spacing.md)
        }
        .background(tradingCard(isDark))
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.md)
    }

    private func positionCell(label: String, value: String, valueColor: Color? = nil) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(EcilyDesign.Fonts.display(9, weight: .bold))
                .foregroundColor(textSecondary)
                .tracking(0.6)
            Text(value)
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(valueColor ?? textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Ask Cily card — premium, fully wired via MainTabView observer

    private var askCilyCard: some View {
        Button {
            NotificationCenter.default.post(
                name: Notification.Name("AskCilyAboutStock"),
                object: nil,
                userInfo: ["symbol": quote.symbol, "name": quote.name]
            )
            dismiss()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(EcilyDesign.Colors.xpBlue.opacity(isDark ? 0.20 : 0.14))
                        .frame(width: 46, height: 46)
                    Image(systemName: "sparkles")
                        .font(EcilyDesign.Fonts.display(18, weight: .semibold))
                        .foregroundColor(EcilyDesign.Colors.xpBlue)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("ASK CILY ABOUT \(quote.symbol.replacingOccurrences(of: ".", with: "-"))")
                        .font(EcilyDesign.Fonts.display(13, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.xpBlue)
                        .tracking(0.5)
                    Text("What it is, why it moves, no jargon")
                        .font(EcilyDesign.Fonts.display(11, weight: .medium))
                        .foregroundColor(isDark ? .white.opacity(0.42) : Color(hex: "#1A1A1A").opacity(0.45))
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.xpBlue.opacity(0.55))
            }
            .padding(EcilyDesign.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .fill(EcilyDesign.Colors.xpBlue.opacity(isDark ? 0.08 : 0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                            .strokeBorder(EcilyDesign.Colors.xpBlue.opacity(0.28), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PressableButtonStyle())
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.lg)
    }

    // MARK: Trade bar — press-scale buttons

    private var tradeBar: some View {
        HStack(spacing: 12) {
            Button { showBuy = true } label: {
                Text("BUY \(quote.symbol)")
                    .font(EcilyDesign.Fonts.display(14, weight: .black))
                    .foregroundColor(Color(hex: "#050508"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        Capsule()
                            .fill(EcilyDesign.Colors.wallStreetGreen)
                            .shadow(color: EcilyDesign.Colors.wallStreetGreen.opacity(0.45), radius: 14, y: 5)
                    )
            }
            .buttonStyle(PressableButtonStyle())
            if ownedShares > 0.0001 {
                Button { showSell = true } label: {
                    Text("SELL \(quote.symbol)")
                        .font(EcilyDesign.Fonts.display(14, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(isDark ? Color.white.opacity(0.05) : Color.white)
                                .overlay(Capsule().strokeBorder(
                                    EcilyDesign.Colors.error.opacity(0.6), lineWidth: 1.5))
                        )
                }
                .buttonStyle(PressableButtonStyle())
            }
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.vertical, EcilyDesign.Spacing.sm)
        .background(
            (isDark ? Color(hex: "#0A0A0F") : EcilyDesign.Colors.lightBase)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(isDark ? Color(hex: "#1A1A26") : EcilyDesign.Colors.lightBorder)
                        .frame(height: 1)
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
    @Environment(\.colorScheme) private var colorScheme

    @State private var sharesText = ""
    @State private var dollarText = ""
    @State private var buyInDollars = true    // teens think in dollars, not shares
    @State private var confirming  = false
    @State private var isTrading   = false
    @State private var tradeError: String?
    @State private var tradeSuccess = false
    @State private var sectionAppeared = false
    @FocusState private var fieldFocused: Bool

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    // In dollar mode: shares = dollars ÷ price. In share mode: shares = typed value.
    private var dollars: Double     { Double(dollarText) ?? 0 }
    private var shares: Double      {
        buyInDollars ? dollars / max(quote.price, 0.01) : (Double(sharesText) ?? 0)
    }
    private var totalCost: Double   { shares * quote.price }
    private var buyingPower: Double { userVM.user?.portfolio.balance ?? 0 }
    private var canConfirm: Bool    { shares > 0 && totalCost <= buyingPower }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase).ignoresSafeArea()
                if tradeSuccess {
                    successOverlay
                } else {
                    VStack(spacing: 0) {
                        orderForm
                            .padding(.horizontal, EcilyDesign.Spacing.md)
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
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(textSecondary)
                }
                ToolbarItem(placement: .principal) {
                    Text("BUY \(quote.symbol)")
                        .font(EcilyDesign.Fonts.display(13, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                sectionAppeared = true
            }
        }
    }

    private var orderForm: some View {
        VStack(spacing: EcilyDesign.Spacing.lg) {
            // Section 1 — mode toggle + input
            VStack(spacing: EcilyDesign.Spacing.sm) {
                // $ / SHARES pill toggle
                HStack(spacing: 0) {
                    ForEach(["$  DOLLARS", "SH  SHARES"], id: \.self) { mode in
                        let isActive = (mode == "$  DOLLARS") == buyInDollars
                        Button {
                            guard isActive == false else { return }
                            withAnimation(.spring(response: 0.26, dampingFraction: 0.78)) {
                                buyInDollars = (mode == "$  DOLLARS")
                                // clear the other field when switching
                                sharesText = ""; dollarText = ""
                            }
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        } label: {
                            Text(mode)
                                .font(.system(size: 11, weight: isActive ? .black : .semibold, design: .rounded))
                                .foregroundColor(isActive ? Color(hex: "#050508") : textSecondary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 7)
                                .background(
                                    Capsule().fill(isActive ? EcilyDesign.Colors.wallStreetGreen : Color.clear)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(3)
                .background(Capsule().fill(isDark ? Color(hex: "#1A1A26") : Color(hex: "#EEECEA")))

                // Big input — adapts to mode
                if buyInDollars {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("$")
                            .font(EcilyDesign.Fonts.display(32, weight: .black))
                            .foregroundColor(dollars > 0 ? EcilyDesign.Colors.wallStreetGreen : textSecondary)
                        TextField("0", text: $dollarText)
                            .font(EcilyDesign.Fonts.display(52, weight: .black))
                            .foregroundColor(dollars > 0 ? textPrimary : textSecondary)
                            .tint(EcilyDesign.Colors.wallStreetGreen)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.center)
                            .focused($fieldFocused)
                    }
                    if shares > 0 {
                        Text(String(format: "≈ %.4g SHARES", shares))
                            .font(EcilyDesign.Fonts.display(12, weight: .bold))
                            .foregroundColor(canConfirm ? textSecondary : EcilyDesign.Colors.error)
                            .contentTransition(.numericText())
                            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
                    }
                } else {
                    TextField("0.000", text: $sharesText)
                        .font(EcilyDesign.Fonts.display(52, weight: .black))
                        .foregroundColor(shares > 0 ? textPrimary : textSecondary)
                        .tint(EcilyDesign.Colors.wallStreetGreen)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.center)
                        .focused($fieldFocused)
                    if shares > 0 {
                        Text(String(format: "TOTAL  $%.2f", totalCost))
                            .font(EcilyDesign.Fonts.display(13, weight: .bold))
                            .foregroundColor(canConfirm ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                            .contentTransition(.numericText())
                            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
                    }
                }
                if !canConfirm && (shares > 0) {
                    Text("Not enough buying power")
                        .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                        .foregroundColor(EcilyDesign.Colors.error)
                        .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
                }
            }
            .padding(.top, EcilyDesign.Spacing.xl)
            .opacity(sectionAppeared ? 1 : 0)
            .offset(y: sectionAppeared ? 0 : 8)
            .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.04), value: sectionAppeared)

            // Section 2 — quick amounts
            quickSharesRow
                .opacity(sectionAppeared ? 1 : 0)
                .offset(y: sectionAppeared ? 0 : 8)
                .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.10), value: sectionAppeared)

            // Section 3 — order detail
            VStack(spacing: 8) {
                orderDetailRow(label: "PRICE",            value: quote.priceString)
                orderDetailRow(label: "ESTIMATED TOTAL",  value: String(format: "$%.2f", totalCost))
                Divider()
                orderDetailRow(label: "BUYING POWER AFTER",
                               value: String(format: "$%.2f", buyingPower - totalCost),
                               valueColor: canConfirm ? textPrimary : EcilyDesign.Colors.error)
            }
            .padding(EcilyDesign.Spacing.md)
            .background(tradingCard(isDark))
            .opacity(sectionAppeared ? 1 : 0)
            .offset(y: sectionAppeared ? 0 : 8)
            .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.16), value: sectionAppeared)

            if let err = tradeError {
                Text(err)
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .multilineTextAlignment(.center)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
            }
        }
    }

    // Quick-amount chips — dollar values in $ mode, share counts in SH mode
    private var quickSharesRow: some View {
        HStack(spacing: EcilyDesign.Spacing.sm) {
            if buyInDollars {
                ForEach([10.0, 25.0, 50.0, 100.0], id: \.self) { amt in
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                            dollarText = amt == amt.rounded() ? String(Int(amt)) : String(amt)
                        }
                    } label: {
                        Text("$\(Int(amt))")
                            .font(EcilyDesign.Fonts.display(11, weight: .bold))
                            .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                        dollarText = String(format: "%.2f", buyingPower)
                    }
                } label: {
                    Text("MAX")
                        .font(EcilyDesign.Fonts.display(11, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.12)))
                }
                .buttonStyle(PressableButtonStyle())
            } else {
                ForEach([0.1, 0.5, 1.0, 5.0], id: \.self) { amt in
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                            sharesText = amt == amt.rounded() ? String(Int(amt)) : String(amt)
                        }
                    } label: {
                        Text(amt == amt.rounded() ? "\(Int(amt)) SH" : "\(amt) SH")
                            .font(EcilyDesign.Fonts.display(11, weight: .bold))
                            .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                Button {
                    let maxShares = buyingPower / max(quote.price, 0.01)
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                        sharesText = String(format: "%.3f", maxShares)
                    }
                } label: {
                    Text("MAX")
                        .font(EcilyDesign.Fonts.display(11, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.12)))
                }
                .buttonStyle(PressableButtonStyle())
            }
        }
    }

    private func orderDetailRow(label: String, value: String, valueColor: Color? = nil) -> some View {
        HStack {
            Text(label)
                .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                .foregroundColor(textSecondary)
            Spacer()
            Text(value)
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .foregroundColor(valueColor ?? textPrimary)
                .contentTransition(.numericText())
        }
    }

    private var bottomBar: some View {
        VStack(spacing: 12) {
            if confirming {
                VStack(spacing: 8) {
                    Text("CONFIRM ORDER")
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                        .foregroundColor(textSecondary)
                        .tracking(1)
                    Text("Buy \(String(format: "%.4g", shares)) shares of \(quote.symbol) for \(String(format: "$%.2f", totalCost))")
                        .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .multilineTextAlignment(.center)
                    HStack(spacing: 12) {
                        Button { withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { confirming = false } } label: {
                            Text("BACK")
                                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                                .foregroundColor(textSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    Capsule()
                                        .stroke(isDark ? Color(hex: "#2A2A3A") : Color(hex: "#E8E6E0"), lineWidth: 1)
                                )
                        }
                        .buttonStyle(PressableButtonStyle())
                        Button(action: executeBuy) {
                            ZStack {
                                if isTrading {
                                    ProgressView().tint(Color(hex: "#050508"))
                                } else {
                                    Text("EXECUTE BUY")
                                        .font(EcilyDesign.Fonts.display(13, weight: .black))
                                        .foregroundColor(Color(hex: "#050508"))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(EcilyDesign.Colors.wallStreetGreen)
                                    .shadow(color: EcilyDesign.Colors.wallStreetGreen.opacity(0.45), radius: 14, y: 5)
                            )
                        }
                        .buttonStyle(PressableButtonStyle())
                        .disabled(isTrading)
                    }
                }
                .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
            } else {
                Button {
                    guard canConfirm else { return }
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { confirming = true }
                } label: {
                    Text("REVIEW ORDER")
                        .font(EcilyDesign.Fonts.display(15, weight: .black))
                        .foregroundColor(Color(hex: "#050508"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(canConfirm ? EcilyDesign.Colors.wallStreetGreen : (isDark ? Color.white.opacity(0.15) : Color(hex: "#E8E6E0")))
                                .shadow(color: canConfirm ? EcilyDesign.Colors.wallStreetGreen.opacity(0.45) : .clear, radius: 14, y: 5)
                        )
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(!canConfirm)
            }
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.vertical, EcilyDesign.Spacing.sm)
        .animation(.spring(response: 0.3, dampingFraction: 0.85), value: confirming)
        .background(
            (isDark ? Color(hex: "#0A0A0F") : EcilyDesign.Colors.lightBase)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(isDark ? Color(hex: "#1A1A26") : EcilyDesign.Colors.lightBorder)
                        .frame(height: 1)
                }
        )
        .ignoresSafeArea(edges: .bottom)
    }

    private var successOverlay: some View {
        let green = EcilyDesign.Colors.wallStreetGreen
        return VStack(spacing: EcilyDesign.Spacing.lg) {
            Spacer()
            // Check ring — springs in from small, with a pulsing halo
            ZStack {
                Circle().fill(green.opacity(0.10)).frame(width: 116, height: 116)
                Circle().stroke(green.opacity(0.28), lineWidth: 2).frame(width: 116, height: 116)
                    .scaleEffect(tradeSuccess ? 1.0 : 0.7)
                    .opacity(tradeSuccess ? 1 : 0)
                SymbolBadge(symbol: quote.symbol, size: 64, circular: true)
                    .scaleEffect(tradeSuccess ? 1 : 0.5)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 30, weight: .black))
                    .foregroundColor(green)
                    .background(Circle().fill(isDark ? Color(hex: "#050508") : .white).frame(width: 26, height: 26))
                    .offset(x: 24, y: 24)
                    .scaleEffect(tradeSuccess ? 1 : 0.2)
            }
            .animation(EcilyMotion.cinematic, value: tradeSuccess)

            VStack(spacing: 6) {
                Text("You own \(quote.name)")
                    .font(EcilyDesign.Fonts.display(24, weight: .black))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                Text("Fake money, real reps. That's a piece of a real company.")
                    .font(EcilyDesign.Fonts.display(13, weight: .medium))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, EcilyDesign.Spacing.xl)

            // Position summary — numbers roll up into place
            HStack(spacing: 0) {
                VStack(spacing: 5) {
                    Text("SHARES").font(EcilyDesign.Fonts.display(10, weight: .black)).tracking(1).foregroundColor(textSecondary)
                    RollingNumber(value: shares,
                                  font: .system(size: 22, weight: .bold, design: .monospaced),
                                  color: textPrimary,
                                  format: { EcilyFormat.trimShares($0) })
                }
                .frame(maxWidth: .infinity)
                Rectangle().fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.08)).frame(width: 1, height: 30)
                VStack(spacing: 5) {
                    Text("INVESTED").font(EcilyDesign.Fonts.display(10, weight: .black)).tracking(1).foregroundColor(textSecondary)
                    RollingNumber(value: totalCost,
                                  font: .system(size: 22, weight: .bold, design: .monospaced),
                                  color: green,
                                  format: { String(format: "$%.2f", $0) })
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.vertical, EcilyDesign.Spacing.md)
            .background(tradingCard(isDark))
            .padding(.horizontal, EcilyDesign.Spacing.xl)
            .opacity(tradeSuccess ? 1 : 0)
            .offset(y: tradeSuccess ? 0 : 10)
            .animation(EcilyMotion.flow.delay(0.18), value: tradeSuccess)

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .offset(y: 10)),
            removal: .opacity
        ))
    }

    private func executeBuy() {
        isTrading = true
        tradeError = nil
        Haptics.medium()
        Task {
            do {
                // Fetch a live price immediately before executing so the
                // transaction uses a fresh quote, not a potentially stale one.
                let liveQuote = try await stockService.fetchQuote(symbol: quote.symbol)
                try await userVM.portfolioBuy(symbol: liveQuote.symbol, shares: shares, price: liveQuote.price)
                EcilyEvent.tradePlaced(symbol: liveQuote.symbol, action: "buy", shares: shares)
                // Calm "order filled" confirmation — checkmark + success haptic.
                // No confetti: trading is a tool to practice, not a win to celebrate.
                await MainActor.run {
                    withAnimation(EcilyMotion.cinematic) { tradeSuccess = true }
                    Haptics.success()
                }
                try? await Task.sleep(nanoseconds: 2_600_000_000)
                dismiss()
            } catch {
                await MainActor.run {
                    withAnimation { tradeError = TradeError.friendlyMessage(error) }
                    confirming = false
                    Haptics.error()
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
    @Environment(\.colorScheme) private var colorScheme

    @State private var sharesText = ""
    @State private var confirming  = false
    @State private var isTrading   = false
    @State private var tradeError: String?
    @State private var tradeSuccess = false
    @State private var sectionAppeared = false
    @FocusState private var fieldFocused: Bool

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    private var shares: Double      { Double(sharesText) ?? 0 }
    private var proceeds: Double    { shares * quote.price }
    private var ownedShares: Double {
        userVM.user?.portfolio.holdings.first(where: { $0.symbol == quote.symbol })?.shares ?? 0
    }
    private var canConfirm: Bool { shares > 0 && shares <= ownedShares }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase).ignoresSafeArea()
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
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(textSecondary)
                }
                ToolbarItem(placement: .principal) {
                    Text("SELL \(quote.symbol)")
                        .font(EcilyDesign.Fonts.display(13, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.error)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                sectionAppeared = true
            }
        }
    }

    private var orderForm: some View {
        VStack(spacing: EcilyDesign.Spacing.lg) {
            VStack(spacing: EcilyDesign.Spacing.sm) {
                Text("SHARES TO SELL")
                    .font(EcilyDesign.Fonts.display(10, weight: .bold))
                    .foregroundColor(textSecondary)
                    .tracking(1.2)
                TextField("0.000", text: $sharesText)
                    .font(EcilyDesign.Fonts.display(52, weight: .black))
                    .foregroundColor(shares > 0 ? textPrimary : textSecondary)
                    .tint(EcilyDesign.Colors.error)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .focused($fieldFocused)
                if shares > 0 {
                    Text(String(format: "PROCEEDS  $%.2f", proceeds))
                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                        .foregroundColor(canConfirm ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                        .contentTransition(.numericText())
                        .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
                }
            }
            .padding(.top, EcilyDesign.Spacing.xl)
            .opacity(sectionAppeared ? 1 : 0)
            .offset(y: sectionAppeared ? 0 : 8)
            .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.04), value: sectionAppeared)

            HStack(spacing: EcilyDesign.Spacing.sm) {
                ForEach([0.25, 0.5, 0.75], id: \.self) { pct in
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                            sharesText = String(format: "%.3f", ownedShares * pct)
                        }
                    } label: {
                        Text("\(Int(pct * 100))%")
                            .font(EcilyDesign.Fonts.display(12, weight: .bold))
                            .foregroundColor(EcilyDesign.Colors.error)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .stroke(EcilyDesign.Colors.error.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                        sharesText = String(format: "%.3f", ownedShares)
                    }
                } label: {
                    Text("ALL")
                        .font(EcilyDesign.Fonts.display(12, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.error)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(EcilyDesign.Colors.error.opacity(0.12)))
                }
                .buttonStyle(PressableButtonStyle())
            }
            .opacity(sectionAppeared ? 1 : 0)
            .offset(y: sectionAppeared ? 0 : 8)
            .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.10), value: sectionAppeared)

            VStack(spacing: 8) {
                orderDetailRow(label: "OWNED",                value: String(format: "%.4g SHS", ownedShares))
                orderDetailRow(label: "MARKET PRICE",         value: quote.priceString)
                orderDetailRow(label: "ESTIMATED PROCEEDS",   value: String(format: "$%.2f", proceeds))
            }
            .padding(EcilyDesign.Spacing.md)
            .background(tradingCard(isDark))
            .opacity(sectionAppeared ? 1 : 0)
            .offset(y: sectionAppeared ? 0 : 8)
            .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.16), value: sectionAppeared)

            if let err = tradeError {
                Text(err)
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .multilineTextAlignment(.center)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
            }
        }
    }

    private func orderDetailRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                .foregroundColor(textSecondary)
            Spacer()
            Text(value)
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .foregroundColor(textPrimary)
                .contentTransition(.numericText())
        }
    }

    private var bottomBar: some View {
        VStack(spacing: 12) {
            if confirming {
                VStack(spacing: 8) {
                    Text("CONFIRM SELL ORDER")
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                        .foregroundColor(textSecondary)
                        .tracking(1)
                    Text("Sell \(sharesText) shares of \(quote.symbol) at market")
                        .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .multilineTextAlignment(.center)
                    HStack(spacing: 12) {
                        Button { withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { confirming = false } } label: {
                            Text("BACK")
                                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                                .foregroundColor(textSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    Capsule()
                                        .stroke(isDark ? Color(hex: "#2A2A3A") : Color(hex: "#E8E6E0"), lineWidth: 1)
                                )
                        }
                        .buttonStyle(PressableButtonStyle())
                        Button(action: executeSell) {
                            ZStack {
                                if isTrading {
                                    ProgressView().tint(.white)
                                } else {
                                    Text("EXECUTE SELL")
                                        .font(EcilyDesign.Fonts.display(13, weight: .black))
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(EcilyDesign.Colors.error)
                                    .shadow(color: EcilyDesign.Colors.error.opacity(0.45), radius: 14, y: 5)
                            )
                        }
                        .buttonStyle(PressableButtonStyle())
                        .disabled(isTrading)
                    }
                }
                .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
            } else {
                Button {
                    guard canConfirm else { return }
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { confirming = true }
                } label: {
                    Text("REVIEW SELL ORDER")
                        .font(EcilyDesign.Fonts.display(15, weight: .black))
                        .foregroundColor(canConfirm ? .white : (isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35)))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(canConfirm ? EcilyDesign.Colors.error : (isDark ? Color.white.opacity(0.12) : Color(hex: "#E8E6E0")))
                                .shadow(color: canConfirm ? EcilyDesign.Colors.error.opacity(0.45) : .clear, radius: 14, y: 5)
                        )
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(!canConfirm)
            }
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.vertical, EcilyDesign.Spacing.sm)
        .animation(.spring(response: 0.3, dampingFraction: 0.85), value: confirming)
        .background(
            (isDark ? Color(hex: "#0A0A0F") : EcilyDesign.Colors.lightBase)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(isDark ? Color(hex: "#1A1A26") : EcilyDesign.Colors.lightBorder)
                        .frame(height: 1)
                }
        )
        .ignoresSafeArea(edges: .bottom)
    }

    // Mirrors the buy overlay structure exactly — same ring, badge, rolling
    // numbers. The sell moment is not a cheaper sibling of the buy moment.
    private var successOverlay: some View {
        let green = EcilyDesign.Colors.wallStreetGreen
        return VStack(spacing: EcilyDesign.Spacing.lg) {
            Spacer()
            ZStack {
                Circle().fill(green.opacity(0.10)).frame(width: 116, height: 116)
                Circle().stroke(green.opacity(0.28), lineWidth: 2).frame(width: 116, height: 116)
                    .scaleEffect(tradeSuccess ? 1.0 : 0.7)
                    .opacity(tradeSuccess ? 1 : 0)
                SymbolBadge(symbol: quote.symbol, size: 64, circular: true)
                    .scaleEffect(tradeSuccess ? 1 : 0.5)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 30, weight: .black))
                    .foregroundColor(green)
                    .background(Circle().fill(isDark ? Color(hex: "#050508") : .white).frame(width: 26, height: 26))
                    .offset(x: 24, y: 24)
                    .scaleEffect(tradeSuccess ? 1 : 0.2)
            }
            .animation(EcilyMotion.cinematic, value: tradeSuccess)

            VStack(spacing: 6) {
                Text("Sold \(quote.name)")
                    .font(EcilyDesign.Fonts.display(24, weight: .black))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                Text("Proceeds are back in your buying power.")
                    .font(EcilyDesign.Fonts.display(13, weight: .medium))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, EcilyDesign.Spacing.xl)

            // Proceeds summary — numbers roll up into place
            HStack(spacing: 0) {
                VStack(spacing: 5) {
                    Text("SHARES SOLD").font(EcilyDesign.Fonts.display(10, weight: .black)).tracking(1).foregroundColor(textSecondary)
                    RollingNumber(value: shares,
                                  font: .system(size: 22, weight: .bold, design: .monospaced),
                                  color: textPrimary,
                                  format: { EcilyFormat.trimShares($0) })
                }
                .frame(maxWidth: .infinity)
                Rectangle().fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.08)).frame(width: 1, height: 30)
                VStack(spacing: 5) {
                    Text("PROCEEDS").font(EcilyDesign.Fonts.display(10, weight: .black)).tracking(1).foregroundColor(textSecondary)
                    RollingNumber(value: proceeds,
                                  font: .system(size: 22, weight: .bold, design: .monospaced),
                                  color: green,
                                  format: { String(format: "$%.2f", $0) })
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.vertical, EcilyDesign.Spacing.md)
            .background(tradingCard(isDark))
            .padding(.horizontal, EcilyDesign.Spacing.xl)
            .opacity(tradeSuccess ? 1 : 0)
            .offset(y: tradeSuccess ? 0 : 10)
            .animation(EcilyMotion.flow.delay(0.18), value: tradeSuccess)

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .offset(y: 10)),
            removal: .opacity
        ))
    }

    private func executeSell() {
        isTrading = true
        tradeError = nil
        Haptics.medium()
        Task {
            do {
                let liveQuote = try await stockService.fetchQuote(symbol: quote.symbol)
                try await userVM.portfolioSell(symbol: liveQuote.symbol, shares: shares, price: liveQuote.price)
                EcilyEvent.tradePlaced(symbol: liveQuote.symbol, action: "sell", shares: shares)
                // Calm "order filled" confirmation — checkmark + success haptic.
                // No confetti: trading is a tool to practice, not a win to celebrate.
                await MainActor.run {
                    withAnimation(EcilyMotion.cinematic) { tradeSuccess = true }
                    Haptics.success()
                }
                try? await Task.sleep(nanoseconds: 2_600_000_000)
                dismiss()
            } catch {
                await MainActor.run {
                    withAnimation { tradeError = TradeError.friendlyMessage(error) }
                    confirming = false
                    Haptics.error()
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
    @Environment(\.colorScheme) private var colorScheme
    @Namespace private var rangeNamespace

    enum ChartStyle { case line, candle }

    @State private var selectedRange: ChartRange = .day
    @State private var chartPoints: [ChartPoint] = []
    @State private var isChartLoading = false
    @State private var draggedPoint: ChartPoint?
    @State private var dragRevertTask: Task<Void, Never>?
    @State private var scrubHaptic = UISelectionFeedbackGenerator()
    @State private var chartStyle: ChartStyle = .line
    @State private var chartError: String?

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    private var firstClose: Double  { chartPoints.first?.close ?? 0 }
    private var lastClose: Double   { chartPoints.last?.close ?? 0 }
    private var change: Double      { lastClose - firstClose }
    private var changePct: Double   { firstClose > 0 ? (change / firstClose) * 100 : 0 }
    private var rangeIsUp: Bool     { change >= 0 }
    private var lineColor: Color    { rangeIsUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error }

    private var hasOHLC: Bool { chartPoints.contains { $0.hasOHLC } }
    private var showCandles: Bool { chartStyle == .candle && hasOHLC }
    private var candleWidth: CGFloat {
        guard chartPoints.count > 0 else { return 5 }
        return max(2, min(7, 320 / CGFloat(chartPoints.count)))
    }
    private func candleColor(_ pt: ChartPoint) -> Color {
        (pt.close >= (pt.open ?? pt.close)) ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
    }

    // Y-axis domain — spans the full move; uses high/low extremes in candle mode.
    // Frame the price action tightly — pad relative to the actual range, not the
    // absolute price, so a $5 day on a $200 stock fills the card instead of squishing.
    private var dataLo: Double {
        showCandles ? (chartPoints.compactMap(\.low).min() ?? lastClose)
                    : (chartPoints.map(\.close).min() ?? lastClose)
    }
    private var dataHi: Double {
        showCandles ? (chartPoints.compactMap(\.high).max() ?? lastClose)
                    : (chartPoints.map(\.close).max() ?? lastClose)
    }
    private var chartYMin: Double { dataLo - max((dataHi - dataLo) * 0.16, 0.01) }
    private var chartYMax: Double { dataHi + max((dataHi - dataLo) * 0.16, 0.01) }

    var body: some View {
        VStack(spacing: EcilyDesign.Spacing.sm) {
            chartHeader
            chartCanvas
                .frame(height: 210)
            rangePicker
        }
        .padding(EcilyDesign.Spacing.md)
        .background(tradingCard(isDark))
        .clipShape(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous))
        .compositingGroup()
        .task { await doLoad() }
    }

    @ViewBuilder
    private var chartHeader: some View {
        if let dp = draggedPoint {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(String(format: "$%.2f", dp.close))
                        .font(EcilyDesign.Fonts.display(22, weight: .bold))
                        .foregroundColor(textPrimary)
                        .contentTransition(.numericText())
                    Text(formatDate(dp.timestamp))
                        .font(EcilyDesign.Fonts.display(10, weight: .medium))
                        .foregroundColor(textSecondary)
                }
                Spacer()
                Image(systemName: "hand.draw")
                    .font(EcilyDesign.Fonts.display(12))
                    .foregroundColor(textSecondary)
            }
            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
        } else if chartPoints.count >= 2 {
            // No duplicate price — the hero already owns that. Just the range move + toggle.
            HStack {
                HStack(spacing: 5) {
                    Image(systemName: rangeIsUp ? "arrow.up.right" : "arrow.down.right")
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    Text(String(format: "%@%.2f%%", rangeIsUp ? "+" : "", changePct))
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .contentTransition(.numericText())
                    Text(selectedRange.rawValue)
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                        .foregroundColor(textSecondary)
                }
                .foregroundColor(lineColor)
                Spacer()
                if hasOHLC { styleToggle }
            }
            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
        }
    }

    // Line / candle toggle — both render the same real Yahoo OHLC data.
    private var styleToggle: some View {
        HStack(spacing: 0) {
            ForEach([(ChartStyle.line, "chart.xyaxis.line"), (ChartStyle.candle, "chart.bar.fill")], id: \.1) { style, icon in
                let sel = chartStyle == style
                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) { chartStyle = style }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    Image(systemName: icon)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(sel ? Color(hex: "#050508") : textSecondary)
                        .frame(width: 30, height: 26)
                        .background(
                            ZStack {
                                if sel {
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .fill(EcilyDesign.Colors.wallStreetGreen)
                                        .matchedGeometryEffect(id: "styleToggle", in: rangeNamespace)
                                }
                            }
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .background(RoundedRectangle(cornerRadius: 9, style: .continuous)
            .fill(isDark ? Color.white.opacity(0.05) : Color(hex: "#F0EFEA")))
    }

    @ViewBuilder
    private var chartCanvas: some View {
        ZStack {
            if chartPoints.count >= 2 {
                Chart {
                    if showCandles {
                        ForEach(chartPoints) { pt in
                            if let o = pt.open, let h = pt.high, let l = pt.low {
                                RuleMark(x: .value("T", pt.timestamp),
                                         yStart: .value("Low", l), yEnd: .value("High", h))
                                    .foregroundStyle(candleColor(pt).opacity(0.85))
                                    .lineStyle(StrokeStyle(lineWidth: 1.1))
                                RectangleMark(x: .value("T", pt.timestamp),
                                              yStart: .value("Open", o), yEnd: .value("Close", pt.close),
                                              width: .fixed(candleWidth))
                                    .foregroundStyle(candleColor(pt))
                                    .cornerRadius(1)
                            }
                        }
                    } else {
                        ForEach(chartPoints) { pt in
                            LineMark(x: .value("T", pt.timestamp), y: .value("V", pt.close))
                                .foregroundStyle(lineColor)
                                .interpolationMethod(.catmullRom)
                                .lineStyle(StrokeStyle(lineWidth: 2.6, lineCap: .round))
                            AreaMark(x: .value("T", pt.timestamp), y: .value("V", pt.close))
                                .foregroundStyle(LinearGradient(
                                    colors: [lineColor.opacity(isDark ? 0.22 : 0.12),
                                             lineColor.opacity(0.02),
                                             Color.clear],
                                    startPoint: .top, endPoint: .bottom))
                                .interpolationMethod(.catmullRom)
                        }
                    }
                    if let dp = draggedPoint {
                        RuleMark(x: .value("T", dp.timestamp))
                            .foregroundStyle(isDark ? Color.white.opacity(0.25) : Color.black.opacity(0.15))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        if !showCandles {
                            PointMark(x: .value("T", dp.timestamp), y: .value("V", dp.close))
                                .foregroundStyle(lineColor)
                                .symbolSize(72)
                        }
                    }
                }
                .chartXAxis(.hidden)
                .chartYScale(domain: chartYMin...chartYMax)
                .chartYAxis {
                    AxisMarks(position: .leading, values: .automatic(desiredCount: 2)) { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                            .foregroundStyle(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                        AxisValueLabel {
                            if let v = value.as(Double.self) {
                                Text(EcilyFormat.currency(v, compact: true))
                                    .font(EcilyDesign.Fonts.display(9, weight: .medium))
                                    .foregroundColor(textSecondary)
                            }
                        }
                    }
                }
                .chartPlotStyle { $0.background(Color.clear) }
                .chartOverlay { proxy in
                    GeometryReader { geo in
                        // Glowing current-price dot — line mode only (candles have their own marks)
                        if draggedPoint == nil, !showCandles, let last = chartPoints.last,
                           let plotFrame = proxy.plotFrame,
                           let xPos = proxy.position(forX: last.timestamp),
                           let yPos = proxy.position(forY: last.close) {
                            let plot = geo[plotFrame]
                            LivePriceDot(color: lineColor, paused: isChartLoading)
                                .position(x: plot.origin.x + xPos, y: plot.origin.y + yPos)
                                .allowsHitTesting(false)
                        }
                        Rectangle().fill(Color.clear).contentShape(Rectangle())
                            .gesture(DragGesture(minimumDistance: 0)
                                .onChanged { v in scrub(at: v.location, proxy: proxy, geo: geo) }
                                .onEnded { _ in scheduleRevert() })
                    }
                }
                .shadow(color: showCandles ? .clear : lineColor.opacity(isDark ? 0.45 : 0.0), radius: 9, y: 1)
                .opacity(isChartLoading ? 0.45 : 1.0)
                .saturation(isChartLoading ? 0.6 : 1.0)
                .animation(.easeInOut(duration: 0.25), value: isChartLoading)
            } else if !isChartLoading {
                if let error = chartError {
                    // Failed load — inline error, tap anywhere to retry.
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        triggerLoad()
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: "wifi.exclamationmark")
                                .font(EcilyDesign.Fonts.display(24))
                                .foregroundColor(EcilyDesign.Colors.error.opacity(0.75))
                            Text(error)
                                .font(EcilyDesign.Fonts.display(11, weight: .medium))
                                .foregroundColor(textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, EcilyDesign.Spacing.lg)
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.clockwise")
                                    .font(EcilyDesign.Fonts.display(9, weight: .bold))
                                Text("TAP TO RETRY")
                                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                                    .tracking(1.2)
                            }
                            .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                            .padding(.top, 2)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .transition(.opacity)
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "chart.line.flattrend.xyaxis")
                            .font(EcilyDesign.Fonts.display(28))
                            .foregroundColor(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.08))
                        Text("AWAITING MARKET DATA")
                            .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                            .foregroundColor(textSecondary)
                            .tracking(1.2)
                    }
                }
            }
            if isChartLoading {
                // Quiet pulse bar after 600ms — never a spinner over a live chart.
                VStack {
                    Spacer()
                    ChartLoadingBar(color: lineColor)
                }
                .padding(.bottom, 6)
                .allowsHitTesting(false)
            }
        }
    }

    private var rangePicker: some View {
        HStack(spacing: 2) {
            ForEach(ChartRange.allCases) { range in
                let isSel = range == selectedRange
                Button {
                    guard range != selectedRange else { return }
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.75)) {
                        selectedRange = range
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    triggerLoad()
                } label: {
                    ZStack {
                        if isSel {
                            Capsule()
                                .fill(EcilyDesign.Colors.wallStreetGreen)
                                .matchedGeometryEffect(id: "symbolRangePill", in: rangeNamespace)
                        }
                        Text(range.rawValue)
                            .font(.system(size: 11, weight: isSel ? .black : .medium, design: .rounded))
                            .foregroundColor(
                                isSel
                                    ? Color(hex: "#050508")
                                    : (isDark ? Color.white.opacity(0.4) : Color(hex: "#1A1A1A").opacity(0.45))
                            )
                            .padding(.vertical, 7)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func scrub(at location: CGPoint, proxy: ChartProxy, geo: GeometryProxy) {
        guard let plotFrame = proxy.plotFrame else { return }
        let plot = geo[plotFrame]
        let x = location.x - plot.origin.x
        guard x >= 0, x <= plot.size.width else { return }
        guard let date: Date = proxy.value(atX: x) else { return }
        let nearest = chartPoints.min(by: {
            abs($0.timestamp.timeIntervalSince(date)) < abs($1.timestamp.timeIntervalSince(date))
        })
        if let nearest = nearest, nearest.id != draggedPoint?.id {
            let previous = draggedPoint
            withAnimation(.spring(response: 0.2, dampingFraction: 0.75)) {
                draggedPoint = nearest
            }
            // Selection feedback — the Taptic Engine rate-limits it into discrete
            // ticks. Skip ticks when points sit closer than 4pt so dense ranges
            // tick at a perceivable cadence instead of a continuous buzz.
            if let prev = previous {
                if let newX = proxy.position(forX: nearest.timestamp),
                   let oldX = proxy.position(forX: prev.timestamp),
                   abs(newX - oldX) >= 4 {
                    scrubHaptic.selectionChanged()
                }
            } else {
                scrubHaptic.prepare()
                scrubHaptic.selectionChanged()
            }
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
                    chartError = nil
                    draggedPoint = nil
                }
            }
        } catch {
            // Surface the failure inline with tap-to-retry — never a silent blank chart.
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.25)) {
                    chartPoints = []
                    chartError = (error as? StockError)?.errorDescription
                        ?? "Couldn't load the chart — check your connection."
                }
            }
        }
    }

    private static let dateFormatters: [String: DateFormatter] = {
        var d = [String: DateFormatter]()
        for fmt in ["h:mm a", "EEE h:mm a", "MMM d", "MMM d, yyyy", "MMM yyyy"] {
            let f = DateFormatter()
            f.dateFormat = fmt
            d[fmt] = f
        }
        return d
    }()

    private func formatDate(_ date: Date) -> String {
        let format: String
        switch selectedRange {
        case .day:                format = "h:mm a"
        case .week:               format = "EEE h:mm a"
        case .month, .threeMonth: format = "MMM d"
        case .year:               format = "MMM d, yyyy"
        case .fiveYear:           format = "MMM yyyy"
        }
        return Self.dateFormatters[format]?.string(from: date) ?? ""
    }
}
