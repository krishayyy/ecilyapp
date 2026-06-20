//
//  OnboardingFlowView.swift
//  ecily
//
//  Premium onboarding, new iPhone × Spotify aesthetic
//  Fast path: Welcome · Name · Age → land in app.
//  Optional "personalize" path (skippable, completable later):
//  Income/State · Interests · Vibe · Ready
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


// MARK: - Luminance Helper

extension Color {
    /// Perceived luminance (0–1), used to luminance-pick black/white content
    /// on accent fills so light accents (champagne, peach) never get white text.
    var ecilyLuminance: Double {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a)
        return 0.299 * Double(r) + 0.587 * Double(g) + 0.114 * Double(b)
    }
}

// MARK: - Primary CTA (one system, every call site)

/// The single primary CTA used across onboarding/auth surfaces.
/// Spec: Capsule, accent fill, height 56, body(17,.semibold), luminance-picked
/// text color, shadow accent.opacity(0.45) radius 14 y 5, PressableButtonStyle.
/// Disabled: fill fg.opacity(0.08), text fg.opacity(0.30), no shadow.
struct EcilyPrimaryCTA: View {
    let title: String
    var icon: String? = nil
    let accent: Color
    var isEnabled: Bool = true
    var isLoading: Bool = false
    var loadingTitle: String? = nil
    var fg: Color = .white
    var disabledFill: Color? = nil
    var disabledTextColor: Color? = nil
    let action: () -> Void

    private var textColor: Color { accent.ecilyLuminance > 0.55 ? .black : .white }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView().tint(textColor).scaleEffect(0.85)
                    Text(loadingTitle ?? title)
                } else {
                    Text(title)
                    if let icon {
                        Image(systemName: icon)
                            .font(EcilyDesign.Fonts.display(15, weight: .bold))
                    }
                }
            }
            .font(EcilyDesign.Fonts.body(17, weight: .semibold))
            .foregroundColor(isEnabled ? textColor : (disabledTextColor ?? fg.opacity(0.30)))
            .frame(maxWidth: .infinity)
            // minHeight, not height, the label scales with Dynamic Type and
            // the capsule must grow with it instead of clipping.
            .padding(.vertical, 8)
            .frame(minHeight: 56)
            .background(
                ZStack {
                    Capsule().fill(
                        isEnabled
                        ? LinearGradient(colors: [accent, accent.opacity(0.84)], startPoint: .top, endPoint: .bottom)
                        : LinearGradient(colors: [disabledFill ?? fg.opacity(0.08), disabledFill ?? fg.opacity(0.08)], startPoint: .top, endPoint: .bottom))
                    if isEnabled {   // brushed gold-leaf rim: a thin lit edge so it reads emissive, not flat
                        Capsule().stroke(Color.white.opacity(0.28), lineWidth: 1).blendMode(.plusLighter)
                    }
                }
                .shadow(color: isEnabled ? accent.opacity(0.5) : .clear, radius: 18, y: 6)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(!isEnabled || isLoading)
        .animation(EcilyMotion.toggle, value: isEnabled)
    }
}

// MARK: - Legal Links (tappable Terms & Privacy)

/// Tappable legal copy, opens the in-app Terms/Privacy sheets.
struct LegalLinksText: View {
    @State private var showTerms = false
    @State private var showPrivacy = false

    var body: some View {
        Text(.init("By continuing, you agree to our [Terms](ecily://terms) & [Privacy Policy](ecily://privacy)"))
            .font(EcilyDesign.Fonts.body(12))
            .foregroundColor(Color.white.opacity(0.55))          // was 0.30, failed contrast on black
            .tint(EcilyDesign.Colors.gold.opacity(0.85))         // links now clearly distinguishable (gold), not near-invisible grey
            .multilineTextAlignment(.center)
            .environment(\.openURL, OpenURLAction { url in
                switch url.host {
                case "terms":   showTerms = true;   return .handled
                case "privacy": showPrivacy = true; return .handled
                default:        return .systemAction
                }
            })
            .sheet(isPresented: $showTerms) {
                TermsOfServiceView()
                    .presentationCornerRadius(32)
                    .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showPrivacy) {
                PrivacyPolicyView()
                    .presentationCornerRadius(32)
                    .presentationDragIndicator(.visible)
            }
    }
}

// MARK: - Chip Flow Layout

