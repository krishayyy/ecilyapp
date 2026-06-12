//
//  TradingView.swift
//  ecily
//
//  Bloomberg Terminal x Robinhood — premium paper trading interface.
//  Design: Emil Kowalski spring-first philosophy applied to SwiftUI.
//
//  This file is the tab shell only. The surface is split across:
//    TradingComponents.swift   — shared card chrome, skeletons, indicators
//    TradingRows.swift         — SymbolBadge + list row components
//    TradingPortfolioTab.swift — Portfolio tab
//    PortfolioChartCard.swift  — whole-account performance chart
//    TradingDiscoverTab.swift  — Discover + Watchlist tabs
//    StockDetailSheet.swift    — stock detail (+ Sections file)
//    TradeOrderSheet.swift     — unified buy/sell order flow
//    SymbolChartCard.swift     — single-symbol chart

import SwiftUI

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
                                .font(EcilyDesign.Typography.caption(isSelected ? .bold : .medium))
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
