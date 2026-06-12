// SwipeSortGameView.swift
// ecily — Episode 1: Needs vs Wants.
// Swipe right to keep it (NEED). Swipe left to toss it (WANT).
// Ten items. Zero mercy for wrong answers.

import SwiftUI

struct SwipeSortGameView: View {
    let challenge: SwipeSortChallenge
    let accentColor: Color
    let onComplete: (GameResult) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var currentIndex = 0
    @State private var dragOffset: CGSize = .zero
    @State private var cardRotation: Double = 0
    @State private var showFeedback = false
    @State private var feedbackCorrect = false
    @State private var feedbackText = ""
    @State private var correctCount = 0
    @State private var currentCombo = 0
    @State private var bestCombo = 0
    @State private var cardScale: CGFloat = 1.0
    @State private var appeared = false
    @State private var headerVisible = false
    // In-flight guard — a card can only be graded once per swipe, no matter how
    // fast the gesture and accessibility actions stack up.
    @State private var isCommitting = false
    @State private var advanceTask: Task<Void, Never>? = nil

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var cardSurface: Color   { isDark ? .white.opacity(0.07) : Color.white }
    private var cardBorder: Color    { isDark ? .white.opacity(0.12) : Color(hex: "#1A1A1A").opacity(0.08) }

    private let swipeThreshold: CGFloat = 90
    private var currentItem: SwipeSortChallenge.Item? {
        guard currentIndex < challenge.items.count else { return nil }
        return challenge.items[currentIndex]
    }
    private var swipeDirection: SwipeDirection {
        if dragOffset.width > 30 { return .right }
        if dragOffset.width < -30 { return .left }
        return .none
    }

    private enum SwipeDirection { case right, left, none }

