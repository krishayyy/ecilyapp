//
//  LessonCinematicViews.swift
//  ecily
//
//  Cinematic intro + world background layers (NYC skyline, ticker, crypto grid).
//  Extracted from LessonView.swift (pure relocation — no behavior change).
//

import SwiftUI

// MARK: - Cinematic Intro

struct CinematicIntroView: View {
    let world: World
    let lesson: Lesson
    let onComplete: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50) }

    @State private var titleScale: CGFloat = 0.94
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var iconScale: CGFloat = 0.92
    @State private var iconOffset: CGFloat = 14
    @State private var iconOpacity: Double = 0
    @State private var bgOpacity: Double = 0
    @State private var btnOpacity: Double = 0
    @State private var glowPulse = false

    var body: some View {
        ZStack {
            WorldCinematicBackground(world: world).opacity(bgOpacity)

            VStack(spacing: 0) {
                Spacer()

                // Glowing world icon
                ZStack {
                    Circle()
                        .fill(world.accentColor.opacity(glowPulse ? 0.22 : 0.10))
                        .frame(width: 130, height: 130)
                        .blur(radius: 20)
                        .animation(
                            EcilyMotion.adapted(.easeInOut(duration: 2).repeatForever(autoreverses: true), reduceMotion: reduceMotion),
                            value: glowPulse
                        )

                    Circle()
                        .fill(world.accentColor.opacity(0.14))
                        .frame(width: 100, height: 100)
                        .overlay(
                            Circle()
                                .strokeBorder(world.accentColor.opacity(0.35), lineWidth: 1.5)
                        )

                    Image(systemName: world.icon)
                        .font(EcilyDesign.Fonts.display(40, weight: .semibold))
                        .foregroundColor(world.accentColor)
                        .symbolRenderingMode(.hierarchical)
                        .shadow(color: world.accentColor.opacity(0.18), radius: 6)
                }
                .scaleEffect(iconScale)
                .offset(y: iconOffset)
                .opacity(iconOpacity)
                .padding(.bottom, 32)

                Text(lesson.id.components(separatedBy: "_").last?.uppercased() ?? "")
                    .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                    .foregroundColor(world.accentColor.opacity(0.7))
                    .tracking(2)
                    .opacity(subtitleOpacity)

                Text(lesson.title)
                    .font(EcilyDesign.Fonts.display(34, weight: .black))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                    .shadow(color: world.accentColor.opacity(isDark ? 0.4 : 0.15), radius: 20)
                    .scaleEffect(titleScale)
                    .opacity(titleOpacity)
                    .padding(.horizontal, 32)
                    .padding(.top, 8)

                Text(lesson.subtitle)
                    .font(EcilyDesign.Fonts.display(16, weight: .medium))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .opacity(subtitleOpacity)
                    .padding(.top, 8)
                    .padding(.horizontal, 32)

                Spacer()

                Button(action: {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    onComplete()
                }) {
                    HStack(spacing: 10) {
                        Text("Start")
                            .font(EcilyDesign.Fonts.display(17, weight: .bold))
                        Image(systemName: "arrow.right")
                            .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Capsule().fill(world.accentColor))
                    .shadow(color: world.accentColor.opacity(0.45), radius: 14, y: 5)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(btnOpacity)
                .buttonStyle(PressableButtonStyle())
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8))                                             { bgOpacity = 1 }
            withAnimation(EcilyMotion.cinematic.delay(0.3))                           { iconScale = 1; iconOffset = 0; iconOpacity = 1 }
            withAnimation(EcilyMotion.cinematic.delay(0.6))                           { titleScale = 1; titleOpacity = 1 }
            withAnimation(.easeOut(duration: 0.5).delay(0.9))                         { subtitleOpacity = 1 }
            withAnimation(.easeOut(duration: 0.5).delay(1.2))                         { btnOpacity = 1 }
            // Reduce motion: settles into a static glow instead of pulsing
            withAnimation(
                EcilyMotion.adapted(.easeInOut(duration: 2).repeatForever(autoreverses: true).delay(0.5), reduceMotion: reduceMotion)
            ) { glowPulse = true }
        }
    }
}

