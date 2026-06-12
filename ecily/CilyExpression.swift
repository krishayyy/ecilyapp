//
//  CilyExpression.swift
//  ecily
//
//  Created by Krishay on 4/29/26.
//

import SwiftUI

// Sendable + Equatable conformance fixes "Main actor-isolated conformance to Equatable" warning
enum CilyExpression: Equatable, Sendable {
    case happy, hype, thinking, celebrating, sleeping, worried
}

enum CilyOutfit: String, Equatable, Sendable {
    case none
    case wallStreet    // suit tie + top hat
    case realEstate    // hard hat
    case moneyMindset  // graduation cap
    case crypto        // neon hood
    case firstJob      // name badge
    case taxTown       // glasses
    case creditCity    // pink crown
    case budgetCity    // calculator prop

    static func forWorld(_ worldID: String) -> CilyOutfit {
        switch worldID {
        case "wall_street":    return .wallStreet
        case "real_estate":    return .realEstate
        case "money_mindset":  return .moneyMindset
        case "crypto_zone":    return .crypto
        case "first_job":      return .firstJob
        case "tax_town":       return .taxTown
        case "credit_city":    return .creditCity
        case "budget_city":    return .budgetCity
        default:               return .none
        }
    }
}

struct CilyMascotView: View {
    let size: CGFloat
    let expression: CilyExpression
    var outfit: CilyOutfit = .none
    /// Pass `false` for chrome-embedded instances (toolbars, headers) —
    /// kills the ambient float loop so toolbars stay still.
    var animated: Bool = true
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var blinkClosed = false
    @State private var floatOffset: CGFloat = 0
    @State private var rotateAngle: Double = 0

    /// Detail LOD — below 48pt the ridge ticks, specular highlight, and ground
    /// shadow alias into noise, so they're skipped entirely.
    private var showsDetail: Bool { size >= 48 }

    var body: some View {
        ZStack {
            if showsDetail {
                Ellipse()
                    .fill(Color.black.opacity(colorScheme == .dark ? 0.35 : 0.15))
                    .frame(width: size * 0.8, height: size * 0.15)
                    .blur(radius: 5)
                    .offset(y: size * 0.52 + floatOffset * 0.3)
            }

            ZStack {
                Circle()
                    .fill(AngularGradient(
                        colors: [Color(hex: "#FFE066"), Color(hex: "#F5C842"), Color(hex: "#D4A017"), Color(hex: "#FFE066")],
                        center: .center
                    ))
                    .frame(width: size, height: size)

                Circle()
                    .fill(RadialGradient(
                        colors: [Color(hex: "#FFE580"), Color(hex: "#F5C842"), Color(hex: "#D4A017")],
                        center: UnitPoint(x: 0.35, y: 0.3),
                        startRadius: 0,
                        endRadius: size * 0.5
                    ))
                    .frame(width: size * 0.88, height: size * 0.88)

                if showsDetail {
                    Ellipse()
                        .fill(Color.white.opacity(0.35))
                        .frame(width: size * 0.22, height: size * 0.1)
                        .rotationEffect(.degrees(-30))
                        .offset(x: -size * 0.2, y: -size * 0.28)
                        .blur(radius: 2)

                    ForEach(0..<12, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 1)
                            .fill(Color(hex: "#B8860B").opacity(0.6))
                            .frame(width: i % 3 == 0 ? 2 : 1, height: i % 3 == 0 ? size * 0.08 : size * 0.05)
                            .offset(y: -(size * 0.42))
                            .rotationEffect(.degrees(Double(i) * 30))
                    }
                }

                VStack(spacing: size * 0.06) {
                    HStack(spacing: size * 0.14) {
                        EyeView(size: size, closed: blinkClosed, expression: expression, isLeft: true)
                        EyeView(size: size, closed: blinkClosed, expression: expression, isLeft: false)
                    }
                    .offset(y: size * 0.02)
                    MouthView(size: size, expression: expression)
                }
                .offset(y: size * 0.04)

                if expression == .happy || expression == .celebrating {
                    HStack(spacing: size * 0.35) {
                        Circle().fill(Color(hex: "#FF9999").opacity(0.4)).frame(width: size * 0.15, height: size * 0.08).blur(radius: 3)
                        Circle().fill(Color(hex: "#FF9999").opacity(0.4)).frame(width: size * 0.15, height: size * 0.08).blur(radius: 3)
                    }
                    .offset(y: size * 0.12)
                    .transition(.opacity.combined(with: .scale(scale: 0.85)))
                }

                if expression == .worried {
                    Circle()
                        .fill(EcilyDesign.Colors.taxBlue.opacity(0.8))
                        .frame(width: size * 0.07, height: size * 0.07)
                        .offset(x: size * 0.28, y: -size * 0.1)
                        .transition(.opacity.combined(with: .scale(scale: 0.85)))
                }

                if expression == .sleeping {
                    Text("z z z")
                        .font(EcilyDesign.Fonts.display(size * 0.12, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.xpBlue.opacity(0.8))
                        .offset(x: size * 0.25, y: -size * 0.3)
                        .transition(.opacity.combined(with: .scale(scale: 0.85)))
                }
            }
            // Expression swaps ease (crossfade + scale), never snap — degraded
            // to a plain crossfade under Reduce Motion.
            .animation(EcilyMotion.adapted(EcilyMotion.toggle, reduceMotion: reduceMotion),
                       value: expression)
            .offset(y: floatOffset)
            .rotation3DEffect(.degrees(rotateAngle * 0.5), axis: (x: 0, y: 1, z: 0))

            CilyArmsView(size: size, expression: expression).offset(y: floatOffset)
            CilyFeetView(size: size).offset(y: floatOffset)

            if outfit != .none {
                CilyOutfitView(size: size, outfit: outfit).offset(y: floatOffset)
            }
        }
        .frame(width: size, height: size * 1.5)
        .onAppear { startAnimations() }
        .onChange(of: expression) { _, newValue in
            syncExpressionMotion(newValue)
        }
        .task { await blinkLoop() }
    }

