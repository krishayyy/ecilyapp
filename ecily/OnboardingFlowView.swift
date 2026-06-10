//
//  OnboardingFlowView.swift
//  ecily
//
//  Premium onboarding — new iPhone × Spotify aesthetic
//  Fast path: Welcome · Name · Age → land in app.
//  Optional "personalize" path (skippable, completable later):
//  Income · Interests/State · Vibe · Ready
//

import SwiftUI
import FirebaseAuth


// MARK: - Interest Model

private struct Interest: Identifiable {
    let id: String
    let icon: String
    let title: String
}

private let allInterests: [Interest] = [
    Interest(id: "saving",     icon: "building.columns.fill",       title: "Saving"),
    Interest(id: "investing",  icon: "chart.line.uptrend.xyaxis",   title: "Investing"),
    Interest(id: "budgeting",  icon: "chart.pie.fill",              title: "Budgeting"),
    Interest(id: "business",   icon: "briefcase.fill",              title: "Business"),
    Interest(id: "credit",     icon: "creditcard.fill",             title: "Credit"),
    Interest(id: "taxes",      icon: "doc.text.fill",               title: "Taxes"),
    Interest(id: "sidehustle", icon: "bolt.circle.fill",            title: "Side Hustles"),
    Interest(id: "car",        icon: "car.fill",                    title: "First Car"),
    Interest(id: "freedom",    icon: "globe.americas.fill",         title: "Financial Freedom"),
]



// MARK: - Flow Root

struct OnboardingFlowView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var groq: GroqService

    var initialStep: Int = 0

    @State private var currentStep: Int = 0
    @State private var direction: Int = 1
    @State private var firstName: String = ""
    @State private var username: String = ""
    @State private var age: Int = 17
    @State private var selectedInterests: [String] = []
    @State private var selectedSituation: MoneySituation = .noIncomeYet
    @State private var selectedState: USState = .california
    @State private var isDarkMode: Bool = true
    @State private var selectedAccent: AccentTheme = .periwinkle
    @State private var isGeneratingPath = false
    // Tracks whether the user opted into the optional personalization path.
    // When false, deferrable steps are skipped and we write sensible defaults.
    @State private var didPersonalize = false

    private var accentColor: Color { selectedAccent.color }
    private var bgColor: Color { isDarkMode ? Color(hex: "#080808") : Color(hex: "#F5F5F5") }

    var body: some View {
        ZStack {
            bgColor
                .animation(.easeInOut(duration: 0.6), value: isDarkMode)
                .ignoresSafeArea()

            AmbientGlow(
                accent: currentStep >= 6 ? accentColor : EcilyDesign.Colors.gold,
                opacity: currentStep >= 6 ? 0.16 : 0.06
            )

            VStack(spacing: 0) {
                if currentStep > 0 && currentStep < 8 {
                    ProgressDots(current: currentStep, total: 7, accent: accentColor, isDark: isDarkMode)
                        .padding(.horizontal, 32)
                        .padding(.top, 58)
                        .padding(.bottom, 12)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }

                // Step content
                ZStack {
                    stepContent(for: currentStep)
                        .id(currentStep)
                        .transition(slideTransition)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(.spring(response: 0.5, dampingFraction: 0.85), value: currentStep)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            var t = Transaction(); t.disablesAnimations = true
            withTransaction(t) { currentStep = initialStep }
        }
    }

    // MARK: - Step Router

    @ViewBuilder
    private func stepContent(for s: Int) -> some View {
        switch s {
        case 0:
            WelcomeStep(onSignIn: advance)
                .id(0)
        case 1:
            NameStep(firstName: $firstName, username: $username, accent: accentColor, isDark: isDarkMode, onNext: advance)
                .id(1)
        case 2:
            AgeStep(age: $age, accent: accentColor, isDark: isDarkMode, onNext: advance, onBack: retreat)
                .id(2)
        case 3:
            PersonalizeChoiceStep(
                firstName: firstName,
                accent: accentColor,
                isDark: isDarkMode,
                onPersonalize: { didPersonalize = true; advance() },
                onSkip: { didPersonalize = false; finish() },
                onBack: retreat
            )
            .id(3)
        case 4:
            IncomeStep(selected: $selectedSituation, accent: accentColor, isDark: isDarkMode, onNext: advance, onBack: retreat, onSkip: advance)
                .id(4)
        case 5:
            InterestsStep(selected: $selectedInterests, selectedState: $selectedState, accent: accentColor, isDark: isDarkMode, onNext: advance, onBack: retreat, onSkip: advance)
                .id(5)
        case 6:
            VibeStep(isDarkMode: $isDarkMode, selectedAccent: $selectedAccent, onNext: advance, onBack: retreat, onSkip: advance)
                .id(6)
        case 7:
            ReadyStep(
                firstName: firstName,
                interestCount: selectedInterests.count,
                accentColor: accentColor,
                isDarkMode: isDarkMode,
                isGenerating: isGeneratingPath,
                onStart: finish,
                onBack: retreat
            )
            .id(7)
        default:
            EmptyView()
        }
    }

    // MARK: - Navigation

    private var slideTransition: AnyTransition {
        .asymmetric(
            insertion: .move(edge: direction > 0 ? .trailing : .leading).combined(with: .opacity),
            removal:   .move(edge: direction > 0 ? .leading  : .trailing).combined(with: .opacity)
        )
    }

    private func advance() { direction = 1;  withAnimation { currentStep = min(currentStep + 1, 7) } }
    private func retreat() { direction = -1; withAnimation { currentStep = max(currentStep - 1, initialStep) } }

    // MARK: - Finish

    private func finish() {
        guard !isGeneratingPath else { return }
        isGeneratingPath = true
        Task {
            if userVM.user == nil, let fbUser = authVM.currentUser {
                await userVM.loadUser(uid: fbUser.uid)
                if userVM.user == nil {
                    await userVM.createNewUser(
                        uid: fbUser.uid,
                        name: firstName.isEmpty ? (fbUser.displayName ?? "Friend") : firstName,
                        email: fbUser.email ?? ""
                    )
                }
            }

            // Map selectedInterests to FinancialGoal where possible
            let mappedGoals: [FinancialGoal] = selectedInterests.compactMap { id in
                switch id {
                case "saving":    return .buildSavings
                case "investing": return .startInvesting
                case "budgeting": return .budgeting
                case "credit":    return .buildCredit
                case "car":       return .buyACar
                default:          return nil
                }
            }

            await userVM.updateOnboarding(
                age: age,
                state: selectedState,
                situation: selectedSituation,
                goals: mappedGoals,
                style: .normal,
                scheme: isDarkMode ? .dark : .light,
                birthday: nil,
                username: username.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
            )
            await userVM.updateAccentTheme(selectedAccent)

            if let user = userVM.user {
                let (worldOrder, message) = await groq.generatePersonalizedPath(user: user)
                await userVM.storePersonalizedPath(worldOrder: worldOrder, message: message)
            }
            isGeneratingPath = false
        }
    }
}

// MARK: - Ambient Glow

private struct AmbientGlow: View {
    let accent: Color
    let opacity: Double

    var body: some View {
        RadialGradient(
            colors: [accent.opacity(opacity), .clear],
            center: .center,
            startRadius: 0,
            endRadius: 220
        )
        .frame(width: 440, height: 440)
        .animation(.easeInOut(duration: 0.5), value: accent.description)
        .ignoresSafeArea()
    }
}

// MARK: - Progress Dots

private struct ProgressDots: View {
    let current: Int
    let total: Int
    let accent: Color
    var isDark: Bool = true

    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...total, id: \.self) { i in
                Circle()
                    .fill(
                        i < current
                            ? accent
                            : i == current
                                ? accent
                                : fg.opacity(0.15)
                    )
                    .frame(
                        width: i == current ? 8 : 6,
                        height: i == current ? 8 : 6
                    )
                    .animation(.spring(response: 0.4, dampingFraction: 0.85), value: current)
            }
        }
    }
}

