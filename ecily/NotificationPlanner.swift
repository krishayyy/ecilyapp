//
//  NotificationPlanner.swift
//  ecily
//
//  Pure planning logic for the adaptive notification system. Decides WHAT
//  fires WHEN — NotificationManager owns the UNUserNotificationCenter calls.
//
//  Copy rotation: every message type carries 4-5 variants and the variant is
//  picked by day-of-year, so the message on day N+1 never repeats day N.
//
//  Escalation ladder (relative to the last app open, all at the user's
//  adaptive reminder time):
//    +1d  day-of streak message — tiered by streak length; overridden by
//         milestone proximity ("2 days from a 30-day streak") or, if the
//         streak was just lost, streak-repair framing
//    +2d  streak slipped — comeback framing (fires only if they went quiet)
//    +3d  gentle comeback
//    +5d  re-engagement (reviews piling up)
//    +7d  last call
//    weekly (Saturday) league nudge — promotion framing when the cached
//         snapshot shows striking distance, generic otherwise
//

import Foundation

enum NotificationPlanner {

    // MARK: - Planned item

    struct PlannedNotification {
        let id: String
        let title: String
        let body: String
        let dateComponents: DateComponents
    }

    // MARK: - League snapshot cache
    //
    // Rank data lives in SocialService (Firestore listeners) and is not
    // cheaply available at schedule time. HomeView's league card caches the
    // last-seen standing here; the planner reads it and degrades to a generic
    // league nudge when the snapshot is missing or stale.

    struct LeagueSnapshot: Codable {
        let name: String
        let rank: Int          // 0 = unknown
        let memberCount: Int
        let updatedAt: Date
    }

    private static let leagueCacheKey = "ecily.league.snapshot"

