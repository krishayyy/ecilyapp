//
//  BudgetTrackerView.swift
//  ecily

import SwiftUI

// MARK: - Merchant Model

struct Merchant: Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
    let brandColor: Color
    let category: SpendingCategory
    let defaultAmounts: [Double]

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (l: Merchant, r: Merchant) -> Bool { l.id == r.id }

    static let byCategory: [SpendingCategory: [Merchant]] = {
        var map: [SpendingCategory: [Merchant]] = [:]
        for m in all { map[m.category, default: []].append(m) }
        return map
    }()

    static let all: [Merchant] = [
        // ── Food & Drink ──────────────────────────────────────────────────────
        Merchant(id: "starbucks",   name: "Starbucks",     icon: "cup.and.saucer.fill",   brandColor: Color(hex: "#00704A"), category: .food,      defaultAmounts: [5,7,9]),
        Merchant(id: "dunkin",      name: "Dunkin'",        icon: "cup.and.saucer.fill",   brandColor: Color(hex: "#FF671F"), category: .food,      defaultAmounts: [4,6,8]),
        Merchant(id: "mcdonalds",   name: "McDonald's",     icon: "fork.knife",            brandColor: Color(hex: "#DA291C"), category: .food,      defaultAmounts: [5,8,12]),
        Merchant(id: "chickfila",   name: "Chick-fil-A",    icon: "fork.knife",            brandColor: Color(hex: "#E4002B"), category: .food,      defaultAmounts: [7,10,14]),
        Merchant(id: "chipotle",    name: "Chipotle",       icon: "fork.knife.circle.fill",brandColor: Color(hex: "#A81612"), category: .food,      defaultAmounts: [10,12,15]),
        Merchant(id: "tacoBell",    name: "Taco Bell",      icon: "fork.knife",            brandColor: Color(hex: "#702082"), category: .food,      defaultAmounts: [5,8,11]),
        Merchant(id: "subway",      name: "Subway",         icon: "fork.knife",            brandColor: Color(hex: "#009B48"), category: .food,      defaultAmounts: [7,9,12]),
        Merchant(id: "pandaExpress",name: "Panda Express",  icon: "fork.knife",            brandColor: Color(hex: "#CF0A2C"), category: .food,      defaultAmounts: [8,10,13]),
        Merchant(id: "dominos",     name: "Domino's",       icon: "fork.knife.circle.fill",brandColor: Color(hex: "#006491"), category: .food,      defaultAmounts: [10,15,22]),
        Merchant(id: "doordash",    name: "DoorDash",       icon: "bag.fill",              brandColor: Color(hex: "#FF3008"), category: .food,      defaultAmounts: [15,22,35]),
        Merchant(id: "ubereats",    name: "Uber Eats",      icon: "bicycle",               brandColor: Color(hex: "#06C167"), category: .food,      defaultAmounts: [15,25,35]),
        Merchant(id: "grubhub",     name: "Grubhub",        icon: "bag.fill",              brandColor: Color(hex: "#F63440"), category: .food,      defaultAmounts: [15,25,35]),
        Merchant(id: "instacart",   name: "Instacart",      icon: "cart.fill",             brandColor: Color(hex: "#43B02A"), category: .food,      defaultAmounts: [25,50,80]),
        Merchant(id: "groceries",   name: "Groceries",      icon: "basket.fill",           brandColor: Color(hex: "#4CAF50"), category: .food,      defaultAmounts: [20,40,70]),

        // ── Transport ─────────────────────────────────────────────────────────
        Merchant(id: "uber",        name: "Uber",           icon: "car.fill",              brandColor: EcilyDesign.Colors.darkCard, category: .transport, defaultAmounts: [8,15,25]),
        Merchant(id: "lyft",        name: "Lyft",           icon: "car.fill",              brandColor: Color(hex: "#FF00BF"), category: .transport, defaultAmounts: [8,15,25]),
        Merchant(id: "gas",         name: "Gas",            icon: "fuelpump.fill",         brandColor: Color(hex: "#F4A62A"), category: .transport, defaultAmounts: [25,45,65]),
        Merchant(id: "parking",     name: "Parking",        icon: "p.circle.fill",         brandColor: Color(hex: "#5B8CDB"), category: .transport, defaultAmounts: [5,10,20]),
        Merchant(id: "transit",     name: "Metro / Bus",    icon: "tram.fill",             brandColor: Color(hex: "#0067AC"), category: .transport, defaultAmounts: [3,5,10]),
        Merchant(id: "flight",      name: "Flight",         icon: "airplane",              brandColor: Color(hex: "#006DB7"), category: .transport, defaultAmounts: [80,150,300]),
        Merchant(id: "toll",        name: "Toll",           icon: "road.lanes",            brandColor: Color(hex: "#8A8A8A"), category: .transport, defaultAmounts: [3,5,10]),

        // ── Shopping ──────────────────────────────────────────────────────────
        Merchant(id: "amazon",      name: "Amazon",         icon: "shippingbox.fill",      brandColor: Color(hex: "#FF9900"), category: .shopping,  defaultAmounts: [15,30,60]),
        Merchant(id: "target",      name: "Target",         icon: "cart.fill",             brandColor: Color(hex: "#CC0000"), category: .shopping,  defaultAmounts: [20,40,70]),
        Merchant(id: "walmart",     name: "Walmart",        icon: "cart.fill",             brandColor: Color(hex: "#0071CE"), category: .shopping,  defaultAmounts: [20,50,100]),
        Merchant(id: "apple",       name: "Apple Store",    icon: "applelogo",             brandColor: Color(hex: "#555555"), category: .shopping,  defaultAmounts: [5,10,30]),
        Merchant(id: "nike",        name: "Nike",           icon: "figure.run",            brandColor: EcilyDesign.Colors.surface1, category: .shopping,  defaultAmounts: [30,60,100]),
        Merchant(id: "hm",          name: "H&M",            icon: "tshirt.fill",           brandColor: Color(hex: "#D61B2F"), category: .shopping,  defaultAmounts: [15,30,60]),
        Merchant(id: "shein",       name: "Shein",          icon: "tshirt.fill",           brandColor: Color(hex: "#000000"), category: .shopping,  defaultAmounts: [10,20,40]),
        Merchant(id: "ebay",        name: "eBay",           icon: "tag.fill",              brandColor: Color(hex: "#E53238"), category: .shopping,  defaultAmounts: [10,25,50]),

        // ── Fun & Entertainment ────────────────────────────────────────────────
        Merchant(id: "netflix",     name: "Netflix",        icon: "play.rectangle.fill",   brandColor: Color(hex: "#E50914"), category: .fun,       defaultAmounts: [7,10,18]),
        Merchant(id: "spotify",     name: "Spotify",        icon: "music.note",            brandColor: Color(hex: "#1DB954"), category: .fun,       defaultAmounts: [6,10]),
        Merchant(id: "disneyplus",  name: "Disney+",        icon: "sparkles.tv.fill",      brandColor: Color(hex: "#113CCF"), category: .fun,       defaultAmounts: [8,14]),
        Merchant(id: "hulu",        name: "Hulu",           icon: "play.circle.fill",      brandColor: Color(hex: "#1CE783"), category: .fun,       defaultAmounts: [8,18]),
        Merchant(id: "applemusic",  name: "Apple Music",    icon: "music.note.list",       brandColor: Color(hex: "#FA243C"), category: .fun,       defaultAmounts: [6,11]),
        Merchant(id: "steam",       name: "Steam",          icon: "gamecontroller.fill",   brandColor: Color(hex: "#1B2838"), category: .fun,       defaultAmounts: [5,15,30]),
        Merchant(id: "psn",         name: "PlayStation",    icon: "gamecontroller.fill",   brandColor: Color(hex: "#003791"), category: .fun,       defaultAmounts: [10,20,60]),
        Merchant(id: "xbox",        name: "Xbox",           icon: "gamecontroller.fill",   brandColor: Color(hex: "#107C10"), category: .fun,       defaultAmounts: [10,20,60]),
        Merchant(id: "movies",      name: "Movies",         icon: "film.fill",             brandColor: Color(hex: "#8B5CF6"), category: .fun,       defaultAmounts: [12,16,20]),
        Merchant(id: "concert",     name: "Concert",        icon: "music.mic",             brandColor: Color(hex: "#EC4899"), category: .fun,       defaultAmounts: [30,60,120]),

        // ── Bills & Subscriptions ──────────────────────────────────────────────
        Merchant(id: "rent",        name: "Rent",           icon: "house.fill",            brandColor: Color(hex: "#8A9BB0"), category: .bills,     defaultAmounts: [400,700,1000]),
        Merchant(id: "phone",       name: "Phone Bill",     icon: "iphone",                brandColor: Color(hex: "#4A4A4A"), category: .bills,     defaultAmounts: [35,60,80]),
        Merchant(id: "internet",    name: "Internet",       icon: "wifi",                  brandColor: Color(hex: "#2563EB"), category: .bills,     defaultAmounts: [40,60,80]),
        Merchant(id: "electric",    name: "Electricity",    icon: "bolt.fill",             brandColor: EcilyDesign.Colors.warning, category: .bills,     defaultAmounts: [50,80,120]),
        Merchant(id: "insurance",   name: "Insurance",      icon: "shield.fill",           brandColor: Color(hex: "#059669"), category: .bills,     defaultAmounts: [50,100,200]),
        Merchant(id: "gym",         name: "Gym",            icon: "figure.strengthtraining.traditional", brandColor: Color(hex: "#7B61FF"), category: .bills, defaultAmounts: [10,25,50]),
        Merchant(id: "spotify_sub", name: "Subscriptions",  icon: "creditcard.fill",       brandColor: Color(hex: "#6B7280"), category: .bills,     defaultAmounts: [5,10,20]),

        // ── Savings ───────────────────────────────────────────────────────────
        Merchant(id: "savings",     name: "Savings",        icon: "banknote.fill",         brandColor: EcilyDesign.Colors.wallStreetGreen, category: .savings,   defaultAmounts: [25,50,100]),
        Merchant(id: "emergency",   name: "Emergency Fund", icon: "umbrella.fill",         brandColor: Color(hex: "#059669"), category: .savings,   defaultAmounts: [25,50,100]),
        Merchant(id: "goal",        name: "Goal Savings",   icon: "target",                brandColor: Color(hex: "#D97706"), category: .savings,   defaultAmounts: [10,25,50]),
        Merchant(id: "invest",      name: "Investment",     icon: "chart.line.uptrend.xyaxis", brandColor: Color(hex: "#3B82F6"), category: .savings, defaultAmounts: [25,50,100]),

        // ── Other ─────────────────────────────────────────────────────────────
        Merchant(id: "haircut",     name: "Haircut",        icon: "scissors",              brandColor: Color(hex: "#92400E"), category: .other,     defaultAmounts: [15,25,50]),
        Merchant(id: "pharmacy",    name: "Pharmacy",       icon: "cross.fill",            brandColor: Color(hex: "#DC2626"), category: .other,     defaultAmounts: [5,15,30]),
        Merchant(id: "laundry",     name: "Laundry",        icon: "washer.fill",           brandColor: Color(hex: "#6B7280"), category: .other,     defaultAmounts: [3,5,10]),
        Merchant(id: "other",       name: "Other",          icon: "plus.circle.fill",      brandColor: EcilyDesign.Colors.realEstateBrown, category: .other,     defaultAmounts: [10,20,50]),

        // ── Self Care ─────────────────────────────────────────────────────────
        Merchant(id: "sephora",      name: "Sephora",         icon: "sparkles",               brandColor: Color(hex: "#E8417B"), category: .selfCare,      defaultAmounts: [15,30,60]),
        Merchant(id: "ulta",         name: "Ulta Beauty",     icon: "sparkles",               brandColor: Color(hex: "#E2007A"), category: .selfCare,      defaultAmounts: [10,25,50]),
        Merchant(id: "nailSalon",    name: "Nail Salon",      icon: "paintbrush.fill",        brandColor: Color(hex: "#D4A0C0"), category: .selfCare,      defaultAmounts: [25,40,60]),
        Merchant(id: "salon",        name: "Salon",           icon: "scissors",               brandColor: Color(hex: "#A0522D"), category: .selfCare,      defaultAmounts: [35,60,100]),
        Merchant(id: "skincare",     name: "Skincare",        icon: "drop.fill",              brandColor: Color(hex: "#C8A0B8"), category: .selfCare,      defaultAmounts: [10,25,50]),
        Merchant(id: "spa",          name: "Spa / Massage",   icon: "figure.mind.and.body",   brandColor: Color(hex: "#7B9E87"), category: .selfCare,      defaultAmounts: [40,75,120]),
        Merchant(id: "makeup",       name: "Makeup",          icon: "theatermasks.fill",      brandColor: Color(hex: "#D4609A"), category: .selfCare,      defaultAmounts: [10,20,45]),

        // ── Education ─────────────────────────────────────────────────────────
        Merchant(id: "schoolSupplies", name: "School Supplies", icon: "pencil",              brandColor: Color(hex: "#4A90D9"), category: .education,     defaultAmounts: [10,25,50]),
        Merchant(id: "textbooks",    name: "Textbooks",       icon: "books.vertical.fill",    brandColor: Color(hex: "#2C5F8A"), category: .education,     defaultAmounts: [20,50,100]),
        Merchant(id: "tutoring",     name: "Tutoring",        icon: "person.fill.questionmark", brandColor: Color(hex: "#5B8CDB"), category: .education,   defaultAmounts: [25,50,100]),
        Merchant(id: "onlineCourse", name: "Online Course",   icon: "laptopcomputer",         brandColor: Color(hex: "#0056D2"), category: .education,     defaultAmounts: [10,30,60]),
        Merchant(id: "printShop",    name: "Print / Copy",    icon: "printer.fill",           brandColor: Color(hex: "#6B7280"), category: .education,     defaultAmounts: [3,5,15]),
        Merchant(id: "calculator",   name: "Calculator",      icon: "function",               brandColor: Color(hex: "#374151"), category: .education,     defaultAmounts: [10,15,20]),

        // ── Health ────────────────────────────────────────────────────────────
        Merchant(id: "doctorVisit",  name: "Doctor Visit",    icon: "stethoscope",            brandColor: Color(hex: "#2563EB"), category: .health,        defaultAmounts: [20,50,100]),
        Merchant(id: "walgreens",    name: "Walgreens",       icon: "cross.fill",             brandColor: Color(hex: "#E4002B"), category: .health,        defaultAmounts: [5,15,30]),
        Merchant(id: "cvs",          name: "CVS",             icon: "cross.fill",             brandColor: Color(hex: "#CC0000"), category: .health,        defaultAmounts: [5,15,30]),
        Merchant(id: "medicine",     name: "Medicine",        icon: "pill.fill",              brandColor: Color(hex: "#059669"), category: .health,        defaultAmounts: [5,10,25]),
        Merchant(id: "dentist",      name: "Dentist",         icon: "mouth.fill",             brandColor: Color(hex: "#3B82F6"), category: .health,        defaultAmounts: [20,50,100]),
        Merchant(id: "eyeCare",      name: "Eye Care",        icon: "eye.fill",               brandColor: Color(hex: "#7C3AED"), category: .health,        defaultAmounts: [15,40,80]),
        Merchant(id: "therapy",      name: "Therapy",         icon: "brain.fill",             brandColor: Color(hex: "#7B9E87"), category: .health,        defaultAmounts: [20,60,120]),

        // ── Subscriptions ─────────────────────────────────────────────────────
        Merchant(id: "appleOne",     name: "Apple One",       icon: "applelogo",              brandColor: Color(hex: "#555555"), category: .subscriptions, defaultAmounts: [17,22,33]),
        Merchant(id: "amazonPrime",  name: "Amazon Prime",    icon: "shippingbox.fill",       brandColor: Color(hex: "#FF9900"), category: .subscriptions, defaultAmounts: [9,15]),
        Merchant(id: "youtubePrem",  name: "YouTube Premium", icon: "play.rectangle.fill",    brandColor: Color(hex: "#FF0000"), category: .subscriptions, defaultAmounts: [8,14]),
        Merchant(id: "adobeCC",      name: "Adobe CC",        icon: "paintpalette.fill",      brandColor: Color(hex: "#FF0000"), category: .subscriptions, defaultAmounts: [10,35,55]),
        Merchant(id: "duolingo",     name: "Duolingo Plus",   icon: "globe",                  brandColor: Color(hex: "#58CC02"), category: .subscriptions, defaultAmounts: [7,13]),
        Merchant(id: "chatgptSub",   name: "ChatGPT Plus",    icon: "bubble.left.fill",       brandColor: Color(hex: "#10A37F"), category: .subscriptions, defaultAmounts: [20]),
        Merchant(id: "cloudStorage", name: "Cloud Storage",   icon: "cloud.fill",             brandColor: Color(hex: "#1E90FF"), category: .subscriptions, defaultAmounts: [1,3,10]),

        // ── Giving ────────────────────────────────────────────────────────────
        Merchant(id: "birthdayGift", name: "Birthday Gift",   icon: "gift.fill",              brandColor: Color(hex: "#EC4899"), category: .giving,        defaultAmounts: [15,25,50]),
        Merchant(id: "donation",     name: "Donation",        icon: "heart.fill",             brandColor: Color(hex: "#EF4444"), category: .giving,        defaultAmounts: [5,10,25]),
        Merchant(id: "venmoFriend",  name: "Venmo Friend",    icon: "arrow.up.right.circle",  brandColor: Color(hex: "#3D95CE"), category: .giving,        defaultAmounts: [5,10,20]),
        Merchant(id: "holidayGift",  name: "Holiday Gift",    icon: "snowflake",              brandColor: Color(hex: "#6366F1"), category: .giving,        defaultAmounts: [20,40,75]),
        Merchant(id: "splitBill",    name: "Split Bill",      icon: "fork.knife.circle.fill", brandColor: Color(hex: "#F59E0B"), category: .giving,        defaultAmounts: [10,15,25]),
        Merchant(id: "charity",      name: "Charity",         icon: "hands.and.sparkles.fill",brandColor: Color(hex: "#10B981"), category: .giving,        defaultAmounts: [5,15,50]),
    ]
}

