//
//  ProfileView.swift
//  ecily

import SwiftUI

/// Session-scoped memory: ProfileView is presented as a sheet and rebuilt on
/// every open, so @State alone would replay the entry choreography (fades,
/// XP ring sweep, progress bars) on each visit. The first presentation per
/// app session animates; later ones land settled.
private enum ProfileEntryMemory {
    static var hasPlayed = false
}

struct ProfileView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var authVM: AuthViewModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @State private var showSignOutConfirm = false
    @State private var showDeleteConfirm = false
    @State private var showPrivacyPolicy = false
    @State private var showTerms = false
    @State private var showExplanationPicker = false
    @State private var showShop = false
    @State private var isDeletingAccount = false
    @State private var deleteError: String?
    // Starts true after the first presentation this session, no value change
    // on appear means none of the `value: appeared` animations re-fire.
    @State private var appeared = ProfileEntryMemory.hasPlayed
    // Canonical sound switch, EcilySound reads this exact key.
    @AppStorage("ecily.soundEnabled") private var soundEnabled = true

    private var user: EcilyUser? { userVM.user }
    private var isDark: Bool { colorScheme == .dark }
    private var accent: Color { userVM.accentColor }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var cardFill: Color      { isDark ? EcilyDesign.Colors.darkCard : .white }
    private var borderColor: Color   { isDark ? EcilyDesign.Colors.darkBorder : EcilyDesign.Colors.lightBorder }

    var body: some View {
        ZStack {
            ZStack {
                isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase
                LinearGradient(
                    colors: [
                        accent.opacity(isDark ? 0.45 : 0.22),
                        accent.opacity(isDark ? 0.16 : 0.10),
                        accent.opacity(isDark ? 0.04 : 0.02),
                        .clear
                    ],
                    startPoint: .topLeading,
                    endPoint: UnitPoint(x: 0.88, y: 0.75)
                )
            }
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: EcilyDesign.Spacing.section + 6) {
                    profileHero
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 12)
                        .animation(EcilyMotion.flow, value: appeared)
                    if let user {
                        TrophyShelfView(user: user)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 10)
                            .animation(EcilyMotion.flow.delay(0.10), value: appeared)
                    }
                    worldProgressSection
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 10)
                        .animation(EcilyMotion.flow.delay(0.13), value: appeared)
                    settingsSection
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 10)
                        .animation(EcilyMotion.flow.delay(0.19), value: appeared)
                    signOutLinks
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 10)
                        .animation(EcilyMotion.flow.delay(0.24), value: appeared)
                    Text("Ecily v\(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")")
                        .font(EcilyDesign.Fonts.body(12))
                        .foregroundColor(textSecondary.opacity(0.45))
                        .padding(.bottom, 4)
                    Spacer().frame(height: 100)
                }
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.top, EcilyDesign.Spacing.lg)
            }
            .onAppear {
                appeared = true
                ProfileEntryMemory.hasPlayed = true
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
                withAnimation(EcilyMotion.reveal) { isDeletingAccount = true }
                Task {
                    do {
                        try await authVM.deleteAccount(uid: uid)
                    } catch {
                        deleteError = error.localizedDescription
                    }
                    withAnimation(EcilyMotion.reveal) { isDeletingAccount = false }
                }
            }
        } message: {
            Text("This wipes your account and every bit of progress, for good. No takebacks.")
        }
        .alert("Couldn't delete account", isPresented: Binding(
            get: { deleteError != nil },
            set: { if !$0 { deleteError = nil } }
        )) {
            Button("OK") { deleteError = nil }
        } message: {
            Text(deleteError ?? "")
        }
        .sheet(isPresented: $showPrivacyPolicy) {
            PrivacyPolicyView()
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
        .sheet(isPresented: $showTerms) {
            TermsOfServiceView()
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
        .sheet(isPresented: $showShop) {
            ShopView()
                .environmentObject(userVM)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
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
                    Task {
                        await userVM.saveUser(u)
                        await PersonalizationEngine.shared.clearCache(uid: u.uid)
                    }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("How should I break things down for you?")
        }
        .overlay {
            if isDeletingAccount {
                ZStack {
                    // Material scrim, the heaviest moment gets real depth, not a flat dim
                    Rectangle()
                        .fill(EcilyDesign.glass(.ultraThinMaterial, solid: EcilyDesign.Colors.adaptiveSurface(colorScheme), reduceTransparency: reduceTransparency))
                        .overlay(Color.black.opacity(0.35))
                        .ignoresSafeArea()
                    VStack(spacing: 16) {
                        ProgressView().tint(accent).scaleEffect(1.4)
                        Text("Erasing it all…")
                            .font(EcilyDesign.Fonts.body(14))
                            .foregroundColor(textPrimary.opacity(0.7))
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
                }
                .transition(.opacity)
            }
        }
        // A sheet does NOT inherit the presenter's preferredColorScheme, so this
        // screen rendered in the system appearance and ignored the Appearance
        // toggle, flipping Home (under the sheet) but not itself. Bind it to the
        // user's choice so toggling updates this screen live.
        .preferredColorScheme(userVM.colorScheme)
    }

    // MARK: - Hero

    private var heroGradientColors: [Color] {
        let cardBase = isDark ? EcilyDesign.Colors.darkCard : accent.opacity(0.06)
        return [accent.opacity(isDark ? 0.35 : 0.20), cardBase]
    }

    private var heroAccentColor: Color { accent }

    private var memberSinceYear: String {
        let date = user?.joinDate ?? Date()
        let year = Calendar.current.component(.year, from: date)
        return "\(year)"
    }

    private var xpProgressToNextLevel: Double {
        guard let user else { return 0 }
        return Double(user.xp % AppConstants.xpPerLevel) / Double(AppConstants.xpPerLevel)
    }

    private var profileHero: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.md) {
            // Identity row, avatar + ring left, name stack right, share trailing
            HStack(alignment: .top, spacing: EcilyDesign.Spacing.md) {
                // Avatar with circular XP ring
                ZStack {
                    // XP ring background
                    Circle()
                        .stroke(isDark ? Color.white.opacity(0.07) : accent.opacity(0.15), lineWidth: 5)
                        .frame(width: 94, height: 94)

                    // XP ring progress, sweeps in on the session's first
                    // presentation only; later visits land already filled.
                    Circle()
                        .trim(from: 0, to: (appeared || reduceMotion) ? xpProgressToNextLevel : 0)
                        .stroke(
                            heroAccentColor,
                            style: StrokeStyle(lineWidth: 5, lineCap: .round)
                        )
                        .frame(width: 94, height: 94)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.8, dampingFraction: 0.7), value: xpProgressToNextLevel)
                        .animation(reduceMotion ? nil : EcilyMotion.fill.delay(0.15), value: appeared)

                    CilyMascotView(size: 72, expression: .happy)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(user?.name ?? ", ")
                        .font(EcilyDesign.Fonts.display(24, weight: .bold))
                        .foregroundColor(textPrimary)
                        .lineLimit(2)
                    if let handle = user?.username, !handle.isEmpty {
                        Text("@\(handle)")
                            .font(EcilyDesign.Fonts.body(13))
                            .foregroundColor(textSecondary)
                    }
                    Text("Member since \(memberSinceYear)")
                        .font(EcilyDesign.Fonts.body(11))
                        .foregroundColor(textSecondary.opacity(0.6))

                    if let user {
                        levelBadge(user: user)
                            .padding(.top, 6)
                        Text("\(user.xp % AppConstants.xpPerLevel) / \(AppConstants.xpPerLevel) XP to next")
                            .font(EcilyDesign.Fonts.mono(11))
                            .foregroundColor(textSecondary)
                            .padding(.top, 2)
                    }
                }

                Spacer(minLength: 8)

                // Share progress, trailing micro-action, 44pt tap target
                if let user {
                    ShareLink(
                        item: "Just hit Level \(user.level) on Ecily with \(user.xp) XP. Turns out learning money stuff is actually kinda fun.",
                        subject: Text("You should be on Ecily"),
                        message: Text("Come learn money with me on Ecily.")
                    ) {
                        HStack(spacing: 4) {
                            Image(systemName: "square.and.arrow.up")
                                .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                            Text("Show It Off")
                                .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                        }
                        .foregroundStyle(heroAccentColor.opacity(0.75))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(heroAccentColor.opacity(isDark ? 0.12 : 0.08))
                                .overlay(Capsule().stroke(heroAccentColor.opacity(0.22), lineWidth: 1))
                        )
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Share progress")
                }
            }

            // Stats, 2×2 tile grid (avoids banned 4-column symmetric row)
            if let user {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    profileStatTile(
                        value: "\(user.xp)",
                        label: "Total XP",
                        icon: "bolt.fill"
                    )
                    profileStatTile(
                        value: "\(user.streak)d",
                        label: "Streak",
                        icon: "flame.fill"
                    )
                    profileStatTile(
                        value: "\(user.ecilyCoins)",
                        label: "EC Coins",
                        icon: "circle.hexagongrid.fill"
                    )
                    profileStatTile(
                        value: "\(user.completedLessons.count)",
                        label: "Lessons Done",
                        icon: "checkmark.seal.fill"
                    )
                }
            }
        }
        .padding(EcilyDesign.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg)
                .fill(LinearGradient(colors: heroGradientColors, startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg)
                        .stroke(heroAccentColor.opacity(0.25), lineWidth: 1)
                )
        )
    }

    // Icons all carry the user accent, the values do the differentiating.
    private func profileStatTile(value: String, label: String, icon: String) -> some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(accent.opacity(isDark ? 0.16 : 0.11))
                    .frame(width: 34, height: 34)
                Image(systemName: icon)
                    .font(EcilyDesign.Fonts.sans(14, weight: .bold))
                    .foregroundStyle(accent)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(EcilyDesign.Fonts.mono(16, weight: .black))
                    .foregroundStyle(textPrimary)
                Text(label)
                    .font(EcilyDesign.Fonts.display(10, weight: .medium))
                    .foregroundStyle(textSecondary)
            }
            Spacer()
        }
        .padding(10)
        // Single treatment inside the bordered hero, no nested card chrome.
        // Radius 8 stays concentric with the 24pt hero at 16pt padding.
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(EcilyDesign.Colors.adaptiveCardFill(colorScheme))
        )
    }

    private func levelBadge(user: EcilyUser) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "bolt.fill")
                .font(EcilyDesign.Fonts.display(12))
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

    // MARK: - World Progress

    @State private var selectedWorldToNavigate: World? = nil

    private var worldProgressSection: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.md) {
            sectionHeader("YOUR WORLDS")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(Array(Curriculum.worlds.enumerated()), id: \.element.id) { idx, world in
                    Button {
                        Haptics.tap()
                        selectedWorldToNavigate = world
                    } label: {
                        worldProgressCell(world: world, index: idx)
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
        }
        .sheet(item: $selectedWorldToNavigate) { world in
            WorldDetailViewSheetWrapper(world: world)
                .environmentObject(userVM)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
    }

    private func worldProgressCell(world: World, index: Int) -> some View {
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
                        .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(world.accentColor)
                }
                Spacer()
                if isComplete {
                    Image(systemName: "checkmark.seal.fill")
                        .font(EcilyDesign.Fonts.display(14))
                        .foregroundColor(EcilyDesign.Colors.gold)
                } else {
                    Text("\(Int(pct * 100))%")
                        .font(EcilyDesign.Fonts.body(11, weight: .bold))
                        .foregroundColor(world.accentColor.opacity(0.8))
                }
            }
            Text(world.name)
                .font(EcilyDesign.Fonts.body(12, weight: .semibold))
                .foregroundColor(textPrimary)
                // Long world names get a second line at accessibility sizes
                // instead of a destructive 1-line truncation.
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Text("\(completed)/\(total)")
                .font(EcilyDesign.Fonts.body(10))
                .foregroundColor(textSecondary)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(EcilyDesign.Colors.adaptiveBorder(colorScheme))
                        .frame(height: 5)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(world.accentColor)
                        // Spring-driven sweep after the section's stagger settles
                        .frame(width: geo.size.width * ((appeared || reduceMotion) ? pct : 0), height: 5)
                        .animation(
                            reduceMotion
                                ? nil
                                : EcilyMotion.fill.delay(0.13 + Double(index) * EcilyMotion.staggerStep),
                            value: appeared
                        )
                }
            }
            .frame(height: 5)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(cardFill)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                        .stroke(isComplete ? EcilyDesign.Colors.gold.opacity(0.35) : borderColor, lineWidth: 1)
                )
                .shadow(color: isDark ? .clear : accent.opacity(0.05), radius: 8, y: 2)
        )
    }

    // MARK: - Settings

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.md) {
            sectionHeader("SETTINGS")

            VStack(spacing: 0) {
                if let user {
                    appearanceToggle(user: user)
                    Divider().overlay(borderColor).padding(.leading, 56)
                    accentPicker(user: user)
                    Divider().overlay(borderColor).padding(.leading, 56)
                }

                soundsToggle
                Divider().overlay(borderColor).padding(.leading, 56)

                settingsRow(
                    icon: "circle.hexagongrid.fill",
                    label: "Coin Shop",
                    color: textSecondary,
                    badgeColor: EcilyDesign.Colors.gold,
                    badge: user.map { "\($0.ecilyCoins) EC" }
                ) {
                    showShop = true
                }
                Divider().overlay(borderColor).padding(.leading, 56)

                settingsRow(
                    icon: "text.bubble.fill",
                    label: "How Cily Explains Things",
                    color: textSecondary,
                    badge: user.map { styleBadge($0.explanationStyle) }
                ) {
                    showExplanationPicker = true
                }

                Divider().overlay(borderColor).padding(.leading, 56)
                settingsRow(icon: "lock.shield", label: "Privacy Policy", color: textSecondary) {
                    showPrivacyPolicy = true
                }
                Divider().overlay(borderColor).padding(.leading, 56)
                settingsRow(icon: "doc.text", label: "Terms of Service", color: textSecondary) {
                    showTerms = true
                }
            }
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .fill(cardFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                            .stroke(borderColor, lineWidth: isDark ? 0 : 1)
                    )
                    .shadow(color: isDark ? .clear : accent.opacity(0.06), radius: 12, y: 3)
            )
        }
    }

    private func accentPicker(user: EcilyUser) -> some View {
        HStack {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(textSecondary.opacity(0.15))
                    .frame(width: 32, height: 32)
                Image(systemName: "paintpalette.fill")
                    .font(EcilyDesign.Fonts.display(14))
                    .foregroundColor(textSecondary)
            }
            Text("Accent")
                .font(EcilyDesign.Fonts.body(15))
                .foregroundColor(textPrimary)
            Spacer()
            HStack(spacing: 10) {
                ForEach(AccentTheme.allCases, id: \.self) { theme in
                    Button {
                        Task { await userVM.updateAccentTheme(theme) }
                        Haptics.tap()
                    } label: {
                        Circle()
                            .fill(theme.color)
                            .frame(width: 26, height: 26)
                            // Neutral detached halo ring, legible on all six
                            // themes, never fights the swatch color itself.
                            .overlay(
                                Circle()
                                    .stroke(textPrimary.opacity(isDark ? 0.9 : 0.7), lineWidth: 2)
                                    .frame(width: 32, height: 32)
                                    .opacity(user.accentTheme == theme ? 1 : 0)
                            )
                            .scaleEffect(user.accentTheme == theme ? 1.10 : 1.0)
                            .animation(EcilyMotion.toggle, value: user.accentTheme)
                    }
                    .buttonStyle(PressableButtonStyle())
                    .accessibilityLabel("Theme: \(theme.label)")
                    .accessibilityAddTraits(user.accentTheme == theme ? .isSelected : [])
                }
            }
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.vertical, EcilyDesign.Spacing.md + 2)
    }

    private func appearanceToggle(user: EcilyUser) -> some View {
        HStack {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(textSecondary.opacity(0.15))
                    .frame(width: 32, height: 32)
                Image(systemName: user.colorScheme == .dark ? "moon.fill" : "sun.max.fill")
                    .font(EcilyDesign.Fonts.display(14))
                    .foregroundColor(textSecondary)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("Appearance")
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundColor(textPrimary)
                Text(user.colorScheme == .dark ? "Dark" : "Light")
                    .font(EcilyDesign.Fonts.body(11))
                    .foregroundColor(textSecondary)
            }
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
            .accessibilityLabel("Appearance, \(user.colorScheme == .dark ? "Dark" : "Light")")
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.vertical, EcilyDesign.Spacing.md + 2)
    }

    // Mirrors appearanceToggle exactly, icon in textSecondary (Phase 1
    // convention), gold toggle tint, On/Off subline.
    private var soundsToggle: some View {
        HStack {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(textSecondary.opacity(0.15))
                    .frame(width: 32, height: 32)
                Image(systemName: soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                    .font(EcilyDesign.Fonts.display(14))
                    .foregroundColor(textSecondary)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("Sounds")
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundColor(textPrimary)
                Text(soundEnabled ? "On" : "Off")
                    .font(EcilyDesign.Fonts.body(11))
                    .foregroundColor(textSecondary)
            }
            Spacer()
            Toggle("", isOn: $soundEnabled)
                .tint(EcilyDesign.Colors.gold)
                .accessibilityLabel("Sounds, \(soundEnabled ? "on" : "off")")
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.vertical, EcilyDesign.Spacing.md + 2)
    }

    private func styleLabel(_ s: ExplanationStyle) -> String {
        switch s {
        case .simple: return "Keep it simple, short and zero jargon"
        case .normal: return "Just right, chill and clear"
        case .deep:   return "Go deep, give me all the details"
        }
    }

    // Short, human badge for the settings row, no teacher words.
    private func styleBadge(_ s: ExplanationStyle) -> String {
        switch s {
        case .simple: return "Quick"
        case .normal: return "Balanced"
        case .deep:   return "In Depth"
        }
    }

    private func settingsRow(
        icon: String,
        label: String,
        color: Color,
        badgeColor: Color? = nil,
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
                        .font(EcilyDesign.Fonts.display(14))
                        .foregroundColor(color)
                }
                Text(label)
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundColor(textPrimary)
                Spacer()
                if let badge {
                    Text(badge)
                        .font(EcilyDesign.Fonts.body(11, weight: .semibold))
                        .foregroundColor(badgeColor ?? color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill((badgeColor ?? color).opacity(0.12)))
                }
                Image(systemName: "chevron.right")
                    .font(EcilyDesign.Fonts.display(12))
                    .foregroundColor(textSecondary.opacity(0.5))
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.vertical, EcilyDesign.Spacing.md + 2)
        }
        .buttonStyle(PressableButtonStyle())
    }

    // MARK: - Sign Out / Delete

    private var signOutLinks: some View {
        VStack(spacing: 0) {
            Button {
                showSignOutConfirm = true
            } label: {
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(EcilyDesign.Colors.error.opacity(0.13))
                            .frame(width: 32, height: 32)
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(EcilyDesign.Fonts.display(14))
                            .foregroundColor(EcilyDesign.Colors.error)
                    }
                    Text("Sign Out")
                        .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                        .foregroundColor(EcilyDesign.Colors.error)
                    Spacer()
                }
                .padding(EcilyDesign.Spacing.md)
            }
            .buttonStyle(PressableButtonStyle())

            Divider()
                .overlay(borderColor)
                .padding(.leading, 56)

            Button {
                showDeleteConfirm = true
            } label: {
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(EcilyDesign.Colors.error.opacity(0.07))
                            .frame(width: 32, height: 32)
                        Image(systemName: "trash")
                            .font(EcilyDesign.Fonts.display(13))
                            .foregroundColor(EcilyDesign.Colors.error.opacity(0.55))
                    }
                    Text("Delete Account")
                        .font(EcilyDesign.Fonts.body(15))
                        .foregroundColor(EcilyDesign.Colors.error.opacity(0.55))
                    Spacer()
                }
                .padding(EcilyDesign.Spacing.md)
            }
            .buttonStyle(PressableButtonStyle())
        }
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                .fill(cardFill)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                        .stroke(EcilyDesign.Colors.error.opacity(0.15), lineWidth: 1)
                )
                .shadow(color: isDark ? .clear : EcilyDesign.Colors.error.opacity(0.05), radius: 10, y: 2)
        )
    }

    // MARK: - Helpers

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(EcilyDesign.Fonts.body(11, weight: .black))
            .foregroundColor(textSecondary.opacity(0.65))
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
