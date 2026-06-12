// SocialModels.swift
// ecily — Social layer: challenges, leaderboard, friends

import Foundation
import SwiftUI
import FirebaseFirestore

// MARK: - Challenge

struct StockChallenge: Codable, Identifiable {
    @DocumentID var id: String?
    var creatorID: String
    var creatorName: String
    var creatorUsername: String
    var opponentID: String
    var opponentName: String
    var opponentUsername: String

    var startingAmount: Double       // cash each player starts with
    var durationDays: Int            // 0 = open-ended (first to reach target)
    var targetReturnPct: Double?     // optional: first to X% wins
    var message: String?             // trash-talk / challenge message

    var status: ChallengeStatus
    var createdAt: Date
    var startedAt: Date?
    var endsAt: Date?

    var creatorPortfolio: ChallengePortfolio
    var opponentPortfolio: ChallengePortfolio
    var winnerID: String?

    // Computed — not stored
    var creatorReturnPct: Double {
        startingAmount > 0
            ? ((creatorPortfolio.totalValue - startingAmount) / startingAmount) * 100
            : 0
    }
    var opponentReturnPct: Double {
        startingAmount > 0
            ? ((opponentPortfolio.totalValue - startingAmount) / startingAmount) * 100
            : 0
    }
    var isComplete: Bool { status == .completed || status == .declined || status == .expired }

    var displayDuration: String {
        if let target = targetReturnPct { return "First to +\(Int(target))%" }
        if durationDays == 1 { return "1 day" }
        return "\(durationDays) days"
    }

    var timeRemainingText: String {
        guard let end = endsAt else { return "Open" }
        let diff = end.timeIntervalSinceNow
        if diff <= 0 { return "Ended" }
        let hours = Int(diff / 3600)
        let days  = hours / 24
        if days > 1  { return "\(days)d left" }
        if hours > 1 { return "\(hours)h left" }
        return "Ending soon"
    }

    enum ChallengeStatus: String, Codable {
        case pending   = "pending"    // sent, waiting for opponent
        case active    = "active"     // accepted, game on
        case completed = "completed"  // time up or target hit
        case declined  = "declined"
        case expired   = "expired"    // opponent never responded (48h)
    }

    // Firestore document path
    static let collection = "challenges"

    func portfolioFor(uid: String) -> ChallengePortfolio? {
        if uid == creatorID  { return creatorPortfolio }
        if uid == opponentID { return opponentPortfolio }
        return nil
    }

    mutating func updatePortfolio(_ portfolio: ChallengePortfolio, forUID uid: String) {
        if uid == creatorID  { creatorPortfolio  = portfolio }
        if uid == opponentID { opponentPortfolio = portfolio }
    }
}

// MARK: - Challenge Portfolio

struct ChallengePortfolio: Codable {
    var cash: Double
    var holdings: [Portfolio.Holding]

    var totalValue: Double {
        cash + holdings.reduce(0) { $0 + $1.currentValue }
    }

    static func fresh(startingAmount: Double) -> ChallengePortfolio {
        ChallengePortfolio(cash: startingAmount, holdings: [])
    }
}

// MARK: - Leaderboard Entry

struct LeaderboardEntry: Identifiable {
    let id: String          // uid
    let displayName: String
    let username: String
    let returnPct: Double
    let streak: Int
    let level: Int
    let rank: Int           // 1-indexed, set client-side after sort
    var isCurrentUser: Bool = false

    var returnColor: Color {
        returnPct >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
    }

    var returnText: String {
        String(format: "%@%.2f%%", returnPct >= 0 ? "+" : "", returnPct)
    }

    /// SF Symbol for podium ranks (1–3); nil for everyone else —
    /// call sites render `Image(systemName:)` tinted with `rankBadgeColor`,
    /// falling back to `Text("\(rank)")` when nil.
    var rankBadgeSymbol: String? {
        switch rank {
        case 1: return "trophy.fill"
        case 2, 3: return "medal.fill"
        default: return nil
        }
    }

    /// Gold / silver / bronze tones for the podium symbols.
    var rankBadgeColor: Color {
        switch rank {
        case 1: return Color(hex: "#C9A96E")   // gold
        case 2: return Color(hex: "#AEB4BD")   // silver
        case 3: return Color(hex: "#B98860")   // bronze
        default: return EcilyDesign.Colors.textSecondary
        }
    }

    // Reward tiers
    var rewardCoins: Int {
        switch rank {
        case 1:     return 500
        case 2:     return 300
        case 3:     return 150
        case 4...10: return 50
        default:     return 0
        }
    }
}

// MARK: - Friend Profile

struct FriendProfile: Identifiable {
    let id: String          // uid
    let displayName: String
    let username: String
    let level: Int
    let streak: Int
    let portfolioReturnPct: Double
    let activeChallengeCount: Int

    var returnText: String {
        String(format: "%@%.2f%%", portfolioReturnPct >= 0 ? "+" : "", portfolioReturnPct)
    }

    var returnColor: Color {
        portfolioReturnPct >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
    }
}

// MARK: - Friend Request

struct FriendRequest: Codable, Identifiable, Equatable {
    let id: String          // the requester's uid
    let displayName: String
    let username: String
    let sentAt: Date

    enum CodingKeys: String, CodingKey {
        case id, displayName, username, sentAt
    }
}

// MARK: - Trading League

