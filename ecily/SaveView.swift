//
//  SaveView.swift
//  ecily
//
//  Premium budget tab — abundance framing, gauge cards, capture bar.
//  One-ups Copilot on design. Psychology-backed. All on-device.
//

import SwiftUI
import AVFoundation
import Speech
import PhotosUI
import Vision

struct SaveView: View {
    @EnvironmentObject private var store: SpendingStore
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.colorScheme) private var colorScheme

    // Presentation states
    @State private var showOnboarding    = false
    @State private var showAddSheet      = false
    @State private var showVoiceEntry    = false
    @State private var showGoals         = false
    @State private var showEntryDetail: SpendingEntry? = nil

    // PhotosPicker items for OCR flows
    @State private var screenshotItem: PhotosPickerItem? = nil
    @State private var receiptItem:    PhotosPickerItem? = nil
    @State private var showOCRSheet    = false
    @State private var showReceiptSheet = false
    @State private var pickedImage: UIImage? = nil

    // Animation
    @State private var appeared         = false
    @State private var gaugesAppeared   = false
    @StateObject private var choreo     = ChoreoBag()

    private var isDark: Bool { colorScheme == .dark }

    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var cardFill: Color      { isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.88) }
    private var borderColor: Color   { isDark ? Color.white.opacity(0.09) : Color.black.opacity(0.07) }

    // Hero-card ink: white holds on the accent surface in dark mode, but light
    // mode accent surfaces (e.g. light gold) need near-black text for contrast.
    private var heroInk: Color       { isDark ? .white : Color(hex: "#1A1A1A") }
    private var heroTrack: Color     { isDark ? Color.white.opacity(0.22) : Color.black.opacity(0.16) }
    private var heroBadgeFill: Color { isDark ? Color.white.opacity(0.18) : Color.black.opacity(0.08) }

    // Date string
    private var monthName: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMMM"
        return fmt.string(from: Date())
    }

    var body: some View {
        ZStack {
            // Background
            atmosphericBackground.ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    // Header
                    header
                        .padding(.horizontal, 22)
                        .padding(.top, EcilyDesign.Spacing.xl)
                        .padding(.bottom, 20)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 10)
                        .animation(EcilyMotion.flow, value: appeared)

                    // Hero remaining card
                    heroCard
                        .padding(.horizontal, 22)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 14)
                        .animation(EcilyMotion.flow.delay(0.07), value: appeared)

                    // Section: Category gauges
                    if !store.categoriesWithLimits.isEmpty {
                        gaugeSection
                            .padding(.top, 28)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 10)
                            .animation(EcilyMotion.flow.delay(0.14), value: appeared)
                    }

                    // Section: Recent transactions
                    if !store.thisMonthEntries.isEmpty {
                        recentSection
                            .padding(.top, 28)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 10)
                            .animation(EcilyMotion.flow.delay(0.20), value: appeared)
                    }

                    // Empty state if no entries at all
                    if store.thisMonthEntries.isEmpty && store.categoriesWithLimits.isEmpty {
                        emptyState
                            .padding(.top, 48)
                            .opacity(appeared ? 1 : 0)
                            .animation(EcilyMotion.flow.delay(0.10), value: appeared)
                    }

                    Spacer(minLength: 12)
                }
            }
            // Bottom-anchored capture bar: reserving safe-area space means the
            // list scrolls clear of it instead of being occluded mid-scroll.
            .safeAreaInset(edge: .bottom) {
                captureBar
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 24)
                    .animation(EcilyMotion.flow.delay(0.28), value: appeared)
                    .background(alignment: .bottom) {
                        // Fade scrim so rows scrolling under the docked bar dim
                        // out instead of showing raw through the clearance gap.
                        LinearGradient(
                            colors: [
                                (isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase).opacity(0),
                                (isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase).opacity(0.85),
                                (isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase)
                            ],
                            startPoint: .top, endPoint: .bottom
                        )
                        .padding(.top, -24)
                        .padding(.bottom, -40)
                        .ignoresSafeArea(edges: .bottom)
                        .allowsHitTesting(false)
                    }
            }
        }
        .onAppear {
            if !store.hasSetupBudget {
                choreo.run(after: 0.3) {
                    showOnboarding = true
                }
            }
            withAnimation(EcilyMotion.flow.delay(0.1)) {
                appeared = true
            }
            choreo.run(after: 0.4) {
                withAnimation(EcilyMotion.fill) {
                    gaugesAppeared = true
                }
            }
        }
        .onDisappear { choreo.cancelAll() }
        .sheet(isPresented: $showOnboarding) {
            SaveOnboardingView(isPresented: $showOnboarding)
                .environmentObject(store)
                .presentationCornerRadius(32)
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showAddSheet) {
            AddTransactionSheet()
                .environmentObject(store)
        }
        .sheet(isPresented: $showVoiceEntry) {
            VoiceEntrySheet()
                .environmentObject(store)
        }
        .sheet(isPresented: $showGoals) {
            SavingsGoalsSheet()
                .environmentObject(store)
                .environmentObject(userVM)
        }
        .sheet(item: $showEntryDetail) { entry in
            EntryDetailSheet(entry: entry)
                .environmentObject(store)
        }
        .sheet(isPresented: $showOCRSheet, onDismiss: { screenshotItem = nil }) {
            OCRReviewSheet(pickerItem: $screenshotItem, mode: .screenshot)
                .environmentObject(store)
        }
        .sheet(isPresented: $showReceiptSheet, onDismiss: { receiptItem = nil }) {
            OCRReviewSheet(pickerItem: $receiptItem, mode: .receipt)
                .environmentObject(store)
        }
    }

    // MARK: - Atmospheric Background

    private var budgetHealthColor: Color {
        let fraction = store.budgetFraction
        if fraction >= 1.0 { return EcilyDesign.Colors.error }
        if fraction >= 0.85 { return EcilyDesign.Colors.warning }
        return EcilyDesign.Colors.wallStreetGreen
    }

    private var atmosphericBackground: some View {
        // Atmosphere responds to budget health: green when safe, amber at 85%, red when over.
        LinearGradient(
            colors: isDark
                ? [budgetHealthColor.opacity(0.22),
                   EcilyDesign.Colors.darkBase.opacity(0.95),
                   EcilyDesign.Colors.darkBase]
                : [budgetHealthColor.opacity(0.14),
                   store.budgetFraction >= 0.85 ? Color(hex: "#FDF8F3") : Color(hex: "#F3F8F4"),
                   EcilyDesign.Colors.lightBase],
            startPoint: .topLeading,
            endPoint: UnitPoint(x: 0.9, y: 0.72)
        )
        .animation(.easeInOut(duration: 0.6), value: store.budgetFraction)
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                Text(monthName.uppercased())
                    .font(EcilyDesign.Fonts.display(11, weight: .black))
                    .tracking(2.0)
                    .foregroundStyle(budgetHealthColor)
                    .animation(.easeInOut(duration: 0.4), value: store.budgetFraction)
                Text("Budget")
                    .font(EcilyDesign.Fonts.display(28, weight: .black))
                    .foregroundColor(textPrimary)
            }
            Spacer()
            // Goals button
            Button {
                showGoals = true
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "target")
                        .font(EcilyDesign.Fonts.sans(13, weight: .bold))
                    Text("Goals")
                        .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                }
                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.16 : 0.10))
                        .overlay(Capsule().stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.25), lineWidth: 1))
                )
            }
            .buttonStyle(PressableButtonStyle())
        }
    }

    // MARK: - Hero Card

    private var heroCard: some View {
        let totalBudget   = store.totalCategoryBudget > 0 ? store.totalCategoryBudget : store.monthlyBudget
        let spent         = store.thisMonthTotal
        let remaining     = max(totalBudget - spent, 0)
        let fraction      = min(spent / max(totalBudget, 1), 1.0)
        let isOver        = spent > totalBudget
        let healthColor   = heroHealthColor(fraction: fraction)
        let daysLeft      = daysLeftInMonth()
        let dailyRemaining = daysLeft > 0 ? remaining / Double(daysLeft) : 0

        let accent = userVM.accentColor
        return VStack(alignment: .leading, spacing: 18) {
            // Status + remaining on the gradient (adaptive ink), day-pace badge trailing
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 9) {
                    HStack(spacing: 6) {
                        Circle().fill(healthColor).frame(width: 7, height: 7)
                            .overlay(Circle().stroke(heroInk.opacity(0.5), lineWidth: 1))
                        Text(heroStatusText(fraction: fraction, isOver: isOver))
                            .font(EcilyDesign.Typography.caption(.black)).tracking(1.4)
                            .foregroundStyle(heroInk.opacity(0.92))
                    }
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(isOver ? EcilyFormat.currency(spent - totalBudget) : EcilyFormat.currency(remaining))
                            .font(EcilyDesign.Fonts.mono(40, weight: .black))
                            .foregroundStyle(heroInk)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .layoutPriority(1)
                            .contentTransition(.numericText(countsDown: true))
                            .animation(EcilyMotion.flow, value: remaining)
                        Text(isOver ? "over" : "left")
                            .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                            .foregroundStyle(heroInk.opacity(0.72))
                            .fixedSize()
                    }
                }
                Spacer(minLength: 8)
                if !isOver && dailyRemaining > 0 {
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(EcilyFormat.currency(dailyRemaining))
                            .font(EcilyDesign.Fonts.mono(15, weight: .bold))
                            .foregroundStyle(heroInk)
                        Text("a day to spare")
                            .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                            .foregroundStyle(heroInk.opacity(0.78))
                    }
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(Capsule().fill(heroBadgeFill))
                }
            }

            // The centerpiece — a chunky spend rail in the hero ink color
            VStack(alignment: .leading, spacing: 9) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(heroTrack)
                        Capsule().fill(heroInk)
                            .frame(width: geo.size.width * min(fraction, 1) * (gaugesAppeared ? 1 : 0))
                            .animation(EcilyMotion.fill.delay(0.1), value: gaugesAppeared)
                    }
                }
                .frame(height: 12)
                HStack {
                    Text("\(EcilyFormat.currency(spent)) spent")
                        .font(EcilyDesign.Fonts.mono(12, weight: .semibold))
                        .foregroundStyle(heroInk.opacity(0.85))
                    Spacer()
                    Text("of \(EcilyFormat.currency(totalBudget))")
                        .font(EcilyDesign.Fonts.mono(12, weight: .semibold))
                        .foregroundStyle(heroInk.opacity(0.7))
                }
            }
        }
        .padding(22)
        .background(
            ZStack {
                accent
                LinearGradient(colors: [Color.white.opacity(0.22), .clear, Color.black.opacity(0.30)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                LinearGradient(colors: [Color.white.opacity(0.32), .clear],
                               startPoint: UnitPoint(x: 0.0, y: -0.2), endPoint: UnitPoint(x: 0.55, y: 0.42))
            }
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1))
            .shadow(color: accent.opacity(isDark ? 0.45 : 0.32), radius: 24, y: 12)
            .shadow(color: Color.black.opacity(isDark ? 0.35 : 0.10), radius: 14, y: 4)
        )
    }

    private func heroStat(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(label)
                .font(EcilyDesign.Fonts.display(9, weight: .black))
                .tracking(1.5)
                .foregroundStyle(textSecondary)
            Text(value)
                .font(EcilyDesign.Fonts.mono(15, weight: .bold))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    private func heroHealthColor(fraction: Double) -> Color {
        if fraction < 0.60 { return EcilyDesign.Colors.wallStreetGreen }
        if fraction < 0.85 { return EcilyDesign.Colors.warning }
        return EcilyDesign.Colors.error
    }

    private func heroStatusText(fraction: Double, isOver: Bool) -> String {
        if isOver  { return "OVER LIMIT" }
        if fraction < 0.40 { return "ON TRACK" }
        if fraction < 0.70 { return "DOING GOOD" }
        if fraction < 0.85 { return "WATCH IT" }
        return "ALMOST THERE"
    }

    private func daysLeftInMonth() -> Int {
        let cal = Calendar.current
        let now = Date()
        guard let range = cal.range(of: .day, in: .month, for: now) else { return 1 }
        let today = cal.component(.day, from: now)
        return max(range.count - today, 1)
    }

    // MARK: - Gauge Section

    @State private var selectedCategoryDetail: SpendingCategory? = nil

    private var gaugeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeaderPlain(title: "CATEGORIES")
                .padding(.horizontal, 22)

            VStack(spacing: 8) {
                ForEach(Array(store.categoriesWithLimits.enumerated()), id: \.element.0.rawValue) { index, pair in
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        selectedCategoryDetail = pair.0
                    } label: {
                        categoryRow(cat: pair.0, limit: pair.1, index: index)
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
            .padding(.horizontal, 22)
        }
        .sheet(item: $selectedCategoryDetail) { cat in
            CategoryDrillDownSheet(category: cat)
                .environmentObject(store)
                .presentationDetents([.medium, .large])
                .presentationCornerRadius(32)
                .presentationDragIndicator(.visible)
        }
    }

    private func categoryRow(cat: SpendingCategory, limit: Double, index: Int) -> some View {
        let spent = store.categorySpent(cat)
        let fraction = store.categoryFraction(cat)
        let remaining = max(limit - spent, 0)
        let over = spent > limit
        let railColor = over ? EcilyDesign.Colors.error : cat.color
        return HStack(spacing: 14) {
            Image(systemName: cat.icon)
                .font(EcilyDesign.Fonts.sans(16, weight: .semibold))
                .foregroundColor(cat.color)
                .frame(width: 42, height: 42)
                .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(cat.color.opacity(0.14)))
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text(store.categoryLabel(cat))
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundStyle(textPrimary)
                        .lineLimit(1)
                    Spacer(minLength: 8)
                    Text(over ? "over budget" : "\(EcilyFormat.currency(remaining)) left")
                        .font(EcilyDesign.Fonts.mono(12, weight: .bold))
                        .foregroundStyle(over ? EcilyDesign.Colors.error : textSecondary)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(cat.color.opacity(0.16))
                        Capsule().fill(railColor)
                            .frame(width: geo.size.width * min(fraction, 1) * (gaugesAppeared ? 1 : 0))
                            .animation(EcilyMotion.fill.delay(0.1 + Double(index) * 0.05), value: gaugesAppeared)
                    }
                }
                .frame(height: 5)
            }
        }
        .padding(.vertical, 11)
        .padding(.horizontal, 14)
        .contentShape(Rectangle())
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.90))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05), lineWidth: 1))
        )
    }

    // MARK: - Recent Transactions

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "RECENT", action: {
                Text("See all")
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
            })
            .padding(.horizontal, 22)

            let recent = Array(store.thisMonthEntries.prefix(8))
            VStack(spacing: 1) {
                ForEach(Array(recent.enumerated()), id: \.element.id) { index, entry in
                    TransactionRow(entry: entry, isDark: isDark, index: index, appeared: appeared)
                        .onTapGesture {
                            showEntryDetail = entry
                        }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(cardFill)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(borderColor, lineWidth: 1))
            )
            .padding(.horizontal, 22)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.14 : 0.09))
                    .frame(width: 80, height: 80)
                Image(systemName: "leaf.fill")
                    .font(EcilyDesign.Fonts.sans(34, weight: .bold))
                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.7))
            }
            VStack(spacing: 6) {
                Text("Nothing logged yet")
                    .font(EcilyDesign.Fonts.display(18, weight: .bold))
                    .foregroundColor(textPrimary)
                Text("Tap the camera or mic below to\nlog your first transaction.")
                    .font(EcilyDesign.Fonts.body(14))
                    .multilineTextAlignment(.center)
                    .foregroundColor(textSecondary)
                    .lineSpacing(2)
            }
        }
        .padding(.horizontal, 40)
    }

    // MARK: - Capture Bar
    // Hierarchy: Screenshot, Receipt, Voice are premium AI-powered capture methods (equal visual weight, larger).
    // Manual is the text fallback — smaller, ghost-styled, at the end.

    private var captureBar: some View {
        HStack(spacing: 8) {
            // Screenshot — highest-value feature (OCR Apple Pay)
            PhotosPicker(selection: $screenshotItem, matching: .screenshots) {
                premiumCaptureLabel(icon: "camera.viewfinder", label: "Screenshot", color: EcilyDesign.Colors.xpBlue)
            }
            .buttonStyle(PressableButtonStyle())
            .onChange(of: screenshotItem) { _, item in
                guard item != nil else { return }
                showOCRSheet = true
            }

            // Receipt scan
            PhotosPicker(selection: $receiptItem, matching: .images) {
                premiumCaptureLabel(icon: "doc.viewfinder", label: "Receipt", color: EcilyDesign.Colors.periwinkle)
            }
            .buttonStyle(PressableButtonStyle())
            .onChange(of: receiptItem) { _, item in
                guard item != nil else { return }
                showReceiptSheet = true
            }

            // Voice — premium, full haptic
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                showVoiceEntry = true
            } label: {
                premiumCaptureLabel(icon: "waveform", label: "Voice", color: budgetHealthColor)
            }
            .buttonStyle(PressableButtonStyle())

            // Divider
            Rectangle()
                .fill(isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.08))
                .frame(width: 1, height: 32)

            // Manual — fallback, ghost style
            Button {
                showAddSheet = true
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "plus")
                        .font(EcilyDesign.Fonts.sans(14, weight: .semibold))
                        .foregroundStyle(isDark ? Color.white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.40))
                    Text("Manual")
                        .font(EcilyDesign.Fonts.display(9, weight: .bold))
                        .tracking(0.4)
                        .foregroundStyle(isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.32))
                }
                .frame(width: 54)
                .padding(.vertical, 10)
            }
            .buttonStyle(PressableButtonStyle())
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(isDark
                            ? EcilyDesign.Colors.darkSurface.opacity(0.88)
                            : Color.white.opacity(0.92))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(budgetHealthColor.opacity(isDark ? 0.20 : 0.15), lineWidth: 1)
                        .animation(.easeInOut(duration: 0.4), value: store.budgetFraction)
                )
                .shadow(color: .black.opacity(isDark ? 0.40 : 0.08), radius: 20, y: 6)
        )
    }

    private func premiumCaptureLabel(icon: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(color.opacity(isDark ? 0.16 : 0.11))
                    .frame(width: 44, height: 38)
                Image(systemName: icon)
                    .font(EcilyDesign.Fonts.sans(16, weight: .semibold))
                    .foregroundStyle(color)
            }
            Text(label)
                .font(EcilyDesign.Fonts.display(9, weight: .bold))
                .tracking(0.5)
                .foregroundStyle(color.opacity(0.80))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
    }


    // MARK: - Helpers

    @ViewBuilder
    private func sectionHeader<V: View>(title: String, @ViewBuilder action: () -> V) -> some View {
        HStack {
            Text(title)
                .font(EcilyDesign.Fonts.display(11, weight: .black))
                .tracking(2.0)
                .foregroundStyle(textSecondary)
            Spacer()
            action()
        }
    }

    @ViewBuilder
    private func sectionHeaderPlain(title: String) -> some View {
        HStack {
            Text(title)
                .font(EcilyDesign.Fonts.display(11, weight: .black))
                .tracking(2.0)
                .foregroundStyle(textSecondary)
            Spacer()
        }
    }
}

