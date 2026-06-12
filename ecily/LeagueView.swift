// LeagueView.swift
// ecily — Social hub: leaderboard, challenges, friends

import SwiftUI
import FirebaseFirestore

// MARK: - Root

struct LeagueView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme

    @State private var selectedTab: LeagueTab = .leaderboard
    @State private var showCreateChallenge = false
    @State private var showAddFriend = false
    @Namespace private var tabNS

    private var isDark: Bool { colorScheme == .dark }

    enum LeagueTab: String, CaseIterable {
        case leaderboard = "LEADERBOARD"
        case leagues     = "LEAGUES"
        case challenges  = "CHALLENGES"
        case friends     = "FRIENDS"
    }

    var body: some View {
        ZStack(alignment: .top) {
            background.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                tabBar
                    .padding(.top, 4)

                ZStack {
                    switch selectedTab {
                    case .leaderboard:
                        LeaderboardTab()
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .offset(y: 8)),
                                removal: .opacity
                            ))
                    case .leagues:
                        LeaguesTab()
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .offset(y: 8)),
                                removal: .opacity
                            ))
                    case .challenges:
                        ChallengesTab(showCreate: $showCreateChallenge)
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .offset(y: 8)),
                                removal: .opacity
                            ))
                    case .friends:
                        FriendsTab(showAddFriend: $showAddFriend)
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .offset(y: 8)),
                                removal: .opacity
                            ))
                    }
                }
                .animation(EcilyMotion.toggle, value: selectedTab)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .sheet(isPresented: $showCreateChallenge) {
            CreateChallengeSheet()
                .environmentObject(userVM)
                .environmentObject(socialService)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
        .sheet(isPresented: $showAddFriend) {
            AddFriendSheet()
                .environmentObject(userVM)
                .environmentObject(socialService)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
        .onAppear {
            guard let user = userVM.user, let uid = user.id else { return }
            socialService.bootstrap(uid: uid)
            Task {
                await socialService.loadFriends(friendIDs: user.friendIDs, blockedUIDs: user.blockedUIDs)
                await socialService.refreshLeaderboard(currentUID: uid, blockedUIDs: user.blockedUIDs)
            }
        }
    }

    // MARK: - Subviews

    private var background: some View {
        ZStack {
            isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase
            // Subtle gradient top accent
            LinearGradient(
                colors: [EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.12 : 0.06), .clear],
                startPoint: .top, endPoint: .center
            )
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("COMPETE")
                    .font(EcilyDesign.Fonts.display(22, weight: .black))
                    .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                    .tracking(2)
                Text("Climb the board. Earn the bragging rights.")
                    .font(EcilyDesign.Fonts.display(11, weight: .medium))
                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.8))
            }
            Spacer()
            // Badge for pending challenges/requests
            if socialService.pendingCount > 0 {
                ZStack {
                    Circle()
                        .fill(EcilyDesign.Colors.error)
                        .frame(width: 24, height: 24)
                    Text("\(socialService.pendingCount)")
                        .font(EcilyDesign.Fonts.display(11, weight: .black))
                        .foregroundStyle(.white)
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 12)
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(LeagueTab.allCases, id: \.self) { tab in
                let isSelected = selectedTab == tab
                Button {
                    withAnimation(EcilyMotion.toggle) {
                        selectedTab = tab
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    VStack(spacing: 6) {
                        HStack(spacing: 4) {
                            Text(tab.rawValue)
                                .font(EcilyDesign.Fonts.display(10, weight: .black))
                                .foregroundStyle(isSelected
                                    ? EcilyDesign.Colors.wallStreetGreen
                                    : (EcilyDesign.Colors.adaptiveTextTertiary(colorScheme))
                                )
                                .tracking(0.6)
                            // Badge dots
                            if tab == .challenges && socialService.pendingChallenges.count > 0 {
                                Circle()
                                    .fill(EcilyDesign.Colors.error)
                                    .frame(width: 5, height: 5)
                            }
                            if tab == .leagues && socialService.myLeagues.contains(where: { $0.status == .active }) {
                                Circle()
                                    .fill(EcilyDesign.Colors.gold)
                                    .frame(width: 5, height: 5)
                            }
                            if tab == .friends && socialService.pendingRequests.count > 0 {
                                Circle()
                                    .fill(EcilyDesign.Colors.xpBlue)
                                    .frame(width: 5, height: 5)
                            }
                        }
                        ZStack {
                            Capsule()
                                .fill(Color.clear)
                                .frame(height: 2)
                            if isSelected {
                                Capsule()
                                    .fill(EcilyDesign.Colors.wallStreetGreen)
                                    .frame(height: 2)
                                    .matchedGeometryEffect(id: "tabIndicator", in: tabNS)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
            }
        }
        .padding(.horizontal, 20)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(EcilyDesign.Colors.adaptiveBorder(colorScheme))
                .frame(height: 1)
        }
    }
}

// MARK: - Leaderboard Tab

private struct LeaderboardTab: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @Environment(\.colorScheme) private var colorScheme
    @State private var appeared = false
    @State private var showOptIn = false

    private var isDark: Bool { colorScheme == .dark }
    private var user: EcilyUser? { userVM.user }
    private var myEntry: LeaderboardEntry? { socialService.leaderboard.first { $0.isCurrentUser } }
    private var myRank: Int { myEntry?.rank ?? 0 }

    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 0) {
                // Your rank hero — always first
                if let entry = myEntry {
                    myRankHero(entry: entry)
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 12)
                        .animation(EcilyMotion.flow.delay(0.05), value: appeared)
                } else {
                    optInCard
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 12)
                        .animation(EcilyMotion.flow.delay(0.05), value: appeared)
                }

                // Podium (top 3)
                if socialService.leaderboard.count >= 3 {
                    podiumRow
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                        .opacity(appeared ? 1 : 0)
                        .animation(EcilyMotion.transition.delay(0.1), value: appeared)
                }

                // Section header
                HStack {
                    Text("FULL RANKINGS")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.adaptiveTextTertiary(colorScheme))
                        .tracking(2)
                    Spacer()
                    Text("\(socialService.leaderboard.count) traders")
                        .font(EcilyDesign.Fonts.display(10, weight: .medium))
                        .foregroundStyle(isDark ? Color.white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25))
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 8)

                // All entries
                ForEach(Array(socialService.leaderboard.enumerated()), id: \.element.id) { idx, entry in
                    LeaderboardRow(entry: entry, isDark: isDark)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 6)
                        .animation(
                            EcilyMotion.flow
                                .delay(0.12 + Double(min(idx, 8)) * 0.04),
                            value: appeared
                        )
                }

                Spacer(minLength: 120)
            }
        }
        .refreshable { await socialService.refreshLeaderboard(currentUID: user?.id ?? "", blockedUIDs: user?.blockedUIDs ?? []) }
        .onAppear {
            withAnimation { appeared = true }
        }
        .sheet(isPresented: $showOptIn) {
            JoinLeagueSheet()
                .environmentObject(userVM)
                .environmentObject(socialService)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
    }

    // MARK: - My Rank Hero

    private func myRankHero(entry: LeaderboardEntry) -> some View {
        VStack(spacing: 12) {
            HStack(alignment: .center, spacing: 16) {
                // Rank badge
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(rankGradient(rank: entry.rank))
                        .frame(width: 56, height: 56)
                    Group {
                        if entry.rank == 1 {
                            Image(systemName: "trophy.fill").font(EcilyDesign.Fonts.sans(24, weight: .regular))
                        } else if entry.rank == 2 || entry.rank == 3 {
                            Image(systemName: "medal.fill").font(EcilyDesign.Fonts.sans(24, weight: .regular))
                        } else {
                            Text("#\(entry.rank)").font(EcilyDesign.Fonts.display(18, weight: .black))
                        }
                    }
                    .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("YOUR RANK")
                        .font(EcilyDesign.Fonts.display(9, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.8))
                        .tracking(1.5)
                    Text(entry.rank <= 3 ? "You're running this league" : "On your way up")
                        .font(EcilyDesign.Fonts.display(16, weight: .bold))
                        .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                    Text(entry.returnText)
                        .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                        .foregroundStyle(entry.returnColor)
                }

                Spacer()

                // Coins reward preview
                if entry.rewardCoins > 0 {
                    VStack(spacing: 3) {
                        Image(systemName: "circle.fill")
                            .font(EcilyDesign.Fonts.display(14, weight: .black))
                            .foregroundStyle(EcilyDesign.Colors.gold)
                        Text("+\(entry.rewardCoins)")
                            .font(EcilyDesign.Fonts.display(11, weight: .black))
                            .foregroundStyle(EcilyDesign.Colors.gold)
                        Text("weekly")
                            .font(EcilyDesign.Fonts.display(9, weight: .medium))
                            .foregroundStyle(EcilyDesign.Colors.gold.opacity(0.6))
                    }
                }
            }

            // How far to next rank
            if let nextEntry = socialService.leaderboard.first(where: { $0.rank == entry.rank - 1 }) {
                let gap = nextEntry.returnPct - entry.returnPct
                HStack(spacing: 8) {
                    Image(systemName: "arrow.up.right")
                        .font(EcilyDesign.Fonts.display(10, weight: .bold))
                    Text(String(format: "+%.2f%% to pass @%@", gap, nextEntry.username))
                        .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                }
                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.8))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isDark ? Color(hex: "#0F1A12") : Color(hex: "#F0FBF3"))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.30 : 0.20), lineWidth: 1)
                )
                .shadow(color: EcilyDesign.Colors.wallStreetGreen.opacity(0.08), radius: 16, y: 4)
        )
    }

    private var optInCard: some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            showOptIn = true
        } label: {
            HStack(spacing: 16) {
                Image(systemName: "trophy.fill")
                    .font(EcilyDesign.Fonts.display(22, weight: .bold))
                    .foregroundStyle(EcilyDesign.Colors.gold)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Get on the board")
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                    Text("See where you stack up. Finish high, pocket coins.")
                        .font(EcilyDesign.Fonts.display(12, weight: .regular))
                        .foregroundStyle(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundStyle(EcilyDesign.Colors.gold.opacity(0.6))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isDark ? Color(hex: "#1A1500") : Color(hex: "#FDFAF0"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(EcilyDesign.Colors.gold.opacity(0.30), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    // MARK: - Podium

    private var podiumRow: some View {
        let top3 = Array(socialService.leaderboard.prefix(3))
        return HStack(alignment: .bottom, spacing: 8) {
            if top3.count > 1 { podiumCard(top3[1], height: 80) }  // #2 left
            if top3.count > 0 { podiumCard(top3[0], height: 100) } // #1 center
            if top3.count > 2 { podiumCard(top3[2], height: 64) }  // #3 right
        }
    }

    private func podiumCard(_ entry: LeaderboardEntry, height: CGFloat) -> some View {
        VStack(spacing: 6) {
            Image(systemName: entry.rank == 1 ? "trophy.fill" : "medal.fill")
                .font(EcilyDesign.Fonts.sans(entry.rank == 1 ? 26 : 20, weight: .bold))
                .foregroundStyle(rankColor(rank: entry.rank))
            Text("@\(entry.username)")
                .font(EcilyDesign.Fonts.display(10, weight: .bold))
                .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                .lineLimit(1)
                .truncationMode(.tail)
            Text(entry.returnText)
                .font(EcilyDesign.Fonts.display(10, weight: .black))
                .foregroundStyle(entry.returnColor)
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(rankGradient(rank: entry.rank).opacity(0.25))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(rankColor(rank: entry.rank).opacity(0.3), lineWidth: 1)
                )
                .frame(maxWidth: .infinity)
                .frame(height: height)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Helpers

    private func rankGradient(rank: Int) -> LinearGradient {
        let colors: [Color]
        switch rank {
        case 1:  colors = [EcilyDesign.Colors.gold, Color(hex: "#FF8C00")]
        case 2:  colors = [Color(hex: "#C0C0C0"), Color(hex: "#808080")]
        case 3:  colors = [Color(hex: "#CD7F32"), Color(hex: "#8B4513")]
        default: colors = [EcilyDesign.Colors.wallStreetGreen, EcilyDesign.Colors.wallStreetGreen.opacity(0.6)]
        }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private func rankColor(rank: Int) -> Color {
        switch rank {
        case 1: return EcilyDesign.Colors.gold
        case 2: return Color(hex: "#C0C0C0")
        case 3: return Color(hex: "#CD7F32")
        default: return EcilyDesign.Colors.wallStreetGreen
        }
    }
}

// MARK: - Leaderboard Row

private struct LeaderboardRow: View {
    let entry: LeaderboardEntry
    let isDark: Bool
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @State private var showReportReasons = false
    @State private var showBlockConfirm = false

    // Report reasons surfaced in the confirmation dialog (rules cap at 100 chars)
    private static let reportReasons = [
        "Inappropriate name", "Harassment", "Cheating", "Something else"
    ]

    var body: some View {
        HStack(spacing: 12) {
            // Rank
            Group {
                if entry.rank <= 3 {
                    Image(systemName: entry.rank == 1 ? "trophy.fill" : "medal.fill")
                        .font(EcilyDesign.Fonts.sans(16, weight: .bold))
                        .foregroundStyle(rankColor)
                } else {
                    Text("\(entry.rank)")
                        .font(EcilyDesign.Typography.label(.black))
                        .foregroundStyle(EcilyDesign.Colors.adaptiveTextTertiary(colorScheme))
                }
            }
            .frame(width: 32)

            // Avatar circle
            ZStack {
                Circle()
                    .fill(entry.isCurrentUser
                        ? EcilyDesign.Colors.wallStreetGreen.opacity(0.20)
                        : (isDark ? Color.white.opacity(0.07) : Color(hex: "#1A1A1A").opacity(0.06))
                    )
                Text(String(entry.displayName.prefix(1)).uppercased())
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundStyle(entry.isCurrentUser
                        ? EcilyDesign.Colors.wallStreetGreen
                        : (EcilyDesign.Colors.adaptiveTextSecondary(colorScheme))
                    )
            }
            .frame(width: 36, height: 36)

            // Name
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(entry.isCurrentUser ? "You" : entry.displayName)
                        .font(EcilyDesign.Fonts.display(14, weight: entry.isCurrentUser ? .black : .semibold))
                        .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                    if entry.isCurrentUser {
                        Text("YOU")
                            .font(EcilyDesign.Fonts.display(8, weight: .black))
                            .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.15)))
                            .tracking(0.8)
                    }
                }
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(EcilyDesign.Fonts.display(9))
                        .foregroundStyle(EcilyDesign.Colors.streakFire)
                    Text("\(entry.streak)d  ·  Lvl \(entry.level)")
                        .font(EcilyDesign.Fonts.display(10, weight: .medium))
                        .foregroundStyle(EcilyDesign.Colors.adaptiveTextTertiary(colorScheme))
                }
            }

            Spacer()

            // Return
            Text(entry.returnText)
                .font(EcilyDesign.Fonts.display(14, weight: .black))
                .foregroundStyle(entry.returnColor)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(entry.isCurrentUser
            ? EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.06 : 0.04)
            : Color.clear
        )
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.04))
                .frame(height: 1)
                .padding(.leading, 72)
        }
        .contextMenu {
            if !entry.isCurrentUser {
                Button {
                    showReportReasons = true
                } label: {
                    Label("Report", systemImage: "flag")
                }
                Button(role: .destructive) {
                    showBlockConfirm = true
                } label: {
                    Label("Block", systemImage: "hand.raised")
                }
            }
        }
        .confirmationDialog(
            "Report @\(entry.username)",
            isPresented: $showReportReasons,
            titleVisibility: .visible
        ) {
            ForEach(Self.reportReasons, id: \.self) { reason in
                Button(reason) { submitReport(reason: reason) }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Tell us what happened. We look at every report.")
        }
        .confirmationDialog(
            "Block @\(entry.username)?",
            isPresented: $showBlockConfirm,
            titleVisibility: .visible
        ) {
            Button("Block", role: .destructive) { blockUser() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("They disappear from your leaderboard and friends. They won't know.")
        }
    }

    private func submitReport(reason: String) {
        guard let myUID = userVM.user?.id else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        Task {
            try? await socialService.reportUser(
                reporterUID: myUID,
                reportedUID: entry.id,
                reportedUsername: entry.username,
                reason: reason,
                context: "Reported from the leaderboard"
            )
        }
    }

    private func blockUser() {
        guard let myUID = userVM.user?.id else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        // Keep the local model in sync so the next refresh stays filtered
        userVM.user?.blockedUIDs.append(entry.id)
        socialService.leaderboard.removeAll { $0.id == entry.id }
        socialService.friends.removeAll { $0.id == entry.id }
        Task {
            try? await socialService.blockUser(currentUID: myUID, blockedUID: entry.id)
        }
    }

    private var rankColor: Color {
        switch entry.rank {
        case 1: return EcilyDesign.Colors.gold
        case 2: return Color(hex: "#C0C0C0")
        case 3: return Color(hex: "#CD7F32")
        default: return EcilyDesign.Colors.wallStreetGreen
        }
    }
}

