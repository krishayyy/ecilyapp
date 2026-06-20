//
//  RootSystemView.swift
//  ecily
//
//  A living, generative root system that is the ONBOARDING BACKGROUND.
//  As the user answers each question the `depth` rises and the roots grow
//  deeper and branch further, glowing gold filaments threading down through
//  dark earth. Real-time + state-driven (NOT a pre-rendered video) so it
//  responds to every answer at the user's own pace, with the premium coming
//  from motion + glow + the gold-on-void palette, not photoreal geometry.
//
//  Deterministic structure (seeded) so it's stable frame-to-frame; only the
//  revealed fraction changes with `depth`, plus a gentle continuous sway.
//

import SwiftUI

// MARK: - Deterministic PRNG (xorshift) so the root shape is stable

private struct RootRNG {
    var state: UInt64
    init(_ s: UInt64) { state = s == 0 ? 0x9E3779B97F4A7C15 : s }
    mutating func next() -> UInt64 {
        state ^= state >> 12; state ^= state << 25; state ^= state >> 27
        return state &* 0x2545F4914F6CDD1D
    }
    mutating func unit() -> Double { Double(next() >> 11) / Double(UInt64(1) << 53) }
    mutating func range(_ a: Double, _ b: Double) -> Double { a + (b - a) * unit() }
}

// One drawn segment in NORMALIZED space: x in ~[-1,1], y in [0,1] (down).
private struct RootSeg {
    var ax, ay, bx, by: Double
    var w: Double          // stroke width in points
    var gen: Int
    var terminal: Bool     // a strand tip, gets a faint constant glow
}

// Holds the precomputed (seed-stable) root structure.
private struct RootField {
    var segs: [RootSeg] = []
    init(seed: UInt64) {
        var rng = RootRNG(seed)
        // Several taproots leaving the seed already fanned apart, so the system
        // reads as a spreading NETWORK, not a hanging column of strings.
        let mains = 5
        for i in 0..<mains {
            let f = Double(i) / Double(mains - 1) - 0.5          // -0.5 … 0.5
            grow(fromX: f * 0.16, fromY: 0,
                 angle: f * 1.15 + rng.range(-0.1, 0.1),
                 length: rng.range(0.86, 1.0),
                 width: rng.range(4.5, 6.4), gen: 0, rng: &rng)
        }
    }

    private mutating func grow(fromX: Double, fromY: Double, angle: Double,
                               length: Double, width: Double, gen: Int,
                               rng: inout RootRNG) {
        let steps = max(5, Int(length * 30))
        var x = fromX, y = fromY, ang = angle
        let stepLen = length / Double(steps)
        for s in 0..<steps {
            let outward = (x >= 0 ? 1.0 : -1.0) * 0.06            // fan away from center as it descends
            ang = ang * 0.9 + rng.range(-0.28, 0.28) + outward
            ang = max(-1.28, min(1.28, ang))                     // keep generally descending
            let nx = x + sin(ang) * stepLen
            let ny = y + max(0.0015, cos(ang)) * stepLen          // always descend
            let frac = Double(s) / Double(steps)
            let w = max(0.6, width * (1.0 - 0.62 * frac))
            let terminal = (s == steps - 1) && gen >= 1
            segs.append(RootSeg(ax: x, ay: y, bx: nx, by: ny, w: w, gen: gen, terminal: terminal))
            // branch often and WIDE so it knits into a root network
            if gen < 4, width > 1.2, s > 1, rng.unit() < (0.18 + 0.06 * Double(gen)) {
                let dir: Double = rng.unit() < 0.5 ? -1 : 1
                grow(fromX: nx, fromY: ny,
                     angle: ang + dir * rng.range(0.6, 1.15),
                     length: length * rng.range(0.45, 0.66),
                     width: width * 0.62, gen: gen + 1, rng: &rng)
            }
            x = nx; y = ny
            if y > 1.1 { break }
        }
    }
}

// Plain reference clock so the eased growth survives across Canvas frames.
private final class RootClock { var displayed: Double = 0; var last: Date? = nil }

struct RootSystemView: View {
    /// Target growth, 0…1, rises as the user answers questions.
    var depth: Double
    var accent: Color = EcilyDesign.Colors.gold
    var glow: Color = EcilyDesign.Colors.goldGlow

    private let field: RootField
    @State private var clock = RootClock()

    init(depth: Double,
         accent: Color = EcilyDesign.Colors.gold,
         glow: Color = EcilyDesign.Colors.goldGlow,
         seed: UInt64 = 0xEC11_0007) {
        self.depth = depth; self.accent = accent; self.glow = glow
        self.field = RootField(seed: seed)
    }

