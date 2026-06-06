// LeagueDetailView.swift
// ecily — Fantasy trading league UI: tab, detail, create, join

import SwiftUI
import FirebaseFirestore

// MARK: - Leagues Tab (embedded in LeagueView)

struct LeaguesTab: View {
    @EnvironmentObject private var userVM:       UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @EnvironmentObject private var stockService:  StockService
    @Environment(\.colorScheme) private var colorScheme

    @State private var appeared       = false
    @State private var selectedLeague: TradingLeague? = nil
    @State private var showCreate     = false
    @State private var showJoin       = false
    @State private var errorMessage:  String?

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#0A0A0A") }
    private var textSecondary: Color { isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    private var isAuthenticated: Bool { userVM.user?.id != nil }

    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 0) {

                if isAuthenticated {
                    // Action buttons
                    HStack(spacing: 10) {
                        actionButton(
                            icon: "plus.circle.fill",
                            title: "CREATE LEAGUE",
                            subtitle: "Start a league with friends",
                            color: EcilyDesign.Colors.wallStreetGreen
                        ) { showCreate = true }

                        actionButton(
                            icon: "arrow.right.circle.fill",
                            title: "JOIN LEAGUE",
                            subtitle: "Enter a 6-letter code",
                            color: EcilyDesign.Colors.xpBlue
                        ) { showJoin = true }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.82).delay(0.04), value: appeared)
                } else {
                    signInPrompt
                        .padding(.horizontal, 20)
                        .padding(.top, 32)
                        .opacity(appeared ? 1 : 0)
                        .animation(.spring(response: 0.4, dampingFraction: 0.82).delay(0.04), value: appeared)
                }

                // My leagues
                if !socialService.myLeagues.isEmpty {
                    HStack {
                        Text("MY LEAGUES")
                            .font(.system(size: 10, weight: .black, design: .rounded))
                            .foregroundStyle(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                            .tracking(2)
                        Spacer()
                        Text("\(socialService.myLeagues.count)")
                            .font(.system(size: 10, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen))
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 28)
                    .padding(.bottom, 10)

                    ForEach(Array(socialService.myLeagues.enumerated()), id: \.element.id) { idx, league in
                        LeagueRowCard(league: league, isDark: isDark, uid: userVM.user?.id ?? "")
                            .padding(.horizontal, 20)
                            .padding(.bottom, 10)
                            .opacity(appeared ? 1 : 0)
                            .animation(.spring(response: 0.4, dampingFraction: 0.82).delay(0.08 + Double(idx) * 0.05), value: appeared)
                            .onTapGesture {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                selectedLeague = league
                            }
                    }
                } else {
                    emptyLeagues
                        .padding(.top, 48)
                        .opacity(appeared ? 1 : 0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.82).delay(0.1), value: appeared)
                }

                Spacer(minLength: 120)
            }
        }
        .onAppear { withAnimation { appeared = true } }
        .alert("Something went wrong", isPresented: .init(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
        .sheet(item: $selectedLeague) { league in
            LeagueDetailSheet(league: league)
                .environmentObject(userVM)
                .environmentObject(socialService)
                .environmentObject(stockService)
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showCreate) {
            CreateLeagueSheet()
                .environmentObject(userVM)
                .environmentObject(socialService)
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showJoin) {
            JoinLeagueCodeSheet()
                .environmentObject(userVM)
                .environmentObject(socialService)
                .presentationDragIndicator(.visible)
        }
    }

    private func actionButton(icon: String, title: String, subtitle: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: { UIImpactFeedbackGenerator(style: .medium).impactOccurred(); action() }) {
            VStack(alignment: .leading, spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(color)
                Text(title)
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundStyle(textPrimary)
                    .tracking(0.5)
                Text(subtitle)
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundStyle(textSecondary)
                    .lineLimit(2)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isDark ? Color(hex: "#111111") : Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(color.opacity(0.22), lineWidth: 1))
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var emptyLeagues: some View {
        VStack(spacing: 14) {
            Image(systemName: "trophy.slash.fill")
                .font(.system(size: 36, weight: .semibold))
                .foregroundStyle(isDark ? Color.white.opacity(0.15) : Color(hex: "#1A1A1A").opacity(0.15))
            Text("No leagues yet")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(textPrimary)
            Text("Create a league or join one with a code. Trade every week, climb the standings.")
                .font(.system(size: 12, weight: .regular, design: .rounded))
                .foregroundStyle(textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 40)
    }

    private var signInPrompt: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.14 : 0.09))
                    .frame(width: 72, height: 72)
                Image(systemName: "person.crop.circle.badge.exclamationmark")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
            }
            VStack(spacing: 6) {
                Text("Sign in to compete")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(textPrimary)
                Text("Create or join leagues with friends once you have a full account.")
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundStyle(textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(EcilyDesign.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                .fill(isDark ? EcilyDesign.Colors.surfaceGlass : EcilyDesign.Colors.lightSurface)
                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                    .stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.22), lineWidth: 1))
        )
    }
}

