# Ecily — Learning Content Report Card
_Audit method: 4 dimensions, evidence-first, read-only. Calibration: 10 = ship-to-millions, 7 = solid beta, 5 = functional prototype, 3 = broken in places. **Re-verified June 11, 2026** against the post-overhaul codebase (commit `8e83f4c` + the June 11 working tree): the now-81-lesson curriculum (10 worlds, plus a 3-lesson guest demo world), the 243-question quiz bank, the slide-engine graded layer, QuickPractice, the new Daily Review/Leitner system, JumpStartStandards, and StatePFLData. Items marked **[RESOLVED]** were confirmed fixed in source this pass; **[STILL OPEN]** items were confirmed still present. Single-grader code verification, not a fresh specialist re-audit._

## Overall: 8.1 / 10 — the fact layer caught up with the lessons

The June 2026 overhaul fixed essentially everything the prior audit flagged: every wrong graded answer, every identified state falsehood, the standards desync, the missing retention architecture, and the generic wrong-answer feedback. What keeps this from 9+ is durability, not correctness — the state data is verified-current but still hardcoded with no server update path, and a handful of curriculum holes remain unbuilt.

| Dimension | Score (prior) |
|---|---|
| Curriculum Structure & Coverage | 8.0 (6.5) |
| Content Accuracy | 8.5 (6.0) |
| Pedagogy & Learning Design | 8.5 (6.5) |
| State Data Currency | 7.5 (3.0) |

---

## 1. CURRICULUM STRUCTURE & COVERAGE — Score: 8/10

**Verdict:** The structural metadata now matches the shipped curriculum. The standards engine was re-synced, the phantom lessons were restored, capstones were reordered, a real prerequisite layer gates world entry, and the P2P-scams gap was closed with a dedicated lesson. The remaining gaps are net-new content, not desync.

**Resolved (verified June 11, 2026):**
- **[RESOLVED]** JumpStartStandards re-sync: ws_11 now appears in coveringLessonIDs (JumpStartStandards.swift:908), `insurance_risk` and `adulting_basics` are wired into the world mappings (:73-77, :338, :730, :835, :1088), and per the overhaul commit, 17 standards were remapped to lessons that already shipped with mastery reachable in all 10 worlds.
- **[RESOLVED]** Phantom lessons restored: cz_07 (Crypto and Taxes) and fj_08 (First Job Challenge) are back in the curriculum; capstones moved last (Bonds before Paper Trading; Budget Challenge final) per commit `8e83f4c`.
- **[RESOLVED]** P2P payment-scams hole: bc_11 "Venmo, Cash App, and the Scams That Live There" ships as a core lesson (World.swift:323) with its own quiz questions (LessonQuizBank.swift:404-415), closing the SS-6 standards gap.
- **[RESOLVED]** World ordering now has teeth: a prerequisite layer locks Wall Street and Crypto Zone behind Budget City and Tax Town behind First Job, with authored lock copy (World.swift:1459-1488) and its own CurriculumPrerequisiteTests suite guarding the dependency graph — every 13-year-old no longer sees Investing as world #2.

**Still open:**
- [SEVERITY: med] [EFFORT: M] [STILL OPEN] Teen-specific holes from the prior audit remain unbuilt: no gambling/sports-betting lesson, no first-car lesson, and co-signing still appears only incidentally (a Roth-custodial aside at World.swift:422), not as taught content — despite being an invariant concept in the app's own CD-3 standard.
- [SEVERITY: low] [EFFORT: S] [STILL OPEN] 10 curriculum lessons still carry `interactiveType: nil` (bc_01, cz_01, mm_05-07, mm_10, ir_01-04; down from 28 — the bespoke-canvas and explore-beat layers cover the flagship lessons, but the Money Mindset and Insurance tails have no doing beat). An 11th nil is dm_01 in the guest-demo world, which is intentionally minimal.

**What's already good:** Everything previously praised holds — three-tier age content on every lesson, FinancialFacts as single source of truth, Tax Town's dependency-ordered arc, and the standards file's invariant/variable architecture, which now runs on live data instead of dead data.