/// Wrapping flow layout for interest chips, natural width variance per title,
/// replacing the identical-tile 3×3 grid.
private struct ChipFlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0
        for sub in subviews {
            let size = sub.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > maxWidth {
                x = 0; y += rowHeight + spacing; rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: proposal.width ?? x, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for sub in subviews {
            let size = sub.sizeThatFits(.unspecified)
            if x > bounds.minX && x + size.width > bounds.maxX {
                x = bounds.minX; y += rowHeight + spacing; rowHeight = 0
            }
            sub.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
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
    @State private var username: String = ""
    @State private var age: Int = 17
    @State private var selectedInterests: [String] = []
    @State private var selectedSituation: MoneySituation = .noIncomeYet
    @State private var selectedState: USState = .california
    @State private var isDarkMode: Bool = true
    @State private var selectedAccent: AccentTheme = .periwinkle
    @State private var isGeneratingPath = false
    @State private var usernameError: String? = nil
    // Tracks whether the user opted into the optional personalization path.
    // When false, deferrable steps are skipped and we write sensible defaults.
    @State private var didPersonalize = false

    // "Plant" prologue, the cinematic seed/Cily/compound-payoff sequence that
    // runs once, before auth. Collects age + a doable monthly amount, then hands
    // off to the welcome/auth flow below. Gated so returning users skip it.
    @AppStorage("ecily_seen_prologue") private var seenPrologue = false
    @State private var prologueDismissed = false
    @State private var monthlySavings: Int = 25
    // Set when the prologue ran, lets the flow skip the duplicate Age step.
    @State private var cameFromPrologue = false
    private var showPrologue: Bool { !seenPrologue && !prologueDismissed }

    private var accentColor: Color { selectedAccent.color }
    private var bgColor: Color { isDarkMode ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase }

    // Per-answer micro-reward pulse for the growing background (fades itself out).
    @State private var rewardPulse: CGFloat = 0

    /// Maps the current onboarding beat to a growth keyframe, the seed visibly
    /// becomes more alive the further they get. (Plant prologue seeds it first.)
    private var growthStage: GrowthKeyframe {
        switch currentStep {
        case 0:    return .planted       // welcome, just planted in the dark soil
        case 1:    return .cracked       // name → "hello ___": it cracks, first root
        case 2:    return .sproutEarly   // age: the shoot breaks the surface
        case 3, 4: return .sprout        // personalize / income: the cotyledons open
        default:   return .young         // interests onward: first true leaves
        }
    }

    private func fireGrowthPulse() {
        rewardPulse = 1
        withAnimation(.easeOut(duration: 0.85)) { rewardPulse = 0 }
        let gen = UIImpactFeedbackGenerator(style: .soft); gen.impactOccurred(intensity: 0.6)
    }

    var body: some View {
        ZStack {
            // The living world behind onboarding: a photoreal seed that GROWS as the
            // user answers (welcome → personalize). After the vibe fork the picked
            // theme takes over, so we hand back to the flat base there.
            if currentStep < 6 && !isGeneratingPath {
                GrowthBackgroundView(stage: growthStage, rewardPulse: rewardPulse)
                    .transition(.opacity)
            } else {
                bgColor
                    .animation(.easeInOut(duration: 0.6), value: isDarkMode)
                    .ignoresSafeArea()
            }

            AmbientGlow(
                accent: currentStep >= 6 ? accentColor : EcilyDesign.Colors.gold,
                opacity: currentStep >= 6 ? (isGeneratingPath ? 0.30 : 0.16) : 0.0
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
                .animation(EcilyMotion.transition, value: currentStep)
            }

            // Cinematic "plant" prologue overlays everything until the user
            // plants their seed, then dissolves to reveal the welcome/auth flow.
            if showPrologue {
                SeedOnboardingView(initialAge: age) { collectedAge, collectedMonthly in
                    age = collectedAge
                    monthlySavings = collectedMonthly
                    cameFromPrologue = true
                    seenPrologue = true
                    withAnimation(EcilyMotion.transition) { prologueDismissed = true }
                }
                .transition(.opacity)
                .zIndex(10)
            }
        }
        // Dark-first up to the vibe fork; once the user reaches VibeStep their
        // picked scheme drives system chrome too, no white status bar text on
        // the near-white lightBase surface.
        .preferredColorScheme(currentStep >= 6 ? (isDarkMode ? .dark : .light) : .dark)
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
            NameStep(firstName: $firstName, username: $username, usernameError: $usernameError, accent: accentColor, isDark: isDarkMode, onNext: advance)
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
            IncomeStep(selected: $selectedSituation, selectedState: $selectedState, accent: accentColor, isDark: isDarkMode, onNext: advance, onBack: retreat, onSkip: advance)
                .id(4)
        case 5:
            InterestsStep(selected: $selectedInterests, accent: accentColor, isDark: isDarkMode, onNext: advance, onBack: retreat, onSkip: advance)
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

    private func advance() {
        direction = 1
        var next = min(currentStep + 1, 7)
        // Prologue already collected age, don't re-ask it in AgeStep (step 2).
        if cameFromPrologue && next == 2 { next = 3 }
        withAnimation { currentStep = next }
        fireGrowthPulse()   // the seed reacts to the answer (micro-reward)
    }
    private func retreat() {
        direction = -1
        var prev = max(currentStep - 1, initialStep)
        if cameFromPrologue && prev == 2 { prev = 1 }
        withAnimation { currentStep = prev }
    }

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

            let savedOK = await userVM.updateOnboarding(
                age: age,
                state: selectedState,
                situation: selectedSituation,
                goals: mappedGoals,
                style: .normal,
                scheme: isDarkMode ? .dark : .light,
                birthday: nil,
                username: username.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
            )
            guard savedOK else {
                // Taken handle, send the user back to the name step with the
                // error visible. finish() stays retryable once they pick another.
                Haptics.error()
                usernameError = "That handle is already taken, pick another one."
                isGeneratingPath = false
                direction = -1
                withAnimation { currentStep = 1 }
                return
            }
            await userVM.updateAccentTheme(selectedAccent)
            // Local cache for pre-auth surfaces (the splash runs before the
            // Firestore user loads), first launch falls back to gold.
            UserDefaults.standard.set(selectedAccent.rawValue, forKey: "ecily_splash_accent")

            if let user = userVM.user {
                let (worldOrder, message) = await groq.generatePersonalizedPath(user: user)
                await userVM.storePersonalizedPath(worldOrder: worldOrder, message: message)
            }
            // Completion moment, the win lands before RootView swaps.
            Haptics.success()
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
        .animation(.easeInOut(duration: 0.9), value: opacity)
        .ignoresSafeArea()
    }
}

// MARK: - Progress Dots (expanding-capsule indicator, shared idiom with SaveOnboarding)

private struct ProgressDots: View {
    let current: Int
    let total: Int
    let accent: Color
    var isDark: Bool = true

    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...total, id: \.self) { i in
                Group {
                    if i == current {
                        Capsule()
                            .fill(accent)
                            .frame(width: 24, height: 6)
                    } else if i < current {
                        Circle()
                            .fill(accent.opacity(0.45))
                            .frame(width: 6, height: 6)
                    } else {
                        Circle()
                            .fill(fg.opacity(0.15))
                            .frame(width: 6, height: 6)
                    }
                }
            }
        }
        .animation(EcilyMotion.toggle, value: current)
    }
}

