All ground truth confirmed. The architecture matches the recon precisely (line numbers drift ~14 lines but every named symbol exists). I now have everything needed to write the implementation spec.

---

# TRUE MANIPULATION: Implementation Spec for All 84 Lessons

## 0. The decisive architectural call

Build **one new graded, losable beat — `.decide(DecisionConfig)`** — routed through the **scoring path**, plus **one reusable renderer** (`DecideBeat` → `StakesCanvas`), driven by a **content-authored `DecisionLibrary`** keyed by lesson id. The 12 flagship bespoke canvases stay as **consequence hosts** (they get a `.decideStage` extension to the context, not a rewrite). We do **not** extend `BespokeCanvasContext`'s drop-in contract for the standalone primitive — the standalone `.decide` beat carries its own richer callback, and only flagship canvases that need an in-canvas losable stage opt into the extra channel.

This is the only design that satisfies all four criteria, because **the scoring path (`answeredCount`/`correctCount`/`recordMiss`/recap) is the only mechanism in the codebase where a wrong action costs something felt.** Engagement gates (explore/guess/bespoke) structurally cannot fail.

---

## 1. Integration spec

> Line numbers below are anchored to **verified live symbols** (the recon's numbers had drifted ~14 lines; I cite the symbol + the live offset I confirmed). Insert relative to the named symbol, not the literal number.

### 1.1 Beat model — `InteractiveLessonEngine.swift`

**A. New case** (after `.interact`, live ~line 48; before `.check`):
```swift
/// True-manipulation beat: commit a prediction, take an action that can be
/// done wrong, run it through real math, eat the felt cost of the gap.
/// GRADED — feeds answeredCount/correctCount, unlike explore/guess/bespoke.
case decide(DecisionConfig)
```

**B. `demandsInput`** (live :104) — add `.decide` to the true-returning list:
```swift
case .predict, .check, .interact, .guess, .explore, .bespoke, .animatedTeach, .decide: return true
```

**C. `build()` emit** (live :225–231, the `hasCanvas → .bespoke else .explore` branch). Insert a **higher-priority** lookup so `.decide` wins when a lesson declares one, and the bespoke/explore fallbacks remain for un-migrated lessons:
```swift
if let cfg = DecisionLibrary.config(for: lesson.id, tier: tier) {
    beats.append(.decide(cfg))
} else if BespokeCanvasRegistry.hasCanvas(for: lesson.id) {
    beats.append(.bespoke(lessonID: lesson.id, eyebrow: ...))
} else {
    beats.append(.explore(ExploreLibrary.challenge(for: exploreVisual)))
}
```
The mandatory-doing guard (live :302) still fires `.explore` as a floor, so no lesson can ship gateless. **Invariant: a lesson with a `DecisionLibrary` entry always emits exactly one `.decide`.**

**D. `isGraded(_:)`** (live :264) — add so a committed decision is never re-served free on revisit/retry:
```swift
if case .decide = beat { return true }
```

### 1.2 Renderer + gate + scoring — `InteractiveLessonView.swift`

**A. New `@State`** (beside `guessCommitted`/`exploreGoalMet`, live :30–32):
```swift
@State private var decideCommitted = false   // prediction locked
@State private var decideResolved  = false   // math ran, cost rendered
@State private var decideWasRight  = false   // for honest CTA color
```

**B. `beatContent` switch** (live :370, alongside `.interact`):
```swift
case .decide(let config):
    DecideBeat(
        config: config, accent: accent, fg: fg, isDark: isDark,
        reduceMotion: reduceMotion,
        onCommit: { withAnimation(EcilyMotion.snap) { decideCommitted = true } },
        onResolve: { outcome in
            withAnimation(EcilyMotion.snap) {
                decideResolved = true
                decideWasRight = outcome.met
            }
            resolveDecision(outcome)   // ← scoring entry, see (D)
        }
    )
```

**C. `bottomButton` gate** (flags live :410, gate ladder :429+). Add `isDecide` flag and a gate branch. **Critical contract: Continue opens on `decideCommitted && decideResolved`, NOT on correctness** — the learner must be allowed to fail and feel it, never blocked until right.
```swift
case .decide: isDecide = true
...
} else if isDecide {
    title   = decideCommitted ? (decideResolved ? "Continue" : "Run it") : "Lock it in"
    enabled = decideResolved          // pass even on a wrong-but-resolved choice
    hint    = decideCommitted ? "See what your choice did" : "Commit a prediction first"
}
```
The CTA verdict color (`ctaAccent`, live ~:470) must read `decideWasRight ? .success : .warning` — **never flash green on a loss.** A resolved loss is honest amber, not a buzzer-red and not a fake win.

**D. New scoring fn `resolveDecision(_:)`** (mirror `checkAnswer`, live :544–578). This is where failure becomes THEIRS:
```swift
private func resolveDecision(_ o: DecisionOutcome) {
    guard !decideResolved else { return }     // idempotent
    answeredCount += 1
    if o.met {
        correctCount += 1
        Haptics.success(); EcilySound.play(.correct)
    } else {
        recordMiss(prompt: o.prompt, picked: o.choiceLabel,
                   correct: o.bestLabel, feltCost: o.feltCostString) // recap entry
        Haptics.error(); EcilySound.play(.incorrect)
    }
}
```
`recordMiss` (live :584) handles only `.check`/`.predict` today — extend its switch to accept a `.decide` payload (the felt-cost string becomes the recap line).

**E. `resetBeatState` (live ~:661) and `resetForRetry` (live ~:980)** — clear `decideCommitted/decideResolved/decideWasRight` or a stale prediction leaks into the next beat. **Machine-checkable: any new gate `@State` must appear in both reset blocks.**

**F. `resetForRetry` firstGraded predicate (live :294)** — add `if case .decide = beats[$0] { return true }` so a committed decision isn't re-handed a free Continue on retry.

### 1.3 The completion/gating contract every new interactive MUST satisfy

| Requirement | Rule |
|---|---|
| **Commit-before-act** | `onCommit` fires exactly once, idempotently (guard with a `reported` flag, per `InteractBeat.onEngaged` house pattern). No midpoint default may be mailed in — commit requires an explicit "Lock it in" tap. |
| **Resolve channel** | `onResolve(DecisionOutcome)` fires exactly once after the real math runs. It carries `{met, feltCostString, choiceLabel, bestLabel, prompt}` — NOT a bare bool. |
| **Gate opens on resolve, not correctness** | `enabled = decideResolved`. Failure must be reachable and survivable; never soft-lock. |
| **Graded** | Resolution MUST bump `answeredCount` and conditionally `correctCount`; a miss MUST append a recap entry. |
| **Honest verdict** | CTA color = win→`.success`, loss→`.warning`. Never green on loss. |
| **Idempotent + cancellable** | All delayed reveal steps go through `ChoreoBag.run(after:)`; `choreo.cancelAll()` on `.onDisappear`. |
| **Reduce-motion** | Every animated flip routes through `EcilyMotion.adapted(_:reduceMotion:)`; `RollingNumber` snaps; `.ecilyImpact` self-degrades to haptic-only. |

### 1.4 House-style token contract (mandatory for every new interactive)

- **Motion:** only `EcilyMotion.*` tokens (`snap` for landings/gate-flips, `fill` for bars, `flow` for stage advance/curve bends). Route flow/cinema through `adapted()`. No raw `.spring()`/`.easeInOut()` at call sites.
- **Impact (the loss sting):** `View.ecilyImpact(trigger:flashColor: EcilyDesign.Colors.error, hapticStyle: .heavy)`. Never hand-roll shake+flash. Flash opacity stays under the 0.35 photosensitivity cap.
- **Haptics:** `EcilyFeel.tick()` per detent while scrubbing the prediction; `.heavy()` at commit; `.error()`/`.warning()` on a costly outcome; `.success()` only on met/beat. Never raw `UIImpactFeedbackGenerator`.
- **Sound:** `EcilySound.play(.coinTick)` under scrub, `.correct` on met, `.incorrect` (soft thud, never a buzzer) on loss. Sound is garnish — muted on Simulator; cost must read with sound AND haptics both absent (color + frozen-prediction-vs-reality carry it).
- **Color/type:** `EcilyDesign.Colors.success/.error/.dangerRed/.gold/.accent`; `EcilyDesign.Fonts.mono` for readouts/eyebrows, `.display` for instructions. The cost delta reads in `.error`. No literal hex at call sites.
- **Chrome:** house every surface in `ExploreCanvasChrome(succeeded:)`; reuse `ValuePill`, `StageInsight`, `SuccessBurst`. **Build a `LossBurst`** (red drain/shrink) as the counterpart — today only success has a flourish, which biases the whole fleet toward "always pretty."
- **Reveal slot:** the committed prediction stays **frozen on screen** next to reality; the gap IS the teaching, rendered via `RollingNumber` + `StageInsight` in the same slot the instruction dissolved from.
- **Determinism:** any randomized event (scam-fires, shock-draws) uses the seeded SplitMix64/`stableHash` pattern, never Swift's randomized `Hasher` — so a failure is attributable to the learner's CHOICE, never luck.
- **Honesty labeling:** approximated models keep "MODELED" / "2026 figures" / "varies by state" tags; the cost is "fake stakes, real feeling," framed so the number isn't read as real-world precision.

---

## 2. The reusable "Stakes" primitive

### 2.1 Data model (`StakesModels.swift`, new file)

```swift
struct DecisionConfig {
    let lessonID: String
    let archetype: StakesArchetype        // selects the engine
    let eyebrow: String                   // "PARK THE YEAR", "READ THE FINE PRINT"
    let predictionPrompt: String
    let predictionOptions: [String]       // committed belief space
    let choiceSpace: ChoiceSpace          // includes LOSABLE choices
    let simulate: (Choice) -> DecisionOutcome   // REAL math closure, never a table
    let teach: (DecisionOutcome) -> String      // predicted-vs-actual gap line
    let honestyNote: String?              // "rates move with the Fed", "varies by state"
}

enum ChoiceSpace {
    case fork([Choice])                   // discrete options (some lose)
    case dial(range: ClosedRange<Double>, format: ValueFormat)  // commit a number
    case allocate([Bucket], total: Double)// split a fixed pot
    case sequence([Round])                // N committed taps (inbox, calendar)
}

struct DecisionOutcome {
    let met: Bool                         // did the choice meet/beat the prediction?
    let predicted: Double
    let actual: Double                    // run by real math
    let feltCost: Double                  // $ or % lost
    let feltCostString: String           // "You lost $62 of buying power"
    let choiceLabel: String
    let bestLabel: String
    let prompt: String
}
```

The `simulate` closure is the contract that **forbids lookup tables**: it must call a real math fn (`compound`, `tax(on:)`, `annuityFV`, `simulate`, `creditScore`, `balance`, `score(forUtilization:)`).

### 2.2 Generic renderer

`DecideBeat` (in `InteractiveLessonView.swift`) is a thin host that owns `ChoreoBag` + reduce-motion and dispatches on `config.archetype` to one of **6 archetype engine views** + 1 escape hatch. Each engine view is a `StakesCanvas` conformer:

```swift
protocol StakesCanvas: View {
    init(config: DecisionConfig, ctx: StakesContext)
}
struct StakesContext {            // the standalone primitive's richer contract
    let accent, fg: Color; let isDark, reduceMotion: Bool
    let onCommit: () -> Void
    let onResolve: (DecisionOutcome) -> Void
}
```

### 2.3 Per-lesson registry

`DecisionLibrary.config(for: lessonID, tier:)` — a content-authored switch returning a `DecisionConfig` per migrated lesson, mirroring `BespokeCanvasRegistry`. **Authored as DATA (numbers + closures), not new engineer-written canvases** — that is how this scales to 84 lessons. A new lesson gets true manipulation by writing a config entry, not a SwiftUI view.

### 2.4 Existing canvases → consequence modes

The 12 flagship canvases stay, but their **anti-pattern is removed**: the `checkStageN` guards that ignore wrong input until correct and then SNAP to the ideal (`TimeMachine:181/275/350`, `Compound:442`, `Utilization:150`, `Snowball:320`) are replaced with **"accept the committed input, compute its real consequence, charge the meter, let the wrong state stand."** For flagship lessons that host an in-canvas losable stage, extend `BespokeCanvasContext` with one optional channel `onDecideResolved: ((DecisionOutcome) -> Void)?` (default `nil`, so the other 11 canvases stay drop-in). Only `TaxBracketCanvas` (tt_01), `CompoundCurveCanvas`, `CreditControlBoardCanvas`, `InterestSnowballCanvas` opt in.

### 2.5 The 6 archetype engines (+ escape hatch)

| Engine | Covers | Losable shape |
|---|---|---|
| **ForkEngine** | choice-fork | discrete pick, ≥1 option loses money/score |
| **DialEngine** | rate-dial | commit a number on a slider, wrong value charges a meter |
| **AllocateEngine** | allocation, budget-tradeoff | split a fixed pot; bad split → shortfall/negative bucket |
| **TimelineEngine** | timeline-compound, spend-now-vs-later | commit a habit/timing → run forward → felt gap to a ghost |
| **WagerEngine** | risk-bet | commit a bet/strategy → real RNG/scenario → bankroll/debt |
| **SequenceEngine** | inbox/calendar/route-under-clock | N committed taps, each can be wrong, hidden-flag math |
| **CustomStakes** (escape hatch) | mm_05 (bandwidth), mm_11 (Monte-Carlo) | bespoke `StakesCanvas` conformer |

These 6 + the 12 retrofitted flagships cover **all 84** with only **2 custom escape-hatch builds** (mm_05 dual-resource, mm_11 gamble-sim).

---

## 3. Archetype taxonomy (mapped from the 84 per-lesson designs)

| Engine | Teaches | Losable mechanic | Math | Lesson ids |
|---|---|---|---|---|
| **ForkEngine** (choice-fork) | a discrete decision has a wrong, costly option | pick the hyped/lazy/wrong instrument | reuse `compound`, `tax(on:)`, fee-debit ledger, amortization | ws_01, ws_02(→Wager), ws_07, bc_09, cz_01, mm_07, cc_01, tt_01, tt_02, tt_03, tt_06, tt_07, ab_01, ab_05, re_01 |
| **DialEngine** (rate-dial) | a number you set has a felt optimum | commit a slider value; off-optimum bleeds a meter | `min(contrib,cap)*match`, APY loop, `score(forUtilization:)`, amortization-with-term-stretch | bc_05, ws_06, cc_03, mm_08, fj_05, ab_03, ab_06, re_03(→Alloc) |
| **AllocateEngine** (allocation / budget-tradeoff) | every dollar has one job; bad split breaks the month | route a fixed pot into buckets; negative bucket / shortfall | sequential-ledger + 50/30/20 + per-bucket rates (reuse `BudgetBuilderCanvas`, `FundShieldCanvas`) | bc_01, bc_02, bc_03★, bc_08, ws_03★, ws_10, cc_02, cc_04, mm_02, mm_09, fj_01, fj_02, tt_08, ab_04, re_05, ir_06, ir_01 |
| **TimelineEngine** (timeline-compound / spend-now-vs-later) | timing/habit compounds; a guess vs reality gap | commit a habit/start-age/timing → run forward vs ghost | `compound`/`annuityFV`/FV-of-series (reuse `TimeMachineCanvas`, `CompoundCurveCanvas`) | bc_06, ws_04★, ws_05, ws_11, mm_03, mm_04, mm_06, cc_05, cc_07, cz_07, fj_03, fj_07, fj_08, ab_02, re_02, re_04, ir_05 |
| **WagerEngine** (risk-bet) | a committed bet meets honest odds/scenario | place a bet/sizing → scripted-or-RNG outcome → bankroll/debt | scripted price arrays, `creditScore`, DTI P&L, seeded RNG | bc_04★, ws_02, ws_09★, mm_01, mm_10, cc_06, cc_09, cc_10, fj_04, fj_06, tt_05, cz_02, cz_03, cz_04, cz_05, cz_06, re_06, ir_02, ir_03 |
| **SequenceEngine** (inbox / calendar / route-clock) | a series of committed verdicts under hidden flags / deadlines | each tap can be wrong; engagement/wrong-route costs money | hidden-flag verdict engine + delayed-clawback timer + amortization calendar | bc_07, bc_10, bc_11, mm_07(→Fork), ab_02 |
| **PolicyMatch** (a SequenceEngine skin) | which net/policy actually pays | tap-to-place peril → wrong target eats the loss | assignment-scoring + payout (ACV vs replacement) | ir_04, ir_06 |
| **CustomStakes** (escape hatch) | bandwidth-as-resource; negative-EV inescapability | forced bad default when attention runs out; bankroll bleeds over 1,000 runs | dual-resource (cash+attention) sim; Monte-Carlo EV | mm_05, mm_11 |

★ = already true-manipulation-shaped; **upgrade in place** (add explicit pre-commit + remove auto-snap), do not rebuild. PolicyMatch is a configuration of SequenceEngine, not a 7th engine.

---

## 4. Reuse map (reuse vs build new)

**Reuse verbatim (confirmed present in repo):**
- `TimeMachineCanvas.compound(years:at:)` (:425) — single-sum compound → TimelineEngine.
- `CompoundCurveCanvas.annuityFV` (:450) + `neededMonthly` inverse → TimelineEngine.
- `TaxBracketCanvas.tax(on:)` (:406) marginal slicing → all Tax Town forks.
- `CreditControlBoardCanvas.creditScore(...)` (:26) → Credit City wagers; the `ScoreTrail` sparkline is the ready-made felt-cost visual.
- `UtilizationDialCanvas.score(forUtilization:)` (:198) → cc_03, ab_03 dials.
- `InterestSnowballCanvas.simulate(extraShares:)` (:338) → cc_05/cc_06/cc_08, re_04, ab_06 amortization.
- `LessonGameModels.balance(startAmount:after:)` (:103) → growth stakes.
- `MarketTimingCanvas` scripted price-array engine → ws_01/ws_02/ws_10, mm_01/mm_08, all Crypto Zone price paths.
- `BudgetBuilderCanvas` sequential-ledger + pocket-routing → all AllocateEngine lessons.
- `FundShieldCanvas` tank+debt+shock-run → bc_02/bc_08, re_03/re_05, all 3 Insurance ExposureSimulator instances.
- `RiskLadderCanvas` tap-to-place + whyNot consequence → ForkEngine + PolicyMatch.
- `ExploreLibrary.challenge/guess` finance-true constants (7% market, FICA 7.65%, Rule of 72) → cost values derive from these, never new magic numbers.
- `RollingNumber`, `EcilyFormat.currency`, `ChoreoBag`, `EcilyMotion.adapted`, `.ecilyImpact`, `Haptics`, `EcilySound`, `ExploreCanvasChrome`, `SuccessBurst` → all house-style.

**Build new (the only genuinely new code):**
1. `DecisionConfig`/`DecisionOutcome`/`ChoiceSpace`/`StakesContext` models — `StakesModels.swift`.
2. `DecideBeat` host + 6 archetype engine views — `StakesCanvas.swift` (+ engines).
3. `DecisionLibrary` registry — `DecisionLibrary.swift`.
4. `LossBurst` flourish (red drain) — counterpart to `SuccessBurst`, in `ExploreCanvasStyle.swift`.
5. **3 reusable Insurance engines** (ExposureSimulator, PolicyMatch, PremiumDial) — they are AllocateEngine/SequenceEngine/DialEngine skins, so mostly config.
6. **2 escape-hatch canvases**: mm_05 dual-resource, mm_11 Monte-Carlo (`GambleSimEngine`).
7. Engine/View wiring from §1 (the `.decide` case, gate branch, `resolveDecision`, resets).
8. Hidden-flag verdict engine + delayed-clawback timer — `SequenceEngine`'s core, shared by bc_07/bc_10/bc_11.

---

## 5. Build / sequencing plan (84 lessons, disjoint file ownership)

**Reference lesson: `bc_01` "PARK THE YEAR" (AllocateEngine).** It's the cleanest first build — pure config, reuses inflation/compound math, no flagship retrofit, exercises the full commit→losable-split→felt-cost loop. Ship it end-to-end (engine wiring + AllocateEngine + DecisionLibrary entry + LossBurst) as the **golden path** the fleet copies.

**Disjoint-ownership rule:** the engine/view files (`InteractiveLessonEngine.swift`, `InteractiveLessonView.swift`) are touched in **Wave 0 only**, by **one owner**, then frozen. After that, every wave adds only **new files** (`DecisionLibrary` entries are appended in **per-world partial files** — `DecisionLibrary+BudgetCity.swift`, etc. — so 10 agents never edit the same file). This is the disjoint-file-ownership lesson from prior Ecily orchestration: a large fleet implements in parallel without build collisions.

| Wave | Scope | Owner count | Files (disjoint) |
|---|---|---|---|
| **0 — Spine** | `.decide` case, `demandsInput`, `build()` emit, `isGraded`, gate branch, `resolveDecision`, resets, `StakesModels`, `DecideBeat`, `LossBurst`, all 6 engine views, `DecisionLibrary` shell + `bc_01` reference | 1 | the 4 shared files + 5 new files. **Build must stay green; merge before Wave 1.** |
| **1 — AllocateEngine** | bc_02/03/08, ws_03/10, cc_02/04, mm_02/09, fj_01/02, tt_08, ab_04, re_05, ir_06 | ~6 | `DecisionLibrary+{world}.swift` partials only |
| **2 — TimelineEngine** | bc_06, ws_04/05/11, mm_03/04/06, cc_05/07, cz_07, fj_03/07/08, ab_02, re_02/04, ir_05 | ~6 | per-world partials |
| **3 — Fork + Dial** | all ForkEngine + DialEngine ids | ~6 | per-world partials |
| **4 — WagerEngine + Sequence/PolicyMatch** | all risk-bet + inbox/calendar/insurance-match ids | ~6 | per-world partials + 3 Insurance engine files |
| **5 — Flagship retrofits** | tt_01, ws_03, ws_04, ws_08, ws_09, cc_02, cc_03, cc_08 — add explicit pre-commit, **remove auto-snap anti-pattern**, opt-in `onDecideResolved` | ~4 | one canvas file per agent (already disjoint) |
| **6 — Escape hatches** | mm_05 dual-resource, mm_11 Monte-Carlo | 2 | 2 new canvas files |
| **7 — State-sensitivity + provenance** | fj_04, tt_07, cc_06, ir_03/ir_06, re_01/02/03/05/06, ab_01/06 | ~3 | a provenance-tagged `StateRateTable.swift` + config edits |

**Build-safety invariants between waves:** Waves 1–7 only append to new per-world files; the 4 shared files are frozen after Wave 0. Each wave compiles independently (a missing `DecisionLibrary` entry simply falls back to `.explore`, so a half-finished wave never breaks the build). Run `xcodebuild` after each agent's PR; a lesson with no config silently uses the old generic path — **graceful degradation, never a broken build.**

---

## 6. Risks & invariants

**Pedagogy/build risks:**
- **Scoring contamination → pass-gate soft-lock.** Accuracy gates completion at `passThreshold=60` (live ~:695). If `.decide` always feeds `correctCount`, a hard losable lesson could push many learners under 60% and block credit. **Decision: a stakes miss bumps `answeredCount` but the lesson's pass credit must NOT require winning the decision** — the felt cost is the recap entry + XP scaling + the haptic/color sting, not a completion block. Keep `.predict`/`.check` as the accuracy spine; `.decide` contributes to accuracy only as a *bonus* signal, never a *floor*. (Otherwise we over-punish, violating "fake stakes, real feeling.")
- **Revisit/retry free-pass.** If `isGraded`/firstGraded aren't updated (§1.1-D, §1.2-F) a committed decision re-renders unanswered with a free Continue — the exact dishonesty the code warns about.
- **Stale state leak.** New `@State` not cleared in BOTH reset blocks leaks a prediction into the next beat.
- **Auto-snap relapse.** A flagship retrofit that leaves any `checkStageN`-snap-to-ideal in place silently re-creates the no-fail illusion.
- **Lookup-table relapse.** Copying GuessConfig's literal `answer` constant instead of wiring `simulate` to a real math fn ships fake manipulation that looks done.
- **`stageCount` mismatch** on retrofitted flagships → progress bar mis-fills (no compile-time check ties them).
- **ChoreoBag race.** A penalty timer firing after `.onDisappear` mutates a dismissed view.

**Machine-checkable invariants (add as test/lint gates):**
1. **Every lesson has ≥1 losable graded beat.** Test: for all 84 ids, `build()` emits exactly one `.decide` OR a retrofitted flagship; assert `DecisionLibrary.config(for:)` non-nil OR the canvas declares `onDecideResolved`.
2. **`.decide` is graded.** Test: a wrong simulated outcome increments `answeredCount`, leaves `correctCount` unchanged, and appends exactly one recap entry.
3. **Gate opens on resolve, not correctness.** Test: a resolved loss yields `enabled == true` and `decideWasRight == false` and CTA color `.warning` (never `.success`).
4. **Reduce-motion path exists.** Lint: every animated mutation in a `StakesCanvas` routes through `adapted()`/`reducedIfNeeded()`; `RollingNumber` snaps; `.ecilyImpact` present (auto-degrades).
5. **No lookup tables.** Lint: each `DecisionConfig.simulate` references one of the whitelisted math fns (`compound`/`tax`/`annuityFV`/`simulate`/`creditScore`/`balance`/`score(forUtilization:)`); flag any config whose outcome is a literal constant.
6. **Reset coverage.** Lint: every new gate `@State` symbol appears in both `resetBeatState` and `resetForRetry`.
7. **Determinism.** Lint: no `.random`/unseeded `Hasher` inside any `StakesCanvas`; only `SplitMix64`/`stableHash`.
8. **Honesty labeling.** Test: state-sensitive lessons (fj_04, tt_07, cc_06, ir_03/06, all Real Estate, ab_01/06) carry a non-nil `honestyNote` sourced from the provenance-tagged `StateRateTable`.

---

**Key files (absolute paths):** `/Users/krishay/Desktop/ecily/ecily/InteractiveLessonEngine.swift` (beat model + emit), `/Users/krishay/Desktop/ecily/ecily/InteractiveLessonView.swift` (render/gate/scoring), `/Users/krishay/Desktop/ecily/ecily/ExploreCanvasStyle.swift` (context + LossBurst), `/Users/krishay/Desktop/ecily/ecily/BespokeCanvasRegistry.swift` (flagship registration). **New files to create:** `StakesModels.swift`, `StakesCanvas.swift`, `DecisionLibrary.swift` (+ per-world partials), `StateRateTable.swift`, `GambleSimEngine.swift`. The single load-bearing wiring fact: **`.decide` must route through `resolveDecision()` touching `answeredCount`/`correctCount`/`recordMiss` — the only path in the codebase where a wrong action costs something felt** (today only `.check`/`.predict` do, and those are lookup-table multiple choice).