//
//  MilestoneEngineTests.swift
//  ecilyTests
//
//  MilestoneEngine: the single next(for:) Home target (closest-to-completion
//  wins), the trophy shelf unlock thresholds (streak trophies key off
//  max(streak, bestStreak)), and locked-trophy progress reporting.
//
//  All inputs are plain EcilyUser values built in-memory — no Firestore.
//

import Testing
import Foundation
@testable import ecily

// MARK: - Shared user factory

private func makeUser() -> EcilyUser {
    EcilyUser.newUser(uid: "guest", name: "Test", email: "test@example.com")
}

// MARK: - Derived counts

struct MilestoneDerivedCountTests {

    @Test func bestStreakFallsBackToCurrentStreakForPreFieldDocs() {
        var u = makeUser()
        u.streak = 9
        u.bestStreak = nil
        #expect(MilestoneEngine.bestStreak(for: u) == 9)
    }

    @Test func bestStreakIsTheMaxOfCurrentAndRecorded() {
        var u = makeUser()
        u.streak = 3
        u.bestStreak = 12
        #expect(MilestoneEngine.bestStreak(for: u) == 12)

        u.streak = 20   // current run has overtaken the recorded best
        #expect(MilestoneEngine.bestStreak(for: u) == 20)
    }

    @Test func reviewsAnsweredCountsOnlyQuestionsActuallySeen() {
        var u = makeUser()
        u.reviewState = [
            "q1": ReviewItemState(box: 2, nextDue: Date(), lastSeen: Date(), missCount: 0),
            "q2": ReviewItemState(box: 1, nextDue: Date(), lastSeen: nil, missCount: 0),  // seeded, never answered
            "q3": ReviewItemState(box: 5, nextDue: Date(), lastSeen: Date(), missCount: 2)
        ]
        #expect(MilestoneEngine.reviewsAnswered(for: u) == 2)
    }

    @Test func tradesMadeIsTheSnapshotCount() {
        var u = makeUser()
        #expect(MilestoneEngine.tradesMade(for: u) == 0)
        u.portfolio.snapshots = [
            PortfolioSnapshot(timestamp: Date(), totalValue: 10_000),
            PortfolioSnapshot(timestamp: Date().addingTimeInterval(60), totalValue: 10_100)
        ]
        #expect(MilestoneEngine.tradesMade(for: u) == 2)
    }

    @Test func worldsCompletedRequiresEveryLessonInTheWorld() throws {
        let world = try #require(Curriculum.worlds.first { $0.lessons.count >= 2 })
        var u = makeUser()

        // All but one lesson done → not complete.
        let allIDs = world.lessons.map(\.id)
        u.worldProgress[world.id] = WorldProgress(
            completedLessons: Array(allIDs.dropLast()), masteryLevel: .intermediate, totalXP: 0)
        #expect(MilestoneEngine.worldsCompleted(for: u) == 0)

        // Every lesson done → exactly one world complete.
        u.worldProgress[world.id] = WorldProgress(
            completedLessons: allIDs, masteryLevel: .master, totalXP: 0)
        #expect(MilestoneEngine.worldsCompleted(for: u) == 1)
    }
}

// MARK: - next(for:) — the single Home target

struct NextMilestoneTests {

    @Test func freshUserGetsExactlyOneTarget() throws {
        let m = try #require(MilestoneEngine.next(for: makeUser()))
        // Everything is at 0% for a fresh user; whichever candidate wins,
        // it must be a real, in-reach target with sane progress.
        #expect(m.progress >= 0 && m.progress < 1)
        #expect(!m.title.isEmpty)
        #expect(!m.detail.isEmpty)
    }

    @Test func nearlyDoneStreakBeatsBarelyStartedLessons() throws {
        var u = makeUser()
        u.streak = 6                      // 6/7 ≈ 0.857
        u.completedLessons = ["bc_01"]    // 1/5 = 0.2
        let m = try #require(MilestoneEngine.next(for: u))
        #expect(m.id == "streak-7")
        #expect(m.detail == "6 of 7 days")
        #expect(abs(m.progress - 6.0 / 7.0) < 1e-9)
    }

