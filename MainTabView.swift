//
//  MainTabView.swift
//  ecily

import SwiftUI

enum AppTab: Int, CaseIterable {
    case home, worlds, trade, coach, profile

    var icon: String {
        switch self {
        case .home:    return "house.fill"
        case .worlds:  return "globe"
        case .trade:   return "chart.line.uptrend.xyaxis"
        case .coach:   return "bubble.left.and.bubble.right.fill"
        case .profile: return "person.fill"
        }
    }

    var label: String {
        switch self {
        case .home:    return "Home"
        case .worlds:  return "Worlds"
        case .trade:   return "Trade"
        case .coach:   return "Coach"
        case .profile: return "Profile"
        }
    }

    var accentColor: Color {
        switch self {
        case .home:    return EcilyDesign.Colors.gold
        case .worlds:  return EcilyDesign.Colors.xpBlue
        case .trade:   return EcilyDesign.Colors.wallStreetGreen
        case .coach:   return EcilyDesign.Colors.cryptoNeon
        case .profile: return EcilyDesign.Colors.creditPink
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var authVM: AuthViewModel
    @EnvironmentObject private var stockService: StockService
    @EnvironmentObject private var networkMonitor: NetworkMonitor
    @EnvironmentObject private var classroomService: ClassroomService
    @EnvironmentObject private var groq: GroqService
    @State private var selectedTab: AppTab = .home
    @State private var tabBarAppeared = false
    @AppStorage("hasSeenTour") private var hasSeenTour = false
    @AppStorage("hasSeenCoachIntro") private var hasSeenCoachIntro = false
    @State private var showTour = false
    @State private var tourStep = 0

    private let tourMessages = [
        "Welcome to Ecily! Learn personal finance through fun bite-sized lessons.",
        "Ask Cily anything about money — your AI coach is always here.",
        "Trade stocks with paper money and climb the leaderboard. Zero real risk!"
    ]

    var body: some View {
        if userVM.user?.role == .teacher {
            TeacherDashboardView()
                .environmentObject(classroomService)
        } else {
            ZStack(alignment: .bottom) {
                Group {
                    switch selectedTab {
                    case .home:    HomeView()
                    case .worlds:  WorldsView()
                    case .trade:   TradingView()
                    case .coach:   AICoachView()
                    case .profile: ProfileView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                FloatingTabBar(selectedTab: $selectedTab)
                    .offset(y: tabBarAppeared ? 0 : 120)
                    .opacity(tabBarAppeared ? 1 : 0)

                if !networkMonitor.isConnected {
                    VStack {
                        HStack(spacing: 8) {
                            Image(systemName: "wifi.slash")
                                .font(.system(size: 12, weight: .semibold))
                            Text("No internet connection")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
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
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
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
                                Text(tourStep < tourMessages.count - 1 ? "Tap to continue" : "Let's go!")
                                    .font(.system(size: 13, design: .rounded))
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
            .ignoresSafeArea(edges: .bottom)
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
}

// MARK: - Floating Tab Bar

private struct FloatingTabBar: View {
    @Binding var selectedTab: AppTab

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(EcilyDesign.Colors.darkSurface.opacity(0.88))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.12),
                                    Color.white.opacity(0.04),
                                    selectedTab.accentColor.opacity(0.30)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.5), radius: 24, y: 6)
                .shadow(color: selectedTab.accentColor.opacity(0.18), radius: 18, y: 4)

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
    @State private var isPressed = false

    private var isSelected: Bool { selectedTab == tab }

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
                        .font(.system(size: 18, weight: isSelected ? .bold : .regular))
                        .foregroundColor(isSelected ? tab.accentColor : .white.opacity(0.3))
                        .shadow(color: isSelected ? tab.accentColor.opacity(0.75) : .clear, radius: 8)
                        .scaleEffect(isSelected ? 1.08 : 1.0)
                        .animation(.spring(response: 0.3), value: isSelected)
                }
                .frame(width: 46, height: 30)

                Text(tab.label)
                    .font(.system(size: 10, weight: isSelected ? .bold : .regular, design: .rounded))
                    .foregroundColor(isSelected ? tab.accentColor : .white.opacity(0.25))
                    .animation(.easeInOut(duration: 0.2), value: isSelected)

                Circle()
                    .fill(tab.accentColor)
                    .frame(width: 4, height: 4)
                    .opacity(isSelected ? 1 : 0)
                    .scaleEffect(isSelected ? 1 : 0.3)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
            }
            .frame(maxWidth: .infinity)
        }
        .scaleEffect(isPressed ? 0.88 : 1.0)
        .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded   { _ in isPressed = false }
        )
    }
}
