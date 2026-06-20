//
//  HomeGrowthHero.swift
//  ecily
//
//  The carried seed, photoreal, Home's centerpiece. This is the SAME seed the
//  user planted at the end of onboarding (the cinematic Blender renders behind
//  GrowthBackgroundView), now living at the top of Home. A full-bleed cinematic
//  band: a dark void rises behind the greeting + name, photoreal soil/seed sits
//  at the band's base. It grows with lessons, settles between stages exactly
//  like onboarding (slow spring, scale-from-bottom emergence), and breathes
//  sub-perceptibly at rest. Tapping it = "water it" = open the next lesson.
//
//  Design law (do not break), inherited from GrowthBackgroundView:
//   • it SETTLES, it doesn't POP, stage changes crossfade ~1.1s, rise from soil
//   • at rest it only breathes (sub-degree sway/scale), Reduce Motion → static
//   • the render's void (#080808 = EcilyDesign.Colors.void) is the band base, so
//     the seam into Home's atmosphere is seamless in BOTH light and dark
//   • dark cinematic band even in light mode (Linear/Robinhood dark-hero-on-light)
//
//  Assets (Image Sets, full-bleed 9:16, dark void on top + photoreal soil/seed
//  in the lower third): grow_seed_hero (planted) · grow_seed_crack (cracked) ·
//  grow_seed_sprout (sprout). GrowthKeyframe.resolvedAsset degrades gracefully
//  if one is missing, so the band never goes blank.
//

import SwiftUI

struct HomeGrowthHero: View {
    // Content shown OVER the void portion of the render.
    let greeting: String
    let firstName: String
    let streak: Int
    let xp: Int
    let aliveToday: Bool

    // Growth + theme.
    let completedLessons: Int
    let accent: Color
    let isDark: Bool

    /// Live scroll offset from HomeView (negative as content scrolls up). Drives
    /// the parallax: the render drifts slower than content and lifts gently.
    var scrollOffset: CGFloat = 0

    /// Tapping the band waters it, opens the next lesson.
    let onWater: () -> Void
    /// Top-right profile button action (kept from the old header).
    let onProfile: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // The band is a fixed fraction of the screen so the seed mound always sits
    // at its base. ~46% reads as "cinematic hero" without eating the fold.
    private let bandFraction: CGFloat = 0.46

    // Bloom fired on tap, a warm micro-flash in the soil, fades itself out.
    @State private var bloom: CGFloat = 0

    // MARK: - Derived

    /// 0 → planted, 1–2 → cracked, 3+ → sprout. The same mapping the brief
    /// specifies; GrowthKeyframe maps these to the photoreal asset set.
    private var stage: GrowthKeyframe {
        switch completedLessons {
        case 0:     return .planted
        case 1...2: return .cracked
        default:    return .sprout
        }
    }

    private var textPrimary: Color   { .white } // over the dark void band, white is correct in BOTH modes
    private var textSecondary: Color { .white.opacity(0.62) }

    // MARK: - Body

    var body: some View {
        GeometryReader { geo in
            let topInset = HomeSafeArea.top
            let bandHeight = geo.size.height                 // fill the reserved frame fully
            // Parallax: render drifts ~0.45× scroll (slower than content) and
            // scales a hair so content rises over a living scene. Frozen on
            // Reduce Motion.
            let drift = reduceMotion ? 0 : max(scrollOffset, -bandHeight) * 0.45
            let parallaxScale = reduceMotion ? 1.0 : 1.0 + max(-scrollOffset, 0) / 4000

            ZStack(alignment: .top) {
                renderBand(height: bandHeight, drift: drift, scale: parallaxScale)
                floatingContent(topInset: topInset)
                    .frame(maxWidth: .infinity, maxHeight: bandHeight, alignment: .top)
            }
            .frame(width: geo.size.width, height: bandHeight)
            .clipped()
            .contentShape(Rectangle())
            .onTapGesture { water() }
            .accessibilityElement(children: .contain)
        }
        // The band claims a fixed slice of the layout; GeometryReader fills it.
        .frame(height: UIScreen.main.bounds.height * bandFraction + HomeSafeArea.top)
    }

    // MARK: - Render band

    /// The photoreal seed, bottom-anchored so the soil mound sits at the band's
    /// base and the dark void fills upward behind the text. Crossfades between
    /// stages with the onboarding's slow, rising spring.
    @ViewBuilder
    private func renderBand(height: CGFloat, drift: CGFloat, scale: CGFloat) -> some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            // ~14s breath, sub-degree, the premium calm from GrowthBackgroundView.
            let breath = reduceMotion ? 0 : sin(t * 0.45)