// MARK: - Step Header (left-anchored editorial voice, matching WelcomeStep)

private struct StepHeader: View {
    let title: String
    var subtitle: String? = nil
    let fg: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(EcilyDesign.Fonts.display(32, weight: .black))
                .foregroundColor(fg)
                .fixedSize(horizontal: false, vertical: true)
            if let subtitle {
                Text(subtitle)
                    .font(EcilyDesign.Fonts.body(14))
                    .foregroundColor(fg.opacity(0.4))
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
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

            // Left-anchored mark, one clean edge with the headline (no center-hero)
            logoMark
                .opacity(logoOpacity)
                .offset(y: logoOpacity == 0 ? 8 : 0)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)

            Spacer().frame(height: 24)

            VStack(alignment: .leading, spacing: 12) {
                Text("Build real\nmoney skills.")
                    .font(EcilyDesign.Typography.display(.black))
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

            // The middle earns its space, three reasons this isn't homework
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
                        .foregroundColor(EcilyDesign.Colors.error)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                        .transition(.opacity.combined(with: .offset(y: -4)))
                }

                AuthButtonStack(
                    isLoadingApple: isLoadingApple,
                    isLoadingGoogle: isLoadingGoogle,
                    onApple: handleApple,
                    onGoogle: handleGoogle
                )

                LegalLinksText()

                Button { authVM.startGuestMode() } label: {
                    HStack(spacing: 5) {
                        Text("Explore first")
                            .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                        Image(systemName: "arrow.right")
                            .font(EcilyDesign.Fonts.body(12, weight: .semibold))
                    }
                    .foregroundColor(Color.white.opacity(0.40))
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.top, 4)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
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