// MARK: - Full Tracker

struct BudgetTrackerView: View {
    @EnvironmentObject private var store: SpendingStore
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var showQuickAdd       = false
    @State private var showSetup          = false
    @State private var showNewGoal        = false
    @State private var showGotPaid        = false
    @State private var appeared           = false
    @State private var selectedGoal: SavingsGoal? = nil
    @State private var renamingCategory: SpendingCategory? = nil
    @State private var renameText         = ""

    private var isDark: Bool { colorScheme == .dark }
    private var accent: Color { userVM.accentColor }
    private var surface: Color { isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.92) }
    private var border: Color  { isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05) }

    /// DESIGN.md atmospheric background — diagonal accent gradient over the base.
    private var trackerAtmosphere: some View {
        ZStack {
            isDark ? EcilyDesign.Colors.void : EcilyDesign.Colors.lightBase
            LinearGradient(
                colors: isDark
                    ? [accent.opacity(0.45), accent.opacity(0.05), .clear]
                    : [accent.opacity(0.24), accent.opacity(0.02), .clear],
                startPoint: .topLeading,
                endPoint: UnitPoint(x: 0.9, y: 0.75)
            )
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    weeklyHeroHeader.padding(.top, 8)
                    savingsGoalsSection.padding(.top, 24)
                    if !store.categoryTotals.isEmpty {
                        categorySection.padding(.top, 28)
                        recentSection.padding(.top, 28)
                    } else {
                        emptyState.padding(.top, 40)
                    }
                    Spacer(minLength: 120)
                }
                .padding(.horizontal, 20)
            }
            .background { trackerAtmosphere.ignoresSafeArea() }
            .ignoresSafeArea(edges: .bottom)
            .navigationTitle("Budget")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        showSetup = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                            .font(EcilyDesign.Fonts.sans(14, weight: .bold))
                            .foregroundColor(accent)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                        .foregroundColor(accent)
                }
            }
            .safeAreaInset(edge: .bottom) {
                HStack(spacing: 12) {
                    // "Got paid" secondary button
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        showGotPaid = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "banknote.fill")
                                .font(EcilyDesign.Fonts.sans(14, weight: .semibold))
                            Text("Got paid")
                                .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        }
                        .foregroundColor(accent)
                        .frame(maxWidth: .infinity).frame(height: 56)
                        .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(accent.opacity(isDark ? 0.14 : 0.10))
                            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(accent.opacity(0.35), lineWidth: 1.5)))
                    }
                    .buttonStyle(PressableButtonStyle())

                    // "Log a spend" primary button
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        showQuickAdd = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus").font(EcilyDesign.Fonts.display(15, weight: .bold))
                            Text("Log a spend").font(EcilyDesign.Fonts.display(15, weight: .bold))
                        }
                        .foregroundColor(isDark ? EcilyDesign.Colors.void : .white)
                        .frame(maxWidth: .infinity).frame(height: 56)
                        .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(accent).shadow(color: accent.opacity(0.35), radius: 14, y: 5))
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                .padding(.horizontal, 20).padding(.bottom, 20).background(.ultraThinMaterial)
            }
        }
        .sheet(isPresented: $showQuickAdd) {
            QuickAddSheet().environmentObject(store).environmentObject(userVM)
        }
        .sheet(isPresented: $showSetup) {
            BudgetSetupView().environmentObject(store).environmentObject(userVM)
                .presentationCornerRadius(32)
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showNewGoal) {
            NewGoalSheet().environmentObject(store).environmentObject(userVM)
        }
        .sheet(isPresented: $showGotPaid) {
            GotPaidSheet().environmentObject(store).environmentObject(userVM)
        }
        .sheet(item: $selectedGoal) { goal in
            GoalDetailSheet(goal: goal).environmentObject(store).environmentObject(userVM)
        }
        .onAppear {
            withAnimation(EcilyMotion.transition.delay(0.05)) { appeared = true }
        }
    }

    // MARK: - Weekly Hero Header

    private var weeklyHeroHeader: some View {
        let fraction = store.weeklyFraction
        let daysLeft = daysLeftInWeek()
        return VStack(spacing: 14) {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("SPENT THIS WEEK")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                        .tracking(2)
                    Text(EcilyFormat.currency(store.thisWeekTotal))
                        .font(EcilyDesign.Fonts.mono(40, weight: .black))
                        .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                        .contentTransition(.numericText())
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(daysLeft)d left")
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(isDark ? .white.opacity(0.4) : Color(hex: "#1A1A1A").opacity(0.4))
                    Text("this week")
                        .font(EcilyDesign.Typography.caption(.medium))
                        .foregroundColor(isDark ? .white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25))
                }
            }

            // Progress bar (only if budget is configured)
            if store.weeklyBudget > 0 && store.monthlyIncome > 0 {
                VStack(spacing: 6) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                            Capsule()
                                .fill(fraction > 0.9 ? EcilyDesign.Colors.warning : accent)
                                .frame(width: max(0, geo.size.width * CGFloat(fraction)))
                                .animation(EcilyMotion.transition, value: fraction)
                        }
                    }
                    .frame(height: 6)
                    HStack {
                        Text("\(EcilyFormat.currency(store.weeklyBudget - store.thisWeekTotal)) left to spend")
                            .font(EcilyDesign.Fonts.mono(11, weight: .semibold))
                            .foregroundColor(isDark ? .white.opacity(0.4) : Color(hex: "#1A1A1A").opacity(0.4))
                        Spacer()
                        Text("of \(EcilyFormat.currency(store.weeklyBudget))")
                            .font(EcilyDesign.Fonts.mono(11, weight: .semibold))
                            .foregroundColor(isDark ? .white.opacity(0.4) : Color(hex: "#1A1A1A").opacity(0.4))
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(surface)
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(border, lineWidth: 1)))
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 12)
    }

    private func daysLeftInWeek() -> Int {
        let cal = Calendar.current
        let weekday = cal.component(.weekday, from: Date())
        // weekday: 1=Sun … 7=Sat. Days left = 7 - weekday + 1 (including today's remainder)
        return max(0, 8 - weekday)
    }

    // MARK: - Savings Goals Section

    private var savingsGoalsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("SAVINGS GOALS").sectionHeader()
                Spacer()
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    showNewGoal = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(EcilyDesign.Typography.caption(.black))
                        Text("New")
                            .font(EcilyDesign.Typography.caption(.black))
                    }
                    .foregroundColor(accent)
                    .tracking(0.5)
                }
            }

            if store.savingsGoals.isEmpty {
                goalsEmptyState
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(store.savingsGoals) { goal in
                            GoalRingCard(goal: goal, accent: accent, isDark: isDark)
                                .onTapGesture {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    selectedGoal = goal
                                }
                        }
                        // Add goal card
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            showNewGoal = true
                        } label: {
                            VStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .stroke(isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.08),
                                                style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
                                        .frame(width: 68, height: 68)
                                    Image(systemName: "plus")
                                        .font(EcilyDesign.Fonts.sans(20, weight: .medium))
                                        .foregroundColor(isDark ? .white.opacity(0.3) : Color(hex: "#1A1A1A").opacity(0.3))
                                }
                                Text("New goal")
                                    .font(EcilyDesign.Typography.caption(.medium))
                                    .foregroundColor(isDark ? .white.opacity(0.3) : Color(hex: "#1A1A1A").opacity(0.3))
                            }
                            .frame(width: 80)
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                    .padding(.horizontal, 2).padding(.vertical, 4)
                }
            }
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 12)
    }

    private var goalsEmptyState: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            showNewGoal = true
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "scope")
                    .font(EcilyDesign.Fonts.sans(24, weight: .semibold))
                    .foregroundColor(accent)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Set a savings goal")
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                    Text("AirPods, concert tickets, car fund — make it real.")
                        .font(EcilyDesign.Fonts.display(12, weight: .medium))
                        .foregroundColor(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                }
                Spacer()
                Image(systemName: "arrow.right")
                    .font(EcilyDesign.Fonts.sans(13, weight: .semibold))
                    .foregroundColor(accent)
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(accent.opacity(isDark ? 0.10 : 0.07))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(accent.opacity(0.30), lineWidth: 1)))
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("BY CATEGORY").sectionHeader()
            VStack(spacing: 10) {
                ForEach(store.categoryTotals, id: \.0) { cat, total in
                    CategoryRow(category: cat, amount: total, monthTotal: store.thisMonthTotal,
                                customLabel: store.categoryLabel(cat))
                        .contextMenu {
                            Button {
                                renameText = store.categoryLabel(cat)
                                renamingCategory = cat
                            } label: {
                                Label("Rename", systemImage: "pencil")
                            }
                        }
                }
            }
        }
        .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 12)
        .alert("Rename category", isPresented: Binding(
            get: { renamingCategory != nil },
            set: { if !$0 { renamingCategory = nil } }
        )) {
            TextField("Category name", text: $renameText)
            Button("Save") {
                if let cat = renamingCategory {
                    store.renameCategory(cat, to: renameText)
                }
                renamingCategory = nil
            }
            Button("Reset to default", role: .destructive) {
                if let cat = renamingCategory {
                    store.renameCategory(cat, to: "")
                }
                renamingCategory = nil
            }
            Button("Cancel", role: .cancel) { renamingCategory = nil }
        } message: {
            if let cat = renamingCategory {
                Text("Rename \"\(cat.label)\" to something that fits your life.")
            }
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("RECENT").sectionHeader()
            VStack(spacing: 0) {
                ForEach(store.thisMonthEntries.prefix(15)) { entry in
                    EntryRow(entry: entry, isDark: isDark) {
                        withAnimation(.easeOut(duration: 0.2)) { store.delete(id: entry.id) }
                    }
                    if entry.id != store.thisMonthEntries.prefix(15).last?.id {
                        Divider()
                            .background(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.06))
                            .padding(.leading, 52)
                    }
                }
            }
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(isDark ? Color.white.opacity(0.04) : Color.white.opacity(0.9))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04), lineWidth: 1)))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }.opacity(appeared ? 1 : 0)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "list.bullet.rectangle")
                .font(EcilyDesign.Fonts.sans(48, weight: .thin))
                .foregroundColor(isDark ? .white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.20))
            Text("Nothing logged yet")
                .font(EcilyDesign.Typography.headline(.bold))
                .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
            Text("Tap + to log in 3 taps.")
                .font(EcilyDesign.Fonts.display(15, weight: .medium))
                .foregroundColor(isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40))
        }.opacity(appeared ? 1 : 0)
    }
}

