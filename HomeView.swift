// HomeView.swift
// ecily

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @State private var showShop = false
    @State private var showNotifications = false
    @State private var progressAppeared = false

    private let marketSymbols = ["AAPL", "TSLA", "NVDA", "SPY"]

    // MARK: - Greeting Helpers

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        if h < 12 { return "Good morning" }
        if h < 17 { return "Good afternoon" }
        return "Good evening"
    }

    private var firstName: String {
        guard let n = userVM.user?.name, !n.isEmpty else { return "there" }
        return String(n.split(separator: " ").first ?? Substring(n))
    }

    private var streak: Int { userVM.user?.streak ?? 0 }

    private var motivationalSubtitle: String {
        switch streak {
        case 0:        return "Start your financial journey today."
        case 1...2:    return "You're building momentum."
        case 3...6:    return "Three days strong. Keep going."
        default:       return "\(streak)-day streak. You're unstoppable."
        }
    }

    private var streakHasEmoji: Bool { streak >= 7 }

    // MARK: - Progress / World Helpers

    private var continueWorldID: String {
        guard let u = userVM.user else { return "budget_city" }
        return u.currentWorldID
            ?? u.recommendedWorldOrder.first
            ?? u.worldProgress.keys.first
            ?? "budget_city"
    }

    private var hasStarted: Bool {
        guard let u = userVM.user else { return false }
        return u.currentLessonID != nil || !u.worldProgress.isEmpty
    }

    private var continueLessonTitle: String {
        if let id = userVM.user?.currentLessonID, !id.isEmpty {
            return prettify(id)
        }
        return worldInfo(continueWorldID).tagline
    }

    private func prettify(_ id: String) -> String {
        id.split(separator: "_")
            .map { $0.prefix(1).uppercased() + $0.dropFirst() }
            .joined(separator: " ")
    }

    private func worldProgressFraction(for worldID: String) -> CGFloat {
        guard let u = userVM.user,
              let wp = u.worldProgress[worldID] else { return 0 }
        let count = Curriculum.worlds.first(where: { $0.id == worldID })?.lessons.count ?? 1
        return CGFloat(wp.completedLessons.count) / CGFloat(max(count, 1))
    }

    // MARK: - Daily Challenge

    private let dailyChallenges: [(title: String, body: String, icon: String)] = [
        ("Budget Blitz",         "Allocate $2,000 wisely in 60 seconds",        "💰"),
        ("Compound Vision",      "See how $50/month grows over 30 years",        "📈"),
        ("Tax Reality Check",    "Calculate your real take-home on $15/hr",      "🧾"),
        ("Credit Builder",       "Which moves boost your score fastest?",         "💳"),
        ("Wants vs Needs Sprint","Sort 10 items in under 30 seconds",             "⚖️"),
        ("Investing IQ",         "Answer 5 investing questions",                  "🏦"),
        ("Side Hustle Math",     "Calculate your freelance profit margin",        "💡"),
    ]

    private var todayChallenge: (title: String, body: String, icon: String) {
        let weekday = Calendar.current.component(.weekday, from: Date())
        return dailyChallenges[(weekday - 1) % dailyChallenges.count]
    }

    // MARK: - For You Recommendations

    private struct ForYouRec: Identifiable {
        let id: String
        let icon: String
        let title: String
        let label: String
        let worldID: String
    }

    private var forYouRecommendations: [ForYouRec] {
        guard let u = userVM.user else { return [] }
        var results: [ForYouRec] = []

        switch u.moneySituation {
        case .noIncomeYet:
            results.append(.init(id: "ms", icon: "dollarsign.circle.fill",
                                 title: "Start with money basics",
                                 label: "Start", worldID: "budget_city"))
        case .allowanceGifts:
            results.append(.init(id: "ms", icon: "dollarsign.circle.fill",
                                 title: "Make your allowance work harder",
                                 label: "Start", worldID: "budget_city"))
        case .partTimeJob:
            results.append(.init(id: "ms", icon: "briefcase.fill",
                                 title: "Your First Paycheck",
                                 label: "Continue", worldID: "first_job"))
        case .fullTimeJob:
            results.append(.init(id: "ms", icon: "building.columns.fill",
                                 title: "Optimize your full-time pay",
                                 label: "Continue", worldID: "tax_town"))
        }

        if let goal = u.goals.first {
            results.append(goalForYouRec(for: goal))
        }

        // Third card: compound interest / investing if not already covered
        if results.count < 3 {
            results.append(.init(id: "extra", icon: "chart.line.uptrend.xyaxis",
                                 title: "Compound Interest Deep Dive",
                                 label: "Start", worldID: "wall_street"))
        }

        return Array(results.prefix(3))
    }

    private func goalForYouRec(for goal: FinancialGoal) -> ForYouRec {
        switch goal {
        case .startInvesting:
            return .init(id: "g", icon: "chart.line.uptrend.xyaxis",
                         title: "How markets actually work",
                         label: "Continue", worldID: "wall_street")
        case .buildCredit:
            return .init(id: "g", icon: "creditcard.fill",
                         title: "Build credit the smart way",
                         label: "Continue", worldID: "credit_city")
        case .buildSavings:
            return .init(id: "g", icon: "dollarsign.circle.fill",
                         title: "Build a safety net that grows",
                         label: "Start", worldID: "budget_city")
        case .budgeting:
            return .init(id: "g", icon: "dollarsign.circle.fill",
                         title: "A budget you'll actually keep",
                         label: "Start", worldID: "budget_city")
        case .payForCollege:
            return .init(id: "g", icon: "briefcase.fill",
                         title: "Plan college without debt traps",
                         label: "Start", worldID: "first_job")
        case .ownAHome:
            return .init(id: "g", icon: "house.fill",
                         title: "The road to owning a home",
                         label: "Start", worldID: "real_estate")
        case .buyACar:
            return .init(id: "g", icon: "creditcard.fill",
                         title: "Buy your first car the right way",
                         label: "Start", worldID: "credit_city")
        case .killDebt:
            return .init(id: "g", icon: "creditcard.fill",
                         title: "A clear path out of debt",
                         label: "Start", worldID: "credit_city")
        }
    }

    // MARK: - World Info

    private typealias WorldInfo = (name: String, tagline: String, icon: String, color: Color, bg: Color)

    private func worldInfo(_ id: String) -> WorldInfo {
        switch id {
        case "wall_street":
            return ("Wall Street",   "Invest like a pro",      "chart.line.uptrend.xyaxis", EcilyDesign.Colors.xpBlue,           Color(hex: "#0D1B3E"))
        case "tax_town":
            return ("Tax Town",      "Taxes made simple",      "building.columns.fill",     EcilyDesign.Colors.taxBlue,           Color(hex: "#0D1E3A"))
        case "credit_city":
            return ("Credit City",   "Build your credit",      "creditcard.fill",           EcilyDesign.Colors.creditPink,        Color(hex: "#2A0A1E"))
        case "first_job":
            return ("First Job",     "Ace your paycheck",      "briefcase.fill",            EcilyDesign.Colors.jobOrange,         Color(hex: "#2A1200"))
        case "crypto_zone":
            return ("Crypto Zone",   "Decode crypto",          "bitcoinsign.circle.fill",   EcilyDesign.Colors.cryptoNeon,        Color(hex: "#021A1A"))
        case "real_estate":
            return ("Real Estate",   "Own property one day",   "house.fill",                EcilyDesign.Colors.realEstateBrown,   Color(hex: "#1A1000"))
        case "money_mindset":
            return ("Money Mindset", "Think like the wealthy", "brain.head.profile",        EcilyDesign.Colors.mindsetViolet,     Color(hex: "#18072E"))
        default:
            return ("Budget City",   "Master money basics",    "dollarsign.circle.fill",    EcilyDesign.Colors.budgetTeal,        Color(hex: "#051A18"))
        }
    }

    // MARK: - Body

    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 0) {

                // Greeting Header — floats on darkBase
                greetingHeader
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .padding(.bottom, 24)

                // Streak Banner (only when streak > 0)
                if streak > 0 {
                    streakBanner
                        .padding(.horizontal, 24)
                        .padding(.bottom, 28)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                // Continue Learning
                continueLearningSection
                    .padding(.bottom, 36)

                // For You
                forYouSection
                    .padding(.bottom, 36)

                // Daily Challenge
                dailyChallengeCard
                    .padding(.horizontal, 24)
                    .padding(.bottom, 36)

                // Your Worlds
                worldsSection
                    .padding(.bottom, 36)

                // Markets Glance
                marketsSection
                    .padding(.bottom, 120)
            }
        }
        .background(EcilyDesign.Colors.darkBase.ignoresSafeArea())
        .task { await stockService.fetchPopular() }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) {
                progressAppeared = true
            }
        }
        .sheet(isPresented: $showShop) {
            ShopView().environmentObject(userVM)
        }
    }

    // MARK: - Greeting Header

    private var greetingHeader: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text("\(greeting), \(firstName) ✦")
                        .font(EcilyDesign.Fonts.display(28, weight: .bold))
                        .foregroundColor(.white)
                }
                Text(streakHasEmoji ? "🔥 \(motivationalSubtitle)" : motivationalSubtitle)
                    .font(EcilyDesign.Fonts.body(14, weight: .regular))
                    .foregroundColor(.white.opacity(0.5))
                    .animation(.spring(response: 0.4, dampingFraction: 0.85), value: streak)
            }

            Spacer()

            HStack(spacing: 6) {
                statPill(
                    icon: "flame.fill",
                    value: "\(streak)",
                    iconColor: EcilyDesign.Colors.streakFire
                )
                statPill(
                    icon: "star.fill",
                    value: "\(userVM.user?.xp ?? 0)",
                    iconColor: EcilyDesign.Colors.gold
                )
                Button { showShop = true } label: {
                    statPill(
                        icon: "circle.hexagongrid.fill",
                        value: "\(userVM.user?.ecilyCoins ?? 0)",
                        iconColor: EcilyDesign.Colors.gold
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func statPill(icon: String, value: String, iconColor: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(iconColor)
            Text(value)
                .font(EcilyDesign.Fonts.mono(12, weight: .semibold))
                .foregroundColor(.white.opacity(0.85))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule().fill(EcilyDesign.Colors.darkCard)
        )
        .overlay(
            Capsule().stroke(EcilyDesign.Colors.darkBorder, lineWidth: 0.5)
        )
    }

    // MARK: - Streak Banner

    private var streakBanner: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                Text("🔥")
                    .font(.system(size: 20))
                Text("\(streak) day streak")
                    .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
            }
            Spacer()
            Text("Keep it going →")
                .font(EcilyDesign.Fonts.body(13, weight: .medium))
                .foregroundColor(Color(hex: "#F5C842").opacity(0.85))
        }
        .padding(.horizontal, 18)
        .frame(height: 48)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "#F5A623").opacity(0.12), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color(hex: "#F5A623").opacity(0.18), lineWidth: 0.5)
        )
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: streak)
    }

    // MARK: - Continue Learning

    private var continueLearningSection: some View {
        let info = worldInfo(continueWorldID)
        let resumeLabel = hasStarted ? "Resume →" : "Start →"
        let lessonTitle = hasStarted ? continueLessonTitle : info.tagline
        let worldData = Curriculum.worlds.first(where: { $0.id == continueWorldID })
        let lessonCount = worldData?.lessons.count ?? 0
        let completedCount = userVM.user?.worldProgress[continueWorldID]?.completedLessons.count ?? 0
        let fraction = worldProgressFraction(for: continueWorldID)

        return VStack(alignment: .leading, spacing: 12) {
            sectionLabel("CONTINUE LEARNING")
                .padding(.horizontal, 24)

            Button(action: {}) {
                ZStack(alignment: .bottomLeading) {
                    // Card background with radial glow
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(info.bg)

                    RadialGradient(
                        colors: [info.color.opacity(0.28), .clear],
                        center: .init(x: 0.15, y: 0.3),
                        startRadius: 0,
                        endRadius: 140
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .top, spacing: 0) {
                            VStack(alignment: .leading, spacing: 8) {
                                // World emoji + name row
                                HStack(spacing: 8) {
                                    Text(worldData?.emoji ?? "💰")
                                        .font(.system(size: 32))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(info.name.uppercased())
                                            .font(EcilyDesign.Fonts.mono(9, weight: .semibold))
                                            .tracking(2)
                                            .foregroundColor(info.color.opacity(0.75))
                                        if lessonCount > 0 {
                                            Text("Lesson \(completedCount + 1) of \(lessonCount)")
                                                .font(EcilyDesign.Fonts.body(11, weight: .medium))
                                                .foregroundColor(.white.opacity(0.4))
                                        }
                                    }
                                }

                                Text(lessonTitle)
                                    .font(EcilyDesign.Fonts.display(20, weight: .bold))
                                    .foregroundColor(.white)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                            }

                            Spacer()

                            // Resume pill
                            Text(resumeLabel)
                                .font(EcilyDesign.Fonts.body(13, weight: .semibold))
                                .foregroundColor(info.bg)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule().fill(info.color)
                                )
                        }

                        Spacer(minLength: 16)

                        // Progress bar across the bottom
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.white.opacity(0.08))
                                    .frame(height: 3)
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [info.color.opacity(0.7), info.color],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(
                                        width: progressAppeared ? max(geo.size.width * fraction, 8) : 8,
                                        height: 3
                                    )
                                    .animation(.spring(response: 0.7, dampingFraction: 0.85), value: progressAppeared)
                            }
                        }
                        .frame(height: 3)
                    }
                    .padding(22)
                }
                .frame(height: 160)
                .shadow(color: info.color.opacity(0.12), radius: 20, x: 0, y: 8)
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.horizontal, 24)
        }
    }

    // MARK: - For You

    private var forYouSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                sectionLabel("FOR YOU")
                Text("Personalized ✦")
                    .font(EcilyDesign.Fonts.mono(9, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.gold.opacity(0.85))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        Capsule().fill(EcilyDesign.Colors.gold.opacity(0.10))
                    )
                    .overlay(
                        Capsule().stroke(EcilyDesign.Colors.gold.opacity(0.2), lineWidth: 0.5)
                    )
            }
            .padding(.horizontal, 24)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(forYouRecommendations) { rec in
                        forYouCard(rec)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 4)
            }
        }
    }

    private func forYouCard(_ rec: ForYouRec) -> some View {
        let info = worldInfo(rec.worldID)
        return Button(action: {}) {
            VStack(alignment: .leading, spacing: 12) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(info.color.opacity(0.14))
                        .frame(width: 48, height: 48)
                    Image(systemName: rec.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(info.color)
                }

                Spacer(minLength: 0)

                VStack(alignment: .leading, spacing: 4) {
                    Text(rec.title)
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)

                    Text(rec.label)
                        .font(EcilyDesign.Fonts.body(12, weight: .medium))
                        .foregroundColor(info.color.opacity(0.85))
                }
            }
            .padding(16)
            .frame(width: 160, height: 190, alignment: .topLeading)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(EcilyDesign.Colors.darkCard)
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [info.color.opacity(0.08), .clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(EcilyDesign.Colors.darkBorder.opacity(0.6), lineWidth: 0.5)
            )
            .shadow(color: info.color.opacity(0.08), radius: 12, x: 0, y: 4)
        }
        .buttonStyle(PressableButtonStyle())
    }

    // MARK: - Daily Challenge

    private var dailyChallengeCard: some View {
        let challenge = todayChallenge
        let accentColor = EcilyDesign.Colors.gold

        return Button(action: {}) {
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "#2A1F00"),
                                Color(hex: "#1A0E00")
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                // Glow blob
                RadialGradient(
                    colors: [accentColor.opacity(0.18), .clear],
                    center: .init(x: 0.85, y: 0.2),
                    startRadius: 0,
                    endRadius: 100
                )
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                HStack(alignment: .center, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Text("⚡ DAILY CHALLENGE")
                                .font(EcilyDesign.Fonts.mono(10, weight: .semibold))
                                .tracking(1.5)
                                .foregroundColor(accentColor.opacity(0.75))
                        }
                        Text(challenge.title)
                            .font(EcilyDesign.Fonts.display(18, weight: .bold))
                            .foregroundColor(.white)
                        Text(challenge.body)
                            .font(EcilyDesign.Fonts.body(13, weight: .regular))
                            .foregroundColor(.white.opacity(0.5))
                            .lineLimit(2)
                    }

                    Spacer()

                    VStack(spacing: 6) {
                        Text(challenge.icon)
                            .font(.system(size: 30))

                        Text("Earn 50 XP")
                            .font(EcilyDesign.Fonts.mono(11, weight: .semibold))
                            .foregroundColor(accentColor)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule().fill(accentColor.opacity(0.12))
                            )
                            .overlay(
                                Capsule().stroke(accentColor.opacity(0.3), lineWidth: 0.5)
                            )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
            }
            .frame(height: 120)
            .shadow(color: accentColor.opacity(0.1), radius: 16, x: 0, y: 6)
        }
        .buttonStyle(PressableButtonStyle())
    }

    // MARK: - Your Worlds

    private var worldsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionLabel("YOUR WORLDS")
                .padding(.horizontal, 24)

            let columns = [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ]

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(Curriculum.worlds) { world in
                    worldCard(world)
                }
            }
            .padding(.horizontal, 24)
        }
    }

    private func worldCard(_ world: World) -> some View {
        let info = worldInfo(world.id)
        let progress = userVM.user?.worldProgress[world.id]
        let completedCount = progress?.completedLessons.count ?? 0
        let totalCount = world.lessons.count
        let fraction = worldProgressFraction(for: world.id)
        let isUnlocked = (userVM.user?.level ?? 1) >= world.unlockLevel

        return Button(action: {}) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(EcilyDesign.Colors.darkCard)

                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(info.color.opacity(0.06))

                VStack(alignment: .leading, spacing: 10) {
                    Text(world.emoji)
                        .font(.system(size: 36))
                        .frame(maxWidth: .infinity, alignment: .center)

                    Text(world.name)
                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)

                    Text("\(completedCount)/\(totalCount) lessons")
                        .font(EcilyDesign.Fonts.mono(10, weight: .medium))
                        .foregroundColor(.white.opacity(0.38))

                    // Mini progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.06))
                                .frame(height: 3)
                            Capsule()
                                .fill(info.color.opacity(0.7))
                                .frame(
                                    width: progressAppeared ? max(geo.size.width * fraction, 4) : 4,
                                    height: 3
                                )
                                .animation(.spring(response: 0.7, dampingFraction: 0.85).delay(0.1), value: progressAppeared)
                        }
                    }
                    .frame(height: 3)
                }
                .padding(14)

                // Lock overlay
                if !isUnlocked {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(EcilyDesign.Colors.darkBase.opacity(0.65))

                    VStack(spacing: 4) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white.opacity(0.3))
                        Text("Level \(world.unlockLevel)")
                            .font(EcilyDesign.Fonts.mono(10, weight: .medium))
                            .foregroundColor(.white.opacity(0.25))
                    }
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(EcilyDesign.Colors.darkBorder.opacity(0.5), lineWidth: 0.5)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    // MARK: - Markets Glance

    private var marketsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionLabel("MARKETS")
                .padding(.horizontal, 24)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(marketSymbols, id: \.self) { symbol in
                        if let q = stockService.quotes[symbol] {
                            TickerChip(quote: q)
                        } else {
                            TickerChipSkeleton(symbol: symbol)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 4)
            }
        }
    }

    // MARK: - Section Label Helper

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .black, design: .rounded))
            .tracking(2)
            .foregroundColor(EcilyDesign.Colors.gold.opacity(0.75))
    }
}