// MARK: - Hero Progress Rail

private struct HeroProgressRail: View {
    let fraction: Double
    let color: Color
    let appeared: Bool

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(color.opacity(0.15))
                RoundedRectangle(cornerRadius: 3)
                    .fill(color)
                    .frame(width: geo.size.width * (appeared ? fraction : 0))
                    .animation(EcilyMotion.fill, value: appeared)
                    .animation(EcilyMotion.flow, value: fraction)
            }
        }
    }
}

// MARK: - Category Gauge Card

private struct CategoryGaugeCard: View {
    let category: SpendingCategory
    let spent: Double
    let limit: Double
    let fraction: Double
    let appeared: Bool
    let delay: Double
    let isDark: Bool

    private var gaugeColor: Color {
        if fraction < 0.60 { return category.color }
        if fraction < 0.85 { return EcilyDesign.Colors.warning }
        return EcilyDesign.Colors.error
    }

    private var remaining: Double { max(limit - spent, 0) }
    private var isOver: Bool { spent > limit }

    private var cardFill: Color { isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.88) }
    private var borderCol: Color { isDark ? Color.white.opacity(0.09) : Color.black.opacity(0.07) }
    private var textPrimary: Color { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.48) : Color(hex: "#1A1A1A").opacity(0.44) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Icon + label
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(category.color.opacity(isDark ? 0.20 : 0.13))
                        .frame(width: 32, height: 32)
                    Image(systemName: category.icon)
                        .font(EcilyDesign.Fonts.sans(13, weight: .semibold))
                        .foregroundStyle(category.color)
                }
                Text(category.label)
                    .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }

            // Arc gauge
            ArcGauge(fraction: appeared ? fraction : 0, color: gaugeColor, delay: delay)
                .frame(height: 6)

            // Remaining / over
            if isOver {
                Text("Over \(EcilyFormat.currency(spent - limit))")
                    .font(EcilyDesign.Fonts.mono(12, weight: .bold))
                    .foregroundStyle(EcilyDesign.Colors.error)
            } else {
                Text("\(EcilyFormat.currency(remaining)) left")
                    .font(EcilyDesign.Fonts.mono(13, weight: .bold))
                    .foregroundStyle(textPrimary)
                    .contentTransition(.numericText(countsDown: true))
            }

            Text("of \(EcilyFormat.currency(limit))")
                .font(EcilyDesign.Fonts.display(11))
                .foregroundStyle(textSecondary)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
                .fill(cardFill)
                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg)
                    .stroke(fraction >= 1.0 ? EcilyDesign.Colors.error.opacity(0.35) : borderCol, lineWidth: 1))
                .shadow(color: fraction >= 1.0
                    ? EcilyDesign.Colors.error.opacity(isDark ? 0.12 : 0.06)
                    : .black.opacity(isDark ? 0.16 : 0.04), radius: 10, y: 3)
        )
        .contentShape(RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous))
    }
}

