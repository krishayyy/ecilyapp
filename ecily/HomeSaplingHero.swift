//
//  HomeSaplingHero.swift
//  ecily
//
//  The carried endowment. The seed the user planted at the end of onboarding
//  follows them into Home as a living thing they tend: it grows a stage with
//  every few lessons, its canopy fills with the colors of the worlds they've
//  finished, and it wilts (leans + desaturates) when the streak breaks, never
//  dead, only thirsty. Tapping it routes to the next lesson: the literal act
//  of watering it. Reuses SeedView so the metaphor object is the same one,
//  start to finish.
//

import SwiftUI

struct HomeSaplingHero: View {
    let completedLessons: Int
    let totalLessons: Int
    /// Accent colors of worlds the user has fully completed, these tint the
    /// sapling's branch tips, so "branches = worlds" becomes literally true.
    let completedWorldColors: [Color]
    let streak: Int
    let aliveToday: Bool
    let accent: Color
    let isDark: Bool
    let onTend: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse: CGFloat = 1.0
    @State private var appeared = false

    // MARK: - Derived state

    /// Growth advances on real work, a fresh account is a bare seed, and the
    /// label upgrades (SEED → SPROUT → SAPLING) are themselves a small reward.
    private var stage: SeedStage {
        switch completedLessons {
        case 0:     return .seed
        case 1...2: return .cracked
        case 3...7: return .sprout
        default:    return .sapling
        }
    }

    /// Thirsty, not dead, only once they've actually started. A brand-new
    /// seed (0 lessons) shouldn't look neglected on day one.
    private var wilting: Bool { streak == 0 && completedLessons > 0 }

    private var eyebrow: String {
        switch stage {
        case .seed, .cracked: return "YOUR SEED"
        case .sprout:         return "YOUR SPROUT"
        case .sapling:        return "YOUR SAPLING"
        }
    }

    private var title: String {
        if wilting { return "Thirsty" }
        switch stage {
        case .seed:    return "Planted"
        case .cracked: return "Taking root"
        case .sprout:  return "Growing"
        case .sapling: return "Flourishing"
        }
    }

    private var caption: String {
        if wilting { return "A lesson today brings it back to life." }
        switch stage {
        case .seed:
            return "One lesson and it cracks open."
        case .cracked:
            return "Roots forming. Keep the streak alive."
        case .sprout:
            return streak > 1
                ? "\(streak)-day run, it's leafing out."
                : "It's leafing out. Don't stop now."
        case .sapling:
            let n = completedWorldColors.count
            if n == 0 { return "Finish a world to color its branches." }
            return n == 1
                ? "One world in its branches. Grow the rest."
                : "\(n) worlds in its branches."
        }
    }

    private var fg: Color { isDark ? .white : Color(hex: "#1A1A1A") }
    private var fgSecondary: Color { fg.opacity(isDark ? 0.50 : 0.45) }

    // MARK: - Body

