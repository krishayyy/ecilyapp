//
//  MainTabView.swift
//  ecily

import SwiftUI

#if DEBUG
/// Identifiable wrapper for the `-debugLesson` dev shortcut cover.
struct DebugLessonRoute: Identifiable {
    let world: World
    let lesson: Lesson
    var id: String { lesson.id }
}
#endif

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
        case .save:   return EcilyDesign.Colors.wallStreetGreen
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var authVM: AuthViewModel
    @EnvironmentObject private var networkMonitor: NetworkMonitor
    @EnvironmentObject private var groq: GroqService
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selectedTab: AppTab = .home
    /// Tabs the user has opened at least once. Roots stay mounted after first
    /// visit so switching back preserves scroll position and in-flight state
    /// instead of tearing down and rebuilding the whole tree.
    @State private var visitedTabs: Set<AppTab> = [.home]
    @State private var tabBarAppeared = false
    @AppStorage("hasSeenTour") private var hasSeenTour = false
    @AppStorage("hasSeenCoachIntro") private var hasSeenCoachIntro = false
    @State private var showTour = false
    @State private var tourStep = 0
    @Namespace private var tourNS
    /// Pending question injected into AICoachView when user taps "Ask Cily" on a stock
    @State private var pendingCilyMessage: String?
    @StateObject private var choreo = ChoreoBag()

    #if DEBUG
    /// Dev shortcut: `-debugLesson <id>` as a launch argument opens that
    /// lesson's player directly — used for canvas QA without UI driving.
    @State private var debugLessonRoute: DebugLessonRoute?
    #endif

    private let tourMessages = [
        "Welcome to Ecily! Learn personal finance through fun bite-sized lessons.",
        "Ask Cily anything about money — your AI coach is always here.",
        "Trade stocks with paper money and climb the leaderboard. Zero real risk!"
    ]

    /// Tab each tour step describes — drives the spotlight glow and step accent.
    private let tourTabs: [AppTab] = [.home, .coach, .trade]

    private var tourAccent: Color {
        tourTabs[min(tourStep, tourTabs.count - 1)].accentColor
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ZStack {
                // Lazy mount: a tab joins the hierarchy on first visit and is
                // never removed — hidden tabs just go transparent + untouchable.
                // The entrance transition therefore plays once per tab.
                ForEach(AppTab.allCases, id: \.self) { tab in
                    if visitedTabs.contains(tab) || selectedTab == tab {
                        tabRoot(for: tab)
                            .opacity(selectedTab == tab ? 1 : 0)
                            .allowsHitTesting(selectedTab == tab)
                            .accessibilityHidden(selectedTab != tab)
                            .transition(.opacity.combined(with: .scale(scale: 0.985, anchor: .center)))
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(
                EcilyMotion.adapted(EcilyMotion.transition, reduceMotion: reduceMotion),
                value: selectedTab
            )

            FloatingTabBar(
                selectedTab: $selectedTab,
                spotlightTab: showTour ? tourTabs[min(tourStep, tourTabs.count - 1)] : nil
            )
            .offset(y: tabBarAppeared ? 0 : 120)
            .opacity(tabBarAppeared ? 1 : 0)
            .zIndex(showTour ? 96 : 1)

            // Toast stack — material-backed banners inside the top safe area.
            VStack(spacing: 8) {
                if !networkMonitor.isConnected {
                    EcilyToast(icon: "wifi.slash", message: "No internet connection")
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                // Save-failure toast — surfaces silent persistence errors,
                // tap to dismiss, auto-dismisses after a few seconds.
                if let saveError = userVM.saveError {
                    Button {
                        withAnimation(EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion)) {
                            userVM.saveError = nil
                        }
                    } label: {
                        EcilyToast(icon: "exclamationmark.triangle.fill", message: saveError)
                    }
                    .buttonStyle(SoftPressStyle())
                    .accessibilityHint("Dismiss")
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .task(id: saveError) {
                        try? await Task.sleep(nanoseconds: 4_000_000_000)
                        guard !Task.isCancelled else { return }
                        withAnimation(EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion)) {
                            userVM.saveError = nil
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .zIndex(90)
            .animation(
                EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion),
                value: networkMonitor.isConnected
            )
            .animation(
                EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion),
                value: userVM.saveError
            )

            if showTour {
                Color.black.opacity(colorScheme == .dark ? 0.65 : 0.45)
                    .ignoresSafeArea()
                    .onTapGesture { advanceTour() }
                    .zIndex(95)
                    .transition(.opacity)

                tourCard
                    .zIndex(100)
                    .transition(.opacity)
            }
        }
        .preferredColorScheme(userVM.colorScheme)
        .ignoresSafeArea(edges: .bottom)
        // Record the visit after the switch transaction so the first-visit
        // mount animates with the tab change, then stays resident.
        .onChange(of: selectedTab) { _, tab in
            visitedTabs.insert(tab)
        }
        #if DEBUG
        .fullScreenCover(item: $debugLessonRoute) { route in
            if ProcessInfo.processInfo.arguments.contains("-debugSkipIntro") {
                InteractiveLessonView(world: route.world, lesson: route.lesson)
                    .environmentObject(userVM)
            } else {
                LessonCinematicContainer(world: route.world, lesson: route.lesson)
                    .environmentObject(userVM)
            }
        }
        .onAppear {
            let args = ProcessInfo.processInfo.arguments
            guard let flag = args.firstIndex(of: "-debugLesson"),
                  args.indices.contains(flag + 1) else { return }
            let id = args[flag + 1]
            for world in Curriculum.worlds {
                if let lesson = world.lessons.first(where: { $0.id == id }) {
                    debugLessonRoute = DebugLessonRoute(world: world, lesson: lesson)
                    return
                }
            }
        }
        #endif
        // "Ask Cily about stock" — fired from StockDetailSheet, received here
        .onReceive(NotificationCenter.default.publisher(
            for: Notification.Name("AskCilyAboutStock"))) { notif in
            let symbol = notif.userInfo?["symbol"] as? String ?? ""
            let name   = notif.userInfo?["name"]   as? String ?? symbol
            pendingCilyMessage = "Tell me about \(symbol) (\(name)) as a stock. What does this company do, what do they sell or make, is it a good investment right now, and what should I know as a young investor?"
            withAnimation(EcilyMotion.adapted(EcilyMotion.transition, reduceMotion: reduceMotion)) {
                selectedTab = .coach
            }
        }
        .onReceive(NotificationCenter.default.publisher(
            for: Notification.Name("AskCilyWithPrompt"))) { notif in
            guard let message = notif.userInfo?["message"] as? String,
                  !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            else { return }
            pendingCilyMessage = message
            withAnimation(EcilyMotion.adapted(EcilyMotion.transition, reduceMotion: reduceMotion)) {
                selectedTab = .coach
            }
        }
        // "Do this today" deep links — fired from a lesson's takeaway steps
        // (InteractiveLessonView), received here after the lesson dismisses.
        // budgetTracker lands on Home, where the budget tracker card lives.
        .onReceive(NotificationCenter.default.publisher(
            for: Notification.Name("EcilyOpenDestination"))) { notif in
            guard let raw = notif.userInfo?["destination"] as? String,
                  let destination = AppDestination(rawValue: raw)
            else { return }
            let tab: AppTab
            switch destination {
            case .trade:         tab = .trade
            case .save:          tab = .save
            case .coach:         tab = .coach
            case .budgetTracker: tab = .home
            }
            withAnimation(EcilyMotion.adapted(EcilyMotion.transition, reduceMotion: reduceMotion)) {
                selectedTab = tab
            }
        }
        .onAppear {
            withAnimation(EcilyMotion.adapted(EcilyMotion.cinematic, reduceMotion: reduceMotion).delay(0.25)) {
                tabBarAppeared = true
            }
            if !hasSeenCoachIntro, userVM.user?.isOnboardingComplete == true {
                choreo.run(after: 0.6) {
                    withAnimation(EcilyMotion.adapted(EcilyMotion.transition, reduceMotion: reduceMotion)) {
                        selectedTab = .coach
                    }
                    groq.greet(user: userVM.user)
                    hasSeenCoachIntro = true
                }
            } else if !hasSeenTour {
                choreo.run(after: 1.0) {
                    withAnimation(EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion)) {
                        showTour = true
                    }
                }
            }
        }
        .onDisappear { choreo.cancelAll() }
    }

    // MARK: Tab roots

    @ViewBuilder
    private func tabRoot(for tab: AppTab) -> some View {
        switch tab {
        case .home:   HomeView(selectedTab: $selectedTab)
        case .worlds: WorldsView()
        case .trade:  TradingView()
        case .coach:  AICoachView(pendingMessage: $pendingCilyMessage)
        case .save:   SaveView()
        }
    }

    // MARK: First-run tour

    private func advanceTour() {
        let animation = EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion)
        if tourStep < tourMessages.count - 1 {
            withAnimation(animation) { tourStep += 1 }
            EcilyFeel.tap()
        } else {
            withAnimation(animation) { showTour = false }
            hasSeenTour = true
            EcilyFeel.success()
        }
    }

    private var tourCard: some View {
        VStack(spacing: 16) {
            Text(tourMessages[tourStep])
                .font(EcilyDesign.Typography.body(.semibold))
                .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
                .id(tourStep)
                .transition(reduceMotion ? .opacity : .push(from: .trailing))

            HStack(spacing: 6) {
                ForEach(0..<tourMessages.count, id: \.self) { i in
                    ZStack {
                        Circle()
                            .fill(EcilyDesign.Colors.adaptiveTextTertiary(colorScheme))
                            .frame(width: 5, height: 5)
                        if i == tourStep {
                            Circle()
                                .fill(tourAccent)
                                .matchedGeometryEffect(id: "tourDot", in: tourNS)
                                .frame(width: 6, height: 6)
                        }
                    }
                    .frame(width: 6, height: 6)
                }
            }

            Button {
                advanceTour()
            } label: {
                Text(tourStep < tourMessages.count - 1 ? "Next" : "Get started")
                    .font(EcilyDesign.Typography.label(.bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(
                        Capsule()
                            .fill(tourAccent)
                            .shadow(color: tourAccent.opacity(0.45), radius: 14, y: 5)
                    )
            }
            .buttonStyle(PressableButtonStyle())
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
                .fill(.regularMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
                        .strokeBorder(EcilyDesign.Colors.adaptiveBorder(colorScheme), lineWidth: 1)
                )
        )
        .padding(.horizontal, 24)
        // Anchored above the tab bar from its declared metrics — no magic number.
        .padding(.bottom, FloatingTabBar.totalHeight + 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .animation(
            EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion),
            value: tourStep
        )
    }
}

// MARK: - Toast

/// Material-backed status banner — error tint over ultraThinMaterial with a
/// hairline and soft elevation, per the global chrome toast recipe.
private struct EcilyToast: View {
    let icon: String
    let message: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(EcilyDesign.Typography.caption(.semibold))
            Text(message)
                .font(EcilyDesign.Typography.label(.semibold))
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(Capsule().fill(EcilyDesign.Colors.error.opacity(0.88)))
                .overlay(Capsule().strokeBorder(Color.white.opacity(0.18), lineWidth: 1))
                .shadow(color: .black.opacity(0.28), radius: 16, y: 6)
        )
        .onAppear { EcilyFeel.error() }
    }
}