// MARK: - Arc Gauge (horizontal fill bar with gradient)

private struct ArcGauge: View {
    let fraction: Double
    let color: Color
    let delay: Double

    @State private var animFraction: Double = 0

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(color.opacity(0.15))
                RoundedRectangle(cornerRadius: 3)
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.7), color],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * animFraction)
            }
        }
        .onAppear {
            withAnimation(EcilyMotion.fill.delay(delay)) {
                animFraction = fraction
            }
        }
        .onChange(of: fraction) { _, newVal in
            withAnimation(EcilyMotion.flow) {
                animFraction = newVal
            }
        }
    }
}

// MARK: - Transaction Row

private struct TransactionRow: View {
    let entry: SpendingEntry
    let isDark: Bool
    let index: Int
    let appeared: Bool

    private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.48) : Color(hex: "#1A1A1A").opacity(0.44) }

    private var dateStr: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMM d"
        return fmt.string(from: entry.date)
    }

    var body: some View {
        HStack(spacing: 12) {
            // Category icon
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(entry.category.color.opacity(isDark ? 0.18 : 0.11))
                    .frame(width: 38, height: 38)
                Image(systemName: entry.category.icon)
                    .font(EcilyDesign.Fonts.sans(15, weight: .semibold))
                    .foregroundStyle(entry.category.color)
            }

            // Note + category
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.note.isEmpty ? entry.category.label : entry.note)
                    .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .lineLimit(1)
                Text("\(entry.category.label) · \(dateStr)")
                    .font(EcilyDesign.Fonts.body(12))
                    .foregroundColor(textSecondary)
            }

            Spacer()

            // Amount — always negative (spending)
            Text("-\(EcilyFormat.currency(entry.amount))")
                .font(EcilyDesign.Fonts.mono(14, weight: .bold))
                .foregroundStyle(textPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .contentShape(Rectangle())
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 8)
        .animation(EcilyMotion.slam.delay(Double(index) * 0.06), value: appeared)
    }
}

// MARK: - Add Transaction Sheet

struct AddTransactionSheet: View {
    @EnvironmentObject private var store: SpendingStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var amountText: String = ""
    @State private var note: String = ""
    @State private var selectedCategory: SpendingCategory = .food
    @FocusState private var amountFocused: Bool