    var body: some View {
        Button(action: tend) {
            VStack(alignment: .leading, spacing: 20) {

                // The living centerpiece, the plant, with light pooling in the
                // soil where it's planted. Promoted from a list-row glyph to the
                // hero of the screen, floating on the atmosphere (no card).
                ZStack {
                    // Light shaft, the key light reaching down to touch the
                    // plant, so the air above the sprout reads as lit, not empty.
                    Capsule()
                        .fill(LinearGradient(
                            colors: [(wilting ? EcilyDesign.Colors.warning : accent)
                                        .opacity(isDark ? 0.18 : 0.11), .clear],
                            startPoint: .top, endPoint: .bottom))
                        .frame(width: 170, height: 300)
                        .blur(radius: 38)
                        .offset(y: -46)
                        .allowsHitTesting(false)

                    // Light pooling in the soil where it's planted.
                    Ellipse()
                        .fill(RadialGradient(
                            colors: [(wilting ? EcilyDesign.Colors.warning : accent)
                                        .opacity(isDark ? 0.26 : 0.17), .clear],
                            center: .center, startRadius: 0, endRadius: 175))
                        .frame(width: 340, height: 138)
                        .offset(y: 96)
                        .blur(radius: 24)
                        .allowsHitTesting(false)

                    SeedView(
                        stage: stage,
                        accent: accent,
                        branchColors: completedWorldColors,
                        size: 200,
                        wilting: wilting
                    )
                    .scaleEffect(pulse)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, -64)

                // Status, left-aligned against the organically-centered plant.
                // Structured type vs. organic form keeps the hero from reading as
                // a generic centered splash (DESIGN_VARIANCE: avoid symmetry).
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(eyebrow)
                            .font(EcilyDesign.Fonts.display(11, weight: .black))
                            .foregroundStyle(wilting
                                ? EcilyDesign.Colors.warning.opacity(0.85)
                                : accent.opacity(0.8))
                            .tracking(2.2)

                        Text(title)
                            .font(EcilyDesign.Fonts.display(27, weight: .black))
                            .foregroundStyle(fg)
                            .tracking(-0.4)

                        Text(caption)
                            .font(EcilyDesign.Fonts.display(14, weight: .medium))
                            .foregroundStyle(fgSecondary)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 0)

                    tendAffordance
                }
            }
            .padding(.horizontal, 24)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(eyebrow.capitalized): \(title)")
        .accessibilityValue(caption)
        .accessibilityHint("Opens your next lesson to grow it")
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared || reduceMotion ? 0 : 12)
        .animation(EcilyMotion.flow, value: appeared)
        .onAppear { appeared = true }
    }

    // MARK: - Pieces

    /// The "water it" affordance, a soft accent disc that invites the tap
    /// without shouting. Becomes a water drop when the plant is thirsty.
    private var tendAffordance: some View {
        ZStack {
            Circle()
                .fill((wilting ? EcilyDesign.Colors.warning : accent).opacity(isDark ? 0.14 : 0.10))
                .frame(width: 46, height: 46)
            Image(systemName: wilting ? "drop.fill" : "arrow.right")
                .font(EcilyDesign.Fonts.display(wilting ? 15 : 14, weight: .bold))
                .foregroundStyle(wilting ? EcilyDesign.Colors.warning : accent)
        }
    }

    // MARK: - Tend

    private func tend() {
        Haptics.medium()
        EcilySound.play(.water)
        if !reduceMotion {
            withAnimation(EcilyMotion.snap) { pulse = 1.08 }
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 220_000_000)
                withAnimation(EcilyMotion.flow) { pulse = 1.0 }
            }
        }
        onTend()
    }
}

// MARK: - Preview

#Preview("Sapling states") {
    let worlds: [Color] = [
        EcilyDesign.Colors.gold, EcilyDesign.Colors.wallStreetGreen,
        EcilyDesign.Colors.taxBlue
    ]
    return ZStack {
        EcilyDesign.Colors.void.ignoresSafeArea()
        VStack(spacing: 16) {
            HomeSaplingHero(completedLessons: 0, totalLessons: 40, completedWorldColors: [],
                            streak: 0, aliveToday: false, accent: EcilyDesign.Colors.gold,
                            isDark: true, onTend: {})
            HomeSaplingHero(completedLessons: 5, totalLessons: 40, completedWorldColors: [],
                            streak: 4, aliveToday: true, accent: EcilyDesign.Colors.gold,
                            isDark: true, onTend: {})
            HomeSaplingHero(completedLessons: 12, totalLessons: 40, completedWorldColors: worlds,
                            streak: 9, aliveToday: true, accent: EcilyDesign.Colors.gold,
                            isDark: true, onTend: {})
            HomeSaplingHero(completedLessons: 12, totalLessons: 40, completedWorldColors: worlds,
                            streak: 0, aliveToday: false, accent: EcilyDesign.Colors.gold,
                            isDark: true, onTend: {})
        }
        .padding(.horizontal, 20)
    }
}
