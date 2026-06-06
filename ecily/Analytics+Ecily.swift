//
//  Analytics+Ecily.swift
//  ecily
//
//  Thin wrapper around FirebaseAnalytics so call sites stay clean
//  and event names are typed rather than stringly-typed strings.
//

import FirebaseAnalytics

enum EcilyEvent {

    // MARK: - Auth
    static func signIn(method: String) {
        Analytics.logEvent(AnalyticsEventLogin, parameters: ["method": method])
    }
    static func signUp(method: String) {
        Analytics.logEvent(AnalyticsEventSignUp, parameters: ["method": method])
    }

    // MARK: - Onboarding
    static func onboardingStepCompleted(step: String) {
        Analytics.logEvent("onboarding_step", parameters: ["step": step])
    }
    static func onboardingCompleted() {
        Analytics.logEvent("onboarding_completed", parameters: nil)
    }

    // MARK: - Learning
    static func lessonStarted(worldID: String, lessonID: String) {
        Analytics.logEvent("lesson_started", parameters: [
            "world_id": worldID,
            "lesson_id": lessonID
        ])
    }
    static func lessonCompleted(worldID: String, lessonID: String, xp: Int, accuracy: Int) {
        Analytics.logEvent("lesson_completed", parameters: [
            "world_id": worldID,
            "lesson_id": lessonID,
            "xp_earned": xp,
            "quiz_accuracy": accuracy
        ])
    }
    static func simulatorOpened(type: String, worldID: String) {
        Analytics.logEvent("simulator_opened", parameters: [
            "simulator_type": type,
            "world_id": worldID
        ])
    }

    // MARK: - Trading
    static func tradePlaced(symbol: String, action: String, shares: Double) {
        Analytics.logEvent("trade_placed", parameters: [
            "symbol": symbol,
            "action": action,
            "shares": shares
        ])
    }

    // MARK: - AI Coach
    static func coachMessageSent() {
        Analytics.logEvent("coach_message_sent", parameters: nil)
    }

    // MARK: - News
    static func newsArticleTapped(publisher: String) {
        Analytics.logEvent("news_article_tapped", parameters: ["publisher": publisher])
    }

    // MARK: - Engagement
    static func streakExtended(days: Int) {
        Analytics.logEvent("streak_extended", parameters: ["streak_days": days])
    }
    static func xpMilestone(totalXP: Int) {
        Analytics.logEvent("xp_milestone", parameters: ["total_xp": totalXP])
    }
}
