# Ecily — Learning Content Report Card
_Audit method: 4 dimensions x 1 specialist grader each, evidence-first, read-only. Calibration: 10 = ship-to-millions, 7 = solid beta, 5 = functional prototype, 3 = broken in places. Audited June 2026 against the shipped 78-lesson curriculum (10 worlds), the 190-question quiz bank, the slide-engine graded layer, QuickPractice, JumpStartStandards, and StatePFLData._

## Overall: 5.6 / 10 — strong lessons on a rotting fact layer

The authored curriculum (lessons, stories, age tiers, misconception targeting) is beta-to-ship quality. What drags the grade down is everything *around* it: a standards engine that contradicts the shipped curriculum, a secondary graded layer that never got the quiz bank's fact-check pass, zero retention architecture, and a 50-state fact file the AI coach recites verbatim that is one to two annual cycles stale with a dozen outright falsehoods.

| Dimension | Score |
|---|---|
| Curriculum Structure & Coverage | 6.5 |
| Content Accuracy | 6.0 |
| Pedagogy & Learning Design | 6.5 |
| State Data Currency | 3.0 |

---

## 1. CURRICULUM STRUCTURE & COVERAGE — Score: 6.5/10

**Verdict:** The lesson content is unusually good — 78 lessons, every one with three genuinely distinct age tiers (13-14 / 15-16 / 17+), accurate US-specific coverage (FAFSA, gig taxes, BNPL, consumer rights) that beats most adult PFL products. But the Jump$tart standards layer the app runs compliance on is stale in the rare direction of *under-claiming*: ~15 lessons were built to close its declared gaps and never wired in.

