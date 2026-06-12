//
//  TrophyShelfView.swift
//  ecily
//
//  Itemized achievements for ProfileView. A "shelf" should read like one —
//  earned trophies sit out front as a proud horizontal row of glowing
//  medallions (the things you'd actually show off), while everything still
//  locked drops into a quiet "next to unlock" list, sorted closest-first so
//  there's always one clear thing to chase. Deliberately NOT a uniform grid —
//  the two zones carry different visual weight on purpose.
//

import SwiftUI

struct TrophyShelfView: View {
    let user: EcilyUser

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }

    private var trophies: [Trophy] { MilestoneEngine.trophies(for: user) }
    private var earned: [Trophy] { trophies.filter(\.isUnlocked) }
    /// Locked, sorted closest-to-done first — the top of the list is always the
    /// next realistic win, never a random faraway one.
    private var locked: [Trophy] {
        trophies.filter { !$0.isUnlocked }.sorted { $0.progress > $1.progress }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.md) {
            header

            // Earned shelf — the showpiece. Horizontal so it reads as a row of
            // medals on a mantel, not another boxed grid section.
            if earned.isEmpty {
                firstTrophyInvite
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: EcilyDesign.Spacing.md) {
                        ForEach(earned) { medallion($0) }
                    }
                    .padding(.horizontal, 2)
                    .padding(.vertical, 6) // breathing room so the tint glow isn't clipped
                }
                .scrollClipDisabled()
            }

            // Chase list — quiet, progress-led, closest first.
            if !locked.isEmpty {
                VStack(spacing: EcilyDesign.Spacing.sm) {
                    Text(earned.isEmpty ? "START EARNING" : "NEXT TO UNLOCK")
                        .font(EcilyDesign.Fonts.body(10, weight: .black))
                        .foregroundColor(textSecondary.opacity(0.55))
                        .tracking(1.8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, EcilyDesign.Spacing.xs)

                    ForEach(locked) { chaseRow($0) }
                }
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("TROPHY SHELF")
                .font(EcilyDesign.Fonts.body(11, weight: .black))
                .foregroundColor(textSecondary.opacity(0.65))
                .tracking(2)
            Spacer()
            Text("\(earned.count) of \(trophies.count)")
                .font(EcilyDesign.Fonts.mono(11, weight: .semibold))
                .foregroundColor(textSecondary.opacity(0.8))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Trophy shelf, \(earned.count) of \(trophies.count) earned")
    }

    // MARK: - Earned medallion

    private func medallion(_ trophy: Trophy) -> some View {
        VStack(spacing: EcilyDesign.Spacing.sm) {
            ZStack {
                Circle()
                    .fill(trophy.tint.opacity(isDark ? 0.18 : 0.12))
                    .overlay(Circle().strokeBorder(trophy.tint.opacity(isDark ? 0.45 : 0.30), lineWidth: 1))
                    .frame(width: 72, height: 72)
                    .shadow(color: trophy.tint.opacity(isDark ? 0.35 : 0.22), radius: 12, y: 3)
                Image(systemName: trophy.icon)
                    .font(EcilyDesign.Fonts.sans(28, weight: .bold))
                    .foregroundStyle(trophy.tint)
                    .symbolRenderingMode(.hierarchical)
            }

            Text(trophy.title)
                .font(EcilyDesign.Fonts.body(11, weight: .bold))
                .foregroundColor(textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(width: 88)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(trophy.title), earned")
    }

    /// Empty earned-shelf state — inviting, never a blank gap (Duolingo bar).
    private var firstTrophyInvite: some View {
        HStack(spacing: EcilyDesign.Spacing.md) {
            ZStack {
                Circle()
                    .strokeBorder(
                        style: StrokeStyle(lineWidth: 1.5, dash: [4, 4])
                    )
                    .foregroundColor(textSecondary.opacity(0.4))
                    .frame(width: 60, height: 60)
                Image(systemName: "trophy")
                    .font(EcilyDesign.Fonts.sans(22, weight: .semibold))
                    .foregroundStyle(textSecondary.opacity(0.5))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("Your shelf is waiting")
                    .font(EcilyDesign.Fonts.body(15, weight: .bold))
                    .foregroundColor(textPrimary)
                Text("Finish a lesson or hold a streak to win your first trophy.")
                    .font(EcilyDesign.Fonts.body(12, weight: .regular))
                    .foregroundColor(textSecondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .padding(EcilyDesign.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                .fill(isDark ? Color.white.opacity(0.04) : Color.black.opacity(0.03))
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                        .strokeBorder(EcilyDesign.Colors.adaptiveBorder(colorScheme), lineWidth: 1)
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("No trophies yet. Finish a lesson or hold a streak to win your first.")
    }

    // MARK: - Locked chase row

    private func chaseRow(_ trophy: Trophy) -> some View {
        HStack(spacing: EcilyDesign.Spacing.md) {
            ZStack {
                Circle()
                    .fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.04))
                    .frame(width: 42, height: 42)
                Image(systemName: trophy.icon)
                    .font(EcilyDesign.Fonts.sans(16, weight: .semibold))
                    .foregroundStyle(textSecondary.opacity(0.55))
            }

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: EcilyDesign.Spacing.sm) {
                    Text(trophy.title)
                        .font(EcilyDesign.Fonts.body(14, weight: .bold))
                        .foregroundColor(textPrimary.opacity(0.85))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    Text(trophy.detail)
                        .font(EcilyDesign.Fonts.body(11, weight: .medium))
                        .foregroundColor(textSecondary.opacity(0.7))
                        .lineLimit(1)
                        .layoutPriority(-1)
                }

                // Progress toward the requirement — the whole point of the chase list.
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                        Capsule()
                            .fill(trophy.tint.opacity(0.6))
                            .frame(width: max(geo.size.width * trophy.progress,
                                              trophy.progress > 0 ? 4 : 0))
                    }
                }
                .frame(height: 4)
            }
        }
        .padding(.vertical, EcilyDesign.Spacing.sm)
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                .fill(isDark ? EcilyDesign.Colors.darkCard.opacity(0.6) : Color.white.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                        .strokeBorder(EcilyDesign.Colors.adaptiveBorder(colorScheme), lineWidth: 1)
                )
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(trophy.title), locked. \(trophy.detail)")
    }
}