// MARK: - League Row Card

private struct LeagueRowCard: View {
    let league: TradingLeague
    let isDark: Bool
    let uid: String

    private var statusColor: Color {
        switch league.status {
        case .forming:   return EcilyDesign.Colors.gold
        case .active:    return EcilyDesign.Colors.wallStreetGreen
        case .completed: return EcilyDesign.Colors.adaptiveTextTertiary(.dark)
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(statusColor.opacity(0.12))
                    .frame(width: 48, height: 48)
                Image(systemName: league.status == .completed ? "flag.checkered" : "chart.bar.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(statusColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(league.name)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                    .lineLimit(1)
                HStack(spacing: 8) {
                    Text(league.weekLabel)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40))
                    Text("·")
                        .foregroundStyle(isDark ? Color.white.opacity(0.20) : Color(hex: "#1A1A1A").opacity(0.20))
                    Text("\(league.memberIDs.count)/\(league.maxMembers)")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40))
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(league.status.rawValue.uppercased())
                    .font(.system(size: 9, weight: .black, design: .rounded))
                    .foregroundStyle(statusColor)
                    .padding(.horizontal, 7).padding(.vertical, 3)
                    .background(Capsule().fill(statusColor.opacity(0.12)))
                    .tracking(0.8)
                if league.status == .forming {
                    Text("Code: \(league.joinCode)")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(isDark ? Color.white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25))
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isDark ? Color(hex: "#111111") : Color.white)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(statusColor.opacity(0.18), lineWidth: 1))
        )
    }
}

// MARK: - League Detail Sheet

struct LeagueDetailSheet: View {
    let league: TradingLeague

    @EnvironmentObject private var userVM:       UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @EnvironmentObject private var stockService:  StockService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var isStarting    = false
    @State private var showTrade     = false
    @State private var appeared      = false
    @State private var errorMessage: String?

