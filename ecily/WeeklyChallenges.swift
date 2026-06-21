//
//  WeeklyChallenges.swift
//  ecily
//
//  Fresh-every-Monday challenges. Deterministic per ISO week so every user
//  on the same week sees the same 3 challenges. Progress + claim state
//  persist in UserDefaults and auto-roll on a new week.
//

import Foundation
import SwiftUI
import Combine

// MARK: - Model

enum WeeklyChallengeKind: String, Codable, CaseIterable {
    case completeLessons      // Finish N lessons this week
    case quizAccuracy         // Get N quiz answers correct
    case streakDays           // Hit a streak of N days
    case logSpending          // Log N spending entries
    case explorerVisitWorlds  // Open N different worlds
    case budgetUnderTarget    // Stay under monthly budget

    var icon: String {
        switch self {
        case .completeLessons:     return "book.closed.fill"
        case .quizAccuracy:        return "checkmark.seal.fill"
        case .streakDays:          return "flame.fill"
        case .logSpending:         return "list.bullet.rectangle.portrait.fill"
        case .explorerVisitWorlds: return "globe.americas.fill"
        case .budgetUnderTarget:   return "chart.bar.xaxis"
        }
    }

    var tint: Color {
        switch self {
        case .completeLessons:     return EcilyDesign.Colors.wallStreetGreen
        case .quizAccuracy:        return EcilyDesign.Colors.taxBlue
        case .streakDays:          return Color(hex: "#E07A5F")
        case .logSpending:         return EcilyDesign.Colors.warning
        case .explorerVisitWorlds: return EcilyDesign.Colors.periwinkle
        case .budgetUnderTarget:   return Color(hex: "#2DD49E")
        }
    }
}

struct WeeklyChallenge: Identifiable, Codable, Hashable {
    let id: String
    let kind: WeeklyChallengeKind
    let title: String
    let subtitle: String
    let target: Int
    let xpReward: Int
    let coinReward: Int
}

// MARK: - Service

@MainActor
final class WeeklyChallengesStore: ObservableObject {
    @Published private(set) var challenges: [WeeklyChallenge] = []
    @Published private(set) var progress: [String: Int] = [:]
    @Published private(set) var claimed: Set<String> = []
    @Published private(set) var weekKey: String = ""

    private let progressKey = "ecily_weekly_progress_v1"
    private let claimedKey  = "ecily_weekly_claimed_v1"
    private let weekStorageKey = "ecily_weekly_weekkey_v1"

