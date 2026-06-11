// BudgetCityGames2.swift
// ecily — Handcrafted games for Budget City episodes 5–7 and fallback.

import SwiftUI

// MARK: - Game 5: Subscription Audit — Subscriptions Stack Silently (bc_coffeeshop)

private struct SubItem: Identifiable {
    let id = UUID()
    let icon: String
    let name: String
    let monthly: Double
    var on: Bool = true  // start opted-in — lesson is to CUT, not to add
}

struct SubscriptionAuditGame: View {
    let accent: Color
    let onResult: (Bool, Double) -> Void
    var onMoment: ((BudgetMomentDraft) -> Void)? = nil

    @Environment(\.colorScheme) private var colorScheme
    @State private var subs: [SubItem] = [
        SubItem(icon: "play.rectangle.fill",     name: "Netflix",            monthly: 15.99),
        SubItem(icon: "music.note",              name: "Spotify",            monthly: 10.99),
        SubItem(icon: "bag.fill",                name: "DoorDash DashPass",  monthly: 9.99),
        SubItem(icon: "gamecontroller.fill",     name: "Xbox Game Pass",     monthly: 14.99),
        SubItem(icon: "tv.fill",                 name: "Hulu",               monthly: 7.99),
        SubItem(icon: "cart.fill",               name: "Amazon Prime",       monthly: 14.99),
        SubItem(icon: "music.mic",               name: "Apple Music",        monthly: 10.99),
        SubItem(icon: "bubble.left.fill",        name: "Discord Nitro",      monthly: 9.99),
        SubItem(icon: "bolt.circle.fill",        name: "YouTube Premium",    monthly: 13.99),
        SubItem(icon: "figure.run",              name: "Gym Membership",     monthly: 35.00),
        SubItem(icon: "camera.fill",             name: "Snapchat+",          monthly: 3.99),
        SubItem(icon: "cloud.fill",              name: "iCloud+ 200GB",      monthly: 2.99),
    ]
    @State private var appeared = false
    @State private var revealed = false

