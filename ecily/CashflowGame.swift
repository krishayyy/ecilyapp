//
//  CashflowGame.swift
//  ecily
//
//  "Cashflow: 30 Days" — a consequence-based survival sim.
//  Pick a starting life. Live 30 days. Every choice has tradeoffs you feel.
//  No assumed lifestyle, no math quizzes — just real decisions teens make.
//

import SwiftUI
import Combine

// MARK: - Models

struct CashflowScenario: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let accent: Color
    let startingCash: Double
    let monthlyIncome: Double
    let fixedExpenses: [FixedExpense]   // recurring monthly bills
    let context: String                  // one-line description of life situation

    struct FixedExpense {
        let label: String
        let amount: Double
        let dayOfMonth: Int   // when the bill hits
    }
}

enum EventCategory {
    case bill, opportunity, social, emergency, want, family

    var color: Color {
        switch self {
        case .bill:        return Color(hex: "#C46E6E")
        case .opportunity: return Color(hex: "#5FA88A")
        case .social:      return Color(hex: "#8B94D4")
        case .emergency:   return Color(hex: "#D4795A")
        case .want:        return Color(hex: "#C4A06E")
        case .family:      return Color(hex: "#C47B96")
        }
    }

    var label: String {
        switch self {
        case .bill:        return "BILL"
        case .opportunity: return "OPPORTUNITY"
        case .social:      return "SOCIAL"
        case .emergency:   return "EMERGENCY"
        case .want:        return "TEMPTATION"
        case .family:      return "FAMILY"
        }
    }

    var icon: String {
        switch self {
        case .bill:        return "doc.text.fill"
        case .opportunity: return "arrow.up.right.circle.fill"
        case .social:      return "person.2.fill"
        case .emergency:   return "exclamationmark.triangle.fill"
        case .want:        return "cart.fill"
        case .family:      return "house.fill"
        }
    }
}

struct CashflowEvent: Identifiable {
    let id: String
    let category: EventCategory
    let title: String
    let setup: String
    let choices: [CashflowChoice]
    /// Some events only fire on specific scenario types.
    let scenarioFilter: Set<String>?  // nil = available to all

    var isUniversal: Bool { scenarioFilter == nil }
}

struct CashflowChoice {
    let label: String
    let cashImpact: Double       // change to cash
    let savingsImpact: Double    // change to savings
    let stressDelta: Int         // -3 to +3
    let outcome: String          // shown right after the choice
    let insight: String?         // optional finance lesson tied to this choice
}

// MARK: - Game State

@MainActor
final class CashflowGameState: ObservableObject {
    @Published var scenario: CashflowScenario
    @Published var cash: Double
    @Published var savings: Double = 0
    @Published var stress: Int = 3           // starts at 3/10 (life isn't zero)
    @Published var currentDay: Int = 1
    @Published var totalDays: Int = 30
    @Published var phase: Phase = .event
    @Published var currentEvent: CashflowEvent?
    @Published var lastChoice: CashflowChoice?
    @Published var choiceHistory: [(eventID: String, choiceLabel: String, cash: Double, stress: Int)] = []
    @Published var earnedToday: Double = 0
    @Published var paidToday: Double = 0
    @Published var lastEventID: String? = nil

    enum Phase { case event, outcome, dayEnd, finale }

    init(scenario: CashflowScenario) {
        self.scenario = scenario
        self.cash = scenario.startingCash
        nextEvent()
    }

    // MARK: Day progression

    func chooseOption(_ choice: CashflowChoice) {
        cash += choice.cashImpact
        savings += choice.savingsImpact
        stress = max(0, min(10, stress + choice.stressDelta))
        if choice.cashImpact > 0 { earnedToday += choice.cashImpact }
        if choice.cashImpact < 0 { paidToday += abs(choice.cashImpact) }
        if let event = currentEvent {
            choiceHistory.append((event.id, choice.label, choice.cashImpact, choice.stressDelta))
        }
        lastChoice = choice
        phase = .outcome
    }

    func advance() {
        switch phase {
        case .outcome:
            phase = .dayEnd
        case .dayEnd:
            applyDailyBills()
            applyDailyIncome()
            if currentDay >= totalDays {
                phase = .finale
            } else {
                currentDay += 1
                earnedToday = 0
                paidToday = 0
                nextEvent()
                phase = .event
            }
        default: break
        }
    }

    private func nextEvent() {
        let pool = CashflowEventBank.events.filter { ev in
            // Don't repeat the same event back-to-back
            if ev.id == lastEventID { return false }
            // Filter by scenario
            if let filter = ev.scenarioFilter, !filter.contains(scenario.id) { return false }
            return true
        }
        currentEvent = pool.randomElement()
        lastEventID = currentEvent?.id
    }

    private func applyDailyBills() {
        for bill in scenario.fixedExpenses where bill.dayOfMonth == currentDay {
            cash -= bill.amount
            paidToday += bill.amount
            // If cash goes negative, stress spikes
            if cash < 0 { stress = min(10, stress + 2) }
        }
    }

    private func applyDailyIncome() {
        // Paid weekly (every 7 days). The 30-day game month contains exactly
        // 4 paydays (days 7/14/21/28), so divide by 4 — not the real-world
        // 4.33 weeks/month average, which would silently pay out only 92.4%
        // of the income the scenario promises.
        if currentDay % 7 == 0 {
            let weekly = scenario.monthlyIncome / 4
            cash += weekly
            earnedToday += weekly
        }
    }

    // MARK: Finale calculations

    var finalNetWorth: Double { cash + savings }
    var canHandleEmergency: Bool { savings >= 500 }
    var survived: Bool { cash >= 0 && stress < 10 }