// MARK: - Screen 1: Welcome

private struct WelcomeStep: View {
    let onSignIn: () -> Void

    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel

    @State private var logoOpacity: Double = 0
    @State private var headlineOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var buttonsOpacity: Double = 0
    @State private var isLoadingApple  = false
    @State private var isLoadingGoogle = false
    @State private var errorMsg: String? = nil

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)

            // Left-anchored mark — one clean edge with the headline (no center-hero)
            logoMark
                .opacity(logoOpacity)
                .offset(y: logoOpacity == 0 ? 8 : 0)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)

            Spacer().frame(height: 24)

            VStack(alignment: .leading, spacing: 12) {
                Text("Build real\nmoney skills.")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .opacity(headlineOpacity)
                    .offset(y: headlineOpacity == 0 ? 8 : 0)

                Text("Everything they didn't teach in school.")
                    .font(EcilyDesign.Fonts.body(15, weight: .medium))
                    .foregroundColor(.white.opacity(0.48))
                    .opacity(subtitleOpacity)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)

            Spacer().frame(height: 30)

            // The middle earns its space — three reasons this isn't homework
            welcomeValueProps
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .opacity(subtitleOpacity)
                .offset(y: subtitleOpacity == 0 ? 8 : 0)

            Spacer()

            VStack(spacing: 12) {
                if let err = errorMsg {
                    Text(err)
                        .font(EcilyDesign.Fonts.body(13, weight: .semibold))
                        .foregroundColor(Color(hex: "#EF4444"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                        .transition(.opacity)
                }

                // Continue with Apple
                Button { handleApple() } label: {
                    HStack(spacing: 10) {
                        if isLoadingApple {
                            ProgressView().tint(.black).scaleEffect(0.85)
                        } else {
                            Image(systemName: "apple.logo")
                                .font(EcilyDesign.Fonts.display(18, weight: .semibold))
                        }
                        Text("Continue with Apple")
                            .font(EcilyDesign.Fonts.body(16, weight: .semibold))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.white)
                            .shadow(color: Color.white.opacity(0.08), radius: 16, y: 4)
                    )
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(isLoadingApple || isLoadingGoogle)

                // Continue with Google
                Button { handleGoogle() } label: {
                    HStack(spacing: 10) {
                        if isLoadingGoogle {
                            ProgressView().tint(.white).scaleEffect(0.85)
                        } else {
                            // Colorful G stand-in using SF symbols + color
                            Text("G")
                                .font(EcilyDesign.Fonts.display(18, weight: .bold))
                                .foregroundColor(Color(hex: "#4285F4"))
                        }
                        Text("Continue with Google")
                            .font(EcilyDesign.Fonts.body(16, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color(hex: "#1C1C24"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(Color.white.opacity(0.10))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(isLoadingApple || isLoadingGoogle)

                Text("By continuing, you agree to our Terms & Privacy Policy")
                    .font(EcilyDesign.Fonts.body(11))
                    .foregroundColor(Color.white.opacity(0.25))
                    .multilineTextAlignment(.center)

                Button { authVM.startGuestMode() } label: {
                    Text("Explore first →")
                        .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.40))
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.top, 4)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 52)
            .opacity(buttonsOpacity)
        }
        .background(welcomeAtmosphere)
        .onAppear {
            if authVM.currentUser != nil { onSignIn(); return }
            withAnimation(.easeOut(duration: 0.5)) { logoOpacity = 1 }
            withAnimation(.easeOut(duration: 0.5).delay(0.2)) { headlineOpacity = 1 }
            withAnimation(.easeOut(duration: 0.5).delay(0.4)) { subtitleOpacity = 1 }
            withAnimation(.easeOut(duration: 0.5).delay(0.6)) { buttonsOpacity = 1 }
        }
    }

    // MARK: Welcome visuals

    private var logoMark: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(
                    colors: [EcilyDesign.Colors.gold, EcilyDesign.Colors.warning],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 64, height: 64)
                .overlay(Circle().strokeBorder(Color.white.opacity(0.20), lineWidth: 1))
                .shadow(color: EcilyDesign.Colors.gold.opacity(0.40), radius: 22, y: 6)
            Text("e")
                .font(.system(size: 30, weight: .black, design: .rounded))
                .foregroundColor(.black.opacity(0.82))
        }
    }

    private var welcomeValueProps: some View {
        VStack(alignment: .leading, spacing: 14) {
            valueProp("chart.line.uptrend.xyaxis", "Trade real stocks with fake money")
            valueProp("graduationcap.fill", "Bite-size lessons, never lectures")
            valueProp("sparkles", "Cily — your AI money coach, 24/7")
        }
    }

    private func valueProp(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(EcilyDesign.Colors.gold)
                .frame(width: 28, height: 28)
                .background(Circle().fill(EcilyDesign.Colors.gold.opacity(0.12)))
            Text(text)
                .font(EcilyDesign.Fonts.body(14, weight: .medium))
                .foregroundColor(.white.opacity(0.74))
        }
    }

    private var welcomeAtmosphere: some View {
        ZStack {
            // Diagonal accent wash — the atmospheric gradient DESIGN.md requires
            LinearGradient(
                colors: [EcilyDesign.Colors.gold.opacity(0.16),
                         EcilyDesign.Colors.gold.opacity(0.03), .clear],
                startPoint: .topLeading, endPoint: UnitPoint(x: 0.9, y: 0.75))
            // Soft bloom behind the mark + headline
            RadialGradient(
                colors: [EcilyDesign.Colors.gold.opacity(0.20), .clear],
                center: UnitPoint(x: 0.26, y: 0.30), startRadius: 0, endRadius: 330)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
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

// MARK: - Screen 2: Name + Handle

private struct NameStep: View {
    @Binding var firstName: String
    @Binding var username: String
    let accent: Color
    var isDark: Bool = true
    let onNext: () -> Void

    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }

    @FocusState private var focusedField: NameField?
    @State private var appeared = false
    @State private var usernameError: String? = nil
    @State private var usernameFilteredHint = false

    enum NameField { case name, handle }

    private var sanitizedHandle: String {
        username.lowercased()
            .filter { $0.isLetter || $0.isNumber || $0 == "_" }
    }

    private var handleValid: Bool {
        sanitizedHandle.count >= 3 && sanitizedHandle.count <= 20
    }

    private var canContinue: Bool {
        firstName.count >= 2 && handleValid
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 32) {
                Text("What should we\ncall you?")
                    .font(EcilyDesign.Fonts.display(32, weight: .black))
                    .foregroundColor(fg)
                    .multilineTextAlignment(.center)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 16)
                    .animation(.spring(response: 0.5, dampingFraction: 0.85).delay(0.05), value: appeared)

                VStack(spacing: 20) {
                    // Name field
                    VStack(alignment: .leading, spacing: 6) {
                        Text("YOUR NAME")
                            .font(EcilyDesign.Fonts.display(10, weight: .bold))
                            .foregroundColor(fg.opacity(0.35))
                            .opacity(appeared ? 1 : 0)
                        TextField("", text: $firstName, prompt:
                            Text("First name").foregroundColor(fg.opacity(0.2))
                        )
                        .font(EcilyDesign.Fonts.display(26, weight: .black))
                        .foregroundColor(fg)
                        .focused($focusedField, equals: .name)
                        .tint(EcilyDesign.Colors.gold)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.words)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .handle }
                        .onChange(of: firstName) { _, new in
                            // Auto-suggest handle if user hasn't typed one yet
                            if username.isEmpty || username == autoHandle(from: new.dropLast()) {
                                username = autoHandle(from: new)
                            }
                        }
                        Rectangle()
                            .fill(focusedField == .name ? accent : fg.opacity(0.18))
                            .frame(height: 1)
                            .animation(.easeInOut(duration: 0.2), value: focusedField == .name)
                    }

                    // Handle field
                    VStack(alignment: .leading, spacing: 6) {
                        Text("YOUR HANDLE")
                            .font(EcilyDesign.Fonts.display(10, weight: .bold))
                            .foregroundColor(fg.opacity(0.35))
                        HStack(spacing: 2) {
                            Text("@")
                                .font(EcilyDesign.Fonts.display(26, weight: .black))
                                .foregroundColor(accent.opacity(0.7))
                            TextField("", text: $username, prompt:
                                Text("yourhandle").foregroundColor(fg.opacity(0.2))
                            )
                            .font(EcilyDesign.Fonts.display(26, weight: .black))
                            .foregroundColor(fg)
                            .focused($focusedField, equals: .handle)
                            .tint(accent)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .submitLabel(.done)
                            .onSubmit { if canContinue { onNext() } }
                            .onChange(of: username) { _, new in
                                let filtered = new.lowercased().filter { $0.isLetter || $0.isNumber || $0 == "_" }
                                if filtered != new.lowercased() {
                                    usernameFilteredHint = true
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                                        usernameFilteredHint = false
                                    }
                                }
                                username = filtered
                                usernameError = nil
                            }
                        }
                        Rectangle()
                            .fill(focusedField == .handle ? accent : fg.opacity(0.18))
                            .frame(height: 1)
                            .animation(.easeInOut(duration: 0.2), value: focusedField == .handle)

                        // Validation hint
                        Group {
                            if usernameFilteredHint {
                                Text("Only letters, numbers, and _ allowed")
                                    .foregroundColor(Color(hex: "#F59E0B"))
                            } else if !username.isEmpty && !handleValid {
                                Text(username.count < 3 ? "At least 3 characters" : "Max 20 characters")
                                    .foregroundColor(Color(hex: "#EF4444"))
                            } else if handleValid {
                                HStack(spacing: 4) {
                                    Text("@\(username) looks good")
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 11))
                                }
                                .foregroundColor(accent)
                            } else {
                                Text("3–20 chars, letters, numbers, underscores")
                                    .foregroundColor(fg.opacity(0.25))
                            }
                        }
                        .font(EcilyDesign.Fonts.display(11, weight: .medium))
                        .animation(.easeInOut(duration: 0.15), value: handleValid)
                        .animation(.easeInOut(duration: 0.15), value: usernameFilteredHint)
                    }
                }
                .padding(.horizontal, 40)
                .opacity(appeared ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.85).delay(0.1), value: appeared)
            }

            Spacer()

            Button { if canContinue { onNext() } } label: {
                Text("Continue")
                    .font(EcilyDesign.Fonts.body(17, weight: .semibold))
                    .foregroundColor(canContinue ? .black : fg.opacity(0.3))
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(canContinue ? EcilyDesign.Colors.gold : fg.opacity(0.08))
                    )
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(!canContinue)
            .padding(.horizontal, 20)
            .padding(.bottom, 52)
            .animation(.easeInOut(duration: 0.2), value: canContinue)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85).delay(0.05)) { appeared = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { focusedField = .name }
        }
    }

    private func autoHandle(from name: Substring) -> String {
        String(name).lowercased()
            .filter { $0.isLetter || $0.isNumber || $0 == "_" }
            .prefix(16)
            .description
    }

    private func autoHandle(from name: String) -> String {
        name.lowercased()
            .filter { $0.isLetter || $0.isNumber || $0 == "_" }
            .prefix(16)
            .description
    }
}