    private var isDark: Bool { colorScheme == .dark }
    private var uid: String { userVM.user?.id ?? "" }
    private var members: [LeagueMemberStats] { socialService.leagueMembers[league.id ?? ""] ?? [] }
    private var matchups: [LeagueMatchup]   { socialService.leagueMatchups[league.id ?? ""] ?? [] }
    private var myStats: LeagueMemberStats?  { members.first { $0.id == uid } }
    private var myMatchup: LeagueMatchup?   { matchups.first { $0.player1UID == uid || $0.player2UID == uid } }
    private var isCommissioner: Bool        { league.commissionerUID == uid }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase).ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        leagueHeader.padding(.horizontal, 20).padding(.top, 16)

                        if league.status == .forming {
                            formingSection.padding(.horizontal, 20)
                        } else {
                            if let matchup = myMatchup {
                                matchupCard(matchup).padding(.horizontal, 20)
                            }
                            standingsSection.padding(.horizontal, 20)
                            if let me = myStats {
                                myPortfolioSection(me).padding(.horizontal, 20)
                            }
                        }
                        Spacer(minLength: 100)
                    }
                }

                // Floating trade button
                if league.status == .active, myStats != nil {
                    VStack {
                        Spacer()
                        Button { showTrade = true; UIImpactFeedbackGenerator(style: .heavy).impactOccurred() } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.system(size: 14, weight: .bold))
                                Text("TRADE")
                                    .font(.system(size: 14, weight: .black, design: .rounded))
                                    .tracking(0.8)
                            }
                            .foregroundStyle(Color(hex: "#050508"))
                            .padding(.horizontal, 32).padding(.vertical, 15)
                            .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen))
                            .shadow(color: EcilyDesign.Colors.wallStreetGreen.opacity(0.30), radius: 12, y: 4)
                        }
                        .buttonStyle(PressableButtonStyle())
                        .padding(.bottom, 32)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)
                        .animation(.spring(response: 0.45, dampingFraction: 0.80).delay(0.25), value: appeared)
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                }
                ToolbarItem(placement: .principal) {
                    Text("LEAGUE")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        .tracking(1.5)
                }
            }
        }
        .onAppear {
            withAnimation { appeared = true }
            guard let lid = league.id else { return }
            Task {
                await socialService.loadLeagueMembers(leagueID: lid)
                if league.status == .active {
                    await socialService.loadLeagueMatchups(leagueID: lid, week: league.currentWeek)
                    do {
                        try await socialService.settleWeekIfNeeded(league, stockService: stockService)
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
        .alert("Something went wrong", isPresented: .init(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
        .sheet(isPresented: $showTrade) {
            if let me = myStats {
                ChallengeTradingSheet(
                    context: .league(leagueID: league.id ?? "", portfolio: me.portfolio),
                    uid: uid
                )
                .environmentObject(socialService)
                .environmentObject(stockService)
                .presentationDragIndicator(.visible)
            }
        }
    }

    // MARK: - League Header

    private var leagueHeader: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(league.name)
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                    Text(league.weekLabel)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.85))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(league.memberIDs.count) members")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40))
                    if league.status == .active {
                        Text("\(league.daysLeftInWeek)d left")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundStyle(EcilyDesign.Colors.gold)
                    }
                }
            }
        }
    }

    // MARK: - Forming Section

    private var formingSection: some View {
        VStack(spacing: 16) {
            // Join code display
            VStack(spacing: 8) {
                Text("INVITE CODE")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                    .tracking(2)
                Text(league.joinCode)
                    .font(.system(size: 32, weight: .black, design: .monospaced))
                    .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                    .kerning(6)
                Text("Share this code with friends to join.")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40))
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isDark ? Color(hex: "#1A1A00") : Color(hex: "#FDFAF0"))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(EcilyDesign.Colors.gold.opacity(0.30), lineWidth: 1))
            )

            // Members waiting
            if !members.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("JOINED (\(members.count)/\(league.maxMembers))")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                        .tracking(2)
                    ForEach(members) { m in
                        HStack {
                            ZStack {
                                Circle().fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.15))
                                Text(String(m.displayName.prefix(1)).uppercased())
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                            }.frame(width: 34, height: 34)
                            Text(m.displayName)
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                            if m.id == league.commissionerUID {
                                Text("COMMISSIONER")
                                    .font(.system(size: 8, weight: .black, design: .rounded))
                                    .foregroundStyle(EcilyDesign.Colors.gold)
                                    .padding(.horizontal, 5).padding(.vertical, 2)
                                    .background(Capsule().fill(EcilyDesign.Colors.gold.opacity(0.15)))
                                    .tracking(0.5)
                            }
                        }
                    }
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(isDark ? Color(hex: "#111111") : Color.white)
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(isDark ? Color.white.opacity(0.07) : Color(hex: "#E0DEDB"), lineWidth: 1))
                )
            }

            // Start button (commissioner only)
            if isCommissioner && league.canStart {
                Button {
                    isStarting = true
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    Task {
                        do {
                            try await socialService.startSeason(league)
                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                        isStarting = false
                    }
                } label: {
                    ZStack {
                        if isStarting { ProgressView().tint(Color(hex: "#050508")) }
                        else {
                            HStack(spacing: 8) {
                                Image(systemName: "flag.fill")
                                    .font(.system(size: 13, weight: .bold))
                                Text("START SEASON")
                                    .font(.system(size: 14, weight: .black, design: .rounded))
                                    .tracking(0.8)
                            }.foregroundStyle(Color(hex: "#050508"))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(EcilyDesign.Colors.wallStreetGreen))
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(isStarting)
            }
        }
    }

    // MARK: - Matchup Card

    private func matchupCard(_ matchup: LeagueMatchup) -> some View {
        let myRet  = matchup.returnPct(for: uid)
        let opRet  = matchup.returnPct(for: matchup.opponentUID(for: uid))
        let opName = matchup.opponentName(for: uid)
        let iAmWinning = matchup.isWinning(uid: uid)

        return VStack(spacing: 14) {
            HStack {
                Text("WEEK \(matchup.week) MATCHUP")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.85))
                    .tracking(1.5)
                Spacer()
                if matchup.status == .active {
                    HStack(spacing: 4) {
                        Circle().fill(EcilyDesign.Colors.wallStreetGreen).frame(width: 5, height: 5)
                        Text("LIVE").font(.system(size: 9, weight: .black, design: .rounded))
                            .foregroundStyle(EcilyDesign.Colors.wallStreetGreen).tracking(1)
                    }
                }
            }

            HStack(alignment: .center, spacing: 0) {
                returnCol(label: "You", pct: myRet, isLeading: iAmWinning)
                Spacer()
                Image(systemName: "bolt.fill")
                    .font(.system(size: 14, weight: .black))
                    .foregroundStyle(isDark ? Color.white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25))
                Spacer()
                returnCol(label: opName.components(separatedBy: " ").first ?? opName, pct: opRet, isLeading: !iAmWinning)
            }

            Text(iAmWinning
                ? String(format: "You're up +%.2f%% — hold the lead", matchup.gap)
                : String(format: "Down %.2f%% — make your moves", matchup.gap)
            )
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .foregroundStyle(iAmWinning ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(isDark
                    ? (iAmWinning ? Color(hex: "#0D1A0F") : Color(hex: "#1A0D0D"))
                    : (iAmWinning ? Color(hex: "#F0FBF3") : Color(hex: "#FFF0F0"))
                )
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke((iAmWinning ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error).opacity(0.22), lineWidth: 1))
        )
    }

    private func returnCol(label: String, pct: Double, isLeading: Bool) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(isDark ? Color.white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40))
                .lineLimit(1)
            Text(String(format: "%@%.2f%%", pct >= 0 ? "+" : "", pct))
                .font(.system(size: 24, weight: .black, design: .monospaced))
                .foregroundStyle(pct >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
        }
        .frame(width: 110)
    }

    // MARK: - Standings

    private var standingsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("STANDINGS")
                .font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundStyle(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                .tracking(2)

            VStack(spacing: 0) {
                ForEach(members) { m in
                    let isMe = m.id == uid
                    HStack(spacing: 12) {
                        Text("#\(m.rank)")
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .foregroundStyle(isMe ? EcilyDesign.Colors.wallStreetGreen : (isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35)))
                            .frame(width: 28)
                        ZStack {
                            Circle().fill(isMe ? EcilyDesign.Colors.wallStreetGreen.opacity(0.18) : (isDark ? Color.white.opacity(0.07) : Color(hex: "#1A1A1A").opacity(0.06)))
                            Text(String(m.displayName.prefix(1)).uppercased())
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundStyle(isMe ? EcilyDesign.Colors.wallStreetGreen : (isDark ? Color.white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50)))
                        }.frame(width: 30, height: 30)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(isMe ? "You" : m.displayName)
                                .font(.system(size: 13, weight: isMe ? .black : .semibold, design: .rounded))
                                .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                            Text(m.recordText)
                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                .foregroundStyle(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                        }
                        Spacer()
                        Text(String(format: "%@%.2f%%", m.currentWeekReturnPct >= 0 ? "+" : "", m.currentWeekReturnPct))
                            .font(.system(size: 13, weight: .black, design: .monospaced))
                            .foregroundStyle(m.currentWeekReturnPct >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 11)
                    .background(isMe ? EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.06 : 0.04) : Color.clear)
                    .overlay(alignment: .bottom) {
                        if m.id != members.last?.id {
                            Rectangle().fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.04)).frame(height: 1).padding(.leading, 70)
                        }
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isDark ? Color(hex: "#111111") : Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(isDark ? Color.white.opacity(0.07) : Color(hex: "#E0DEDB"), lineWidth: 1))
            )
        }
    }

    // MARK: - My Portfolio

    private func myPortfolioSection(_ me: LeagueMemberStats) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("YOUR PORTFOLIO")
                .font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundStyle(isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                .tracking(2)

            VStack(spacing: 0) {
                HStack {
                    Text("CASH")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                    Spacer()
                    Text(EcilyFormat.currency(me.portfolio.cash))
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                }
                .padding(.horizontal, 14).padding(.vertical, 12)

                if !me.portfolio.holdings.isEmpty {
                    Rectangle().fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05)).frame(height: 1).padding(.horizontal, 14)
                    ForEach(me.portfolio.holdings) { h in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(h.symbol)
                                    .font(.system(size: 13, weight: .black, design: .rounded))
                                    .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                                Text(String(format: "%.4g shs", h.shares))
                                    .font(.system(size: 10, weight: .medium, design: .rounded))
                                    .foregroundStyle(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(EcilyFormat.currency(h.currentValue))
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                                Text(String(format: "%@%.2f%%", h.gainLossPercent >= 0 ? "+" : "", h.gainLossPercent))
                                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(h.gainLossPercent >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                            }
                        }
                        .padding(.horizontal, 14).padding(.vertical, 11)
                        .overlay(alignment: .bottom) {
                            if h.id != me.portfolio.holdings.last?.id {
                                Rectangle().fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.04)).frame(height: 1).padding(.horizontal, 14)
                            }
                        }
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isDark ? Color(hex: "#111111") : Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(isDark ? Color.white.opacity(0.07) : Color(hex: "#E0DEDB"), lineWidth: 1))
            )
        }
    }
}