    var body: some View {
        TimelineView(.animation) { tl in
            Canvas { ctx, size in
                draw(ctx, size, date: tl.date)
            }
        }
        .allowsHitTesting(false)
        .drawingGroup() // render offscreen with Metal for smooth additive glow
    }

    private func draw(_ ctx: GraphicsContext, _ size: CGSize, date now: Date) {
        // ease displayed growth toward the target so beat changes grow smoothly
        let dt = min(0.1, clock.last.map { now.timeIntervalSince($0) } ?? 0)
        clock.last = now
        clock.displayed += (depth - clock.displayed) * (1 - exp(-dt / 0.85))
        let d = clock.displayed
        let t = now.timeIntervalSinceReferenceDate

        let originX = size.width * 0.5
        let topY = size.height * 0.14
        let spanY = size.height * 0.96 - topY
        let spanX = size.width * 0.52
        let amp = Double(size.width) * 0.012

        func screen(_ px: Double, _ py: Double) -> CGPoint {
            let sway = sin(t * 0.5 + px * 3.2) * (py * py) * amp      // deeper sways more, continuous wave
            return CGPoint(x: originX + px * spanX + sway, y: topY + py * spanY)
        }

        // Faint earth: cross-section darkening so roots read as underground,
        // not strings on pure black. Warm-black, deepening toward the bottom.
        let earth = Gradient(stops: [
            .init(color: .clear, location: 0.0),
            .init(color: Color(red: 0.05, green: 0.035, blue: 0.02).opacity(0.0), location: 0.18),
            .init(color: Color(red: 0.06, green: 0.042, blue: 0.024).opacity(0.55), location: 0.62),
            .init(color: Color(red: 0.03, green: 0.022, blue: 0.012).opacity(0.85), location: 1.0),
        ])
        ctx.fill(Path(CGRect(origin: .zero, size: size)),
                 with: .linearGradient(earth, startPoint: CGPoint(x: 0, y: 0),
                                       endPoint: CGPoint(x: 0, y: size.height)))

        // faint glow halo where the seed sits at the surface
        let seedPt = screen(0, 0)
        ctx.drawLayer { l in
            l.blendMode = .plusLighter
            let r = size.width * 0.22
            l.fill(Path(ellipseIn: CGRect(x: seedPt.x - r, y: seedPt.y - r, width: r * 2, height: r * 2)),
                   with: .radialGradient(Gradient(colors: [glow.opacity(0.16), .clear]),
                                         center: seedPt, startRadius: 0, endRadius: r))
        }

        for seg in field.segs {
            if d <= seg.ay { continue }
            let frac = d >= seg.by ? 1.0 : (d - seg.ay) / (seg.by - seg.ay)
            let ex = seg.ax + (seg.bx - seg.ax) * frac
            let ey = seg.ay + (seg.by - seg.ay) * frac
            let p0 = screen(seg.ax, seg.ay)
            let p1 = screen(ex, ey)
            var path = Path(); path.move(to: p0); path.addLine(to: p1)
            let a = max(0.14, 0.85 - Double(seg.gen) * 0.16)

            // soft glow underlay (additive)
            var glowCtx = ctx; glowCtx.blendMode = .plusLighter
            glowCtx.stroke(path, with: .color(glow.opacity(0.09 * a)),
                           style: StrokeStyle(lineWidth: seg.w * 3.2, lineCap: .round))
            // crisp gold core, kept restrained (this is a faint background)
            ctx.stroke(path, with: .color(accent.opacity(a * 0.55)),
                       style: StrokeStyle(lineWidth: seg.w * 0.8, lineCap: .round))

            // a soft glow only on the ACTIVE growth front, no static bulb-tips
            if frac < 1 {
                let r = seg.w * 1.6
                var tip = ctx; tip.blendMode = .plusLighter
                tip.fill(Path(ellipseIn: CGRect(x: p1.x - r, y: p1.y - r, width: r * 2, height: r * 2)),
                         with: .radialGradient(Gradient(colors: [glow.opacity(0.45), .clear]),
                                               center: p1, startRadius: 0, endRadius: r * 2))
            }
        }
    }
}

#Preview {
    struct Demo: View {
        @State private var d = 0.1
        var body: some View {
            ZStack {
                EcilyDesign.Colors.void.ignoresSafeArea()
                RootSystemView(depth: d).ignoresSafeArea()
                VStack {
                    Spacer()
                    Button("Grow") { withAnimation { d = min(1, d + 0.2) } }
                        .padding().foregroundStyle(.white)
                }
            }
        }
    }
    return Demo()
}