// MARK: - Screen 3: Age

private struct AgeStep: View {
    @Binding var age: Int
    let accent: Color
    var isDark: Bool = true
    let onNext: () -> Void
    let onBack: () -> Void

    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }

    private let minAge = 13
    private let maxAge = 99

    private var ageGroupLabel: String {
        switch age {
        case 13...15: return "Just Starting Out"
        case 16...18: return "High School Explorer"
        case 19...22: return "College & Career"
        default:      return "Young Professional"
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Back
            HStack {
                Button { onBack() } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(EcilyDesign.Fonts.display(14, weight: .bold))
                        Text("Back").font(EcilyDesign.Fonts.body(14, weight: .semibold))
                    }
                    .foregroundColor(fg.opacity(0.4))
                }
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            Spacer()

            VStack(spacing: 8) {
                Text("How old are you?")
                    .font(EcilyDesign.Fonts.display(32, weight: .black))
                    .foregroundColor(fg)

                Text("This personalizes your experience.")
                    .font(EcilyDesign.Fonts.body(14))
                    .foregroundColor(fg.opacity(0.4))
            }
            .multilineTextAlignment(.center)

            Spacer().frame(height: 40)

            // Stepper display
            HStack(spacing: 28) {
                Button {
                    if age > minAge {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { age -= 1 }
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "#1A1A26"))
                            .frame(width: 44, height: 44)
                        Image(systemName: "chevron.left")
                            .font(EcilyDesign.Fonts.display(16, weight: .bold))
                            .foregroundColor(age > minAge ? .white : .white.opacity(0.2))
                    }
                }

                Text("\(age)")
                    .font(EcilyDesign.Fonts.display(72, weight: .black))
                    .foregroundColor(fg)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.4, dampingFraction: 0.85), value: age)
                    .frame(minWidth: 110)

                Button {
                    if age < maxAge {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { age += 1 }
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "#1A1A26"))
                            .frame(width: 44, height: 44)
                        Image(systemName: "chevron.right")
                            .font(EcilyDesign.Fonts.display(16, weight: .bold))
                            .foregroundColor(age < maxAge ? .white : .white.opacity(0.2))
                    }
                }
            }

            // Age group label
            Group {
                if age < minAge {
                    Text("You must be 13+ to continue.")
                        .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                        .foregroundColor(Color(hex: "#EF4444"))
                } else {
                    Text(ageGroupLabel)
                        .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                        .foregroundColor(fg.opacity(0.6))
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: age)
            .padding(.top, 16)

            Spacer()

            Button { onNext() } label: {
                Text("That's me")
                    .font(EcilyDesign.Fonts.body(17, weight: .semibold))
                    .foregroundColor(age >= minAge ? .black : fg.opacity(0.3))
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(age >= minAge ? accent : fg.opacity(0.08))
                    )
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(age < minAge)
            .padding(.horizontal, 20)
            .padding(.bottom, 52)
        }
    }
}

