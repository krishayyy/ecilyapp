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
        // Deterministic rotation seed: changes as the journal grows, but is stable
        // for a given session so Cily doesn't flicker between lines on one open.
        let seed = memory.moments.count

        // 1) The absence line — the most human thing Cily can notice.
        if let gap = memory.daysSinceLastActivity(now: now), gap >= 3 {
            let when = gap >= 14 ? "a couple weeks"
                     : gap >= 7  ? "over a week"
                                 : "since \(weekdayName(of: memory.lastMoment?.date ?? now))"
            let pool = [
                "It's been \(when). I didn't move your money — just kept the seat warm. We good?",
                "\(when.prefix(1).uppercased() + when.dropFirst()) of radio silence. Markets kept going. So did I. Welcome back.",
                "Look who resurfaced after \(when). No lecture — let's just pick it back up."
            ]
            return CilyEcho(
                line: pick(pool, seed),
                tone: .neutral,
                expression: .worried,
                chip: "\(gap) days away"
            )
        }

        // 2) Riding a streak — celebrate the cadence, lightly.
        if let s = memory.moment(tag: .streakHit) {
            let pool = [
                "\(s.headline). This is the boring part that quietly makes people rich. Don't blink.",
                "\(s.headline) and still going. Consistency is so unsexy and it works every time.",
                "\(s.headline). Most people quit by now — you're not most people, apparently."
            ]
            return CilyEcho(
                line: pick(pool, seed),
                tone: .good,
                expression: .happy,
                chip: s.headline
            )
        }

        // 3) Just broke a streak — no guilt trip, just a hand back up.
        if memory.moment(tag: .streakBroken) != nil {
            let pool = [
                "Streak's gone. It's not a tattoo — one lesson today and it starts over clean.",
                "So the streak died. Happens to literally everyone. Come restart it with me.",
                "Lost the streak — no big speech. Just hop back in and it's like it never left."
            ]
            return CilyEcho(
                line: pick(pool, seed),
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
        let seed = pickIndex(for: m.id)
        if m.tag == .lessonAced {
            // If they're stacking clean runs — name the streak of competence.
            let acedCount = memory.count(tag: .lessonAced)
            if acedCount >= 3 {
                let pool = [
                    "\(m.headline). That's \(acedCount) clean now — you're not guessing anymore, you actually get this.",
                    "\(m.headline). \(acedCount) in a row without flinching. This stopped being luck a while ago.",
                    "\(m.headline) — \(acedCount) deep and still sharp. Genuinely, I'm a little impressed."
                ]
                return CilyEcho(
                    line: pick(pool, seed),
                    tone: .good, expression: .celebrating, chip: m.detail.isEmpty ? nil : m.detail)
            }
            let pool = [
                "\(m.headline) — nailed it. Most grown adults can't do that, no joke.",
                "\(m.headline). Clean run. You made that look way easier than it is.",
                "\(m.headline) — done and dusted. Okay, show-off, what's next?"
            ]
            return CilyEcho(
                line: pick(pool, seed),
                tone: .good, expression: .happy, chip: m.detail.isEmpty ? nil : m.detail)
        } else {
            let pool = [
                "That one fought back. Good — the stuff that's hard now is exactly the stuff worth knowing.",
                "Yeah, that lesson had teeth. Don't sweat it. Hard now means easy money later.",
                "That one got the better of you. It's fine — nobody one-shots the tricky stuff."
            ]
            return CilyEcho(
                line: pick(pool, seed),
                tone: .neutral, expression: .thinking, chip: nil)
        }
    }

    // MARK: Post-trade

    private static func postTrade(memory: EcilyMemory) -> CilyEcho? {
        guard let m = memory.moment(anyOf: [.tradeWin, .tradeLoss]) else { return nil }
        let amount = m.dollars.map { EcilyFormat.currency($0) }
        let seed = pickIndex(for: m.id)
        if m.tag == .tradeWin {
            let wins = memory.count(tag: .tradeWin)
            let losses = memory.count(tag: .tradeLoss)
            if wins + losses >= 4 && wins > losses {
                let pool = [
                    "Another green close. You're \(wins)–\(losses) — but don't get cocky, the market loves humbling people.",
                    "Green again. \(wins)–\(losses) on the board. Stay sharp; this is exactly when people get sloppy.",
                    "That's \(wins)–\(losses) now. You've got a read on this — just don't start thinking you can't lose."
                ]
                return CilyEcho(
                    line: pick(pool, seed),
                    tone: .good, expression: .happy, chip: amount.map { "+\($0)" })
            }
            let pool = [
                "Closed in the green. Feels good — just remember one win isn't a strategy yet.",
                "Green close. Nice. Now do it again when it's boring, not just when it's lucky.",
                "You took profit. Respect — knowing when to close is half the whole game."
            ]
            return CilyEcho(
                line: pick(pool, seed),
                tone: .good, expression: .happy, chip: amount.map { "+\($0)" })
        } else {
            let pool = [
                "Took a hit on that one. It's practice money — losing here is how you stop losing the real stuff later.",
                "That trade bit you. Cheap lesson, though — way better to learn it on fake cash.",
                "Red close. It happens to literally everyone who's any good. Shake it off, read the next one."
            ]
            return CilyEcho(
                line: pick(pool, seed),
                tone: .neutral, expression: .thinking, chip: amount.map { "−\($0)" })
        }
    }

    // MARK: Milestone

    private static func milestone(memory: EcilyMemory) -> CilyEcho? {
        guard let m = memory.moment(tag: .firstTimeMilestone) else { return nil }
        let pool = [
            "\(m.headline). I was here for it — that's one you'll actually look back on.",
            "\(m.headline). First-time stuff hits different. Logging this one in the memory bank.",
            "\(m.headline). Remember this feeling — it's the receipt for showing up."
        ]
        return CilyEcho(
            line: pick(pool, pickIndex(for: m.id)),
            tone: .good, expression: .celebrating,
            chip: m.detail.isEmpty ? nil : m.detail)
    }

    // MARK: Generic reaction to any moment (fallback)

    private static func reaction(to moment: EcilyMoment?) -> CilyEcho? {
        guard let m = moment else { return nil }
        let chip = m.detail.isEmpty ? nil : m.detail
        let seed = pickIndex(for: m.id)
        switch m.tag {
        case .lessonAced:
            let pool = [
                "Caught you acing your last one — push the streak before it gets cold?",
                "You aced the last one, by the way. Strike while you're still hot?",
                "Last lesson? Flawless. One more before you lose the momentum?"
            ]
            return CilyEcho(line: pick(pool, seed), tone: .good, expression: .happy, chip: chip)
        case .worldCompleted:
            // headline is its own sentence — composes safely for any text.
            let pool = [
                "\(m.headline). Whole world cleared. Pick your next one whenever.",
                "\(m.headline). That's a full world in the bag. What's the next map?",
                "\(m.headline) — done. New world's sitting right there when you are."
            ]
            return CilyEcho(line: pick(pool, seed), tone: .good, expression: .celebrating, chip: chip)
        case .savedInShop:
            let pool = [
                "You walked away from that buy. Quietly one of the strongest money moves there is.",
                "Didn't buy it last time. Boring? Yes. Rich-people behavior? Also yes.",
                "You said no to that purchase. Future-you is gonna be weirdly grateful."
            ]
            return CilyEcho(line: pick(pool, seed), tone: .good, expression: .happy, chip: chip)
        case .splurgedInShop:
            let pool = [
                "Treated yourself last time — no shame. Just keep an eye on how often.",
                "You splurged a little. Totally fine. Just don't make it a hobby, yeah?",
                "Money went out the door last time. Allowed. Just clock how often it happens."
            ]
            return CilyEcho(line: pick(pool, seed), tone: .neutral, expression: .thinking, chip: chip)
        case .budgetKept:
            let pool = [
                "You stayed under last time. That's the whole game, honestly.",
                "Came in under budget. Unsexy, ridiculously effective. Keep going.",
                "Budget held last round. That's the boring magic right there."
            ]
            return CilyEcho(line: pick(pool, seed), tone: .good, expression: .happy, chip: chip)
        case .budgetBlown:
            let pool = [
                "Budget got away from you last round. Let's reset and go lighter.",
                "Last budget? It lost. Happens. Fresh start, smaller bites this time.",
                "We blew past the number last time. No drama — just dial it back and retry."
            ]
            return CilyEcho(line: pick(pool, seed), tone: .neutral, expression: .thinking, chip: chip)
        case .tradeWin:
            let pool = [
                "Last trade closed green. Ready to read the next setup?",
                "You banked a green one last time. What's the next move look like?",
                "Last close was a winner. Let's not get cute — but let's go again."
            ]
            return CilyEcho(line: pick(pool, seed), tone: .good, expression: .happy, chip: chip)
        case .tradeLoss:
            let pool = [
                "Last one stung — let's go in clearer this time.",
                "Took a loss last trade. Fake cash, real lesson. Reset and read it better.",
                "Last close was red. Shake it off — the next setup doesn't care."
            ]
            return CilyEcho(line: pick(pool, seed), tone: .neutral, expression: .thinking, chip: chip)
        case .lessonStruggled:
            let pool = [
                "That last lesson was a grind. Wanna take another swing at it?",
                "Last one had teeth, huh? Round two whenever you're ready.",
                "That lesson fought back last time. Let's go settle the score."
            ]
            return CilyEcho(line: pick(pool, seed), tone: .neutral, expression: .thinking, chip: chip)
        case .streakHit:
            let pool = [
                "\(m.headline). Don't break the chain on my watch.",
                "\(m.headline). The streak's alive — let's keep it that way.",
                "\(m.headline). Still rolling. Don't be the one who drops it now."
            ]
            return CilyEcho(line: pick(pool, seed), tone: .good, expression: .happy, chip: chip)
        case .streakBroken:
            let pool = [
                "Streak reset, no biggie. One lesson and it's alive again.",
                "So the streak's gone. It's not a tattoo — start a new one today.",
                "Lost the streak. Whatever, they're free. Let's spin up a fresh one."
            ]
            return CilyEcho(line: pick(pool, seed), tone: .neutral, expression: .thinking, chip: nil)
        case .returnedAfterGap:
            let pool = [
                "Look who's back. Let's pick up right where you left off.",
                "Oh, you're alive. Good. Right back into it, then.",
                "Welcome back, stranger. The seat's exactly how you left it."
            ]
            return CilyEcho(line: pick(pool, seed), tone: .good, expression: .happy, chip: nil)
        case .firstTimeMilestone:
            let pool = [
                "\(m.headline). That was a real first. Onward.",
                "\(m.headline). First time's the one you remember. Logged it.",
                "\(m.headline) — a genuine first. Don't let it be the last."
            ]
            return CilyEcho(line: pick(pool, seed), tone: .good, expression: .celebrating, chip: chip)
        }
    }

    // MARK: Helpers

    /// Deterministic pool picker keyed off the journal size (or any caller-supplied
    /// seed). Pure: same seed + same pool always yields the same line, so Cily never
    /// flickers between variants on a single open, but rotates as the journal grows.
    private static func pick(_ pool: [String], _ seed: Int) -> String {
        guard !pool.isEmpty else { return "" }
        let i = ((seed % pool.count) + pool.count) % pool.count
        return pool[i]
    }

    /// Stable index derived from a moment's id, so a given moment always gets the
    /// same variant — no Date()/random, fully deterministic and testable.
    private static func pickIndex(for id: String) -> Int {
        // Sum the unicode scalars for a tiny, stable, non-negative hash. Stable
        // across launches (unlike Hashable's randomized hashValue).
        var sum = 0
        for scalar in id.unicodeScalars { sum = sum &+ Int(scalar.value) }
        return abs(sum)
    }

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