// MARK: - Goal Ring Card

struct GoalRingCard: View {
    let goal: SavingsGoal
    let accent: Color
    let isDark: Bool

    private var ringColor: Color {
        goal.isComplete ? EcilyDesign.Colors.success : accent
    }

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .stroke(isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.07), lineWidth: 5)
                Circle()
                    .trim(from: 0, to: goal.progress)
                    .stroke(ringColor, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(EcilyMotion.fill, value: goal.progress)
                if goal.isComplete {
                    Image(systemName: "checkmark")
                        .font(EcilyDesign.Fonts.sans(20, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.success)
                } else {
                    Image(systemName: goal.iconName)
                        .font(EcilyDesign.Fonts.sans(22, weight: .semibold))
                        .foregroundColor(ringColor)
                }
            }
            .frame(width: 68, height: 68)

            VStack(spacing: 2) {
                Text(goal.name)
                    .font(EcilyDesign.Fonts.display(12, weight: .bold))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                    .lineLimit(1)
                Text(goal.isComplete
                     ? "Complete"
                     : "\(EcilyFormat.currency(goal.remaining)) left")
                    .font(EcilyDesign.Fonts.mono(10, weight: .semibold))
                    .foregroundColor(isDark ? .white.opacity(0.4) : Color(hex: "#1A1A1A").opacity(0.4))
            }
        }
        .frame(width: 80)
        .padding(.vertical, 4)
    }
}

