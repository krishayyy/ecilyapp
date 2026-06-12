//
//  LessonQuizExplanation.swift
//  ecily
//
//  Quiz explanation panel + rounded-corner shape helper.
//  Extracted from LessonView.swift (pure relocation — no behavior change).
//

import SwiftUI

// MARK: - Quiz Explanation Panel

struct QuizExplanationPanel: View {
    let isCorrect: Bool
    let explanation: String
    let world: World
    let currentQuiz: Int
    let totalQuiz: Int
    let onNext: () -> Void
    let onAskCily: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }

    private var accent: Color    { isCorrect ? EcilyDesign.Colors.success : EcilyDesign.Colors.error }
    private var headerText: String { isCorrect ? "NAILED IT" : "NOT QUITE" }
    private var ctaLabel: String {
        currentQuiz >= totalQuiz - 1
            ? (isCorrect ? "See Results" : "Keep Going")
            : (isCorrect ? "Next Question" : "Keep Going")
    }

    @State private var appeared   = false
    @State private var xpVisible  = false

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                // ── Header ──────────────────────────────────────────────
                HStack(alignment: .center, spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(accent.opacity(isDark ? 0.18 : 0.13))
                            .frame(width: 44, height: 44)
                        Image(systemName: isCorrect ? "checkmark" : "xmark")
                            .font(EcilyDesign.Fonts.display(18, weight: .black))
                            .foregroundColor(accent)
                    }
                    .scaleEffect(appeared ? 1 : 0.72)
                    // Token sweep: 0.32/0.68 has no EcilyMotion token within ~15%
                    // (toggle damping is 0.80) — intentional verdict pop, kept as authored.
                    .animation(.spring(response: 0.32, dampingFraction: 0.68).delay(0.04), value: appeared)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(headerText)
                            .font(EcilyDesign.Fonts.display(22, weight: .black))
                            .foregroundColor(accent)
                            .tracking(0.4)

                        if isCorrect {
                            Text("Keep this streak alive")
                                .font(EcilyDesign.Fonts.display(12, weight: .medium))
                                .foregroundColor(accent.opacity(0.65))
                        } else {
                            Text("You'll get it next time")
                                .font(EcilyDesign.Fonts.display(12, weight: .medium))
                                .foregroundColor(accent.opacity(0.65))
                        }
                    }
                    .offset(x: appeared ? 0 : -8)
                    .animation(EcilyMotion.slam.delay(0.06), value: appeared)

                    Spacer()

                    // XP pill springs in only on correct
                    if isCorrect {
                        HStack(spacing: 3) {
                            Image(systemName: "bolt.fill")
                                .font(EcilyDesign.Fonts.sans(10, weight: .bold))
                            Text("+XP")
                                .font(EcilyDesign.Fonts.display(12, weight: .black))
                        }
                        .foregroundColor(EcilyDesign.Colors.gold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(EcilyDesign.Colors.gold.opacity(isDark ? 0.16 : 0.12))
                                .overlay(Capsule().strokeBorder(EcilyDesign.Colors.gold.opacity(0.30), lineWidth: 1))
                        )
                        .scaleEffect(xpVisible ? 1.0 : 0.72)
                        .opacity(xpVisible ? 1 : 0)
                        // Token sweep: 0.35/0.65 has no EcilyMotion token within ~15%
                        // (slam damping is 0.75) — intentional XP-pill pop at the
                        // damping floor, kept as authored.
                        .animation(.spring(response: 0.35, dampingFraction: 0.65).delay(0.18), value: xpVisible)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 16)

                // ── Divider ─────────────────────────────────────────────
                Rectangle()
                    .fill(accent.opacity(isDark ? 0.14 : 0.10))
                    .frame(height: 1)
                    .padding(.horizontal, 20)

                // ── Explanation ──────────────────────────────────────────
                Text(explanation)
                    .font(EcilyDesign.Fonts.display(15, weight: .medium))
                    .foregroundColor(isDark ? Color.white.opacity(0.80) : Color(hex: "#1A1A1A").opacity(0.78))
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 6)
                    .animation(EcilyMotion.flow.delay(0.10), value: appeared)

                // ── Actions ──────────────────────────────────────────────
                HStack(spacing: 12) {
                    // Ask Cily — secondary action
                    Button(action: onAskCily) {
                        HStack(spacing: 5) {
                            Image(systemName: "bubble.left.fill")
                                .font(EcilyDesign.Fonts.sans(11, weight: .semibold))
                            Text("Ask Cily")
                                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                        }
                        .foregroundColor(isDark ? Color.white.opacity(0.65) : Color(hex: "#1A1A1A").opacity(0.60))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05))
                                .overlay(
                                    Capsule()
                                        .strokeBorder(isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.08), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(PressableButtonStyle())

                    // Primary CTA
                    Button(action: onNext) {
                        HStack(spacing: 6) {
                            Text(ctaLabel)
                                .font(EcilyDesign.Fonts.display(16, weight: .black))
                            Image(systemName: "arrow.right")
                                .font(EcilyDesign.Fonts.sans(13, weight: .bold))
                        }
                        .foregroundColor(isDark ? Color(hex: "#050508") : .white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            Capsule()
                                .fill(accent)
                                .shadow(color: accent.opacity(0.45), radius: 14, y: 5)
                        )
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .background(
            // Material panel — underlying lesson content glows through, Apple Fitness style
            ZStack {
                RoundedCorner(radius: 32, corners: [.topLeft, .topRight])
                    .fill(.ultraThinMaterial)
                RoundedCorner(radius: 32, corners: [.topLeft, .topRight])
                    .fill(accent.opacity(isDark ? 0.06 : 0.04))
            }
            .overlay(
                RoundedCorner(radius: 32, corners: [.topLeft, .topRight])
                    .stroke(accent.opacity(isDark ? 0.18 : 0.12), lineWidth: 1)
            )
        )
        .shadow(color: accent.opacity(0.12), radius: 24, y: -4)
        .ignoresSafeArea(edges: .bottom)
        .onAppear {
            withAnimation { appeared = true }
        }
        // XP pill beat — `.task` is cancelled with the panel, so the pill can't
        // spring in (or animate state) after the learner has already advanced.
        .task {
            guard isCorrect else { return }
            try? await Task.sleep(nanoseconds: 220_000_000)
            guard !Task.isCancelled else { return }
            withAnimation { xpVisible = true }
        }
    }
}

// Helper for selective corner rounding
private struct RoundedCorner: Shape {
    var radius: CGFloat; var corners: UIRectCorner
    func path(in rect: CGRect) -> Path {
        Path(UIBezierPath(roundedRect: rect, byRoundingCorners: corners,
                          cornerRadii: CGSize(width: radius, height: radius)).cgPath)
    }
}