// MARK: - Challenges Tab

private struct ChallengesTab: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @Binding var showCreate: Bool
    @State private var appeared = false
    @State private var selectedChallenge: StockChallenge? = nil

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 0) {

                // Weekly challenges — fresh every Monday
                WeeklyChallengesSection()
                    .padding(.top, 16)
                    .opacity(appeared ? 1 : 0)
                    .animation(EcilyMotion.flow.delay(0.02), value: appeared)

                // Create button
                createButton
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .opacity(appeared ? 1 : 0)
                    .animation(EcilyMotion.flow.delay(0.04), value: appeared)

                // Pending invites
                if !socialService.pendingChallenges.isEmpty {
                    sectionHeader("INCOMING CHALLENGES", count: socialService.pendingChallenges.count)
                    ForEach(Array(socialService.pendingChallenges.enumerated()), id: \.element.id) { idx, challenge in
                        PendingChallengeCard(challenge: challenge, isDark: isDark)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 10)
                            .opacity(appeared ? 1 : 0)
                            .animation(EcilyMotion.flow.delay(0.06 + Double(idx) * 0.04), value: appeared)
                    }
                }

                // Active
                if !socialService.activeChallenges.isEmpty {
                    sectionHeader("LIVE", count: socialService.activeChallenges.count)
                    ForEach(Array(socialService.activeChallenges.enumerated()), id: \.element.id) { idx, challenge in
                        ActiveChallengeCard(challenge: challenge, isDark: isDark)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 10)
                            .opacity(appeared ? 1 : 0)
                            .animation(EcilyMotion.flow.delay(0.1 + Double(idx) * 0.04), value: appeared)
                            .onTapGesture { selectedChallenge = challenge }
                    }
                }

                // Completed
                if !socialService.completedChallenges.isEmpty {
                    sectionHeader("COMPLETED", count: nil)
                    ForEach(Array(socialService.completedChallenges.prefix(5).enumerated()), id: \.element.id) { idx, challenge in
                        CompletedChallengeRow(challenge: challenge, isDark: isDark)
                            .padding(.horizontal, 20)
                            .opacity(appeared ? 1 : 0)
                            .animation(EcilyMotion.flow.delay(0.14 + Double(idx) * 0.04), value: appeared)
                    }
                }

                if socialService.activeChallenges.isEmpty
                    && socialService.pendingChallenges.isEmpty
                    && socialService.completedChallenges.isEmpty {
                    emptyChallenges
                        .padding(.top, 40)
                        .opacity(appeared ? 1 : 0)
                        .animation(EcilyMotion.transition.delay(0.1), value: appeared)
                }

                Spacer(minLength: 120)
            }
        }
        .sheet(item: $selectedChallenge) { challenge in
            ChallengeDetailSheet(challenge: challenge)
                .environmentObject(userVM)
                .environmentObject(socialService)
                .environmentObject(stockService)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
        .onAppear { withAnimation { appeared = true } }
    }

    private var createButton: some View {
        Button { showCreate = true; UIImpactFeedbackGenerator(style: .medium).impactOccurred() } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.15))
                        .frame(width: 40, height: 40)
                    Image(systemName: "bolt.fill")
                        .font(EcilyDesign.Fonts.display(16, weight: .bold))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("CHALLENGE A FRIEND")
                        .font(EcilyDesign.Fonts.display(12, weight: .black))
                        .foregroundStyle(textPrimary)
                        .tracking(0.8)
                    Text("Pick an amount. Set a time. May the best trader win.")
                        .font(EcilyDesign.Fonts.display(11, weight: .regular))
                        .foregroundStyle(textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(EcilyDesign.Fonts.display(12, weight: .bold))
                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.5))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isDark ? Color(hex: "#0F1A12") : Color(hex: "#F0FBF3"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.25), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func sectionHeader(_ title: String, count: Int?) -> some View {
        HStack {
            Text(title)
                .font(EcilyDesign.Fonts.display(10, weight: .black))
                .foregroundStyle(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                .tracking(2)
            if let count {
                Text("\(count)")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen))
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 10)
    }

    private var emptyChallenges: some View {
        VStack(spacing: 14) {
            Image(systemName: "bolt.slash.fill")
                .font(EcilyDesign.Fonts.display(36))
                .foregroundStyle(isDark ? Color.white.opacity(0.15) : Color(hex: "#1A1A1A").opacity(0.15))
            Text("No challenges going")
                .font(EcilyDesign.Fonts.display(15, weight: .bold))
                .foregroundStyle(textPrimary)
            Text("Call out a friend and settle who's actually better.")
                .font(EcilyDesign.Fonts.display(12, weight: .regular))
                .foregroundStyle(textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 40)
    }
}

