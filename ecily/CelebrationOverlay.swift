//
//  CelebrationOverlay.swift
//  ecily
//
//  Reusable big-moment overlay: level-up, lesson complete, streak saved.
//  Self-contained — uses EcilyDesign tokens, haptics, and a cancel-on-tap dismiss.
//  Attach via `.celebration(kind:)` modifier on any view.
//

import SwiftUI

enum CelebrationKind: Equatable {
    case levelUp(newLevel: Int)
    case lessonDone(xp: Int, coins: Int)
    case streakSaved(days: Int)
    case purchase(itemName: String)

    var icon: String {
        switch self {
        case .levelUp:       return "star.fill"
        case .lessonDone:    return "checkmark.seal.fill"
        case .streakSaved:   return "flame.fill"
        case .purchase:      return "sparkles"
        }
    }

    var title: String {
        switch self {
        case .levelUp(let lvl):   return "Level \(lvl)"
        case .lessonDone:         return "Lesson complete"
        case .streakSaved(let d): return "\(d)-day streak"
        case .purchase:           return "Unlocked"
        }
    }

    var subtitle: String {
        switch self {
        case .levelUp:                 return "You leveled up. Keep going."
        case .lessonDone(let xp, let c): return "+\(xp) XP · +\(c) coins"
        case .streakSaved:              return "Don't break the chain."
        case .purchase(let n):          return n
        }
    }

    var accent: Color {
        switch self {
        case .levelUp:     return EcilyDesign.Colors.gold
        case .lessonDone:  return EcilyDesign.Colors.success
        case .streakSaved: return EcilyDesign.Colors.streakFire
        case .purchase:    return EcilyDesign.Colors.gold
        }
    }
}

struct CelebrationOverlay: View {
    let kind: CelebrationKind
    let onDismiss: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var didAppear = false
    @State private var isDismissing = false
    @State private var iconRotation: Double = -8
    @State private var motesAlive = true
    @State private var startDate = Date()

    private var isDark: Bool { colorScheme == .dark }

    /// Per-particle spec — seeded ONCE at init so SwiftUI re-renders never
    /// re-roll sizes or positions (no mid-celebration jitter).
    private struct Mote: Identifiable {
        let id: Int
        let size: CGFloat
        let x0: CGFloat
        let speed: Double
        let delay: Double
        let drift: Double
    }

    private let motes: [Mote] = (0..<12).map { i in
        Mote(
            id: i,
            size: CGFloat.random(in: 2.5...5.5),
            x0: CGFloat.random(in: -130...130),
            speed: Double.random(in: 0.7...1.3),
            delay: Double.random(in: 0...0.4),
            drift: Double.random(in: 0...(2 * .pi))
        )
    }

