//
//  MoneyLifeEngine.swift
//  ecily
//
//  Drives Your Money Life: advances days, draws events, applies committed
//  choices, fires delayed payoffs on the day they come due, and ends the run
//  on either a bottomed-out vibe ("cooked") or surviving the week.
//
//  Deterministic-ish randomness: seeded per run so a debug run is reproducible
//  and so we never touch the banned Date.now/Math.random in a way that breaks
//  resume. The engine owns NO views — pure state the UI observes.
//

import SwiftUI
import Combine

@MainActor
final class MoneyLifeEngine: ObservableObject {

    @Published private(set) var state = LifeState()
    @Published private(set) var phase: LifePhase = .weekComplete

    /// Last applied deltas, so the UI can flash the number roll + verdict.
    @Published private(set) var lastNetDelta: Double = 0

    private var rng: LifeRNG

    init(seed: UInt64 = 0x5EED) {
        self.rng = LifeRNG(seed: seed)
        start()
    }

    // MARK: - Lifecycle

    func start() {
        state = LifeState()
        rng = LifeRNG(seed: rng.reseed())
        drawDay()
    }

    /// Either fire a payoff that's come due, present the day's event, or end.
    private func drawDay() {
        if state.isCooked { phase = .cooked; return }

        // Payoffs land first — the callback to a past choice is the hook.
        if let due = state.pending[state.day], let payoff = due.first {
            state.pending[state.day] = Array(due.dropFirst())
            if state.pending[state.day]?.isEmpty == true { state.pending[state.day] = nil }
            apply(cash: payoff.cashDelta, net: payoff.netDelta, vibe: payoff.vibeDelta)
            phase = .revealing(LifeReveal(
                eyebrow: payoff.eyebrow, title: payoff.title, result: payoff.result,
                lesson: payoff.lesson, verdict: payoff.verdict, cashDelta: payoff.cashDelta,
                netDelta: payoff.netDelta, vibeDelta: payoff.vibeDelta, isPayoff: true))
            return
        }

        if state.day > LifeState.finalDay { phase = .weekComplete; return }

        let pool = MoneyLifeContent.pool(day: state.day, seen: state.seenEventIDs)
        guard let event = pool.randomElement(using: &rng) else {
            // Ran out of fresh events this week — wrap the run.
            phase = .weekComplete
            return
        }
        phase = .deciding(event)
    }

    // MARK: - Player actions

    func commit(_ choice: LifeChoice, in event: LifeEvent) {
        guard case .deciding = phase else { return }
        state.seenEventIDs.insert(event.id)
        apply(cash: choice.cashDelta, net: choice.netDelta, vibe: choice.vibeDelta)

        if let payoff = choice.payoff {
            let dueDay = state.day + max(1, payoff.afterDays)
            state.pending[dueDay, default: []].append(payoff)
        }

        phase = .revealing(LifeReveal(
            eyebrow: "YOU CHOSE", title: choice.label, result: choice.result,
            lesson: choice.lesson, verdict: choice.verdict, cashDelta: choice.cashDelta,
            netDelta: choice.netDelta, vibeDelta: choice.vibeDelta, isPayoff: false))
    }

    /// From a reveal → advance to the next day (or end).
    func advance() {
        switch phase {
        case .revealing:
            if state.isCooked { phase = .cooked; return }
            // Only count a new calendar day when we leave an immediate choice;
            // payoffs resolve "within" the day they land, then continue.
            state.day += 1
            state.streak += 1
            state.history.append(state.netWorth)
            drawDay()
        case .cooked, .weekComplete:
            start()
        case .deciding:
            break
        }
    }

    // MARK: - Mutation

    private func apply(cash: Double, net: Double, vibe: Int) {
        state.cash += cash
        state.netWorth += net
        state.vibe = max(0, min(LifeState.vibeMax, state.vibe + vibe))
        lastNetDelta = net
    }
}

// MARK: - Seeded RNG

/// Tiny SplitMix64 so runs are reproducible and we never reach for a
/// wall-clock / global-random source. `randomElement(using:)` takes it by ref.
struct LifeRNG: RandomNumberGenerator {
    private var s: UInt64
    init(seed: UInt64) { s = seed }

    mutating func next() -> UInt64 {
        s &+= 0x9E3779B97F4A7C15
        var z = s
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    /// Advance and hand back a fresh seed for the next run.
    mutating func reseed() -> UInt64 { next() }
}
