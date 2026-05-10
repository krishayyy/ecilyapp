//
//  OnboardingFlowView.swift
//  ecily
//
//  Premium onboarding — new iPhone × Spotify aesthetic
//  6 screens: Welcome · Name · Age · Interests · Vibe · Ready
//

import SwiftUI
import FirebaseAuth

// MARK: - Local Design Tokens

private enum OPalette {
    static let gold     = Color(hex: "#F59E0B")
    static let amber    = Color(hex: "#D97706")
    static let inkDark  = Color(hex: "#0A0A0A")

    static func darkCard(_ opacity: Double = 1) -> Color {
        Color(hex: "#1A1A26").opacity(opacity)
    }
}

private enum OFont {
    static func display(_ size: CGFloat, _ weight: Font.Weight = .black) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
    static func body(_ size: CGFloat, _ weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

// MARK: - Interest Model

private struct Interest: Identifiable {
    let id: String
    let emoji: String
    let title: String
}

private let allInterests: [Interest] = [
    Interest(id: "saving",     emoji: "🏦", title: "Saving"),
    Interest(id: "investing",  emoji: "📈", title: "Investing"),
    Interest(id: "budgeting",  emoji: "💰", title: "Budgeting"),
    Interest(id: "business",   emoji: "🚀", title: "Business"),
    Interest(id: "credit",     emoji: "💳", title: "Credit"),
    Interest(id: "taxes",      emoji: "🧾", title: "Taxes"),
    Interest(id: "sidehustle", emoji: "⚡", title: "Side Hustles"),
    Interest(id: "car",        emoji: "🚗", title: "First Car"),
    Interest(id: "freedom",    emoji: "🌍", title: "Financial Freedom"),
]

// MARK: - Theme Model

private struct AppTheme: Identifiable {
    let id: String
    let name: String
    let accent: Color
    let bgTint: Color
    let description: String
}

private let allThemes: [AppTheme] = [
    AppTheme(id: "midnight", name: "Midnight",   accent: Color(hex: "#F59E0B"), bgTint: Color(hex: "#0A0A0A"), description: "Classic & Bold"),
    AppTheme(id: "ocean",    name: "Deep Ocean", accent: Color(hex: "#06B6D4"), bgTint: Color(hex: "#050A12"), description: "Cool & Focused"),
    AppTheme(id: "forest",   name: "Forest",     accent: Color(hex: "#22C55E"), bgTint: Color(hex: "#050A06"), description: "Calm & Grounded"),
    AppTheme(id: "violet",   name: "Violet",     accent: Color(hex: "#A855F7"), bgTint: Color(hex: "#0A050F"), description: "Creative & Bold"),
    AppTheme(id: "rose",     name: "Rose",       accent: Color(hex: "#F43F5E"), bgTint: Color(hex: "#0F0508"), description: "Warm & Personal"),
    AppTheme(id: "silver",   name: "Silver",     accent: Color(hex: "#94A3B8"), bgTint: Color(hex: "#08080A"), description: "Clean & Minimal"),
]

// MARK: - Bounce Button Style

private struct OBounceStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.962 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(.spring(response: 0.20, dampingFraction: 0.60), value: configuration.isPressed)
    }
}

// MARK: - Flow Root

