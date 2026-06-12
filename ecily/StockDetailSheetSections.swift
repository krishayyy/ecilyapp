//
//  StockDetailSheetSections.swift
//  ecily
//
//  Section cards for StockDetailSheet — progressive disclosure, information,
//  about, risk meter, Ask Cily, and the legacy stats/position/trade-bar cards.
//  Extracted from TradingView.swift (mechanical split, no redesign).

import SwiftUI

extension StockDetailSheet {

    // MARK: Progressive disclosure — "More on {company}"

    @ViewBuilder
    var moreDisclosure: some View {
        let firstName = quote.name.split(separator: " ").first.map(String.init) ?? quote.name
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) { showMore.toggle() }
                Haptics.tap()
            } label: {
                HStack {
                    Text(showMore ? "LESS" : "MORE ON \(firstName.uppercased())")
                        .font(EcilyDesign.Fonts.display(11, weight: .black)).tracking(1.4)
                        .foregroundColor(textSecondary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(textSecondary)
                        .rotationEffect(.degrees(showMore ? 180 : 0))
                }
                .padding(EcilyDesign.Spacing.md)
                .background(tradingCard(isDark))
                .padding(.horizontal, EcilyDesign.Spacing.md)
                .padding(.top, EcilyDesign.Spacing.md)
            }
            .buttonStyle(SoftPressStyle())

            if showMore {
                VStack(spacing: 0) {
                    aboutCard
                    riskCard
                    StockNewsSection(symbol: quote.symbol, name: quote.name)
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(y: 8)),
                    removal: .opacity
                ))
            }
        }
    }

    // MARK: Risk meter (educational volatility estimate)

    var riskCard: some View {
        let risk = riskFraction(for: quote.symbol)
        let labels = ["Low", "Average", "Medium", "High"]
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("RISK")
                    .font(EcilyDesign.Fonts.display(11, weight: .black)).tracking(1.6)
                    .foregroundColor(textSecondary)
                Spacer()
                Text("\(Int(risk * 100))%")
                    .font(.system(size: 16, weight: .black, design: .monospaced))
                    .foregroundColor(riskColor(risk))
            }
            // Quiet two-layer bar — one tier color, no gauge clichés. The
            // percentage above carries the precise value.
            RiskBar(risk: risk, color: riskColor(risk))
            HStack(spacing: 0) {
                ForEach(Array(labels.enumerated()), id: \.offset) { idx, l in
                    Text(l)
                        .font(EcilyDesign.Fonts.display(9, weight: .semibold))
                        .foregroundColor(textSecondary)
                    if idx != labels.count - 1 { Spacer() }
                }
            }
        }
        .padding(EcilyDesign.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tradingCard(isDark))
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.md)
    }

    private func riskColor(_ r: Double) -> Color {
        if r < 0.4 { return EcilyDesign.Colors.wallStreetGreen }
        if r < 0.7 { return EcilyDesign.Colors.warning }
        return EcilyDesign.Colors.error
    }

    private func riskFraction(for symbol: String) -> Double {
        // Educational volatility estimate by sector — not investment advice.
        let sector = stockSectors[symbol]?.lowercased() ?? ""
        switch sector {
        case let s where s.contains("crypto"):                    return 0.92
        case let s where s.contains("tech") || s.contains("communication"): return 0.68
        case let s where s.contains("discretion"):                return 0.60
        case let s where s.contains("energy") || s.contains("industrial"): return 0.55
        case let s where s.contains("financ"):                    return 0.50
        case let s where s.contains("real estate"):               return 0.48
        case let s where s.contains("health"):                    return 0.45
        case let s where s.contains("staple") || s.contains("utilit"): return 0.28
        default:                                                  return 0.50
        }
    }

    // MARK: Information panel

    var informationCard: some View {
        let holding = userVM.user?.portfolio.holdings.first(where: { $0.symbol == quote.symbol })
        let owned   = (holding?.shares ?? 0) > 0.0001
        return VStack(alignment: .leading, spacing: 0) {
            Text("INFORMATION")
                .font(EcilyDesign.Fonts.display(11, weight: .black)).tracking(1.4)
                .foregroundColor(textSecondary)
                .padding(.bottom, 12)

            if owned, let h = holding {
                let stake = portfolioStake(for: h)
                let bookValue = h.shares * h.avgBuyPrice
                infoRow("Stake in portfolio", String(format: "%.2f%%", stake), accent: true)
                infoDivider
                infoRow("Entry point", String(format: "$%.2f", h.avgBuyPrice))
                infoDivider
                infoRow("Book value", String(format: "$%.2f", bookValue))
                infoDivider
                let gl = h.gainLoss
                infoRow("Profit / loss",
                        String(format: "%@$%.2f", gl >= 0 ? "+" : "", gl),
                        valueColor: gl >= 0 ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
            } else {
                infoRow("Previous close", String(format: "$%.2f", quote.previousClose))
                infoDivider
                infoRow("Today",
                        "\(quote.changeString) (\(quote.changePercentString))",
                        valueColor: quote.isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                if let sector = stockSectors[quote.symbol] {
                    infoDivider
                    infoRow("Sector", sector)
                }
            }
        }
        .padding(EcilyDesign.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tradingCard(isDark))
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.md)
    }

    private func portfolioStake(for h: Portfolio.Holding) -> Double {
        let total = userVM.user?.portfolio.totalValue ?? 0
        return total > 0 ? (h.currentValue / total) * 100 : 0
    }

    private func infoRow(_ label: String, _ value: String, accent: Bool = false, valueColor: Color? = nil) -> some View {
        HStack {
            Text(label)
                .font(EcilyDesign.Fonts.display(14, weight: .medium))
                .foregroundColor(isDark ? .white.opacity(0.62) : Color(hex: "#1A1A1A").opacity(0.6))
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .foregroundColor(valueColor ?? (accent ? EcilyDesign.Colors.wallStreetGreen : textPrimary))
                .contentTransition(.numericText())
        }
        .padding(.vertical, 11)
    }

    private var infoDivider: some View {
        Rectangle()
            .fill(isDark ? Color.white.opacity(0.06) : Color(hex: "#1A1A1A").opacity(0.06))
            .frame(height: 1)
    }

    // MARK: About card — logo, sector chip, teen description

    var aboutCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                SymbolBadge(symbol: quote.symbol, size: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text(quote.name)
                        .font(EcilyDesign.Fonts.display(15, weight: .bold))
                        .foregroundColor(textPrimary)
                        .lineLimit(2)
                    if let sector = stockSectors[quote.symbol] {
                        Text(sector.uppercased())
                            .font(EcilyDesign.Fonts.display(9, weight: .black))
                            .foregroundColor(EcilyDesign.Colors.xpBlue)
                            .tracking(0.8)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(EcilyDesign.Colors.xpBlue.opacity(0.12)))
                    }
                }
                Spacer()
            }
            if let desc = stockDescriptions[quote.symbol] {
                Text(desc)
                    .font(EcilyDesign.Fonts.display(14, weight: .medium))
                    .foregroundColor(isDark ? .white.opacity(0.72) : Color(hex: "#1A1A1A").opacity(0.68))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(EcilyDesign.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tradingCard(isDark))
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.md)
    }

    // MARK: Key stats strip — prev close, today's change, day %

    var statsCard: some View {
        let divider = isDark ? Color.white.opacity(0.08) : Color(hex: "#1A1A1A").opacity(0.08)
        let up = quote.change >= 0
        let changeColor = up ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
        return HStack(spacing: 0) {
            statCell(label: "PREV CLOSE", value: String(format: "$%.2f", quote.previousClose))
            Rectangle().fill(divider).frame(width: 1, height: 32)
            statCell(label: "TODAY",
                     value: String(format: "%@$%.2f", up ? "+" : "", quote.change),
                     color: changeColor)
            Rectangle().fill(divider).frame(width: 1, height: 32)
            statCell(label: "DAY %",
                     value: quote.changePercentString,
                     color: changeColor)
        }
        .padding(.vertical, 14)
        .background(tradingCard(isDark))
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.sm)
    }

    private func statCell(label: String, value: String, color: Color? = nil) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(EcilyDesign.Fonts.display(9, weight: .bold))
                .foregroundColor(textSecondary)
                .tracking(0.8)
            Text(value)
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(color ?? textPrimary)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    var positionCard: some View {
        let holding = userVM.user?.portfolio.holdings.first(where: { $0.symbol == quote.symbol })
        return VStack(spacing: 0) {
            HStack {
                Text("OPEN POSITION")
                    .font(EcilyDesign.Fonts.display(10, weight: .bold))
                    .foregroundColor(textSecondary)
                    .tracking(1.2)
                Spacer()
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.top, EcilyDesign.Spacing.md)

            HStack(spacing: 0) {
                positionCell(label: "SHARES",    value: String(format: "%.4g", holding?.shares ?? 0))
                positionCell(label: "AVG COST",  value: String(format: "$%.2f", holding?.avgBuyPrice ?? 0))
                let gl = holding?.gainLoss ?? 0
                let up = gl >= 0
                positionCell(label: "PROFIT / LOSS",
                             value: String(format: "%@$%.2f", up ? "+" : "", gl),
                             valueColor: up ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
            }
            .padding(.horizontal, EcilyDesign.Spacing.md)
            .padding(.top, 8)
            .padding(.bottom, EcilyDesign.Spacing.md)
        }
        .background(tradingCard(isDark))
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.md)
    }

    private func positionCell(label: String, value: String, valueColor: Color? = nil) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(EcilyDesign.Fonts.display(9, weight: .bold))
                .foregroundColor(textSecondary)
                .tracking(0.6)
            Text(value)
                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                .foregroundColor(valueColor ?? textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Ask Cily card — premium, fully wired via MainTabView observer

    var askCilyCard: some View {
        Button {
            NotificationCenter.default.post(
                name: Notification.Name("AskCilyAboutStock"),
                object: nil,
                userInfo: ["symbol": quote.symbol, "name": quote.name]
            )
            dismiss()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(EcilyDesign.Colors.xpBlue.opacity(isDark ? 0.20 : 0.14))
                        .frame(width: 46, height: 46)
                    Image(systemName: "sparkles")
                        .font(EcilyDesign.Fonts.display(18, weight: .semibold))
                        .foregroundColor(EcilyDesign.Colors.xpBlue)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("ASK CILY ABOUT \(quote.symbol.replacingOccurrences(of: ".", with: "-"))")
                        .font(EcilyDesign.Fonts.display(13, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.xpBlue)
                        .tracking(0.5)
                    Text("What it is, why it moves, no jargon")
                        .font(EcilyDesign.Fonts.display(11, weight: .medium))
                        .foregroundColor(isDark ? .white.opacity(0.42) : Color(hex: "#1A1A1A").opacity(0.45))
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.xpBlue.opacity(0.55))
            }
            .padding(EcilyDesign.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .fill(EcilyDesign.Colors.xpBlue.opacity(isDark ? 0.08 : 0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                            .strokeBorder(EcilyDesign.Colors.xpBlue.opacity(0.28), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PressableButtonStyle())
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.top, EcilyDesign.Spacing.lg)
    }

    // MARK: Trade bar — press-scale buttons

    var tradeBar: some View {
        HStack(spacing: 12) {
            Button { showBuy = true } label: {
                Text("BUY \(quote.symbol)")
                    .font(EcilyDesign.Fonts.display(14, weight: .black))
                    .foregroundColor(Color(hex: "#050508"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        Capsule()
                            .fill(EcilyDesign.Colors.wallStreetGreen)
                            .shadow(color: EcilyDesign.Colors.wallStreetGreen.opacity(0.45), radius: 14, y: 5)
                    )
            }
            .buttonStyle(PressableButtonStyle())
            if ownedShares > 0.0001 {
                Button { showSell = true } label: {
                    Text("SELL \(quote.symbol)")
                        .font(EcilyDesign.Fonts.display(14, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.adaptiveTextPrimary(colorScheme))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(isDark ? Color.white.opacity(0.05) : Color.white)
                                .overlay(Capsule().strokeBorder(
                                    EcilyDesign.Colors.error.opacity(0.6), lineWidth: 1.5))
                        )
                }
                .buttonStyle(PressableButtonStyle())
            }
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.vertical, EcilyDesign.Spacing.sm)
        .background(
            (isDark ? Color(hex: "#0A0A0F") : EcilyDesign.Colors.lightBase)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(isDark ? Color(hex: "#1A1A26") : EcilyDesign.Colors.lightBorder)
                        .frame(height: 1)
                }
        )
        .ignoresSafeArea(edges: .bottom)
    }
}