// MARK: - Screen: Personalize Fork (optional path entry)

private struct PersonalizeChoiceStep: View {
    let firstName: String
    let accent: Color
    var isDark: Bool = true
    let onPersonalize: () -> Void
    let onSkip: () -> Void
    let onBack: () -> Void

    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }

    @State private var appeared = false

    private struct Perk {
        let icon: String
        let title: String
        let subtitle: String
    }

    private let perks: [Perk] = [
        Perk(icon: "wand.and.stars",            title: "A path built for you",   subtitle: "Lessons ordered around your goals"),
        Perk(icon: "paintbrush.pointed.fill",   title: "Your own look",          subtitle: "Pick a theme and accent color"),
        Perk(icon: "target",                    title: "Smarter coaching",       subtitle: "Tips that fit your money situation"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Back
            HStack {
                Button { onBack() } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(EcilyDesign.Fonts.display(14, weight: .bold))
                        Text("Back").font(EcilyDesign.Fonts.body(14, weight: .semibold))
                    }
                    .foregroundColor(fg.opacity(0.4))
                }
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            Spacer()

            VStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(EcilyDesign.Fonts.display(28, weight: .medium))
                    .foregroundColor(EcilyDesign.Colors.gold)

                Text(firstName.isEmpty ? "Make it yours?" : "Make it yours,\n\(firstName)?")
                    .font(EcilyDesign.Fonts.display(32, weight: .black))
                    .foregroundColor(fg)
                    .multilineTextAlignment(.center)

                Text("Takes about 30 seconds. You can always do this later.")
                    .font(EcilyDesign.Fonts.body(14))
                    .foregroundColor(fg.opacity(0.4))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer().frame(height: 32)

            VStack(spacing: 14) {
                ForEach(Array(perks.enumerated()), id: \.offset) { index, perk in
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(accent.opacity(0.16))
                                .frame(width: 44, height: 44)
                            Image(systemName: perk.icon)
                                .font(EcilyDesign.Fonts.display(17, weight: .semibold))
                                .foregroundColor(accent)
                                .symbolRenderingMode(.hierarchical)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(perk.title)
                                .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                                .foregroundColor(fg)
                            Text(perk.subtitle)
                                .font(EcilyDesign.Fonts.body(13))
                                .foregroundColor(fg.opacity(0.45))
                        }
                        Spacer()
                    }
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 12)
                    .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(Double(index) * 0.07), value: appeared)
                }
            }
            .padding(.horizontal, 28)

            Spacer()

            VStack(spacing: 12) {
                Button { onPersonalize() } label: {
                    Text("Personalize")
                        .font(EcilyDesign.Fonts.body(17, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(accent)
                                .shadow(color: accent.opacity(0.28), radius: 12, y: 5)
                        )
                }
                .buttonStyle(PressableButtonStyle())

                Button { onSkip() } label: {
                    Text("Skip for now")
                        .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                        .foregroundColor(fg.opacity(0.45))
                        .frame(maxWidth: .infinity)
                        .frame(height: 28)
                }
                .buttonStyle(PressableButtonStyle())
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 48)
        }
        .onAppear {
            withAnimation { appeared = true }
        }
    }
}