    private func startAnimations() {
        guard animated, !reduceMotion else { return }
        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
            floatOffset = -size * 0.06
        }
        syncExpressionMotion(expression)
    }

    /// Starts the hype wobble when entering hype/celebrating, and snaps it back
    /// to rest when leaving — so the loop never sticks after a state change.
    private func syncExpressionMotion(_ exp: CilyExpression) {
        guard animated, !reduceMotion else { return }
        if exp == .hype || exp == .celebrating {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                rotateAngle = 8
            }
        } else {
            withAnimation(EcilyMotion.snap) {
                rotateAngle = 0
            }
        }
    }

    /// Blink loop — `.task` is auto-cancelled when the view disappears,
    /// so the mascot never leaks a forever-firing timer.
    private func blinkLoop() async {
        guard expression != .sleeping else { return }
        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: 3_500_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.08)) { blinkClosed = true }
            try? await Task.sleep(nanoseconds: 120_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.08)) { blinkClosed = false }
        }
    }
}

// MARK: - Eye View

struct EyeView: View {
    let size: CGFloat
    let closed: Bool
    let expression: CilyExpression
    let isLeft: Bool

    var body: some View {
        ZStack {
            if closed || expression == .sleeping {
                Path { path in
                    path.addArc(center: CGPoint(x: size * 0.055, y: 0),
                                radius: size * 0.055,
                                startAngle: .degrees(180),
                                endAngle: .degrees(0),
                                clockwise: false)
                }
                .stroke(Color(hex: "#3A2000"), lineWidth: 2)
                .frame(width: size * 0.11, height: size * 0.06)

            } else if expression == .hype || expression == .celebrating {
                Image(systemName: "star.fill")
                    .font(EcilyDesign.Fonts.sans(size * 0.13, weight: .black))
                    .foregroundColor(EcilyDesign.Colors.gold)
                    .transition(.opacity.combined(with: .scale(scale: 0.85)))

            } else {
                Circle()
                    .fill(Color(hex: "#3A2000"))
                    .frame(width: size * 0.12, height: size * 0.12)
                Circle()
                    .fill(.white)
                    .frame(width: size * 0.04, height: size * 0.04)
                    .offset(x: size * 0.03, y: -size * 0.03)

                if expression == .worried {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color(hex: "#3A2000"))
                        .frame(width: size * 0.1, height: 2)
                        .rotationEffect(.degrees(isLeft ? -15 : 15))
                        .offset(y: -size * 0.1)
                }
            }
        }
    }
}

