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
        // Warm peach (#D4956A), distinct from .trade's sage so every tab keeps
        // its own accent identity. (budgetTeal is an alias of the home gold.)
        case .save:   return EcilyDesign.Colors.jobOrange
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
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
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
    /// Designed pre-permission moment for notifications (NotificationPrimer.swift).
    /// Presented after the first lesson completion lands back on the main UI,
    /// or at a later session start with >= 1 lesson done, never on cold launch.
    @State private var showNotificationPrimer = false
    /// Pending question injected into AICoachView when user taps "Ask Cily" on a stock
    @State private var pendingCilyMessage: String?
    @StateObject private var choreo = ChoreoBag()

    #if DEBUG
    /// Dev shortcut: `-debugLesson <id>` as a launch argument opens that
    /// lesson's player directly, used for canvas QA without UI driving.
    @State private var debugLessonRoute: DebugLessonRoute?
    #endif

    private let tourMessages = [
        "Bite-sized money lessons start here",
        "Ask Cily anything about money",
        "Trade with paper money, zero real risk"
    ]

    /// Tab each tour step describes, drives the spotlight glow and step accent.
    private let tourTabs: [AppTab] = [.home, .coach, .trade]

    private var tourAccent: Color {
        tourTabs[min(tourStep, tourTabs.count - 1)].accentColor
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ZStack {
                // Lazy mount: a tab joins the hierarchy on first visit and is
                // never removed, hidden tabs just go transparent + untouchable.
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

            // Toast stack, material-backed banners inside the top safe area.
            VStack(spacing: 8) {
                if !networkMonitor.isConnected {
                    EcilyToast(icon: "wifi.slash", message: "No internet connection")
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                // Save-failure toast, surfaces silent persistence errors,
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
                // Light scrim, just enough to focus the spotlighted tab; any
                // tap anywhere advances the tour.
                Color.black.opacity(colorScheme == .dark ? 0.30 : 0.15)
                    .ignoresSafeArea()
                    .onTapGesture { advanceTour() }
                    .zIndex(95)
                    .transition(.opacity)

                tourCaption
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
        // "Ask Cily about stock", fired from StockDetailSheet, received here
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
        // "Do this today" deep links, fired from a lesson's takeaway steps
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
            NotificationPrimerGate.bumpSession()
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
            } else {
                // Returning session with the user record already resolved
                // (e.g. second session, >= 1 lesson done, deferred earlier).
                maybeShowNotificationPrimer(lessonsDone: userVM.user?.completedLessons.count ?? 0)
            }
        }
        // Primer trigger: fires when completedLessons crosses 0 -> >= 1. That is
        // either the user's FIRST lesson completion landing them back on the
        // main UI (0 -> 1 mid-session), or the user record resolving on a later
        // session start with lesson history (0 -> N on load). The lesson view
        // itself is never touched, this observes state from the tab level.
        .onChange(of: userVM.user?.completedLessons.count ?? 0) { oldCount, newCount in
            if oldCount == 0 && newCount >= 1 {
                maybeShowNotificationPrimer(lessonsDone: newCount)
            }
        }
        .sheet(isPresented: $showNotificationPrimer) {
            NotificationPrimerSheet()
                .environmentObject(userVM)
                .presentationDetents([.height(400), .medium])
                .presentationCornerRadius(32)
                .presentationDragIndicator(.visible)
                .presentationBackground(EcilyDesign.glass(.thinMaterial, solid: EcilyDesign.Colors.adaptiveSurface(colorScheme), reduceTransparency: reduceTransparency))
        }
        .onDisappear { choreo.cancelAll() }
    }

    /// Queues the notification primer if every gate passes: >= 1 lesson done,
    /// no tour/coach intro in flight, ask budget + cooldown OK
    /// (NotificationPrimerGate), and iOS permission still undetermined.
    /// The 1.2s beat lets the post-lesson celebration settle first.
    private func maybeShowNotificationPrimer(lessonsDone: Int) {
        guard lessonsDone >= 1,
              !showNotificationPrimer,
              hasSeenTour, hasSeenCoachIntro, !showTour,
              NotificationPrimerGate.mayShow else { return }
        Task { @MainActor in
            guard await NotificationManager.shared.isPermissionUndetermined else { return }
            choreo.run(after: 1.2) {
                showNotificationPrimer = true
            }
        }
    }

    // MARK: Tab roots

    @ViewBuilder
    private func tabRoot(for tab: AppTab) -> some View {
        switch tab {
        case .home:   HomeView(selectedTab: $selectedTab)
        case .worlds: WorldsView()
        case .trade:  TradingView()
        case .coach:  ImagicaChatView(pendingMessage: $pendingCilyMessage)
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

    /// Single capsule caption anchored above the spotlighted tab. The tab bar's
    /// spotlight glow (FloatingTabBar.spotlightTab) marks the target; the
    /// capsule and its caret slide between tab slots as the tour advances.
    /// Taps anywhere on the scrim advance, the caption itself never blocks.
    private var tourCaption: some View {
        let tab = tourTabs[min(tourStep, tourTabs.count - 1)]
        let slot = CGFloat(AppTab.allCases.firstIndex(of: tab) ?? 0)
        return GeometryReader { geo in
            // Mirror FloatingTabBar's chrome metrics: 20pt outer + 8pt inner inset.
            let inset: CGFloat = 20 + 8
            let slotWidth = (geo.size.width - inset * 2) / CGFloat(AppTab.allCases.count)
            let anchorX = inset + slotWidth * (slot + 0.5)
            // Keep the capsule on-screen for edge tabs while the caret tracks the slot.
            let halfMax: CGFloat = 132
            let x = min(max(anchorX, halfMax + 12), geo.size.width - halfMax - 12)

            VStack(spacing: 5) {
                Text(tourMessages[tourStep])
                    .font(EcilyDesign.Typography.label(.semibold))
                    .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 11)
                    .background(
                        Capsule()
                            .fill(EcilyDesign.glass(.regularMaterial, solid: EcilyDesign.Colors.adaptiveSurface(colorScheme), reduceTransparency: reduceTransparency))
                            .overlay(Capsule().strokeBorder(tourAccent.opacity(0.35), lineWidth: 1))
                            .shadow(color: tourAccent.opacity(0.25), radius: 14, y: 4)
                    )
                    .id(tourStep)
                    .transition(reduceMotion ? .opacity : .push(from: .trailing))

                Image(systemName: "chevron.down")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(tourAccent)
                    .offset(x: anchorX - x) // caret stays on the tab even when the capsule clamps
            }
            .frame(maxWidth: halfMax * 2)
            .position(x: x, y: geo.size.height - FloatingTabBar.totalHeight - 44)
            .animation(
                EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion),
                value: tourStep
            )
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Toast

/// Material-backed status banner, error tint over ultraThinMaterial with a
/// hairline and soft elevation, per the global chrome toast recipe.
private struct EcilyToast: View {
    let icon: String
    let message: String
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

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
                .fill(EcilyDesign.glass(.ultraThinMaterial, solid: EcilyDesign.Colors.surface2, reduceTransparency: reduceTransparency))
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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    private var isDark: Bool { colorScheme == .dark }

    /// Declared chrome metrics, referenced by overlays that anchor above the bar.
    static let barHeight: CGFloat = 68
    static let bottomPadding: CGFloat = 12
    static let totalHeight: CGFloat = barHeight + bottomPadding

    /// Lens slide, answers the tap immediately, ahead of the slower page
    /// transition, so the dock always feels like the fastest thing on screen.
    private static let lensSpring = SwiftUI.Animation
        .spring(response: 0.35, dampingFraction: 0.80)

    var body: some View {
        dockChrome
            .frame(height: Self.barHeight)
            .padding(.horizontal, 20)
            .padding(.bottom, Self.bottomPadding)
    }

    /// Liquid Glass (iOS 26+): one untinted `.regular.interactive()` capsule and
    /// nothing else, no stroke, no tint, no shadow. The system material renders
    /// its own refraction rim and elevation; anything painted on top breaks the
    /// illusion. iOS 17–25 falls back to a translucent specular-rim treatment.
    @ViewBuilder
    private var dockChrome: some View {
        if #available(iOS 26.0, *) {
            items
                .glassEffect(.regular.interactive(), in: .capsule)
        } else {
            items
                .background(
                    ZStack {
                        Capsule().fill(EcilyDesign.glass(.ultraThinMaterial, solid: EcilyDesign.Colors.adaptiveSurface(colorScheme), reduceTransparency: reduceTransparency))
                        Capsule().fill(isDark
                            ? Color.white.opacity(0.04)
                            : Color.white.opacity(0.34))
                        // Top-lit hairline, the specular rim that sells the glass.
                        Capsule().strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(isDark ? 0.20 : 0.60),
                                    Color.white.opacity(isDark ? 0.03 : 0.08)
                                ],
                                startPoint: .top, endPoint: .bottom
                            ),
                            lineWidth: 0.75
                        )
                    }
                    .shadow(color: .black.opacity(isDark ? 0.35 : 0.10), radius: 18, y: 8)
                )
        }
    }

    private var items: some View {
        GeometryReader { geo in
            let inset: CGFloat = 8 // mirrored by tourCaption's slot math
            let slotWidth = (geo.size.width - inset * 2) / CGFloat(AppTab.allCases.count)
            let index = CGFloat(AppTab.allCases.firstIndex(of: selectedTab) ?? 0)

            ZStack(alignment: .leading) {
                // Selection lens, a full-height accent capsule gliding between
                // slots inside the glass, on its own spring.
                Capsule()
                    .fill(selectedTab.accentColor.opacity(isDark ? 0.18 : 0.14))
                    .overlay(
                        Capsule().strokeBorder(
                            selectedTab.accentColor.opacity(isDark ? 0.28 : 0.22),
                            lineWidth: 0.5
                        )
                    )
                    .frame(width: slotWidth - 8, height: geo.size.height - 16)
                    .offset(x: inset + slotWidth * index + 4)
                    .animation(
                        reduceMotion ? .none : Self.lensSpring,
                        value: selectedTab
                    )

                HStack(spacing: 0) {
                    ForEach(AppTab.allCases, id: \.self) { tab in
                        TabBarItem(tab: tab, selectedTab: $selectedTab)
                            .background(
                                Circle()
                                    .fill(tab.accentColor)
                                    .blur(radius: 14)
                                    .opacity(spotlightTab == tab ? 0.15 : 0)
                                    .animation(EcilyMotion.toggle, value: spotlightTab)
                            )
                    }
                }
                .padding(.horizontal, inset)
            }
        }
    }
}

