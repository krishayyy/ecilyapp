// SocialService.swift
// ecily — All Firestore ops for social: friends, challenges, leaderboard

import Foundation
import Combine
import SwiftUI
import FirebaseFirestore
import FirebaseAuth

@MainActor
class SocialService: ObservableObject {

    // MARK: - Published state

    @Published var leaderboard: [LeaderboardEntry] = []
    @Published var friends: [FriendProfile] = []
    @Published var pendingRequests: [FriendRequest] = []
    @Published var activeChallenges: [StockChallenge] = []
    @Published var pendingChallenges: [StockChallenge] = []
    @Published var completedChallenges: [StockChallenge] = []
    @Published var myLeagues: [TradingLeague] = []
    @Published var leagueMembers: [String: [LeagueMemberStats]] = [:]  // leagueID → members
    @Published var leagueMatchups: [String: [LeagueMatchup]] = [:]     // leagueID → current-week matchups
    @Published var isLoading = false
    @Published var error: String?

    var pendingCount: Int { pendingChallenges.count + pendingRequests.count }

    let db = Firestore.firestore()
    private var creatorListener:  ListenerRegistration?
    private var opponentListener: ListenerRegistration?
    private var leaderboardListener: ListenerRegistration?
    var leagueListener: ListenerRegistration?
    private var bootstrappedUID: String?

    // Merged challenge buckets — mutated only on main thread
    private var challengesAsCreator:  [StockChallenge] = []
    private var challengesAsOpponent: [StockChallenge] = []

    // MARK: - Bootstrap

    func bootstrap(uid: String) {
        guard uid != bootstrappedUID else { return }   // idempotent — safe to call twice
        bootstrappedUID = uid
        teardown()                                     // clean up any prior listeners
        attachChallengeListener(uid: uid)
        attachLeagueListener(uid: uid)
        Task { await refreshLeaderboard(currentUID: uid) }
    }

    func teardown() {
        creatorListener?.remove()
        opponentListener?.remove()
        leaderboardListener?.remove()
        leagueListener?.remove()
        challengesAsCreator  = []
        challengesAsOpponent = []
        myLeagues = []
        bootstrappedUID = nil
    }

    // MARK: - Leaderboard

    func refreshLeaderboard(currentUID: String, blockedUIDs: [String] = []) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let snap = try await db.collection("leaderboard")
                .order(by: "returnPct", descending: true)
                .limit(to: 100)
                .getDocuments()

            // Drop blocked users before ranking so ranks stay contiguous
            let blocked = Set(blockedUIDs)
            let visibleDocs = snap.documents.filter { !blocked.contains($0.documentID) }

