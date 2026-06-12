// HomeView.swift
// ecily

import SwiftUI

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
    @State private var progressAppeared = false
    @State private var selectedWorld: World? = nil
    @State private var lockedWorldInfo: World? = nil
    @State private var flamePulse = false
    @State private var celebrationKind: CelebrationKind? = nil
    @State private var headerExpression: CilyExpression = .happy
    @State private var headerPulsed = false
    @State private var showBudgetTracker = false
    @State private var showQuickAdd = false
    @State private var selectedLesson: Lesson? = nil
    @State private var lessonWorld: World? = nil
    @State private var showBudgetCity = false
    @State private var showProfile = false
    @State private var showReview = false
    @State private var showLeague = false

    private var accent: Color  { userVM.accentColor }
    private var isDark: Bool   { colorScheme == .dark }

    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? Color.white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45) }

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

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 0..<5:   return "Up late?"
        case 5..<12:  return "Good morning"
        case 12..<17: return "Good afternoon"
        default:      return "Good evening"
        }
    }

    private var motivationLine: String {
        // Genuine first-timer: nothing started, nothing learned. Don't fake a streak.
        if !hasStarted && lessons == 0 {
            return "Fresh start. Let's get you some money sense."
        }
        if lessons == 0   { return "Your first lesson is right there. No pressure." }
        if streak == 1    { return "Day one in the bag. Don't ghost me tomorrow." }
        if xpToNext < 100 { return "\(xpToNext) XP off Level \(level + 1). So close." }
        if streak == 0    { return "Streak's at zero — let's fix that today." }
        return "\(streak) days straight. Kinda showing off, honestly."
    }

    private var homeEcho: CilyEcho? {
        CilyEchoEngine.echo(for: .homeReturn, memory: memory)
    }

    private var naturalExpression: CilyExpression {
        if streak >= 14 { return .hype }
        if streak >= 3  { return .happy }
        if streak == 0  { return .thinking }
        return .happy
    }

    private var cilyOutfit: CilyOutfit {
        continueWorld.map { CilyOutfit.forWorld($0.id) } ?? .none
    }

    private var continueWorld: World? {
        guard let user = userVM.user else { return Curriculum.worlds.first }
        // 1. Active mid-lesson world (grandfathered — always unlocked)
        if let id = user.currentWorldID, let w = Curriculum.worlds.first(where: { $0.id == id }) { return w }
        // 2. First *uncompleted, unlocked* world in recommended order — never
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
        // 4. Everything done — show last world
        return Curriculum.worlds.last ?? Curriculum.worlds.first
    }

    /// Prerequisite gating — `isWorldUnlocked` honors the grandfather clause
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
        if world.id == "budget_city" {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            showBudgetCity = true
            return
        }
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
        if isDark {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Color.white.opacity(0.07))
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .stroke(Color.white.opacity(0.09), lineWidth: 1)
                )
        } else {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Color.white.opacity(0.88))
                .shadow(color: accent.opacity(0.08), radius: 24, y: 6)
                .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
        }
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            homeScroll

            // Cinematic world portal — same in-hierarchy transition as WorldsView
            // so the same object obeys the same physics everywhere.
            if let world = selectedWorld {
                WorldDetailView(
                    world: world,
                    onDismiss: {
                        withAnimation(.spring(response: 0.42, dampingFraction: 0.88)) {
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

                headerSection
                    .padding(.horizontal, 28)
                    .padding(.top, 32)
                    .padding(.bottom, 40)

                if let echo = homeEcho {
                    CilyEchoBanner(echo: echo)
                        .id(echo.line)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 32)
                }

                // Reviews due → the review card jumps ABOVE the worlds path
                // with streak-protecting framing. Impossible to miss.
                if reviewDueCount > 0 {
                    dailyReviewCard
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)
                }

                if let world = continueWorld {
                    featuredWorldCard(world: world)
                        .padding(.horizontal, 20)
                }

                // Caught up → the quiet card keeps its old slot, teaching the habit.
                if reviewDueCount == 0 {
                    dailyReviewCard
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                }

                statsRow
                    .padding(.horizontal, 20)
                    .padding(.top, 36)

                if let milestone = userVM.user.flatMap({ MilestoneEngine.next(for: $0) }) {
                    MilestoneStripView(milestone: milestone)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                }

                HomeLeagueSection {
                    showLeague = true
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)

                worldsSection
                    .padding(.top, 36)

                portfolioCard
                    .padding(.horizontal, 20)
                    .padding(.top, 28)

                spendingWidget
                    .padding(.horizontal, 20)
                    .padding(.top, 24)

                // Financial disclaimer
                Text("For educational purposes only. Not financial advice.")
                    .font(EcilyDesign.Fonts.display(11, weight: .regular))
                    .foregroundColor(textSecondary.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 28)
                    .padding(.top, 24)

                Spacer(minLength: 120)
            }
        }
        .background(
            ZStack {
                isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase
                LinearGradient(
                    colors: [
                        accent.opacity(isDark ? 0.30 : 0.22),
                        accent.opacity(isDark ? 0.12 : 0.09),
                        accent.opacity(isDark ? 0.03 : 0.02),
                        .clear
                    ],
                    startPoint: .topLeading,
                    endPoint: UnitPoint(x: 0.9, y: 0.75)
                )
            }
            .ignoresSafeArea()
        )
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.85).delay(0.1)) {
                progressAppeared = true
            }
            // Cily waves hello on first appear
            if !headerPulsed {
                headerPulsed = true
                withAnimation(.spring(response: 0.25, dampingFraction: 0.68).delay(0.3)) {
                    headerExpression = .celebrating
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.72)) {
                        headerExpression = naturalExpression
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
        .fullScreenCover(isPresented: $showBudgetCity) {
            BudgetCityTrailView()
                .environmentObject(userVM)
                .environmentObject(groq)
        }
        .fullScreenCover(isPresented: $showReview) {
            ReviewView()
                .environmentObject(userVM)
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

    // MARK: - Header

    private var headerSection: some View {
        HStack(alignment: .top, spacing: 18) {
            Button {
                withAnimation(.spring(response: 0.22, dampingFraction: 0.70)) {
                    headerExpression = .hype
                }
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                        headerExpression = naturalExpression
                    }
                }
            } label: {
                CilyMascotView(size: 82, expression: headerExpression, outfit: cilyOutfit)
                    .frame(width: 82, height: 82)
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("Cily, your money coach")
            .accessibilityHint("Gives Cily a hype boost")

            VStack(alignment: .leading, spacing: 4) {
                Text(greeting)
                    .font(EcilyDesign.Fonts.display(13, weight: .light))
                    .foregroundStyle(textSecondary)
                    .tracking(0.3)

                Text(firstName)
                    .font(EcilyDesign.Fonts.display(38, weight: .bold))
                    .foregroundStyle(textPrimary)
                    .tracking(-0.5)

                Text(userVM.user?.learningArc ?? motivationLine)
                    .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                    .foregroundStyle(accent)
                    .tracking(0.05)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)

            Spacer(minLength: 0)

            // Profile button — top-right corner
            Button { showProfile = true } label: {
                ZStack {
                    Circle()
                        .fill(isDark ? Color.white.opacity(0.08) : Color(hex: "#1A1A1A").opacity(0.06))
                        .frame(width: 40, height: 40)
                    Image(systemName: "person.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(textSecondary)
                }
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("Profile")
            .padding(.top, 4)
        }
    }

    // MARK: - Featured world card

    private func featuredWorldCard(world: World) -> some View {
        let fraction   = worldProgressFraction(for: world)
        let lesson     = nextLesson
        let completed  = completedCount(for: world)
        let total      = world.lessons.count
        let ctaLabel   = hasStarted ? "CONTINUE" : "START HERE"
        // One more lesson levels you up — give the card a distinct treatment.
        let levelsUp   = lesson != nil && xpToNext <= AppConstants.xpPerLesson

        return Button {
            openNextLesson(in: world)
        } label: {
            ZStack(alignment: .bottomLeading) {

                // ── Background gradient ──────────────────────────────
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                world.accentColor.opacity(isDark ? 0.52 : 0.38),
                                world.accentColor.opacity(isDark ? 0.20 : 0.12),
                                (isDark ? Color(hex: "#0C0C14") : Color.white).opacity(0.0)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                // ── Ghost icon — atmospheric backdrop ────────────────
                Image(systemName: world.icon)
                    .font(.system(size: 96, weight: .black))
                    .foregroundStyle(world.accentColor.opacity(isDark ? 0.08 : 0.06))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(.top, 8)
                    .padding(.trailing, 14)
                    .allowsHitTesting(false)

                // ── Content ──────────────────────────────────────────
                VStack(alignment: .leading, spacing: 0) {

                    // CTA chip — flips to level-up urgency when one lesson
                    // is all that stands between the user and the next level.
                    if levelsUp {
                        HStack(spacing: 5) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 9, weight: .black))
                                .foregroundStyle(EcilyDesign.Colors.gold)
                            Text("THIS LESSON LEVELS YOU UP")
                                .font(.system(size: 10, weight: .black, design: .rounded))
                                .foregroundColor(EcilyDesign.Colors.gold)
                                .tracking(1.6)
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(EcilyDesign.Colors.gold.opacity(isDark ? 0.14 : 0.10))
                                .overlay(Capsule().strokeBorder(EcilyDesign.Colors.gold.opacity(0.30), lineWidth: 1))
                        )
                    } else {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(world.accentColor)
                                .frame(width: 6, height: 6)
                            Text(ctaLabel)
                                .font(.system(size: 10, weight: .black, design: .rounded))
                                .foregroundColor(world.accentColor)
                                .tracking(2.0)
                        }
                    }

                    // Lesson title
                    Text(lesson?.title ?? world.name)
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(isDark ? Color.white : Color(hex: "#111111"))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)

                    // World name subtitle
                    HStack(spacing: 5) {
                        Image(systemName: world.icon)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(world.accentColor.opacity(0.75))
                        Text(world.name)
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(isDark ? Color.white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45))
                        if total > 0 {
                            Text("·")
                                .foregroundStyle(isDark ? Color.white.opacity(0.25) : Color.black.opacity(0.22))
                            Text("\(completed)/\(total) lessons")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(isDark ? Color.white.opacity(0.38) : Color(hex: "#1A1A1A").opacity(0.38))
                        }
                    }
                    .padding(.top, 6)

                    // Progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.07))
                                .frame(height: 6)
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [world.accentColor, world.secondaryColor],
                                        startPoint: .leading, endPoint: .trailing
                                    )
                                )
                                .frame(
                                    width: progressAppeared
                                        ? max(geo.size.width * fraction, fraction > 0 ? 8 : 0) : 0,
                                    height: 6
                                )
                                .animation(EcilyMotion.fill, value: progressAppeared)
                        }
                    }
                    .frame(height: 6)
                    .padding(.top, 16)

                    // Play button row
                    HStack {
                        Spacer()
                        HStack(spacing: 7) {
                            if lesson != nil {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 12, weight: .bold))
                            }
                            Text(lesson != nil ? "Play" : "Explore")
                                .font(.system(size: 13, weight: .black, design: .rounded))
                        }
                        .foregroundColor(isDark ? Color(hex: "#050508") : .white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(
                            Capsule()
                                .fill(world.accentColor)
                                .shadow(color: world.accentColor.opacity(0.40), radius: 8, y: 3)
                        )
                    }
                    .padding(.top, 16)
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 22)
            }
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
                    .fill(isDark ? Color(hex: "#111118") : Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
                            .strokeBorder(
                                levelsUp
                                    ? EcilyDesign.Colors.gold.opacity(isDark ? 0.45 : 0.35)
                                    : world.accentColor.opacity(isDark ? 0.22 : 0.16),
                                lineWidth: levelsUp ? 1.5 : 1
                            )
                    )
            )
            .shadow(
                color: levelsUp
                    ? EcilyDesign.Colors.gold.opacity(isDark ? 0.22 : 0.14)
                    : world.accentColor.opacity(isDark ? 0.18 : 0.12),
                radius: 24, y: 8
            )
            .shadow(color: .black.opacity(isDark ? 0.40 : 0.06), radius: 12, y: 4)
            .clipShape(RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous))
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
        .offset(y: progressAppeared ? 0 : 10)
        .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.05), value: progressAppeared)
    }

    // MARK: - Daily path

    // MARK: - Stats

    private var statsRow: some View {
        HStack(spacing: 0) {
            // XP
            floatStat(value: "\(xp)", label: "XP", valueColor: accent, labelColor: accent.opacity(0.7))

            // Streak with live flame
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(streak)")
                        .font(EcilyDesign.Fonts.display(30, weight: .bold).monospacedDigit())
                        .foregroundStyle(EcilyDesign.Colors.streakFire)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.3, dampingFraction: 0.75), value: streak)
                    if streak > 0 {
                        // ONE living element: solid flame, single gentle pulse,
                        // static glow shadow. Under reduce-motion both rest.
                        Image(systemName: "flame.fill")
                            .font(EcilyDesign.Fonts.display(streak >= 30 ? 22 : streak >= 7 ? 20 : 18, weight: .bold))
                            .foregroundStyle(
                                streak >= 30
                                    ? LinearGradient(colors: [Color(hex: "#E08A5F"), EcilyDesign.Colors.streakFire], startPoint: .top, endPoint: .bottom)
                                    : LinearGradient(colors: [EcilyDesign.Colors.streakFire, EcilyDesign.Colors.streakFire], startPoint: .top, endPoint: .bottom)
                            )
                            .shadow(
                                color: EcilyDesign.Colors.streakFire.opacity(streak >= 30 ? 0.45 : 0.30),
                                radius: streak >= 30 ? 10 : 6
                            )
                            .scaleEffect(flamePulse && !reduceMotion ? 1.10 : 1.0)
                            .animation(
                                reduceMotion
                                    ? nil
                                    : .easeInOut(duration: 1.6).repeatForever(autoreverses: true),
                                value: flamePulse
                            )
                    }
                }
                Text("Day Streak")
                    .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                    .foregroundStyle(EcilyDesign.Colors.streakFire.opacity(0.7))
                    .tracking(0.4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Day streak")
            .accessibilityValue("\(streak) \(streak == 1 ? "day" : "days")")

            // Coins
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(coins)")
                        .font(EcilyDesign.Fonts.display(30, weight: .bold).monospacedDigit())
                        .foregroundStyle(EcilyDesign.Colors.gold)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.3, dampingFraction: 0.75), value: coins)
                    // Two-layer coin mark — reads as currency, not a placeholder dot.
                    ZStack {
                        Circle()
                            .fill(EcilyDesign.Colors.gold.opacity(0.18))
                        Circle()
                            .strokeBorder(EcilyDesign.Colors.gold, lineWidth: 1.5)
                        Image(systemName: "dollarsign")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundStyle(EcilyDesign.Colors.gold)
                    }
                    .frame(width: 17, height: 17)
                    .offset(y: -1)
                }
                Text("Coins")
                    .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                    .foregroundStyle(EcilyDesign.Colors.gold.opacity(0.7))
                    .tracking(0.4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Ecily Coins")
            .accessibilityValue("\(coins) coins")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(card())
        .onAppear {
            flamePulse = streak > 0
        }
        .onChange(of: streak) { _, new in
            flamePulse = new > 0
        }
    }

    private func floatStat(value: String, label: String, valueColor: Color, labelColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value)
                .font(EcilyDesign.Fonts.display(30, weight: .bold).monospacedDigit())
                .foregroundStyle(valueColor)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.3, dampingFraction: 0.75), value: value)
            Text(label)
                .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                .foregroundStyle(labelColor)
                .tracking(0.4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(value)
    }

    // MARK: - Worlds scroll

    private var worldsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("All Worlds")
                .font(EcilyDesign.Fonts.display(18, weight: .bold))
                .foregroundStyle(textPrimary)
                .tracking(-0.2)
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
                            .offset(y: progressAppeared ? 0 : 10)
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
                    withAnimation(EcilyMotion.transition) {
                        selectedWorld = world
                    }
                }
            }
        )
    }

    // MARK: - Daily review card

    // Always visible — the quiet "All caught up" state teaches the habit
    // even when there's nothing due.
    private var dailyReviewCard: some View {
        let due = reviewDueCount
        let caughtUp = due == 0
        let title = caughtUp
            ? "All caught up"
            : (due == 1 ? "1 quick question ready" : "\(due) quick questions ready")
        // Streak-protecting framing when reviews are due — the review is part
        // of keeping the run alive, not homework.
        let subline = caughtUp
            ? "Your brain's doing the filing."
            : (due == 1
               ? "1 quick review keeps your streak math sharp."
               : "\(due) quick reviews keep your streak math sharp.")

        return Button {
            Haptics.medium()
            showReview = true
        } label: {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text("DAILY REVIEW")
                            .font(EcilyDesign.Fonts.display(10, weight: .black))
                            .foregroundStyle((caughtUp ? textSecondary : accent).opacity(caughtUp ? 1 : 0.6))
                            .tracking(2)
                        if due > 0 {
                            Text("\(due)")
                                .font(EcilyDesign.Fonts.display(10, weight: .black))
                                .foregroundStyle(accent)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(accent.opacity(isDark ? 0.16 : 0.11)))
                        }
                    }

                    Text(title)
                        .font(EcilyDesign.Fonts.display(20, weight: .bold))
                        .foregroundStyle(caughtUp ? textSecondary : textPrimary)

                    Text(subline)
                        .font(EcilyDesign.Fonts.display(13, weight: .medium))
                        .foregroundStyle(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .trailing, spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(caughtUp
                                  ? (isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04))
                                  : accent.opacity(isDark ? 0.12 : 0.08))
                            .frame(width: 44, height: 44)
                        Image(systemName: caughtUp ? "checkmark" : "arrow.triangle.2.circlepath")
                            .font(EcilyDesign.Fonts.display(17, weight: .semibold))
                            .foregroundStyle(caughtUp ? textSecondary : accent)
                    }
                    HStack(spacing: 3) {
                        Text("Review")
                            .font(EcilyDesign.Fonts.display(12, weight: .medium))
                            .foregroundStyle((caughtUp ? textSecondary : accent).opacity(0.75))
                        Image(systemName: "chevron.right")
                            .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                            .foregroundStyle((caughtUp ? textSecondary : accent).opacity(0.55))
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 20)
            .background(card(radius: 24))
            // Due reviews get an accent ring so the card can't be skimmed past.
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(accent.opacity(caughtUp ? 0 : (isDark ? 0.35 : 0.28)), lineWidth: 1.5)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Daily review")
        .accessibilityValue(
            caughtUp
                ? "All caught up"
                : (due == 1 ? "1 question due" : "\(due) questions due")
        )
        .accessibilityHint("Opens spaced review of past lessons")
        .opacity(progressAppeared ? 1 : 0)
        .offset(y: progressAppeared || reduceMotion ? 0 : 10)
        .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.10), value: progressAppeared)
    }

    // MARK: - Portfolio card

    private var portfolioCard: some View {
        Button { selectedTab = .trade } label: {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("PORTFOLIO")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundStyle(accent.opacity(0.6))
                        .tracking(2)

                    Text("$\(portfolioValue, specifier: "%.2f")")
                        .font(EcilyDesign.Fonts.display(26, weight: .bold).monospacedDigit())
                        .foregroundStyle(textPrimary)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.3, dampingFraction: 0.75), value: portfolioValue)

                    let isUp = portfolioReturn >= 0
                    let returnColor = isUp ? EcilyDesign.Colors.success : EcilyDesign.Colors.error
                    HStack(spacing: 4) {
                        Image(systemName: isUp ? "arrow.up.right" : "arrow.down.right")
                            .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                        Text(String(format: "%@%.2f%%", isUp ? "+" : "", portfolioReturn))
                            .font(EcilyDesign.Fonts.display(13, weight: .semibold).monospacedDigit())
                    }
                    .foregroundStyle(returnColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(returnColor.opacity(0.10)))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(accent.opacity(isDark ? 0.12 : 0.08))
                            .frame(width: 44, height: 44)
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(EcilyDesign.Fonts.display(17, weight: .medium))
                            .foregroundStyle(accent)
                    }
                    HStack(spacing: 3) {
                        Text("Trade")
                            .font(EcilyDesign.Fonts.display(12, weight: .medium))
                            .foregroundStyle(accent.opacity(0.75))
                        Image(systemName: "chevron.right")
                            .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                            .foregroundStyle(accent.opacity(0.55))
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 20)
            .background(card(radius: 24))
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

    // MARK: - Spending widget

    private var spendingWidget: some View {
        // Two independent gesture zones — no nested Button conflict.
        // Left zone: tap the text content area → opens BudgetTrackerView.
        // Right zone: tap the plus circle → opens QuickAddSheet.
        HStack(spacing: 0) {
            Button { showBudgetTracker = true } label: {
                VStack(alignment: .leading, spacing: 6) {
                    Text("SPENDING")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.success.opacity(0.7))
                        .tracking(1.5)

                    let total = spendingStore.thisMonthTotal
                    let budget = spendingStore.monthlyBudget
                    Text(EcilyFormat.currency(total))
                        .font(EcilyDesign.Fonts.display(26, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))

                    Text("of \(EcilyFormat.currency(budget)) this month")
                        .font(EcilyDesign.Fonts.display(13, weight: .medium))
                        .foregroundStyle(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                                .frame(height: 5)
                            Capsule()
                                .fill(spendingStore.budgetFraction < 0.80 ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning)
                                .frame(width: geo.size.width * spendingStore.budgetFraction, height: 5)
                        }
                    }
                    .frame(height: 5)
                    .padding(.top, 4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("Spending this month")
            .accessibilityValue("\(EcilyFormat.currency(spendingStore.thisMonthTotal)) of \(EcilyFormat.currency(spendingStore.monthlyBudget)) budget")
            .accessibilityHint("Opens the budget tracker")

            VStack(alignment: .trailing, spacing: 10) {
                Button {
                    showQuickAdd = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(EcilyDesign.Colors.success.opacity(0.15))
                            .frame(width: 44, height: 44)
                        Image(systemName: "plus")
                            .font(EcilyDesign.Fonts.display(18, weight: .bold))
                            .foregroundColor(EcilyDesign.Colors.success)
                    }
                }
                .buttonStyle(PressableButtonStyle())
                .accessibilityLabel("Add expense")

                HStack(spacing: 3) {
                    Text("Track")
                        .font(EcilyDesign.Fonts.display(12, weight: .medium))
                        .foregroundStyle(EcilyDesign.Colors.success.opacity(0.75))
                    Image(systemName: "chevron.right")
                        .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                        .foregroundStyle(EcilyDesign.Colors.success.opacity(0.55))
                }
            }
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 20)
        .background(card(radius: 24))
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

    private var lockReason: String? { Curriculum.lockReason(for: world.id) }

    // Pre-computed colors
    private var iconBgOpacity: Double { isActive ? (isDark ? 0.26 : 0.18) : (isDark ? 0.14 : 0.09) }
    private var iconOpacity: Double {
        if isLocked { return 0.28 }
        return isActive || isCompleted ? 1.0 : (isStarted ? 0.80 : 0.42)
    }
    private var nameColor: Color {
        if isLocked { return isDark ? Color.white.opacity(0.34) : Color(hex: "#1A1A1A").opacity(0.34) }
        let engaged = isActive || isStarted || isCompleted
        if engaged { return isDark ? .white : Color(hex: "#111111") }
        return isDark ? Color.white.opacity(0.42) : Color(hex: "#1A1A1A").opacity(0.42)
    }
    private var subColor: Color {
        if isLocked { return isDark ? Color.white.opacity(0.26) : Color(hex: "#1A1A1A").opacity(0.30) }
        if isCompleted { return world.accentColor.opacity(0.80) }
        return isDark ? Color.white.opacity(0.32) : Color(hex: "#1A1A1A").opacity(0.36)
    }
    private var cardFill: Color {
        if isActive { return world.accentColor.opacity(isDark ? 0.14 : 0.08) }
        // Unstarted: quieter surface at FULL alpha — content tones carry the
        // hierarchy; dimming the whole card reads as "disabled."
        if !isStarted && !isCompleted {
            return Color.white.opacity(isDark ? 0.04 : 0.80)
        }
        return isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.90)
    }
    private var borderColor: Color {
        if isActive { return world.accentColor.opacity(isDark ? 0.30 : 0.22) }
        if !isStarted && !isCompleted {
            return isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04)
        }
        return isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05)
    }
    private var shadowColor: Color {
        isActive ? world.accentColor.opacity(isDark ? 0.18 : 0.12) : .black.opacity(isDark ? 0 : 0.04)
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
                            .font(.system(size: isCompleted ? 16 : 18, weight: .bold))
                            .foregroundStyle(world.accentColor.opacity(iconOpacity))
                    }
                    .saturation(isLocked ? 0.2 : 1)
                    Spacer()
                    if isLocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(isDark ? Color.white.opacity(0.38) : Color(hex: "#1A1A1A").opacity(0.38))
                            .padding(7)
                            .background(
                                Circle().fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05))
                            )
                    } else if isActive {
                        HStack(spacing: 3) {
                            Circle()
                                .fill(world.accentColor)
                                .frame(width: 5, height: 5)
                            Text("NOW")
                                .font(.system(size: 8, weight: .black, design: .rounded))
                                .foregroundStyle(world.accentColor)
                                .tracking(1.2)
                        }
                        .padding(.horizontal, 7)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(world.accentColor.opacity(isDark ? 0.16 : 0.11))
                                .overlay(Capsule().strokeBorder(world.accentColor.opacity(0.28), lineWidth: 1))
                        )
                    }
                }

                Spacer().frame(height: 12)

                // ── Name + count ──────────────────────────────────────
                Text(world.name)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(nameColor)
                    .lineLimit(1)

                Text(isLocked ? "Locked" : (isCompleted ? "Complete" : "\(world.lessons.count) lessons"))
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(subColor)
                    .padding(.top, 2)

                Spacer()

                // ── Progress bar (only when started or completed) ─────
                if isStarted || isCompleted {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(world.accentColor.opacity(isDark ? 0.14 : 0.10))
                                .frame(height: 4)
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [world.accentColor, world.secondaryColor],
                                        startPoint: .leading, endPoint: .trailing
                                    )
                                )
                                .frame(
                                    width: progressAppeared
                                        ? (isCompleted ? geo.size.width : max(geo.size.width * fraction, 5)) : 0,
                                    height: 4
                                )
                                .animation(EcilyMotion.fill.delay(0.15), value: progressAppeared)
                        }
                    }
                    .frame(height: 4)
                    .padding(.top, 10)
                } else {
                    Spacer().frame(height: 14)
                }
            }
            .padding(16)
            .frame(width: 148, height: 162)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(cardFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .strokeBorder(borderColor, lineWidth: 1)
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