struct OnboardingFlowView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var groq: GroqService

    var initialStep: Int = 0

    @State private var currentStep: Int = 0
    @State private var direction: Int = 1
    @State private var firstName: String = ""
    @State private var age: Int = 17
    @State private var selectedInterests: [String] = []
    @State private var selectedThemeID: String = "midnight"
    @State private var isGeneratingPath = false

    private var currentTheme: AppTheme {
        allThemes.first { $0.id == selectedThemeID } ?? allThemes[0]
    }

    var body: some View {
        ZStack {
            // Animated background — transitions with theme on step 4+
            let bgColor = currentStep >= 4 ? currentTheme.bgTint : OPalette.inkDark
            bgColor
                .animation(.easeInOut(duration: 0.5), value: selectedThemeID)
                .ignoresSafeArea()

            // Ambient radial glow
            AmbientGlow(
                accent: currentStep >= 4 ? currentTheme.accent : OPalette.gold,
                opacity: currentStep >= 4 ? 0.15 : 0.06
            )

            VStack(spacing: 0) {
                // Progress dots — shown on steps 1–5
                if currentStep > 0 {
                    ProgressDots(current: currentStep, total: 6, accent: currentTheme.accent)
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
            NameStep(firstName: $firstName, accent: currentTheme.accent, onNext: advance)
                .id(1)
        case 2:
            AgeStep(age: $age, accent: currentTheme.accent, onNext: advance, onBack: retreat)
                .id(2)
        case 3:
            InterestsStep(selected: $selectedInterests, accent: currentTheme.accent, onNext: advance, onBack: retreat)
                .id(3)
        case 4:
            VibeStep(selectedThemeID: $selectedThemeID, themes: allThemes, onNext: advance, onBack: retreat)
                .id(4)
        case 5:
            ReadyStep(
                firstName: firstName,
                interestCount: selectedInterests.count,
                theme: currentTheme,
                isGenerating: isGeneratingPath,
                onStart: finish,
                onBack: retreat
            )
            .id(5)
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

    private func advance() { direction = 1;  withAnimation { currentStep = min(currentStep + 1, 5) } }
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
                state: .california,
                situation: .noIncomeYet,
                goals: mappedGoals,
                style: .normal,
                scheme: .dark,
                birthday: nil,
                role: .independent,
                classroomCode: nil
            )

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

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...total, id: \.self) { i in
                Circle()
                    .fill(
                        i < current
                            ? accent
                            : i == current
                                ? accent
                                : Color.white.opacity(0.15)
                    )
                    .frame(
                        width: i == current ? 8 : 6,
                        height: i == current ? 8 : 6
                    )
                    .shadow(color: i == current ? accent.opacity(0.7) : .clear, radius: 6)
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
            Spacer()

            // Logo
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [OPalette.gold, OPalette.amber],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                    .shadow(color: OPalette.gold.opacity(0.4), radius: 24, y: 8)
                Text("e")
                    .font(.system(size: 28, weight: .bold, design: .serif))
                    .foregroundColor(.white)
            }
            .opacity(logoOpacity)

            Spacer().frame(height: 32)

            VStack(spacing: 8) {
                Text("Build real\nmoney skills.")
                    .font(OFont.display(38))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .opacity(headlineOpacity)

                Text("Everything they didn't teach in school.")
                    .font(OFont.body(15))
                    .foregroundColor(Color.white.opacity(0.45))
                    .multilineTextAlignment(.center)
                    .opacity(subtitleOpacity)
            }

            Spacer()

            VStack(spacing: 12) {
                if let err = errorMsg {
                    Text(err)
                        .font(OFont.body(13, .semibold))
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
                                .font(.system(size: 18, weight: .semibold))
                        }
                        Text("Continue with Apple")
                            .font(OFont.body(16, .semibold))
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
                .buttonStyle(OBounceStyle())
                .disabled(isLoadingApple || isLoadingGoogle)

                // Continue with Google
                Button { handleGoogle() } label: {
                    HStack(spacing: 10) {
                        if isLoadingGoogle {
                            ProgressView().tint(.white).scaleEffect(0.85)
                        } else {
                            // Colorful G stand-in using SF symbols + color
                            Text("G")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: "#4285F4"))
                        }
                        Text("Continue with Google")
                            .font(OFont.body(16, .semibold))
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
                .buttonStyle(OBounceStyle())
                .disabled(isLoadingApple || isLoadingGoogle)

                Button { } label: {
                    Text("Sign in with Email")
                        .font(OFont.body(14))
                        .foregroundColor(Color.white.opacity(0.4))
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 52)
            .opacity(buttonsOpacity)
        }
        .onAppear {
            if authVM.currentUser != nil { onSignIn(); return }
            withAnimation(.easeOut(duration: 0.5)) { logoOpacity = 1 }
            withAnimation(.easeOut(duration: 0.5).delay(0.2)) { headlineOpacity = 1 }
            withAnimation(.easeOut(duration: 0.5).delay(0.4)) { subtitleOpacity = 1 }
            withAnimation(.easeOut(duration: 0.5).delay(0.6)) { buttonsOpacity = 1 }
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
            } catch { errorMsg = error.localizedDescription }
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
            } catch { errorMsg = error.localizedDescription }
            isLoadingGoogle = false
        }
    }
}