    var verdict: (title: String, body: String, accent: Color) {
        if !survived && stress >= 10 {
            return ("Burned Out",
                    "You ran on stress for 30 days. The money math worked but the life math didn't. Real financial health includes peace of mind.",
                    Color(hex: "#C46E6E"))
        }
        if !survived {
            return ("Underwater",
                    "You ended the month in the red. This is the trap most adults fall into — spending slightly more than they earn. The fix isn't earning more, it's noticing the gap sooner.",
                    Color(hex: "#C46E6E"))
        }
        if savings >= 500 && stress <= 4 {
            return ("Built a Foundation",
                    "Positive cash, low stress, and $\(Int(savings.rounded())) saved. That $\(Int(savings.rounded())) is the difference between a flat tire being annoying vs catastrophic.",
                    Color(hex: "#5FA88A"))
        }
        if savings >= 200 {
            return ("Holding Steady",
                    "You made it through with something left over. Most adults don't have $400 for an emergency. You proved you can.",
                    Color(hex: "#5FA88A"))
        }
        return ("Survived",
                "You made it. Now look at the stress — that's what living paycheck to paycheck actually feels like. The goal next time: build the buffer.",
                Color(hex: "#C4A06E"))
    }
}

// MARK: - Scenario Catalog

enum CashflowScenarioCatalog {
    static let all: [CashflowScenario] = [
        CashflowScenario(
            id: "still_home",
            title: "Still at home",
            subtitle: "$15/hr part-time. Parents cover the basics.",
            icon: "house.fill",
            accent: Color(hex: "#5FA88A"),
            startingCash: 320,
            monthlyIncome: 1200,
            fixedExpenses: [
                .init(label: "Phone bill", amount: 35, dayOfMonth: 5),
                .init(label: "Subscriptions", amount: 18, dayOfMonth: 12)
            ],
            context: "You live with family. Most of what you earn is yours to keep or spend."
        ),
        CashflowScenario(
            id: "splitting_rent",
            title: "Splitting rent with friends",
            subtitle: "$18/hr. Half goes to rent + utilities.",
            icon: "person.2.fill",
            accent: Color(hex: "#8B94D4"),
            startingCash: 220,
            monthlyIncome: 1800,
            fixedExpenses: [
                .init(label: "Rent (your share)", amount: 650, dayOfMonth: 1),
                .init(label: "Utilities", amount: 65, dayOfMonth: 15),
                .init(label: "Phone bill", amount: 35, dayOfMonth: 5),
                .init(label: "Groceries split", amount: 80, dayOfMonth: 10)
            ],
            context: "You share an apartment with two friends. Rent's due the 1st."
        ),
        CashflowScenario(
            id: "on_my_own",
            title: "On my own",
            subtitle: "$2,400/mo full-time. Every bill is yours.",
            icon: "person.fill",
            accent: Color(hex: "#C9A96E"),
            startingCash: 180,
            monthlyIncome: 2400,
            fixedExpenses: [
                .init(label: "Rent", amount: 1100, dayOfMonth: 1),
                .init(label: "Utilities", amount: 110, dayOfMonth: 15),
                .init(label: "Phone bill", amount: 45, dayOfMonth: 5),
                .init(label: "Internet", amount: 60, dayOfMonth: 8),
                .init(label: "Groceries", amount: 200, dayOfMonth: 10)
            ],
            context: "Studio apartment, full-time job, no safety net. Just you."
        ),
        CashflowScenario(
            id: "helping_family",
            title: "Helping out at home",
            subtitle: "$1,800/mo. $300 goes to family.",
            icon: "heart.fill",
            accent: Color(hex: "#C47B96")
,
            startingCash: 260,
            monthlyIncome: 1800,
            fixedExpenses: [
                .init(label: "Family contribution", amount: 300, dayOfMonth: 1),
                .init(label: "Phone bill", amount: 35, dayOfMonth: 5),
                .init(label: "Transit pass", amount: 90, dayOfMonth: 8),
                .init(label: "Groceries (your share)", amount: 120, dayOfMonth: 10)
            ],
            context: "You contribute to the household. The $300 isn't optional — it matters."
        )
    ]
}

// MARK: - Event Bank

