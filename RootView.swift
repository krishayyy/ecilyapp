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

                case .unauthenticated:
                    OnboardingFlowView()
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.96)),
                            removal: .opacity
                        ))
                        .zIndex(1)

                case .authenticated:
                    if userVM.isLoadingUser {
                        // ── Cinematic loading screen while Firebase resolves ──
                        EcilyLoadingView()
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
        .onChange(of: authVM.currentUser) { _, newUser in
            guard let uid = newUser?.uid else { return }
            if userVM.user == nil {
                Task { await userVM.loadUser(uid: uid) }
            }
        }
        .task {
            // Also fire immediately in case currentUser is already set when the view mounts
            if let uid = authVM.currentUser?.uid, userVM.user == nil {
                await userVM.loadUser(uid: uid)
            }
        }
    }
}

// MARK: - Ecily Loading View

struct EcilyLoadingView: View {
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
            SplashParticleFieldView()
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
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "#FFE066"), EcilyDesign.Colors.gold],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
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
                                    .spring(response: 0.3, dampingFraction: 0.55),
                                    value: dotsPhase
                                )
                        }
                    }
                }
                .opacity(labelOpacity)
            }
        }
        .onAppear { animateIn() }
    }

    private func animateIn() {
        // Coin appear
        withAnimation(.spring(response: 0.7, dampingFraction: 0.62).delay(0.1)) {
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
        withAnimation(.easeIn(duration: 0.6).delay(0.4)) {
            particleOpacity = 0.5
        }
        // Spin
        withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
            coinRotation = 360
        }
        // Breathing ring
        withAnimation(.easeInOut(duration: 1.4).delay(0.5).repeatForever(autoreverses: true)) {
            ringScale = 1.06
        }
        // Label
        withAnimation(.spring(response: 0.6, dampingFraction: 0.75).delay(0.5)) {
            labelOpacity = 1.0
        }
        // Dots pulse loop
        startDotLoop()
    }

    private func startDotLoop() {
        var index = 0
        func step() {
            dotsPhase = index % dotCount
            index += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.38) { step() }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { step() }
    }
}
