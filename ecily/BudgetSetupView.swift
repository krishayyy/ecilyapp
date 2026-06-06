//
//  BudgetSetupView.swift
//  ecily
//
//  3-step pro-grade budget setup. Walks the user through:
//   1. Monthly income
//   2. Strategy (50/30/20 preset OR custom)
//   3. Review allocations with live percent sliders
//
//  Visual language: Copilot/Monarch — large numbers, smooth springs, clear hierarchy.
//

import SwiftUI

struct BudgetSetupView: View {
    @EnvironmentObject private var store: SpendingStore
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    enum Step: Int { case income, strategy, review }
    @State private var step: Step = .income
    @State private var incomeText: String = ""
    @State private var selectedPreset: BudgetPreset = .rule503020
    @State private var needsPct: Double = 0.50
    @State private var wantsPct: Double = 0.30
    @State private var savingsPct: Double = 0.20
    @State private var appeared = false

    enum BudgetPreset: String, CaseIterable, Identifiable {
        case rule503020 = "50/30/20"
        case rule603010 = "60/10/30"
        case rule703020 = "70/0/30"
        case custom     = "Custom"

        var id: String { rawValue }

        var subtitle: String {
            switch self {
            case .rule503020: return "The classic. Balanced and beginner-friendly."
            case .rule603010: return "Lean. Higher savings, less spending."
            case .rule703020: return "Aggressive saver. Skip non-essentials."
            case .custom:     return "Set your own percentages."
            }
        }

        var inspiration: String {
            switch self {
            case .rule503020: return "Recommended by NerdWallet, Vanguard"
            case .rule603010: return "Used by FIRE community"
            case .rule703020: return "Used by aggressive savers"
            case .custom:     return "Your call"
            }
        }

        var allocs: (needs: Double, wants: Double, savings: Double)? {
            switch self {
            case .rule503020: return (0.50, 0.30, 0.20)
            case .rule603010: return (0.60, 0.10, 0.30)
            case .rule703020: return (0.70, 0.00, 0.30)
            case .custom:     return nil
            }
        }
    }

    private var isDark: Bool { colorScheme == .dark }
    private var accent: Color { userVM.accentColor }
    private var income: Double { Double(incomeText.filter { $0.isNumber || $0 == "." }) ?? 0 }
    private var canAdvance: Bool {
        switch step {
        case .income:   return income > 0
        case .strategy: return true
        case .review:   return abs((needsPct + wantsPct + savingsPct) - 1.0) < 0.01
        }
    }

