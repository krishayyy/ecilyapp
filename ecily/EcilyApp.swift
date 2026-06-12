//
//  EcilyApp.swift
//  ecily
//
//  Created by Krishay on 4/29/26.
//

import SwiftUI
import FirebaseCore
import GoogleSignIn
import FirebaseCrashlytics

@main
struct EcilyApp: App {
    // CRITICAL: These must be constructed AFTER FirebaseApp.configure() runs.
    // SwiftUI normally inits @StateObject default values BEFORE init() runs,
    // which would crash because AuthViewModel.init() calls Auth.auth() — and
    // Auth.auth() requires FirebaseApp.configure() to have already run.
    // We work around this by declaring them without defaults, then wiring them
    // up inside init() AFTER FirebaseApp.configure().
    @StateObject private var authVM:           AuthViewModel
    @StateObject private var userVM:           UserViewModel
    @StateObject private var stockService:     StockService
    @StateObject private var networkMonitor:   NetworkMonitor
    @StateObject private var groq:             GroqService
    @StateObject private var socialService:    SocialService
    @StateObject private var spendingStore:    SpendingStore
    @StateObject private var weeklyStore:      WeeklyChallengesStore
    @StateObject private var playlistService:  PlaylistService

    init() {
        // 1) Configure Firebase FIRST — every service below depends on this.
        FirebaseApp.configure()
        Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(true)

        // 2) NOW it's safe to construct ViewModels that touch Firebase.
        let userVM = UserViewModel()
        #if DEBUG
        // Visual-verification harness: seed the deterministic mock fixture
        // before the view tree mounts (no-op unless launched with harness args).
        DebugHarness.configureIfActive(userVM: userVM)
        #endif
        _authVM           = StateObject(wrappedValue: AuthViewModel())
        _userVM           = StateObject(wrappedValue: userVM)
        _stockService     = StateObject(wrappedValue: StockService())
        _networkMonitor   = StateObject(wrappedValue: NetworkMonitor())
        _groq             = StateObject(wrappedValue: GroqService())
        _socialService    = StateObject(wrappedValue: SocialService())
        _spendingStore    = StateObject(wrappedValue: SpendingStore())
        _weeklyStore      = StateObject(wrappedValue: WeeklyChallengesStore())
        _playlistService  = StateObject(wrappedValue: PlaylistService())
        // NOTE: the notification permission prompt is NEVER fired on cold launch —
        // it would land on top of the choreographed splash. The system prompt is
        // triggered only from the designed pre-permission sheet
        // (NotificationPrimer.swift), presented from MainTabView after the user's
        // first lesson completion.
    }

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if DebugHarness.isActive {
                // Harness runs skip splash/auth and ALL cold-launch side
                // effects (notification permission, social bootstrap) so
                // screenshots are deterministic and never blocked by alerts.
                DebugHarnessRootView()
                    .environmentObject(authVM)
                    .environmentObject(userVM)
                    .environmentObject(stockService)
                    .environmentObject(networkMonitor)
                    .environmentObject(groq)
                    .environmentObject(socialService)
                    .environmentObject(spendingStore)
                    .environmentObject(weeklyStore)
                    .environmentObject(playlistService)
            } else {
                mainContent
            }
            #else
            mainContent
            #endif
        }
    }

    private var mainContent: some View {
            RootView()
                .environmentObject(authVM)
                .environmentObject(userVM)
                .environmentObject(stockService)
                .environmentObject(networkMonitor)
                .environmentObject(groq)
                .environmentObject(socialService)
                .environmentObject(spendingStore)
                .environmentObject(weeklyStore)
                .environmentObject(playlistService)
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
                .task {
                    // Cold launch side-effects: badge clear + social bootstrap.
                    // Notification permission is intentionally NOT requested here —
                    // see NotificationPrimer.swift for the designed ask moment.
                    NotificationManager.shared.clearBadge()
                    // userVM.user is nil on cold launch until Firestore resolves.
                    // Poll briefly so returning users get bootstrap without waiting for onChange.
                    if userVM.isLoadingUser {
                        for _ in 0..<20 {
                            try? await Task.sleep(nanoseconds: 150_000_000) // 150ms × 20 = 3s max
                            if !userVM.isLoadingUser { break }
                        }
                    }
                    if let uid = userVM.user?.uid {
                        socialService.bootstrap(uid: uid)
                        playlistService.bootstrap(uid: uid)
                    }
                }
                .onChange(of: userVM.user?.uid) { _, newUID in
                    if let uid = newUID {
                        socialService.bootstrap(uid: uid)
                        playlistService.bootstrap(uid: uid)
                    } else {
                        socialService.teardown()
                        playlistService.teardown()
                    }
                }
    }
}
