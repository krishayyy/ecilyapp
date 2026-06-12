//
//  LessonHUD.swift
//  ecily
//
//  Multi-segment lesson HUD (progress segments, hearts, close button).
//  Extracted from LessonView.swift (pure relocation — no behavior change).
//

import SwiftUI

// MARK: - Segmented HUD

struct SegmentedLessonHUD: View {
    let world: World
    let totalSegments: Int
    let currentSegment: Int
    let hearts: Int
    let onClose: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50) }
    private var textTertiary: Color  { isDark ? .white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.30) }

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(EcilyDesign.Fonts.display(13, weight: .bold))
                    .foregroundColor(textSecondary)
                    .frame(width: 34, height: 34)
                    .background(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                    .clipShape(Circle())
            }
            .accessibilityLabel("Close lesson")

            // Flat fills, world accent, no gradients or glows — completed solid,
            // current at 35%, upcoming neutral
            HStack(spacing: 4) {
                ForEach(0..<max(totalSegments, 1), id: \.self) { i in
                    Capsule()
                        .fill(i < currentSegment
                              ? world.accentColor
                              : i == currentSegment
                                ? world.accentColor.opacity(0.35)
                                : (isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.10)))
                        .frame(height: 5)
                        .animation(EcilyMotion.fill, value: currentSegment)
                }
            }

            Text("\(min(currentSegment + 1, totalSegments)) / \(totalSegments)")
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .foregroundColor(textTertiary)
                .monospacedDigit()
                .frame(minWidth: 36, alignment: .trailing)

            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { i in
                    Image(systemName: i < hearts ? "heart.fill" : "heart")
                        .font(EcilyDesign.Fonts.display(11))
                        .foregroundColor(i < hearts ? EcilyDesign.Colors.error : textTertiary)
                        .animation(.spring(response: 0.3, dampingFraction: 0.72), value: hearts)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)   // container respects the safe area — no hardcoded status-bar offset
        .padding(.bottom, 12)
        .background(
            LinearGradient(
                colors: [world.lessonBackground(isDark: isDark), world.lessonBackground(isDark: isDark).opacity(0)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }
}
