//
//  NotificationPlannerTests.swift
//  ecilyTests
//
//  Adaptive notification system: escalation-ladder selection (streak tiers,
//  milestone-proximity override, streak-just-lost override), day-keyed copy
//  rotation, and the adaptive reminder-time math in NotificationManager
//  (median open time, ~30 min early, clamped 08:00-21:30).
//
//  NOTE on scope:
//  - NotificationPlanner.plan is pure (now/calendar injected) — tested with a
//    fixed UTC gregorian calendar and mid-year dates so day-of-year rotation
//    never crosses the Dec 31 → Jan 1 ordinality reset.
//  - NotificationManager.reminderTime / recordAppOpen read and write
//    UserDefaults.standard ("ecily.openMinutes"), so those tests run in a
//    .serialized suite that saves and restores the key around every test.
//  - The actual UNUserNotificationCenter scheduling (rebuildSchedule) is
//    OS-level I/O and is intentionally not tested here.
//

import Testing
import Foundation
@testable import ecily

// MARK: - Fixed-clock helpers

private enum Clock {
    /// Gregorian UTC — deterministic regardless of simulator locale.
    static var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    /// Noon UTC on a given day of June 2026 (mid-year, far from ordinality wrap).
    static func june(_ day: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 6, day: day, hour: 12))!
    }
}

// MARK: - Streak milestone arithmetic (pure)

struct StreakMilestoneTests {

    @Test func milestoneLadderIsSevenFourteenThirtyFiftyHundred() {
        #expect(NotificationPlanner.streakMilestones == [7, 14, 30, 50, 100])
    }

    @Test func nextMilestoneIsStrictlyAbove() {
        #expect(NotificationPlanner.nextStreakMilestone(after: 0) == 7)
        #expect(NotificationPlanner.nextStreakMilestone(after: 6) == 7)
        #expect(NotificationPlanner.nextStreakMilestone(after: 7) == 14)
        #expect(NotificationPlanner.nextStreakMilestone(after: 14) == 30)
        #expect(NotificationPlanner.nextStreakMilestone(after: 29) == 30)
        #expect(NotificationPlanner.nextStreakMilestone(after: 49) == 50)
        #expect(NotificationPlanner.nextStreakMilestone(after: 99) == 100)
    }

    @Test func beyondTheLastMilestoneThereIsNothingLeft() {
        #expect(NotificationPlanner.nextStreakMilestone(after: 100) == nil)
        #expect(NotificationPlanner.nextStreakMilestone(after: 365) == nil)
    }
}

// MARK: - Day-of copy tiers (1-2 / 3-6 / 7-29 / 30+)

struct DayOfCopyTierTests {

    /// Each tier carries at least one static title that no other tier has —
    /// the cheapest unambiguous tier fingerprint.
    private func titles(_ streak: Int) -> [String] {
        NotificationPlanner.dayOfCopy(streak: streak).map(\.0)
    }

    @Test func fragileNewStreaksGetTierOneCopy() {
        for streak in [0, 1, 2] {
            #expect(titles(streak).contains("Your streak is brand new"),
                    "Streak \(streak) must use the fragile-new-streak tier")
        }
    }

    @Test func threeToSixGetsTierTwoCopy() {
        for streak in [3, 4, 5, 6] {
            #expect(titles(streak).contains("Streak check"),
                    "Streak \(streak) must use the 3-6 day tier")
        }
    }

    @Test func sevenToTwentyNineGetsTierThreeCopy() {
        for streak in [7, 15, 29] {
            #expect(titles(streak).contains("Streak alert"),
                    "Streak \(streak) must use the 7-29 day tier")
        }
    }

    @Test func thirtyPlusGetsLegendaryCopy() {
        for streak in [30, 50, 100, 365] {
            #expect(titles(streak).contains("Guard the streak"),
                    "Streak \(streak) must use the 30+ legendary tier")
        }
    }

    @Test func tierBoundariesFlipAtThreeSevenAndThirty() {
        #expect(titles(2) != titles(3))
        #expect(titles(6).contains("Streak check") && !titles(7).contains("Streak check"))
        #expect(titles(29).contains("Streak alert") && !titles(30).contains("Streak alert"))
    }
}

// MARK: - Escalation ladder selection (plan)

struct EscalationLadderTests {