enum CashflowEventBank {
    static let events: [CashflowEvent] = [
        // ── Opportunities ───────────────────────────────────
        CashflowEvent(
            id: "ev_overtime",
            category: .opportunity,
            title: "Overtime offered",
            setup: "Your manager asks if you can pick up an extra 6-hour shift this weekend. You're tired but the money's real.",
            choices: [
                CashflowChoice(label: "Take it — put it all in savings", cashImpact: 0, savingsImpact: 90, stressDelta: 1,
                               outcome: "You worked the shift and moved $90 straight to savings before you could spend it.",
                               insight: "Money you don't see, you don't spend. Moving extra income to savings before it touches your account is one of the most reliable wealth-building habits there is."),
                CashflowChoice(label: "Take it — spend half, save half", cashImpact: 45, savingsImpact: 45, stressDelta: 1,
                               outcome: "$45 to cash, $45 to savings. Balanced.",
                               insight: nil),
                CashflowChoice(label: "Pass — you need the rest", cashImpact: 0, savingsImpact: 0, stressDelta: -1,
                               outcome: "Rest matters too. Burnout costs more than $90.",
                               insight: "Rest is part of financial health. You can't make good decisions when you're exhausted.")
            ],
            scenarioFilter: nil
        ),
        CashflowEvent(
            id: "ev_tutoring",
            category: .opportunity,
            title: "Cash side gig",
            setup: "A neighbor needs help tutoring their kid in math. $40 for an hour, cash.",
            choices: [
                CashflowChoice(label: "Do it — straight to savings", cashImpact: 0, savingsImpact: 40, stressDelta: 0,
                               outcome: "Easy $40. Goes into savings.",
                               insight: "Side income that you treat as bonus (not budgeted) is the fastest way to build a cash buffer."),
                CashflowChoice(label: "Do it — keep the cash on hand", cashImpact: 40, savingsImpact: 0, stressDelta: 0,
                               outcome: "$40 in your pocket.",
                               insight: nil),
                CashflowChoice(label: "Too busy this week", cashImpact: 0, savingsImpact: 0, stressDelta: 0,
                               outcome: "You passed. There'll be other gigs.",
                               insight: nil)
            ],
            scenarioFilter: nil
        ),

        // ── Emergencies ─────────────────────────────────────
        CashflowEvent(
            id: "ev_phone_screen",
            category: .emergency,
            title: "Cracked screen",
            setup: "Your phone hit the pavement. Screen's spiderwebbed. Repair quote: $180.",
            choices: [
                CashflowChoice(label: "Fix it now — pay from cash", cashImpact: -180, savingsImpact: 0, stressDelta: 1,
                               outcome: "Painful but done. Cash hit: -$180.",
                               insight: "This is exactly why emergency funds exist. When you don't have one, every surprise becomes a crisis."),
                CashflowChoice(label: "Use savings if you have it", cashImpact: 0, savingsImpact: -180, stressDelta: 0,
                               outcome: "Savings took the hit. That's what they're for.",
                               insight: "An emergency fund's only job is to absorb shocks like this. The pain is real but it doesn't derail you."),
                CashflowChoice(label: "Live with the crack for now", cashImpact: 0, savingsImpact: 0, stressDelta: 2,
                               outcome: "It still works. Sort of. You'll deal with it later.",
                               insight: "Delaying small problems usually makes them bigger. But sometimes 'later' is the only option you have.")
            ],
            scenarioFilter: nil
        ),
        CashflowEvent(
            id: "ev_car_repair",
            category: .emergency,
            title: "Car won't start",
            setup: "Battery's dead and the alternator's going. Mechanic says $320 to fix it right, or you can keep jumping it.",
            choices: [
                CashflowChoice(label: "Fix it right", cashImpact: -320, savingsImpact: 0, stressDelta: 2,
                               outcome: "$320 gone. But the car works.",
                               insight: "Deferring car repair almost always costs more later. The 'right fix' is usually cheaper than three patches."),
                CashflowChoice(label: "Use savings to cover it", cashImpact: 0, savingsImpact: -320, stressDelta: 0,
                               outcome: "Savings absorbed it. No stress hit.",
                               insight: nil),
                CashflowChoice(label: "Keep jumping it", cashImpact: -25, savingsImpact: 0, stressDelta: 1,
                               outcome: "Bought a jumper pack for $25. Problem postponed.",
                               insight: "Some problems can wait. Some can't. Knowing the difference is a financial skill.")
            ],
            scenarioFilter: ["on_my_own", "helping_family", "splitting_rent"]
        ),

        // ── Wants ───────────────────────────────────────────
        CashflowEvent(
            id: "ev_concert",
            category: .want,
            title: "Concert tickets drop",
            setup: "An artist you've waited two years to see is in town next month. Tickets are $120 with fees. They'll sell out today.",
            choices: [
                CashflowChoice(label: "Buy them — worth it", cashImpact: -120, savingsImpact: 0, stressDelta: -1,
                               outcome: "Bought. You earned a moment.",
                               insight: "Spending on experiences isn't financial failure. Spending without intention is."),
                CashflowChoice(label: "Skip it — save the money", cashImpact: 0, savingsImpact: 0, stressDelta: 1,
                               outcome: "You watched it sell out. Stings a little.",
                               insight: "The 'I should save' answer isn't always the right one — but it's worth at least asking the question."),
                CashflowChoice(label: "Wait 24 hours and decide", cashImpact: 0, savingsImpact: 0, stressDelta: 0,
                               outcome: "Sold out before you got back to it. Brain made the call for you.",
                               insight: "The 24-hour rule kills most impulse buys — but it also kills some real opportunities. There's a tradeoff.")
            ],
            scenarioFilter: nil
        ),
        CashflowEvent(
            id: "ev_new_shoes",
            category: .want,
            title: "Drop alert",
            setup: "The shoes you've been watching just dropped. $140. They'll be gone by tonight.",
            choices: [
                CashflowChoice(label: "Get them", cashImpact: -140, savingsImpact: 0, stressDelta: 0,
                               outcome: "Cart, checkout, done.",
                               insight: nil),
                CashflowChoice(label: "Set a 24-hour timer first", cashImpact: 0, savingsImpact: 0, stressDelta: 0,
                               outcome: "By tomorrow you'd forgotten about them.",
                               insight: "Most impulse urges fade within a day. The things you 'have to have' right now rarely matter tomorrow."),
                CashflowChoice(label: "Use Afterpay — 4 payments of $35", cashImpact: -35, savingsImpact: 0, stressDelta: 1,
                               outcome: "Only $35 hits now. But you owe $105 over the next 6 weeks.",
                               insight: "Buy now pay later makes the purchase feel free today and stressful later. The total is the same, the psychology isn't.")
            ],
            scenarioFilter: nil
        ),

        // ── Social ──────────────────────────────────────────
        CashflowEvent(
            id: "ev_dinner_out",
            category: .social,
            title: "Friends going out",
            setup: "Group chat: everyone's getting dinner downtown tonight. Avg cost will be $35-45.",
            choices: [
                CashflowChoice(label: "Go — be present", cashImpact: -40, savingsImpact: 0, stressDelta: -1,
                               outcome: "Good night out. Cash hit: -$40.",
                               insight: "Saying no to social money every time costs you in relationships. Budget for it instead of avoiding it."),
                CashflowChoice(label: "Suggest a cheaper spot", cashImpact: -18, savingsImpact: 0, stressDelta: -1,
                               outcome: "You picked the spot. Everyone agreed. -$18.",
                               insight: "You can usually shape the plan instead of opting out. People follow the person who suggests something specific."),
                CashflowChoice(label: "Pass tonight", cashImpact: 0, savingsImpact: 0, stressDelta: 1,
                               outcome: "FOMO sets in by 9pm.",
                               insight: nil)
            ],
            scenarioFilter: nil
        ),
        CashflowEvent(
            id: "ev_birthday_gift",
            category: .social,
            title: "Birthday gift",
            setup: "Your best friend's birthday is this week. Gift expectations: $30-50ish.",
            choices: [
                CashflowChoice(label: "Get something thoughtful (~$40)", cashImpact: -40, savingsImpact: 0, stressDelta: -1,
                               outcome: "They loved it.",
                               insight: nil),
                CashflowChoice(label: "Make something — costs $8", cashImpact: -8, savingsImpact: 0, stressDelta: 0,
                               outcome: "They actually loved this more.",
                               insight: "The 'I made this for you' tax doesn't exist. Thoughtful beats expensive almost every time."),
                CashflowChoice(label: "Just send a card ($5)", cashImpact: -5, savingsImpact: 0, stressDelta: 1,
                               outcome: "They were happy. You felt weird about it.",
                               insight: nil)
            ],
            scenarioFilter: nil
        ),

        // ── Bills (surprise variations) ─────────────────────
        CashflowEvent(
            id: "ev_subscription_creep",
            category: .bill,
            title: "Subscription audit",
            setup: "You realize you're paying for: Spotify ($12), Hulu ($8), HBO ($15), gym ($30), and a meal kit ($60). Monthly total: $125.",
            choices: [
                CashflowChoice(label: "Cancel the ones you don't use (~$73/mo back)", cashImpact: 0, savingsImpact: 73, stressDelta: -1,
                               outcome: "$73/month back. Goes to savings.",
                               insight: "Subscriptions are the silent killer of teen and young-adult budgets. They auto-renew because cancelling has intentional friction."),
                CashflowChoice(label: "Keep everything — it's fine", cashImpact: -125, savingsImpact: 0, stressDelta: 0,
                               outcome: "$125 hits your card.",
                               insight: "Five $15 subscriptions feel small individually. $75/mo × 12 = $900/year you didn't notice."),
                CashflowChoice(label: "Cancel everything for a month", cashImpact: 0, savingsImpact: 125, stressDelta: 1,
                               outcome: "$125/mo back. You'll resubscribe to what you actually miss.",
                               insight: "Cancel-then-resubscribe-what-you-miss is the cleanest subscription audit method.")
            ],
            scenarioFilter: nil
        ),

        // ── Family-specific events ──────────────────────────
        CashflowEvent(
            id: "ev_family_ask",
            category: .family,
            title: "Family needs more",
            setup: "Mom's car needs $400 for repairs. She's stressed. She didn't ask you directly but you can tell.",
            choices: [
                CashflowChoice(label: "Cover the full $400", cashImpact: -400, savingsImpact: 0, stressDelta: 1,
                               outcome: "You covered it. She cried. You're broke.",
                               insight: "Helping family is a real obligation for many teens. But going broke to help leaves you both worse off — they'll need you again later."),
                CashflowChoice(label: "Offer $150 — what you can spare", cashImpact: -150, savingsImpact: 0, stressDelta: 0,
                               outcome: "You gave what you could. She found the rest.",
                               insight: "Helping within your limit is sustainable. Helping past your limit creates a second emergency — yours."),
                CashflowChoice(label: "Help look for cheaper options", cashImpact: 0, savingsImpact: 0, stressDelta: -1,
                               outcome: "You spent 2 hours on Craigslist. Found a mobile mechanic who charges $230.",
                               insight: "Sometimes the most valuable help isn't money — it's time and problem-solving.")
            ],
            scenarioFilter: ["helping_family", "still_home"]
        ),
        CashflowEvent(
            id: "ev_sibling_school",
            category: .family,
            title: "Sibling needs supplies",
            setup: "Your little sister needs $60 for a school field trip. Your parents are stretched thin.",
            choices: [
                CashflowChoice(label: "Cover it without making a thing of it", cashImpact: -60, savingsImpact: 0, stressDelta: -1,
                               outcome: "Quiet help. The right kind.",
                               insight: nil),
                CashflowChoice(label: "Cover half, let parents do the rest", cashImpact: -30, savingsImpact: 0, stressDelta: 0,
                               outcome: "You did your part.",
                               insight: nil),
                CashflowChoice(label: "Can't this time", cashImpact: 0, savingsImpact: 0, stressDelta: 1,
                               outcome: "You couldn't. You felt it.",
                               insight: "Saying no when you can't is part of money health too. The guilt is real but unavoidable.")
            ],
            scenarioFilter: ["helping_family", "still_home"]
        ),

        // ── Universal moments ───────────────────────────────
        CashflowEvent(
            id: "ev_app_subscription",
            category: .want,
            title: "Free trial ending",
            setup: "That dating/photo/AI app you tried — the free trial ends tomorrow. $14.99/mo if you don't cancel.",
            choices: [
                CashflowChoice(label: "Cancel now", cashImpact: 0, savingsImpact: 0, stressDelta: 0,
                               outcome: "Cancelled. $14.99 saved.",
                               insight: "Free trials only work as a business model because most people forget to cancel. Set a reminder when you start one."),
                CashflowChoice(label: "Keep it — you might use it", cashImpact: -15, savingsImpact: 0, stressDelta: 0,
                               outcome: "Card charged $14.99.",
                               insight: nil),
                CashflowChoice(label: "Forget about it", cashImpact: -15, savingsImpact: 0, stressDelta: 1,
                               outcome: "You see the charge a week later. Refund? Nope.",
                               insight: "Auto-renew + forgetfulness = how SaaS companies make billions.")
            ],
            scenarioFilter: nil
        ),
        CashflowEvent(
            id: "ev_payday_choice",
            category: .opportunity,
            title: "Payday lands",
            setup: "Your paycheck just hit. Bigger than usual — you worked extra hours. What hits first?",
            choices: [
                CashflowChoice(label: "Auto-transfer 20% to savings immediately", cashImpact: 0, savingsImpact: 100, stressDelta: -1,
                               outcome: "$100 to savings before anything else.",
                               insight: "Pay yourself first. The money you save before you see it is the only money that consistently stays saved."),
                CashflowChoice(label: "Pay bills first, save what's left", cashImpact: 0, savingsImpact: 30, stressDelta: 0,
                               outcome: "Bills paid. $30 left over to save.",
                               insight: "Saving 'what's left' usually means saving very little. The amount that's 'left over' is whatever you didn't spend."),
                CashflowChoice(label: "Spend a little — you earned it", cashImpact: -60, savingsImpact: 0, stressDelta: -1,
                               outcome: "Treat yourself purchase made. Felt good.",
                               insight: nil)
            ],
            scenarioFilter: nil
        )
    ]
}

