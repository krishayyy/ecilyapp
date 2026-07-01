//
//  DebugHarness.swift
//  ecily
//
//  DEBUG-only visual-verification harness. Lets agents launch any screen or
//  interactive canvas directly in the simulator via launch arguments, with a
//  deterministic mock user and zero network/auth dependence:
//
//    -canvas-gallery            present DebugCanvasGallery (skip splash/auth)
//    -open-canvas <key>         present one canvas full-screen (see DebugCanvasCatalog)
//    -open-screen <name>        home | worlds | trading | coach | profile | shop |
//                               save | lesson:<lessonID>
//    -ui-theme dark|light       force color scheme
//    -ui-textsize XL            force a large Dynamic Type size (XL/XXL/XXXL/AX1–AX5)
//    -autoplay                  auto-drive the presented canvas through its states
//
//  Everything here is compiled out of release builds.
//

#if DEBUG
import SwiftUI
import UIKit

// MARK: - Launch-Argument Router

enum DebugHarness {

    enum Mode: Equatable {
        case gallery
        case canvas(String)
        case screen(String)
    }

    static var arguments: [String] { ProcessInfo.processInfo.arguments }

    static func value(after flag: String) -> String? {
        guard let i = arguments.firstIndex(of: flag),
              arguments.indices.contains(i + 1) else { return nil }
        return arguments[i + 1]
    }

    static var mode: Mode? {
        if arguments.contains("-canvas-gallery") { return .gallery }
        if let key = value(after: "-open-canvas") { return .canvas(key) }
        if let name = value(after: "-open-screen") { return .screen(name) }
        return nil
    }

    static var isActive: Bool { mode != nil }

    static var autoplayEnabled: Bool { arguments.contains("-autoplay") }

    static var forcedColorScheme: ColorScheme? {
        switch value(after: "-ui-theme")?.lowercased() {
        case "dark":  return .dark
        case "light": return .light
        default:      return nil
        }
    }

    static var forcedTypeSize: DynamicTypeSize? {
        switch value(after: "-ui-textsize")?.uppercased() {
        case "XL":   return .xLarge
        case "XXL":  return .xxLarge
        case "XXXL": return .xxxLarge
        case "AX1":  return .accessibility1
        case "AX2":  return .accessibility2
        case "AX3":  return .accessibility3
        case "AX4":  return .accessibility4
        case "AX5":  return .accessibility5
        default:     return nil
        }
    }

    /// Called from EcilyApp.init AFTER FirebaseApp.configure() and BEFORE the
    /// view tree mounts. Seeds the deterministic mock fixture and quiets
    /// first-run overlays so screenshots capture the surface itself.
    @MainActor
    static func configureIfActive(userVM: UserViewModel) {
        guard isActive else { return }
        let defaults = UserDefaults.standard
        defaults.set(true, forKey: "hasSeenTour")
        defaults.set(true, forKey: "hasSeenCoachIntro")

        var user = makeMockUser()
        if forcedColorScheme == .light { user.colorScheme = .light }
        userVM.user = user
        userVM.isProfileComplete = true
        userVM.isLoadingUser = false
        userVM.colorScheme = forcedColorScheme ?? .dark
    }

    /// Deterministic mock user. Built on the "guest" sentinel uid, so
    /// UserViewModel skips Firestore persistence entirely (and no Firebase
    /// auth user exists in harness runs), views render purely from this data.
    @MainActor
    static func makeMockUser() -> EcilyUser {
        var user = EcilyUser.guestUser(ageGroup: .midTeen)
        user.name = "Harness"
        user.username = "harness"
        user.email = "harness@example.com"
        user.xp = 1240
        user.level = 5
        user.streak = 7
        user.bestStreak = 9
        user.ecilyCoins = 250
        user.isOnboardingComplete = true
        user.completedLessons = ["bc_01", "bc_02", "bc_03"]
        user.worldProgress = [
            "budget_city": WorldProgress(
                completedLessons: ["bc_01", "bc_02", "bc_03"],
                masteryLevel: .intermediate,
                totalXP: 220
            )
        ]
        user.recommendedWorldOrder = ["budget_city", "wall_street", "tax_town"]
        user.watchlist = ["AAPL", "NVDA"]
        user.joinDate = Date(timeIntervalSinceNow: -14 * 86_400)
        user.lastActiveDate = Date()

        var portfolio = Portfolio(
            balance: 8_200,
            holdings: [
                .init(symbol: "AAPL", shares: 3,   avgBuyPrice: 182, currentPrice: 196.4),
                .init(symbol: "VOO",  shares: 1.5, avgBuyPrice: 415, currentPrice: 442.1),
            ],
            isPermanent: true
        )
        let total = portfolio.totalValue
        portfolio.snapshots = (0..<6).map { i in
            PortfolioSnapshot(
                timestamp: Date(timeIntervalSinceNow: Double(i - 5) * 86_400),
                totalValue: total * (0.96 + 0.008 * Double(i))
            )
        }
        user.portfolio = portfolio
        user.sandbox = Portfolio(balance: 10_000, holdings: [], isPermanent: false)
        return user
    }
}

