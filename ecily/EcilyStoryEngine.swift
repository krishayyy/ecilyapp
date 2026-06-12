//
//  EcilyStoryEngine.swift
//  ecily
//
//  The story layer — every lesson becomes a Netflix episode.
//
//  Three responsibilities:
//    1. DATA MODEL    — StoryEpisode / StoryBeat / StoryChoice, authored per lesson
//                       in Story+<World>.swift files, merged by StoryRegistry.
//    2. PERSONALIZATION — beat text carries tokens ({name}, {state}, {minwage},
//                       {statefact}, {age}) and enum-keyed variants by
//                       MoneySituation × AgeGroup, resolved against the signed-in
//                       EcilyUser (with graceful guest fallbacks).
//    3. PRESENTATION  — StorySlideView renders title cards, parallax beat cards
//                       and branching choice moments using EcilyMotion timing,
//                       EcilyFeel haptics and the EcilyShaders GPU budget (≤1
//                       active shader from this layer). Every effect degrades
//                       under accessibilityReduceMotion via EcilyMotion.adapted.
//
//  Wiring: LessonSlideEngine.build() asks StoryRegistry for an episode by
//  lesson id and weaves resolved beats between its existing concept/quiz
//  slides (see StoryWeaver). Lessons without an episode are untouched.
//

import SwiftUI

// MARK: - Recurring Cast

/// The recurring cast shared by all ten worlds. Same four faces every episode —
/// familiarity is what makes a curriculum feel like a series.
enum StoryCharacter: String, Codable, CaseIterable {
    case you        // the player — always second person, always the protagonist
    case cily       // the mascot — warm guide, drops the actual lesson knowledge
    case maya       // 16 — your hype best friend; impulse buyer, heart of gold, learns the hard way
    case dev        // 17 — part-time-job grinder; dry humor, numbers brain, calls out bad math
    case jordan     // 19 — older cousin; "been there" stories, equal parts cautionary tale and proof it works
    case narrator   // omniscient voiceover — used for cold opens and stakes raises

    /// Display name. `.you` resolves to the user's first name at render time.
    var castName: String {
        switch self {
        case .you:      return "You"
        case .cily:     return "Cily"
        case .maya:     return "Maya"
        case .dev:      return "Dev"
        case .jordan:   return "Jordan"
        case .narrator: return ""
        }
    }

    /// Signature color for name chips / monograms (EcilyDesign palette family).
    var color: Color {
        switch self {
        case .you:      return EcilyDesign.Colors.gold
        case .cily:     return EcilyDesign.Colors.gold
        case .maya:     return EcilyDesign.Colors.creditPink
        case .dev:      return EcilyDesign.Colors.wallStreetGreen
        case .jordan:   return EcilyDesign.Colors.periwinkle
        case .narrator: return EcilyDesign.Colors.textSecondary
        }
    }
}

// MARK: - Per-Beat Presentation Metadata

/// Emotional register of a beat — drives the background tint and gradient.
enum StoryMood {
    case calm       // setup, explanation — settled blue
    case tension    // stakes rising — amber pressure
    case hype       // excitement, opportunity — warm gold
    case dread      // the mistake, the trap — muted red
    case triumph    // the win, the payoff — sage green
    case mystery    // cliffhangers, reveals — soft violet

    var tint: Color {
        switch self {
        case .calm:    return EcilyDesign.Colors.xpBlue
        case .tension: return EcilyDesign.Colors.warning
        case .hype:    return EcilyDesign.Colors.gold
        case .dread:   return EcilyDesign.Colors.error
        case .triumph: return EcilyDesign.Colors.success
        case .mystery: return EcilyDesign.Colors.mindsetViolet
        }
    }
}

/// Haptic cue fired on beat entrance — one vocabulary, mapped onto EcilyFeel.
enum StoryHapticCue {
    case none, tick, tap, medium, heavy, success, warning, error

    func fire() {
        switch self {
        case .none:    break
        case .tick:    Haptics.tick()
        case .tap:     Haptics.tap()
        case .medium:  Haptics.medium()
        case .heavy:   Haptics.heavy()
        case .success: Haptics.success()
        case .warning: Haptics.warning()
        case .error:   Haptics.error()
        }
    }
}

/// Entrance choreography directive for a beat card. Transform/opacity only —
/// no layout-property animation (60fps discipline).
enum StoryBeatAnimation {
    case drift      // floats up gently — default narrative beat
    case slam       // punches in with overshoot — big numbers, shocks
    case reveal     // fades through blur — secrets, quiet truths
    case push       // camera push-in (scale settles down) — consequences
    case alert      // drops from the top — notifications, interruptions
}

/// Celebration directive for milestone beats.
enum StoryCelebrationCue {
    case none
    case sparkle        // brief gold-mote burst behind the card
    case confetti       // bigger mote burst + success haptic
}

/// Optional big-number display attached to a beat ("$214", "your first paycheck").
/// `value` may carry tokens — it is rendered through the same personalization pass.
struct StoryStat {
    let value: String   // e.g. "$214" or "{minwage}/hr"
    let label: String   // e.g. "gone before you saw it"
}

// MARK: - Personalization: Variant Keys + Tokenized Text

