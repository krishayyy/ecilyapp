//
//  TrophyShelfView.swift
//  ecily
//
//  Itemized achievements grid for ProfileView. Unlocked trophies glow in
//  their own tint; locked ones stay visible but dimmed, each carrying its
//  progress toward the requirement so there's always a next thing to chase.

import SwiftUI

struct TrophyShelfView: View {
    let user: EcilyUser

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }

    private var trophies: [Trophy] { MilestoneEngine.trophies(for: user) }
    private var earnedCount: Int { trophies.filter(\.isUnlocked).count }

    var body: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.md) {
            HStack(alignment: .firstTextBaseline) {
                Text("TROPHY SHELF")
                    .font(EcilyDesign.Fonts.body(11, weight: .black))
                    .foregroundColor(textSecondary.opacity(0.65))
                    .tracking(2)
                Spacer()
                Text("\(earnedCount) of \(trophies.count)")
                    .font(EcilyDesign.Fonts.body(11, weight: .semibold))
                    .foregroundColor(textSecondary.opacity(0.8))
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Trophy shelf, \(earnedCount) of \(trophies.count) earned")

            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                spacing: 10
            ) {
                ForEach(trophies) { trophy in
                    trophyTile(trophy)
                }
            }
        }
    }

    // MARK: - Tile

    private func trophyTile(_ trophy: Trophy) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(trophy.isUnlocked
                          ? trophy.tint.opacity(isDark ? 0.18 : 0.12)
                          : (isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.04)))
                    .frame(width: 44, height: 44)
                Image(systemName: trophy.icon)
                    .font(EcilyDesign.Fonts.sans(17, weight: .bold))
                    .foregroundStyle(trophy.isUnlocked ? trophy.tint : textSecondary.opacity(0.4))
            }
            // Unlocked tint glow — static, no motion needed.
            .shadow(
                color: trophy.isUnlocked ? trophy.tint.opacity(isDark ? 0.35 : 0.22) : .clear,
                radius: 8
            )

            Text(trophy.title)
                .font(EcilyDesign.Fonts.body(11, weight: .bold))
                .foregroundColor(trophy.isUnlocked ? textPrimary : textSecondary.opacity(0.75))
                .lineLimit(1)
                .minimumScaleFactor(0.85)

            if trophy.isUnlocked {
                Image(systemName: "checkmark")
                    .font(EcilyDesign.Fonts.sans(9, weight: .black))
                    .foregroundStyle(trophy.tint.opacity(0.85))
                    .frame(height: 8)
            } else {
                // Locked: tiny progress bar toward the requirement.
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                        Capsule()
                            .fill(trophy.tint.opacity(0.55))
                            .frame(width: max(geo.size.width * trophy.progress, trophy.progress > 0 ? 3 : 0))
                    }
                }
                .frame(height: 3)
                .padding(.horizontal, 8)
                .frame(height: 8)
            }

            Text(trophy.detail)
                .font(EcilyDesign.Fonts.body(9, weight: .medium))
                .foregroundColor(trophy.isUnlocked ? trophy.tint.opacity(0.8) : textSecondary.opacity(0.55))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 6)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                .fill(isDark ? EcilyDesign.Colors.darkCard : .white)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                        .strokeBorder(
                            trophy.isUnlocked
                                ? trophy.tint.opacity(isDark ? 0.35 : 0.25)
                                : (isDark ? EcilyDesign.Colors.darkBorder : EcilyDesign.Colors.lightBorder),
                            lineWidth: 1
                        )
                )
        )
        .opacity(trophy.isUnlocked ? 1 : 0.78)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            trophy.isUnlocked
                ? "\(trophy.title), earned"
                : "\(trophy.title), locked, \(trophy.detail)"
        )
    }
}