// MARK: - New Goal Sheet

struct NewGoalSheet: View {
    @EnvironmentObject private var store: SpendingStore
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var name = ""
    @State private var selectedIcon = "target"
    @State private var targetText = ""
    @State private var hasDeadline = false
    @State private var deadline = Calendar.current.date(byAdding: .month, value: 3, to: Date()) ?? Date()
    @FocusState private var nameFocused: Bool

    private var isDark: Bool { colorScheme == .dark }
    private var accent: Color { userVM.accentColor }
    private var canSave: Bool { !name.isEmpty && (Double(targetText) ?? 0) > 0 }

    /// SF Symbol names stored directly on the goal. Legacy emoji values from
    /// older goals still resolve via `SavingsGoal.iconName(forLegacyValue:)`.
    private let icons = ["target", "car.fill", "airplane", "figure.walk", "music.note",
                         "laptopcomputer", "iphone", "guitars.fill", "gamecontroller.fill",
                         "dumbbell.fill", "graduationcap.fill", "diamond.fill", "camera.fill",
                         "bag.fill", "applewatch", "figure.surfing", "movieclapper.fill",
                         "fork.knife"]

    private let templates: [(name: String, icon: String, target: Double)] = [
        ("New phone", "iphone", 800), ("Laptop", "laptopcomputer", 1000), ("Concert", "music.note", 120),
        ("First car", "car.fill", 3000), ("Sneakers", "figure.walk", 150), ("Trip", "airplane", 600),
        ("Emergency fund", "target", 500),
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Quick-start templates
                    VStack(alignment: .leading, spacing: 8) {
                        Text("QUICK START")
                            .font(EcilyDesign.Fonts.display(10, weight: .black)).tracking(1.5)
                            .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(templates, id: \.name) { t in
                                    Button {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        withAnimation(EcilyMotion.toggle) {
                                            name = t.name
                                            selectedIcon = t.icon
                                            targetText = String(Int(t.target))
                                        }
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: t.icon)
                                                .font(EcilyDesign.Fonts.sans(12, weight: .semibold))
                                            Text(t.name)
                                                .font(EcilyDesign.Typography.label(.semibold))
                                        }
                                        .foregroundColor(name == t.name ? .white : (isDark ? .white.opacity(0.7) : Color(hex: "#1A1A1A").opacity(0.7)))
                                        .padding(.horizontal, 12).frame(height: 36)
                                        .background(Capsule().fill(name == t.name ? accent : (isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05))))
                                    }
                                    .buttonStyle(PressableButtonStyle())
                                }
                            }
                            .padding(.horizontal, 2)
                        }
                    }

                    // Icon picker (SF Symbols)
                    VStack(spacing: 12) {
                        Image(systemName: selectedIcon)
                            .font(EcilyDesign.Fonts.sans(48, weight: .semibold))
                            .foregroundColor(accent)
                            .frame(width: 78, height: 78)
                            .background(Circle().fill(accent.opacity(0.12)))
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(icons, id: \.self) { icon in
                                    Button {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        withAnimation(EcilyMotion.toggle) { selectedIcon = icon }
                                    } label: {
                                        Image(systemName: icon)
                                            .font(EcilyDesign.Fonts.sans(20, weight: .semibold))
                                            .foregroundColor(selectedIcon == icon ? accent : (isDark ? .white.opacity(0.62) : Color(hex: "#1A1A1A").opacity(0.60)))
                                            .frame(width: 46, height: 46)
                                            .background(Circle()
                                                .fill(selectedIcon == icon
                                                      ? accent.opacity(0.18)
                                                      : (isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.05))))
                                            .overlay(Circle()
                                                .stroke(selectedIcon == icon ? accent.opacity(0.5) : Color.clear, lineWidth: 1.5))
                                    }
                                    .buttonStyle(PressableButtonStyle())
                                }
                            }
                            .padding(.horizontal, 2)
                        }
                    }

                    // Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("GOAL NAME")
                            .font(EcilyDesign.Fonts.display(10, weight: .black))
                            .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                            .tracking(1.5)
                        TextField("e.g. AirPods, Concert tickets", text: $name)
                            .font(EcilyDesign.Typography.body(.semibold))
                            .focused($nameFocused)
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04)))
                    }

                    // Target amount
                    VStack(alignment: .leading, spacing: 8) {
                        Text("TARGET AMOUNT")
                            .font(EcilyDesign.Fonts.display(10, weight: .black))
                            .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                            .tracking(1.5)
                        HStack(spacing: 8) {
                            Text("$")
                                .font(EcilyDesign.Typography.headline(.bold))
                                .foregroundColor(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                            TextField("0", text: $targetText)
                                .font(EcilyDesign.Fonts.mono(24, weight: .black))
                                .keyboardType(.decimalPad)
                        }
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04)))

                        // Quick amount chips
                        HStack(spacing: 8) {
                            ForEach([50.0, 100, 250, 500], id: \.self) { amt in
                                Button {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    targetText = amt.truncatingRemainder(dividingBy: 1) == 0
                                        ? String(Int(amt)) : String(amt)
                                } label: {
                                    Text(EcilyFormat.currency(amt))
                                        .font(EcilyDesign.Fonts.mono(13, weight: .semibold))
                                        .foregroundColor(isDark ? .white.opacity(0.7) : Color(hex: "#1A1A1A").opacity(0.7))
                                        .padding(.horizontal, 12).padding(.vertical, 8)
                                        .background(Capsule()
                                            .fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05)))
                                }
                                .buttonStyle(PressableButtonStyle())
                            }
                        }
                    }

                    // Optional deadline
                    VStack(alignment: .leading, spacing: 12) {
                        Toggle(isOn: $hasDeadline.animation(EcilyMotion.toggle)) {
                            Text("Set a deadline")
                                .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                                .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                        }
                        .tint(accent)

                        if hasDeadline {
                            DatePicker("", selection: $deadline, in: Date()..., displayedComponents: .date)
                                .datePickerStyle(.compact)
                                .labelsHidden()
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.9))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05), lineWidth: 1)))
                }
                .padding(20)
            }
            .background(isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase)
            .navigationTitle("New Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(isDark ? .white.opacity(0.6) : Color(hex: "#1A1A1A").opacity(0.6))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        guard canSave, let target = Double(targetText) else { return }
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        store.addGoal(SavingsGoal(
                            name: name,
                            emoji: selectedIcon,
                            targetAmount: target,
                            deadline: hasDeadline ? deadline : nil
                        ))
                        dismiss()
                    }
                    .font(EcilyDesign.Fonts.display(15, weight: .bold))
                    .foregroundColor(canSave ? accent : (isDark ? .white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25)))
                    .disabled(!canSave)
                }
            }
            .onAppear { nameFocused = true }
        }
        .presentationDetents([.large])
        .presentationCornerRadius(32)
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Goal Detail Sheet

