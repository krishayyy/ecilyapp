# Ecily — App Report Card
_Audit method: 8 dimensions, evidence-first, read-only. Calibration: 10 = ship-to-millions, 7 = solid beta, 5 = functional prototype, 3 = broken in places._
_**Re-baselined June 11, 2026** against the post-overhaul codebase (commits `8e83f4c` "Content overhaul" + `26fb7ca` checkpoint + the June 11 working tree). Every previously flagged issue below was re-verified against live code; items marked **[RESOLVED]** were confirmed fixed in source, items marked **[STILL OPEN]** were confirmed still present. This pass is a single-grader code-verification re-baseline, not a fresh two-grader audit — scores are directional._

## 1. CORRECTNESS — Score: 8/10
**Verdict:** The pre-overhaul correctness defects are gone, verified in code as of June 11, 2026: the 50-state fact layer carries `verifiedAsOf = "June 2026"` with the Alabama flat-tax falsehood replaced by the correct 2%/4%/5% graduated brackets (StatePFLData.swift:32, :90), BudgetBattleGame derives every round label from `scenarios.count` (lines 203/224/267/728), and CashflowGame pays `monthlyIncome / 4` across its 4 paydays with an explanatory comment that names and rejects the old 4.33 bug (CashflowGame.swift:175-179). The remaining gap is server-side, not arithmetic.
**Remaining issues:**
- [SEVERITY: major] [EFFORT: hours] [STILL OPEN] [FILE: ecily/SocialService.swift:317-388] Multiplayer challenge trades still accept a client-supplied `price: Double` (`challengeBuy`/`challengeSell`, called from ChallengeTradingSheet.swift:468-473) — a modified client can trade at fabricated prices in competitive leagues. The transactions/guards are solid; the price input is not.
- [SEVERITY: minor] [EFFORT: recurring] [FILE: ecily/StatePFLData.swift:32] The June 2026 verification stamp is accurate today but the data is still hardcoded client-side with no Remote Config path — indexed wages and brackets will start drifting again in January 2027. The prompt now hedges ("verified as of … confirm on your state's official site", GroqService.swift:482), so decay degrades to dated-approximation rather than falsehood, but the annual re-verification still depends on a human remembering.
**What's already good (verified June 11, 2026):**
- Core financial formulas remain textbook-correct (compounding, amortization with r=0 guard, weighted-average cost basis, gain/loss guards), and the new math is too: Leitner intervals, payday math, quiz-bank arithmetic, bespoke-canvas math, milestone thresholds, notification scheduling, and the world-prerequisite graph are now covered by unit tests (ecilyTests/ — 8 suites: MoneyMathTests, CashflowGameTests, LeitnerReviewTests, QuizBankIntegrityTests, CanvasMathTests, CurriculumPrerequisiteTests, MilestoneEngineTests, NotificationPlannerTests — the project's first test target, wired into project.pbxproj).
- **[RESOLVED]** "Round 4 of 3" counter — all hardcoded 3s replaced with `scenarios.count`. **[RESOLVED]** 92.4% cashflow income shortfall — divide-by-4 across 4 paydays. **[RESOLVED]** Stale/wrong state facts — StatePFLData and USState reconciled to June 2026 figures (Michigan $13.73, California $16.90, only 2 historical "(2024)" references remain vs 48 before).
**Score rationale:** Arithmetic, game flows, and the fact layer are now verified-consistent; the score is held below 9 by the client-trusted challenge-trade price (the one place a number a peer sees can still be forged) and by the fact layer's update path being a calendar reminder rather than a mechanism.

## 2. UX & FLOW — Score: 7.5/10
**Verdict:** All three flow-breaks that defined the old 5.8 are confirmed fixed in code as of June 11, 2026: the taken-handle dead end, the dismiss-equals-complete guest trap, and the state-destroying tab switches. What remains is polish-grade, not retention-deciding.
**Remaining issues:**
- [SEVERITY: minor] [EFFORT: hours] [STILL OPEN] [FILE: ecily/LessonView.swift] The legacy LessonView path (3,411 lines, still growing — it took further edits in the June 11 tree) still ships alongside InteractiveLessonView; divergence between the two players is now the main flow-consistency risk rather than any single bug.
**What's already good (verified June 11, 2026):**
- **[RESOLVED]** Taken-handle stuck state: `updateOnboarding()` now returns false on a taken handle, the onboarding flow renders the error inline, and a live handle-availability check blocks Continue in NameStep (UserViewModel.swift:313-335, OnboardingFlowView.swift:322-334, :701).
- **[RESOLVED]** Guest demo trap: `advanceLesson()` only consumes a trial slot when `completedLessons` actually contains the lesson; an X mid-lesson keeps the slot and lands on a resume interstitial with explicit resume/exit choices (GuestDemoView.swift:83-98).
- **[RESOLVED]** Tab-switch state loss: `.id(selectedTab)` is gone — MainTabView now keeps visited tabs alive in a ZStack with opacity/hit-testing/accessibility gating (MainTabView.swift:97-101), so scroll positions and the half-typed Cily draft survive switching.
- The previously praised failure routing (retry screen, auth timeout, teen-readable errors, graceful AI→bank→static degradation) is all still present.
**Score rationale:** The signup, trial, and tab flows now behave like the inline-error patterns the app always executed well elsewhere; held below 8 only because the dual lesson-player paths and untested UI flows (no UI test target exists) leave regression risk unguarded.

## 3. VISUAL CRAFT — Score: 6.3/10
**Verdict:** Unchanged, and the bypass counts grew slightly with the new feature code: the token/motion architecture is still excellent and still under-adopted. This is now the most stale-resistant finding in the report — re-verified June 11, 2026.
**Top issues:**
- [SEVERITY: major] [EFFORT: days] [STILL OPEN] 918 inline `.font(.system(size:))` call sites (up from 876) bypass the UIFontMetrics-scaled Typography tokens, defeating Dynamic Type wherever they appear.
- [SEVERITY: major] [EFFORT: days] [STILL OPEN] 1,114 `Color(hex:)` literals outside AppConstants.swift — palette changes still require a thousand-site sweep.
- [SEVERITY: major] [EFFORT: days] [STILL OPEN] 535 inline `.spring(response:)` literals vs the EcilyMotion token system; inline springs still escape `EcilyMotion.adapted()` reduce-motion governance.
**What's already good:**
- EcilyMotion, the Typography tokens, the Metal shader discipline, and the choreography craft praised in the prior audit are all intact, and the six new bespoke canvases plus HomeRetentionCards consume the design system properly.
**Score rationale:** Same bimodal adoption as before; the highest-leverage change remains a mechanical sweep of the five main views onto Typography/EcilyMotion/color tokens. New code is no longer making it worse per-file, but the backlog did not shrink.

## 4. CODE STRUCTURE — Score: 5/10
**Verdict:** The "zero tests" half of the old critique is gone — a real unit-test target now exists and covers the money math and the new engines — but the monolith half is fully intact: TradingView.swift is still 3,415 lines, LessonView.swift grew to 3,411, and the flat directory grew to 120 Swift files, 59 of them over the project's own 500-line rule. Re-verified June 11, 2026.
**Top issues:**
- [SEVERITY: critical] [EFFORT: days] [STILL OPEN] [FILE: ecily/TradingView.swift:1] TradingView.swift (3,415 lines) and LessonView.swift (3,411, up from 3,366 — it keeps absorbing edits) both remain >3,000 lines; 59 of 120 Swift files exceed 500 lines in one flat directory with no Views/Models/Services grouping. The BuyOrderSheet/SellOrderSheet near-duplication inside TradingView is untouched (the file has not been modified since the prior audit).
- [SEVERITY: major] [EFFORT: days] [STILL OPEN] [FILE: ecily/UserViewModel.swift:29] UserViewModel still owns Firestore directly (`db` at :29) and still hosts money-moving mutations (`portfolioBuy`:198, `portfolioSell`:247) alongside XP, streaks, lessons, and now the Leitner review state — the god-object seam was extended, not extracted.
**What's already good (verified June 11, 2026):**
- **[RESOLVED (partially)]** Zero tests → an `ecilyTests` target now ships with 8 suites: MoneyMathTests, CashflowGameTests, LeitnerReviewTests, QuizBankIntegrityTests, plus four added in the June 11 tree — CanvasMathTests, CurriculumPrerequisiteTests, MilestoneEngineTests, NotificationPlannerTests. Coverage is still narrow (math + content integrity + the new pure engines; no ViewModel, service, or UI tests), but every new engine landed with its own suite and the quiz bank has an automated integrity gate.
- LessonSlideEngine.build() remains the clean pure boundary, and the new engines follow it: InteractiveLessonEngine, MilestoneEngine, and NotificationPlanner are all view-free, deterministic, and small.
**Score rationale:** Up from 4.3 purely on the test target and the discipline of the new files; capped at 5 because the two worst monoliths and the Firestore god object are byte-identical to the prior audit. Highest-leverage change is unchanged: extract a user/portfolio service from UserViewModel and split TradingView.

## 5. PERFORMANCE — Score: 7.5/10
**Verdict:** The single biggest structural cost — full tab teardown/rebuild — is fixed and verified June 11, 2026; the asyncAfter choreography debt and the ungated blur loop remain exactly as flagged.
**Top issues:**
- [SEVERITY: major] [EFFORT: days] [STILL OPEN] ~110 `DispatchQueue.main.asyncAfter` call sites across 36 files (30 in LessonView.swift alone) still drive uncancellable animation choreography — haptics can still fire after dismissal. The count grew slightly with new feature code.
- [SEVERITY: major] [EFFORT: <30min] [STILL OPEN] [FILE: ecily/BudgetTrailComponents.swift:27,153,255] The three `repeatForever` loops — including the animated-blur-radius glow at :153 — still have zero `accessibilityReduceMotion` gating, the only such loops in the codebase.
**What's already good (verified June 11, 2026):**
- **[RESOLVED]** `.id(selectedTab)` teardown: MainTabView keeps visited tabs mounted (lazy keep-alive via `visitedTabs`, MainTabView.swift:97-101) — tab switches no longer rebuild 3,000-line view trees or replay entrance cascades.
- Service-layer hygiene (chunked TaskGroup quote fetches, single-assign publishes, TTLs, zero polling), timer lifecycle, and near-universal reduce-motion discipline all remain as previously praised.
**Score rationale:** With the tab-switch tax gone, the remaining cost is the asyncAfter pattern — systemic but individually small. Migrating LessonView's 30 sites to cancellable `.task` chains is now the single biggest win, with the 30-minute BudgetTrailComponents gating fix as the fastest.

## 6. ACCESSIBILITY — Score: 6.5/10
**Verdict:** The disqualifying blockers are gone, verified June 11, 2026: every gesture-driven lesson game now has a non-gesture path. The remaining failure is the Dynamic Type bypass, which is real but degrades rather than excludes.
**Top issues:**
- [SEVERITY: major] [EFFORT: days] [STILL OPEN] 918 raw `.font(.system(size:))` call sites still never scale with Dynamic Type (same finding as Visual Craft #1) — large-text users get scaling on only a fraction of screens.
- [SEVERITY: minor] [EFFORT: hours] [STILL OPEN] Annotation depth is uneven outside the games: TacticSpotterGameView and MoneyRaceGameView (both tap-driven, so operable) carry only ~3 accessibility annotations each, and CashflowGame (button-driven, operable) carries none — usable with VoiceOver but sparsely described.
**What's already good (verified June 11, 2026):**
- **[RESOLVED]** SwipeSortGameView: visible tap-commit Need/Want buttons (:354-364) plus named `accessibilityAction`s on the card (:163-164) — 19 accessibility references in a file that had zero.
- **[RESOLVED]** BudgetCityGames: 27 accessibility references including `accessibilityAdjustableAction` on the ThreeJars sliders (:624); the swipe game has non-gesture paths.
- **[RESOLVED]** No force-unwraps (`.first!`, `try!`, `as!`) remain in any of the five game files checked.
- Reduce-motion discipline, the UIFontMetrics typography system, and the labeled navigation shell remain excellent; keep-alive tabs also added correct `accessibilityHidden` gating on inactive tabs (MainTabView.swift:101).
**Score rationale:** The hard exclusions that capped this at 3.8 are fixed — assistive-tech users can complete every lesson game. The score now tracks the font-token sweep: completing it (shared with Visual Craft) is the single change that would push this toward 8.

## 7. CONTENT QUALITY — Score: 8.5/10
**Verdict:** The trust problem is solved and verified in code June 11, 2026: every verifiably wrong graded answer is fixed, the fabricated statistics are gone, the AI quiz override is demoted to last-resort fallback, and the state fact layer is date-stamped and current. See docs/content-report-card.md for the full per-item verification.
**Remaining issues:**
- [SEVERITY: minor] [EFFORT: recurring] Year-sensitive figures will decay again without a server-side update path (Remote Config remains unbuilt) — the hedged phrasing converts future drift from falsehood to dated approximation, but January 2027 is a real deadline.
- [SEVERITY: minor] [EFFORT: hours] [FILE: ecily/GroqService.swift:208,252] The exact age (`\(user.age)-year-old`) is still interpolated into prompts sent to Groq while PrivacyPolicyView.swift:185 discloses "age group and goals" — first name no longer appears in GroqService, but the age-vs-age-group gap between code and policy persists.
**What's already good (verified June 11, 2026):**
- **[RESOLVED]** fj_01_q2 now marks $465 correct with the right arithmetic (:1467-1470); ws_07_q2 marks ~$24,000 with a compounding explanation that names the old $7,000 trap (:669-672); tt_07_q2 marks ~$4,000 with effective-vs-marginal reasoning (:1067-1070).
- **[RESOLVED]** AI quiz override: `activeQuiz` precedence is bank → embedded → AI fallback in both players (LessonView.swift:67-73, mirroring InteractiveLessonEngine) — Groq output can no longer silently replace the fact-checked bank.
- **[RESOLVED]** State data current and date-stamped; the coach prompt hedges instead of commanding "exact figures" (GroqService.swift:482).
- Per-distractor rationales now exist on bank questions and on 61 slide-engine reflections (183 authored option explanations via `reflectionOptionExplanations`, LessonSlideEngine.swift:1033-1050).
**Score rationale:** The bank was always ~7.5; with the surrounding surfaces aligned to it, the integrity test guarding it, and the AI override gated, content quality is now the app's strongest dimension. Held below 9 by the decay deadline and the age-disclosure gap.

## 8. TRUST & SAFETY — Score: 8/10
**Verdict:** The four headline gaps are closed and verified in code June 11, 2026: the safety prompt is server-enforced, account deletion actually purges, friend data is no longer peer-rewritable, and block/report exists. The remaining items are the client-trusted trade price and the age-disclosure mismatch.
**Remaining issues:**
- [SEVERITY: major] [EFFORT: hours] [STILL OPEN] [FILE: ecily/SocialService.swift:317] Challenge trades still trust client-supplied prices in competitive multiplayer (see Correctness #1) — an integrity issue between minors, not a money issue, but still the largest remaining server-trusts-client surface.
- [SEVERITY: minor] [EFFORT: hours] [FILE: ecily/GroqService.swift:208,252] Exact age still sent to Groq vs the "age group" disclosure in PrivacyPolicyView.swift:185 (first name removed). Either send `ageGroup` or update the disclosure.
**What's already good (verified June 11, 2026):**
- **[RESOLVED]** Server-enforced safety: both proxies prepend a non-negotiable server-side safety preamble, cap the client `systemPrompt` at 8,000 chars, validate it, and reject noncompliant prompts — the client prompt is personalization only (cloudflare-worker/index.js:244-266, functions/index.js:54-113).
- **[RESOLVED]** Friend-data tampering: firestore.rules now restricts peers to arrayUnion/arrayRemove of their OWN uid on `friendIDs` and appending exactly one validated request to `pendingFriendRequests` (firestore.rules:93-109); `reviewState` and `blockedUIDs` joined the field whitelist.
- **[RESOLVED]** Deletion: `deleteAccount()` purges leaderboard and usernames docs client-side (AuthViewModel.swift:155), backed by a Cloud Functions Auth `onDelete` trigger that sweeps leaderboard, usernames, subcollections, and removes the uid from other users' friend lists (functions/index.js:152-245) — the privacy-policy promise is now kept by a server mechanism.
- **[RESOLVED]** Block & report: `blockUser`/`reportUser` ship in SocialService.swift:172-190 with leaderboard filtering on `blockedUIDs` (:64-74).
- RS256 JWT verification, default-deny rules, the COPPA age gate, and the on-device privacy keeping (speech, OCR, Keychain) all remain as previously praised.
**Score rationale:** The promise-vs-enforcement gap that capped this at 5.8 is closed at every point except trade-price integrity. Server-validating the trade price (fetch the quote server-side or in the Firestore transaction) is the last structural item.

## SCORE SUMMARY TABLE
_Re-baselined June 11, 2026 (single-grader code verification; prior scores in parentheses)._
| Dimension | Score | #Critical | #Major | #Minor |
|---|---|---|---|---|
| 1. CORRECTNESS | 8/10 (6) | 0 | 1 | 1 |
| 2. UX & FLOW | 7.5/10 (5.8) | 0 | 0 | 1 |
| 3. VISUAL CRAFT | 6.3/10 (6.3) | 0 | 3 | 0 |
| 4. CODE STRUCTURE | 5/10 (4.3) | 1 | 1 | 0 |
| 5. PERFORMANCE | 7.5/10 (6.6) | 0 | 2 | 0 |
| 6. ACCESSIBILITY | 6.5/10 (3.8) | 0 | 1 | 1 |
| 7. CONTENT QUALITY | 8.5/10 (6.8) | 0 | 0 | 2 |
| 8. TRUST & SAFETY | 8/10 (5.8) | 0 | 1 | 1 |
| **OVERALL (equal-weight avg)** | **7.2/10 (5.7)** | **1** | **9** | **6** |

## CROSS-CUTTING THEMES
1. **[STILL OPEN] The design-system bypass is now the dominant debt** (Visual Craft, Accessibility) — 918 inline fonts, 1,114 raw hex colors, 535 inline springs, ~110 asyncAfter sites, 59 of 120 files over the 500-line rule. Every other cross-cutting theme from the prior audit shrank; this one grew slightly. The fix remains mechanical migration to infrastructure that already ships.
2. **[RESOLVED] Silent failures on critical paths** — the taken-handle dead end, dismiss-equals-complete, the 92.4% income shortfall, the unvalidated AI quiz override, and the false deletion promise are all verified fixed (June 11, 2026). The error path now renders, runs, and tells the truth.
3. **[MOSTLY RESOLVED] The lesson-game layer caught up** — accessibility paths, payday math, round counters, and force-unwrap removal all landed in the game files; the one survivor from the old "least finished code" theme is BudgetTrailComponents' three ungated repeatForever loops.
4. **[RESOLVED, DECAYING BY DESIGN] Hardcoded financial facts** — verified June 2026, date-stamped, hedged in the prompt, reconciled across StatePFLData/USState. No server update path exists, so this theme re-opens around January 2027 unless Remote Config (or a re-verification ritual) lands first.
5. **[MOSTLY RESOLVED] Server trusts the client** — the safety prompt, friend writes, and deletion are now server-enforced; AI quiz output is gated behind the bank. The single remaining instance is the client-supplied challenge-trade price (SocialService.swift:317).

## THE OPEN LIST (what future audits should target)
1. TradingView.swift (3,415 lines, untouched, Buy/Sell sheet duplication intact) and LessonView.swift (3,411 lines) both still exceed 3,000 lines; 59 of 120 files break the 500-line rule in one flat directory. [FILE: ecily/TradingView.swift:1] — CODE STRUCTURE (fix: days)
2. UserViewModel still owns Firestore and money-moving mutations directly (portfolioBuy:198, portfolioSell:247) — the service-layer extraction never happened. [FILE: ecily/UserViewModel.swift:29] — CODE STRUCTURE (fix: days)
3. Challenge trades accept client-supplied prices in competitive multiplayer. [FILE: ecily/SocialService.swift:317] — TRUST & SAFETY / CORRECTNESS (fix: hours)
4. Design-token bypass: 918 inline fonts (Dynamic Type), 1,114 raw hex colors, 535 inline springs, ~110 uncancellable asyncAfter sites, 3 ungated repeatForever loops in BudgetTrailComponents. — VISUAL CRAFT / ACCESSIBILITY / PERFORMANCE (fix: days, mechanical)
5. Test coverage is real but narrow: 8 unit suites (money math, cashflow, Leitner, quiz-bank integrity, canvas math, curriculum prerequisites, milestones, notification planning), no ViewModel/service/UI tests, and no UI test target. — CODE STRUCTURE (fix: ongoing)
6. Exact age sent to Groq vs "age group" in the privacy policy disclosure. [FILE: ecily/GroqService.swift:208,252 vs ecily/PrivacyPolicyView.swift:185] — TRUST & SAFETY (fix: hours)
7. No server-side update path for the June-2026-verified state data — schedule re-verification or build Remote Config before January 2027. [FILE: ecily/StatePFLData.swift:32] — CONTENT (fix: sprint, deadline-driven)

## VERIFICATION NOTES
Single-pass re-baseline by one grader on June 11, 2026, with counts and line citations re-confirmed against the late-June-11 working tree (which added 4 test suites, TrophyShelfView, and further edits to ~30 files after the checkpoint commit); every [RESOLVED] tag corresponds to code read in this pass (file:line cited). Not independently verified: the factual accuracy of all ~800 state claims against external sources (the code-side date stamps, reconciliation, and spot-checked figures — AL, MI, CA, FL — were verified; full web re-verification was out of scope for a code audit). Build/test execution was not run in this pass — the 8 suites exist and are wired into project.pbxproj, but no CI runs them and no pass/fail evidence was generated here.
