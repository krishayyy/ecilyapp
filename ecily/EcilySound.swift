//
//  EcilySound.swift
//  ecily
//
//  Fully synthesized UI sound kit, no audio assets. Every effect is
//  rendered once into a PCM buffer at warmup (additive sine/triangle
//  voices with a marimba-ish 2.76x inharmonic partial), then played
//  through a small pool of AVAudioPlayerNodes so rapid sounds (coinTick)
//  can overlap. Whisper-level master gain; sounds confirm, never announce.
//
//  CANONICAL SETTINGS KEY: "ecily.soundEnabled" (UserDefaults, Bool,
//  default TRUE when unset). The Profile settings toggle must read/write
//  exactly this key, e.g. @AppStorage("ecily.soundEnabled") var soundEnabled = true.
//
//  Audio session is .ambient: respects the silent switch and mixes with
//  (never interrupts) the user's music/podcasts. Activated lazily on the
//  first play. If anything in the audio stack fails, the kit degrades to
//  a silent no-op, sound is garnish, never a crash vector.
//
//  Pitch grammar: C major pentatonic (C E G A D), per the feel spec.
//

import AVFoundation
import Foundation

// MARK: - Public API (contract, fixed, other agents code against this)

enum EcilySoundEffect: CaseIterable {
    case tap          // soft, barely-there tick (UI confirm)
    case correct      // warm major-third blip, ~120ms
    case incorrect    // soft low thud, respectful, never a buzzer
    case star1, star2, star3   // ascending pentatonic chime steps (reward stars)
    case lessonComplete        // short warm resolved triad arpeggio ~400ms
    case perfectLesson         // lessonComplete + a sparkle layer ~600ms
    case coinTick     // tiny glassy tick for counter roll-ups (can fire 10x/sec)
    case streak       // rising two-note motif with slight shimmer
    case whoosh       // filtered noise swell ~200ms for transitions
    case plant        // grounded woody "tuck into soil" thunk, seed planted (onboarding)
    case water        // soft rising pour with a high shimmer, growth/nourish (onboarding)
}

enum EcilySound {
    /// Master switch. Backed by UserDefaults "ecily.soundEnabled", default true.
    static var isEnabled: Bool {
        if let value = UserDefaults.standard.object(forKey: "ecily.soundEnabled") as? Bool {
            return value
        }
        return true
    }

    /// Fire a UI sound. Main-thread-callable, thread-safe, no-op when
    /// disabled or if the audio engine ever failed to come up.
    static func play(_ effect: EcilySoundEffect) {
        guard isEnabled else { return }
        EcilySoundEngine.shared.play(effect)
    }
}

// MARK: - Engine

/// Owns the AVAudioEngine, the pre-rendered buffers, and a round-robin
/// pool of player nodes.
///
/// EVERY AVAudio* call runs on `audioQueue`, never the main thread. Audio
/// session activation, engine startup, and the first `mainMixerNode` access
/// each do a synchronous RPC to the audio server that can block for seconds
/// (or abort) when the server is slow. Doing that on the main thread during
/// launch/onboarding stalls the launch watchdog (→ SIGKILL on device) or
/// trips the Simulator's flaky audio HAL (→ an uncatchable abort/SIGABRT).
/// Off the main thread it can never take the app down, worst case is silence.
private final class EcilySoundEngine {
    static let shared = EcilySoundEngine()

    /// Serial queue that owns all mutable state below, it *is* the lock.
    /// Every property here is touched only from a block on this queue.
    private let audioQueue = DispatchQueue(label: "com.krishay.ecily.sound", qos: .userInitiated)

    private var didConfigure = false
    private var failed = false
    private var engine: AVAudioEngine?
    private var players: [AVAudioPlayerNode] = []
    private var buffers: [EcilySoundEffect: AVAudioPCMBuffer] = [:]
    private var nextPlayer = 0

    /// Pool size: enough for a coinTick storm layered over a chime tail.
    private let poolSize = 6

    private init() {}

    /// Main-thread-callable and non-blocking: hops straight to the audio
    /// queue so the caller (usually the main thread, mid-animation) never
    /// waits on CoreAudio. First call lazily builds the engine on the queue.
    func play(_ effect: EcilySoundEffect) {
        audioQueue.async { [weak self] in
            self?.playOnQueue(effect)
        }
    }

