//
//  HomeRetentionCards.swift
//  ecily
//
//  Home screen propulsion cards:
//   - MilestoneStripView: exactly ONE next milestone with progress — never a wall.
//   - HomeLeagueSection: league standing + delta to the next rank up, or a
//     "join a league" nudge once the user is invested (5+ lessons). Also
//     caches the standing for NotificationPlanner's weekly league nudge.

import SwiftUI

// MARK: - Shared glass card surface (matches HomeView.card)

private struct HomeGlassCard: ViewModifier {
    let isDark: Bool
    let accent: Color

    func body(content: Content) -> some View {
        content.background(
            Group {
                if isDark {
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
                        .fill(Color.white.opacity(0.07))
                        .overlay(
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
                                .stroke(Color.white.opacity(0.09), lineWidth: 1)
                        )
                } else {
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
                        .fill(Color.white.opacity(0.88))
                        .shadow(color: accent.opacity(0.08), radius: 24, y: 6)
                        .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
                }
            }
        )
    }
}

// MARK: - Milestone Strip

struct MilestoneStripView: View {
    let milestone: Milestone

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(milestone.tint.opacity(isDark ? 0.16 : 0.11))
                    .frame(width: 40, height: 40)
                Image(systemName: milestone.icon)
                    .font(EcilyDesign.Fonts.sans(15, weight: .bold))
                    .foregroundStyle(milestone.tint)
            }

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Text("NEXT MILESTONE")
                        .font(EcilyDesign.Fonts.display(9, weight: .black))
                        .foregroundStyle(milestone.tint.opacity(0.7))
                        .tracking(1.8)
                    Spacer()
                    Text(milestone.detail)
                        .font(EcilyDesign.Fonts.display(11, weight: .semibold).monospacedDigit())
                        .foregroundStyle(textSecondary)
                }

                Text(milestone.title)
                    .font(EcilyDesign.Fonts.display(15, weight: .bold))
                    .foregroundStyle(textPrimary)
                    .lineLimit(1)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.07))
                            .frame(height: 5)
                        Capsule()
                            .fill(milestone.tint)
                            .frame(
                                width: (appeared || reduceMotion)
                                    ? max(geo.size.width * milestone.progress, milestone.progress > 0 ? 6 : 0)
                                    : 0,
                                height: 5
                            )
                            .animation(
                                reduceMotion ? nil : EcilyMotion.fill.delay(0.15),
                                value: appeared
                            )
                    }
                }
                .frame(height: 5)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .modifier(HomeGlassCard(isDark: isDark, accent: milestone.tint))
        .onAppear { appeared = true }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Next milestone: \(milestone.title)")
        .accessibilityValue(milestone.detail)
    }
}

// MARK: - League Section

