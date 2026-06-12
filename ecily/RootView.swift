//
//  RootView.swift
//  ecily
//

import SwiftUI
import FirebaseAuth

struct RootView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel
    @State private var showSplash = true
    @State private var splashAppearedAt = Date()

    var body: some View {
        ZStack {
            if showSplash {
                SplashCinematicView(isComplete: $showSplash)
                    .transition(.opacity)
                    .zIndex(10)

            } else {
                switch authVM.authState {

                case .guest:
                    GuestDemoView()
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.96)),
                            removal: .opacity
                        ))
                        .zIndex(1)

                case .unauthenticated:
                    OnboardingFlowView()
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.96)),
                            removal: .opacity
                        ))
                        .zIndex(1)

                case .authenticated:
                    if userVM.isLoadingUser {
                        EcilyLoadingView()
                            .transition(.opacity)
                            .zIndex(2)

                    } else if userVM.loadFailed {
                        // Fetch/decode failed for an existing user — never fall
                        // through to ProfileSetupView, where a full-document
                        // save could wipe real progress.
                        EcilyLoadFailedView {
                            guard let uid = authVM.currentUser?.uid else { return }
                            Task { await userVM.loadUser(uid: uid) }
                        }
                        .transition(.opacity)
                        .zIndex(2)

                    } else if userVM.isProfileComplete {
                        MainTabView()
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .move(edge: .trailing)),
                                removal: .opacity
                            ))
                            .zIndex(1)

                    } else {
                        ProfileSetupView()
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .move(edge: .bottom)),
                                removal: .opacity
                            ))
                            .zIndex(1)
                    }

                case .loading:
                    EcilyLoadingView()
                        .transition(.opacity)
                        .zIndex(2)
                }
            }
        }
        .animation(EcilyMotion.transition, value: authVM.authState)
        .animation(EcilyMotion.transition, value: userVM.isLoadingUser)
        .animation(.easeInOut(duration: 0.45), value: showSplash)
        // ── KEY FIX: load user data whenever Firebase gives us an authenticated UID ──
        // Without this, returning users who are already logged in get stuck on EcilyLoadingView
        // because loadUser() was only called from the sign-in buttons, never on app relaunch.
        // Using .task(id:) lets SwiftUI cancel and re-fire the load correctly when the UID
        // changes (and once on mount if currentUser is already set), with no unstructured Task.
        .task(id: authVM.currentUser?.uid) {
            guard let uid = authVM.currentUser?.uid else { return }
            if userVM.user == nil {
                await userVM.loadUser(uid: uid)
            }
            // Loading finished — dismiss the splash early (at a ~1.7s floor)
            // instead of always waiting for its own 2.62s exit timer.
            await dismissSplashAfterFloor()
        }
    }

    /// Early splash dismissal once user loading completes. Holds a ~1.7s floor
    /// so the logo choreography gets a beat to settle (letters land at ~1.03s).
    /// Slow loads keep current behavior — SplashCinematicView's own exit timer
    /// (2.62s) still flips `showSplash`, and whichever fires first wins.
    /// Early removal is safe: the splash's `.onDisappear` cancels its choreography.
    private func dismissSplashAfterFloor() async {
        guard showSplash else { return }
        let floor: TimeInterval = 1.7
        let remaining = floor - Date().timeIntervalSince(splashAppearedAt)
        if remaining > 0 {
            try? await Task.sleep(nanoseconds: UInt64(remaining * 1_000_000_000))
            guard !Task.isCancelled else { return }
        }
        guard showSplash else { return }   // splash's own exit timer already won
        withAnimation(.easeInOut(duration: 0.45)) { showSplash = false }
    }
}

// MARK: - Ecily Loading View

