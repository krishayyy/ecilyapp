//
//  MeetYouOnboardingView.swift
//  ecily
//
//  The front door to the tutor, rebuilt as an Opal-style conversation that flows
//  UPWARD. The bloom (our "stone") is pinned at the top and starts dim; you tap
//  to open it and it lights, then a transcript grows: the tutor's lines type out
//  in white and dim to grey as they rise; YOUR answers echo back in the accent
//  "cool color"; a few moment-lines glow in accent when they need to hit. The
//  active control (name field, choice capsules, the live payoff slider, sign-in)
//  lives in a fixed slot at the bottom. Every answer feeds a LearnerStateSeed.
//

import SwiftUI
import FirebaseAuth

// MARK: - Transcript line

/// One line in the conversation log. Color is DERIVED (not stored): a `.system`
/// line is white while it's the newest and dims to grey once a newer line lands;
/// `.echo` (the user's answer) and `.accent` (a moment that hits) stay accent.
struct TranscriptLine: Identifiable, Equatable {
    enum Style { case system, echo, accent }
    let id = UUID()
    let text: String
    var style: Style
    var big: Bool = false          // the name reveal / a hero line — larger serif
    var animate: Bool = true       // type it out vs. render instantly (history)
    static func == (a: TranscriptLine, b: TranscriptLine) -> Bool { a.id == b.id }
}

/// Lets the four answer enums share one capsule path without a switch.
private protocol ChoiceItem: Identifiable { var label: String { get }; var symbol: String { get } }
extension MeetYouStage: ChoiceItem {}
extension IncomeMode: ChoiceItem {}
extension MoneyFeeling: ChoiceItem {}
extension MoneyGoal: ChoiceItem {}

// MARK: - View

struct MeetYouOnboardingView: View {
    /// Called when the user finishes; hand the captured seed to whoever launched this.
    var onComplete: ((LearnerStateSeed) -> Void)? = nil

    @EnvironmentObject private var authVM: AuthViewModel
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var groq: GroqService

    /// Which interactive control is live in the bottom slot.
    private enum Step: Equatable { case opening, name, stage, income, feeling, goal, payoff, proof, signIn }
    private enum DebugStart { case none, stage, lesson, name }

    @State private var seed = LearnerStateSeed()
    @State private var scheme: ColorScheme = .light       // the black/white toggle
    @State private var lines: [TranscriptLine] = []
    @State private var step: Step = .opening
    @State private var controlVisible = false
    @State private var opened = false                     // tapped the stone open yet?
    @State private var bloomBeat: CGFloat = 1             // the bloom pulses on each answer
    @State private var debugMode: DebugStart = .none
    @State private var presentedLesson: LessonRef? = nil
    @State private var isLoadingApple = false
    @State private var isLoadingGoogle = false
    @State private var authError: String? = nil
    @FocusState private var nameFocused: Bool

    /// A resolved Curriculum lesson, ready to present.
    private struct LessonRef: Identifiable { let id: String; let world: World; let lesson: Lesson }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(debugStartBeat: Int = 0, startDark: Bool = false, onComplete: ((LearnerStateSeed) -> Void)? = nil) {
        self.onComplete = onComplete
        let args = ProcessInfo.processInfo.arguments
        _scheme = State(initialValue: (startDark || args.contains("-mu-dark")) ? .dark : .light)
        let auto = args.contains("-mu-lesson")
        let jumpStage = args.contains("-mu-stage")
        let jumpName = args.contains("-mu-name")
        if debugStartBeat > 0 || auto || jumpStage || jumpName {
            var s = LearnerStateSeed()
            if !jumpName { s.name = "Maya" }
            s.stage = .inSchool; s.income = .partTime
            s.monthly = 350; s.feeling = .stressed; s.goal = .invest
            _seed = State(initialValue: s)
            _opened = State(initialValue: true)
            _debugMode = State(initialValue: auto ? .lesson : (jumpName ? .name : .stage))
        }
    }

