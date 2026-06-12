//
//  EcilyStateViews.swift
//  ecily
//
//  Shared loading + empty-state components (Wave 2 unification).
//  Use EcilyInlineSpinner instead of bare ProgressView(), and
//  EcilyEmptyState instead of ad-hoc "nothing here" labels.
//

import SwiftUI

// MARK: - Inline Spinner

/// Accent-tinted inline spinner. Drop-in replacement for bare `ProgressView()`.
struct EcilyInlineSpinner: View {
    var tint: Color = EcilyDesign.Colors.periwinkle
    var scale: CGFloat = 0.9

    var body: some View {
        ProgressView()
            .tint(tint)
            .scaleEffect(scale)
    }
}

// MARK: - Empty State

/// House-style empty state — icon (or mascot), title, subtitle, optional CTA.
/// Follows the AICoachView empty-state quality bar.
struct EcilyEmptyState: View {
    let icon: String
    let title: String
    var subtitle: String? = nil
    var cta: (label: String, action: () -> Void)? = nil
    var accent: Color = EcilyDesign.Colors.periwinkle
    var showMascot: Bool = false

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 14) {
            artwork

            VStack(spacing: 5) {
                Text(title)
                    .font(EcilyDesign.Fonts.display(17, weight: .bold))
                    .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                if let subtitle {
                    Text(subtitle)
                        .font(EcilyDesign.Fonts.body(13))
                        .foregroundColor(EcilyDesign.Colors.adaptiveTextSecondary(colorScheme))
                }
            }
            .multilineTextAlignment(.center)

            ctaButton
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, EcilyDesign.Spacing.lg)
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .opacity(appeared ? 1 : 0)
        .offset(y: (appeared || reduceMotion) ? 0 : 10)
        .animation(EcilyMotion.flow, value: appeared)
        .onAppear { appeared = true }
    }

    @ViewBuilder
    private var artwork: some View {
        if showMascot {
            CilyMascotView(size: 72, expression: .happy)
                .shadow(color: accent.opacity(0.18), radius: 18, x: 0, y: 5)
        } else {
            Image(systemName: icon)
                .font(.system(size: 30, weight: .medium))
                .foregroundColor(accent.opacity(0.85))
                .frame(width: 64, height: 64)
                .background(
                    Circle().fill(accent.opacity(colorScheme == .dark ? 0.12 : 0.10))
                )
        }
    }

    @ViewBuilder
    private var ctaButton: some View {
        if let cta {
            Button(action: cta.action) {
                Text(cta.label)
                    .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                    .foregroundColor(accent)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 9)
                    .background(
                        Capsule().stroke(accent.opacity(0.45), lineWidth: 1)
                    )
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.top, 4)
        }
    }
}
