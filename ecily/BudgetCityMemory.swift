// BudgetCityMemory.swift
// ecily — The thing that turns Budget City from a mini-game sequence into a story.
// Every choice leaves a mark. Later chapters remember it, by name, and confront you with it.
// This is the "Previously, on your money…" layer — the soul of the season.

import SwiftUI
import Combine

// MARK: - Moment Tag

enum MomentTag: String, Codable {
    case needsSorted        // ch1 — wants vs needs
    case savedRate          // ch2 — pay yourself first
    case frugal             // ch3 — stretched the grocery budget
    case overspent          // ch3 — blew it
    case paycheckSeen       // ch4 — gross vs net
    case subscriptionKept   // ch5 — kept the drain on
    case subscriptionCut    // ch5 — killed the drain
    case splurge            // ch6 — bought the thing
    case walkedAway         // ch6 — walked away
    case emergency          // ch7 — the ER
}

// MARK: - Budget Moment (persisted)

struct BudgetMoment: Codable, Identifiable {
    var id: String { episodeID }
    let episodeID: String
    let chapter: Int
    let tag: MomentTag
    let correct: Bool
    let quality: Double
    let headline: String         // "kept 6 subscriptions"
    let detail: String           // "Gym Membership" / "Air Jordan 1s"
    let dollarsMonthly: Double    // recurring $ created (kept) or freed (cut)
    let dollarsOnce: Double       // one-time $ spent or saved
}

// MARK: - Draft emitted by the richer games

struct BudgetMomentDraft {
    var tag: MomentTag
    var headline: String
    var detail: String = ""
    var dollarsMonthly: Double = 0
    var dollarsOnce: Double = 0
}

// MARK: - Memory Store

@MainActor
final class BudgetCityMemory: ObservableObject {

    @Published private(set) var moments: [BudgetMoment] = []

    private let key = "ecily_bc_moments_v1"

    init() { load() }

    func record(_ draft: BudgetMomentDraft, episode: BudgetEpisode, correct: Bool, quality: Double) {
        let moment = BudgetMoment(
            episodeID: episode.id,
            chapter: episode.chapter,
            tag: draft.tag,
            correct: correct,
            quality: max(0, min(1, quality)),
            headline: draft.headline,
            detail: draft.detail,
            dollarsMonthly: draft.dollarsMonthly,
            dollarsOnce: draft.dollarsOnce
        )
        moments.removeAll { $0.episodeID == moment.episodeID }
        moments.append(moment)
        moments.sort { $0.chapter < $1.chapter }
        save()
    }

    func moment(for episodeID: String) -> BudgetMoment? {
        moments.first { $0.episodeID == episodeID }
    }

    func moment(tag: MomentTag) -> BudgetMoment? {
        moments.first { $0.tag == tag }
    }

    func reset() {
        moments = []
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(moments) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([BudgetMoment].self, from: data) else { return }
        moments = decoded
    }
}

// MARK: - Echo (a narrative callback)

struct Echo {
    enum Tone { case good, bad, neutral }
    let line: String
    let chip: String?
    let tone: Tone
    let expression: CilyExpression

    var color: Color {
        switch tone {
        case .good:    return EcilyDesign.Colors.wallStreetGreen
        case .bad:     return EcilyDesign.Colors.error
        case .neutral: return EcilyDesign.Colors.xpBlue
        }
    }
}

// MARK: - Echo Engine — picks the most emotionally relevant past choice

@MainActor
enum EchoEngine {