**Top issues:**
- [SEVERITY: high] [EFFORT: M] [JumpStartStandards.swift:1183, 903, 1556-1561, 71-75] Standards mapping is ~15 lessons stale: MR-4 says "No life insurance content exists" while ir_05 "Life Insurance Basics" ships; IV-2 demands a bonds lesson that exists as ws_11; `insurance_risk` and `adulting_basics` are missing from `JSWorldMappings`; `managingRisk.ecilyWorlds` omits the insurance world. Mastery tracking, compliance reports, and the AI coach's standards awareness all run on this dead data — a student completing all six Insurance lessons gets credit for one standard.
- [SEVERITY: med] [EFFORT: S] [World.swift:447-468, 281-315; JumpStartStandards.swift:87] Capstone inversions (Bonds *after* Wall Street's final challenge; Budget Challenge with two lessons after it) and `.mastered` requires passing a challenge that only 3 of 10 worlds have — mastery is structurally unreachable for most standards.
- [SEVERITY: med] [EFFORT: S] [WorldsView.swift:97; World.swift:725; GroqService.swift:194] Personalized `recommendedWorldOrder` is generated at onboarding but the Worlds map renders fixed order for everyone, and `unlockLevel` is never enforced. Every 13-year-old sees Investing as world #2 and First Job (unlock level 1) fifth.
- [SEVERITY: med] [EFFORT: S] [LessonQuizBank.swift:27,29; LessonSlideEngine.swift:613,620] Phantom lessons fj_08 and cz_07 (crypto taxes) have quizzes and slides but were cut from World.swift — Crypto Zone teaches tax-loss harvesting (cz_06) with no crypto-tax lesson. PRODUCT.md still says "8 worlds, 5-8 lessons" vs the actual 10 / 5-11.
- [SEVERITY: med] [EFFORT: M] Teen-specific holes: no P2P payment-scam lesson (Venmo/Cash App — the #1 money rail teens use), no gambling/sports-betting lesson, no first-car lesson, and co-signing — an invariant concept in the app's own CD-3 standard — is taught nowhere.

**What's already good:** Three-tier age content on all 78 lessons with real reframing, not dumbed-down copy ("every loan works this way — the sticker is never the cost" for 13-year-olds). `FinancialFacts` as a single source of truth for IRS figures. Tax Town's W-4 → W-2 → FICA → filing arc is in correct dependency order. The standards file's *architecture* (invariant concepts vs variable aspects, mastery ladder, gap analysis) is more sophisticated than most commercial curricula — the data rotted, not the design.

**Score rationale:** Content alone ~7.5-8; structure metadata alone ~4. **Highest-leverage change: re-sync JumpStartStandards.swift to the shipped 78 lessons — one file, no new content, and it unbreaks compliance reporting, mastery tracking, and the coach's standards awareness simultaneously.**

---

## 2. CONTENT ACCURACY — Score: 6/10

**Verdict:** The 190-question quiz bank is impressively rigorous — every recomputable multi-step answer checks out (mortgage amortization, FICA, DTI, compound interest), and year-sensitive figures are mostly hedged ("around $7,000–$7,500 — check IRS.gov"). But the secondary graded layers (LessonSlideEngine reflections, QuickPractice) never got that fact-check pass: 4 outright-wrong graded answers shipped, plus 9 misleading explanations and 3 cross-surface contradictions where the app grades opposite answers correct on the same concept.

**Errors found (21 total across ~250 graded items):**

WRONG (4) — all in the LessonSlideEngine reflection layer:
- [LessonSlideEngine.swift:846-849] tt_02 quizzes "claiming 1 allowance" on the W-4 — allowances were abolished in 2020, which the app's own tt_02_q2 correctly teaches.
- [LessonSlideEngine.swift:862-865] tt_07 grades "TX→CA on $60k costs $4,000-8,000/yr more" — actual CA tax ≈ $1,900-2,400; 2-4x inflated and inconsistent with the bank's correct tt_07_q2.
- [LessonSlideEngine.swift:916-919] cz_03 grades "a 60% S&P drop happened twice" correct, then the reveal says the worst-ever was ~57% — the answer and explanation cannot both be true.
- [LessonSlideEngine.swift:920-923] cz_04 Luna math off by 10x ($0.002 vs the correct $0.022).

MISLEADING (9) — highlights: fj_07_q2 overstates a compound projection ~30% ("nearly $3 million" vs ~$2.1-2.3M); mm_01_q3 grades a fabricated "90% of decisions are emotional — Kahneman and Thaler" stat (no such finding); re_04_q3's explanation computes $7,600 while marking "$5,000" correct; ir_05 says a 45-year-old pays "$200+/mo" for term life (~2x real) while QuickPractice grades the opposite lesson correct; cc_07_q1 distractor calls Credit Karma "paid" (it's free); mm_06_q1 embeds an invented "25% of consumer debt" stat in the correct option.

STALE (5): tt_05_q2 recommends IRS Direct File (killed after the 2025 season); re_01_q2 uses 2019 SCF dollars; "5% HYSA" asserted as current fact in six graded spots (mid-2026 reality ~3.8-4.5%); the standard-deduction hedge ("$14,000-16,000") is already exiting its top end ($16,100 for 2026); BTC "about 19.7M mined" and "$0-100/month ACA plans" (enhanced subsidies expired end-2025).

AMBIGUOUS (3): credit utilization graded three ways — bank says under 10%, QuickPractice says 30%, ab_03_q3 says 10% again — the same teen is marked wrong for an answer another screen graded right; tt_05 QuickPractice has two true options; ws_07's "$25,000 fee difference" is only true under an unstated return assumption. Also: the 24-hour rule kills "60%" of impulses in one surface and "80%" in three others — neither sourced.

**What's already good:** The heavy math is right, repeatedly (nine multi-step computations verified exact). Regulatory facts solid: FICA, marginal-vs-effective, FDIC $250k, payday 390% APR, FICO weights, Pell $7,395, nine no-tax states with NH's phase-out current. The architecture protects accuracy — the fact-checked bank is authoritative over AI-generated questions by design.

**Score rationale:** The bank alone ~7.5; wrong answers shipped in the surfaces around it (calibration: 5 = some wrong answers shipped). **Highest-leverage change: one alignment pass making LessonQuizBank the single source of truth for every graded fact — fix the four wrong reflections, reconcile the three contradictions. That alone moves this to ~7.5.**

---

## 3. PEDAGOGY & LEARNING DESIGN — Score: 6.5/10

**Verdict:** Ecily has genuinely internalized Brilliant's grammar — predict-before-explain is real (the predict beat lands before the concept beat in the engine), misconceptions are named and targeted per-lesson, and the Budget City story carries persistent stakes (a $180 Solstice fund tracked $41 → $223 across ten episodes). But it is a collection of excellent one-shot lessons with zero retention architecture and untargeted wrong-answer feedback.

**Top issues:**
- [SEVERITY: high] [EFFORT: M] No retention system at all — no spaced retrieval, no cumulative review, the same 3 quiz questions on replay; once `markLessonComplete` fires, that knowledge is never retrieved again. QuickPracticeView is a simulator fallback, not practice. This is the single largest gap vs Duolingo, whose entire moat is the review loop.
- [SEVERITY: high] [EFFORT: S] [InteractiveLessonEngine.swift:38-39 vs InteractiveLessonView.swift:641-674] The engine's docstring promises explanations "targeted at the chosen answer"; the implementation shows one generic explanation regardless of which distractor was picked. `QuizQuestion` has no per-distractor rationale field. The story branches do this right — the lesson player doesn't.
- [SEVERITY: high] [EFFORT: S] [InteractiveLessonEngine.swift:47-52] The "TRY IT" interact beat — the only manipulable — is the one skippable beat (`demandsInput` excludes it), has no goal or success criterion, and 28 of 82 lessons have no doing beat at all (`interactiveType: nil`).
- [SEVERITY: med] [EFFORT: S] [InteractiveLessonEngine.swift:148-155] Myth-predict answer is hardcoded `correctIndex: 1` — the answer is literally always "False"; teens will learn the pattern in three lessons. And the excellent "DO THIS TODAY" steps ("open the Trade tab right now") ship as dead text with no deep links despite the features living in the same binary.
- [SEVERITY: med] [EFFORT: M] [InteractiveLessonEngine.swift:117; CinematicComponents.swift:710-737] The best pedagogical content — story choice→consequence branches with genuinely targeted feedback — is excluded from the unified player by design and only reachable via the legacy LessonView path that Home/Worlds no longer route to.

**What's already good:** True attempt-before-explanation with hard-gated Continue. Myth-busters hit documented misconceptions (carrying-a-balance, market timing, minimum payments — the last gets a full story episode). Story consequence branches let teens *feel* wrong choices. Best teen-register financial writing the grader had seen in an app; age and money-situation variants change the register, not just the words. Deliberate gray-area swipe items with per-mistake explanations.

**Score rationale:** The lesson grammar is closer to Brilliant than to quiz-wrapped reading, but the 8+ anchor requires the learning to survive past the lesson, and nothing here does. **Highest-leverage change: a daily review surface doing spaced retrieval over the existing 240+ banked questions plus missed questions, interleaved across completed worlds — the content and per-question correctness tracking already exist; it needs a scheduler and a Home entry point.**

---

## 4. STATE DATA CURRENCY — Score: 3/10

**Verdict:** StatePFLData.swift remains structurally frozen at 2024 — "(2024)" appears 48 times vs 3 mentions of 2026 — so ~24 states' minimum wages and 15+ income-tax figures are recited to teens as "exact" facts one to two indexing cycles wrong, and the coach prompt (GroqService.swift:424, "CRITICAL: Always use exact figures") actively forbids hedging. Beyond staleness, at least a dozen claims are flatly false today.

**Outright falsehoods (single-line fixes):** NJ "estate tax over $675,000" (repealed 2018); Hawaii estate/inheritance inverted; Nevada "mandatory tip-credit rules" (NV prohibits tip credits); Michigan EITC "6%" (actually 30% — understates a real benefit 5x); Missouri "local rates higher" (MO preempts local wages); Virginia "rising to $13.50 in 2025" (vetoed); Louisiana/Montana/Kansas graduated structures (all replaced by flat/two-bracket laws); Minnesota two-tier wage (abolished 2025); Alabama "grocery taxed at full rate" (cut to 2%).

**Headline staleness:** Michigan min wage still $10.33 (reality ~$13.73 — a 33% error about a teen's own paycheck floor, flagged in the prior audit and still unfixed); Indiana 3.15% (2.95% in 2026); NC 4.5% (3.99%); Kentucky 4.5% (3.5%); Florida $13 ($14); California $16 ($16.90 + fast-food $20.70); a dozen more indexed wages all 1-2 cycles behind. USState.swift's parallel numeric table is equally frozen and also injected into the prompt.

**Counts (~800 claims):** ~65% likely-current (stable structural facts), ~24% likely-stale including ~12-14 falsehoods, ~11% unverifiable-risky (median-rent style claims).

**What's already good:** The stable layer (UTMA ages, permit regimes, no-tax states, PA 3.07%, MA surtax) is largely correct. Alabama's flat-tax falsehood and NH's I&D repeal were genuinely fixed. The schema separates stable from volatile facts, year-pins volatile ones (which made this audit possible), and only injects 3 facts per conversation — capping blast radius.

**Score rationale:** Two-thirds stable-and-correct keeps it off the floor, but the volatile third is exactly what the prompt commands the model to recite as exact, the falsehood count *grew* since the last audit, and nothing prevents identical decay next January. **Highest-leverage change: strip annually-indexed point figures from the hardcoded tables and serve them from Firebase Remote Config with a `verifiedAsOf` date injected into the prompt — and replace "Always use exact figures" with "verified as of {date}; suggest the student confirm at their state's labor/revenue site." If Remote Config is too much this sprint, the date-stamp + hedge swap alone is a two-line change that converts every remaining error from a lie into a dated approximation.**

---

## Priority fix order

1. **[Hours] Kill the 4 wrong graded answers + 12 state falsehoods** — these are the app lying to teens, each a one-to-few-line edit (LessonSlideEngine tt_02/tt_07/cz_03/cz_04; StatePFLData NJ/HI/NV/MI-EITC/MO/VA/LA/MT/KS/MN/AL-grocery).
2. **[Hours] Hedge swap in GroqService.swift:424** — date-stamp the state facts and stop commanding "exact figures."
3. **[Half-day] Reconcile cross-surface contradictions to the bank** (utilization, life-insurance timing, impulse stat) + fix misleading explanations.
4. **[Day] Re-sync JumpStartStandards.swift** to the shipped curriculum (~15 missing lesson IDs, 2 missing worlds, ecilyWorlds fix).
5. **[Days] Spaced-review surface** over the existing quiz bank — the single biggest pedagogy lift.
6. **[Days] Per-distractor feedback** (add rationale-per-option to QuizQuestion) + make interact beats goal-bearing + randomize myth-predict truth values.
7. **[Sprint] Remote Config for volatile state/IRS figures**; new lessons: P2P scams, first car, sports betting, co-signing.