/// Enum key for per-beat text variants. Resolution order (most → least specific):
///   .moneyAge → .money → .age → base
/// `.fullTimeJob` users read `.partTimeJob` variants when no exact match exists.
enum StoryVariantKey: Hashable {
    case money(MoneySituation)
    case age(AgeGroup)
    case moneyAge(MoneySituation, AgeGroup)
}

/// A piece of story text that can carry personalization tokens and
/// situation/age variants. Plain strings work via string-literal conformance:
///
///     text: "Cily floats in."                              // no variants
///     text: StoryText(
///         "Money lands in your pocket.",
///         variants: [
///             .money(.allowanceGifts): "Allowance day. $20, fresh from grandma.",
///             .money(.partTimeJob):    "Your shift money lands — and it's less than you worked for.",
///             .moneyAge(.partTimeJob, .olderTeen): "Direct deposit hits. Gross said one thing. Net says another."
///         ]
///     )
struct StoryText: ExpressibleByStringLiteral {
    let base: String
    let variants: [StoryVariantKey: String]

    init(stringLiteral value: String) {
        self.base = value
        self.variants = [:]
    }

    init(_ base: String, variants: [StoryVariantKey: String] = [:]) {
        self.base = base
        self.variants = variants
    }

    /// Picks the most specific variant for the user, then renders tokens.
    func resolved(for context: StoryContext) -> String {
        let money = context.moneySituation
        let age = context.ageGroup
        // fullTimeJob reads partTimeJob copy when no exact variant exists
        let moneyFallback: MoneySituation? = (money == .fullTimeJob) ? .partTimeJob : nil

        let raw =
            variants[.moneyAge(money, age)]
            ?? variants[.money(money)]
            ?? moneyFallback.flatMap { variants[.moneyAge($0, age)] ?? variants[.money($0)] }
            ?? variants[.age(age)]
            ?? base
        return context.render(raw)
    }
}

// MARK: - Personalization Context

/// Everything the engine needs to make an episode read like it was written for
/// THIS teen. Built from the signed-in EcilyUser; degrades gracefully for guests.
struct StoryContext {
    let firstName: String        // empty for guests
    let age: Int
    let ageGroup: AgeGroup
    let moneySituation: MoneySituation
    let state: USState?          // nil for guests → state tokens use neutral phrasing

    init(user: EcilyUser?,
         fallbackFirstName: String = "",
         fallbackAgeGroup: AgeGroup = .midTeen,
         fallbackMoneySituation: MoneySituation? = nil) {
        if let user, user.uid != "guest" {
            self.firstName = user.name.components(separatedBy: " ").first ?? user.name
            self.age = user.age
            self.ageGroup = user.ageGroup
            self.moneySituation = user.moneySituation
            self.state = user.state
        } else {
            self.firstName = fallbackFirstName
            self.ageGroup = fallbackAgeGroup
            self.moneySituation = fallbackMoneySituation ?? .noIncomeYet
            self.state = nil
            switch fallbackAgeGroup {
            case .youngTeen: self.age = 14
            case .midTeen:   self.age = 16
            case .olderTeen: self.age = 18
            }
        }
    }

    var isGuest: Bool { firstName.isEmpty }

    /// "{name}" → "Maya"; guests → "you" (mid-sentence safe).
    var displayName: String { isGuest ? "you" : firstName }

    /// Title-card form: "MAYA" or "YOU".
    var titleName: String { isGuest ? "YOU" : firstName.uppercased() }

    /// "{state}" → "Texas"; guests → "your state".
    var stateName: String { state?.displayName ?? "your state" }

    /// "{minwage}" → "$16.50" using the user's actual state minimum wage.
    var minimumWageText: String {
        guard let state else { return FinancialFacts.federalMinimumWage }
        return String(format: "$%.2f", state.minimumWage)
    }

    /// Replaces all personalization tokens in a rendered string.
    /// Supported: {name} {Name} {state} {minwage} {age}
    /// ({statefact} is substituted earlier, during episode resolution.)
    func render(_ raw: String) -> String {
        var s = raw
        s = s.replacingOccurrences(of: "{Name}", with: isGuest ? "You" : firstName)
        s = s.replacingOccurrences(of: "{name}", with: displayName)
        s = s.replacingOccurrences(of: "{state}", with: stateName)
        s = s.replacingOccurrences(of: "{minwage}", with: minimumWageText)
        s = s.replacingOccurrences(of: "{age}", with: "\(age)")
        return s
    }

    /// One state-specific fact for the episode's `{statefact}` token.
    func stateFact(for slot: StateFactSlot) -> String {
        guard let state else {
            // Guest fallback — nationally true phrasing
            switch slot {
            case .minimumWage: return "The federal minimum wage is \(FinancialFacts.federalMinimumWage)/hr — many states set theirs higher."
            case .incomeTax:   return "Most states take a slice of every paycheck in state income tax — a few take nothing at all."
            case .workPermit:  return "Many states require a work permit before a teen can clock in."
            case .minWorkAge:  return "In most states you can start most jobs at 14."
            case .coachFact:   return "Money rules change state to state — knowing yours is a real edge."
            }
        }
        let p = state.pflProfile
        switch slot {
        case .minimumWage:
            return "\(state.displayName)'s minimum wage is \(minimumWageText)/hr."
        case .incomeTax:
            return state.hasStateIncomeTax
                ? "\(state.displayName) takes state income tax out of every paycheck."
                : "\(state.displayName) has no state income tax — your paycheck keeps more."
        case .workPermit:
            return p.teenWorkPermitRequired
                ? "In \(state.displayName), teens need a work permit before starting a job."
                : "In \(state.displayName), you don't need a work permit to start a job."
        case .minWorkAge:
            return "In \(state.displayName), you can start most jobs at \(p.minWorkAge)."
        case .coachFact(let i):
            guard !p.aiCoachFacts.isEmpty else { return "Money rules change state to state — knowing yours is a real edge." }
            return p.aiCoachFacts[min(max(i, 0), p.aiCoachFacts.count - 1)]
        }
    }
}