    // MARK: audioQueue-only

    private func playOnQueue(_ effect: EcilySoundEffect) {
        configureIfNeeded()
        guard !failed,
              let engine,
              let buffer = buffers[effect],
              !players.isEmpty else { return }

        if !engine.isRunning {
            do { try engine.start() }
            catch { failed = true; return }
            guard engine.isRunning else { return }
        }

        let node = players[nextPlayer]
        nextPlayer = (nextPlayer + 1) % players.count

        // Zero allocation by us past this point, buffer is pre-rendered.
        node.scheduleBuffer(buffer, at: nil, options: .interrupts)
        if !node.isPlaying { node.play() }
    }

    /// One-time lazy setup: session, engine graph, buffer renders. Runs on
    /// `audioQueue`. Degrades to a permanent silent no-op on any failure.
    private func configureIfNeeded() {
        guard !didConfigure else { return }
        didConfigure = true

#if targetEnvironment(simulator)
        // The Simulator's audio HAL routinely times out the AURemoteIO setup
        // RPC and calls abort(), a process-wide crash we cannot guard with
        // try/catch. Sound is garnish, so we stay silent on the Simulator;
        // real devices run the engine below. (Remove this branch if you want
        // to test sim audio and accept the occasional flaky abort.)
        failed = true
#else
        do {
            // .ambient: silent-switch aware, mixes with background audio.
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, options: [.mixWithOthers])
            try session.setActive(true)

            guard let format = AVAudioFormat(standardFormatWithSampleRate: EcilySynth.sampleRate,
                                             channels: 1) else {
                failed = true
                return
            }

            let engine = AVAudioEngine()
            var pool: [AVAudioPlayerNode] = []
            for _ in 0..<poolSize {
                let node = AVAudioPlayerNode()
                engine.attach(node)
                engine.connect(node, to: engine.mainMixerNode, format: format)
                pool.append(node)
            }
            engine.prepare()
            try engine.start()

            var rendered: [EcilySoundEffect: AVAudioPCMBuffer] = [:]
            for effect in EcilySoundEffect.allCases {
                if let buffer = EcilySynth.renderBuffer(for: effect, format: format) {
                    rendered[effect] = buffer
                }
            }
            guard !rendered.isEmpty else {
                failed = true
                return
            }

            self.engine = engine
            self.players = pool
            self.buffers = rendered
        } catch {
            failed = true
        }
#endif
    }
}

// MARK: - Synthesis

/// Offline additive synth. Each effect is a handful of `Voice`s, sine or
/// triangle partials with fast attack and exponential decay, summed into
/// one mono buffer and normalized to a whisper (-18 dBFS peak).
private enum EcilySynth {
    static let sampleRate: Double = 44_100
    /// -18 dBFS master peak, UI sounds whisper.
    static let masterPeak: Double = 0.125

    // C major pentatonic grammar (C E G A D).
    static let g3: Double = 196.00
    static let c5: Double = 523.25
    static let d5: Double = 587.33
    static let e5: Double = 659.26
    static let g5: Double = 783.99
    static let a5: Double = 880.00
    static let c6: Double = 1046.50
    static let e6: Double = 1318.51
    static let a6: Double = 1760.00
    static let d7: Double = 2349.32
    static let e7: Double = 2637.02

    struct Voice {
        var freq: Double
        var endFreq: Double? = nil      // linear pitch slide over the voice's life
        var amp: Double
        var delay: Double = 0
        var attack: Double = 0.004      // 2-8ms fast attacks
        var decay: Double               // exponential time constant (seconds)
        var triangle: Bool = false
        var vibratoHz: Double = 0
        var vibratoDepth: Double = 0    // Hz

        var length: Double { attack + decay * 6 }   // ~-52dB tail, inaudible
        var end: Double { delay + length }
    }

    static func cents(_ c: Double) -> Double { pow(2.0, c / 1200.0) }