// MARK: - Pending Challenge Card

private struct PendingChallengeCard: View {
    let challenge: StockChallenge
    let isDark: Bool
    @EnvironmentObject private var socialService: SocialService
    @EnvironmentObject private var userVM: UserViewModel
    @State private var isActing = false

    private var textPrimary: Color { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 10) {
                // Challenger avatar
                ZStack {
                    Circle()
                        .fill(EcilyDesign.Colors.xpBlue.opacity(0.20))
                    Text(String(challenge.creatorName.prefix(1)).uppercased())
                        .font(EcilyDesign.Fonts.display(16, weight: .bold))
                        .foregroundStyle(EcilyDesign.Colors.xpBlue)
                }
                .frame(width: 42, height: 42)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("@\(challenge.creatorUsername)")
                            .font(EcilyDesign.Fonts.display(14, weight: .black))
                            .foregroundStyle(textPrimary)
                        Text("challenged you")
                            .font(EcilyDesign.Fonts.display(12, weight: .medium))
                            .foregroundStyle(textSecondary)
                    }
                    Text("$\(Int(challenge.startingAmount)) each · \(challenge.displayDuration)")
                        .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                }
                Spacer()
            }

            if let msg = challenge.message, !msg.isEmpty {
                HStack {
                    Image(systemName: "quote.opening")
                        .font(EcilyDesign.Fonts.display(10))
                        .foregroundStyle(textSecondary)
                    Text(msg)
                        .font(EcilyDesign.Fonts.display(12, weight: .medium))
                        .foregroundStyle(textSecondary)
                        .italic()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 10) {
                Button {
                    guard !isActing else { return }
                    isActing = true
                    Task {
                        try? await socialService.declineChallenge(challenge)
                        isActing = false
                    }
                } label: {
                    Text("DECLINE")
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundStyle(textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(isDark ? Color.white.opacity(0.12) : EcilyDesign.Colors.lightBorder, lineWidth: 1)
                        )
                }

                Button {
                    guard !isActing else { return }
                    isActing = true
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    Task {
                        try? await socialService.acceptChallenge(challenge)
                        isActing = false
                    }
                } label: {
                    ZStack {
                        if isActing {
                            ProgressView().tint(.white)
                        } else {
                            Text("ACCEPT")
                                .font(EcilyDesign.Fonts.display(12, weight: .black))
                                .foregroundStyle(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(EcilyDesign.Colors.wallStreetGreen)
                    )
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isDark ? Color(hex: "#111820") : Color(hex: "#F3F8FF"))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(EcilyDesign.Colors.xpBlue.opacity(0.25), lineWidth: 1)
                )
        )
    }
}

// MARK: - Active Challenge Card

private struct ActiveChallengeCard: View {
    let challenge: StockChallenge
    let isDark: Bool
    @EnvironmentObject private var userVM: UserViewModel

