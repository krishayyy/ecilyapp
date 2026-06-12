import Foundation
import Combine
import SwiftUI
import FirebaseFirestore
import FirebaseAuth

@MainActor
class UserViewModel: ObservableObject {
    @Published var user: EcilyUser?
    @Published var isProfileComplete = false
    @Published var isLoadingUser = true
    @Published var colorScheme: ColorScheme? = .dark
    @Published var saveError: String?
    @Published var levelUpEvent: Int? = nil   // set to new level when user levels up, nil otherwise
    /// True when an existing user's document couldn't be fetched or decoded.
    /// RootView shows a retry screen instead of routing into ProfileSetupView,
    /// where a full-document save could wipe real progress.
    @Published var loadFailed = false

    var accentColor: Color { user?.accentTheme.color ?? AccentTheme.periwinkle.color }

    func updateAccentTheme(_ theme: AccentTheme) async {
        await applyUpdate { u in
            u.accentTheme = theme
            return ["accentTheme": theme.rawValue]
        }
    }

    private let db = Firestore.firestore()

    // MARK: - Guest / Firestore-path safety
    //
    // The "guest" sentinel uid is a local-only profile that must NEVER touch a
    // shared users/guest document. All Firestore reads/writes resolve the path
    // through `firestoreUID`, which returns nil for guests (and unauthenticated
    // callers) so persistence is skipped entirely while in-memory state still
    // updates.
    private static let guestSentinelUID = "guest"

    private var firestoreUID: String? {
        guard let uid = Auth.auth().currentUser?.uid,
              uid != UserViewModel.guestSentinelUID else { return nil }
        return uid
    }

    // MARK: - Serialized field-level writes
    //
    // Every non-transactional mutation funnels through `applyUpdate`, which (1)
    // mutates a local copy, (2) writes ONLY the changed fields via Firestore
    // `updateData`, and (3) serializes those writes through a single, main-actor
    // task chain (`pendingWrite`). Because writes are field-scoped AND
    // serialized, a concurrent `markLessonComplete` + `addXP` can no longer stomp
    // each other the way a full-document `setData` overwrite did. Portfolio still
    // uses its own `runTransaction` path and is untouched here.
    //
    // `pendingWrite` is main-actor isolated, so chaining it needs no Sendable
    // boxing of the (non-Sendable) `[String: Any]` field payloads.
    private var pendingWrite: Task<Void, Never>?

    /// Serializes a Firestore write so it runs strictly after the previous one.
    private func enqueueWrite(_ work: @escaping () async -> Void) {
        let previous = pendingWrite
        pendingWrite = Task { @MainActor in
            await previous?.value
            await work()
        }
    }

    /// Encodes an array of `Encodable` structs into the `[[String: Any]]` form
    /// Firestore expects (its `Encoder` only encodes keyed top-level values, so
    /// arrays must be encoded element-by-element).
    private func encodeArray<T: Encodable>(_ items: [T]) -> [[String: Any]] {
        items.compactMap { try? Firestore.Encoder().encode($0) }
    }

    /// Applies a field-level mutation: mutates local state, then serializes a
    /// scoped `updateData` write. Guests (and signed-out callers) skip Firestore
    /// entirely but still get the in-memory update. Recording / side effects must
    /// be done by the caller AFTER this returns (kept out of the write path).
    private func applyUpdate(_ mutate: (inout EcilyUser) -> [String: Any]) async {
        guard var updated = user else { return }
        let fields = mutate(&updated)
        // Publish locally first so the UI reflects the change immediately.
        self.user = updated
        self.isProfileComplete = updated.isOnboardingComplete
        self.colorScheme = updated.colorScheme == .dark ? .dark : .light

        guard let uid = firestoreUID, !fields.isEmpty else { return }
        let ref = db.collection("users").document(uid)
        enqueueWrite { [weak self] in
            do {
                try await ref.updateData(fields)
            } catch {
                AppConstants.logError(error, context: "applyUpdate")
                self?.saveError = "Failed to save progress. Check your connection."
            }
        }
    }