// MARK: - Screen: Income (optional)

private struct IncomeStep: View {
    @Binding var selected: MoneySituation
    let accent: Color
    var isDark: Bool = true
    let onNext: () -> Void
    let onBack: () -> Void
    let onSkip: () -> Void

    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }

    private struct IncomeOption {
        let situation: MoneySituation
        let icon: String
        let title: String
        let subtitle: String
    }

    private let options: [IncomeOption] = [
        IncomeOption(situation: .noIncomeYet,    icon: "graduationcap.fill",  title: "No income yet",      subtitle: "Student or not working"),
        IncomeOption(situation: .allowanceGifts, icon: "gift.fill",           title: "Allowance or gifts", subtitle: "Parents, birthdays, etc."),
        IncomeOption(situation: .partTimeJob,    icon: "clock.badge.checkmark.fill", title: "Part-time job", subtitle: "Working some hours"),
        IncomeOption(situation: .fullTimeJob,    icon: "briefcase.fill",      title: "Full-time job",      subtitle: "Regular paycheck"),
    ]

    @State private var appeared = false

    var body: some View {
        VStack(spacing: 0) {
            // Back + Skip
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(fg.opacity(0.55))
                        .frame(width: 44, height: 44)
                }
                Spacer()
                Button(action: onSkip) {
                    Text("Skip")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(fg.opacity(0.45))
                        .frame(height: 44)
                        .padding(.horizontal, 4)
                }
                .buttonStyle(PressableButtonStyle())
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            // Header
            VStack(spacing: 8) {
                Text("Where's your money\ncoming from?")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(fg)
                    .multilineTextAlignment(.center)
                    .padding(.top, 32)

                Text("Helps us personalize your lessons.")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(fg.opacity(0.45))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 28)

            Spacer().frame(height: 36)

            // Options
            VStack(spacing: 12) {
                ForEach(Array(options.enumerated()), id: \.element.situation.rawValue) { index, option in
                    Button {
                        withAnimation(.spring(response: 0.30, dampingFraction: 0.78)) {
                            selected = option.situation
                        }
                    } label: {
                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(selected == option.situation
                                          ? accent.opacity(0.20)
                                          : fg.opacity(0.06))
                                    .frame(width: 48, height: 48)
                                Image(systemName: option.icon)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(selected == option.situation ? accent : fg.opacity(0.55))
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(option.title)
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundStyle(fg)
                                Text(option.subtitle)
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundStyle(fg.opacity(0.45))
                            }

                            Spacer()

                            if selected == option.situation {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundStyle(accent)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(selected == option.situation
                                      ? accent.opacity(0.10)
                                      : fg.opacity(0.05))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .strokeBorder(
                                            selected == option.situation ? accent.opacity(0.50) : fg.opacity(0.10),
                                            lineWidth: 1
                                        )
                                )
                        )
                    }
                    .buttonStyle(PressableButtonStyle())
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 12)
                    .animation(.spring(response: 0.40, dampingFraction: 0.80).delay(Double(index) * 0.07), value: appeared)
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            // Continue
            Button(action: onNext) {
                Text("Continue")
                    .font(.system(size: 17, weight: .black, design: .rounded))
                    .foregroundStyle(Color(hex: "#080808"))
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Capsule().fill(accent))
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .onAppear {
            withAnimation { appeared = true }
        }
    }
}