// MARK: - Harness Root

/// Replaces RootView entirely in harness runs, no splash, no auth gate, no
/// cold-launch side effects (notification permission prompt is never fired).
struct DebugHarnessRootView: View {
    var body: some View {
        content
            .preferredColorScheme(DebugHarness.forcedColorScheme ?? .dark)
            // .large is the system default, so unforced runs are unchanged.
            .dynamicTypeSize(DebugHarness.forcedTypeSize ?? .large)
            .onAppear {
                // Autoplay only drives canvases, screens stay untouched so
                // navigation isn't randomly triggered mid-screenshot.
                guard DebugHarness.autoplayEnabled,
                      case .canvas = DebugHarness.mode else { return }
                AutoplayDriver.shared.start()
            }
    }

    @ViewBuilder
    private var content: some View {
        switch DebugHarness.mode {
        case .gallery:
            DebugCanvasGallery()
        case .canvas(let key):
            DebugCanvasHost(key: key)
        case .screen(let name):
            DebugScreenHost(name: name)
        case nil:
            DebugHarnessMessage(text: "DebugHarness: no mode argument")
        }
    }
}

// MARK: - Screen Host

/// Presents one named app surface with the mock fixture already loaded.
struct DebugScreenHost: View {
    let name: String
    @State private var homeTab: AppTab = .home
    @State private var coachMessage: String? = nil

    var body: some View {
        switch name.lowercased() {
        // The FULL app, all 5 tabs, populated with the seeded fixture and fully
        // navigable. Use `-open-screen main` to see the real tabbed experience
        // (Home / Worlds / Trade / Cily / Stash) instead of one screen in isolation.
        case "main", "app", "tabs": MainTabView()
        case "home":              HomeView(selectedTab: $homeTab)
        case "worlds":            WorldsView()
        case "trading", "trade":  TradingView()
        case "coach", "cily":     AICoachView(pendingMessage: $coachMessage)
        case "cily2", "imagica", "ask": ImagicaChatView()
        case "today", "loop", "engine": TodayView(seed: TodayView.debugSeed())
        case "profile":           ProfileView()
        case "shop":              ShopView()
        case "save", "stash":     SaveView()
        case "moneylife", "life", "sim": MoneyLifeView()
        case "tree", "grove":     LearningTreeMapView(onDismiss: {})
        case "worldtree", "map":  WorldTreeMapView(onSelect: { _ in }, onDismiss: {})
        case "prologue", "seed", "onboarding":
            SeedOnboardingView(
                debugStartBeat: Int(DebugHarness.value(after: "-onb-beat") ?? "0") ?? 0,
                onComplete: { _, _ in })
        case "onbflow", "onbsteps", "grow":
            OnboardingFlowHarness(step: Int(DebugHarness.value(after: "-onb-step") ?? "1") ?? 1)
        case "opal", "convo":
            OpalOnboardingView(debugStartBeat: Int(DebugHarness.value(after: "-beat") ?? "0") ?? 0)
        case "meetyou", "tutor", "front":
            MeetYouOnboardingView(debugStartBeat: Int(DebugHarness.value(after: "-beat") ?? "0") ?? 0,
                                  startDark: DebugHarness.forcedColorScheme == .dark,
                                  onComplete: { _ in })
        default:                  fallback
        }
    }

    @ViewBuilder
    private var fallback: some View {
        if name.lowercased().hasPrefix("decide:") {
            // Render one lesson's true-manipulation .decide beat standalone, so the
            // DecideBeat loop can be screenshot-verified without walking a whole lesson.
            let id = String(name.dropFirst("decide:".count))
            if let cfg = DecisionLibrary.config(for: id) {
                DecideBeatDebugView(config: cfg)
            } else {
                DebugHarnessMessage(text: "No decision config for \"\(id)\"")
            }
        } else if name.lowercased().hasPrefix("lesson:") {
            let id = String(name.dropFirst("lesson:".count))
            if let hit = Self.findLesson(id) {
                InteractiveLessonView(world: hit.0, lesson: hit.1)
            } else {
                DebugHarnessMessage(text: "Unknown lesson id \"\(id)\"")
            }
        } else {
            DebugHarnessMessage(text: "Unknown screen \"\(name)\"")
        }
    }