// MARK: - Screen 2: Name

private struct NameStep: View {
    @Binding var firstName: String
    let accent: Color
    let onNext: () -> Void

    @FocusState private var focused: Bool
    @State private var greetingScale: CGFloat = 0.85
    @State private var greetingOpacity: Double = 0
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 24) {
                Text("What should we\ncall you?")
                    .font(OFont.display(32))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 16)

                // Underline text field
                VStack(spacing: 0) {
                    TextField("", text: $firstName, prompt:
                        Text("Your name").foregroundColor(.white.opacity(0.2))
                    )
                    .font(OFont.display(28))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .focused($focused)
                    .tint(OPalette.gold)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.words)
                    .onChange(of: firstName) { _, _ in
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85).delay(0.3)) {
                            let show = firstName.count >= 1
                            greetingOpacity = show ? 1 : 0
                            greetingScale   = show ? 1.0 : 0.85
                        }
                    }

                    Rectangle()
                        .fill(focused ? accent : Color.white.opacity(0.25))
                        .frame(height: 1)
                        .animation(.easeInOut(duration: 0.2), value: focused)
                }

                // Greeting
                if firstName.count >= 1 {
                    Text("Nice to meet you, \(firstName) ✦")
                        .font(OFont.body(16, .medium).italic())
                        .foregroundColor(OPalette.gold)
                        .scaleEffect(greetingScale)
                        .opacity(greetingOpacity)
                        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: greetingScale)
                }
            }
            .padding(.horizontal, 40)

            Spacer()

            // Continue button
            Button { onNext() } label: {
                Text("Continue")
                    .font(OFont.body(17, .semibold))
                    .foregroundColor(firstName.count >= 2 ? .black : .white.opacity(0.3))
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(firstName.count >= 2 ? OPalette.gold : Color.white.opacity(0.08))
                    )
            }
            .buttonStyle(OBounceStyle())
            .disabled(firstName.count < 2)
            .padding(.horizontal, 20)
            .padding(.bottom, 52)
            .animation(.easeInOut(duration: 0.2), value: firstName.count >= 2)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85).delay(0.05)) { appeared = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { focused = true }
        }
    }
}

// MARK: - Screen 3: Age

private struct AgeStep: View {
    @Binding var age: Int
    let accent: Color
    let onNext: () -> Void
    let onBack: () -> Void

    private let minAge = 13
    private let maxAge = 99

    private var ageGroupLabel: String {
        switch age {
        case 13...15: return "🌱 Just Starting Out"
        case 16...18: return "📚 High School Explorer"
        case 19...22: return "🎓 College & Career"
        default:      return "💼 Young Professional"
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Back
            HStack {
                Button { onBack() } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(.system(size: 14, weight: .bold))
                        Text("Back").font(OFont.body(14, .semibold))
                    }
                    .foregroundColor(.white.opacity(0.4))
                }
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            Spacer()

            VStack(spacing: 8) {
                Text("How old are you?")
                    .font(OFont.display(32))
                    .foregroundColor(.white)

                Text("This personalizes your experience.")
                    .font(OFont.body(14))
                    .foregroundColor(.white.opacity(0.4))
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
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(age > minAge ? .white : .white.opacity(0.2))
                    }
                }