// MARK: - Screen 4: Interests

private struct InterestsStep: View {
    @Binding var selected: [String]
    @Binding var selectedState: USState
    let accent: Color
    var isDark: Bool = true
    let onNext: () -> Void
    let onBack: () -> Void
    let onSkip: () -> Void

    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }

    private let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { onBack() } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(EcilyDesign.Fonts.display(14, weight: .bold))
                        Text("Back").font(EcilyDesign.Fonts.body(14, weight: .semibold))
                    }
                    .foregroundColor(fg.opacity(0.4))
                }
                Spacer()
                Button { onSkip() } label: {
                    Text("Skip")
                        .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                        .foregroundColor(fg.opacity(0.4))
                }
                .buttonStyle(PressableButtonStyle())
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            VStack(spacing: 8) {
                Text("What do you want\nto learn?")
                    .font(EcilyDesign.Fonts.display(32, weight: .black))
                    .foregroundColor(fg)
                    .multilineTextAlignment(.center)

                Text("Pick everything that interests you.")
                    .font(EcilyDesign.Fonts.body(14))
                    .foregroundColor(fg.opacity(0.4))
            }
            .padding(.top, 8)

            Spacer().frame(height: 24)

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(allInterests) { interest in
                    let isSelected = selected.contains(interest.id)
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            if isSelected {
                                selected.removeAll { $0 == interest.id }
                            } else {
                                selected.append(interest.id)
                            }
                        }
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: interest.icon)
                                .font(EcilyDesign.Fonts.display(22, weight: .semibold))
                                .foregroundColor(isSelected ? accent : fg.opacity(0.55))
                                .symbolRenderingMode(.hierarchical)
                            Text(interest.title)
                                .font(EcilyDesign.Fonts.body(12, weight: .semibold))
                                .foregroundColor(fg.opacity(isSelected ? 1 : 0.6))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 90)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(isSelected ? accent.opacity(0.18) : fg.opacity(0.05))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .strokeBorder(
                                            isSelected ? accent.opacity(0.55) : Color(.separator),
                                            lineWidth: 1
                                        )
                                )
                        )
                        .scaleEffect(1.0)
                        .shadow(color: isSelected ? accent.opacity(0.3) : .clear, radius: 12, y: 4)
                    }
                    .buttonStyle(PressableButtonStyle())
                    .animation(.spring(response: 0.4, dampingFraction: 0.85), value: isSelected)
                }
            }
            .padding(.horizontal, 20)

            Spacer()

            // State picker — compact, inline
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "location.fill")
                        .font(EcilyDesign.Fonts.display(10))
                        .foregroundColor(fg.opacity(0.35))
                    Text("YOUR STATE")
                        .font(EcilyDesign.Fonts.display(10, weight: .bold))
                        .foregroundColor(fg.opacity(0.35))
                }

                Menu {
                    ForEach(USState.allCases) { state in
                        Button(state.displayName) { selectedState = state }
                    }
                } label: {
                    HStack {
                        Text(selectedState.displayName)
                            .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                            .foregroundColor(fg)
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                            .foregroundColor(fg.opacity(0.4))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(fg.opacity(0.07))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(fg.opacity(0.12), lineWidth: 1)
                            )
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            Button { onNext() } label: {
                Text(selected.isEmpty ? "Select at least one" : "Continue · \(selected.count) picked")
                    .font(EcilyDesign.Fonts.body(17, weight: .semibold))
                    .foregroundColor(selected.isEmpty ? fg.opacity(0.3) : .black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(selected.isEmpty ? fg.opacity(0.08) : accent)
                    )
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(selected.isEmpty)
            .padding(.horizontal, 20)
            .padding(.bottom, 52)
        }
    }
}

