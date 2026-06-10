//
//  GuestDemoView.swift
//  ecily
//
//  Guest demo experience: age picker → 3 demo lessons → hard paywall
//

import SwiftUI
import FirebaseAuth

// MARK: - Guest Demo Flow

struct GuestDemoView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel

    @StateObject private var guestUserVM = UserViewModel()

    @State private var phase: DemoPhase = .agePicker
    @State private var selectedAgeGroup: AgeGroup = .midTeen
    @State private var currentLessonIndex: Int = 0
    @State private var showingLesson = false
    @State private var needsResume = false

    private enum DemoPhase: Equatable {
        case agePicker, lessonMenu, paywall
    }

    private let demoWorld = Curriculum.demoWorld

    var body: some View {
        ZStack {
            EcilyDesign.Colors.void.ignoresSafeArea()

            switch phase {
            case .agePicker:
                GuestAgePickerView(selectedAgeGroup: $selectedAgeGroup) {
                    guestUserVM.user = EcilyUser.guestUser(ageGroup: selectedAgeGroup)
                    withAnimation(EcilyMotion.transition) {
                        phase = .lessonMenu
                        showingLesson = true
                    }
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .scale(scale: 0.96)),
                    removal: .opacity
                ))

            case .lessonMenu:
                // Interstitial beat between demo lessons — never a black void.
                GuestLessonInterstitialView(
                    lessonNumber: min(currentLessonIndex + 1, demoWorld.lessons.count),
                    totalLessons: demoWorld.lessons.count,
                    needsResume: needsResume,
                    onResume: {
                        needsResume = false
                        showingLesson = true
                    },
                    onExit: { authVM.exitGuestMode() }
                )
                .transition(.opacity)

            case .paywall:
                GuestPaywallView(
                    onSignIn: { authVM.exitGuestMode() },
                    onNotNow: { authVM.exitGuestMode() }
                )
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .bottom)),
                    removal: .opacity
                ))
            }
        }
        .animation(EcilyMotion.transition, value: phase)
        .fullScreenCover(isPresented: $showingLesson, onDismiss: advanceLesson) {
            if currentLessonIndex < demoWorld.lessons.count {
                InteractiveLessonView(world: demoWorld, lesson: demoWorld.lessons[currentLessonIndex])
                    .environmentObject(guestUserVM)
            }
        }
    }

    private func advanceLesson() {
        guard currentLessonIndex < demoWorld.lessons.count else { return }

        // Only an actually finished lesson consumes a trial slot. markLessonComplete
        // publishes locally before LessonView's reward-phase dismiss() runs, so this
        // read is reliable in onDismiss.
        let lessonID = demoWorld.lessons[currentLessonIndex].id
        let completed = guestUserVM.user?.completedLessons.contains(lessonID) ?? false
        guard completed else {
            // Dismissed mid-lesson (e.g. the X) — keep the slot, pause on the
            // interstitial with explicit resume/exit choices.
            needsResume = true
            return
        }

        needsResume = false
        let next = currentLessonIndex + 1
        if next < demoWorld.lessons.count {
            currentLessonIndex = next
            // Let the interstitial beat land, then auto-present the next lesson.
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 1_200_000_000)
                showingLesson = true
            }
        } else {
            withAnimation(EcilyMotion.transition) {
                phase = .paywall
            }
        }
    }
}

// MARK: - Lesson Interstitial

/// 1.2s beat between demo lessons: Cily celebrates, progress reads at a glance,
/// the next lesson auto-presents. Replaces the old blank-void gap.
private struct GuestLessonInterstitialView: View {
    let lessonNumber: Int
    let totalLessons: Int
    var needsResume: Bool = false
    var onResume: () -> Void = {}
    var onExit: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    var body: some View {
        ZStack {
            EcilyDesign.Colors.void.ignoresSafeArea()

            // Atmospheric gold gradient per DESIGN.md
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

            VStack(spacing: 24) {
                CilyMascotView(size: 80, expression: .celebrating)
                    .scaleEffect(appeared || reduceMotion ? 1.0 : 0.8)
                    .opacity(appeared ? 1 : 0)

                Text("Lesson \(lessonNumber) of \(totalLessons)")
                    .font(EcilyDesign.Fonts.display(24, weight: .black))
                    .foregroundColor(.white)
                    .opacity(appeared ? 1 : 0)

                HStack(spacing: 6) {
                    ForEach(1...totalLessons, id: \.self) { i in
                        Capsule()
                            .fill(i <= lessonNumber ? EcilyDesign.Colors.gold : Color.white.opacity(0.15))
                            .frame(width: i == lessonNumber ? 24 : 6, height: 6)
                            .animation(EcilyMotion.toggle, value: lessonNumber)
                    }
                }
                .opacity(appeared ? 1 : 0)

                // Mid-lesson dismissal lands here: the slot is kept, the choice
                // to resume or leave is explicit — never auto-re-present.
                if needsResume {
                    VStack(spacing: 16) {
                        EcilyPrimaryCTA(title: "Continue lesson", icon: "arrow.right", accent: EcilyDesign.Colors.gold) {
                            onResume()
                        }
                        .padding(.horizontal, 24)

                        Button(action: onExit) {
                            Text("Exit demo")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(Color.white.opacity(0.5))
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                    .padding(.top, 16)
                    .opacity(appeared ? 1 : 0)
                }
            }
        }
        .onAppear {
            withAnimation(EcilyMotion.adapted(EcilyMotion.heroDrop, reduceMotion: reduceMotion)) {
                appeared = true
            }
        }
    }
}

// MARK: - Age Picker

private struct GuestAgePickerView: View {
    @Binding var selectedAgeGroup: AgeGroup
    let onContinue: () -> Void

    @State private var appeared = false

    var body: some View {
        VStack(spacing: 0) {
            // Left-anchored editorial header — one clean edge, matching onboarding
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: "person.crop.circle.badge.questionmark")
                    .font(.system(size: 44, weight: .medium))
                    .foregroundStyle(EcilyDesign.Colors.gold)
                    .padding(.bottom, 12)

                Text("Quick question first")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundColor(.white)

                Text("We'll tailor the demo to you.")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.45))
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 96)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 16)

            Spacer().frame(height: 40)

            VStack(spacing: 12) {
                ForEach(AgeGroup.allCases, id: \.self) { group in
                    AgeGroupButton(
                        group: group,
                        isSelected: selectedAgeGroup == group,
                        onTap: { selectedAgeGroup = group }
                    )
                }
            }
            .padding(.horizontal, 24)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)

            Spacer()

            EcilyPrimaryCTA(title: "Start the demo", icon: "arrow.right", accent: EcilyDesign.Colors.gold) {
                onContinue()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
            .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.82).delay(0.1)) {
                appeared = true
            }
        }
    }
}