    private var uid: String { userVM.user?.id ?? "" }
    private var isCreator: Bool { challenge.creatorID == uid }
    private var myReturn: Double { isCreator ? challenge.creatorReturnPct : challenge.opponentReturnPct }
    private var theirReturn: Double { isCreator ? challenge.opponentReturnPct : challenge.creatorReturnPct }
    private var opponentName: String { isCreator ? challenge.opponentUsername : challenge.creatorUsername }
    private var iAmWinning: Bool { myReturn >= theirReturn }
    private var gap: Double { abs(myReturn - theirReturn) }
    private var textPrimary: Color { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        VStack(spacing: 14) {
            // Header row
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("vs @\(opponentName)")
                        .font(EcilyDesign.Fonts.display(14, weight: .black))
                        .foregroundStyle(textPrimary)
                    Text("$\(Int(challenge.startingAmount)) · \(challenge.timeRemainingText)")
                        .font(EcilyDesign.Fonts.display(11, weight: .medium))
                        .foregroundStyle(textSecondary)
                }
                Spacer()
                // Live indicator
                HStack(spacing: 5) {
                    Circle()
                        .fill(EcilyDesign.Colors.wallStreetGreen)
                        .frame(width: 6, height: 6)
                    Text("LIVE")
                        .font(EcilyDesign.Fonts.display(9, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        .tracking(1)
                }
            }

            // Return comparison bar
            VStack(spacing: 6) {
                HStack {
                    Text(String(format: "%@%.2f%%", myReturn >= 0 ? "+" : "", myReturn))
                        .font(EcilyDesign.Fonts.display(18, weight: .black))
                        .foregroundStyle(myReturn >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                    Spacer()
                    Text(String(format: "%@%.2f%%", theirReturn >= 0 ? "+" : "", theirReturn))
                        .font(EcilyDesign.Fonts.display(18, weight: .black))
                        .foregroundStyle(theirReturn >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                }

                // Visual bar
                GeometryReader { geo in
                    let total = max(abs(myReturn) + abs(theirReturn), 0.01)
                    let myFrac = CGFloat(abs(myReturn) / total)
                    HStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(iAmWinning ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error.opacity(0.6))
                            .frame(width: geo.size.width * myFrac)
                        Spacer(minLength: 0)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(!iAmWinning ? EcilyDesign.Colors.error : EcilyDesign.Colors.error.opacity(0.4))
                            .frame(width: geo.size.width * (1 - myFrac))
                    }
                    .frame(height: 6)
                }
                .frame(height: 6)

                HStack {
                    Text("You")
                        .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                        .foregroundStyle(textSecondary)
                    Spacer()
                    // Status pill
                    Text(iAmWinning
                         ? String(format: "WINNING +%.2f%%", gap)
                         : String(format: "LOSING %.2f%%", gap)
                    )
                    .font(EcilyDesign.Fonts.display(9, weight: .black))
                    .foregroundStyle(iAmWinning ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(iAmWinning
                                ? EcilyDesign.Colors.wallStreetGreen.opacity(0.12)
                                : EcilyDesign.Colors.error.opacity(0.12)
                            )
                    )
                    Spacer()
                    Text("@\(opponentName)")
                        .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                        .foregroundStyle(textSecondary)
                }
            }

            // Tap hint
            HStack(spacing: 4) {
                Image(systemName: "hand.tap.fill")
                    .font(EcilyDesign.Fonts.display(9))
                Text("Tap to trade in this challenge")
                    .font(EcilyDesign.Fonts.display(10, weight: .medium))
            }
            .foregroundStyle(textSecondary.opacity(0.6))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isDark ? Color(hex: "#0D1A0F") : Color(hex: "#F0FBF3"))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(
                            iAmWinning
                                ? EcilyDesign.Colors.wallStreetGreen.opacity(0.25)
                                : EcilyDesign.Colors.error.opacity(0.20),
                            lineWidth: 1
                        )
                )
        )
    }
}

// MARK: - Completed Challenge Row

private struct CompletedChallengeRow: View {
    let challenge: StockChallenge
    let isDark: Bool
    @EnvironmentObject private var userVM: UserViewModel

    private var uid: String { userVM.user?.id ?? "" }
    private var isCreator: Bool { challenge.creatorID == uid }
    private var iWon: Bool { challenge.winnerID == uid }
    private var opponentName: String { isCreator ? challenge.opponentUsername : challenge.creatorUsername }
    private var myReturn: Double { isCreator ? challenge.creatorReturnPct : challenge.opponentReturnPct }
    private var textSecondary: Color { isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iWon ? "trophy.fill" : "xmark.circle.fill")
                .font(EcilyDesign.Fonts.display(20, weight: .bold))
                .foregroundStyle(iWon ? EcilyDesign.Colors.gold : EcilyDesign.Colors.error)
            VStack(alignment: .leading, spacing: 2) {
                Text("vs @\(opponentName)")
                    .font(EcilyDesign.Fonts.display(13, weight: .bold))
                    .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                Text(iWon ? "You won this one" : "They got you this time")
                    .font(EcilyDesign.Fonts.display(11, weight: .regular))
                    .foregroundStyle(textSecondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(String(format: "%@%.2f%%", myReturn >= 0 ? "+" : "", myReturn))
                    .font(EcilyDesign.Fonts.display(13, weight: .black))
                    .foregroundStyle(myReturn >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                Text("\(challenge.displayDuration)")
                    .font(EcilyDesign.Fonts.display(10, weight: .medium))
                    .foregroundStyle(textSecondary)
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.04))
                .frame(height: 1)
        }
    }
}

// MARK: - Friends Tab

private struct FriendsTab: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @Environment(\.colorScheme) private var colorScheme
    @Binding var showAddFriend: Bool
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 0) {

                // Add friend button
                Button {
                    showAddFriend = true
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "person.badge.plus.fill")
                            .font(EcilyDesign.Fonts.display(18, weight: .semibold))
                            .foregroundStyle(EcilyDesign.Colors.xpBlue)
                        Text("ADD A FRIEND")
                            .font(EcilyDesign.Fonts.display(12, weight: .black))
                            .foregroundStyle(textPrimary)
                            .tracking(0.8)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                            .foregroundStyle(EcilyDesign.Colors.xpBlue.opacity(0.5))
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(isDark ? Color(hex: "#111820") : Color(hex: "#F3F8FF"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(EcilyDesign.Colors.xpBlue.opacity(0.22), lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .opacity(appeared ? 1 : 0)
                .animation(EcilyMotion.flow.delay(0.04), value: appeared)

                // Pending requests
                if !socialService.pendingRequests.isEmpty {
                    sectionHeader("FRIEND REQUESTS")
                    ForEach(Array(socialService.pendingRequests.enumerated()), id: \.element.id) { idx, req in
                        FriendRequestRow(request: req, isDark: isDark)
                            .padding(.horizontal, 20)
                            .opacity(appeared ? 1 : 0)
                            .animation(EcilyMotion.flow.delay(0.06 + Double(idx) * 0.04), value: appeared)
                    }
                }

                // Friends ranked by return
                if !socialService.friends.isEmpty {
                    sectionHeader("YOUR FRIENDS  (\(socialService.friends.count))")
                    ForEach(Array(socialService.friends.enumerated()), id: \.element.id) { idx, friend in
                        FriendRow(friend: friend, isDark: isDark)
                            .padding(.horizontal, 20)
                            .opacity(appeared ? 1 : 0)
                            .animation(EcilyMotion.flow.delay(0.1 + Double(min(idx, 8)) * 0.04), value: appeared)
                    }
                } else if socialService.pendingRequests.isEmpty {
                    emptyFriends
                        .padding(.top, 40)
                        .opacity(appeared ? 1 : 0)
                        .animation(EcilyMotion.transition.delay(0.1), value: appeared)
                }

                Spacer(minLength: 120)
            }
        }
        .onAppear { withAnimation { appeared = true } }
    }

    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(EcilyDesign.Fonts.display(10, weight: .black))
                .foregroundStyle(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                .tracking(2)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 10)
    }

    private var emptyFriends: some View {
        VStack(spacing: 14) {
            Image(systemName: "person.2.slash.fill")
                .font(EcilyDesign.Fonts.display(36))
                .foregroundStyle(isDark ? Color.white.opacity(0.15) : Color(hex: "#1A1A1A").opacity(0.15))
            Text("No friends yet")
                .font(EcilyDesign.Fonts.display(15, weight: .bold))
                .foregroundStyle(textPrimary)
            Text("Add friends to compare returns and challenge them.")
                .font(EcilyDesign.Fonts.display(12, weight: .regular))
                .foregroundStyle(textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 40)
    }
}

// MARK: - Friend Request Row

private struct FriendRequestRow: View {
    let request: FriendRequest
    let isDark: Bool
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @State private var isActing = false

    private var textSecondary: Color { isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(EcilyDesign.Colors.xpBlue.opacity(0.18))
                Text(String(request.displayName.prefix(1)).uppercased())
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundStyle(EcilyDesign.Colors.xpBlue)
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(request.displayName)
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                Text("@\(request.username)")
                    .font(EcilyDesign.Fonts.display(11, weight: .medium))
                    .foregroundStyle(textSecondary)
            }
            Spacer()