/// Which state-specific fact an episode pulls into its `{statefact}` token.
enum StateFactSlot {
    case minimumWage
    case incomeTax
    case workPermit
    case minWorkAge
    case coachFact(Int)   // index into the state's aiCoachFacts
}

// MARK: - Authored Episode Model

/// One story beat — a single full-bleed moment.
struct StoryBeat: Identifiable {
    let id = UUID()
    let speaker: StoryCharacter
    let text: StoryText                       // 1–3 short lines separated by \n
    var mood: StoryMood = .calm
    var cily: CilyExpression = .happy         // live mascot reaction while beat is on screen
    var haptic: StoryHapticCue = .tap
    var animation: StoryBeatAnimation = .drift
    var celebration: StoryCelebrationCue = .none
    var stat: StoryStat? = nil
}

/// One option of the mid-episode choice.
struct StoryChoiceOption {
    let icon: String                          // SF Symbol
    let label: StoryText                      // ≤6 words
    let sublabel: StoryText                   // ≤10 words
    let isWise: Bool
    let consequence: [StoryBeat]              // 1–2 beats; the branch the player watches play out
}

/// The mid-episode interactive choice. Exactly two options, both with visible
/// consequences — the wrong one teaches, it never punishes.
struct StoryChoice {
    let prompt: StoryText
    let optionA: StoryChoiceOption
    let optionB: StoryChoiceOption
}

/// A full lesson-as-episode. Authored once per lesson in Story+<World>.swift.
/// Beat budget: coldOpen 2–3, rising 2–4, payoff 1–2, cliffhanger 1 → 6–10 total.
struct StoryEpisode {
    let lessonID: String                      // must match Lesson.id (e.g. "fj_01")
    let episodeNumber: Int                    // 1-based position within the world
    let title: StoryText                      // "{name} vs. The First Paycheck"
    let tagline: StoryText                    // one dramatic line under the title
    var stateFact: StateFactSlot? = nil       // fills {statefact} anywhere in the episode
    let coldOpen: [StoryBeat]                 // dramatic relatable hook, 2–3 beats
    let rising: [StoryBeat]                   // stakes beats woven between concept slides
    let choice: StoryChoice                   // mid-episode branch
    let payoff: [StoryBeat]                   // resolution after the choice, 1–2 beats
    let cliffhanger: StoryBeat                // teases the next lesson

    /// Resolve every token and variant against a user context.
    func resolved(for context: StoryContext) -> ResolvedStoryEpisode {
        // Pre-substitute {statefact} so beat text can embed the user's state law/wage.
        let fact = stateFact.map { context.stateFact(for: $0) }
        func finish(_ t: StoryText) -> String {
            var s = t.resolved(for: context)
            if let fact { s = s.replacingOccurrences(of: "{statefact}", with: fact) }
            return s
        }
        func resolveBeat(_ b: StoryBeat, idx: Int, group: String) -> ResolvedStoryBeat {
            ResolvedStoryBeat(
                id: "\(lessonID)_\(group)\(idx)",
                speaker: b.speaker,
                speakerName: b.speaker == .you ? (context.isGuest ? "You" : context.firstName) : b.speaker.castName,
                text: finish(b.text),
                mood: b.mood,
                cily: b.cily,
                haptic: b.haptic,
                animation: b.animation,
                celebration: b.celebration,
                statValue: b.stat.map { context.render($0.value) },
                statLabel: b.stat.map { context.render($0.label) }
            )
        }
        func resolveOption(_ o: StoryChoiceOption, tag: String) -> ResolvedChoiceOption {
            ResolvedChoiceOption(
                id: "\(lessonID)_opt_\(tag)",
                icon: o.icon,
                label: finish(o.label),
                sublabel: finish(o.sublabel),
                isWise: o.isWise,
                consequence: o.consequence.enumerated().map { resolveBeat($1, idx: $0, group: "cons_\(tag)") }
            )
        }
        return ResolvedStoryEpisode(
            titleCard: StoryTitleCard(
                id: "\(lessonID)_title",
                kicker: "EPISODE \(episodeNumber)",
                title: finish(title),
                tagline: finish(tagline)
            ),
            coldOpen: coldOpen.enumerated().map { resolveBeat($1, idx: $0, group: "open") },
            rising: rising.enumerated().map { resolveBeat($1, idx: $0, group: "rise") },
            choice: ResolvedStoryChoice(
                id: "\(lessonID)_choice",
                prompt: finish(choice.prompt),
                optionA: resolveOption(choice.optionA, tag: "a"),
                optionB: resolveOption(choice.optionB, tag: "b")
            ),
            payoff: payoff.enumerated().map { resolveBeat($1, idx: $0, group: "pay") },
            cliffhanger: resolveBeat(cliffhanger, idx: 0, group: "cliff")
        )
    }
}

