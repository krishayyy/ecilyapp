//
//  MilestoneEngine.swift
//  ecily
//
//  One source of truth for "what's next" and "what's earned":
//   - Milestone: the single next target shown on Home (never a wall)
//   - Trophy: the itemized achievement shelf shown on Profile
//
//  Everything derives from existing EcilyUser fields — streak/bestStreak,
//  completedLessons, worldProgress, reviewState, portfolio.snapshots.

import SwiftUI

// MARK: - Models

struct Milestone: Equatable {
    let id: String
    let icon: String        // SF Symbol
    let title: String
    let detail: String
    let progress: Double    // 0...1
    let tint: Color
}

struct Trophy: Identifiable {
    let id: String
    let icon: String        // SF Symbol
    let title: String
    let detail: String      // requirement, or progress toward it when locked
    let progress: Double    // 0...1
    let isUnlocked: Bool
    let tint: Color
}

// MARK: - Engine

enum MilestoneEngine {

    static let lessonTiers = [1, 5, 10, 25, 50, 100]

    // MARK: Derived counts (cheap, from existing fields)

    /// Best streak ever — falls back to current streak for pre-field docs.
    static func bestStreak(for user: EcilyUser) -> Int {
        max(user.streak, user.bestStreak ?? 0)
    }

    static func worldsCompleted(for user: EcilyUser) -> Int {
        Curriculum.worlds.filter { w in
            guard !w.lessons.isEmpty else { return false }
            let done = Set(user.worldProgress[w.id]?.completedLessons ?? [])
            return w.lessons.allSatisfy { done.contains($0.id) }
        }.count
    }

    /// Spaced-review questions the user has actually answered at least once.
    static func reviewsAnswered(for user: EcilyUser) -> Int {
        user.reviewState.values.filter { $0.lastSeen != nil }.count
    }

    /// Trades made — every buy/sell records a portfolio snapshot.
    static func tradesMade(for user: EcilyUser) -> Int {
        user.portfolio.snapshots.count
    }

    // MARK: - Next milestone (Home strip)

    /// Exactly one next target — the candidate closest to completion wins,
    /// so the strip always feels within reach. Nil only when everything
    /// trackable is exhausted (hide gracefully).
    static func next(for user: EcilyUser) -> Milestone? {
        var candidates: [Milestone] = []

        // Streak milestone
        if let target = NotificationPlanner.nextStreakMilestone(after: user.streak) {
            candidates.append(Milestone(
                id: "streak-\(target)",
                icon: "flame.fill",
                title: "\(target)-day streak",
                detail: "\(user.streak) of \(target) days",
                progress: Double(user.streak) / Double(target),
                tint: EcilyDesign.Colors.streakFire
            ))
        }

        // Lessons-completed tier
        let lessons = user.completedLessons.count
        if let tier = lessonTiers.first(where: { $0 > lessons }) {
            candidates.append(Milestone(
                id: "lessons-\(tier)",
                icon: "checkmark.seal.fill",
                title: tier == 1 ? "First lesson" : "\(tier) lessons done",
                detail: "\(lessons) of \(tier) complete",
                progress: Double(lessons) / Double(tier),
                tint: EcilyDesign.Colors.wallStreetGreen
            ))
        }

        // World completion — the started world closest to done
        let inProgress: [(World, Int)] = Curriculum.worlds.compactMap { w in
            guard !w.lessons.isEmpty else { return nil }
            let done = user.worldProgress[w.id]?.completedLessons.count ?? 0
            guard done > 0, done < w.lessons.count else { return nil }
            return (w, done)
        }
        if let (world, done) = inProgress.max(by: {
            Double($0.1) / Double($0.0.lessons.count) < Double($1.1) / Double($1.0.lessons.count)
        }) {
            candidates.append(Milestone(
                id: "world-\(world.id)",
                icon: world.icon,
                title: "Finish \(world.name)",
                detail: "\(done) of \(world.lessons.count) lessons",
                progress: Double(done) / Double(world.lessons.count),
                tint: world.accentColor
            ))
        }

        // The closest-to-done target is the most propulsive one to show.
        return candidates.max { $0.progress < $1.progress }
    }

    // MARK: - Trophy shelf (Profile)

    static func trophies(for user: EcilyUser) -> [Trophy] {
        let best = bestStreak(for: user)
        let lessons = user.completedLessons.count
        let worlds = worldsCompleted(for: user)
        let totalWorlds = max(Curriculum.worlds.count, 1)
        let reviews = reviewsAnswered(for: user)
        let trades = tradesMade(for: user)

        func trophy(
            id: String, icon: String, title: String,
            value: Int, target: Int, unit: String, tint: Color
        ) -> Trophy {
            let unlocked = value >= target
            return Trophy(
                id: id,
                icon: icon,
                title: title,
                detail: unlocked ? "Earned" : "\(min(value, target))/\(target) \(unit)",
                progress: min(Double(value) / Double(target), 1.0),
                isUnlocked: unlocked,
                tint: tint
            )
        }

        return [
            // Streak ladder — 7 / 30 / 100
            trophy(id: "streak-7",   icon: "flame.fill", title: "Week of Fire",
                   value: best, target: 7,   unit: "days", tint: EcilyDesign.Colors.streakFire),
            trophy(id: "streak-30",  icon: "flame.fill", title: "Monthly Burn",
                   value: best, target: 30,  unit: "days", tint: EcilyDesign.Colors.streakFire),
            trophy(id: "streak-100", icon: "flame.fill", title: "Hundred Club",
                   value: best, target: 100, unit: "days", tint: EcilyDesign.Colors.streakFire),

            // Lessons ladder — 10 / 25 / 50
            trophy(id: "lessons-10", icon: "checkmark.seal.fill", title: "Ten Deep",
                   value: lessons, target: 10, unit: "lessons", tint: EcilyDesign.Colors.wallStreetGreen),
            trophy(id: "lessons-25", icon: "checkmark.seal.fill", title: "Quarter Stack",
                   value: lessons, target: 25, unit: "lessons", tint: EcilyDesign.Colors.wallStreetGreen),
            trophy(id: "lessons-50", icon: "checkmark.seal.fill", title: "Fifty Strong",
                   value: lessons, target: 50, unit: "lessons", tint: EcilyDesign.Colors.wallStreetGreen),

            // Worlds — first and full tour
            trophy(id: "world-1",   icon: "globe.americas.fill", title: "World Down",
                   value: worlds, target: 1, unit: "worlds", tint: EcilyDesign.Colors.xpBlue),
            trophy(id: "world-all", icon: "globe.americas.fill", title: "World Tour",
                   value: worlds, target: totalWorlds, unit: "worlds", tint: EcilyDesign.Colors.xpBlue),

            // Spaced review — 25 / 100 questions answered
            trophy(id: "review-25",  icon: "arrow.triangle.2.circlepath", title: "Sharp Memory",
                   value: reviews, target: 25,  unit: "reviews", tint: EcilyDesign.Colors.periwinkle),
            trophy(id: "review-100", icon: "arrow.triangle.2.circlepath", title: "Steel Trap",
                   value: reviews, target: 100, unit: "reviews", tint: EcilyDesign.Colors.periwinkle),

            // Trading — 1 / 25 trades
            trophy(id: "trade-1",  icon: "chart.line.uptrend.xyaxis", title: "First Trade",
                   value: trades, target: 1,  unit: "trades", tint: EcilyDesign.Colors.gold),
            trophy(id: "trade-25", icon: "chart.line.uptrend.xyaxis", title: "Floor Trader",
                   value: trades, target: 25, unit: "trades", tint: EcilyDesign.Colors.gold)
        ]
    }
}