    init() {
        refreshIfNewWeek()
        // Listen for spending logs from SpendingStore (decoupled, no direct dependency)
        NotificationCenter.default.addObserver(
            forName: .ecilySpendingLogged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.bump(.logSpending)
            }
        }
    }

    // MARK: - Week handling

    /// ISO year + week, e.g. "2026-W21". Stable Mon-Sun window.
    static func currentWeekKey(date: Date = Date()) -> String {
        var cal = Calendar(identifier: .iso8601)
        cal.firstWeekday = 2 // Monday
        let comps = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return String(format: "%04d-W%02d", comps.yearForWeekOfYear ?? 0, comps.weekOfYear ?? 0)
    }

    /// Seconds until the next Monday 00:00 local, used to render the "resets in" hint.
    static func secondsUntilNextMonday(from date: Date = Date()) -> TimeInterval {
        var cal = Calendar.current
        cal.firstWeekday = 2
        guard let next = cal.nextDate(
            after: date,
            matching: DateComponents(hour: 0, minute: 0, weekday: 2),
            matchingPolicy: .nextTimePreservingSmallerComponents
        ) else { return 0 }
        return next.timeIntervalSince(date)
    }

    func resetsInText() -> String {
        let secs = WeeklyChallengesStore.secondsUntilNextMonday()
        let days = Int(secs / 86_400)
        let hrs  = Int((secs.truncatingRemainder(dividingBy: 86_400)) / 3600)
        if days >= 1 { return "Resets in \(days)d \(hrs)h" }
        return "Resets in \(hrs)h"
    }

    func refreshIfNewWeek() {
        let key = WeeklyChallengesStore.currentWeekKey()
        let stored = UserDefaults.standard.string(forKey: weekStorageKey)
        if stored != key {
            // Roll over: regenerate challenges, wipe per-week state
            UserDefaults.standard.set(key, forKey: weekStorageKey)
            UserDefaults.standard.removeObject(forKey: progressKey)
            UserDefaults.standard.removeObject(forKey: claimedKey)
            progress = [:]
            claimed = []
        } else {
            loadProgress()
            loadClaimed()
        }
        weekKey = key
        challenges = WeeklyChallengesStore.generate(for: key)
    }

    // MARK: - Generation (deterministic per week)

    private static let pool: [(kind: WeeklyChallengeKind, title: String, subtitle: String, target: Int, xp: Int, coins: Int)] = [
        (.completeLessons, "Knowledge Sprint", "Finish 3 lessons this week", 3, 150, 50),
        (.completeLessons, "Deep Diver", "Finish 5 lessons this week", 5, 250, 100),
        (.quizAccuracy, "Quiz Sniper", "Nail 10 quiz answers", 10, 200, 75),
        (.quizAccuracy, "Perfect Aim", "Nail 20 quiz answers", 20, 350, 125),
        (.streakDays, "Habit Builder", "Hit a 3-day streak", 3, 120, 40),
        (.streakDays, "Locked In", "Hit a 7-day streak", 7, 300, 100),
        (.logSpending, "Money Mindful", "Log 5 expenses", 5, 100, 30),
        (.logSpending, "Tracker", "Log 10 expenses", 10, 200, 60)
        // .explorerVisitWorlds and .budgetUnderTarget are intentionally NOT in
        // the pool: nothing bumps their progress yet, so they would sit at 0
        // forever. Re-add once a bump path exists.
    ]

    private static func generate(for weekKey: String) -> [WeeklyChallenge] {
        // Deterministic pick: hash the week key, pick 3 distinct pool entries.
        // FNV-1a (not Swift's per-launch randomized hashValue) so the same
        // weekKey yields the same 3 challenges for everyone, every launch.
        var seed: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in weekKey.utf8 {
            seed ^= UInt64(byte)
            seed = seed &* 0x0000_0100_0000_01B3
        }
        var rng = SeededRNG(seed: seed)
        let shuffled = pool.indices.map { $0 }.shuffled(using: &rng)
        let picks = Array(shuffled.prefix(3))
        return picks.enumerated().map { idx, poolIdx in
            let p = pool[poolIdx]
            return WeeklyChallenge(
                id: "\(weekKey)-\(idx)-\(p.kind.rawValue)-\(p.target)",
                kind: p.kind, title: p.title, subtitle: p.subtitle,
                target: p.target, xpReward: p.xp, coinReward: p.coins
            )
        }
    }

    // MARK: - Progress mutations

    /// Increment progress for every active challenge of the given kind.
    func bump(_ kind: WeeklyChallengeKind, by amount: Int = 1) {
        refreshIfNewWeek()
        var changed = false
        for c in challenges where c.kind == kind {
            let cur = progress[c.id] ?? 0
            let next = min(c.target, cur + amount)
            if next != cur {
                progress[c.id] = next
                changed = true
            }
        }
        if changed { saveProgress() }
    }

    /// Snapshot-style updater for cumulative metrics (streak days, distinct worlds).
    func setExact(_ kind: WeeklyChallengeKind, value: Int) {
        refreshIfNewWeek()
        var changed = false
        for c in challenges where c.kind == kind {
            let next = min(c.target, value)
            if (progress[c.id] ?? 0) != next {
                progress[c.id] = next
                changed = true
            }
        }
        if changed { saveProgress() }
    }

    func isComplete(_ challenge: WeeklyChallenge) -> Bool {
        (progress[challenge.id] ?? 0) >= challenge.target
    }

    func isClaimed(_ challenge: WeeklyChallenge) -> Bool {
        claimed.contains(challenge.id)
    }

    /// Claim the reward. Callers handle the actual XP/coin delta on the user model.
    func claim(_ challenge: WeeklyChallenge) -> Bool {
        guard isComplete(challenge), !isClaimed(challenge) else { return false }
        claimed.insert(challenge.id)
        saveClaimed()
        return true
    }

    // MARK: - Persistence

    private func loadProgress() {
        guard let data = UserDefaults.standard.data(forKey: progressKey),
              let decoded = try? JSONDecoder().decode([String: Int].self, from: data) else { return }
        progress = decoded
    }

    private func saveProgress() {
        if let data = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(data, forKey: progressKey)
        }
    }

    private func loadClaimed() {
        guard let data = UserDefaults.standard.data(forKey: claimedKey),
              let decoded = try? JSONDecoder().decode(Set<String>.self, from: data) else { return }
        claimed = decoded
    }

    private func saveClaimed() {
        if let data = try? JSONEncoder().encode(claimed) {
            UserDefaults.standard.set(data, forKey: claimedKey)
        }
    }
}

// MARK: - Seeded RNG (deterministic per week)

private struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0xdeadbeef : seed }
    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}

// MARK: - UI Section

struct WeeklyChallengesSection: View {
    @EnvironmentObject private var store: WeeklyChallengesStore
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        VStack(spacing: 10) {
            // Section header with reset timer
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "calendar.badge.clock")
                        .font(EcilyDesign.Typography.caption(.black))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                    Text("THIS WEEK")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundStyle(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                        .tracking(2)
                }
                Spacer()
                Text(store.resetsInText())
                    .font(EcilyDesign.Fonts.display(10, weight: .semibold).monospacedDigit())
                    .foregroundStyle(textSecondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)