// MARK: - Resolved (Render-Ready) Types

struct ResolvedStoryBeat: Identifiable {
    let id: String
    let speaker: StoryCharacter
    let speakerName: String
    let text: String
    let mood: StoryMood
    let cily: CilyExpression
    let haptic: StoryHapticCue
    let animation: StoryBeatAnimation
    let celebration: StoryCelebrationCue
    let statValue: String?
    let statLabel: String?
}

struct ResolvedChoiceOption: Identifiable {
    let id: String
    let icon: String
    let label: String
    let sublabel: String
    let isWise: Bool
    let consequence: [ResolvedStoryBeat]
}

struct ResolvedStoryChoice: Identifiable {
    let id: String
    let prompt: String
    let optionA: ResolvedChoiceOption
    let optionB: ResolvedChoiceOption
}

struct StoryTitleCard: Identifiable {
    let id: String
    let kicker: String       // "EPISODE 3"
    let title: String        // "MAYA vs. The First Paycheck"
    let tagline: String
}

struct ResolvedStoryEpisode {
    let titleCard: StoryTitleCard
    let coldOpen: [ResolvedStoryBeat]
    let rising: [ResolvedStoryBeat]
    let choice: ResolvedStoryChoice
    let payoff: [ResolvedStoryBeat]
    let cliffhanger: ResolvedStoryBeat
}

// MARK: - Story Stage (DynamicSlide payload)

/// The single payload carried by `DynamicSlide.story(_:)`. One enum so the
/// lesson UI needs exactly one render case: `StorySlideView(stage:world:)`.
enum StoryStage: Identifiable {
    case titleCard(StoryTitleCard)
    case beat(ResolvedStoryBeat)
    case choice(ResolvedStoryChoice)

    var id: String {
        switch self {
        case .titleCard(let c): return c.id
        case .beat(let b):      return b.id
        case .choice(let c):    return c.id
        }
    }

    /// Readable description for Cily chat context.
    var contextDescription: String {
        switch self {
        case .titleCard(let c): return "Story title card — \(c.kicker): \(c.title)"
        case .beat(let b):      return "Story beat — \(b.speakerName.isEmpty ? "Narrator" : b.speakerName): \(b.text)"
        case .choice(let c):    return "Story choice — \(c.prompt) Options: \(c.optionA.label) / \(c.optionB.label)"
        }
    }
}

// MARK: - Registry

/// Merged episode lookup. Each world ships its own table in Story+<World>.swift
/// as `enum <World>Stories { static let episodes: [String: StoryEpisode] }`.
/// Keys are lesson IDs ("bc_01", "ws_04", …). First writer wins on collision.
enum StoryRegistry {
    static let episodes: [String: StoryEpisode] = {
        var all: [String: StoryEpisode] = [:]
        let tables: [[String: StoryEpisode]] = [
            BudgetCityStories.episodes,
            WallStreetStories.episodes,
            TaxTownStories.episodes,
            CreditCityStories.episodes,
            FirstJobStories.episodes,
            CryptoZoneStories.episodes,
            RealEstateStories.episodes,
            MoneyMindsetStories.episodes,
            InsuranceRiskStories.episodes,
            AdultingBasicsStories.episodes
        ]
        for table in tables {
            all.merge(table) { existing, _ in existing }
        }
        return all
    }()

    /// Resolve an episode for a lesson, or nil — callers fall back to the
    /// classic 10-slide arc.
    static func resolvedEpisode(for lessonID: String, context: StoryContext) -> ResolvedStoryEpisode? {
        episodes[lessonID]?.resolved(for: context)
    }
}

// MARK: - Weaver (interleaves story beats into the slide arc)

enum StoryWeaver {
    /// Weaves a resolved episode into the classic slide arc:
    ///   titleCard → coldOpen → [hook, why] → rising beats after each of
    ///   concept/visual/example → choice + payoff before reflection →
    ///   cliffhanger before the interactive prompt.
    static func weave(_ episode: ResolvedStoryEpisode, into base: [DynamicSlide]) -> [DynamicSlide] {
        var out: [DynamicSlide] = []
        out.append(.story(.titleCard(episode.titleCard)))
        out.append(contentsOf: episode.coldOpen.map { .story(.beat($0)) })

        var rising = episode.rising
        var choicePlaced = false
        var cliffPlaced = false

        for slide in base {
            switch slide {
            case .reflection:
                // Drain remaining rising beats, then the choice + payoff, then quiz prep.
                while !rising.isEmpty { out.append(.story(.beat(rising.removeFirst()))) }
                if !choicePlaced {
                    out.append(.story(.choice(episode.choice)))
                    out.append(contentsOf: episode.payoff.map { .story(.beat($0)) })
                    choicePlaced = true
                }
                out.append(slide)
            case .interactivePrompt:
                if !cliffPlaced {
                    out.append(.story(.beat(episode.cliffhanger)))
                    cliffPlaced = true
                }
                out.append(slide)
            case .concept, .visual, .example:
                out.append(slide)
                if !rising.isEmpty { out.append(.story(.beat(rising.removeFirst()))) }
            default:
                out.append(slide)
            }
        }

        // Safety nets for non-standard arcs.
        if !choicePlaced {
            out.append(.story(.choice(episode.choice)))
            out.append(contentsOf: episode.payoff.map { .story(.beat($0)) })
        }
        if !cliffPlaced {
            out.append(.story(.beat(episode.cliffhanger)))
        }
        return out
    }
}

