// BudgetTrailComponents.swift
// ecily — Episode nodes, connectors, shimmer, and Cily coach bubble for the Budget City trail.

import SwiftUI

// MARK: - Shimmer

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = -0.6
    let color: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geo in
                    LinearGradient(
                        colors: [.clear, color.opacity(0.55), .clear],
                        startPoint: UnitPoint(x: phase, y: 0.5),
                        endPoint:   UnitPoint(x: phase + 0.5, y: 0.5)
                    )
                    .frame(width: geo.size.width, height: geo.size.height)
                    .allowsHitTesting(false)
                }
            )
            .clipped()
            .onAppear {
                guard !reduceMotion else { return }   // gradient stays parked offscreen
                withAnimation(.linear(duration: 1.1).repeatForever(autoreverses: false)) {
                    phase = 1.1
                }
            }
    }
}

extension View {
    func shimmer(color: Color = EcilyDesign.Colors.gold) -> some View {
        modifier(ShimmerModifier(color: color))
    }
}

// MARK: - Trail Connector

struct TrailConnector: View {
    let completed: Bool
    let nodeOnLeft: Bool   // true = current episode node is on the left side

    @Environment(\.colorScheme) private var colorScheme

    private var strokeColor: Color {
        completed
            ? EcilyDesign.Colors.wallStreetGreen.opacity(0.60)
            : (colorScheme == .dark ? Color.white.opacity(0.14) : Color.black.opacity(0.10))
    }

    var body: some View {
        Canvas { context, size in
            // Current node sits at ~28% or ~72% horizontally.
            // Next node is always the opposite side (chapters always alternate).
            let fromX = nodeOnLeft ? size.width * 0.28 : size.width * 0.72
            let toX   = nodeOnLeft ? size.width * 0.72 : size.width * 0.28

            var path = Path()
            path.move(to: CGPoint(x: fromX, y: 0))
            path.addCurve(
                to: CGPoint(x: toX, y: size.height),
                control1: CGPoint(x: fromX, y: size.height * 0.52),
                control2: CGPoint(x: toX,   y: size.height * 0.48)
            )

            context.stroke(
                path,
                with: .color(strokeColor),
                style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [5, 8])
            )
        }
        .frame(height: 72)
    }
}

// MARK: - Cily Coach Bubble

struct CilyCoachBubble: View {
    let text: String
    let isLoading: Bool
    let accentColor: Color

    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            CilyMascotView(size: 32, expression: isLoading ? .thinking : .happy)

            Group {
                if isLoading {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05))
                        .frame(height: 14)
                        .shimmer(color: accentColor)
                } else {
                    Text(text)
                        .font(EcilyDesign.Fonts.display(13, weight: .medium))
                        .foregroundStyle(EcilyDesign.Colors.adaptiveTextSecondary(colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(y: 4)),
                            removal: .opacity
                        ))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                .fill(isDark ? EcilyDesign.Colors.darkCard : EcilyDesign.Colors.lightSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.card, style: .continuous)
                        .stroke(EcilyDesign.Colors.adaptiveBorder(colorScheme), lineWidth: 1)
                )
        )
        .animation(EcilyMotion.flow, value: isLoading)
    }
}

// MARK: - Episode Node

struct EpisodeNodeView: View {
    let episode: BudgetEpisode
    let state: EpisodeState
    let appeared: Bool
    let index: Int

    @State private var glowPulse = false
    @State private var chevronBounce = false
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isDark: Bool { colorScheme == .dark }

    private var nodeSize: CGFloat {
        state == .current ? 88 : 72
    }

    var body: some View {
        ZStack {
            // Outer glow ring — current only
            if state == .current {
                Circle()
                    .fill(episode.accentColor.opacity(glowPulse ? 0.22 : 0.06))
                    .frame(width: nodeSize + 32, height: nodeSize + 32)
                    .blur(radius: glowPulse ? 12 : 6)
                    .animation(
                        reduceMotion ? nil : .easeInOut(duration: 1.4).repeatForever(autoreverses: true),
                        value: glowPulse
                    )
            }

            // Node circle
            Circle()
                .fill(nodeFill)
                .frame(width: nodeSize, height: nodeSize)
                .overlay(
                    Circle()
                        .stroke(nodeBorder, lineWidth: state == .current ? 1.5 : 1)
                )
                .shadow(
                    color: state == .current ? episode.accentColor.opacity(0.30) : .clear,
                    radius: 12, y: 4
                )

            // Icon
            Image(systemName: episode.icon)
                .font(EcilyDesign.Fonts.sans(state == .current ? 30 : 24, weight: .semibold))
                .foregroundStyle(iconColor)
                .symbolRenderingMode(.hierarchical)

            // Completed checkmark overlay
            if state == .completed {
                Circle()
                    .fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.90))
                    .frame(width: 24, height: 24)
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(EcilyDesign.Fonts.sans(11, weight: .black))
                            .foregroundStyle(.black)
                    )
                    .offset(x: 26, y: 26)
            }

            // Locked overlay
            if state == .locked {
                Circle()
                    .fill(.black.opacity(isDark ? 0.50 : 0.25))
                    .frame(width: nodeSize, height: nodeSize)
                Image(systemName: "lock.fill")
                    .font(EcilyDesign.Fonts.sans(16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.45))
            }
        }
        .scaleEffect(appeared ? 1.0 : 0.94)
        .opacity(appeared ? 1 : 0)
        .animation(
            EcilyMotion.flow.delay(Double(index) * 0.07),
            value: appeared
        )
        .task {
            guard state == .current else { return }
            let delay = Double(index) * 0.07 + 0.5
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            guard !Task.isCancelled else { return }
            glowPulse = true
            chevronBounce = true
        }
    }

    // MARK: Styling helpers

    private var nodeFill: some ShapeStyle {
        if state == .completed {
            return AnyShapeStyle(episode.accentColor.opacity(isDark ? 0.22 : 0.14))
        } else if state == .current {
            return AnyShapeStyle(episode.accentColor.opacity(isDark ? 0.18 : 0.12))
        } else {
            return AnyShapeStyle(isDark ? Color.white.opacity(0.04) : Color.black.opacity(0.04))
        }
    }

    private var nodeBorder: Color {
        switch state {
        case .completed: return EcilyDesign.Colors.wallStreetGreen.opacity(0.60)
        case .current:   return episode.accentColor.opacity(0.70)
        case .locked:    return Color.white.opacity(isDark ? 0.07 : 0.20)
        }
    }

    private var iconColor: Color {
        switch state {
        case .completed: return episode.accentColor
        case .current:   return episode.accentColor
        case .locked:    return .white.opacity(0.20)
        }
    }
}