struct GoalDetailSheet: View {
    let goal: SavingsGoal
    @EnvironmentObject private var store: SpendingStore
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var customText = ""
    @State private var confirmDelete = false
    @State private var milestoneHit: Int? = nil
    @State private var autoAmount: Double = 10
    @State private var autoCadence: SaveCadence = .weekly
    @StateObject private var choreo = ChoreoBag()

    private var isDark: Bool { colorScheme == .dark }
    private var accent: Color { userVM.accentColor }
    private var live: SavingsGoal { store.savingsGoals.first(where: { $0.id == goal.id }) ?? goal }

    private func contribute(_ amount: Double) {
        let prevProgress = live.progress
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation(EcilyMotion.slam) {
            store.contribute(to: live.id, amount: amount)
        }
        // Check milestone crossings: 25 / 50 / 75 / 100
        let newProgress = store.savingsGoals.first(where: { $0.id == goal.id })?.progress ?? 0
        let milestones: [Double] = [0.25, 0.50, 0.75, 1.0]
        for m in milestones {
            if prevProgress < m && newProgress >= m {
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                withAnimation(EcilyMotion.flow) {
                    milestoneHit = Int(m * 100)
                }
                choreo.run(after: 3.2) {
                    withAnimation(.easeOut(duration: 0.3)) { milestoneHit = nil }
                }
                break
            }
        }
    }