    /// Felt-piano / marimba character: detuned fundamental pair (+/-3 cents
    /// for warmth), a 2.76x inharmonic partial at low gain decaying faster,
    /// and a soft octave harmonic. Never raw squares.
    static func marimba(_ f: Double, amp: Double, delay: Double = 0,
                        decay: Double = 0.10) -> [Voice] {
        [
            Voice(freq: f * cents(-3), amp: amp,        delay: delay, attack: 0.003, decay: decay),
            Voice(freq: f * cents(+3), amp: amp * 0.62, delay: delay, attack: 0.005, decay: decay * 0.85),
            Voice(freq: f * 2.76,      amp: amp * 0.16, delay: delay, attack: 0.002, decay: decay * 0.30),
            Voice(freq: f * 2.0,       amp: amp * 0.10, delay: delay, attack: 0.004, decay: decay * 0.55, triangle: true),
        ]
    }

    static func voices(for effect: EcilySoundEffect) -> [Voice] {
        switch effect {
        case .tap:
            // Barely-there tick, one short high partial, very low gain.
            return [
                Voice(freq: d7, amp: 0.30, attack: 0.002, decay: 0.010),
                Voice(freq: d7 * 2.76, amp: 0.05, attack: 0.002, decay: 0.005),
            ]
        case .correct:
            // Warm major-third dyad E5+G5, ~120ms perceived.
            return marimba(e5, amp: 0.85, decay: 0.045)
                 + marimba(g5, amp: 0.70, delay: 0.012, decay: 0.040)
        case .incorrect:
            // Soft G3 sine thud with a 40Hz pitch drop. Low gain, respectful.
            return [
                Voice(freq: g3, endFreq: g3 - 40, amp: 0.80, attack: 0.006, decay: 0.060),
                Voice(freq: g3 * 2, endFreq: (g3 - 40) * 2, amp: 0.10, attack: 0.006, decay: 0.035),
            ]
        case .star1:
            return marimba(a5, amp: 0.85, decay: 0.085)
        case .star2:
            return marimba(c6, amp: 0.85, decay: 0.085)
        case .star3:
            return marimba(e6, amp: 0.85, decay: 0.110)
        case .lessonComplete:
            return arpeggio()
        case .perfectLesson:
            return arpeggio() + sparkle()
        case .coinTick:
            // Tiny glassy ~4kHz partial, ~30ms. Built to fire 10x/sec.
            return [
                Voice(freq: 4186.0, amp: 0.45, attack: 0.002, decay: 0.005),
                Voice(freq: 6840.0, amp: 0.08, attack: 0.002, decay: 0.003),
            ]
        case .streak:
            // Rising D5 → A5, the upper note shimmering with a vibrato tail.
            var top = marimba(a5, amp: 0.85, delay: 0.10, decay: 0.16)
            for i in top.indices where !top[i].triangle {
                top[i].vibratoHz = 5.6
                top[i].vibratoDepth = 5.0
            }
            return marimba(d5, amp: 0.75, decay: 0.09) + top
        case .whoosh:
            return []   // rendered by the noise path
        case .plant:
            // Seed tucked into soil, a low, woody G3 marimba thunk with a short
            // earthy decay, plus a faint high contact tick. Grounded, not bright.
            return marimba(g3, amp: 0.92, decay: 0.13)
                 + [Voice(freq: c5, amp: 0.16, delay: 0.02, attack: 0.003, decay: 0.05)]
        case .water:
            // Soft rising pour, C5 → G5, the upper note shimmering with a wide,
            // wet vibrato, finished by a single high triangle plink. Nourishing.
            var top = marimba(g5, amp: 0.70, delay: 0.12, decay: 0.16)
            for i in top.indices where !top[i].triangle {
                top[i].vibratoHz = 4.5
                top[i].vibratoDepth = 4.0
            }
            return marimba(c5, amp: 0.60, decay: 0.10) + top
                 + [Voice(freq: e6, amp: 0.10, delay: 0.22, attack: 0.002, decay: 0.05, triangle: true)]
        }
    }

    /// Resolved C5-E5-G5-C6 arpeggio, 60ms apart, ~400ms total.
    static func arpeggio() -> [Voice] {
        marimba(c5, amp: 0.66, delay: 0.00, decay: 0.080)
        + marimba(e5, amp: 0.70, delay: 0.06, decay: 0.080)
        + marimba(g5, amp: 0.74, delay: 0.12, decay: 0.085)
        + marimba(c6, amp: 0.85, delay: 0.18, decay: 0.150)
    }