    private var isDark: Bool { colorScheme == .dark }
    private var amount: Double { Double(amountText.filter { $0.isNumber || $0 == "." }) ?? 0 }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? EcilyDesign.Colors.darkBase : Color(hex: "#F5F8F5"))
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Amount field
                        VStack(spacing: 6) {
                            Text("Amount")
                                .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                                .tracking(1.4)
                                .foregroundStyle(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.40))
                                .frame(maxWidth: .infinity, alignment: .leading)

                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                Text("$")
                                    .font(EcilyDesign.Fonts.display(28, weight: .black))
                                    .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                                TextField("0.00", text: $amountText)
                                    .font(EcilyDesign.Fonts.mono(42, weight: .black))
                                    .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                                    .keyboardType(.decimalPad)
                                    .focused($amountFocused)
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.88))
                                    .overlay(RoundedRectangle(cornerRadius: 16)
                                        .stroke(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.07), lineWidth: 1))
                            )
                        }

                        // Note field
                        VStack(spacing: 6) {
                            Text("Note (optional)")
                                .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                                .tracking(1.4)
                                .foregroundStyle(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.40))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            TextField("e.g. Chipotle lunch", text: $note)
                                .font(EcilyDesign.Fonts.body(16))
                                .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.88))
                                        .overlay(RoundedRectangle(cornerRadius: 14)
                                            .stroke(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.07), lineWidth: 1))
                                )
                        }

                        // Category picker
                        VStack(spacing: 8) {
                            Text("Category")
                                .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                                .tracking(1.4)
                                .foregroundStyle(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.40))
                                .frame(maxWidth: .infinity, alignment: .leading)

                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 8) {
                                ForEach(SpendingCategory.allCases, id: \.self) { cat in
                                    categoryChip(cat)
                                }
                            }
                        }

                        // Log button
                        Button {
                            logEntry()
                        } label: {
                            Text("Log Transaction")
                                .font(EcilyDesign.Fonts.display(16, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(amount > 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.wallStreetGreen.opacity(0.35))
                                )
                        }
                        .buttonStyle(PressableButtonStyle())
                        .disabled(amount <= 0)
                        .padding(.top, 4)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("New Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationCornerRadius(32)
        .presentationDragIndicator(.visible)
        .onAppear { amountFocused = true }
    }

    private func categoryChip(_ cat: SpendingCategory) -> some View {
        let isSelected = selectedCategory == cat
        return Button {
            withAnimation(EcilyMotion.toggle) {
                selectedCategory = cat
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            VStack(spacing: 4) {
                Image(systemName: cat.icon)
                    .font(EcilyDesign.Fonts.sans(16, weight: .semibold))
                    .foregroundStyle(isSelected ? cat.color : (isDark ? .white.opacity(0.42) : Color.black.opacity(0.35)))
                Text(cat.label)
                    .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                    .foregroundStyle(isSelected ? cat.color : (isDark ? .white.opacity(0.38) : Color.black.opacity(0.32)))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? cat.color.opacity(isDark ? 0.18 : 0.11) : (isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.82)))
                    .overlay(RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? cat.color.opacity(0.40) : (isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.07)), lineWidth: 1))
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func logEntry() {
        guard amount > 0 else { return }
        let entry = SpendingEntry(
            amount: amount,
            category: selectedCategory,
            note: note.trimmingCharacters(in: .whitespaces),
            date: Date()
        )
        store.add(entry)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        dismiss()
    }
}

// MARK: - Voice Entry Sheet

struct VoiceEntrySheet: View {
    @EnvironmentObject private var store: SpendingStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @StateObject private var speech = SpeechRecognizer()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var parsed: (amount: Double, category: SpendingCategory, note: String)? = nil
    @State private var pulseScale: CGFloat = 1.0

    private var isDark: Bool { colorScheme == .dark }
    private var isListening: Bool { speech.isListening }
    private var transcript: String { speech.transcript }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? EcilyDesign.Colors.darkBase : Color(hex: "#F5F8F5")).ignoresSafeArea()

                VStack(spacing: 32) {
                    Spacer()

                    // Mic button
                    Button {
                        toggleListening()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(EcilyDesign.Colors.wallStreetGreen.opacity(isListening ? 0.20 : 0.12))
                                .frame(width: 120, height: 120)
                                .scaleEffect(pulseScale)

                            Circle()
                                .fill(EcilyDesign.Colors.wallStreetGreen.opacity(isListening ? 0.35 : 0.18))
                                .frame(width: 90, height: 90)

                            Image(systemName: isListening ? "waveform" : "mic.fill")
                                .font(EcilyDesign.Fonts.sans(36, weight: .bold))
                                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                                .symbolEffect(.pulse, options: .repeating, isActive: isListening)
                        }
                    }
                    .buttonStyle(PressableButtonStyle())

                    Text(isListening ? "Listening…" : "Tap to speak")
                        .font(EcilyDesign.Fonts.display(18, weight: .bold))
                        .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))

                    if !transcript.isEmpty {
                        Text(transcript)
                            .font(EcilyDesign.Fonts.body(14))
                            .foregroundColor(isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.50))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }

                    Text("Try: \"Spent twelve dollars on coffee\"")
                        .font(EcilyDesign.Fonts.body(13))
                        .foregroundStyle(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.32))

                    if let p = parsed {
                        parsedPreview(p)
                            .transition(.opacity.combined(with: .offset(y: 10)))
                    }

                    Spacer()
                }
                .padding(.horizontal, 24)
                .animation(EcilyMotion.slam, value: isListening)
                .animation(EcilyMotion.slam, value: parsed != nil)
            }
            .navigationTitle("Voice Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                if parsed != nil {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Log") { logParsed() }
                            .fontWeight(.bold)
                            .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                    }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationCornerRadius(32)
        .presentationDragIndicator(.visible)
        .onChange(of: speech.isListening) { _, listening in
            if listening {
                if !reduceMotion {   // mic ring rests still under Reduce Motion
                    withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) { pulseScale = 1.12 }
                }
            } else {
                withAnimation(.easeOut(duration: 0.3)) { pulseScale = 1.0 }
                parseTranscript()
            }
        }
        .onDisappear { speech.stop() }
        .alert("Microphone access needed", isPresented: $speech.permissionDenied) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Turn on Microphone and Speech Recognition in Settings to log spending by voice.")
        }
    }

    private func parsedPreview(_ p: (amount: Double, category: SpendingCategory, note: String)) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(p.category.color.opacity(0.16))
                    .frame(width: 40, height: 40)
                Image(systemName: p.category.icon)
                    .foregroundStyle(p.category.color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(p.note.isEmpty ? p.category.label : p.note)
                    .font(EcilyDesign.Fonts.display(15, weight: .bold))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Text(p.category.label)
                    .font(EcilyDesign.Fonts.body(12))
                    .foregroundColor(isDark ? .white.opacity(0.48) : Color(hex: "#1A1A1A").opacity(0.44))
            }
            Spacer()
            Text(EcilyFormat.currency(p.amount))
                .font(EcilyDesign.Fonts.mono(17, weight: .black))
                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isDark ? Color.white.opacity(0.07) : Color.white.opacity(0.88))
                .overlay(RoundedRectangle(cornerRadius: 16)
                    .stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.30), lineWidth: 1))
        )
        .padding(.horizontal, 8)
    }

    private func toggleListening() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        if speech.isListening {
            speech.stop()
            return
        }
        parsed = nil
        speech.requestPermission { granted in
            guard granted else { return }
            speech.start()
        }
    }

    private func parseTranscript() {
        guard let p = VoiceEntryParser.parse(speech.transcript) else { return }
        withAnimation(EcilyMotion.slam) { parsed = p }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    private func logParsed() {
        guard let p = parsed else { return }
        let entry = SpendingEntry(amount: p.amount, category: p.category, note: p.note, date: Date())
        store.add(entry)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        dismiss()
    }
}

// MARK: - Savings Goals Sheet

struct SavingsGoalsSheet: View {
    @EnvironmentObject private var store: SpendingStore
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var showNewGoal = false
    @State private var selectedGoal: SavingsGoal? = nil
    @State private var savedFlash = false
    @State private var appeared = false
    @StateObject private var choreo = ChoreoBag()