    @Test func nearlyDoneLessonTierBeatsAFreshStreak() throws {
        var u = makeUser()
        u.streak = 1                                          // 1/7 ≈ 0.143
        u.completedLessons = ["a", "b", "c", "d"]             // 4/5 = 0.8
        let m = try #require(MilestoneEngine.next(for: u))
        #expect(m.id == "lessons-5")
        #expect(m.detail == "4 of 5 complete")
        #expect(abs(m.progress - 0.8) < 1e-9)
    }

    @Test func lessonTierAdvancesPastCompletedTiers() throws {
        var u = makeUser()
        u.streak = 1
        // 23 lessons done → tiers 1/5/10 passed, next is 25 at 23/25 = 0.92.
        u.completedLessons = (1...23).map { "lesson_\($0)" }
        let m = try #require(MilestoneEngine.next(for: u))
        #expect(m.id == "lessons-25")
        #expect(abs(m.progress - 23.0 / 25.0) < 1e-9)
    }

    @Test func aWorldOneLessonFromDoneWinsTheStrip() throws {
        let world = try #require(Curriculum.worlds.first { $0.lessons.count >= 3 })
        var u = makeUser()
        u.streak = 0
        u.completedLessons = []   // lessons candidate stays at 0/1
        let done = Array(world.lessons.map(\.id).dropLast())
        u.worldProgress[world.id] = WorldProgress(
            completedLessons: done, masteryLevel: .intermediate, totalXP: 0)

        let m = try #require(MilestoneEngine.next(for: u))
        #expect(m.id == "world-\(world.id)")
        #expect(m.title == "Finish \(world.name)")
        #expect(m.detail == "\(done.count) of \(world.lessons.count) lessons")
        let expected = Double(done.count) / Double(world.lessons.count)
        #expect(abs(m.progress - expected) < 1e-9)
    }

    @Test func completedWorldsNeverAppearAsTargets() throws {
        let world = try #require(Curriculum.worlds.first { !$0.lessons.isEmpty })
        var u = makeUser()
        u.worldProgress[world.id] = WorldProgress(
            completedLessons: world.lessons.map(\.id), masteryLevel: .master, totalXP: 0)
        let m = try #require(MilestoneEngine.next(for: u))
        #expect(m.id != "world-\(world.id)",
                "A 100%-done world is not a 'next' target — it would read as a wall")
    }

    @Test func untouchedWorldsNeverAppearAsTargets() throws {
        // Worlds with zero progress are excluded — only STARTED worlds compete.
        var u = makeUser()
        u.streak = 6   // make the streak the obvious winner
        let m = try #require(MilestoneEngine.next(for: u))
        #expect(!m.id.hasPrefix("world-"))
    }
}

// MARK: - Trophy shelf

struct TrophyShelfTests {

    @Test func shelfHasTwelveUniquelyIdentifiedTrophies() {
        let trophies = MilestoneEngine.trophies(for: makeUser())
        #expect(trophies.count == 12)
        #expect(Set(trophies.map(\.id)).count == trophies.count)
    }

    @Test func freshUserHasEverythingLockedAtZeroProgress() {
        for t in MilestoneEngine.trophies(for: makeUser()) {
            #expect(!t.isUnlocked, "\(t.id) unlocked for a fresh user")
            #expect(t.progress == 0, "\(t.id) shows progress with zero activity")
            #expect(t.detail != "Earned")
        }
    }

    private func trophy(_ id: String, for user: EcilyUser) throws -> Trophy {
        try #require(MilestoneEngine.trophies(for: user).first { $0.id == id })
    }

    @Test func streakTrophiesUnlockAtSevenThirtyAndHundred() throws {
        var u = makeUser()

        u.streak = 7
        #expect(try trophy("streak-7", for: u).isUnlocked)
        #expect(try !trophy("streak-30", for: u).isUnlocked)

        u.streak = 30
        #expect(try trophy("streak-30", for: u).isUnlocked)
        #expect(try !trophy("streak-100", for: u).isUnlocked)

        u.streak = 100
        #expect(try trophy("streak-100", for: u).isUnlocked)
    }