// MARK: - Floating Tab Bar

private struct FloatingTabBar: View {
    @Binding var selectedTab: AppTab
    /// During the first-run tour, softly glows the tab the current step describes.
    var spotlightTab: AppTab?
    @Environment(\.colorScheme) private var colorScheme
    @Namespace private var tabNS
    private var isDark: Bool { colorScheme == .dark }

    /// Declared chrome metrics — referenced by overlays that anchor above the bar.
    static let barHeight: CGFloat = 76
    static let bottomPadding: CGFloat = 12
    static let totalHeight: CGFloat = barHeight + bottomPadding

    /// The dock silhouette — shared by the glass effect, stroke, and clip so the
    /// Liquid Glass refraction lines up exactly with the rendered edge.
    private var barShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
    }

    private var accentStroke: LinearGradient {
        isDark
            ? LinearGradient(
                colors: [Color.white.opacity(0.12), Color.white.opacity(0.04), selectedTab.accentColor.opacity(0.30)],
                startPoint: .topLeading, endPoint: .bottomTrailing
              )
            : LinearGradient(
                colors: [Color.black.opacity(0.06), Color.black.opacity(0.03), selectedTab.accentColor.opacity(0.20)],
                startPoint: .topLeading, endPoint: .bottomTrailing
              )
    }

    /// Apple Liquid Glass (iOS 26+) — real-time refraction, specular highlights,
    /// and the accent tint of the active tab pulled into the material. Falls back
    /// to the layered-material treatment on iOS 17–25.
    @ViewBuilder
    private var barBackground: some View {
        if #available(iOS 26.0, *) {
            barShape
                .fill(.clear)
                .glassEffect(
                    .regular
                        .tint(selectedTab.accentColor.opacity(isDark ? 0.16 : 0.10))
                        .interactive(),
                    in: barShape
                )
                .overlay(barShape.stroke(accentStroke, lineWidth: 1))
                .shadow(color: selectedTab.accentColor.opacity(isDark ? 0.20 : 0.12), radius: 20, y: 5)
                .animation(EcilyMotion.toggle, value: selectedTab)
        } else {
            barShape
                .fill(.ultraThinMaterial)
                .overlay(
                    barShape.fill(isDark
                        ? EcilyDesign.Colors.darkSurface.opacity(0.88)
                        : Color(hex: "#EEECEA").opacity(0.92)
                    )
                )
                .overlay(barShape.stroke(accentStroke, lineWidth: 1))
                .shadow(
                    color: isDark ? .black.opacity(0.5) : .black.opacity(0.10),
                    radius: isDark ? 24 : 16, y: isDark ? 6 : 4
                )
                .shadow(color: selectedTab.accentColor.opacity(isDark ? 0.18 : 0.10), radius: 18, y: 4)
                // Accent stroke + under-glow glide with the indicator instead of snapping.
                .animation(EcilyMotion.toggle, value: selectedTab)
        }
    }

    var body: some View {
        ZStack {
            barBackground

            HStack(spacing: 0) {
                ForEach(AppTab.allCases, id: \.self) { tab in
                    TabBarItem(tab: tab, selectedTab: $selectedTab, namespace: tabNS)
                        .background(
                            Circle()
                                .fill(tab.accentColor)
                                .blur(radius: 14)
                                .opacity(spotlightTab == tab ? 0.15 : 0)
                                .animation(EcilyMotion.toggle, value: spotlightTab)
                        )
                }
            }
            .padding(.horizontal, 8)
            .padding(.top, 10)
            .padding(.bottom, 6)
        }
        .frame(height: Self.barHeight)
        .padding(.horizontal, 20)
        .padding(.bottom, Self.bottomPadding)
    }
}

