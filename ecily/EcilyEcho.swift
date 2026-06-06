// EcilyEcho.swift
// ecily — Cily's voice, app-wide. The generalized Echo engine.
//
// Budget City's EchoEngine narrated one season's choices. This generalizes it:
// given EcilyMemory (the whole journal), it produces the single most emotionally
// relevant line for any context — a friend who remembers, not a curriculum.
//
// VOICE: a smart, slightly funny older friend. Never preachy. Never "curriculum
// voice". Short, specific, warm. References the user's actual past by name.
//
// Shared types EcilyMomentTag / EcilyMoment live in EcilyMemory.swift. CilyEcho
// (the rendered line) lives HERE because the store's `polarity` returns it.
// This file does NOT import or modify BudgetCityMemory — it reuses its visual
// language standalone.

import SwiftUI

// MARK: - CilyEcho — one rendered line of Cily's reaction

struct CilyEcho {
    enum Tone { case good, bad, neutral }

    let line: String
    let tone: Tone
    let expression: CilyExpression
    let chip: String?

    init(line: String, tone: Tone, expression: CilyExpression, chip: String? = nil) {
        self.line = line
        self.tone = tone
        self.expression = expression
        self.chip = chip
    }

    var color: Color {
        switch tone {
        case .good:    return EcilyDesign.Colors.wallStreetGreen
        case .bad:     return EcilyDesign.Colors.error
        case .neutral: return EcilyDesign.Colors.xpBlue
        }
    }
}

// MARK: - Echo Context — where Cily is speaking from

enum CilyEchoContext {
    case homeReturn          // home screen, reacting to recent behavior / absence
    case postLesson          // right after a lesson
    case postTrade           // right after closing a trade
    case milestone           // a first-time / level-up moment
}

// MARK: - Echo Engine — picks the most emotionally relevant line for a context

@MainActor
enum CilyEchoEngine {

    /// The single best line for a context, or nil if Cily has nothing earned to say.
    /// `now` is injected so the logic stays deterministic and testable.
    static func echo(for context: CilyEchoContext, memory: EcilyMemory, now: Date = Date()) -> CilyEcho? {
        switch context {
        case .homeReturn: return homeReturn(memory: memory, now: now)
        case .postLesson: return postLesson(memory: memory)
        case .postTrade:  return postTrade(memory: memory)
        case .milestone:  return milestone(memory: memory)
        }
    }

    // MARK: Home return

    private static func homeReturn(memory: EcilyMemory, now: Date) -> CilyEcho? {
        // 1) The absence line — the most human thing Cily can notice.
        if let gap = memory.daysSinceLastActivity(now: now), gap >= 3 {
            let when = gap >= 14 ? "in a couple weeks"
                     : gap >= 7  ? "in over a week"
                                 : "since \(weekdayName(of: memory.lastMoment?.date ?? now))"
            return CilyEcho(
                line: "Haven't seen you \(when) — everything good? Money doesn't wait around, but I do.",
                tone: .neutral,
                expression: .worried,
                chip: "\(gap) days away"
            )
        }

        // 2) Riding a streak — celebrate the cadence, lightly.
        if let s = memory.moment(tag: .streakHit) {
            return CilyEcho(
                line: "\(s.headline) and counting. This is the boring part that actually works — keep it up.",
                tone: .good,
                expression: .happy,
                chip: s.headline
            )
        }

        // 3) Just broke a streak — no guilt trip, just a hand back up.
        if memory.moment(tag: .streakBroken) != nil {
            return CilyEcho(
                line: "Streak slipped — happens to everyone. One lesson today and you're rolling again.",
                tone: .neutral,
                expression: .thinking,
                chip: nil
            )
        }

        // 4) Otherwise, react to whatever they did last.
        return reaction(to: memory.lastMoment)
    }

    // MARK: Post-lesson

    private static func postLesson(memory: EcilyMemory) -> CilyEcho? {
        guard let m = memory.moment(anyOf: [.lessonAced, .lessonStruggled]) else { return nil }
        if m.tag == .lessonAced {
            // If they struggled before and now aced — name the turnaround.
            let acedCount = memory.count(tag: .lessonAced)
            if acedCount >= 3 {
                return CilyEcho(
                    line: "\(m.headline). That's \(acedCount) clean ones — you're not guessing anymore, you actually get this.",
                    tone: .good, expression: .celebrating, chip: m.detail.isEmpty ? nil : m.detail)
            }
            return CilyEcho(
                line: "\(m.headline) — nailed it. Most adults can't do that, no joke.",
                tone: .good, expression: .happy, chip: m.detail.isEmpty ? nil : m.detail)
        } else {
            return CilyEcho(
                line: "That one fought back. No stress — the stuff that's hard now is exactly the stuff worth knowing.",
                tone: .neutral, expression: .thinking, chip: nil)
        }
    }

    // MARK: Post-trade