    private var isDark: Bool         { colorScheme == .dark }
    private var tp: Color            { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var ts: Color            { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }
    private var monthly: Double      { subs.filter(\.on).reduce(0) { $0 + $1.monthly } }
    private var annual: Double       { monthly * 12 }
    private let minWage: Double      = 12.0
    private var hoursAtMinWage: Int  { Int(annual / minWage) }
    private var tenYear: Double      { annual * (pow(1.07, 10) - 1) / 0.07 }
    private var isPassing: Bool      { monthly <= 35 }
    private var isRedZone: Bool      { monthly > 60 }
    // Discretionary income ~$240/week net (from paycheck episode)
    private var freedomPct: Double   { max(0, 1.0 - monthly / 240.0) }
    private var freedomColor: Color  {
        freedomPct > 0.85 ? EcilyDesign.Colors.wallStreetGreen
        : freedomPct > 0.65 ? EcilyDesign.Colors.warning
        : EcilyDesign.Colors.error
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 5) {
                Text("THE SUBSCRIPTION DRAIN")
                    .font(.system(size: 11, weight: .black, design: .rounded)).tracking(3.0)
                    .foregroundStyle(accent.opacity(0.75))
                Text("This is what you'd spend. Cut what you can.")
                    .font(.system(size: 14, weight: .medium, design: .rounded)).foregroundStyle(ts)
            }.padding(.top, 88)

            // Live cost HUD
            HStack(spacing: 0) {
                statCell("/ MONTH", "$\(String(format: "%.0f", monthly))",
                         isRedZone ? EcilyDesign.Colors.error : (isPassing ? EcilyDesign.Colors.wallStreetGreen : tp))
                Divider().frame(height: 36).background(EcilyDesign.Colors.adaptiveBorder(colorScheme))
                statCell("/ YEAR", "$\(Int(annual))",
                         isRedZone ? EcilyDesign.Colors.error : ts)
                Divider().frame(height: 36).background(EcilyDesign.Colors.adaptiveBorder(colorScheme))
                statCell("HRS WORKED", "\(hoursAtMinWage)", EcilyDesign.Colors.warning)
            }
            .padding(.vertical, 16)

            // Freedom meter
            VStack(spacing: 6) {
                HStack {
                    Text("INCOME FREEDOM")
                        .font(.system(size: 10, weight: .black, design: .rounded)).tracking(2.0)
                        .foregroundStyle(ts)
                    Spacer()
                    Text("\(Int(freedomPct * 100))%")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .foregroundStyle(freedomColor)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.35, dampingFraction: 0.80), value: freedomPct)
                }
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.06))
                            .frame(height: 5)
                        Capsule().fill(freedomColor)
                            .frame(width: max(8, g.size.width * CGFloat(freedomPct)), height: 5)
                            .animation(.spring(response: 0.55, dampingFraction: 0.85), value: freedomPct)
                    }
                }.frame(height: 5)
            }
            .padding(.horizontal, 20).padding(.bottom, 12)

            // Subscription grid
            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach($subs) { $sub in
                        subCell(sub: $sub)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
            .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 16)
            .animation(.spring(response: 0.45, dampingFraction: 0.82), value: appeared)

            // 10-year invest reveal
            if monthly > 0 {
                VStack(spacing: 4) {
                    Text("IF INVESTED FOR 10 YEARS")
                        .font(.system(size: 10, weight: .black, design: .rounded)).tracking(2.2)
                        .foregroundStyle(ts)
                    Text("$\(Int(tenYear))")
                        .font(.system(size: 26, weight: .black, design: .monospaced))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.35, dampingFraction: 0.80), value: tenYear)
                    Text(MoneyTranslator.equivalent(tenYear))
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(ts.opacity(0.60))
                        .animation(.spring(response: 0.35, dampingFraction: 0.80), value: tenYear)
                }
                .padding(.top, 8)
                .transition(.opacity.combined(with: .offset(y: 6)))
            }

            Button { emitMoment(); onResult(isPassing, freedomPct) } label: {
                Text(isPassing ? "DONE" : "CUT SOME · DONE")
                    .font(.system(size: 16, weight: .black, design: .rounded)).tracking(2.2)
                    .foregroundColor(isPassing ? .black : tp)
                    .padding(.horizontal, 52).padding(.vertical, 18)
                    .background(Capsule()
                        .fill(isPassing ? accent : EcilyDesign.Colors.adaptiveCardFill(colorScheme))
                        .overlay(Capsule().strokeBorder(
                            isPassing ? .clear : EcilyDesign.Colors.adaptiveBorder(colorScheme), lineWidth: 1))
                        .shadow(color: isPassing ? accent.opacity(0.38) : .clear, radius: 18, y: 6))
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.top, 20).padding(.bottom, 56)
            .animation(.spring(response: 0.30, dampingFraction: 0.80), value: isPassing)
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.12)) { appeared = true }
        }
    }

    @ViewBuilder
    private func subCell(sub: Binding<SubItem>) -> some View {
        let isOn = sub.wrappedValue.on
        let col: Color = isOn ? EcilyDesign.Colors.error : (isDark ? Color.white.opacity(0.55) : Color.black.opacity(0.40))

        Button {
            UIImpactFeedbackGenerator(style: isOn ? .medium : .light).impactOccurred()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.75)) {
                sub.wrappedValue.on.toggle()
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: sub.wrappedValue.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(isOn ? EcilyDesign.Colors.error : ts)
                    .frame(width: 22)
                VStack(alignment: .leading, spacing: 2) {
                    Text(sub.wrappedValue.name)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(isOn ? tp : ts)
                        .lineLimit(1)
                    Text("$\(String(format: "%.2f", sub.wrappedValue.monthly))/mo")
                        .font(.system(size: 11, weight: .black, design: .monospaced))
                        .foregroundStyle(isOn ? EcilyDesign.Colors.error : ts.opacity(0.60))
                }
                Spacer()
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(isOn ? EcilyDesign.Colors.error : ts.opacity(0.35))
            }
            .padding(.horizontal, 14).padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isOn
                          ? EcilyDesign.Colors.error.opacity(isDark ? 0.12 : 0.07)
                          : EcilyDesign.Colors.adaptiveCardFill(colorScheme))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(isOn ? EcilyDesign.Colors.error.opacity(0.30) : EcilyDesign.Colors.adaptiveBorder(colorScheme), lineWidth: 1))
            )
            .scaleEffect(isOn ? 1.01 : 1.0)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("\(sub.wrappedValue.name), $\(String(format: "%.2f", sub.wrappedValue.monthly)) per month")
        .accessibilityValue(isOn ? "On" : "Off")
        .accessibilityHint(isOn ? "Double tap to cut this subscription" : "Double tap to add it back")
    }

    private func emitMoment() {
        let kept = subs.filter(\.on)
        let originalTotal = subs.reduce(0) { $0 + $1.monthly }
        let cutAmount = max(0, originalTotal - monthly)
        if isPassing {
            onMoment?(BudgetMomentDraft(
                tag: .subscriptionCut,
                headline: "You cut $\(Int(cutAmount))/mo in subscriptions",
                detail: "Down to $\(Int(monthly))/mo. That's $\(Int(cutAmount * 12)) a year back in your pocket.",
                dollarsMonthly: cutAmount,
                dollarsOnce: 0
            ))
        } else {
            let priciest = kept.max(by: { $0.monthly < $1.monthly })
            onMoment?(BudgetMomentDraft(
                tag: .subscriptionKept,
                headline: "You kept \(priciest?.name ?? "your subscriptions")",
                detail: "\(priciest?.name ?? "your subscriptions") — $\(Int(monthly))/mo, $\(Int(monthly * 12)) a year, draining quietly.",
                dollarsMonthly: monthly,
                dollarsOnce: 0
            ))
        }
    }

    private func statCell(_ label: String, _ value: String, _ col: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 18, weight: .black, design: .monospaced))
                .foregroundStyle(col)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.35, dampingFraction: 0.80), value: value)
            Text(label)
                .font(.system(size: 9, weight: .black, design: .rounded)).tracking(1.5)
                .foregroundStyle(ts)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Game 6: The Mall Pull — Opportunity Cost (bc_mall)