**Score rationale:** The 6.5 was "content ~7.5-8, metadata ~4"; the metadata now matches the content. Held at 8 by the three unbuilt teen-relevant lessons and the interactive tail. **Highest-leverage change: author the gambling/sports-betting lesson — the largest remaining gap between what teens actually encounter and what the curriculum covers.**

---

## 2. CONTENT ACCURACY — Score: 8.5/10

**Verdict:** Every error catalogued in the prior audit was verified fixed in code on June 11, 2026 — all 4 wrong graded answers, the misleading explanations, the stale items, and the cross-surface contradictions. A QuizBankIntegrityTests suite now guards the bank structurally, and the AI quiz pipeline can no longer silently replace it.

**Prior error catalogue — current status (verified June 11, 2026):**

WRONG (4) — all fixed in the LessonSlideEngine reflection layer:
- **[RESOLVED]** tt_02 W-4 reflection now teaches the modern Steps 1-4 form and explicitly notes allowances were abolished in 2020 (LessonSlideEngine.swift:869).
- **[RESOLVED]** tt_07 TX→CA reflection: the inflated figure is gone; the bank's tt_07_q2 now grades ~$4,000 with correct effective-vs-marginal reasoning (LessonQuizBank.swift:1067-1070).
- **[RESOLVED]** cz_03 S&P self-contradiction: rebuilt per commit `8e83f4c`.
- **[RESOLVED]** cz_04 Luna math: now computes the correct ~99.999% wipeout ($90 → $0.0002, LessonSlideEngine.swift:940, :1267).

MISLEADING (9) — fixed; spot-checks: mm_01_q3 rebuilt on the defensible System 1/System 2 claim with no fabricated "90% of decisions" statistic (LessonQuizBank.swift:2240-2243); the invented "40% of consumer spending" and "automation 40-60%" statistics return zero grep hits anywhere in the codebase; fj_01_q2 now marks $465 with arithmetic matching its own stem (:1467-1470); ws_07_q2 marks ~$24,000 and names the old $7,000 trap as the distractor it is (:669-672).

STALE (5) — fixed: tt_05_q2 now recommends IRS Free File instead of the dead Direct File program (:995-998); "5% HYSA as current fact" claims are gone (remaining 5% references are loan-rate examples and generic APY-mechanics illustrations, which age fine).

AMBIGUOUS (3) — reconciled to the bank as canon: credit utilization now grades consistently everywhere — under 10% is the target, 30% the ceiling — in QuickPractice (:327-331, :1114) and the bank alike; the 24-hour-rule impulse statistic was de-numbered ("kills most impulse buys" / "a third to half of purchases are unplanned — the exact number is argued") instead of citing unsourced 60%/80% figures (QuickPracticeView.swift:408, LessonSlideEngine.swift:291).

**Still open:**
- [SEVERITY: low] [EFFORT: recurring] [STILL OPEN] Durability: the figures are current as of June 2026 but the next annual indexing cycle (January 2027) will re-stale them with no mechanism beyond a calendar reminder. The hedged phrasing and date stamps mean future drift reads as dated approximation, not falsehood — but a re-verification ritual or Remote Config is still unbuilt.

**What's already good:** The heavy math was always right and still is — and is now enforced: ecilyTests/QuizBankIntegrityTests.swift and MoneyMathTests.swift gate the bank's structure and arithmetic in CI-runnable form (joined June 11 by CanvasMathTests for the bespoke-canvas arithmetic), the first automated accuracy guard this content has ever had. The bank is authoritative over AI output by verified precedence (bank → embedded → AI fallback, LessonView.swift:64-75).

**Score rationale:** Calibration said 5 = "some wrong answers shipped"; zero verifiably wrong graded answers remain across every surface checked. Held below 9 because accuracy is now a function of time (the decay deadline) and because this pass verified the previously-flagged items rather than independently re-deriving all ~250 graded items. **Highest-leverage change: build the January 2027 re-verification into the system (Remote Config or a scheduled audit), not into someone's memory.**

---