// MARK: - ─────────────────── PRESENTATION ───────────────────

/// Single dispatcher the lesson UI renders for `DynamicSlide.story(_:)`.
struct StorySlideView: View {
    let stage: StoryStage
    let world: World
    /// Optional — lets the host gate the continue button until a choice resolves.
    var onChoiceResolved: (() -> Void)? = nil

    var body: some View {
        switch stage {
        case .titleCard(let card):
            StoryTitleCardView(card: card, world: world)
        case .beat(let beat):
            StoryBeatCardView(beat: beat, world: world)
        case .choice(let choice):
            StoryChoiceCardView(choice: choice, world: world, onResolved: onChoiceResolved)
        }
    }
}

// MARK: Title Card — "EPISODE 3 — MAYA vs. The First Paycheck"

struct StoryTitleCardView: View {
    let card: StoryTitleCard
    let world: World

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @State private var kickerIn = false
    @State private var titleIn = false
    @State private var taglineIn = false
    @State private var mascotIn = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        ZStack {
            // Background — the ONE shader moment of the story layer (≤3 budget).
            // ecilyLiquidGradient freezes itself at t=0 under reduce motion.
            backgroundLayer

            VStack(spacing: EcilyDesign.Spacing.md) {
                Spacer(minLength: 24)

                // Kicker — "EPISODE 3"
                Text(card.kicker)
                    .font(EcilyDesign.Fonts.display(13, weight: .black))
                    .tracking(4)
                    .foregroundColor(.white.opacity(0.75))
                    .opacity(kickerIn ? 1 : 0)
                    .offset(y: kickerIn ? 0 : 14)
                    .blur(radius: kickerIn ? 0 : 4)

                // Title — staged line reveal, streaming-title energy
                VStack(spacing: 6) {
                    ForEach(Array(titleLines.enumerated()), id: \.offset) { i, line in
                        Text(line)
                            .font(EcilyDesign.Fonts.display(30, weight: .black))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .opacity(titleIn ? 1 : 0)
                            .offset(y: titleIn ? 0 : 22)
                            .animation(
                                EcilyMotion.adapted(
                                    EcilyMotion.heroDrop.delay(Double(i) * EcilyMotion.staggerStep * 2),
                                    reduceMotion: reduceMotion
                                ),
                                value: titleIn
                            )
                    }
                }

                Text(card.tagline)
                    .font(EcilyDesign.Fonts.body(15, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, EcilyDesign.Spacing.lg)
                    .opacity(taglineIn ? 1 : 0)
                    .offset(y: taglineIn ? 0 : 12)

                Spacer(minLength: 12)

                CilyMascotView(size: 64, expression: .hype, outfit: .forWorld(world.id))
                    .scaleEffect(mascotIn ? 1.0 : 0.6)
                    .opacity(mascotIn ? 1 : 0)
                    .padding(.bottom, 28)
            }
            .padding(.horizontal, EcilyDesign.Spacing.lg)
        }
        .frame(maxWidth: .infinity, minHeight: 460)
        .clipShape(RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                .strokeBorder(world.accentColor.opacity(0.25), lineWidth: 0.5)
        )
        .onAppear {
            Haptics.medium()
            if reduceMotion {
                kickerIn = true; titleIn = true; taglineIn = true; mascotIn = true
                return
            }
            withAnimation(EcilyMotion.reveal)                      { kickerIn = true }
            withAnimation(EcilyMotion.heroDrop.delay(0.18))        { titleIn = true }
            withAnimation(EcilyMotion.flow.delay(0.55))            { taglineIn = true }
            withAnimation(EcilyMotion.cinematic.delay(0.75))       { mascotIn = true }
        }
        .task {
            // Cancellable beat haptic — auto-cancelled if the card disappears.
            guard !reduceMotion else { return }
            try? await Task.sleep(for: .seconds(0.22))
            guard !Task.isCancelled else { return }
            Haptics.tick()
        }
    }

    private var titleLines: [String] {
        // Break "MAYA vs. The First Paycheck" at the "vs." seam for drama.
        if let range = card.title.range(of: " vs. ") {
            return [String(card.title[..<range.lowerBound]),
                    "vs. " + String(card.title[range.upperBound...])]
        }
        return [card.title]
    }

    @ViewBuilder
    private var backgroundLayer: some View {
        if #available(iOS 17.0, *) {
            Rectangle()
                .fill(Color.clear)
                .ecilyLiquidGradient(
                    colorA: world.accentColor,
                    colorB: EcilyDesign.Colors.darkBase,
                    speed: 0.45
                )
                .overlay(Color.black.opacity(isDark ? 0.30 : 0.20))
        } else {
            LinearGradient(
                colors: [world.accentColor.opacity(0.85), EcilyDesign.Colors.darkBase],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        }
    }
}

