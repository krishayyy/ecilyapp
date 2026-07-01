//
//  HomeGrowthHero.swift
//  ecily
//
//  Home's header: greeting, first name, and the live streak / XP pills, with the
//  profile button top-right.
//
//  Previously this was a full-bleed photoreal seed/soil render (the carried seed
//  from onboarding) filling ~46% of the screen. It was removed: the soil mound
//  read as fake/plasticky, dominated the fold, and pushed every functional
//  surface below it. Home now opens straight into a clean, compact header that
//  sits over EcilyAtmosphere and lets the content (review, continue, worlds)
//  rise to the top of the screen. Name kept for call-site stability.
//

import SwiftUI

struct HomeGrowthHero: View {
    let timeGreeting: String
    let streakEyebrow: String?
    let firstName: String
    let streak: Int
    let xp: Int
    let coins: Int
    let accent: Color
    let isDark: Bool

    /// Top-right profile button action.
    let onProfile: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45) }

    /// Name treatment: iridescent in light, gold in dark (black-&-gold premium).
    private var nameGradient: LinearGradient {
        let c: [Color] = isDark
            ? [Color(hex: "#E8CE95"), Color(hex: "#C9A96E")]
            : [Color(hex: "#6E79D6"), Color(hex: "#C56E9C"), Color(hex: "#C49A5E")]
        return LinearGradient(colors: c, startPoint: .leading, endPoint: .trailing)
    }

    // MARK: - Body

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                // Streak flex sits above the greeting when the run qualifies.
                if let streakEyebrow {
                    Text(streakEyebrow.uppercased())
                        .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                        .foregroundStyle(textSecondary)
                        .tracking(1.6)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }

                // The headline greets the user by name: "Good morning, Krishay".
                // The greeting is muted, the name carries the emphasis.
                (
                    Text(timeGreeting + ", ")
                        .foregroundStyle(isDark ? Color.white.opacity(0.66) : Color(hex: "#1A1A1A").opacity(0.55))
                    + Text(firstName)
                        .foregroundStyle(nameGradient)
                )
                .font(EcilyDesign.Fonts.display(32, weight: .bold))
                .tracking(-0.5)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel("\(timeGreeting), \(firstName)")

                statPills
                    .padding(.top, 10)
            }

            Spacer(minLength: 0)

            profileButton
        }
        .padding(.horizontal, 28)
        .padding(.top, HomeSafeArea.top + 8)
        .accessibilityElement(children: .contain)
    }

    // MARK: - Stat pills

    private var statPills: some View {
        HStack(spacing: 8) {
            // Streak
            pill {
                Image(systemName: "flame.fill")
                    .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    .foregroundStyle(EcilyDesign.Colors.streakFire)
                Text("\(streak)")
                    .font(EcilyDesign.Fonts.display(13, weight: .bold).monospacedDigit())
                    .foregroundStyle(textPrimary)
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
                    .foregroundStyle(textPrimary)
                Text("XP")
                    .font(EcilyDesign.Fonts.display(10, weight: .bold))
                    .foregroundStyle(textSecondary)
                    .tracking(0.5)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Experience points")
            .accessibilityValue("\(xp)")

            // Coins — moved up from the old stats card so the header is the
            // single home for the user's tallies (streak · XP · coins).
            pill {
                ZStack {
                    Circle().fill(EcilyDesign.Colors.gold.opacity(0.18))
                    Circle().strokeBorder(EcilyDesign.Colors.gold, lineWidth: 1.2)
                    Image(systemName: "dollarsign")
                        .font(EcilyDesign.Fonts.display(8, weight: .bold))
                        .foregroundStyle(EcilyDesign.Colors.gold)
                }
                .frame(width: 13, height: 13)
                Text("\(coins)")
                    .font(EcilyDesign.Fonts.display(13, weight: .bold).monospacedDigit())
                    .foregroundStyle(textPrimary)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Coins")
            .accessibilityValue("\(coins)")
        }
    }

    @ViewBuilder
    private func pill<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        HStack(spacing: 5, content: content)
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(
                Capsule(style: .continuous)
                    .fill(isDark ? .white.opacity(0.08) : .black.opacity(0.04))
                    .overlay(
                        Capsule(style: .continuous)
                            .strokeBorder(isDark ? .white.opacity(0.12) : .black.opacity(0.06), lineWidth: 1)
                    )
            )
    }

    private var profileButton: some View {
        Button {
            Haptics.medium()
            onProfile()
        } label: {
            ZStack {
                Circle()
                    .fill(isDark ? .white.opacity(0.12) : .black.opacity(0.05))
                    .frame(width: 40, height: 40)
                    .overlay(Circle().strokeBorder(isDark ? .white.opacity(0.14) : .black.opacity(0.07), lineWidth: 1))
                Image(systemName: "person.fill")
                    .font(EcilyDesign.Fonts.sans(16, weight: .semibold))
                    .foregroundStyle(isDark ? .white.opacity(0.78) : Color(hex: "#1A1A1A").opacity(0.60))
            }
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Profile")
        .padding(.top, 4)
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

#Preview("Home header") {
    VStack(spacing: 0) {
        HomeGrowthHero(
            timeGreeting: "Good evening", streakEyebrow: "A week straight. Quiet flex.",
            firstName: "Maya", streak: 4, xp: 1250, coins: 320,
            accent: EcilyDesign.Colors.gold, isDark: true,
            onProfile: {}
        )
        Spacer()
    }
    .background(EcilyDesign.Colors.void)
    .ignoresSafeArea()
}