// Two futures. One choice. No slider — because real life doesn't have a slider.

private struct MallItem {
    let name: String
    let icon: String
    let futureUse: String
}

private let mallItems: [MallItem] = [
    MallItem(name: "Air Jordan 1s",    icon: "shoe.2.fill",        futureUse: "First month of car insurance"),
    MallItem(name: "AirPods Pro",      icon: "headphones",         futureUse: "Half a month of groceries"),
    MallItem(name: "New Fit Drop",     icon: "bag.fill",           futureUse: "Start of an emergency fund"),
    MallItem(name: "Gaming Bundle",    icon: "gamecontroller.fill", futureUse: "3 months of subscription costs"),
    MallItem(name: "Smartwatch",       icon: "applewatch",         futureUse: "One month of rent, one day"),
]

private enum MallPhase { case friendPressure, deciding, chose(Bool) }

struct MallPullGame: View {
    let accent: Color
    let onResult: (Bool, Double) -> Void
    var onMoment: ((BudgetMomentDraft) -> Void)? = nil

    @Environment(\.colorScheme) private var colorScheme
    @State private var phase: MallPhase = .friendPressure
    @State private var appeared = false
    @State private var item: MallItem = mallItems[Int.random(in: 0..<mallItems.count)]

    private let price: Int         = 200
    private let tenYearValue: Int  = 394  // $200 @ 7% for 10 years
    private var isDark: Bool       { colorScheme == .dark }
    private var tp: Color          { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var ts: Color          { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 5) {
                Text("OPPORTUNITY COST")
                    .font(.system(size: 11, weight: .black, design: .rounded)).tracking(3.0)
                    .foregroundStyle(accent.opacity(0.75))
                Text("You have $\(price). Both futures are real.")
                    .font(.system(size: 14, weight: .medium, design: .rounded)).foregroundStyle(ts)
            }.padding(.top, 88)

            Spacer()

            switch phase {
            case .friendPressure:   friendPressureView
            case .deciding:         decidingView
            case .chose(let s):     choseView(saved: s)
            }

            Spacer()
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.15)) { appeared = true }
        }
    }

    // MARK: - Friend Pressure Phase

    private var friendPressureView: some View {
        VStack(spacing: 24) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("JORDAN")
                        .font(.system(size: 10, weight: .black, design: .rounded)).tracking(2.2)
                        .foregroundStyle(EcilyDesign.Colors.xpBlue.opacity(0.75))
                    Text("iMessage · just now")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(ts)
                }
                Spacer()
            }
            .padding(.horizontal, 28)
            .opacity(appeared ? 1 : 0)
            .animation(.easeOut(duration: 0.25).delay(0.10), value: appeared)

            VStack(alignment: .leading, spacing: 10) {
                chatBubble("yo just get the \(item.name)", delay: 0.18)
                chatBubble("everyone has one. you're literally the last person", delay: 0.34)
                chatBubble("its only $\(price) dont overthink it", delay: 0.50)
            }
            .padding(.horizontal, 28)

            VStack(spacing: 10) {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) { phase = .deciding }
                } label: {
                    Text("He's got a point...")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(tp).padding(.vertical, 16).frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(EcilyDesign.Colors.adaptiveCardFill(colorScheme))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(EcilyDesign.Colors.adaptiveBorder(colorScheme), lineWidth: 1))
                        )
                }
                .buttonStyle(PressableButtonStyle())

                Button {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    onMoment?(BudgetMomentDraft(
                        tag: .walkedAway,
                        headline: "You didn't even need to think about it.",
                        detail: "Jordan's pressure didn't move you. The $\(price) stayed in your pocket.",
                        dollarsMonthly: 0,
                        dollarsOnce: Double(price)
                    ))
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) { phase = .chose(true) }
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(1400))
                        onResult(true, 1.0)
                    }
                } label: {
                    Text("Not buying it.")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                        .padding(.vertical, 16).frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.10 : 0.06))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.30), lineWidth: 1))
                        )
                }
                .buttonStyle(PressableButtonStyle())
            }
            .padding(.horizontal, 28)
            .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 16)
            .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.58), value: appeared)
        }
    }

    private func chatBubble(_ text: String, delay: Double) -> some View {
        HStack(alignment: .bottom, spacing: 8) {
            Circle()
                .fill(EcilyDesign.Colors.xpBlue.opacity(isDark ? 0.25 : 0.15))
                .frame(width: 24, height: 24)
                .overlay(
                    Text("J")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .foregroundStyle(EcilyDesign.Colors.xpBlue)
                )
            Text(text)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(tp)
                .padding(.horizontal, 14).padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isDark ? Color.white.opacity(0.10) : Color.black.opacity(0.07))
                )
            Spacer()
        }
        .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 6)
        .animation(.spring(response: 0.38, dampingFraction: 0.82).delay(delay), value: appeared)
    }

    private var decidingView: some View {
        VStack(spacing: 28) {
            // Item identity
            VStack(spacing: 8) {
                Image(systemName: item.icon)
                    .font(.system(size: 52, weight: .semibold))
                    .foregroundStyle(accent).symbolRenderingMode(.hierarchical)
                    .opacity(appeared ? 1 : 0).scaleEffect(appeared ? 1 : 0.94)
                    .animation(.spring(response: 0.45, dampingFraction: 0.80), value: appeared)
                Text(item.name)
                    .font(.system(size: 28, weight: .black, design: .rounded)).tracking(-0.3)
                    .foregroundStyle(tp)
                    .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 10)
                    .animation(.spring(response: 0.45, dampingFraction: 0.80).delay(0.07), value: appeared)
                Text("$\(price)")
                    .font(.system(size: 18, weight: .black, design: .monospaced))
                    .foregroundStyle(ts)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.25).delay(0.12), value: appeared)
            }

            // Two futures side by side
            HStack(spacing: 12) {
                futurePannel(
                    title: "BUY IT",
                    icon: "cart.badge.plus",
                    color: EcilyDesign.Colors.error,
                    primary: "$\(price) gone today",
                    secondary: "Worth it for maybe a week"
                )
                Text("OR")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(ts)
                futurePannel(
                    title: "SAVE IT",
                    icon: "chart.line.uptrend.xyaxis",
                    color: EcilyDesign.Colors.wallStreetGreen,
                    primary: "$\(tenYearValue) in 10 years",
                    secondary: item.futureUse
                )
            }
            .padding(.horizontal, 24)
            .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 14)
            .animation(.spring(response: 0.45, dampingFraction: 0.82).delay(0.18), value: appeared)

            // Two irreversible buttons
            HStack(spacing: 12) {
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    onMoment?(BudgetMomentDraft(
                        tag: .splurge,
                        headline: "You bought the \(item.name)",
                        detail: "$\(price) gone. In 10 years that money would've been $\(tenYearValue).",
                        dollarsMonthly: 0,
                        dollarsOnce: Double(price)
                    ))
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) { phase = .chose(false) }
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(1400))
                        onResult(false, 0.0)
                    }
                } label: {
                    Text("BUY IT")
                        .font(.system(size: 14, weight: .black, design: .rounded)).tracking(1.5)
                        .foregroundStyle(EcilyDesign.Colors.error)
                        .padding(.horizontal, 28).padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .background(
                            Capsule().fill(EcilyDesign.Colors.error.opacity(isDark ? 0.12 : 0.08))
                                .overlay(Capsule().stroke(EcilyDesign.Colors.error.opacity(0.30), lineWidth: 1))
                        )
                }
                .buttonStyle(PressableButtonStyle())
                .accessibilityLabel("Buy it — $\(price) gone today")

                Button {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    onMoment?(BudgetMomentDraft(
                        tag: .walkedAway,
                        headline: "You walked away from the \(item.name)",
                        detail: "Kept the $\(price). Quietly, that was the strongest move of the season.",
                        dollarsMonthly: 0,
                        dollarsOnce: Double(price)
                    ))
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) { phase = .chose(true) }
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(1400))
                        onResult(true, 1.0)
                    }
                } label: {
                    Text("WALK AWAY")
                        .font(.system(size: 14, weight: .black, design: .rounded)).tracking(1.5)
                        .foregroundColor(.black)
                        .padding(.horizontal, 28).padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .background(
                            Capsule().fill(EcilyDesign.Colors.wallStreetGreen)
                                .shadow(color: EcilyDesign.Colors.wallStreetGreen.opacity(0.35), radius: 14, y: 5)
                        )
                }
                .buttonStyle(PressableButtonStyle())
                .accessibilityLabel("Walk away — keep the $\(price), worth $\(tenYearValue) in 10 years")
            }
            .padding(.horizontal, 24)
            .opacity(appeared ? 1 : 0)
            .animation(.easeOut(duration: 0.28).delay(0.24), value: appeared)
        }
    }

    private func futurePannel(title: String, icon: String, color: Color,
                              primary: String, secondary: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(color)
                Text(title)
                    .font(.system(size: 10, weight: .black, design: .rounded)).tracking(1.8)
                    .foregroundStyle(color)
            }
            Text(primary)
                .font(.system(size: 14, weight: .black, design: .monospaced))
                .foregroundStyle(tp)
                .lineLimit(2)
            Text(secondary)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(ts)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(color.opacity(isDark ? 0.08 : 0.05))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(color.opacity(0.22), lineWidth: 1))
        )
    }

    @ViewBuilder
    private func choseView(saved: Bool) -> some View {
        let col = saved ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
        VStack(spacing: 18) {
            Image(systemName: saved ? "checkmark.circle.fill" : item.icon)
                .font(.system(size: 56, weight: .semibold))
                .foregroundStyle(col).symbolRenderingMode(.hierarchical)
                .transition(.scale(scale: 0.94).combined(with: .opacity))

            Text(saved ? "Smart." : "It's yours.")
                .font(.system(size: 32, weight: .black, design: .rounded))
                .foregroundStyle(tp)

            Text(saved
                 ? "That $\(price) starts working for you today."
                 : "The $\(tenYearValue) it would've been in 10 years is gone.")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(ts).multilineTextAlignment(.center).padding(.horizontal, 40)
        }
        .transition(.opacity.combined(with: .offset(y: 12)))
    }
}