    private var autoSaveSection: some View {
        let rule = store.autoSaveRule(for: live.id)
        let on = rule != nil
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("AUTO-SAVE")
                        .font(EcilyDesign.Fonts.display(10, weight: .black)).tracking(1.5)
                        .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                    Text(on
                         ? "Saving \(EcilyFormat.currency(rule!.amount)) every \(rule!.cadence.shortLabel)"
                         : "Put it on autopilot")
                        .font(EcilyDesign.Typography.label(.semibold))
                        .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                }
                Spacer()
                Toggle("", isOn: Binding(
                    get: { on },
                    set: { newVal in
                        if newVal { store.setAutoSave(goalID: live.id, amount: autoAmount, cadence: autoCadence) }
                        else { store.clearAutoSave(goalID: live.id) }
                    }
                )).labelsHidden().tint(accent)
            }

            if on {
                HStack(spacing: 8) {
                    ForEach([5.0, 10, 20, 50], id: \.self) { amt in
                        let selected = (rule?.amount ?? autoAmount) == amt
                        Button {
                            autoAmount = amt
                            store.setAutoSave(goalID: live.id, amount: amt, cadence: rule?.cadence ?? autoCadence)
                        } label: {
                            Text(EcilyFormat.currency(amt))
                                .font(EcilyDesign.Fonts.mono(13, weight: .bold))
                                .foregroundColor(selected ? .white : (isDark ? .white.opacity(0.7) : Color(hex: "#1A1A1A").opacity(0.7)))
                                .frame(maxWidth: .infinity).frame(height: 38)
                                .background(Capsule().fill(selected ? accent : (isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05))))
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }

                Picker("", selection: Binding(
                    get: { rule?.cadence ?? autoCadence },
                    set: { c in
                        autoCadence = c
                        store.setAutoSave(goalID: live.id, amount: rule?.amount ?? autoAmount, cadence: c)
                    }
                )) {
                    ForEach(SaveCadence.allCases, id: \.self) { c in
                        Text(cadenceTab(c)).tag(c)
                    }
                }
                .pickerStyle(.segmented)

                if let r = store.autoSaveRule(for: live.id) {
                    Text("Next: \(EcilyFormat.currency(r.amount)) on \(r.nextRun.formatted(.dateTime.month(.abbreviated).day()))")
                        .font(EcilyDesign.Fonts.display(12, weight: .medium))
                        .foregroundColor(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.92))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05), lineWidth: 1)))
    }

    private func cadenceTab(_ c: SaveCadence) -> String {
        switch c {
        case .weekly:   return "Weekly"
        case .biweekly: return "2 Weeks"
        case .monthly:  return "Monthly"
        }
    }

    @ViewBuilder
    private var activitySection: some View {
        let acts = store.activity(for: live.id, limit: 8)
        if !acts.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("ACTIVITY")
                    .font(EcilyDesign.Fonts.display(10, weight: .black)).tracking(1.5)
                    .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                VStack(spacing: 0) {
                    ForEach(acts) { c in
                        HStack(spacing: 10) {
                            Image(systemName: c.source.icon)
                                .font(EcilyDesign.Fonts.sans(13, weight: .semibold))
                                .foregroundColor(accent)
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(accent.opacity(0.12)))
                            VStack(alignment: .leading, spacing: 1) {
                                Text(c.source.label)
                                    .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                                Text(c.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(EcilyDesign.Typography.caption(.medium))
                                    .foregroundColor(isDark ? .white.opacity(0.4) : Color(hex: "#1A1A1A").opacity(0.4))
                            }
                            Spacer()
                            Text("+\(EcilyFormat.currency(c.amount))")
                                .font(EcilyDesign.Fonts.mono(14, weight: .bold))
                                .foregroundColor(accent)
                        }
                        .padding(.vertical, 9)
                        if c.id != acts.last?.id {
                            Divider().opacity(isDark ? 0.12 : 0.5)
                        }
                    }
                }
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.92))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05), lineWidth: 1)))
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Big ring
                    ZStack {
                        Circle()
                            .stroke(isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.07), lineWidth: 10)
                        Circle()
                            .trim(from: 0, to: live.progress)
                            .stroke(live.isComplete ? EcilyDesign.Colors.success : accent,
                                    style: StrokeStyle(lineWidth: 10, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .animation(EcilyMotion.fill, value: live.progress)
                        VStack(spacing: 4) {
                            Image(systemName: live.iconName)
                                .font(EcilyDesign.Fonts.sans(30, weight: .semibold))
                                .foregroundColor(live.isComplete ? EcilyDesign.Colors.success : accent)
                            Text("\(Int(live.progress * 100))%")
                                .font(EcilyDesign.Fonts.display(18, weight: .black).monospacedDigit())
                                .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                        }
                    }
                    .frame(width: 140, height: 140)
                    .padding(.top, 8)

                    // Stats
                    HStack(spacing: 0) {
                        statCell(label: "SAVED",   value: EcilyFormat.currency(live.savedAmount),  color: accent)
                        Divider().frame(height: 36)
                        statCell(label: "LEFT",    value: EcilyFormat.currency(live.remaining),    color: isDark ? .white : Color(hex: "#1A1A1A"))
                        Divider().frame(height: 36)
                        statCell(label: "GOAL",    value: EcilyFormat.currency(live.targetAmount), color: isDark ? .white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.5))
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.92))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05), lineWidth: 1)))

                    // Deadline info
                    if let dl = live.deadline {
                        let daysLeft = max(0, Int(Date().distance(to: dl) / 86400))
                        let weekly = live.weeklyNeeded()
                        HStack(spacing: 8) {
                            Image(systemName: "calendar")
                                .foregroundColor(accent)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(daysLeft) days until deadline")
                                    .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                                if let w = weekly, w > 0 {
                                    Text("Save \(EcilyFormat.currency(w))/week to hit it")
                                        .font(EcilyDesign.Fonts.display(12, weight: .medium))
                                        .foregroundColor(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                                }
                            }
                            Spacer()
                        }
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(accent.opacity(isDark ? 0.10 : 0.07)))
                    }

                    // Contribute
                    if !live.isComplete {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("ADD TO GOAL")
                                .font(EcilyDesign.Fonts.display(10, weight: .black))
                                .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                                .tracking(1.5)

                            HStack(spacing: 8) {
                                ForEach([10.0, 20, 50, 100], id: \.self) { amt in
                                    Button {
                                        contribute(amt)
                                    } label: {
                                        Text("+\(EcilyFormat.currency(amt))")
                                            .font(EcilyDesign.Fonts.mono(14, weight: .bold))
                                            .foregroundColor(.white)
                                            .frame(maxWidth: .infinity).frame(height: 46)
                                            .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .fill(accent))
                                    }
                                    .buttonStyle(PressableButtonStyle())
                                }
                            }

                            // Custom amount
                            HStack(spacing: 10) {
                                Text("$").font(EcilyDesign.Typography.body(.bold))
                                    .foregroundColor(isDark ? .white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.5))
                                TextField("Custom amount", text: $customText)
                                    .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                                    .keyboardType(.decimalPad)
                                if let v = Double(customText), v > 0 {
                                    Button {
                                        contribute(v)
                                        customText = ""
                                    } label: {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(EcilyDesign.Fonts.sans(24, weight: .regular))
                                            .foregroundColor(accent)
                                    }
                                }
                            }
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04)))
                        }
                    } else {
                        VStack(spacing: 8) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(EcilyDesign.Fonts.sans(40, weight: .regular))
                                .foregroundColor(EcilyDesign.Colors.success)
                            Text("Goal complete!")
                                .font(EcilyDesign.Typography.headline(.black))
                                .foregroundColor(EcilyDesign.Colors.success)
                            Text("You saved \(EcilyFormat.currency(live.targetAmount)).")
                                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                                .foregroundColor(isDark ? .white.opacity(0.5) : Color(hex: "#1A1A1A").opacity(0.5))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(20)
                        .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(EcilyDesign.Colors.success.opacity(0.10)))
                    }

                    autoSaveSection
                    activitySection
                }
                .padding(20)
            }
            .background(isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase)
            .navigationTitle(live.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss() }
                        .foregroundColor(accent)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        confirmDelete = true
                    } label: {
                        Image(systemName: "trash")
                            .font(EcilyDesign.Fonts.sans(14, weight: .regular))
                            .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                    }
                }
            }
            .confirmationDialog("Delete this goal?", isPresented: $confirmDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    store.deleteGoal(id: live.id)
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: { Text("Your saved amount won't be refunded — this just removes the goal.") }
            .overlay {
                if let pct = milestoneHit {
                    milestoneOverlay(percent: pct)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.88)),
                            removal: .opacity
                        ))
                        .onTapGesture {
                            withAnimation(.easeOut(duration: 0.25)) { milestoneHit = nil }
                        }
                        .zIndex(200)
                }
            }
        }
        .presentationDetents([.large])
        .presentationCornerRadius(32)
        .presentationDragIndicator(.visible)
        .onDisappear { choreo.cancelAll() }
    }

    @ViewBuilder
    private func milestoneOverlay(percent: Int) -> some View {
        ZStack {
            EcilyDesign.Colors.void.opacity(0.72).ignoresSafeArea()
            ConfettiView().ignoresSafeArea().allowsHitTesting(false)
            VStack(spacing: 14) {
                Image(systemName: percent == 100 ? "checkmark.seal.fill" : "flame.fill")
                    .font(EcilyDesign.Fonts.sans(52, weight: .regular))
                    .foregroundColor(percent == 100 ? EcilyDesign.Colors.success : EcilyDesign.Colors.gold)
                Text(percent == 100 ? "Goal Complete!" : "\(percent)% There!")
                    .font(EcilyDesign.Typography.title(.black))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Text(milestoneMessage(percent: percent))
                    .font(EcilyDesign.Fonts.display(15, weight: .medium))
                    .foregroundColor(isDark ? .white.opacity(0.65) : Color(hex: "#1A1A1A").opacity(0.65))
                    .multilineTextAlignment(.center)
                Text("Tap to continue")
                    .font(EcilyDesign.Fonts.display(12, weight: .medium))
                    .foregroundColor(isDark ? .white.opacity(0.30) : Color(hex: "#1A1A1A").opacity(0.30))
                    .padding(.top, 4)
            }
            .padding(36)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(isDark ? EcilyDesign.Colors.darkCard : .white)
                    .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(accent.opacity(0.35), lineWidth: 1))
                    .shadow(color: accent.opacity(0.20), radius: 32, y: 8)
            )
            .padding(.horizontal, 32)
        }
    }

    private func milestoneMessage(percent: Int) -> String {
        switch percent {
        case 25:  return "Great start! Keep the momentum going."
        case 50:  return "Halfway there! You're crushing it."
        case 75:  return "Almost done! The finish line is in sight."
        case 100: return "You did it! Time to celebrate and set your next goal."
        default:  return "Keep going!"
        }
    }

    private func statCell(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(label)
                .font(EcilyDesign.Fonts.display(9, weight: .black))
                .foregroundColor(isDark ? .white.opacity(0.30) : Color(hex: "#1A1A1A").opacity(0.30))
                .tracking(1.4)
            Text(value)
                .font(EcilyDesign.Fonts.mono(15, weight: .black))
                .foregroundColor(color)
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Quick Add Sheet

struct QuickAddSheet: View {
    @EnvironmentObject private var store: SpendingStore
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var selectedCategory: SpendingCategory = .food
    @State private var selectedMerchant: Merchant? = nil
    @State private var customAmountText = ""
    @State private var showCustom = false
    @State private var logged = false
    @State private var cilyMessage = ""
    @State private var appeared = false
    @State private var showCustomMerchantEntry = false
    @State private var customMerchantName = ""
    @FocusState private var customMerchantFocused: Bool

    private var isDark: Bool { colorScheme == .dark }
    private var accent: Color { userVM.accentColor }
    private var merchants: [Merchant] { Merchant.byCategory[selectedCategory] ?? [] }

    var body: some View {
        VStack(spacing: 0) {
            if logged {
                confirmedState
            } else if let merchant = selectedMerchant {
                amountPickerState(merchant: merchant)
            } else if showCustomMerchantEntry {
                customMerchantEntryState
            } else {
                merchantPickerState
            }
        }
        .background(isDark ? EcilyDesign.Colors.darkCard : Color(hex: "#F8F7F5"))
        .presentationDetents([.height(560)])
        .presentationCornerRadius(32)
        .presentationDragIndicator(.visible)
        .animation(EcilyMotion.slam, value: selectedCategory)
        .animation(EcilyMotion.slam, value: selectedMerchant?.id)
        .animation(EcilyMotion.flow, value: logged)
        .onAppear {
            withAnimation(EcilyMotion.transition.delay(0.05)) { appeared = true }
        }
    }

    // MARK: Step 1 — Category + Merchants

    private var merchantPickerState: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Log a spend")
                    .font(EcilyDesign.Typography.headline(.black))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(EcilyDesign.Fonts.sans(24, weight: .regular))
                        .foregroundColor(isDark ? .white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25))
                }
            }
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 16)

            // Category tab strip
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(SpendingCategory.allCases, id: \.self) { cat in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            withAnimation(EcilyMotion.toggle) {
                                selectedCategory = cat
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: cat.icon)
                                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                                Text(store.categoryLabel(cat))
                                    .font(EcilyDesign.Typography.label(.bold))
                            }
                            .foregroundColor(selectedCategory == cat
                                ? (isDark ? EcilyDesign.Colors.void : .white)
                                : (isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.55)))
                            .padding(.horizontal, 14).padding(.vertical, 9)
                            .background(
                                Capsule().fill(selectedCategory == cat
                                    ? cat.color
                                    : (isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06)))
                            )
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
            }

            // Merchant grid
            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 14) {
                    ForEach(merchants) { merchant in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            withAnimation(EcilyMotion.toggle) {
                                selectedMerchant = merchant
                                showCustom = false
                                customAmountText = ""
                            }
                        } label: {
                            VStack(spacing: 8) {
                                MerchantIcon(merchant: merchant, size: 52)
                                Text(merchant.name)
                                    .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                                    .foregroundColor(isDark ? .white.opacity(0.70) : Color(hex: "#1A1A1A").opacity(0.70))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.65)
                            }
                        }
                        .buttonStyle(PressableButtonStyle())
                    }

                    // Custom merchant tile
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(EcilyMotion.toggle) {
                            customMerchantName = ""
                            showCustomMerchantEntry = true
                        }
                    } label: {
                        VStack(spacing: 8) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.04))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .strokeBorder(
                                                isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.10),
                                                style: StrokeStyle(lineWidth: 1.5, dash: [4, 4])
                                            )
                                    )
                                Image(systemName: "pencil")
                                    .font(EcilyDesign.Typography.headline(.medium))
                                    .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                            }
                            .frame(width: 52, height: 52)
                            Text("Custom")
                                .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                                .foregroundColor(isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.40))
                        }
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 28)
            }
        }
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Custom Merchant Entry

    private var customMerchantEntryState: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(EcilyMotion.toggle) {
                        showCustomMerchantEntry = false
                        customMerchantName = ""
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                        Text(selectedCategory.label)
                            .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                    }
                    .foregroundColor(isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.55))
                }
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(EcilyDesign.Fonts.sans(24, weight: .regular))
                        .foregroundColor(isDark ? .white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25))
                }
            }
            .padding(.horizontal, 20).padding(.top, 20)

            Spacer()

            VStack(spacing: 20) {
                Image(systemName: "pencil.line")
                    .font(EcilyDesign.Fonts.sans(44, weight: .thin))
                    .foregroundColor(isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45))
                Text("What did you spend on?")
                    .font(EcilyDesign.Fonts.display(22, weight: .black))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                    .multilineTextAlignment(.center)

                TextField("e.g. Boba, Gas, Birthday gift", text: $customMerchantName)
                    .font(EcilyDesign.Fonts.display(17, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .focused($customMerchantFocused)
                    .submitLabel(.done)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(accent.opacity(customMerchantName.isEmpty ? 0 : 0.45), lineWidth: 1.5)))
                    .padding(.horizontal, 4)
                    .onSubmit {
                        commitCustomMerchant()
                    }

                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    commitCustomMerchant()
                } label: {
                    Text("Next →")
                        .font(EcilyDesign.Typography.body(.bold))
                        .foregroundColor(customMerchantName.trimmingCharacters(in: .whitespaces).isEmpty
                                         ? (isDark ? .white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25))
                                         : (isDark ? EcilyDesign.Colors.void : .white))
                        .frame(maxWidth: .infinity).frame(height: 52)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(customMerchantName.trimmingCharacters(in: .whitespaces).isEmpty
                                  ? (isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                                  : accent))
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(customMerchantName.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal, 28)

            Spacer()
        }
        .onAppear { customMerchantFocused = true }
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal:   .move(edge: .leading).combined(with: .opacity)
        ))
    }

    private func commitCustomMerchant() {
        let name = customMerchantName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        let merchant = Merchant(
            id: "custom_\(UUID().uuidString)",
            name: name,
            icon: selectedCategory.icon,
            brandColor: selectedCategory.color,
            category: selectedCategory,
            defaultAmounts: [5, 10, 20, 50]
        )
        withAnimation(EcilyMotion.toggle) {
            selectedMerchant = merchant
            showCustomMerchantEntry = false
            showCustom = false
            customAmountText = ""
        }
    }

    // MARK: Step 2 — Amount Picker

    private func amountPickerState(merchant: Merchant) -> some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(EcilyMotion.toggle) {
                        selectedMerchant = nil; showCustom = false; customAmountText = ""
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                        Text(selectedCategory.label)
                            .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                    }
                    .foregroundColor(isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.55))
                }
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(EcilyDesign.Fonts.sans(24, weight: .regular))
                        .foregroundColor(isDark ? .white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25))
                }
            }
            .padding(.horizontal, 20).padding(.top, 20)

            // Merchant identity row
            HStack(spacing: 14) {
                MerchantIcon(merchant: merchant, size: 60)
                VStack(alignment: .leading, spacing: 3) {
                    Text(merchant.name)
                        .font(EcilyDesign.Fonts.display(24, weight: .black))
                        .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                    Text(merchant.category.label)
                        .font(EcilyDesign.Typography.label(.semibold))
                        .foregroundColor(merchant.brandColor)
                }
                Spacer()
            }
            .padding(.horizontal, 20).padding(.top, 18)

            Text("How much?")
                .font(EcilyDesign.Fonts.display(12, weight: .bold))
                .tracking(1)
                .foregroundColor(isDark ? .white.opacity(0.30) : Color(hex: "#1A1A1A").opacity(0.30))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20).padding(.top, 20)

            // Amount chips + custom
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(merchant.defaultAmounts, id: \.self) { amount in
                        Button {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            logEntry(merchant: merchant, amount: amount)
                        } label: {
                            Text(EcilyFormat.currency(amount))
                                .font(EcilyDesign.Fonts.mono(16, weight: .bold))
                                .foregroundColor(isDark ? EcilyDesign.Colors.void : .white)
                                .padding(.horizontal, 24).frame(height: 52)
                                .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(accent)
                                    .shadow(color: accent.opacity(0.35), radius: 10, y: 4))
                        }
                        .buttonStyle(PressableButtonStyle())
                    }

                    if showCustom {
                        HStack(spacing: 6) {
                            Text("$").font(EcilyDesign.Typography.body(.bold))
                                .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                            TextField("0", text: $customAmountText)
                                .font(EcilyDesign.Fonts.mono(16, weight: .bold))
                                .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                                .keyboardType(.decimalPad).frame(width: 64)
                            if let v = Double(customAmountText), v > 0 {
                                Button {
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                    logEntry(merchant: merchant, amount: v)
                                } label: {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(EcilyDesign.Fonts.sans(24, weight: .regular)).foregroundColor(accent)
                                }
                            }
                        }
                        .padding(.horizontal, 16).frame(height: 52)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(accent.opacity(0.40), lineWidth: 1.5)))
                    } else {
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            withAnimation(EcilyMotion.toggle) { showCustom = true }
                        } label: {
                            Text("Custom")
                                .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                                .foregroundColor(isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50))
                                .padding(.horizontal, 20).frame(height: 52)
                                .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05))
                                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .strokeBorder(isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.08), lineWidth: 1)))
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.top, 10).padding(.bottom, 32)
        }
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal:   .move(edge: .leading).combined(with: .opacity)
        ))
    }

    // MARK: Confirmed state

    private var confirmedState: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle().fill(EcilyDesign.Colors.success.opacity(0.12)).frame(width: 80, height: 80)
                Image(systemName: "checkmark")
                    .font(EcilyDesign.Fonts.display(32, weight: .bold))
                    .foregroundColor(EcilyDesign.Colors.success)
            }
            Text("Logged!")
                .font(EcilyDesign.Fonts.display(26, weight: .black))
                .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
            Text(cilyMessage)
                .font(EcilyDesign.Fonts.display(15, weight: .medium))
                .foregroundColor(isDark ? .white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.55))
                .multilineTextAlignment(.center).padding(.horizontal, 32)
            Spacer()
            HStack(spacing: 12) {
                Button {
                    selectedMerchant = nil; customAmountText = ""
                    showCustom = false; logged = false
                } label: {
                    Text("Log Another")
                        .font(EcilyDesign.Fonts.display(15, weight: .semibold))
                        .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                        .frame(maxWidth: .infinity).frame(height: 52)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06)))
                }
                Button { dismiss() } label: {
                    Text("Done")
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundColor(isDark ? EcilyDesign.Colors.void : .white)
                        .frame(maxWidth: .infinity).frame(height: 52)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(accent))
                }
            }
            .padding(.horizontal, 20).padding(.bottom, 28)
        }
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.92)),
            removal: .opacity
        ))
    }

    // MARK: Log

    private func logEntry(merchant: Merchant, amount: Double) {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        store.add(SpendingEntry(amount: amount, category: merchant.category, note: merchant.name, date: Date()))
        cilyMessage = cilyReaction(amount: amount, merchant: merchant)
        withAnimation(EcilyMotion.flow) { logged = true }
    }

    private func cilyReaction(amount: Double, merchant: Merchant) -> String {
        let remaining = store.monthlyBudget - store.thisMonthTotal
        if store.budgetFraction > 0.95 { return "Almost at your limit! Careful for the rest of the month." }
        if store.budgetFraction > 0.80 { return "You've used \(Int(store.budgetFraction * 100))% of your budget — watch it." }
        switch merchant.category {
        case .savings: return "Logged — every dollar you save now compounds later. Keep it up."
        case .food:
            if amount > 25 { return "Nice meal! Cook a few times this week and you'll save fast." }
            return "Food adds up — tracking it is exactly how you stay ahead."
        case .fun: return "Fun money logged! Planned spending is totally fine."
        case .bills: return "Bills logged. \(EcilyFormat.currency(remaining)) available this month."
        default: return "Logged. \(EcilyFormat.currency(remaining)) left this month."
        }
    }
}