    // Brand handoff: the same mascot the splash leads with, one mark from
    // splash → welcome, not a third coin/"e" identity.
    private var logoMark: some View {
        CilyMascotView(size: 64, expression: .happy)
    }

    private var welcomeValueProps: some View {
        VStack(alignment: .leading, spacing: 14) {
            valueProp("chart.line.uptrend.xyaxis", "Trade real stocks with fake money")
            valueProp("graduationcap.fill", "Bite-size lessons, never lectures")
            valueProp("sparkles", "Cily, your AI money coach, 24/7")
        }
    }

    private func valueProp(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.sans(13, weight: .semibold))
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
            // Diagonal accent wash, the atmospheric gradient DESIGN.md requires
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

// MARK: - Screen 2: Name + Handle

private struct NameStep: View {
    @Binding var firstName: String
    @Binding var username: String
    @Binding var usernameError: String?
    let accent: Color
    var isDark: Bool = true
    let onNext: () -> Void

    @EnvironmentObject private var userVM: UserViewModel

    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }

    @FocusState private var focusedField: NameField?
    @State private var appeared = false
    @State private var usernameFilteredHint = false
    /// Cancellable choreography, leaving the step kills the pending focus
    /// grab so the keyboard can't pop on whatever screen comes next.
    @StateObject private var choreo = ChoreoBag()
    /// Restartable hold for the filtered-characters hint, rapid re-triggers
    /// restart the clock instead of stacking stale resets.
    @State private var hintTask: Task<Void, Never>? = nil
    /// Debounced live check against the usernames collection, "@handle looks
    /// good" only renders once availability is confirmed, and a known-taken
    /// handle blocks Continue instead of failing silently at finish().
    @State private var availability: HandleAvailability = .unknown

    enum NameField { case name, handle }
    enum HandleAvailability: Equatable { case unknown, checking, available, taken }

    private var sanitizedHandle: String {
        username.lowercased()
            .filter { $0.isLetter || $0.isNumber || $0 == "_" }
    }

    private var handleValid: Bool {
        sanitizedHandle.count >= 3 && sanitizedHandle.count <= 20
    }

    private var canContinue: Bool {
        firstName.count >= 2 && handleValid && availability != .taken
    }

