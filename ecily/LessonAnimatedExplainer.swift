//
//  LessonAnimatedExplainer.swift
//  ecily
//
//  Teach-through-animation. Instead of a wall of text, a concept is taught as a
//  short staged sequence: each step advances an animation that SHOWS the idea
//  and pairs it with one readable line. The learner taps through the steps, and
//  the lesson's Continue button stays locked until they reach the last one, so
//  the animation actually teaches rather than decorating.
//
//  Scaling: register a per-lesson canvas in ExplainerRegistry. The engine emits
//  an .animatedTeach beat in place of the plain .concept beat whenever a lesson
//  has one. Flagship: bc_01 (what money is, and why inflation eats it).
//

import SwiftUI

// MARK: - Registry

enum ExplainerRegistry {

    /// Lessons that teach their core concept through a staged animation.
    static func has(_ lessonID: String) -> Bool {
        title(for: lessonID) != nil
    }

    /// The screen title shown above the animation.
    static func title(for lessonID: String) -> String? {
        switch lessonID {
        case "bc_01": return "What money really is"
        case "bc_02": return Bc02Explainer.title
        case "bc_03": return Bc03Explainer.title
        case "bc_04": return Bc04Explainer.title
        case "bc_05": return Bc05Explainer.title
        case "bc_06": return Bc06Explainer.title
        case "bc_07": return Bc07Explainer.title
        case "bc_08": return Bc08Explainer.title
        case "bc_09": return Bc09Explainer.title
        case "bc_10": return Bc10Explainer.title
        case "bc_11": return Bc11Explainer.title
        default:      return nil
        }
    }

    /// The short caption shown under the animation at each step. The count of
    /// captions IS the number of steps.
    static func captions(for lessonID: String) -> [String] {
        switch lessonID {
        case "bc_01":
            return [
                "A $20 bill is just paper. It works because everyone agrees to trust it.",
                "But cash sitting still quietly loses value. $100 today buys about $86 of stuff in five years.",
                "Why? More dollars chasing the same stuff means each dollar buys less. That is inflation.",
                "So money that just sits loses. Money that grows, like a high-yield savings account or investing, wins."
            ]
        case "bc_02": return Bc02Explainer.captions
        case "bc_03": return Bc03Explainer.captions
        case "bc_04": return Bc04Explainer.captions
        case "bc_05": return Bc05Explainer.captions
        case "bc_06": return Bc06Explainer.captions
        case "bc_07": return Bc07Explainer.captions
        case "bc_08": return Bc08Explainer.captions
        case "bc_09": return Bc09Explainer.captions
        case "bc_10": return Bc10Explainer.captions
        case "bc_11": return Bc11Explainer.captions
        default:
            return []
        }
    }

    /// The animation for a step. One canvas per lesson, switched by step index.
    @ViewBuilder
    static func canvas(for lessonID: String, step: Int, accent: Color) -> some View {
        switch lessonID {
        case "bc_01": MoneyInflationCanvas(step: step, accent: accent)
        case "bc_02": Bc02Explainer.canvas(step: step, accent: accent)
        case "bc_03": Bc03Explainer.canvas(step: step, accent: accent)
        case "bc_04": Bc04Explainer.canvas(step: step, accent: accent)
        case "bc_05": Bc05Explainer.canvas(step: step, accent: accent)
        case "bc_06": Bc06Explainer.canvas(step: step, accent: accent)
        case "bc_07": Bc07Explainer.canvas(step: step, accent: accent)
        case "bc_08": Bc08Explainer.canvas(step: step, accent: accent)
        case "bc_09": Bc09Explainer.canvas(step: step, accent: accent)
        case "bc_10": Bc10Explainer.canvas(step: step, accent: accent)
        case "bc_11": Bc11Explainer.canvas(step: step, accent: accent)
        default:      EmptyView()
        }
    }

    /// Builds the full staged explainer view for a lesson, type-erased so the
    /// player can render it without knowing the canvas type.
    static func view(for lessonID: String, accent: Color, fg: Color, onComplete: @escaping () -> Void) -> AnyView {
        AnyView(
            StagedExplainerView(
                lessonID: lessonID,
                captions: captions(for: lessonID),
                accent: accent,
                fg: fg,
                onComplete: onComplete
            )
        )
    }
}

// MARK: - Staged container

/// The reusable chrome: step dots, the current step's canvas, its caption, and
/// a Next affordance. Fires `onComplete` once the last step is reached, which
/// is what unlocks the lesson's Continue button.
struct StagedExplainerView: View {
    let lessonID: String
    let captions: [String]
    let accent: Color
    let fg: Color
    let onComplete: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = 0
    @State private var captionIn = false

    private var isLast: Bool { step >= captions.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 8)

            // Eyebrow + step counter
            HStack(spacing: 8) {
                Text("THE IDEA")
                    .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    .tracking(2)
                    .foregroundColor(accent)
                Spacer()
                Text("\(step + 1) / \(captions.count)")
                    .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    .foregroundColor(fg.opacity(0.4))
            }