                Text("\(age)")
                    .font(.system(size: 72, weight: .black, design: .rounded))
                    .foregroundColor(.white)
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
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(age < maxAge ? .white : .white.opacity(0.2))
                    }
                }
            }

            // Age group label
            Group {
                if age < minAge {
                    Text("You must be 13+ to continue.")
                        .font(OFont.body(14, .semibold))
                        .foregroundColor(Color(hex: "#EF4444"))
                } else {
                    Text(ageGroupLabel)
                        .font(OFont.body(15, .semibold))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: age)
            .padding(.top, 16)

            Spacer()

            Button { onNext() } label: {
                Text("That's me")
                    .font(OFont.body(17, .semibold))
                    .foregroundColor(age >= minAge ? .black : .white.opacity(0.3))
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(age >= minAge ? accent : Color.white.opacity(0.08))
                    )
            }
            .buttonStyle(OBounceStyle())
            .disabled(age < minAge)
            .padding(.horizontal, 20)
            .padding(.bottom, 52)
        }
    }
}

// MARK: - Screen 4: Interests

private struct InterestsStep: View {
    @Binding var selected: [String]
    let accent: Color
    let onNext: () -> Void
    let onBack: () -> Void

    private let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { onBack() } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(.system(size: 14, weight: .bold))
                        Text("Back").font(OFont.body(14, .semibold))
                    }
                    .foregroundColor(.white.opacity(0.4))
                }
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            VStack(spacing: 8) {
                Text("What do you want\nto learn?")
                    .font(OFont.display(32))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                Text("Pick everything that interests you.")
                    .font(OFont.body(14))
                    .foregroundColor(.white.opacity(0.4))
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
                            Text(interest.emoji).font(.system(size: 24))
                            Text(interest.title)
                                .font(OFont.body(12, .semibold))
                                .foregroundColor(.white.opacity(isSelected ? 1 : 0.6))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 90)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    isSelected
                                        ? LinearGradient(colors: [accent.opacity(0.3), accent.opacity(0.15)], startPoint: .top, endPoint: .bottom)
                                        : LinearGradient(colors: [Color.white.opacity(0.06), Color.white.opacity(0.04)], startPoint: .top, endPoint: .bottom)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .strokeBorder(
                                            isSelected ? accent.opacity(0.5) : Color.white.opacity(0.06),
                                            lineWidth: 1
                                        )
                                )
                        )
                        .scaleEffect(isSelected ? 1.04 : 1.0)
                        .shadow(color: isSelected ? accent.opacity(0.3) : .clear, radius: 12, y: 4)
                    }
                    .buttonStyle(OBounceStyle())
                    .animation(.spring(response: 0.4, dampingFraction: 0.85), value: isSelected)
                }
            }
            .padding(.horizontal, 20)

            Spacer()

            Button { onNext() } label: {
                Text(selected.isEmpty ? "Select at least one" : "Continue · \(selected.count) picked")
                    .font(OFont.body(17, .semibold))
                    .foregroundColor(selected.isEmpty ? .white.opacity(0.3) : .black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(selected.isEmpty ? Color.white.opacity(0.08) : accent)
                    )
            }
            .buttonStyle(OBounceStyle())
            .disabled(selected.isEmpty)
            .padding(.horizontal, 20)
            .padding(.bottom, 52)
        }
    }
}

// MARK: - Screen 5: Vibe

private struct VibeStep: View {
    @Binding var selectedThemeID: String
    let themes: [AppTheme]
    let onNext: () -> Void
    let onBack: () -> Void