    @Test func streakTrophiesHonorTheBestStreakEverNotJustToday() throws {
        // The streak died, but the 12-day best run still counts forever.
        var u = makeUser()
        u.streak = 1
        u.bestStreak = 12
        #expect(try trophy("streak-7", for: u).isUnlocked,
                "Week of Fire must key off max(streak, bestStreak)")
        let monthly = try trophy("streak-30", for: u)
        #expect(!monthly.isUnlocked)
        #expect(abs(monthly.progress - 12.0 / 30.0) < 1e-9)
        #expect(monthly.detail == "12/30 days")
    }

    @Test func oneDayShortStaysLockedWithHonestProgress() throws {
        var u = makeUser()
        u.streak = 6
        let t = try trophy("streak-7", for: u)
        #expect(!t.isUnlocked)
        #expect(abs(t.progress - 6.0 / 7.0) < 1e-9)
        #expect(t.detail == "6/7 days")
    }

    @Test func unlockedTrophiesCapProgressAtOneAndReadEarned() throws {
        var u = makeUser()
        u.streak = 250   // way past every streak target
        for id in ["streak-7", "streak-30", "streak-100"] {
            let t = try trophy(id, for: u)
            #expect(t.isUnlocked)
            #expect(t.progress == 1.0, "\(id) progress must clamp to 1.0")
            #expect(t.detail == "Earned")
        }
    }

    @Test func lessonTrophiesTrackCompletedLessonCount() throws {
        var u = makeUser()
        u.completedLessons = (1...25).map { "lesson_\($0)" }
        #expect(try trophy("lessons-10", for: u).isUnlocked)
        #expect(try trophy("lessons-25", for: u).isUnlocked)
        let fifty = try trophy("lessons-50", for: u)
        #expect(!fifty.isUnlocked)
        #expect(abs(fifty.progress - 0.5) < 1e-9)
        #expect(fifty.detail == "25/50 lessons")
    }

    @Test func reviewTrophiesCountOnlyAnsweredQuestions() throws {
        var u = makeUser()
        for i in 1...25 {
            u.reviewState["q\(i)"] = ReviewItemState(
                box: 2, nextDue: Date(), lastSeen: Date(), missCount: 0)
        }
        // 10 extra seeded-but-never-answered items must not count.
        for i in 26...35 {
            u.reviewState["q\(i)"] = ReviewItemState(
                box: 1, nextDue: Date(), lastSeen: nil, missCount: 0)
        }
        #expect(try trophy("review-25", for: u).isUnlocked)
        let steelTrap = try trophy("review-100", for: u)
        #expect(!steelTrap.isUnlocked)
        #expect(steelTrap.detail == "25/100 reviews")
    }

    @Test func firstTradeUnlocksOnTheFirstSnapshot() throws {
        var u = makeUser()
        u.portfolio.snapshots = [PortfolioSnapshot(timestamp: Date(), totalValue: 10_000)]
        #expect(try trophy("trade-1", for: u).isUnlocked)
        let floorTrader = try trophy("trade-25", for: u)
        #expect(!floorTrader.isUnlocked)
        #expect(floorTrader.detail == "1/25 trades")
    }

    @Test func worldTrophiesTrackFullyFinishedWorlds() throws {
        let world = try #require(Curriculum.worlds.first { !$0.lessons.isEmpty })
        var u = makeUser()
        u.worldProgress[world.id] = WorldProgress(
            completedLessons: world.lessons.map(\.id), masteryLevel: .master, totalXP: 0)
        #expect(try trophy("world-1", for: u).isUnlocked)
        let tour = try trophy("world-all", for: u)
        #expect(!tour.isUnlocked, "One world is not the full tour")
        #expect(abs(tour.progress - 1.0 / Double(Curriculum.worlds.count)) < 1e-9)
    }
}