            VStack(spacing: 10) {
                ForEach(store.challenges) { challenge in
                    WeeklyChallengeRow(
                        challenge: challenge,
                        progress: store.progress[challenge.id] ?? 0,
                        isComplete: store.isComplete(challenge),
                        isClaimed: store.isClaimed(challenge),
                        isDark: isDark,
                        onClaim: { claim(challenge) }
                    )
                }
            }
            .padding(.horizontal, 20)
        }
        .onAppear {
            store.refreshIfNewWeek()
            guard !reduceMotion else { return }   // pulse stays at rest
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { pulse = true }
        }
    }

    private func claim(_ challenge: WeeklyChallenge) {
        guard store.claim(challenge) else { return }
        Haptics.heavy()
        Haptics.success()
        Task { await userVM.awardWeeklyReward(xp: challenge.xpReward, coins: challenge.coinReward) }
    }
}

// MARK: - Challenge Row

private struct WeeklyChallengeRow: View {
    let challenge: WeeklyChallenge
    let progress: Int
    let isComplete: Bool
    let isClaimed: Bool
    let isDark: Bool
    let onClaim: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var ready = false

    private var fraction: Double { min(1, Double(progress) / Double(max(1, challenge.target))) }
    private var tint: Color { challenge.kind.tint }

    var body: some View {
        HStack(spacing: 14) {
            // Icon tile
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(tint.opacity(isDark ? 0.18 : 0.12))
                    .frame(width: 46, height: 46)
                Image(systemName: challenge.kind.icon)
                    .font(EcilyDesign.Fonts.display(18, weight: .semibold))
                    .foregroundStyle(tint)
                    .symbolRenderingMode(.hierarchical)
                if isComplete && !isClaimed {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(tint.opacity(ready ? 0.9 : 0.3), lineWidth: 1.5)
                        .frame(width: 46, height: 46)
                        .animation(
                            reduceMotion ? nil : .easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                            value: ready
                        )
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(challenge.title)
                        .font(EcilyDesign.Fonts.display(14, weight: .bold))
                        .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                    if isClaimed {
                        Image(systemName: "checkmark.seal.fill")
                            .font(EcilyDesign.Typography.caption(.regular))
                            .foregroundStyle(tint)
                    }
                }
                Text(challenge.subtitle)
                    .font(EcilyDesign.Typography.caption(.regular))
                    .foregroundStyle(isDark ? Color.white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50))
                    .lineLimit(1)

                // Progress
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(tint.opacity(0.14)).frame(height: 4)
                        Capsule()
                            .fill(LinearGradient(colors: [tint, tint.opacity(0.7)], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * fraction, height: 4)
                    }
                }
                .frame(height: 4)
                .padding(.top, 2)

                HStack(spacing: 10) {
                    Text("\(progress)/\(challenge.target)")
                        .font(EcilyDesign.Fonts.display(10, weight: .bold).monospacedDigit())
                        .foregroundStyle(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                    HStack(spacing: 3) {
                        Image(systemName: "bolt.fill")
                            .font(EcilyDesign.Fonts.display(9, weight: .bold))
                            .foregroundStyle(EcilyDesign.Colors.xpBlue)
                        Text("+\(challenge.xpReward)")
                            .font(EcilyDesign.Fonts.display(10, weight: .bold))
                            .foregroundStyle(EcilyDesign.Colors.xpBlue)
                    }
                    HStack(spacing: 3) {
                        Image(systemName: "circle.fill")
                            .font(EcilyDesign.Fonts.display(8, weight: .bold))
                            .foregroundStyle(EcilyDesign.Colors.gold)
                        Text("+\(challenge.coinReward)")
                            .font(EcilyDesign.Fonts.display(10, weight: .bold))
                            .foregroundStyle(EcilyDesign.Colors.gold)
                    }
                }
                .padding(.top, 2)
            }

            Spacer(minLength: 8)

            // Claim button, only shown when complete + unclaimed
            if isComplete && !isClaimed {
                Button(action: onClaim) {
                    Text("CLAIM")
                        .font(EcilyDesign.Typography.caption(.black))
                        .foregroundStyle(.white)
                        .tracking(1)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(tint))
                        .shadow(color: tint.opacity(0.4), radius: 8, y: 3)
                }
                .buttonStyle(PressableButtonStyle())
            } else if isClaimed {
                Text("CLAIMED")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .foregroundStyle(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                    .tracking(1)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isDark ? Color.white.opacity(0.04) : Color.white.opacity(0.95))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(
                            isClaimed
                                ? tint.opacity(0.30)
                                : (isDark ? Color.white.opacity(0.06) : EcilyDesign.Colors.lightBorder),
                            lineWidth: 1
                        )
                )
                .shadow(color: isDark ? .clear : Color.black.opacity(0.04), radius: 8, y: 2)
        )
        .opacity(isClaimed ? 0.78 : 1.0)
        .onAppear { ready = true }
    }
}