struct HomeLeagueSection: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @Environment(\.colorScheme) private var colorScheme

    let onOpenLeague: () -> Void

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }
    private var leagueTint: Color    { EcilyDesign.Colors.wallStreetGreen }

    private var league: TradingLeague? {
        socialService.myLeagues.first { $0.status == .active }
            ?? socialService.myLeagues.first { $0.status == .forming }
    }

    private var myStats: LeagueMemberStats? {
        guard let lid = league?.id, let uid = userVM.user?.uid else { return nil }
        return socialService.leagueMembers[lid]?.first { $0.id == uid }
    }

    /// Member one rank above me — the one to chase.
    private var rivalAbove: LeagueMemberStats? {
        guard let lid = league?.id, let me = myStats, me.rank > 1 else { return nil }
        return socialService.leagueMembers[lid]?.first { $0.rank == me.rank - 1 }
    }

    private var lessonsDone: Int { userVM.user?.completedLessons.count ?? 0 }

    var body: some View {
        Group {
            if let league {
                leagueCard(league)
            } else if lessonsDone >= 5 {
                joinNudge
            }
        }
        .task(id: league?.id) {
            guard let league, let lid = league.id else {
                NotificationPlanner.clearLeagueSnapshot()
                return
            }
            if socialService.leagueMembers[lid] == nil {
                await socialService.loadLeagueMembers(leagueID: lid)
            }
            // Cache the standing so the weekly league notification can read
            // it cheaply at schedule time.
            if let me = myStats {
                NotificationPlanner.cacheLeagueSnapshot(
                    name: league.name, rank: me.rank, memberCount: league.memberIDs.count
                )
            } else {
                NotificationPlanner.cacheLeagueSnapshot(
                    name: league.name, rank: 0, memberCount: league.memberIDs.count
                )
            }
        }
    }

    // MARK: Rank card

    private var standingLine: String {
        guard let league else { return "" }
        if league.status == .forming {
            return "Waiting on players · code \(league.joinCode)"
        }
        guard let me = myStats else { return league.weekLabel }
        if me.rank == 1 {
            return "Top of the table — defend it"
        }
        if let rival = rivalAbove {
            let gap = rival.currentWeekReturnPct - me.currentWeekReturnPct
            return String(format: "%.1f%% behind #%d this week", max(gap, 0), me.rank - 1)
        }
        return league.weekLabel
    }

    private func leagueCard(_ league: TradingLeague) -> some View {
        Button {
            Haptics.medium()
            onOpenLeague()
        } label: {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text("YOUR LEAGUE")
                            .font(EcilyDesign.Fonts.display(10, weight: .black))
                            .foregroundStyle(leagueTint.opacity(0.7))
                            .tracking(2)
                        if league.status == .active {
                            Text(league.weekLabel.uppercased())
                                .font(EcilyDesign.Fonts.display(9, weight: .black))
                                .foregroundStyle(leagueTint)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(leagueTint.opacity(isDark ? 0.14 : 0.10)))
                        }
                    }

                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        if let me = myStats, me.rank > 0 {
                            Text("#\(me.rank)")
                                .font(EcilyDesign.Fonts.display(24, weight: .black).monospacedDigit())
                                .foregroundStyle(me.rank == 1 ? EcilyDesign.Colors.gold : textPrimary)
                            Text("of \(league.memberIDs.count) · \(league.name)")
                                .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                                .foregroundStyle(textSecondary)
                                .lineLimit(1)
                        } else {
                            Text(league.name)
                                .font(EcilyDesign.Fonts.display(18, weight: .bold))
                                .foregroundStyle(textPrimary)
                                .lineLimit(1)
                        }
                    }

                    Text(standingLine)
                        .font(EcilyDesign.Fonts.display(13, weight: .medium))
                        .foregroundStyle(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .trailing, spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(leagueTint.opacity(isDark ? 0.12 : 0.08))
                            .frame(width: 44, height: 44)
                        Image(systemName: myStats?.rank == 1 ? "crown.fill" : "trophy.fill")
                            .font(EcilyDesign.Fonts.display(16, weight: .semibold))
                            .foregroundStyle(myStats?.rank == 1 ? EcilyDesign.Colors.gold : leagueTint)
                    }
                    HStack(spacing: 3) {
                        Text("Standings")
                            .font(EcilyDesign.Fonts.display(12, weight: .medium))
                            .foregroundStyle(leagueTint.opacity(0.75))
                        Image(systemName: "chevron.right")
                            .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                            .foregroundStyle(leagueTint.opacity(0.55))
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 20)
            .modifier(HomeGlassCard(isDark: isDark, accent: leagueTint))
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("League: \(league.name)")
        .accessibilityValue(
            myStats.map { "Rank \($0.rank) of \(league.memberIDs.count). \(standingLine)" }
                ?? standingLine
        )
        .accessibilityHint("Opens league standings")
    }

    // MARK: Join nudge

    private var joinNudge: some View {
        Button {
            Haptics.medium()
            onOpenLeague()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(leagueTint.opacity(isDark ? 0.12 : 0.08))
                        .frame(width: 44, height: 44)
                    Image(systemName: "person.3.fill")
                        .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                        .foregroundStyle(leagueTint)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("JOIN A LEAGUE")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundStyle(leagueTint.opacity(0.7))
                        .tracking(2)
                    Text("Trade against friends")
                        .font(EcilyDesign.Fonts.display(16, weight: .bold))
                        .foregroundStyle(textPrimary)
                    Text("Six-week seasons, fake cash, real bragging rights.")
                        .font(EcilyDesign.Fonts.display(12, weight: .medium))
                        .foregroundStyle(textSecondary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundStyle(leagueTint.opacity(0.55))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .modifier(HomeGlassCard(isDark: isDark, accent: leagueTint))
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Join a league")
        .accessibilityHint("Opens leagues, where you can create or join one")
    }
}
