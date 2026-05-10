//
//  WorldsView.swift
//  ecily

import SwiftUI

struct WorldsView: View {
    @EnvironmentObject var userVM: UserViewModel
    @State private var selectedWorld: World? = nil
    @State private var appeared = false

    private var totalXP: Int {
        Curriculum.worlds.reduce(0) { acc, world in
            guard let user = userVM.user else { return acc }
            let completed = world.lessons.filter { user.completedLessons.contains($0.id) }.count
            return acc + completed * AppConstants.xpPerLesson
        }
    }

    var body: some View {
        ZStack {
            Color(hex: "#050508").ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("YOUR JOURNEY")
                            .font(.system(size: 11, weight: .black, design: .rounded))
                            .foregroundColor(Color.white.opacity(0.4))
                            .tracking(2)

                        HStack(alignment: .center, spacing: 12) {
                            Text("Worlds")
                                .font(.system(size: 34, weight: .black, design: .rounded))
                                .foregroundColor(.white)

                            // Level badge
                            if let user = userVM.user {
                                HStack(spacing: 4) {
                                    Image(systemName: "bolt.fill")
                                        .font(.system(size: 10, weight: .black))
                                        .foregroundColor(EcilyDesign.Colors.gold)
                                    Text("Lvl \(user.level)")
                                        .font(.system(size: 11, weight: .black, design: .rounded))
                                        .foregroundColor(EcilyDesign.Colors.gold)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(
                                    Capsule()
                                        .fill(EcilyDesign.Colors.gold.opacity(0.12))
                                        .overlay(Capsule().stroke(EcilyDesign.Colors.gold.opacity(0.3), lineWidth: 1))
                                )
                            }

                            Spacer()

                            // Total XP badge
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 10, weight: .black))
                                    .foregroundColor(EcilyDesign.Colors.xpBlue)
                                Text("\(totalXP) XP")
                                    .font(.system(size: 11, weight: .black, design: .rounded))
                                    .foregroundColor(EcilyDesign.Colors.xpBlue)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                Capsule()
                                    .fill(EcilyDesign.Colors.xpBlue.opacity(0.12))
                                    .overlay(Capsule().stroke(EcilyDesign.Colors.xpBlue.opacity(0.3), lineWidth: 1))
                            )
                        }

                        Text("Pick any world. Learn at your own pace.")
                            .font(.system(size: 13, design: .rounded))
                            .foregroundColor(Color.white.opacity(0.5))
                            .padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 60)
                    .padding(.bottom, 28)

                    // Worlds list
                    VStack(spacing: 16) {
                        ForEach(Array(Curriculum.worlds.enumerated()), id: \.offset) { index, world in
                            WorldCard(
                                world: world,
                                progress: worldProgress(world),
                                index: index
                            ) {
                                selectedWorld = world
                            }
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 30)
                            .animation(
                                .spring(response: 0.6, dampingFraction: 0.8).delay(Double(index) * 0.07),
                                value: appeared
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
        }
        .onAppear { appeared = true }
        .sheet(item: $selectedWorld) { world in
            WorldDetailView(world: world)
        }
    }

    private func worldProgress(_ world: World) -> Double {
        guard let user = userVM.user else { return 0 }
        let completed = world.lessons.filter { user.completedLessons.contains($0.id) }.count
        return Double(completed) / Double(max(1, world.lessons.count))
    }
}

// MARK: - World Card

struct WorldCard: View {
    let world: World
    let progress: Double
    let index: Int
    let onTap: () -> Void

    @State private var progressAnimated: Double = 0
    @State private var glowing = false
    @State private var shimmerOffset: CGFloat = -1.0

    private var completedCount: Int { Int(progress * Double(world.lessons.count)) }
    private var isMastered: Bool { progress >= 1.0 }