// MARK: - Game 7: Shock Absorber — Emergency Fund (bc_hospital)

private struct EmergencyScenario {
    let icon: String
    let headline: String
    let detail: String
    let amount: Double
}

private let emergencyScenarios: [EmergencyScenario] = [
    EmergencyScenario(icon: "iphone.gen3", headline: "Screen shattered.", detail: "Dropped it. Repair: $329. Apple can see you now.", amount: 329),
    EmergencyScenario(icon: "car.side", headline: "Car won't start.", detail: "Alternator died. Mechanic quote: $480. Need it by tomorrow.", amount: 480),
    EmergencyScenario(icon: "cross.fill", headline: "ER visit.", detail: "Sprained ankle at practice. Bill after insurance: $500.", amount: 500),
    EmergencyScenario(icon: "drop.fill", headline: "Burst pipe.", detail: "Called a plumber. Emergency rate. $450 due on arrival.", amount: 450),
]

struct ShockAbsorberGame: View {
    let accent: Color
    let savings: Double
    let cash: Double
    let onResult: (Bool, Double) -> Void
    var onMoment: ((BudgetMomentDraft) -> Void)? = nil

    @Environment(\.colorScheme) private var colorScheme
    @State private var preImpactDone = false
    @State private var extraSavings: Double = 0
    @State private var billDropped = false
    @State private var showResult = false
    @State private var showContinue = false
    @State private var scenario: EmergencyScenario = emergencyScenarios[Int.random(in: 0..<emergencyScenarios.count)]
    @State private var shake: CGFloat = 0