    private static func postTrade(memory: EcilyMemory) -> CilyEcho? {
        guard let m = memory.moment(anyOf: [.tradeWin, .tradeLoss]) else { return nil }
        let amount = m.dollars.map { EcilyFormat.currency($0) }
        if m.tag == .tradeWin {
            let wins = memory.count(tag: .tradeWin)
            let losses = memory.count(tag: .tradeLoss)
            if wins + losses >= 4 && wins > losses {
                return CilyEcho(
                    line: "Another green close. You're \(wins)–\(losses) now — but don't get cocky, the market loves humbling people.",
                    tone: .good, expression: .happy, chip: amount.map { "+\($0)" })
            }
            return CilyEcho(
                line: "Closed in the green. Feels good — just remember one win isn't a strategy.",
                tone: .good, expression: .happy, chip: amount.map { "+\($0)" })
        } else {
            return CilyEcho(
                line: "Took a hit on that one. It's practice money — losing here is how you stop losing the real stuff later.",
                tone: .neutral, expression: .thinking, chip: amount.map { "−\($0)" })
        }
    }

    // MARK: Milestone

    private static func milestone(memory: EcilyMemory) -> CilyEcho? {
        guard let m = memory.moment(tag: .firstTimeMilestone) else { return nil }
        return CilyEcho(
            line: "\(m.headline). I was here for it — that's one you'll look back on.",
            tone: .good, expression: .celebrating,
            chip: m.detail.isEmpty ? nil : m.detail)
    }

    // MARK: Generic reaction to any moment (fallback)

    private static func reaction(to moment: EcilyMoment?) -> CilyEcho? {
        guard let m = moment else { return nil }
        let chip = m.detail.isEmpty ? nil : m.detail
        switch m.tag {
        case .lessonAced:
            return CilyEcho(line: "Caught you acing your last one — push the streak before it dies on you?", tone: .good, expression: .happy, chip: chip)
        case .worldCompleted:
            return CilyEcho(line: "\(m.headline) — whole world cleared. Pick your next one whenever.", tone: .good, expression: .celebrating, chip: chip)
        case .savedInShop:
            return CilyEcho(line: "You walked away from that buy. Quietly one of the most powerful money moves there is.", tone: .good, expression: .happy, chip: chip)
        case .splurgedInShop:
            return CilyEcho(line: "Treated yourself last time — no shame. Just keep an eye on how often.", tone: .neutral, expression: .thinking, chip: chip)
        case .budgetKept:
            return CilyEcho(line: "You stayed under last time. That's the whole game, honestly.", tone: .good, expression: .happy, chip: chip)
        case .budgetBlown:
            return CilyEcho(line: "Budget got away from you last round. Let's reset and try lighter.", tone: .neutral, expression: .thinking, chip: chip)
        case .tradeWin:
            return CilyEcho(line: "Last trade closed green. Ready to read the next setup?", tone: .good, expression: .happy, chip: chip)
        case .tradeLoss:
            return CilyEcho(line: "Last one stung — let's go in clearer this time.", tone: .neutral, expression: .thinking, chip: chip)
        case .lessonStruggled:
            return CilyEcho(line: "That last lesson was a grind. Wanna take another swing at it?", tone: .neutral, expression: .thinking, chip: chip)
        case .streakHit:
            return CilyEcho(line: "\(m.headline). Don't break the chain on my watch.", tone: .good, expression: .happy, chip: chip)
        case .streakBroken:
            return CilyEcho(line: "Streak reset, no biggie. One lesson and it's alive again.", tone: .neutral, expression: .thinking, chip: nil)
        case .returnedAfterGap:
            return CilyEcho(line: "Look who's back. Let's pick up right where you left off.", tone: .good, expression: .happy, chip: nil)
        case .firstTimeMilestone:
            return CilyEcho(line: "\(m.headline) — that was a real first. Onward.", tone: .good, expression: .celebrating, chip: chip)
        }
    }

    // MARK: Helpers

    private static func weekdayName(of date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "EEEE"
        return f.string(from: date)
    }
}

// MARK: - CilyEchoBanner — reusable SwiftUI view
// Mascot + line + optional chip. Styled with EcilyDesign tokens, adaptive
// light/dark, respects accessibilityReduceMotion. Reuses Budget City's EchoCard
// visual language standalone.

struct CilyEchoBanner: View {
    let echo: CilyEcho
    var eyebrow: String = "CILY REMEMBERS"

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            CilyMascotView(size: 38, expression: echo.expression)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 9, weight: .black))
                    Text(eyebrow)
                        .font(.system(size: 9, weight: .black, design: .rounded))
                        .tracking(1.8)
                }
                .foregroundStyle(echo.color.opacity(0.80))

                Text(echo.line)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(2)

                if let chip = echo.chip {
                    Text(chip)
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .foregroundStyle(echo.color)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(
                            Capsule().fill(echo.color.opacity(isDark ? 0.14 : 0.09))
                                .overlay(Capsule().stroke(echo.color.opacity(0.30), lineWidth: 1))
                        )
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                .fill(isDark ? EcilyDesign.Colors.darkCard : EcilyDesign.Colors.lightSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                        .stroke(echo.color.opacity(0.35), lineWidth: 1)
                )
                .shadow(color: echo.color.opacity(isDark ? 0.18 : 0.10), radius: 18, y: 6)
        )
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared || reduceMotion ? 0 : 10)
        .onAppear {
            if reduceMotion {
                appeared = true
            } else {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.82).delay(0.1)) {
                    appeared = true
                }
            }
        }
    }
}