    var body: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            onTap()
        }) {
            ZStack {
                // Card background gradient
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [world.backgroundColor, world.backgroundColor.opacity(0.5)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                LinearGradient(
                                    colors: [world.accentColor.opacity(0.5), world.accentColor.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: world.accentColor.opacity(glowing ? 0.25 : 0.1), radius: glowing ? 20 : 10)

                // Shimmer overlay
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.0),
                                Color.white.opacity(0.05),
                                Color.white.opacity(0.0)
                            ],
                            startPoint: UnitPoint(x: shimmerOffset, y: 0),
                            endPoint: UnitPoint(x: shimmerOffset + 0.6, y: 1)
                        )
                    )
                    .allowsHitTesting(false)

                HStack(spacing: 16) {
                    // World icon with glow ring
                    ZStack {
                        Circle()
                            .stroke(world.accentColor.opacity(glowing ? 0.45 : 0.2), lineWidth: 2)
                            .frame(width: 78, height: 78)
                            .blur(radius: glowing ? 3 : 1)

                        Circle()
                            .fill(world.accentColor.opacity(0.15))
                            .frame(width: 70, height: 70)
                            .overlay(
                                Circle()
                                    .stroke(world.accentColor.opacity(0.3), lineWidth: 1)
                            )

                        Image(systemName: world.icon)
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundColor(world.accentColor)
                            .symbolRenderingMode(.hierarchical)
                    }

                    // Info
                    VStack(alignment: .leading, spacing: 7) {
                        HStack(spacing: 8) {
                            Text(world.name)
                                .font(.system(size: 17, weight: .black, design: .rounded))
                                .foregroundColor(.white)

                            if isMastered {
                                Text("MASTERED")
                                    .font(.system(size: 9, weight: .black, design: .rounded))
                                    .foregroundColor(EcilyDesign.Colors.gold)
                                    .tracking(1)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 3)
                                    .background(
                                        Capsule()
                                            .fill(EcilyDesign.Colors.gold.opacity(0.15))
                                            .overlay(Capsule().stroke(EcilyDesign.Colors.gold.opacity(0.4), lineWidth: 1))
                                    )
                            }
                        }

                        Text(world.subtitle)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(Color.white.opacity(0.45))

                        // Progress bar (8pt, rounded caps, shadow)
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.white.opacity(0.08))
                                    .frame(height: 8)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(
                                        LinearGradient(
                                            colors: [world.accentColor, world.secondaryColor],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: geo.size.width * progressAnimated, height: 8)
                                    .shadow(color: world.accentColor.opacity(0.6), radius: 4)
                            }
                        }
                        .frame(height: 8)

                        Text("\(completedCount) of \(world.lessons.count) lessons")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(world.accentColor.opacity(0.8))
                    }

                    Spacer()

                    // XP badge
                    VStack(spacing: 4) {
                        Text("\(world.totalXP)")
                            .font(.system(size: 14, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        Text("XP")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(world.accentColor)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Color.white.opacity(0.3))
                    }
                }
                .padding(22)
            }
        }
        .buttonStyle(PressableButtonStyle())
        .onAppear {
            withAnimation(.easeOut(duration: 1.0).delay(Double(index) * 0.1 + 0.3)) {
                progressAnimated = progress
            }
            withAnimation(.easeInOut(duration: 2.5 + Double(index) * 0.3).repeatForever(autoreverses: true)) {
                glowing = true
            }
            withAnimation(.linear(duration: 3.5).repeatForever(autoreverses: false).delay(Double(index) * 0.4)) {
                shimmerOffset = 1.4
            }
        }
    }
}

// MARK: - World Detail

struct WorldDetailView: View {
    @EnvironmentObject var userVM: UserViewModel
    let world: World
    @Environment(\.dismiss) var dismiss
    @State private var selectedLesson: Lesson? = nil
    @State private var showLesson = false

    private func worldDescription(_ world: World) -> String {
        switch world.name {
        case _ where world.name.localizedCaseInsensitiveContains("budget"):
            return "Master the art of telling your money where to go before it disappears. Build habits that last."
        case _ where world.name.localizedCaseInsensitiveContains("invest"):
            return "Grow your wealth over time. Understand markets, indexes, and compound interest."
        case _ where world.name.localizedCaseInsensitiveContains("credit"):
            return "Your credit score is your financial reputation. Learn to build and protect it."
        case _ where world.name.localizedCaseInsensitiveContains("tax"):
            return "Taxes are inevitable — but understanding them puts money back in your pocket."
        case _ where world.name.localizedCaseInsensitiveContains("job"):
            return "Land your first job, negotiate pay, and understand your paycheck."
        case _ where world.name.localizedCaseInsensitiveContains("real estate"):
            return "Real estate is the world's oldest wealth builder. Learn how property works."
        default:
            return "Deep dive into key personal finance concepts that set you up for life."
        }
    }