    private func plan(streak: Int, justLost: Bool = false,
                      league: NotificationPlanner.LeagueSnapshot? = nil,
                      now: Date = Clock.june(15)) -> [NotificationPlanner.PlannedNotification] {
        NotificationPlanner.plan(
            streak: streak, streakJustLost: justLost, league: league,
            reminderHour: 18, reminderMinute: 30,
            now: now, calendar: Clock.calendar
        )
    }

    private func item(_ id: String, in items: [NotificationPlanner.PlannedNotification])
    -> NotificationPlanner.PlannedNotification? {
        items.first { $0.id == id }
    }

    /// The copy plan() must have chosen if it picked `options` for day +1.
    private func expectedDayPlusOne(_ options: [(String, String)], now: Date) -> (String, String) {
        let slot = Clock.calendar.date(byAdding: .day, value: 1, to: now)!
        return NotificationPlanner.variant(options, on: slot, calendar: Clock.calendar)
    }

    // Ladder structure

    @Test func ladderIsOneTwoThreeFiveSevenWithoutLeague() {
        let items = plan(streak: 10)
        #expect(items.map(\.id) == ["ecily.daily.1", "ecily.daily.2", "ecily.daily.3",
                                    "ecily.daily.5", "ecily.daily.7"])
    }

    @Test func everyLadderStepFiresAtTheAdaptiveTimeOnTheRightDay() throws {
        let now = Clock.june(15)
        let items = plan(streak: 10, now: now)
        for offset in [1, 2, 3, 5, 7] {
            let it = try #require(item("ecily.daily.\(offset)", in: items))
            let expectedDay = Clock.calendar.dateComponents(
                [.year, .month, .day],
                from: Clock.calendar.date(byAdding: .day, value: offset, to: now)!
            )
            #expect(it.dateComponents.year == expectedDay.year)
            #expect(it.dateComponents.month == expectedDay.month)
            #expect(it.dateComponents.day == expectedDay.day)
            #expect(it.dateComponents.hour == 18)
            #expect(it.dateComponents.minute == 30)
        }
    }

    @Test func leagueNudgeAppearsOnlyWithASnapshotAndLandsOnSaturday() throws {
        #expect(item("ecily.league", in: plan(streak: 10)) == nil)

        let snap = NotificationPlanner.LeagueSnapshot(
            name: "Bull Pen", rank: 4, memberCount: 20, updatedAt: Clock.june(15))
        let items = plan(streak: 10, league: snap)
        let nudge = try #require(item("ecily.league", in: items))
        let fireDate = try #require(Clock.calendar.date(from: nudge.dateComponents))
        #expect(Clock.calendar.component(.weekday, from: fireDate) == 7,
                "League nudge must land on a Saturday")
        #expect(fireDate > Clock.june(15))
        #expect(fireDate <= Clock.calendar.date(byAdding: .day, value: 7, to: Clock.june(15))!)
        #expect(nudge.dateComponents.hour == 18)
        #expect(nudge.dateComponents.minute == 30)
    }

    // Day +1 selection: default / milestone proximity / streak just lost

    @Test func farFromAMilestoneDayOneUsesTieredDayOfCopy() throws {
        let now = Clock.june(15)
        // Streak 10 → next milestone 14, 4 days away (> 3) → plain day-of copy.
        let it = try #require(item("ecily.daily.1", in: plan(streak: 10, now: now)))
        let expected = expectedDayPlusOne(NotificationPlanner.dayOfCopy(streak: 10), now: now)
        #expect(it.title == expected.0)
        #expect(it.body == expected.1)
    }

    @Test func withinThreeDaysOfAMilestoneTheOverrideKicksIn() throws {
        let now = Clock.june(15)
        // Streak 5 → milestone 7 is 2 away → milestone copy wins.
        let it = try #require(item("ecily.daily.1", in: plan(streak: 5, now: now)))
        let expected = expectedDayPlusOne(
            NotificationPlanner.milestoneCopy(streak: 5, milestone: 7), now: now)
        #expect(it.title == expected.0)
        #expect(it.body == expected.1)
    }

    @Test func milestoneOverrideBoundaryIsExactlyThreeDaysOut() throws {
        let now = Clock.june(15)
        // Streak 4 → 7 is exactly 3 away → override fires.
        let at4 = try #require(item("ecily.daily.1", in: plan(streak: 4, now: now)))
        let milestone = expectedDayPlusOne(
            NotificationPlanner.milestoneCopy(streak: 4, milestone: 7), now: now)
        #expect(at4.title == milestone.0)

        // Streak 3 → 7 is 4 away → no override, plain day-of copy.
        let at3 = try #require(item("ecily.daily.1", in: plan(streak: 3, now: now)))
        let dayOf = expectedDayPlusOne(NotificationPlanner.dayOfCopy(streak: 3), now: now)
        #expect(at3.title == dayOf.0)
    }

    @Test func milestoneOverrideNeedsAStreakOfAtLeastThree() throws {
        let now = Clock.june(15)
        // Streak 2 is "close" to nothing yet (7 is 5 away) AND below the
        // streak >= 3 floor — must read as plain tier-one day-of copy.
        let it = try #require(item("ecily.daily.1", in: plan(streak: 2, now: now)))
        let expected = expectedDayPlusOne(NotificationPlanner.dayOfCopy(streak: 2), now: now)
        #expect(it.title == expected.0)
        #expect(it.body == expected.1)
    }

    @Test func aJustLostStreakBeatsEvenMilestoneProximity() throws {
        let now = Clock.june(15)
        // Streak 28 would normally trigger the 30-milestone override (2 away),
        // but a just-lost streak must switch to repair framing instead.
        let it = try #require(item("ecily.daily.1", in: plan(streak: 28, justLost: true, now: now)))
        let expected = expectedDayPlusOne(NotificationPlanner.repairCopy(), now: now)
        #expect(it.title == expected.0)
        #expect(it.body == expected.1)
    }

    @Test func quietUserLadderUsesItsOwnCopySets() throws {
        let now = Clock.june(15)
        let items = plan(streak: 10, now: now)
        let sets: [(offset: Int, copies: [(String, String)])] = [
            (2, NotificationPlanner.slippedCopy()),
            (3, NotificationPlanner.comebackCopy()),
            (5, NotificationPlanner.reEngageCopy()),
            (7, NotificationPlanner.lastCallCopy())
        ]
        for set in sets {
            let it = try #require(item("ecily.daily.\(set.offset)", in: items))
            let slot = Clock.calendar.date(byAdding: .day, value: set.offset, to: now)!
            let expected = NotificationPlanner.variant(set.copies, on: slot, calendar: Clock.calendar)
            #expect(it.title == expected.0, "Day +\(set.offset) pulled the wrong copy set")
            #expect(it.body == expected.1)
        }
    }
}

