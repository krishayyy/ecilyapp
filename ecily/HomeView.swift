// HomeView.swift
// ecily

import SwiftUI

/// Session-scoped memory for the cold-open "welcome back" beat, HomeView is
/// rebuilt on tab switches, so @State alone would replay it every visit.
/// (Same pattern as ProfileEntryMemory in ProfileView.)
private enum HomeSessionMemory {
    static var hasPlayedColdOpen = false
}

struct HomeView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var spendingStore: SpendingStore
    @EnvironmentObject private var groq: GroqService
    @EnvironmentObject private var socialService: SocialService
    @EnvironmentObject private var stockService: StockService
    @ObservedObject private var memory = EcilyMemory.shared
    @Binding var selectedTab: AppTab
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @State private var progressAppeared = false
    @State private var selectedWorld: World? = nil
    @State private var lockedWorldInfo: World? = nil
    @State private var celebrationKind: CelebrationKind? = nil
    // Session-start moment: starts settled (1.0) on every appearance after the
    // cold open, so re-visits never replay the welcome-back beat.
    @State private var featuredSettle: CGFloat = HomeSessionMemory.hasPlayedColdOpen ? 1.0 : 1.02
    @State private var reviewRingBreathe = false
    @State private var showBudgetTracker = false
    @State private var showQuickAdd = false
    @State private var selectedLesson: Lesson? = nil
    @State private var lessonWorld: World? = nil
    @State private var showProfile = false
    @State private var showReview = false
    @State private var showLeague = false
    @State private var showTree = false
    @State private var showToday = false

    private var accent: Color  { userVM.accentColor }
    private var isDark: Bool   { colorScheme == .dark }

    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? Color.white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var textTertiary: Color  { isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28) }

    // Scheme-aware accent: iridescent in light, black-&-gold in dark. `tintFill`
    // for fills (progress, pills), `tintText` for gradient text, `tintSolid` for
    // borders/chips, `tintSheen` for the faint card sheen.
    private var tintFill: LinearGradient {
        let c: [Color] = isDark
            ? [Color(hex: "#A88850"), Color(hex: "#C9A96E"), Color(hex: "#E0C28A")]
            : [Color(hex: "#8FA0F0"), Color(hex: "#EBA6CB"), Color(hex: "#F6C89A")]
        return LinearGradient(colors: c, startPoint: .leading, endPoint: .trailing)
    }
    private var tintText: LinearGradient {
        let c: [Color] = isDark
            ? [Color(hex: "#E8CE95"), Color(hex: "#C9A96E")]
            : [Color(hex: "#6E79D6"), Color(hex: "#C56E9C"), Color(hex: "#C49A5E")]
        return LinearGradient(colors: c, startPoint: .leading, endPoint: .trailing)
    }
    private var tintSolid: Color { isDark ? EcilyDesign.Colors.gold : Color(hex: "#8FA0F0") }
    private var tintSheen: [Color] {
        isDark
            ? [Color(hex: "#E0C28A").opacity(0.5), Color(hex: "#C9A96E").opacity(0.4), Color(hex: "#A88850").opacity(0.32)]
            : [Color(hex: "#8FA0F0").opacity(0.5), Color(hex: "#EBA6CB").opacity(0.4), Color(hex: "#F6C89A").opacity(0.4)]
    }

    /// Backdrop: light = soft iridescent bloom (rhymes with onboarding);
    /// dark = a warm gold glow up top (black-&-gold, premium).
    private var dashBackdrop: some View {
        ZStack {
            (isDark ? Color(hex: "#080808") : Color(hex: "#FAFAF8"))
            if isDark {
                RadialGradient(
                    colors: [EcilyDesign.Colors.gold.opacity(0.20), EcilyDesign.Colors.gold.opacity(0.0)],
                    center: .top, startRadius: 0, endRadius: 440)
                    .blur(radius: 30)
                    .offset(y: -110)
            } else {
                IridescentBloom(scheme: colorScheme)
                    .frame(width: 520, height: 520)
                    .opacity(0.78)
                    .blur(radius: 42)
                    .offset(y: -330)
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Computed values

    private var firstName: String {
        guard let n = userVM.user?.name, !n.isEmpty else { return "there" }
        return String(n.split(separator: " ").first ?? Substring(n))
    }
    private var streak: Int      { userVM.user?.streak ?? 0 }
    private var level: Int       { userVM.user?.level ?? 1 }
    private var xp: Int          { userVM.user?.xp ?? 0 }
    private var coins: Int       { userVM.user?.ecilyCoins ?? 0 }
    private var lessons: Int     { userVM.user?.completedLessons.count ?? 0 }
    private var xpIntoLevel: Int { xp % AppConstants.xpPerLevel }
    private var xpToNext: Int    { AppConstants.xpPerLevel - xpIntoLevel }

    /// Time-of-day greeting word, this gets joined with the user's first name
    /// into the header headline ("Good morning, Krishay") so the top of Home
    /// addresses them by name.
    private var timeGreeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 0..<5:   return "Up late"
        case 5..<12:  return "Good morning"
        case 12..<17: return "Good afternoon"
        default:      return "Good evening"
        }
    }

    /// Optional streak-flex line that sits above the name greeting once the run
    /// means something, the app remembers, without a badge or a guilt trip.
    /// Kept short: it's uppercased + tracked and must stay one line.
    private var streakEyebrow: String? {
        if streak >= 30 { return "Day \(streak). A lifestyle now." }
        if streak >= 14 { return "Two weeks deep. No notes." }
        if streak >= 7  { return "A week straight. Quiet flex." }
        return nil
    }

    private var motivationLine: String {
        // Genuine first-timer: nothing started, nothing learned. Don't fake a streak.
        if !hasStarted && lessons == 0 {
            return "Fresh start. Let's get you some money sense."
        }
        if lessons == 0   { return "Your first lesson is right there. No pressure." }
        if streak == 1    { return "Day one in the bag. Don't ghost me tomorrow." }
        if xpToNext < 100 { return "\(xpToNext) XP off Level \(level + 1). So close." }
        if streak == 0    { return "Streak's at zero, let's fix that today." }
        return "\(streak) days straight. Kinda showing off, honestly."
    }

    private var homeEcho: CilyEcho? {
        CilyEchoEngine.echo(for: .homeReturn, memory: memory)
    }

    /// The streak is already banked for today, a lesson (or world finish) was
    /// recorded since midnight. `lastActiveDate` can't carry this signal: it's
    /// stamped on every Home appearance, not on real work.
    private var didLessonToday: Bool {
        memory.moments.contains { m in
            (m.tag == .lessonAced || m.tag == .lessonStruggled || m.tag == .worldCompleted)
                && Calendar.current.isDateInToday(m.date)
        }
    }

    private var continueWorld: World? {
        guard let user = userVM.user else { return Curriculum.worlds.first }
        // 1. Active mid-lesson world (grandfathered, always unlocked)
        if let id = user.currentWorldID, let w = Curriculum.worlds.first(where: { $0.id == id }) { return w }
        // 2. First *uncompleted, unlocked* world in recommended order, never
        //    feature a world the learner can't enter yet.
        for id in user.recommendedWorldOrder {
            if let w = Curriculum.worlds.first(where: { $0.id == id }) {
                let done = user.worldProgress[id]?.completedLessons.count ?? 0
                if done < w.lessons.count && !isWorldLocked(w) { return w }
            }
        }
        // 3. First uncompleted, unlocked world in curriculum order (fallback)
        for w in Curriculum.worlds {
            let done = user.worldProgress[w.id]?.completedLessons.count ?? 0
            if done < w.lessons.count && !isWorldLocked(w) { return w }
        }
        // 4. Everything done, show last world
        return Curriculum.worlds.last ?? Curriculum.worlds.first
    }

    /// Prerequisite gating, `isWorldUnlocked` honors the grandfather clause
    /// for worlds the learner already started.
    private func isWorldLocked(_ world: World) -> Bool {
        !Curriculum.isWorldUnlocked(world, completedLessonIDs: userVM.user?.completedLessons ?? [])
    }

    private var nextLesson: Lesson? {
        guard let world = continueWorld else { return nil }
        let completed = userVM.user?.worldProgress[world.id]?.completedLessons ?? []
        return world.lessons.first { !completed.contains($0.id) }
    }

    private var hasStarted: Bool {
        guard let u = userVM.user else { return false }
        return u.currentLessonID != nil || !u.worldProgress.isEmpty
    }

    private func worldProgressFraction(for world: World) -> CGFloat {
        guard let u = userVM.user, let wp = u.worldProgress[world.id] else { return 0 }
        return CGFloat(wp.completedLessons.count) / CGFloat(max(world.lessons.count, 1))
    }

    private func completedCount(for world: World) -> Int {
        userVM.user?.worldProgress[world.id]?.completedLessons.count ?? 0
    }

    private func isCompleted(for world: World) -> Bool {
        worldProgressFraction(for: world) >= 1.0
    }

    /// Accent colors of fully-completed worlds, in curriculum order, these
    /// tint the sapling's branch tips, so its canopy literally is the worlds
    /// the learner has finished.
    private var completedWorldColors: [Color] {
        Curriculum.worlds.filter { isCompleted(for: $0) }.map { $0.accentColor }
    }

    private var totalLessonCount: Int {
        Curriculum.worlds.reduce(0) { $0 + $1.lessons.count }
    }

    /// Spaced-review questions due today (capped at one session).
    private var reviewDueCount: Int {
        userVM.user.map { ReviewQueue.dueCount(for: $0) } ?? 0
    }

    private var portfolioReturn: Double {
        guard let u = userVM.user, AppConstants.startingPortfolioValue > 0 else { return 0 }
        return ((u.portfolio.totalValue - AppConstants.startingPortfolioValue) / AppConstants.startingPortfolioValue) * 100
    }

    private var portfolioValue: Double {
        userVM.user?.portfolio.totalValue ?? AppConstants.startingPortfolioValue
    }

    /// Rebuild the engine's life-state seed from the saved user + onboarding stash,
    /// so the "Today" loop meets them where they are every time.
    private func engineSeed() -> LearnerStateSeed {
        var s = LearnerStateSeed()
        s.name = userVM.user?.name ?? "you"
        switch userVM.user?.moneySituation {
        case .noIncomeYet:    s.income = .nothingSteady
        case .allowanceGifts: s.income = .allowance
        case .partTimeJob:    s.income = .partTime
        case .fullTimeJob:    s.income = .fullTime
        case .none:           break
        }
        switch userVM.user?.goals.first {
        case .buildSavings:   s.goal = .saveMore
        case .startInvesting: s.goal = .invest
        case .budgeting:      s.goal = .stopBroke
        case .killDebt:       s.goal = .payOff
        default:              s.goal = .understand
        }
        let d = UserDefaults.standard
        let m = d.double(forKey: "engine_monthly")
        s.monthly = m > 0 ? m : 100
        s.feeling = MoneyFeeling(rawValue: d.string(forKey: "engine_feeling") ?? "")
        s.stage = MeetYouStage(rawValue: d.string(forKey: "engine_stage") ?? "")
        return s
    }

    private var dailyFocusLine: String {
        if let message = userVM.user?.personalizedWelcomeMessage,
           !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return message
        }
        if let lesson = nextLesson {
            return "Start with \(lesson.title.lowercased()). Then ask Cily what it means for you."
        }
        return "You finished this world. Pick the next one or ask Cily where to go deeper."
    }

    private var cilyDailyPrompt: String {
        if let lesson = nextLesson, let world = continueWorld {
            return "I'm about to work on \(lesson.title) in \(world.name). Explain why this matters for my real life, give me one thing to watch for, and ask me one short question before I start."
        }
        if let world = continueWorld {
            return "I just finished or explored \(world.name). What should I do next in Ecily based on my goals, and what money decision should I practice today?"
        }
        return "Help me choose one useful money skill to practice today in Ecily."
    }

    private var supportAction: (tab: AppTab, label: String, icon: String, tint: Color) {
        guard let goal = userVM.user?.goals.first else {
            return (.coach, "Ask Cily", "bubble.left.and.bubble.right.fill", accent)
        }

        switch goal {
        case .buildSavings, .budgeting, .buyACar, .payForCollege:
            return (.save, "Plan savings", "leaf.fill", EcilyDesign.Colors.success)
        case .startInvesting, .ownAHome:
            return (.trade, "Practice trade", "chart.line.uptrend.xyaxis", EcilyDesign.Colors.wallStreetGreen)
        case .buildCredit, .killDebt:
            return (.coach, "Ask Cily", "bubble.left.and.bubble.right.fill", accent)
        }
    }

    private func openNextLesson(in world: World) {
        Haptics.medium()
        if let lesson = nextLesson {
            lessonWorld = world
            selectedLesson = lesson
        } else {
            withAnimation(EcilyMotion.transition) {
                selectedWorld = world
            }
        }
    }

    // MARK: - Card surface

    @ViewBuilder
    private func card(radius: CGFloat = 24) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        if isDark {
            // Lifted glass: a faint top-down fill gradient + a stroke that's
            // bright at the top edge and fades down reads as a lit surface, not
            // a flat translucent rect. A soft ambient shadow gives real lift off
            // the atmosphere.
            shape
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.10), Color.white.opacity(0.045)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .overlay(
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.20), Color.white.opacity(0.05)],
                            startPoint: .top, endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
                )
                .shadow(color: .black.opacity(0.38), radius: 18, y: 10)
        } else {
            shape
                .fill(Color.white.opacity(0.92))
                .overlay(
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.95), Color.black.opacity(0.03)],
                            startPoint: .top, endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
                )
                .shadow(color: accent.opacity(0.10), radius: 24, y: 8)
                .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
        }
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            homeScroll

            // Cinematic world portal, same in-hierarchy transition as WorldsView
            // so the same object obeys the same physics everywhere.
            if let world = selectedWorld {
                WorldDetailView(
                    world: world,
                    onDismiss: {
                        withAnimation(EcilyMotion.flow) {
                            selectedWorld = nil
                        }
                    }
                )
                .environmentObject(userVM)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
                .zIndex(10)
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.93, anchor: .center).combined(with: .opacity),
                    removal:   .scale(scale: 1.04, anchor: .center).combined(with: .opacity)
                ))
            }
        }
        .celebration($celebrationKind)
        .onChange(of: userVM.levelUpEvent) { _, newLevel in
            guard let newLevel else { return }
            withAnimation(EcilyMotion.cinematic) {
                celebrationKind = .levelUp(newLevel: newLevel)
            }
        }
        .onChange(of: celebrationKind) { _, kind in
            if kind == nil { userVM.levelUpEvent = nil }
        }
    }

    private var homeScroll: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {

                // Compact header: greeting + name + streak/XP pills + profile.
                // (The full-bleed photoreal seed render was removed, the soil
                // mound read as fake and ate the fold, so Home now opens
                // straight into content.)
                HomeGrowthHero(
                    timeGreeting: timeGreeting,
                    streakEyebrow: streakEyebrow,
                    firstName: firstName,
                    streak: streak,
                    xp: xp,
                    coins: coins,
                    accent: accent,
                    isDark: isDark,
                    onProfile: { showProfile = true }
                )
                .padding(.bottom, 28)

                // The never-ending engine — the one thing picked for you right now.
                todayCard
                    .padding(.horizontal, 20)
                    .padding(.bottom, 18)

                if let echo = homeEcho {
                    CilyEchoBanner(echo: echo)
                        .id(echo.line)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 32)
                }

                // ── The fold: one unmistakable next action ───────────
                // The Continue hero is THE thing to do. A slim review banner
                // sits above it when due (one tap, never competes for hero
                // weight); the milestone trajectory sits quietly below. The old
                // stats card was removed — it duplicated the header's streak/XP.
                if reviewDueCount > 0 {
                    dailyReviewBanner
                        .padding(.horizontal, 20)
                        .padding(.bottom, 14)
                }

                if let world = continueWorld {
                    featuredWorldCard(world: world)
                        .padding(.horizontal, 20)
                }

                // Caught up → one quiet line keeps the habit visible without
                // spending a full card on a non-event.
                if reviewDueCount == 0 {
                    reviewCaughtUpLine
                        .padding(.horizontal, 20)
                        .padding(.top, 14)
                }

                // Quiet trajectory line (no card) — what the next lesson earns.
                if nextMilestone != nil {
                    milestoneLine
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                }

                HomeLeagueSection {
                    showLeague = true
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                // ── Group: worlds ────────────────────────────────────
                worldsSection
                    .padding(.top, 36)

                // ── Group: portfolio + spending strips ───────────────
                portfolioCard
                    .padding(.horizontal, 20)
                    .padding(.top, 36)

                spendingWidget
                    .padding(.horizontal, 20)
                    .padding(.top, 12)

                // Financial disclaimer
                Text("For educational purposes only. Not financial advice.")
                    .font(EcilyDesign.Fonts.display(11, weight: .regular))
                    .foregroundColor(textTertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 24)

                Spacer(minLength: 120)
            }
        }
        // Header clears the status bar / Dynamic Island via the window inset;
        // the atmosphere fills behind everything, including under the status bar.
        .ignoresSafeArea(edges: .top)
        .background(dashBackdrop)
        .onAppear {
            // 0.7/0.85 literal → fill (0.80/0.88): within tolerance, and every
            // consumer of progressAppeared carries its own explicit .animation.
            withAnimation(EcilyMotion.fill.delay(0.1)) {
                progressAppeared = true
            }
            // The welcome-back beat, once per app session, not per tab visit:
            // the featured card settles into place (1.02 → 1.0).
            // Reduce-motion: skip entirely (card lands statically at 1.0 before
            // first paint).
            if !HomeSessionMemory.hasPlayedColdOpen {
                HomeSessionMemory.hasPlayedColdOpen = true
                if reduceMotion {
                    featuredSettle = 1.0
                } else {
                    withAnimation(EcilyMotion.flow.delay(0.20)) {
                        featuredSettle = 1.0
                    }
                }
            }
            Task { await userVM.updateStreak() }
        }
        .fullScreenCover(item: $selectedLesson) { lesson in
            if let world = lessonWorld {
                // One grammar, every lesson: the interactive engine. The
                // cinematic scenario player is retired from this path so
                // lesson feel never depends on which lesson you tapped.
                LessonCinematicContainer(
                    world: world,
                    lesson: lesson
                )
                .environmentObject(userVM)
            }
        }
        .sheet(isPresented: $showBudgetTracker) {
            BudgetTrackerView()
                .environmentObject(spendingStore)
                .environmentObject(userVM)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
                .presentationBackground(isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase)
        }
        .sheet(isPresented: $showQuickAdd) {
            QuickAddSheet()
                .environmentObject(spendingStore)
                .environmentObject(userVM)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
                .presentationBackground(isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase)
        }
        .fullScreenCover(isPresented: $showReview) {
            ReviewView()
                .environmentObject(userVM)
        }
        .fullScreenCover(isPresented: $showTree) {
            LearningTreeMapView(onDismiss: { showTree = false })
                .environmentObject(userVM)
        }
        .fullScreenCover(isPresented: $showToday) {
            TodayView(seed: engineSeed())
        }
        .sheet(isPresented: $showProfile) {
            ProfileView()
                .environmentObject(userVM)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
                .presentationBackground(isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase)
        }
        .sheet(isPresented: $showLeague) {
            LeagueView()
                .environmentObject(userVM)
                .environmentObject(socialService)
                .environmentObject(stockService)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
                .presentationBackground(isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase)
        }
    }

    // MARK: - Featured world card

    private func featuredWorldCard(world: World) -> some View {
        let fraction   = worldProgressFraction(for: world)
        let lesson     = nextLesson
        let completed  = completedCount(for: world)
        let total      = world.lessons.count
        let ctaLabel   = hasStarted ? "CONTINUE" : "START HERE"
        let levelsUp   = lesson != nil && xpToNext <= AppConstants.xpPerLesson

        return Button {
            openNextLesson(in: world)
        } label: {
            VStack(alignment: .leading, spacing: 0) {

                // Eyebrow — flips to level-up urgency, in the iridescent accent.
                if levelsUp {
                    HStack(spacing: 5) {
                        Image(systemName: "bolt.fill").font(.system(size: 9, weight: .black))
                        Text("THIS LESSON LEVELS YOU UP")
                            .font(.system(size: 10, weight: .black)).tracking(1.4)
                    }
                    .foregroundStyle(tintText)
                } else {
                    Text(ctaLabel)
                        .font(.system(size: 11, weight: .bold)).tracking(2)
                        .foregroundStyle(tintText)
                }

                // Lesson title — high contrast, the focal line.
                Text(lesson?.title ?? world.name)
                    .font(.system(size: 25, weight: .bold))
                    .foregroundColor(textPrimary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)

                // World + progress count.
                HStack(spacing: 5) {
                    Image(systemName: world.icon)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(textSecondary)
                    Text(world.name)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(textSecondary)
                    if total > 0 {
                        Text("·").foregroundColor(textTertiary)
                        Text("\(completed)/\(total) lessons")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(textTertiary)
                    }
                }
                .padding(.top, 6)

                // Progress bar, iridescent fill.
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.07))
                            .frame(height: 6)
                        Capsule()
                            .fill(tintFill)
                            .frame(
                                width: (progressAppeared || reduceMotion)
                                    ? max(geo.size.width * fraction, fraction > 0 ? 8 : 0) : 0,
                                height: 6
                            )
                            .animation(reduceMotion ? nil : EcilyMotion.fill, value: progressAppeared)
                    }
                }
                .frame(height: 6)
                .padding(.top, 18)

                // Play CTA, iridescent fill.
                HStack {
                    Spacer()
                    HStack(spacing: 7) {
                        if lesson != nil {
                            Image(systemName: "play.fill").font(.system(size: 12, weight: .bold))
                        }
                        Text(lesson != nil ? "Play" : "Explore")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(isDark ? Color(hex: "#0A0A0B") : .white)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 11)
                    .background(
                        Capsule().fill(tintFill)
                            .shadow(color: tintSolid.opacity(isDark ? 0.5 : 0.45), radius: 12, y: 4)
                    )
                }
                .padding(.top, 18)
            }
            .padding(22)
            .frame(maxWidth: .infinity)
            .background(featuredCardBG)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel(
            lesson.map { "\(hasStarted ? "Continue" : "Start"): \($0.title), \(world.name)" }
                ?? "Explore \(world.name)"
        )
        .accessibilityValue(
            levelsUp
                ? "\(completed) of \(total) lessons complete. Completing this lesson levels you up."
                : "\(completed) of \(total) lessons complete"
        )
        .opacity(progressAppeared ? 1 : 0)
        .offset(y: (progressAppeared || reduceMotion) ? 0 : 10)
        .animation(EcilyMotion.flow.delay(0.05), value: progressAppeared)
        .scaleEffect(featuredSettle)
    }

    /// Clean frosted-glass surface with a faint iridescent sheen for the hero card.
    private var featuredCardBG: some View {
        let shape = RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
        return ZStack {
            shape.fill(isDark
                ? EcilyDesign.glass(.ultraThinMaterial, solid: Color.white.opacity(0.06),
                                    reduceTransparency: reduceTransparency)
                : AnyShapeStyle(Color.white))
            shape.fill(LinearGradient(colors: tintSheen, startPoint: .topLeading, endPoint: .bottomTrailing))
                .blendMode(isDark ? .screen : .normal)
                .opacity(isDark ? 0.30 : 0.12)
            shape.strokeBorder(isDark ? EcilyDesign.Colors.gold.opacity(0.28) : Color.black.opacity(0.06), lineWidth: 1)
        }
        .compositingGroup()
        .shadow(color: .black.opacity(isDark ? 0.35 : 0.07), radius: 18, y: 8)
    }

    // MARK: - Today (the engine entry)

    private var todayCard: some View {
        Button {
            Haptics.medium(); showToday = true
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text("TODAY")
                    .font(.system(size: 11, weight: .bold)).tracking(2)
                    .foregroundStyle(tintText)
                Text("Your next money move")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(textPrimary)
                Text("One thing, picked for where you are right now.")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack {
                    Spacer()
                    HStack(spacing: 6) {
                        Text("Start")
                        Image(systemName: "arrow.right").font(.system(size: 12, weight: .bold))
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(isDark ? Color(hex: "#0A0A0B") : .white)
                    .padding(.horizontal, 18).padding(.vertical, 9)
                    .background(Capsule().fill(tintFill))
                }
                .padding(.top, 2)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(featuredCardBG)
        }
        .buttonStyle(PressableButtonStyle())
        .opacity(progressAppeared ? 1 : 0)
        .offset(y: (progressAppeared || reduceMotion) ? 0 : 10)
        .animation(EcilyMotion.flow, value: progressAppeared)
    }

    // MARK: - Daily path

    // MARK: - Stats

    private var nextMilestone: Milestone? {
        userVM.user.flatMap { MilestoneEngine.next(for: $0) }
    }

    // The next milestone as one quiet floating line (no card). It tells the
    // user what the next lesson earns without competing with the Continue hero.
    // Streak / XP / coins now live in the header, so this is the only stat on
    // the fold — the old three-up stats card (which duplicated them) is gone.
    @ViewBuilder private var milestoneLine: some View {
        if let milestone = nextMilestone {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: milestone.icon)
                        .font(EcilyDesign.Fonts.sans(10, weight: .bold))
                        .foregroundStyle(accent)
                    Text(milestone.title)
                        .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                        .foregroundStyle(textSecondary)
                        .lineLimit(1)
                    Spacer(minLength: 8)
                    Text(milestone.detail)
                        .font(EcilyDesign.Fonts.display(11, weight: .semibold).monospacedDigit())
                        .foregroundStyle(textSecondary)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.07))
                            .frame(height: 3)
                        Capsule()
                            .fill(accent)
                            .frame(
                                width: (progressAppeared || reduceMotion)
                                    ? max(geo.size.width * milestone.progress, milestone.progress > 0 ? 5 : 0)
                                    : 0,
                                height: 3
                            )
                            .animation(reduceMotion ? nil : EcilyMotion.fill.delay(0.15), value: progressAppeared)
                    }
                }
                .frame(height: 3)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Next milestone: \(milestone.title)")
            .accessibilityValue(milestone.detail)
        }
    }

    // MARK: - Worlds scroll

    private var worldsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("ALL WORLDS")
                .font(EcilyDesign.Fonts.display(13, weight: .black))
                .foregroundStyle(textSecondary)
                .tracking(1.5)
                .padding(.horizontal, 28)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(Curriculum.worlds.enumerated()), id: \.element.id) { index, world in
                        let isActive = world.id == continueWorld?.id
                        let done = isCompleted(for: world)
                        let started = worldProgressFraction(for: world) > 0
                        let locked = isWorldLocked(world)

                        worldCard(world: world, isActive: isActive, isCompleted: done, isStarted: started, isLocked: locked)
                            .opacity(progressAppeared ? 1 : 0)
                            .offset(y: (progressAppeared || reduceMotion) ? 0 : 10)
                            .animation(
                                EcilyMotion.stagger
                                    .delay(Double(index) * EcilyMotion.staggerStep + 0.12),
                                value: progressAppeared
                            )
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, 28, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
        }
        .sheet(item: $lockedWorldInfo) { world in
            WorldLockSheet(world: world)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
    }

    private func worldCard(world: World, isActive: Bool, isCompleted: Bool, isStarted: Bool, isLocked: Bool) -> some View {
        WorldCardView(
            world: world,
            isActive: isActive,
            isCompleted: isCompleted,
            isStarted: isStarted,
            isLocked: isLocked,
            fraction: worldProgressFraction(for: world),
            progressAppeared: progressAppeared,
            isDark: isDark,
            onTap: {
                if isLocked {
                    // Locked worlds explain themselves instead of opening.
                    Haptics.warning()
                    lockedWorldInfo = world
                } else {
                    Haptics.medium() // full-screen world portal opens
                    withAnimation(EcilyMotion.transition) {
                        selectedWorld = world
                    }
                }
            }
        )
    }

    // MARK: - Daily review card

    // The ONE card on this screen that keeps the full anatomy (eyebrow +
    // title + subline + icon), and only when reviews are actually due.
    // Slim, single-line banner. Reviews stay one tap away and visible when due,
    // but they no longer wear a full card competing with the Continue hero —
    // the hero is the one thing the user should see to do. Quiet urgency comes
    // from a soft accent border, not a breathing ring or a red badge.
    private var dailyReviewBanner: some View {
        let due = reviewDueCount
        return Button {
            Haptics.medium()
            showReview = true
        } label: {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(accent.opacity(isDark ? 0.14 : 0.10))
                        .frame(width: 30, height: 30)
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                        .foregroundStyle(accent)
                }
                Text(due == 1 ? "1 review ready" : "\(due) reviews ready")
                    .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                    .foregroundStyle(textPrimary)
                Spacer(minLength: 8)
                Text("Review")
                    .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                    .foregroundStyle(accent)
                Image(systemName: "chevron.right")
                    .font(EcilyDesign.Fonts.display(10, weight: .bold))
                    .foregroundStyle(accent.opacity(0.6))
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 48)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.035))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(accent.opacity(isDark ? 0.22 : 0.18), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Daily review")
        .accessibilityValue(due == 1 ? "1 question due" : "\(due) questions due")
        .accessibilityHint("Opens spaced review of past lessons")
        .opacity(progressAppeared ? 1 : 0)
        .offset(y: progressAppeared || reduceMotion ? 0 : 10)
        .animation(EcilyMotion.flow.delay(0.10), value: progressAppeared)
    }

    // Caught-up state, a single quiet line, not a card. Still tappable so
    // the review surface is always one tap away.
    private var reviewCaughtUpLine: some View {
        Button {
            Haptics.medium()
            showReview = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "checkmark")
                    .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                    .foregroundStyle(textSecondary)
                Text("Reviews all caught up, your brain's doing the filing.")
                    .font(EcilyDesign.Fonts.display(13, weight: .medium))
                    .foregroundStyle(textSecondary)
                    .lineLimit(1)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                    .foregroundStyle(textTertiary)
            }
            .padding(.horizontal, 8)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Daily review")
        .accessibilityValue("All caught up")
        .accessibilityHint("Opens spaced review of past lessons")
        .opacity(progressAppeared ? 1 : 0)
        .offset(y: progressAppeared || reduceMotion ? 0 : 10)
        .animation(EcilyMotion.flow.delay(0.10), value: progressAppeared)
    }

    // MARK: - Utility strip surface

    // Lighter elevation tier than card(), the portfolio and spending strips
    // are utilities, not destinations, and their surface says so.
    private var stripSurface: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(isDark ? Color.white.opacity(0.04) : Color.white.opacity(0.70))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05), lineWidth: 1)
            )
    }

    // MARK: - Portfolio strip

    // Slim single-row strip: mono value + delta chip. No eyebrow, no circle
    // icon, the dollar value is the identity.
    private var portfolioCard: some View {
        Button {
            // Same grammar as a tab-bar press (MainTabView): haptic + animated
            // switch, so the trade tab arrives identically from either entry.
            Haptics.tap()
            withAnimation(EcilyMotion.adapted(EcilyMotion.transition, reduceMotion: reduceMotion)) {
                selectedTab = .trade
            }
        } label: {
            HStack(spacing: 10) {
                Text("Portfolio")
                    .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                    .foregroundStyle(textSecondary)

                Spacer(minLength: 8)

                Text("$\(portfolioValue, specifier: "%.2f")")
                    .font(EcilyDesign.Fonts.display(24, weight: .bold).monospacedDigit())
                    .foregroundStyle(textPrimary)
                    .contentTransition(.numericText())
                    .animation(EcilyMotion.toggle, value: portfolioValue)

                let isUp = portfolioReturn >= 0
                let returnColor = isUp ? EcilyDesign.Colors.success : EcilyDesign.Colors.error
                HStack(spacing: 3) {
                    Image(systemName: isUp ? "arrow.up.right" : "arrow.down.right")
                        .font(EcilyDesign.Fonts.display(9, weight: .semibold))
                    Text(String(format: "%@%.2f%%", isUp ? "+" : "", portfolioReturn))
                        .font(EcilyDesign.Fonts.display(11, weight: .semibold).monospacedDigit())
                }
                .foregroundStyle(returnColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Capsule().fill(returnColor.opacity(0.10)))

                Image(systemName: "chevron.right")
                    .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                    .foregroundStyle(textTertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(stripSurface)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Practice portfolio")
        .accessibilityValue(String(
            format: "$%.2f, %@ %.2f percent",
            portfolioValue,
            portfolioReturn >= 0 ? "up" : "down",
            abs(portfolioReturn)
        ))
        .accessibilityHint("Opens the trading tab")
    }

    // MARK: - Spending strip

    // Progress-bar-led row: the bar is the message, the numbers support it.
    // Two independent gesture zones, no nested Button conflict.
    // Left zone: bar + figures → opens BudgetTrackerView.
    // Right zone: inline plus → opens QuickAddSheet.
    private var spendingWidget: some View {
        HStack(alignment: .center, spacing: 12) {
            Button {
                Haptics.medium() // sheet present
                showBudgetTracker = true
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                                .frame(height: 6)
                            Capsule()
                                .fill(spendingStore.budgetFraction < 0.80 ? accent : EcilyDesign.Colors.warning)
                                .frame(width: geo.size.width * min(spendingStore.budgetFraction, 1.0), height: 6)
                        }
                    }
                    .frame(height: 6)

                    HStack(spacing: 4) {
                        Text(EcilyFormat.currency(spendingStore.thisMonthTotal))
                            .font(EcilyDesign.Fonts.display(13, weight: .bold).monospacedDigit())
                            .foregroundStyle(textPrimary)
                        Text("spent of \(EcilyFormat.currency(spendingStore.monthlyBudget)) this month")
                            .font(EcilyDesign.Fonts.display(13, weight: .medium))
                            .foregroundStyle(textSecondary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("Spending this month")
            .accessibilityValue("\(EcilyFormat.currency(spendingStore.thisMonthTotal)) of \(EcilyFormat.currency(spendingStore.monthlyBudget)) budget")
            .accessibilityHint("Opens the budget tracker")

            Button {
                Haptics.medium() // sheet present
                showQuickAdd = true
            } label: {
                ZStack {
                    Circle()
                        .fill(accent.opacity(isDark ? 0.14 : 0.10))
                        .frame(width: 34, height: 34)
                    Image(systemName: "plus")
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundStyle(accent)
                }
                .frame(width: 44, height: 44) // HIG tap target around the 34pt mark
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("Add expense")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(stripSurface)
    }
}

// MARK: - StreakFlameView (extracted to help type-checker)

/// The statsRow flame, alive. Two incommensurate sine waves give an organic
/// candle flicker (scale 0.96–1.04, opacity 0.85–1.0), never a metronome.
/// When the streak is already banked today, one small celebratory pulse +
/// Haptics.tap() on appear. Reduce-motion: fully static.
private struct StreakFlameView: View {
    let streak: Int
    let aliveToday: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var celebrationScale: CGFloat = 1.0
    @State private var hasCelebrated = false

    var body: some View {
        Group {
            if reduceMotion {
                flame(scale: 1.0, opacity: 1.0)
            } else {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                    let t = context.date.timeIntervalSinceReferenceDate
                    // Two frequencies that never sync, the wobble stays organic.
                    let wobble = sin(t * 2.1) * 0.6 + sin(t * 3.7 + 1.3) * 0.4
                    flame(
                        scale: 1.0 + wobble * 0.04,       // 0.96 … 1.04
                        opacity: 0.925 + wobble * 0.075   // 0.85 … 1.00
                    )
                }
            }
        }
        .scaleEffect(celebrationScale)
        .onAppear {
            // Today is already banked → one small "still alive" pulse.
            guard aliveToday, streak >= 1, !hasCelebrated else { return }
            hasCelebrated = true
            Haptics.tap()
            guard !reduceMotion else { return }
            withAnimation(EcilyMotion.snap) { celebrationScale = 1.16 }
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 420_000_000)
                withAnimation(EcilyMotion.flow) { celebrationScale = 1.0 }
            }
        }
    }

    private func flame(scale: CGFloat, opacity: Double) -> some View {
        Image(systemName: "flame.fill")
            .font(EcilyDesign.Fonts.display(streak >= 30 ? 18 : streak >= 7 ? 16 : 15, weight: .bold))
            .foregroundStyle(EcilyDesign.Colors.streakFire)
            .shadow(
                color: EcilyDesign.Colors.streakFire.opacity(streak >= 30 ? 0.45 : 0.30),
                radius: streak >= 30 ? 10 : 6
            )
            .scaleEffect(scale)
            .opacity(opacity)
    }
}

// MARK: - WorldCardView (extracted to help type-checker)

private struct WorldCardView: View {
    let world: World
    let isActive: Bool
    let isCompleted: Bool
    let isStarted: Bool
    var isLocked: Bool = false
    let fraction: Double
    let progressAppeared: Bool
    let isDark: Bool
    let onTap: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    // Card frame tracks Dynamic Type so scaled text never clips against a
    // fixed box. Identical to 148×162 at the default size.
    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 148
    @ScaledMetric(relativeTo: .body) private var cardHeight: CGFloat = 162

    private var lockReason: String? { Curriculum.lockReason(for: world.id) }

    // Scheme-aware accent: iridescent in light, gold in dark.
    private var tintSolid: Color { isDark ? EcilyDesign.Colors.gold : Color(hex: "#8FA0F0") }
    private var tintGrad: LinearGradient {
        let c: [Color] = isDark
            ? [Color(hex: "#A88850"), Color(hex: "#C9A96E"), Color(hex: "#E0C28A")]
            : [Color(hex: "#8FA0F0"), Color(hex: "#EBA6CB"), Color(hex: "#F6C89A")]
        return LinearGradient(colors: c, startPoint: .leading, endPoint: .trailing)
    }

    // Pre-computed colors
    private var iconBgOpacity: Double { isActive ? (isDark ? 0.26 : 0.18) : (isDark ? 0.14 : 0.10) }
    private var iconOpacity: Double {
        if isLocked { return 0.5 }   // locked reads as "want it", not dead
        return isActive || isCompleted ? 1.0 : (isStarted ? 0.85 : 0.55)
    }
    private var nameColor: Color {
        if isLocked { return isDark ? Color.white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50) }
        let engaged = isActive || isStarted || isCompleted
        if engaged { return isDark ? .white : EcilyDesign.Colors.surface1 }
        return isDark ? Color.white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.55)
    }
    private var subColor: Color {
        if isLocked { return isDark ? Color.white.opacity(0.30) : Color(hex: "#1A1A1A").opacity(0.34) }
        if isCompleted { return tintSolid.opacity(0.85) }
        return isDark ? Color.white.opacity(0.34) : Color(hex: "#1A1A1A").opacity(0.40)
    }
    private var cardFill: Color {
        if isActive { return isDark ? Color.white.opacity(0.07) : Color.white }
        if isLocked { return isDark ? Color.white.opacity(0.035) : Color.white.opacity(0.60) }
        return isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.92)
    }
    private var borderColor: Color {
        if isActive { return tintSolid.opacity(isDark ? 0.45 : 0.32) }
        return isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05)
    }
    private var shadowColor: Color {
        isActive ? tintSolid.opacity(isDark ? 0.20 : 0.14) : .black.opacity(isDark ? 0.22 : 0.05)
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {

                // ── Icon + badge row ──────────────────────────────────
                HStack(alignment: .top, spacing: 0) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(world.accentColor.opacity(iconBgOpacity))
                            .frame(width: 44, height: 44)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(world.accentColor.opacity(isActive ? 0.40 : 0.0), lineWidth: 1.5)
                            )
                        Image(systemName: isCompleted ? "checkmark" : world.icon)
                            .font(EcilyDesign.Fonts.sans(isCompleted ? 16 : 18, weight: .bold))
                            .foregroundStyle(world.accentColor.opacity(iconOpacity))
                    }
                    .saturation(isLocked ? 0.2 : 1)
                    Spacer()
                    if isLocked {
                        Image(systemName: "lock.fill")
                            .font(EcilyDesign.Fonts.sans(11, weight: .bold))
                            .foregroundStyle(isDark ? Color.white.opacity(0.38) : Color(hex: "#1A1A1A").opacity(0.38))
                            .padding(7)
                            .background(
                                Circle().fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05))
                            )
                    } else if isActive {
                        HStack(spacing: 3) {
                            Circle()
                                .fill(tintSolid)
                                .frame(width: 5, height: 5)
                            Text("NOW")
                                .font(EcilyDesign.Fonts.display(8, weight: .black))
                                .foregroundStyle(tintSolid)
                                .tracking(1.2)
                        }
                        .padding(.horizontal, 7)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(tintSolid.opacity(isDark ? 0.16 : 0.11))
                                .overlay(Capsule().strokeBorder(tintSolid.opacity(0.28), lineWidth: 1))
                        )
                    }
                }

                Spacer().frame(height: 12)

                // ── Name + count ──────────────────────────────────────
                Text(world.name)
                    .font(EcilyDesign.Typography.label(.bold))
                    .foregroundStyle(nameColor)
                    .lineLimit(1)

                Text(isLocked ? "Locked" : (isCompleted ? "Complete" : "\(world.lessons.count) lessons"))
                    .font(EcilyDesign.Fonts.display(10, weight: .medium))
                    .foregroundStyle(subColor)
                    .padding(.top, 2)

                Spacer()

                // ── Progress bar (only when started or completed) ─────
                if isStarted || isCompleted {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.08))
                                .frame(height: 4)
                            Capsule()
                                .fill(tintGrad)
                                .frame(
                                    width: (progressAppeared || reduceMotion)
                                        ? (isCompleted ? geo.size.width : max(geo.size.width * fraction, 5)) : 0,
                                    height: 4
                                )
                                .animation(reduceMotion ? nil : EcilyMotion.fill.delay(0.15), value: progressAppeared)
                        }
                    }
                    .frame(height: 4)
                    .padding(.top, 10)
                } else {
                    Spacer().frame(height: 14)
                }
            }
            .padding(16)
            .frame(width: cardWidth, height: cardHeight)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(cardFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(tintGrad)
                            .blendMode(isDark ? .screen : .normal)
                            .opacity(isActive ? (isDark ? 0.16 : 0.10) : (isDark ? 0.05 : 0.05))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .strokeBorder(borderColor, lineWidth: isActive ? 1.4 : 1)
                    )
                    .shadow(color: shadowColor, radius: isActive ? 18 : 8, y: isActive ? 5 : 2)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel(
            isLocked
                ? "Locked. \(lockReason ?? "Finish the previous world to unlock \(world.name).")"
                : world.name
        )
        .accessibilityValue(
            isLocked
                ? ""
                : isCompleted
                    ? "Complete"
                    : isStarted
                        ? "\(Int((fraction * Double(world.lessons.count)).rounded())) of \(world.lessons.count) lessons complete"
                        : "Not started, \(world.lessons.count) lessons"
        )
        .accessibilityHint(isLocked ? "Shows why \(world.name) is locked" : "Opens this world")
    }
}