/// One brand identity from splash to load: the Cily mascot (no second "coin"
/// character), same #080808 void and brand gold as SplashCinematicView, so the
/// splash → loading handoff reads as one continuous scene.
struct EcilyLoadingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var mascotScale: CGFloat = 0.92
    @State private var mascotOpacity: Double = 0
    @State private var ringScale: CGFloat = 0.92
    @State private var ringOpacity: Double = 0
    @State private var dotsPhase: Int = 0
    @State private var labelOpacity: Double = 0

    private let dotCount = 3

    var body: some View {
        ZStack {
            EcilyDesign.Colors.void.ignoresSafeArea()

            // Ambient glow
            RadialGradient(
                colors: [
                    EcilyDesign.Colors.gold.opacity(0.12),
                    Color.clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: 220
            )
            .blur(radius: 30)
            .ignoresSafeArea()

            VStack(spacing: 36) {
                // Mascot + breathing ring
                ZStack {
                    Circle()
                        .stroke(EcilyDesign.Colors.gold.opacity(0.10), lineWidth: 1)
                        .frame(width: 136, height: 136)
                        .scaleEffect(ringScale)
                        .opacity(ringOpacity)

                    CilyMascotView(size: 96, expression: .happy)
                        .scaleEffect(mascotScale)
                        .opacity(mascotOpacity)
                        .shadow(color: EcilyDesign.Colors.gold.opacity(0.35), radius: 24, y: 6)
                }

                // Label + dots
                VStack(spacing: 14) {
                    Text("ecily")
                        .font(EcilyDesign.Typography.title(.black))
                        .foregroundColor(EcilyDesign.Colors.gold)

                    // Animated loading dots
                    HStack(spacing: 7) {
                        ForEach(0..<dotCount, id: \.self) { i in
                            Circle()
                                .fill(EcilyDesign.Colors.gold)
                                .frame(width: 6, height: 6)
                                .scaleEffect(dotsPhase == i ? 1.5 : 0.7)
                                .opacity(dotsPhase == i ? 1.0 : 0.25)
                                .animation(
                                    EcilyMotion.toggle,
                                    value: dotsPhase
                                )
                        }
                    }
                }
                .opacity(labelOpacity)
            }
        }
        .onAppear { animateIn() }
        .task { await runDotLoop() }
    }

    private func animateIn() {
        // Mascot settles in — continuity from the splash's 118→96 hand-off.
        withAnimation(EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion)) {
            mascotScale = 1.0
            mascotOpacity = 1.0
        }
        withAnimation(EcilyMotion.adapted(EcilyMotion.flow.delay(0.1), reduceMotion: reduceMotion)) {
            ringScale = 1.0
            ringOpacity = 1.0
        }
        // Breathing ring — continuous repeatForever motion, skipped entirely
        // under Reduce Motion (EcilyMotion accessibility pattern).
        if !reduceMotion {
            withAnimation(.easeInOut(duration: 1.4).delay(0.4).repeatForever(autoreverses: true)) {
                ringScale = 1.06
            }
        }
        // Label
        withAnimation(EcilyMotion.adapted(EcilyMotion.flow.delay(0.25), reduceMotion: reduceMotion)) {
            labelOpacity = 1.0
        }
        // Dots pulse loop runs from the lifetime-bound .task in body.
    }

    /// Cancellable dot pulse loop tied to the view lifetime via `.task {}`.
    /// (Discrete state steps, not continuous movement — kept under Reduce Motion.)
    /// SwiftUI cancels the Task when the view disappears, so the loop stops
    /// firing automatically — replacing the old unbounded recursive
    /// DispatchQueue.main.asyncAfter chain that kept running after teardown.
    private func runDotLoop() async {
        // Initial delay matching the original 0.7s before the first pulse.
        if (try? await Task.sleep(nanoseconds: 700_000_000)) == nil { return }
        var index = 0
        while !Task.isCancelled {
            dotsPhase = index % dotCount
            index += 1
            // 0.38s cadence, matching the original timing.
            if (try? await Task.sleep(nanoseconds: 380_000_000)) == nil { return }
        }
    }
}

// MARK: - Load Failed View

/// Shown when an authenticated user's document exists but couldn't be fetched
/// or decoded (`UserViewModel.loadFailed`). Offers a retry instead of routing
/// to ProfileSetupView, which could overwrite real progress.
struct EcilyLoadFailedView: View {
    var onRetry: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    @State private var isRetrying = false

    var body: some View {
        ZStack {
            EcilyDesign.Colors.void.ignoresSafeArea()

            // Atmospheric gradient — failure states get personality too.
            LinearGradient(
                colors: [
                    EcilyDesign.Colors.gold.opacity(0.45),
                    EcilyDesign.Colors.gold.opacity(0.05),
                    .clear
                ],
                startPoint: .topLeading,
                endPoint: UnitPoint(x: 0.9, y: 0.75)
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: EcilyDesign.Spacing.lg) {
                CilyMascotView(size: 88, expression: .worried)
                    .opacity(appeared ? 1 : 0)
                    .scaleEffect(appeared || reduceMotion ? 1 : 0.85)
                    .animation(EcilyMotion.adapted(EcilyMotion.heroDrop, reduceMotion: reduceMotion), value: appeared)
                    .accessibilityHidden(true)

                VStack(spacing: EcilyDesign.Spacing.sm) {
                    Text("Couldn't load your progress")
                        .font(EcilyDesign.Typography.headline())
                        .foregroundColor(EcilyDesign.Colors.textPrimary)

                    Text("Check your connection and try again — everything you've earned is safe.")
                        .font(EcilyDesign.Typography.body())
                        .foregroundColor(EcilyDesign.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared || reduceMotion ? 0 : 8)
                .animation(EcilyMotion.adapted(EcilyMotion.entry(at: 1), reduceMotion: reduceMotion), value: appeared)

                EcilyPrimaryCTA(
                    title: "Try Again",
                    accent: EcilyDesign.Colors.gold,
                    isLoading: isRetrying,
                    loadingTitle: "Retrying…"
                ) {
                    Haptics.medium()
                    isRetrying = true
                    onRetry()
                    // Quiet in-flight state so repeated taps don't dead-end.
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 1_500_000_000)
                        isRetrying = false
                    }
                }
                .opacity(appeared ? 1 : 0)
                .animation(EcilyMotion.adapted(EcilyMotion.entry(at: 2), reduceMotion: reduceMotion), value: appeared)
                .padding(.top, EcilyDesign.Spacing.sm)
            }
            .padding(.horizontal, EcilyDesign.Spacing.screenH)
        }
        .onAppear { appeared = true }
    }
}
