//
//  ProfileView.swift
//  ecily

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var authVM: AuthViewModel
    @EnvironmentObject private var classroomService: ClassroomService
    @State private var showSignOutConfirm = false
    @State private var showDeleteConfirm = false
    @State private var showLeaveClassConfirm = false
    @State private var showPrivacyPolicy = false
    @State private var showTerms = false
    @State private var showExplanationPicker = false
    @State private var showShop = false
    @State private var isDeletingAccount = false
    @State private var deleteError: String?

    private var user: EcilyUser? { userVM.user }

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: EcilyDesign.Spacing.lg) {
                    profileHero
                    rankSection
                    worldProgressSection
                    settingsSection
                    signOutLinks
                    Text("Ecily v1.0.0")
                        .font(EcilyDesign.Fonts.body(12))
                        .foregroundColor(.white.opacity(0.2))
                        .padding(.bottom, 4)
                    Spacer().frame(height: 100)
                }
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.top, EcilyDesign.Spacing.lg)
            }
        }
        .confirmationDialog("Sign out?", isPresented: $showSignOutConfirm) {
            Button("Sign Out", role: .destructive) {
                try? authVM.signOut()
            }
        }
        .confirmationDialog(
            "Delete Account?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete My Account", role: .destructive) {
                guard let uid = userVM.user?.uid else { return }
                isDeletingAccount = true
                Task {
                    do {
                        try await authVM.deleteAccount(uid: uid)
                    } catch {
                        deleteError = error.localizedDescription
                    }
                    isDeletingAccount = false
                }
            }
        } message: {
            Text("This permanently deletes your account and all progress. This cannot be undone.")
        }
        .alert("Couldn't delete account", isPresented: .constant(deleteError != nil)) {
            Button("OK") { deleteError = nil }
        } message: {
            Text(deleteError ?? "")
        }
        .sheet(isPresented: $showPrivacyPolicy) { PrivacyPolicyView() }
        .sheet(isPresented: $showTerms) { TermsOfServiceView() }
        .sheet(isPresented: $showShop) {
            ShopView()
                .environmentObject(userVM)
        }
        .confirmationDialog(
            "Leave this class?",
            isPresented: $showLeaveClassConfirm,
            titleVisibility: .visible
        ) {
            Button("Leave Class", role: .destructive) {
                guard let u = userVM.user, let code = u.classroomCode else { return }
                Task {
                    try? await classroomService.leaveClassroom(code: code, studentUID: u.uid)
                    var updated = u
                    updated.classroomCode = nil
                    updated.role = .independent
                    await userVM.saveUser(updated)
                }
            }
        } message: {
            Text("Your teacher will no longer see your progress. You can rejoin anytime with the class code.")
        }
        .confirmationDialog(
            "Explanation Style",
            isPresented: $showExplanationPicker,
            titleVisibility: .visible
        ) {
            ForEach(ExplanationStyle.allCases, id: \.self) { style in
                Button(styleLabel(style)) {
                    guard var u = userVM.user else { return }
                    u.explanationStyle = style
                    Task { await userVM.saveUser(u) }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Pick how Cily explains things to you.")
        }
        .overlay {
            if isDeletingAccount {
                ZStack {
                    Color.black.opacity(0.6).ignoresSafeArea()
                    VStack(spacing: 16) {
                        ProgressView().tint(EcilyDesign.Colors.gold).scaleEffect(1.4)
                        Text("Deleting account…")
                            .font(EcilyDesign.Fonts.body(14))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
        }
    }

    // MARK: - Hero

    private var heroGradientColors: [Color] {
        let skin = user?.equippedSkin ?? "default"
        switch skin {
        case "neon":    return [EcilyDesign.Colors.cryptoNeon.opacity(0.18), EcilyDesign.Colors.darkCard]
        case "crypto":  return [EcilyDesign.Colors.cryptoPurple.opacity(0.18), EcilyDesign.Colors.darkCard]
        case "green":   return [EcilyDesign.Colors.wallStreetGreen.opacity(0.15), EcilyDesign.Colors.darkCard]
        default:        return [EcilyDesign.Colors.gold.opacity(0.12), EcilyDesign.Colors.darkCard]
        }
    }

    private var heroAccentColor: Color {
        let skin = user?.equippedSkin ?? "default"
        switch skin {
        case "neon":    return EcilyDesign.Colors.cryptoNeon
        case "crypto":  return EcilyDesign.Colors.cryptoPurple
        case "green":   return EcilyDesign.Colors.wallStreetGreen
        default:        return EcilyDesign.Colors.gold
        }
    }

    private var memberSinceYear: String {
        // Use creation timestamp if available, fall back to current year
        let year = Calendar.current.component(.year, from: Date())
        return "\(year)"
    }

    private var xpProgressToNextLevel: Double {
        guard let user else { return 0 }
        return Double(user.xp % 500) / 500.0
    }

    private var profileHero: some View {
        ZStack {
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg)
                .fill(LinearGradient(colors: heroGradientColors, startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg)
                        .stroke(heroAccentColor.opacity(0.25), lineWidth: 1)
                )

            VStack(spacing: EcilyDesign.Spacing.md) {
                // Avatar with circular XP ring
                ZStack {
                    // XP ring background
                    Circle()
                        .stroke(Color.white.opacity(0.07), lineWidth: 5)
                        .frame(width: 94, height: 94)

                    // XP ring progress
                    Circle()
                        .trim(from: 0, to: xpProgressToNextLevel)
                        .stroke(
                            LinearGradient(
                                colors: [heroAccentColor, heroAccentColor.opacity(0.5)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 5, lineCap: .round)
                        )
                        .frame(width: 94, height: 94)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.8, dampingFraction: 0.7), value: xpProgressToNextLevel)

                    CilyMascotView(size: 72, expression: .happy)
                        .overlay(alignment: .topTrailing) {
                            if let user {
                                ShareLink(
                                    item: "I just hit Level \(user.level) on Ecily with \(user.xp) XP! Learning personal finance has never been this fun.",
                                    subject: Text("Check out Ecily"),
                                    message: Text("Join me on Ecily — the finance app for teens!")
                                ) {
                                    Image(systemName: "square.and.arrow.up")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(.white.opacity(0.6))
                                        .frame(width: 32, height: 32)
                                        .background(Circle().fill(Color.white.opacity(0.08)))
                                }
                                .offset(x: 36, y: -4)
                            }
                        }
                }
                .padding(.top, EcilyDesign.Spacing.md)

                VStack(spacing: 4) {
                    Text(user?.name ?? "—")
                        .font(EcilyDesign.Fonts.display(22))
                        .foregroundColor(.white)
                    Text(user?.email ?? "")
                        .font(EcilyDesign.Fonts.body(13))
                        .foregroundColor(.white.opacity(0.4))
                    Text("Member since \(memberSinceYear)")
                        .font(EcilyDesign.Fonts.body(11))
                        .foregroundColor(.white.opacity(0.28))
                }

                if let user { levelBadge(user: user) }

                // Stats row — colored icons, larger numbers
                HStack(spacing: 0) {
                    profileStat(value: "\(user?.xp ?? 0)", label: "XP",
                                icon: "bolt.fill", iconColor: EcilyDesign.Colors.xpBlue)
                    statDivider
                    profileStat(value: "\(user?.streak ?? 0)", label: "Streak",
                                icon: "flame.fill", iconColor: EcilyDesign.Colors.streakFire)
                    statDivider
                    profileStat(value: "\(user?.ecilyCoins ?? 0)", label: "Coins",
                                icon: "circle.hexagongrid.fill", iconColor: EcilyDesign.Colors.gold)
                    statDivider
                    profileStat(value: "\(user?.completedLessons.count ?? 0)", label: "Lessons",
                                icon: "checkmark.seal.fill", iconColor: EcilyDesign.Colors.wallStreetGreen)
                }
                .padding(.vertical, EcilyDesign.Spacing.md)
                .padding(.bottom, EcilyDesign.Spacing.sm)
            }
        }
    }

    private var statDivider: some View {
        Rectangle()
            .fill(EcilyDesign.Colors.darkBorder)
            .frame(width: 1, height: 32)
    }

    private func levelBadge(user: EcilyUser) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "bolt.fill")
                .font(.system(size: 12))
                .foregroundColor(heroAccentColor)
            Text("Lvl \(user.level) · \(levelTitle(level: user.level))")
                .font(EcilyDesign.Fonts.body(13, weight: .bold))
                .foregroundColor(heroAccentColor)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(heroAccentColor.opacity(0.1))
                .overlay(Capsule().stroke(heroAccentColor.opacity(0.3), lineWidth: 1))
        )
    }

    private func profileStat(value: String, label: String, icon: String, iconColor: Color) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(iconColor)
            Text(value)
                .font(EcilyDesign.Fonts.display(18, weight: .black))
                .foregroundColor(.white)
            Text(label)
                .font(EcilyDesign.Fonts.body(11))
                .foregroundColor(.white.opacity(0.35))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Rank Section

    private var rankSection: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.sm) {
            sectionHeader("RANK & PROGRESS")

            if let user {
                let xpInLevel = user.xp % 500
                let pct = Double(xpInLevel) / 500.0

                ZStack {
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                        .fill(EcilyDesign.Colors.darkCard)

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 8) {
                                    Text(rankBadge(xp: user.xp))
                                        .font(.system(size: 20))
                                    Text(rankLabel(xp: user.xp))
                                        .font(EcilyDesign.Fonts.display(16, weight: .black))
                                        .foregroundColor(rankColor(xp: user.xp))
                                }
                                Text("Level \(user.level) · \(xpInLevel) / 500 XP to next")
                                    .font(EcilyDesign.Fonts.body(12))
                                    .foregroundColor(.white.opacity(0.4))
                            }
                            Spacer()
                            Text(levelTitle(level: user.level))
                                .font(EcilyDesign.Fonts.body(12, weight: .semibold))
                                .foregroundColor(EcilyDesign.Colors.gold)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(EcilyDesign.Colors.gold.opacity(0.1)))
                        }

                        // XP progress bar with milestone ticks
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.white.opacity(0.08))
                                    .frame(height: 8)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(LinearGradient(
                                        colors: [EcilyDesign.Colors.xpBlue, Color(hex: "#C084FC")],
                                        startPoint: .leading, endPoint: .trailing
                                    ))
                                    .frame(width: geo.size.width * pct, height: 8)
                                    .animation(.spring(), value: pct)

                                // Milestone ticks at 25%, 50%, 75%
                                ForEach([0.25, 0.5, 0.75], id: \.self) { fraction in
                                    Rectangle()
                                        .fill(Color.white.opacity(0.25))
                                        .frame(width: 1, height: 12)
                                        .offset(x: geo.size.width * fraction - 0.5, y: -2)
                                }
                            }
                        }
                        .frame(height: 8)

                        HStack(spacing: 6) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 11))
                                .foregroundColor(EcilyDesign.Colors.xpBlue)
                            Text("\(user.xp) XP total · \(user.completedLessons.count) lessons")
                                .font(EcilyDesign.Fonts.body(12))
                                .foregroundColor(.white.opacity(0.45))
                        }
                    }
                    .padding(EcilyDesign.Spacing.md)
                }
            }
        }
    }

    private func rankBadge(xp: Int) -> String {
        switch xp {
        case 0..<500:   return "🥉"
        case 500..<2000: return "🥈"
        case 2000..<5000: return "🥇"
        default:         return "💎"
        }
    }

    private func rankLabel(xp: Int) -> String {
        switch xp {
        case 0..<500:   return "Bronze"
        case 500..<2000: return "Silver"
        case 2000..<5000: return "Gold"
        default:         return "Platinum"
        }
    }

    private func rankColor(xp: Int) -> Color {
        switch xp {
        case 0..<500:   return Color(hex: "#CD7F32")
        case 500..<2000: return Color(hex: "#C0C0C0")
        case 2000..<5000: return EcilyDesign.Colors.gold
        default:         return EcilyDesign.Colors.cryptoNeon
        }
    }

    // MARK: - World Progress

    private var worldProgressSection: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.sm) {
            sectionHeader("WORLDS")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(Curriculum.worlds, id: \.id) { world in
                    worldProgressCell(world: world)
                }
            }
        }
    }

    private func worldProgressCell(world: World) -> some View {
        let completed = user?.worldProgress[world.id]?.completedLessons.count ?? 0
        let total = world.lessons.count
        let pct = total > 0 ? Double(completed) / Double(total) : 0
        let isComplete = pct >= 1.0

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    Circle()
                        .fill(world.accentColor.opacity(0.15))
                        .frame(width: 32, height: 32)
                    Image(systemName: world.icon)
                        .font(.system(size: 15, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(world.accentColor)
                }
                Spacer()
                if isComplete {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 14))
                        .foregroundColor(EcilyDesign.Colors.gold)
                } else {
                    Text("\(Int(pct * 100))%")
                        .font(EcilyDesign.Fonts.body(11, weight: .bold))
                        .foregroundColor(world.accentColor.opacity(0.8))
                }
            }
            Text(world.name)
                .font(EcilyDesign.Fonts.body(12, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(1)
            Text("\(completed)/\(total)")
                .font(EcilyDesign.Fonts.body(10))
                .foregroundColor(.white.opacity(0.35))
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3).fill(Color.white.opacity(0.07)).frame(height: 5)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(LinearGradient(
                            colors: [world.accentColor, world.secondaryColor],
                            startPoint: .leading, endPoint: .trailing
                        ))
                        .frame(width: geo.size.width * pct, height: 5)
                        .shadow(color: world.accentColor.opacity(0.4), radius: 3)
                }
            }
            .frame(height: 5)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(EcilyDesign.Colors.darkCard)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                        .stroke(isComplete ? EcilyDesign.Colors.gold.opacity(0.25) : Color.clear, lineWidth: 1)
                )
        )
    }

    // MARK: - Settings

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.sm) {
            sectionHeader("SETTINGS")

            VStack(spacing: 0) {
                if let user {
                    appearanceToggle(user: user)
                    Divider().background(EcilyDesign.Colors.darkBorder).padding(.leading, 56)
                }

                settingsRow(
                    icon: "circle.hexagongrid.fill",
                    label: "Coin Shop",
                    color: EcilyDesign.Colors.gold,
                    badge: user?.ecilyCoins != nil ? "\(user!.ecilyCoins) EC" : nil
                ) {
                    showShop = true
                }
                Divider().background(EcilyDesign.Colors.darkBorder).padding(.leading, 56)

                settingsRow(
                    icon: "text.bubble.fill",
                    label: "Explanation Style: \(user?.explanationStyle.rawValue.capitalized ?? "Normal")",
                    color: EcilyDesign.Colors.xpBlue
                ) {
                    showExplanationPicker = true
                }

                if let u = user, u.role == .student, let code = u.classroomCode, !code.isEmpty {
                    Divider().background(EcilyDesign.Colors.darkBorder).padding(.leading, 56)
                    settingsRow(
                        icon: "rectangle.portrait.and.arrow.right",
                        label: "Leave Class (\(code))",
                        color: EcilyDesign.Colors.error
                    ) {
                        showLeaveClassConfirm = true
                    }
                }

                Divider().background(EcilyDesign.Colors.darkBorder).padding(.leading, 56)
                settingsRow(icon: "lock.shield", label: "Privacy Policy", color: EcilyDesign.Colors.xpBlue) {
                    showPrivacyPolicy = true
                }
                Divider().background(EcilyDesign.Colors.darkBorder).padding(.leading, 56)
                settingsRow(icon: "doc.text", label: "Terms of Service", color: EcilyDesign.Colors.budgetTeal) {
                    showTerms = true
                }
                Divider().background(EcilyDesign.Colors.darkBorder).padding(.leading, 56)
                settingsRow(icon: "questionmark.circle", label: "Help & FAQ", color: EcilyDesign.Colors.wallStreetGreen) {}
            }
            .background(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md).fill(EcilyDesign.Colors.darkCard))
        }
    }

    private func appearanceToggle(user: EcilyUser) -> some View {
        HStack {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(EcilyDesign.Colors.gold.opacity(0.15))
                    .frame(width: 32, height: 32)
                Image(systemName: user.colorScheme == .dark ? "moon.fill" : "sun.max.fill")
                    .font(.system(size: 14))
                    .foregroundColor(EcilyDesign.Colors.gold)
            }
            Text(user.colorScheme == .dark ? "Dark Mode" : "Light Mode")
                .font(EcilyDesign.Fonts.body(15))
                .foregroundColor(.white)
            Spacer()
            Toggle("", isOn: Binding(
                get: { user.colorScheme == .dark },
                set: { isDark in
                    Task {
                        var updated = user
                        updated.colorScheme = isDark ? .dark : .light
                        await userVM.saveUser(updated)
                    }
                }
            ))
            .tint(EcilyDesign.Colors.gold)
        }
        .padding(EcilyDesign.Spacing.md)
    }

    private func styleLabel(_ s: ExplanationStyle) -> String {
        switch s {
        case .simple: return "Simple — short sentences, no jargon"
        case .normal: return "Normal — balanced casual tone"
        case .deep:   return "Deep — full technical depth"
        }
    }

    private func settingsRow(
        icon: String,
        label: String,
        color: Color,
        badge: String? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color.opacity(0.15))
                        .frame(width: 32, height: 32)
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundColor(color)
                }
                Text(label)
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundColor(.white)
                Spacer()
                if let badge {
                    Text(badge)
                        .font(EcilyDesign.Fonts.body(11, weight: .semibold))
                        .foregroundColor(color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(color.opacity(0.12)))
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.2))
            }
            .padding(EcilyDesign.Spacing.md)
        }
    }

    // MARK: - Sign Out / Delete

    private var signOutLinks: some View {
        VStack(spacing: 6) {
            Button {
                showSignOutConfirm = true
            } label: {
                Text("Sign Out")
                    .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }

            Button {
                showDeleteConfirm = true
            } label: {
                Text("Delete Account")
                    .font(EcilyDesign.Fonts.body(12))
                    .foregroundColor(EcilyDesign.Colors.error.opacity(0.45))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
        }
    }

    // MARK: - Helpers

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(EcilyDesign.Fonts.body(11, weight: .black))
            .foregroundColor(.white.opacity(0.3))
            .tracking(2)
    }

    private func levelTitle(level: Int) -> String {
        switch level {
        case 1:       return "Money Newbie"
        case 2:       return "Budget Beginner"
        case 3:       return "Coin Collector"
        case 4:       return "Dollar Hustler"
        case 5:       return "Savings Savant"
        case 6:       return "Market Watcher"
        case 7:       return "Portfolio Pro"
        case 8:       return "Wealth Builder"
        case 9:       return "Finance Elite"
        default:      return "Cily Legend"
        }
    }
}