// MARK: - Copy-variant rotation (day N vs day N+1)

struct CopyVariantRotationTests {

    @Test func variantWalksConsecutiveIndicesOnConsecutiveDays() {
        let options = ["a", "b", "c", "d"]
        let dayN = NotificationPlanner.variant(options, on: Clock.june(10), calendar: Clock.calendar)
        let dayN1 = NotificationPlanner.variant(options, on: Clock.june(11), calendar: Clock.calendar)
        #expect(dayN != dayN1, "Same copy two days running defeats the rotation")

        // Full cycle: 4 options repeat with period 4, never sooner.
        let week = (10...17).map {
            NotificationPlanner.variant(options, on: Clock.june($0), calendar: Clock.calendar)
        }
        #expect(week[0] == week[4])
        #expect(Set(week.prefix(4)).count == 4, "A 4-variant set must cycle through all 4")
    }

    @Test func everyCopySetHasEnoughVariantsToNeverRepeatBackToBack() {
        // The header contract: 4-5 variants per message type. One-variant sets
        // would silently break rotation, so enforce the floor everywhere.
        var sets: [(name: String, copies: [(String, String)])] = [
            ("repair", NotificationPlanner.repairCopy()),
            ("slipped", NotificationPlanner.slippedCopy()),
            ("comeback", NotificationPlanner.comebackCopy()),
            ("reEngage", NotificationPlanner.reEngageCopy()),
            ("lastCall", NotificationPlanner.lastCallCopy()),
            ("milestone", NotificationPlanner.milestoneCopy(streak: 5, milestone: 7))
        ]
        for streak in [1, 4, 10, 50] {
            sets.append(("dayOf(\(streak))", NotificationPlanner.dayOfCopy(streak: streak)))
        }
        for rank in [1, 2, 3, 8] {
            let snap = NotificationPlanner.LeagueSnapshot(
                name: "L", rank: rank, memberCount: 20, updatedAt: Date())
            sets.append(("league(rank \(rank))", NotificationPlanner.leagueCopy(snap)))
        }
        for set in sets {
            #expect(set.copies.count >= 4, "\(set.name) has \(set.copies.count) variants — contract is 4-5")
        }
    }