struct TradingLeague: Codable, Identifiable {
    @DocumentID var id: String?
    var name: String
    var commissionerUID: String
    var joinCode: String              // 6-char alphanumeric
    var memberIDs: [String]
    var memberDisplayNames: [String: String]   // uid → display name
    var memberUsernames: [String: String]      // uid → @username
    var status: LeagueStatus
    var startingCash: Double          // default 10_000
    var seasonWeeks: Int              // default 6
    var currentWeek: Int              // 0 = not started
    var weekStartDate: Date?
    var weekEndDate: Date?
    var seasonStartValue: Double = 0   // portfolio totalValue when the season began
    var maxMembers: Int               // 4–8
    var createdAt: Date
    var isSettling: Bool?             // transient lock — set atomically during week settlement
    var settlingStartedAt: Date?      // used to reclaim stale locks (crash recovery)

    enum LeagueStatus: String, Codable {
        case forming   = "forming"    // waiting for players, not yet started
        case active    = "active"     // season running
        case completed = "completed"  // season over
    }

    static let collection = "leagues"

    var isFull: Bool { memberIDs.count >= maxMembers }
    var canStart: Bool { memberIDs.count >= 2 && status == .forming }
    var daysLeftInWeek: Int {
        guard let end = weekEndDate else { return 0 }
        return max(0, Calendar.current.dateComponents([.day], from: Date(), to: end).day ?? 0)
    }
    var weekLabel: String {
        currentWeek == 0 ? "Not started" : "Week \(currentWeek) of \(seasonWeeks)"
    }
}

// MARK: - League Member Stats

struct LeagueMemberStats: Codable, Identifiable {
    var id: String           // uid
    var displayName: String
    var username: String
    var wins: Int
    var losses: Int
    var portfolio: ChallengePortfolio
    var weekStartValue: Double       // portfolio value snapshotted at week start
    var seasonStartValue: Double?    // portfolio value snapshotted at season start
    var joinedAt: Date

    var rank: Int = 0                // computed client-side, not stored

    var currentWeekReturnPct: Double {
        guard weekStartValue > 0 else { return 0 }
        return ((portfolio.totalValue - weekStartValue) / weekStartValue) * 100
    }

    var seasonReturnPct: Double {
        guard let seasonStartValue, seasonStartValue > 0 else { return currentWeekReturnPct }
        return ((portfolio.totalValue - seasonStartValue) / seasonStartValue) * 100
    }

    var winPct: Double {
        let total = wins + losses
        return total > 0 ? Double(wins) / Double(total) : 0
    }

    var recordText: String { "\(wins)–\(losses)" }
}

// MARK: - League Matchup

struct LeagueMatchup: Codable, Identifiable {
    var id: String            // "w{week}_{uid1}_{uid2}" — uid1 < uid2 alphabetically
    var leagueID: String
    var week: Int
    var player1UID: String
    var player1Name: String
    var player2UID: String
    var player2Name: String
    var player1ReturnPct: Double
    var player2ReturnPct: Double
    var winnerUID: String?
    var status: MatchupStatus

    enum MatchupStatus: String, Codable {
        case active, completed
    }

    func returnPct(for uid: String) -> Double {
        uid == player1UID ? player1ReturnPct : player2ReturnPct
    }
    func opponentUID(for uid: String) -> String {
        uid == player1UID ? player2UID : player1UID
    }
    func opponentName(for uid: String) -> String {
        uid == player1UID ? player2Name : player1Name
    }
    func isWinning(uid: String) -> Bool {
        returnPct(for: uid) >= returnPct(for: opponentUID(for: uid))
    }
    var gap: Double { abs(player1ReturnPct - player2ReturnPct) }
}

// MARK: - Stock Playlist

struct StockPlaylist: Codable, Identifiable {
    @DocumentID var id: String?
    var ownerUID: String
    var ownerDisplayName: String
    var ownerUsername: String
    var name: String
    var tagline: String
    var symbols: [String]
    var accentHex: String        // one of presetAccents
    var isPublic: Bool
    var followerUIDs: [String]
    var createdAt: Date
    var updatedAt: Date

    static let collection = "playlists"

    static let presetAccents: [String] = [
        "#5EA88A",   // sage green
        "#7B8FD4",   // periwinkle
        "#C9A96E",   // gold
        "#A07BC4",   // violet
        "#C46E6E",   // rose
        "#4A8FAD",   // teal
    ]

    var followerCount: Int { followerUIDs.count }

    func avgChangePct(from quotes: [String: StockQuote]) -> Double {
        let fetched = symbols.compactMap { quotes[$0] }
        guard !fetched.isEmpty else { return 0 }
        return fetched.reduce(0.0) { $0 + $1.changePercent } / Double(fetched.count)
    }
}

// MARK: - Challenge Tip  (Cily-powered guidance for research)

struct ChallengeTip {
    let headline: String
    let body: String
    let icon: String

    static let researchTips: [ChallengeTip] = [
        ChallengeTip(
            headline: "Look at the trend",
            body: "A stock that's been going up for 3+ months has momentum. Don't pick based on one big day.",
            icon: "chart.line.uptrend.xyaxis"
        ),
        ChallengeTip(
            headline: "Pick a sector you know",
            body: "Invest in what you understand. Tech, gaming, food — if you use it, you can judge it.",
            icon: "lightbulb.fill"
        ),
        ChallengeTip(
            headline: "Diversify, even here",
            body: "Putting all your challenge money into one stock is a coin flip. Split across 2-3.",
            icon: "square.grid.2x2.fill"
        ),
        ChallengeTip(
            headline: "Earnings matter",
            body: "Companies that keep making more money tend to have rising stocks. Check if they're profitable.",
            icon: "dollarsign.circle.fill"
        ),
        ChallengeTip(
            headline: "Ignore the noise",
            body: "One bad news day doesn't kill a great company. Zoom out to the 3-month chart.",
            icon: "waveform.slash"
        ),
        ChallengeTip(
            headline: "Volume = conviction",
            body: "A stock moving up on high volume means a lot of people believe in it. Low volume moves are risky.",
            icon: "person.3.fill"
        ),
    ]
}