    // Renders a single DecideBeat full-screen for screenshot verification.
    private struct DecideBeatDebugView: View {
        let config: DecisionConfig
        @Environment(\.colorScheme) private var scheme
        private var isDark: Bool { scheme == .dark }
        // Mirror the REAL lesson player: the lesson's WORLD accent + background,
        // so a screenshot reflects what a learner actually sees (not periwinkle).
        private var world: World? {
            Curriculum.worlds.first { w in w.lessons.contains { $0.id == config.lessonID } }
        }
        private var accent: Color { world?.accentColor ?? EcilyDesign.Colors.xpBlue }
        var body: some View {
            ZStack {
                (world?.lessonBackground(isDark: isDark) ?? (isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase))
                    .ignoresSafeArea()
                LinearGradient(
                    colors: [accent.opacity(isDark ? 0.45 : 0.24), accent.opacity(0.05), .clear],
                    startPoint: .topLeading, endPoint: UnitPoint(x: 0.9, y: 0.75)
                ).ignoresSafeArea()
                ScrollView {
                    DecideBeat(
                        config: config,
                        accent: accent,
                        fg: isDark ? .white : Color(hex: "#1A1A1A"),
                        isDark: isDark,
                        reduceMotion: false,
                        onCommit: {},
                        onResolve: { _ in },
                        debugStartInAct: DebugHarness.value(after: "-decide-phase") == "act",
                        debugStartInReveal: DebugHarness.value(after: "-decide-phase") == "reveal"
                    )
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                }
            }
        }
    }

    // Lands directly on the step flow (the growing-world background), bypassing the
    // plant prologue so the growth keyframes per step can be inspected/screenshotted.
    private struct OnboardingFlowHarness: View {
        let step: Int
        init(step: Int) {
            UserDefaults.standard.set(true, forKey: "ecily_seen_prologue")
            self.step = step
        }
        var body: some View { OnboardingFlowView(initialStep: step) }
    }

    static func findLesson(_ id: String) -> (World, Lesson)? {
        for world in Curriculum.worlds + [Curriculum.demoWorld] {
            if let lesson = world.lessons.first(where: { $0.id == id }) {
                return (world, lesson)
            }
        }
        return nil
    }
}

// MARK: - Message View

struct DebugHarnessMessage: View {
    let text: String
    var body: some View {
        ZStack {
            EcilyDesign.Colors.void.ignoresSafeArea()
            Text(text)
                .font(EcilyDesign.Fonts.mono(14, weight: .semibold))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(32)
        }
    }
}

// MARK: - Autoplay Driver

/// Drives the presented canvas through its interaction states on a timer by
/// walking the live accessibility tree and firing the SAME public hooks an
/// assistive technology would: `accessibilityIncrement()` on adjustable
/// elements (sliders, dials, drag handles) and the canvases' named custom
/// actions (e.g. "Commit my estimate and reveal the real curve"). Production
/// canvas code is untouched, this exercises their existing public state.
@MainActor
final class AutoplayDriver {
    static let shared = AutoplayDriver()
    private var timer: Timer?

    /// Increments fired per adjustable element per beat, enough to sweep a
    /// slider min → mid → max across a few beats without teleporting it.
    private let incrementsPerBeat = 5

    func start(interval: TimeInterval = 1.5) {
        guard timer == nil else { return }
        let t = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            Task { @MainActor [weak self] in self?.beat() }
        }
        timer = t
        RunLoop.main.add(t, forMode: .common)
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func beat() {
        guard let window = activeWindow() else { return }
        var visited = Set<ObjectIdentifier>()
        var elements: [NSObject] = []
        collect(window, into: &elements, visited: &visited, depth: 0)

        for element in elements {
            if element.accessibilityTraits.contains(.adjustable) {
                for _ in 0..<incrementsPerBeat {
                    element.accessibilityIncrement()
                }
            }
            for action in element.accessibilityCustomActions ?? [] {
                if let handler = action.actionHandler {
                    _ = handler(action)
                } else if let target = action.target as? NSObject {
                    _ = target.perform(action.selector, with: action)
                }
            }
        }
    }

    private func activeWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }

    /// Collects accessibility elements from both the static `accessibilityElements`
    /// array, the dynamic element-count protocol, and plain subview recursion, 
    /// SwiftUI surfaces its elements through different paths per container.
    private func collect(_ node: NSObject, into elements: inout [NSObject],
                         visited: inout Set<ObjectIdentifier>, depth: Int) {
        guard depth < 80 else { return }
        let id = ObjectIdentifier(node)
        guard !visited.contains(id) else { return }
        visited.insert(id)

        if node.isAccessibilityElement {
            elements.append(node)
        }

        if let children = node.accessibilityElements as? [NSObject], !children.isEmpty {
            for child in children {
                collect(child, into: &elements, visited: &visited, depth: depth + 1)
            }
        } else {
            let count = node.accessibilityElementCount()
            if count != NSNotFound, count > 0, count < 500 {
                for i in 0..<count {
                    if let child = node.accessibilityElement(at: i) as? NSObject {
                        collect(child, into: &elements, visited: &visited, depth: depth + 1)
                    }
                }
            }
        }

        if let view = node as? UIView {
            for sub in view.subviews {
                collect(sub, into: &elements, visited: &visited, depth: depth + 1)
            }
        }
    }
}
#endif