// MARK: - Main Entry Point

struct CashflowGameView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var phase: OuterPhase = .picker
    @State private var selectedScenario: CashflowScenario?
    @State private var gameState: CashflowGameState?
    @State private var rewardGranted = false

    private var isDark: Bool { colorScheme == .dark }

    enum OuterPhase {
        case picker, playing
    }

    var body: some View {
        ZStack {
            (isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase)
                .ignoresSafeArea()

            switch phase {
            case .picker:
                ScenarioPickerView(
                    onPick: { scenario in
                        let state = CashflowGameState(scenario: scenario)
                        selectedScenario = scenario
                        gameState = state
                        withAnimation(.spring(response: 0.55, dampingFraction: 0.85)) {
                            phase = .playing
                        }
                    },
                    onDismiss: { dismiss() }
                )
                .transition(.opacity)
            case .playing:
                if let state = gameState {
                    CashflowPlayView(
                        state: state,
                        onQuit: {
                            withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                                phase = .picker
                            }
                        },
                        onFinish: { netWorth, savings, stress in
                            grantReward(netWorth: netWorth, savings: savings, stress: stress)
                            dismiss()
                        }
                    )
                    .onDisappear {
                        // Save reward if player finished the month and swipes away
                        if state.phase == .finale {
                            grantReward(netWorth: state.finalNetWorth, savings: state.savings, stress: state.stress)
                        }
                    }
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.96)),
                        removal: .opacity
                    ))
                }
            }
        }
    }

    private func grantReward(netWorth: Double, savings: Double, stress: Int) {
        guard !rewardGranted, var u = userVM.user else { return }
        rewardGranted = true
        let baseXP = 75
        let bonusXP = savings >= 500 ? 50 : savings >= 200 ? 25 : 0
        let stressPenalty = stress >= 9 ? -15 : 0
        let baseCoins = 50
        let bonusCoins = savings >= 500 ? 35 : savings >= 200 ? 15 : 0
        u.xp += baseXP + bonusXP + stressPenalty
        u.ecilyCoins += baseCoins + bonusCoins
        u.level = max(1, u.xp / AppConstants.xpPerLevel + 1)
        Task { await userVM.saveUser(u) }
    }
}

