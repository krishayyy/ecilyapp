//
//  InteractiveLessonView.swift
//  ecily
//
//  The unified lesson player: one beat per screen, full-bleed canvas,
//  Continue gated behind the beat's required action, explanation only after
//  an attempt. Every world routes here (LessonCinematicContainer).
//

import SwiftUI

struct InteractiveLessonView: View {
    let world: World
    let lesson: Lesson
    var onWillNavigateNext: (() -> Void)? = nil

    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var weeklyStore: WeeklyChallengesStore
    @StateObject private var engine = PersonalizationEngine.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var beats: [LessonBeat] = []
    @State private var beatIndex = 0
    @State private var selected: Int? = nil
    @State private var checked = false
    @State private var interactEngaged = false
    @State private var guessEngaged = false
    @State private var guessCommitted = false
    @State private var exploreGoalMet = false
    @State private var bespokeDone = false
    @State private var animatedTeachDone = false
    @State private var decideCommitted = false   // prediction locked
    @State private var decideResolved = false    // real math ran, felt cost shown
    @State private var decideWasRight = false    // drives the honest verdict color
    @State private var wasCorrect = false
    @State private var correctCount = 0
    @State private var answeredCount = 0
    @State private var streakRun = 0
    @State private var showReward = false
    @State private var rewardStage = 0
    @State private var starsVisible = [false, false, false]
    @State private var showConfetti = false
    @State private var confirmExit = false
    /// Set by the exit sheet's "Exit lesson", the dismiss runs after the
    /// sheet finishes closing so the cover and the sheet never tear down
    /// in the same transaction.
    @State private var pendingExit = false
    @State private var showCilyChat = false
    /// Bumped on each retry so beats revisited at the same index re-mount
    /// (re-run their entry choreography) instead of appearing pre-answered.
    @State private var retryGeneration = 0
    /// High-water mark: the furthest beat the learner has reached. Beats
    /// behind it are revisits, gates stay open, verdict haptics stay quiet.
    @State private var maxBeatReached = 0
    /// stagesDone/totalStages from the current bespoke canvas, so the top
    /// bar's segment can fill fractionally through a multi-stage centerpiece.
    @State private var bespokeStageProgress: Double = 0
    /// +1 forward, -1 back, drives the slide direction of beat transitions.
    @State private var navDirection = 1
    /// Checks/predicts the learner got wrong this run, feeds the one quiet
    /// recap card before the reward. Cleared on retry and on chaining.
    @State private var missedChecks: [MissedCheckRecap] = []
    /// The "Before you go, " recap beat between the last beat and the reward.
    /// Only ever true on a pass with at least one miss, perfect runs and
    /// retry-gate runs both skip straight to the reward screen.
    @State private var showRecap = false
    /// 0→1 roll-up clock for the XP and coin chips on the reward screen, 
    /// stepped by choreo so each tick lands with a haptic and a coin sound.
    @State private var rollUpProgress: Double = 0
    /// Set when "Next up" chains straight into the following lesson, the
    /// whole player re-runs against this lesson inside the same cover.
    @State private var chainedLesson: Lesson? = nil
    @StateObject private var choreo = ChoreoBag()