    private var isDark: Bool { colorScheme == .dark }
    private var accent: Color { userVM.accentColor }
    private var textPrimary: Color { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var textTertiary: Color { isDark ? .white.opacity(0.30) : Color(hex: "#1A1A1A").opacity(0.30) }
    private var totalSaved: Double { store.savingsGoals.reduce(0) { $0 + $1.savedAmount } }
    private var totalTarget: Double { store.savingsGoals.reduce(0) { $0 + $1.targetAmount } }

    /// The single goal we celebrate at the top — closest to done, else the first.
    private var leadGoal: SavingsGoal? { closestGoal ?? store.savingsGoals.first }
    private var otherGoals: [SavingsGoal] { sortedGoals.filter { $0.id != leadGoal?.id } }

    private func select(_ goal: SavingsGoal) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        selectedGoal = goal
    }

    /// Incomplete goals first (closest-to-done leading for momentum), completed last.
    private var sortedGoals: [SavingsGoal] {
        store.savingsGoals.sorted { a, b in
            a.isComplete != b.isComplete ? !a.isComplete : a.progress > b.progress
        }
    }
    private var closestGoal: SavingsGoal? {
        store.savingsGoals.filter { !$0.isComplete }.max(by: { $0.progress < $1.progress })
    }
    private func suggestedSave(for goal: SavingsGoal) -> Double {
        let chunk = (store.unspentThisMonth / 5).rounded(.down) * 5   // tidy to $5
        return max(5, min(chunk, goal.remaining))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase).ignoresSafeArea()
                atmosphere.ignoresSafeArea()