            HStack(spacing: 8) {
                Button {
                    guard !isActing, let uid = userVM.user?.id else { return }
                    isActing = true
                    Task {
                        try? await socialService.declineFriendRequest(currentUID: uid, requesterUID: request.id)
                        socialService.pendingRequests.removeAll { $0.id == request.id }
                        isActing = false
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundStyle(textSecondary)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(isDark ? Color.white.opacity(0.08) : EcilyDesign.Colors.lightBorder))
                }
                .accessibilityLabel("Decline friend request")

                Button {
                    guard !isActing, let uid = userVM.user?.id else { return }
                    isActing = true
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    Task {
                        try? await socialService.acceptFriendRequest(currentUID: uid, requesterUID: request.id)
                        socialService.pendingRequests.removeAll { $0.id == request.id }
                        isActing = false
                    }
                } label: {
                    Image(systemName: "checkmark")
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(EcilyDesign.Colors.wallStreetGreen))
                }
                .accessibilityLabel("Accept friend request")
            }
        }
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.04))
                .frame(height: 1)
                .padding(.leading, 52)
        }
    }
}

// MARK: - Friend Row

private struct FriendRow: View {
    let friend: FriendProfile
    let isDark: Bool
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @State private var showChallenge = false

    private var textSecondary: Color { isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isDark ? Color.white.opacity(0.07) : Color(hex: "#1A1A1A").opacity(0.06))
                Text(String(friend.displayName.prefix(1)).uppercased())
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundStyle(EcilyDesign.Colors.adaptiveTextSecondary(colorScheme))
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 3) {
                Text(friend.displayName)
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                HStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                        .font(EcilyDesign.Fonts.display(9))
                        .foregroundStyle(EcilyDesign.Colors.streakFire)
                    Text("\(friend.streak)d  ·  Lvl \(friend.level)")
                        .font(EcilyDesign.Fonts.display(10, weight: .medium))
                        .foregroundStyle(textSecondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(friend.returnText)
                    .font(EcilyDesign.Fonts.display(14, weight: .black))
                    .foregroundStyle(friend.returnColor)
                Button {
                    showChallenge = true
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    Text("CHALLENGE")
                        .font(EcilyDesign.Fonts.display(8, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(
                            Capsule()
                                .fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.12))
                                .overlay(Capsule().stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.25), lineWidth: 0.5))
                        )
                        .tracking(0.5)
                }
            }
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.04))
                .frame(height: 1)
                .padding(.leading, 52)
        }
        .sheet(isPresented: $showChallenge) {
            CreateChallengeSheet(preselectedFriend: friend)
                .environmentObject(userVM)
                .environmentObject(socialService)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
    }
}

// MARK: - Create Challenge Sheet

struct CreateChallengeSheet: View {
    var preselectedFriend: FriendProfile? = nil      // skip step 0 when provided

    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var step: Int = 0                  // 0=pick friend, 1=terms, 2=tips+send
    @State private var searchText = ""
    @State private var searchResult: FriendProfile? = nil
    @State private var selectedFriend: FriendProfile? = nil
    @State private var isSearching = false
    @State private var startingAmount: Double = 1000
    @State private var durationDays: Int = 7
    @State private var challengeMessage = ""
    @State private var isSending = false
    @State private var sent = false
    @State private var tipIndex = 0

    private var isDark: Bool { colorScheme == .dark }
    private let amountOptions: [Double] = [100, 500, 1000, 2500, 5000]
    private let durationOptions: [(label: String, days: Int)] = [
        ("1 DAY", 1), ("3 DAYS", 3), ("1 WEEK", 7), ("2 WEEKS", 14), ("1 MONTH", 30)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase).ignoresSafeArea()

                VStack(spacing: 0) {
                    // Step indicator
                    stepIndicator
                        .padding(.top, 8)
                        .padding(.bottom, 24)

                    switch step {
                    case 0: pickFriendStep
                    case 1: termsStep
                    case 2: tipsAndSendStep
                    default: EmptyView()
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                }
                ToolbarItem(placement: .principal) {
                    Text("NEW CHALLENGE")
                        .font(EcilyDesign.Fonts.display(12, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        .tracking(1.5)
                }
            }
            .onAppear {
                if let friend = preselectedFriend {
                    selectedFriend = friend
                    step = 1
                }
            }
        }
    }

    // MARK: - Step Indicator

