//
//  EcilyApp.swift
//  ecily
//
//  Created by Krishay on 4/29/26.
//

import SwiftUI
import FirebaseCore
import GoogleSignIn
// NOTE: Add FirebaseCrashlytics via SPM (File > Add Package Dependencies >
// https://github.com/firebase/firebase-ios-sdk) then uncomment:
// import FirebaseCrashlytics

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
    @StateObject private var classroomService: ClassroomService
    @StateObject private var groq:             GroqService
    @StateObject private var spendingStore:    SpendingStore
    @StateObject private var weeklyStore:      WeeklyChallengesStore

    init() {
        // 1) Configure Firebase FIRST — every service below depends on this.
        FirebaseApp.configure()
        // Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(true)

        // 2) NOW it's safe to construct ViewModels that touch Firebase.
        _authVM           = StateObject(wrappedValue: AuthViewModel())
        _userVM           = StateObject(wrappedValue: UserViewModel())
        _stockService     = StateObject(wrappedValue: StockService())
        _networkMonitor   = StateObject(wrappedValue: NetworkMonitor())
        _classroomService = StateObject(wrappedValue: ClassroomService())
        _groq             = StateObject(wrappedValue: GroqService())
        _spendingStore    = StateObject(wrappedValue: SpendingStore())
        _weeklyStore      = StateObject(wrappedValue: WeeklyChallengesStore())

        // 3) Side-effects that don't block launch.
        Task {
            await NotificationManager.shared.requestPermission()
            NotificationManager.shared.clearBadge()
        }
        // Load cached state-data override, then refresh from the edge.
        // Compiled tables stay authoritative until a payload validates.
        Task {
            await StateDataRemote.shared.bootstrap()
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authVM)
                .environmentObject(userVM)
                .environmentObject(stockService)
                .environmentObject(networkMonitor)
                .environmentObject(classroomService)
                .environmentObject(groq)
                .environmentObject(spendingStore)
                .environmentObject(weeklyStore)
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
}