    var body: some View {
        ZStack {
            (isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase)
                .ignoresSafeArea()

            // Ambient accent glow
            RadialGradient(
                colors: [accent.opacity(isDark ? 0.18 : 0.12), .clear],
                center: .topLeading, startRadius: 0, endRadius: 480
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                ZStack {
                    Group {
                        switch step {
                        case .income:   incomeStep
                        case .strategy: strategyStep
                        case .review:   reviewStep
                        }
                    }
                    .id(step)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .offset(x: 24)),
                        removal:   .opacity.combined(with: .offset(x: -24))
                    ))
                }
                .animation(.spring(response: 0.45, dampingFraction: 0.82), value: step)
                Spacer()
                bottomBar
            }
        }
        .preferredColorScheme(isDark ? .dark : .light)
        .onAppear {
            if store.monthlyIncome > 0 {
                incomeText = String(format: "%.0f", store.monthlyIncome)
            }
            needsPct = store.bucketAllocations[.needs] ?? 0.50
            wantsPct = store.bucketAllocations[.wants] ?? 0.30
            savingsPct = store.bucketAllocations[.savings] ?? 0.20
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) { appeared = true }
        }
    }

    // MARK: - Top Bar (progress + close)

    private var topBar: some View {
        VStack(spacing: 16) {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(isDark ? .white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.5))
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05)))
                }
                Spacer()
                Text("BUDGET SETUP")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundColor(isDark ? .white.opacity(0.4) : Color(hex: "#1A1A1A").opacity(0.4))
                    .tracking(2.4)
                Spacer()
                Color.clear.frame(width: 34, height: 34)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            // Step dots
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { idx in
                    let isActive = idx == step.rawValue
                    let isDone = idx < step.rawValue
                    Capsule()
                        .fill(isActive ? accent : (isDone ? accent.opacity(0.5) : (isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.10))))
                        .frame(width: isActive ? 28 : 8, height: 8)
                        .animation(.spring(response: 0.4, dampingFraction: 0.78), value: step)
                }
            }
        }
    }

    // MARK: - Step 1: Income

    private var incomeStep: some View {
        VStack(spacing: 32) {
            Spacer().frame(height: 24)

            VStack(spacing: 10) {
                Text("What's your\nmonthly income?")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                Text("Total dollars you receive each month — after taxes.")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(isDark ? .white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.5))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)

            // Big input
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("$")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundColor(income > 0 ? accent : (isDark ? .white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25)))
                TextField("0", text: $incomeText)
                    .font(.system(size: 64, weight: .black, design: .rounded))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .foregroundColor(income > 0 ? (isDark ? .white : Color(hex: "#1A1A1A")) : (isDark ? .white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25)))
                    .tint(accent)
                    .frame(minWidth: 140)
                    .fixedSize()
                Text("/mo")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                    .padding(.leading, 4)
            }
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)

            // Quick presets
            VStack(spacing: 10) {
                Text("Quick set:")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                    .tracking(1.5)
                HStack(spacing: 8) {
                    ForEach([200, 500, 1000, 2000], id: \.self) { amt in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                                incomeText = "\(amt)"
                            }
                        } label: {
                            Text("$\(amt)")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundColor(accent)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    Capsule()
                                        .strokeBorder(accent.opacity(0.35), lineWidth: 1)
                                        .background(Capsule().fill(accent.opacity(0.08)))
                                )
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
            }

            // Inspirational note
            HStack(spacing: 6) {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(isDark ? .white.opacity(0.3) : Color(hex: "#1A1A1A").opacity(0.3))
                Text("No job yet? Use allowance or expected income.")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
            }
            .padding(.top, 4)
        }
    }

    // MARK: - Step 2: Strategy Picker

    private var strategyStep: some View {
        VStack(spacing: 0) {
            VStack(spacing: 10) {
                Text("Pick a strategy")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Text("The split between needs, wants, and savings.")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(isDark ? .white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.5))
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 24)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(BudgetPreset.allCases) { preset in
                        presetCard(preset)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 12)
            }
        }
    }

    private func presetCard(_ preset: BudgetPreset) -> some View {
        let isSelected = preset == selectedPreset
        return Button {
            selectPreset(preset)
        } label: {
            presetCardBody(preset: preset, isSelected: isSelected)
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func selectPreset(_ preset: BudgetPreset) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
            selectedPreset = preset
            if let allocs = preset.allocs {
                needsPct = allocs.needs
                wantsPct = allocs.wants
                savingsPct = allocs.savings
            }
        }
    }

    @ViewBuilder
    private func presetCardBody(preset: BudgetPreset, isSelected: Bool) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            presetCardHeader(preset: preset, isSelected: isSelected)
            presetCardVisual(preset: preset)
            Text(preset.inspiration.uppercased())
                .font(.system(size: 9, weight: .black, design: .rounded))
                .foregroundColor(isDark ? .white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28))
                .tracking(1.4)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(presetCardBackground(isSelected: isSelected))
    }

    @ViewBuilder
    private func presetCardHeader(preset: BudgetPreset, isSelected: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(preset.rawValue)
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Text(preset.subtitle)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.55))
            }
            Spacer()
            ZStack {
                Circle()
                    .strokeBorder(
                        isSelected ? accent : (isDark ? Color.white.opacity(0.18) : Color.black.opacity(0.12)),
                        lineWidth: 1.5
                    )
                    .frame(width: 22, height: 22)
                if isSelected {
                    Circle()
                        .fill(accent)
                        .frame(width: 12, height: 12)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
    }

    @ViewBuilder
    private func presetCardVisual(preset: BudgetPreset) -> some View {
        if let allocs = preset.allocs {
            GeometryReader { geo in
                HStack(spacing: 2) {
                    stackedSegment(width: geo.size.width * allocs.needs,   color: BudgetBucket.needs.color)
                    stackedSegment(width: geo.size.width * allocs.wants,   color: BudgetBucket.wants.color)
                    stackedSegment(width: geo.size.width * allocs.savings, color: BudgetBucket.savings.color)
                }
            }
            .frame(height: 12)
            HStack(spacing: 14) {
                legendDot(color: BudgetBucket.needs.color,   label: "\(Int(allocs.needs * 100))% Needs")
                legendDot(color: BudgetBucket.wants.color,   label: "\(Int(allocs.wants * 100))% Wants")
                legendDot(color: BudgetBucket.savings.color, label: "\(Int(allocs.savings * 100))% Saves")
                Spacer(minLength: 0)
            }
        } else {
            HStack(spacing: 8) {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(accent)
                Text("Drag sliders on the next screen")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(accent)
            }
        }
    }

    @ViewBuilder
    private func presetCardBackground(isSelected: Bool) -> some View {
        let bg: Color = isSelected
            ? accent.opacity(isDark ? 0.14 : 0.08)
            : (isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.92))
        let border: Color = isSelected
            ? accent.opacity(0.55)
            : (isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05))
        RoundedRectangle(cornerRadius: 22, style: .continuous)
            .fill(bg)
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(border, lineWidth: isSelected ? 1.5 : 1)
            )
            .shadow(color: isSelected ? accent.opacity(0.15) : .clear, radius: 16, y: 4)
    }

    private func stackedSegment(width: CGFloat, color: Color) -> some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(color)
            .frame(width: max(0, width))
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(label)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundColor(isDark ? .white.opacity(0.6) : Color(hex: "#1A1A1A").opacity(0.55))
        }
    }

    // MARK: - Step 3: Review (with live sliders for custom mode)

    private var reviewStep: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text("Your budget")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                    Text("From \(EcilyFormat.currency(income))/mo income")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(isDark ? .white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.5))
                }
                .padding(.top, 24)

                // Visual stacked bar showing the actual split
                stackedBudgetBar
                    .padding(.horizontal, 20)

                // Three bucket cards with sliders (in custom mode) or static (preset)
                VStack(spacing: 12) {
                    bucketCard(.needs,   pct: $needsPct)
                    bucketCard(.wants,   pct: $wantsPct)
                    bucketCard(.savings, pct: $savingsPct)
                }
                .padding(.horizontal, 20)

                // Sum validator
                sumValidator
                    .padding(.horizontal, 20)
            }
            .padding(.bottom, 24)
        }
    }

    private var stackedBudgetBar: some View {
        VStack(spacing: 10) {
            GeometryReader { geo in
                HStack(spacing: 3) {
                    stackedSegment(width: geo.size.width * needsPct,   color: BudgetBucket.needs.color)
                    stackedSegment(width: geo.size.width * wantsPct,   color: BudgetBucket.wants.color)
                    stackedSegment(width: geo.size.width * savingsPct, color: BudgetBucket.savings.color)
                }
            }
            .frame(height: 18)
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
    }

    private func bucketCard(_ bucket: BudgetBucket, pct: Binding<Double>) -> some View {
        let dollars = income * pct.wrappedValue
        let isCustom = selectedPreset == .custom

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(bucket.color.opacity(0.18))
                        .frame(width: 40, height: 40)
                    Image(systemName: bucket.icon)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(bucket.color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(bucket.label)
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                        Spacer()
                        Text("\(Int(round(pct.wrappedValue * 100)))%")
                            .font(.system(size: 17, weight: .black, design: .rounded).monospacedDigit())
                            .foregroundColor(bucket.color)
                            .contentTransition(.numericText())
                    }
                    Text(bucket.description)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                }
            }

            HStack(alignment: .firstTextBaseline) {
                Text(EcilyFormat.currency(dollars))
                    .font(.system(size: 26, weight: .black, design: .rounded).monospacedDigit())
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                    .contentTransition(.numericText())
                Text("/ month")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                Spacer()
            }

            if isCustom {
                Slider(
                    value: pct,
                    in: 0...1,
                    onEditingChanged: { _ in
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    }
                )
                .tint(bucket.color)
                .padding(.top, 2)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.92))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(bucket.color.opacity(0.20), lineWidth: 1)
                )
        )
        .animation(.spring(response: 0.32, dampingFraction: 0.85), value: pct.wrappedValue)
    }

    private var sumValidator: some View {
        let sum = needsPct + wantsPct + savingsPct
        let pct = Int(round(sum * 100))
        let isValid = abs(sum - 1.0) < 0.01
        return HStack(spacing: 8) {
            Image(systemName: isValid ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(isValid ? Color(hex: "#2DB37B") : Color(hex: "#F5A623"))
            Text(isValid ? "Allocations sum to 100% ✓" : "Sum is \(pct)% — adjust to 100%")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(isValid ? Color(hex: "#2DB37B") : Color(hex: "#F5A623"))
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill((isValid ? Color(hex: "#2DB37B") : Color(hex: "#F5A623")).opacity(0.10))
        )
    }

    // MARK: - Bottom Bar

    private var bottomBar: some View {
        VStack(spacing: 10) {
            if step != .income {
                HStack(spacing: 10) {
                    Button { back() } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(isDark ? .white.opacity(0.6) : Color(hex: "#1A1A1A").opacity(0.6))
                            .frame(width: 56, height: 56)
                            .background(
                                RoundedRectangle(cornerRadius: 18)
                                    .strokeBorder(isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.08), lineWidth: 1)
                            )
                    }
                    .buttonStyle(PressableButtonStyle())
                    primaryButton
                }
            } else {
                primaryButton
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 28)
    }

    private var primaryButton: some View {
        Button { next() } label: {
            HStack(spacing: 8) {
                Text(primaryLabel)
                    .font(.system(size: 17, weight: .black, design: .rounded))
                if step != .review {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .bold))
                }
            }
            .foregroundColor(canAdvance ? .black : (isDark ? .white.opacity(0.3) : Color(hex: "#1A1A1A").opacity(0.3)))
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(canAdvance ? accent : (isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06)))
                    .shadow(color: canAdvance ? accent.opacity(0.35) : .clear, radius: 14, y: 5)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(!canAdvance)
        .animation(.spring(response: 0.3, dampingFraction: 0.78), value: canAdvance)
    }

    private var primaryLabel: String {
        switch step {
        case .income:   return "Continue"
        case .strategy: return "Looks good"
        case .review:   return "Save Budget"
        }
    }

    private func next() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        switch step {
        case .income:
            withAnimation { step = .strategy }
        case .strategy:
            withAnimation { step = .review }
        case .review:
            store.setIncome(income)
            store.setAllocations(needs: needsPct, wants: wantsPct, savings: savingsPct)
            store.markSetupComplete()
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            dismiss()
        }
    }

    private func back() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        switch step {
        case .income: break
        case .strategy: withAnimation { step = .income }
        case .review:   withAnimation { step = .strategy }
        }
    }
}