// MARK: - Create League Sheet

struct CreateLeagueSheet: View {
    @EnvironmentObject private var userVM:       UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var leagueName   = ""
    @State private var startingCash: Double = 10_000
    @State private var seasonWeeks: Int = 6
    @State private var maxMembers:  Int = 6
    @State private var isCreating   = false
    @State private var error: String?

    private var isDark: Bool { colorScheme == .dark }
    private var canCreate: Bool { leagueName.trimmingCharacters(in: .whitespaces).count >= 2 }
    private let cashOptions: [Double]  = [1_000, 5_000, 10_000, 25_000]
    private let weekOptions: [Int]     = [4, 6, 8, 10]
    private let memberOptions: [Int]   = [4, 6, 8]

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase).ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 28) {
                        // League name
                        VStack(alignment: .leading, spacing: 8) {
                            label("LEAGUE NAME")
                            TextField("e.g. Wolf of Wall St. League", text: $leagueName)
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                                .padding(14)
                                .background(fieldBg)
                                .submitLabel(.done)
                        }

                        // Starting cash
                        VStack(alignment: .leading, spacing: 10) {
                            label("STARTING CASH")
                            HStack(spacing: 8) {
                                ForEach(cashOptions, id: \.self) { amt in
                                    segButton("$\(Int(amt/1000))K", isSelected: startingCash == amt) { startingCash = amt }
                                }
                            }
                        }

                        // Season weeks
                        VStack(alignment: .leading, spacing: 10) {
                            label("SEASON LENGTH")
                            HStack(spacing: 8) {
                                ForEach(weekOptions, id: \.self) { w in
                                    segButton("\(w) wks", isSelected: seasonWeeks == w) { seasonWeeks = w }
                                }
                            }
                        }

                        // Max members
                        VStack(alignment: .leading, spacing: 10) {
                            label("LEAGUE SIZE")
                            HStack(spacing: 8) {
                                ForEach(memberOptions, id: \.self) { m in
                                    segButton("\(m) teams", isSelected: maxMembers == m) { maxMembers = m }
                                }
                            }
                        }

                        if let err = error {
                            Text(err)
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(EcilyDesign.Colors.error)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        Button {
                            guard !isCreating, let user = userVM.user else { return }
                            isCreating = true
                            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                            Task {
                                do {
                                    _ = try await socialService.createLeague(
                                        commissioner: user,
                                        name: leagueName.trimmingCharacters(in: .whitespaces),
                                        startingCash: startingCash,
                                        seasonWeeks: seasonWeeks,
                                        maxMembers: maxMembers
                                    )
                                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                                    dismiss()
                                } catch {
                                    self.error = error.localizedDescription
                                }
                                isCreating = false
                            }
                        } label: {
                            ZStack {
                                if isCreating { ProgressView().tint(Color(hex: "#050508")) }
                                else {
                                    HStack(spacing: 8) {
                                        Image(systemName: "trophy.fill")
                                        Text("CREATE LEAGUE")
                                            .tracking(0.8)
                                    }
                                    .font(.system(size: 14, weight: .black, design: .rounded))
                                    .foregroundStyle(Color(hex: "#050508"))
                                }
                            }
                            .frame(maxWidth: .infinity).padding(.vertical, 16)
                            .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(EcilyDesign.Colors.wallStreetGreen.opacity(canCreate ? 1 : 0.45)))
                        }
                        .buttonStyle(PressableButtonStyle())
                        .disabled(!canCreate || isCreating)
                        .animation(.easeInOut(duration: 0.18), value: canCreate)
                    }
                    .padding(.horizontal, 24).padding(.bottom, 40)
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
                    Text("NEW LEAGUE")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        .tracking(1.5)
                }
            }
        }
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .black, design: .rounded))
            .foregroundStyle(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
            .tracking(1.5)
    }

    private var fieldBg: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(isDark ? Color(hex: "#141414") : Color.white)
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(isDark ? Color.white.opacity(0.09) : Color(hex: "#E0DEDB"), lineWidth: 1))
    }

    private func segButton(_ title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button { withAnimation(.spring(response: 0.25, dampingFraction: 0.78)) { action() }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            Text(title)
                .font(.system(size: 11, weight: .black, design: .rounded))
                .foregroundStyle(isSelected ? Color(hex: "#050508") : (isDark ? Color.white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50)))
                .padding(.vertical, 10).frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isSelected ? EcilyDesign.Colors.wallStreetGreen : (isDark ? Color(hex: "#1A1A1A") : Color(hex: "#F0F0EE"))))
        }
        .buttonStyle(PressableButtonStyle())
    }
}