// MARK: Beat Card — full-bleed parallax moment

struct StoryBeatCardView: View {
    let beat: ResolvedStoryBeat
    let world: World

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    // Parallax layers move at different rates: bg slowest, mid medium, text fastest.
    @State private var bgIn = false
    @State private var midIn = false
    @State private var textIn = false
    @State private var statIn = false
    @State private var celebrationPhase: Double = 0
    @State private var ambientDrift = false
    @StateObject private var choreo = ChoreoBag()

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }

    private var textLines: [String] {
        let lines = beat.text.components(separatedBy: "\n").filter { !$0.isEmpty }
        return lines.isEmpty ? [beat.text] : lines
    }

    var body: some View {
        ZStack {
            // ── Layer 0: mood wash (slowest parallax rate) ──────────────────
            moodBackground
                .offset(y: bgIn ? 0 : 10)
                .opacity(bgIn ? 1 : 0)

            // ── Celebration motes (milestone beats) ─────────────────────────
            if beat.celebration != .none && celebrationPhase > 0 {
                StoryCelebrationParticles(
                    accent: beat.mood.tint,
                    count: beat.celebration == .confetti ? 18 : 10,
                    phase: celebrationPhase
                )
            }

            // ── Layers 1–2: speaker + text at faster parallax rates ─────────
            VStack(alignment: .leading, spacing: EcilyDesign.Spacing.md) {
                speakerHeader
                    .offset(y: midIn ? 0 : 26)
                    .opacity(midIn ? 1 : 0)

                // Choreographed text — staged lines, never all-at-once
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(textLines.enumerated()), id: \.offset) { i, line in
                        Text(line)
                            .font(EcilyDesign.Fonts.display(beat.speaker == .narrator ? 24 : 20,
                                                            weight: beat.speaker == .narrator ? .black : .bold))
                            .foregroundColor(textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                            .opacity(textIn ? 1 : 0)
                            .offset(y: textIn ? 0 : 18)
                            .animation(
                                EcilyMotion.adapted(
                                    EcilyMotion.entry(at: i),
                                    reduceMotion: reduceMotion
                                ),
                                value: textIn
                            )
                    }
                }
                .offset(y: textIn ? 0 : 42)

                if let value = beat.statValue {
                    statView(value: value, label: beat.statLabel ?? "")
                        .scaleEffect(statIn ? 1.0 : 0.92)
                        .opacity(statIn ? 1 : 0)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(EcilyDesign.Spacing.lg)
        }
        .frame(maxWidth: .infinity, minHeight: 420)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                .fill(isDark ? EcilyDesign.Colors.darkCard : Color.white)
        )
        .clipShape(RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                .strokeBorder(beat.mood.tint.opacity(0.30), lineWidth: 0.5)
        )
        .modifier(BeatEntranceModifier(animation: beat.animation, done: bgIn, reduceMotion: reduceMotion))
        .onAppear { runEntrance() }
        .onDisappear { choreo.cancelAll() }
    }

    private func runEntrance() {
        beat.haptic.fire()
        if reduceMotion {
            // Static gradient, instant text, no parallax.
            bgIn = true; midIn = true; textIn = true; statIn = true
            if beat.celebration != .none { celebrationPhase = 0.01 }
            return
        }
        // Parallax entrance: each layer settles at a different rate.
        withAnimation(EcilyMotion.transition)            { bgIn = true }
        withAnimation(EcilyMotion.flow.delay(0.10))      { midIn = true }
        withAnimation(EcilyMotion.heroDrop.delay(0.18))  { textIn = true }
        withAnimation(EcilyMotion.slam.delay(0.45))      { statIn = true }
        if beat.statValue != nil {
            choreo.run(after: 0.45) { Haptics.heavy() }
        }
        if beat.celebration != .none {
            choreo.run(after: 0.55) {
                Haptics.success()
                withAnimation(.linear(duration: 2.4)) { celebrationPhase = 3.0 }
            }
        }
        if !reduceMotion {   // ambient drift loop stays parked under Reduce Motion
            withAnimation(EcilyMotion.ambient) { ambientDrift = true }
        }
    }

    // Mood-driven animated background — transform/opacity only, zero shaders.
    private var moodBackground: some View {
        ZStack {
            LinearGradient(
                colors: [beat.mood.tint.opacity(isDark ? 0.22 : 0.14), .clear],
                startPoint: .topLeading, endPoint: .bottom
            )
            // Drifting glow orb — ambient loop, frozen under reduce motion
            Circle()
                .fill(beat.mood.tint.opacity(isDark ? 0.16 : 0.10))
                .frame(width: 240, height: 240)
                .blur(radius: 50)
                .offset(x: ambientDrift ? 70 : -50, y: ambientDrift ? -90 : -60)
        }
    }

    @ViewBuilder
    private var speakerHeader: some View {
        HStack(spacing: 10) {
            switch beat.speaker {
            case .cily:
                CilyMascotView(size: 44, expression: beat.cily, outfit: .forWorld(world.id))
            case .narrator:
                Image(systemName: "sparkles")
                    .font(EcilyDesign.Fonts.display(15, weight: .bold))
                    .foregroundColor(beat.mood.tint)
            default:
                ZStack {
                    Circle()
                        .fill(beat.speaker.color.opacity(0.18))
                        .frame(width: 40, height: 40)
                    Circle()
                        .strokeBorder(beat.speaker.color.opacity(0.4), lineWidth: 1)
                        .frame(width: 40, height: 40)
                    Text(String(beat.speakerName.prefix(1)))
                        .font(EcilyDesign.Fonts.display(17, weight: .black))
                        .foregroundColor(beat.speaker.color)
                }
            }

            if !beat.speakerName.isEmpty {
                Text(beat.speakerName.uppercased())
                    .font(EcilyDesign.Fonts.display(12, weight: .black))
                    .tracking(2)
                    .foregroundColor(beat.speaker == .cily ? EcilyDesign.Colors.gold : beat.speaker.color)
            }
        }
    }

    private func statView(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(EcilyDesign.Fonts.mono(40, weight: .bold))
                .foregroundColor(beat.mood.tint)
            if !label.isEmpty {
                Text(label.uppercased())
                    .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    .tracking(1.5)
                    .foregroundColor(EcilyDesign.Colors.adaptiveTextSecondary(colorScheme))
            }
        }
        .padding(.top, EcilyDesign.Spacing.sm)
    }
}

