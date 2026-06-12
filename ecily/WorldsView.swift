//
//  WorldsView.swift
//  ecily

import SwiftUI

// MARK: - Worlds View

struct WorldsView: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var groq: GroqService
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedWorld: World? = nil
    @State private var appeared = false
    @State private var showBudgetCity = false
    @State private var lockedWorldInfo: World? = nil

    private var accent: Color { userVM.accentColor }
    private var isDark: Bool  { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? Color.white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45) }

    var body: some View {
        ZStack {
            // Atmospheric background
            ZStack {
                isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase
                LinearGradient(
                    colors: [
                        accent.opacity(isDark ? 0.50 : 0.26),
                        accent.opacity(isDark ? 0.16 : 0.06),
                        accent.opacity(isDark ? 0.04 : 0.0),
                        .clear
                    ],
                    startPoint: .topLeading,
                    endPoint: UnitPoint(x: 0.85, y: 0.72)
                )
            }
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Worlds")
                            .font(EcilyDesign.Fonts.display(46, weight: .bold))
                            .foregroundStyle(textPrimary)
                            .tracking(-0.5)
                        Text("Pick a world. Level up your money.")
                            .font(EcilyDesign.Fonts.display(15, weight: .light))
                            .foregroundStyle(textSecondary)
                            .tracking(0.2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 28)
                    // ScrollView already respects the top safe area — a fixed 16pt
                    // offset stays consistent across Dynamic Island / notch / SE.
                    .padding(.top, 16)
                    .padding(.bottom, 24)

                    // Lead with momentum — surface where to jump back in before the grid
                    if let resume = continueWorld {
                        ContinueWorldCard(
                            world: resume,
                            progress: worldProgress(resume),
                            isFresh: !hasAnyProgress,
                            isDark: isDark,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary
                        ) {
                            if resume.id == "budget_city" {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                showBudgetCity = true
                            } else {
                                withAnimation(EcilyMotion.transition) {
                                    selectedWorld = resume
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 18)
                        .animation(EcilyMotion.transition, value: appeared)
                    }

                    HStack {
                        Text("All worlds")
                            .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                            .foregroundStyle(textSecondary)
                            .tracking(0.6)
                            .textCase(.uppercase)
                        Spacer()
                    }
                    .padding(.horizontal, 28)
                    .padding(.bottom, 14)

                    VStack(spacing: 18) {
                        ForEach(Array(Curriculum.worlds.enumerated()), id: \.offset) { index, world in
                            let locked = isWorldLocked(world)
                            WorldCard(
                                world: world,
                                progress: worldProgress(world),
                                index: index,
                                isDark: isDark,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                                isLocked: locked
                            ) {
                                if locked {
                                    // Locked worlds stay tappable — the tap explains the lock.
                                    UINotificationFeedbackGenerator().notificationOccurred(.warning)
                                    lockedWorldInfo = world
                                } else if world.id == "budget_city" {
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                    showBudgetCity = true
                                } else {
                                    withAnimation(EcilyMotion.transition) {
                                        selectedWorld = world
                                    }
                                }
                            }
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 24)
                            .animation(
                                EcilyMotion.transition.delay(Double(index) * EcilyMotion.staggerStep),
                                value: appeared
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 110)
                }
            }

            // Cinematic world portal — same ZStack hierarchy for full transition control
            if let world = selectedWorld {
                WorldDetailView(
                    world: world,
                    onDismiss: {
                        withAnimation(EcilyMotion.flow) {
                            selectedWorld = nil
                        }
                    }
                )
                .environmentObject(userVM)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
                .zIndex(10)
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.93, anchor: .center).combined(with: .opacity),
                    removal:   .scale(scale: 1.04, anchor: .center).combined(with: .opacity)
                ))
            }
        }
        .onAppear { appeared = true }
        .fullScreenCover(isPresented: $showBudgetCity) {
            BudgetCityTrailView()
                .environmentObject(userVM)
                .environmentObject(groq)
        }
        .sheet(item: $lockedWorldInfo) { world in
            WorldLockSheet(world: world)
        }
    }

    private func worldProgress(_ world: World) -> Double {
        guard let user = userVM.user else { return 0 }
        let completed = world.lessons.filter { user.completedLessons.contains($0.id) }.count
        return Double(completed) / Double(max(1, world.lessons.count))
    }

    /// Prerequisite gating — `isWorldUnlocked` already honors the grandfather
    /// clause for worlds the learner has started.
    private func isWorldLocked(_ world: World) -> Bool {
        !Curriculum.isWorldUnlocked(world, completedLessonIDs: userVM.user?.completedLessons ?? [])
    }

    /// True once the learner has finished at least one lesson anywhere.
    private var hasAnyProgress: Bool {
        Curriculum.worlds.contains { worldProgress($0) > 0 }
    }

    /// Where to jump back in: the furthest-along world that isn't mastered yet,
    /// falling back to the first *unlocked* world for a fresh start — the hero
    /// card never features a world the learner can't enter.
    private var continueWorld: World? {
        let inFlight = Curriculum.worlds
            .filter { p in let v = worldProgress(p); return v > 0 && v < 1.0 }
            .max(by: { worldProgress($0) < worldProgress($1) })
        if let inFlight { return inFlight }
        // Nothing in progress — point at the first unlocked world that isn't mastered.
        return Curriculum.worlds.first(where: { worldProgress($0) < 1.0 && !isWorldLocked($0) })
            ?? Curriculum.worlds.first
    }
}

