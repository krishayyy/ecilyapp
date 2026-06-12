// SocialService+League.swift
// ecily — Fantasy trading league Firestore operations

import Foundation
import FirebaseFirestore

extension SocialService {

    // MARK: - Listener

    func attachLeagueListener(uid: String) {
        leagueListener = db.collection(TradingLeague.collection)
            .whereField("memberIDs", arrayContains: uid)
            .addSnapshotListener { [weak self] snap, _ in
                let docs = snap?.documents.compactMap { try? $0.data(as: TradingLeague.self) } ?? []
                Task { @MainActor [weak self] in
                    self?.myLeagues = docs.sorted { $0.createdAt > $1.createdAt }
                }
            }
    }

    // MARK: - Create

    func createLeague(
        commissioner: EcilyUser,
        name: String,
        startingCash: Double,
        seasonWeeks: Int,
        maxMembers: Int
    ) async throws -> TradingLeague {
        guard let uid = commissioner.id else { throw SocialError.notSignedIn }
        let ref = db.collection(TradingLeague.collection).document()
        let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        let code = String((0..<6).map { _ in alphabet.randomElement() ?? "X" })
        var league = TradingLeague(
            id: ref.documentID,
            name: name,
            commissionerUID: uid,
            joinCode: code,
            memberIDs: [uid],
            memberDisplayNames: [uid: commissioner.name],
            memberUsernames: [uid: commissioner.username],
            status: .forming,
            startingCash: startingCash,
            seasonWeeks: seasonWeeks,
            currentWeek: 0,
            weekStartDate: nil,
            weekEndDate: nil,
            maxMembers: maxMembers,
            createdAt: Date()
        )
        try ref.setData(from: league)
        let stats = LeagueMemberStats(
            id: uid,
            displayName: commissioner.name,
            username: commissioner.username,
            wins: 0, losses: 0,
            portfolio: .fresh(startingAmount: startingCash),
            weekStartValue: startingCash,
            seasonStartValue: startingCash,
            joinedAt: Date()
        )
        try ref.collection("members").document(uid).setData(from: stats)
        league.id = ref.documentID
        return league
    }

    // MARK: - Join by Code

    func joinLeague(code: String, user: EcilyUser) async throws {
        guard let uid = user.id else { throw SocialError.notSignedIn }
        let upper = code.trimmingCharacters(in: .whitespaces).uppercased()
        let snap = try await db.collection(TradingLeague.collection)
            .whereField("joinCode", isEqualTo: upper)
            .whereField("status", isEqualTo: TradingLeague.LeagueStatus.forming.rawValue)
            .limit(to: 1)
            .getDocuments()
        guard let doc = snap.documents.first,
              let league = try? doc.data(as: TradingLeague.self),
              let lid = league.id else { throw LeagueError.notFound }
        guard !league.isFull           else { throw LeagueError.full }
        guard !league.memberIDs.contains(uid) else { throw LeagueError.alreadyMember }

        try await db.collection(TradingLeague.collection).document(lid).updateData([
            "memberIDs": FieldValue.arrayUnion([uid]),
            "memberDisplayNames.\(uid)": user.name,
            "memberUsernames.\(uid)": user.username
        ])
        let stats = LeagueMemberStats(
            id: uid,
            displayName: user.name,
            username: user.username,
            wins: 0, losses: 0,
            portfolio: .fresh(startingAmount: league.startingCash),
            weekStartValue: league.startingCash,
            seasonStartValue: league.startingCash,
            joinedAt: Date()
        )
        try db.collection(TradingLeague.collection).document(lid)
            .collection("members").document(uid).setData(from: stats)
    }

    // MARK: - Start Season (commissioner only)

    func startSeason(_ league: TradingLeague) async throws {
        guard let lid = league.id else { return }
        let start = Date()
        let end = Calendar.current.date(byAdding: .day, value: 7, to: start) ?? start.addingTimeInterval(7 * 86_400)
        try await db.collection(TradingLeague.collection).document(lid).updateData([
            "status": TradingLeague.LeagueStatus.active.rawValue,
            "currentWeek": 1,
            "weekStartDate": Timestamp(date: start),
            "weekEndDate": Timestamp(date: end)
        ])
        let members = try await fetchLeagueMembers(leagueID: lid)
        for m in members {
            try await db.collection(TradingLeague.collection).document(lid)
                .collection("members").document(m.id)
                .updateData(["weekStartValue": league.startingCash])
        }
        let matchups = roundRobinPairings(members: members, leagueID: lid, week: 1)
        for matchup in matchups {
            try db.collection(TradingLeague.collection).document(lid)
                .collection("matchups").document(matchup.id).setData(from: matchup)
        }
    }