// MARK: - Got Paid Sheet

struct GotPaidSheet: View {
    @EnvironmentObject private var store: SpendingStore
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var amountText = ""
    @State private var saved = false
    @FocusState private var amountFocused: Bool

    private var isDark: Bool { colorScheme == .dark }
    private var accent: Color { userVM.accentColor }
    private var amount: Double? { Double(amountText) }

    var body: some View {
        VStack(spacing: 0) {
            if saved {
                savedState
            } else {
                entryState
            }
        }
        .background(isDark ? EcilyDesign.Colors.darkCard : Color(hex: "#F8F7F5"))
        .presentationDetents([.height(420)])
        .presentationCornerRadius(32)
        .presentationDragIndicator(.visible)
    }

    private var entryState: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Got paid")
                    .font(EcilyDesign.Typography.headline(.black))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(EcilyDesign.Fonts.sans(24, weight: .regular))
                        .foregroundColor(isDark ? .white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25))
                }
            }
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 8)

            Text("How much did you receive?")
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20).padding(.bottom, 24)

            // Big dollar amount field
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("$")
                    .font(EcilyDesign.Fonts.display(32, weight: .bold))
                    .foregroundColor(isDark ? .white.opacity(0.45) : Color(hex: "#1A1A1A").opacity(0.45))
                TextField("0", text: $amountText)
                    .font(EcilyDesign.Fonts.mono(48, weight: .black))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                    .keyboardType(.decimalPad)
                    .focused($amountFocused)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 20)

            // Quick amount chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach([250.0, 500, 750, 1000, 1500, 2000], id: \.self) { chip in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            amountText = chip.truncatingRemainder(dividingBy: 1) == 0
                                ? String(Int(chip)) : String(chip)
                        } label: {
                            Text(EcilyFormat.currency(chip))
                                .font(EcilyDesign.Fonts.mono(13, weight: .semibold))
                                .foregroundColor(isDark ? .white.opacity(0.7) : Color(hex: "#1A1A1A").opacity(0.7))
                                .padding(.horizontal, 14).padding(.vertical, 9)
                                .background(Capsule()
                                    .fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05)))
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 24)

            Button {
                guard let v = amount, v > 0 else { return }
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                store.setIncome(v)
                withAnimation(EcilyMotion.flow) { saved = true }
            } label: {
                Text("Update income")
                    .font(EcilyDesign.Typography.body(.bold))
                    .foregroundColor(amount != nil && amount! > 0
                                     ? (isDark ? EcilyDesign.Colors.void : .white)
                                     : (isDark ? .white.opacity(0.25) : Color(hex: "#1A1A1A").opacity(0.25)))
                    .frame(maxWidth: .infinity).frame(height: 56)
                    .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(amount != nil && amount! > 0
                              ? accent
                              : (isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))))
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(amount == nil || amount! <= 0)
            .padding(.horizontal, 20)
        }
        .onAppear { amountFocused = true }
    }

    private var savedState: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle().fill(EcilyDesign.Colors.success.opacity(0.12)).frame(width: 80, height: 80)
                Image(systemName: "checkmark.circle.fill")
                    .font(EcilyDesign.Fonts.sans(40, weight: .regular))
                    .foregroundColor(EcilyDesign.Colors.success)
            }
            Text("Income updated!")
                .font(EcilyDesign.Fonts.display(24, weight: .black))
                .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
            Text("Your budget has been recalculated based on \(EcilyFormat.currency(store.monthlyIncome))/month.")
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer()
            Button { dismiss() } label: {
                Text("Done")
                    .font(EcilyDesign.Typography.body(.bold))
                    .foregroundColor(isDark ? EcilyDesign.Colors.void : .white)
                    .frame(maxWidth: .infinity).frame(height: 56)
                    .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(accent))
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.92)), removal: .opacity))
    }
}