    func loadUser(uid: String) async {
        // Never read a shared users/guest doc — guests are local-only.
        guard uid != UserViewModel.guestSentinelUID else {
            isLoadingUser = false
            return
        }
        isLoadingUser = true
        loadFailed = false
        do {
            let doc = try await db.collection("users").document(uid).getDocument()
            if doc.exists {
                // Existing user — a decode failure here must surface as
                // `loadFailed`, never fall through to the setup flow.
                let loaded = try doc.data(as: EcilyUser.self)
                self.user = loaded
                self.isProfileComplete = loaded.isOnboardingComplete
                self.colorScheme = loaded.colorScheme == .dark ? .dark : .light
            }
            // No document = genuinely new user — leave `user` nil so RootView
            // routes to ProfileSetupView.
        } catch {
            AppConstants.logError(error, context: "loadUser")
            loadFailed = true
        }
        isLoadingUser = false
    }

    private func isUsernameTaken(_ username: String) async -> Bool {
        // The usernames/{handle} index doc ID IS the handle, so a direct get
        // both checks uniqueness and works under the locked-down users rules.
        let doc = try? await db.collection("usernames").document(username).getDocument()
        // If current user already owns this handle, it's not "taken"
        guard let doc, doc.exists else { return false }
        return (doc.data()?["uid"] as? String) != (Auth.auth().currentUser?.uid ?? "")
    }

    /// Live availability probe for the onboarding name step's debounced check.
    /// A fetch failure (e.g. offline) reads as available — `updateOnboarding`
    /// re-checks at submit, which remains the authoritative gate.
    func isUsernameAvailable(_ username: String) async -> Bool {
        await !isUsernameTaken(username)
    }

    // Full-document write — used for first-time creation and onboarding, where
    // most fields change at once. Routed through the same serialized queue so it
    // can't interleave with field-level updates. Skips Firestore for guests.
    // Uses merge so a stale/empty in-memory user can never wipe server-side
    // fields it doesn't carry.
    func saveUser(_ user: EcilyUser) async {
        // Capture the old handle before publishing so a rename can clean up
        // its usernames/{handle} index doc after the write below.
        let previousUsername = self.user?.username ?? ""
        // Publish locally regardless of auth state (guests stay local-only).
        self.user = user
        self.isProfileComplete = user.isOnboardingComplete
        self.colorScheme = user.colorScheme == .dark ? .dark : .light

        guard let uid = firestoreUID else { return }
        let ref = db.collection("users").document(uid)
        enqueueWrite { [weak self] in
            do {
                try ref.setData(from: user, merge: true)
            } catch {
                AppConstants.logError(error, context: "saveUser")
                self?.saveError = "Failed to save progress. Check your connection."
            }
            guard let self else { return }
            // Keep the public usernames/{handle} index in sync — it's what
            // friend search and the friends list read now that users/{uid}
            // is owner-only. Field set must match the rules exactly.
            if !user.username.isEmpty {
                try? await self.db.collection("usernames").document(user.username).setData([
                    "uid": uid,
                    "username": user.username,
                    "displayName": user.name,
                    "level": user.level,
                    "streak": user.streak
                ])
            }
            // Handle changed — drop the old index doc (rules only allow the
            // owner to delete, so a stale/foreign handle just no-ops).
            if previousUsername != user.username, !previousUsername.isEmpty {
                try? await self.db.collection("usernames").document(previousUsername).delete()
            }
        }
    }

    func createNewUser(uid: String, name: String, email: String) async {
        let newUser = EcilyUser.newUser(uid: uid, name: name, email: email)
        await saveUser(newUser)
    }

    // MARK: - Atomic Portfolio Trades
    //
    // These use a Firestore transaction that reads the live user document and
    // writes back ONLY the portfolio field — so no concurrent XP grant, lesson
    // completion, or streak update can be silently overwritten.

