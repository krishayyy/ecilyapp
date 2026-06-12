//
//  TradeOrderSheet.swift
//  ecily
//
//  Unified buy/sell order sheet — one parameterized flow replaces the former
//  near-duplicate BuyOrderSheet/SellOrderSheet from TradingView.swift.
//  Behavior and copy are preserved exactly for each side:
//    .buy  — $/shares mode toggle, dollar quick-chips, buying-power guard
//    .sell — shares-only input, percent quick-chips, owned-shares guard

import SwiftUI

struct TradeOrderSheet: View {
    enum Side { case buy, sell }

    let side: Side
    let quote: StockQuote
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var stockService: StockService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var sharesText = ""
    @State private var dollarText = ""
    @State private var buyInDollars = true    // buy side only: teens think in dollars, not shares
    @State private var confirming  = false
    @State private var isTrading   = false
    @State private var tradeError: String?
    @State private var tradeSuccess = false
    @State private var sectionAppeared = false
    @FocusState private var fieldFocused: Bool

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    private var isBuy: Bool { side == .buy }

    // In dollar mode (buy only): shares = dollars ÷ price. Otherwise shares = typed value.
    private var dollars: Double     { Double(dollarText) ?? 0 }
    private var shares: Double {
        isBuy && buyInDollars ? dollars / max(quote.price, 0.01) : (Double(sharesText) ?? 0)
    }
    /// Total cost on a buy, estimated proceeds on a sell — both shares × price.
    private var totalAmount: Double { shares * quote.price }
    private var buyingPower: Double { userVM.user?.portfolio.balance ?? 0 }
    private var ownedShares: Double {
        userVM.user?.portfolio.holdings.first(where: { $0.symbol == quote.symbol })?.shares ?? 0
    }
    private var canConfirm: Bool {
        isBuy ? (shares > 0 && totalAmount <= buyingPower)
              : (shares > 0 && shares <= ownedShares)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDark ? Color(hex: "#050508") : EcilyDesign.Colors.lightBase).ignoresSafeArea()
                if tradeSuccess {
                    successOverlay
                } else {
                    VStack(spacing: 0) {
                        orderForm
                            .padding(.horizontal, EcilyDesign.Spacing.md)
                        Spacer()
                        bottomBar
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("CANCEL") { dismiss() }
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(textSecondary)
                }
                ToolbarItem(placement: .principal) {
                    Text(isBuy ? "BUY \(quote.symbol)" : "SELL \(quote.symbol)")
                        .font(EcilyDesign.Fonts.display(13, weight: .black))
                        .foregroundColor(isBuy ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                sectionAppeared = true
            }
        }
    }

    // MARK: Order form

    private var orderForm: some View {
        VStack(spacing: EcilyDesign.Spacing.lg) {
            // Section 1 — amount input (buy: mode toggle + adaptive field)
            Group {
                if isBuy { buyInputSection } else { sellInputSection }
            }
            .padding(.top, EcilyDesign.Spacing.xl)
            .opacity(sectionAppeared ? 1 : 0)
            .offset(y: sectionAppeared ? 0 : 8)
            .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.04), value: sectionAppeared)

