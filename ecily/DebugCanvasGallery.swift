//
//  DebugCanvasGallery.swift
//  ecily
//
//  DEBUG-only gallery + hosts for every addressable interactive surface:
//  the 12 bespoke lesson canvases (BespokeCanvasRegistry), the 10 standalone
//  simulators (LessonSimulators*.swift), and the lesson games that are
//  addressable by type via ScenarioLibrary fixtures.
//
//  Launch with `-canvas-gallery` to browse, or `-open-canvas <key>` to jump
//  straight to one (keys below; raw lesson IDs like "ws_05" also work for
//  bespoke canvases).
//

#if DEBUG
import SwiftUI

// MARK: - Catalog

enum DebugCanvasCatalog {

    /// Bespoke flagship canvases — key → lessonID in BespokeCanvasRegistry.
    static let bespoke: [(key: String, lessonID: String, title: String)] = [
        ("timeMachine",        "ws_04", "Time Machine · compound interest"),
        ("marketTiming",       "ws_08", "Market Timing · timing vs DCA"),
        ("paycheckTear",       "tt_04", "Paycheck Tear · FICA deductions"),
        ("creditControlBoard", "cc_02", "Credit Control Board · score factors"),
        ("budgetBuilder",      "bc_03", "Budget Builder · 50/30/20"),
        ("fundShield",         "bc_04", "Fund Shield · emergency fund"),
        ("diversification",    "ws_03", "Diversification · spread the chips"),
        ("compoundCurve",      "ws_05", "Compound Curve · Roth IRA"),
        ("riskLadder",         "ws_09", "Risk Ladder · risk vs reward"),
        ("taxBracket",         "tt_01", "Tax Bracket · marginal brackets"),
        ("utilizationDial",    "cc_03", "Utilization Dial · the 30% rule"),
        ("interestSnowball",   "cc_08", "Interest Snowball · kill the debt"),
    ]

    /// Standalone simulators from LessonSimulators*.swift.
    static let simulators: [(key: String, title: String)] = [
        ("paycheckCalculator", "Paycheck Calculator"),
        ("compoundInterest",   "Compound Interest Simulator"),
        ("creditScoreSim",     "Credit Score Simulator"),
        ("loanAmortization",   "Loan Amortization"),
        ("needsWants",         "Needs vs Wants Activity"),
        ("budgetSlider",       "Budget Slider"),
        ("stockTradeSim",      "Stock Trade Simulator"),
        ("taxCalculator",      "Tax Calculator"),
        ("resumeBuilder",      "Resume Builder"),
        ("mockInterview",      "Mock Interview"),
    ]

    /// Lesson games, hosted with their real challenge fixtures.
    static let games: [(key: String, title: String)] = [
        ("swipeSort",       "Swipe Sort · needs vs wants"),
        ("moneyRace",       "Money Race · account types"),
        ("paycheckDecoder", "Paycheck Decoder · deductions"),
        ("habitCalculator", "Habit Calculator · daily habits"),
        ("tacticSpotter",   "Tactic Spotter · sales tactics"),
        ("budgetBattle",    "Budget Battle"),
        ("cashflowGame",    "Cashflow Game"),
    ]

    /// Resolve a `-open-canvas` key (or raw lesson ID) to a bespoke lesson ID.
    static func bespokeLessonID(for key: String) -> String? {
        if let hit = bespoke.first(where: { $0.key == key }) { return hit.lessonID }
        if BespokeCanvasRegistry.hasCanvas(for: key) { return key }
        return nil
    }
}

// MARK: - Gallery

struct DebugCanvasGallery: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Bespoke Canvases (12)") {
                    ForEach(DebugCanvasCatalog.bespoke, id: \.key) { entry in
                        row(key: entry.key, title: entry.title, detail: entry.lessonID)
                    }
                }
                Section("Simulators (10)") {
                    ForEach(DebugCanvasCatalog.simulators, id: \.key) { entry in
                        row(key: entry.key, title: entry.title, detail: nil)
                    }
                }
                Section("Lesson Games (7)") {
                    ForEach(DebugCanvasCatalog.games, id: \.key) { entry in
                        row(key: entry.key, title: entry.title, detail: nil)
                    }
                }
            }
            .navigationTitle("Canvas Gallery")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func row(key: String, title: String, detail: String?) -> some View {
        NavigationLink {
            DebugCanvasHost(key: key)
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                HStack(spacing: 6) {
                    Text(key)
                    if let detail { Text("· \(detail)") }
                }
                .font(EcilyDesign.Fonts.mono(11, weight: .regular))
                .foregroundColor(.secondary)
            }
            .padding(.vertical, 2)
        }
    }
}

// MARK: - Canvas Host (key resolver)

struct DebugCanvasHost: View {
    let key: String