// MARK: - Ticker Chip

private struct TickerChip: View {
    let quote: StockQuote

    var body: some View {
        let isUp = quote.isUp
        let changeColor: Color = isUp ? EcilyDesign.Colors.success : EcilyDesign.Colors.error

        Button(action: {}) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 4) {
                    Text(quote.symbol)
                        .font(EcilyDesign.Fonts.mono(11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.9))
                    Spacer()
                    Image(systemName: isUp ? "arrow.up.right" : "arrow.down.right")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(changeColor)
                }
                Text(quote.priceString)
                    .font(EcilyDesign.Fonts.mono(14, weight: .medium))
                    .foregroundColor(.white)
                Text(quote.changePercentString)
                    .font(EcilyDesign.Fonts.mono(10, weight: .medium))
                    .foregroundColor(changeColor)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Capsule().fill(changeColor.opacity(0.12))
                    )
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 12)
            .frame(width: 104, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm, style: .continuous)
                    .fill(EcilyDesign.Colors.darkCard)
            )
            .overlay(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm, style: .continuous)
                    .stroke(EcilyDesign.Colors.darkBorder.opacity(0.6), lineWidth: 0.5)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }
}

private struct TickerChipSkeleton: View {
    let symbol: String
    @State private var shimmer = false

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(symbol)
                .font(EcilyDesign.Fonts.mono(11, weight: .semibold))
                .foregroundColor(.white.opacity(0.85))
            Capsule()
                .fill(EcilyDesign.Colors.darkBorder.opacity(shimmer ? 0.8 : 0.4))
                .frame(width: 54, height: 10)
                .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: shimmer)
            Capsule()
                .fill(EcilyDesign.Colors.darkBorder.opacity(shimmer ? 0.6 : 0.3))
                .frame(width: 36, height: 9)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 12)
        .frame(width: 104, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm, style: .continuous)
                .fill(EcilyDesign.Colors.darkCard)
        )
        .overlay(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.sm, style: .continuous)
                .stroke(EcilyDesign.Colors.darkBorder.opacity(0.5), lineWidth: 0.5)
        )
        .onAppear { shimmer = true }
    }
}