    private var palette: MeetYouPalette { MeetYouPalette(scheme: scheme) }

    // MARK: Body

    var body: some View {
        ZStack {
            palette.bg.ignoresSafeArea()

            // The stone (bloom) pinned near the top.
            VStack(spacing: 0) {
                bloomHeader
                Spacer(minLength: 0)
            }

            // The conversation + its control, centered in the screen as one unit.
            // Ignore the keyboard so it never re-centers and shoves content into
            // the bloom — the field sits high enough to stay clear.
            VStack(spacing: 0) {
                linesView
                controlSlot
            }
            .frame(maxWidth: .infinity)
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .preferredColorScheme(scheme)
        .overlay(alignment: .topTrailing) { themeToggle }
        .animation(.easeInOut(duration: 0.45), value: scheme)
        .fullScreenCover(item: $presentedLesson) { ref in
            InteractiveLessonView(world: ref.world, lesson: ref.lesson)
        }
        .onAppear { boot() }
    }

    // The bloom is our stone: pinned top, dim until tapped open, then lit.
    private var bloomHeader: some View {
        IridescentBloom(scheme: scheme, intensity: opened ? bloomBeat : 0.42)
            .frame(width: 134, height: 134)
            .opacity(opened ? 1 : 0.5)
            .padding(.top, 14)
            .padding(.bottom, 4)
            .animation(reduceMotion ? nil : .spring(response: 0.75, dampingFraction: 0.82), value: opened)
            .contentShape(Rectangle())
            .onTapGesture { if !opened { open() } }
            .accessibilityAddTraits(.isButton)
    }

    // Two FIXED slots: the prior line (faded) above the current one. Both sit at
    // a fixed position with reserved height, so content cross-FADES in place —
    // nothing slides up or re-centers. Just a clean dissolve between steps.
    private var linesView: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Prior line — faded, settled (never re-types).
            ZStack(alignment: .bottomLeading) {
                if let p = priorLine {
                    TranscriptLineView(line: settled(p), isNewest: false, palette: palette)
                        .id("prior-\(p.id.uuidString)")
                        .transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 50, maxHeight: 50, alignment: .bottomLeading)
            .opacity(0.4)

            // Current line — types out.
            ZStack(alignment: .bottomLeading) {
                if let c = lines.last {
                    TranscriptLineView(line: c, isNewest: true, palette: palette)
                        .id("cur-\(c.id.uuidString)")
                        .transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 78, maxHeight: 78, alignment: .bottomLeading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 32)
        .padding(.bottom, 22)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.4), value: lines.last?.id)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.4), value: priorLine?.id)
    }

    /// The line shown faded above the current one — the user's last answer or the
    /// last reaction. (The cold-open moment is cleared, so it's never a ghost.)
    private var priorLine: TranscriptLine? {
        guard lines.count >= 2 else { return nil }
        return lines[lines.count - 2]
    }

    /// A settled copy that renders instantly (so a line never re-types when it
    /// slides into the faded prior slot).
    private func settled(_ line: TranscriptLine) -> TranscriptLine {
        var l = line; l.animate = false; return l
    }

    // The control slot reserves its height even while empty, so swapping controls
    // (or briefly hiding one between steps) never collapses the layout and shoves
    // the lines around. Content just fades.
    private var controlSlot: some View {
        Group {
            if controlVisible {
                activeControl
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 300, alignment: .top)
        .padding(.horizontal, 30)
    }

    @ViewBuilder private var activeControl: some View {
        switch step {
        case .opening:
            Text("Tap to open")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(palette.soft)
                .padding(.vertical, 10)
                .contentShape(Rectangle())
                .onTapGesture { open() }
        case .name:    nameField
        case .stage:   capsules(MeetYouStage.allCases) { pickStage($0) }
        case .income:  capsules(IncomeMode.allCases) { pickIncome($0) }
        case .feeling: capsules(MoneyFeeling.allCases) { pickFeeling($0) }
        case .goal:    capsules(MoneyGoal.allCases) { pickGoal($0) }
        case .payoff:  MeetYouPayoffBeat(monthly: $seed.monthly, palette: palette) { commitPayoff() }
        case .proof:   GlassPill(title: "Start learning", palette: palette) { startLearning() }
        case .signIn:  signInControls
        }
    }

    // MARK: Boot / debug deep-link

    private func boot() {
        switch debugMode {
        case .none:
            // Cold open: the "Tap to open" hint sits in the slot, the stone waits.
            step = .opening; controlVisible = true
        case .stage, .lesson:
            // Jump into a populated, settled transcript at the first choice step.
            lines = [
                TranscriptLine(text: "Hey \(seed.firstName)", style: .echo, animate: false),
                TranscriptLine(text: "Where are you right now?", style: .system, animate: false),
            ]
            step = .stage; controlVisible = true
        case .name:
            // The name step alone — no cold-open ghost above it.
            lines = [TranscriptLine(text: "First, what should I call you?", style: .system, animate: false)]
            step = .name; controlVisible = true
        }
    }

    // MARK: Conversation engine

    /// Type out a system line (white → dims as the next lands), then run `then`.
    private func appendSystem(_ text: String, big: Bool = false, hold: Double = 0.6, then: (() -> Void)? = nil) {
        lines.append(TranscriptLine(text: text, style: .system, big: big))
        schedule(after: typeDuration(text) + hold, then)
    }

    /// Type out a moment line in the accent "cool color" — used when it needs to hit.
    private func appendAccent(_ text: String, hold: Double = 0.8, then: (() -> Void)? = nil) {
        lines.append(TranscriptLine(text: text, style: .accent))
        schedule(after: typeDuration(text) + hold, then)
    }

    /// Echo the user's own answer back into the log, in accent (no typing).
    private func appendEcho(_ text: String, big: Bool = false, hold: Double = 0.45, then: (() -> Void)? = nil) {
        lines.append(TranscriptLine(text: text, style: .echo, big: big, animate: false))
        schedule(after: hold, then)
    }

    private func typeDuration(_ text: String, speed: Double = 0.03) -> Double {
        reduceMotion ? 0 : Double(text.count) * speed
    }

    private func schedule(after t: Double, _ work: (() -> Void)?) {
        guard let work else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + t, execute: work)
    }

    private func showControl(_ s: Step) {
        step = s
        withAnimation(.spring(response: 0.55, dampingFraction: 0.92)) { controlVisible = true }
        if s == .name { DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { nameFocused = true } }
    }

    private func hideControl() {
        nameFocused = false
        withAnimation(.easeOut(duration: 0.25)) { controlVisible = false }
    }

    // The stone opens: it lights, and tells you who you are (not a stat — a mirror).
    private func open() {
        guard !opened else { return }
        Haptics.success(); EcilySound.play(.star2)
        hideControl()
        withAnimation(reduceMotion ? nil : .spring(response: 0.75, dampingFraction: 0.82)) { opened = true }
        schedule(after: 0.4) {
            appendAccent("The ones who get good with money just started paying attention. You just did.",
                         hold: 1.5) {
                // The cold-open moment fades out — it doesn't linger behind the bloom.
                withAnimation(.easeInOut(duration: 0.45)) { lines.removeAll() }
                schedule(after: 0.55) { askName() }
            }
        }
    }

    private func askName() {
        appendSystem("First, what should I call you?") { showControl(.name) }
    }

    private func submitName() {
        guard !seed.firstName.isEmpty else { return }
        hideControl(); pulseBloom(); Haptics.success()
        appendEcho("Hey \(seed.firstName)") { askStage() }
    }

    private func askStage() {
        appendSystem("Where are you right now?") { showControl(.stage) }
    }

    private func pickStage(_ s: MeetYouStage) {
        seed.stage = s; answered()
        appendEcho(s.label) {
            // Contextual stat: it only hits because it's about THEM, right now.
            if s == .inSchool {
                appendAccent("8 in 10 adults wish they'd learned this in high school. You're early.") { askIncome() }
            } else {
                appendSystem(s.reaction) { askIncome() }
            }
        }
    }

    private func askIncome() { appendSystem("Where's your money coming from?") { showControl(.income) } }
    private func pickIncome(_ m: IncomeMode) {
        seed.income = m; seed.monthly = m.suggestedMonthly; answered()
        appendEcho(m.label) { appendSystem(m.reaction) { askFeeling() } }
    }

    private func askFeeling() { appendSystem("How do you feel about money?") { showControl(.feeling) } }
    private func pickFeeling(_ f: MoneyFeeling) {
        seed.feeling = f; answered()
        appendEcho(f.label) { appendSystem(f.reaction) { askGoal() } }
    }

    private func askGoal() { appendSystem("If one money thing got easier, which one?") { showControl(.goal) } }
    private func pickGoal(_ g: MoneyGoal) {
        seed.goal = g; answered()
        appendEcho(g.label) { appendSystem(g.reaction) { askPayoff() } }
    }

    private func askPayoff() {
        appendSystem("One last thing.") { showControl(.payoff) }
    }
    private func commitPayoff() {
        answered()
        appendEcho("$\(Int(seed.monthly))/mo") {
            appendSystem("That's doable.") { proof() }
        }
    }

    // The close: it doesn't say it gets you, it shows it.
    private func proof() {
        let name = seed.firstName.isEmpty ? "you" : seed.firstName
        let line = seed.goal?.proofLine ?? "Let's make money make sense."
        let first = seed.goal?.firstLesson ?? "the part that matters most"
        appendSystem("Okay, \(name).", hold: 0.45) {
            appendAccent(line) {
                appendSystem("We'll start with \(first).") { showControl(.proof) }
            }
        }
    }

    /// Move to sign-in (save the plan we just built, then enter the app).
    private func startLearning() {
        Haptics.medium(); EcilySound.play(.tap)
        hideControl()
        appendSystem("Save your plan so it's here tomorrow.") { showControl(.signIn) }
    }

    /// Shared bookkeeping on every answer: hide the control, pulse the bloom.
    private func answered() {
        hideControl(); pulseBloom(); EcilySound.play(.water)
    }

    private func pulseBloom() {
        guard !reduceMotion else { return }
        withAnimation(.easeOut(duration: 0.28)) { bloomBeat = 1.07 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
            withAnimation(.easeInOut(duration: 0.9)) { bloomBeat = 1 }
        }
    }

    // MARK: Choice capsules

    private func capsules<T: ChoiceItem>(_ items: [T], pick: @escaping (T) -> Void) -> some View {
        VStack(spacing: 12) {
            ForEach(items) { item in
                ChoiceCapsule(symbol: item.symbol, label: item.label, palette: palette) { pick(item) }
            }
        }
    }

    // MARK: Name entry (reused machinery: invisible field owns the keyboard)

    private var nameField: some View {
        VStack(spacing: 14) {
            ZStack {
                TextField("", text: $seed.name)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
                    .focused($nameFocused)
                    .frame(width: 1, height: 1)
                    .opacity(0.01)
                    .onSubmit { submitName() }

                Text(seed.name.isEmpty ? "type your name" : seed.name)
                    .font(.system(size: 26, weight: .regular, design: .serif))
                    .foregroundColor(seed.name.isEmpty ? palette.soft : palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .padding(.horizontal, 22)
                    .background(
                        Capsule(style: .continuous)
                            .fill(palette.isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.025))
                            .overlay(Capsule(style: .continuous)
                                .strokeBorder(nameFocused ? palette.pillSelectedStroke : palette.pillStroke,
                                              lineWidth: nameFocused ? 1.4 : 1))
                    )
            }
            GlassPill(title: "Continue", enabled: !seed.firstName.isEmpty, palette: palette) { submitName() }
        }
        .contentShape(Rectangle())
        .onTapGesture { nameFocused = true }
    }

    // MARK: Sign in (the "save your plan" prompt is a transcript line now)

    private var signInControls: some View {
        VStack(spacing: 14) {
            if let authError {
                Text(authError)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .multilineTextAlignment(.center)
                    .transition(.opacity)
            }
            AuthButtonStack(isLoadingApple: isLoadingApple, isLoadingGoogle: isLoadingGoogle,
                            onApple: { complete(.apple) }, onGoogle: { complete(.google) })
            HStack(spacing: 5) {
                Image(systemName: "lock.fill").font(.system(size: 10, weight: .semibold))
                Text("Private by default. Your answers stay yours.")
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundColor(palette.soft)
            .padding(.top, 2)
            LegalLinksText()
            Button {
                Haptics.soft(); EcilySound.play(.tap); authVM.startGuestMode()
            } label: {
                Text("I'll explore first")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(palette.soft)
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.top, 2)
        }
    }

    // MARK: Theme toggle (black / white) — preserved

    private var themeToggle: some View {
        Button {
            Haptics.tap(); EcilySound.play(.tap)
            withAnimation(.easeInOut(duration: 0.45)) {
                scheme = (scheme == .dark) ? .light : .dark
            }
        } label: {
            Image(systemName: scheme == .dark ? "sun.max.fill" : "moon.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(palette.ink.opacity(0.55))
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(palette.isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.035))
                        .overlay(Circle().strokeBorder(palette.pillStroke, lineWidth: 1))
                )
        }
        .buttonStyle(PressableButtonStyle())
        .padding(.trailing, 22)
        .padding(.top, 6)
    }

    // MARK: Lesson handoff + persistence (preserved verbatim)

    private func findLesson(_ id: String) -> LessonRef? {
        for world in Curriculum.worlds {
            if let lesson = world.lessons.first(where: { $0.id == id }) {
                return LessonRef(id: id, world: world, lesson: lesson)
            }
        }
        return nil
    }

    private enum Provider { case apple, google }

    private func complete(_ provider: Provider) {
        if provider == .apple { isLoadingApple = true } else { isLoadingGoogle = true }
        authError = nil
        Task {
            do {
                if provider == .apple { try await authVM.signInWithApple() }
                else { try await authVM.signInWithGoogle() }
                if let uid = authVM.currentUser?.uid {
                    await userVM.loadUser(uid: uid)
                    if userVM.user == nil {
                        await userVM.createNewUser(uid: uid,
                                                   name: seed.firstName.isEmpty ? "Friend" : seed.firstName,
                                                   email: authVM.currentUser?.email ?? "")
                    }
                    await saveOnboarding()
                    onComplete?(seed)
                }
                Haptics.success(); EcilySound.play(.lessonComplete)
            } catch {
                withAnimation(EcilyMotion.snap) { authError = AuthViewModel.friendlyMessage(error) }
            }
            isLoadingApple = false; isLoadingGoogle = false
        }
    }

    /// Map the captured life-state onto the user record + stash the engine seed.
    private func saveOnboarding() async {
        let goals: [FinancialGoal] = [seed.financialGoal]
        let state = userVM.user?.state ?? EcilyUser.newUser(uid: "", name: "", email: "").state
        let age = ageFromStage(seed.stage)

        // Stash the engine inputs the dashboard's "Today" loop rebuilds from.
        let d = UserDefaults.standard
        d.set(seed.monthly, forKey: "engine_monthly")
        d.set(seed.feeling?.rawValue ?? "", forKey: "engine_feeling")
        d.set(seed.stage?.rawValue ?? "", forKey: "engine_stage")
        d.set(true, forKey: "ecily_seen_prologue")

        var handle = seed.firstName.lowercased().filter { $0.isLetter || $0.isNumber }
        if handle.isEmpty { handle = "friend" }
        for attempt in 0..<6 {
            let candidate = handle + String(Int.random(in: 100...9999))
            let saved = await userVM.updateOnboarding(
                age: age, state: state, situation: seed.situation, goals: goals,
                style: .normal, scheme: .dark, birthday: nil, username: candidate)
            if saved { break }
            if attempt == 5 {
                _ = await userVM.updateOnboarding(
                    age: age, state: state, situation: seed.situation, goals: goals,
                    style: .normal, scheme: .dark, birthday: nil, username: "")
            }
        }
        if let user = userVM.user {
            let (worldOrder, message) = await groq.generatePersonalizedPath(user: user)
            await userVM.storePersonalizedPath(worldOrder: worldOrder, message: message)
        }
    }

    private func ageFromStage(_ s: MeetYouStage?) -> Int {
        switch s {
        case .inSchool:    return 16
        case .justStarted: return 19
        case .fewYearsIn:  return 25
        case .figuringOut: return 21
        case .none:        return 18
        }
    }
}