            // Section 2 — quick amounts
            Group {
                if isBuy { buyQuickRow } else { sellQuickRow }
            }
            .opacity(sectionAppeared ? 1 : 0)
            .offset(y: sectionAppeared ? 0 : 8)
            .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.10), value: sectionAppeared)

            // Section 3 — order detail
            VStack(spacing: 8) {
                if isBuy {
                    orderDetailRow(label: "PRICE",            value: quote.priceString)
                    orderDetailRow(label: "ESTIMATED TOTAL",  value: String(format: "$%.2f", totalAmount))
                    Divider()
                    orderDetailRow(label: "BUYING POWER AFTER",
                                   value: String(format: "$%.2f", buyingPower - totalAmount),
                                   valueColor: canConfirm ? textPrimary : EcilyDesign.Colors.error)
                } else {
                    orderDetailRow(label: "OWNED",                value: String(format: "%.4g SHS", ownedShares))
                    orderDetailRow(label: "MARKET PRICE",         value: quote.priceString)
                    orderDetailRow(label: "ESTIMATED PROCEEDS",   value: String(format: "$%.2f", totalAmount))
                }
            }
            .padding(EcilyDesign.Spacing.md)
            .background(tradingCard(isDark))
            .opacity(sectionAppeared ? 1 : 0)
            .offset(y: sectionAppeared ? 0 : 8)
            .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.16), value: sectionAppeared)

            if let err = tradeError {
                Text(err)
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .multilineTextAlignment(.center)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
            }
        }
    }

    // Buy: $ / SHARES pill toggle + big adaptive input
    private var buyInputSection: some View {
        VStack(spacing: EcilyDesign.Spacing.sm) {
            HStack(spacing: 0) {
                ForEach(["$  DOLLARS", "SH  SHARES"], id: \.self) { mode in
                    let isActive = (mode == "$  DOLLARS") == buyInDollars
                    Button {
                        guard isActive == false else { return }
                        withAnimation(.spring(response: 0.26, dampingFraction: 0.78)) {
                            buyInDollars = (mode == "$  DOLLARS")
                            // clear the other field when switching
                            sharesText = ""; dollarText = ""
                        }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        Text(mode)
                            .font(EcilyDesign.Typography.caption(isActive ? .black : .semibold))
                            .foregroundColor(isActive ? Color(hex: "#050508") : textSecondary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 7)
                            .background(
                                Capsule().fill(isActive ? EcilyDesign.Colors.wallStreetGreen : Color.clear)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(3)
            .background(Capsule().fill(isDark ? Color(hex: "#1A1A26") : Color(hex: "#EEECEA")))

            // Big input — adapts to mode
            if buyInDollars {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("$")
                        .font(EcilyDesign.Fonts.display(32, weight: .black))
                        .foregroundColor(dollars > 0 ? EcilyDesign.Colors.wallStreetGreen : textSecondary)
                    TextField("0", text: $dollarText)
                        .font(EcilyDesign.Fonts.display(52, weight: .black))
                        .foregroundColor(dollars > 0 ? textPrimary : textSecondary)
                        .tint(EcilyDesign.Colors.wallStreetGreen)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.center)
                        .focused($fieldFocused)
                }
                if shares > 0 {
                    Text(String(format: "≈ %.4g SHARES", shares))
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(canConfirm ? textSecondary : EcilyDesign.Colors.error)
                        .contentTransition(.numericText())
                        .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
                }
            } else {
                TextField("0.000", text: $sharesText)
                    .font(EcilyDesign.Fonts.display(52, weight: .black))
                    .foregroundColor(shares > 0 ? textPrimary : textSecondary)
                    .tint(EcilyDesign.Colors.wallStreetGreen)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .focused($fieldFocused)
                if shares > 0 {
                    Text(String(format: "TOTAL  $%.2f", totalAmount))
                        .font(EcilyDesign.Fonts.display(13, weight: .bold))
                        .foregroundColor(canConfirm ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                        .contentTransition(.numericText())
                        .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
                }
            }
            if !canConfirm && (shares > 0) {
                Text("Not enough buying power")
                    .font(EcilyDesign.Fonts.display(12, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
            }
        }
    }

    // Sell: shares-only input with live proceeds
    private var sellInputSection: some View {
        VStack(spacing: EcilyDesign.Spacing.sm) {
            Text("SHARES TO SELL")
                .font(EcilyDesign.Fonts.display(10, weight: .bold))
                .foregroundColor(textSecondary)
                .tracking(1.2)
            TextField("0.000", text: $sharesText)
                .font(EcilyDesign.Fonts.display(52, weight: .black))
                .foregroundColor(shares > 0 ? textPrimary : textSecondary)
                .tint(EcilyDesign.Colors.error)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.center)
                .focused($fieldFocused)
            if shares > 0 {
                Text(String(format: "PROCEEDS  $%.2f", totalAmount))
                    .font(EcilyDesign.Fonts.display(13, weight: .bold))
                    .foregroundColor(canConfirm ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                    .contentTransition(.numericText())
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
            }
        }
    }

    // Quick-amount chips — dollar values in $ mode, share counts in SH mode
    private var buyQuickRow: some View {
        HStack(spacing: EcilyDesign.Spacing.sm) {
            if buyInDollars {
                ForEach([10.0, 25.0, 50.0, 100.0], id: \.self) { amt in
                    quickChip(label: "$\(Int(amt))") {
                        dollarText = amt == amt.rounded() ? String(Int(amt)) : String(amt)
                    }
                }
                maxChip {
                    dollarText = String(format: "%.2f", buyingPower)
                }
            } else {
                ForEach([0.1, 0.5, 1.0, 5.0], id: \.self) { amt in
                    quickChip(label: amt == amt.rounded() ? "\(Int(amt)) SH" : "\(amt) SH") {
                        sharesText = amt == amt.rounded() ? String(Int(amt)) : String(amt)
                    }
                }
                maxChip {
                    let maxShares = buyingPower / max(quote.price, 0.01)
                    sharesText = String(format: "%.3f", maxShares)
                }
            }
        }
    }

    // Percent chips — fractions of the owned position
    private var sellQuickRow: some View {
        HStack(spacing: EcilyDesign.Spacing.sm) {
            ForEach([0.25, 0.5, 0.75], id: \.self) { pct in
                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                        sharesText = String(format: "%.3f", ownedShares * pct)
                    }
                } label: {
                    Text("\(Int(pct * 100))%")
                        .font(EcilyDesign.Fonts.display(12, weight: .bold))
                        .foregroundColor(EcilyDesign.Colors.error)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .stroke(EcilyDesign.Colors.error.opacity(0.3), lineWidth: 1)
                        )
                }
                .buttonStyle(PressableButtonStyle())
            }
            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                    sharesText = String(format: "%.3f", ownedShares)
                }
            } label: {
                Text("ALL")
                    .font(EcilyDesign.Fonts.display(12, weight: .black))
                    .foregroundColor(EcilyDesign.Colors.error)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(EcilyDesign.Colors.error.opacity(0.12)))
            }
            .buttonStyle(PressableButtonStyle())
        }
    }

    private func quickChip(label: String, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) { action() }
        } label: {
            Text(label)
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.3), lineWidth: 1)
                )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func maxChip(action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) { action() }
        } label: {
            Text("MAX")
                .font(EcilyDesign.Fonts.display(11, weight: .black))
                .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(Capsule().fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.12)))
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func orderDetailRow(label: String, value: String, valueColor: Color? = nil) -> some View {
        HStack {
            Text(label)
                .font(EcilyDesign.Fonts.display(11, weight: .semibold))
                .foregroundColor(textSecondary)
            Spacer()
            Text(value)
                .font(EcilyDesign.Fonts.display(11, weight: .bold))
                .foregroundColor(valueColor ?? textPrimary)
                .contentTransition(.numericText())
        }
    }

    // MARK: Bottom bar — review → confirm → execute

    private var bottomBar: some View {
        VStack(spacing: 12) {
            if confirming {
                VStack(spacing: 8) {
                    Text(isBuy ? "CONFIRM ORDER" : "CONFIRM SELL ORDER")
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                        .foregroundColor(textSecondary)
                        .tracking(1)
                    Text(isBuy
                         ? "Buy \(String(format: "%.4g", shares)) shares of \(quote.symbol) for \(String(format: "$%.2f", totalAmount))"
                         : "Sell \(sharesText) shares of \(quote.symbol) at market")
                        .font(EcilyDesign.Fonts.display(13, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .multilineTextAlignment(.center)
                    HStack(spacing: 12) {
                        Button { withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { confirming = false } } label: {
                            Text("BACK")
                                .font(EcilyDesign.Fonts.display(13, weight: .bold))
                                .foregroundColor(textSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    Capsule()
                                        .stroke(isDark ? Color(hex: "#2A2A3A") : EcilyDesign.Colors.lightBorder, lineWidth: 1)
                                )
                        }
                        .buttonStyle(PressableButtonStyle())
                        Button(action: execute) {
                            ZStack {
                                if isTrading {
                                    ProgressView().tint(isBuy ? Color(hex: "#050508") : .white)
                                } else {
                                    Text(isBuy ? "EXECUTE BUY" : "EXECUTE SELL")
                                        .font(EcilyDesign.Fonts.display(13, weight: .black))
                                        .foregroundColor(isBuy ? Color(hex: "#050508") : .white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(isBuy ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                                    .shadow(color: (isBuy ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error).opacity(0.45), radius: 14, y: 5)
                            )
                        }
                        .buttonStyle(PressableButtonStyle())
                        .disabled(isTrading)
                    }
                }
                .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
            } else {
                Button {
                    guard canConfirm else { return }
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { confirming = true }
                } label: {
                    Text(isBuy ? "REVIEW ORDER" : "REVIEW SELL ORDER")
                        .font(EcilyDesign.Fonts.display(15, weight: .black))
                        .foregroundColor(isBuy
                            ? Color(hex: "#050508")
                            : (canConfirm ? .white : (isDark ? Color.white.opacity(0.35) : Color(hex: "#1A1A1A").opacity(0.35))))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(canConfirm
                                    ? (isBuy ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error)
                                    : (isDark ? Color.white.opacity(isBuy ? 0.15 : 0.12) : EcilyDesign.Colors.lightBorder))
                                .shadow(color: canConfirm
                                    ? (isBuy ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error).opacity(0.45)
                                    : .clear, radius: 14, y: 5)
                        )
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(!canConfirm)
            }
        }
        .padding(.horizontal, EcilyDesign.Spacing.md)
        .padding(.vertical, EcilyDesign.Spacing.sm)
        .animation(.spring(response: 0.3, dampingFraction: 0.85), value: confirming)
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

    // MARK: Success overlay — see TradeSuccessOverlay.swift

    private var successOverlay: some View {
        TradeSuccessOverlay(side: side, quote: quote, shares: shares, amount: totalAmount, shown: tradeSuccess)
    }

    // MARK: Execute

    private func execute() {
        isTrading = true
        tradeError = nil
        Haptics.medium()
        Task {
            do {
                // Fetch a live price immediately before executing so the
                // transaction uses a fresh quote, not a potentially stale one.
                let liveQuote = try await stockService.fetchQuote(symbol: quote.symbol)
                switch side {
                case .buy:
                    try await userVM.portfolioBuy(symbol: liveQuote.symbol, shares: shares, price: liveQuote.price)
                    EcilyEvent.tradePlaced(symbol: liveQuote.symbol, action: "buy", shares: shares)
                case .sell:
                    try await userVM.portfolioSell(symbol: liveQuote.symbol, shares: shares, price: liveQuote.price)
                    EcilyEvent.tradePlaced(symbol: liveQuote.symbol, action: "sell", shares: shares)
                }
                // Calm "order filled" confirmation — checkmark + success haptic.
                // No confetti: trading is a tool to practice, not a win to celebrate.
                await MainActor.run {
                    withAnimation(EcilyMotion.cinematic) { tradeSuccess = true }
                    Haptics.success()
                }
                try? await Task.sleep(nanoseconds: 2_600_000_000)
                dismiss()
            } catch {
                await MainActor.run {
                    withAnimation { tradeError = TradeError.friendlyMessage(error) }
                    confirming = false
                    Haptics.error()
                }
            }
            isTrading = false
        }
    }
}