            // The animation. `.id(step)` re-mounts it so each step's entrance
            // animation plays fresh.
            ExplainerRegistry.canvas(for: lessonID, step: step, accent: accent)
                .frame(maxWidth: .infinity)
                .frame(height: 248)
                .id(step)
                .transition(.opacity)
                .padding(.top, 18)

            // The teaching line for this step.
            Text(captions.indices.contains(step) ? captions[step] : "")
                .font(EcilyDesign.Fonts.display(18, weight: .medium))
                .foregroundColor(fg.opacity(0.85))
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 84, alignment: .top)
                .opacity(captionIn ? 1 : 0)
                .offset(y: captionIn || reduceMotion ? 0 : 8)
                .padding(.top, 20)
                .padding(.horizontal, 6)
                .id("cap\(step)")

            // Step dots
            HStack(spacing: 7) {
                ForEach(0..<captions.count, id: \.self) { i in
                    Capsule()
                        .fill(i == step ? accent : fg.opacity(0.18))
                        .frame(width: i == step ? 20 : 7, height: 7)
                }
            }
            .padding(.top, 18)

            Spacer(minLength: 8)

            // Next, only while there are more steps. On the last step the
            // player's own Continue button takes over (now unlocked).
            if !isLast {
                Button {
                    advance()
                } label: {
                    HStack(spacing: 6) {
                        Text("Next")
                        Image(systemName: "arrow.right")
                    }
                    .font(EcilyDesign.Fonts.display(15, weight: .bold))
                    .foregroundColor(accent)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 11)
                    .background(
                        Capsule().fill(accent.opacity(colorScheme == .dark ? 0.16 : 0.10))
                    )
                }
                .transition(.opacity)
            }
        }
        .onAppear {
            #if DEBUG
            // Canvas QA: `-explainerStep N` lands directly on step N for a screenshot.
            let args = ProcessInfo.processInfo.arguments
            if let f = args.firstIndex(of: "-explainerStep"), args.indices.contains(f + 1),
               let n = Int(args[f + 1]), captions.indices.contains(n) {
                step = n
            }
            #endif
            revealCaption()
            // Single-step explainers (or jumping to the last step) are done on appear.
            if isLast { onComplete() }
        }
    }

    private func advance() {
        guard !isLast else { return }
        Haptics.soft()
        captionIn = false
        withAnimation(EcilyMotion.snap) {
            step += 1
        }
        revealCaption()
        if isLast { onComplete() }
    }

    private func revealCaption() {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.32).delay(0.14)) {
            captionIn = true
        }
    }
}

// MARK: - bc_01 canvas: what money is, and inflation

/// Four scenes that teach the money/inflation idea by showing it: shared trust,
/// cash quietly eroding, why more dollars shrink each dollar, and growth winning.
struct MoneyInflationCanvas: View {
    let step: Int
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        ZStack {
            switch step {
            case 0: TrustScene(accent: accent)
            case 1: ErosionScene(accent: accent)
            case 2: InflationScene(accent: accent)
            default: GrowthScene(accent: accent)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// Scene 1: a $20 bill is accepted everywhere because people trust it.
private struct TrustScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var on = false

    private let places: [(icon: String, label: String)] = [
        ("storefront.fill", "Any store"),
        ("fork.knife", "For food"),
        ("person.2.fill", "A friend")
    ]

    var body: some View {
        VStack(spacing: 20) {
            // The bill: a real $20, just sitting there. Static, no light-up.
            DollarBillView(width: 248)

            Image(systemName: "arrow.down")
                .font(EcilyDesign.Fonts.sans(16, weight: .bold))
                .foregroundColor(accent.opacity(0.4))
                .opacity(on ? 1 : 0)

            // Accepted everywhere
            HStack(spacing: 10) {
                ForEach(Array(places.enumerated()), id: \.offset) { idx, place in
                    VStack(spacing: 6) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: place.icon)
                                .font(EcilyDesign.Fonts.sans(22, weight: .semibold))
                                .foregroundColor(EcilyDesign.Colors.success)
                                .frame(width: 54, height: 54)
                                .background(Circle().fill(EcilyDesign.Colors.success.opacity(0.12)))
                            Image(systemName: "checkmark.circle.fill")
                                .font(EcilyDesign.Fonts.sans(15, weight: .bold))
                                .foregroundColor(EcilyDesign.Colors.success)
                                .background(Circle().fill(Color(.systemBackground)))
                                .offset(x: 4, y: -4)
                        }
                        Text(place.label)
                            .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                            .foregroundColor(Color(.secondaryLabel))
                    }
                    .scaleEffect(on ? 1 : 0.8)
                    .opacity(on ? 1 : 0)
                    .animation(.spring(response: 0.45, dampingFraction: 0.7).delay(0.25 + Double(idx) * 0.18), value: on)
                }
            }
        }
        .onAppear { withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { on = true } }
    }
}