// MARK: - Continue World Card (momentum hero)

/// A large, inviting "pick up where you left off" card that leads the screen
/// so the first thing isn't a wall of 0%s. Self-contained, reuses world data.
struct ContinueWorldCard: View {
    let world: World
    let progress: Double
    let isFresh: Bool
    let isDark: Bool
    let textPrimary: Color
    let textSecondary: Color
    let onTap: () -> Void

    @State private var progressAnimated: Double = 0

    // Round, don't truncate — 3/7 complete is 0.428…, and Int() would show "2/7".
    private var completedCount: Int { Int((progress * Double(world.lessons.count)).rounded()) }

    private var eyebrow: String { isFresh ? "Start here" : "Pick up where you left off" }

    private var headline: String {
        isFresh ? "Jump in" : "Keep going"
    }

    private var subline: String {
        if isFresh {
            return "Five minutes in \(world.name) and you're already ahead of most adults."
        }
        let left = max(0, world.lessons.count - completedCount)
        if left == 1 {
            return "One lesson left in \(world.name). Don't leave it hanging."
        }
        return "\(left) lessons left in \(world.name). You've got momentum — use it."
    }

    var body: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            onTap()
        }) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(world.accentColor.opacity(isDark ? 0.22 : 0.14))
                            .frame(width: 64, height: 64)
                        Image(systemName: world.icon)
                            .font(EcilyDesign.Fonts.display(30, weight: .semibold))
                            .foregroundStyle(world.accentColor)
                            .symbolRenderingMode(.hierarchical)
                    }

                    VStack(alignment: .leading, spacing: 5) {
                        Text(eyebrow)
                            .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                            .foregroundStyle(world.accentColor)
                            .tracking(0.6)
                            .textCase(.uppercase)
                        Text(headline)
                            .font(EcilyDesign.Fonts.display(22, weight: .bold))
                            .foregroundStyle(textPrimary)
                    }

                    Spacer(minLength: 8)

                    Image(systemName: "arrow.right")
                        .font(EcilyDesign.Fonts.display(16, weight: .bold))
                        .foregroundStyle(world.accentColor)
                        .frame(width: 40, height: 40)
                        .background(
                            Circle().fill(world.accentColor.opacity(isDark ? 0.18 : 0.12))
                        )
                }

                Text(subline)
                    .font(EcilyDesign.Fonts.display(13, weight: .regular))
                    .foregroundStyle(textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
                    .padding(.top, 14)

                if !isFresh {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(world.accentColor.opacity(0.14))
                                .frame(height: 5)
                            Capsule()
                                .fill(world.accentColor)
                                .frame(width: geo.size.width * progressAnimated, height: 5)
                        }
                    }
                    .frame(height: 5)
                    .padding(.top, 14)
                }
            }
            .padding(22)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(isDark ? Color.white.opacity(0.07) : Color.white.opacity(0.92))
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    world.accentColor.opacity(isDark ? 0.16 : 0.10),
                                    world.accentColor.opacity(0)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .shadow(
                    color: isDark ? world.accentColor.opacity(0.18) : world.accentColor.opacity(0.14),
                    radius: 22, y: 8
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(
                            isDark ? world.accentColor.opacity(0.24) : world.accentColor.opacity(0.16),
                            lineWidth: 1
                        )
                )
            )
        }
        .accessibilityLabel("\(eyebrow). \(world.name). \(subline)")
        .accessibilityHint("Opens this world")
        .accessibilityAddTraits(.isButton)
        .buttonStyle(PressableButtonStyle())
        .onAppear {
            withAnimation(.spring(response: 1.0, dampingFraction: 0.85).delay(0.2)) {
                progressAnimated = progress
            }
        }
    }
}

