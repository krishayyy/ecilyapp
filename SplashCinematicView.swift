import SwiftUI
import SceneKit

struct SplashCinematicView: View {
    @Binding var isComplete: Bool
    @State private var scale: CGFloat = 0.3
    @State private var opacity: Double = 0
    @State private var textOpacity: Double = 0
    @State private var textScale: CGFloat = 0.8
    @State private var coinRotation: Double = 0
    @State private var glowRadius: CGFloat = 0
    @State private var particlesVisible = false

    var body: some View {
        ZStack {
            Color(hex: "#050508").ignoresSafeArea()

            if particlesVisible {
                SplashParticleFieldView()
                    .opacity(0.6)
            }

            RadialGradient(
                colors: [
                    Color(hex: "#F5C842").opacity(0.3),
                    Color(hex: "#050508").opacity(0)
                ],
                center: .center,
                startRadius: 0,
                endRadius: 200
            )
            .blur(radius: glowRadius)
            .opacity(opacity)

            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .stroke(
                            AngularGradient(
                                colors: [
                                    Color(hex: "#F5C842"),
                                    Color(hex: "#FFE066"),
                                    Color(hex: "#D4A017"),
                                    Color(hex: "#F5C842")
                                ],
                                center: .center
                            ),
                            lineWidth: 3
                        )
                        .frame(width: 140, height: 140)
                        .rotationEffect(.degrees(coinRotation))
                        .shadow(color: Color(hex: "#F5C842").opacity(0.8), radius: 20)

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(hex: "#FFE066"),
                                    Color(hex: "#F5C842"),
                                    Color(hex: "#D4A017")
                                ],
                                center: UnitPoint(x: 0.35, y: 0.35),
                                startRadius: 0,
                                endRadius: 60
                            )
                        )
                        .frame(width: 120, height: 120)

                    ForEach(0..<12, id: \.self) { i in
                        Rectangle()
                            .fill(Color(hex: "#D4A017").opacity(0.6))
                            .frame(width: i % 3 == 0 ? 3 : 1.5, height: i % 3 == 0 ? 10 : 6)
                            .offset(y: -48)
                            .rotationEffect(.degrees(Double(i) * 30))
                    }

                    VStack(spacing: 6) {
                        HStack(spacing: 16) {
                            Circle()
                                .fill(Color(hex: "#3A2000"))
                                .frame(width: 10, height: 10)
                            Circle()
                                .fill(Color(hex: "#3A2000"))
                                .frame(width: 10, height: 10)
                        }
                        Path { path in
                            path.move(to: CGPoint(x: 0, y: 0))
                            path.addQuadCurve(
                                to: CGPoint(x: 20, y: 0),
                                control: CGPoint(x: 10, y: 8)
                            )
                        }
                        .stroke(Color(hex: "#3A2000"), lineWidth: 2.5)
                        .frame(width: 20, height: 10)
                    }

                    ForEach(0..<8, id: \.self) { i in
                        Text(["ᚠ","ᚢ","ᚦ","ᚨ","ᚱ","ᚲ","ᚷ","ᚹ"][i])
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(Color(hex: "#D4A017").opacity(0.7))
                            .offset(y: -54)
                            .rotationEffect(.degrees(Double(i) * 45 + coinRotation * 0.3))
                    }
                }
                .scaleEffect(scale)
                .opacity(opacity)
                .shadow(color: Color(hex: "#F5C842").opacity(0.5), radius: glowRadius)

                Spacer().frame(height: 48)

                VStack(spacing: 8) {
                    Text("ECILY")
                        .font(.system(size: 52, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#FFE066"),
                                    Color(hex: "#F5C842"),
                                    Color(hex: "#D4A017")
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color(hex: "#F5C842").opacity(0.6), radius: 20)
                        .scaleEffect(textScale)

                    Text("learn finance easy")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                        .tracking(4)
                        .scaleEffect(textScale)
                }
                .opacity(textOpacity)
            }
        }
        .onAppear { startAnimation() }
    }

    private func startAnimation() {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.3)) {
            scale = 1.0
            opacity = 1.0
        }
        withAnimation(.easeOut(duration: 1.2).delay(0.5)) {
            glowRadius = 40
        }
        withAnimation(.linear(duration: 3).delay(0.3).repeatForever(autoreverses: false)) {
            coinRotation = 360
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            withAnimation(.easeIn(duration: 0.5)) {
                particlesVisible = true
            }
        }
        withAnimation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.9)) {
            textOpacity = 1.0
            textScale = 1.0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            withAnimation(.easeInOut(duration: 0.5)) {
                isComplete = false
            }
        }
    }
}

// MARK: - Splash Particle Field (renamed to avoid conflict with HomeView's Particle)

struct SplashParticleFieldView: View {
    @State private var particles: [SplashParticle] = (0..<60).map { _ in SplashParticle() }

    var body: some View {
        GeometryReader { geo in
            ForEach(particles) { particle in
                Circle()
                    .fill(Color(hex: "#F5C842").opacity(particle.opacity))
                    .frame(width: particle.size, height: particle.size)
                    .position(
                        x: particle.x * geo.size.width,
                        y: particle.y * geo.size.height
                    )
                    .animation(
                        .linear(duration: particle.speed)
                        .repeatForever(autoreverses: false),
                        value: particle.y
                    )
            }
        }
    }
}

struct SplashParticle: Identifiable {
    let id = UUID()
    let x: CGFloat = CGFloat.random(in: 0...1)
    let y: CGFloat = CGFloat.random(in: 0...1)
    let size: CGFloat = CGFloat.random(in: 1...3)
    let opacity: Double = Double.random(in: 0.1...0.5)
    let speed: Double = Double.random(in: 3...8)
}