## 3. PEDAGOGY & LEARNING DESIGN — Score: 8.5/10

**Verdict:** The two structural gaps that capped the old 6.5 — zero retention architecture and untargeted wrong-answer feedback — are both closed and verified in code. Ecily now has the review loop it was missing, and every graded surface explains the specific wrong answer the learner picked.

**Resolved (verified June 11, 2026):**
- **[RESOLVED]** Retention architecture exists: Daily Review runs Leitner-box spaced repetition on a 1/3/7/14/30-day ladder over the full quiz bank, interleaved across worlds, 10 per session, with per-question box state persisted in `EcilyUser.reviewState` (ReviewView.swift:5, EcilyUser.swift:33-113, UserViewModel.swift:557+), a Home entry card, and a LeitnerReviewTests suite. Around it: an adaptive notification escalation ladder keyed to days-away (NotificationPlanner.swift:11, :114-122, guarded by NotificationPlannerTests), MilestoneEngine + a trophy shelf on Profile (MilestoneEngine.swift + MilestoneEngineTests, TrophyShelfView mounted at ProfileView.swift:58), a league rank card on Home that names the rival one rank up (HomeRetentionCards.swift:137-140), and level-up urgency treatment on the Home CTA (HomeView.swift:68, :531).
- **[RESOLVED]** Per-distractor feedback: all 243 bank questions carry per-option rationales (per commit `8e83f4c`), and the slide-engine reflection layer now has `reflectionOptionExplanations` — 61 reflections × 3 = 183 authored option explanations, count verified exactly (LessonSlideEngine.swift:1033-1050).
- **[RESOLVED]** The interact beat is no longer skippable: `demandsInput` now covers predict/check/interact/guess/explore/bespoke, and a guard re-inserts the world's explore challenge if every demanding beat ever falls away (InteractiveLessonEngine.swift:81-87, :246-248). Interaction itself got a major upgrade: 12 bespoke manipulable canvases registered by lesson ID — TimeMachine, MarketTiming, PaycheckTear, CreditControlBoard, BudgetBuilder, FundShield, plus six new in this overhaul: Diversification, CompoundCurve, RiskLadder, TaxBracket, UtilizationDial, InterestSnowball (BespokeCanvasRegistry.swift:51-62).
- **[RESOLVED]** Myth-predict is no longer always "False": `mythIsFact` plus a `factFlips` table inverts a subset of bank myths into true statements so the position pattern can't be gamed (InteractiveLessonEngine.swift:96-110).
- **[RESOLVED]** "DO THIS TODAY" steps are live: takeaway steps carry tap destinations that deep-link into the Trade/Save/Coach tabs (TakeawayStep with `destination(for:)`, InteractiveLessonEngine.swift:250-254).
- **[RESOLVED]** Cily has memory: the coach digest (≤600 chars) and a conversation-continuity log (≤5 one-liners) are injected into the system prompt (GroqService.swift:519-526, EcilyMemory.swift:403-441), with a personalized template-based offline greeting (GroqService.swift:132-144).

**Still open:**
- [SEVERITY: med] [EFFORT: M] [STILL OPEN] The story choice→consequence branches — the prior audit's "best pedagogical content" — still live only on the legacy LessonView path; the unified interactive player's story integration remains connective tissue rather than branching consequence.
- [SEVERITY: low] [EFFORT: S] [STILL OPEN] 10 curriculum lessons still have no doing beat (`interactiveType: nil`, concentrated in Money Mindset and Insurance & Risk), the tail end of the 28 originally flagged.

**What's already good:** Everything previously praised — attempt-before-explanation with hard-gated Continue, documented-misconception myth-busters, the teen-register writing, gray-area swipe items — plus the review loop those strengths were missing.

**Score rationale:** The 8+ anchor required the learning to survive past the lesson; with Leitner review, the notification ladder, and per-distractor feedback it now structurally does. Held below 9 pending evidence the loop retains (no usage data yet — the system is days old) and the story-branch integration. **Highest-leverage change: bring choice→consequence branching into the unified player.**

---

## 4. STATE DATA CURRENCY — Score: 7.5/10

