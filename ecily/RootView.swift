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
        .animation(.spring(response: 0.55, dampingFraction: 0.82), value: authVM.authState)
        .animation(.spring(response: 0.55, dampingFraction: 0.82), value: userVM.isLoadingUser)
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
        }
    }
}

// MARK: - Ecily Loading View

struct EcilyLoadingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var coinRotation: Double = 0
    @State private var coinScale: CGFloat = 0.7
    @State private var coinOpacity: Double = 0
    @State private var ringScale: CGFloat = 0.6
    @State private var ringOpacity: Double = 0
    @State private var dotsPhase: Int = 0
    @State private var labelOpacity: Double = 0
    @State private var outerRingTrim: CGFloat = 0
    @State private var particleOpacity: Double = 0

    private let dotCount = 3

    var body: some View {
        ZStack {
            Color(hex: "#03030A").ignoresSafeArea()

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
            .scaleEffect(coinScale)
            .blur(radius: 30)
            .ignoresSafeArea()

            // Particle field
            SplashStarFieldView()
                .opacity(particleOpacity)
                .ignoresSafeArea()

            VStack(spacing: 36) {
                // Coin + rings
                ZStack {
                    // Outer spinning trim ring
                    Circle()
                        .trim(from: 0, to: outerRingTrim)
                        .stroke(
                            AngularGradient(
                                colors: [
                                    EcilyDesign.Colors.gold.opacity(0.0),
                                    EcilyDesign.Colors.gold.opacity(0.6),
                                    EcilyDesign.Colors.gold
                                ],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 2, lineCap: .round)
                        )
                        .frame(width: 156, height: 156)
                        .rotationEffect(.degrees(coinRotation * 1.4))
                        .opacity(ringOpacity)

                    // Inner breathing ring
                    Circle()
                        .stroke(EcilyDesign.Colors.gold.opacity(0.1), lineWidth: 1)
                        .frame(width: 136, height: 136)
                        .scaleEffect(ringScale)
                        .opacity(ringOpacity)

                    // Coin body
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(hex: "#FFE066"),
                                    Color(hex: "#F5C842"),
                                    Color(hex: "#C8920A")
                                ],
                                center: UnitPoint(x: 0.35, y: 0.3),
                                startRadius: 0,
                                endRadius: 58
                            )
                        )
                        .frame(width: 110, height: 110)
                        .shadow(color: EcilyDesign.Colors.gold.opacity(0.5), radius: 24)
                        .shadow(color: EcilyDesign.Colors.gold.opacity(0.25), radius: 48)
                        .scaleEffect(coinScale)
                        .opacity(coinOpacity)

                    // Tick marks
                    ZStack {
                        ForEach(0..<12, id: \.self) { i in
                            Rectangle()
                                .fill(Color(hex: "#C8920A").opacity(0.55))
                                .frame(width: i % 3 == 0 ? 2.5 : 1.5,
                                       height: i % 3 == 0 ? 9 : 5)
                                .offset(y: -44)
                                .rotationEffect(.degrees(Double(i) * 30))
                        }
                    }
                    .scaleEffect(coinScale)
                    .opacity(coinOpacity)

                    // Face
                    VStack(spacing: 5) {
                        HStack(spacing: 14) {
                            Circle()
                                .fill(Color(hex: "#3A2000"))
                                .frame(width: 9, height: 9)
                            Circle()
                                .fill(Color(hex: "#3A2000"))
                                .frame(width: 9, height: 9)
                        }
                        Path { path in
                            path.move(to: CGPoint(x: 0, y: 0))
                            path.addQuadCurve(
                                to: CGPoint(x: 18, y: 0),
                                control: CGPoint(x: 9, y: 7)
                            )
                        }
                        .stroke(Color(hex: "#3A2000"), lineWidth: 2)
                        .frame(width: 18, height: 8)
                    }
                    .scaleEffect(coinScale)
                    .opacity(coinOpacity)
                }
                .rotationEffect(.degrees(coinRotation))

                // Label + dots
                VStack(spacing: 14) {
                    Text("ecily")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(Color(hex: "#F5C842"))
                        .shadow(color: EcilyDesign.Colors.gold.opacity(0.4), radius: 12)

                    // Animated loading dots
                    HStack(spacing: 7) {
                        ForEach(0..<dotCount, id: \.self) { i in
                            Circle()
                                .fill(EcilyDesign.Colors.gold)
                                .frame(width: 6, height: 6)
                                .scaleEffect(dotsPhase == i ? 1.5 : 0.7)
                                .opacity(dotsPhase == i ? 1.0 : 0.25)
                                .animation(
                                    .spring(response: 0.3, dampingFraction: 0.72),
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
        // Coin appear
        withAnimation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.1)) {
            coinScale = 1.0
            coinOpacity = 1.0
        }
        // Rings
        withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.2)) {
            ringScale = 1.0
            ringOpacity = 1.0
        }
        // Trim ring draw
        withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
            outerRingTrim = 0.75
        }
        // Particles
        withAnimation(.easeOut(duration: 0.5).delay(0.4)) {
            particleOpacity = 0.5
        }
        // Spin + breathing ring — continuous repeatForever motion, skipped
        // entirely under Reduce Motion (EcilyMotion accessibility pattern).
        if !reduceMotion {
            withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                coinRotation = 360
            }
            withAnimation(.easeInOut(duration: 1.4).delay(0.5).repeatForever(autoreverses: true)) {
                ringScale = 1.06
            }
        }
        // Label
        withAnimation(.spring(response: 0.6, dampingFraction: 0.75).delay(0.5)) {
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

    var body: some View {
        ZStack {
            Color(hex: "#03030A").ignoresSafeArea()

            VStack(spacing: EcilyDesign.Spacing.lg) {
                Image(systemName: "wifi.exclamationmark")
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.gold)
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

                Button {
                    Haptics.medium()
                    onRetry()
                } label: {
                    Text("Try Again")
                        .font(EcilyDesign.Typography.body(.semibold))
                        .foregroundColor(Color(hex: "#03030A"))
                        .padding(.horizontal, EcilyDesign.Spacing.xl)
                        .padding(.vertical, 14)
                        .background(Capsule().fill(EcilyDesign.Colors.gold))
                }
                .padding(.top, EcilyDesign.Spacing.sm)
            }
            .padding(.horizontal, EcilyDesign.Spacing.screenH)
        }
    }
}
