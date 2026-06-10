//
//  MainTabView.swift
//  ecily

import SwiftUI

enum AppTab: Int, CaseIterable {
    case home, worlds, trade, coach, save

    var icon: String {
        switch self {
        case .home:   return "house.fill"
        case .worlds: return "globe"
        case .trade:  return "chart.line.uptrend.xyaxis"
        case .coach:  return "bubble.left.and.bubble.right.fill"
        case .save:   return "leaf.fill"
        }
    }

    var label: String {
        switch self {
        case .home:   return "Home"
        case .worlds: return "Worlds"
        case .trade:  return "Trade"
        case .coach:  return "Cily"
        case .save:   return "Stash"
        }
    }

    var accentColor: Color {
        switch self {
        case .home:   return EcilyDesign.Colors.gold
        case .worlds: return EcilyDesign.Colors.xpBlue
        case .trade:  return EcilyDesign.Colors.wallStreetGreen
        case .coach:  return EcilyDesign.Colors.periwinkle
        case .save:   return Color(hex: "#5EA88A")
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var authVM: AuthViewModel
    @EnvironmentObject private var networkMonitor: NetworkMonitor
    @EnvironmentObject private var groq: GroqService
    @State private var selectedTab: AppTab = .home
    @State private var tabBarAppeared = false
    @AppStorage("hasSeenTour") private var hasSeenTour = false
    @AppStorage("hasSeenCoachIntro") private var hasSeenCoachIntro = false
    @State private var showTour = false
    @State private var tourStep = 0
    /// Pending question injected into AICoachView when user taps "Ask Cily" on a stock
    @State private var pendingCilyMessage: String?

    private let tourMessages = [
        "Welcome to Ecily! Learn personal finance through fun bite-sized lessons.",
        "Ask Cily anything about money — your AI coach is always here.",
        "Trade stocks with paper money and climb the leaderboard. Zero real risk!"
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            ZStack {
                switch selectedTab {
                case .home:   HomeView(selectedTab: $selectedTab)
                case .worlds: WorldsView()
                case .trade:  TradingView()
                case .coach:  AICoachView(pendingMessage: $pendingCilyMessage)
                case .save:   SaveView()
                }
            }
            .transition(.asymmetric(
                insertion: .opacity.combined(with: .scale(scale: 0.985, anchor: .center)),
                removal: .opacity
            ))
            .animation(.easeOut(duration: 0.22), value: selectedTab)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            FloatingTabBar(selectedTab: $selectedTab)
                .offset(y: tabBarAppeared ? 0 : 120)
                .opacity(tabBarAppeared ? 1 : 0)

                if !networkMonitor.isConnected {
                    VStack {
                        HStack(spacing: 8) {
                            Image(systemName: "wifi.slash")
                                .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                            Text("No internet connection")
                                .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(EcilyDesign.Colors.error))
                        .padding(.top, 56)
                        Spacer()
                    }
                    .zIndex(90)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: networkMonitor.isConnected)
                }

                // Save-failure toast — surfaces silent persistence errors,
                // tap to dismiss, auto-dismisses after a few seconds.
                if let saveError = userVM.saveError {
                    VStack {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                            Text(saveError)
                                .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(EcilyDesign.Colors.error))
                        .padding(.horizontal, 24)
                        .padding(.top, networkMonitor.isConnected ? 56 : 96)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                userVM.saveError = nil
                            }
                        }
                        Spacer()
                    }
                    .zIndex(91)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: userVM.saveError)
                    .task(id: saveError) {
                        try? await Task.sleep(nanoseconds: 4_000_000_000)
                        guard !Task.isCancelled else { return }
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            userVM.saveError = nil
                        }
                    }
                }

                if showTour {
                    Color.black.opacity(0.65)
                        .ignoresSafeArea()
                        .onTapGesture {
                            if tourStep < tourMessages.count - 1 {
                                withAnimation { tourStep += 1 }
                            } else {
                                withAnimation { showTour = false }
                                hasSeenTour = true
                            }
                        }
                        .overlay(alignment: .bottom) {
                            VStack(spacing: 12) {
                                Text(tourMessages[tourStep])
                                    .font(EcilyDesign.Fonts.display(16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 8)
                                HStack(spacing: 6) {
                                    ForEach(0..<tourMessages.count, id: \.self) { i in
                                        Circle()
                                            .fill(i == tourStep ? EcilyDesign.Colors.gold : Color.white.opacity(0.25))
                                            .frame(width: 6, height: 6)
                                    }
                                }
                                Text(tourStep < tourMessages.count - 1 ? "Tap to continue" : "Done")
                                    .font(EcilyDesign.Fonts.display(13))
                                    .foregroundColor(.white.opacity(0.5))
                            }
                            .padding(24)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(EcilyDesign.Colors.darkCard)
                                    .overlay(RoundedRectangle(cornerRadius: 20)
                                        .stroke(EcilyDesign.Colors.gold.opacity(0.3), lineWidth: 1))
                            )
                            .padding(.horizontal, 24)
                            .padding(.bottom, 130)
                        }
                        .zIndex(100)
                        .transition(.opacity)
                        .animation(.easeInOut(duration: 0.25), value: showTour)
                }
            }
            .preferredColorScheme(userVM.colorScheme)
            .ignoresSafeArea(edges: .bottom)
            // "Ask Cily about stock" — fired from StockDetailSheet, received here
            .onReceive(NotificationCenter.default.publisher(
                for: Notification.Name("AskCilyAboutStock"))) { notif in
                let symbol = notif.userInfo?["symbol"] as? String ?? ""
                let name   = notif.userInfo?["name"]   as? String ?? symbol
                pendingCilyMessage = "Tell me about \(symbol) (\(name)) as a stock. What does this company do, what do they sell or make, is it a good investment right now, and what should I know as a young investor?"
                withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                    selectedTab = .coach
                }
            }
            .onReceive(NotificationCenter.default.publisher(
                for: Notification.Name("AskCilyWithPrompt"))) { notif in
                guard let message = notif.userInfo?["message"] as? String,
                      !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                else { return }
                pendingCilyMessage = message
                withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                    selectedTab = .coach
                }
            }
            .onAppear {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.78).delay(0.25)) {
                    tabBarAppeared = true
                }
                if !hasSeenCoachIntro, userVM.user?.isOnboardingComplete == true {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                            selectedTab = .coach
                        }
                        groq.greet(user: userVM.user)
                        hasSeenCoachIntro = true
                    }
                } else if !hasSeenTour {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        withAnimation { showTour = true }
                    }
                }
            }
    }
}

