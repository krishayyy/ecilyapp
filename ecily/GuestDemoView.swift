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

    private enum DemoPhase: Equatable {
        case agePicker, lessonMenu, paywall
    }

    private let demoWorld = Curriculum.demoWorld

    var body: some View {
        ZStack {
            Color(hex: "#03030A").ignoresSafeArea()

            switch phase {
            case .agePicker:
                GuestAgePickerView(selectedAgeGroup: $selectedAgeGroup) {
                    guestUserVM.user = EcilyUser.guestUser(ageGroup: selectedAgeGroup)
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                        phase = .lessonMenu
                        showingLesson = true
                    }
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .scale(scale: 0.96)),
                    removal: .opacity
                ))

            case .lessonMenu:
                Color(hex: "#03030A").ignoresSafeArea()

            case .paywall:
                GuestPaywallView {
                    authVM.exitGuestMode()
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .bottom)),
                    removal: .opacity
                ))
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: phase)
        .fullScreenCover(isPresented: $showingLesson, onDismiss: advanceLesson) {
            if currentLessonIndex < demoWorld.lessons.count {
                LessonView(world: demoWorld, lesson: demoWorld.lessons[currentLessonIndex])
                    .environmentObject(guestUserVM)
            }
        }
    }

    private func advanceLesson() {
        let next = currentLessonIndex + 1
        if next < demoWorld.lessons.count {
            currentLessonIndex = next
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                showingLesson = true
            }
        } else {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                phase = .paywall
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
            Spacer()

            VStack(spacing: 8) {
                Image(systemName: "person.crop.circle.badge.questionmark")
                    .font(.system(size: 48, weight: .medium))
                    .foregroundStyle(EcilyDesign.Colors.gold)
                    .padding(.bottom, 12)

                Text("Quick question first")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                Text("We'll tailor the demo to you.")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.45))
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 16)

            Spacer().frame(height: 48)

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

            Spacer().frame(height: 32)

            Button(action: onContinue) {
                Text("Start the demo →")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color(hex: "#F5C842"))
                            .shadow(color: Color(hex: "#F5C842").opacity(0.35), radius: 16, y: 6)
                    )
            }
            .padding(.horizontal, 24)
            .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 52)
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
                    .fill(isSelected ? Color(hex: "#F5C842") : Color(hex: "#1A1A26"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(
                                isSelected ? Color.clear : Color.white.opacity(0.08),
                                lineWidth: 1
                            )
                    )
            )
        }
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Paywall

struct GuestPaywallView: View {
    let onSignIn: () -> Void

    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel

    @State private var appeared = false
    @State private var isLoadingApple = false
    @State private var isLoadingGoogle = false
    @State private var errorMsg: String? = nil

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 10) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 48, weight: .medium))
                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                    .padding(.bottom, 8)

                Text("You've got the basics.")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                Text("Now make it yours.")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundColor(Color(hex: "#F5C842"))
                    .multilineTextAlignment(.center)

                Spacer().frame(height: 12)

                Text("Sign in to unlock 8 worlds, track your progress,\nand get a personalized learning path.")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.50))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)

            Spacer().frame(height: 40)

            VStack(spacing: 12) {
                if let err = errorMsg {
                    Text(err)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(hex: "#EF4444"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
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
                    .frame(height: 58)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.white)
                    )
                }
                .disabled(isLoadingApple || isLoadingGoogle)

                Button { handleGoogle() } label: {
                    HStack(spacing: 10) {
                        if isLoadingGoogle {
                            ProgressView().tint(.white).scaleEffect(0.85)
                        } else {
                            Text("G")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: "#4285F4"))
                        }
                        Text("Continue with Google")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color(hex: "#1A1A26"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
                            )
                    )
                }
                .disabled(isLoadingApple || isLoadingGoogle)

                Text("By continuing, you agree to our Terms & Privacy Policy")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.25))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)
            .opacity(appeared ? 1 : 0)

            Spacer().frame(height: 52)
        }
        .background(Color(hex: "#03030A").ignoresSafeArea())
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
                withAnimation(.easeOut(duration: 0.2)) { errorMsg = AuthViewModel.friendlyMessage(error) }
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
                withAnimation(.easeOut(duration: 0.2)) { errorMsg = AuthViewModel.friendlyMessage(error) }
            }
            isLoadingGoogle = false
        }
    }
}
