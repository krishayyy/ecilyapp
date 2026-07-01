//
//  OpalOnboardingView.swift
//  ecily
//
//  The onboarding is a conversation. You press and hold to plant a seed; it grows
//  in the world behind you as you answer; your name lands in gold; each answer gets
//  a real reaction. Then, before any sign-in, you SEE your plan, so creating an
//  account just saves something you already built.
//
//  Honest by design: no fake numbers, no flattery, no shame. One disarming truth up
//  front, real reactions, and a plan you can see. Premium type, full haptics + sound.
//

import SwiftUI
import UIKit
import FirebaseAuth

struct OpalOnboardingView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var groq: GroqService
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    private let accent = EcilyDesign.Colors.gold
    private let warmGrey = Color(red: 0.80, green: 0.76, blue: 0.70)   // warm body grey, never pure grey

    enum Beat: Int, CaseIterable { case intro, name, welcome, motivation, age, situation, learn, plan, reveal, signIn }

    var debugStartBeat: Int = 0
    init(debugStartBeat: Int = 0) {
        self.debugStartBeat = debugStartBeat
        if debugStartBeat > 0 {
            _beat = State(initialValue: Beat(rawValue: min(debugStartBeat, Beat.allCases.count - 1)) ?? .intro)
            _name = State(initialValue: "Krishay")
            _ageText = State(initialValue: "16")
            _motivation = State(initialValue: "grow")
            _situation = State(initialValue: "allowanceGifts")
            let dbgArgs = ProcessInfo.processInfo.arguments
            let dbgTopic = dbgArgs.firstIndex(of: "-onb-topic").flatMap { i in i + 1 < dbgArgs.count ? dbgArgs[i + 1] : nil } ?? "investing"
            _learnPick = State(initialValue: dbgTopic)
        }
    }

    @State private var beat: Beat = .intro
    @State private var name = ""
    @State private var ageText = ""
    @State private var motivation: String? = nil
    @State private var situation: String? = nil
    @State private var learnPick: String? = nil
    @State private var appeared = false
    @State private var nameLit = false
    @State private var nameScale: CGFloat = 0.92
    @State private var nameGlow: CGFloat = 0
    @State private var isLoadingApple = false
    @State private var isLoadingGoogle = false
    @State private var errorMsg: String? = nil
    @State private var rewardPulse: CGFloat = 0     // the seed's warm bloom, fired on every answer
    @State private var mirrorStep = 0               // staggered reveal of the Mirror lines
    @State private var revealReady = false          // delays the verdict CTA so the line lands alone
    @State private var seedStage: GrowthKeyframe = .planted   // grown live ON the verdict, not during the transition
    @FocusState private var fieldFocused: Bool

    // MARK: choices (aspirational, never goofy)
    private let motivations: [(String, String)] = [
        ("control",    "Be in control of my money"),
        ("grow",       "Grow what I have"),
        ("understand", "Actually understand money"),
        ("wealth",     "Build real wealth, early"),
    ]
    private let situations: [(String, String)] = [
        ("noIncomeYet",    "No income yet"),
        ("allowanceGifts", "Allowance & gifts"),
        ("partTimeJob",    "A part-time job"),
        ("fullTimeJob",    "Full-time income"),
    ]
    private let topics: [(id: String, label: String, goal: FinancialGoal)] = [
        ("saving",    "Saving",        .buildSavings),
        ("investing", "Investing",     .startInvesting),
        ("budgeting", "Budgeting",     .budgeting),
        ("credit",    "Building credit",.buildCredit),
        ("debt",      "Killing debt",  .killDebt),
    ]

    private var firstName: String {
        name.trimmingCharacters(in: .whitespaces).split(separator: " ").first.map(String.init) ?? name
    }
    private var age: Int { Int(ageText) ?? 0 }

    /// The answer bloom flares wider for expansive goals, tighter for disciplined ones.
    private var bloomSpread: CGFloat {
        switch learnPick {
        case "investing":       return 1.3
        case "saving", "debt":  return 0.85
        default:                return 1.0
        }
    }


    /// The seed's resting stage for a beat. The growth itself is TRIGGERED on the verdict screen
    /// (after the line lands), not during the beat transition, so the payoff isn't spent on a crossfade.
    private func seedStageFor(_ b: Beat) -> GrowthKeyframe {
        (b == .reveal || b == .signIn) ? .sprout : .planted
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            GrowthBackgroundView(stage: seedStage, rewardPulse: rewardPulse, bloomSpread: bloomSpread,
                                 nameTag: "")   // bloom stays gold, the per-topic tint read cheap

            VStack(spacing: 18) {
                Spacer()
                conversation
                liveInput                           // typed value (name echo / age circles), rides in the centered flow, always above the keyboard
                if beat == .intro { holdToPlant.padding(.top, 8) }
                choicesInline                       // options live in the full-height flow, not the bottom inset (so all 5 fit)
                Spacer()
            }
            .padding(.horizontal, 28)
            .frame(maxWidth: .infinity)
        }
        .preferredColorScheme(.dark)
        // keyboard-safe: the input rides ABOVE the keyboard, never covered
        .safeAreaInset(edge: .bottom) {
            if beat != .intro {
                input
                    .padding(.horizontal, 28)
                    .padding(.bottom, 10)
            }
        }
        .onAppear {
            seedStage = seedStageFor(beat)
            withAnimation(.easeOut(duration: 0.6)) { appeared = true }
            if ProcessInfo.processInfo.arguments.contains("-onbAutoplay") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { autoplayTick(beat.rawValue + 1) }
            }
        }
        .onChange(of: beat) { _, newBeat in
            errorMsg = nil
            Haptics.soft()
            EcilySound.play(.water)        // a soft "growth" tone on every step
            if newBeat == .reveal {
                seedStage = .planted        // the verdict lands on the dormant seed first...
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.25) { pulseReward(0.4); Haptics.soft() }   // a breath of light gathers at the seed
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.65) {
                    withAnimation(.spring(response: 1.15, dampingFraction: 0.7)) { seedStage = .sprout }   // ...THEN it grows: organic ease, gentle overshoot-and-settle
                    pulseReward(0.9); Haptics.success(); EcilySound.play(.star2)
                }
            } else {
                seedStage = seedStageFor(newBeat)
            }
        }
    }

    // MARK: - Conversation (reaction line dims above, prompt lands crisp below)

    @ViewBuilder private var conversation: some View {
        VStack(spacing: 16) {
            if let lead = leadLine {
                Text(lead)
                    .font(dt(17, .regular, .rounded))
                    .foregroundColor(.white.opacity(0.46))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 46, alignment: .bottom)   // reserve 2 lines so the heading baseline never drifts between questions
                    .transition(.opacity)
                    .id("lead-\(beat.rawValue)")
            }
            prompt
                .id("prompt-\(beat.rawValue)")
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(y: 18)).combined(with: .scale(scale: 0.97, anchor: .center)),
                    removal: .opacity.combined(with: .offset(y: -10))))
        }
        .frame(maxWidth: .infinity)
        .animation(.spring(response: 0.58, dampingFraction: 0.9), value: beat)
    }

    private var leadLine: String? {
        switch beat {
        case .intro:      return nil
        case .name:       return "Right now, this is you. A seed."
        case .welcome:    return nil
        case .motivation: return "Be honest."
        case .age:        return motivationReaction
        case .situation:  return ageReaction(age)
        case .learn:      return situationReaction
        case .plan:       return nil
        case .reveal:     return nil
        case .signIn:     return nil
        }
    }

    // Reactions react to the CHOICE, not the tap. No "good answer", no gold stars.
    private var motivationReaction: String {
        switch motivation {
        case "control":    return "Control. Everything else gets easier once you have it."
        case "grow":       return "Money that just sits there slowly shrinks."
        case "understand": return "Underrated. Most adults still just wing it."
        case "wealth":     return "Then let's actually build it."
        default:           return "Got it. Let's make it make sense."
        }
    }
    /// Reaction to the age they typed. A different truth per stage, never flattery, never "late".
    private func ageReaction(_ a: Int) -> String {
        switch a {
        case 1...17:  return "Young enough that this just becomes normal for you."
        case 18...22: return "Right when your own money starts coming in."
        case 23...29: return "Still early. The habits stick fastest about now."
        case 30...:   return "Plenty of runway ahead. Let's use it."
        default:      return "Alright. Let's get into it."
        }
    }
    private var situationReaction: String {
        switch situation {
        case "noIncomeYet":    return "No income yet means zero pressure to get it right."
        case "allowanceGifts": return "Even allowance money is enough to build the habit."
        case "partTimeJob":    return "A paycheck changes how this works. Let's use it."
        case "fullTimeJob":    return "Real income. The stakes are real now too."
        default:               return "Alright. Now we know where to start."
        }
    }
    private var learnReaction: String {
        switch learnPick {
        case "saving":    return "Saving first. Everything else stacks on top."
        case "investing": return "Investing. Where your money starts working for you."
        case "budgeting": return "Budgeting. Boring name, quietly runs everything."
        case "credit":    return "Credit quietly decides a lot of your future."
        case "debt":      return "Killing debt is the best guaranteed win there is."
        default:          return "We'll start you there."
        }
    }

    private var topicLabel: String { topics.first { $0.id == learnPick }?.label ?? "your money" }

    @ViewBuilder private var prompt: some View {
        switch beat {
        case .intro:
            promptText("Everything big\nstarts this small.")
        case .name:
            promptText("What's your name?")
        case .welcome:
            welcomePrompt
        case .motivation: promptText("What do you want\nfrom your money?")
        case .age:        promptText("How old are you?")
        case .situation:  promptText("Where's your money\ncoming from?")
        case .learn:      promptText("What should we\nteach you first?")
        case .plan:       mirrorRead
        case .reveal:     mirrorVerdict
        case .signIn:     promptText("Save your plan\nso it's here tomorrow.")
        }
    }

    private func promptText(_ s: String) -> some View {
        Text(s)
            .font(dt(34, .semibold))   // scales with Dynamic Type (capped 1.6x)
            .tracking(-0.9)
            .foregroundColor(.white)
            .lineSpacing(4)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .shadow(color: .black.opacity(0.35), radius: 18, y: 6)   // depth so type floats off the world
    }

    /// The name lands as a real moment, scales in, lights gold, blooms a glow.
    private var welcomePrompt: some View {
        let n = firstName.isEmpty ? "friend" : firstName
        return VStack(spacing: 4) {
            Text("Welcome,")
                .font(dt(25, .medium))
                .tracking(-0.2)
                .foregroundColor(.white.opacity(0.9))
            Text(n)
                .font(dt(54, .heavy))
                .tracking(-1.2)
                .foregroundColor(nameLit ? accent : .white)
                .scaleEffect(nameScale)
                .shadow(color: accent.opacity(nameGlow * 0.6), radius: 28)
                .shadow(color: accent.opacity(nameGlow * 0.35), radius: 9)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .onAppear { revealName() }
    }

    private func revealName() {
        nameLit = false; nameScale = 0.9; nameGlow = 0
        if reduceMotion { nameLit = true; nameScale = 1; nameGlow = 0.4; return }
        withAnimation(.spring(response: 0.58, dampingFraction: 0.76).delay(0.18)) { nameScale = 1.0 }
        withAnimation(.easeOut(duration: 0.5).delay(0.22)) { nameLit = true }
        withAnimation(.easeOut(duration: 0.35).delay(0.18)) { nameGlow = 1.0 }
        withAnimation(.easeInOut(duration: 1.0).delay(0.55)) { nameGlow = 0.42 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) { Haptics.success(); EcilySound.play(.star2) }
    }

    // MARK: - Hold to plant (the seed is yours, you press it into the soil)

    @ViewBuilder private var holdToPlant: some View {
        HoldToPlantControl(accent: accent) {
            Haptics.heavy()
            EcilySound.play(.plant)
            go(.name)
        }
    }

    // Options for the three multiple-choice beats, rendered in the centered flow (full height → no clipping).
    @ViewBuilder private var choicesInline: some View {
        switch beat {
        case .motivation: choices(motivations, selected: motivation) { motivation = $0; commit(.age) }
        case .situation:  choices(situations, selected: situation) { situation = $0; commit(.learn) }
        case .learn:      choices(topics.map { ($0.0, $0.1) }, selected: learnPick) { learnPick = $0; commit(.plan) }
        default:          EmptyView()
        }
    }

    // MARK: - Input per beat (lives in the keyboard-safe bottom inset)

    @ViewBuilder private var input: some View {
        switch beat {
        case .intro:
            EmptyView()
        case .name:
            EmptyView()                             // name echo + Continue render in liveInput (centered, above keyboard)
        case .welcome:
            cta("Let's grow") { commit(.motivation) }
        case .motivation:
            EmptyView()                             // options render in choicesInline (full-height flow)
        case .age:
            EmptyView()                             // two-circle age entry renders in liveInput (centered, above keyboard)
        case .situation, .learn:
            EmptyView()                             // options render in choicesInline (full-height flow)
        case .plan:
            cta("Go on") { commit(.reveal) }
        case .reveal:
            cta("Plant it") { commit(.signIn) }
                .opacity(revealReady ? 1 : 0)
                .animation(.easeOut(duration: 0.5), value: revealReady)
        case .signIn:
            signInArea
        }
    }

    // MARK: - Live input (visible in the centered flow, ALWAYS above the keyboard)

    /// What the user is typing, shown where they can actually see it. The old bottom-inset
    /// fields sat *under* the keyboard, so the typed value was invisible and Continue was
    /// out of reach. These ride in the centered conversation flow instead.
    @ViewBuilder private var liveInput: some View {
        switch beat {
        case .name: nameEcho
        case .age:  ageDigits
        default:    EmptyView()
        }
    }

    /// Name: the typed text shown big and plain, with a Continue that's never hidden.
    private var nameEcho: some View {
        VStack(spacing: 16) {
            ZStack {
                // invisible capture field, owns the keyboard, drives the visible echo
                TextField("", text: $name)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.next)
                    .focused($fieldFocused)
                    .frame(width: 1, height: 1)
                    .opacity(0.01)
                    .onSubmit { if !firstName.isEmpty { fieldFocused = false; commit(.welcome) } }

                Text(name.isEmpty ? "Type your name" : name)
                    .font(dt(28, .semibold, .rounded))
                    .foregroundColor(name.isEmpty ? .white.opacity(0.32) : .white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16).padding(.horizontal, 22)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(EcilyDesign.glass(.ultraThinMaterial, solid: EcilyDesign.Colors.surface2, reduceTransparency: reduceTransparency))
                            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(fieldFocused ? accent.opacity(0.7) : .white.opacity(0.12),
                                        lineWidth: fieldFocused ? 1.5 : 1)))
            }
            cta("Continue", enabled: !firstName.isEmpty) { fieldFocused = false; commit(.welcome) }
        }
        .contentShape(Rectangle())
        .onTapGesture { fieldFocused = true }
        .onAppear { focusSoon() }
    }

    /// Age: two circles that fill as you type. Two digits in (every valid age is 13–99) → it advances itself.
    private var ageDigits: some View {
        VStack(spacing: 16) {
            HStack(spacing: 18) {
                ForEach(0..<2, id: \.self) { ageCircle(at: $0) }
            }
            // invisible capture field, owns the number pad, drives the circles
            TextField("", text: $ageText)
                .keyboardType(.numberPad)
                .focused($fieldFocused)
                .frame(width: 1, height: 1)
                .opacity(0.01)
                .onChange(of: ageText) { _, v in handleAgeInput(v) }

            if let err = errorMsg {
                Text(err)
                    .font(dt(13, .semibold, .rounded))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .transition(.opacity)
            }
            cta("Continue", enabled: age >= 13 && age <= 99) { fieldFocused = false; commit(.situation) }
        }
        .contentShape(Rectangle())
        .onTapGesture { fieldFocused = true }
        .onAppear { focusSoon() }
    }

    private func ageCircle(at i: Int) -> some View {
        let chars = Array(ageText)
        let filled = i < chars.count
        let ch = filled ? String(chars[i]) : ""
        return ZStack {
            Circle()
                .fill(EcilyDesign.glass(.ultraThinMaterial, solid: EcilyDesign.Colors.surface2, reduceTransparency: reduceTransparency))
                .overlay(Circle().stroke(filled ? accent.opacity(0.85) : .white.opacity(0.18),
                                         lineWidth: filled ? 2 : 1.5))
                .shadow(color: filled ? accent.opacity(0.28) : .clear, radius: 12)
            Text(ch)
                .font(dt(34, .bold, .rounded))
                .foregroundColor(.white)
        }
        .frame(width: 76, height: 76)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: ageText)
    }

    /// Digits only, max two. On the second digit: valid → close the keyboard so they can see it
    /// and tap Continue; invalid → keep the keyboard up, clear, and say why. No auto-advance.
    private func handleAgeInput(_ raw: String) {
        let digits = String(raw.filter(\.isNumber).prefix(2))
        if digits != ageText { ageText = digits; return }   // normalize first; this re-enters once with clean digits
        Haptics.soft()
        guard digits.count == 2 else { errorMsg = nil; return }
        let a = Int(digits) ?? 0
        if a >= 13 && a <= 99 {
            errorMsg = nil
            fieldFocused = false                              // keyboard slides away; the two circles + Continue stay
        } else {
            withAnimation(.easeOut(duration: 0.2)) { errorMsg = "Enter an age between 13 and 99" }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { if ageText.count == 2 { ageText = "" } }
        }
    }

    @ViewBuilder private var signInArea: some View {
        VStack(spacing: 12) {
            if let err = errorMsg {
                Text(err)
                    .font(dt(13, .semibold, .rounded))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .multilineTextAlignment(.center)
                    .transition(.opacity)
            }
            AuthButtonStack(isLoadingApple: isLoadingApple, isLoadingGoogle: isLoadingGoogle,
                            onApple: { complete(.apple) }, onGoogle: { complete(.google) })
            LegalLinksText()
            Button { Haptics.soft(); EcilySound.play(.tap); authVM.startGuestMode() } label: {
                Text("I'll explore first")
                    .font(dt(14, .semibold, .rounded))
                    .foregroundColor(.white.opacity(0.42))
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.top, 2)
        }
    }

    // MARK: - The climax (two beats: their plan reflected as FACT → then we credit that they started)

    /// The read: their own answers, as fact (it listened), then where we start them.
    /// No invented feelings, no presumed insecurity.
    private var mirrorRead: some View {
        VStack(spacing: 12) {
            mirrorLine("You're \(age), with \(situationPhrase),\nand you want to \(motivationShort).",
                       step: 1, size: 22, weight: .medium, color: warmGrey)
            mirrorLine("So we start you on \(topicLabel.lowercased()).",
                       step: 2, size: 28, weight: .semibold, color: accent)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .shadow(color: .black.opacity(0.55), radius: 14, y: 6)
        .onAppear { runMirrorReveal(2) }
    }

    /// The verdict, alone on a near-empty screen, the line they screenshot.
    private var mirrorVerdict: some View {
        Text("You started.\nMost people never do.")
            .font(dt(36, .bold))
            .tracking(-0.8)
            .lineSpacing(4)
            .foregroundColor(seedStage == .sprout ? Color(red: 1.0, green: 0.965, blue: 0.925) : .white)   // warmth touches the INK, not just the area around it
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .shadow(color: .black.opacity(0.6), radius: 20, y: 8)
            .shadow(color: accent.opacity(seedStage == .sprout ? 0.30 : 0), radius: 18)    // warm gold halo
            .shadow(color: accent.opacity(seedStage == .sprout ? 0.45 : 0), radius: 7)     // tight gold glow on the glyphs
            .scaleEffect((mirrorStep >= 1 ? 1.0 : 0.96) * (seedStage == .sprout ? 1.03 : 1.0))
            .opacity(mirrorStep >= 1 ? 1 : 0)
            .blur(radius: mirrorStep >= 1 ? 0 : 6)
            .animation(.spring(response: 0.55, dampingFraction: 0.6), value: seedStage)
            .onAppear {
                mirrorStep = 0; revealReady = false
                if reduceMotion { mirrorStep = 1; revealReady = true; return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    withAnimation(.spring(response: 0.7, dampingFraction: 0.82)) { mirrorStep = 1 }
                    pulseReward(1.0); Haptics.success(); EcilySound.play(.star2)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.7) {
                    withAnimation(.easeOut(duration: 0.5)) { revealReady = true }
                }
            }
    }

    private var motivationShort: String {
        switch motivation {
        case "control":    return "take control"
        case "grow":       return "grow what you have"
        case "understand": return "understand money"
        case "wealth":     return "build real wealth"
        default:           return "get this right"
        }
    }
    private var situationPhrase: String {
        switch situation {
        case "noIncomeYet":    return "no income yet"
        case "allowanceGifts": return "allowance money"
        case "partTimeJob":    return "a part-time paycheck"
        case "fullTimeJob":    return "full-time income"
        default:               return "where you are"
        }
    }

    private func mirrorLine(_ s: String, step: Int, size: CGFloat, weight: Font.Weight, color: Color) -> some View {
        Text(s)
            .font(dt(size, weight))
            .tracking(-0.3)
            .foregroundColor(color)
            .fixedSize(horizontal: false, vertical: true)
            .opacity(mirrorStep >= step ? 1 : 0)
            .offset(y: mirrorStep >= step ? 0 : 10)
            .blur(radius: mirrorStep >= step ? 0 : 4)
    }

    private func runMirrorReveal(_ n: Int) {
        mirrorStep = 0
        if reduceMotion { mirrorStep = n; return }
        for i in 0..<n {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3 + Double(i) * 0.95) {
                withAnimation(.easeOut(duration: 0.6)) { mirrorStep = i + 1 }
                if i == n - 1 { pulseReward(0.8); Haptics.soft() }
            }
        }
    }

    // MARK: - Reusable bits

    /// Dynamic Type, the cinematic-safe way: scales a fixed point size with the user's text setting
    /// but CAPS growth at 1.6x so a low-vision user gets bigger type without the seed/composition breaking.
    private func dt(_ size: CGFloat, _ weight: Font.Weight = .regular, _ design: Font.Design = .default) -> Font {
        Font.system(size: min(UIFontMetrics.default.scaledValue(for: size), size * 1.6), weight: weight, design: design)
    }

    private func choices(_ items: [(String, String)], selected: String?, _ pick: @escaping (String) -> Void) -> some View {
        VStack(spacing: 7) {
            ForEach(Array(items.enumerated()), id: \.element.0) { idx, item in
                let isSel = selected == item.0
                Button { Haptics.soft(); EcilySound.play(.tap); pick(item.0) } label: {
                    Text(item.1)
                        .font(dt(16, .semibold, .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)                 // tighter so all five options fit above the home indicator
                        .background(
                            // OPAQUE dark fill: the card no longer dissolves into the lit soil behind it
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                                .fill(isSel ? accent.opacity(0.22) : Color(red: 0.075, green: 0.07, blue: 0.085).opacity(0.94))
                                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous)
                                    .stroke(isSel ? accent.opacity(0.9) : .white.opacity(0.14), lineWidth: isSel ? 1.6 : 1)))
                }
                .buttonStyle(PressableButtonStyle())
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 8)
                .animation(.spring(response: 0.42, dampingFraction: 0.82).delay(Double(idx) * 0.05), value: appeared)
            }
        }
    }

    private func cta(_ title: String, enabled: Bool = true, _ action: @escaping () -> Void) -> some View {
        EcilyPrimaryCTA(title: title, accent: accent, isEnabled: enabled) { Haptics.medium(); EcilySound.play(.tap); action() }
    }

    private func focusSoon() { DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { fieldFocused = true } }
    private func go(_ next: Beat) { withAnimation(.spring(response: 0.5, dampingFraction: 0.86)) { beat = next } }
    private func commit(_ next: Beat) { pulseReward(); go(next) }

    /// DEBUG only: auto-advance through beats so the growth crossfades can be screen-recorded.
    /// Drives by explicit index (never reads stale `beat` from the async closure).
    private func autoplayTick(_ idx: Int) {
        guard let b = Beat(rawValue: idx) else { return }
        go(b)
        guard b != .signIn else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.8) { autoplayTick(idx + 1) }
    }

    /// Fire the world's warm micro-bloom. The plant visibly reacts every time they answer.
    private func pulseReward(_ peak: CGFloat = 0.7) {
        guard !reduceMotion else { return }
        withAnimation(.easeOut(duration: 0.26)) { rewardPulse = peak }
        withAnimation(.easeInOut(duration: 1.1).delay(0.26)) { rewardPulse = 0 }
    }

    // MARK: - Completion (sign-in creates the account + saves everything they told us)

    private enum Provider { case apple, google }

    private func complete(_ provider: Provider) {
        if provider == .apple { isLoadingApple = true } else { isLoadingGoogle = true }
        errorMsg = nil
        Task {
            do {
                if provider == .apple { try await authVM.signInWithApple() } else { try await authVM.signInWithGoogle() }
                if let uid = authVM.currentUser?.uid {
                    await userVM.loadUser(uid: uid)
                    if userVM.user == nil {
                        await userVM.createNewUser(uid: uid, name: firstName.isEmpty ? "Friend" : firstName,
                                                   email: authVM.currentUser?.email ?? "")
                    }
                    await saveOnboarding()
                }
                Haptics.success(); EcilySound.play(.lessonComplete)
            } catch {
                withAnimation(EcilyMotion.snap) { errorMsg = AuthViewModel.friendlyMessage(error) }
            }
            isLoadingApple = false; isLoadingGoogle = false
        }
    }

    private func saveOnboarding() async {
        let goals: [FinancialGoal] = topics.first(where: { $0.id == learnPick }).map { [$0.goal] } ?? []
        let sit = MoneySituation(rawValue: situation ?? "") ?? .noIncomeYet
        // Opal onboarding never asks for a state, so keep whatever the user record
        // already holds instead of silently forcing everyone to California.
        let state = userVM.user?.state ?? EcilyUser.newUser(uid: "", name: "", email: "").state
        var handle = firstName.lowercased().filter { $0.isLetter || $0.isNumber }
        if handle.isEmpty { handle = "friend" }
        // The handle index is unique, so a taken handle makes updateOnboarding
        // return false and onboarding would never complete. Retry with a fresh
        // suffix until one lands (same collision strategy: suffix + retry).
        for attempt in 0..<6 {
            let candidate = handle + String(Int.random(in: 100...9999))
            let saved = await userVM.updateOnboarding(
                age: max(13, min(age, 99)), state: state, situation: sit, goals: goals,
                style: .normal, scheme: .dark, birthday: nil, username: candidate)
            if saved { break }
            // Last attempt failed, finish onboarding without forcing a username
            // rather than trapping the user on the sign-in screen forever.
            if attempt == 5 {
                _ = await userVM.updateOnboarding(
                    age: max(13, min(age, 99)), state: state, situation: sit, goals: goals,
                    style: .normal, scheme: .dark, birthday: nil, username: "")
            }
        }
        UserDefaults.standard.set(true, forKey: "ecily_seen_prologue")
        if let user = userVM.user {
            let (worldOrder, message) = await groq.generatePersonalizedPath(user: user)
            await userVM.storePersonalizedPath(worldOrder: worldOrder, message: message)
        }
    }
}