// MARK: - Mouth View

struct MouthView: View {
    let size: CGFloat
    let expression: CilyExpression

    /// Shared transition so mouth shapes crossfade-scale instead of teleporting.
    /// Driven by the `.animation(EcilyMotion.toggle, value: expression)` on the face.
    private var swap: AnyTransition { .opacity.combined(with: .scale(scale: 0.85)) }

    var body: some View {
        switch expression {
        case .happy, .hype:
            Path { path in
                path.move(to: CGPoint(x: 0, y: 0))
                path.addQuadCurve(to: CGPoint(x: size * 0.22, y: 0), control: CGPoint(x: size * 0.11, y: size * 0.1))
            }
            .stroke(Color(hex: "#3A2000"), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            .frame(width: size * 0.22, height: size * 0.12)
            .transition(swap)

        case .celebrating:
            Path { path in
                path.move(to: CGPoint(x: 0, y: 0))
                path.addQuadCurve(to: CGPoint(x: size * 0.25, y: 0), control: CGPoint(x: size * 0.125, y: size * 0.14))
                path.closeSubpath()
            }
            .fill(Color(hex: "#3A2000"))
            .frame(width: size * 0.25, height: size * 0.14)
            .transition(swap)

        case .sleeping:
            RoundedRectangle(cornerRadius: 2)
                .fill(Color(hex: "#3A2000"))
                .frame(width: size * 0.14, height: 2)
                .transition(swap)

        case .worried:
            Path { path in
                path.move(to: CGPoint(x: 0, y: size * 0.08))
                path.addQuadCurve(to: CGPoint(x: size * 0.18, y: size * 0.08), control: CGPoint(x: size * 0.09, y: 0))
            }
            .stroke(Color(hex: "#3A2000"), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            .frame(width: size * 0.18, height: size * 0.1)
            .transition(swap)

        case .thinking:
            Path { path in
                path.move(to: CGPoint(x: 0, y: size * 0.04))
                path.addQuadCurve(to: CGPoint(x: size * 0.18, y: 0), control: CGPoint(x: size * 0.12, y: size * 0.08))
            }
            .stroke(Color(hex: "#3A2000"), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            .frame(width: size * 0.18, height: size * 0.1)
            .transition(swap)
        }
    }
}

// MARK: - Outfit Accessories

struct CilyOutfitView: View {
    let size: CGFloat
    let outfit: CilyOutfit

    var body: some View {
        ZStack {
            switch outfit {
            case .wallStreet:
                // Tiny gold top hat
                ZStack {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(hex: "#1A1A1A"))
                        .frame(width: size * 0.42, height: size * 0.22)
                    Rectangle()
                        .fill(EcilyDesign.Colors.surface1)
                        .frame(width: size * 0.55, height: size * 0.05)
                        .offset(y: size * 0.085)
                    // Gold band
                    Rectangle()
                        .fill(EcilyDesign.Colors.gold)
                        .frame(width: size * 0.42, height: size * 0.04)
                        .offset(y: size * 0.06)
                }
                .offset(y: -(size * 0.64))
                // Suit tie
                ZStack {
                    Triangle()
                        .fill(EcilyDesign.Colors.gold)
                        .frame(width: size * 0.1, height: size * 0.18)
                    Triangle()
                        .fill(EcilyDesign.Colors.goldDeep)
                        .frame(width: size * 0.06, height: size * 0.08)
                        .offset(y: size * 0.04)
                }
                .offset(y: size * 0.35)

            case .realEstate:
                // Yellow hard hat
                ZStack {
                    HardHatShape()
                        .fill(Color(hex: "#FFD600"))
                        .frame(width: size * 0.72, height: size * 0.28)
                    Rectangle()
                        .fill(Color(hex: "#E6C000"))
                        .frame(width: size * 0.72, height: size * 0.05)
                        .offset(y: size * 0.115)
                }
                .offset(y: -(size * 0.58))

            case .moneyMindset:
                // Graduation cap
                ZStack {
                    Rectangle()
                        .fill(Color(hex: "#1A1A1A"))
                        .frame(width: size * 0.52, height: size * 0.06)
                        .offset(y: size * 0.02)
                    Rectangle()
                        .fill(EcilyDesign.Colors.surface1)
                        .frame(width: size * 0.38, height: size * 0.16)
                        .offset(y: -size * 0.06)
                    // Tassel
                    Rectangle()
                        .fill(EcilyDesign.Colors.gold)
                        .frame(width: 2, height: size * 0.18)
                        .offset(x: size * 0.22, y: size * 0.06)
                    Circle()
                        .fill(EcilyDesign.Colors.gold)
                        .frame(width: size * 0.06, height: size * 0.06)
                        .offset(x: size * 0.22, y: size * 0.16)
                }
                .offset(y: -(size * 0.62))

            case .crypto:
                // Neon hood outline
                ZStack {
                    Capsule()
                        .stroke(EcilyDesign.Colors.cryptoNeon, lineWidth: 2)
                        .frame(width: size * 0.72, height: size * 0.52)
                        .offset(y: -size * 0.18)
                    // Glow
                    Capsule()
                        .stroke(EcilyDesign.Colors.cryptoNeon.opacity(0.3), lineWidth: 6)
                        .frame(width: size * 0.72, height: size * 0.52)
                        .offset(y: -size * 0.18)
                        .blur(radius: 4)
                }

            case .firstJob:
                // Name badge
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white)
                        .frame(width: size * 0.28, height: size * 0.2)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(EcilyDesign.Colors.jobOrange)
                        .frame(width: size * 0.28, height: size * 0.07)
                        .offset(y: -size * 0.065)
                    Text("HI!")
                        .font(EcilyDesign.Fonts.display(size * 0.055, weight: .black))
                        .foregroundColor(.white)
                        .offset(y: -size * 0.065)
                    Rectangle()
                        .fill(EcilyDesign.Colors.goldDeep.opacity(0.7))
                        .frame(width: size * 0.22, height: 1.5)
                        .offset(y: size * 0.03)
                    Rectangle()
                        .fill(EcilyDesign.Colors.goldDeep.opacity(0.5))
                        .frame(width: size * 0.16, height: 1.5)
                        .offset(y: size * 0.05)
                }
                .offset(x: size * 0.22, y: size * 0.1)

            case .taxTown:
                // Glasses
                HStack(spacing: size * 0.03) {
                    RoundedRectangle(cornerRadius: 3)
                        .stroke(EcilyDesign.Colors.taxBlue, lineWidth: 2)
                        .frame(width: size * 0.14, height: size * 0.1)
                    RoundedRectangle(cornerRadius: 3)
                        .stroke(EcilyDesign.Colors.taxBlue, lineWidth: 2)
                        .frame(width: size * 0.14, height: size * 0.1)
                }
                .offset(y: -size * 0.06)

            case .creditCity:
                // Pink crown
                CrownShape()
                    .fill(EcilyDesign.Colors.creditPink)
                    .frame(width: size * 0.52, height: size * 0.24)
                    .overlay(
                        HStack(spacing: size * 0.12) {
                            Circle().fill(Color.white).frame(width: size * 0.06, height: size * 0.06)
                            Circle().fill(EcilyDesign.Colors.gold).frame(width: size * 0.06, height: size * 0.06)
                            Circle().fill(Color.white).frame(width: size * 0.06, height: size * 0.06)
                        }
                        .offset(y: -size * 0.05)
                    )
                    .offset(y: -(size * 0.62))

            case .budgetCity:
                // Tiny calculator
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(EcilyDesign.Colors.budgetTeal)
                        .frame(width: size * 0.2, height: size * 0.26)
                    VStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.white.opacity(0.9))
                            .frame(width: size * 0.14, height: size * 0.06)
                        HStack(spacing: 2) {
                            ForEach(0..<3) { _ in
                                Circle().fill(Color.white.opacity(0.7)).frame(width: 4, height: 4)
                            }
                        }
                        HStack(spacing: 2) {
                            ForEach(0..<3) { _ in
                                Circle().fill(Color.white.opacity(0.7)).frame(width: 4, height: 4)
                            }
                        }
                    }
                }
                .offset(x: size * 0.38, y: size * 0.05)

