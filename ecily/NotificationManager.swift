//  NotificationManager.swift
//  ecily

import Foundation
import UserNotifications

@MainActor
final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .notDetermined else {
            return settings.authorizationStatus == .authorized
        }
        return (try? await center.requestAuthorization(options: [.alert, .badge, .sound])) ?? false
    }

    /// Schedules a daily streak reminder at 7 PM. Replaces any existing one.
    func scheduleStreakReminder(streakCount: Int) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["ecily.streak"])

        let content = UNMutableNotificationContent()
        content.title = streakCount > 1
            ? "Keep your \(streakCount)-day streak alive!"
            : "Start your streak today!"
        content.body = streakCount > 1
            ? "You're on a roll. Jump back into Ecily for just 2 minutes."
            : "One lesson a day keeps the broke away. Open Ecily."
        content.sound = .default
        content.badge = 1

        var comps = DateComponents()
        comps.hour   = 19
        comps.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let request = UNNotificationRequest(identifier: "ecily.streak", content: content, trigger: trigger)
        center.add(request)
    }

    func clearBadge() {
        UNUserNotificationCenter.current().setBadgeCount(0) { _ in }
    }
}