// MARK: - Bouncing Chevron (above current node)

struct BouncingChevron: View {
    let color: Color
    @State private var offset: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Image(systemName: "chevron.down")
            .font(EcilyDesign.Fonts.sans(13, weight: .black))
            .foregroundStyle(color.opacity(0.80))
            .offset(y: offset)
            .onAppear {
                guard !reduceMotion else { return }   // chevron rests in place
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    offset = 7
                }
            }
    }
}

// MARK: - Season Complete Identity Card (shareable)

struct SeasonCompleteCard: View {
    let identity: FinancialIdentity
    let moneyIQ: Int
    let correct: Int
    let total: Int

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(isDark ? Color(hex: "#0D1117") : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(identity.color.opacity(0.35), lineWidth: 1.5)
                )
                .shadow(color: identity.color.opacity(0.22), radius: 28, y: 8)

            // Atmospheric glow
            RadialGradient(
                colors: [identity.color.opacity(isDark ? 0.22 : 0.10), .clear],
                center: .topLeading, startRadius: 0, endRadius: 280
            )
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

            VStack(alignment: .leading, spacing: 0) {
                // Top row
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("BUDGET CITY")
                            .font(EcilyDesign.Fonts.display(10, weight: .black))
                            .foregroundStyle(identity.color.opacity(0.65))
                            .tracking(2.2)
                        Text("Season 1 Complete")
                            .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                            .foregroundStyle(isDark ? Color.white.opacity(0.70) : Color.black.opacity(0.50))
                    }
                    Spacer()
                    Text("ecily")
                        .font(EcilyDesign.Fonts.display(13, weight: .black))
                        .foregroundStyle(identity.color)
                        .tracking(0.5)
                }
                .padding(.horizontal, 24).padding(.top, 24).padding(.bottom, 20)

                Divider()
                    .background(identity.color.opacity(0.18))
                    .padding(.horizontal, 24)

                // Identity
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(identity.color.opacity(isDark ? 0.18 : 0.12))
                            .frame(width: 56, height: 56)
                        Image(systemName: identity.icon)
                            .font(EcilyDesign.Fonts.sans(22, weight: .semibold))
                            .foregroundStyle(identity.color)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(identity.title.uppercased())
                            .font(EcilyDesign.Fonts.display(18, weight: .black))
                            .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                            .tracking(-0.3)
                        Text(identity.blurb)
                            .font(EcilyDesign.Fonts.display(12, weight: .medium))
                            .foregroundStyle(isDark ? Color.white.opacity(0.55) : Color.black.opacity(0.45))
                    }
                }
                .padding(.horizontal, 24).padding(.vertical, 20)

                // Stats row
                HStack(spacing: 0) {
                    statBlock(value: "\(moneyIQ)", label: "MONEY IQ", color: EcilyDesign.Colors.xpBlue)
                    Rectangle()
                        .fill(identity.color.opacity(0.18))
                        .frame(width: 1, height: 36)
                    statBlock(value: "\(correct)/\(total)", label: "CORRECT", color: EcilyDesign.Colors.wallStreetGreen)
                    Rectangle()
                        .fill(identity.color.opacity(0.18))
                        .frame(width: 1, height: 36)
                    statBlock(value: "\(Int(Double(correct) / Double(total) * 100))%", label: "ACCURACY", color: identity.color)
                }
                .padding(.horizontal, 24).padding(.bottom, 24)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func statBlock(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(EcilyDesign.Fonts.mono(20, weight: .bold))
                .foregroundStyle(color)
            Text(label)
                .font(EcilyDesign.Fonts.display(9, weight: .black))
                .foregroundStyle(isDark ? Color.white.opacity(0.40) : Color.black.opacity(0.35))
                .tracking(1.5)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Share Sheet Helper

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}

@MainActor
func renderCardToImage(_ card: SeasonCompleteCard) -> UIImage? {
    // ImageRenderer runs headless — it never populates @Environment(\.colorScheme),
    // so the card would always render in light mode. Pin it to dark explicitly,
    // which is what the share card is designed for.
    let renderer = ImageRenderer(content: card.frame(width: 360).environment(\.colorScheme, .dark))
    renderer.scale = 3.0
    return renderer.uiImage
}