    private var selected: AppTheme {
        themes.first { $0.id == selectedThemeID } ?? themes[0]
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { onBack() } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(.system(size: 14, weight: .bold))
                        Text("Back").font(OFont.body(14, .semibold))
                    }
                    .foregroundColor(.white.opacity(0.4))
                }
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            VStack(spacing: 8) {
                Text("Choose your vibe.")
                    .font(OFont.display(32))
                    .foregroundColor(.white)

                Text("This is your space. Make it yours.")
                    .font(OFont.body(14))
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(.top, 8)

            Spacer().frame(height: 32)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(themes) { theme in
                        let isSelected = theme.id == selectedThemeID
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            withAnimation(.easeInOut(duration: 0.5)) {
                                selectedThemeID = theme.id
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(theme.name)
                                    .font(OFont.body(15, .bold))
                                    .foregroundColor(.white)
                                Text(theme.description)
                                    .font(OFont.body(11))
                                    .foregroundColor(.white.opacity(0.55))
                                Spacer()
                                Circle()
                                    .fill(theme.accent)
                                    .frame(width: 20, height: 20)
                                    .shadow(color: theme.accent.opacity(0.6), radius: 8)
                            }
                            .padding(16)
                            .frame(width: 170, height: 80)
                            .background(
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(theme.bgTint)
                                    RadialGradient(
                                        colors: [theme.accent.opacity(0.25), .clear],
                                        center: .bottomTrailing,
                                        startRadius: 0,
                                        endRadius: 120
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                                }
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .strokeBorder(
                                        isSelected ? theme.accent.opacity(0.9) : Color.white.opacity(0.08),
                                        lineWidth: isSelected ? 2 : 1
                                    )
                            )
                            .scaleEffect(isSelected ? 1.04 : 1.0)
                            .shadow(color: isSelected ? theme.accent.opacity(0.35) : .clear, radius: 16, y: 6)
                            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: isSelected)
                        }
                        .buttonStyle(OBounceStyle())
                    }
                }
                .padding(.horizontal, 20)
            }

            Spacer()

            Button { onNext() } label: {
                Text("Looks good →")
                    .font(OFont.body(17, .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(
                                LinearGradient(
                                    colors: [selected.accent, selected.accent.opacity(0.7)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: selected.accent.opacity(0.35), radius: 20, y: 8)
                    )
            }
            .buttonStyle(OBounceStyle())
            .padding(.horizontal, 20)
            .padding(.bottom, 52)
        }
    }
}

// MARK: - Screen 6: Ready

private struct ReadyStep: View {
    let firstName: String
    let interestCount: Int
    let theme: AppTheme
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
                        Image(systemName: "chevron.left").font(.system(size: 14, weight: .bold))
                        Text("Back").font(OFont.body(14, .semibold))
                    }
                    .foregroundColor(.white.opacity(0.4))
                }
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            Spacer()

            VStack(spacing: 0) {
                Text("✦")
                    .font(.system(size: 24))
                    .foregroundColor(OPalette.gold)
                    .scaleEffect(pulse ? 1.15 : 1.0)
                    .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: pulse)

                Spacer().frame(height: 24)

                VStack(spacing: 12) {
                    Text("You're ready,\n\(firstName.isEmpty ? "friend" : firstName).")
                        .font(OFont.display(38))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text("Your personalized finance journey starts now.")
                        .font(OFont.body(16))
                        .foregroundColor(.white.opacity(0.55))
                        .multilineTextAlignment(.center)
                }

                Spacer().frame(height: 40)

                HStack(spacing: 10) {
                    SummaryPill(text: "\(interestCount) Topics selected", accent: theme.accent)
                    SummaryPill(text: theme.name + " theme", accent: theme.accent)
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
                            .font(OFont.body(17, .semibold))
                    } else {
                        Text("Start Learning")
                            .font(OFont.body(17, .semibold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 15, weight: .bold))
                    }
                }
                .foregroundColor(isGenerating ? .white.opacity(0.7) : .black)
                .frame(maxWidth: .infinity)
                .frame(height: 62)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(
                                colors: [theme.accent, theme.accent.opacity(0.75)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .shadow(color: theme.accent.opacity(0.35), radius: 20, y: 8)
                )
            }
            .buttonStyle(OBounceStyle())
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

    var body: some View {
        Text(text)
            .font(OFont.body(12, .semibold))
            .foregroundColor(.white.opacity(0.8))
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.07))
                    .overlay(Capsule().strokeBorder(accent.opacity(0.3), lineWidth: 1))
            )
    }
}