    var body: some View {
        if let lessonID = DebugCanvasCatalog.bespokeLessonID(for: key) {
            DebugBespokeCanvasHost(lessonID: lessonID)
        } else {
            switch key {
            // Simulators
            case "paycheckCalculator": PaycheckCalculatorView()
            case "compoundInterest":   CompoundInterestView()
            case "creditScoreSim":     CreditScoreSimulatorView()
            case "loanAmortization":   LoanAmortizationView()
            case "needsWants":         NeedsWantsActivityView()
            case "budgetSlider":       BudgetSliderView()
            case "stockTradeSim":      StockTradeSimulatorView()
            case "taxCalculator":      TaxCalculatorView()
            case "resumeBuilder":      ResumeBuilderView()
            case "mockInterview":      MockInterviewView()
            // Games with ScenarioLibrary fixtures
            case "swipeSort":          DebugGameHost(scenarioLessonID: "bc_apartment")
            case "moneyRace":          DebugGameHost(scenarioLessonID: "bc_bank")
            case "paycheckDecoder":    DebugGameHost(scenarioLessonID: "bc_jobcenter")
            case "habitCalculator":    DebugGameHost(scenarioLessonID: "bc_coffeeshop")
            case "tacticSpotter":      DebugGameHost(scenarioLessonID: "bc_mall")
            // Games addressable directly (env-object only)
            case "budgetBattle":       BudgetBattleView()
            case "cashflowGame":       CashflowGameView()
            default:
                DebugHarnessMessage(text: "Unknown canvas key \"\(key)\"")
            }
        }
    }
}

// MARK: - Bespoke Canvas Host

/// Full-screen housing replicating the lesson player's BespokeBeat: eyebrow,
/// stage dots, and the canvas itself with a live BespokeCanvasContext.
struct DebugBespokeCanvasHost: View {
    let lessonID: String
    @Environment(\.colorScheme) private var scheme
    @State private var stagesDone = 0

    private var totalStages: Int { BespokeCanvasRegistry.stageCount(for: lessonID) }

    var body: some View {
        let isDark = scheme == .dark
        let fg: Color = isDark ? .white : Color(hex: "#1A1A1A")
        let accent = EcilyDesign.Colors.gold

        ZStack {
            (isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase)
                .ignoresSafeArea()

            GeometryReader { geo in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Spacer(minLength: 12)

                        Text(BespokeCanvasRegistry.eyebrow(for: lessonID))
                            .font(EcilyDesign.Fonts.display(11, weight: .bold))
                            .tracking(2)
                            .foregroundColor(accent)

                        ExploreStageDots(
                            total: totalStages, current: stagesDone,
                            accent: accent, fg: fg, reduceMotion: false
                        )

                        BespokeCanvasRegistry.view(
                            for: lessonID,
                            context: BespokeCanvasContext(
                                accent: accent, fg: fg, isDark: isDark,
                                reduceMotion: false,
                                onStageComplete: { _ in
                                    withAnimation(EcilyMotion.snap) { stagesDone += 1 }
                                },
                                onAllComplete: {
                                    withAnimation(EcilyMotion.snap) { stagesDone = totalStages }
                                }
                            )
                        )

                        Text(lessonID)
                            .font(EcilyDesign.Fonts.mono(10, weight: .semibold))
                            .foregroundColor(fg.opacity(0.3))

                        Spacer(minLength: 12)
                    }
                    .padding(.horizontal, 20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(minHeight: geo.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }
}

// MARK: - Game Host

/// Hosts a lesson game with its real challenge fixture from ScenarioLibrary.
struct DebugGameHost: View {
    let scenarioLessonID: String
    @State private var result: GameResult? = nil

    var body: some View {
        ZStack {
            EcilyDesign.Colors.void.ignoresSafeArea()

            if let scenario = ScenarioLibrary.scenario(
                for: scenarioLessonID,
                world: Curriculum.worlds.first ?? Curriculum.demoWorld
            ) {
                gameView(for: scenario)
            } else {
                DebugHarnessMessage(text: "No scenario for \"\(scenarioLessonID)\"")
            }

            if let result {
                Text("GAME COMPLETE · SCORE \(result.score)")
                    .font(EcilyDesign.Fonts.mono(12, weight: .black))
                    .tracking(1.5)
                    .foregroundColor(.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(EcilyDesign.Colors.gold))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(.top, 60)
            }
        }
    }

    @ViewBuilder
    private func gameView(for scenario: ScenarioLesson) -> some View {
        switch scenario.challenge {
        case .swipeSort(let c):
            SwipeSortGameView(challenge: c, accentColor: scenario.accentColor) { result = $0 }
        case .moneyRace(let c):
            MoneyRaceGameView(challenge: c, accentColor: scenario.accentColor) { result = $0 }
        case .paycheckDecoder(let c):
            PaycheckDecoderGameView(challenge: c, accentColor: scenario.accentColor) { result = $0 }
        case .habitCalculator(let c):
            HabitCalculatorGameView(challenge: c, accentColor: scenario.accentColor) { result = $0 }
        case .tacticSpotter(let c):
            TacticSpotterGameView(challenge: c, accentColor: scenario.accentColor) { result = $0 }
        case .decision:
            DebugHarnessMessage(
                text: "Decision challenge — open via -open-screen lesson:\(scenarioLessonID)"
            )
        }
    }
}
#endif
