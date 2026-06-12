// BudgetCityTrailView.swift
// ecily — The premium Budget City learning trail.
// Personalized to each teen. Every choice moves the balance. Seven episodes. One season.

import SwiftUI

struct BudgetCityTrailView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var groq: GroqService
    @StateObject private var storyStore = BudgetStoryStore()
    @StateObject private var memory = BudgetCityMemory()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @AppStorage("ecily_bc_seen_intro_v1") private var hasSeenIntro: Bool = false
    @State private var showIntro = false
    @State private var appeared = false
    @State private var selectedEpisode: BudgetEpisode? = nil
    @State private var showLesson = false
    @State private var displayedCash: Double = 0
    @State private var displayedSavings: Double = 0
    @State private var showShareSheet = false
    @State private var shareImage: UIImage? = nil
    @State private var cashFlashing = false

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }

    /// Status-bar clearance for the full-bleed header. The cover presentation
    /// ignores safe areas, so derive the inset from the key window — correct on
    /// Dynamic Island, notch, and home-button devices alike.
    private var topInset: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.safeAreaInsets.top ?? 47
    }

    var body: some View {
        ZStack(alignment: .top) {
            atmosphericBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                balanceHUD
                    .padding(.top, 4)
                    .padding(.bottom, 8)

                // "Previously on your money…" — surfaces when the player has a story to reflect on
                if storyStore.completedEpisodes.count > 0,
                   let currentID = storyStore.currentEpisodeID,
                   let currentEp = BudgetStory.episodes.first(where: { $0.id == currentID }),
                   let trailEcho = EchoEngine.briefingEcho(for: currentEp, memory: memory, savings: storyStore.savings) {
                    EchoCard(echo: trailEcho, eyebrow: "FROM YOUR JOURNEY")
                        .padding(.horizontal, 20)
                        .padding(.bottom, 8)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 8)
                        .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.35), value: appeared)
                }

                Divider()
                    .background(EcilyDesign.Colors.adaptiveBorder(colorScheme))

                ScrollViewReader { proxy in
                    ScrollView(.vertical, showsIndicators: false) {
                        LazyVStack(spacing: 0) {
                            ForEach(Array(BudgetStory.episodes.enumerated()), id: \.element.id) { idx, episode in
                                episodeSection(episode: episode, idx: idx)
                                    .id(episode.id)
                            }
                            if storyStore.completedEpisodes.count == BudgetStory.episodes.count {
                                seasonCompleteSection
                                    .padding(.top, 32)
                                    .padding(.horizontal, 24)
                            }
                            Color.clear.frame(height: 120)
                        }
                        .padding(.top, 24)
                    }
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                            withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
                                proxy.scrollTo(storyStore.currentEpisodeID ?? BudgetStory.episodes[0].id, anchor: .center)
                            }
                        }
                    }
                }
            }
        }
        .ignoresSafeArea(edges: .top)
        .onAppear(perform: onViewAppear)
        .fullScreenCover(isPresented: $showIntro) {
            BudgetCityIntroView { hasSeenIntro = true }
        }
        .fullScreenCover(isPresented: $showLesson) { lessonCover }
        .sheet(isPresented: $showShareSheet) {
            if let img = shareImage {
                ShareSheet(items: [img, "I just finished Budget City Season 1 on Ecily. Money IQ: \(storyStore.moneyIQ). Get the app."])
                    .presentationDetents([.medium, .large])
            }
        }
    }

    // MARK: - Atmospheric Background

    private var atmosphericBackground: some View {
        ZStack {
            isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase
            LinearGradient(
                colors: [
                    EcilyDesign.Colors.gold.opacity(isDark ? 0.14 : 0.08),
                    EcilyDesign.Colors.gold.opacity(isDark ? 0.04 : 0.02),
                    .clear
                ],
                startPoint: .topLeading,
                endPoint: UnitPoint(x: 0.9, y: 0.6)
            )
            // City skyline — buildings light up as episodes complete
            VStack(spacing: 0) {
                Spacer()
                let completedCount = storyStore.completedEpisodes.count
                let heights = [28, 52, 38, 70, 35, 60, 85, 44, 68, 50, 32, 74, 40, 56, 30, 63, 46, 80, 34, 58]
                HStack(alignment: .bottom, spacing: 3) {
                    ForEach(Array(heights.enumerated()), id: \.offset) { idx, h in
                        let lit = idx < completedCount * 3
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(lit ? EcilyDesign.Colors.gold : EcilyDesign.Colors.gold.opacity(0.25))
                            .frame(width: 16, height: CGFloat(h))
                            .animation(.spring(response: 0.55, dampingFraction: 0.82).delay(Double(idx) * 0.04), value: completedCount)
                    }
                }
                .padding(.horizontal, 8)
                .opacity(isDark ? 0.55 : 0.35)
            }
        }
    }

    private func timeEstimate(for episode: BudgetEpisode) -> String {
        switch episode.id {
        case "bc_apartment":  return "3 min"
        case "bc_bank":       return "2 min"
        case "bc_grocery":    return "3 min"
        case "bc_jobcenter":  return "2 min"
        case "bc_coffeeshop": return "3 min"
        case "bc_mall":       return "2 min"
        case "bc_hospital":   return "4 min"
        default:              return "2 min"
        }
    }

    private func nodeTeaser(for episode: BudgetEpisode) -> String {
        switch episode.id {
        case "bc_apartment":  return "Needs before wants."
        case "bc_bank":       return "Pay yourself first."
        case "bc_grocery":    return "Stretch $40 to Friday."
        case "bc_jobcenter":  return "Your paycheck isn't what you think."
        case "bc_coffeeshop": return "What's silently draining you?"
        case "bc_mall":       return "Two futures. One choice."
        case "bc_hospital":   return "The emergency that decides everything."
        default:              return ""
        }
    }

    private func districtName(for chapter: Int) -> String {
        switch chapter {
        case 1: return "APARTMENT DISTRICT"
        case 2: return "FINANCE DISTRICT"
        case 3: return "MARKET DISTRICT"
        case 4: return "WORK DISTRICT"
        case 5: return "TECH DISTRICT"
        case 6: return "RETAIL DISTRICT"
        case 7: return "HOSPITAL DISTRICT"
        default: return ""
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 12) {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(EcilyDesign.Fonts.sans(13, weight: .bold))
                    .foregroundStyle(textPrimary.opacity(0.70))
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.06)))
            }
            .buttonStyle(PressableButtonStyle())

            Spacer()

            VStack(spacing: 2) {
                Text("BUDGET CITY")
                    .font(EcilyDesign.Fonts.display(13, weight: .black))
                    .foregroundStyle(textPrimary)
                    .tracking(2.0)
                Text(storyStore.completedEpisodes.count == 7
                     ? "Season 1 Complete"
                     : "Chapter \(storyStore.currentChapter) of 7")
                    .font(EcilyDesign.Fonts.display(11, weight: .medium))
                    .foregroundStyle(textSecondary)
            }

            Spacer()

            // Money IQ badge with benchmark
            VStack(spacing: 2) {
                HStack(spacing: 4) {
                    Text("\(storyStore.moneyIQ)")
                        .font(EcilyDesign.Fonts.mono(15, weight: .bold))
                        .foregroundStyle(EcilyDesign.Colors.xpBlue)
                    Text("IQ")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.xpBlue.opacity(0.70))
                        .tracking(1.2)
                }
                Text("avg 520")
                    .font(EcilyDesign.Fonts.display(9, weight: .medium))
                    .foregroundStyle(EcilyDesign.Colors.xpBlue.opacity(0.55))
                    .tracking(0.8)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(
                Capsule()
                    .fill(EcilyDesign.Colors.xpBlue.opacity(isDark ? 0.14 : 0.10))
                    .overlay(Capsule().stroke(EcilyDesign.Colors.xpBlue.opacity(0.25), lineWidth: 1))
            )
        }
        .padding(.horizontal, 20)
        .padding(.top, topInset + 8)
        .padding(.bottom, 12)
    }

    // MARK: - Balance HUD

    private var balanceHUD: some View {
        HStack(alignment: .bottom, spacing: 0) {
            VStack(alignment: .leading, spacing: 3) {
                Text("CASH")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .foregroundStyle(EcilyDesign.Colors.gold.opacity(0.65))
                    .tracking(1.8)

                Text(EcilyFormat.currency(displayedCash))
                    .font(EcilyDesign.Fonts.mono(36, weight: .bold))
                    .foregroundStyle(EcilyDesign.Colors.gold)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.75, dampingFraction: 0.88), value: displayedCash)
                    .scaleEffect(cashFlashing ? 1.10 : 1.0)
                    .animation(.spring(response: 0.30, dampingFraction: 0.62), value: cashFlashing)

                // Identity label
                HStack(spacing: 5) {
                    Image(systemName: storyStore.identity.icon)
                        .font(EcilyDesign.Fonts.sans(10, weight: .semibold))
                    Text(storyStore.identity.title)
                        .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                }
                .foregroundStyle(storyStore.identity.color)
                .opacity(appeared ? 1 : 0)
                .animation(EcilyMotion.flow.delay(0.4), value: appeared)
            }

            Spacer()

            // Savings block — only shown once savings are active (Ch. 2+)
            if displayedSavings > 0 {
                VStack(alignment: .trailing, spacing: 3) {
                    Text("SAVINGS")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.65))
                        .tracking(1.8)

                    Text(EcilyFormat.currency(displayedSavings))
                        .font(EcilyDesign.Fonts.mono(24, weight: .bold))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.75, dampingFraction: 0.88), value: displayedSavings)

                    Text("emergency fund")
                        .font(EcilyDesign.Fonts.display(10, weight: .medium))
                        .foregroundStyle(textSecondary)
                }
                .transition(.opacity.combined(with: .offset(x: 12)))
            }
        }
        .padding(.horizontal, 24)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 10)
        .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.15), value: appeared)
    }

    // MARK: - Episode Section

    @ViewBuilder
    private func episodeSection(episode: BudgetEpisode, idx: Int) -> some View {
        let state      = storyStore.state(for: episode)
        let content    = groq.content(for: episode.id)
        let loading    = groq.isGenerating(episode.id)
        let isRight    = episode.chapter % 2 == 1

        VStack(spacing: 0) {
            // District label — city world-building
            HStack {
                if !isRight { Spacer(minLength: 40) }
                Text(districtName(for: episode.chapter))
                    .font(EcilyDesign.Typography.caption(.black)).tracking(1.8)
                    .foregroundStyle(episode.accentColor.opacity(state == .locked ? 0.22 : 0.55))
                if isRight { Spacer(minLength: 40) }
            }
            .padding(.horizontal, 16).padding(.top, 8)
            .opacity(appeared ? 1 : 0)
            .animation(.easeOut(duration: 0.25).delay(Double(idx) * 0.05), value: appeared)

            // FINALE badge
            if episode.isFinale {
                finaleLabel(episode: episode)
                    .padding(.bottom, 12)
            }

            // Bouncing chevron above current
            if state == .current {
                BouncingChevron(color: episode.accentColor)
                    .padding(.bottom, 6)
            }

            // Node + labels row
            HStack(alignment: .center, spacing: 0) {
                if !isRight { Spacer(minLength: 40) }

                nodeColumn(episode: episode, state: state, idx: idx)

                if isRight { Spacer(minLength: 40) }
            }
            .padding(.horizontal, 16)

            // Personalized coaching bubble
            if (state == .current || state == .completed) {
                let bubbleText: String = {
                    if state == .current  { return content?.opening ?? "" }
                    return content?.cliffhanger ?? ""
                }()
                let showBubble = loading || !bubbleText.isEmpty

                if showBubble {
                    CilyCoachBubble(
                        text: bubbleText,
                        isLoading: loading || (bubbleText.isEmpty && state == .current),
                        accentColor: episode.accentColor
                    )
                    .padding(.horizontal, 24)
                    .padding(.top, 14)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 8)
                    .animation(
                        .spring(response: 0.45, dampingFraction: 0.82).delay(Double(idx) * 0.07 + 0.25),
                        value: appeared
                    )
                }
            }

            // Connector curves to the opposite side (chapters always alternate left/right)
            if !episode.isFinale {
                TrailConnector(completed: state == .completed, nodeOnLeft: isRight)
            }

            // Mid-season milestone between ch4 and ch5
            if episode.chapter == 4 {
                halfwayBadge
                    .padding(.vertical, 8)
            }
        }
    }

    @ViewBuilder
    private func nodeColumn(episode: BudgetEpisode, state: EpisodeState, idx: Int) -> some View {
        let isInteractive = state != .locked

        VStack(spacing: 8) {
            Button {
                if isInteractive { tapEpisode(episode) }
            } label: {
                EpisodeNodeView(episode: episode, state: state, appeared: appeared, index: idx)
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(!isInteractive)

            Text("CH. \(episode.chapter)")
                .font(EcilyDesign.Fonts.display(9, weight: .black))
                .foregroundStyle(episode.accentColor.opacity(state == .locked ? 0.30 : 0.65))
                .tracking(2.0)

            Text(episode.title)
                .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                .foregroundStyle(state == .locked
                                 ? textSecondary.opacity(0.40)
                                 : textPrimary)
                .multilineTextAlignment(.center)
                .frame(width: 130)
                .lineLimit(2)

            if state != .locked {
                Text(episode.lessonName)
                    .font(EcilyDesign.Fonts.display(11, weight: .medium))
                    .foregroundStyle(state == .completed
                                     ? EcilyDesign.Colors.wallStreetGreen
                                     : episode.accentColor.opacity(0.70))
                    .multilineTextAlignment(.center)
                    .frame(width: 130)

                // Time estimate + one-line teaser
                let teaser = nodeTeaser(for: episode)
                if !teaser.isEmpty {
                    Text(teaser)
                        .font(EcilyDesign.Fonts.display(11, weight: .medium))
                        .foregroundStyle(textSecondary.opacity(0.60))
                        .multilineTextAlignment(.center)
                        .frame(width: 130)
                        .lineLimit(2)
                }

                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(EcilyDesign.Fonts.sans(9, weight: .semibold))
                    Text(timeEstimate(for: episode))
                        .font(EcilyDesign.Fonts.display(10, weight: .medium))
                }
                .foregroundStyle(textSecondary.opacity(0.45))
            }
        }
    }

    @ViewBuilder
    private func finaleLabel(episode: BudgetEpisode) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "star.fill")
                .font(EcilyDesign.Fonts.sans(10, weight: .black))
            Text("SEASON FINALE")
                .font(EcilyDesign.Fonts.display(11, weight: .black))
                .tracking(2.0)
        }
        .foregroundStyle(episode.accentColor)
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(episode.accentColor.opacity(isDark ? 0.14 : 0.10))
                .overlay(Capsule().stroke(episode.accentColor.opacity(0.35), lineWidth: 1))
        )
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.5), value: appeared)
    }

    // MARK: - Lesson Cover

    @ViewBuilder
    private var lessonCover: some View {
        if let ep = selectedEpisode {
            BudgetCityEpisodeView(
                episode: ep,
                personalizedContent: groq.content(for: ep.id),
                user: userVM.user,
                cash: storyStore.cash,
                savings: storyStore.savings,
                memory: memory,
                onComplete: { xp, coins, correct, quality in
                    // Apply economics only now — after the final correct result (or final wrong on no-retry).
                    // This prevents the completedEpisodes guard from blocking the correct delta
                    // when a teen gets a wrong answer first and then retries successfully.
                    storyStore.applyOutcome(episodeID: ep.id, correct: correct, quality: quality)
                    Task {
                        await userVM.markLessonComplete(lessonID: ep.id, worldID: "budget_city", xp: xp, coins: coins)
                        groq.notifyLessonComplete(lessonTitle: ep.title, buildingName: ep.title, won: correct)
                    }
                    withAnimation(.spring(response: 0.75, dampingFraction: 0.88)) {
                        displayedCash    = storyStore.cash
                        displayedSavings = storyStore.savings
                    }
                    cashFlashing = true
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(900))
                        cashFlashing = false
                    }
                },
                onDecision: { _, _ in
                    // Prefetch next episode's personalized content — no state mutation here.
                    if let next = nextEpisode(after: ep) {
                        Task { await groq.generatePersonalizedEpisode(next, user: userVM.user,
                                                                      cash: storyStore.cash,
                                                                      savings: storyStore.savings) }
                    }
                }
            )
            .environmentObject(userVM)
            .environmentObject(groq)
        }
    }

    // MARK: - Actions

    private func tapEpisode(_ episode: BudgetEpisode) {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        selectedEpisode = episode
        if let user = userVM.user, groq.content(for: episode.id) == nil {
            Task { await groq.generatePersonalizedEpisode(episode, user: user,
                                                          cash: storyStore.cash,
                                                          savings: storyStore.savings) }
        }
        showLesson = true
    }

    private func onViewAppear() {
        if !hasSeenIntro {
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(300))
                showIntro = true
            }
        }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.1)) {
            appeared = true
        }
        withAnimation(.spring(response: 0.75, dampingFraction: 0.88).delay(0.3)) {
            displayedCash    = storyStore.cash
            displayedSavings = storyStore.savings
        }
        Task {
            await groq.preFetchBudgetCity(store: storyStore, user: userVM.user)
        }
    }

    private func nextEpisode(after episode: BudgetEpisode) -> BudgetEpisode? {
        guard let idx = BudgetStory.episodes.firstIndex(where: { $0.id == episode.id }),
              idx + 1 < BudgetStory.episodes.count else { return nil }
        return BudgetStory.episodes[idx + 1]
    }

    // MARK: - Halfway Badge

    private var halfwayBadge: some View {
        HStack(spacing: 10) {
            Rectangle()
                .fill(EcilyDesign.Colors.gold.opacity(0.35))
                .frame(height: 1)
            HStack(spacing: 5) {
                Image(systemName: "flag.fill")
                    .font(EcilyDesign.Fonts.sans(9, weight: .black))
                Text("HALFWAY THERE")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .tracking(2.0)
            }
            .foregroundStyle(EcilyDesign.Colors.gold)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(EcilyDesign.Colors.gold.opacity(isDark ? 0.12 : 0.08))
                    .overlay(Capsule().stroke(EcilyDesign.Colors.gold.opacity(0.30), lineWidth: 1))
            )
            Rectangle()
                .fill(EcilyDesign.Colors.gold.opacity(0.35))
                .frame(height: 1)
        }
        .padding(.horizontal, 24)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.35), value: appeared)
    }

    // MARK: - Season Complete Section

    private var seasonCompleteSection: some View {
        let correct = storyStore.choiceLog.values.filter { $0 }.count
        let total   = storyStore.choiceLog.count

        return VStack(spacing: 20) {
            SeasonCompleteCard(
                identity: storyStore.identity,
                moneyIQ: storyStore.moneyIQ,
                correct: correct,
                total: max(1, total)
            )
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)
            .animation(.spring(response: 0.55, dampingFraction: 0.82).delay(0.3), value: appeared)

            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                let card = SeasonCompleteCard(
                    identity: storyStore.identity,
                    moneyIQ: storyStore.moneyIQ,
                    correct: correct,
                    total: max(1, total)
                )
                Task { @MainActor in
                    shareImage = renderCardToImage(card)
                    showShareSheet = true
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "square.and.arrow.up")
                        .font(EcilyDesign.Fonts.sans(15, weight: .bold))
                    Text("SHARE YOUR RESULTS")
                        .font(EcilyDesign.Fonts.display(14, weight: .black))
                        .tracking(1.5)
                }
                .foregroundColor(.black)
                .padding(.horizontal, 36).padding(.vertical, 16)
                .frame(maxWidth: .infinity)
                .background(
                    Capsule()
                        .fill(storyStore.identity.color)
                        .shadow(color: storyStore.identity.color.opacity(0.40), radius: 18, y: 6)
                )
            }
            .buttonStyle(PressableButtonStyle())
            .opacity(appeared ? 1 : 0)
            .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.45), value: appeared)
        }
    }
}

