//
//  SaveOnboardingView.swift
//  ecily
//
//  First-launch budget setup: educational, psychology-backed, never boring.
//

import SwiftUI

struct SaveOnboardingView: View {
    @EnvironmentObject private var store: SpendingStore
    @Environment(\.colorScheme) private var colorScheme
    @Binding var isPresented: Bool

    @State private var step: Int = 0
    @State private var appeared = false

    // Step 1 — life stage
    @State private var selectedStage: LifeStage = .school

    // Step 2 — framework
    @State private var selectedFramework: BudgetFramework = .rule503020
    @State private var frameworkCardAppeared = false

    // Step 3 — income
    @State private var incomeText: String = ""
    @FocusState private var incomeFocused: Bool

    // Step 4 — category limits (sliders)
    @State private var draftLimits: [SpendingCategory: Double] = [:]
    @State private var limitsAppeared = false

    private var isDark: Bool { colorScheme == .dark }
    private var income: Double { Double(incomeText.filter { $0.isNumber || $0 == "." }) ?? 0 }

    private let totalSteps = 4

    // MARK: - Body

    var body: some View {
        ZStack {
            // Atmospheric background
            backgroundGradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress dots
                progressDots
                    .padding(.top, 20)
                    .padding(.bottom, 28)

                // Step content
                Group {
                    switch step {
                    case 0: introStep
                    case 1: stageStep
                    case 2: frameworkStep
                    case 3: incomeStep
                    default: limitsStep
                    }
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(x: 0, y: 18)),
                    removal:   .opacity.combined(with: .offset(x: 0, y: -12))
                ))
                .animation(.spring(response: 0.42, dampingFraction: 0.82), value: step)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                Spacer(minLength: 0)