    /// High pentatonic plinks layered late over the arpeggio, the "perfect" dust.
    static func sparkle() -> [Voice] {
        [
            Voice(freq: a6, amp: 0.16, delay: 0.26, attack: 0.002, decay: 0.040, triangle: true),
            Voice(freq: e7, amp: 0.13, delay: 0.36, attack: 0.002, decay: 0.040, triangle: true),
            Voice(freq: d7, amp: 0.11, delay: 0.46, attack: 0.002, decay: 0.050, triangle: true),
        ]
    }

    // MARK: Rendering

    static func renderBuffer(for effect: EcilySoundEffect,
                             format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let samples: [Double]
        if effect == .whoosh {
            samples = renderNoiseSweep()
        } else {
            samples = renderVoices(voices(for: effect))
        }
        return makeBuffer(samples, format: format)
    }

    static func renderVoices(_ voices: [Voice]) -> [Double] {
        guard !voices.isEmpty else { return [] }
        let total = voices.map(\.end).max() ?? 0.1
        let count = Int(total * sampleRate) + 64
        var out = [Double](repeating: 0, count: count)

        for voice in voices {
            addVoice(voice, into: &out)
        }
        normalize(&out)
        return out
    }

    static func addVoice(_ v: Voice, into out: inout [Double]) {
        let start = Int(v.delay * sampleRate)
        let length = Int(v.length * sampleRate)
        let dt = 1.0 / sampleRate
        var phase = 0.0
        for i in 0..<length {
            let idx = start + i
            guard idx < out.count else { break }
            let t = Double(i) * dt
            // Pitch: optional linear slide + optional vibrato.
            var f = v.freq
            if let endF = v.endFreq {
                f += (endF - v.freq) * (t / v.length)
            }
            if v.vibratoHz > 0 {
                f += sin(2 * .pi * v.vibratoHz * t) * v.vibratoDepth
            }
            phase += 2 * .pi * f * dt
            // Envelope: linear attack, exponential decay.
            let env: Double = t < v.attack
                ? t / v.attack
                : exp(-(t - v.attack) / v.decay)
            let s = sin(phase)
            let wave = v.triangle ? (2.0 / .pi) * asin(s) : s
            out[idx] += wave * env * v.amp
        }
    }

    /// Whoosh: white noise through a state-variable bandpass whose center
    /// sweeps 400Hz → 2kHz, with a swell (sin²) amplitude envelope. ~200ms.
    static func renderNoiseSweep() -> [Double] {
        let duration = 0.22
        let count = Int(duration * sampleRate)
        var out = [Double](repeating: 0, count: count + 64)
        var rng = SystemRandomNumberGenerator()
        var low = 0.0, band = 0.0
        let q = 0.55   // damping (≈ 1/Q)
        for i in 0..<count {
            let t = Double(i) / Double(count)                  // 0→1
            let fc = 400.0 * pow(2000.0 / 400.0, t)            // exp sweep
            let f1 = 2.0 * sin(.pi * fc / sampleRate)
            let noise = Double.random(in: -1...1, using: &rng)
            low += f1 * band
            let high = noise - low - q * band
            band += f1 * high
            let env = sin(.pi * t)                             // swell up, swell out
            out[i] = band * env * env * 0.9
        }
        normalize(&out)
        return out
    }

    static func normalize(_ samples: inout [Double]) {
        let peak = samples.reduce(0) { max($0, abs($1)) }
        guard peak > 0 else { return }
        let scale = masterPeak / peak
        for i in samples.indices { samples[i] *= scale }
    }

    static func makeBuffer(_ samples: [Double], format: AVAudioFormat) -> AVAudioPCMBuffer? {
        guard !samples.isEmpty,
              let buffer = AVAudioPCMBuffer(pcmFormat: format,
                                            frameCapacity: AVAudioFrameCount(samples.count)),
              let channel = buffer.floatChannelData?[0] else { return nil }
        for i in samples.indices {
            channel[i] = Float(samples[i])
        }
        buffer.frameLength = AVAudioFrameCount(samples.count)
        return buffer
    }
}
