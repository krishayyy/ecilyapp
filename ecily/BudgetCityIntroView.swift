// BudgetCityIntroView.swift
// ecily — First-visit cinematic for Budget City.
// Two slides: premise → stakes → "BEGIN SEASON 1"

import SwiftUI

struct BudgetCityIntroView: View {
    var onDismiss: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var slide: Int = 0
    @State private var appeared = false

    private var isDark: Bool { colorScheme == .dark }
    private var tp: Color    { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var ts: Color    { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }

    private let slides: [(headline: String, body: String, icon: String)] = [
        (
            headline: "You're 18.\nJust moved out.",
            body: "First real apartment. First real bills. $800 in your account and no one telling you what to do with it.",
            icon: "house.fill"
        ),
        (
            headline: "Seven chapters.\nOne season.",
            body: "Every choice you make — rent, groceries, subscriptions, a mall temptation, an ER bill — affects the same balance. The decisions compound.",
            icon: "chart.line.uptrend.xyaxis"
        ),
    ]

    var body: some View {
        ZStack {
            isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase
            LinearGradient(
                colors: [
                    EcilyDesign.Colors.gold.opacity(isDark ? 0.22 : 0.12),
                    EcilyDesign.Colors.gold.opacity(isDark ? 0.06 : 0.03),
                    .clear
                ],
                startPoint: .topLeading,
                endPoint: UnitPoint(x: 0.9, y: 0.75)
            )

            VStack(spacing: 0) {
                Spacer()

                // Slide content
                let s = slides[slide]
                VStack(spacing: 28) {
                    Image(systemName: s.icon)
                        .font(.system(size: 64, weight: .semibold))
                        .foregroundStyle(EcilyDesign.Colors.gold)
                        .symbolRenderingMode(.hierarchical)
                        .opacity(appeared ? 1 : 0).scaleEffect(appeared ? 1 : 0.88)
                        .animation(.spring(response: 0.50, dampingFraction: 0.80), value: appeared)

                    VStack(spacing: 12) {
                        Text(s.headline)
                            .font(.system(size: 34, weight: .black, design: .rounded)).tracking(-0.5)
                            .foregroundStyle(tp).multilineTextAlignment(.center)
                            .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 16)
                            .animation(.spring(response: 0.48, dampingFraction: 0.82).delay(0.08), value: appeared)

                        Text(s.body)
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundStyle(ts).multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                            .fixedSize(horizontal: false, vertical: true)
                            .lineSpacing(3)
                            .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 10)
                            .animation(.spring(response: 0.48, dampingFraction: 0.82).delay(0.16), value: appeared)
                    }
                }
                .id(slide)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(y: 20)),
                    removal: .opacity.combined(with: .offset(y: -20))
                ))

                Spacer()

                // Progress dots
                HStack(spacing: 10) {
                    ForEach(0..<slides.count, id: \.self) { i in
                        Capsule()
                            .fill(i == slide ? EcilyDesign.Colors.gold : EcilyDesign.Colors.gold.opacity(0.25))
                            .frame(width: i == slide ? 22 : 8, height: 8)
                            .animation(.spring(response: 0.35, dampingFraction: 0.80), value: slide)
                    }
                }
                .padding(.bottom, 32)
                .opacity(appeared ? 1 : 0)
                .animation(.easeOut(duration: 0.30).delay(0.28), value: appeared)

                // CTA
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    if slide < slides.count - 1 {
                        withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                            appeared = false
                        }
                        Task { @MainActor in
                            try? await Task.sleep(for: .milliseconds(180))
                            slide += 1
                            withAnimation(.spring(response: 0.48, dampingFraction: 0.82)) {
                                appeared = true
                            }
                        }
                    } else {
                        onDismiss()
                    }
                } label: {
                    Text(slide < slides.count - 1 ? "NEXT" : "BEGIN SEASON 1")
                        .font(.system(size: 17, weight: .black, design: .rounded)).tracking(2.2)
                        .foregroundColor(.black)
                        .padding(.horizontal, 56).padding(.vertical, 18)
                        .background(
                            Capsule().fill(EcilyDesign.Colors.gold)
                                .shadow(color: EcilyDesign.Colors.gold.opacity(0.42), radius: 20, y: 7)
                        )
                }
                .buttonStyle(PressableButtonStyle())
                .opacity(appeared ? 1 : 0).scaleEffect(appeared ? 1 : 0.94)
                .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.30), value: appeared)
                .padding(.bottom, 60)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.spring(response: 0.50, dampingFraction: 0.82).delay(0.15)) { appeared = true }
        }
    }
}