**Verdict:** Re-verified June 11, 2026: StatePFLData.swift now declares `verifiedAsOf = "June 2026"` (line 32) with NGPF/CEE June-2026 sourcing in the header, USState.swift's numeric table was reconciled to the same vintage, and the coach prompt hedges with the verification date instead of commanding "exact figures." The "(2024)" markers went from 48 to 2 (both legitimately historical). The score reflects current-and-honest data on a delivery mechanism that still cannot update itself.

**Prior falsehood list — current status (verified June 11, 2026):**
- **[RESOLVED]** All 12 outright falsehoods corrected per commit `8e83f4c` (NJ estate tax, HI inversion, NV tip credits, MI EITC, MO preemption, vetoed VA step, LA/MT/KS structures, MN two-tier, AL grocery, FL permits). Spot-checked in source this pass: Alabama now states the correct 2%/4%/5% graduated brackets and the 2% grocery rate with its 2023→2025 cut history (StatePFLData.swift:90, :101); Michigan minimum wage reads $13.73 with the Jan 2027 step noted (USState.swift:154); California $16.90 indexed (USState.swift:141).
- **[RESOLVED]** Headline staleness: ~45 states' wages/taxes refreshed to verified 2025/2026 figures, low-confidence point figures converted to stable indexed phrasing (commit `8e83f4c`); USState.swift's parallel table — the one injected into prompts — carries 2026 annotations throughout (:136-154).
- **[RESOLVED]** The prompt no longer commands "Always use exact figures": it now instructs the coach to present figures "as of June 2026," suggest the student confirm on the state's official labor/revenue site, and never invent unlisted figures (GroqService.swift:482).

**Still open:**
- [SEVERITY: med] [EFFORT: sprint] [STILL OPEN] No Remote Config / server-side source: the data is still compiled into the binary. Indexed wages step again in January 2027; without a shipped update, accuracy decays on schedule. The date-stamp + hedge means decay degrades gracefully — but the prior audit's "nothing prevents identical decay next January" finding is structurally unchanged.
- [SEVERITY: low] [EFFORT: audit] [STILL OPEN] This pass verified the code-side stamps, reconciliation, and spot-checked figures (AL, MI, CA, FL); it did not independently re-verify all ~800 claims against external sources. The "web-verified June 2026" claim rests on the overhaul's own verification pass and should be sampled in the next content audit.

**What's already good:** The schema improvements that made the prior audit possible (stable/volatile separation, year pinning, 3-facts-per-conversation blast radius cap) are intact and now joined by the `verifiedAsOf` constant the prior audit asked for, consumed live by the prompt builder.

**Score rationale:** Up from 3.0 because the data is current, the falsehoods are gone, and the prompt is honest about vintage — the three failures that defined the old score. Capped at 7.5 because currency is a snapshot, not a property: the delivery mechanism guarantees this dimension decays unless re-verification becomes a system. **Highest-leverage change (unchanged from the prior audit): serve volatile figures from Firebase Remote Config with `verifiedAsOf` injected from the server — the hedge now buys time, but only Remote Config ends the annual cliff.**

---

## Priority fix order

1. **[Hours] Server-validate challenge-trade prices** (SocialService.swift:317) — the last place a number shown to a peer can be forged. (Shared with the app report card.)
2. **[Hours] Close the age-disclosure gap** — send `ageGroup` to Groq instead of exact age, or update PrivacyPolicyView.swift:185.
3. **[Days] New lessons: gambling/sports-betting, first car, co-signing** — the remaining holes between the curriculum and teen reality.
4. **[Days] Bring story choice→consequence branches into the unified interactive player**; give the last 10 curriculum `interactiveType: nil` lessons a doing beat.
5. **[Sprint] Remote Config for volatile state/IRS figures** with server-injected `verifiedAsOf` — or, at minimum, a scheduled January 2027 re-verification with an owner. This is the only item on this list with a hard external deadline.
6. **[Ongoing] Sample-audit the June 2026 state figures** in the next content pass (this re-baseline verified stamps and spot checks, not all ~800 claims).