            ZStack {
                // Base so a crossfade never flashes, the render's own void color,
                // which is also the atmosphere base, so the seam is invisible.
                EcilyDesign.Colors.void

                Image(stage.resolvedAsset)
                    .resizable()
                    .scaledToFill()
                    .frame(height: height * 1.06, alignment: .bottom) // slight overscan for parallax headroom
                    .scaleEffect(scale + CGFloat(breath) * 0.008 + bloom * 0.010, anchor: .bottom)
                    .offset(y: drift + CGFloat(breath) * 4)
                    .id(stage)                                              // identity change → crossfade
                    .transition(.scale(scale: 0.90, anchor: .bottom).combined(with: .opacity)) // rises from the soil
                    .animation(.spring(response: 1.10, dampingFraction: 0.72), value: stage)    // slow, confident, settling
                    .allowsHitTesting(false)

                // Warm micro-bloom in the soil on tap (water it), fades via bloom.
                RadialGradient(
                    colors: [accent.opacity(0.30 * bloom), .clear],
                    center: UnitPoint(x: 0.5, y: 0.74), startRadius: 0, endRadius: 260)
                    .blendMode(.screen)
                    .allowsHitTesting(false)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        // Seam: fade the band's BOTTOM edge into Home's atmosphere. The render's
        // void already matches the base, but this guarantees no hard line when
        // the photoreal soil reaches the band edge.
        .mask(
            LinearGradient(
                stops: [
                    .init(color: .black, location: 0.0),
                    .init(color: .black, location: 0.88),
                    .init(color: .clear, location: 1.0)
                ],
                startPoint: .top, endPoint: .bottom
            )
        )
        .overlay(alignment: .top) {
            // Extra void at the very top so the status-bar area is always solid
            // dark behind the floating text (the asset's top is dark, this is belt-and-suspenders).
            LinearGradient(
                colors: [EcilyDesign.Colors.void, EcilyDesign.Colors.void.opacity(0)],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 160)
            .allowsHitTesting(false)
        }
    }

    // MARK: - Floating content (over the void)

    private func floatingContent(topInset: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(greeting.uppercased())
                        .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                        .foregroundStyle(textSecondary)
                        .tracking(1.6)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Text(firstName)
                        .font(EcilyDesign.Fonts.display(38, weight: .bold))
                        .foregroundStyle(textPrimary)
                        .tracking(-0.5)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .fixedSize(horizontal: false, vertical: true)

                    // Streak + XP float over the void, Duolingo: always visible.
                    statPills
                        .padding(.top, 10)
                }

                Spacer(minLength: 0)

                profileButton
            }
            .padding(.horizontal, 28)
            .padding(.top, topInset + 8)

            Spacer(minLength: 0)
        }
    }

    private var statPills: some View {
        HStack(spacing: 8) {
            // Streak, the flame lives so it reads like the onboarding world.
            pill {
                Image(systemName: "flame.fill")
                    .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    .foregroundStyle(EcilyDesign.Colors.streakFire)
                Text("\(streak)")
                    .font(EcilyDesign.Fonts.display(13, weight: .bold).monospacedDigit())
                    .foregroundStyle(.white)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Day streak")
            .accessibilityValue("\(streak) \(streak == 1 ? "day" : "days")")

            // XP
            pill {
                Image(systemName: "bolt.fill")
                    .font(EcilyDesign.Fonts.display(10, weight: .bold))
                    .foregroundStyle(EcilyDesign.Colors.xpBlue)
                Text("\(xp)")
                    .font(EcilyDesign.Fonts.display(13, weight: .bold).monospacedDigit())
                    .foregroundStyle(.white)
                Text("XP")
                    .font(EcilyDesign.Fonts.display(10, weight: .bold))
                    .foregroundStyle(.white.opacity(0.55))
                    .tracking(0.5)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Experience points")
            .accessibilityValue("\(xp)")
        }
    }

    @ViewBuilder
    private func pill<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        HStack(spacing: 5, content: content)
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(
                Capsule(style: .continuous)
                    .fill(.white.opacity(0.10))
                    .overlay(Capsule(style: .continuous).strokeBorder(.white.opacity(0.12), lineWidth: 1))
            )
    }

    private var profileButton: some View {
        Button {
            Haptics.medium()
            onProfile()
        } label: {
            ZStack {
                Circle()
                    .fill(.white.opacity(0.12))
                    .frame(width: 40, height: 40)
                    .overlay(Circle().strokeBorder(.white.opacity(0.14), lineWidth: 1))
                Image(systemName: "person.fill")
                    .font(EcilyDesign.Fonts.sans(16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.78))
            }
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Profile")
        .padding(.top, 4)
    }

    // MARK: - Water (tap)

    private func water() {
        Haptics.medium()
        EcilySound.play(.water)
        if !reduceMotion {
            withAnimation(EcilyMotion.snap) { bloom = 1.0 }
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 520_000_000)
                withAnimation(.easeOut(duration: 0.5)) { bloom = 0 }
            }
        }
        onWater()
    }
}

// MARK: - Safe-area helper

/// Reads the window's top safe-area inset without hardcoding (Dynamic Island /
/// status bar clearance). Mirrors WorldsView's topInset pattern.
enum HomeSafeArea {
    static var top: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.safeAreaInsets.top ?? 47
    }
}

// MARK: - Preview

#Preview("Growth hero, stages") {
    ScrollView {
        VStack(spacing: 0) {
            HomeGrowthHero(
                greeting: "Good evening", firstName: "Maya", streak: 4, xp: 1250,
                aliveToday: true, completedLessons: 0,
                accent: EcilyDesign.Colors.gold, isDark: true,
                onWater: {}, onProfile: {}
            )
            Color.clear.frame(height: 400)
        }
    }
    .background(EcilyDesign.Colors.void)
    .ignoresSafeArea()
}