                if store.savingsGoals.isEmpty {
                    emptyState
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 30) {
                            if let lead = leadGoal { heroSection(lead) }

                            if let g = closestGoal, store.unspentThisMonth >= 5 {
                                foundMoneyCard(for: g)
                                    .opacity(appeared ? 1 : 0)
                                    .offset(y: appeared ? 0 : 12)
                                    .animation(EcilyMotion.flow.delay(0.10), value: appeared)
                            }

                            VStack(alignment: .leading, spacing: 12) {
                                if !otherGoals.isEmpty { sectionLabel("YOUR GOALS") }
                                ForEach(Array(otherGoals.enumerated()), id: \.element.id) { idx, goal in
                                    Button { select(goal) } label: { goalRow(goal) }
                                        .buttonStyle(PressableButtonStyle())
                                        .opacity(appeared ? 1 : 0)
                                        .offset(y: appeared ? 0 : 12)
                                        .animation(EcilyMotion.flow.delay(0.14 + Double(idx) * 0.06), value: appeared)
                                }
                                newGoalButton
                            }

                            if closestGoal != nil { roundUpCard }
                            if totalSaved >= 10 { growthCard }
                        }
                        .padding(.horizontal, 22)
                        .padding(.top, 6)
                        .padding(.bottom, 44)
                    }
                    .onAppear { appeared = true }
                }
            }
            .navigationTitle("Savings Goals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        showNewGoal = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .foregroundStyle(accent)
                }
            }
        }
        .presentationDetents([.large])
        .presentationCornerRadius(32)
        .presentationDragIndicator(.visible)
        .sheet(isPresented: $showNewGoal) {
            NewGoalSheet()
                .environmentObject(store)
                .environmentObject(userVM)
        }
        .sheet(item: $selectedGoal) { goal in
            GoalDetailSheet(goal: goal)
                .environmentObject(store)
                .environmentObject(userVM)
        }
        .onDisappear { choreo.cancelAll() }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Image(systemName: "target")
                .font(EcilyDesign.Fonts.sans(52, weight: .light))
                .foregroundStyle(accent.opacity(0.55))
            VStack(spacing: 6) {
                Text("No goals yet")
                    .font(EcilyDesign.Fonts.display(22, weight: .bold))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Text("Set a goal — AirPods, a concert, a car — and watch your savings climb.")
                    .font(EcilyDesign.Fonts.body(14))
                    .foregroundStyle(isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45))
                    .multilineTextAlignment(.center)
            }
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                showNewGoal = true
            } label: {
                Label("Create a goal", systemImage: "plus")
                    .font(EcilyDesign.Fonts.display(15, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 22).frame(height: 48)
                    .background(Capsule().fill(accent))
            }
            .buttonStyle(PressableButtonStyle())
        }
        .padding(40)
    }

    // Atmospheric accent gradient — ties the surface to the user's theme.
    private var atmosphere: some View {
        LinearGradient(
            colors: isDark
                ? [accent.opacity(0.42), accent.opacity(0.06), .clear]
                : [accent.opacity(0.24), accent.opacity(0.03), .clear],
            startPoint: .topLeading,
            endPoint: UnitPoint(x: 0.9, y: 0.78)
        )
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(EcilyDesign.Typography.caption(.black)).tracking(1.8)
            .foregroundColor(textTertiary)
    }

    // The signature: the lead goal as a living progress ring + floating mono stats.
    private func heroSection(_ goal: SavingsGoal) -> some View {
        Button { select(goal) } label: {
            HStack(alignment: .center, spacing: 20) {
                progressRing(goal)
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(goal.isComplete ? "COMPLETE" : "CLOSEST GOAL")
                            .font(EcilyDesign.Fonts.display(10, weight: .black)).tracking(1.8)
                            .foregroundColor(goal.isComplete ? EcilyDesign.Colors.success : accent)
                        Text(goal.name)
                            .font(EcilyDesign.Fonts.display(23, weight: .bold))
                            .foregroundColor(textPrimary)
                            .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                        Text("\(EcilyFormat.currency(goal.savedAmount)) / \(EcilyFormat.currency(goal.targetAmount))")
                            .font(EcilyDesign.Fonts.mono(13, weight: .bold))
                            .foregroundColor(textSecondary)
                            .contentTransition(.numericText())
                    }
                    heroStats(goal)
                }
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableButtonStyle())
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 14)
        .animation(EcilyMotion.transition, value: appeared)
    }

    private func progressRing(_ goal: SavingsGoal) -> some View {
        let ringColor = goal.isComplete ? EcilyDesign.Colors.success : accent
        return ZStack {
            Circle()
                .stroke(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06), lineWidth: 12)
            Circle()
                .trim(from: 0, to: appeared ? max(goal.progress, 0.001) : 0)
                .stroke(ringColor, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: ringColor.opacity(isDark ? 0.35 : 0.16), radius: 7, y: 0)
                .animation(EcilyMotion.fill.delay(0.12), value: appeared)
            VStack(spacing: 1) {
                Image(systemName: goal.iconName)
                    .font(EcilyDesign.Fonts.sans(20, weight: .semibold))
                    .foregroundColor(ringColor)
                Text("\(Int(goal.progress * 100))%")
                    .font(EcilyDesign.Fonts.display(23, weight: .black).monospacedDigit())
                    .foregroundColor(textPrimary)
                    .contentTransition(.numericText())
            }
        }
        .frame(width: 130, height: 130)
    }

    private func heroStats(_ goal: SavingsGoal) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            if streakWeeks > 0 {
                miniStat(icon: "flame.fill", text: "\(streakWeeks)-week saving streak")
            }
            if let weekly = goal.weeklyNeeded(), weekly > 0 {
                miniStat(icon: "calendar", text: "\(EcilyFormat.currency(weekly))/wk to deadline")
            } else if !goal.isComplete, let finish = goal.projectedFinish() {
                miniStat(icon: "flag.checkered", text: "On track for \(finish.formatted(.dateTime.month(.abbreviated).day()))")
            }
            if store.autoSaveRules[goal.id] != nil {
                miniStat(icon: "clock.arrow.circlepath", text: "Auto-save on")
            }
        }
    }

    private func miniStat(icon: String, text: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: icon)
                .font(EcilyDesign.Fonts.sans(11, weight: .semibold))
                .foregroundColor(accent).frame(width: 14)
            Text(text)
                .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                .foregroundColor(textSecondary)
        }
    }

    // Teaches compounding (better than Greenlight: it explains the why).
    private var growthCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(EcilyDesign.Fonts.sans(16, weight: .semibold)).foregroundColor(accent)
                .frame(width: 34, height: 34).background(Circle().fill(accent.opacity(0.14)))
            VStack(alignment: .leading, spacing: 2) {
                Text("Imagine it earning 4%")
                    .font(EcilyDesign.Typography.label(.bold))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Text("In a 4% high-yield account, this would grow to \(EcilyFormat.currency(projectedYear)) in a year — +\(EcilyFormat.currency(projectedGain)) for doing nothing.")
                    .font(EcilyDesign.Typography.caption(.medium))
                    .foregroundColor(isDark ? .white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.5))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(accent.opacity(isDark ? 0.10 : 0.07))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(accent.opacity(0.22), lineWidth: 1)))
    }

    // Dashboard metrics
    private var streakWeeks: Int {
        let cal = Calendar.current
        func key(_ d: Date) -> Int { cal.component(.yearForWeekOfYear, from: d) * 100 + cal.component(.weekOfYear, from: d) }
        let weeks = Set(store.contributions.map { key($0.date) })
        guard !weeks.isEmpty else { return 0 }
        var cursor = Date()
        if !weeks.contains(key(cursor)) {   // grace for an in-progress week
            cursor = cal.date(byAdding: .weekOfYear, value: -1, to: cursor) ?? cursor
        }
        var count = 0
        while weeks.contains(key(cursor)) {
            count += 1
            cursor = cal.date(byAdding: .weekOfYear, value: -1, to: cursor) ?? cursor
        }
        return count
    }

    private var projectedYear: Double { totalSaved * pow(1 + 0.04 / 12, 12) }
    private var projectedGain: Double { projectedYear - totalSaved }

    private var newGoalButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            showNewGoal = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus.circle.fill")
                Text("New goal")
                    .font(EcilyDesign.Fonts.display(15, weight: .bold))
            }
            .foregroundColor(accent)
            .frame(maxWidth: .infinity).frame(height: 50)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(accent.opacity(0.4), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])))
        }
        .buttonStyle(PressableButtonStyle())
    }

    // "Found money" — connects spending headroom to saving in one tap.
    private func foundMoneyCard(for goal: SavingsGoal) -> some View {
        let amount = suggestedSave(for: goal)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(EcilyDesign.Fonts.sans(16, weight: .semibold))
                    .foregroundColor(accent)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(accent.opacity(0.14)))
                VStack(alignment: .leading, spacing: 2) {
                    Text("You've got room to save")
                        .font(EcilyDesign.Fonts.display(14, weight: .bold))
                        .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                    Text("\(EcilyFormat.currency(store.unspentThisMonth)) under budget this month")
                        .font(EcilyDesign.Fonts.display(12, weight: .medium))
                        .foregroundColor(isDark ? .white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.5))
                }
                Spacer()
            }
            Button {
                quickSave(amount, to: goal)
            } label: {
                HStack(spacing: 6) {
                    if savedFlash { Image(systemName: "checkmark.circle.fill") }
                    Text(savedFlash ? "Saved" : "Save \(EcilyFormat.currency(amount)) toward \(goal.name)")
                }
                .font(EcilyDesign.Fonts.display(14, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity).frame(height: 44)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(accent))
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(savedFlash)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(accent.opacity(isDark ? 0.10 : 0.07))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(accent.opacity(0.25), lineWidth: 1)))
    }

    private func quickSave(_ amount: Double, to goal: SavingsGoal) {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation(EcilyMotion.flow) {
            store.contribute(to: goal.id, amount: amount, source: .foundMoney)
            savedFlash = true
        }
        choreo.run(after: 1.6) {
            withAnimation { savedFlash = false }
        }
    }

    // Acorns-style round-up: bank the spare change from each purchase.
    private var roundUpCard: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "centsign.circle.fill")
                    .font(EcilyDesign.Fonts.sans(16, weight: .semibold))
                    .foregroundColor(accent)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(accent.opacity(0.14)))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Round up purchases")
                        .font(EcilyDesign.Fonts.display(14, weight: .bold))
                        .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                    Text("Save the spare change every time you log a buy")
                        .font(EcilyDesign.Fonts.display(12, weight: .medium))
                        .foregroundColor(isDark ? .white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.5))
                }
                Spacer()
                Toggle("", isOn: Binding(
                    get: { store.roundUpEnabled },
                    set: { store.setRoundUp(enabled: $0) }
                ))
                .labelsHidden()
                .tint(accent)
            }
            if store.roundUpEnabled {
                Menu {
                    ForEach(store.savingsGoals.filter { !$0.isComplete }) { g in
                        Button(g.name) { store.setRoundUp(enabled: true, goalID: g.id) }
                    }
                } label: {
                    HStack {
                        Text("Into")
                            .font(EcilyDesign.Typography.label(.medium))
                            .foregroundColor(isDark ? .white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.5))
                        Spacer()
                        Text(roundUpGoalName)
                            .font(EcilyDesign.Typography.label(.bold))
                            .foregroundColor(accent)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(EcilyDesign.Fonts.sans(10, weight: .semibold))
                            .foregroundColor(accent)
                    }
                    .padding(.horizontal, 12).frame(height: 40)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04)))
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.92))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05), lineWidth: 1)))
    }

    private var roundUpGoalName: String {
        if let id = store.roundUpGoalID, let g = store.savingsGoals.first(where: { $0.id == id }) {
            return g.name
        }
        return "Pick a goal"
    }

    private func goalRow(_ goal: SavingsGoal) -> some View {
        let goalColor = goal.isComplete ? EcilyDesign.Colors.success : accent
        return HStack(spacing: 14) {
            // Mini progress ring — echoes the hero, smaller.
            ZStack {
                Circle().stroke(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06), lineWidth: 4)
                Circle()
                    .trim(from: 0, to: appeared ? max(goal.progress, 0.001) : 0)
                    .stroke(goalColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(EcilyMotion.fill.delay(0.22), value: appeared)
                Image(systemName: goal.iconName)
                    .font(EcilyDesign.Fonts.sans(14, weight: .semibold))
                    .foregroundColor(goalColor)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text(goal.name)
                    .font(EcilyDesign.Fonts.display(15, weight: .bold))
                    .foregroundColor(textPrimary)
                    .lineLimit(1)
                Text("\(EcilyFormat.currency(goal.savedAmount)) of \(EcilyFormat.currency(goal.targetAmount))")
                    .font(EcilyDesign.Fonts.mono(12, weight: .semibold))
                    .foregroundColor(textSecondary)
            }
            Spacer(minLength: 8)
            if goal.isComplete {
                Image(systemName: "checkmark.seal.fill")
                    .font(EcilyDesign.Fonts.sans(17, weight: .regular))
                    .foregroundColor(EcilyDesign.Colors.success)
            } else {
                Text("\(Int(goal.progress * 100))%")
                    .font(EcilyDesign.Fonts.mono(14, weight: .black))
                    .foregroundColor(textPrimary)
            }
            Image(systemName: "chevron.right")
                .font(EcilyDesign.Fonts.sans(12, weight: .semibold))
                .foregroundColor(textTertiary)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .contentShape(Rectangle())
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.88))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05), lineWidth: 1))
        )
    }
}

// MARK: - Entry Detail Sheet (stub)

struct EntryDetailSheet: View {
    let entry: SpendingEntry
    @EnvironmentObject private var store: SpendingStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? EcilyDesign.Colors.darkBase : Color(hex: "#F5F8F5")).ignoresSafeArea()
                VStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .fill(entry.category.color.opacity(isDark ? 0.18 : 0.12))
                            .frame(width: 72, height: 72)
                        Image(systemName: entry.category.icon)
                            .font(EcilyDesign.Fonts.sans(30, weight: .semibold))
                            .foregroundStyle(entry.category.color)
                    }
                    .padding(.top, 8)

                    Text(EcilyFormat.currency(entry.amount))
                        .font(EcilyDesign.Fonts.mono(42, weight: .black))
                        .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))

                    if !entry.note.isEmpty {
                        Text(entry.note)
                            .font(EcilyDesign.Fonts.display(16, weight: .semibold))
                            .foregroundStyle(isDark ? .white.opacity(0.65) : Color(hex: "#1A1A1A").opacity(0.60))
                    }

                    Text(entry.category.label)
                        .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                        .tracking(1.4)
                        .foregroundStyle(entry.category.color)

                    Spacer()

                    Button(role: .destructive) {
                        store.delete(id: entry.id)
                        dismiss()
                    } label: {
                        Label("Delete Transaction", systemImage: "trash")
                            .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                            .foregroundStyle(EcilyDesign.Colors.error)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(EcilyDesign.Colors.error.opacity(0.10))
                                    .overlay(RoundedRectangle(cornerRadius: 14)
                                        .stroke(EcilyDesign.Colors.error.opacity(0.25), lineWidth: 1))
                            )
                    }
                    .buttonStyle(PressableButtonStyle())
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
                .padding(.horizontal, 24)
            }
            .navigationTitle("Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationCornerRadius(32)
        .presentationDragIndicator(.visible)
    }
}