    var body: some View {
        ZStack {
            // Dim backdrop — material depth, tap anywhere to dismiss
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(Color.black.opacity(isDark ? 0.40 : 0.25))
                .ignoresSafeArea()
                .opacity(didAppear ? 1 : 0)
                .onTapGesture { dismiss() }

            // Radial glow behind the card
            Circle()
                .fill(
                    RadialGradient(
                        colors: [kind.accent.opacity(0.35), .clear],
                        center: .center,
                        startRadius: 20,
                        endRadius: 220
                    )
                )
                .frame(width: 440, height: 440)
                // Reduce motion: the glow fades in place — no expanding bloom.
                .scaleEffect(didAppear ? 1.0 : (reduceMotion ? 1.0 : 0.4))
                .opacity(didAppear ? 1 : 0)
                .blur(radius: 10)
                .allowsHitTesting(false)

            // Floating particles — accent motes drifting up, per-particle physics.
            if !reduceMotion && motesAlive {
                TimelineView(.animation) { timeline in
                    let t = timeline.date.timeIntervalSince(startDate)
                    ZStack {
                        ForEach(motes) { mote in
                            let life = max(0, t - mote.delay)
                            let fade = max(0, 1 - (life / 2.2))
                            Circle()
                                .fill(kind.accent.opacity(0.7))
                                .frame(width: mote.size, height: mote.size)
                                .offset(
                                    x: mote.x0 + CGFloat(sin(t * 1.4 + mote.drift)) * 14,
                                    y: CGFloat(-life * mote.speed * 70)
                                )
                                .opacity(didAppear ? fade * fade : 0) // ease-out fade
                        }
                    }
                }
                .allowsHitTesting(false)
            }

            // Main card
            VStack(spacing: EcilyDesign.Spacing.md) {
                ZStack {
                    Circle()
                        .fill(kind.accent.opacity(0.15))
                        .frame(width: 96, height: 96)
                    Circle()
                        .stroke(kind.accent.opacity(0.35), lineWidth: 1)
                        .frame(width: 96, height: 96)
                    Image(systemName: kind.icon)
                        .font(EcilyDesign.Fonts.sans(44, weight: .bold))
                        .foregroundStyle(kind.accent)
                        .rotationEffect(.degrees(iconRotation))
                }

                Text(kind.title)
                    .font(EcilyDesign.Fonts.display(34, weight: .black))
                    .foregroundStyle(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                    .multilineTextAlignment(.center)

                Text(kind.subtitle)
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundStyle(isDark ? .white.opacity(0.65) : Color(hex: "#1A1A1A").opacity(0.55))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, EcilyDesign.Spacing.md)

                Button {
                    dismiss()
                } label: {
                    Text("Nice")
                        .font(EcilyDesign.Fonts.body(16, weight: .bold))
                        .foregroundStyle(isDark ? EcilyDesign.Colors.darkBase : .white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.button)
                                .fill(kind.accent)
                        )
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.top, EcilyDesign.Spacing.sm)
                .accessibilityLabel("Dismiss celebration")
            }
            .padding(EcilyDesign.Spacing.lg)
            .frame(maxWidth: 320)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.modal)
                    .fill(isDark ? EcilyDesign.Colors.darkCard : Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.modal)
                            .stroke(kind.accent.opacity(0.25), lineWidth: 1)
                    )
            )
            .shadow(color: kind.accent.opacity(0.25), radius: 30, y: 10)
            // Exit continues the entry's momentum: in from 0.94, out through 1.02.
            // Reduce motion: pure crossfade — the card holds its place.
            .scaleEffect(cardScale)
            .opacity(didAppear ? 1 : 0)
        }
        .onAppear {
            startDate = Date()
            withAnimation(reduceMotion ? EcilyDesign.Animation.gentle : EcilyMotion.cinematic) {
                didAppear = true
            }
            if reduceMotion {
                iconRotation = 0
            } else {
                // 0.5/0.70 literal → heroDrop (0.52/0.68): within tolerance.
                withAnimation(EcilyMotion.heroDrop.delay(0.05)) {
                    iconRotation = 0
                }
            }
            EcilyFeel.success()
        }
        // Motes are a moment, not an ambience — kill the layer once they've
        // faded. `.task` cancels with the view, so the write can never land
        // after the overlay is dismissed.
        .task {
            try? await Task.sleep(nanoseconds: 2_600_000_000)
            guard !Task.isCancelled else { return }
            motesAlive = false
        }
    }

    private var cardScale: CGFloat {
        if didAppear { return 1.0 }
        if reduceMotion { return 1.0 }
        return isDismissing ? 1.02 : 0.94
    }

    private func dismiss() {
        guard !isDismissing else { return }
        isDismissing = true
        EcilyFeel.tap()
        withAnimation(reduceMotion ? EcilyDesign.Animation.gentle : EcilyMotion.transition) {
            didAppear = false
        }
        // Hand control back once the fade has perceptually settled (~0.3s).
        // Unstructured on purpose: removal must complete even if SwiftUI
        // tears the overlay down first — clearing the binding is idempotent.
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 300_000_000)
            onDismiss()
        }
    }
}

// MARK: - View modifier for ergonomic attachment

extension View {
    /// Attach a celebration overlay. Pass a `Binding<CelebrationKind?>`; set to non-nil to show.
    func celebration(_ kind: Binding<CelebrationKind?>) -> some View {
        ZStack {
            self
            if let active = kind.wrappedValue {
                CelebrationOverlay(kind: active) { kind.wrappedValue = nil }
                    .transition(.opacity)
                    .zIndex(999)
            }
        }
    }
}