    // MARK: - League Trading

    // Uses a Firestore transaction so concurrent trades from multiple devices
    // never corrupt each other's portfolio data (read-modify-write is atomic).
    func leagueBuy(leagueID: String, uid: String, symbol: String, shares: Double, price: Double) async throws {
        let cost = shares * price
        let memberRef = db.collection(TradingLeague.collection).document(leagueID)
            .collection("members").document(uid)

        var tradeError: Error?
        _ = try await db.runTransaction { transaction, errorPointer in
            let snap: DocumentSnapshot
            do { snap = try transaction.getDocument(memberRef) }
            catch let e as NSError { errorPointer?.pointee = e; return nil }

            guard var stats = try? snap.data(as: LeagueMemberStats.self) else {
                errorPointer?.pointee = LeagueError.memberNotFound as NSError; return nil
            }
            guard stats.portfolio.cash >= cost else {
                tradeError = SocialError.insufficientFunds; return nil
            }

            stats.portfolio.cash -= cost
            if let idx = stats.portfolio.holdings.firstIndex(where: { $0.symbol == symbol }) {
                let h = stats.portfolio.holdings[idx]
                let totalShares = h.shares + shares
                let avgPrice = ((h.avgBuyPrice * h.shares) + (price * shares)) / totalShares
                stats.portfolio.holdings[idx] = Portfolio.Holding(
                    symbol: symbol, shares: totalShares, avgBuyPrice: avgPrice, currentPrice: price
                )
            } else {
                stats.portfolio.holdings.append(Portfolio.Holding(
                    symbol: symbol, shares: shares, avgBuyPrice: price, currentPrice: price
                ))
            }
            guard let encoded = try? Firestore.Encoder().encode(stats.portfolio) else { return nil }
            transaction.updateData(["portfolio": encoded], forDocument: memberRef)
            return nil
        }
        if let err = tradeError { throw err }
        await loadLeagueMembers(leagueID: leagueID)
    }

    func leagueSell(leagueID: String, uid: String, symbol: String, shares: Double, price: Double) async throws {
        let memberRef = db.collection(TradingLeague.collection).document(leagueID)
            .collection("members").document(uid)

        var tradeError: Error?
        _ = try await db.runTransaction { transaction, errorPointer in
            let snap: DocumentSnapshot
            do { snap = try transaction.getDocument(memberRef) }
            catch let e as NSError { errorPointer?.pointee = e; return nil }

            guard var stats = try? snap.data(as: LeagueMemberStats.self) else {
                errorPointer?.pointee = LeagueError.memberNotFound as NSError; return nil
            }
            guard let idx = stats.portfolio.holdings.firstIndex(where: { $0.symbol == symbol }),
                  stats.portfolio.holdings[idx].shares >= shares else {
                tradeError = SocialError.insufficientShares; return nil
            }

            let proceeds = shares * price
            stats.portfolio.cash += proceeds
            let remaining = stats.portfolio.holdings[idx].shares - shares
            if remaining < 0.0001 {
                stats.portfolio.holdings.remove(at: idx)
            } else {
                stats.portfolio.holdings[idx] = Portfolio.Holding(
                    symbol: symbol, shares: remaining,
                    avgBuyPrice: stats.portfolio.holdings[idx].avgBuyPrice, currentPrice: price
                )
            }
            guard let encoded = try? Firestore.Encoder().encode(stats.portfolio) else { return nil }
            transaction.updateData(["portfolio": encoded], forDocument: memberRef)
            return nil
        }
        if let err = tradeError { throw err }
        await loadLeagueMembers(leagueID: leagueID)
    }

    // MARK: - Load Members & Matchups

    func loadLeagueMembers(leagueID: String) async {
        guard let members = try? await fetchLeagueMembers(leagueID: leagueID) else { return }
        leagueMembers[leagueID] = members
            .sorted { $0.currentWeekReturnPct > $1.currentWeekReturnPct }
            .enumerated().map { i, m in var m = m; m.rank = i + 1; return m }
    }

    func loadLeagueMatchups(leagueID: String, week: Int) async {
        guard let snap = try? await db.collection(TradingLeague.collection).document(leagueID)
            .collection("matchups").whereField("week", isEqualTo: week).getDocuments()
        else { return }
        leagueMatchups[leagueID] = snap.documents.compactMap { try? $0.data(as: LeagueMatchup.self) }
    }

    // MARK: - Settle Week