// MARK: - World Card

struct WorldCard: View {
    let world: World
    let progress: Double
    let index: Int
    let isDark: Bool
    let textPrimary: Color
    let textSecondary: Color
    var isLocked: Bool = false
    let onTap: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progressAnimated: Double = 0
    /// Increments on locked-card taps — drives the shake-lite refusal gesture.
    @State private var shakeTick = 0

    // Round, don't truncate — 3/7 complete is 0.428…, and Int() would show "2/7".
    private var completedCount: Int { Int((progress * Double(world.lessons.count)).rounded()) }
    private var isMastered: Bool { progress >= 1.0 }
    private var hasProgress: Bool { progress > 0 }
    private var lockReason: String? { Curriculum.lockReason(for: world.id) }

    var body: some View {
        Button(action: {
            // Locked cards still fire — the parent shows the lock reason.
            // The card itself answers by touch: shake-lite refusal alongside
            // the parent's soft warning haptic, never silence.
            if isLocked {
                if !reduceMotion { shakeTick += 1 }
            } else {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
            onTap()
        }) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(world.accentColor.opacity(isDark ? 0.18 : 0.10))
                        .frame(width: 62, height: 62)
                    Image(systemName: world.icon)
                        .font(EcilyDesign.Fonts.display(26, weight: .medium))
                        .foregroundStyle(world.accentColor)
                        .symbolRenderingMode(.hierarchical)
                }
                .saturation(isLocked ? 0.2 : 1)
                .opacity(isLocked ? 0.45 : 1)

                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Text(world.name)
                            .font(EcilyDesign.Fonts.display(17, weight: .semibold))
                            .foregroundStyle(isLocked ? textSecondary : textPrimary)
                        if isMastered {
                            Image(systemName: "checkmark.seal.fill")
                                .font(EcilyDesign.Fonts.display(13))
                                .foregroundStyle(world.accentColor)
                        }
                    }
                    Text(world.subtitle)
                        .font(EcilyDesign.Fonts.display(13, weight: .regular))
                        .foregroundStyle(textSecondary.opacity(isLocked ? 0.7 : 1))
                        // Two lines before truncating — long subtitles survive
                        // accessibility text sizes (content is never 1-line clipped).
                        .lineLimit(2)

                    if isLocked {
                        // No progress bar on a gated world — the row reads as
                        // "not yet," not "0% behind."
                        Spacer().frame(height: 3).padding(.top, 4)
                    } else {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(world.accentColor.opacity(0.12))
                                    .frame(height: 3)
                                Capsule()
                                    .fill(world.accentColor)
                                    .frame(width: geo.size.width * progressAnimated, height: 3)
                            }
                        }
                        .frame(height: 3)
                        .padding(.top, 4)
                    }
                }

                Spacer(minLength: 8)

                VStack(alignment: .trailing, spacing: 4) {
                    if isLocked {
                        HStack(spacing: 4) {
                            Image(systemName: "lock.fill")
                                .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                            Text("Locked")
                                .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                        }
                        .foregroundStyle(textSecondary)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(
                            Capsule().fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05))
                        )
                    } else if hasProgress {
                        Text("\(completedCount)/\(world.lessons.count)")
                            .font(EcilyDesign.Fonts.display(13, weight: .semibold).monospacedDigit())
                            .foregroundStyle(world.accentColor)
                    } else {
                        Text("New")
                            .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                            .foregroundStyle(world.accentColor)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(
                                Capsule().fill(world.accentColor.opacity(isDark ? 0.16 : 0.10))
                            )
                    }
                    Image(systemName: isLocked ? "info.circle" : "chevron.right")
                        .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                        .foregroundStyle(textSecondary.opacity(0.5))
                }
                .padding(.trailing, 18)
            }
            .padding(18)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.90))
                    if isDark {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(world.accentColor.opacity(0.04))
                    }
                    // Static accent tint — resting list rows don't animate.
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(
                            RadialGradient(
                                colors: [
                                    world.accentColor.opacity(isDark ? 0.14 : 0.09),
                                    .clear
                                ],
                                center: UnitPoint(x: 0.12, y: 0.2),
                                startRadius: 0,
                                endRadius: 180
                            )
                        )
                        .allowsHitTesting(false)
                }
                .shadow(
                    color: isDark ? .clear : world.accentColor.opacity(0.10),
                    radius: 16, y: 4
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(
                            isDark
                                ? world.accentColor.opacity(0.18)
                                : EcilyDesign.Colors.lightBorder,
                            lineWidth: 1
                        )
                )
            )
            // Shake-lite: a short decaying oscillation that reads as "not yet" —
            // smaller amplitude than the shop's insufficient-funds shake.
            .keyframeAnimator(initialValue: CGFloat(0), trigger: shakeTick) { view, x in
                view.offset(x: x)
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(CGFloat(-5), duration: EcilyMotion.impactShakeDuration * 0.2)
                    LinearKeyframe(CGFloat(4),  duration: EcilyMotion.impactShakeDuration * 0.2)
                    LinearKeyframe(CGFloat(-2), duration: EcilyMotion.impactShakeDuration * 0.2)
                    LinearKeyframe(CGFloat(1),  duration: EcilyMotion.impactShakeDuration * 0.2)
                    LinearKeyframe(CGFloat(0),  duration: EcilyMotion.impactShakeDuration * 0.2)
                }
            }
        }
        .accessibilityLabel(
            isLocked
                ? "Locked. \(lockReason ?? "Finish the previous world to unlock \(world.name).")"
                : "\(world.name). \(world.subtitle). \(completedCount) of \(world.lessons.count) lessons complete."
        )
        .accessibilityHint(isLocked ? "Shows why \(world.name) is locked" : "Opens lesson list")
        .accessibilityAddTraits(.isButton)
        .buttonStyle(PressableButtonStyle())
        .onAppear {
            withAnimation(EcilyMotion.fill.delay(Double(index) * 0.08 + 0.25)) {
                progressAnimated = progress
            }
        }
    }
}

