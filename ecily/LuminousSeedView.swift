//
//  LuminousSeedView.swift
//  ecily
//
//  The onboarding hero, a single seed of light in the dark. Premium comes
//  from RESTRAINT: layered gradients, a soft atmospheric bloom (never a neon
//  ring), a wet specular sheen, and slow breathing motion. No 3D render, no
//  detailed flat shape that reads cheap, one luminous form, staged.
//
//  Honors DESIGN.md: muted gold, no neon outer-glow shadow, spring/ease-out
//  motion, respects reduceMotion.
//

import SwiftUI

/// Seed silhouette, pointed top, rounded bottom.
private struct TeardropShape: Shape {
    func path(in r: CGRect) -> Path {
        let w = r.width, h = r.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.5, y: 0))
        p.addQuadCurve(to: CGPoint(x: w, y: h * 0.58),  control: CGPoint(x: w * 1.0, y: h * 0.16))
        p.addQuadCurve(to: CGPoint(x: w * 0.5, y: h),   control: CGPoint(x: w * 1.0, y: h * 1.0))
        p.addQuadCurve(to: CGPoint(x: 0, y: h * 0.58),  control: CGPoint(x: 0,       y: h * 1.0))
        p.addQuadCurve(to: CGPoint(x: w * 0.5, y: 0),   control: CGPoint(x: 0,       y: h * 0.16))
        return p
    }
}

struct LuminousSeedView: View {
    var size: CGFloat = 150
    var accent: Color = EcilyDesign.Colors.gold
    var glowColor: Color = EcilyDesign.Colors.goldGlow

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breathe = false

    private var seedW: CGFloat { size * 0.62 }
    private var seedH: CGFloat { size * 0.9 }

    var body: some View {
        ZStack {
            // Atmospheric bloom, soft, not a neon ring.
            Circle()
                .fill(RadialGradient(colors: [glowColor.opacity(0.20), accent.opacity(0.05), .clear],
                                     center: .center, startRadius: 0, endRadius: size * 0.95))
                .frame(width: size * 2.0, height: size * 2.0)
                .blendMode(.plusLighter)
                .scaleEffect(breathe ? 1.06 : 0.96)
                .opacity(breathe ? 0.95 : 0.7)

            // The seed body, dimensional gradient + sheen.
            TeardropShape()
                .fill(LinearGradient(
                    colors: [glowColor, accent, EcilyDesign.Colors.goldDeep],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: seedW, height: seedH)
                .overlay(                                   // form shadow at the base
                    TeardropShape()
                        .fill(LinearGradient(colors: [.clear, .clear, .black.opacity(0.28)],
                                             startPoint: .top, endPoint: .bottom))
                        .frame(width: seedW, height: seedH))
                .overlay(                                   // wet specular highlight, upper-left
                    Ellipse()
                        .fill(RadialGradient(colors: [.white.opacity(0.65), .clear],
                                             center: .center, startRadius: 0, endRadius: seedW * 0.34))
                        .frame(width: seedW * 0.42, height: seedH * 0.34)
                        .offset(x: -seedW * 0.14, y: -seedH * 0.20)
                        .blendMode(.screen))
                .overlay(                                   // lit rim, upper-left edge
                    TeardropShape()
                        .stroke(LinearGradient(
                            colors: [glowColor.opacity(0.9), .clear, .clear],
                            startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.2)
                        .frame(width: seedW, height: seedH))
                .scaleEffect(breathe ? 1.02 : 1.0)
                .offset(y: breathe ? -size * 0.02 : size * 0.02)
        }
        .frame(width: size * 2.0, height: size * 2.0)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                breathe = true
            }
        }
    }
}

#Preview {
    ZStack {
        EcilyDesign.Colors.void.ignoresSafeArea()
        LuminousSeedView(size: 160)
    }
}