    /// Shown in the briefing, before the game. A "previously…" callback.
    static func briefingEcho(for episode: BudgetEpisode, memory: BudgetCityMemory, savings: Double) -> Echo? {
        switch episode.id {

        case "bc_bank": // ch2 — references the apartment
            guard let m = memory.moment(for: "bc_apartment") else { return nil }
            return m.correct
                ? Echo(line: "You sorted needs from wants clean last chapter. Now the move nobody teaches you — pay yourself before anyone else.",
                       chip: nil, tone: .good, expression: .happy)
                : Echo(line: "Those rent slip-ups cost you. Here's how you claw it back: save first, spend what's left.",
                       chip: nil, tone: .neutral, expression: .thinking)

        case "bc_grocery": // ch3 — references savings rate
            guard let m = memory.moment(tag: .savedRate) else { return nil }
            let pct = Int(m.quality * 100)
            return Echo(line: "You're putting \(pct)% of every check away now. Don't let a grocery run quietly undo it.",
                        chip: "\(pct)% saved", tone: pct >= 20 ? .good : .neutral, expression: pct >= 20 ? .happy : .thinking)

        case "bc_jobcenter": // ch4 — references grocery
            guard let m = memory.moment(for: "bc_grocery") else { return nil }
            return m.correct
                ? Echo(line: "$40 stretched to Friday — that's real. Now let's see what a real paycheck actually hands you.",
                       chip: nil, tone: .good, expression: .happy)
                : Echo(line: "The grocery run got away from you. Money does that — let's find out where yours actually goes.",
                       chip: nil, tone: .neutral, expression: .thinking)

        case "bc_coffeeshop": // ch5 — references paycheck
            guard memory.moment(for: "bc_jobcenter") != nil else { return nil }
            return Echo(line: "Now you know what you actually take home. Watch how fast a stack of subscriptions eats it.",
                        chip: nil, tone: .neutral, expression: .thinking)

        case "bc_mall": // ch6 — references subscriptions
            if let kept = memory.moment(tag: .subscriptionKept) {
                return Echo(line: "You're already bleeding $\(Int(kept.dollarsMonthly))/mo on subscriptions. A $200 splurge on top of that?",
                            chip: "−$\(Int(kept.dollarsMonthly))/mo", tone: .bad, expression: .worried)
            }
            if let cut = memory.moment(tag: .subscriptionCut) {
                return Echo(line: "You freed up $\(Int(cut.dollarsMonthly))/mo cutting subscriptions. Don't hand it right back at the register.",
                            chip: "+$\(Int(cut.dollarsMonthly))/mo freed", tone: .good, expression: .happy)
            }
            return nil

        case "bc_hospital": // ch7 — the season's reckoning
            if savings > 0 {
                return Echo(line: "You've got \(EcilyFormat.currency(savings)) tucked away from six chapters of choices. Hope it's enough for what's coming.",
                            chip: "\(EcilyFormat.currency(savings)) saved", tone: .neutral, expression: .worried)
            }
            return Echo(line: "Zero saved. Six chapters, nothing set aside. Let's pray nothing goes wrong tonight.",
                        chip: "$0 saved", tone: .bad, expression: .worried)

        default:
            return nil
        }
    }