// MARK: - Join League Code Sheet

struct JoinLeagueCodeSheet: View {
    @EnvironmentObject private var userVM:       UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var code      = ""
    @State private var isJoining = false
    @State private var joined    = false
    @State private var error: String?
    @FocusState private var focused: Bool

    private var isDark: Bool { colorScheme == .dark }
    private var canJoin: Bool { code.count == 6 }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase).ignoresSafeArea()
                VStack(spacing: 28) {
                    VStack(spacing: 8) {
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 44, weight: .semibold))
                            .foregroundStyle(EcilyDesign.Colors.xpBlue)
                        Text("Join a League")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                        Text("Enter the 6-letter code from your league.")
                            .font(.system(size: 13, weight: .regular, design: .rounded))
                            .foregroundStyle(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 16)

                    // Code input
                    TextField("XXXXXX", text: $code)
                        .font(.system(size: 30, weight: .black, design: .monospaced))
                        .foregroundStyle(isDark ? .white : Color(hex: "#0A0A0A"))
                        .tint(EcilyDesign.Colors.xpBlue)
                        .multilineTextAlignment(.center)
                        .autocapitalization(.allCharacters)
                        .disableAutocorrection(true)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(isDark ? Color(hex: "#141414") : Color.white)
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(focused ? EcilyDesign.Colors.xpBlue.opacity(0.6) : (isDark ? Color.white.opacity(0.09) : Color(hex: "#E0DEDB")), lineWidth: focused ? 1.5 : 1))
                        )
                        .focused($focused)
                        .onChange(of: code) { _, val in
                            let filtered = val.filter { $0.isLetter || $0.isNumber }.uppercased()
                            if filtered != val || val.count > 6 { code = String(filtered.prefix(6)) }
                            error = nil
                        }

                    if let err = error {
                        Text(err)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(EcilyDesign.Colors.error)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }

                    Button {
                        guard canJoin, let user = userVM.user else { return }
                        focused = false
                        isJoining = true
                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                        Task {
                            do {
                                try await socialService.joinLeague(code: code, user: user)
                                UINotificationFeedbackGenerator().notificationOccurred(.success)
                                joined = true
                                try? await Task.sleep(nanoseconds: 900_000_000)
                                dismiss()
                            } catch {
                                self.error = error.localizedDescription
                            }
                            isJoining = false
                        }
                    } label: {
                        ZStack {
                            if isJoining { ProgressView().tint(.white) }
                            else if joined {
                                HStack(spacing: 8) {
                                    Image(systemName: "checkmark")
                                    Text("JOINED!")
                                }
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                            } else {
                                Text("JOIN LEAGUE")
                                    .font(.system(size: 14, weight: .black, design: .rounded))
                                    .foregroundStyle(.white)
                                    .tracking(0.8)
                            }
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 16)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(EcilyDesign.Colors.xpBlue.opacity(canJoin ? 1 : 0.45)))
                    }
                    .buttonStyle(PressableButtonStyle())
                    .disabled(!canJoin || isJoining || joined)
                    .animation(.easeInOut(duration: 0.18), value: canJoin)

                    Spacer()
                }
                .padding(.horizontal, 24)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                }
                ToolbarItem(placement: .principal) {
                    Text("JOIN LEAGUE")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .foregroundStyle(EcilyDesign.Colors.xpBlue)
                        .tracking(1.5)
                }
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { focused = true }
        }
    }
}
