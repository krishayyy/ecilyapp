// BudgetCityEpisodeView.swift
// ecily — Cinematic episode host for all 7 Budget City games.
// Briefing → Game → Consequence → Complete. Every game lives here.

import SwiftUI

private enum EpisodePhase: Equatable {
    case briefing
    case game
    case consequence(Bool)
    case complete
}

struct BudgetCityEpisodeView: View {
    let episode: BudgetEpisode
    let personalizedContent: GroqService.PersonalizedEpisodeContent?
    let user: EcilyUser?
    let cash: Double
    let savings: Double
    @ObservedObject var memory: BudgetCityMemory
    var onComplete: (Int, Int, Bool, Double) -> Void
    var onDecision: ((Bool, Double) -> Void)? = nil

    @Environment(\.dismiss)     private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var phase: EpisodePhase = .briefing
    @State private var briefVisible  = false
    @State private var startVisible  = false
    @State private var resultVisible = false
    @State private var doneVisible   = false
    @State private var resolvedOk: Bool = false
    @State private var resolvedQuality: Double = 1.0
    @State private var gameAttempt: Int = 0
    @State private var pendingMoment: BudgetMomentDraft? = nil
    @State private var resolvedBillAmount: Double = 0
    @State private var ctaUnlocked = false
    @State private var ctaCountdown = 3
    @State private var showExitConfirm = false