    func portfolioBuy(symbol: String, shares: Double, price: Double) async throws {
        guard let uid = firestoreUID else { throw TradeError.notSignedIn }
        let userRef = db.collection("users").document(uid)
        let cost = shares * price

        var tradeError: Error?
        var updatedPortfolio: Portfolio?

        _ = try await db.runTransaction { transaction, errorPointer in
            let snap: DocumentSnapshot
            do { snap = try transaction.getDocument(userRef) }
            catch let e as NSError { errorPointer?.pointee = e; return nil }

            guard var u = try? snap.data(as: EcilyUser.self) else {
                errorPointer?.pointee = NSError(domain: "TradeError", code: 100,
                    userInfo: [NSLocalizedDescriptionKey: "Could not read account data."])
                return nil
            }
            guard u.portfolio.balance >= cost else {
                tradeError = TradeError.insufficientFunds; return nil
            }

            u.portfolio.balance -= cost
            if let idx = u.portfolio.holdings.firstIndex(where: { $0.symbol == symbol }) {
                let existing = u.portfolio.holdings[idx]
                let totalShares = existing.shares + shares
                let newAvg = ((existing.avgBuyPrice * existing.shares) + (price * shares)) / totalShares
                u.portfolio.holdings[idx].shares      = totalShares
                u.portfolio.holdings[idx].avgBuyPrice = newAvg
                u.portfolio.holdings[idx].currentPrice = price
            } else {
                u.portfolio.holdings.append(Portfolio.Holding(
                    symbol: symbol, shares: shares, avgBuyPrice: price, currentPrice: price
                ))
            }
            u.portfolio.recordSnapshot()

            guard let encoded = try? Firestore.Encoder().encode(u.portfolio) else { return nil }
            transaction.updateData(["portfolio": encoded], forDocument: userRef)
            updatedPortfolio = u.portfolio
            return nil
        }

        if let err = tradeError { throw err }
        if let p = updatedPortfolio { self.user?.portfolio = p }
        // No tradeWin/tradeLoss moment on a buy — there is no realized P&L until
        // the position is closed (see portfolioSell).
    }

    func portfolioSell(symbol: String, shares: Double, price: Double) async throws {
        guard let uid = firestoreUID else { throw TradeError.notSignedIn }
        let userRef = db.collection("users").document(uid)

        var tradeError: Error?
        var updatedPortfolio: Portfolio?
        var realizedPnL: Double?

        _ = try await db.runTransaction { transaction, errorPointer in
            let snap: DocumentSnapshot
            do { snap = try transaction.getDocument(userRef) }
            catch let e as NSError { errorPointer?.pointee = e; return nil }

            guard var u = try? snap.data(as: EcilyUser.self) else {
                errorPointer?.pointee = NSError(domain: "TradeError", code: 100,
                    userInfo: [NSLocalizedDescriptionKey: "Could not read account data."])
                return nil
            }
            guard let idx = u.portfolio.holdings.firstIndex(where: { $0.symbol == symbol }) else {
                tradeError = TradeError.notOwned; return nil
            }
            guard u.portfolio.holdings[idx].shares >= shares - 0.00001 else {
                tradeError = TradeError.insufficientShares; return nil
            }

            // Realized P&L on the shares being sold (proceeds vs cost basis).
            realizedPnL = (price - u.portfolio.holdings[idx].avgBuyPrice) * shares
            u.portfolio.balance += shares * price
            let remaining = u.portfolio.holdings[idx].shares - shares
            if remaining < 0.0001 {
                u.portfolio.holdings.remove(at: idx)
            } else {
                u.portfolio.holdings[idx].shares       = remaining
                u.portfolio.holdings[idx].currentPrice = price
            }
            u.portfolio.recordSnapshot()

            guard let encoded = try? Firestore.Encoder().encode(u.portfolio) else { return nil }
            transaction.updateData(["portfolio": encoded], forDocument: userRef)
            updatedPortfolio = u.portfolio
            return nil
        }

        if let err = tradeError { throw err }
        if let p = updatedPortfolio { self.user?.portfolio = p }

        // Record the closed-trade moment (side-effect only — never blocks the
        // Firestore write, which already succeeded above).
        if let pnl = realizedPnL {
            CilyMemoryRecorder.tradeClosed(symbol: symbol, pnl: pnl)
        }
    }