    @Test func plannedDayPlusOneCopyDiffersAcrossConsecutiveDays() throws {
        // The end-to-end guarantee: rebuilding the schedule tomorrow must not
        // produce the same day +1 message it produced today.
        func dayOne(now: Date) throws -> NotificationPlanner.PlannedNotification {
            let items = NotificationPlanner.plan(
                streak: 10, streakJustLost: false, league: nil,
                reminderHour: 18, reminderMinute: 30, now: now, calendar: Clock.calendar)
            return try #require(items.first { $0.id == "ecily.daily.1" })
        }
        let today = try dayOne(now: Clock.june(15))
        let tomorrow = try dayOne(now: Clock.june(16))
        #expect(today.title != tomorrow.title || today.body != tomorrow.body)
    }

    @Test func emptyOptionArrayCannotHappenButVariantStillIndexesSafely() {
        // variant's `max(options.count, 1)` guard: a single-element array is
        // the degenerate floor and must return that element for any date.
        let only = NotificationPlanner.variant(["solo"], on: Clock.june(15), calendar: Clock.calendar)
        #expect(only == "solo")
    }
}

// MARK: - League copy framing by rank

struct LeagueCopyFramingTests {

    private func snap(rank: Int) -> NotificationPlanner.LeagueSnapshot {
        .init(name: "Bull Pen", rank: rank, memberCount: 25, updatedAt: Date())
    }

    @Test func rankOneGetsDefendTheCrownFraming() {
        #expect(NotificationPlanner.leagueCopy(snap(rank: 1)).map(\.0).contains("Defend the crown"))
    }

    @Test func ranksTwoAndThreeGetPromotionFraming() {
        for rank in [2, 3] {
            #expect(NotificationPlanner.leagueCopy(snap(rank: rank)).map(\.0).contains("Promotion watch"),
                    "Rank \(rank) is striking distance — must use promotion framing")
        }
    }

    @Test func everyoneElseGetsTheGenericNudge() {
        for rank in [0, 4, 12] {
            #expect(NotificationPlanner.leagueCopy(snap(rank: rank)).map(\.0).contains("League check-in"),
                    "Rank \(rank) must fall back to the generic league nudge")
        }
    }
}

// MARK: - League snapshot cache (UserDefaults-backed, serialized)

@Suite(.serialized)
struct LeagueSnapshotCacheTests {

    private static let key = "ecily.league.snapshot"

    private func withCleanCache(_ body: () throws -> Void) rethrows {
        let saved = UserDefaults.standard.data(forKey: Self.key)
        defer {
            if let saved { UserDefaults.standard.set(saved, forKey: Self.key) }
            else { UserDefaults.standard.removeObject(forKey: Self.key) }
        }
        UserDefaults.standard.removeObject(forKey: Self.key)
        try body()
    }

    @Test func cacheRoundTripsAndClearWipesIt() throws {
        try withCleanCache {
            #expect(NotificationPlanner.cachedLeagueSnapshot() == nil)
            NotificationPlanner.cacheLeagueSnapshot(name: "Bull Pen", rank: 3, memberCount: 18)
            let snap = try #require(NotificationPlanner.cachedLeagueSnapshot())
            #expect(snap.name == "Bull Pen")
            #expect(snap.rank == 3)
            #expect(snap.memberCount == 18)
            NotificationPlanner.clearLeagueSnapshot()
            #expect(NotificationPlanner.cachedLeagueSnapshot() == nil)
        }
    }

    @Test func staleSnapshotsOlderThanFourteenDaysAreDropped() throws {
        try withCleanCache {
            let stale = NotificationPlanner.LeagueSnapshot(
                name: "Old League", rank: 1, memberCount: 10,
                updatedAt: Date().addingTimeInterval(-15 * 86_400))
            UserDefaults.standard.set(try JSONEncoder().encode(stale), forKey: Self.key)
            #expect(NotificationPlanner.cachedLeagueSnapshot() == nil,
                    "A 15-day-old snapshot is a dead season and must read as nil")
        }
    }
}