    var body: some View {
        VStack(spacing: 0) {
            StepHeader(title: "What should we\ncall you?", fg: fg)
                .padding(.top, 36)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 16)
                .animation(EcilyMotion.transition.delay(0.05), value: appeared)

            Spacer().frame(height: 36)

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
                    .tint(accent)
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
                                hintTask?.cancel()
                                hintTask = Task { @MainActor in
                                    try? await Task.sleep(nanoseconds: 1_800_000_000)
                                    guard !Task.isCancelled else { return }
                                    usernameFilteredHint = false
                                }
                            }
                            username = filtered
                            usernameError = nil
                            availability = .unknown
                        }
                    }
                    Rectangle()
                        .fill(focusedField == .handle ? accent : fg.opacity(0.18))
                        .frame(height: 1)
                        .animation(.easeInOut(duration: 0.2), value: focusedField == .handle)

                    // Validation hint
                    Group {
                        if let serverError = usernameError {
                            Text(serverError)
                                .foregroundColor(EcilyDesign.Colors.error)
                        } else if usernameFilteredHint {
                            Text("Only letters, numbers, and _ allowed")
                                .foregroundColor(EcilyDesign.Colors.warning)
                        } else if !username.isEmpty && !handleValid {
                            Text(username.count < 3 ? "At least 3 characters" : "Max 20 characters")
                                .foregroundColor(EcilyDesign.Colors.error)
                        } else if handleValid {
                            switch availability {
                            case .taken:
                                Text("@\(username) is taken, try another")
                                    .foregroundColor(EcilyDesign.Colors.error)
                            case .available:
                                HStack(spacing: 4) {
                                    Text("@\(username) looks good")
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(EcilyDesign.Fonts.sans(11, weight: .regular))
                                }
                                .foregroundColor(accent)
                            case .unknown, .checking:
                                Text("Checking @\(username)…")
                                    .foregroundColor(fg.opacity(0.35))
                            }
                        } else {
                            Text("3–20 chars, letters, numbers, underscores")
                                .foregroundColor(fg.opacity(0.25))
                        }
                    }
                    .font(EcilyDesign.Fonts.display(11, weight: .medium))
                    .animation(.easeInOut(duration: 0.15), value: handleValid)
                    .animation(.easeInOut(duration: 0.15), value: usernameFilteredHint)
                    .animation(.easeInOut(duration: 0.15), value: usernameError)
                    .animation(.easeInOut(duration: 0.15), value: availability)
                }
            }
            .padding(.horizontal, 24)
            .opacity(appeared ? 1 : 0)
            .animation(EcilyMotion.transition.delay(0.1), value: appeared)

            Spacer()

            EcilyPrimaryCTA(title: "Continue", accent: accent, isEnabled: canContinue, fg: fg) {
                if canContinue { onNext() }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .onAppear {
            withAnimation(EcilyMotion.transition.delay(0.05)) { appeared = true }
            let field: NameField = usernameError == nil ? .name : .handle
            // Same 0.3s beat as before, but cancellable if the step is abandoned.
            choreo.run(after: 0.3) { focusedField = field }
        }
        .onDisappear {
            choreo.cancelAll()
            hintTask?.cancel()
        }
        // Debounced availability check, restarts (auto-cancelling) on every
        // keystroke via task(id:), so only the settled handle hits Firestore.
        .task(id: username) {
            guard handleValid else {
                availability = .unknown
                return
            }
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            availability = .checking
            let available = await userVM.isUsernameAvailable(username)
            guard !Task.isCancelled else { return }
            availability = available ? .available : .taken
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

/// Stepper chevron with pressed state + long-press auto-repeat
/// (0.09s cadence after a 0.45s hold), reaching 24 from 17 is one hold, not seven taps.
private struct AgeRepeatButton: View {
    let icon: String
    let fg: Color
    let isEnabled: Bool
    let onStep: () -> Void

    @State private var pressed = false
    @State private var repeater: Task<Void, Never>? = nil

    var body: some View {
        ZStack {
            Circle()
                .fill(fg.opacity(0.07))
                .overlay(Circle().strokeBorder(fg.opacity(0.10), lineWidth: 1))
                .frame(width: 44, height: 44)
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.display(16, weight: .bold))
                .foregroundColor(isEnabled ? fg.opacity(0.9) : fg.opacity(0.2))
        }
        .contentShape(Circle())
        .scaleEffect(pressed ? 0.92 : 1.0)
        .animation(EcilyMotion.tap, value: pressed)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    guard !pressed else { return }
                    pressed = true
                    onStep()
                    repeater?.cancel()
                    repeater = Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 450_000_000)
                        while !Task.isCancelled {
                            onStep()
                            try? await Task.sleep(nanoseconds: 90_000_000)
                        }
                    }
                }
                .onEnded { _ in
                    pressed = false
                    repeater?.cancel()
                    repeater = nil
                }
        )
        .onDisappear { repeater?.cancel() }
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(icon == "chevron.left" ? "Decrease age" : "Increase age")
    }
}