    private var isDark: Bool { colorScheme == .dark }
    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }
    private var accent: Color { world.accentColor }
    /// The lesson currently being played, the injected one until the learner
    /// chains forward from a reward screen.
    private var activeLesson: Lesson { chainedLesson ?? lesson }

    private var currentBeat: LessonBeat? {
        beats.indices.contains(beatIndex) ? beats[beatIndex] : nil
    }

    var body: some View {
        ZStack {
            background

            if beats.isEmpty {
                ProgressView().tint(accent)
            } else if showReward {
                rewardView
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            } else if showRecap {
                MistakeRecapView(
                    missed: missedChecks, accent: accent, fg: fg,
                    isDark: isDark, reduceMotion: reduceMotion,
                    onContinue: finishRecap
                )
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
            } else {
                VStack(spacing: 0) {
                    topBar
                    beatContent
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    bottomButton
                }
            }

            // Streak escalation: a whisper of warm accent climbing the screen
            // edges from 3+ correct in a row. Cools (never punishes) on a miss.
            if !showReward && !showRecap {
                StreakEdgeGlow(streak: streakRun, accent: accent,
                               reduceMotion: reduceMotion)
                    .transition(.opacity)
            }
        }
        .animation(EcilyMotion.transition, value: beatIndex)
        .animation(EcilyMotion.transition, value: showReward)
        .animation(EcilyMotion.transition, value: showRecap)
        .task { await prepare() }
        .sheet(isPresented: $confirmExit, onDismiss: {
            if pendingExit { dismiss() }
        }) {
            ExitConfirmSheet(
                accent: accent,
                onKeepGoing: { confirmExit = false },
                onExit: {
                    pendingExit = true
                    confirmExit = false
                }
            )
            .presentationDetents([.height(330)])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(32)
            .presentationBackground(isDark ? Color(hex: "#141414") : Color(hex: "#FAFAF8"))
        }
        .sheet(isPresented: $showCilyChat) {
            LessonCilyChatSheet(
                worldName: world.name,
                lessonTitle: activeLesson.title,
                currentSlideText: currentBeatContext
            )
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(32)
        }
        .onDisappear { choreo.cancelAll() }
    }

    // MARK: - Chrome

    private var background: some View {
        ZStack {
            world.lessonBackground(isDark: isDark).ignoresSafeArea()
            LinearGradient(
                colors: [
                    accent.opacity(isDark ? 0.45 : 0.24),
                    accent.opacity(0.05),
                    .clear
                ],
                startPoint: .topLeading,
                endPoint: UnitPoint(x: 0.9, y: 0.8)
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            Button { confirmExit = true } label: {
                Image(systemName: "xmark")
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundColor(fg.opacity(0.6))
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(fg.opacity(0.07)))
            }
            .accessibilityLabel("Close lesson")

            // Quiet back affordance: re-read the concept before answering.
            // Hidden mid-verdict and whenever no honest target exists, 
            // stepping back never lands on an already-answered check.
            if backTargetIndex != nil {
                Button { goBack() } label: {
                    Image(systemName: "chevron.left")
                        .font(EcilyDesign.Fonts.display(14, weight: .bold))
                        .foregroundColor(fg.opacity(0.6))
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(fg.opacity(0.07)))
                }
                .buttonStyle(PressableButtonStyle())
                .transition(.opacity)
                .accessibilityLabel("Previous step")
            }

            // Segmented: one tick per beat, so the learner sees the lesson's
            // shape, how many moves remain, not just a percentage. The
            // current segment fills fractionally while a multi-stage bespoke
            // canvas is underway, so minutes of work visibly move the bar.
            HStack(spacing: 4) {
                ForEach(beats.indices, id: \.self) { i in
                    ProgressSegment(
                        isFilled: segmentFilled(i),
                        isCurrent: i == beatIndex && !showReward,
                        fraction: segmentFraction(i),
                        accent: accent, fg: fg
                    )
                    .animation(EcilyMotion.fill, value: beatIndex)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Lesson progress")
            .accessibilityValue("Step \(min(beatIndex + 1, beats.count)) of \(beats.count)")

            // Quiet help affordance: Cily rides the top bar so a stuck learner
            // can ask about the current beat without leaving the lesson.
            Button {
                Haptics.tap()
                showCilyChat = true
            } label: {
                // 22 keeps the full figure (~1.18·size ≈ 26pt with feet) inside
                // the 36pt circle with margin; CilyMascotView already centers
                // coin+feet in its box, so no per-site offset is needed.
                CilyMascotView(size: 22, expression: .happy, animated: false)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(fg.opacity(0.07)))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("Ask Cily about this lesson")
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    /// A segment is solid once its beat is behind the learner, including
    /// beats ahead of the cursor during a backward revisit, which stay lit so
    /// stepping back never looks like losing progress.
    private func segmentFilled(_ i: Int) -> Bool {
        if i < beatIndex + (showReward ? 1 : 0) { return true }
        return i != beatIndex && i < maxBeatReached
    }

    /// Fractional fill for the current segment: only while the frontier beat
    /// is a bespoke canvas reporting stage progress. Beats without stages
    /// keep the binary fill.
    private func segmentFraction(_ i: Int) -> Double? {
        guard i == beatIndex, !showReward, beatIndex == maxBeatReached,
              case .bespoke? = currentBeat else { return nil }
        return bespokeStageProgress
    }

    /// Where back lands: the nearest previous beat that is not an answered
    /// predict/check, completed graded beats are skipped entirely so their
    /// answered state is never re-entered. nil (no affordance) at the first
    /// beat and mid-verdict on the current beat.
    private var backTargetIndex: Int? {
        guard beatIndex > 0, !checked else { return nil }
        var i = beatIndex - 1
        while i >= 0 {
            if isGraded(beats[i]) { i -= 1 } else { return i }
        }
        return nil
    }

    private func isGraded(_ beat: LessonBeat) -> Bool {
        if case .check = beat { return true }
        if case .predict = beat { return true }
        if case .decide = beat { return true }
        return false
    }

    /// What Cily "sees", the current beat's text, handed to the chat sheet so
    /// answers land in the context of the exact screen the learner is stuck on.
    private var currentBeatContext: String {
        switch currentBeat {
        case .hook(let title, let fact, _):    return "\(title). \(fact)"
        case .predict(let prompt, _, _, _):    return prompt
        case .guess(let config):               return config.prompt
        case .explore(let challenge):          return challenge.eyebrow
        case .bespoke(_, let eyebrow):         return eyebrow
        case .concept(let title, let body, _): return "\(title). \(body)"
        case .example(_, let title, let body): return "\(title). \(body)"
        case .stateInsight(let s):             return "How this works in \(s.displayName)"
        case .animatedTeach(_, _, let title):  return title
        case .interact(_, let prompt):         return prompt
        case .decide(let config):              return "\(config.eyebrow). \(config.predictionPrompt)"
        case .check(let q):                    return q.question
        case .takeaway(let body, _, _):        return body
        case nil:                              return activeLesson.title
        }
    }

    /// Repeated "CHECK YOURSELF" on back-to-back checks reads robotic, so the
    /// eyebrow acknowledges position: first check keeps the canonical label,
    /// middles say "ONE MORE", and the final check says "LAST ONE".
    private var checkEyebrow: String {
        let checkIndices = beats.indices.filter {
            if case .check = beats[$0] { return true }
            return false
        }
        guard checkIndices.count > 1,
              let position = checkIndices.firstIndex(of: beatIndex) else {
            return "CHECK YOURSELF"
        }
        if position == 0 { return "CHECK YOURSELF" }
        if position == checkIndices.count - 1 { return "LAST ONE" }
        return "ONE MORE"
    }

    // MARK: - Beat Content

    @ViewBuilder
    private var beatContent: some View {
        Group {
            switch currentBeat {
            case .hook(let title, let fact, let icon):
                HookBeat(eyebrow: world.name, title: title, fact: fact,
                         icon: icon, accent: accent, fg: fg, reduceMotion: reduceMotion)

            case .predict(let prompt, let options, let correctIndex, let reveal):
                OptionsBeat(
                    eyebrow: "WHAT'S YOUR CALL?",
                    prompt: prompt, options: options, correctIndex: correctIndex,
                    explanation: reveal,
                    accent: accent, fg: fg, isDark: isDark,
                    streak: streakRun, reduceMotion: reduceMotion,
                    selected: $selected, checked: $checked
                )

            case .guess(let config):
                GuessBeat(config: config, accent: accent, fg: fg, isDark: isDark,
                          reduceMotion: reduceMotion, committed: $guessCommitted) {
                    withAnimation(EcilyMotion.snap) { guessEngaged = true }
                }

            case .explore(let challenge):
                ExploreBeat(challenge: challenge, accent: accent, fg: fg,
                            isDark: isDark, reduceMotion: reduceMotion) {
                    withAnimation(EcilyMotion.snap) { exploreGoalMet = true }
                }

            case .bespoke(let lessonID, let eyebrow):
                BespokeBeat(
                    lessonID: lessonID, eyebrow: eyebrow,
                    accent: accent, fg: fg, isDark: isDark,
                    reduceMotion: reduceMotion,
                    onStageProgress: { p in
                        withAnimation(EcilyMotion.fill) { bespokeStageProgress = p }
                    }
                ) {
                    withAnimation(EcilyMotion.snap) { bespokeDone = true }
                }

            case .concept(let title, let body, let visual):
                ConceptBeat(title: title, body: body, visual: visual,
                            accent: accent, fg: fg, reduceMotion: reduceMotion)

            case .example(let eyebrow, let title, let body):
                // The worked example reuses the concept renderer with its own
                // eyebrow, so it reads as a distinct "here's it working" screen
                // rather than a second copy of the idea. No visual, the words
                // and numbers are the teaching here.
                ConceptBeat(eyebrow: eyebrow, title: title, body: body, visual: nil,
                            accent: accent, fg: fg, reduceMotion: reduceMotion)

            case .stateInsight(let userState):
                // The concept grounded in the learner's real state, with a
                // verified-as-of provenance line. Pure info; Continue stays open.
                VStack(spacing: 16) {
                    ConceptBeat(eyebrow: "IN YOUR STATE",
                                title: "How this works where you live",
                                body: "Same idea, your numbers. These are real, dated figures for \(userState.displayName) — the kind you can always look up.",
                                visual: nil, accent: accent, fg: fg, reduceMotion: reduceMotion)
                    StateInsightCard(state: userState, world: world)
                }

            case .animatedTeach(let lessonID, _, _):
                // Teach-through-animation: a staged explainer that SHOWS the
                // concept step by step. Continue stays locked (animatedTeachDone)
                // until the learner reaches the last stage.
                ExplainerRegistry.view(for: lessonID, accent: accent, fg: fg) {
                    animatedTeachDone = true
                }

            case .interact(let type, let prompt):
                InteractBeat(type: type, prompt: prompt, accent: accent, fg: fg) {
                    withAnimation(EcilyMotion.snap) { interactEngaged = true }
                }

            case .decide(let config):
                DecideBeat(
                    config: config, accent: accent, fg: fg, isDark: isDark,
                    reduceMotion: reduceMotion,
                    onCommit: { withAnimation(EcilyMotion.snap) { decideCommitted = true } },
                    onResolve: { outcome in
                        // Record the miss into the recap BEFORE flipping the
                        // resolved flag (resolveDecision guards on it).
                        resolveDecision(outcome)
                        withAnimation(EcilyMotion.snap) {
                            decideResolved = true
                            decideWasRight = outcome.met
                        }
                    }
                )

            case .check(let q):
                OptionsBeat(
                    eyebrow: checkEyebrow,
                    prompt: q.question, options: q.options, correctIndex: q.correctIndex,
                    explanation: q.explanation,
                    optionExplanations: q.optionExplanations,
                    accent: accent, fg: fg, isDark: isDark,
                    streak: streakRun, reduceMotion: reduceMotion,
                    selected: $selected, checked: $checked
                )

            case .takeaway(let body, let icon, let steps):
                TakeawayBeat(body: body, icon: icon, steps: steps,
                             accent: accent, fg: fg, reduceMotion: reduceMotion,
                             onOpenDestination: openDestination)

            case nil:
                EmptyView()
            }
        }
        .id(retryGeneration * 1000 + beatIndex)
        .transition(.asymmetric(
            insertion: .move(edge: navDirection >= 0 ? .trailing : .leading).combined(with: .opacity),
            removal: .move(edge: navDirection >= 0 ? .leading : .trailing).combined(with: .opacity)
        ))
        .padding(.horizontal, 24)
    }

    // MARK: - Bottom Button

    private var bottomButton: some View {
        let beat = currentBeat
        var isInteract = false, isGuess = false, isExplore = false, isBespoke = false
        var isAnimatedTeach = false, isDecide = false
        switch beat {
        case .interact:      isInteract = true
        case .guess:         isGuess = true
        case .explore:       isExplore = true
        case .bespoke:       isBespoke = true
        case .animatedTeach: isAnimatedTeach = true
        case .decide:        isDecide = true
        default: break
        }
        // Beats behind the high-water mark were already cleared once, on a
        // revisit Continue stays open and no gate (or its haptic) re-arms.
        let revisiting = beatIndex < maxBeatReached
        let needsAnswer = (beat?.demandsInput ?? false) && !checked && !revisiting
                          && !isInteract && !isGuess && !isExplore && !isBespoke && !isAnimatedTeach && !isDecide
        let title: String
        let enabled: Bool
        var hint: String? = nil

        if revisiting {
            title = "Continue"
            enabled = true
        } else if needsAnswer {
            title = "Check"
            enabled = selected != nil
        } else if isGuess && !guessCommitted {
            // The estimate is the attempt, locked until the slider has
            // actually moved, then committing triggers the reveal.
            title = "Lock it in"
            enabled = guessEngaged
            if !guessEngaged { hint = "Drag the slider first" }
        } else if isInteract {
            // TRY IT gates on engagement, not an answer, Continue stays
            // locked until the sim reports a real touch plus a short dwell.
            title = "Continue"
            enabled = interactEngaged
            if !interactEngaged { hint = "Give it a try first" }
        } else if isExplore {
            // The goal is the gate: no reading past the diagram.
            title = "Continue"
            enabled = exploreGoalMet
            if !exploreGoalMet { hint = "Reach the goal first" }
        } else if isBespoke {
            // Flagship interactives gate on the FINAL stage landing.
            title = "Continue"
            enabled = bespokeDone
            if !bespokeDone { hint = "Finish all the steps first" }
        } else if isAnimatedTeach {
            // The animated lesson gates on reaching its last step, so no one
            // reads past the teaching.
            title = "Continue"
            enabled = animatedTeachDone
            if !animatedTeachDone { hint = "Step through it first" }
        } else if isDecide {
            // Gate opens on RESOLVE, never on correctness: a wrong-but-run
            // choice still continues. The felt cost is the lesson, not a lock.
            title = "Continue"
            enabled = decideResolved
            if !decideResolved {
                hint = decideCommitted ? "See what your choice did" : "Make your call, then run it"
            }
        } else if beatIndex == beats.count - 1 {
            title = "Finish"
            enabled = true
        } else {
            title = "Continue"
            enabled = true
        }

        // CTA inherits the verdict: success green after a correct check or a
        // landed goal, so the button confirms before the eye reads anything.
        let succeeded = (checked && wasCorrect) || (isExplore && exploreGoalMet)
                        || (isBespoke && bespokeDone) || (isAnimatedTeach && animatedTeachDone)
                        || (isDecide && decideResolved && decideWasRight)   // never green on a loss
        let ctaAccent = succeeded ? EcilyDesign.Colors.success : accent

        return VStack(spacing: 8) {
            if let hint {
                Text(hint)
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundColor(fg.opacity(0.5))
                    .transition(.opacity)
            }
            EcilyPrimaryCTA(title: title, accent: ctaAccent, isEnabled: enabled, fg: fg) {
                if revisiting {
                    advance()
                } else if needsAnswer {
                    checkAnswer()
                } else if isGuess && !guessCommitted {
                    Haptics.medium()
                    withAnimation(EcilyMotion.snap) { guessCommitted = true }
                } else {
                    advance()
                }
            }
        }
        .animation(EcilyMotion.snap, value: checked)
        .animation(EcilyMotion.snap, value: interactEngaged)
        .animation(EcilyMotion.snap, value: guessEngaged)
        .animation(EcilyMotion.snap, value: guessCommitted)
        .animation(EcilyMotion.snap, value: exploreGoalMet)
        .animation(EcilyMotion.snap, value: animatedTeachDone)
        .animation(EcilyMotion.snap, value: decideResolved)
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
    }

    // MARK: - Flow

    private func prepare() async {
        if let user = userVM.user {
            await engine.loadLessonContent(lesson: activeLesson, world: world, user: user)
        }
        let name = userVM.user?.name.components(separatedBy: " ").first ?? ""
        beats = InteractiveLessonEngine.build(
            lesson: activeLesson, world: world,
            ageGroup: userVM.user?.ageGroup ?? .midTeen,
            firstName: name,
            personalized: engine.currentLessonContent,
            explanationStyle: userVM.user?.explanationStyle ?? .normal,
            primaryGoal: userVM.user?.goals.first?.rawValue,
            moneySituation: userVM.user?.moneySituation,
            state: userVM.user?.state
        )

        #if DEBUG
        // Dev shortcut for canvas QA: `-debugJumpTo bespoke|explore|guess`
        // fast-forwards to that beat after the sequence builds.
        let args = ProcessInfo.processInfo.arguments
        if let flag = args.firstIndex(of: "-debugJumpTo"), args.indices.contains(flag + 1) {
            let kind = args[flag + 1]
            let index = beats.firstIndex { beat in
                switch (kind, beat) {
                case ("bespoke", .bespoke): return true
                case ("explore", .explore): return true
                case ("guess", .guess):     return true
                case ("teach", .animatedTeach): return true
                default:                    return false
                }
            }
            if let index {
                beatIndex = index
                maxBeatReached = index
            }
        }
        #endif
    }

    private func checkAnswer() {
        guard let beat = currentBeat, let pick = selected else { return }
        let correctIndex: Int
        switch beat {
        case .predict(_, _, let c, _): correctIndex = c
        case .check(let q):            correctIndex = q.correctIndex
        default: return
        }
        wasCorrect = pick == correctIndex
        answeredCount += 1
        // Adaptive remediation: feed in-lesson quiz performance into the Leitner
        // box so Daily Review meets THIS learner where they are — a missed check
        // drops to box 1 (due tomorrow) and resurfaces; an aced one sleeps. This
        // is what makes difficulty adapt to the learner instead of a fixed tier.
        if case .check(let q) = beat {
            Task { await userVM.recordReview(questionID: q.id, correct: wasCorrect) }
        }
        if wasCorrect {
            correctCount += 1
            streakRun += 1
            weeklyStore.bump(.quizAccuracy)
            Haptics.success()
            EcilySound.play(.correct)
            // Streak ladder (LessonQuizPhase pattern): 2+ in a row adds a
            // medium thump under the verdict, 3+ doubles down with a heavy
            // follow-up. Choreo-scheduled so dismissal cancels the queue.
            if streakRun >= 2 {
                choreo.run(after: 0.10) { Haptics.medium() }
            }
            if streakRun >= 3 {
                // The flame chip lands at 3+, the rising motif lands with it.
                choreo.run(after: 0.22) { Haptics.heavy() }
                EcilySound.play(.streak)
            }
        } else {
            streakRun = 0
            Haptics.error()
            EcilySound.play(.incorrect)
            recordMiss(beat)
        }
        withAnimation(EcilyMotion.snap) { checked = true }
    }

    /// Capture a wrong answer for the pre-reward recap: the question, the
    /// right answer, and the best one-line explanation we hold for it, the
    /// correct option's rationale when the bank has one, the generic
    /// explanation otherwise.
    private func recordMiss(_ beat: LessonBeat) {
        switch beat {
        case .check(let q):
            var why = q.explanation
            if let per = q.optionExplanations, per.indices.contains(q.correctIndex) {
                let targeted = per[q.correctIndex]
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                if !targeted.isEmpty { why = targeted }
            }
            missedChecks.append(MissedCheckRecap(
                question: q.question,
                answer: q.options.indices.contains(q.correctIndex)
                    ? q.options[q.correctIndex] : "",
                explanation: why
            ))
        case .predict(let prompt, let options, let correctIndex, let reveal):
            missedChecks.append(MissedCheckRecap(
                question: prompt,
                answer: options.indices.contains(correctIndex)
                    ? options[correctIndex] : "",
                explanation: reveal
            ))
        default:
            break
        }
    }

    /// Resolve a committed decision. The honest verdict, felt cost, and haptics
    /// all fire inside DecideBeat; here we only fold a miss into the pre-reward
    /// recap so the takeaway names it — WITHOUT touching correctCount/
    /// answeredCount. Winning the decision is a bonus, never a pass-floor, so a
    /// hard losable choice can't push a learner under the accuracy threshold.
    private func resolveDecision(_ outcome: DecisionOutcome) {
        guard !decideResolved, !outcome.met else { return }
        // Belt-and-suspenders dedupe: never append the same decision's recap twice,
        // regardless of navigation/retry sequencing.
        guard !missedChecks.contains(where: { $0.question == outcome.prompt }) else { return }
        missedChecks.append(MissedCheckRecap(
            question: outcome.prompt,
            answer: outcome.bestLabel,
            explanation: outcome.feltCostString
        ))
    }

    private func advance() {
        if beatIndex == beats.count - 1 {
            // Pass with at least one miss → one recap beat before the reward.
            // Perfect runs skip it (perfection should feel FAST) and failed
            // runs go straight to the retry gate.
            if passed && !missedChecks.isEmpty {
                Haptics.tap()
                EcilySound.play(.whoosh)
                withAnimation(EcilyMotion.transition) { showRecap = true }
            } else {
                Haptics.heavy()
                withAnimation(EcilyMotion.reveal) { showReward = true }
            }
            return
        }
        Haptics.tap()
        EcilySound.play(.whoosh)
        resetBeatState()
        // Moving forward through visited territory skips answered graded
        // beats, re-entering a completed check would render it unanswered
        // with a free Continue, which is dishonest both ways.
        var next = beatIndex + 1
        while next < maxBeatReached, isGraded(beats[next]) { next += 1 }
        navDirection = 1
        withAnimation(EcilyMotion.transition) { beatIndex = next }
        maxBeatReached = max(maxBeatReached, next)
    }

    /// Step back to the previous non-graded beat so a learner can re-read
    /// the concept before answering. Score, streak, and the high-water mark
    /// are untouched, back is a re-read, never an undo.
    private func goBack() {
        guard let target = backTargetIndex else { return }
        Haptics.tap()
        resetBeatState()
        navDirection = -1
        withAnimation(EcilyMotion.transition) { beatIndex = target }
    }

    /// Recap acknowledged, hand over to the reward screen. This is the
    /// pass path's Finish moment, so it keeps the heavy haptic.
    private func finishRecap() {
        Haptics.heavy()
        withAnimation(EcilyMotion.reveal) {
            showRecap = false
            showReward = true
        }
    }

    /// Re-arm the per-beat gates for whichever beat shows next.
    private func resetBeatState() {
        selected = nil
        checked = false
        interactEngaged = false
        guessEngaged = false
        guessCommitted = false
        exploreGoalMet = false
        bespokeDone = false
        animatedTeachDone = false
        decideCommitted = false
        decideResolved = false
        decideWasRight = false
        bespokeStageProgress = 0
    }

    /// "DO THIS TODAY" deep link: hand the destination to MainTabView over
    /// the same NotificationCenter route AskCilyAboutStock uses. The takeaway
    /// is the final beat, so following the link counts as finishing, run the
    /// completion path (XP, progress) before closing, never instead of it.
    private func openDestination(_ destination: AppDestination) {
        NotificationCenter.default.post(
            name: Notification.Name("EcilyOpenDestination"),
            object: nil,
            userInfo: ["destination": destination.rawValue]
        )
        complete()
    }

    // MARK: - Reward

    private var accuracy: Int {
        answeredCount == 0 ? 100 : Int(Double(correctCount) / Double(answeredCount) * 100)
    }

    /// A lesson only counts as complete when the learner clears this accuracy.
    /// Below it, the reward screen becomes a retry gate, no completion
    /// credit, so checks can't be skipped past by answering wrong.
    private var passThreshold: Int { 60 }
    private var passed: Bool { accuracy >= passThreshold }

    private var stars: Int {
        if accuracy >= 90 { return 3 }
        if accuracy >= 60 { return 2 }
        return 1
    }

    /// Seed-stable (lesson + day) reward styling: verdict copy pools, confetti
    /// palette, star cadence, deterministic within a session, varied across
    /// lessons and days so the climax never feels like a stamped template.
    private var rewardTheme: LessonRewardTheme {
        InteractiveLessonEngine.rewardTheme(lessonID: activeLesson.id, worldAccent: accent)
    }

    /// Accuracy-tiered verdict (harvested from LessonRewardPhase), drawn from
    /// the theme's per-tier pools.
    private var rewardTitle: String { rewardTheme.title(forAccuracy: accuracy) }

    /// XP scales with accuracy: a pass floors at 60% of the full reward, and a
    /// perfect run earns the full reward plus a small bonus. Coins stay flat, 
    /// the variable stake is the XP.
    private var earnedXP: Int {
        let full = activeLesson.xpReward
        if accuracy >= 100 { return full + max(5, full / 10) }
        let scaled = Int(Double(full) * Double(accuracy) / 100.0)
        return max(scaled, Int(Double(full) * 0.6))
    }

    // The climax of the loop, Cily lands first, then the verdict, stars pop
    // one by one on a haptic ladder, and the XP counts up, so finishing feels
    // earned rather than reported. Below the pass bar the same screen turns
    // into a designed retry gate instead of a celebration.
    private var rewardView: some View {
        ZStack {
            if showConfetti {
                ConfettiView(burst: true, palette: rewardTheme.confettiPalette)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .transition(.opacity)
            }

            VStack(spacing: 0) {
                Spacer()

                CilyMascotView(size: 110, expression: passed ? .celebrating : .worried)
                    .scaleEffect(rewardStage >= 1 || reduceMotion ? 1.0 : 0.94)
                    .opacity(rewardStage >= 1 ? 1 : 0)
                    .padding(.bottom, 20)

                Text(rewardTitle)
                    .font(EcilyDesign.Fonts.display(34, weight: .black))
                    .foregroundColor(fg)
                    // Perfect runs only: one brief gold sweep across the verdict.
                    .modifier(GoldShimmer(
                        active: rewardStage >= 2 && passed && accuracy >= 100,
                        reduceMotion: reduceMotion
                    ))
                    .opacity(rewardStage >= 2 ? 1 : 0)
                    .offset(y: rewardStage >= 2 || reduceMotion ? 0 : 12)

                // Stars, each pops in individually on its own haptic beat.
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: i < stars ? "star.fill" : "star")
                            .font(EcilyDesign.Fonts.display(28, weight: .bold))
                            .foregroundColor(i < stars ? EcilyDesign.Colors.gold : fg.opacity(0.22))
                            .scaleEffect(starsVisible[i] || reduceMotion ? 1.0 : 0.94)
                            .opacity(starsVisible[i] ? 1.0 : 0.0)
                    }
                }
                .padding(.top, 12)
                .accessibilityElement()
                .accessibilityLabel("\(stars) of 3 stars")

                Text(passed ? "\(activeLesson.title) complete"
                            : "Get \(passThreshold)% to pass, you scored \(accuracy)%")
                    .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                    .foregroundColor(fg.opacity(0.55))
                    .multilineTextAlignment(.center)
                    .padding(.top, 10)
                    .padding(.horizontal, 24)
                    .opacity(rewardStage >= 2 ? 1 : 0)

                HStack(spacing: 12) {
                    rollUpChip(icon: "bolt.fill",
                               value: passed ? earnedXP : 0, suffix: " XP",
                               color: EcilyDesign.Colors.xpBlue)
                    rollUpChip(icon: "dollarsign.circle.fill",
                               value: passed ? activeLesson.coinReward : 0, suffix: "",
                               color: EcilyDesign.Colors.gold)
                    rewardChip(icon: "target", text: "\(accuracy)%", color: accent)
                }
                .padding(.top, 24)
                .opacity(rewardStage >= 3 ? 1 : 0)
                .offset(y: rewardStage >= 3 || reduceMotion ? 0 : 12)

                Spacer()

                Group {
                    if passed {
                        VStack(spacing: 10) {
                            EcilyPrimaryCTA(title: "Done", accent: accent, isEnabled: true, fg: fg) {
                                complete()
                            }
                            // Quiet hook into the world's next lesson, ghost
                            // styling, never competes with Done.
                            if let next = InteractiveLessonEngine.nextLesson(
                                after: activeLesson.id, in: world
                            ) {
                                Button { chainToNext(next) } label: {
                                    HStack(spacing: 6) {
                                        Text("Next up: \(next.title) · \(next.duration) min")
                                            .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                                            .lineLimit(1)
                                            .truncationMode(.tail)
                                        Image(systemName: "arrow.right")
                                            .font(EcilyDesign.Fonts.sans(12, weight: .semibold))
                                    }
                                    .foregroundColor(fg.opacity(0.55))
                                    .frame(minHeight: 44)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(PressableButtonStyle())
                                .accessibilityHint("Starts the next lesson right away")
                            }
                        }
                    } else {
                        // Didn't clear the bar, no completion credit. The
                        // primary path is another run at the checks.
                        VStack(spacing: 14) {
                            EcilyPrimaryCTA(title: "Try Again", icon: "arrow.counterclockwise",
                                            accent: accent, isEnabled: true, fg: fg) {
                                retryChecks()
                            }
                            Button {
                                Haptics.tap()
                                dismiss()
                            } label: {
                                Text("Back to map")
                                    .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                                    .foregroundColor(fg.opacity(0.55))
                                    .frame(minHeight: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(PressableButtonStyle())
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
                .opacity(rewardStage >= 3 ? 1 : 0)
            }
        }
        .onAppear { runRewardStages() }
    }

    /// The live (rolled-up) value for a reward chip, both chips ride one
    /// shared clock so their ticks, haptics, and coin sounds stay in sync.
    private func rolledValue(of target: Int) -> Int {
        Int((Double(target) * min(max(rollUpProgress, 0), 1)).rounded())
    }

    /// XP and coins count up from 0 on a shared ~0.8s clock (choreo-stepped in
    /// runRewardStages, with a throttled Haptics.tick + coinTick per step).
    /// Reduce motion snaps straight to the final value.
    private func rollUpChip(icon: String, value: Int, suffix: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.sans(13, weight: .regular))
                .foregroundColor(color)
            Text("+\(rolledValue(of: value))\(suffix)")
                .font(EcilyDesign.Fonts.display(15, weight: .bold))
                .foregroundColor(fg.opacity(0.9))
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(
            Capsule()
                .fill(color.opacity(0.12))
                .overlay(Capsule().strokeBorder(color.opacity(0.25), lineWidth: 1))
        )
    }

    private func runRewardStages() {
        rewardStage = 0
        starsVisible = [false, false, false]
        showConfetti = false
        rollUpProgress = 0
        for s in 1...3 {
            withAnimation(EcilyMotion.adapted(
                EcilyMotion.entry(at: s), reduceMotion: reduceMotion
            ).delay(EcilyMotion.beatDelay(s))) { rewardStage = s }
        }
        // The win lands with Cily, a beat after the Finish tap's heavy.
        // Confetti only celebrates an actual pass.
        if passed {
            choreo.run(after: 0.30) {
                withAnimation(EcilyMotion.adapted(EcilyMotion.reveal, reduceMotion: reduceMotion)) {
                    showConfetti = true
                }
            }
        }
        choreo.run(after: 0.35) {
            if passed {
                Haptics.success()
                // 100% earns the sparkle layer; any other pass the warm triad.
                EcilySound.play(accuracy >= 100 ? .perfectLesson : .lessonComplete)
            } else {
                Haptics.warning()
            }
        }
        // Star-by-star reveal on a haptic ladder, light, light, heavy on the
        // third (LessonRewardPhase timing), with the ascending chime steps
        // riding the same clock. Cadence comes from the day's reward theme
        // (classic or rapid-fire). Unearned outlines settle in silently so
        // the row never pops in half-drawn.
        let starTimes = rewardTheme.starTimes
        let starSounds: [EcilySoundEffect] = [.star1, .star2, .star3]
        for i in 0..<3 {
            choreo.run(after: starTimes[i]) {
                withAnimation(EcilyMotion.adapted(EcilyMotion.slam, reduceMotion: reduceMotion)) {
                    starsVisible[i] = true
                }
                if i < stars {
                    if i == 2 { Haptics.heavy() } else { Haptics.tap() }
                    EcilySound.play(starSounds[i])
                }
            }
        }
        // XP/coin roll-up: one shared 0→1 clock after the stars settle, 
        // 8 steps over ~0.8s, each step a selection tick plus a coin sound
        // (throttled by construction: never more than 8 ticks). Reduce motion
        // and failed runs snap straight to the end state.
        if reduceMotion || !passed {
            rollUpProgress = 1
        } else {
            let tickCount = 8
            for step in 1...tickCount {
                choreo.run(after: 1.0 + Double(step) * 0.1) {
                    withAnimation(EcilyMotion.snap) {
                        rollUpProgress = Double(step) / Double(tickCount)
                    }
                    Haptics.tick()
                    EcilySound.play(.coinTick)
                }
            }
        }
    }

    private func rewardChip(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.sans(13, weight: .regular))
                .foregroundColor(color)
            Text(text)
                .font(EcilyDesign.Fonts.display(15, weight: .bold))
                .foregroundColor(fg.opacity(0.9))
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(
            Capsule()
                .fill(color.opacity(0.12))
                .overlay(Capsule().strokeBorder(color.opacity(0.25), lineWidth: 1))
        )
    }

    /// Restart the graded stretch: rewind to the first check beat (first
    /// graded beat if the lesson has no bank checks), zero the score, and
    /// re-arm every gate. The reward choreography is cancelled so no queued
    /// star haptic fires into the retaken quiz.
    private func retryChecks() {
        Haptics.medium()
        choreo.cancelAll()
        correctCount = 0
        answeredCount = 0
        streakRun = 0
        selected = nil
        checked = false
        wasCorrect = false
        interactEngaged = false
        guessEngaged = false
        guessCommitted = false
        exploreGoalMet = false
        bespokeDone = false
        animatedTeachDone = false
        decideCommitted = false
        decideResolved = false
        decideWasRight = false
        rewardStage = 0
        starsVisible = [false, false, false]
        showConfetti = false
        rollUpProgress = 0
        missedChecks = []
        showRecap = false
        retryGeneration += 1
        let firstCheck = beats.firstIndex {
            if case .check = $0 { return true }
            return false
        }
        let firstGraded = beats.firstIndex {
            if case .check = $0 { return true }
            if case .predict = $0 { return true }
            if case .decide = $0 { return true }
            return false
        }
        let target = firstCheck ?? firstGraded ?? 0
        // Rewinding the high-water mark re-arms every gate on the retaken
        // stretch, without this the revisit logic would hand out free
        // Continues straight through the retried checks.
        maxBeatReached = target
        bespokeStageProgress = 0
        navDirection = 1
        withAnimation(EcilyMotion.transition) {
            beatIndex = target
            showReward = false
        }
    }

    private func complete() {
        weeklyStore.bump(.completeLessons)
        if let streak = userVM.user?.streak { weeklyStore.setExact(.streakDays, value: streak) }
        let finished = activeLesson
        let acc = accuracy
        let xp = earnedXP
        Task {
            await userVM.markLessonComplete(
                lessonID: finished.id, worldID: world.id,
                xp: xp, coins: finished.coinReward
            )
            EcilyEvent.lessonCompleted(
                worldID: world.id, lessonID: finished.id,
                xp: xp, accuracy: acc
            )
            Haptics.success()
            onWillNavigateNext?()
            dismiss()
        }
    }

    /// "Next up" tapped on the reward screen: credit the finished lesson
    /// exactly as Done would (XP, coins, completion event), then hard-reset
    /// the whole player into the next lesson inside the same cover, no
    /// dismissal, no map round-trip. The chain is the hook.
    private func chainToNext(_ next: Lesson) {
        Haptics.medium()
        EcilySound.play(.whoosh)
        choreo.cancelAll()
        weeklyStore.bump(.completeLessons)
        if let streak = userVM.user?.streak { weeklyStore.setExact(.streakDays, value: streak) }
        // Capture the finished lesson's results BEFORE the reset below.
        let finished = activeLesson
        let acc = accuracy
        let xp = earnedXP
        Task {
            await userVM.markLessonComplete(
                lessonID: finished.id, worldID: world.id,
                xp: xp, coins: finished.coinReward
            )
            EcilyEvent.lessonCompleted(
                worldID: world.id, lessonID: finished.id,
                xp: xp, accuracy: acc
            )
        }
        chainedLesson = next
        beats = []
        beatIndex = 0
        maxBeatReached = 0
        correctCount = 0
        answeredCount = 0
        streakRun = 0
        wasCorrect = false
        missedChecks = []
        rewardStage = 0
        starsVisible = [false, false, false]
        showConfetti = false
        rollUpProgress = 0
        retryGeneration += 1
        navDirection = 1
        resetBeatState()
        withAnimation(EcilyMotion.transition) {
            showRecap = false
            showReward = false
        }
        Task { await prepare() }
    }
}

// MARK: - Missed Check Recap Model

/// One wrong answer captured mid-run for the pre-reward recap card.
private struct MissedCheckRecap: Identifiable {
    let id = UUID()
    let question: String
    let answer: String
    let explanation: String
}

// MARK: - Mistake Recap View

/// "Before you go, ": one quiet card between the last beat and the reward,
/// shown only on a pass with at least one miss. Each missed question gets the
/// question, the right answer, and its one-line explanation, respectful and
/// specific, never a lecture. Perfect runs never see this screen.
private struct MistakeRecapView: View {
    let missed: [MissedCheckRecap]
    let accent: Color
    let fg: Color
    let isDark: Bool
    let reduceMotion: Bool
    let onContinue: () -> Void

    @State private var stage = 0

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                ScrollView {
                    content
                        .frame(minHeight: geo.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            EcilyPrimaryCTA(title: "Continue", accent: accent, isEnabled: true, fg: fg) {
                onContinue()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer(minLength: 16)
            Text("BEFORE YOU GO")
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .tracking(2)
                .foregroundColor(accent)
                .opacity(stage >= 1 ? 1 : 0)
            Text("Before you go, ")
                .font(EcilyDesign.Fonts.display(26, weight: .black))
                .foregroundColor(fg)
                .opacity(stage >= 1 ? 1 : 0)
                .offset(y: stage >= 1 || reduceMotion ? 0 : 10)
            Text(missed.count == 1
                 ? "One you missed, worth ten seconds."
                 : "The ones you missed, worth ten seconds.")
                .font(EcilyDesign.Fonts.display(15, weight: .medium))
                .foregroundColor(fg.opacity(0.5))
                .opacity(stage >= 1 ? 1 : 0)

            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(missed.prefix(3))) { miss in
                    recapCard(miss)
                }
            }
            .opacity(stage >= 2 ? 1 : 0)
            .offset(y: stage >= 2 || reduceMotion ? 0 : 10)
            Spacer(minLength: 16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .onAppear {
            for s in 1...2 {
                withAnimation(EcilyMotion.adapted(
                    EcilyMotion.entry(at: s), reduceMotion: reduceMotion
                ).delay(EcilyMotion.beatDelay(s))) { stage = s }
            }
        }
    }

    private func recapCard(_ miss: MissedCheckRecap) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(miss.question)
                .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                .foregroundColor(fg.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .top, spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .font(EcilyDesign.Fonts.sans(13, weight: .regular))
                    .foregroundColor(EcilyDesign.Colors.success)
                    .padding(.top, 1)
                Text(miss.answer)
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundColor(EcilyDesign.Colors.success)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(miss.explanation)
                .font(EcilyDesign.Fonts.display(13, weight: .medium))
                .foregroundColor(fg.opacity(0.5))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(fg.opacity(isDark ? 0.06 : 0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(fg.opacity(0.08), lineWidth: 1)
                )
        )
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Streak Edge Glow

/// Whisper-subtle escalation: from 3 correct in a row, a warm world-accent
/// gradient climbs the screen edges, brightening slightly with each streak
/// step (hard-capped at 0.18 opacity, Brilliant restraint, never neon).
/// A wrong answer cools it with a quick fade, never a punishment flash.
/// Reduce motion renders the same tint statically, no animation.
private struct StreakEdgeGlow: View {
    let streak: Int
    let accent: Color
    let reduceMotion: Bool

    private var intensity: Double {
        guard streak >= 3 else { return 0 }
        return min(0.10 + Double(streak - 3) * 0.04, 0.18)
    }

    var body: some View {
        Rectangle()
            .strokeBorder(
                LinearGradient(
                    colors: [accent.opacity(0.15), accent],
                    startPoint: .bottom,
                    endPoint: .top
                ),
                lineWidth: 5
            )
            .blur(radius: 4)
            .opacity(intensity)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            // Slow fill climbing up; quick reveal fade cooling down.
            .animation(
                reduceMotion ? nil : (intensity > 0 ? EcilyMotion.fill : EcilyMotion.reveal),
                value: intensity
            )
            .accessibilityHidden(true)
    }
}

// MARK: - Gold Shimmer (perfect-run verdict sweep)

/// One brief gold band sweeping across the masked content, applied to the
/// reward title only when the run was perfect. Linear (constant motion) and
/// single-shot; reduce motion skips it entirely.
private struct GoldShimmer: ViewModifier {
    let active: Bool
    let reduceMotion: Bool

    @State private var phase: CGFloat = -0.6

    func body(content: Content) -> some View {
        content.overlay {
            if active && !reduceMotion {
                GeometryReader { geo in
                    LinearGradient(
                        colors: [.clear, EcilyDesign.Colors.gold.opacity(0.9), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geo.size.width * 0.55)
                    .offset(x: phase * geo.size.width)
                    .onAppear {
                        withAnimation(.linear(duration: 0.9).delay(0.45)) {
                            phase = 1.1
                        }
                    }
                }
                .mask(content)
                .allowsHitTesting(false)
            }
        }
    }
}

// MARK: - Hook Beat

private struct HookBeat: View {
    let eyebrow: String
    let title: String
    let fact: String
    let icon: String
    let accent: Color
    let fg: Color
    let reduceMotion: Bool

    @State private var stage = 0

    var body: some View {
        // The cover (CinematicIntroView) already revealed the lesson's icon and
        // title a beat ago. The hook must NOT be a second title card, it leads
        // with its punch so the fact is the hero. Scroll-safe so longer facts on
        // other lessons never clip now that the title/icon no longer eat height.
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Spacer(minLength: 0)
                    Text(eyebrow.uppercased())
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                        .tracking(2)
                        .foregroundColor(accent)
                        .opacity(stage >= 1 ? 1 : 0)
                    Text(fact)
                        .font(EcilyDesign.Fonts.display(22, weight: .semibold))
                        .foregroundColor(fg)
                        .lineSpacing(6)
                        .fixedSize(horizontal: false, vertical: true)
                        .opacity(stage >= 2 ? 1 : 0)
                        .offset(y: stage >= 2 || reduceMotion ? 0 : 12)
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .onAppear { runStages() }
    }

    private func runStages() {
        for s in 1...2 {
            withAnimation(EcilyMotion.adapted(
                EcilyMotion.entry(at: s), reduceMotion: reduceMotion
            ).delay(EcilyMotion.beatDelay(s))) { stage = s }
        }
    }
}

// MARK: - Concept Beat

private struct ConceptBeat: View {
    let eyebrow: String
    let title: String
    let body_: String
    let visual: (type: LessonVisualType, caption: String)?
    let accent: Color
    let fg: Color
    let reduceMotion: Bool

    @State private var visibleLines = 0
    @State private var visualIn = false

    init(eyebrow: String = "THE IDEA", title: String, body: String,
         visual: (type: LessonVisualType, caption: String)?,
         accent: Color, fg: Color, reduceMotion: Bool) {
        self.eyebrow = eyebrow
        self.title = title
        self.body_ = body
        self.visual = visual
        self.accent = accent
        self.fg = fg
        self.reduceMotion = reduceMotion
    }

    /// Abbreviations whose trailing period is not a sentence boundary, 
    /// matched against the last word of a fragment after the ". " split.
    private static let abbreviations: Set<String> = [
        "u.s", "d.c", "vs", "e.g", "i.e", "etc", "a.m", "p.m"
    ]

    /// Naive ". " splitting mangles "U.S. economy" into two lines, so
    /// fragments that clearly end mid-sentence (known abbreviation, a single
    /// trailing initial like "J.P", or too short to be a sentence) are
    /// rejoined to the fragment that follows them.
    private var lines: [String] {
        var merged: [String] = []
        for fragment in body_.components(separatedBy: ". ") {
            let trimmed = fragment.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty else { continue }
            if let last = merged.last, Self.endsMidSentence(last) {
                merged[merged.count - 1] = last + ". " + trimmed
            } else {
                merged.append(trimmed)
            }
        }
        return merged.map { $0.hasSuffix(".") || $0.hasSuffix("!") || $0.hasSuffix("?") ? $0 : $0 + "." }
    }

    private static func endsMidSentence(_ fragment: String) -> Bool {
        if fragment.count < 4 { return true }
        if let lastWord = fragment.split(whereSeparator: \.isWhitespace).last,
           abbreviations.contains(lastWord.lowercased()) { return true }
        // A lone trailing initial ("J.P", "U.S"), capital letter right
        // after a period, means the split landed inside an abbreviation.
        let chars = Array(fragment)
        if let last = chars.last, last.isUppercase, chars[chars.count - 2] == "." { return true }
        return false
    }

    var body: some View {
        // Small screens scroll; larger screens keep the Spacer-centered layout
        // (minHeight pins the stack to the viewport so the spacers still work).
        GeometryReader { geo in
            ScrollView {
                content
                    .frame(minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Text(eyebrow)
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .tracking(2)
                .foregroundColor(accent)
            Text(title)
                .font(EcilyDesign.Fonts.display(26, weight: .black))
                .foregroundColor(fg)

            // Diagram leads, words support, the animated visual is the concept.
            if let v = visual {
                LessonVisualView(visualType: v.type, accentColor: accent, caption: v.caption)
                    .opacity(visualIn ? 1 : 0)
                    .scaleEffect(visualIn || reduceMotion ? 1.0 : 0.96)
            }

            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(lines.enumerated()), id: \.offset) { i, line in
                    Text(line)
                        .font(EcilyDesign.Fonts.display(17, weight: .medium))
                        .foregroundColor(fg.opacity(0.75))
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                        .opacity(i < visibleLines ? 1 : 0)
                        .offset(y: i < visibleLines || reduceMotion ? 0 : 10)
                }
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            withAnimation(EcilyMotion.adapted(
                EcilyMotion.entry(at: 0), reduceMotion: reduceMotion
            ).delay(EcilyMotion.beatDelay(1))) { visualIn = true }
            for i in 0..<lines.count {
                withAnimation(EcilyMotion.adapted(
                    EcilyMotion.entry(at: i), reduceMotion: reduceMotion
                ).delay(EcilyMotion.beatDelay(i + 2))) { visibleLines = i + 1 }
            }
        }
    }
}

// MARK: - Options Beat (predict + check share this)

private struct OptionsBeat: View {
    let eyebrow: String
    let prompt: String
    let options: [String]
    let correctIndex: Int
    let explanation: String
    /// Per-option rationale parallel to `options`, nil for predict beats
    /// and any bank question that hasn't been backfilled yet.
    var optionExplanations: [String]? = nil
    let accent: Color
    let fg: Color
    let isDark: Bool
    let streak: Int
    let reduceMotion: Bool
    @Binding var selected: Int?
    @Binding var checked: Bool

    @State private var visibleRows = 0
    @State private var shakeTrigger = 0
    @State private var burstTrigger = 0

    var body: some View {
        // Small screens scroll (option lists + explanation outgrow an SE);
        // larger screens keep the centered layout via the minHeight pin.
        GeometryReader { geo in
            ScrollView {
                content
                    .frame(minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer(minLength: 12)
            Text(eyebrow)
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .tracking(2)
                .foregroundColor(accent)
            Text(prompt)
                .font(EcilyDesign.Fonts.display(22, weight: .black))
                .foregroundColor(fg)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 10) {
                ForEach(Array(options.enumerated()), id: \.offset) { i, option in
                    optionRow(index: i, text: option)
                        .opacity(i < visibleRows ? 1 : 0)
                        .offset(y: i < visibleRows || reduceMotion ? 0 : 10)
                }
            }

            if checked {
                explanationPanel
                    .transition(.opacity.combined(with: .offset(y: 10)))
            }
            Spacer(minLength: 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(EcilyMotion.snap, value: checked)
        .onAppear {
            for i in 0..<options.count {
                withAnimation(EcilyMotion.adapted(
                    EcilyMotion.entry(at: i), reduceMotion: reduceMotion
                ).delay(EcilyMotion.beatDelay(i + 1))) { visibleRows = i + 1 }
            }
        }
        .onChange(of: checked) { _, isChecked in
            guard isChecked else { return }
            if selected == correctIndex {
                // The correct row gets the same mote burst the explore
                // canvases use when a goal lands, one celebration vocabulary.
                burstTrigger += 1
            } else if !reduceMotion {
                withAnimation(.linear(duration: 0.3)) { shakeTrigger += 1 }
            }
            // VoiceOver hears the verdict and the targeted rationale the
            // moment the panel appears, focus stays on the chosen row, so
            // without this the feedback would be silent until the user swipes.
            let verdict = selected == correctIndex ? "Correct." : "Not quite."
            AccessibilityNotification.Announcement("\(verdict) \(resolvedExplanation)").post()
        }
    }

    private func optionRow(index: Int, text: String) -> some View {
        let state = rowState(index: index)
        return Button {
            guard !checked else { return }
            Haptics.tap()
            selected = index
        } label: {
            HStack {
                Text(text)
                    .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                    .foregroundColor(fg)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                if state == .correct {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(EcilyDesign.Colors.success)
                        .symbolEffect(.bounce, value: checked)
                } else if state == .wrong {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(EcilyDesign.Colors.error)
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(rowFill(state))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(rowBorder(state), lineWidth: 1.5)
                    )
            )
            .scaleEffect(state == .correct && checked ? 1.02 : 1.0)
            .animation(EcilyMotion.snap, value: checked)
        }
        .buttonStyle(PressableButtonStyle())
        .overlay(alignment: .center) {
            if index == correctIndex {
                SuccessBurst(color: EcilyDesign.Colors.success,
                             trigger: burstTrigger, reduceMotion: reduceMotion)
            }
        }
        .modifier(ShakeEffect(travel: state == .wrong ? 7 : 0, shakes: 3,
                              animatableData: CGFloat(shakeTrigger)))
        .accessibilityLabel(text)
        .accessibilityAddTraits(selected == index ? .isSelected : [])
    }

    private enum RowState { case idle, picked, correct, wrong }

    private func rowState(index: Int) -> RowState {
        if checked {
            if index == correctIndex { return .correct }
            if index == selected { return .wrong }
            return .idle
        }
        return index == selected ? .picked : .idle
    }

    private func rowFill(_ s: RowState) -> Color {
        switch s {
        case .correct: return EcilyDesign.Colors.success.opacity(0.14)
        case .wrong:   return EcilyDesign.Colors.error.opacity(0.12)
        case .picked:  return accent.opacity(0.14)
        case .idle:    return fg.opacity(isDark ? 0.06 : 0.04)
        }
    }

    private func rowBorder(_ s: RowState) -> Color {
        switch s {
        case .correct: return EcilyDesign.Colors.success.opacity(0.7)
        case .wrong:   return EcilyDesign.Colors.error.opacity(0.7)
        case .picked:  return accent.opacity(0.8)
        case .idle:    return fg.opacity(0.10)
        }
    }

    private var explanationPanel: some View {
        let correct = selected == correctIndex
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(correct ? "Exactly." : "Not quite.")
                    .font(EcilyDesign.Fonts.display(13, weight: .black))
                    .foregroundColor(correct ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning)
                Spacer()
                if correct && streak >= 2 {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill").font(EcilyDesign.Fonts.sans(11, weight: .regular))
                        Text("\(streak) in a row")
                            .font(EcilyDesign.Fonts.display(12, weight: .bold))
                    }
                    .foregroundColor(EcilyDesign.Colors.streakFire)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Capsule().fill(EcilyDesign.Colors.streakFire.opacity(0.14)))
                    .transition(.scale.combined(with: .opacity))
                }
            }
            Text(resolvedExplanation)
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(fg.opacity(0.8))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(fg.opacity(isDark ? 0.07 : 0.05))
        )
        .accessibilityElement(children: .combine)
    }

    /// Targeted feedback: a wrong pick shows that option's rationale (why it
    /// tempts, why it fails); a right pick prefers the correct option's
    /// rationale. The generic explanation covers nil banks, ragged arrays,
    /// and empty entries.
    private var resolvedExplanation: String {
        guard let pick = selected, let perOption = optionExplanations else { return explanation }
        let index = pick == correctIndex ? correctIndex : pick
        guard perOption.indices.contains(index) else { return explanation }
        let targeted = perOption[index].trimmingCharacters(in: .whitespacesAndNewlines)
        return targeted.isEmpty ? explanation : targeted
    }
}

// MARK: - Shake Effect

/// Horizontal shake driven by an incrementing trigger, used on the wrongly
/// chosen answer row. Zero travel renders as identity for all other rows.
/// Internal (not file-private) so ReviewView can reuse the same wrong-answer
/// vocabulary instead of duplicating it.
struct ShakeEffect: GeometryEffect {
    var travel: CGFloat
    var shakes: CGFloat
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        guard travel > 0 else { return ProjectionTransform(.identity) }
        let x = travel * sin(animatableData * .pi * 2 * shakes)
        return ProjectionTransform(CGAffineTransform(translationX: x, y: 0))
    }
}

// MARK: - Interact Beat

private struct InteractBeat: View {
    let type: InteractiveType
    let prompt: String
    let accent: Color
    let fg: Color
    /// One-shot: fires once the learner has really engaged, a touch inside
    /// the sim's frame plus a short dwell, and unlocks Continue upstream.
    let onEngaged: () -> Void

    @State private var hasTouched = false
    @State private var dwellMet = false
    @State private var reported = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("TRY IT")
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .tracking(2)
                .foregroundColor(accent)
                .padding(.top, 12)
            Text(prompt)
                .font(EcilyDesign.Fonts.display(18, weight: .black))
                .foregroundColor(fg)

            simulator
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .strokeBorder(fg.opacity(0.10), lineWidth: 1)
                )
                // The simulators are sealed external views, so engagement is
                // observed from outside: simultaneousGesture sees any touch
                // landing in the sim's frame (minimumDistance 0 catches taps
                // and drags alike) without stealing it from the sim's own
                // controls.
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in registerTouch() }
                )
        }
        .task {
            // Forgiving dwell: ~3s on screen plus one real touch is enough, 
            // the gate blocks zero-touch skips, not honest exploration.
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            guard !Task.isCancelled else { return }
            dwellMet = true
            reportIfEngaged()
        }
    }

    private func registerTouch() {
        guard !hasTouched else { return }
        hasTouched = true
        reportIfEngaged()
    }

    private func reportIfEngaged() {
        guard hasTouched, dwellMet, !reported else { return }
        reported = true
        onEngaged()
    }

    @ViewBuilder
    private var simulator: some View {
        // isEmbedded hides each simulator's own header, the beat provides the
        // title and the lesson owns the close chrome, so the simulator's
        // dismiss would otherwise tear down the whole lesson cover.
        switch type {
        case .paycheck:         PaycheckCalculatorView(isEmbedded: true)
        case .compoundInterest: CompoundInterestView(isEmbedded: true)
        case .creditSimulator:  CreditScoreSimulatorView(isEmbedded: true)
        case .budgetSlider:     BudgetSliderView(isEmbedded: true)
        case .stockTrade:       StockTradeSimulatorView(isEmbedded: true)
        case .taxCalculator:    TaxCalculatorView(isEmbedded: true)
        case .resumeBuilder:    ResumeBuilderView(isEmbedded: true)
        case .mockInterview:    MockInterviewView(isEmbedded: true)
        case .debtCalculator:   LoanAmortizationView(isEmbedded: true)
        case .dragAndDrop, .quickPractice:
            NeedsWantsActivityView(isEmbedded: true)
        }
    }
}

// MARK: - Takeaway Beat

private struct TakeawayBeat: View {
    let body_: String
    let icon: String
    let steps: [TakeawayStep]
    let accent: Color
    let fg: Color
    let reduceMotion: Bool
    /// Deep link out of the lesson, the player owns dismissal and the
    /// notification handoff, the beat just reports which step was tapped.
    let onOpenDestination: (AppDestination) -> Void

    @State private var stage = 0

    init(body: String, icon: String, steps: [TakeawayStep], accent: Color, fg: Color,
         reduceMotion: Bool, onOpenDestination: @escaping (AppDestination) -> Void) {
        self.body_ = body
        self.icon = icon
        self.steps = steps
        self.accent = accent
        self.fg = fg
        self.reduceMotion = reduceMotion
        self.onOpenDestination = onOpenDestination
    }

    var body: some View {
        // Small screens scroll (body + steps outgrow an SE); larger screens
        // keep the Spacer-centered layout via the minHeight pin.
        GeometryReader { geo in
            ScrollView {
                content
                    .frame(minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 18) {
            Spacer()
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.sans(36, weight: .medium))
                .foregroundStyle(accent)
                .opacity(stage >= 1 ? 1 : 0)
            Text(body_)
                .font(EcilyDesign.Fonts.display(24, weight: .black))
                .foregroundColor(fg)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(stage >= 2 ? 1 : 0)
                .offset(y: stage >= 2 || reduceMotion ? 0 : 12)

            if !steps.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("DO THIS TODAY")
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                        .tracking(2)
                        .foregroundColor(accent)
                    // Steps that map to a place in the app render as tappable
                    // rows, chevron + accent tint, and jump straight there.
                    // Outside-world steps stay plain text.
                    ForEach(Array(steps.enumerated()), id: \.offset) { i, step in
                        if let destination = step.destination {
                            Button {
                                Haptics.tap()
                                onOpenDestination(destination)
                            } label: {
                                stepRow(index: i, text: step.text, linked: true)
                            }
                            .buttonStyle(PressableButtonStyle())
                            .accessibilityHint("Opens in the app")
                        } else {
                            stepRow(index: i, text: step.text, linked: false)
                        }
                    }
                }
                .opacity(stage >= 3 ? 1 : 0)
                .offset(y: stage >= 3 || reduceMotion ? 0 : 12)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            for s in 1...3 {
                withAnimation(EcilyMotion.adapted(
                    EcilyMotion.entry(at: s), reduceMotion: reduceMotion
                ).delay(EcilyMotion.beatDelay(s))) { stage = s }
            }
        }
    }

    private func stepRow(index: Int, text: String, linked: Bool) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(index + 1)")
                .font(EcilyDesign.Fonts.display(12, weight: .black))
                .foregroundColor(accent)
                .frame(width: 22, height: 22)
                .background(Circle().fill(accent.opacity(0.15)))
            Text(text)
                .font(EcilyDesign.Fonts.display(15, weight: linked ? .semibold : .medium))
                .foregroundColor(linked ? accent : fg.opacity(0.8))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            if linked {
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(EcilyDesign.Fonts.sans(12, weight: .semibold))
                    .foregroundColor(accent.opacity(0.7))
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Guess Beat

private struct GuessBeat: View {
    let config: GuessConfig
    let accent: Color
    let fg: Color
    let isDark: Bool
    let reduceMotion: Bool
    @Binding var committed: Bool
    let onEngaged: () -> Void

    var body: some View {
        // Small screens scroll (reveal panel outgrows an SE); larger screens
        // keep the centered layout via the minHeight pin.
        GeometryReader { geo in
            ScrollView {
                content
                    .frame(minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer(minLength: 12)
            Text("TAKE A GUESS")
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .tracking(2)
                .foregroundColor(accent)
            Text(config.prompt)
                .font(EcilyDesign.Fonts.display(22, weight: .black))
                .foregroundColor(fg)
                .fixedSize(horizontal: false, vertical: true)

            GuessSliderView(
                config: config, accent: accent, fg: fg, isDark: isDark,
                reduceMotion: reduceMotion, committed: $committed,
                onEngaged: onEngaged
            )
            Spacer(minLength: 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Explore Beat

private struct ExploreBeat: View {
    let challenge: ExploreChallenge
    let accent: Color
    let fg: Color
    let isDark: Bool
    let reduceMotion: Bool
    let onGoalMet: () -> Void

    var body: some View {
        // The canvases own vertical space (chart, gauge, buckets), scroll
        // keeps them whole on an SE instead of crushing the drag surface.
        GeometryReader { geo in
            ScrollView {
                content
                    .frame(minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer(minLength: 12)
            Text(challenge.eyebrow)
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .tracking(2)
                .foregroundColor(accent)

            ExploreCanvasView(
                challenge: challenge, accent: accent, fg: fg,
                isDark: isDark, reduceMotion: reduceMotion,
                onGoalMet: onGoalMet
            )
            Spacer(minLength: 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Bespoke Beat

private struct BespokeBeat: View {
    let lessonID: String
    let eyebrow: String
    let accent: Color
    let fg: Color
    let isDark: Bool
    let reduceMotion: Bool
    /// Reports stagesDone/totalStages (0...1) upward on every stage landing,
    /// so the lesson's top progress bar can fill fractionally through the
    /// canvas instead of sitting still for minutes.
    let onStageProgress: (Double) -> Void
    let onAllComplete: () -> Void

    @State private var stagesDone = 0
    @State private var burstTrigger = 0

    private var totalStages: Int { BespokeCanvasRegistry.stageCount(for: lessonID) }

    var body: some View {
        // Flagship canvases own real vertical space, scroll keeps the drag
        // surfaces whole on small screens.
        GeometryReader { geo in
            ScrollView {
                content
                    .frame(minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 14) {
            Spacer(minLength: 12)
            Text(eyebrow)
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .tracking(2)
                .foregroundColor(accent)

            ExploreStageDots(total: totalStages, current: stagesDone,
                             accent: accent, fg: fg, reduceMotion: reduceMotion)

            BespokeCanvasRegistry.view(
                for: lessonID,
                context: BespokeCanvasContext(
                    accent: accent, fg: fg, isDark: isDark,
                    reduceMotion: reduceMotion,
                    onStageComplete: { _ in
                        Haptics.success()
                        burstTrigger += 1
                        let done = stagesDone + 1
                        withAnimation(EcilyMotion.snap) { stagesDone = done }
                        onStageProgress(totalStages > 0 ? Double(done) / Double(totalStages) : 1)
                    },
                    onAllComplete: {
                        withAnimation(EcilyMotion.snap) {
                            stagesDone = totalStages
                        }
                        onStageProgress(1)
                        onAllComplete()
                    }
                )
            )
            .overlay(alignment: .center) {
                SuccessBurst(color: EcilyDesign.Colors.success,
                             trigger: burstTrigger, reduceMotion: reduceMotion)
            }
            Spacer(minLength: 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Progress Segment

/// One capsule of the top bar. Completed beats are solid accent, the current
/// beat shows a dim accent track, and, while a multi-stage bespoke canvas is
/// underway, an accent fill sweeping fractionally across it stage by stage.
private struct ProgressSegment: View {
    let isFilled: Bool
    let isCurrent: Bool
    /// 0...1 partial fill for the current beat when it exposes stages;
    /// nil keeps the binary fill.
    let fraction: Double?
    let accent: Color
    let fg: Color

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(trackColor)
                if let fraction, fraction > 0, !isFilled {
                    Capsule()
                        .fill(accent)
                        .frame(width: max(5, geo.size.width * min(fraction, 1)))
                }
            }
            .animation(EcilyMotion.fill, value: fraction)
        }
        .frame(height: 5)
    }

    private var trackColor: Color {
        if isFilled { return accent }
        if isCurrent { return accent.opacity(0.45) }
        return fg.opacity(0.10)
    }
}

// MARK: - Exit Confirm Sheet

/// The designed quit moment: a small house-style sheet in place of the stock
/// confirmation dialog, Cily worried, one honest line, Keep going as the
/// primary path. Same semantics as before: exiting abandons the beat run.
private struct ExitConfirmSheet: View {
    let accent: Color
    let onKeepGoing: () -> Void
    let onExit: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }

    var body: some View {
        VStack(spacing: 0) {
            CilyMascotView(size: 84, expression: .worried)
                .padding(.top, 30)
            Text("Leaving mid-lesson?")
                .font(EcilyDesign.Fonts.display(21, weight: .black))
                .foregroundColor(fg)
                .padding(.top, 18)
            Text("Your progress here won't save.")
                .font(EcilyDesign.Fonts.display(15, weight: .medium))
                .foregroundColor(fg.opacity(0.55))
                .padding(.top, 6)
            Spacer(minLength: 20)
            EcilyPrimaryCTA(title: "Keep going", accent: accent, isEnabled: true, fg: fg) {
                onKeepGoing()
            }
            Button {
                Haptics.tap()
                onExit()
            } label: {
                Text("Exit lesson")
                    .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                    .foregroundColor(fg.opacity(0.55))
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.top, 4)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
    }
}
