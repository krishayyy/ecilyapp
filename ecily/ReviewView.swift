//
//  ReviewView.swift
//  ecily
//
//  Daily Review — Leitner spaced repetition (1/3/7/14/30-day ladder, see
//  UserViewModel.reviewIntervalDays) over quiz questions from completed
//  lessons, interleaved across worlds. Presented from Home as a fullScreenCover.
//

import SwiftUI

// MARK: - Review Queue (selection logic)

enum ReviewQueue {
    static let sessionCap = 10     // max questions per session
    static let minSession = 4      // below this, top up with soonest-due items
    static let xpPerCorrect = 10

    struct Card: Identifiable {
        let question: QuizQuestion
        let lessonID: String
        let due: Date
        var id: String { question.id }
        /// World prefix of the lesson ID — "bc", "ws", "tt"… Drives interleaving.
        var worldPrefix: String { lessonID.components(separatedBy: "_").first ?? lessonID }
    }

    /// Full quiz bank of every completed lesson; unseeded questions are box 1, due now.
    static func allCards(for user: EcilyUser, now: Date = Date()) -> [Card] {
        user.completedLessons.flatMap { lessonID in
            LessonQuizBank.quiz(for: lessonID).map { q in
                Card(question: q, lessonID: lessonID,
                     due: user.reviewState[q.id]?.nextDue ?? now)
            }
        }
    }

    /// Due count shown on the Home card — capped at one session's worth.
    static func dueCount(for user: EcilyUser, now: Date = Date()) -> Int {
        min(allCards(for: user, now: now).filter { $0.due <= now }.count, sessionCap)
    }

    /// When the next batch unlocks (nil if nothing is scheduled yet).
    static func nextUnlock(for user: EcilyUser, now: Date = Date()) -> Date? {
        allCards(for: user, now: now).map(\.due).filter { $0 > now }.min()
    }

    /// Everything due now — topped up to `minSession` with the soonest-due upcoming items.
    static func buildSession(for user: EcilyUser, now: Date = Date()) -> [Card] {
        let cards = allCards(for: user, now: now)
        var pool = cards.filter { $0.due <= now }
        if pool.count < minSession {
            let upcoming = cards.filter { $0.due > now }.sorted { $0.due < $1.due }
            pool.append(contentsOf: upcoming.prefix(minSession - pool.count))
        }
        return interleaved(pool, cap: sessionCap)
    }

    /// Round-robin by world prefix (oldest-due first within a world) so consecutive questions change worlds.
    static func interleaved(_ cards: [Card], cap: Int) -> [Card] {
        var buckets = Dictionary(grouping: cards, by: \.worldPrefix)
            .mapValues { $0.sorted { $0.due < $1.due } }
        var order = buckets.keys.sorted {
            (buckets[$0]?.first?.due ?? .distantFuture) < (buckets[$1]?.first?.due ?? .distantFuture)
        }
        var result: [Card] = []
        while result.count < cap, !order.isEmpty {
            for key in order where result.count < cap {
                guard var list = buckets[key], !list.isEmpty else { continue }
                result.append(list.removeFirst())
                buckets[key] = list
            }
            order = order.filter { !(buckets[$0]?.isEmpty ?? true) }
        }
        return result
    }
}

// MARK: - Review View

