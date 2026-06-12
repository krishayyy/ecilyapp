//
//  HomeRetentionCards.swift
//  ecily
//
//  Home screen propulsion components:
//   - HomeLeagueSection: rank-led league standing row + delta to the next
//     rank up, shown only when the user is already in a league. Also caches
//     the standing for NotificationPlanner's weekly league nudge.
//
//  (MilestoneStripView retired — the next milestone now renders as a
//   one-line footer inside HomeView.statsRow.)

import SwiftUI

// MARK: - League Section

struct HomeLeagueSection: View {
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var socialService: SocialService
    @Environment(\.colorScheme) private var colorScheme

    let onOpenLeague: () -> Void

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }
    private var textTertiary: Color  { isDark ? Color.white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28) }
    /// The league row rides the user accent — no third green on the screen.
    private var accent: Color        { userVM.accentColor }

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

    var body: some View {
        Group {
            // Only render when the user is already in a league — the join
            // nudge no longer lives on Home.
            if let league {
                leagueRow(league)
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

    // MARK: Rank-led row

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

    // Structurally distinct from every card above it: the rank number leads
    // the row — no eyebrow, no 44pt circle icon, no "Label ›" column.
    private func leagueRow(_ league: TradingLeague) -> some View {
        Button {
            Haptics.medium()
            onOpenLeague()
        } label: {
            leagueRowLabel(league)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("League: \(league.name)")
        .accessibilityValue(
            myStats.map { "Rank \($0.rank) of \(league.memberIDs.count). \(standingLine)" }
                ?? standingLine
        )
        .accessibilityHint("Opens league standings")
    }

    private func leagueRowLabel(_ league: TradingLeague) -> some View {
        HStack(spacing: 14) {
            leagueRowLeading
                .frame(minWidth: 40, alignment: .leading)

            VStack(alignment: .leading, spacing: 3) {
                leagueRowTitle(league)
                Text(standingLine)
                    .font(EcilyDesign.Fonts.display(12, weight: .medium))
                    .foregroundStyle(textSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                .foregroundStyle(textTertiary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(leagueRowBackground)
    }

    @ViewBuilder
    private var leagueRowLeading: some View {
        // Leading rank (or trophy while the league is still forming)
        if let me = myStats, me.rank > 0 {
            Text("#\(me.rank)")
                .font(EcilyDesign.Fonts.display(24, weight: .black).monospacedDigit())
                .foregroundStyle(textPrimary)
        } else {
            Image(systemName: "trophy.fill")
                .font(EcilyDesign.Fonts.display(16, weight: .semibold))
                .foregroundStyle(accent)
        }
    }

    private func leagueRowTitle(_ league: TradingLeague) -> some View {
        HStack(spacing: 6) {
            if let me = myStats, me.rank > 0 {
                Text("of \(league.memberIDs.count) · \(league.name)")
                    .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                    .foregroundStyle(textPrimary)
                    .lineLimit(1)
                if me.rank == 1 {
                    Image(systemName: "crown.fill")
                        .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                        .foregroundStyle(accent)
                }
            } else {
                Text(league.name)
                    .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                    .foregroundStyle(textPrimary)
                    .lineLimit(1)
            }
            if league.status == .active {
                Text(league.weekLabel.uppercased())
                    .font(EcilyDesign.Fonts.display(9, weight: .black))
                    .foregroundStyle(accent)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(accent.opacity(isDark ? 0.14 : 0.10)))
            }
        }
    }

    private var leagueRowBackground: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(isDark ? Color.white.opacity(0.04) : Color.white.opacity(0.70))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05), lineWidth: 1)
            )
    }
}