// MARK: - World Cinematic Background

struct WorldCinematicBackground: View {
    let world: World
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var isDark: Bool { colorScheme == .dark }
    @State private var buildingOffset: CGFloat = 100
    @State private var glowPulse = false

    var body: some View {
        ZStack {
            world.lessonBackground(isDark: isDark).ignoresSafeArea()
            RadialGradient(
                colors: [world.accentColor.opacity(glowPulse ? (isDark ? 0.20 : 0.12) : (isDark ? 0.10 : 0.06)), .clear],
                center: .center, startRadius: 0, endRadius: 300
            )
            .ignoresSafeArea()
            .animation(
                EcilyMotion.adapted(.easeInOut(duration: 2).repeatForever(autoreverses: true), reduceMotion: reduceMotion),
                value: glowPulse
            )

            switch world.sceneType {
            case .wallStreet:
                NYCSkylineView(accentColor: world.accentColor, isDark: isDark).offset(y: buildingOffset)
            case .cryptoZone:
                CryptoGridView(accentColor: world.accentColor)
            default:
                GenericWorldBG(accentColor: world.accentColor)
            }
        }
        .onAppear {
            // Token sweep: no EcilyMotion token within ~15% (slowest is fill 0.8) —
            // the 1.2s skyline rise is an intentionally slow scene-setting beat. Kept as authored.
            withAnimation(.spring(response: 1.2, dampingFraction: 0.8)) { buildingOffset = 0 }
            // Reduce motion: settles into a static glow instead of pulsing
            withAnimation(
                EcilyMotion.adapted(.easeInOut(duration: 2).repeatForever(autoreverses: true), reduceMotion: reduceMotion)
            ) { glowPulse = true }
        }
    }
}

// MARK: - NYC Skyline