struct ReviewView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var session: [ReviewQueue.Card] = []
    @State private var loaded = false
    @State private var index = 0
    @State private var selected: Int? = nil
    @State private var checked = false
    @State private var wasCorrect = false
    @State private var correctCount = 0
    @State private var boxesUp = 0
    @State private var showEnd = false
    @State private var endStage = 0
    @StateObject private var choreo = ChoreoBag()

    private var isDark: Bool { colorScheme == .dark }
    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }

    private var currentCard: ReviewQueue.Card? {
        session.indices.contains(index) ? session[index] : nil
    }

    private func world(for card: ReviewQueue.Card) -> World? {
        Curriculum.worlds.first { w in w.lessons.contains { $0.id == card.lessonID } }
    }

    /// Accent follows the current question's world — reinforces the interleave.
    private var accent: Color {
        currentCard.flatMap { world(for: $0)?.accentColor } ?? userVM.accentColor
    }

    var body: some View {
        ZStack {
            background
            if !loaded {
                ProgressView().tint(accent)
            } else if session.isEmpty {
                emptyState
            } else if showEnd {
                endView.transition(.opacity.combined(with: .scale(scale: 0.96)))
            } else {
                VStack(spacing: 0) {
                    topBar
                    questionContent.frame(maxWidth: .infinity, maxHeight: .infinity)
                    bottomButton
                }
            }
        }
        .animation(EcilyMotion.transition, value: index)
        .animation(EcilyMotion.transition, value: showEnd)
        .onAppear {
            guard !loaded, let user = userVM.user else { loaded = true; return }
            session = ReviewQueue.buildSession(for: user)
            loaded = true
        }
        .onDisappear { choreo.cancelAll() }
    }

    // MARK: - Chrome

    private var background: some View {
        ZStack {
            (isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase)
                .ignoresSafeArea()
            LinearGradient(
                colors: [accent.opacity(isDark ? 0.30 : 0.20), accent.opacity(0.05), .clear],
                startPoint: .topLeading,
                endPoint: UnitPoint(x: 0.9, y: 0.8)
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .animation(EcilyMotion.reveal, value: index)
        }
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            // Answers persist as they land, so leaving loses nothing — no exit confirmation.
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundColor(fg.opacity(0.6))
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(fg.opacity(0.07)))
            }
            .accessibilityLabel("Close review")

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(fg.opacity(0.10))
                    Capsule().fill(accent)
                        .frame(width: geo.size.width * progress)
                        .animation(EcilyMotion.fill, value: progress)
                }
            }
            .frame(height: 5)
            .accessibilityElement()
            .accessibilityLabel("Review progress")
            .accessibilityValue("Question \(min(index + 1, session.count)) of \(session.count)")
        }
        .padding(.horizontal, 20).padding(.top, 8)
    }

    private var progress: Double {
        session.isEmpty ? 0 : Double(index + (showEnd ? 1 : 0)) / Double(session.count)
    }

    // MARK: - Question

    @ViewBuilder
    private var questionContent: some View {
        if let card = currentCard {
            ReviewQuestionBeat(
                eyebrow: (world(for: card)?.name ?? "Review").uppercased(),
                question: card.question,
                accent: accent, fg: fg, isDark: isDark, reduceMotion: reduceMotion,
                selected: $selected, checked: $checked
            )
            .id(card.id)
            .transition(.asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .move(edge: .leading).combined(with: .opacity)
            ))
            .padding(.horizontal, 24)
        }
    }

    private var bottomButton: some View {
        let needsAnswer = !checked
        // CTA inherits the verdict — green after a correct check, same as lessons.
        let ctaAccent = (checked && wasCorrect) ? EcilyDesign.Colors.success : accent
        let title = needsAnswer ? "Check" : (index == session.count - 1 ? "Finish" : "Continue")

        return EcilyPrimaryCTA(title: title, accent: ctaAccent,
                               isEnabled: !needsAnswer || selected != nil, fg: fg) {
            if needsAnswer { checkAnswer() } else { advance() }
        }
        .animation(EcilyMotion.snap, value: checked)
        .padding(.horizontal, 24).padding(.bottom, 24)
    }

    // MARK: - Flow

    private func checkAnswer() {
        guard let card = currentCard, let pick = selected else { return }
        wasCorrect = pick == card.question.correctIndex
        if wasCorrect {
            correctCount += 1
            // "Box moved up" = correct on anything not already mastered.
            if (userVM.user?.reviewState[card.question.id]?.box ?? 1) < 5 { boxesUp += 1 }
            Haptics.success()
        } else {
            Haptics.error()
        }
        let answer = (id: card.question.id, correct: wasCorrect)
        Task { await userVM.recordReview(questionID: answer.id, correct: answer.correct) }
        withAnimation(EcilyMotion.snap) { checked = true }
    }

    private func advance() {
        if index == session.count - 1 {
            Haptics.heavy()
            let earned = correctCount * ReviewQueue.xpPerCorrect
            if earned > 0 { Task { await userVM.addXP(earned) } }
            withAnimation(EcilyMotion.reveal) { showEnd = true }
            return
        }
        Haptics.tap()
        selected = nil
        checked = false
        withAnimation(EcilyMotion.transition) { index += 1 }
    }

    // MARK: - End screen

    private var encouragement: String {
        let total = session.count
        if correctCount == total { return "Perfect recall. That's how it sticks for good." }
        if correctCount >= (total * 7) / 10 { return "Solid. The ones you missed come back tomorrow — that's the system working." }
        return "Tough round. Missing is literally how this works — those come back tomorrow, easier."
    }

    private var endView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "brain.head.profile")
                .font(EcilyDesign.Fonts.sans(56, weight: .regular)).foregroundStyle(accent)
                .opacity(endStage >= 1 ? 1 : 0)
                .scaleEffect(endStage >= 1 || reduceMotion ? 1.0 : 0.8)
            Text("Review done")
                .font(EcilyDesign.Fonts.display(28, weight: .black)).foregroundColor(fg)
                .opacity(endStage >= 2 ? 1 : 0)
                .offset(y: endStage >= 2 || reduceMotion ? 0 : 12)
            Text(encouragement)
                .font(EcilyDesign.Fonts.display(15, weight: .medium))
                .foregroundColor(fg.opacity(0.65))
                .multilineTextAlignment(.center).padding(.horizontal, 36)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(endStage >= 2 ? 1 : 0)
            HStack(spacing: 18) {
                chip(icon: "bolt.fill") {
                    RollingNumber(
                        value: endStage >= 3 ? Double(correctCount * ReviewQueue.xpPerCorrect) : 0,
                        font: EcilyDesign.Fonts.display(15, weight: .bold),
                        color: fg.opacity(0.85),
                        format: { "+\(Int($0.rounded())) XP" }
                    )
                }
                chip(icon: "target") { Text("\(correctCount)/\(session.count)").font(EcilyDesign.Fonts.display(15, weight: .bold)) }
                chip(icon: "arrow.up.circle.fill") { Text("\(boxesUp) up").font(EcilyDesign.Fonts.display(15, weight: .bold)) }
            }
            .opacity(endStage >= 3 ? 1 : 0)
            .offset(y: endStage >= 3 || reduceMotion ? 0 : 12)
            Spacer()
            EcilyPrimaryCTA(title: "Done", accent: accent, isEnabled: true, fg: fg) { dismiss() }
                .padding(.horizontal, 24).padding(.bottom, 24)
        }
        .onAppear { runEndStages() }
        .accessibilityElement(children: .contain)
    }

    private func chip<Content: View>(icon: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).font(EcilyDesign.Fonts.sans(13, weight: .regular))
            content()
        }
        .foregroundColor(fg.opacity(0.85))
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(Capsule().fill(fg.opacity(0.08)))
    }

    private func runEndStages() {
        endStage = 0
        for s in 1...3 {
            withAnimation(EcilyMotion.adapted(
                EcilyMotion.entry(at: s), reduceMotion: reduceMotion
            ).delay(EcilyMotion.beatDelay(s))) { endStage = s }
        }
        choreo.run(after: 0.35) { Haptics.success() }
    }

    // MARK: - Empty state

    private var emptySubline: String {
        if userVM.user?.completedLessons.isEmpty ?? true {
            return "Finish your first lesson and I'll start quizzing you on it here."
        }
        if let unlock = userVM.user.flatMap({ ReviewQueue.nextUnlock(for: $0) }) {
            return "Next batch unlocks \(unlock.formatted(.relative(presentation: .named)))."
        }
        return "Check back after your next lesson."
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "tray.fill")
                .font(EcilyDesign.Fonts.sans(44, weight: .medium))
                .foregroundStyle(accent.opacity(0.8))
            Text("Nothing due.")
                .font(EcilyDesign.Fonts.display(26, weight: .black)).foregroundColor(fg)
            Text("Your brain's doing the filing.")
                .font(EcilyDesign.Fonts.display(17, weight: .medium))
                .foregroundColor(fg.opacity(0.65))
            Text(emptySubline)
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(fg.opacity(0.45))
                .multilineTextAlignment(.center).padding(.horizontal, 40)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            EcilyPrimaryCTA(title: "Done", accent: accent, isEnabled: true, fg: fg) { dismiss() }
                .padding(.horizontal, 24).padding(.bottom, 24)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Question Beat (mirrors the lesson OptionsBeat grammar)

