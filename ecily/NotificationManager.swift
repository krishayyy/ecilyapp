//  NotificationManager.swift
//  ecily
//
//  Adaptive notification scheduler. Learns the user's typical open time
//  (last 14 opens, UserDefaults) and fires reminders ~30 minutes before
//  their median open, falling back to 7 PM. The actual escalation ladder
//  and copy rotation live in NotificationPlanner (pure, testable).
//
//  Rescheduling is driven from UserViewModel — every streak update rebuilds
//  the entire pending schedule, so the +2/+3/+5/+7-day ladder only ever
//  fires when the user actually goes quiet.

import Foundation
import UserNotifications

@MainActor
final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    private let openMinutesKey = "ecily.openMinutes"
    private let maxOpenSamples = 14
    private let idPrefix = "ecily."

    /// True while the user has never seen the iOS system prompt. The primer
    /// flow (NotificationPrimer.swift) checks this before ever appearing.
    var isPermissionUndetermined: Bool {
        get async {
            await UNUserNotificationCenter.current()
                .notificationSettings().authorizationStatus == .notDetermined
        }
    }

    /// Triggers the REAL iOS permission alert. The system prompt is a
    /// one-shot, so this must only ever be called from an explicit user
    /// action — currently the "Turn on reminders" CTA in
    /// NotificationPrimerSheet. Never call it from launch paths.
    func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .notDetermined else {
            return settings.authorizationStatus == .authorized
        }
        return (try? await center.requestAuthorization(options: [.alert, .badge, .sound])) ?? false
    }

    // MARK: - Open-time tracking

    /// Records the current time of day as an open sample (minutes past
    /// midnight, last 14 kept). Called from UserViewModel on streak updates,
    /// which run on every Home appearance.
    func recordAppOpen(now: Date = Date()) {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: now)
        let minutes = (comps.hour ?? 19) * 60 + (comps.minute ?? 0)
        var samples = UserDefaults.standard.array(forKey: openMinutesKey) as? [Int] ?? []
        samples.append(minutes)
        if samples.count > maxOpenSamples {
            samples.removeFirst(samples.count - maxOpenSamples)
        }
        UserDefaults.standard.set(samples, forKey: openMinutesKey)
    }

    /// Reminder slot: ~30 minutes before the median open time, clamped to
    /// 08:00-21:30 so we never ping overnight. Fewer than 3 samples → 7 PM.
    var reminderTime: (hour: Int, minute: Int) {
        let samples = (UserDefaults.standard.array(forKey: openMinutesKey) as? [Int]) ?? []
        guard samples.count >= 3 else { return (19, 0) }
        let median = samples.sorted()[samples.count / 2]
        let target = min(max(median - 30, 8 * 60), 21 * 60 + 30)
        return (target / 60, target % 60)
    }

    // MARK: - Scheduling

    /// Rebuilds the full pending schedule from the current streak state.
    /// - Parameters:
    ///   - streak: the user's streak after today's update.
    ///   - streakJustLost: true when a real streak (>1) just reset to 1 —
    ///     tomorrow's message switches to streak-repair framing.
    func refreshSchedule(streak: Int, streakJustLost: Bool = false) {
        Task { await rebuildSchedule(streak: streak, streakJustLost: streakJustLost) }
    }

    private func rebuildSchedule(streak: Int, streakJustLost: Bool) async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized
                || settings.authorizationStatus == .provisional else { return }

        // Clear every notification we own (incl. the legacy "ecily.streak"
        // repeating reminder from the old scheduler) before re-planning.
        let pending = await center.pendingNotificationRequests()
        let ours = pending.map(\.identifier).filter { $0.hasPrefix(idPrefix) }
        if !ours.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: ours)
        }

        let time = reminderTime
        let plan = NotificationPlanner.plan(
            streak: streak,
            streakJustLost: streakJustLost,
            league: NotificationPlanner.cachedLeagueSnapshot(),
            reminderHour: time.hour,
            reminderMinute: time.minute
        )

        for item in plan {
            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default
            content.badge = 1
            let trigger = UNCalendarNotificationTrigger(dateMatching: item.dateComponents, repeats: false)
            center.add(UNNotificationRequest(identifier: item.id, content: content, trigger: trigger),
                       withCompletionHandler: nil)
        }
    }

    func clearBadge() {
        UNUserNotificationCenter.current().setBadgeCount(0) { _ in }
    }
}