    private var accent: Color        { episode.accentColor }
    private var isDark: Bool         { colorScheme == .dark }
    private var tp: Color            { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var ts: Color            { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }
    private var cardFill: Color      { isDark ? Color.white.opacity(0.07) : Color.white.opacity(0.90) }
    private var cardStroke: Color    { EcilyDesign.Colors.adaptiveBorder(colorScheme) }
    private var xp: Int    { episode.xpReward  }
    private var coins: Int { episode.coinReward }

    var body: some View {
        ZStack {
            bg
            ZStack {
                switch phase {
                case .briefing:
                    briefingView
                        .transition(.asymmetric(
                            insertion: .opacity,
                            removal: .opacity.combined(with: .offset(y: -20))))
                case .game:
                    gameView
                        .id(gameAttempt)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(y: 28)),
                            removal: .opacity))
                case .consequence(let ok):
                    consequenceView(ok)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(y: 18)),
                            removal: .opacity))
                case .complete:
                    completeView
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(y: 18)),
                            removal: .opacity))
                }
            }
            .animation(.spring(response: 0.45, dampingFraction: 0.82), value: phase)

            // Dismiss — always on top
            VStack {
                HStack {
                    Button {
                        if phase == .game || (phase == .consequence(true) || phase == .consequence(false)) {
                            showExitConfirm = true
                        } else {
                            dismiss()
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(tp.opacity(0.50))
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(isDark
                                ? Color.white.opacity(0.10)
                                : Color.black.opacity(0.08)))
                    }
                    .buttonStyle(PressableButtonStyle())
                    .padding(.leading, 20).padding(.top, 60)
                    Spacer()

                    // Reward reminder pill — visible during gameplay
                    if phase == .game {
                        HStack(spacing: 10) {
                            HStack(spacing: 4) {
                                Image(systemName: "bolt.fill")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(EcilyDesign.Colors.xpBlue)
                                Text("+\(xp)")
                                    .font(.system(size: 12, weight: .black, design: .monospaced))
                                    .foregroundStyle(EcilyDesign.Colors.xpBlue)
                            }
                            HStack(spacing: 4) {
                                Image(systemName: "circle.hexagongrid.fill")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(EcilyDesign.Colors.gold)
                                Text("+\(coins)")
                                    .font(.system(size: 12, weight: .black, design: .monospaced))
                                    .foregroundStyle(EcilyDesign.Colors.gold)
                            }
                        }
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(Capsule().fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                            .overlay(Capsule().stroke(accent.opacity(0.22), lineWidth: 1)))
                        .padding(.trailing, 20).padding(.top, 64)
                        .transition(.opacity.combined(with: .offset(x: 12)))
                    }
                }
                Spacer()
            }
            .confirmationDialog("Leave this episode?", isPresented: $showExitConfirm, titleVisibility: .visible) {
                Button("Leave — lose progress", role: .destructive) { dismiss() }
                Button("Keep playing", role: .cancel) {}
            } message: {
                Text("Your progress in this episode won't be saved.")
            }
        }
        .ignoresSafeArea()
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .onAppear {
            withAnimation(.spring(response: 0.42, dampingFraction: 0.82).delay(0.15)) { briefVisible = true }
            withAnimation(.spring(response: 0.42, dampingFraction: 0.82).delay(0.40)) { startVisible = true }
        }
    }

    // MARK: - Background

    private var bg: some View {
        ZStack {
            isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase
            RadialGradient(colors: [accent.opacity(isDark ? 0.25 : 0.11), .clear],
                           center: .topLeading, startRadius: 0, endRadius: 420)
            RadialGradient(colors: [accent.opacity(isDark ? 0.08 : 0.04), .clear],
                           center: .bottomTrailing, startRadius: 0, endRadius: 280)
        }.ignoresSafeArea()
    }

    // MARK: - Briefing

    private var briefingView: some View {
        VStack(spacing: 0) {
            Spacer()
            Image(systemName: episode.icon)
                .font(.system(size: 68, weight: .semibold))
                .foregroundStyle(accent).symbolRenderingMode(.hierarchical)
                .opacity(briefVisible ? 1 : 0).scaleEffect(briefVisible ? 1 : 0.82)
                .animation(.spring(response: 0.45, dampingFraction: 0.80), value: briefVisible)
                .padding(.bottom, 24)

            Text("CHAPTER \(episode.chapter)")
                .font(.system(size: 11, weight: .black, design: .rounded)).tracking(3.5)
                .foregroundStyle(accent.opacity(0.65))
                .opacity(briefVisible ? 1 : 0)
                .animation(.easeOut(duration: 0.28).delay(0.07), value: briefVisible)

            if let hook = personalizedContent?.opening {
                // Personalized hook IS the headline — front and center
                Text(hook)
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundStyle(tp).multilineTextAlignment(.center)
                    .padding(.horizontal, 28).padding(.top, 10)
                    .opacity(briefVisible ? 1 : 0).offset(y: briefVisible ? 0 : 12)
                    .animation(.spring(response: 0.45, dampingFraction: 0.80).delay(0.09), value: briefVisible)

                Text(episode.title)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(ts).multilineTextAlignment(.center)
                    .padding(.horizontal, 36).padding(.top, 8)
                    .opacity(briefVisible ? 1 : 0)
                    .animation(.easeOut(duration: 0.28).delay(0.14), value: briefVisible)
            } else {
                Text(episode.title)
                    .font(.system(size: 36, weight: .black, design: .rounded)).tracking(-0.5)
                    .foregroundStyle(tp).multilineTextAlignment(.center)
                    .padding(.horizontal, 32).padding(.top, 6)
                    .opacity(briefVisible ? 1 : 0).offset(y: briefVisible ? 0 : 12)
                    .animation(.spring(response: 0.45, dampingFraction: 0.80).delay(0.09), value: briefVisible)
            }

            VStack(spacing: 3) {
                Text("WHAT YOU'LL LEARN")
                    .font(.system(size: 9, weight: .black, design: .rounded)).tracking(2.0)
                    .foregroundStyle(ts.opacity(0.45))
                Text(episode.lessonName.uppercased())
                    .font(.system(size: 12, weight: .semibold, design: .rounded)).tracking(2.2)
                    .foregroundStyle(accent.opacity(0.65))
            }
            .padding(.top, 8)
            .opacity(briefVisible ? 1 : 0)
            .animation(.easeOut(duration: 0.28).delay(0.15), value: briefVisible)

            Spacer().frame(height: 28)
            HStack(spacing: 20) {
                chip("+\(xp)", "XP", "bolt.fill", EcilyDesign.Colors.xpBlue)
                chip("+\(coins)", "COINS", "circle.hexagongrid.fill", EcilyDesign.Colors.gold)
            }
            .opacity(briefVisible ? 1 : 0)
            .animation(.easeOut(duration: 0.28).delay(0.22), value: briefVisible)

            if let echo = EchoEngine.briefingEcho(for: episode, memory: memory, savings: savings) {
                EchoCard(echo: echo)
                    .padding(.horizontal, 24).padding(.top, 24)
                    .opacity(briefVisible ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.82).delay(0.30), value: briefVisible)
            }

            Spacer()

            Button {
                phase = .game
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            } label: {
                Text("START")
                    .font(.system(size: 18, weight: .black, design: .rounded)).tracking(2.5)
                    .foregroundColor(.black)
                    .padding(.horizontal, 64).padding(.vertical, 18)
                    .background(Capsule().fill(accent)
                        .shadow(color: accent.opacity(0.38), radius: 18, y: 6))
            }
            .buttonStyle(PressableButtonStyle())
            .opacity(startVisible ? 1 : 0).scaleEffect(startVisible ? 1 : 0.92)
            .animation(.spring(response: 0.42, dampingFraction: 0.80), value: startVisible)
            .padding(.bottom, 60)
        }
    }

    private func chip(_ val: String, _ lbl: String, _ icon: String, _ col: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 13, weight: .bold)).foregroundStyle(col)
            Text(val).font(.system(size: 15, weight: .black, design: .monospaced)).foregroundStyle(col)
            Text(lbl).font(.system(size: 10, weight: .bold, design: .rounded)).tracking(1.5).foregroundStyle(col.opacity(0.65))
        }
        .padding(.horizontal, 14).padding(.vertical, 9)
        .background(Capsule().fill(col.opacity(0.12))
            .overlay(Capsule().strokeBorder(col.opacity(0.25), lineWidth: 1)))
    }

    // MARK: - Game Router

    @ViewBuilder private var gameView: some View {
        switch episode.id {
        case "bc_apartment":  WantsNeedsSwipeGame(accent: accent, startingBalance: cash, onResult: resolve)
        case "bc_bank":       ThreeJarsGame(accent: accent, onResult: resolve)
        case "bc_grocery":    CartBuilderGame(accent: accent, onResult: resolve)
        case "bc_jobcenter":  PaycheckRevealGame(accent: accent, user: user, storyWeeklyGross: 300, onResult: resolve)
        case "bc_coffeeshop": SubscriptionAuditGame(accent: accent, onResult: resolve, onMoment: { pendingMoment = $0 })
        case "bc_mall":       MallPullGame(accent: accent, onResult: resolve, onMoment: { pendingMoment = $0 })
        case "bc_hospital":   ShockAbsorberGame(accent: accent, savings: savings, cash: cash, onResult: resolve,
                                  onMoment: { m in pendingMoment = m; resolvedBillAmount = m.dollarsOnce })
        default:              EmptyView()
        }
    }

    // MARK: - Consequence

    @ViewBuilder
    private func consequenceView(_ ok: Bool) -> some View {
        let col = ok ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
        let headline = ok
            ? (personalizedContent?.correct ?? "Locked in.")
            : (personalizedContent?.wrong   ?? "Here's the lesson.")

        ZStack {
            if ok {
                RadialGradient(colors: [accent.opacity(isDark ? 0.25 : 0.12), .clear],
                               center: .top, startRadius: 0, endRadius: 440)
                    .opacity(resultVisible ? 1 : 0)
                    .animation(.easeOut(duration: 0.85).delay(0.20), value: resultVisible)
                    .ignoresSafeArea().allowsHitTesting(false)
            }
            VStack(spacing: 0) {
                Spacer()
                Image(systemName: ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 72)).foregroundStyle(col)
                    .opacity(resultVisible ? 1 : 0).scaleEffect(resultVisible ? 1 : 0.65)
                    .animation(.spring(response: 0.42, dampingFraction: 0.78), value: resultVisible)
                    .padding(.bottom, 24)

                Text(headline)
                    .font(.system(size: ok ? 36 : 30, weight: .black, design: .rounded))
                    .foregroundStyle(ok ? col : tp).tracking(ok ? 0.8 : 0.2)
                    .multilineTextAlignment(.center).padding(.horizontal, 32)
                    .opacity(resultVisible ? 1 : 0).offset(y: resultVisible ? 0 : 14)
                    .animation(.spring(response: 0.45, dampingFraction: 0.80).delay(0.10), value: resultVisible)

                Text(ok ? episode.lessonCorrect : episode.lessonIncorrect)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(ok ? EcilyDesign.Colors.wallStreetGreen.opacity(0.85) : ts)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36).padding(.top, 12)
                    .opacity(resultVisible ? 1 : 0).offset(y: resultVisible ? 0 : 6)
                    .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.18), value: resultVisible)

                Group {
                    if ok {
                        Text("+\(xp) XP")
                            .font(.system(size: 22, weight: .black, design: .monospaced))
                            .foregroundStyle(EcilyDesign.Colors.xpBlue)
                    } else {
                        Text("+\(xp / 4) XP for trying")
                            .font(.system(size: 14, weight: .semibold, design: .monospaced))
                            .foregroundStyle(tp.opacity(0.32))
                    }
                }
                .padding(.top, 18)
                .opacity(resultVisible ? 1 : 0)
                .animation(.easeOut(duration: 0.28).delay(0.26), value: resultVisible)

                // Cash consequence — shows what this choice costs/earns
                if expectedCashDelta != 0 {
                    let deltaColor: Color = expectedCashDelta > 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
                    let deltaSign = expectedCashDelta > 0 ? "+" : ""
                    HStack(spacing: 5) {
                        Image(systemName: "dollarsign.circle.fill")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(deltaColor)
                        Text("\(deltaSign)\(EcilyFormat.currency(expectedCashDelta)) cash")
                            .font(.system(size: 13, weight: .black, design: .monospaced))
                            .foregroundStyle(deltaColor)
                        if expectedSavingsDelta != 0 {
                            Text("·")
                                .foregroundStyle(deltaColor.opacity(0.40))
                            let savingsSign = expectedSavingsDelta > 0 ? "+" : ""
                            Text("\(savingsSign)\(EcilyFormat.currency(expectedSavingsDelta)) savings")
                                .font(.system(size: 13, weight: .black, design: .monospaced))
                                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        }
                    }
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(Capsule().fill(deltaColor.opacity(isDark ? 0.12 : 0.07))
                        .overlay(Capsule().stroke(deltaColor.opacity(0.28), lineWidth: 1)))
                    .padding(.top, 10)
                    .opacity(resultVisible ? 1 : 0)
                    .animation(.spring(response: 0.42, dampingFraction: 0.82).delay(0.38), value: resultVisible)
                }

                // The reckoning — the ER calls back the choices that led here, by name.
                if episode.id == "bc_hospital" {
                    let derivedBill = resolvedBillAmount > 0
                        ? resolvedBillAmount
                        : (resolvedQuality > 0 ? savings / resolvedQuality : max(savings + 1, 450))
                    if let echo = EchoEngine.emergencyEcho(savings: savings, bill: derivedBill, memory: memory) {
                        EchoCard(echo: echo, eyebrow: "THIS IS WHY")
                            .padding(.horizontal, 28).padding(.top, 18)
                            .opacity(resultVisible ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.82).delay(0.50), value: resultVisible)
                    }
                }

                Spacer()
                let finished = ok || !episode.allowsRetry
                let ctaLabel: String = finished ? "MISSION COMPLETE" : "TRY AGAIN"
                let ctaReady = ok || ctaUnlocked
                VStack(spacing: 10) {
                    if !ok && !ctaUnlocked {
                        Text("Read the lesson — unlocks in \(ctaCountdown)s")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(ts.opacity(0.55))
                            .transition(.opacity)
                    }
                    Button {
                        if finished { goComplete() }
                        else { resultVisible = false; gameAttempt += 1; phase = .game }
                    } label: {
                        Text(ctaLabel)
                            .font(.system(size: 16, weight: .black, design: .rounded)).tracking(2.0)
                            .foregroundColor(finished ? .black : tp)
                            .padding(.horizontal, 40).padding(.vertical, 18)
                            .background(Capsule()
                                .fill(finished ? accent : cardFill)
                                .overlay(Capsule().strokeBorder(finished ? .clear : cardStroke, lineWidth: 1))
                                .shadow(color: finished ? accent.opacity(0.40) : .clear, radius: 20, y: 6))
                    }
                    .buttonStyle(PressableButtonStyle())
                    .disabled(!ctaReady)
                    .opacity(ctaReady ? (resultVisible ? 1 : 0) : 0.38)
                    .animation(.spring(response: 0.35, dampingFraction: 0.80), value: ctaReady)
                    .animation(.easeOut(duration: 0.28).delay(0.38), value: resultVisible)
                }
                .padding(.bottom, 60)
            }
        }
        .onAppear {
            withAnimation { resultVisible = true }
            UINotificationFeedbackGenerator().notificationOccurred(ok ? .success : .error)
            if ok {
                ctaUnlocked = true
            } else {
                ctaUnlocked = false
                ctaCountdown = 3
                Task { @MainActor in
                    for remaining in stride(from: 2, through: 0, by: -1) {
                        try? await Task.sleep(for: .milliseconds(1000))
                        withAnimation { ctaCountdown = remaining }
                    }
                    try? await Task.sleep(for: .milliseconds(1000))
                    withAnimation { ctaUnlocked = true }
                }
            }
        }
    }

    // MARK: - Complete

    private var completeView: some View {
        VStack(spacing: 0) {
            Spacer()

            Image(systemName: "trophy.fill")
                .font(.system(size: 64)).foregroundStyle(EcilyDesign.Colors.gold)
                .opacity(doneVisible ? 1 : 0).scaleEffect(doneVisible ? 1 : 0.78)
                .animation(.spring(response: 0.52, dampingFraction: 0.76), value: doneVisible)

            VStack(spacing: 6) {
                Text("MISSION COMPLETE")
                    .font(.system(size: 32, weight: .black, design: .rounded)).tracking(2.5)
                    .foregroundStyle(tp)
                Text(episode.lessonName.uppercased())
                    .font(.system(size: 12, weight: .bold, design: .rounded)).tracking(2.5)
                    .foregroundStyle(accent.opacity(0.75))
            }
            .padding(.top, 20)
            .opacity(doneVisible ? 1 : 0).offset(y: doneVisible ? 0 : 14)
            .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.20), value: doneVisible)

            // XP + coins earned recap
            HStack(spacing: 16) {
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(EcilyDesign.Colors.xpBlue)
                    Text("+\(xp) XP")
                        .font(.system(size: 18, weight: .black, design: .monospaced))
                        .foregroundStyle(EcilyDesign.Colors.xpBlue)
                }
                .padding(.horizontal, 14).padding(.vertical, 9)
                .background(Capsule().fill(EcilyDesign.Colors.xpBlue.opacity(isDark ? 0.12 : 0.08))
                    .overlay(Capsule().stroke(EcilyDesign.Colors.xpBlue.opacity(0.25), lineWidth: 1)))

                HStack(spacing: 6) {
                    Image(systemName: "circle.hexagongrid.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(EcilyDesign.Colors.gold)
                    Text("+\(coins)")
                        .font(.system(size: 18, weight: .black, design: .monospaced))
                        .foregroundStyle(EcilyDesign.Colors.gold)
                }
                .padding(.horizontal, 14).padding(.vertical, 9)
                .background(Capsule().fill(EcilyDesign.Colors.gold.opacity(isDark ? 0.12 : 0.08))
                    .overlay(Capsule().stroke(EcilyDesign.Colors.gold.opacity(0.25), lineWidth: 1)))
            }
            .padding(.top, 20)
            .opacity(doneVisible ? 1 : 0)
            .animation(.spring(response: 0.42, dampingFraction: 0.82).delay(0.40), value: doneVisible)

            // Cliffhanger — appears last, gives it room to land
            if let cliff = personalizedContent?.cliffhanger {
                Text(cliff)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(ts).multilineTextAlignment(.center).padding(.horizontal, 36)
                    .padding(.top, 28)
                    .opacity(doneVisible ? 1 : 0)
                    .animation(.easeOut(duration: 0.35).delay(0.65), value: doneVisible)
            }

            // Real-world transfer prompt — bridges the game to actual behavior
            if let prompt = realWorldPrompt(for: episode) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "arrow.turn.down.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(accent.opacity(0.80))
                        .padding(.top, 2)
                    Text(prompt)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(ts)
                        .multilineTextAlignment(.leading)
                        .lineSpacing(3)
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(accent.opacity(isDark ? 0.10 : 0.07))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(accent.opacity(0.22), lineWidth: 1))
                )
                .padding(.horizontal, 28)
                .padding(.top, 20)
                .opacity(doneVisible ? 1 : 0)
                .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.85), value: doneVisible)
            }

            Spacer()

            Button { dismiss() } label: {
                HStack(spacing: 10) {
                    Text("CONTINUE")
                        .font(.system(size: 16, weight: .black, design: .rounded)).tracking(2.5)
                    Image(systemName: "arrow.right.circle.fill").font(.system(size: 18, weight: .bold))
                }
                .foregroundColor(.black)
                .padding(.horizontal, 52).padding(.vertical, 18)
                .background(Capsule().fill(accent)
                    .shadow(color: accent.opacity(0.38), radius: 18, y: 6))
            }
            .buttonStyle(PressableButtonStyle())
            .opacity(doneVisible ? 1 : 0)
            .animation(.easeOut(duration: 0.30).delay(1.0), value: doneVisible)
            .padding(.bottom, 60)
        }
        .onAppear { withAnimation { doneVisible = true } }
    }

    // MARK: - Transitions

    private var expectedCashDelta: Double {
        // Same defensive clamp as expectedSavingsDelta below.
        let q = min(1.0, max(0.0, resolvedQuality))
        if resolvedOk {
            return episode.cashWrong + (episode.cashCorrect - episode.cashWrong) * q
        } else {
            return episode.cashWrong
        }
    }

    private var expectedSavingsDelta: Double {
        // Games report quality 0...1, but clamp defensively — an out-of-range
        // value would extrapolate the interpolation past the designed deltas.
        let q = min(1.0, max(0.0, resolvedQuality))
        if resolvedOk {
            return episode.savingsWrong + (episode.savingsCorrect - episode.savingsWrong) * q
        } else {
            return episode.savingsWrong
        }
    }

    private func resolve(_ ok: Bool, _ quality: Double = 1.0) {
        resolvedOk = ok
        resolvedQuality = quality
        let draft = pendingMoment ?? synthesizedMoment(ok: ok, quality: quality)
        memory.record(draft, episode: episode, correct: ok, quality: quality)
        pendingMoment = nil
        onDecision?(ok, quality)
        phase = .consequence(ok)
    }

    // Games that don't emit a rich draft still leave a mark — synthesize one
    // from the episode identity so later chapters can call it back.
    private func synthesizedMoment(ok: Bool, quality: Double) -> BudgetMomentDraft {
        switch episode.id {
        case "bc_apartment":
            return BudgetMomentDraft(tag: .needsSorted,
                headline: ok ? "You covered the needs first" : "Wants crept in before rent")
        case "bc_bank":
            return BudgetMomentDraft(tag: .savedRate,
                headline: "You paid yourself first",
                detail: "\(Int(quality * 100))% of every check")
        case "bc_grocery":
            return ok
                ? BudgetMomentDraft(tag: .frugal, headline: "You stretched the grocery run to Friday")
                : BudgetMomentDraft(tag: .overspent, headline: "The grocery run got away from you")
        case "bc_jobcenter":
            return BudgetMomentDraft(tag: .paycheckSeen,
                headline: "You saw what the paycheck actually hands you")
        case "bc_hospital":
            return BudgetMomentDraft(tag: .emergency,
                headline: ok ? "Your buffer absorbed the emergency" : "The emergency hit with no cushion")
        default:
            return BudgetMomentDraft(tag: ok ? .needsSorted : .overspent,
                headline: episode.lessonName)
        }
    }

    private func goComplete() {
        onComplete(xp, coins, resolvedOk, resolvedQuality)
        phase = .complete
    }

    private func realWorldPrompt(for ep: BudgetEpisode) -> String? {
        switch ep.id {
        case "bc_apartment":  return "Now: list your own needs vs. wants this week. What's one want you could cut?"
        case "bc_bank":       return "Now: set up a $10 automatic transfer to savings — even $10/week is $520/year."
        case "bc_grocery":    return "Now: plan 3 meals before your next grocery run. It cuts impulse spending 40%."
        case "bc_jobcenter":  return "Now: find your last paystub. Is your net what you expected? Check every deduction."
        case "bc_coffeeshop": return "Now: open your bank app and count how many recurring charges hit last month."
        case "bc_mall":       return "Now: think of one thing you almost bought recently. Where would that money be today?"
        case "bc_hospital":   return "Now: check your savings account balance. Could you cover a $400 emergency right now?"
        default:              return nil
        }
    }
}