// MARK: - OCR Review Sheet

enum OCRMode { case screenshot, receipt }

struct OCRReviewSheet: View {
    @Binding var pickerItem: PhotosPickerItem?
    let mode: OCRMode
    @EnvironmentObject private var store: SpendingStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var image: UIImage? = nil
    @State private var isProcessing = false
    @State private var rawText = ""
    @State private var parsedAmount: Double = 0
    @State private var parsedNote: String = ""
    @State private var selectedCategory: SpendingCategory = .shopping
    @State private var amountText: String = ""
    @State private var errorMessage: String? = nil

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? EcilyDesign.Colors.darkBase : Color(hex: "#F5F8F5")).ignoresSafeArea()

                if isProcessing {
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.4)
                            .tint(EcilyDesign.Colors.wallStreetGreen)
                        Text("Reading \(mode == .screenshot ? "screenshot" : "receipt")…")
                            .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                            .foregroundStyle(isDark ? .white.opacity(0.65) : Color(hex: "#1A1A1A").opacity(0.55))
                    }
                } else if let msg = errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(EcilyDesign.Fonts.sans(40, weight: .light))
                            .foregroundStyle(EcilyDesign.Colors.error)
                        Text(msg)
                            .font(EcilyDesign.Fonts.body(14))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(isDark ? .white.opacity(0.60) : Color(hex: "#1A1A1A").opacity(0.55))
                            .padding(.horizontal, 32)
                        Button("Enter Manually") { dismiss() }
                            .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                            .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                    }
                } else {
                    reviewForm
                }
            }
            .navigationTitle(mode == .screenshot ? "Apple Pay Screenshot" : "Receipt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Log") { logEntry() }
                        .fontWeight(.bold)
                        .foregroundStyle(parsedAmount > 0 ? EcilyDesign.Colors.wallStreetGreen : Color.secondary)
                        .disabled(parsedAmount <= 0)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationCornerRadius(32)
        .presentationDragIndicator(.visible)
        .task { await loadAndScan() }
    }

    private var reviewForm: some View {
        ScrollView {
            VStack(spacing: 18) {
                // Privacy reassurance — OCR is on-device; the photo is never stored.
                HStack(spacing: 8) {
                    Image(systemName: "lock.shield.fill")
                        .font(EcilyDesign.Fonts.sans(13, weight: .semibold))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                    Text("Scanned on your device. The photo and any card numbers are never uploaded or saved.")
                        .font(EcilyDesign.Fonts.body(11))
                        .foregroundStyle(isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.5))
                    Spacer(minLength: 0)
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 12)
                    .fill(EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.12 : 0.08)))

                // Amount
                VStack(alignment: .leading, spacing: 6) {
                    Text("AMOUNT")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .tracking(1.8)
                        .foregroundStyle(isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.38))
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("$")
                            .font(EcilyDesign.Fonts.display(24, weight: .black))
                            .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        TextField("0.00", text: $amountText)
                            .font(EcilyDesign.Fonts.mono(36, weight: .black))
                            .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                            .keyboardType(.decimalPad)
                            .onChange(of: amountText) { _, v in
                                parsedAmount = Double(v.filter { $0.isNumber || $0 == "." }) ?? 0
                            }
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.88))
                            .overlay(RoundedRectangle(cornerRadius: 14)
                                .stroke(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.07), lineWidth: 1))
                    )
                }

                // Note
                VStack(alignment: .leading, spacing: 6) {
                    Text("MERCHANT / NOTE")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .tracking(1.8)
                        .foregroundStyle(isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.38))
                    TextField("e.g. Starbucks", text: $parsedNote)
                        .font(EcilyDesign.Fonts.body(15))
                        .foregroundStyle(isDark ? .white : Color(hex: "#1A1A1A"))
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.88))
                                .overlay(RoundedRectangle(cornerRadius: 12)
                                    .stroke(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.07), lineWidth: 1))
                        )
                }

                // Category picker — compact 3-column grid
                VStack(alignment: .leading, spacing: 8) {
                    Text("CATEGORY")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .tracking(1.8)
                        .foregroundStyle(isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.38))
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(SpendingCategory.allCases, id: \.self) { cat in
                            ocrCategoryChip(cat)
                        }
                    }
                }

                // Raw OCR text (collapsed, for debugging)
                if !rawText.isEmpty {
                    DisclosureGroup("Raw scan text") {
                        Text(rawText)
                            .font(EcilyDesign.Fonts.mono(11, weight: .regular))
                            .foregroundStyle(isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.38))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundStyle(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.40))
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isDark ? Color.white.opacity(0.04) : Color.white.opacity(0.70))
                    )
                }
            }
            .padding(20)
        }
    }

    private func ocrCategoryChip(_ cat: SpendingCategory) -> some View {
        let isSelected = selectedCategory == cat
        let bg: Color = isSelected ? cat.color.opacity(isDark ? 0.20 : 0.13) : (isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.80))
        let stroke: Color = isSelected ? cat.color.opacity(0.40) : (isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.07))
        let fg: Color = isSelected ? cat.color : (isDark ? Color.white.opacity(0.42) : Color.black.opacity(0.36))
        return Button {
            withAnimation(EcilyMotion.toggle) { selectedCategory = cat }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            VStack(spacing: 4) {
                Image(systemName: cat.icon).font(EcilyDesign.Fonts.sans(15, weight: .semibold)).foregroundStyle(fg)
                Text(cat.label).font(EcilyDesign.Fonts.display(10, weight: .semibold)).foregroundStyle(fg).lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background(RoundedRectangle(cornerRadius: 11).fill(bg).overlay(RoundedRectangle(cornerRadius: 11).stroke(stroke, lineWidth: 1)))
        }
        .buttonStyle(PressableButtonStyle())
    }

    // MARK: - Vision OCR

    private func loadAndScan() async {
        isProcessing = true
        defer { isProcessing = false }

        guard let item = pickerItem,
              let data = try? await item.loadTransferable(type: Data.self),
              let uiImage = UIImage(data: data) else {
            errorMessage = "Couldn't load the image. Try again or enter manually."
            return
        }
        image = uiImage

        // Run Vision text recognition
        let extracted = await recognizeText(in: uiImage)
        rawText = extracted

        if extracted.isEmpty {
            errorMessage = "No text found in this image. Try a clearer photo or enter manually."
            return
        }

        // Parse amount and merchant from extracted text
        let (amount, note, category) = parse(text: extracted)
        parsedAmount = amount
        parsedNote   = note
        selectedCategory = category
        amountText = amount > 0 ? String(format: "%.2f", amount) : ""
    }

    private func recognizeText(in image: UIImage) async -> String {
        await withCheckedContinuation { continuation in
            guard let cgImage = image.cgImage else {
                continuation.resume(returning: "")
                return
            }
            let request = VNRecognizeTextRequest { req, _ in
                let lines = (req.results as? [VNRecognizedTextObservation])?.compactMap {
                    $0.topCandidates(1).first?.string
                } ?? []
                continuation.resume(returning: lines.joined(separator: "\n"))
            }
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            try? handler.perform([request])
        }
    }

    /// Extracts the largest dollar amount, merchant name, and guesses a category
    private func parse(text: String) -> (Double, String, SpendingCategory) {
        let lines = text.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }

        // Find the largest dollar amount (Apple Pay shows total prominently)
        let amountPattern = /\$?\s*(\d{1,4}(?:[.,]\d{2,3})*(?:[.,]\d{2}))/
        var amounts: [Double] = []
        for line in lines {
            for match in line.matches(of: amountPattern) {
                let raw = String(match.1).replacingOccurrences(of: ",", with: "")
                if let v = Double(raw) { amounts.append(v) }
            }
        }
        let amount = amounts.max() ?? 0

        // Merchant: first non-empty line that isn't a number, date, generic receipt
        // label, or anything resembling sensitive data (card/account numbers, names).
        let skipKeywords = ["apple pay", "payment", "receipt", "total", "amount", "date",
                            "time", "approved", "card", "visa", "mastercard", "amex",
                            "discover", "debit", "credit", "acct", "account", "member",
                            "auth", "ref", "aid", "tvr", "chip", "cardholder", "name",
                            "balance", "change", "subtotal", "tax", "tip", "cashier"]
        let merchantRaw = lines.first { line in
            guard !line.isEmpty, line.count > 2 else { return false }
            let lower = line.lowercased()
            if line.first?.isNumber ?? false { return false }
            if skipKeywords.contains(where: { lower.hasPrefix($0) }) { return false }
            if containsSensitiveNumber(line) { return false }   // never use a card/acct line
            return true
        } ?? ""
        let merchant = redactPII(merchantRaw)

        // Category guessing runs on the text in memory only — it is never stored.
        let category = guessCategory(from: merchant + " " + text)

        return (amount, merchant, category)
    }

    /// True if a line contains a long digit run (card/account/phone) or a masked PAN.
    private func containsSensitiveNumber(_ s: String) -> Bool {
        s.range(of: #"\d[\d \-]{10,}\d"#, options: .regularExpression) != nil
            || s.range(of: #"(?i)[x*•]{2,}\s*\d{2,4}"#, options: .regularExpression) != nil
    }

    /// Strips card/account numbers and masked PANs from text before it can be saved.
    private func redactPII(_ s: String) -> String {
        var out = s
        out = out.replacingOccurrences(of: #"\d[\d \-]{10,}\d"#, with: "", options: .regularExpression)
        out = out.replacingOccurrences(of: #"(?i)[x*•]{2,}\s*\d{2,4}"#, with: "", options: .regularExpression)
        return out.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func guessCategory(from text: String) -> SpendingCategory {
        let t = text.lowercased()
        if t.contains("starbucks") || t.contains("coffee") || t.contains("chipotle") ||
           t.contains("mcdonald") || t.contains("subway") || t.contains("doordash") ||
           t.contains("uber eat") || t.contains("grubhub") || t.contains("pizza") ||
           t.contains("restaurant") || t.contains("cafe") || t.contains("bakery") { return .food }
        if t.contains("uber") || t.contains("lyft") || t.contains("gas") ||
           t.contains("shell") || t.contains("chevron") || t.contains("transit") ||
           t.contains("mta") || t.contains("metro") || t.contains("train") { return .transport }
        if t.contains("amazon") || t.contains("target") || t.contains("walmart") ||
           t.contains("zara") || t.contains("h&m") || t.contains("nike") ||
           t.contains("shop") || t.contains("store") { return .shopping }
        if t.contains("spotify") || t.contains("netflix") || t.contains("apple") ||
           t.contains("hulu") || t.contains("disney") || t.contains("youtube") ||
           t.contains("subscription") { return .subscriptions }
        if t.contains("gym") || t.contains("cvs") || t.contains("walgreen") ||
           t.contains("pharmacy") || t.contains("health") || t.contains("doctor") { return .health }
        if t.contains("game") || t.contains("steam") || t.contains("xbox") ||
           t.contains("playstation") || t.contains("cinema") || t.contains("movie") ||
           t.contains("ticketmaster") { return .fun }
        if t.contains("electric") || t.contains("water") || t.contains("internet") ||
           t.contains("bill") || t.contains("comcast") || t.contains("at&t") ||
           t.contains("verizon") { return .bills }
        return .other
    }

    private func logEntry() {
        guard parsedAmount > 0 else { return }
        let entry = SpendingEntry(
            amount: parsedAmount,
            category: selectedCategory,
            note: redactPII(parsedNote.trimmingCharacters(in: .whitespaces)),
            date: Date()
        )
        store.add(entry)
        rawText = ""   // drop the recognized text the instant we're done with it
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        dismiss()
    }
}

// MARK: - Category Drill-Down Sheet

struct CategoryDrillDownSheet: View {
    let category: SpendingCategory
    @EnvironmentObject private var store: SpendingStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { isDark ? .white : Color(hex: "#1A1A1A") }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45) }
    private var cardFill: Color { isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.88) }
    private var borderColor: Color { isDark ? Color.white.opacity(0.09) : Color.black.opacity(0.07) }

    private var entries: [SpendingEntry] {
        store.thisMonthEntries.filter { $0.category == category }
    }
    private var totalSpent: Double { entries.reduce(0) { $0 + $1.amount } }
    private var limit: Double { store.categoryLimits[category] ?? 0 }
    private var fraction: Double { limit > 0 ? min(totalSpent / limit, 1.0) : 0 }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "MMM d"; return f
    }()

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? EcilyDesign.Colors.darkBase : Color(hex: "#F5F8F5")).ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Summary card
                        VStack(spacing: 14) {
                            HStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(category.color.opacity(isDark ? 0.20 : 0.13))
                                        .frame(width: 48, height: 48)
                                    Image(systemName: category.icon)
                                        .font(EcilyDesign.Fonts.sans(20, weight: .semibold))
                                        .foregroundStyle(category.color)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(category.label.uppercased())
                                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                                        .foregroundStyle(category.color.opacity(0.8))
                                        .tracking(1.8)
                                    Text(EcilyFormat.currency(totalSpent))
                                        .font(EcilyDesign.Fonts.mono(26, weight: .black))
                                        .foregroundStyle(textPrimary)
                                }
                                Spacer()
                                if limit > 0 {
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("of \(EcilyFormat.currency(limit))")
                                            .font(EcilyDesign.Fonts.display(12, weight: .medium))
                                            .foregroundStyle(textSecondary)
                                        Text("\(Int(fraction * 100))% used")
                                            .font(EcilyDesign.Fonts.mono(13, weight: .bold))
                                            .foregroundStyle(fraction >= 1.0 ? EcilyDesign.Colors.error : category.color)
                                    }
                                }
                            }

                            if limit > 0 {
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(category.color.opacity(0.15))
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(category.color)
                                            .frame(width: geo.size.width * fraction)
                                    }
                                }
                                .frame(height: 6)
                            }
                        }
                        .padding(18)
                        .background(
                            RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
                                .fill(cardFill)
                                .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg)
                                    .stroke(category.color.opacity(0.22), lineWidth: 1))
                        )

                        // Transactions
                        if entries.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: category.icon)
                                    .font(EcilyDesign.Fonts.sans(32, weight: .light))
                                    .foregroundStyle(category.color.opacity(0.4))
                                Text("No \(category.label.lowercased()) transactions this month")
                                    .font(EcilyDesign.Fonts.display(14, weight: .medium))
                                    .foregroundStyle(textSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.vertical, 40)
                        } else {
                            VStack(spacing: 1) {
                                ForEach(entries.sorted { $0.date > $1.date }) { entry in
                                    HStack(spacing: 12) {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(category.color.opacity(isDark ? 0.18 : 0.11))
                                                .frame(width: 38, height: 38)
                                            Image(systemName: entry.category.icon)
                                                .font(EcilyDesign.Fonts.sans(15, weight: .semibold))
                                                .foregroundStyle(category.color)
                                        }
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(entry.note.isEmpty ? category.label : entry.note)
                                                .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                                                .foregroundStyle(textPrimary)
                                                .lineLimit(1)
                                            Text(Self.dateFormatter.string(from: entry.date))
                                                .font(EcilyDesign.Fonts.body(12))
                                                .foregroundStyle(textSecondary)
                                        }
                                        Spacer()
                                        Text("-\(EcilyFormat.currency(entry.amount))")
                                            .font(EcilyDesign.Fonts.mono(14, weight: .bold))
                                            .foregroundStyle(textPrimary)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 11)
                                }
                            }
                            .background(
                                RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg, style: .continuous)
                                    .fill(cardFill)
                                    .overlay(RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg)
                                        .stroke(borderColor, lineWidth: 1))
                            )
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle(category.label)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                        .foregroundStyle(category.color)
                }
            }
        }
    }
}

// MARK: - SpendingCategory sheet conformance

extension SpendingCategory: Identifiable {
    public var id: String { rawValue }
}