            case .none:
                EmptyView()
            }
        }
    }
}

// MARK: - Shape Helpers

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct HardHatShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX * 0.9, y: rect.midY))
        path.addCurve(
            to: CGPoint(x: rect.maxX * 0.1, y: rect.midY),
            control1: CGPoint(x: rect.maxX * 0.75, y: rect.minY),
            control2: CGPoint(x: rect.maxX * 0.25, y: rect.minY)
        )
        path.closeSubpath()
        return path
    }
}

struct CrownShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY * 0.4))
        path.addLine(to: CGPoint(x: rect.maxX * 0.25, y: rect.maxY * 0.7))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX * 0.75, y: rect.maxY * 0.7))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY * 0.4))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Arms View

struct CilyArmsView: View {
    let size: CGFloat
    let expression: CilyExpression
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var armWave = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.05)
                .fill(EcilyDesign.Colors.goldDeep)
                .frame(width: size * 0.08, height: size * 0.3)
                .rotationEffect(
                    .degrees(expression == .celebrating || expression == .hype ? (armWave ? -140 : -130) : -70),
                    anchor: .top
                )
                .offset(x: -(size * 0.48), y: size * 0.05)

            RoundedRectangle(cornerRadius: size * 0.05)
                .fill(EcilyDesign.Colors.goldDeep)
                .frame(width: size * 0.08, height: size * 0.3)
                .rotationEffect(
                    .degrees(expression == .celebrating || expression == .hype ? (armWave ? 140 : 130) : 70),
                    anchor: .top
                )
                .offset(x: size * 0.48, y: size * 0.05)
        }
        .animation(EcilyMotion.adapted(EcilyMotion.toggle, reduceMotion: reduceMotion),
                   value: expression)
        .onAppear { syncWave(expression) }
        .onChange(of: expression) { _, newValue in
            syncWave(newValue)
        }
    }

    /// Starts the wave loop on hype/celebrating and cancels it (snapping arms
    /// back) when the expression changes away — no stuck forever-loops.
    private func syncWave(_ exp: CilyExpression) {
        guard !reduceMotion else { return }
        if exp == .celebrating || exp == .hype {
            withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
                armWave = true
            }
        } else if armWave {
            withAnimation(EcilyMotion.snap) {
                armWave = false
            }
        }
    }
}

// MARK: - Feet View

struct CilyFeetView: View {
    let size: CGFloat

    var body: some View {
        HStack(spacing: size * 0.14) {
            SneakerView(size: size, isLeft: true)
            SneakerView(size: size, isLeft: false)
        }
        .offset(y: size * 0.62)
    }
}

// MARK: - Sneaker View

struct SneakerView: View {
    let size: CGFloat
    let isLeft: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.04)
                .fill(Color(hex: "#1A1A1A"))
                .frame(width: size * 0.2, height: size * 0.12)

            RoundedRectangle(cornerRadius: size * 0.03)
                .fill(Color.white)
                .frame(width: size * 0.2, height: size * 0.04)
                .offset(y: size * 0.04)

            RoundedRectangle(cornerRadius: 1)
                .fill(EcilyDesign.Colors.gold.opacity(0.8))
                .frame(width: size * 0.12, height: 2)
                .offset(y: -size * 0.01)
        }
        .scaleEffect(x: isLeft ? 1 : -1)
    }
}