    static func cacheLeagueSnapshot(name: String, rank: Int, memberCount: Int) {
        let snap = LeagueSnapshot(name: name, rank: rank, memberCount: memberCount, updatedAt: Date())
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: leagueCacheKey)
        }
    }

    static func clearLeagueSnapshot() {
        UserDefaults.standard.removeObject(forKey: leagueCacheKey)
    }

    static func cachedLeagueSnapshot() -> LeagueSnapshot? {
        guard let data = UserDefaults.standard.data(forKey: leagueCacheKey),
              let snap = try? JSONDecoder().decode(LeagueSnapshot.self, from: data),
              Date().timeIntervalSince(snap.updatedAt) < 14 * 86_400   // stale = season likely over
        else { return nil }
        return snap
    }

    // MARK: - Streak milestones

    static let streakMilestones = [7, 14, 30, 50, 100]

    static func nextStreakMilestone(after streak: Int) -> Int? {
        streakMilestones.first { $0 > streak }
    }

    // MARK: - Plan

    static func plan(
        streak: Int,
        streakJustLost: Bool,
        league: LeagueSnapshot?,
        reminderHour: Int,
        reminderMinute: Int,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> [PlannedNotification] {
        var items: [PlannedNotification] = []

        func fire(daysAhead: Int) -> (comps: DateComponents, date: Date)? {
            guard let day = calendar.date(byAdding: .day, value: daysAhead, to: now) else { return nil }
            var comps = calendar.dateComponents([.year, .month, .day], from: day)
            comps.hour = reminderHour
            comps.minute = reminderMinute
            return (comps, day)
        }

        // Day +1 — the day-of streak message.
        if let slot = fire(daysAhead: 1) {
            let copy: (title: String, body: String)
            if streakJustLost {
                copy = variant(repairCopy(), on: slot.date, calendar: calendar)
            } else if let m = nextStreakMilestone(after: streak), m - streak <= 3, streak >= 3 {
                copy = variant(milestoneCopy(streak: streak, milestone: m), on: slot.date, calendar: calendar)
            } else {
                copy = variant(dayOfCopy(streak: streak), on: slot.date, calendar: calendar)
            }
            items.append(.init(id: "ecily.daily.1", title: copy.title, body: copy.body, dateComponents: slot.comps))
        }

        // Quiet-user ladder — each step only ever fires if the user stayed away
        // (every app open rebuilds this schedule from scratch).
        let ladder: [(offset: Int, copies: [(String, String)])] = [
            (2, slippedCopy()),
            (3, comebackCopy()),
            (5, reEngageCopy()),
            (7, lastCallCopy())
        ]
        for step in ladder {
            guard let slot = fire(daysAhead: step.offset) else { continue }
            let copy = variant(step.copies, on: slot.date, calendar: calendar)
            items.append(.init(
                id: "ecily.daily.\(step.offset)",
                title: copy.0, body: copy.1,
                dateComponents: slot.comps
            ))
        }

        // Weekly league nudge — next Saturday at the adaptive reminder time.
        if let league {
            var match = DateComponents()
            match.weekday = 7
            match.hour = reminderHour
            match.minute = reminderMinute
            if let next = calendar.nextDate(after: now, matching: match, matchingPolicy: .nextTime) {
                let comps = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: next)
                let copy = variant(leagueCopy(league), on: next, calendar: calendar)
                items.append(.init(id: "ecily.league", title: copy.0, body: copy.1, dateComponents: comps))
            }
        }

        return items
    }

    // MARK: - Variant rotation

    /// Day-of-year keyed pick — consecutive days walk consecutive indices, so
    /// the same slot never shows the same copy two days running.
    static func variant<T>(_ options: [T], on date: Date, calendar: Calendar = .current) -> T {
        let day = calendar.ordinality(of: .day, in: .year, for: date) ?? 0
        return options[day % max(options.count, 1)]
    }

    private static func dayWord(_ n: Int) -> String { n == 1 ? "1 day" : "\(n) days" }

    // MARK: - Copy: day-of streak message (tiered)

    static func dayOfCopy(streak: Int) -> [(String, String)] {
        switch streak {
        case ..<3:
            return [
                ("Day \(streak + 1) is right there", "Two minutes today and the streak keeps breathing."),
                ("Your streak is brand new", "New streaks are fragile. Feed it one quick lesson."),
                ("Don't ghost day \(streak + 1)", "One lesson a day keeps the broke away."),
                ("Keep it rolling", "\(dayWord(max(streak, 1))) down. Today makes it official.")
            ]
        case 3..<7:
            return [
                ("\(streak) days and counting", "Most people quit by now. You're not most people."),
                ("Streak check", "Your \(streak)-day streak needs today to survive."),
                ("Quick save the streak", "Two minutes now beats starting from zero tomorrow."),
                ("Day \(streak + 1) loading", "Your money brain is compounding. Don't interrupt it.")
            ]
        case 7..<30:
            return [
                ("Protect the \(streak)-day streak", "You've built something real. Don't let today erase it."),
                ("\(streak) days on the line", "One quick lesson keeps the whole run alive."),
                ("Your streak misses you", "\(streak) days strong. It would be a shame to stop now."),
                ("Real talk", "Restarting from day 1 hurts more than 2 minutes today."),
                ("Streak alert", "Today's the only thing between you and day \(streak + 1).")
            ]
        default:
            return [
                ("\(streak) days. Legendary.", "Streaks like this don't grow on trees. Keep it alive."),
                ("Guard the streak", "\(streak) days of work rides on the next few hours."),
                ("You're in rare air", "Almost nobody hits \(streak) days. Don't stop at almost."),
                ("Two minutes vs. \(streak) days", "Easy math. Open Ecily.")
            ]
        }
    }

    // MARK: - Copy: milestone proximity

    static func milestoneCopy(streak: Int, milestone: Int) -> [(String, String)] {
        let away = milestone - streak
        return [
            ("\(dayWord(away)) from a \(milestone)-day streak", "So close it would be criminal to miss today."),
            ("The \(milestone)-day mark is near", "Just \(dayWord(away)) to go. Today is one of them."),
            ("Almost at \(milestone) days", "\(dayWord(away)) left. Keep the run alive."),
            ("Milestone watch", "\(dayWord(away)) between you and a \(milestone)-day streak.")
        ]
    }

    // MARK: - Copy: streak just lost (repair framing, fires next day)

    static func repairCopy() -> [(String, String)] {
        [
            ("Streak repair starts now", "Yesterday's gone. Day 1 of the comeback is today."),
            ("Round two", "Every legendary streak has a restart story. Write yours."),
            ("The comeback episode", "Lost streaks rebuild fast — day 1 takes two minutes."),
            ("Fresh start, same goal", "Your money brain didn't reset. Pick the streak back up.")
        ]
    }

    // MARK: - Copy: quiet-user ladder

    static func slippedCopy() -> [(String, String)] {
        [
            ("Your streak slipped", "It happens. The comeback starts with one quick lesson."),
            ("Streak down — not out", "Two days quiet. The rebuild starts whenever you do."),
            ("Plot twist", "The streak broke. The knowledge didn't. Come restart."),
            ("Day 1 again?", "Restarting is undefeated. One lesson gets you back.")
        ]
    }

    static func comebackCopy() -> [(String, String)] {
        [
            ("Cily checked the charts", "Three days quiet. Your reviews are stacking up."),
            ("Still here", "Your lessons didn't go anywhere. Neither did Cily."),
            ("Quick reset", "Three days off. One lesson back. That's the whole deal."),
            ("Your move", "The streak board is empty without you.")
        ]
    }

    static func reEngageCopy() -> [(String, String)] {
        [
            ("Five days. Cily noticed.", "Money skills fade fast — a 2-minute review fixes that."),
            ("Your reviews are piling up", "Five days of questions are waiting. Knock them out."),
            ("Miss you, honestly", "Five days out. Come flex that money brain."),
            ("Small step, big save", "One lesson today restarts everything.")
        ]
    }

    static func lastCallCopy() -> [(String, String)] {
        [
            ("A week without Ecily", "Your future self called. They want the streak back."),
            ("Week-long break, huh", "Fair. But your money questions aren't answering themselves."),
            ("Open invite", "Seven days off. The first lesson back is the easiest one."),
            ("Still saving you a seat", "Everything you built is right where you left it.")
        ]
    }

    // MARK: - Copy: weekly league

    static func leagueCopy(_ league: LeagueSnapshot) -> [(String, String)] {
        let name = league.name
        switch league.rank {
        case 1:
            return [
                ("#1 in \(name)", "Top of the table. Stay sharp — the gap resets weekly."),
                ("Defend the crown", "You lead \(name). One lazy week changes that."),
                ("League leader", "Still #1 in \(name). Keep it boring for everyone else."),
                ("View from the top", "#1 of \(league.memberCount) in \(name). Hold the line this week.")
            ]
        case 2, 3:
            return [
                ("Promotion watch", "#\(league.rank) of \(league.memberCount) in \(name). One good week moves you up."),
                ("You're \(league.rank == 2 ? "one spot" : "two spots") from the top", "\(name) is tight. Make some trades."),
                ("So close in \(name)", "#\(league.rank) and climbing. This week could flip it."),
                ("Striking distance", "The top of \(name) is within reach. Check your matchup.")
            ]
        default:
            return [
                ("League check-in", "\(name) kept moving this week. See where you stand."),
                ("Your league misses you", "Fresh week in \(name). Time to climb."),
                ("New week, new matchup", "\(name) resets the race weekly. Go look."),
                ("Scoreboard's live", "See who's up in \(name) — and pass them.")
            ]
        }
    }
}