// MARK: - Tab Bar Item

struct TabBarItem: View {
    let tab: AppTab
    @Binding var selectedTab: AppTab
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isSelected: Bool { selectedTab == tab }
    private var isDark: Bool { colorScheme == .dark }
    private var inactiveColor: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        Button {
            guard selectedTab != tab else { return }
            withAnimation(EcilyMotion.adapted(EcilyMotion.transition, reduceMotion: reduceMotion)) {
                selectedTab = tab
            }
            EcilyFeel.tap()
        } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.icon)
                    .font(EcilyDesign.Fonts.display(19, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? tab.accentColor : inactiveColor)
                    // Discrete settle on selection, the system tab-bar tap feel.
                    // A frozen value under Reduce Motion means it never fires.
                    .symbolEffect(
                        .bounce.down.byLayer,
                        options: .nonRepeating,
                        value: reduceMotion ? true : isSelected
                    )
                    .frame(height: 24)

                Text(tab.label)
                    .font(EcilyDesign.Fonts.display(10, weight: isSelected ? .semibold : .medium))
                    .foregroundColor(isSelected ? tab.accentColor : inactiveColor)
            }
            .animation(EcilyMotion.toggle, value: isSelected)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel(tab.label)
        .accessibilityHint(isSelected ? "Currently selected" : "Switch to \(tab.label)")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