// MARK: - Hold-to-plant control

/// Press & hold: a ring fills, haptics escalate, and on completion the seed is
/// "planted" (a grounded plant sound + heavy haptic). Releasing early resets.
private struct HoldToPlantControl: View {
    let accent: Color
    let onPlant: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: CGFloat = 0
    @State private var pressing = false
    @State private var done = false
    @State private var ticker: Timer? = nil

    private let duration: Double = 0.95

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().stroke(.white.opacity(0.14), lineWidth: 3).frame(width: 78, height: 78)
                Circle().trim(from: 0, to: progress)
                    .stroke(accent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 78, height: 78).rotationEffect(.degrees(-90))
                Image(systemName: done ? "leaf.fill" : "circle.fill")
                    .font(.system(size: done ? 24 : 11, weight: .semibold))
                    .foregroundColor(accent)
                    .scaleEffect(pressing ? 0.9 : 1.0)
            }
            .scaleEffect(pressing ? 1.06 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: pressing)
            Text(done ? "Planted" : "Hold to plant your seed")
                .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                .foregroundColor(.white.opacity(0.6))
                .tracking(0.3)
        }
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: duration, maximumDistance: 80) {
            // completed
        } onPressingChanged: { isPressing in
            if isPressing { startHold() } else { endHold() }
        }
    }

    private func startHold() {
        guard !done else { return }
        pressing = true
        if reduceMotion { complete(); return }
        withAnimation(.linear(duration: duration)) { progress = 1 }
        Haptics.soft()
        var n = 0
        ticker = Timer.scheduledTimer(withTimeInterval: 0.16, repeats: true) { t in
            n += 1
            if n >= Int(duration / 0.16) { t.invalidate(); complete(); return }
            Haptics.soft()
        }
    }

    private func endHold() {
        pressing = false
        ticker?.invalidate(); ticker = nil
        if !done { withAnimation(.easeOut(duration: 0.2)) { progress = 0 } }
    }

    private func complete() {
        guard !done else { return }
        done = true; pressing = false
        ticker?.invalidate(); ticker = nil
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { progress = 1 }
        onPlant()
    }
}