// Scene 2: the same $100 buys less over five years.
private struct ErosionScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var shrunk = false

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            valueBar(label: "2020", amount: "$100", fraction: 1.0,
                     color: accent, shown: true)
            valueBar(label: "2025", amount: "$86", fraction: shrunk ? 0.86 : 1.0,
                     color: EcilyDesign.Colors.error, shown: shrunk)

            Text("Same $100. Less stuff.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .opacity(shrunk ? 1 : 0)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.horizontal, 10)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.1).delay(0.3)) { shrunk = true }
        }
    }

    private func valueBar(label: String, amount: String, fraction: Double, color: Color, shown: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(color.opacity(0.12))
                        .frame(height: 34)
                    Capsule().fill(color)
                        .frame(width: max(40, geo.size.width * fraction), height: 34)
                        .overlay(
                            Text(amount)
                                .font(EcilyDesign.Fonts.display(15, weight: .black))
                                .foregroundColor(.white)
                                .padding(.leading, 14),
                            alignment: .leading
                        )
                }
            }
            .frame(height: 34)
            .opacity(shown ? 1 : 0.25)
        }
    }
}

// Scene 3: more dollars, same goods, so each dollar shrinks.
private struct InflationScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var on = false

    var body: some View {
        VStack(spacing: 18) {
            HStack(alignment: .top, spacing: 28) {
                column(title: "DOLLARS", icon: "dollarsign.circle.fill",
                       count: on ? 6 : 2, color: accent, growing: true)
                column(title: "STUFF", icon: "cube.box.fill",
                       count: 3, color: Color(.secondaryLabel), growing: false)
            }

            Text("More dollars, same stuff, so each one buys less.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .multilineTextAlignment(.center)
                .opacity(on ? 1 : 0)
        }
        .onAppear { withAnimation(.easeOut(duration: 0.9).delay(0.2)) { on = true } }
    }

    private func column(title: String, icon: String, count: Int, color: Color, growing: Bool) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(EcilyDesign.Fonts.display(10, weight: .black))
                .tracking(2)
                .foregroundColor(color)
            // Wrap icons in a flexible grid (2 columns).
            LazyVGrid(columns: [GridItem(.fixed(26)), GridItem(.fixed(26))], spacing: 8) {
                ForEach(0..<6, id: \.self) { i in
                    Image(systemName: icon)
                        .font(EcilyDesign.Fonts.sans(20, weight: .semibold))
                        .foregroundColor(color)
                        .opacity(i < count ? 1 : 0)
                        .scaleEffect(i < count ? 1 : 0.5)
                        .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(Double(i) * 0.08), value: count)
                }
            }
            .frame(width: 72)
        }
    }
}

// MARK: - The $20 bill

/// A real, photoreal $20 bill (public-domain US currency, embedded as an asset).
/// Static, it just sits there like money.
struct DollarBillView: View {
    var width: CGFloat = 248

    var body: some View {
        Image("TwentyDollarBill")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: width)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.black.opacity(0.12), lineWidth: 0.5)
            )
            .shadow(color: .black.opacity(0.28), radius: 10, x: 0, y: 5)
    }
}

// Scene 4: money that grows beats money that sits. Two clean diverging bars in
// the same style as the erosion scene, so the contrast reads instantly.
private struct GrowthScene: View {
    let accent: Color
    @Environment(\.colorScheme) private var colorScheme
    @State private var grown = false

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            bar(label: "Cash, just sitting", icon: "arrow.down.right",
                amount: "$74", fraction: grown ? 0.38 : 0.04, color: EcilyDesign.Colors.error)
            bar(label: "Invested at 7%", icon: "arrow.up.right",
                amount: "$197", fraction: grown ? 1.0 : 0.04, color: accent)

            Text("Same $100 start. Ten years later.")
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(Color(.tertiaryLabel))
                .frame(maxWidth: .infinity, alignment: .center)
                .opacity(grown ? 1 : 0)
        }
        .padding(.horizontal, 10)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).delay(0.3)) { grown = true }
        }
    }

    private func bar(label: String, icon: String, amount: String, fraction: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(EcilyDesign.Fonts.sans(11, weight: .bold))
                    .foregroundColor(color)
                Text(label)
                    .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    .foregroundColor(Color(.secondaryLabel))
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(color.opacity(0.12)).frame(height: 34)
                    Capsule().fill(color)
                        .frame(width: max(46, geo.size.width * fraction), height: 34)
                        .overlay(
                            Text(amount)
                                .font(EcilyDesign.Fonts.display(15, weight: .black))
                                .foregroundColor(.white)
                                .padding(.leading, 14),
                            alignment: .leading
                        )
                }
            }
            .frame(height: 34)
        }
    }
}