    private var stepIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<3) { i in
                Capsule()
                    .fill(i <= step
                        ? EcilyDesign.Colors.wallStreetGreen
                        : (isDark ? Color.white.opacity(0.10) : Color(hex: "#1A1A1A").opacity(0.10))
                    )
                    .frame(maxWidth: i == step ? .infinity : 20)
                    .frame(height: 3)
                    .animation(EcilyMotion.flow, value: step)
            }
        }
        .padding(.horizontal, 24)
        .frame(height: 3)
    }

    // MARK: - Step 0: Pick Friend

    private var pickFriendStep: some View {
        VStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Who do you want to battle?")
                    .font(EcilyDesign.Fonts.display(22, weight: .black))
                    .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                Text("Search by username or pick from your friends.")
                    .font(EcilyDesign.Fonts.display(13, weight: .regular))
                    .foregroundStyle(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)

            // Search bar
            HStack(spacing: 10) {
                Image(systemName: "at")
                    .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                TextField("username", text: $searchText)
                    .font(EcilyDesign.Fonts.display(15, weight: .medium))
                    .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .onSubmit { runSearch() }
                if isSearching { EcilyInlineSpinner(tint: EcilyDesign.Colors.wallStreetGreen, scale: 0.8) }
                if !searchText.isEmpty {
                    Button { searchText = ""; searchResult = nil } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(EcilyDesign.Colors.adaptiveTextTertiary(colorScheme))
                    }
                    .accessibilityLabel("Clear search")
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isDark ? EcilyDesign.Colors.darkSurface : Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(isDark ? Color.white.opacity(0.10) : EcilyDesign.Colors.lightBorder, lineWidth: 1)
                    )
            )
            .padding(.horizontal, 24)
            .onChange(of: searchText) { _, _ in
                guard searchText.count >= 2 else { searchResult = nil; return }
                runSearch()
            }

            // Search result
            if let result = searchResult {
                Button {
                    selectedFriend = result
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    withAnimation(EcilyMotion.slam) { step = 1 }
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(EcilyDesign.Colors.xpBlue.opacity(0.18))
                            Text(String(result.displayName.prefix(1)).uppercased())
                                .font(EcilyDesign.Fonts.display(16, weight: .bold)).foregroundStyle(EcilyDesign.Colors.xpBlue)
                        }.frame(width: 44, height: 44)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(result.displayName).font(EcilyDesign.Fonts.display(15, weight: .bold))
                                .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                            Text("@\(result.username)").font(EcilyDesign.Fonts.display(11, weight: .medium))
                                .foregroundStyle(isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40))
                        }
                        Spacer()
                        Text(result.returnText).font(EcilyDesign.Fonts.display(14, weight: .black))
                            .foregroundStyle(result.returnColor)
                        Image(systemName: "chevron.right").font(EcilyDesign.Fonts.display(12, weight: .semibold))
                            .foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.5))
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(isDark ? Color(hex: "#111820") : Color(hex: "#F3F8FF"))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(EcilyDesign.Colors.xpBlue.opacity(0.25), lineWidth: 1))
                    )
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.horizontal, 24)
                .transition(.opacity.combined(with: .offset(y: 8)))
            }

            // Friends shortlist
            if !socialService.friends.isEmpty && searchText.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("YOUR FRIENDS")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundStyle(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                        .tracking(2)
                        .padding(.horizontal, 24)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(socialService.friends) { friend in
                                Button {
                                    selectedFriend = friend
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                    withAnimation(EcilyMotion.slam) { step = 1 }
                                } label: {
                                    VStack(spacing: 6) {
                                        ZStack {
                                            Circle().fill(EcilyDesign.Colors.xpBlue.opacity(0.15))
                                            Text(String(friend.displayName.prefix(1)).uppercased())
                                                .font(EcilyDesign.Fonts.display(16, weight: .bold)).foregroundStyle(EcilyDesign.Colors.xpBlue)
                                        }.frame(width: 48, height: 48)
                                        Text(friend.displayName.components(separatedBy: " ").first ?? friend.displayName)
                                            .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                                            .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                                        Text(friend.returnText)
                                            .font(EcilyDesign.Fonts.display(10, weight: .black))
                                            .foregroundStyle(friend.returnColor)
                                    }
                                    .padding(.vertical, 12).padding(.horizontal, 14)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .fill(isDark ? EcilyDesign.Colors.darkSurface : Color.white)
                                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                .stroke(isDark ? Color.white.opacity(0.08) : EcilyDesign.Colors.lightBorder, lineWidth: 1))
                                    )
                                }
                                .buttonStyle(PressableButtonStyle())
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
            }
            Spacer()
        }
    }

    // MARK: - Step 1: Terms

    private var termsStep: some View {
        ScrollView {
            VStack(spacing: 28) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Set the terms.")
                        .font(EcilyDesign.Fonts.display(22, weight: .black))
                        .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                    Text("You each start with the same amount and trade independently.")
                        .font(EcilyDesign.Fonts.display(13, weight: .regular))
                        .foregroundStyle(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // Starting amount
                VStack(alignment: .leading, spacing: 12) {
                    Text("STARTING AMOUNT")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundStyle(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                        .tracking(1.5)
                    HStack(spacing: 8) {
                        ForEach(amountOptions, id: \.self) { amt in
                            let isSelected = startingAmount == amt
                            Button { withAnimation(EcilyMotion.snap) { startingAmount = amt }
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            } label: {
                                Text("$\(Int(amt))")
                                    .font(EcilyDesign.Fonts.display(12, weight: .black))
                                    .foregroundStyle(isSelected ? Color(hex: "#050508") : (EcilyDesign.Colors.adaptiveTextSecondary(colorScheme)))
                                    .padding(.vertical, 10).frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(isSelected ? EcilyDesign.Colors.wallStreetGreen : (isDark ? Color(hex: "#1A1A1A") : Color(hex: "#F0F0EE")))
                                    )
                            }
                            .buttonStyle(PressableButtonStyle())
                        }
                    }
                }

                // Duration
                VStack(alignment: .leading, spacing: 12) {
                    Text("DURATION")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundStyle(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                        .tracking(1.5)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                        ForEach(durationOptions, id: \.days) { opt in
                            let isSelected = durationDays == opt.days
                            Button { withAnimation(EcilyMotion.snap) { durationDays = opt.days }
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            } label: {
                                Text(opt.label)
                                    .font(EcilyDesign.Fonts.display(11, weight: .black))
                                    .foregroundStyle(isSelected ? Color(hex: "#050508") : (EcilyDesign.Colors.adaptiveTextSecondary(colorScheme)))
                                    .padding(.vertical, 12).frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(isSelected ? EcilyDesign.Colors.wallStreetGreen : (isDark ? Color(hex: "#1A1A1A") : Color(hex: "#F0F0EE")))
                                    )
                            }
                            .buttonStyle(PressableButtonStyle())
                        }
                    }
                }

                // Trash talk
                VStack(alignment: .leading, spacing: 10) {
                    Text("TRASH TALK (OPTIONAL)")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundStyle(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                        .tracking(1.5)
                    TextField("Say something...", text: $challengeMessage, axis: .vertical)
                        .font(EcilyDesign.Fonts.display(14, weight: .medium))
                        .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                        .lineLimit(3)
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(isDark ? EcilyDesign.Colors.darkSurface : Color.white)
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(isDark ? Color.white.opacity(0.10) : EcilyDesign.Colors.lightBorder, lineWidth: 1))
                        )
                }

                // Next button
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    withAnimation(EcilyMotion.slam) { step = 2 }
                } label: {
                    Text("REVIEW CHALLENGE →")
                        .font(EcilyDesign.Fonts.display(14, weight: .black))
                        .foregroundStyle(Color(hex: "#050508"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(EcilyDesign.Colors.wallStreetGreen))
                }
                .buttonStyle(PressableButtonStyle())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }

    // MARK: - Step 2: Tips + Send

    private var tipsAndSendStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Summary card
                if let friend = selectedFriend {
                    VStack(spacing: 14) {
                        HStack {
                            Text("CHALLENGE SUMMARY")
                                .font(EcilyDesign.Fonts.display(10, weight: .black))
                                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.8))
                                .tracking(1.5)
                            Spacer()
                        }
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("You")
                                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                                    .foregroundStyle(isDark ? Color.white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.5))
                                Text(userVM.user?.name.components(separatedBy: " ").first ?? "You")
                                    .font(EcilyDesign.Fonts.display(18, weight: .black))
                                    .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                            }
                            Spacer()
                            Image(systemName: "bolt.fill")
                                .font(EcilyDesign.Fonts.display(20, weight: .black))
                                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                            Spacer()
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Opponent")
                                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                                    .foregroundStyle(isDark ? Color.white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.5))
                                Text(friend.displayName.components(separatedBy: " ").first ?? friend.displayName)
                                    .font(EcilyDesign.Fonts.display(18, weight: .black))
                                    .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                            }
                        }
                        HStack(spacing: 16) {
                            infoChip("$\(Int(startingAmount)) each", icon: "dollarsign.circle.fill")
                            infoChip(durationOptions.first { $0.days == durationDays }?.label ?? "\(durationDays)d", icon: "clock.fill")
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(isDark ? Color(hex: "#0F1A12") : Color(hex: "#F0FBF3"))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.25), lineWidth: 1))
                    )
                }

                // Cily tips
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Image(systemName: "lightbulb.fill")
                            .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                            .foregroundStyle(EcilyDesign.Colors.gold)
                        Text("CILY'S TIPS TO WIN")
                            .font(EcilyDesign.Fonts.display(10, weight: .black))
                            .foregroundStyle(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                            .tracking(1.5)
                    }
                    TabView(selection: $tipIndex) {
                        ForEach(Array(ChallengeTip.researchTips.enumerated()), id: \.offset) { idx, tip in
                            tipCard(tip)
                                .tag(idx)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .always))
                    .frame(height: 120)
                }

                // Send button
                Button {
                    guard !isSending, let friend = selectedFriend, let user = userVM.user else { return }
                    isSending = true
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    Task {
                        try? await socialService.createChallenge(
                            creator: user,
                            opponentUID: friend.id,
                            opponentName: friend.displayName,
                            opponentUsername: friend.username,
                            startingAmount: startingAmount,
                            durationDays: durationDays,
                            targetReturnPct: nil,
                            message: challengeMessage.isEmpty ? nil : challengeMessage
                        )
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        sent = true
                        try? await Task.sleep(nanoseconds: 1_400_000_000)
                        dismiss()
                    }
                } label: {
                    ZStack {
                        if isSending && !sent {
                            ProgressView().tint(.white)
                        } else if sent {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark").font(EcilyDesign.Fonts.display(14, weight: .black))
                                Text("CHALLENGE SENT!").font(EcilyDesign.Fonts.display(14, weight: .black))
                            }.foregroundStyle(.white)
                        } else {
                            HStack(spacing: 6) {
                                Image(systemName: "bolt.fill")
                                    .font(EcilyDesign.Fonts.display(13, weight: .black))
                                Text("SEND CHALLENGE")
                                    .font(EcilyDesign.Fonts.display(14, weight: .black))
                            }
                            .foregroundStyle(Color(hex: "#050508"))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(sent ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.wallStreetGreen)
                    )
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(isSending)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }

    // MARK: - Helpers

    private func tipCard(_ tip: ChallengeTip) -> some View {
        HStack(spacing: 14) {
            Image(systemName: tip.icon)
                .font(EcilyDesign.Fonts.display(22, weight: .semibold))
                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 4) {
                Text(tip.headline)
                    .font(EcilyDesign.Fonts.display(13, weight: .bold))
                    .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                Text(tip.body)
                    .font(EcilyDesign.Fonts.display(12, weight: .regular))
                    .foregroundStyle(isDark ? Color.white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50))
                    .lineLimit(3)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isDark ? EcilyDesign.Colors.darkSurface : Color.white)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isDark ? Color.white.opacity(0.07) : EcilyDesign.Colors.lightBorder, lineWidth: 1))
        )
        .padding(.horizontal, 4)
    }

    private func infoChip(_ label: String, icon: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(EcilyDesign.Fonts.display(10, weight: .semibold))
            Text(label).font(EcilyDesign.Fonts.display(11, weight: .bold))
        }
        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.12)))
        .frame(maxWidth: .infinity)
    }

    private func runSearch() {
        guard searchText.count >= 2 else { return }
        isSearching = true
        Task {
            let result = await socialService.searchUser(username: searchText)
            await MainActor.run {
                withAnimation(EcilyMotion.slam) { searchResult = result }
                isSearching = false
            }
        }
    }
}

// MARK: - Add Friend Sheet