private struct AgeStep: View {
    @Binding var age: Int
    let accent: Color
    var isDark: Bool = true
    let onNext: () -> Void
    let onBack: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }

    private let minAge = 13
    private let maxAge = 99

    @State private var dragStartAge: Int? = nil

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
                .buttonStyle(PressableButtonStyle())
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            StepHeader(title: "How old are you?", subtitle: "This personalizes your experience.", fg: fg)
                .padding(.top, 24)

            Spacer()

            // Stepper display, pedestal numeral + repeatable chevrons + drag dial
            HStack(spacing: 28) {
                AgeRepeatButton(icon: "chevron.left", fg: fg, isEnabled: age > minAge) {
                    stepAge(-1)
                }

                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(fg.opacity(0.04))
                        .frame(width: 140, height: 96)
                    Text("\(age)")
                        .font(EcilyDesign.Fonts.display(72, weight: .black))
                        .foregroundColor(fg)
                        // Data numeral in a fixed pedestal, scale, never clip,
                        // when Dynamic Type pushes 72pt past the 140×96 box.
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .padding(.horizontal, 8)
                        .frame(maxWidth: 140)
                        .contentTransition(.numericText())
                        .animation(EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion), value: age)
                }
                .gesture(
                    DragGesture()
                        .onChanged { g in
                            if dragStartAge == nil { dragStartAge = age }
                            let delta = Int(g.translation.width / 14)
                            let target = min(max((dragStartAge ?? age) + delta, minAge), maxAge)
                            if target != age {
                                Haptics.tick()
                                withAnimation(EcilyMotion.adapted(EcilyMotion.snap, reduceMotion: reduceMotion)) { age = target }
                            }
                        }
                        .onEnded { _ in dragStartAge = nil }
                )
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Age")
                .accessibilityValue("\(age)")

                AgeRepeatButton(icon: "chevron.right", fg: fg, isEnabled: age < maxAge) {
                    stepAge(1)
                }
            }

            // Age group label
            Group {
                if age < minAge {
                    Text("You must be 13+ to continue.")
                        .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                        .foregroundColor(EcilyDesign.Colors.error)
                } else {
                    Text(ageGroupLabel)
                        .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                        .foregroundColor(fg.opacity(0.6))
                }
            }
            .animation(EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion), value: age)
            .padding(.top, 16)

            Spacer()

            EcilyPrimaryCTA(title: "That's me", accent: accent, isEnabled: age >= minAge, fg: fg) {
                onNext()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }

    private func stepAge(_ delta: Int) {
        let target = min(max(age + delta, minAge), maxAge)
        guard target != age else { return }
        Haptics.tap()
        withAnimation(EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion)) {
            age = target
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
                .buttonStyle(PressableButtonStyle())
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: "sparkles")
                    .font(EcilyDesign.Fonts.display(28, weight: .medium))
                    .foregroundColor(EcilyDesign.Colors.gold)

                Text(firstName.isEmpty ? "Make it yours?" : "Make it yours,\n\(firstName)?")
                    .font(EcilyDesign.Fonts.display(32, weight: .black))
                    .foregroundColor(fg)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Takes about 30 seconds. You can always do this later.")
                    .font(EcilyDesign.Fonts.body(14))
                    .foregroundColor(fg.opacity(0.4))
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 24)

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
                    .animation(EcilyMotion.entry(at: index), value: appeared)
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            VStack(spacing: 12) {
                EcilyPrimaryCTA(title: "Personalize", accent: accent, fg: fg) {
                    onPersonalize()
                }

                Button { onSkip() } label: {
                    Text("Skip for now")
                        .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                        .foregroundColor(fg.opacity(0.45))
                        .frame(maxWidth: .infinity)
                        .frame(height: 28)
                }
                .buttonStyle(PressableButtonStyle())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .onAppear {
            withAnimation { appeared = true }
        }
    }
}

// MARK: - Screen: Income + State (optional)

private struct IncomeStep: View {
    @Binding var selected: MoneySituation
    @Binding var selectedState: USState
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
                        .font(EcilyDesign.Fonts.sans(18, weight: .semibold))
                        .foregroundStyle(fg.opacity(0.55))
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(PressableButtonStyle())
                Spacer()
                Button(action: onSkip) {
                    Text("Skip")
                        .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                        .foregroundStyle(fg.opacity(0.45))
                        .frame(height: 44)
                        .padding(.horizontal, 4)
                }
                .buttonStyle(PressableButtonStyle())
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            StepHeader(title: "Where's your money\ncoming from?", subtitle: "Helps us personalize your lessons.", fg: fg)
                .padding(.top, 24)

            Spacer().frame(height: 32)