// MARK: - Merchant Icon (iOS app icon style)

struct MerchantIcon: View {
    let merchant: Merchant
    let size: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }

    /// Neutral adaptive tile — the brand color lives on the glyph only,
    /// keeping recognition without a rainbow of saturated fills.
    private var tileFill: Color {
        isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.05)
    }

    private var tileStroke: Color {
        isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05)
    }

    /// Very dark brand colors get lifted so the glyph stays legible on the tile.
    private var glyphColor: Color {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(merchant.brandColor).getRed(&r, green: &g, blue: &b, alpha: &a)
        let luminance = 0.299 * r + 0.587 * g + 0.114 * b
        if isDark && luminance < 0.22 { return .white.opacity(0.85) }
        if !isDark && luminance > 0.88 { return Color(hex: "#1A1A1A").opacity(0.75) }
        return merchant.brandColor
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                .fill(tileFill)
                .overlay(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                    .strokeBorder(tileStroke, lineWidth: 1))
            Image(systemName: merchant.icon)
                .font(EcilyDesign.Fonts.display(size * 0.38, weight: .bold))
                .foregroundColor(glyphColor)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Category Row

private struct CategoryRow: View {
    let category: SpendingCategory
    let amount: Double
    let monthTotal: Double
    var customLabel: String? = nil
    @Environment(\.colorScheme) private var colorScheme
    private var fraction: CGFloat { monthTotal > 0 ? CGFloat(amount / monthTotal) : 0 }
    private var isDark: Bool { colorScheme == .dark }
    private var displayLabel: String { customLabel ?? category.label }

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Image(systemName: category.icon)
                    .font(EcilyDesign.Typography.label(.semibold))
                    .foregroundColor(category.color).frame(width: 20)
                Text(displayLabel)
                    .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Spacer()
                Text(EcilyFormat.currency(amount))
                    .font(EcilyDesign.Fonts.mono(14, weight: .bold))
                    .monospacedDigit()
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Text("\(Int(fraction * 100))%")
                    .font(EcilyDesign.Fonts.display(12, weight: .medium))
                    .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
                    .frame(width: 36, alignment: .trailing)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.06)).frame(height: 4)
                    Capsule().fill(category.color).frame(width: geo.size.width * fraction, height: 4)
                }
            }.frame(height: 4)
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(isDark ? Color.white.opacity(0.04) : Color.white)
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.04), lineWidth: 1)))
    }
}

// MARK: - Entry Row

private struct EntryRow: View {
    let entry: SpendingEntry
    let isDark: Bool
    let onDelete: () -> Void

    private var merchant: Merchant? {
        Merchant.all.first { $0.name.lowercased() == entry.note.lowercased() }
    }

    var body: some View {
        HStack(spacing: 12) {
            if let m = merchant {
                MerchantIcon(merchant: m, size: 36)
            } else {
                ZStack {
                    Circle().fill(entry.category.color.opacity(0.15)).frame(width: 36, height: 36)
                    Image(systemName: entry.category.icon)
                        .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                        .foregroundColor(entry.category.color)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.note.isEmpty ? entry.category.label : entry.note)
                    .font(EcilyDesign.Fonts.display(14, weight: .semibold))
                    .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
                Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                    .font(EcilyDesign.Fonts.display(12, weight: .medium))
                    .foregroundColor(isDark ? .white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))
            }
            Spacer()
            Text(EcilyFormat.currency(entry.amount))
                .font(EcilyDesign.Fonts.mono(15, weight: .bold))
                .foregroundColor(isDark ? .white : Color(hex: "#1A1A1A"))
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive, action: onDelete) { Label("Delete", systemImage: "trash") }
        }
    }
}