                // CTA button
                ctaButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 36)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.1)) {
                appeared = true
            }
        }
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        LinearGradient(
            colors: isDark
                ? [EcilyDesign.Colors.wallStreetGreen.opacity(0.22), EcilyDesign.Colors.darkBase.opacity(0.96), EcilyDesign.Colors.darkBase]
                : [EcilyDesign.Colors.wallStreetGreen.opacity(0.10), Color(hex: "#F5F8F5"), Color(hex: "#FAFAF8")],
            startPoint: .topLeading,
            endPoint: UnitPoint(x: 0.9, y: 0.75)
        )
    }

    // MARK: - Progress Dots

    private var progressDots: some View {
        HStack(spacing: 6) {
            ForEach(0..<totalSteps, id: \.self) { i in
                Capsule()
                    .fill(i <= step ? EcilyDesign.Colors.wallStreetGreen : (isDark ? Color.white.opacity(0.15) : Color.black.opacity(0.12)))
                    .frame(width: i == step ? 24 : 6, height: 6)
                    .animation(.spring(response: 0.35, dampingFraction: 0.78), value: step)
            }
        }
    }

    // MARK: - CTA Button

    private var ctaButton: some View {
        Button {
            advance()
        } label: {
            HStack(spacing: 8) {
                Text(step == totalSteps - 1 ? "Start Saving" : "Continue")
                    .font(EcilyDesign.Fonts.display(17, weight: .bold))
                Image(systemName: step == totalSteps - 1 ? "checkmark" : "arrow.right")
                    .font(EcilyDesign.Fonts.display(15, weight: .bold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(ctaEnabled ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.wallStreetGreen.opacity(0.35))
            )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(!ctaEnabled)
    }

    private var ctaEnabled: Bool {
        switch step {
        case 3: return income > 0
        default: return true
        }
    }

    // MARK: - Advance logic

    private func advance() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        if step == totalSteps - 1 {
            finishSetup()
            return
        }
        if step == 2 {
            // Entering income step — compute draft limits
            recalcDraftLimits()
        }
        if step == 3 {
            // After income entered — apply to drafts
            recalcDraftLimits()
        }
        withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
            step += 1
        }
    }

    private func recalcDraftLimits() {
        let fractions = selectedStage.defaultLimitFractions(for: selectedFramework)
        let baseIncome = income > 0 ? income : 500
        draftLimits = Dictionary(uniqueKeysWithValues:
            fractions.map { ($0.key, max(baseIncome * $0.value, 1)) }
        )
    }

    private func finishSetup() {
        store.setIncome(income)
        store.applyFramework(selectedFramework, lifeStage: selectedStage)
        // Override with user-adjusted draft limits
        for (cat, val) in draftLimits {
            store.setCategoryLimit(cat, limit: val)
        }
        store.markSetupComplete()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            isPresented = false
        }
    }

    // MARK: ── Step 0: Intro ──────────────────────────────────────────────

    private var introStep: some View {
        VStack(spacing: 24) {
            // Cily mascot stand-in — animated leaf
            ZStack {
                Circle()
                    .fill(EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.18 : 0.12))
                    .frame(width: 100, height: 100)
                Image(systemName: "leaf.fill")
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                    .repeatingBounceEffect()
            }
            .opacity(appeared ? 1 : 0)
            .scaleEffect(appeared ? 1 : 0.94)
            .animation(.spring(response: 0.50, dampingFraction: 0.80), value: appeared)

            VStack(spacing: 10) {
                Text("Let's set up your\nbudget")
                    .font(EcilyDesign.Fonts.display(30, weight: .black))
                    .multilineTextAlignment(.center)
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))

                Text("Takes 2 minutes. No bank connection needed.\nEverything stays on your phone.")
                    .font(EcilyDesign.Fonts.body(15))
                    .multilineTextAlignment(.center)
                    .foregroundColor(isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50))
                    .lineSpacing(3)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 10)
            .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.12), value: appeared)

            // Privacy badge row
            HStack(spacing: 16) {
                ForEach(["lock.fill|On-Device", "eye.slash.fill|No Tracking", "iphone|Private"], id: \.self) { raw in
                    let parts = raw.split(separator: "|")
                    VStack(spacing: 5) {
                        Image(systemName: String(parts[0]))
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        Text(String(parts[1]))
                            .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                            .foregroundColor(isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.80))
                            .overlay(RoundedRectangle(cornerRadius: 12)
                                .stroke(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06), lineWidth: 1))
                    )
                }
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 10)
            .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(0.22), value: appeared)
        }
        .padding(.horizontal, 28)
    }

    // MARK: ── Step 1: Life Stage ─────────────────────────────────────────

    private var stageStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("What's your situation?")
                    .font(EcilyDesign.Fonts.display(26, weight: .black))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Text("We'll suggest a budget that actually fits your life.")
                    .font(EcilyDesign.Fonts.body(14))
                    .foregroundColor(isDark ? .white.opacity(0.52) : Color(hex: "#1A1A1A").opacity(0.48))
            }

            VStack(spacing: 10) {
                ForEach(LifeStage.allCases, id: \.self) { stage in
                    stageCard(stage)
                }
            }
        }
        .padding(.horizontal, 24)
    }

    private func stageCard(_ stage: LifeStage) -> some View {
        let isSelected    = selectedStage == stage
        let iconBg: Color = isSelected ? EcilyDesign.Colors.wallStreetGreen.opacity(0.18) : (isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05))
        let iconFg: Color = isSelected ? EcilyDesign.Colors.wallStreetGreen : (isDark ? Color.white.opacity(0.55) : Color.black.opacity(0.40))
        let cardBg: Color = isDark ? (isSelected ? EcilyDesign.Colors.wallStreetGreen.opacity(0.10) : Color.white.opacity(0.05))
                                   : (isSelected ? EcilyDesign.Colors.wallStreetGreen.opacity(0.07) : Color.white.opacity(0.85))
        let strokeFg: Color = isSelected ? EcilyDesign.Colors.wallStreetGreen.opacity(0.45) : (isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.07))
        let shadowFg: Color = isSelected ? EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.12 : 0.08) : .clear
        let nameColor: Color = isDark ? .white : Color(hex: "#1A1A1A")
        let subColor: Color  = isDark ? .white.opacity(0.48) : Color(hex: "#1A1A1A").opacity(0.44)

        return Button {
            withAnimation(.spring(response: 0.30, dampingFraction: 0.75)) {
                selectedStage = stage
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(iconBg)
                        .frame(width: 44, height: 44)
                    Image(systemName: stage.icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(iconFg)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(stage.label)
                        .font(EcilyDesign.Fonts.display(16, weight: .bold))
                        .foregroundColor(nameColor)
                    Text(stage.subtitle)
                        .font(EcilyDesign.Fonts.body(13))
                        .foregroundColor(subColor)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(cardBg)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(strokeFg, lineWidth: 1))
            )
            .shadow(color: shadowFg, radius: 12, y: 3)
        }
        .buttonStyle(PressableButtonStyle())
    }

    // MARK: ── Step 2: Framework ──────────────────────────────────────────

    private var frameworkStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Pick a money rule")
                    .font(EcilyDesign.Fonts.display(26, weight: .black))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Text("You can always change this later.")
                    .font(EcilyDesign.Fonts.body(14))
                    .foregroundColor(isDark ? .white.opacity(0.52) : Color(hex: "#1A1A1A").opacity(0.48))
            }

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 10) {
                    ForEach(BudgetFramework.allCases, id: \.self) { fw in
                        frameworkCard(fw)
                    }
                }
                .padding(.bottom, 16)
            }
        }
        .padding(.horizontal, 24)
    }

    private func frameworkCard(_ fw: BudgetFramework) -> some View {
        let isSelected  = selectedFramework == fw
        let iconBgOp    = isSelected ? 0.22 : (isDark ? 0.12 : 0.08)
        let cardBg: Color = isDark ? (isSelected ? fw.accentColor.opacity(0.10) : Color.white.opacity(0.05))
                                   : (isSelected ? fw.accentColor.opacity(0.06) : Color.white.opacity(0.82))
        let strokeFg: Color = isSelected ? fw.accentColor.opacity(0.40) : (isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.07))
        let shadowFg: Color = isSelected ? fw.accentColor.opacity(isDark ? 0.14 : 0.08) : .clear
        let nameColor: Color = isDark ? .white : Color(hex: "#1A1A1A")
        let tagColor: Color  = isDark ? .white.opacity(0.48) : Color(hex: "#1A1A1A").opacity(0.44)
        let descColor: Color = isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.46)

        return Button {
            withAnimation(.spring(response: 0.30, dampingFraction: 0.75)) {
                selectedFramework = fw
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 9)
                            .fill(fw.accentColor.opacity(iconBgOp))
                            .frame(width: 38, height: 38)
                        Image(systemName: fw.icon)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(fw.accentColor)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text(fw.name)
                            .font(EcilyDesign.Fonts.display(16, weight: .bold))
                            .foregroundColor(nameColor)
                        Text(fw.tagline)
                            .font(EcilyDesign.Fonts.body(12))
                            .foregroundColor(tagColor)
                    }
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(fw.accentColor)
                            .transition(.scale.combined(with: .opacity))
                    }
                }

                allocationBar(fw)

                Text(fw.description)
                    .font(EcilyDesign.Fonts.body(12))
                    .foregroundColor(descColor)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(cardBg)
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(strokeFg, lineWidth: 1))
            )
            .shadow(color: shadowFg, radius: 14, y: 4)
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func allocationBar(_ fw: BudgetFramework) -> some View {
        GeometryReader { geo in
            HStack(spacing: 2) {
                // Needs
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(hex: "#6B9BC4"))
                    .frame(width: geo.size.width * fw.needsPct)
                // Wants
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(hex: "#C47B96"))
                    .frame(width: geo.size.width * fw.wantsPct)
                // Savings
                RoundedRectangle(cornerRadius: 4)
                    .fill(EcilyDesign.Colors.wallStreetGreen)
                    .frame(width: geo.size.width * fw.savingsPct)
                // Giving (teen split)
                if fw.givingPct > 0 {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(hex: "#D4A96A"))
                        .frame(width: geo.size.width * fw.givingPct)
                }
            }
        }
        .frame(height: 8)
    }

    // MARK: ── Step 3: Income ─────────────────────────────────────────────

    private var incomeStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 6) {
                Text("How much do you\nbring in monthly?")
                    .font(EcilyDesign.Fonts.display(26, weight: .black))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Text("Allowance, job, side hustle — all of it.")
                    .font(EcilyDesign.Fonts.body(14))
                    .foregroundColor(isDark ? .white.opacity(0.52) : Color(hex: "#1A1A1A").opacity(0.48))
            }

            // Big dollar input
            VStack(spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("$")
                        .font(EcilyDesign.Fonts.display(36, weight: .black))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                    TextField("0", text: $incomeText)
                        .font(.system(size: 52, weight: .black, design: .monospaced))
                        .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                        .keyboardType(.decimalPad)
                        .focused($incomeFocused)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity)
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.85))
                        .overlay(RoundedRectangle(cornerRadius: 20)
                            .stroke(incomeFocused
                                ? EcilyDesign.Colors.wallStreetGreen.opacity(0.50)
                                : (isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.07)), lineWidth: 1.5))
                )
                .onAppear { incomeFocused = true }

                if income > 0 {
                    // Preview allocation
                    previewAllocation
                        .transition(.opacity.combined(with: .offset(y: 6)))
                }
            }
        }
        .padding(.horizontal, 24)
        .animation(.spring(response: 0.35, dampingFraction: 0.80), value: income > 0)
    }

    private var previewAllocation: some View {
        let needs   = income * selectedFramework.needsPct
        let wants   = income * selectedFramework.wantsPct
        let savings = income * selectedFramework.savingsPct

        return HStack(spacing: 0) {
            allocationPreviewChip(
                label: "Needs", amount: needs, color: Color(hex: "#6B9BC4")
            )
            Divider().frame(height: 28).opacity(0.2)
            allocationPreviewChip(
                label: "Wants", amount: wants, color: Color(hex: "#C47B96")
            )
            Divider().frame(height: 28).opacity(0.2)
            allocationPreviewChip(
                label: "Save", amount: savings, color: EcilyDesign.Colors.wallStreetGreen
            )
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.82))
                .overlay(RoundedRectangle(cornerRadius: 14)
                    .stroke(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.06), lineWidth: 1))
        )
    }

    private func allocationPreviewChip(label: String, amount: Double, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(EcilyFormat.currency(amount))
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundStyle(color)
            Text(label)
                .font(EcilyDesign.Fonts.display(10, weight: .medium))
                .foregroundColor(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.40))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: ── Step 4: Category Limits ───────────────────────────────────

    private var limitsStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Set your limits")
                    .font(EcilyDesign.Fonts.display(26, weight: .black))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Text("Drag to adjust. We did the math based on your income.")
                    .font(EcilyDesign.Fonts.body(14))
                    .foregroundColor(isDark ? .white.opacity(0.52) : Color(hex: "#1A1A1A").opacity(0.48))
            }

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 8) {
                    ForEach(Array(draftLimits.keys.sorted { $0.label < $1.label }), id: \.self) { cat in
                        limitRow(cat)
                    }
                }
                .padding(.bottom, 20)
            }
        }
        .padding(.horizontal, 24)
        .onAppear {
            if draftLimits.isEmpty { recalcDraftLimits() }
        }
    }

    private func limitRow(_ cat: SpendingCategory) -> some View {
        let limit = Binding<Double>(
            get: { draftLimits[cat] ?? 50 },
            set: { draftLimits[cat] = $0 }
        )
        let maxVal = max((income > 0 ? income : 500) * 0.60, 100)

        return VStack(spacing: 6) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(cat.color.opacity(isDark ? 0.18 : 0.12))
                        .frame(width: 30, height: 30)
                    Image(systemName: cat.icon)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(cat.color)
                }
                Text(cat.label)
                    .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Spacer()
                Text(EcilyFormat.currency(limit.wrappedValue))
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundStyle(cat.color)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.28, dampingFraction: 0.78), value: limit.wrappedValue)
            }

            Slider(value: limit, in: 0...maxVal, step: 5)
                .tint(cat.color)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.82))
                .overlay(RoundedRectangle(cornerRadius: 14)
                    .stroke(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.06), lineWidth: 1))
        )
    }
}

private extension View {
    @ViewBuilder
    func repeatingBounceEffect() -> some View {
        if #available(iOS 18.0, *) {
            self.symbolEffect(.bounce, options: .repeating)
        } else {
            self
        }
    }
}