            // Options
            VStack(spacing: 12) {
                ForEach(Array(options.enumerated()), id: \.element.situation.rawValue) { index, option in
                    Button {
                        withAnimation(EcilyMotion.toggle) {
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
                                    .font(EcilyDesign.Fonts.sans(18, weight: .semibold))
                                    .foregroundStyle(selected == option.situation ? accent : fg.opacity(0.55))
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(option.title)
                                    .font(EcilyDesign.Typography.body(.bold))
                                    .foregroundStyle(fg)
                                Text(option.subtitle)
                                    .font(EcilyDesign.Typography.label(.medium))
                                    .foregroundStyle(fg.opacity(0.45))
                            }

                            Spacer()

                            if selected == option.situation {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(EcilyDesign.Fonts.sans(20, weight: .regular))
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
                    .animation(EcilyMotion.entry(at: index), value: appeared)
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            // State picker, its own line, no longer cramped under the interests grid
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
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
            .opacity(appeared ? 1 : 0)
            .animation(EcilyMotion.stagger.delay(0.28), value: appeared)

            EcilyPrimaryCTA(title: "Continue", accent: accent, fg: fg) {
                onNext()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .onAppear {
            withAnimation { appeared = true }
        }
    }
}

// MARK: - Screen 4: Interests

private struct InterestsStep: View {
    @Binding var selected: [String]
    let accent: Color
    var isDark: Bool = true
    let onNext: () -> Void
    let onBack: () -> Void
    let onSkip: () -> Void

    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }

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
                .buttonStyle(PressableButtonStyle())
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

            StepHeader(title: "What do you want\nto learn?", subtitle: "Pick everything that interests you.", fg: fg)
                .padding(.top, 24)

            Spacer().frame(height: 32)

            // Wrapping capsule chips, selection reads through fill + stroke + icon,
            // no glow halos (restraint).
            ChipFlowLayout(spacing: 8) {
                ForEach(allInterests) { interest in
                    let isSelected = selected.contains(interest.id)
                    Button {
                        Haptics.tap()
                        withAnimation(EcilyMotion.toggle) {
                            if isSelected {
                                selected.removeAll { $0 == interest.id }
                            } else {
                                selected.append(interest.id)
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: interest.icon)
                                .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                                .foregroundColor(isSelected ? accent : fg.opacity(0.55))
                                .symbolRenderingMode(.hierarchical)
                            Text(interest.title)
                                .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                                .foregroundColor(fg.opacity(isSelected ? 1 : 0.6))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        // minHeight so chip text scales with Dynamic Type
                        // instead of clipping inside a fixed 40pt capsule.
                        .frame(minHeight: 40)
                        .background(
                            Capsule()
                                .fill(isSelected ? accent.opacity(0.18) : fg.opacity(0.05))
                                .overlay(
                                    Capsule()
                                        .strokeBorder(
                                            isSelected ? accent.opacity(0.55) : fg.opacity(0.10),
                                            lineWidth: 1
                                        )
                                )
                        )
                    }
                    .buttonStyle(PressableButtonStyle())
                    .animation(EcilyMotion.toggle, value: isSelected)
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            EcilyPrimaryCTA(
                title: selected.isEmpty ? "Select at least one" : "Continue · \(selected.count) picked",
                accent: accent,
                isEnabled: !selected.isEmpty,
                fg: fg
            ) {
                onNext()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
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

    private var bg: Color { isDarkMode ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase }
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
                .buttonStyle(PressableButtonStyle())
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

            VStack(alignment: .leading, spacing: 8) {
                Text("Your canvas.")
                    .font(EcilyDesign.Fonts.display(36, weight: .black))
                    .foregroundColor(fg)
                Text("Start with the material.")
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundColor(fg.opacity(0.4))
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 24)

            Spacer()

            HStack(spacing: 16) {
                materialSlab(label: "Dark", sublabel: "Obsidian", slabBg: EcilyDesign.Colors.void, textColor: .white, isDark: true)
                materialSlab(label: "Light", sublabel: "Alabaster", slabBg: EcilyDesign.Colors.lightBase, textColor: Color(hex: "#0A0A0A"), isDark: false)
            }
            .padding(.horizontal, 24)

            Spacer()
            Spacer()
        }
    }

    private func materialSlab(label: String, sublabel: String, slabBg: Color, textColor: Color, isDark: Bool) -> some View {
        Button {
            Haptics.medium()
            self.isDarkMode = isDark
            withAnimation(EcilyMotion.transition) { phase = .accent }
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
                .buttonStyle(PressableButtonStyle())
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            VStack(alignment: .leading, spacing: 8) {
                Text("Your color.")
                    .font(EcilyDesign.Fonts.display(36, weight: .black))
                    .foregroundColor(fg)
                Text("It'll show up throughout the app.")
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundColor(fg.opacity(0.4))
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 24)

            Spacer()

            // Tall color slab grid, 5 cards in a row
            HStack(spacing: 10) {
                ForEach(AccentTheme.allCases, id: \.self) { theme in
                    let isSelected = theme == selectedAccent
                    Button {
                        Haptics.tap()
                        withAnimation(EcilyMotion.toggle) {
                            selectedAccent = theme
                        }
                    } label: {
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(theme.color)

                            // Label at bottom, luminance-picked for legibility on light accents
                            Text(theme.label)
                                .font(EcilyDesign.Fonts.body(10, weight: .semibold))
                                .foregroundColor(theme.color.ecilyLuminance > 0.55
                                                 ? Color.black.opacity(0.7)
                                                 : Color.white.opacity(0.9))
                                .padding(.bottom, 12)
                        }
                        .frame(height: 150)
                        // Gap ring outside the fill, like the iOS accent picker
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .strokeBorder(fg, lineWidth: 2)
                                .padding(-5)
                                .opacity(isSelected ? 1 : 0)
                        )
                        .scaleEffect(isSelected ? 1.03 : 1.0)
                        .shadow(
                            color: theme.color.opacity(isSelected ? 0.35 : 0.12),
                            radius: isSelected ? 12 : 6,
                            y: isSelected ? 6 : 3
                        )
                    }
                    .buttonStyle(PressableButtonStyle())
                    .animation(EcilyMotion.toggle, value: isSelected)
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            EcilyPrimaryCTA(title: "This is me", icon: "arrow.right", accent: selectedAccent.color, fg: fg) {
                onNext()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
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

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    @State private var statusIndex = 0
    @State private var mascotScale: CGFloat = 1.0
    @State private var didFinish = false

    private var fg: Color { isDarkMode ? .white : Color(hex: "#1A1A1A") }

    private let statusLines = [
        "Reading your goals…",
        "Ordering your worlds…",
        "Almost there…",
    ]

    // The user's worlds, the colors that tip the bookend sapling's branches.
    private let worldColors: [Color] = [
        EcilyDesign.Colors.gold, EcilyDesign.Colors.wallStreetGreen,
        EcilyDesign.Colors.taxBlue, EcilyDesign.Colors.creditPink,
        EcilyDesign.Colors.jobOrange
    ]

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
                .buttonStyle(PressableButtonStyle())
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            Spacer()

            // Bookend, the same seed planted in the prologue returns here as a
            // rooted sapling wearing the user's accent, branches = their worlds.
            // The metaphor that opened onboarding finally pays off. (The single
            // intentional centered exception, celebratory finale.)
            VStack(spacing: 0) {
                ZStack(alignment: .bottom) {
                    SeedView(stage: .sapling, accent: accentColor, branchColors: worldColors, size: 96)
                        .scaleEffect(mascotScale)
                    CilyMascotView(size: 46, expression: isGenerating ? .thinking : (didFinish ? .celebrating : .happy))
                        .offset(x: 82, y: 4)
                }

                Spacer().frame(height: 20)

                VStack(spacing: 12) {
                    Text(isGenerating
                         ? "Putting down roots…"
                         : "Your seed is rooted,\n\(firstName.isEmpty ? "friend" : firstName).")
                        .font(EcilyDesign.Fonts.display(38, weight: .black))
                        .foregroundColor(fg)
                        .multilineTextAlignment(.center)
                        .animation(EcilyMotion.flow, value: isGenerating)

                    Text("This is where it grows, your journey starts now.")
                        .font(EcilyDesign.Fonts.body(16))
                        .foregroundColor(fg.opacity(isDarkMode ? 0.55 : 0.50))
                        .multilineTextAlignment(.center)
                }

                Spacer().frame(height: 40)

                HStack(spacing: 10) {
                    SummaryPill(text: "\(interestCount) Topics selected", accent: accentColor, isDarkMode: isDarkMode)
                    SummaryPill(text: isDarkMode ? "Dark mode" : "Light mode", accent: accentColor, isDarkMode: isDarkMode)
                }
                .opacity(isGenerating ? 0.3 : 1.0)
                .animation(EcilyMotion.toggle, value: isGenerating)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)

            Spacer()

            VStack(spacing: 12) {
                EcilyPrimaryCTA(
                    title: "Start Learning",
                    icon: "arrow.right",
                    accent: accentColor,
                    isLoading: isGenerating,
                    loadingTitle: "Building your path…",
                    fg: fg
                ) {
                    onStart()
                }

                // Staged status, perceived progress instead of a dead spinner
                Text(isGenerating ? statusLines[statusIndex] : " ")
                    .font(EcilyDesign.Fonts.body(13, weight: .medium))
                    .foregroundColor(fg.opacity(0.45))
                    .contentTransition(.opacity)
                    .animation(.easeInOut(duration: 0.3), value: statusIndex)
                    .opacity(isGenerating ? 1 : 0)
                    .animation(EcilyMotion.toggle, value: isGenerating)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .onAppear {
            withAnimation(EcilyMotion.transition.delay(0.1)) { appeared = true }
        }
        .task(id: isGenerating) {
            guard isGenerating else { return }
            statusIndex = 0
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_400_000_000)
                if Task.isCancelled { return }
                withAnimation(.easeInOut(duration: 0.3)) {
                    statusIndex = (statusIndex + 1) % statusLines.count
                }
            }
        }
        .onChange(of: isGenerating) { was, now in
            // Completion beat, mascot celebrates before RootView swaps.
            if was && !now {
                didFinish = true
                if reduceMotion {
                    mascotScale = 1.0
                } else {
                    mascotScale = 0.9
                    withAnimation(EcilyMotion.cinematic) { mascotScale = 1.0 }
                }
            }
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