    var body: some View {
        VStack(spacing: 0) {
            header
            progressBar
                .padding(.horizontal, 24)
                .padding(.top, 16)
            Spacer()
            cardStack
            Spacer()
            sortButtons
                .padding(.horizontal, EcilyDesign.Spacing.screenH)
            hintLabel
                .padding(.top, EcilyDesign.Spacing.md)
                .padding(.bottom, 48)
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.80).delay(0.1)) { appeared = true }
            withAnimation(.spring(response: 0.45, dampingFraction: 0.80).delay(0.2)) { headerVisible = true }
        }
        .onDisappear { advanceTask?.cancel() }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("NEEDS VS WANTS")
                    .font(EcilyDesign.Typography.caption(.black))
                    .tracking(2.2)
                    .foregroundStyle(accentColor.opacity(0.75))
                HStack(spacing: 6) {
                    ForEach(0..<challenge.items.count, id: \.self) { i in
                        Circle()
                            .fill(i < currentIndex
                                  ? accentColor
                                  : (i == currentIndex ? accentColor.opacity(0.50) : (isDark ? Color.white.opacity(0.15) : Color(hex: "#1A1A1A").opacity(0.12))))
                            .frame(width: 6, height: 6)
                            .animation(.spring(response: 0.28), value: currentIndex)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Progress")
                .accessibilityValue("\(min(currentIndex, challenge.items.count)) of \(challenge.items.count) sorted")
            }
            Spacer()
            comboBadge
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .opacity(headerVisible ? 1 : 0)
        .offset(y: headerVisible ? 0 : -10)
    }

    private var comboBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "bolt.fill")
                .font(EcilyDesign.Fonts.sans(11, weight: .bold))
            Text("×\(currentCombo)")
                .font(EcilyDesign.Fonts.mono(15, weight: .black))
        }
        .foregroundStyle(currentCombo >= 3 ? EcilyDesign.Colors.gold : textSecondary)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(
            Capsule()
                .fill(currentCombo >= 3
                      ? EcilyDesign.Colors.gold.opacity(isDark ? 0.14 : 0.10)
                      : (isDark ? Color.white.opacity(0.07) : Color(hex: "#1A1A1A").opacity(0.05)))
                .overlay(Capsule().strokeBorder(currentCombo >= 3
                                                ? EcilyDesign.Colors.gold.opacity(0.30)
                                                : cardBorder, lineWidth: 1))
        )
        .animation(.spring(response: 0.30, dampingFraction: 0.80), value: currentCombo)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Combo")
        .accessibilityValue("\(currentCombo)")
    }

    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(isDark ? Color.white.opacity(0.10) : Color(hex: "#1A1A1A").opacity(0.08))
                    .frame(height: 4)
                Capsule()
                    .fill(accentColor)
                    .frame(width: geo.size.width * CGFloat(currentIndex) / CGFloat(challenge.items.count), height: 4)
                    .animation(.spring(response: 0.45, dampingFraction: 0.82), value: currentIndex)
            }
        }
        .frame(height: 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Progress")
        .accessibilityValue("\(min(currentIndex, challenge.items.count)) of \(challenge.items.count) sorted")
    }

    // MARK: - Card Stack

    private var cardStack: some View {
        ZStack {
            if let item = currentItem {
                sortCard(item: item)
                    .offset(dragOffset)
                    .rotationEffect(.degrees(cardRotation))
                    .scaleEffect(cardScale)
                    .gesture(dragGesture)
                    .overlay(swipeOverlay)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(item.label)
                    .accessibilityValue("Item \(currentIndex + 1) of \(challenge.items.count)")
                    .accessibilityHint("Sort this item as a need or a want")
                    .accessibilityAction(named: "Sort as Need") { commitSwipe(isNeed: true) }
                    .accessibilityAction(named: "Sort as Want") { commitSwipe(isNeed: false) }
                    .transition(reduceMotion ? .opacity : .asymmetric(
                        insertion: .opacity.combined(with: .offset(y: 24)),
                        removal: .opacity
                    ))
                    .id(item.id)
            } else {
                allDoneCard
            }
        }
        .animation(.spring(response: 0.40, dampingFraction: 0.80), value: currentIndex)
    }

    private func sortCard(item: SwipeSortChallenge.Item) -> some View {
        VStack(spacing: 20) {
            Image(systemName: item.icon)
                .font(EcilyDesign.Fonts.sans(52, weight: .semibold))
                .foregroundStyle(accentColor)

            Text(item.label)
                .font(EcilyDesign.Typography.title(.black))
                .foregroundStyle(textPrimary)
                .tracking(-0.3)

            if showFeedback {
                Text(feedbackText)
                    .font(EcilyDesign.Typography.label(.medium))
                    .foregroundStyle(textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .transition(.opacity.combined(with: .offset(y: 6)))
            }
        }
        .padding(32)
        .frame(width: 300, height: 300)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(cardSurface)
                .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(cardBorder, lineWidth: 1))
                .shadow(color: accentColor.opacity(isDark ? 0.08 : 0.06), radius: 24, y: 8)
        )
    }

    private var swipeOverlay: some View {
        ZStack {
            // NEED (right)
            RoundedRectangle(cornerRadius: 28)
                .fill(EcilyDesign.Colors.wallStreetGreen.opacity(min(dragOffset.width / 100, 1) * 0.22))
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .strokeBorder(EcilyDesign.Colors.wallStreetGreen.opacity(min(dragOffset.width / 100, 1) * 0.6), lineWidth: 2)
                )
                .opacity(dragOffset.width > 0 ? 1 : 0)

            Text("NEED")
                .font(EcilyDesign.Fonts.display(22, weight: .black))
                .tracking(3)
                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                .opacity(min(dragOffset.width / swipeThreshold, 1))
                .rotationEffect(.degrees(-12))

            // WANT (left)
            RoundedRectangle(cornerRadius: 28)
                .fill(EcilyDesign.Colors.creditPink.opacity(min(-dragOffset.width / 100, 1) * 0.22))
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .strokeBorder(EcilyDesign.Colors.creditPink.opacity(min(-dragOffset.width / 100, 1) * 0.6), lineWidth: 2)
                )
                .opacity(dragOffset.width < 0 ? 1 : 0)

            Text("WANT")
                .font(EcilyDesign.Fonts.display(22, weight: .black))
                .tracking(3)
                .foregroundStyle(EcilyDesign.Colors.creditPink)
                .opacity(min(-dragOffset.width / swipeThreshold, 1))
                .rotationEffect(.degrees(12))
        }
        .frame(width: 300, height: 300)
    }

    private var allDoneCard: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(EcilyDesign.Fonts.sans(52, weight: .regular))
                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
            Text("ALL SORTED")
                .font(EcilyDesign.Fonts.display(24, weight: .black))
                .foregroundStyle(textPrimary)
        }
        .frame(width: 300, height: 300)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(cardSurface)
                .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(cardBorder, lineWidth: 1))
        )
    }

    // MARK: - Drag Gesture

    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                dragOffset = value.translation
                cardRotation = Double(value.translation.width) / 18.0
            }
            .onEnded { value in
                let x = value.translation.width
                if x > swipeThreshold {
                    commitSwipe(isNeed: true)
                } else if x < -swipeThreshold {
                    commitSwipe(isNeed: false)
                } else {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.80)) {
                        dragOffset = .zero
                        cardRotation = 0
                    }
                }
            }
    }

    private func commitSwipe(isNeed: Bool) {
        guard let item = currentItem, !isCommitting else { return }
        isCommitting = true
        let correct = item.isNeed == isNeed
        let flyX: CGFloat = isNeed ? 500 : -500

        if correct {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            correctCount += 1
            currentCombo += 1
            bestCombo = max(bestCombo, currentCombo)
        } else {
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            currentCombo = 0
            feedbackText = item.explanation
            withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) { showFeedback = true }
        }

        // VoiceOver: result + running score in one announcement, regardless of
        // whether the commit came from a swipe, a tap button, or a custom action.
        let outcome = correct
            ? "Correct. \(item.label) is a \(item.isNeed ? "need" : "want")."
            : "Incorrect. \(item.explanation)"
        announce("\(outcome) \(correctCount) of \(currentIndex + 1) correct so far.")

        if reduceMotion {
            // Reduce Motion: no card fly-off — settle in place and crossfade out.
            withAnimation(.easeOut(duration: 0.18)) { cardScale = 0.94 }
        } else {
            withAnimation(.spring(response: 0.30, dampingFraction: 0.80)) {
                dragOffset = CGSize(width: flyX, height: dragOffset.height * 0.5)
                cardRotation = isNeed ? 20 : -20
                cardScale = 0.94
            }
        }

        // Single cancellable advance — cancelled on disappear so a stale timer
        // can never grade twice, skip a card, or fire onComplete more than once.
        advanceTask?.cancel()
        advanceTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(380))
            guard !Task.isCancelled else { return }
            showFeedback = false
            dragOffset = .zero
            cardRotation = 0
            cardScale = 1.0
            currentIndex += 1
            isCommitting = false

            if currentIndex >= challenge.items.count {
                try? await Task.sleep(for: .milliseconds(550))
                guard !Task.isCancelled else { return }
                let score = Int(Double(correctCount) / Double(challenge.items.count) * 80)
                    + min(bestCombo * 2, 20)
                announce("All sorted. \(correctCount) of \(challenge.items.count) correct.")
                onComplete(GameResult(
                    score: min(score, 100),
                    bestCombo: bestCombo,
                    totalCorrect: correctCount,
                    totalItems: challenge.items.count
                ))
            }
        }
    }

    // MARK: - Tap Sorting (universal alternative to swiping)

    // Always-visible buttons — same commit handler as the swipe gesture and the
    // VoiceOver custom actions. Primary path for Switch Control, Voice Control,
    // and anyone who'd rather tap than swipe.
    private var sortButtons: some View {
        HStack(spacing: EcilyDesign.Spacing.md) {
            sortButton("Want", color: EcilyDesign.Colors.creditPink, isNeed: false)
            sortButton("Need", color: EcilyDesign.Colors.wallStreetGreen, isNeed: true)
        }
        .opacity(appeared ? 1 : 0)
        .animation(.easeOut(duration: 0.35).delay(0.3), value: appeared)
    }

    private func sortButton(_ title: String, color: Color, isNeed: Bool) -> some View {
        Button { commitSwipe(isNeed: isNeed) } label: {
            Text(title.uppercased())
                .font(EcilyDesign.Typography.label(.black))
                .tracking(1.5)
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(
                    Capsule()
                        .fill(color.opacity(isDark ? 0.14 : 0.10))
                        .overlay(Capsule().strokeBorder(color.opacity(0.30), lineWidth: 1))
                )
                .contentShape(Capsule())
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(currentItem == nil || isCommitting)
        .accessibilityLabel("Sort as \(title)")
        .accessibilityInputLabels([title, "Sort as \(title)"])
    }

    private func announce(_ message: String) {
        UIAccessibility.post(notification: .announcement, argument: message)
    }

    // MARK: - Hint

    private var hintLabel: some View {
        HStack(spacing: 20) {
            Label("NEED", systemImage: "arrow.right")
                .font(EcilyDesign.Typography.caption(.black))
                .tracking(1.5)
                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.70))
            Text("·")
                .foregroundStyle(textSecondary.opacity(0.40))
            Label("WANT", systemImage: "arrow.left")
                .font(EcilyDesign.Typography.caption(.black))
                .tracking(1.5)
                .foregroundStyle(EcilyDesign.Colors.creditPink.opacity(0.70))
                .environment(\.layoutDirection, .rightToLeft)
        }
        .opacity(appeared ? 1 : 0)
        .animation(.easeOut(duration: 0.35).delay(0.4), value: appeared)
    }
}
