//
//  NotificationPrimer.swift
//  ecily
//
//  Designed pre-permission moment for notifications. The iOS system alert is
//  a one-shot, so it never fires cold — this sheet sells the value first
//  (Cily protecting the streak) and only the "Turn on reminders" CTA
//  triggers the real prompt via NotificationManager.requestPermission().
//
//  Trigger policy (NotificationPrimerGate, presented from MainTabView):
//  shows after the user's first lesson completion lands them back on the
//  main UI, or at a later session start with >= 1 lesson done. Asks at most
//  twice ever; "Not now" defers any second ask by at least 5 app sessions.

import SwiftUI

// MARK: - Gate (pure decision logic + persistence)

enum NotificationPrimerGate {
    private static let askCountKey       = "ecily.notifPrimer.askCount"
    private static let lastAskSessionKey = "ecily.notifPrimer.lastAskSession"
    private static let sessionCountKey   = "ecily.notifPrimer.sessionCount"

    /// "Not now" (or a swipe-dismiss) never re-asks for at least this many sessions.
    static let deferSessions = 5
    /// Hard cap — after one deferred re-ask, the primer never appears again.
    static let maxAsks = 2

    /// Call exactly once per app session (MainTabView.onAppear).
    static func bumpSession() {
        let d = UserDefaults.standard
        d.set(d.integer(forKey: sessionCountKey) + 1, forKey: sessionCountKey)
    }

    /// Whether the primer is allowed to appear right now (ask budget + cooldown).
    /// Permission state is checked separately via NotificationManager.
    static var mayShow: Bool {
        let d = UserDefaults.standard
        let asks = d.integer(forKey: askCountKey)
        if asks == 0 { return true }
        guard asks < maxAsks else { return false }
        let sessionsSince = d.integer(forKey: sessionCountKey) - d.integer(forKey: lastAskSessionKey)
        return sessionsSince >= deferSessions
    }

    /// Records that the primer was shown — counts as an ask regardless of outcome.
    static func recordAsk() {
        let d = UserDefaults.standard
        d.set(d.integer(forKey: askCountKey) + 1, forKey: askCountKey)
        d.set(d.integer(forKey: sessionCountKey), forKey: lastAskSessionKey)
    }
}

// MARK: - Sheet

struct NotificationPrimerSheet: View {
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    @State private var requesting = false

    private var accent: Color { userVM.accentColor }

    var body: some View {
        VStack(spacing: 0) {
            RiveCilyView(size: 84, expression: .worried)
                .padding(.top, EcilyDesign.Spacing.xl)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)

            Text("Cily can nudge you before your streak breaks")
                .font(EcilyDesign.Typography.title(.bold))
                .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                .multilineTextAlignment(.center)
                .padding(.top, EcilyDesign.Spacing.lg)
                .padding(.horizontal, EcilyDesign.Spacing.xl)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)

            Text("One gentle reminder a day, timed to when you usually learn.")
                .font(EcilyDesign.Typography.body())
                .foregroundColor(EcilyDesign.Colors.adaptiveTextSecondary(colorScheme))
                .multilineTextAlignment(.center)
                .padding(.top, EcilyDesign.Spacing.sm)
                .padding(.horizontal, EcilyDesign.Spacing.xl)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)

            Spacer(minLength: EcilyDesign.Spacing.lg)

            Button {
                turnOnReminders()
            } label: {
                Text("Turn on reminders")
                    .font(EcilyDesign.Typography.label(.bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        Capsule()
                            .fill(accent)
                            .shadow(color: accent.opacity(0.45), radius: 14, y: 5)
                    )
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(requesting)
            .padding(.horizontal, EcilyDesign.Spacing.lg)

            Button {
                EcilyFeel.tap()
                dismiss()
            } label: {
                Text("Not now")
                    .font(EcilyDesign.Typography.label(.semibold))
                    .foregroundColor(EcilyDesign.Colors.adaptiveTextSecondary(colorScheme))
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.top, EcilyDesign.Spacing.xs)
            .padding(.bottom, EcilyDesign.Spacing.lg)
        }
        .onAppear {
            // Shown == asked, regardless of which way the user dismisses it.
            NotificationPrimerGate.recordAsk()
            withAnimation(EcilyMotion.adapted(EcilyMotion.reveal, reduceMotion: reduceMotion).delay(0.10)) {
                appeared = true
            }
        }
    }

    private func turnOnReminders() {
        guard !requesting else { return }
        requesting = true
        EcilyFeel.tap()
        Task { @MainActor in
            let granted = await NotificationManager.shared.requestPermission()
            if granted {
                NotificationManager.shared.refreshSchedule(streak: userVM.user?.streak ?? 0)
                EcilyFeel.success()
            }
            dismiss()
        }
    }
}