    var body: some View {
        ZStack {
            world.backgroundColor.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Header gradient — 250pt tall
                    ZStack(alignment: .bottomLeading) {
                        LinearGradient(
                            colors: [world.accentColor.opacity(0.25), world.backgroundColor],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 250)

                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading, spacing: 8) {
                                Image(systemName: world.icon)
                                    .font(.system(size: 44, weight: .semibold))
                                    .foregroundColor(world.accentColor)
                                    .symbolRenderingMode(.hierarchical)
                                    .shadow(color: world.accentColor.opacity(0.5), radius: 12)
                                Text(world.name)
                                    .font(.system(size: 30, weight: .black, design: .rounded))
                                    .foregroundColor(.white)
                                Text(world.subtitle)
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(world.accentColor)
                                Text(worldDescription(world))
                                    .font(.system(size: 13, weight: .regular, design: .rounded))
                                    .foregroundColor(Color.white.opacity(0.55))
                                    .fixedSize(horizontal: false, vertical: true)
                                    .padding(.top, 2)
                            }
                            Spacer()
                            Button { dismiss() } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 36, height: 36)
                                    .background(Color.white.opacity(0.1))
                                    .clipShape(Circle())
                            }
                        }
                        .padding(24)
                    }

                    // Lessons
                    VStack(spacing: 12) {
                        ForEach(Array(world.lessons.enumerated()), id: \.offset) { index, lesson in
                            let isCompleted = userVM.user?.completedLessons.contains(lesson.id) ?? false
                            let isLocked = index > 0 && !(userVM.user?.completedLessons.contains(world.lessons[index - 1].id) ?? false)
                            LessonRowCard(
                                lesson: lesson,
                                world: world,
                                index: index,
                                isCompleted: isCompleted,
                                isLocked: isLocked
                            ) {
                                selectedLesson = lesson
                                showLesson = true
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 50)
                }
            }
        }
        .fullScreenCover(isPresented: $showLesson) {
            if let lesson = selectedLesson {
                LessonView(world: world, lesson: lesson)
            }
        }
    }
}

// MARK: - Lesson Row Card

struct LessonRowCard: View {
    let lesson: Lesson
    let world: World
    let index: Int
    let isCompleted: Bool
    let isLocked: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            guard !isLocked else { return }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onTap()
        }) {
            HStack(spacing: 0) {
                // Left accent bar for completed lessons
                if isCompleted {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(world.accentColor)
                        .frame(width: 4)
                        .padding(.vertical, 12)
                        .padding(.leading, 4)
                }

                HStack(spacing: 16) {
                    // Number / check circle
                    ZStack {
                        Circle()
                            .fill(
                                isCompleted
                                    ? world.accentColor.opacity(0.2)
                                    : isLocked
                                        ? Color.white.opacity(0.04)
                                        : world.accentColor.opacity(0.1)
                            )
                            .frame(width: 44, height: 44)
                            .overlay(
                                Circle()
                                    .stroke(
                                        isCompleted ? world.accentColor : isLocked ? Color.white.opacity(0.06) : world.accentColor.opacity(0.3),
                                        lineWidth: 1.5
                                    )
                            )

                        if isCompleted {
                            Image(systemName: "checkmark")
                                .font(.system(size: 15, weight: .black))
                                .foregroundColor(world.accentColor)
                        } else if isLocked {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(Color.white.opacity(0.2))
                        } else {
                            Text("\(index + 1)")
                                .font(.system(size: 15, weight: .black, design: .rounded))
                                .foregroundColor(world.accentColor)
                        }
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(lesson.title)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(isLocked ? Color.white.opacity(0.3) : .white)
                        Text(lesson.subtitle)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(Color.white.opacity(isLocked ? 0.15 : 0.4))
                    }

                    Spacer()

                    if !isLocked {
                        VStack(alignment: .trailing, spacing: 3) {
                            Label("+\(lesson.xpReward)", systemImage: "bolt.fill")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundColor(EcilyDesign.Colors.xpBlue)
                            Text("\(lesson.duration)m")
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundColor(Color.white.opacity(0.3))
                        }
                    }
                }
                .padding(16)
            }
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(isLocked ? 0.02 : 0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(
                                isCompleted ? world.accentColor.opacity(0.2) : Color.white.opacity(0.05),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(isLocked)
    }
}
