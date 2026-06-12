//
//  LessonLearningPhase.swift
//  ecily
//
//  Learning phase container + Cily speech bubble + slide visual card.
//  Extracted from LessonView.swift (pure relocation — no behavior change).
//

import SwiftUI

// MARK: - Learning Phase

struct LearningPhaseView: View {
    let world: World
    let lesson: Lesson
    @Binding var currentSlide: Int
    let direction: Int
    let slides: [DynamicSlide]
    @Binding var showSimulator: Bool
    @Binding var hearts: Int
    let onAskCily: () -> Void
    let onNext: () -> Void

    @State private var simulatorOpened = false
    @State private var reflectionAnswered = false

    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    Spacer().frame(height: 100)
                    slideContent
                    Spacer().frame(height: 120)
                }
                .padding(.horizontal, 20)
            }

            VStack {
                Spacer()

                let isInteractive = { if case .interactivePrompt = currentDynamicSlide { return true }; return false }()
                let isReflection  = { if case .reflection = currentDynamicSlide { return true }; return false }()
                let isStoryChoice = { if case .story(.choice) = currentDynamicSlide { return true }; return false }()
                let blocked = (isInteractive && !simulatorOpened) || ((isReflection || isStoryChoice) && !reflectionAnswered)

                // Simulator CTA — only shown on interactive prompt slide
                if case .interactivePrompt(_, let label) = currentDynamicSlide {
                    Button(action: {
                        showSimulator = true
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill").font(EcilyDesign.Fonts.display(13, weight: .semibold))
                            Text(label).font(EcilyDesign.Fonts.display(17, weight: .bold))
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity).frame(height: 56)
                        .background(Capsule().fill(world.accentColor))
                        .shadow(color: world.accentColor.opacity(0.45), radius: 14, y: 5)
                    }
                    .buttonStyle(PressableButtonStyle())
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                }

                // Ask Cily — always visible so students can get help at any slide
                Button(action: onAskCily) {
                    HStack(spacing: 6) {
                        CilyMascotView(size: 20, expression: .hype)
                        Text("Ask Cily")
                            .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                            .foregroundColor(world.accentColor)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(EcilyDesign.Fonts.sans(11, weight: .semibold))
                            .foregroundColor(world.accentColor.opacity(0.6))
                    }
                    .padding(.horizontal, 14).padding(.vertical, 12)
                    .background(world.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(world.accentColor.opacity(0.22), lineWidth: 1))
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.horizontal, 20)
                .padding(.bottom, blocked ? 40 : 8)

                // Main continue button — hidden on interactive prompt until simulator opened,
                // hidden on reflection until answered (then reveals so user taps Next themselves)
                if !blocked {
                    Button(action: {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        simulatorOpened = false
                        reflectionAnswered = false
                        onNext()
                    }) {
                        Text(isLastSlide ? "Quiz time →" : "Makes sense →")
                            .font(EcilyDesign.Fonts.display(17, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity).frame(height: 56)
                            .background(Capsule().fill(world.accentColor))
                            .shadow(color: world.accentColor.opacity(0.45), radius: 14, y: 5)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                    .buttonStyle(PressableButtonStyle())
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
            .animation(EcilyMotion.flow, value: simulatorOpened)
            .animation(EcilyMotion.flow, value: reflectionAnswered)
        }
        // Mirrors the old asyncAfter(0.5) "simulator counts as opened" marker,
        // but cancellable: tied to the sheet flag and torn down with the view.
        .task(id: showSimulator) {
            guard showSimulator else { return }
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            simulatorOpened = true
        }
        // Swipe-to-advance gesture
        .gesture(
            DragGesture(minimumDistance: 40)
                .onEnded { val in
                    // Horizontal intent only — a diagonal scroll flick must never
                    // double as a slide advance (the swipe should not fight the drag).
                    guard abs(val.translation.width) > abs(val.translation.height) else { return }
                    let blocked = { if case .interactivePrompt = currentDynamicSlide { return !simulatorOpened }
                                    if case .reflection = currentDynamicSlide { return true }
                                    if case .story(.choice) = currentDynamicSlide { return !reflectionAnswered }
                                    return false }()
                    if val.translation.width < -40 && !blocked {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        simulatorOpened = false
                        reflectionAnswered = false
                        onNext()
                    } else if val.translation.width > 40 && currentSlide > 0 {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(EcilyMotion.flow) {
                            currentSlide -= 1
                        }
                    }
                }
        )
    }

    private var currentDynamicSlide: DynamicSlide {
        guard currentSlide < slides.count else {
            return slides.last ?? .keyTakeaway(body: "Keep it up!", icon: "star.fill", ageGroup: .midTeen)
        }
        return slides[currentSlide]
    }

    private var isLastSlide: Bool { currentSlide >= slides.count - 1 }

    @ViewBuilder
    private var slideContent: some View {
        switch currentDynamicSlide {
        case .hook(let title, let hookFact, _, let ageGroup):
            HookSlideView(world: world, title: title, hookFact: hookFact, ageGroup: ageGroup)
        case .whyItMatters(let reason):
            WhyItMattersSlideView(world: world, reason: reason)
        case .concept(let title, let bodyText, let firstName):
            ConceptSlideView(world: world, title: title, content: bodyText, firstName: firstName)
        case .visual(let vType, let caption):
            LessonVisualView(visualType: vType, accentColor: world.accentColor, caption: caption)
        case .example(let label, let bodyText):
            ExampleSlideView(world: world, label: label, content: bodyText)
        case .mythBuster(let myth, let truth):
            MythBusterSlideView(world: world, myth: myth, truth: truth)
        case .reflection(let question, let options, let correctIndex, let reaction):
            ReflectionSlideView(world: world, question: question, options: options, correctIndex: correctIndex, reaction: reaction, onAnswered: {
                withAnimation(EcilyMotion.flow) {
                    reflectionAnswered = true
                }
            }, onWrong: {
                hearts = max(0, hearts - 1)
                UINotificationFeedbackGenerator().notificationOccurred(.error)
            })
        case .keyTakeaway(let bodyText, let icon, let ageGroup):
            TakeawaySlideView(world: world, content: bodyText, icon: icon, ageGroup: ageGroup)
        case .actionStep(let steps):
            ActionStepSlideView(world: world, steps: steps)
        case .interactivePrompt(_, let label):
            InteractivePromptSlideView(world: world, label: label)
        case .story(let stage):
            StorySlideView(stage: stage, world: world, onChoiceResolved: {
                withAnimation(EcilyMotion.flow) {
                    reflectionAnswered = true
                }
            })
        }
    }
}

// MARK: - Cily Speech Bubble

struct CilySpeechBubble: View {
    let world: World
    let expression: CilyExpression
    let text: String

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var cardBg: Color   { isDark ? EcilyDesign.Colors.darkCard    : Color.white }
    private var border: Color   { isDark ? EcilyDesign.Colors.darkBorder  : EcilyDesign.Colors.lightBorder }
    private var textPrimary: Color { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }

    var body: some View {
        VStack(spacing: 0) {
            // Bubble + tail drawn as ONE shape — one continuous outline, no broken contour
            Text(text)
                .font(EcilyDesign.Fonts.display(16, weight: .semibold))
                .foregroundColor(textPrimary)
                .lineSpacing(4)
                .padding(20)
                .padding(.bottom, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(SpeechBubbleShape().fill(cardBg))
                .overlay(SpeechBubbleShape().stroke(world.accentColor.opacity(0.2), lineWidth: 1))

            HStack {
                CilyMascotView(size: 70, expression: expression)
                    .padding(.leading, 20).padding(.top, 4)
                Spacer()
            }
        }
    }
}

/// Rounded speech bubble with the tail drawn as part of the same subpath,
/// so fill and stroke wrap bubble + tail in one continuous contour.
private struct SpeechBubbleShape: Shape {
    var cornerRadius: CGFloat = 20
    var tailWidth: CGFloat = 20
    var tailHeight: CGFloat = 14
    var tailX: CGFloat = 30

    func path(in rect: CGRect) -> Path {
        let r = cornerRadius
        let bodyBottom = rect.maxY - tailHeight
        var p = Path()

        p.move(to: CGPoint(x: rect.minX + r, y: rect.minY))
        // Top edge → top-right corner
        p.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + r),
                       control: CGPoint(x: rect.maxX, y: rect.minY))
        // Right edge → bottom-right corner
        p.addLine(to: CGPoint(x: rect.maxX, y: bodyBottom - r))
        p.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: bodyBottom),
                       control: CGPoint(x: rect.maxX, y: bodyBottom))
        // Bottom edge → tail (apex corners rounded via quad curves)
        p.addLine(to: CGPoint(x: tailX + tailWidth, y: bodyBottom))
        p.addLine(to: CGPoint(x: tailX + 2, y: bodyBottom + tailHeight - 2))
        p.addQuadCurve(to: CGPoint(x: tailX - 1, y: bodyBottom + tailHeight - 3),
                       control: CGPoint(x: tailX, y: bodyBottom + tailHeight))
        p.addLine(to: CGPoint(x: tailX, y: bodyBottom))
        // Bottom edge → bottom-left corner
        p.addLine(to: CGPoint(x: rect.minX + r, y: bodyBottom))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: bodyBottom - r),
                       control: CGPoint(x: rect.minX, y: bodyBottom))
        // Left edge → top-left corner
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        p.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY),
                       control: CGPoint(x: rect.minX, y: rect.minY))
        p.closeSubpath()
        return p
    }
}

// MARK: - Slide Visual Card

struct SlideVisualCard: View {
    let world: World
    let lesson: Lesson

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textTertiary: Color  { isDark ? .white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.30) }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(world.accentColor.opacity(0.06))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(world.accentColor.opacity(0.15), lineWidth: 1))
                .frame(height: 140)

            HStack(spacing: 20) {
                Image(systemName: world.icon)
                    .font(EcilyDesign.Fonts.display(44, weight: .semibold))
                    .foregroundColor(world.accentColor)
                    .symbolRenderingMode(.hierarchical)
                    .shadow(color: world.accentColor.opacity(0.5), radius: 16)

                VStack(alignment: .leading, spacing: 6) {
                    Text(lesson.title)
                        .font(EcilyDesign.Fonts.display(16, weight: .black))
                        .foregroundColor(textPrimary)
                    Label("+\(lesson.xpReward) XP on completion", systemImage: "bolt.fill")
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.xpBlue)
                    Label("\(lesson.duration) min read", systemImage: "clock")
                        .font(EcilyDesign.Fonts.display(12, weight: .medium))
                        .foregroundColor(textTertiary)
                }
                Spacer()
            }
            .padding(20)
        }
    }
}