    // Writes only the portfolio field — safe to call concurrently with
    // other user-document writes (XP, streak, lesson progress).
    func savePortfolioOnly(_ portfolio: Portfolio) async {
        self.user?.portfolio = portfolio
        guard let uid = firestoreUID else { return }
        do {
            let encoded = try Firestore.Encoder().encode(portfolio)
            try await db.collection("users").document(uid).updateData(["portfolio": encoded])
        } catch {
            AppConstants.logError(error, context: "savePortfolioOnly")
        }
    }

    /// Returns false if the chosen handle is taken — the onboarding flow shows the
    /// error inline, since saveError's toast only renders in MainTabView (unmounted here).
    @discardableResult
    func updateOnboarding(age: Int, state: USState, situation: MoneySituation, goals: [FinancialGoal], style: ExplanationStyle, scheme: AppColorScheme, birthday: Date? = nil, username: String = "") async -> Bool {
        guard var updated = user else { return false }
        updated.age = age
        updated.state = state
        updated.moneySituation = situation
        updated.goals = goals
        updated.explanationStyle = style
        updated.colorScheme = scheme
        if let b = birthday { updated.birthday = b }
        updated.role = .independent
        updated.classroomCode = nil
        updated.ownClassroomCode = nil
        if !username.isEmpty {
            let taken = await isUsernameTaken(username)
            if taken {
                return false
            }
            updated.username = username
        }
        updated.isOnboardingComplete = true
        await saveUser(updated)
        // Profile changed — bust cached AI content so lessons regenerate for new situation/goals/style
        await PersonalizationEngine.shared.clearCache(uid: updated.uid)
        return true
    }

    func storePersonalizedPath(worldOrder: [String], message: String) async {
        await applyUpdate { u in
            u.recommendedWorldOrder = worldOrder
            u.personalizedWelcomeMessage = message
            return [
                "recommendedWorldOrder": worldOrder,
                "personalizedWelcomeMessage": message
            ]
        }
    }

    func addXP(_ amount: Int) async {
        await applyUpdate { u in
            u.xp += amount
            u.level = self.calculateLevel(xp: u.xp)
            return ["xp": u.xp, "level": u.level]
        }
    }

    func addCoins(_ amount: Int) async {
        await applyUpdate { u in
            u.ecilyCoins += amount
            return ["ecilyCoins": u.ecilyCoins]
        }
    }

    /// Atomic XP + coin grant for weekly challenge claims. Single save = single levelUp evaluation.
    func awardWeeklyReward(xp: Int, coins: Int) async {
        let prevLevel = user?.level ?? 1
        var newLevel = prevLevel
        await applyUpdate { u in
            u.xp += xp
            u.ecilyCoins += coins
            u.level = self.calculateLevel(xp: u.xp)
            newLevel = u.level
            return ["xp": u.xp, "ecilyCoins": u.ecilyCoins, "level": u.level]
        }
        if newLevel > prevLevel { levelUpEvent = newLevel }
    }

    func setCurrentLesson(lessonID: String?, worldID: String?) async {
        await applyUpdate { u in
            u.currentLessonID = lessonID
            u.currentWorldID = worldID
            return [
                "currentLessonID": lessonID ?? FieldValue.delete(),
                "currentWorldID": worldID ?? FieldValue.delete()
            ]
        }
    }

    /// Advances the daily streak on `u` — increments on a consecutive day
    /// (granting streak coins), auto-burns a streak freeze on a missed day,
    /// otherwise resets to 1 — and stamps `lastActiveDate` with `now`.
    /// Shared by `markLessonComplete` and `updateStreak` so the rules can't drift.
    private func advanceStreak(_ u: inout EcilyUser, now: Date) {
        if let last = u.lastActiveDate {
            let daysDiff = Calendar.current.dateComponents([.day], from: last, to: now).day ?? 0
            if daysDiff == 1 {
                u.streak += 1
                u.ecilyCoins += AppConstants.coinsPerStreak
            } else if daysDiff > 1 {
                if u.streakFreezeCount > 0 {
                    u.streakFreezeCount -= 1   // auto-burn a freeze
                } else {
                    u.streak = 1
                }
            }
        } else {
            u.streak = 1
        }
        if u.streak > (u.bestStreak ?? 0) { u.bestStreak = u.streak }
        u.lastActiveDate = now
    }

