//
//  AuthButtonStack.swift
//  ecily
//
//  Shared Apple + Google sign-in button stack, single source of truth for
//  WelcomeStep (OnboardingFlowView) and GuestPaywallView (GuestDemoView),
//  which had drifted copies. Typography is the onboarding variant:
//  Fonts.body(16, .semibold) labels. Both call sites are dark-first surfaces
//  (void background), so the styling is intentionally dark-tuned.
//

import SwiftUI

struct AuthButtonStack: View {
    var isLoadingApple: Bool = false
    var isLoadingGoogle: Bool = false
    let onApple: () -> Void
    let onGoogle: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    private var isBusy: Bool { isLoadingApple || isLoadingGoogle }

    var body: some View {
        VStack(spacing: 12) {
            appleButton
            googleButton
        }
    }

    // MARK: Apple

    private var appleButton: some View {
        Button(action: onApple) { appleLabel }
            .buttonStyle(PressableButtonStyle())
            .disabled(isBusy)
    }

    private var appleLabel: some View {
        HStack(spacing: 10) {
            if isLoadingApple {
                ProgressView().tint(.black).scaleEffect(0.85)
            } else {
                Image(systemName: "apple.logo")
                    .font(EcilyDesign.Fonts.display(18, weight: .semibold))
            }
            Text("Continue with Apple")
                .font(EcilyDesign.Fonts.body(16, weight: .semibold))
        }
        .foregroundColor(.black)
        .frame(maxWidth: .infinity)
        .frame(height: 56)
        .background(appleBackground)
    }

    private var appleBackground: some View {
        Capsule()
            .fill(Color.white)
            .shadow(color: Color.white.opacity(0.08), radius: 16, y: 4)
    }

    // MARK: Google

    private var googleButton: some View {
        Button(action: onGoogle) { googleLabel }
            .buttonStyle(PressableButtonStyle())
            .disabled(isBusy)
    }

    private var googleLabel: some View {
        HStack(spacing: 10) {
            if isLoadingGoogle {
                ProgressView().tint(.white).scaleEffect(0.85)
            } else {
                GoogleGLogo(size: 18)
            }
            Text("Continue with Google")
                .font(EcilyDesign.Fonts.body(16, weight: .semibold))
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .frame(height: 56)
        .background(googleBackground)
    }

    private var googleBackground: some View {
        Capsule()
            .fill(EcilyDesign.glass(.ultraThinMaterial, solid: EcilyDesign.Colors.adaptiveSurface(colorScheme), reduceTransparency: reduceTransparency))
            .overlay(
                Capsule()
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
            )
    }
}

// MARK: - Google "G" Mark

/// The four-color Google "G" drawn as vector arcs, proportions taken from the
/// 48px brand asset: ring thickness ≈ 0.39× radius, blue crossbar from center
/// to the outer right edge, opening between the red arc end (~320°) and the bar.
/// Brand colors are exempt from the muted-accent rule (third-party mark).
struct GoogleGLogo: View {
    var size: CGFloat = 18

    // 9.4pt thickness on the 48pt asset → 0.195 × size.
    private var lineWidth: CGFloat { size * 0.195 }

    var body: some View {
        ZStack {
            segment(from: 0,   to: 48,  color: Color(hex: "#4285F4")) // blue, lower right
            segment(from: 48,  to: 138, color: Color(hex: "#34A853")) // green, bottom
            segment(from: 138, to: 212, color: Color(hex: "#FBBC05")) // yellow, left
            segment(from: 212, to: 320, color: Color(hex: "#EA4335")) // red, top
            crossbar
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private func segment(from: Double, to: Double, color: Color) -> some View {
        GoogleGArc(startDegrees: from, endDegrees: to)
            .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .butt))
            .padding(lineWidth / 2)
    }

    private var crossbar: some View {
        Rectangle()
            .fill(Color(hex: "#4285F4"))
            .frame(width: size / 2, height: lineWidth)
            .offset(x: size / 4)
    }
}

private struct GoogleGArc: Shape {
    let startDegrees: Double
    let endDegrees: Double

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.addArc(
            center: CGPoint(x: rect.midX, y: rect.midY),
            radius: min(rect.width, rect.height) / 2,
            startAngle: .degrees(startDegrees),
            endAngle: .degrees(endDegrees),
            clockwise: false
        )
        return p
    }
}