            var entries: [LeaderboardEntry] = []
            for (idx, doc) in visibleDocs.enumerated() {
                let d = doc.data()
                let entry = LeaderboardEntry(
                    id: doc.documentID,
                    displayName: d["displayName"] as? String ?? "—",
                    username: d["username"] as? String ?? "—",
                    returnPct: d["returnPct"] as? Double ?? 0,
                    streak: d["streak"] as? Int ?? 0,
                    level: d["level"] as? Int ?? 1,
                    rank: idx + 1,
                    isCurrentUser: doc.documentID == currentUID
                )
                entries.append(entry)
            }
            leaderboard = entries
        } catch {
            self.error = error.localizedDescription
        }
    }

    /// Call this whenever portfolio value changes and user is opted in
    func publishToLeaderboard(user: EcilyUser) async {
        guard user.isLeaderboardPublic, let uid = user.id else { return }
        let returnPct = AppConstants.startingPortfolioValue > 0
            ? ((user.portfolio.totalValue - AppConstants.startingPortfolioValue)
               / AppConstants.startingPortfolioValue) * 100
            : 0
        let data: [String: Any] = [
            "displayName": user.name,
            "username": user.username,
            "returnPct": returnPct,
            "streak": user.streak,
            "level": user.level,
            "updatedAt": FieldValue.serverTimestamp()
        ]
        try? await db.collection("leaderboard").document(uid).setData(data, merge: true)
    }

    func removeFromLeaderboard(uid: String) async {
        try? await db.collection("leaderboard").document(uid).delete()
    }

    // MARK: - Friends

    func searchUser(username: String) async -> FriendProfile? {
        let lower = username.lowercased().trimmingCharacters(in: .whitespaces)
        guard !lower.isEmpty else { return nil }
        do {
            // users/{uid} is owner-only now — search the public usernames index
            // instead (doc ID is the handle).
            let doc = try await db.collection("usernames").document(lower).getDocument()
            guard doc.exists, let d = doc.data(),
                  let uid = d["uid"] as? String, !uid.isEmpty else { return nil }
            let lb = try? await db.collection("leaderboard").document(uid).getDocument()
            return friendProfile(fromIndex: d, returnPct: lb?.data()?["returnPct"] as? Double ?? 0)
        } catch { return nil }
    }

    func sendFriendRequest(from sender: EcilyUser, toUID targetUID: String) async throws {
        guard let senderUID = sender.id else { return }
        // Add to target's pendingFriendRequests
        let req: [String: Any] = [
            "id": senderUID,
            "displayName": sender.name,
            "username": sender.username,
            "sentAt": Timestamp(date: Date())
        ]
        try await db.collection("users").document(targetUID)
            .updateData(["pendingFriendRequests": FieldValue.arrayUnion([req])])
    }

    func acceptFriendRequest(currentUID: String, requesterUID: String) async throws {
        // Mutual add
        try await db.collection("users").document(currentUID)
            .updateData(["friendIDs": FieldValue.arrayUnion([requesterUID])])
        try await db.collection("users").document(requesterUID)
            .updateData(["friendIDs": FieldValue.arrayUnion([currentUID])])
        // Remove the request
        try await removePendingRequest(currentUID: currentUID, requesterUID: requesterUID)
    }

    func declineFriendRequest(currentUID: String, requesterUID: String) async throws {
        try await removePendingRequest(currentUID: currentUID, requesterUID: requesterUID)
    }

    func removeFriend(currentUID: String, friendUID: String) async throws {
        try await db.collection("users").document(currentUID)
            .updateData(["friendIDs": FieldValue.arrayRemove([friendUID])])
        try await db.collection("users").document(friendUID)
            .updateData(["friendIDs": FieldValue.arrayRemove([currentUID])])
    }

    // MARK: - Block & Report (Apple guideline 1.2 — teen UGC safety)

    func blockUser(currentUID: String, blockedUID: String) async throws {
        try await db.collection("users").document(currentUID)
            .updateData(["blockedUIDs": FieldValue.arrayUnion([blockedUID])])
        // Blocking also severs the friendship both ways
        try? await removeFriend(currentUID: currentUID, friendUID: blockedUID)
    }

    func reportUser(reporterUID: String, reportedUID: String, reportedUsername: String, reason: String, context: String) async throws {
        // Rules cap reason ≤ 100 / context ≤ 500 chars — truncate client-side
        // so a long string can't turn into a silent permission failure.
        let data: [String: Any] = [
            "reporterUID": reporterUID,
            "reportedUID": reportedUID,
            "reportedUsername": reportedUsername,
            "reason": String(reason.prefix(100)),
            "context": String(context.prefix(500)),
            "createdAt": FieldValue.serverTimestamp()
        ]
        try await db.collection("reports").document().setData(data)
    }

    func loadFriends(friendIDs: [String], blockedUIDs: [String] = []) async {
        let visibleIDs = friendIDs.filter { !blockedUIDs.contains($0) }
        guard !visibleIDs.isEmpty else { friends = []; return }
        do {
            // Firestore whereIn supports max 30; chunk if needed
            var profiles: [FriendProfile] = []
            let chunks = stride(from: 0, to: visibleIDs.count, by: 30).map {
                Array(visibleIDs[$0..<min($0 + 30, visibleIDs.count)])
            }
            for chunk in chunks {
                // users/{uid} is owner-only now — read the public usernames
                // index, then merge each friend's leaderboard return (if any).
                let snap = try await db.collection("usernames")
                    .whereField("uid", in: chunk)
                    .getDocuments()
                var returns: [String: Double] = [:]   // uid → returnPct
                if let lbSnap = try? await db.collection("leaderboard")
                    .whereField(FieldPath.documentID(), in: chunk)
                    .getDocuments() {
                    for doc in lbSnap.documents {
                        returns[doc.documentID] = doc.data()["returnPct"] as? Double ?? 0
                    }
                }
                profiles += snap.documents.compactMap { doc in
                    let d = doc.data()
                    let uid = d["uid"] as? String ?? ""
                    return friendProfile(fromIndex: d, returnPct: returns[uid] ?? 0)
                }
            }
            friends = profiles.sorted { $0.portfolioReturnPct > $1.portfolioReturnPct }
        } catch { self.error = error.localizedDescription }
    }

    // MARK: - Challenges

    private func attachChallengeListener(uid: String) {
        // Firestore OR queries across different fields aren't supported,
        // so we use two separate listeners merged on the main actor.
        creatorListener = db.collection("challenges")
            .whereField("creatorID", isEqualTo: uid)
            .addSnapshotListener { [weak self] snap, _ in
                let docs = snap?.documents.compactMap { try? $0.data(as: StockChallenge.self) } ?? []
                Task { @MainActor [weak self] in
                    self?.challengesAsCreator = docs
                    self?.mergeChallengeLists(currentUID: uid)
                }
            }

        opponentListener = db.collection("challenges")
            .whereField("opponentID", isEqualTo: uid)
            .addSnapshotListener { [weak self] snap, _ in
                let docs = snap?.documents.compactMap { try? $0.data(as: StockChallenge.self) } ?? []
                Task { @MainActor [weak self] in
                    self?.challengesAsOpponent = docs
                    self?.mergeChallengeLists(currentUID: uid)
                }
            }
    }

    private func mergeChallengeLists(currentUID: String) {
        let all = (challengesAsCreator + challengesAsOpponent).sorted { $0.createdAt > $1.createdAt }
        activeChallenges    = all.filter { $0.status == .active }
        pendingChallenges   = all.filter { $0.status == .pending && $0.opponentID == currentUID }
        completedChallenges = all.filter { $0.isComplete }
    }

    func createChallenge(
        creator: EcilyUser,
        opponentUID: String,
        opponentName: String,
        opponentUsername: String,
        startingAmount: Double,
        durationDays: Int,
        targetReturnPct: Double?,
        message: String?
    ) async throws {
        // Use uid (Firebase Auth UID, always set) not id (Firestore DocumentID, can be nil before first save)
        let creatorUID = creator.uid.isEmpty ? creator.id ?? "" : creator.uid
        guard !creatorUID.isEmpty else { throw SocialError.notSignedIn }
        let ref = db.collection("challenges").document()
        let challenge = StockChallenge(
            id: ref.documentID,
            creatorID: creatorUID,
            creatorName: creator.name,
            creatorUsername: creator.username,
            opponentID: opponentUID,
            opponentName: opponentName,
            opponentUsername: opponentUsername,
            startingAmount: startingAmount,
            durationDays: durationDays,
            targetReturnPct: targetReturnPct,
            message: message,
            status: .pending,
            createdAt: Date(),
            startedAt: nil,
            endsAt: nil,
            creatorPortfolio: .fresh(startingAmount: startingAmount),
            opponentPortfolio: .fresh(startingAmount: startingAmount),
            winnerID: nil
        )
        try ref.setData(from: challenge)
    }

    func acceptChallenge(_ challenge: StockChallenge) async throws {
        guard let id = challenge.id else { return }
        let start = Date()
        let end = Calendar.current.date(
            byAdding: .day, value: challenge.durationDays, to: start
        )
        try await db.collection("challenges").document(id).updateData([
            "status": ChallengeStatus.active.rawValue,
            "startedAt": Timestamp(date: start),
            "endsAt": end.map { Timestamp(date: $0) } as Any
        ])
    }

    func declineChallenge(_ challenge: StockChallenge) async throws {
        guard let id = challenge.id else { return }
        try await db.collection("challenges").document(id)
            .updateData(["status": StockChallenge.ChallengeStatus.declined.rawValue])
    }

    // MARK: - Challenge Trading
    //
    // Competitive trades execute SERVER-SIDE via the executeTrade Cloud
    // Function (functions/index.js): the client sends only symbol + shares,
    // and the server resolves the live market price before mutating the
    // portfolio with the Admin SDK. Firestore rules reject direct client
    // writes to challenge portfolios, so a tampered client cannot fabricate
    // fills at made-up prices. The UI's quote is display-only.

    func challengeBuy(challengeID: String, symbol: String, shares: Double) async throws {
        try await CompetitiveTradeAPI.call(
            .challengeBuy, id: challengeID, symbol: symbol, shares: shares
        )
    }

    func challengeSell(challengeID: String, symbol: String, shares: Double) async throws {
        try await CompetitiveTradeAPI.call(
            .challengeSell, id: challengeID, symbol: symbol, shares: shares
        )
    }

    /// Mark-to-market + expiry settlement happen server-side too: the function
    /// fetches its own quotes, so a tampered client can't inflate currentPrice
    /// to steal a win. `stockService` is retained for call-site compatibility;
    /// the server is the price authority now.
    func refreshChallengePrices(_ challenge: StockChallenge, stockService: StockService) async throws {
        guard let id = challenge.id, challenge.status == .active else { return }
        try await CompetitiveTradeAPI.call(.challengeRefresh, id: id)
    }

    // MARK: - Helpers

    private func removePendingRequest(currentUID: String, requesterUID: String) async throws {
        // Fetch current requests, filter out the one we're removing, write back
        let doc = try await db.collection("users").document(currentUID).getDocument()
        let existing = doc.data()?["pendingFriendRequests"] as? [[String: Any]] ?? []
        let filtered = existing.filter { ($0["id"] as? String) != requesterUID }
        try await db.collection("users").document(currentUID)
            .updateData(["pendingFriendRequests": filtered])
    }

    private func friendProfile(fromIndex d: [String: Any], returnPct: Double) -> FriendProfile? {
        guard let uid = d["uid"] as? String else { return nil }
        return FriendProfile(
            id: uid,
            displayName: d["displayName"] as? String ?? "—",
            username: d["username"] as? String ?? "—",
            level: d["level"] as? Int ?? 1,
            streak: d["streak"] as? Int ?? 0,
            portfolioReturnPct: returnPct,
            activeChallengeCount: 0
        )
    }
}

// MARK: - Errors

enum SocialError: LocalizedError {
    case notSignedIn, challengeNotFound, notParticipant, insufficientFunds, insufficientShares
    case priceOutOfSync, priceUnavailable

    var errorDescription: String? {
        switch self {
        case .notSignedIn:      return "You need to be signed in."
        case .challengeNotFound:return "Challenge not found."
        case .notParticipant:   return "You're not part of this challenge."
        case .insufficientFunds:return "Not enough cash in your challenge portfolio."
        case .insufficientShares: return "You don't own that many shares."
        case .priceOutOfSync:   return "That quote went stale. Refresh the price and try again."
        case .priceUnavailable: return "Couldn't confirm the live price. Try again in a moment."
        }
    }
}

// Make ChallengeStatus accessible at top level for Firestore updateData calls
typealias ChallengeStatus = StockChallenge.ChallengeStatus