    /// Shown on the ER consequence — the past, by name, explaining the present.
    static func emergencyEcho(savings: Double, bill: Double, memory: BudgetCityMemory) -> Echo? {
        let covered = savings >= bill * 0.9
        let shortfall = max(0, bill - savings)

        if !covered {
            // The regret lines — make the past hurt, specifically.
            if let splurge = memory.moment(tag: .splurge), splurge.dollarsOnce > 0 {
                return Echo(
                    line: "Remember the \(splurge.detail) you bought last chapter? That \(EcilyFormat.currency(splurge.dollarsOnce)) was the exact buffer you needed right now.",
                    chip: "−\(EcilyFormat.currency(splurge.dollarsOnce)) at the mall",
                    tone: .bad, expression: .worried)
            }
            if let kept = memory.moment(tag: .subscriptionKept), kept.dollarsMonthly > 0 {
                let months = 3
                let total = kept.dollarsMonthly * Double(months)
                let lead = kept.detail.isEmpty ? "those subscriptions you kept" : "that \(kept.detail) you kept"
                return Echo(
                    line: "Remember \(lead)? Three months of that is \(EcilyFormat.currency(total)) — most of what you're short tonight.",
                    chip: "\(EcilyFormat.currency(kept.dollarsMonthly))/mo × 3",
                    tone: .bad, expression: .worried)
            }
            return Echo(line: "No cushion. Every dollar of this goes on a credit card — and the interest follows you for months.",
                        chip: "\(EcilyFormat.currency(shortfall)) on credit", tone: .bad, expression: .worried)
        } else {
            // The payoff lines — make the discipline feel earned, specifically.
            if let walked = memory.moment(tag: .walkedAway), walked.dollarsOnce > 0 {
                return Echo(
                    line: "Walking away from the \(walked.detail) last chapter kept \(EcilyFormat.currency(walked.dollarsOnce)) in your pocket. That's what just absorbed this.",
                    chip: "+\(EcilyFormat.currency(walked.dollarsOnce)) kept",
                    tone: .good, expression: .celebrating)
            }
            if let cut = memory.moment(tag: .subscriptionCut), cut.dollarsMonthly > 0 {
                return Echo(
                    line: "The subscriptions you killed back in Chapter 5 freed up \(EcilyFormat.currency(cut.dollarsMonthly))/mo. That discipline is exactly what saved you tonight.",
                    chip: "+\(EcilyFormat.currency(cut.dollarsMonthly))/mo freed",
                    tone: .good, expression: .celebrating)
            }
            if let saved = memory.moment(tag: .savedRate) {
                let pct = Int(saved.quality * 100)
                return Echo(line: "Paying yourself first — \(pct)% a check since Chapter 2 — is the only reason tonight didn't wreck you.",
                            chip: "\(pct)%/check", tone: .good, expression: .celebrating)
            }
            return Echo(line: "Your emergency fund just did the one job it exists for. This is why it's worth the boredom.",
                        chip: nil, tone: .good, expression: .celebrating)
        }
    }
}

// MARK: - Money Translator — dollars in terms a teen actually feels

enum MoneyTranslator {
    private static let anchors: [(Double, String)] = [
        (6,    "a coffee run"),
        (11,   "a month of Spotify"),
        (16,   "a month of Netflix"),
        (35,   "a month at the gym"),
        (60,   "a tank of gas"),
        (90,   "a week of groceries"),
        (130,  "a fresh pair of sneakers"),
        (200,  "a concert ticket"),
        (350,  "a budget flight anywhere"),
        (500,  "a deductible you didn't plan for"),
        (800,  "first month's rent"),
        (1500, "a beater first car"),
        (3000, "a semester at community college"),
        (6000, "a used car, paid in cash"),
    ]

    /// "≈ a month of Netflix"
    static func equivalent(_ dollars: Double) -> String {
        let v = abs(dollars)
        guard v >= 3 else { return "pocket change" }
        let best = anchors.min { abs($0.0 - v) < abs($1.0 - v) }
        return "≈ " + (best?.1 ?? "real money")
    }
}

// MARK: - Echo Card UI ("Previously, on your money…")

struct EchoCard: View {
    let echo: Echo
    var eyebrow: String = "PREVIOUSLY, ON YOUR MONEY"

    @Environment(\.colorScheme) private var colorScheme
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }
    private var ts: Color { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }

    // Pulls the first dollar amount out of strings like "−$140/mo", "+$200 kept", "$0 saved"
    private func extractDollars(from text: String) -> Double? {
        let digits = text.components(separatedBy: CharacterSet.decimalDigits.inverted)
            .first { !$0.isEmpty }
        guard let s = digits, let v = Double(s), v >= 5 else { return nil }
        return v
    }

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
                    HStack(spacing: 6) {
                        Text(chip)
                            .font(.system(size: 11, weight: .black, design: .monospaced))
                            .foregroundStyle(echo.color)
                        // Anchor the dollar amount to something a teen feels
                        if let dollars = extractDollars(from: chip) {
                            Text(MoneyTranslator.equivalent(dollars))
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundStyle(echo.color.opacity(0.70))
                        }
                    }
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
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(isDark ? EcilyDesign.Colors.darkCard : EcilyDesign.Colors.lightSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(echo.color.opacity(0.35), lineWidth: 1)
                )
                .shadow(color: echo.color.opacity(isDark ? 0.18 : 0.10), radius: 18, y: 6)
        )
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 10)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.82).delay(0.1)) { appeared = true }
        }
    }
}