private struct AgeGroupButton: View {
    let group: AgeGroup
    let isSelected: Bool
    let onTap: () -> Void

    var label: String {
        switch group {
        case .youngTeen: return "Under 16"
        case .midTeen:   return "16 – 18"
        case .olderTeen: return "18+"
        }
    }

    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(label)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(isSelected ? .black : .white)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.black)
                        .font(.system(size: 20, design: .rounded))
                }
            }
            .padding(.horizontal, 20)
            .frame(height: 58)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? EcilyDesign.Colors.gold : EcilyDesign.Colors.darkCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(
                                isSelected ? Color.clear : Color.white.opacity(0.08),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(PressableButtonStyle())
        .animation(EcilyMotion.toggle, value: isSelected)
    }
}

// MARK: - Paywall

struct GuestPaywallView: View {
    let onSignIn: () -> Void
    var onNotNow: () -> Void = {}

    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel

    @State private var appeared = false
    @State private var isLoadingApple = false
    @State private var isLoadingGoogle = false
    @State private var errorMsg: String? = nil

    var body: some View {
        VStack(spacing: 0) {
            // Left-anchored editorial header — one clean edge, matching onboarding
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 44, weight: .medium))
                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                    .padding(.bottom, 8)

                Text("You've got the basics.")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundColor(.white)

                Text("Now make it yours.")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundColor(EcilyDesign.Colors.gold)

                Spacer().frame(height: 12)

                Text("Sign in to unlock 8 worlds, track your progress, and get a personalized learning path.")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.50))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 96)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)

            Spacer()

            VStack(spacing: 12) {
                if let err = errorMsg {
                    Text(err)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(EcilyDesign.Colors.error)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                        .transition(.opacity.combined(with: .offset(y: -4)))
                }

                Button { handleApple() } label: {
                    HStack(spacing: 10) {
                        if isLoadingApple {
                            ProgressView().tint(.black).scaleEffect(0.85)
                        } else {
                            Image(systemName: "apple.logo")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                        }
                        Text("Continue with Apple")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        Capsule()
                            .fill(Color.white)
                            .shadow(color: Color.white.opacity(0.08), radius: 16, y: 4)
                    )
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(isLoadingApple || isLoadingGoogle)

                Button { handleGoogle() } label: {
                    HStack(spacing: 10) {
                        if isLoadingGoogle {
                            ProgressView().tint(.white).scaleEffect(0.85)
                        } else {
                            Text("G")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        Text("Continue with Google")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .overlay(
                                Capsule()
                                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(isLoadingApple || isLoadingGoogle)

                Button(action: onNotNow) {
                    Text("Not now")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.5))
                        .frame(height: 36)
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(isLoadingApple || isLoadingGoogle)

                LegalLinksText()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
            .opacity(appeared ? 1 : 0)
        }
        .background(EcilyDesign.Colors.void.ignoresSafeArea())
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.82).delay(0.15)) {
                appeared = true
            }
        }
    }

    private func handleApple() {
        isLoadingApple = true; errorMsg = nil
        Task {
            do {
                try await authVM.signInWithApple()
                if let uid = authVM.currentUser?.uid {
                    await userVM.loadUser(uid: uid)
                    if userVM.user == nil {
                        await userVM.createNewUser(
                            uid: uid,
                            name: authVM.currentUser?.displayName ?? "Friend",
                            email: authVM.currentUser?.email ?? ""
                        )
                    }
                }
                onSignIn()
            } catch {
                withAnimation(EcilyMotion.snap) { errorMsg = AuthViewModel.friendlyMessage(error) }
            }
            isLoadingApple = false
        }
    }

    private func handleGoogle() {
        isLoadingGoogle = true; errorMsg = nil
        Task {
            do {
                try await authVM.signInWithGoogle()
                if let uid = authVM.currentUser?.uid {
                    await userVM.loadUser(uid: uid)
                    if userVM.user == nil {
                        await userVM.createNewUser(
                            uid: uid,
                            name: authVM.currentUser?.displayName ?? "Friend",
                            email: authVM.currentUser?.email ?? ""
                        )
                    }
                }
                onSignIn()
            } catch {
                withAnimation(EcilyMotion.snap) { errorMsg = AuthViewModel.friendlyMessage(error) }
            }
            isLoadingGoogle = false
        }
    }
}