// MARK: - Tab Bar Item

struct TabBarItem: View {
    let tab: AppTab
    @Binding var selectedTab: AppTab
    let namespace: Namespace.ID
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isSelected: Bool { selectedTab == tab }
    private var isDark: Bool { colorScheme == .dark }
    private var inactiveColor: Color { isDark ? .white.opacity(0.38) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        Button {
            guard selectedTab != tab else { return }
            withAnimation(EcilyMotion.adapted(EcilyMotion.transition, reduceMotion: reduceMotion)) {
                selectedTab = tab
            }
            EcilyFeel.tap()
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(tab.accentColor.opacity(0.15))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(tab.accentColor.opacity(0.25), lineWidth: 0.5)
                            )
                            .frame(width: 46, height: 30)
                            .matchedGeometryEffect(id: "tabIndicator", in: namespace)
                    }
                    Image(systemName: tab.icon)
                        .font(EcilyDesign.Fonts.display(18, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? tab.accentColor : inactiveColor)
                        .animation(EcilyMotion.toggle, value: isSelected)
                }
                .frame(width: 46, height: 30)

                Text(tab.label)
                    .font(EcilyDesign.Fonts.display(10, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? tab.accentColor : inactiveColor)
                    .animation(EcilyMotion.toggle, value: isSelected)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel(tab.label)
        .accessibilityHint(isSelected ? "Currently selected" : "Switch to \(tab.label)")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
