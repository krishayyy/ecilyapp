//
//  LessonConfettiViews.swift
//  ecily
//
//  Confetti celebration views and falling-piece modifier.
//  Extracted from LessonView.swift (pure relocation — no behavior change).
//

import SwiftUI

// MARK: - Confetti

struct ConfettiView: View {
    var burst: Bool = false
    /// Celebration palette — keep to 2-3 tones tied to the context color,
    /// with white at ~10% frequency. Carnival rainbows read cheap.
    var palette: [Color] = [EcilyDesign.Colors.gold, EcilyDesign.Colors.success, EcilyDesign.Colors.xpBlue]
    @State private var pieces: [ConfettiPiece] = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            ForEach(pieces) { piece in
                RoundedRectangle(cornerRadius: piece.rounded ? piece.size / 2 : 2)
                    .fill(piece.color)
                    .frame(width: piece.size, height: piece.size * 0.6)
                    .rotationEffect(.degrees(piece.rotation))
                    .position(
                        x: burst ? geo.size.width * 0.5 : piece.x * geo.size.width,
                        y: burst ? geo.size.height * 0.45 : -20
                    )
                    .modifier(FallingModifier(
                        screenHeight: geo.size.height,
                        duration: burst ? piece.duration * 0.65 : piece.duration,
                        delay: burst ? piece.delay * 0.3 : piece.delay,
                        burst: burst,
                        burstX: piece.burstX
                    ))
            }
        }
        .onAppear {
            // Reduce motion: no falling particle field — the celebration is
            // carried by stars, haptics, and color instead of screen-wide motion.
            guard !reduceMotion else { return }
            pieces = (0..<(burst ? 55 : 80)).map { _ in ConfettiPiece(palette: palette) }
        }
    }
}

struct FallingModifier: ViewModifier {
    let screenHeight: CGFloat
    let duration: Double
    let delay: Double
    var burst: Bool = false
    var burstX: CGFloat = 0
    @State private var y: CGFloat = 0
    @State private var x: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .offset(x: x, y: y)
            .onAppear {
                if burst {
                    // heroDrop (0.52/0.68) is within ~15% of the authored 0.55/0.62
                    // and lifts the damping above the 0.65 design floor.
                    withAnimation(EcilyMotion.heroDrop.delay(delay)) {
                        x = burstX
                        y = screenHeight * 0.5
                    }
                } else {
                    withAnimation(.linear(duration: duration).delay(delay)) {
                        y = screenHeight + 100
                    }
                }
            }
    }
}

struct ConfettiPiece: Identifiable {
    let id       = UUID()
    let x        = CGFloat.random(in: 0...1)
    let burstX   = CGFloat.random(in: -160...160)
    let size     = CGFloat.random(in: 8...14)
    let rotation = Double.random(in: 0...360)
    let duration = Double.random(in: 1.5...3.0)
    let delay    = Double.random(in: 0...0.8)
    let rounded  = Bool.random()
    let color: Color

    init(palette: [Color] = [EcilyDesign.Colors.gold, EcilyDesign.Colors.success, EcilyDesign.Colors.xpBlue]) {
        // White sparkle at ~10% frequency; everything else stays on-palette
        if Int.random(in: 0..<10) == 0 {
            color = .white
        } else {
            color = palette.randomElement() ?? EcilyDesign.Colors.gold
        }
    }
}