// MARK: - Screen 5: Vibe (Black/White + Atmospheric Accent)

private struct VibeStep: View {
    @Binding var isDarkMode: Bool
    @Binding var selectedAccent: AccentTheme
    let onNext: () -> Void
    let onBack: () -> Void
    let onSkip: () -> Void

    @State private var phase: VibePicker = .background

    enum VibePicker { case background, accent }

    private var bg: Color { isDarkMode ? Color(hex: "#080808") : Color(hex: "#F5F5F5") }
    private var fg: Color { isDarkMode ? .white : Color(hex: "#0A0A0A") }

    var body: some View {
        ZStack {
            bg.ignoresSafeArea().animation(.easeInOut(duration: 0.55), value: isDarkMode)

            if phase == .accent {
                RadialGradient(
                    colors: [selectedAccent.color.opacity(0.22), .clear],
                    center: UnitPoint(x: 1.15, y: -0.15),
                    startRadius: 0,
                    endRadius: 520
                )
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.65), value: selectedAccent.rawValue)
            }

            if phase == .background {
                backgroundPicker
                    .transition(.opacity.combined(with: .offset(y: 8)))
            } else {
                accentPicker
                    .transition(.opacity.combined(with: .offset(y: 8)))
            }
        }
        .animation(.easeInOut(duration: 0.4), value: phase)
    }

    private var backgroundPicker: some View {
        VStack(spacing: 0) {
            HStack {
                Button { onBack() } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(EcilyDesign.Fonts.display(14, weight: .bold))
                        Text("Back").font(EcilyDesign.Fonts.body(14, weight: .semibold))
                    }
                    .foregroundColor(fg.opacity(0.45))
                }
                Spacer()
                Button { onSkip() } label: {
                    Text("Skip")
                        .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                        .foregroundColor(fg.opacity(0.45))
                }
                .buttonStyle(PressableButtonStyle())
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            Spacer()

            VStack(spacing: 8) {
                Text("Your canvas.")
                    .font(EcilyDesign.Fonts.display(36, weight: .black))
                    .foregroundColor(fg)
                Text("Start with the material.")
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundColor(fg.opacity(0.4))
            }

            Spacer().frame(height: 48)

            HStack(spacing: 16) {
                materialSlab(label: "Dark", sublabel: "Obsidian", slabBg: Color(hex: "#080808"), textColor: .white, isDark: true)
                materialSlab(label: "Light", sublabel: "Alabaster", slabBg: Color(hex: "#F5F5F5"), textColor: Color(hex: "#0A0A0A"), isDark: false)
            }
            .padding(.horizontal, 24)

            Spacer()
        }
    }

    private func materialSlab(label: String, sublabel: String, slabBg: Color, textColor: Color, isDark: Bool) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            self.isDarkMode = isDark
            withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) { phase = .accent }
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(slabBg)
                    .frame(height: 200)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(textColor.opacity(0.12), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.35), radius: 20, y: 8)
                VStack(spacing: 6) {
                    Text(label)
                        .font(EcilyDesign.Fonts.display(22, weight: .black))
                        .foregroundColor(textColor)
                    Text(sublabel)
                        .font(EcilyDesign.Fonts.body(12))
                        .foregroundColor(textColor.opacity(0.4))
                }
            }
        }
        .buttonStyle(PressableButtonStyle())
        .frame(maxWidth: .infinity)
    }

    private var accentPicker: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    withAnimation(.easeInOut(duration: 0.4)) { phase = .background }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(EcilyDesign.Fonts.display(14, weight: .bold))
                        Text("Back").font(EcilyDesign.Fonts.body(14, weight: .semibold))
                    }
                    .foregroundColor(fg.opacity(0.45))
                }
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            Spacer()

            VStack(spacing: 8) {
                Text("Your color.")
                    .font(EcilyDesign.Fonts.display(36, weight: .black))
                    .foregroundColor(fg)
                Text("It'll show up throughout the app.")
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundColor(fg.opacity(0.4))
            }

            Spacer().frame(height: 36)

            // Tall color slab grid — 5 cards in a row
            HStack(spacing: 10) {
                ForEach(AccentTheme.allCases, id: \.self) { theme in
                    let isSelected = theme == selectedAccent
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                            selectedAccent = theme
                        }
                    } label: {
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(theme.color)

                            // Label at bottom
                            Text(theme.label)
                                .font(EcilyDesign.Fonts.body(10, weight: .semibold))
                                .foregroundColor(.white.opacity(0.85))
                                .padding(.bottom, 12)

                            // Selected ring
                            if isSelected {
                                RoundedRectangle(cornerRadius: 20)
                                    .strokeBorder(Color.white.opacity(0.85), lineWidth: 2)
                            }
                        }
                        .frame(height: 150)
                        .scaleEffect(isSelected ? 1.05 : 1.0)
                        .shadow(
                            color: theme.color.opacity(isSelected ? 0.55 : 0.12),
                            radius: isSelected ? 18 : 6,
                            y: isSelected ? 8 : 3
                        )
                    }
                    .buttonStyle(PressableButtonStyle())
                    .animation(.spring(response: 0.32, dampingFraction: 0.72), value: isSelected)
                }
            }
            .padding(.horizontal, 20)

            Spacer()

            Button { onNext() } label: {
                Text("This is me →")
                    .font(EcilyDesign.Fonts.body(17, weight: .semibold))
                    .foregroundColor(isDarkMode ? .black : .white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(selectedAccent.color)
                            .shadow(color: selectedAccent.color.opacity(0.28), radius: 12, y: 5)
                    )
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.horizontal, 20)
            .padding(.bottom, 52)
        }
    }
}