// MARK: - World Lock Sheet

/// Small sheet explaining why a world is gated — shown when a locked world
/// card is tapped (from WorldsView or the HomeView carousel).
struct WorldLockSheet: View {
    let world: World
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50) }

    private var reason: String {
        Curriculum.lockReason(for: world.id)
            ?? "Finish the previous world to unlock \(world.name)."
    }

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(world.accentColor.opacity(isDark ? 0.18 : 0.12))
                    .frame(width: 68, height: 68)
                Image(systemName: "lock.fill")
                    .font(EcilyDesign.Fonts.display(28, weight: .semibold))
                    .foregroundStyle(world.accentColor)
                    .symbolRenderingMode(.hierarchical)
            }
            .padding(.top, 30)

            Text("\(world.name) is locked")
                .font(EcilyDesign.Fonts.display(21, weight: .bold))
                .foregroundStyle(textPrimary)
                .multilineTextAlignment(.center)

            Text(reason)
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundStyle(textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 32)

            Button {
                dismiss()
            } label: {
                Text("Got it")
                    .font(EcilyDesign.Fonts.display(16, weight: .bold))
                    .foregroundStyle(isDark ? Color(hex: "#0F0F0F") : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        Capsule().fill(world.accentColor)
                    )
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.horizontal, 28)
            .padding(.top, 6)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
        // Second detent gives Dynamic Type room — long lock reasons can expand
        // instead of clipping behind the fixed-height sheet.
        .presentationDetents([.height(310), .medium])
        .presentationCornerRadius(32)
        .presentationBackground(
            isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase
        )
        .presentationDragIndicator(.visible)
    }
}

// MARK: - World Detail

struct WorldDetailView: View {
    @EnvironmentObject var userVM: UserViewModel
    let world: World
    let onDismiss: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedLesson: Lesson? = nil
    @State private var personalizedIntro: String? = nil
    @State private var headerIn = false
    @State private var contentIn = false

    private var isDark: Bool { colorScheme == .dark }
    private var sheetBg: Color   { isDark ? world.backgroundColor : EcilyDesign.Colors.lightBase }