    func settleWeekIfNeeded(_ league: TradingLeague, stockService: StockService) async throws {
        guard league.status == .active,
              let end = league.weekEndDate, end < Date(),
              let lid = league.id else { return }

        let leagueRef = db.collection(TradingLeague.collection).document(lid)
        let expectedWeek = league.currentWeek
        let staleLockThreshold: TimeInterval = 300 // 5 minutes

        // --- Atomic idempotency lock with crash recovery ----------------------
        // Reclaims locks that are >5 min old (left by a crashed client).
        // Only one device proceeds; all others bail immediately.
        var didClaim = false
        _ = try await db.runTransaction { transaction, errorPointer in
            let snap: DocumentSnapshot
            do { snap = try transaction.getDocument(leagueRef) }
            catch let e as NSError { errorPointer?.pointee = e; return nil }

            guard let data = snap.data(),
                  let statusRaw = data["status"] as? String,
                  statusRaw == TradingLeague.LeagueStatus.active.rawValue,
                  let weekEnd = (data["weekEndDate"] as? Timestamp)?.dateValue(),
                  weekEnd < Date(),
                  let liveWeek = data["currentWeek"] as? Int,
                  liveWeek == expectedWeek
            else { return nil }

            // Allow claiming if: not settling, or lock is stale (crash recovery)
            let currentlySettling = data["isSettling"] as? Bool == true
            let lockAge: TimeInterval = {
                guard let ts = (data["settlingStartedAt"] as? Timestamp)?.dateValue() else { return 0 }
                return Date().timeIntervalSince(ts)
            }()
            guard !currentlySettling || lockAge > staleLockThreshold else { return nil }

            transaction.updateData([
                "isSettling": true,
                "settlingStartedAt": Timestamp(date: Date())
            ], forDocument: leagueRef)
            didClaim = true
            return nil
        }
        guard didClaim else { return }

        // Release lock on any exit path (success, throw, or crash-resistant defer)
        defer {
            Task {
                try? await leagueRef.updateData([
                    "isSettling": false,
                    "settlingStartedAt": FieldValue.delete()
                ])
            }
        }
        // ----------------------------------------------------------------------

        // 1. Refresh prices concurrently
        var members = try await fetchLeagueMembers(leagueID: lid)
        let allSymbols = Set(members.flatMap { $0.portfolio.holdings.map(\.symbol) })
        if !allSymbols.isEmpty {
            var prices: [String: Double] = [:]
            try await withThrowingTaskGroup(of: (String, Double).self) { group in
                for sym in allSymbols {
                    group.addTask {
                        let q = try await stockService.fetchQuote(symbol: sym)
                        return (sym, q.price)
                    }
                }
                for try await (sym, price) in group { prices[sym] = price }
            }
            members = members.map { m in
                var m = m
                m.portfolio.holdings = m.portfolio.holdings.map { h in
                    var h = h; h.currentPrice = prices[h.symbol] ?? h.currentPrice; return h
                }
                return m
            }
        }

        // 2. Score matchups in memory, collect results for batch write
        let matchSnap = try? await db.collection(TradingLeague.collection).document(lid)
            .collection("matchups")
            .whereField("week", isEqualTo: expectedWeek)
            .getDocuments()
        let matchups = matchSnap?.documents.compactMap { try? $0.data(as: LeagueMatchup.self) } ?? []

        struct ScoredMatchup {
            let id: String
            let r1: Double; let r2: Double; let winnerUID: String
        }
        var byUID = Dictionary(uniqueKeysWithValues: members.map { ($0.id, $0) })
        var scored: [ScoredMatchup] = []

        for matchup in matchups where matchup.status == .active {
            let p1v = byUID[matchup.player1UID]?.portfolio.totalValue ?? 0
            let p2v = byUID[matchup.player2UID]?.portfolio.totalValue ?? 0
            let p1s = byUID[matchup.player1UID]?.weekStartValue ?? 1
            let p2s = byUID[matchup.player2UID]?.weekStartValue ?? 1
            let r1 = ((p1v - p1s) / max(p1s, 0.01)) * 100
            let r2 = ((p2v - p2s) / max(p2s, 0.01)) * 100
            let winner = r1 >= r2 ? matchup.player1UID : matchup.player2UID
            let loser  = winner == matchup.player1UID ? matchup.player2UID : matchup.player1UID
            byUID[winner]?.wins  += 1
            byUID[loser]?.losses += 1
            scored.append(ScoredMatchup(id: matchup.id, r1: r1, r2: r2, winnerUID: winner))
        }

        // 3. Commit ALL writes in a single batch — all succeed or all fail
        let batch = db.batch()
        let nextWeek = expectedWeek + 1
        let leagueCol = db.collection(TradingLeague.collection).document(lid)

        // Matchup results
        for s in scored {
            let matchRef = leagueCol.collection("matchups").document(s.id)
            batch.updateData([
                "status":           LeagueMatchup.MatchupStatus.completed.rawValue,
                "winnerUID":        s.winnerUID,
                "player1ReturnPct": s.r1,
                "player2ReturnPct": s.r2
            ], forDocument: matchRef)
        }

        if nextWeek > league.seasonWeeks {
            // Season over
            batch.updateData([
                "status":     TradingLeague.LeagueStatus.completed.rawValue,
                "isSettling": false,
                "settlingStartedAt": FieldValue.delete()
            ], forDocument: leagueRef)
        } else {
            // Advance to next week
            let newStart = Date()
            let newEnd   = Calendar.current.date(byAdding: .day, value: 7, to: newStart) ?? newStart.addingTimeInterval(7 * 86_400)
            batch.updateData([
                "currentWeek":      nextWeek,
                "weekStartDate":    Timestamp(date: newStart),
                "weekEndDate":      Timestamp(date: newEnd),
                "isSettling":       false,
                "settlingStartedAt": FieldValue.delete()
            ], forDocument: leagueRef)

            // Member records + reset weekStartValue
            for var m in byUID.values {
                m.weekStartValue = m.portfolio.totalValue
                guard let enc = try? Firestore.Encoder().encode(m.portfolio) else { continue }
                let memberRef = leagueCol.collection("members").document(m.id)
                batch.updateData([
                    "wins":           m.wins,
                    "losses":         m.losses,
                    "weekStartValue": m.weekStartValue,
                    "portfolio":      enc
                ], forDocument: memberRef)
            }

            // Next week's matchups
            let newMatchups = roundRobinPairings(
                members: Array(byUID.values), leagueID: lid, week: nextWeek
            )
            for matchup in newMatchups {
                guard let data = try? Firestore.Encoder().encode(matchup) else { continue }
                let matchRef = leagueCol.collection("matchups").document(matchup.id)
                batch.setData(data, forDocument: matchRef)
            }
        }

        // Single atomic commit — if this fails, nothing was written
        try await batch.commit()
        // Lock was cleared inside the batch, so defer's updateData is a harmless no-op
    }