// MARK: - Adaptive reminder time (NotificationManager, UserDefaults-backed)

@Suite(.serialized)
@MainActor
struct AdaptiveReminderTimeTests {

    private static let key = "ecily.openMinutes"

    /// Runs `body` against a controlled sample set, restoring whatever the
    /// simulator had stored afterwards.
    private func withSamples(_ samples: [Int]?, _ body: () throws -> Void) rethrows {
        let saved = UserDefaults.standard.array(forKey: Self.key)
        defer {
            if let saved { UserDefaults.standard.set(saved, forKey: Self.key) }
            else { UserDefaults.standard.removeObject(forKey: Self.key) }
        }
        if let samples { UserDefaults.standard.set(samples, forKey: Self.key) }
        else { UserDefaults.standard.removeObject(forKey: Self.key) }
        try body()
    }

    /// A concrete Date at hour:minute in the current calendar — recordAppOpen
    /// extracts hour/minute via Calendar.current, so this stays deterministic.
    private func date(hour: Int, minute: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 6, day: 10,
                                                   hour: hour, minute: minute))!
    }

    @Test func fewerThanThreeSamplesFallsBackToSevenPM() {
        for samples in [nil, [], [600], [600, 620]] as [[Int]?] {
            withSamples(samples) {
                let t = NotificationManager.shared.reminderTime
                #expect(t.hour == 19 && t.minute == 0,
                        "\(String(describing: samples)) → must fall back to 19:00")
            }
        }
    }

    @Test func reminderIsThirtyMinutesBeforeTheMedianOpen() {
        // Opens at 09:00, 10:00, 11:00 → median 10:00 → reminder 09:30.
        withSamples([9 * 60, 10 * 60, 11 * 60]) {
            let t = NotificationManager.shared.reminderTime
            #expect(t.hour == 9 && t.minute == 30)
        }
        // Order must not matter — the median is over the SORTED samples.
        withSamples([11 * 60, 9 * 60, 10 * 60]) {
            let t = NotificationManager.shared.reminderTime
            #expect(t.hour == 9 && t.minute == 30)
        }
    }

    @Test func evenSampleCountUsesTheUpperMedian() {
        // [10:00, 10:20, 10:40, 11:00] → index 4/2 = 2 → 10:40 → 10:10.
        withSamples([600, 620, 640, 660]) {
            let t = NotificationManager.shared.reminderTime
            #expect(t.hour == 10 && t.minute == 10)
        }
    }

    @Test func earlyBirdsClampToEightAM() {
        // Median open 07:00 → naive 06:30 → clamped to 08:00.
        withSamples([7 * 60, 7 * 60, 7 * 60]) {
            let t = NotificationManager.shared.reminderTime
            #expect(t.hour == 8 && t.minute == 0)
        }
    }

    @Test func nightOwlsClampToNineThirtyPM() {
        // Median open 23:30 → naive 23:00 → clamped to 21:30.
        withSamples([23 * 60 + 30, 23 * 60 + 30, 23 * 60 + 30]) {
            let t = NotificationManager.shared.reminderTime
            #expect(t.hour == 21 && t.minute == 30)
        }
    }

    @Test func recordAppOpenStoresMinutesPastMidnight() {
        withSamples([]) {
            NotificationManager.shared.recordAppOpen(now: date(hour: 14, minute: 25))
            let samples = UserDefaults.standard.array(forKey: Self.key) as? [Int]
            #expect(samples == [14 * 60 + 25])
        }
    }

    @Test func sampleWindowKeepsOnlyTheLastFourteenOpens() {
        withSamples([]) {
            for minute in 0..<20 {
                NotificationManager.shared.recordAppOpen(now: date(hour: 10, minute: minute))
            }
            let samples = UserDefaults.standard.array(forKey: Self.key) as? [Int] ?? []
            #expect(samples.count == 14)
            // Oldest six dropped — window starts at 10:06 and ends at 10:19.
            #expect(samples.first == 10 * 60 + 6)
            #expect(samples.last == 10 * 60 + 19)
        }
    }
}