// MARK: - Transcript line view

/// Renders one line. System lines type out (white) and dim to grey once they're
/// no longer the newest; echoes/accents stay in the "cool color."
private struct TranscriptLineView: View {
    let line: TranscriptLine
    let isNewest: Bool
    let palette: MeetYouPalette
    var onTick: () -> Void = {}

    private var systemColor: Color { isNewest ? palette.prompt : palette.reaction }

    private var lineFont: Font {
        if line.big { return .system(size: 32, weight: .light, design: .serif) }
        switch line.style {
        case .accent: return .system(size: 23, weight: .regular)
        case .echo:   return .system(size: 21, weight: .medium)
        case .system: return .system(size: 20, weight: .regular)
        }
    }

    var body: some View {
        Group {
            switch line.style {
            case .echo:
                Text(line.text)
                    .font(lineFont)
                    .foregroundStyle(palette.tintTextGradient)
            case .accent:
                if line.animate {
                    TypewriterText(text: line.text, font: lineFont, color: palette.tintSolid,
                                   alignment: .leading, speed: 0.03, haptics: true, onTick: onTick)
                } else {
                    Text(line.text).font(lineFont).foregroundColor(palette.tintSolid)
                }
            case .system:
                Group {
                    if line.animate {
                        TypewriterText(text: line.text, font: lineFont, color: systemColor,
                                       alignment: .leading, speed: 0.03, haptics: true, onTick: onTick)
                    } else {
                        Text(line.text).font(lineFont).foregroundColor(systemColor)
                    }
                }
                .animation(.easeInOut(duration: 0.5), value: isNewest)
            }
        }
        .lineSpacing(3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Choice capsule (Opal-style: frosted dark row + one calm icon)

struct ChoiceCapsule: View {
    let symbol: String
    let label: String
    let palette: MeetYouPalette
    let action: () -> Void

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        Button {
            Haptics.soft(); EcilySound.play(.tap); action()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(palette.tintSolid.opacity(palette.isDark ? 0.16 : 0.12))
                        .frame(width: 34, height: 34)
                    Image(systemName: symbol)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(palette.tintSolid)   // single calm tint, never a gradient
                }
                Text(label)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(palette.ink.opacity(palette.isDark ? 0.92 : 0.84))
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 13)
            .padding(.horizontal, 16)
            .background(capsuleBackground)
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var capsuleBackground: some View {
        Capsule(style: .continuous)
            .fill(palette.isDark
                  ? AnyShapeStyle(EcilyDesign.glass(.ultraThinMaterial, solid: palette.pillSolid,
                                                    reduceTransparency: reduceTransparency))
                  : AnyShapeStyle(Color.white))
            .overlay(Capsule(style: .continuous).strokeBorder(palette.pillStroke, lineWidth: 1))
            .shadow(color: .black.opacity(palette.isDark ? 0.22 : 0.05), radius: 9, y: 3)
    }
}

#if DEBUG
#Preview { MeetYouOnboardingView() }
#endif