// MARK: - Scenario Picker

private struct ScenarioPickerView: View {
    let onPick: (CashflowScenario) -> Void
    let onDismiss: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                            .font(EcilyDesign.Fonts.sans(14, weight: .bold))
                            .foregroundColor(textSecondary)
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04)))
                    }
                    .accessibilityLabel("Close game")
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                VStack(alignment: .leading, spacing: 10) {
                    Text("CASHFLOW")
                        .font(EcilyDesign.Fonts.display(12, weight: .black))
                        .tracking(3)
                        .foregroundColor(EcilyDesign.Colors.gold)
                    Text("30 Days")
                        .font(EcilyDesign.Fonts.display(44, weight: .black))
                        .foregroundColor(textPrimary)
                        .tracking(-1)
                    Text("Pick the life that's closest to yours. Live through a month. Every choice matters.")
                        .font(EcilyDesign.Fonts.body(15))
                        .foregroundColor(textSecondary)
                        .lineSpacing(3)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 32)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)

                VStack(spacing: 14) {
                    ForEach(Array(CashflowScenarioCatalog.all.enumerated()), id: \.element.id) { idx, scenario in
                        ScenarioCard(scenario: scenario, isDark: isDark, onTap: { onPick(scenario) })
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 24)
                            .animation(.spring(response: 0.55, dampingFraction: 0.82).delay(Double(idx) * 0.08),
                                       value: appeared)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .onAppear { appeared = true }
    }
}

private struct ScenarioCard: View {
    let scenario: CashflowScenario
    let isDark: Bool
    let onTap: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            onTap()
        }) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(scenario.accent.opacity(isDark ? 0.18 : 0.14))
                        .frame(width: 60, height: 60)
                    Image(systemName: scenario.icon)
                        .font(EcilyDesign.Fonts.sans(24, weight: .semibold))
                        .foregroundColor(scenario.accent)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(scenario.title)
                        .font(EcilyDesign.Fonts.display(17, weight: .bold))
                        .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                    Text(scenario.subtitle)
                        .font(EcilyDesign.Fonts.body(13))
                        .foregroundColor(isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.55))
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(EcilyDesign.Fonts.sans(13, weight: .bold))
                    .foregroundColor(scenario.accent.opacity(0.55))
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isDark ? Color.white.opacity(0.04) : Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(scenario.accent.opacity(isDark ? 0.20 : 0.16), lineWidth: 1)
                    )
                    .shadow(color: scenario.accent.opacity(isDark ? 0.10 : 0.08), radius: 16, y: 6)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(scenario.title). \(scenario.subtitle)")
        .accessibilityHint("Starts your 30 days with this life. \(scenario.context)")
        .accessibilityInputLabels([scenario.title])
    }
}

// MARK: - Play View