/// Container entrance per beat directive — transforms/opacity only.
private struct BeatEntranceModifier: ViewModifier {
    let animation: StoryBeatAnimation
    let done: Bool
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        if reduceMotion {
            content.opacity(done ? 1 : 0)
        } else {
            switch animation {
            case .drift:
                content.opacity(done ? 1 : 0).offset(y: done ? 0 : 24)
            case .slam:
                content.opacity(done ? 1 : 0).scaleEffect(done ? 1.0 : 1.10).offset(y: done ? 0 : -16)
            case .reveal:
                content.opacity(done ? 1 : 0).blur(radius: done ? 0 : 8)
            case .push:
                content.opacity(done ? 1 : 0).scaleEffect(done ? 1.0 : 0.92).blur(radius: done ? 0 : 5)
            case .alert:
                content.opacity(done ? 1 : 0).offset(y: done ? 0 : -34)
            }
        }
    }
}

// MARK: Choice Card — dramatic pause, then consequence with camera push

struct StoryChoiceCardView: View {
    let choice: ResolvedStoryChoice
    let world: World
    var onResolved: (() -> Void)? = nil

    private enum Phase {
        case prompt
        case options
        case consequence(ResolvedChoiceOption, beatIndex: Int)
        case resolved(ResolvedChoiceOption)
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @State private var phase: Phase = .prompt
    @State private var promptIn = false
    @State private var cameraPush = false
    @StateObject private var choreo = ChoreoBag()

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var optionsVisible: Bool {
        if case .options = phase { return true }
        return false
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [world.accentColor.opacity(isDark ? 0.18 : 0.10), .clear],
                startPoint: .top, endPoint: .bottom
            )