private struct ReviewQuestionBeat: View {
    let eyebrow: String
    let question: QuizQuestion
    let accent: Color
    let fg: Color
    let isDark: Bool
    let reduceMotion: Bool
    @Binding var selected: Int?
    @Binding var checked: Bool

    @State private var visibleRows = 0
    @State private var shakeTrigger = 0

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                content.frame(minHeight: geo.size.height)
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
            Text(question.question)
                .font(EcilyDesign.Fonts.display(22, weight: .black)).foregroundColor(fg)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 10) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { i, option in
                    optionRow(index: i, text: option)
                        .opacity(i < visibleRows ? 1 : 0)
                        .offset(y: i < visibleRows || reduceMotion ? 0 : 10)
                }
            }

            if checked {
                explanationPanel.transition(.opacity.combined(with: .offset(y: 10)))
            }
            Spacer(minLength: 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(EcilyMotion.snap, value: checked)
        .onAppear {
            for i in 0..<question.options.count {
                withAnimation(EcilyMotion.adapted(
                    EcilyMotion.entry(at: i), reduceMotion: reduceMotion
                ).delay(EcilyMotion.beatDelay(i + 1))) { visibleRows = i + 1 }
            }
        }
        // Wrong check → shake the picked row, same timing as the lesson player.
        .onChange(of: checked) { _, isChecked in
            guard isChecked else { return }
            if !reduceMotion, let sel = selected, sel != question.correctIndex {
                withAnimation(.linear(duration: 0.3)) { shakeTrigger += 1 }
            }
            // Same VoiceOver contract as the lesson player: the verdict and
            // targeted rationale are announced when the panel appears.
            let verdict = selected == question.correctIndex ? "Correct." : "Not quite."
            AccessibilityNotification.Announcement("\(verdict) \(explanationText)").post()
        }
    }

    private func optionRow(index: Int, text: String) -> some View {
        let state = rowState(index: index)
        let style = rowStyle(state)
        return Button {
            guard !checked else { return }
            Haptics.tap()
            selected = index
        } label: {
            optionLabel(index: index, text: text, state: state, style: style)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel(text)
        .accessibilityAddTraits(selected == index ? .isSelected : [])
    }

    private func optionLabel(index: Int, text: String, state: RowState,
                             style: (fill: Color, border: Color)) -> some View {
            HStack {
                Text(text)
                    .font(EcilyDesign.Fonts.display(15, weight: .semibold)).foregroundColor(fg)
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
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .fill(style.fill)
                    .overlay(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                            .strokeBorder(style.border, lineWidth: 1.5)
                    )
            )
            .scaleEffect(state == .correct && checked ? 1.02 : 1.0)
            // Same wrong-answer vocabulary as the lesson player (ShakeEffect
            // is defined in InteractiveLessonView and shared).
            .modifier(ShakeEffect(travel: state == .wrong ? 7 : 0, shakes: 3,
                                  animatableData: CGFloat(shakeTrigger)))
            .animation(EcilyMotion.snap, value: checked)
    }

    private enum RowState { case idle, picked, correct, wrong }

    private func rowState(index: Int) -> RowState {
        if checked {
            return index == question.correctIndex ? .correct : (index == selected ? .wrong : .idle)
        }
        return index == selected ? .picked : .idle
    }

    private func rowStyle(_ s: RowState) -> (fill: Color, border: Color) {
        switch s {
        case .correct: return (EcilyDesign.Colors.success.opacity(0.14), EcilyDesign.Colors.success.opacity(0.7))
        case .wrong:   return (EcilyDesign.Colors.error.opacity(0.12), EcilyDesign.Colors.error.opacity(0.7))
        case .picked:  return (accent.opacity(0.14), accent.opacity(0.8))
        case .idle:    return (fg.opacity(isDark ? 0.06 : 0.04), fg.opacity(0.10))
        }
    }

    /// Per-option rationale when the bank carries it, else the generic
    /// explanation. Mirrors the lesson player: ragged arrays and empty
    /// entries fall back to the generic explanation, never a blank panel.
    private var explanationText: String {
        guard let per = question.optionExplanations,
              let pick = selected, per.indices.contains(pick) else { return question.explanation }
        let targeted = per[pick].trimmingCharacters(in: .whitespacesAndNewlines)
        return targeted.isEmpty ? question.explanation : targeted
    }

    private var explanationPanel: some View {
        let correct = selected == question.correctIndex
        return VStack(alignment: .leading, spacing: 6) {
            Text(correct ? "Still got it." : "Not quite —")
                .font(EcilyDesign.Fonts.display(13, weight: .black))
                .foregroundColor(correct ? EcilyDesign.Colors.success : EcilyDesign.Colors.warning)
            Text(explanationText)
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(fg.opacity(0.8))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md).fill(fg.opacity(isDark ? 0.07 : 0.05)))
        .accessibilityElement(children: .combine)
    }
}