    func markLessonComplete(lessonID: String, worldID: String, xp: Int, coins: Int) async {
        let prevLevel = user?.level ?? 1
        let prevStreak = user?.streak ?? 0
        var newLevel = prevLevel
        var newStreak = prevStreak
        var didCompleteNewLesson = false
        var worldNowComplete = false

        await applyUpdate { u in
            // Clear live status now that the lesson is finished
            u.currentLessonID = nil
            u.currentWorldID = nil

            if !u.completedLessons.contains(lessonID) {
                didCompleteNewLesson = true
                u.completedLessons.append(lessonID)
                u.xp += xp
                u.ecilyCoins += coins
                u.level = self.calculateLevel(xp: u.xp)
                if u.worldProgress[worldID] == nil {
                    u.worldProgress[worldID] = WorldProgress(
                        completedLessons: [],
                        masteryLevel: .beginner,
                        totalXP: 0
                    )
                }
                u.worldProgress[worldID]?.completedLessons.append(lessonID)
                u.worldProgress[worldID]?.totalXP += xp
            }

            // Streak update (merged into the same write to avoid double-save)
            let now = Date()
            self.advanceStreak(&u, now: now)

            newLevel = u.level
            newStreak = u.streak
            worldNowComplete = self.worldIsComplete(worldID: worldID, completed: u.completedLessons)

            // Field-scoped write: only the keys this mutation touched.
            var fields: [String: Any] = [
                "completedLessons": u.completedLessons,
                "xp": u.xp,
                "level": u.level,
                "ecilyCoins": u.ecilyCoins,
                "streak": u.streak,
                "bestStreak": u.bestStreak ?? u.streak,
                "streakFreezeCount": u.streakFreezeCount,
                "lastActiveDate": Timestamp(date: now),
                "currentLessonID": FieldValue.delete(),
                "currentWorldID": FieldValue.delete()
            ]
            if let encodedWP = try? Firestore.Encoder().encode(u.worldProgress) {
                fields["worldProgress"] = encodedWP
            }
            return fields
        }

        if newLevel > prevLevel { levelUpEvent = newLevel }
        // Rebuild the adaptive notification ladder around the new streak state.
        NotificationManager.shared.refreshSchedule(
            streak: newStreak,
            streakJustLost: prevStreak > 1 && newStreak == 1
        )

        // MARK: Memory recording (side-effect only — runs after the write).
        if didCompleteNewLesson {
            let worldName = self.worldName(for: worldID)
            let lessonTitle = self.lessonTitle(lessonID: lessonID, worldID: worldID) ?? "this lesson"
            CilyMemoryRecorder.lessonCompleted(
                title: lessonTitle,
                worldName: worldName,
                worldID: worldID,
                correct: 0,
                total: 0,
                aced: true
            )
            if worldNowComplete {
                CilyMemoryRecorder.worldCompleted(worldName: worldName, worldID: worldID)
            }
        }
        // streakHit / streakBroken
        CilyMemoryRecorder.streakChanged(current: newStreak, previous: prevStreak)
    }

    func updateStreak() async {
        // Feed the adaptive scheduler — reminders land ~30 min before the
        // user's median open time (this runs on every Home appearance).
        NotificationManager.shared.recordAppOpen()

        let prevStreak = user?.streak ?? 0
        var newStreak = prevStreak
        await applyUpdate { u in
            let now = Date()
            self.advanceStreak(&u, now: now)
            newStreak = u.streak
            return [
                "streak": u.streak,
                "bestStreak": u.bestStreak ?? u.streak,
                "ecilyCoins": u.ecilyCoins,
                "streakFreezeCount": u.streakFreezeCount,
                "lastActiveDate": Timestamp(date: now)
            ]
        }
        NotificationManager.shared.refreshSchedule(
            streak: newStreak,
            streakJustLost: prevStreak > 1 && newStreak == 1
        )
        CilyMemoryRecorder.streakChanged(current: newStreak, previous: prevStreak)
    }