// MARK: - Floating Tab Bar

private struct FloatingTabBar: View {
    @Binding var selectedTab: AppTab
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(isDark
                            ? EcilyDesign.Colors.darkSurface.opacity(0.88)
                            : Color(hex: "#EEECEA").opacity(0.92)
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(
                            isDark
                                ? LinearGradient(
                                    colors: [Color.white.opacity(0.12), Color.white.opacity(0.04), selectedTab.accentColor.opacity(0.30)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                  )
                                : LinearGradient(
                                    colors: [Color.black.opacity(0.06), Color.black.opacity(0.03), selectedTab.accentColor.opacity(0.20)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                  ),
                            lineWidth: 1
                        )
                )
                .shadow(
                    color: isDark ? .black.opacity(0.5) : .black.opacity(0.10),
                    radius: isDark ? 24 : 16, y: isDark ? 6 : 4
                )
                .shadow(color: selectedTab.accentColor.opacity(isDark ? 0.18 : 0.10), radius: 18, y: 4)

            HStack(spacing: 0) {
                ForEach(AppTab.allCases, id: \.self) { tab in
                    TabBarItem(tab: tab, selectedTab: $selectedTab)
                }
            }
            .padding(.horizontal, 8)
            .padding(.top, 10)
            .padding(.bottom, 6)
        }
        .frame(height: 76)
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }
}

// MARK: - Tab Bar Item

struct TabBarItem: View {
    let tab: AppTab
    @Binding var selectedTab: AppTab
    @Environment(\.colorScheme) private var colorScheme
    @State private var isPressed = false

    private var isSelected: Bool { selectedTab == tab }
    private var isDark: Bool { colorScheme == .dark }
    private var inactiveColor: Color { isDark ? .white.opacity(0.38) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        Button {
            guard selectedTab != tab else { return }
            withAnimation(.spring(response: 0.3, dampingFraction: 0.68)) {
                selectedTab = tab
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(tab.accentColor.opacity(0.15))
                            .frame(width: 46, height: 30)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(tab.accentColor.opacity(0.25), lineWidth: 0.5)
                            )
                            .transition(.scale.combined(with: .opacity))
                    }
                    Image(systemName: tab.icon)
                        .font(EcilyDesign.Fonts.display(18, weight: isSelected ? .bold : .regular))
                        .foregroundColor(isSelected ? tab.accentColor : inactiveColor)
                        .scaleEffect(isSelected ? 1.08 : 1.0)
                        .animation(.spring(response: 0.3), value: isSelected)
                }
                .frame(width: 46, height: 30)

                Text(tab.label)
                    .font(EcilyDesign.Fonts.display(10, weight: isSelected ? .bold : .regular))
                    .foregroundColor(isSelected ? tab.accentColor : inactiveColor)
                    .animation(.easeInOut(duration: 0.2), value: isSelected)

                Circle()
                    .fill(tab.accentColor)
                    .frame(width: 4, height: 4)
                    .opacity(isSelected ? 1 : 0)
                    .scaleEffect(isSelected ? 1 : 0.3)
                    .animation(.spring(response: 0.3, dampingFraction: 0.72), value: isSelected)
            }
            .frame(maxWidth: .infinity)
        }
        .accessibilityLabel(tab.label)
        .accessibilityHint(isSelected ? "Currently selected" : "Switch to \(tab.label)")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .scaleEffect(isPressed ? 0.94 : 1.0)
        .animation(.spring(response: 0.18, dampingFraction: 0.78), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded   { _ in isPressed = false }
        )
    }
}
