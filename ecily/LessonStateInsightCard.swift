//
//  LessonStateInsightCard.swift
//  ecily
//
//  Premium state insight card + legacy StateInsightCard alias.
//  Extracted from LessonView.swift (pure relocation, no behavior change).
//

import SwiftUI

// MARK: - Premium State Insight Card

private struct PremiumStateInsightCard: View {
    let state: USState
    let world: World

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50) }

    private var fact: String {
        let facts = state.aiCoachFacts
        guard !facts.isEmpty else {
            return "\(state.displayName)'s minimum wage is $\(String(format: "%.2f", state.minimumWage))/hr."
        }
        let lower = world.id.lowercased()
        if lower.contains("tax"), let f = facts.first(where: { $0.lowercased().contains("tax") }) { return f }
        if (lower.contains("job") || lower.contains("first")),
           let f = facts.first(where: { $0.lowercased().contains("wage") || $0.lowercased().contains("permit") }) { return f }
        if lower.contains("budget"),
           let f = facts.first(where: { $0.lowercased().contains("sales") || $0.lowercased().contains("cost") }) { return f }
        // Deterministic per (state, world) so the fact never flickers between
        // renders (no Swift randomElement / per-launch hashing).
        let key = state.rawValue + world.id
        let idx = key.unicodeScalars.reduce(0) { $0 &+ Int($1.value) } % facts.count
        return facts[idx]
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [world.accentColor.opacity(0.3), world.accentColor.opacity(0.1)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(world.accentColor.opacity(0.3), lineWidth: 1))
                Image(systemName: "mappin.and.ellipse")
                    .font(EcilyDesign.Fonts.display(16, weight: .bold))
                    .foregroundColor(world.accentColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("In \(state.displayName)")
                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                    .foregroundColor(world.accentColor)
                    .tracking(2)
                    .textCase(.uppercase)
                Text(fact)
                    .font(EcilyDesign.Fonts.display(14, weight: .medium))
                    .foregroundColor(textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(3)

                // Provenance: these numbers are real, dated, and your state's own —
                // teach that they're knowable and lookup-able, not memorized trivia.
                HStack(spacing: 5) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 9))
                    Text("Verified \(StatePFLData.verifiedAsOf) · varies by state")
                        .font(EcilyDesign.Fonts.sans(10.5, weight: .semibold))
                }
                .foregroundColor(world.accentColor.opacity(0.75))
                .padding(.top, 3)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(world.accentColor.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                colors: [world.accentColor.opacity(0.4), world.accentColor.opacity(0.1)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.2
                        )
                )
        )
    }
}

// MARK: - State Insight Card (legacy alias, kept for any external callers)

struct StateInsightCard: View {
    let state: USState
    let world: World

    var body: some View {
        PremiumStateInsightCard(state: state, world: world)
    }
}