struct AddFriendSheet: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var searchText = ""
    @State private var searchResult: FriendProfile? = nil
    @State private var isSearching = false
    @State private var sent = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase).ignoresSafeArea()
                VStack(spacing: 24) {
                    // Search
                    HStack(spacing: 10) {
                        Image(systemName: "at").font(EcilyDesign.Fonts.display(14, weight: .semibold))
                            .foregroundStyle(EcilyDesign.Colors.xpBlue)
                        TextField("Search by username", text: $searchText)
                            .font(EcilyDesign.Fonts.display(15, weight: .medium))
                            .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                            .autocapitalization(.none).disableAutocorrection(true)
                            .onSubmit { runSearch() }
                        if isSearching { EcilyInlineSpinner(tint: EcilyDesign.Colors.wallStreetGreen, scale: 0.8) }
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(isDark ? EcilyDesign.Colors.darkSurface : Color.white)
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(isDark ? Color.white.opacity(0.10) : EcilyDesign.Colors.lightBorder, lineWidth: 1))
                    )
                    .padding(.horizontal, 24)
                    .onChange(of: searchText) { _, _ in
                        guard searchText.count >= 2 else { searchResult = nil; return }
                        runSearch()
                    }

                    if let result = searchResult {
                        VStack(spacing: 14) {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle().fill(EcilyDesign.Colors.xpBlue.opacity(0.18))
                                    Text(String(result.displayName.prefix(1)).uppercased())
                                        .font(EcilyDesign.Fonts.display(18, weight: .bold)).foregroundStyle(EcilyDesign.Colors.xpBlue)
                                }.frame(width: 52, height: 52)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(result.displayName).font(EcilyDesign.Fonts.display(16, weight: .bold))
                                        .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                                    Text("@\(result.username)").font(EcilyDesign.Fonts.display(12, weight: .medium))
                                        .foregroundStyle(isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40))
                                }
                                Spacer()
                                Text(result.returnText).font(EcilyDesign.Fonts.display(15, weight: .black))
                                    .foregroundStyle(result.returnColor)
                            }
                            Button {
                                guard !sent, let user = userVM.user else { return }
                                UINotificationFeedbackGenerator().notificationOccurred(.success)
                                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                                Task {
                                    try? await socialService.sendFriendRequest(from: user, toUID: result.id)
                                    sent = true
                                    try? await Task.sleep(nanoseconds: 1_200_000_000)
                                    dismiss()
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: sent ? "checkmark" : "person.badge.plus.fill")
                                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                                    Text(sent ? "REQUEST SENT!" : "SEND FRIEND REQUEST")
                                        .font(EcilyDesign.Fonts.display(13, weight: .black))
                                }
                                .foregroundStyle(sent ? .white : Color(hex: "#050508"))
                                .frame(maxWidth: .infinity).padding(.vertical, 14)
                                .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(EcilyDesign.Colors.xpBlue))
                            }
                            .buttonStyle(PressableButtonStyle())
                            .disabled(sent)
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(isDark ? Color(hex: "#111820") : Color(hex: "#F3F8FF"))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(EcilyDesign.Colors.xpBlue.opacity(0.25), lineWidth: 1))
                        )
                        .padding(.horizontal, 24)
                        .transition(.opacity.combined(with: .offset(y: 10)))
                    }
                    Spacer()
                }
                .padding(.top, 24)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                }
                ToolbarItem(placement: .principal) {
                    Text("ADD FRIEND")
                        .font(EcilyDesign.Fonts.display(12, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.xpBlue)
                        .tracking(1.5)
                }
            }
        }
    }

    private func runSearch() {
        isSearching = true
        Task {
            let result = await socialService.searchUser(username: searchText)
            await MainActor.run {
                withAnimation(EcilyMotion.slam) { searchResult = result }
                isSearching = false
            }
        }
    }
}

// MARK: - Challenge Detail Sheet

struct ChallengeDetailSheet: View {
    let challenge: StockChallenge
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @EnvironmentObject private var stockService: StockService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isRefreshing = false
    @State private var showTrade    = false

    private var isDark: Bool { colorScheme == .dark }
    private var uid: String { userVM.user?.id ?? "" }
    private var isCreator: Bool { challenge.creatorID == uid }
    private var myPortfolio: ChallengePortfolio { isCreator ? challenge.creatorPortfolio : challenge.opponentPortfolio }
    private var theirPortfolio: ChallengePortfolio { isCreator ? challenge.opponentPortfolio : challenge.creatorPortfolio }
    private var opponentName: String { isCreator ? challenge.opponentName : challenge.creatorName }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase).ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // Live scoreboard
                        scoreBoard.padding(.horizontal, 20).padding(.top, 20)
                        // Your holdings
                        holdingsSection(title: "YOUR POSITIONS", portfolio: myPortfolio)
                            .padding(.horizontal, 20)
                        // Opponent holdings
                        holdingsSection(title: "\(opponentName.uppercased())'S POSITIONS", portfolio: theirPortfolio)
                            .padding(.horizontal, 20)
                        Spacer(minLength: 80)
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .principal) {
                    Text("CHALLENGE")
                        .font(EcilyDesign.Fonts.display(12, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        .tracking(1.5)
                }
                ToolbarItem(placement: .primaryAction) {
                    HStack(spacing: 12) {
                        if challenge.status == .active {
                            Button {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                showTrade = true
                            } label: {
                                Text("TRADE")
                                    .font(EcilyDesign.Fonts.display(11, weight: .black))
                                    .foregroundStyle(Color(hex: "#050508"))
                                    .padding(.horizontal, 10).padding(.vertical, 5)
                                    .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen))
                            }
                        }
                        Button {
                            isRefreshing = true
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            Task {
                                try? await socialService.refreshChallengePrices(challenge, stockService: stockService)
                                isRefreshing = false
                            }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                                .rotationEffect(.degrees(isRefreshing ? 360 : 0))
                                .animation(
                                    isRefreshing && !reduceMotion
                                        ? .linear(duration: 0.8).repeatForever(autoreverses: false)
                                        : .default,
                                    value: isRefreshing
                                )
                        }
                        .accessibilityLabel("Refresh prices")
                    }
                }
            }
        }
        .sheet(isPresented: $showTrade) {
            ChallengeTradingSheet(
                context: .challenge(challenge, isCreator: challenge.creatorID == uid),
                uid: uid
            )
            .environmentObject(socialService)
            .environmentObject(stockService)
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(32)
        }
    }

    private var scoreBoard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("\(challenge.timeRemainingText)  ·  \(challenge.displayDuration)")
                    .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                    .foregroundStyle(isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40))
                Spacer()
                HStack(spacing: 5) {
                    Circle().fill(EcilyDesign.Colors.wallStreetGreen).frame(width: 6, height: 6)
                    Text("LIVE").font(EcilyDesign.Fonts.display(9, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen).tracking(1)
                }
            }

            HStack {
                returnColumn(
                    name: "You",
                    returnPct: isCreator ? challenge.creatorReturnPct : challenge.opponentReturnPct,
                    cash: myPortfolio.cash, startingAmount: challenge.startingAmount,
                    isWinner: isCreator ? challenge.creatorReturnPct >= challenge.opponentReturnPct : challenge.opponentReturnPct >= challenge.creatorReturnPct
                )
                Spacer()
                Image(systemName: "bolt.fill")
                    .font(EcilyDesign.Fonts.display(16, weight: .black))
                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                Spacer()
                returnColumn(
                    name: opponentName.components(separatedBy: " ").first ?? opponentName,
                    returnPct: isCreator ? challenge.opponentReturnPct : challenge.creatorReturnPct,
                    cash: theirPortfolio.cash, startingAmount: challenge.startingAmount,
                    isWinner: isCreator ? challenge.opponentReturnPct > challenge.creatorReturnPct : challenge.creatorReturnPct > challenge.opponentReturnPct
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isDark ? Color(hex: "#0D1A0F") : Color(hex: "#F0FBF3"))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.20), lineWidth: 1))
        )
    }

    private func returnColumn(name: String, returnPct: Double, cash: Double, startingAmount: Double, isWinner: Bool) -> some View {
        VStack(spacing: 6) {
            Text(name)
                .font(EcilyDesign.Fonts.display(12, weight: .bold))
                .foregroundStyle(EcilyDesign.Colors.adaptiveTextSecondary(colorScheme))
            Text(String(format: "%@%.2f%%", returnPct >= 0 ? "+" : "", returnPct))
                .font(EcilyDesign.Fonts.display(22, weight: .black))
                .foregroundStyle(returnPct >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
            Text(EcilyFormat.currency(startingAmount + (startingAmount * returnPct / 100)))
                .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                .foregroundStyle(isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40))
            if isWinner {
                Text("LEADING")
                    .font(EcilyDesign.Fonts.display(8, weight: .black))
                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                    .padding(.horizontal, 7).padding(.vertical, 2)
                    .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.12)))
                    .tracking(0.8)
            }
        }
    }

    private func holdingsSection(title: String, portfolio: ChallengePortfolio) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(EcilyDesign.Fonts.display(10, weight: .black))
                .foregroundStyle(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                .tracking(2)

            VStack(spacing: 0) {
                // Cash row
                HStack {
                    Text("CASH")
                        .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                        .foregroundStyle(EcilyDesign.Colors.adaptiveTextSecondary(colorScheme))
                    Spacer()
                    Text(EcilyFormat.currency(portfolio.cash))
                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                        .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                }
                .padding(.horizontal, 14).padding(.vertical, 12)

                if !portfolio.holdings.isEmpty {
                    Rectangle()
                        .fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05))
                        .frame(height: 1)
                        .padding(.horizontal, 14)

                    ForEach(portfolio.holdings) { holding in
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(holding.symbol)
                                    .font(EcilyDesign.Fonts.display(13, weight: .black))
                                    .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                                Text(String(format: "%.4g SHS", holding.shares))
                                    .font(EcilyDesign.Fonts.display(10, weight: .medium))
                                    .foregroundStyle(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 3) {
                                Text(EcilyFormat.currency(holding.currentValue))
                                    .font(EcilyDesign.Fonts.display(13, weight: .bold))
                                    .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                                Text(String(format: "%@%.2f%%", holding.gainLossPercent >= 0 ? "+" : "", holding.gainLossPercent))
                                    .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                                    .foregroundStyle(holding.gainLossPercent >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                            }
                        }
                        .padding(.horizontal, 14).padding(.vertical, 11)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.04))
                                .frame(height: 1).padding(.horizontal, 14)
                        }
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isDark ? EcilyDesign.Colors.surface1 : Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(isDark ? Color.white.opacity(0.07) : EcilyDesign.Colors.lightBorder, lineWidth: 1))
            )
        }
    }
}