    // MARK: - Private helpers

    func fetchLeagueMembers(leagueID: String) async throws -> [LeagueMemberStats] {
        let snap = try await db.collection(TradingLeague.collection).document(leagueID)
            .collection("members").getDocuments()
        return snap.documents.compactMap { try? $0.data(as: LeagueMemberStats.self) }
    }

    private func roundRobinPairings(
        members: [LeagueMemberStats], leagueID: String, week: Int
    ) -> [LeagueMatchup] {
        var matchups: [LeagueMatchup] = []
        var ids = members.map(\.id).sorted()
        if ids.count % 2 == 1 { ids.append("BYE") }
        let n = ids.count
        guard n >= 2 else { return matchups }

        // Fix first slot, rotate the rest for each round
        let rotBy = (week - 1) % max(n - 1, 1)
        var rotating = Array(ids.dropFirst())
        if rotBy > 0 { rotating = Array(rotating[rotBy...] + rotating[..<rotBy]) }
        let circle = [ids[0]] + rotating

        for i in 0..<(n / 2) {
            let uid1 = circle[i], uid2 = circle[n - 1 - i]
            guard uid1 != "BYE", uid2 != "BYE" else { continue }
            let s = [uid1, uid2].sorted()
            let m1 = members.first { $0.id == s[0] }
            let m2 = members.first { $0.id == s[1] }
            matchups.append(LeagueMatchup(
                id: "w\(week)_\(s[0])_\(s[1])", leagueID: leagueID, week: week,
                player1UID: s[0], player1Name: m1?.displayName ?? s[0],
                player2UID: s[1], player2Name: m2?.displayName ?? s[1],
                player1ReturnPct: 0, player2ReturnPct: 0,
                winnerUID: nil, status: .active
            ))
        }
        return matchups
    }
}

// MARK: - League Errors

enum LeagueError: LocalizedError {
    case notFound, full, alreadyMember, memberNotFound

    var errorDescription: String? {
        switch self {
        case .notFound:       return "No league found with that code."
        case .full:           return "This league is full."
        case .alreadyMember:  return "You're already in this league."
        case .memberNotFound: return "Member data not found."
        }
    }
}