struct NYCSkylineView: View {
    let accentColor: Color
    let isDark: Bool
    private let buildings: [(CGFloat, CGFloat)] = [
        (30, 180), (45, 250), (25, 150), (55, 320), (35, 200),
        (40, 280), (20, 120), (60, 350), (30, 160), (50, 290),
        (35, 220), (45, 260), (25, 140), (55, 300), (40, 190)
    ]
    var body: some View {
        GeometryReader { _ in
            ZStack(alignment: .bottom) {
                HStack(alignment: .bottom, spacing: 2) {
                    ForEach(Array(buildings.enumerated()), id: \.offset) { _, b in
                        Rectangle()
                            .fill(LinearGradient(
                                colors: isDark
                                    ? [Color(hex: "#0D1B3E"), Color(hex: "#050F1A")]
                                    : [Color(hex: "#7A8FA0"), Color(hex: "#5A7080")],
                                startPoint: .top, endPoint: .bottom
                            ))
                            .frame(width: b.0, height: b.1)
                            .overlay(WindowsOverlay(color: accentColor, isDark: isDark))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .bottom)
                // Hundreds of static window rects ride the skyline's entrance
                // offset — rasterize once so the spring animates a single layer.
                .drawingGroup()

                StockTickerStrip()
                    .frame(maxWidth: .infinity).frame(height: 24)
                    .background(isDark ? Color(hex: "#050F0A").opacity(0.9) : Color(hex: "#0F1A28").opacity(0.88))
                    .offset(y: -24)
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .ignoresSafeArea()
    }
}

/// Looping marquee stock ticker — SF Symbol triangles, gainers in success,
/// losers in error. Holds still under reduce motion.
private struct StockTickerStrip: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var contentWidth: CGFloat = 0
    @State private var scroll = false

    private let entries: [(symbol: String, change: Double)] = [
        ("AAPL", 2.3), ("META", -0.8), ("NVDA", 5.1),
        ("TSLA", 1.4), ("GOOGL", -0.3), ("MSFT", 1.9)
    ]

    var body: some View {
        HStack(spacing: 0) {
            tickerContent
                .background(
                    GeometryReader { geo in
                        Color.clear.onAppear { contentWidth = geo.size.width }
                    }
                )
            tickerContent
        }
        .offset(x: scroll ? -contentWidth : 0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipped()
        .onChange(of: contentWidth) { _, w in
            guard w > 0, !reduceMotion, !scroll else { return }
            withAnimation(.linear(duration: 18).repeatForever(autoreverses: false)) {
                scroll = true
            }
        }
    }

    private var tickerContent: some View {
        HStack(spacing: 16) {
            ForEach(entries, id: \.symbol) { entry in
                HStack(spacing: 3) {
                    Image(systemName: entry.change >= 0 ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill")
                        .font(EcilyDesign.Fonts.sans(7, weight: .bold))
                    Text("\(entry.symbol) \(entry.change >= 0 ? "+" : "")\(String(format: "%.1f", entry.change))%")
                        .font(EcilyDesign.Fonts.mono(10, weight: .bold))
                }
                .foregroundColor(entry.change >= 0 ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
            }
        }
        .padding(.horizontal, 8)
        .fixedSize()
    }
}

struct WindowsOverlay: View {
    let color: Color
    let isDark: Bool
    var body: some View {
        GeometryReader { geo in
            let cols = max(1, Int(geo.size.width / 8))
            let rows = max(1, Int(geo.size.height / 12))
            VStack(spacing: 4) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: 4) {
                        ForEach(0..<cols, id: \.self) { col in
                            let isLit = (row * 7 + col * 13) % 3 != 0
                            // Daytime: very dim windows; night: bright glow
                            let base: Double = isDark ? 0.4 : 0.12
                            let opacity = isLit ? Double((row * 3 + col * 5) % 5) * 0.1 + base : 0.0
                            Rectangle().fill(color.opacity(opacity)).frame(width: 3, height: 4)
                        }
                    }
                }
            }
            .padding(4)
        }
    }
}

struct CryptoGridView: View {
    let accentColor: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false
    private let nodeOffsets: [(CGFloat, CGFloat)] = [
        (-120, -180), (80, -150), (-60, -80), (130, 20),
        (-140, 60), (50, 140), (-30, 200), (110, -40)
    ]
    private let nodeSizes: [CGFloat] = [8, 12, 6, 14, 10, 7, 13, 9]
    var body: some View {
        ZStack {
            GeometryReader { geo in
                ForEach(0..<10, id: \.self) { i in
                    Path { p in
                        p.move(to: CGPoint(x: CGFloat(i) * geo.size.width / 10, y: 0))
                        p.addLine(to: CGPoint(x: CGFloat(i) * geo.size.width / 10, y: geo.size.height))
                    }
                    .stroke(accentColor.opacity(0.08), lineWidth: 1)
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: CGFloat(i) * geo.size.height / 10))
                        p.addLine(to: CGPoint(x: geo.size.width, y: CGFloat(i) * geo.size.height / 10))
                    }
                    .stroke(accentColor.opacity(0.08), lineWidth: 1)
                }
            }
            ForEach(0..<8, id: \.self) { i in
                Circle()
                    .fill(accentColor.opacity(pulse ? 0.6 : 0.3))
                    .frame(width: nodeSizes[i], height: nodeSizes[i])
                    .offset(x: nodeOffsets[i].0, y: nodeOffsets[i].1)
                    .blur(radius: 2)
            }
        }
        .onAppear {
            // Reduce motion: nodes settle at full brightness, no pulsing
            withAnimation(
                EcilyMotion.adapted(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), reduceMotion: reduceMotion)
            ) { pulse = true }
        }
    }
}

struct GenericWorldBG: View {
    let accentColor: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false
    var body: some View {
        ZStack {
            ForEach(0..<5, id: \.self) { i in
                Circle()
                    .fill(accentColor.opacity(0.04))
                    .frame(width: CGFloat(100 + i * 60))
                    .scaleEffect(pulse ? 1.1 : 1.0)
                    .animation(
                        EcilyMotion.adapted(
                            .easeInOut(duration: 2 + Double(i) * 0.4).repeatForever(autoreverses: true),
                            reduceMotion: reduceMotion
                        ),
                        value: pulse
                    )
            }
        }
        // Reduce motion: circles stay at rest — no breathing scale loop
        .onAppear { if !reduceMotion { pulse = true } }
    }
}