// MARK: - Join League Sheet

struct JoinLeagueSheet: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var username: String = ""
    @State private var isJoining = false
    @State private var errorMessage: String?
    @FocusState private var fieldFocused: Bool

    private var isDark: Bool { colorScheme == .dark }
    private var bg: Color       { isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase }
    private var surface: Color  { isDark ? EcilyDesign.Colors.darkSurface : Color(hex: "#EEECEA") }
    private var cardBg: Color   { isDark ? EcilyDesign.Colors.darkCard : Color.white }
    private var border: Color   { isDark ? EcilyDesign.Colors.darkBorder : Color(hex: "#E0DEDB") }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45) }

    // Username is valid if 3–20 chars, alphanumeric + underscores only
    private var isValid: Bool {
        let trimmed = username.trimmingCharacters(in: .whitespaces)
        return trimmed.count >= 3 && trimmed.count <= 20
            && trimmed.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "_" })
    }

    var body: some View {
        NavigationStack {
            ZStack {
                bg.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        // Trophy hero
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(EcilyDesign.Colors.gold.opacity(0.10))
                                    .frame(width: 80, height: 80)
                                Image(systemName: "trophy.fill")
                                    .font(EcilyDesign.Fonts.display(36, weight: .bold))
                                    .foregroundStyle(EcilyDesign.Colors.gold)
                            }

                            Text("Join the League")
                                .font(EcilyDesign.Fonts.display(24, weight: .black))
                                .foregroundStyle(textPrimary)

                            Text("Compete on the leaderboard with your paper trading returns. Top traders earn weekly coins.")
                                .font(EcilyDesign.Fonts.display(14, weight: .regular))
                                .foregroundStyle(textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 12)
                        }
                        .padding(.top, 8)

                        // Benefits row
                        HStack(spacing: 0) {
                            benefitCell(icon: "chart.bar.fill", label: "Live rank", color: EcilyDesign.Colors.wallStreetGreen)
                            Divider().frame(height: 40)
                            benefitCell(icon: "circle.fill", label: "Weekly coins", color: EcilyDesign.Colors.gold)
                            Divider().frame(height: 40)
                            benefitCell(icon: "eye.slash", label: "Opt out anytime", color: textSecondary)
                        }
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(cardBg)
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(border, lineWidth: 0.5))
                        )

                        // Username field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("PICK YOUR HANDLE")
                                .font(EcilyDesign.Fonts.display(10, weight: .black))
                                .foregroundStyle(textSecondary)
                                .tracking(1.5)

                            HStack(spacing: 10) {
                                Text("@")
                                    .font(EcilyDesign.Fonts.display(17, weight: .bold))
                                    .foregroundStyle(EcilyDesign.Colors.gold)

                                TextField("yourname", text: $username)
                                    .font(EcilyDesign.Fonts.display(17, weight: .semibold))
                                    .foregroundStyle(textPrimary)
                                    .tint(EcilyDesign.Colors.gold)
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                                    .focused($fieldFocused)
                                    .onChange(of: username) { _, val in
                                        // Strip spaces and limit to 20 chars
                                        let filtered = val.filter { $0.isLetter || $0.isNumber || $0 == "_" }
                                        if filtered != val { username = filtered }
                                        if username.count > 20 { username = String(username.prefix(20)) }
                                        errorMessage = nil
                                    }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(cardBg)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .stroke(
                                                fieldFocused
                                                    ? EcilyDesign.Colors.gold.opacity(0.6)
                                                    : border,
                                                lineWidth: fieldFocused ? 1.5 : 0.5
                                            )
                                    )
                            )
                            .animation(.easeInOut(duration: 0.18), value: fieldFocused)

                            if let err = errorMessage {
                                Text(err)
                                    .font(EcilyDesign.Fonts.display(12, weight: .medium))
                                    .foregroundStyle(EcilyDesign.Colors.error)
                                    .transition(.opacity.combined(with: .move(edge: .top)))
                            } else {
                                Text("3–20 chars. Letters, numbers, underscores.")
                                    .font(EcilyDesign.Fonts.display(11, weight: .regular))
                                    .foregroundStyle(textSecondary)
                            }
                        }

                        // Join button
                        Button {
                            fieldFocused = false
                            joinLeague()
                        } label: {
                            ZStack {
                                if isJoining {
                                    ProgressView()
                                        .tint(EcilyDesign.Colors.darkBase)
                                } else {
                                    Text("Join the League")
                                        .font(EcilyDesign.Fonts.display(16, weight: .black))
                                        .foregroundStyle(EcilyDesign.Colors.darkBase)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(
                                        isValid
                                            ? LinearGradient(colors: [EcilyDesign.Colors.gold, EcilyDesign.Colors.goldDeep],
                                                             startPoint: .topLeading, endPoint: .bottomTrailing)
                                            : LinearGradient(colors: [border, border],
                                                             startPoint: .leading, endPoint: .trailing)
                                    )
                            )
                        }
                        .buttonStyle(PressableButtonStyle())
                        .disabled(!isValid || isJoining)
                        .animation(.easeInOut(duration: 0.2), value: isValid)

                        Text("Your portfolio returns are shown publicly. You can opt out at any time from your profile.")
                            .font(EcilyDesign.Fonts.display(11, weight: .regular))
                            .foregroundStyle(textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 12)

                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(surface, for: .navigationBar)
            .toolbarColorScheme(isDark ? .dark : .light, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .font(EcilyDesign.Fonts.display(15, weight: .medium))
                        .foregroundStyle(textSecondary)
                }
            }
        }
        .onAppear {
            // Pre-fill if they already have a username
            if let existing = userVM.user?.username, !existing.isEmpty {
                username = existing
            }
        }
        .task {
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !Task.isCancelled else { return }
            fieldFocused = true
        }
    }

    private func benefitCell(icon: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.display(18, weight: .bold))
                .foregroundStyle(color)
            Text(label)
                .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                .foregroundStyle(textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func joinLeague() {
        let handle = username.trimmingCharacters(in: .whitespaces).lowercased()
        guard !handle.isEmpty else { return }
        isJoining = true
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        Task {
            guard var u = userVM.user else { isJoining = false; return }
            u.username = handle
            u.isLeaderboardPublic = true
            await userVM.saveUser(u)
            await socialService.publishToLeaderboard(user: u)
            await socialService.refreshLeaderboard(currentUID: u.id ?? "")
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            dismiss()
        }
    }
}