    func buyStreakFreeze() async {
        guard let current = user, current.ecilyCoins >= AppConstants.streakFreezePrice else { return }
        await applyUpdate { u in
            u.ecilyCoins -= AppConstants.streakFreezePrice
            u.streakFreezeCount += 1
            return ["ecilyCoins": u.ecilyCoins, "streakFreezeCount": u.streakFreezeCount]
        }
    }

    func saveCilyMessage(_ content: String) async {
        // Don't save duplicates
        guard let current = user,
              !current.savedCilyMessages.contains(where: { $0.content == content }) else { return }
        await applyUpdate { u in
            u.savedCilyMessages.insert(
                SavedCilyMessage(content: content, savedAt: Date()),
                at: 0
            )
            return ["savedCilyMessages": self.encodeArray(u.savedCilyMessages)]
        }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    func unsaveCilyMessage(id: String) async {
        await applyUpdate { u in
            u.savedCilyMessages.removeAll { $0.id == id }
            return ["savedCilyMessages": self.encodeArray(u.savedCilyMessages)]
        }
    }

    // MARK: - Daily Review (Leitner spaced repetition)

    /// Days until a question comes back, per Leitner box.
    /// box 1: 1d · 2: 3d · 3: 7d · 4: 14d · 5: 30d
    static func reviewIntervalDays(forBox box: Int) -> Int {
        switch box {
        case ...1: return 1
        case 2:    return 3
        case 3:    return 7
        case 4:    return 14
        default:   return 30
        }
    }

    /// Records one Daily Review answer. Correct → box+1 (capped at 5) and the
    /// question sleeps for that box's interval. Wrong → straight back to box 1,
    /// due tomorrow, missCount+1. Unseeded questions start life at box 1 here.
    /// Dot-path write so only this one key in the map is touched.
    func recordReview(questionID: String, correct: Bool) async {
        await applyUpdate { u in
            let now = Date()
            var s = u.reviewState[questionID]
                ?? ReviewItemState(box: 1, nextDue: now, lastSeen: nil, missCount: 0)
            if correct {
                s.box = min(s.box + 1, 5)
            } else {
                s.box = 1
                s.missCount += 1
            }
            let days = UserViewModel.reviewIntervalDays(forBox: s.box)
            s.nextDue = Calendar.current.date(byAdding: .day, value: days, to: now) ?? now
            s.lastSeen = now
            u.reviewState[questionID] = s

            guard let encoded = try? Firestore.Encoder().encode(s) else { return [:] }
            return ["reviewState.\(questionID)": encoded]
        }
    }

    // MARK: - Personalization Superagent Helpers

    func storeLessonSummary(lessonID: String, summary: String) async {
        await applyUpdate { u in
            u.lessonSummaries[lessonID] = summary
            // Dot-path write so we only touch this one key in the map.
            return ["lessonSummaries.\(lessonID)": summary]
        }
    }

    func updateLearningArc(_ arc: String) async {
        await applyUpdate { u in
            u.learningArc = arc
            return ["learningArc": arc]
        }
    }

    func clearPersonalizationCache() async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        await PersonalizationEngine.shared.clearCache(uid: uid)
    }

    func toggleWatchlist(symbol: String) async {
        await applyUpdate { u in
            if u.watchlist.contains(symbol) {
                u.watchlist.removeAll { $0 == symbol }
            } else {
                u.watchlist.append(symbol)
            }
            return ["watchlist": u.watchlist]
        }
    }

    private func calculateLevel(xp: Int) -> Int {
        return max(1, xp / AppConstants.xpPerLevel + 1)
    }

    // MARK: - Curriculum lookups (for memory recording)

    private func world(for worldID: String) -> World? {
        Curriculum.worlds.first { $0.id == worldID }
    }

    private func worldName(for worldID: String) -> String {
        world(for: worldID)?.name ?? worldID
    }

    private func lessonTitle(lessonID: String, worldID: String) -> String? {
        world(for: worldID)?.lessons.first { $0.id == lessonID }?.title
    }

    /// True when every lesson in the world is present in `completed`.
    private func worldIsComplete(worldID: String, completed: [String]) -> Bool {
        guard let w = world(for: worldID), !w.lessons.isEmpty else { return false }
        let done = Set(completed)
        return w.lessons.allSatisfy { done.contains($0.id) }
    }
}
