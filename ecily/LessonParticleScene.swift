//
//  LessonParticleScene.swift
//  ecily
//
//  SpriteKit scenes for immersive lesson particle effects.
//

import SpriteKit
import SwiftUI

// MARK: - Particle Scene Types

enum ParticleSceneMode {
    case ambient(color: UIColor)   // floating background particles
    case explosion(color: UIColor) // XP win explosion
    case rain(color: UIColor)      // money/coin rain
    case crack                     // loss screen shatter
}

// MARK: - Main Particle Scene

final class LessonParticleScene: SKScene {

    var mode: ParticleSceneMode = .ambient(color: .white) {
        didSet { setupForMode() }
    }

    private var ambientEmitter: SKEmitterNode?
    private var crackNode: SKShapeNode?

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        scaleMode = .resizeFill
        setupForMode()
    }

    private func setupForMode() {
        removeAllChildren()
        switch mode {
        case .ambient(let color):  setupAmbient(color: color)
        case .explosion(let color): setupExplosion(color: color)
        case .rain(let color):     setupRain(color: color)
        case .crack:               setupCrack()
        }
    }

    // MARK: Ambient — floating dollar signs / sparkles

    private func setupAmbient(color: UIColor) {
        let emitter = makeEmitter(
            birthRate: 3,
            lifetime: 6.0,
            lifetimeRange: 2.0,
            speed: 20,
            speedRange: 15,
            emissionAngle: .pi / 2,
            emissionAngleRange: .pi * 2,
            scale: 0.18,
            scaleRange: 0.10,
            scaleSpeed: -0.01,
            alpha: 0.35,
            alphaRange: 0.15,
            alphaSpeed: -0.04,
            color: color,
            texture: dollarTexture()
        )
        emitter.position = CGPoint(x: size.width / 2, y: 0)
        emitter.particlePositionRange = CGVector(dx: size.width, dy: 0)
        emitter.zPosition = 0
        addChild(emitter)
        ambientEmitter = emitter
    }

    // MARK: Explosion — win celebration

    func setupExplosion(color: UIColor) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)

        // Burst emitter
        let burst = makeEmitter(
            birthRate: 80,
            lifetime: 1.4,
            lifetimeRange: 0.6,
            speed: 280,
            speedRange: 120,
            emissionAngle: 0,
            emissionAngleRange: .pi * 2,
            scale: 0.22,
            scaleRange: 0.12,
            scaleSpeed: -0.12,
            alpha: 1.0,
            alphaRange: 0.0,
            alphaSpeed: -0.7,
            color: color,
            texture: dollarTexture()
        )
        burst.position = center
        burst.numParticlesToEmit = 60
        addChild(burst)

        // Sparkle ring
        let sparkle = makeEmitter(
            birthRate: 50,
            lifetime: 0.9,
            lifetimeRange: 0.3,
            speed: 180,
            speedRange: 60,
            emissionAngle: 0,
            emissionAngleRange: .pi * 2,
            scale: 0.08,
            scaleRange: 0.04,
            scaleSpeed: -0.08,
            alpha: 1.0,
            alphaRange: 0.0,
            alphaSpeed: -1.0,
            color: .white,
            texture: sparkTexture()
        )
        sparkle.position = center
        sparkle.numParticlesToEmit = 40
        addChild(sparkle)

        // Rising stars
        for _ in 0..<8 {
            let star = SKLabelNode(text: ["⭐️", "✨", "💰", "🔥"].randomElement() ?? "✨")
            star.fontSize = CGFloat.random(in: 20...42)
            star.position = CGPoint(
                x: CGFloat.random(in: size.width * 0.2...size.width * 0.8),
                y: CGFloat.random(in: size.height * 0.2...size.height * 0.6)
            )
            star.alpha = 0
            addChild(star)

            let delay = Double.random(in: 0...0.4)
            let rise = SKAction.sequence([
                .wait(forDuration: delay),
                .group([
                    .fadeIn(withDuration: 0.15),
                    .moveBy(x: CGFloat.random(in: -30...30),
                            y: CGFloat.random(in: 80...160),
                            duration: 1.2)
                ]),
                .fadeOut(withDuration: 0.3)
            ])
            star.run(rise)
        }

        // Screen flash overlay
        let flash = SKSpriteNode(color: color.withAlphaComponent(0.25),
                                  size: CGSize(width: size.width, height: size.height))
        flash.position = center
        flash.zPosition = 10
        flash.alpha = 0
        addChild(flash)
        flash.run(.sequence([
            .fadeIn(withDuration: 0.05),
            .fadeOut(withDuration: 0.4),
            .removeFromParent()
        ]))
    }

    // MARK: Rain — money falling

    private func setupRain(color: UIColor) {
        let emitter = makeEmitter(
            birthRate: 12,
            lifetime: 3.5,
            lifetimeRange: 1.0,
            speed: 160,
            speedRange: 60,
            emissionAngle: -.pi / 2,
            emissionAngleRange: .pi / 8,
            scale: 0.22,
            scaleRange: 0.10,
            scaleSpeed: 0,
            alpha: 0.85,
            alphaRange: 0.15,
            alphaSpeed: -0.15,
            color: color,
            texture: dollarTexture()
        )
        emitter.position = CGPoint(x: size.width / 2, y: size.height + 20)
        emitter.particlePositionRange = CGVector(dx: size.width * 1.2, dy: 0)

        // Gravity
        let gravity = SKFieldNode.linearGravityField(withVector: vector_float3(0, -150, 0))
        gravity.strength = 0.5
        addChild(gravity)
        addChild(emitter)
    }

    // MARK: Crack — lose screen

    private func setupCrack() {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)

        // Dark overlay pulses
        let overlay = SKSpriteNode(color: UIColor.black.withAlphaComponent(0.65),
                                    size: CGSize(width: size.width, height: size.height))
        overlay.position = center
        overlay.zPosition = 5
        overlay.alpha = 0
        addChild(overlay)
        overlay.run(.sequence([
            .fadeIn(withDuration: 0.08),
            .wait(forDuration: 0.1),
            .fadeAlpha(to: 0.4, duration: 0.3)
        ]))

        // Red vignette
        let vignette = SKEffectNode()
        vignette.position = center
        vignette.zPosition = 6
        addChild(vignette)

        // Crack lines
        for i in 0..<5 {
            let crack = drawCrackLine(from: center, angle: Double(i) * .pi / 2.5 + Double.random(in: -0.3...0.3))
            crack.strokeColor = UIColor.white.withAlphaComponent(0.6)
            crack.lineWidth = CGFloat.random(in: 0.5...2.0)
            crack.zPosition = 8
            crack.alpha = 0
            addChild(crack)

            let delay = Double(i) * 0.04
            crack.run(.sequence([
                .wait(forDuration: delay),
                .fadeIn(withDuration: 0.06),
                .wait(forDuration: 2.0),
                .fadeOut(withDuration: 0.5)
            ]))
        }

        // Error haptic-style visual pulse
        let errorFlash = SKSpriteNode(color: UIColor(red: 0.77, green: 0.43, blue: 0.43, alpha: 0.3),
                                       size: CGSize(width: size.width, height: size.height))
        errorFlash.position = center
        errorFlash.zPosition = 7
        errorFlash.alpha = 0
        addChild(errorFlash)
        errorFlash.run(.sequence([
            .fadeIn(withDuration: 0.03),
            .fadeOut(withDuration: 0.25)
        ]))
    }

    private func drawCrackLine(from center: CGPoint, angle: Double) -> SKShapeNode {
        let path = CGMutablePath()
        path.move(to: center)
        var current = center
        let length = CGFloat.random(in: 60...160)
        let segments = Int.random(in: 3...6)
        let segLen = length / CGFloat(segments)

        for i in 0..<segments {
            let jitter = Double.random(in: -0.4...0.4)
            let segAngle = angle + jitter
            let dx = cos(segAngle) * segLen
            let dy = sin(segAngle) * segLen
            current = CGPoint(x: current.x + dx, y: current.y + dy)
            path.addLine(to: current)

            // Branch
            if i == segments / 2 {
                let branchAngle = segAngle + Double.random(in: 0.5...0.9) * (Bool.random() ? 1 : -1)
                let branchLen = segLen * 0.6
                let bx = cos(branchAngle) * branchLen
                let by = sin(branchAngle) * branchLen
                path.addLine(to: CGPoint(x: current.x + bx, y: current.y + by))
                path.move(to: current)
            }
        }

        return SKShapeNode(path: path)
    }

    // MARK: - Texture Factories

    private func dollarTexture() -> SKTexture {
        let size = CGSize(width: 40, height: 40)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 28, weight: .black),
                .foregroundColor: UIColor.white
            ]
            let symbols = ["$", "💵", "$", "$", "💰"]
            let sym = symbols.randomElement() ?? "$"
            (sym as NSString).draw(
                in: CGRect(x: 4, y: 4, width: 32, height: 32),
                withAttributes: attrs
            )
        }
        return SKTexture(image: image)
    }

    private func sparkTexture() -> SKTexture {
        let size = CGSize(width: 12, height: 12)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            ctx.cgContext.setFillColor(UIColor.white.cgColor)
            ctx.cgContext.fillEllipse(in: CGRect(x: 2, y: 2, width: 8, height: 8))
        }
        return SKTexture(image: image)
    }

    // MARK: - Emitter Factory

    private func makeEmitter(
        birthRate: CGFloat, lifetime: CGFloat, lifetimeRange: CGFloat,
        speed: CGFloat, speedRange: CGFloat,
        emissionAngle: CGFloat, emissionAngleRange: CGFloat,
        scale: CGFloat, scaleRange: CGFloat, scaleSpeed: CGFloat,
        alpha: CGFloat, alphaRange: CGFloat, alphaSpeed: CGFloat,
        color: UIColor, texture: SKTexture
    ) -> SKEmitterNode {
        let e = SKEmitterNode()
        e.particleTexture      = texture
        e.particleBirthRate    = birthRate
        e.particleLifetime     = lifetime
        e.particleLifetimeRange = lifetimeRange
        e.particleSpeed        = speed
        e.particleSpeedRange   = speedRange
        e.emissionAngle        = emissionAngle
        e.emissionAngleRange   = emissionAngleRange
        e.particleScale        = scale
        e.particleScaleRange   = scaleRange
        e.particleScaleSpeed   = scaleSpeed
        e.particleAlpha        = alpha
        e.particleAlphaRange   = alphaRange
        e.particleAlphaSpeed   = alphaSpeed
        e.particleColor        = color
        e.particleColorBlendFactor = 0.6
        e.particleRotation     = CGFloat.random(in: 0...(.pi * 2))
        e.particleRotationRange = .pi * 2
        e.particleRotationSpeed = CGFloat.random(in: -1.5...1.5)
        return e
    }

    // MARK: - Public API

    func triggerExplosion(color: UIColor) {
        mode = .explosion(color: color)
    }

    func triggerCrack() {
        mode = .crack
    }
}