private struct CashflowPlayView: View {
    @ObservedObject var state: CashflowGameState
    let onQuit: () -> Void
    let onFinish: (_ netWorth: Double, _ savings: Double, _ stress: Int) -> Void
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }
    private var bg: Color    { isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase }
    private var cardBg: Color { isDark ? Color.white.opacity(0.04) : Color.white }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }

    var body: some View {
        ZStack {
            bg.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar — quit + day counter + stat bars
                topBar
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 16)

                // Calendar strip
                calendarStrip
                    .padding(.bottom, 18)

                // Stat row
                statRow
                    .padding(.horizontal, 20)
                    .padding(.bottom, 22)

                // Content area
                ScrollView(showsIndicators: false) {
                    Group {
                        switch state.phase {
                        case .event:    eventCard
                        case .outcome:  outcomeCard
                        case .dayEnd:   dayEndCard
                        case .finale:   finaleCard
                        }
                    }
                    .id(state.currentDay * 10 + phaseOrdinal)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .trailing)),
                        removal:   .opacity.combined(with: .move(edge: .leading))
                    ))
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: state.phase)
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: state.currentDay)
        // VoiceOver: the game advances through phases on card swaps, so each
        // transition gets announced — focus doesn't follow the new card on its own.
        .onChange(of: state.phase) { _, newPhase in
            announcePhase(newPhase)
        }
    }

    // MARK: VoiceOver announcements

    private func announcePhase(_ phase: CashflowGameState.Phase) {
        switch phase {
        case .event:
            guard let event = state.currentEvent else { return }
            UIAccessibility.post(
                notification: .announcement,
                argument: "Day \(state.currentDay). \(event.category.label.capitalized): \(event.title). \(event.setup)"
            )
        case .outcome:
            guard let choice = state.lastChoice else { return }
            var parts = [choice.outcome, spokenImpacts(choice)]
            if let insight = choice.insight {
                parts.append("Why this matters: \(insight)")
            }
            UIAccessibility.post(notification: .announcement, argument: parts.joined(separator: " "))
        case .dayEnd:
            UIAccessibility.post(
                notification: .announcement,
                argument: "End of day \(state.currentDay). Earned $\(Int(state.earnedToday.rounded())), paid out $\(Int(state.paidToday.rounded())). Cash \(spokenDollars(state.cash))."
            )
        case .finale:
            let v = state.verdict
            UIAccessibility.post(
                notification: .announcement,
                argument: "Month complete. \(v.title). Cash \(spokenDollars(state.cash)), savings $\(Int(state.savings.rounded())), stress \(state.stress) out of 10."
            )
        }
    }

    private func spokenImpacts(_ choice: CashflowChoice) -> String {
        var parts: [String] = []
        if choice.cashImpact != 0 {
            parts.append("Cash \(choice.cashImpact > 0 ? "plus" : "minus") $\(Int(abs(choice.cashImpact)))")
        }
        if choice.savingsImpact != 0 {
            parts.append("Savings \(choice.savingsImpact > 0 ? "plus" : "minus") $\(Int(abs(choice.savingsImpact)))")
        }
        if choice.stressDelta != 0 {
            parts.append("Stress \(choice.stressDelta > 0 ? "up" : "down") \(abs(choice.stressDelta))")
        }
        return parts.isEmpty ? "No change to your money." : parts.joined(separator: ". ") + "."
    }

    private func spokenDollars(_ value: Double) -> String {
        let v = Int(value.rounded())
        return v < 0 ? "minus $\(abs(v))" : "$\(v)"
    }

    private var phaseOrdinal: Int {
        switch state.phase {
        case .event:   return 0
        case .outcome: return 1
        case .dayEnd:  return 2
        case .finale:  return 3
        }
    }

    // MARK: Top bar

    private var topBar: some View {
        HStack(alignment: .center, spacing: 12) {
            Button(action: onQuit) {
                Image(systemName: "xmark")
                    .font(EcilyDesign.Fonts.sans(13, weight: .bold))
                    .foregroundColor(textSecondary)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04)))
            }
            .accessibilityLabel("Quit game")
            .accessibilityHint("Ends the month early. Your progress isn't saved.")
            Spacer()
            VStack(spacing: 1) {
                Text("DAY")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .tracking(2)
                    .foregroundColor(textSecondary)
                Text("\(state.currentDay) of \(state.totalDays)")
                    .font(EcilyDesign.Fonts.display(17, weight: .black))
                    .foregroundColor(textPrimary)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Day")
            .accessibilityValue("\(state.currentDay) of \(state.totalDays)")
            Spacer()
            VStack(spacing: 1) {
                Text(state.scenario.title.uppercased())
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .tracking(1.5)
                    .foregroundColor(state.scenario.accent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(width: 110)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Your life")
            .accessibilityValue(state.scenario.title)
        }
    }

    // MARK: Calendar strip

    private var calendarStrip: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(1...state.totalDays, id: \.self) { day in
                        ZStack {
                            Circle()
                                .fill(dayColor(day))
                                .frame(width: day == state.currentDay ? 22 : 8,
                                       height: day == state.currentDay ? 22 : 8)
                            if day == state.currentDay {
                                Text("\(day)")
                                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                                    .foregroundColor(.white)
                            }
                        }
                        .id(day)
                        .animation(.spring(response: 0.5, dampingFraction: 0.78), value: state.currentDay)
                    }
                }
                .padding(.horizontal, 20)
            }
            .onChange(of: state.currentDay) { _, newDay in
                withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) {
                    proxy.scrollTo(newDay, anchor: .center)
                }
            }
        }
        // Decorative: the dot strip repeats what the day counter already says.
        .accessibilityHidden(true)
    }

    private func dayColor(_ day: Int) -> Color {
        if day == state.currentDay { return state.scenario.accent }
        if day < state.currentDay  { return state.scenario.accent.opacity(0.30) }
        return isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.08)
    }

    // MARK: Stat row

    private var statRow: some View {
        HStack(spacing: 10) {
            statPill(label: "CASH",
                     value: "$\(Int(state.cash.rounded()))",
                     color: state.cash < 0 ? EcilyDesign.Colors.error
                          : state.cash < 100 ? EcilyDesign.Colors.warning
                          : EcilyDesign.Colors.success,
                     icon: "dollarsign.circle.fill",
                     spokenValue: spokenDollars(state.cash))
            statPill(label: "SAVED",
                     value: "$\(Int(state.savings.rounded()))",
                     color: EcilyDesign.Colors.gold,
                     icon: "lock.fill",
                     spokenValue: "$\(Int(state.savings.rounded()))")
            stressPill
        }
    }

    private func statPill(label: String, value: String, color: Color, icon: String, spokenValue: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(EcilyDesign.Fonts.sans(9, weight: .bold))
                    .foregroundColor(color.opacity(0.8))
                Text(label)
                    .font(EcilyDesign.Fonts.display(9, weight: .black))
                    .tracking(1.4)
                    .foregroundColor(textSecondary)
            }
            Text(value)
                .font(EcilyDesign.Fonts.display(18, weight: .black))
                .foregroundColor(color)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.4, dampingFraction: 0.78), value: value)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(cardBg)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.15), lineWidth: 1))
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label.capitalized)
        .accessibilityValue(spokenValue ?? value)
    }

    private var stressPill: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: "waveform.path.ecg")
                    .font(EcilyDesign.Fonts.sans(9, weight: .bold))
                    .foregroundColor(stressColor.opacity(0.8))
                Text("STRESS")
                    .font(EcilyDesign.Fonts.display(9, weight: .black))
                    .tracking(1.4)
                    .foregroundColor(textSecondary)
            }
            HStack(spacing: 2) {
                ForEach(0..<10, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(i < state.stress ? stressColor : (isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.08)))
                        .frame(width: 4, height: 14)
                        .animation(.spring(response: 0.3, dampingFraction: 0.75).delay(Double(i) * 0.02),
                                   value: state.stress)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(cardBg)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(stressColor.opacity(0.15), lineWidth: 1))
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Stress")
        .accessibilityValue("\(state.stress) out of 10")
    }

    private var stressColor: Color {
        if state.stress >= 8 { return EcilyDesign.Colors.error }
        if state.stress >= 5 { return EcilyDesign.Colors.warning }
        return EcilyDesign.Colors.success
    }

    // MARK: Event card

    @ViewBuilder
    private var eventCard: some View {
        if let event = state.currentEvent {
            VStack(spacing: 0) {
                // Category badge
                HStack(spacing: 6) {
                    Image(systemName: event.category.icon)
                        .font(EcilyDesign.Fonts.sans(10, weight: .black))
                    Text(event.category.label)
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .tracking(1.5)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Capsule().fill(event.category.color))
                .padding(.top, 16)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(event.category.label.capitalized) event")

                Text(event.title)
                    .font(EcilyDesign.Fonts.display(26, weight: .black))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.top, 14)
                    .accessibilityAddTraits(.isHeader)

                Text(event.setup)
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 24)
                    .padding(.top, 10)
                    .padding(.bottom, 20)

                VStack(spacing: 10) {
                    ForEach(Array(event.choices.enumerated()), id: \.offset) { _, choice in
                        Button(action: {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.82)) {
                                state.chooseOption(choice)
                            }
                        }) {
                            HStack {
                                Text(choice.label)
                                    .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                                    .foregroundColor(textPrimary)
                                    .multilineTextAlignment(.leading)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Image(systemName: "arrow.right")
                                    .font(EcilyDesign.Fonts.sans(12, weight: .bold))
                                    .foregroundColor(event.category.color.opacity(0.7))
                            }
                            .padding(.vertical, 14)
                            .padding(.horizontal, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(cardBg)
                                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(event.category.color.opacity(0.2), lineWidth: 1))
                            )
                        }
                        .buttonStyle(PressableButtonStyle())
                        .accessibilityHint("Locks in your choice for day \(state.currentDay)")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(cardBg)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(event.category.color.opacity(0.15), lineWidth: 1)
                    )
                    .shadow(color: event.category.color.opacity(0.10), radius: 24, y: 8)
            )
        }
    }

    // MARK: Outcome card

    @ViewBuilder
    private var outcomeCard: some View {
        if let choice = state.lastChoice {
            VStack(spacing: 14) {
                let positive = (choice.cashImpact + choice.savingsImpact) >= 0 && choice.stressDelta <= 0
                ZStack {
                    Circle()
                        .fill((positive ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning).opacity(0.15))
                        .frame(width: 70, height: 70)
                    Image(systemName: positive ? "checkmark" : "info.circle.fill")
                        .font(EcilyDesign.Fonts.sans(30, weight: .black))
                        .foregroundColor(positive ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning)
                }
                .padding(.top, 22)
                .accessibilityHidden(true)

                Text(choice.outcome)
                    .font(EcilyDesign.Fonts.display(19, weight: .bold))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 24)

                // Impact chips
                HStack(spacing: 8) {
                    if choice.cashImpact != 0 {
                        impactChip(label: choice.cashImpact > 0 ? "+$\(Int(choice.cashImpact))" : "-$\(Int(abs(choice.cashImpact)))",
                                   color: choice.cashImpact > 0 ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
                    }
                    if choice.savingsImpact != 0 {
                        impactChip(label: "Savings \(choice.savingsImpact > 0 ? "+" : "")$\(Int(choice.savingsImpact))",
                                   color: EcilyDesign.Colors.gold)
                    }
                    if choice.stressDelta != 0 {
                        impactChip(label: "Stress \(choice.stressDelta > 0 ? "+" : "")\(choice.stressDelta)",
                                   color: choice.stressDelta > 0 ? EcilyDesign.Colors.error : EcilyDesign.Colors.success)
                    }
                }
                .padding(.top, 6)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("What it cost you")
                .accessibilityValue(spokenImpacts(choice))

                if let insight = choice.insight {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Image(systemName: "lightbulb.fill")
                                .font(EcilyDesign.Fonts.sans(11, weight: .bold))
                                .foregroundColor(EcilyDesign.Colors.gold)
                            Text("WHY THIS MATTERS")
                                .font(EcilyDesign.Fonts.display(10, weight: .black))
                                .tracking(1.5)
                                .foregroundColor(EcilyDesign.Colors.gold)
                        }
                        Text(insight)
                            .font(EcilyDesign.Fonts.body(13))
                            .foregroundColor(textSecondary)
                            .lineSpacing(3)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(EcilyDesign.Colors.gold.opacity(0.08))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(EcilyDesign.Colors.gold.opacity(0.20), lineWidth: 1))
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .accessibilityElement(children: .combine)
                }

                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.82)) {
                        state.advance()
                    }
                }) {
                    Text("Continue")
                        .font(EcilyDesign.Fonts.body(16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(state.scenario.accent)
                        )
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 20)
            }
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(cardBg)
                    .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(state.scenario.accent.opacity(0.15), lineWidth: 1))
            )
        }
    }

    private func impactChip(label: String, color: Color) -> some View {
        Text(label)
            .font(EcilyDesign.Fonts.display(13, weight: .black))
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(color.opacity(0.12)))
    }

    // MARK: Day-end card

    private var dayEndCard: some View {
        VStack(spacing: 12) {
            Text("END OF DAY \(state.currentDay)")
                .font(EcilyDesign.Fonts.display(11, weight: .black))
                .tracking(2)
                .foregroundColor(textSecondary)
                .padding(.top, 22)

            HStack(spacing: 24) {
                VStack(spacing: 4) {
                    Text("EARNED")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .tracking(1.2)
                        .foregroundColor(textSecondary)
                    Text("+$\(Int(state.earnedToday.rounded()))")
                        .font(EcilyDesign.Fonts.display(22, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.success)
                }
                Rectangle().fill(textSecondary.opacity(0.2)).frame(width: 1, height: 30)
                VStack(spacing: 4) {
                    Text("PAID OUT")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .tracking(1.2)
                        .foregroundColor(textSecondary)
                    Text("-$\(Int(state.paidToday.rounded()))")
                        .font(EcilyDesign.Fonts.display(22, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.error)
                }
            }
            .padding(.top, 4)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Day \(state.currentDay) totals")
            .accessibilityValue("Earned $\(Int(state.earnedToday.rounded())), paid out $\(Int(state.paidToday.rounded()))")

            Text(dayMessage)
                .font(EcilyDesign.Fonts.body(13))
                .foregroundColor(textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.horizontal, 28)
                .padding(.top, 14)

            Button(action: {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation(.spring(response: 0.55, dampingFraction: 0.85)) {
                    state.advance()
                }
            }) {
                Text(state.currentDay >= state.totalDays ? "See How You Did" : "Next Day →")
                    .font(EcilyDesign.Fonts.body(16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(RoundedRectangle(cornerRadius: 14).fill(state.scenario.accent))
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 22)
        }
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(cardBg)
                .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(state.scenario.accent.opacity(0.15), lineWidth: 1))
        )
    }

    private var dayMessage: String {
        if state.cash < 0 {
            return "Cash went negative. This is what overdraft fees look like in real life."
        }
        if state.stress >= 8 {
            return "Stress is high. You're in survival mode — not where good decisions live."
        }
        if state.currentDay % 7 == 0 {
            return "Payday landed. The choices you make right now matter most."
        }
        return ""
    }

    // MARK: Finale

    private var finaleCard: some View {
        let v = state.verdict
        return VStack(spacing: 14) {
            Text("MONTH COMPLETE")
                .font(EcilyDesign.Fonts.display(11, weight: .black))
                .tracking(2.4)
                .foregroundColor(textSecondary)
                .padding(.top, 28)

            Text(v.title)
                .font(EcilyDesign.Fonts.display(38, weight: .black))
                .foregroundColor(v.accent)
                .tracking(-0.5)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .accessibilityAddTraits(.isHeader)

            Text(v.body)
                .font(EcilyDesign.Fonts.body(15))
                .foregroundColor(textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 28)
                .padding(.top, 8)

            // Final stats grid
            VStack(spacing: 10) {
                finalStat(label: "Cash left", value: "$\(Int(state.cash.rounded()))",
                          color: state.cash >= 0 ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
                finalStat(label: "Savings built", value: "$\(Int(state.savings.rounded()))",
                          color: EcilyDesign.Colors.gold)
                finalStat(label: "Final stress", value: "\(state.stress)/10",
                          color: stressColor)
                finalStat(label: "Net worth", value: "$\(Int(state.finalNetWorth.rounded()))",
                          color: state.finalNetWorth >= 0 ? state.scenario.accent : EcilyDesign.Colors.error)
            }
            .padding(.horizontal, 24)
            .padding(.top, 18)

            // Could you handle a $500 emergency?
            HStack(spacing: 8) {
                Image(systemName: state.canHandleEmergency ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                    .font(EcilyDesign.Fonts.sans(14, weight: .bold))
                Text(state.canHandleEmergency
                     ? "You could handle a $500 emergency."
                     : "You couldn't handle a $500 emergency.")
                    .font(EcilyDesign.Fonts.body(13, weight: .semibold))
            }
            .foregroundColor(state.canHandleEmergency ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                Capsule().fill((state.canHandleEmergency ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning).opacity(0.10))
            )
            .padding(.top, 16)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(state.canHandleEmergency
                                ? "You could handle a $500 emergency."
                                : "You couldn't handle a $500 emergency.")

            Button(action: {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                onFinish(state.finalNetWorth, state.savings, state.stress)
            }) {
                Text("Done")
                    .font(EcilyDesign.Fonts.body(16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(RoundedRectangle(cornerRadius: 14).fill(v.accent))
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 24)
        }
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(cardBg)
                .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(v.accent.opacity(0.20), lineWidth: 1))
                .shadow(color: v.accent.opacity(0.10), radius: 24, y: 8)
        )
    }

    private func finalStat(label: String, value: String, color: Color) -> some View {
        HStack {
            Text(label)
                .font(EcilyDesign.Fonts.body(14))
                .foregroundColor(textSecondary)
            Spacer()
            Text(value)
                .font(EcilyDesign.Fonts.display(18, weight: .black))
                .foregroundColor(color)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isDark ? Color.white.opacity(0.04) : Color.black.opacity(0.03))
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(value)
    }
}