    private var billAmount: Double      { scenario.amount }
    private var effectiveSavings: Double { savings + extraSavings }
    private var isDark: Bool            { colorScheme == .dark }
    private var tp: Color               { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var ts: Color               { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }
    private var coverageRatio: Double   { effectiveSavings > 0 ? min(1.0, effectiveSavings / billAmount) : 0 }
    private var covered: Bool           { effectiveSavings >= billAmount * 0.9 }
    private var partial: Bool           { effectiveSavings > 0 && !covered }
    private var shortfall: Double       { max(0, billAmount - effectiveSavings) }
    private var creditInterest: Double  { shortfall * 0.24 }

    var body: some View {
        if !preImpactDone {
            preImpactView
        } else {
            emergencyView
        }
    }

    // MARK: - Pre-Impact Phase

    private var preImpactView: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 32) {
                VStack(spacing: 8) {
                    Text("CHAPTER 7 · FINALE")
                        .font(.system(size: 11, weight: .black, design: .rounded)).tracking(3.0)
                        .foregroundStyle(EcilyDesign.Colors.error.opacity(0.70))
                    Text("Something's about to go wrong.")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(tp).multilineTextAlignment(.center).padding(.horizontal, 32)
                    Text("Before it hits — this is what you have.")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(ts).multilineTextAlignment(.center)
                }

                VStack(spacing: 10) {
                    HStack {
                        Label("Emergency savings", systemImage: "shield.fill")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(savings > 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                        Spacer()
                        Text(savings > 0 ? EcilyFormat.currency(savings) : "$0")
                            .font(.system(size: 18, weight: .black, design: .monospaced))
                            .foregroundStyle(savings > 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                    }
                    if cash > 0 {
                        HStack {
                            Label("Cash on hand", systemImage: "dollarsign.circle.fill")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(EcilyDesign.Colors.gold)
                            Spacer()
                            Text(EcilyFormat.currency(cash))
                                .font(.system(size: 18, weight: .black, design: .monospaced))
                                .foregroundStyle(EcilyDesign.Colors.gold)
                        }
                    }
                }
                .padding(.horizontal, 36)

                VStack(spacing: 12) {
                    if cash >= 100 {
                        Button {
                            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                            extraSavings = 100
                            withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) { preImpactDone = true }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "shield.fill")
                                    .font(.system(size: 14, weight: .bold))
                                Text("MOVE $100 TO SAVINGS NOW")
                                    .font(.system(size: 15, weight: .black, design: .rounded)).tracking(1.5)
                            }
                            .foregroundColor(.black)
                            .padding(.horizontal, 28).padding(.vertical, 18)
                            .frame(maxWidth: .infinity)
                            .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen)
                                .shadow(color: EcilyDesign.Colors.wallStreetGreen.opacity(0.35), radius: 14, y: 5))
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) { preImpactDone = true }
                    } label: {
                        Text("Keep going as-is")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(ts).padding(.vertical, 16).frame(maxWidth: .infinity)
                            .background(Capsule()
                                .fill(EcilyDesign.Colors.adaptiveCardFill(colorScheme))
                                .overlay(Capsule().stroke(EcilyDesign.Colors.adaptiveBorder(colorScheme), lineWidth: 1)))
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                .padding(.horizontal, 28)
            }
            Spacer()
        }
    }

    // MARK: - Emergency Phase

    private var emergencyView: some View {
        ZStack {
            if billDropped && !covered && !partial {
                RadialGradient(
                    colors: [EcilyDesign.Colors.error.opacity(isDark ? 0.22 : 0.10), .clear],
                    center: .center, startRadius: 0, endRadius: 380)
                    .ignoresSafeArea()
                    .opacity(showResult ? 1 : 0)
                    .animation(.easeIn(duration: 0.80), value: showResult)
            }
            if billDropped && partial {
                RadialGradient(
                    colors: [EcilyDesign.Colors.warning.opacity(isDark ? 0.16 : 0.07), .clear],
                    center: .center, startRadius: 0, endRadius: 380)
                    .ignoresSafeArea()
                    .opacity(showResult ? 1 : 0)
                    .animation(.easeOut(duration: 0.80), value: showResult)
            }
            if billDropped && covered {
                RadialGradient(
                    colors: [EcilyDesign.Colors.wallStreetGreen.opacity(isDark ? 0.18 : 0.08), .clear],
                    center: .top, startRadius: 0, endRadius: 400)
                    .ignoresSafeArea()
                    .opacity(showResult ? 1 : 0)
                    .animation(.easeOut(duration: 0.80), value: showResult)
            }

            VStack(spacing: 0) {
                VStack(spacing: 5) {
                    Text("THE EMERGENCY")
                        .font(.system(size: 11, weight: .black, design: .rounded)).tracking(3.0)
                        .foregroundStyle(EcilyDesign.Colors.error.opacity(0.80))
                    Text("It's never a good time. It never warns you.")
                        .font(.system(size: 14, weight: .medium, design: .rounded)).foregroundStyle(ts)
                }.padding(.top, 88)

                Spacer()

                VStack(spacing: 28) {
                    VStack(spacing: 8) {
                        Image(systemName: scenario.icon)
                            .font(.system(size: 46, weight: .semibold))
                            .foregroundStyle(EcilyDesign.Colors.error)
                            .symbolRenderingMode(.hierarchical)
                            .opacity(billDropped ? 1 : 0)
                            .scaleEffect(billDropped ? 1 : 0.55)
                            .offset(x: shake)
                            .animation(.spring(response: 0.38, dampingFraction: 0.68), value: billDropped)

                        Text(scenario.headline)
                            .font(.system(size: 26, weight: .black, design: .rounded))
                            .foregroundStyle(tp)
                            .multilineTextAlignment(.center)
                            .opacity(billDropped ? 1 : 0)
                            .offset(y: billDropped ? 0 : -14)
                            .animation(.spring(response: 0.42, dampingFraction: 0.78).delay(0.06), value: billDropped)

                        Text(scenario.detail)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(ts)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                            .opacity(billDropped ? 1 : 0)
                            .animation(.easeOut(duration: 0.28).delay(0.14), value: billDropped)

                        Text("$\(Int(billAmount))")
                            .font(.system(size: 56, weight: .black, design: .monospaced))
                            .foregroundStyle(EcilyDesign.Colors.error)
                            .opacity(billDropped ? 1 : 0)
                            .scaleEffect(billDropped ? 1 : 0.80)
                            .animation(.spring(response: 0.45, dampingFraction: 0.72).delay(0.10), value: billDropped)
                    }

                    if showResult {
                        VStack(spacing: 12) {
                            // Coverage bar
                            VStack(spacing: 6) {
                                HStack {
                                    Text("SAVINGS BUFFER")
                                        .font(.system(size: 10, weight: .black, design: .rounded)).tracking(1.8)
                                        .foregroundStyle(ts)
                                    Spacer()
                                    Text("$\(Int(effectiveSavings)) of $\(Int(billAmount))")
                                        .font(.system(size: 12, weight: .black, design: .monospaced))
                                        .foregroundStyle(covered ? EcilyDesign.Colors.wallStreetGreen
                                                         : partial ? EcilyDesign.Colors.warning
                                                         : EcilyDesign.Colors.error)
                                }
                                GeometryReader { g in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(isDark ? Color.white.opacity(0.07) : Color.black.opacity(0.06))
                                            .frame(height: 6)
                                        Capsule()
                                            .fill(covered ? EcilyDesign.Colors.wallStreetGreen
                                                  : partial ? EcilyDesign.Colors.warning
                                                  : EcilyDesign.Colors.error)
                                            .frame(width: max(6, g.size.width * CGFloat(coverageRatio)), height: 6)
                                            .animation(.spring(response: 0.75, dampingFraction: 0.88).delay(0.15), value: coverageRatio)
                                    }
                                }.frame(height: 6)
                            }
                            .padding(.horizontal, 36)

                            if covered {
                                HStack(spacing: 8) {
                                    Image(systemName: "checkmark.shield.fill")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                                    Text("Emergency fund absorbs it. You're good.")
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        .foregroundStyle(EcilyDesign.Colors.wallStreetGreen)
                                }
                                .padding(.horizontal, 36)
                            } else if partial {
                                VStack(spacing: 6) {
                                    HStack {
                                        Text("PARTIAL COVER")
                                            .font(.system(size: 11, weight: .black, design: .rounded)).tracking(1.8)
                                            .foregroundStyle(EcilyDesign.Colors.warning.opacity(0.85))
                                        Spacer()
                                        Text("$\(Int(shortfall)) on credit")
                                            .font(.system(size: 14, weight: .black, design: .monospaced))
                                            .foregroundStyle(EcilyDesign.Colors.error)
                                    }
                                    .padding(.horizontal, 36)
                                    Text("Saved $\(Int(effectiveSavings)) cushioned the blow. The rest goes on a credit card at 24% APR — +$\(Int(creditInterest)) in interest.")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundStyle(ts).multilineTextAlignment(.center)
                                        .padding(.horizontal, 36)
                                }
                            } else {
                                VStack(spacing: 6) {
                                    HStack {
                                        Text("NO BUFFER")
                                            .font(.system(size: 11, weight: .black, design: .rounded)).tracking(1.8)
                                            .foregroundStyle(EcilyDesign.Colors.error.opacity(0.80))
                                        Spacer()
                                        Text("$\(Int(billAmount)) on credit")
                                            .font(.system(size: 14, weight: .black, design: .monospaced))
                                            .foregroundStyle(EcilyDesign.Colors.error)
                                    }
                                    .padding(.horizontal, 36)
                                    Text("All $\(Int(billAmount)) goes on a credit card at 24% APR.\nThat's +$\(Int(creditInterest)) in interest this year alone.")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundStyle(EcilyDesign.Colors.error.opacity(0.75))
                                        .multilineTextAlignment(.center).padding(.horizontal, 36)
                                }
                            }
                        }
                        .transition(.opacity.combined(with: .offset(y: 10)))
                    }
                }

                Spacer()

                if !billDropped {
                    Button {
                        UINotificationFeedbackGenerator().notificationOccurred(.warning)
                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                        withAnimation { billDropped = true }
                        withAnimation(.interpolatingSpring(stiffness: 600, damping: 8).delay(0.10)) {
                            shake = 10
                        }
                        Task { @MainActor in
                            try? await Task.sleep(for: .milliseconds(180))
                            withAnimation(.interpolatingSpring(stiffness: 400, damping: 10)) { shake = 0 }
                            try? await Task.sleep(for: .milliseconds(370))
                            withAnimation { showResult = true }
                            try? await Task.sleep(for: .milliseconds(1250))
                            withAnimation { showContinue = true }
                        }
                    } label: {
                        Text("SEE WHAT HAPPENED")
                            .font(.system(size: 16, weight: .black, design: .rounded)).tracking(2.0)
                            .foregroundColor(.white)
                            .padding(.horizontal, 48).padding(.vertical, 18)
                            .background(Capsule().fill(EcilyDesign.Colors.error)
                                .shadow(color: EcilyDesign.Colors.error.opacity(0.40), radius: 18, y: 6))
                    }
                    .buttonStyle(PressableButtonStyle())
                    .padding(.bottom, 56)
                }

                if showContinue {
                    Button {
                        onMoment?(BudgetMomentDraft(
                            tag: .emergency,
                            headline: covered ? "Your buffer held." : partial ? "Partial cover." : "No safety net.",
                            detail: covered
                                ? "Saved $\(Int(effectiveSavings)) absorbed the $\(Int(billAmount)) hit."
                                : "Shortfall of $\(Int(shortfall)) went on credit at 24% APR.",
                            dollarsMonthly: 0,
                            dollarsOnce: billAmount
                        ))
                        onResult(covered || partial, coverageRatio)
                    } label: {
                        let btnColor: Color = covered ? EcilyDesign.Colors.wallStreetGreen
                                             : partial ? EcilyDesign.Colors.warning
                                             : EcilyDesign.Colors.adaptiveCardFill(colorScheme)
                        let fgColor: Color  = (covered || partial) ? .black : tp
                        Text("CONTINUE")
                            .font(.system(size: 16, weight: .black, design: .rounded)).tracking(2.2)
                            .foregroundColor(fgColor)
                            .padding(.horizontal, 52).padding(.vertical, 18)
                            .background(Capsule()
                                .fill(btnColor)
                                .overlay(Capsule().strokeBorder(
                                    (covered || partial) ? .clear : EcilyDesign.Colors.adaptiveBorder(colorScheme), lineWidth: 1))
                                .shadow(color: (covered || partial) ? btnColor.opacity(0.38) : .clear, radius: 18, y: 6))
                    }
                    .buttonStyle(PressableButtonStyle())
                    .padding(.bottom, 56)
                    .transition(.opacity.combined(with: .offset(y: 8)))
                }
            }
        }
        .animation(.spring(response: 0.42, dampingFraction: 0.82), value: showContinue)
    }
}

