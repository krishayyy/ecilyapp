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

    /// Fetches a fresh, uncached quote and verifies the client's claimed price
    /// against it. The trade always executes at the live price; the claimed
    /// price is only sanity-checked. >2% divergence means either a stale quote
    /// on a slow connection or a tampered client — both should re-quote, not fill.
    private static func authoritativePrice(symbol: String, claimed: Double) async throws -> Double {
        let live = try await StockService.loadQuote(symbol: symbol).price
        guard live > 0 else { throw SocialError.priceUnavailable }
        guard abs(live - claimed) <= live * 0.02 else { throw SocialError.priceOutOfSync }
        return live
    }

    func challengeBuy(
        challengeID: String,
        uid: String,
        isCreator: Bool,
        symbol: String,
        shares: Double,
        price: Double
    ) async throws {
        // Competitive trades execute at a freshly fetched market price, not the
        // UI's quote — a modified client can't fabricate fills other players see.
        let price = try await Self.authoritativePrice(symbol: symbol, claimed: price)
        let cost = shares * price
        let portfolioKey = isCreator ? "creatorPortfolio" : "opponentPortfolio"
        let ref = db.collection("challenges").document(challengeID)

        var tradeError: Error?
        var completedChallenge: (winnerID: String, targetHit: Bool)?

        _ = try await db.runTransaction { transaction, errorPointer in
            let snap: DocumentSnapshot
            do { snap = try transaction.getDocument(ref) }
            catch let e as NSError { errorPointer?.pointee = e; return nil }

            guard var challenge = try? snap.data(as: StockChallenge.self) else {
                tradeError = SocialError.challengeNotFound; return nil
            }
            guard var portfolio = challenge.portfolioFor(uid: uid) else {
                tradeError = SocialError.notParticipant; return nil
            }
            guard portfolio.cash >= cost else {
                tradeError = SocialError.insufficientFunds; return nil
            }

            portfolio.cash -= cost
            if let idx = portfolio.holdings.firstIndex(where: { $0.symbol == symbol }) {
                let existing = portfolio.holdings[idx]
                let totalShares = existing.shares + shares
                let avgPrice = ((existing.avgBuyPrice * existing.shares) + (price * shares)) / totalShares
                portfolio.holdings[idx] = Portfolio.Holding(
                    symbol: symbol, shares: totalShares, avgBuyPrice: avgPrice, currentPrice: price
                )
            } else {
                portfolio.holdings.append(Portfolio.Holding(
                    symbol: symbol, shares: shares, avgBuyPrice: price, currentPrice: price
                ))
            }
            challenge.updatePortfolio(portfolio, forUID: uid)

            guard let encoded = try? Firestore.Encoder().encode(portfolio) else { return nil }
            transaction.updateData([portfolioKey: encoded], forDocument: ref)

            // Check if target return hit
            if let target = challenge.targetReturnPct {
                let myReturn = isCreator ? challenge.creatorReturnPct : challenge.opponentReturnPct
                if myReturn >= target {
                    completedChallenge = (winnerID: uid, targetHit: true)
                    transaction.updateData([
                        "status": StockChallenge.ChallengeStatus.completed.rawValue,
                        "winnerID": uid
                    ], forDocument: ref)
                }
            }
            return nil
        }
        if let err = tradeError { throw err }
        _ = completedChallenge // winner update was applied inside the transaction
    }

    func challengeSell(
        challengeID: String,
        uid: String,
        isCreator: Bool,
        symbol: String,
        shares: Double,
        price: Double
    ) async throws {
        // Same authority rule as challengeBuy: sells fill at the live price.
        let price = try await Self.authoritativePrice(symbol: symbol, claimed: price)
        let portfolioKey = isCreator ? "creatorPortfolio" : "opponentPortfolio"
        let ref = db.collection("challenges").document(challengeID)

        var tradeError: Error?

        _ = try await db.runTransaction { transaction, errorPointer in
            let snap: DocumentSnapshot
            do { snap = try transaction.getDocument(ref) }
            catch let e as NSError { errorPointer?.pointee = e; return nil }

            guard var challenge = try? snap.data(as: StockChallenge.self) else {
                tradeError = SocialError.challengeNotFound; return nil
            }
            guard var portfolio = challenge.portfolioFor(uid: uid) else {
                tradeError = SocialError.notParticipant; return nil
            }
            guard let idx = portfolio.holdings.firstIndex(where: { $0.symbol == symbol }),
                  portfolio.holdings[idx].shares >= shares - 0.00001 else {
                tradeError = SocialError.insufficientShares; return nil
            }

            portfolio.cash += shares * price
            let remaining = portfolio.holdings[idx].shares - shares
            if remaining < 0.0001 {
                portfolio.holdings.remove(at: idx)
            } else {
                portfolio.holdings[idx] = Portfolio.Holding(
                    symbol: symbol, shares: remaining,
                    avgBuyPrice: portfolio.holdings[idx].avgBuyPrice, currentPrice: price
                )
            }
            challenge.updatePortfolio(portfolio, forUID: uid)

            guard let encoded = try? Firestore.Encoder().encode(portfolio) else { return nil }
            transaction.updateData([portfolioKey: encoded], forDocument: ref)
            return nil
        }
        if let err = tradeError { throw err }
    }

    func refreshChallengePrices(_ challenge: StockChallenge, stockService: StockService) async throws {
        guard let id = challenge.id else { return }
        guard challenge.status == .active else { return }

        // Gather all symbols
        let allSymbols = Set(
            challenge.creatorPortfolio.holdings.map(\.symbol) +
            challenge.opponentPortfolio.holdings.map(\.symbol)
        )
        guard !allSymbols.isEmpty else { return }

        // Fetch quotes concurrently
        var prices: [String: Double] = [:]
        try await withThrowingTaskGroup(of: (String, Double).self) { group in
            for sym in allSymbols {
                group.addTask {
                    let quote = try await stockService.fetchQuote(symbol: sym)
                    return (sym, quote.price)
                }
            }
            for try await (sym, price) in group { prices[sym] = price }
        }

        // Update holdings with current prices
        func update(_ portfolio: ChallengePortfolio) -> ChallengePortfolio {
            var p = portfolio
            p.holdings = p.holdings.map { h in
                var h = h; h.currentPrice = prices[h.symbol] ?? h.currentPrice; return h
            }
            return p
        }

        let updatedCreator  = update(challenge.creatorPortfolio)
        let updatedOpponent = update(challenge.opponentPortfolio)
        let creatorData  = try Firestore.Encoder().encode(updatedCreator)
        let opponentData = try Firestore.Encoder().encode(updatedOpponent)

        var updates: [String: Any] = [
            "creatorPortfolio": creatorData,
            "opponentPortfolio": opponentData
        ]

        // Auto-complete if time expired
        if let end = challenge.endsAt, end < Date() {
            let creatorWon = challenge.creatorReturnPct >= challenge.opponentReturnPct
            updates["status"] = StockChallenge.ChallengeStatus.completed.rawValue
            updates["winnerID"] = creatorWon ? challenge.creatorID : challenge.opponentID
        }

        try await db.collection("challenges").document(id).updateData(updates)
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
