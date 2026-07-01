//
//  MeetYouSecurityBeat.swift
//  ecily
//
//  The privacy moment, at a premium animation level: a holographic card (the
//  user's money data) with a frosted protective layer lifting over it, and one
//  honest, short line. Reassures right after they shared a real number.
//

import SwiftUI

struct MeetYouSecurityBeat: View {
    let palette: MeetYouPalette
    let onContinue: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var headlineGradient: LinearGradient { palette.tintTextGradient }

    var body: some View {
        VStack(spacing: 30) {
            HolographicCard(reduceMotion: reduceMotion)
                .frame(width: 256, height: 162)
                .padding(.bottom, 4)

            VStack(spacing: 10) {
                Text("What you share here\nstays on your phone.")
                    .font(.system(size: 28, weight: .light))
                    .tracking(-0.4)
                    .foregroundStyle(headlineGradient)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Private by default. Nothing to sign up for.")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(palette.soft)
            }

            GlassPill(title: "Good to know", palette: palette) {
                Haptics.medium(); EcilySound.play(.tap); onContinue()
            }
            .padding(.top, 2)
        }
    }
}

// MARK: - Holographic card

/// An iridescent card (= the user's money data) with a slow shifting holographic
/// sheen, a gentle 3D tilt, and a frosted "protection" panel lifting off it.
private struct HolographicCard: View {
    var reduceMotion: Bool

    private let iridescent: [Color] = [
        Color(hex: "#9AA6E8"), Color(hex: "#A8DBC6"), Color(hex: "#F2C79B"),
        Color(hex: "#E7A9C6"), Color(hex: "#C6A8E0"), Color(hex: "#9AA6E8"),
    ]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { tl in
            let t = reduceMotion ? 0 : tl.date.timeIntervalSinceReferenceDate
            let wobble = sin(t * 0.6)
            ZStack {
                card(angle: t * 16, sheen: CGFloat(wobble))
                protectionPanel
                    .offset(x: 14, y: -16)
                    .rotationEffect(.degrees(-4))
            }
            .rotation3DEffect(.degrees(Double(wobble) * 6),
                              axis: (x: 0.35, y: 1, z: 0), perspective: 0.5)
            .shadow(color: .black.opacity(0.28), radius: 22, x: 0, y: 14)
        }
    }

    private func card(angle: Double, sheen: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
            .fill(AngularGradient(colors: iridescent, center: .center, angle: .degrees(angle)))
            .overlay(  // moving gloss sweep
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(LinearGradient(
                        colors: [.white.opacity(0), .white.opacity(0.6), .white.opacity(0)],
                        startPoint: .topLeading, endPoint: .bottomTrailing))
                    .offset(x: sheen * 130)
                    .blendMode(.screen)
            )
            .overlay(cardFace.padding(18), alignment: .bottomLeading)
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.white.opacity(0.35), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var cardFace: some View {
        VStack(alignment: .leading, spacing: 10) {
            // chip
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: "#E7C98A"), Color(hex: "#B8924E")],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: 34, height: 26)
                .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(.white.opacity(0.4), lineWidth: 0.5))
            Spacer(minLength: 0)
            Text("•••• •••• •••• 4286")
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .foregroundColor(.white.opacity(0.85))
            Text("YOUR MONEY DATA")
                .font(.system(size: 9, weight: .bold))
                .tracking(2)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        .shadow(color: .black.opacity(0.25), radius: 4, y: 1)
    }

    /// The frosted layer of protection lifting over the card.
    private var protectionPanel: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(.ultraThinMaterial)
            .frame(width: 150, height: 100)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(.white.opacity(0.45), lineWidth: 1)
            )
            .overlay(
                Image(systemName: "lock.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                    .shadow(color: .black.opacity(0.2), radius: 4)
            )
            .shadow(color: .black.opacity(0.18), radius: 12, y: 6)
    }
}