    /// Status-bar clearance for the full-bleed header. The portal presentation
    /// ignores safe areas, so derive the inset from the key window — correct on
    /// Dynamic Island, notch, and home-button devices alike.
    private var topInset: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.safeAreaInsets.top ?? 47
    }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50) }

    var body: some View {
        ZStack {
            sheetBg.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Cinematic header — deeper gradient, hero icon springs into place.
                    // The gradient is a background of the content (not a fixed slab),
                    // so Dynamic Type grows the header instead of overflowing it.
                    Group {
                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading, spacing: 10) {
                                // Hero icon — enters at 1.45× and springs to 1.0 with low damping for bounce
                                ZStack {
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(world.accentColor.opacity(isDark ? 0.22 : 0.15))
                                        .frame(width: 72, height: 72)
                                    Image(systemName: world.icon)
                                        .font(EcilyDesign.Fonts.display(36, weight: .semibold))
                                        .foregroundColor(world.accentColor)
                                        .symbolRenderingMode(.hierarchical)
                                }
                                .scaleEffect(headerIn ? 1.0 : 1.45)
                                .opacity(headerIn ? 1 : 0)
                                .animation(EcilyMotion.heroDrop, value: headerIn)

                                Text(world.name)
                                    .font(EcilyDesign.Fonts.display(30, weight: .bold))
                                    .foregroundColor(isDark ? .white : Color(hex: "#0F0F0F"))
                                    .offset(y: headerIn ? 0 : 20)
                                    .opacity(headerIn ? 1 : 0)
                                    .animation(EcilyMotion.heroDrop.delay(0.08), value: headerIn)

                                Text(world.subtitle)
                                    .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                                    .foregroundColor(world.accentColor)
                                    .offset(y: headerIn ? 0 : 14)
                                    .opacity(headerIn ? 1 : 0)
                                    .animation(EcilyMotion.heroDrop.delay(0.13), value: headerIn)

                                // Reserved-height container: personalized copy may
                                // crossfade in, but the lesson list below never shifts.
                                ZStack(alignment: .topLeading) {
                                    Text(personalizedIntro ?? worldDescription(world))
                                        .font(EcilyDesign.Fonts.display(13, weight: .regular))
                                        .foregroundColor(isDark
                                            ? Color.white.opacity(0.50)
                                            : Color(hex: "#1A1A1A").opacity(0.60))
                                        .fixedSize(horizontal: false, vertical: true)
                                        .id(personalizedIntro == nil ? "intro-static" : "intro-personal")
                                        .transition(.opacity)
                                }
                                .frame(minHeight: 48, alignment: .topLeading)
                                .animation(.easeInOut(duration: 0.3), value: personalizedIntro)
                                .padding(.top, 2)
                                .offset(y: headerIn ? 0 : 10)
                                .opacity(headerIn ? 1 : 0)
                                .animation(EcilyMotion.heroDrop.delay(0.18), value: headerIn)
                            }

                            Spacer()

                            Button { onDismiss() } label: {
                                Image(systemName: "xmark")
                                    .font(EcilyDesign.Fonts.display(13, weight: .bold))
                                    .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                                    .frame(width: 34, height: 34)
                                    .background(.ultraThinMaterial, in: Circle())
                                    .overlay(
                                        Circle().strokeBorder(
                                            .white.opacity(isDark ? 0.12 : 0),
                                            lineWidth: 1
                                        )
                                    )
                                    .frame(width: 44, height: 44)
                                    .contentShape(Circle())
                            }
                            .buttonStyle(PressableButtonStyle())
                            .accessibilityLabel("Close world")
                            .scaleEffect(headerIn ? 1 : 0.6)
                            .opacity(headerIn ? 1 : 0)
                            .animation(EcilyMotion.slam.delay(0.22), value: headerIn)
                        }
                        .padding(24)
                        .padding(.top, topInset + 16)
                        .frame(maxWidth: .infinity, minHeight: 320, alignment: .bottomLeading)
                        .background(
                            LinearGradient(
                                colors: [
                                    world.accentColor.opacity(isDark ? 0.68 : 0.88),
                                    world.accentColor.opacity(isDark ? 0.32 : 0.52),
                                    sheetBg
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }

                    // Lesson rows — stagger fly-in from below
                    VStack(spacing: 10) {
                        ForEach(Array(world.lessons.enumerated()), id: \.offset) { index, lesson in
                            let isCompleted = userVM.user?.completedLessons.contains(lesson.id) ?? false
                            LessonRowCard(
                                lesson: lesson,
                                world: world,
                                index: index,
                                isCompleted: isCompleted,
                                isLocked: false,
                                isDark: isDark,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary
                            ) {
                                selectedLesson = lesson
                            }
                            .opacity(contentIn ? 1 : 0)
                            .offset(y: contentIn ? 0 : 32)
                            .animation(
                                EcilyMotion.transition
                                    .delay(Double(index) * 0.07 + 0.28),
                                value: contentIn
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 50)
                }
            }
        }
        .fullScreenCover(item: $selectedLesson) { lesson in
            // One grammar, every lesson: the interactive engine. The cinematic
            // scenario player is retired from this path so lesson feel never
            // depends on which lesson you happened to tap.
            LessonCinematicContainer(
                world: world,
                lesson: lesson
            )
            .environmentObject(userVM)
        }
        .onAppear {
            headerIn = true
            contentIn = true
            let appearedAt = Date()
            Task {
                if let user = userVM.user {
                    let intro = await PersonalizationEngine.shared.worldIntro(world: world, user: user)
                    // Only swap if it arrives before the user is mid-read of the
                    // static copy — after 1s, keep the static copy this session.
                    guard Date().timeIntervalSince(appearedAt) < 1.0 else { return }
                    withAnimation(.easeInOut(duration: 0.3)) {
                        personalizedIntro = intro
                    }
                }
            }
        }
    }

    private func worldDescription(_ world: World) -> String {
        switch world.name {
        case _ where world.name.localizedCaseInsensitiveContains("budget"):
            return "Tell your money where to go so it stops ghosting you by the 20th. We'll build habits that actually stick."
        case _ where world.name.localizedCaseInsensitiveContains("invest"):
            return "This is how money makes money while you sleep. Markets, index funds, and the magic of compounding — minus the jargon."
        case _ where world.name.localizedCaseInsensitiveContains("credit"):
            return "Your credit score is basically your money reputation. Let's build it up and keep it that way."
        case _ where world.name.localizedCaseInsensitiveContains("tax"):
            return "Taxes aren't going anywhere — but knowing how they work keeps more cash in your pocket."
        case _ where world.name.localizedCaseInsensitiveContains("job"):
            return "Land the first job, ask for the bigger number, and actually understand what your paycheck is doing."
        case _ where world.name.localizedCaseInsensitiveContains("real estate"):
            return "Property's been making people rich for centuries. Here's how it actually works."
        default:
            return "The money stuff nobody taught you in school — but really should have."
        }
    }
}

