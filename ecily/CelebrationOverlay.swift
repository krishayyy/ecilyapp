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

    @State private var didAppear = false
    @State private var iconRotation: Double = -8
    @State private var particlePhase: Double = 0

    var body: some View {
        ZStack {
            // Dim backdrop — tap anywhere to dismiss
            Color.black.opacity(didAppear ? 0.55 : 0)
                .ignoresSafeArea()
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
                .scaleEffect(didAppear ? 1.0 : 0.4)
                .opacity(didAppear ? 1 : 0)
                .blur(radius: 10)

            // Floating particles — gold motes drifting up
            ForEach(0..<14, id: \.self) { i in
                Circle()
                    .fill(kind.accent.opacity(0.7))
                    .frame(width: CGFloat.random(in: 3...6), height: CGFloat.random(in: 3...6))
                    .offset(
                        x: CGFloat(sin(particlePhase + Double(i)) * 80),
                        y: CGFloat(-particlePhase * 60) + CGFloat(i * 14) - 60
                    )
                    .opacity(didAppear ? (1 - particlePhase / 3) : 0)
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
                        .font(.system(size: 44, weight: .bold))
                        .foregroundStyle(kind.accent)
                        .rotationEffect(.degrees(iconRotation))
                }

                Text(kind.title)
                    .font(EcilyDesign.Fonts.display(34, weight: .black))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Text(kind.subtitle)
                    .font(EcilyDesign.Fonts.body(15))
                    .foregroundStyle(.white.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, EcilyDesign.Spacing.md)

                Button {
                    dismiss()
                } label: {
                    Text("Nice")
                        .font(EcilyDesign.Fonts.body(16, weight: .bold))
                        .foregroundStyle(EcilyDesign.Colors.darkBase)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.button)
                                .fill(kind.accent)
                        )
                }
                .padding(.top, EcilyDesign.Spacing.sm)
                .accessibilityLabel("Dismiss celebration")
            }
            .padding(EcilyDesign.Spacing.lg)
            .frame(maxWidth: 320)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.modal)
                    .fill(EcilyDesign.Colors.darkCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.modal)
                            .stroke(kind.accent.opacity(0.25), lineWidth: 1)
                    )
            )
            .shadow(color: kind.accent.opacity(0.25), radius: 30, y: 10)
            .scaleEffect(didAppear ? 1.0 : 0.94)
            .opacity(didAppear ? 1 : 0)
        }
        .onAppear {
            withAnimation(EcilyDesign.Animation.cinematic) {
                didAppear = true
            }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.70).delay(0.05)) {
                iconRotation = 0
            }
            withAnimation(.linear(duration: 3.0)) {
                particlePhase = 3.0
            }
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }

    private func dismiss() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(EcilyDesign.Animation.gentle) {
            didAppear = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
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