// MARK: - Screen 6: Ready

private struct ReadyStep: View {
    let firstName: String
    let interestCount: Int
    let accentColor: Color
    let isDarkMode: Bool
    let isGenerating: Bool
    let onStart: () -> Void
    let onBack: () -> Void

    @State private var pulse = false
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { onBack() } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(EcilyDesign.Fonts.display(14, weight: .bold))
                        Text("Back").font(EcilyDesign.Fonts.body(14, weight: .semibold))
                    }
                    .foregroundColor(isDarkMode ? Color.white.opacity(0.4) : Color(hex: "#1A1A1A").opacity(0.4))
                }
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            Spacer()

            VStack(spacing: 0) {
                Image(systemName: "sparkle")
                    .font(EcilyDesign.Fonts.display(24, weight: .medium))
                    .foregroundColor(EcilyDesign.Colors.gold)
                    .scaleEffect(pulse ? 1.15 : 1.0)
                    .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: pulse)

                Spacer().frame(height: 24)

                VStack(spacing: 12) {
                    Text("You're ready,\n\(firstName.isEmpty ? "friend" : firstName).")
                        .font(EcilyDesign.Fonts.display(38, weight: .black))
                        .foregroundColor(isDarkMode ? .white : Color(hex: "#1A1A1A"))
                        .multilineTextAlignment(.center)

                    Text("Your personalized finance journey starts now.")
                        .font(EcilyDesign.Fonts.body(16))
                        .foregroundColor(isDarkMode ? Color.white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50))
                        .multilineTextAlignment(.center)
                }

                Spacer().frame(height: 40)

                HStack(spacing: 10) {
                    SummaryPill(text: "\(interestCount) Topics selected", accent: accentColor, isDarkMode: isDarkMode)
                    SummaryPill(text: isDarkMode ? "Dark mode" : "Light mode", accent: accentColor, isDarkMode: isDarkMode)
                }
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)

            Spacer()

            Button { onStart() } label: {
                HStack(spacing: 8) {
                    if isGenerating {
                        ProgressView().tint(.white).scaleEffect(0.85)
                        Text("Building your path...")
                            .font(EcilyDesign.Fonts.body(17, weight: .semibold))
                    } else {
                        Text("Start Learning")
                            .font(EcilyDesign.Fonts.body(17, weight: .semibold))
                        Image(systemName: "arrow.right")
                            .font(EcilyDesign.Fonts.display(15, weight: .bold))
                    }
                }
                .foregroundColor(isGenerating ? .white.opacity(0.7) : .black)
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(accentColor)
                        .shadow(color: accentColor.opacity(0.2), radius: 10, y: 4)
                )
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(isGenerating)
            .padding(.horizontal, 16)
            .padding(.bottom, 52)
        }
        .onAppear {
            pulse = true
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85).delay(0.1)) { appeared = true }
        }
    }
}

private struct SummaryPill: View {
    let text: String
    let accent: Color
    var isDarkMode: Bool = true

    var body: some View {
        Text(text)
            .font(EcilyDesign.Fonts.body(12, weight: .semibold))
            .foregroundColor(isDarkMode ? Color.white.opacity(0.8) : Color(hex: "#1A1A1A").opacity(0.65))
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(
                Capsule()
                    .fill(isDarkMode ? Color.white.opacity(0.07) : Color.black.opacity(0.05))
                    .overlay(Capsule().strokeBorder(accent.opacity(0.3), lineWidth: 1))
            )
    }
}