// MARK: - Sheet wrapper for callers that present WorldDetailView via .sheet

struct WorldDetailViewSheetWrapper: View {
    let world: World
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        WorldDetailView(world: world, onDismiss: { dismiss() })
            .presentationCornerRadius(32)
            .presentationBackground(
                colorScheme == .dark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase
            )
            .presentationDetents([.large])
    }
}

// MARK: - Lesson Row Card

struct LessonRowCard: View {
    let lesson: Lesson
    let world: World
    let index: Int
    let isCompleted: Bool
    let isLocked: Bool
    var isDark: Bool = true
    var textPrimary: Color = .white
    var textSecondary: Color = Color.white.opacity(0.40)
    let onTap: () -> Void

    private var rowBg: Color {
        isDark
            ? Color.white.opacity(isCompleted ? 0.07 : 0.04)
            : (isCompleted ? Color.white : Color(hex: "#F7F6F2"))
    }
    private var rowBorder: Color {
        isCompleted
            ? world.accentColor.opacity(0.30)
            : (isDark ? Color.white.opacity(0.06) : Color(hex: "#E4E2DC"))
    }

    var body: some View {
        Button(action: {
            guard !isLocked else { return }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onTap()
        }) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            isCompleted
                                ? world.accentColor.opacity(0.18)
                                : world.accentColor.opacity(0.10)
                        )
                        .frame(width: 44, height: 44)
                        .overlay(
                            Circle().stroke(
                                isCompleted ? world.accentColor : world.accentColor.opacity(0.30),
                                lineWidth: 1.5
                            )
                        )
                    if isCompleted {
                        Image(systemName: "checkmark")
                            .font(EcilyDesign.Fonts.display(14, weight: .bold))
                            .foregroundColor(world.accentColor)
                    } else {
                        Text("\(index + 1)")
                            .font(EcilyDesign.Fonts.display(15, weight: .bold))
                            .foregroundColor(world.accentColor)
                    }
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(lesson.title)
                        .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                        .foregroundColor(textPrimary)
                    Text(lesson.subtitle)
                        .font(EcilyDesign.Fonts.display(12, weight: .regular))
                        .foregroundColor(textSecondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 3) {
                    Label("+\(lesson.xpReward)", systemImage: "bolt.fill")
                        .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                        .foregroundColor(EcilyDesign.Colors.xpBlue)
                    Text("\(lesson.duration)m")
                        .font(EcilyDesign.Fonts.display(11, weight: .regular))
                        .foregroundColor(textSecondary.opacity(0.7))
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(rowBg)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(rowBorder, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(isLocked)
    }
}