            switch phase {
            case .prompt, .options:
                promptAndOptions
                    .scaleEffect(cameraPush ? 1.06 : 1.0)
                    .blur(radius: cameraPush ? 6 : 0)
                    .opacity(cameraPush ? 0 : 1)

            case .consequence(let option, let beatIndex):
                consequenceView(option: option, beatIndex: beatIndex)
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.94).combined(with: .opacity),
                        removal: .opacity
                    ))

            case .resolved(let option):
                resolvedView(option: option)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .frame(maxWidth: .infinity, minHeight: 440)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                .fill(isDark ? EcilyDesign.Colors.darkCard : Color.white)
        )
        .clipShape(RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                .strokeBorder(world.accentColor.opacity(0.3), lineWidth: 0.5)
        )
        .onAppear {
            Haptics.warning()  // tension cue — a decision is coming
            if reduceMotion {
                promptIn = true
                phase = .options
                return
            }
            withAnimation(EcilyMotion.cinematic) { promptIn = true }
            // Dramatic hold before the options land.
            choreo.run(after: 0.9) {
                withAnimation(EcilyMotion.heroDrop) { phase = .options }
                Haptics.medium()
            }
        }
        .onDisappear { choreo.cancelAll() }
    }

    // Prompt + (after dramatic pause) the two options
    private var promptAndOptions: some View {
        VStack(spacing: EcilyDesign.Spacing.lg) {
            VStack(spacing: 8) {
                Text("YOUR CALL")
                    .font(EcilyDesign.Fonts.display(11, weight: .black))
                    .tracking(3)
                    .foregroundColor(world.accentColor)
                Text(choice.prompt)
                    .font(EcilyDesign.Fonts.display(22, weight: .bold))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .opacity(promptIn ? 1 : 0)
            .offset(y: promptIn ? 0 : 20)

            if optionsVisible {
                VStack(spacing: 12) {
                    optionButton(choice.optionA, index: 0)
                    optionButton(choice.optionB, index: 1)
                }
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .padding(EcilyDesign.Spacing.lg)
    }

    private func optionButton(_ option: ResolvedChoiceOption, index: Int) -> some View {
        Button {
            select(option)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: option.icon)
                    .font(EcilyDesign.Fonts.display(18, weight: .bold))
                    .foregroundColor(world.accentColor)
                    .frame(width: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text(option.label)
                        .font(EcilyDesign.Fonts.display(16, weight: .bold))
                        .foregroundColor(textPrimary)
                    Text(option.sublabel)
                        .font(EcilyDesign.Fonts.body(13))
                        .foregroundColor(EcilyDesign.Colors.adaptiveTextSecondary(colorScheme))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(EcilyDesign.Fonts.sans(12, weight: .semibold))
                    .foregroundColor(world.accentColor.opacity(0.5))
            }
            .padding(EcilyDesign.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(EcilyDesign.Colors.adaptiveCardFill(colorScheme))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(world.accentColor.opacity(0.22), lineWidth: 1)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .opacity(optionsVisible ? 1 : 0)
        .animation(
            EcilyMotion.adapted(EcilyMotion.entry(at: index), reduceMotion: reduceMotion),
            value: optionsVisible
        )
    }

    private func select(_ option: ResolvedChoiceOption) {
        Haptics.heavy()
        guard !reduceMotion else {
            phase = option.consequence.isEmpty ? .resolved(option) : .consequence(option, beatIndex: 0)
            return
        }
        // Camera push — the world rushes in on your decision.
        withAnimation(EcilyMotion.cinematic) { cameraPush = true }
        choreo.run(after: 0.45) {
            withAnimation(EcilyMotion.transition) {
                phase = option.consequence.isEmpty ? .resolved(option) : .consequence(option, beatIndex: 0)
            }
        }
    }

    // The chosen branch plays out — tap to advance through consequence beats.
    private func consequenceView(option: ResolvedChoiceOption, beatIndex: Int) -> some View {
        VStack(spacing: EcilyDesign.Spacing.md) {
            StoryBeatCardView(beat: option.consequence[beatIndex], world: world)
                .id(option.consequence[beatIndex].id)

            Button {
                Haptics.tap()
                withAnimation(EcilyMotion.adapted(EcilyMotion.flow, reduceMotion: reduceMotion)) {
                    if beatIndex + 1 < option.consequence.count {
                        phase = .consequence(option, beatIndex: beatIndex + 1)
                    } else {
                        phase = .resolved(option)
                        onResolved?()
                    }
                }
            } label: {
                Text(beatIndex + 1 < option.consequence.count ? "Then what →" : "Got it →")
                    .font(EcilyDesign.Fonts.display(15, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity).frame(height: 48)
                    .background(RoundedRectangle(cornerRadius: 16).fill(world.accentColor))
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.bottom, EcilyDesign.Spacing.md)
        }
    }

    private func resolvedView(option: ResolvedChoiceOption) -> some View {
        VStack(spacing: EcilyDesign.Spacing.md) {
            CilyMascotView(size: 56, expression: option.isWise ? .celebrating : .thinking,
                           outfit: .forWorld(world.id))
            Text(option.isWise ? "SOLID CALL" : "NOW YOU KNOW")
                .font(EcilyDesign.Fonts.display(13, weight: .black))
                .tracking(3)
                .foregroundColor(option.isWise ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning)
            Text(option.isWise
                 ? "That's the move most adults miss."
                 : "Wrong turns in here cost nothing. Out there, they cost real money.")
                .font(EcilyDesign.Fonts.body(15))
                .foregroundColor(EcilyDesign.Colors.adaptiveTextSecondary(colorScheme))
                .multilineTextAlignment(.center)
                .padding(.horizontal, EcilyDesign.Spacing.lg)
        }
        .padding(EcilyDesign.Spacing.lg)
        .onAppear {
            if option.isWise { Haptics.success() }
        }
    }
}

// MARK: Celebration Particles — gold motes (CelebrationOverlay's visual language)

private struct StoryCelebrationParticles: View {
    let accent: Color
    let count: Int
    let phase: Double

    var body: some View {
        ForEach(0..<count, id: \.self) { i in
            Circle()
                .fill(accent.opacity(0.7))
                .frame(width: CGFloat(3 + i % 4), height: CGFloat(3 + i % 4))
                .offset(
                    x: CGFloat(sin(phase + Double(i)) * 90),
                    y: CGFloat(-phase * 55) + CGFloat(i * 16) - 50
                )
                .opacity(max(0, 1 - phase / 3))
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Previews

#Preview("Story Beat — slam") {
    ZStack {
        EcilyDesign.Colors.darkBase.ignoresSafeArea()
        StoryBeatCardView(
            beat: ResolvedStoryBeat(
                id: "preview_1",
                speaker: .narrator,
                speakerName: "",
                text: "Friday. 3:47 PM.\nYour first paycheck just hit.",
                mood: .hype,
                cily: .hype,
                haptic: .heavy,
                animation: .slam,
                celebration: .none,
                statValue: "$214.06",
                statLabel: "you expected $260"
            ),
            world: Curriculum.firstJob
        )
        .padding(20)
    }
}

#Preview("Title Card") {
    ZStack {
        EcilyDesign.Colors.darkBase.ignoresSafeArea()
        StoryTitleCardView(
            card: StoryTitleCard(
                id: "preview_t",
                kicker: "EPISODE 1",
                title: "MAYA vs. The First Paycheck",
                tagline: "Somebody took $46 out of your check. Time to find out who."
            ),
            world: Curriculum.firstJob
        )
        .padding(20)
    }
}
