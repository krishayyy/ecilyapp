//
//  PortfolioChartCard.swift
//  ecily
//
//  Whole-account performance chart, header value, scrubbable canvas, and
//  range picker. Extracted from TradingView.swift (mechanical split, no redesign).

import SwiftUI
import Charts

struct PortfolioChartCard: View {
    let holdings: [Portfolio.Holding]
    let totalValue: Double      // cash + invested (full account value)
    let cashBalance: Double     // cash only, added to chart points
    let startingValue: Double   // original starting balance for % calc
    let snapshots: [PortfolioSnapshot]
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @Namespace private var rangeNamespace

    // Sticky range, @AppStorage so the selection survives TradingView's tab
    // switches (which recreate this card) and app relaunches.
    @AppStorage("portfolioChartRange") private var selectedRange: ChartRange = .week
    @State private var chartPoints: [ChartPoint] = []
    @State private var isChartLoading = false
    @State private var draggedPoint: ChartPoint?
    @State private var dragRevertTask: Task<Void, Never>?
    @State private var chartError: String?

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    private var firstClose: Double  { chartPoints.first?.close ?? startingValue }
    private var lastClose: Double   { chartPoints.last?.close ?? totalValue }
    // Header dollar: scrubbing → chart point; idle → full account value
    private var displayValue: Double { draggedPoint?.close ?? totalValue }
    // Header %: scrubbing → change from range start; idle → range-relative (or all-time for 5Y)
    private var changePct: Double {
        if let dp = draggedPoint {
            return firstClose > 0 ? ((dp.close - firstClose) / firstClose) * 100 : 0
        }
        // For non-5Y ranges with loaded chart data, show range-relative return
        if chartPoints.count >= 2 && selectedRange != .fiveYear {
            return firstClose > 0 ? ((lastClose - firstClose) / firstClose) * 100 : 0
        }
        return startingValue > 0 ? ((totalValue - startingValue) / startingValue) * 100 : 0
    }

    private var rangeLabel: String {
        switch selectedRange {
        case .day:        return "TODAY"
        case .week:       return "THIS WEEK"
        case .month:      return "THIS MONTH"
        case .threeMonth: return "3 MONTHS"
        case .year:       return "1 YEAR"
        case .fiveYear:   return "ALL TIME"
        }
    }
    private var isUp: Bool { changePct >= 0 }
    private var lineColor: Color { isUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error }
    // A gain flows from the accent into a brighter gold-lime tip (rhyming with the
    // compound-curve lesson); a loss just lightens toward its own hue, never gold.
    private var flowTip: Color { isUp ? lineColor.flowingTip : lineColor.opacity(0.8) }
    private var lineGradient: LinearGradient {
        LinearGradient(colors: [lineColor, flowTip], startPoint: .leading, endPoint: .trailing)
    }
    private var areaGradient: LinearGradient {
        LinearGradient(
            colors: [flowTip.opacity(isDark ? 0.30 : 0.22),
                     lineColor.opacity(0.07),
                     Color.clear],
            startPoint: .top, endPoint: .bottom)
    }

    // Frame the domain around the data's ACTUAL range, pad by a fraction of the
    // move, not a fixed ±3% of the absolute value. A near-flat +1% all-time return
    // would otherwise get squashed into a thin band by huge absolute padding, leaving
    // a lifeless flat line and a baseline floating in empty space. This lets the curve
    // fill the card on every range; the $10K baseline shows only when it naturally
    // falls in-frame (near break-even), where it actually informs.
    private var chartYBounds: (min: Double, max: Double) {
        let lo = chartPoints.min(by: { $0.close < $1.close })?.close ?? totalValue
        let hi = chartPoints.max(by: { $0.close < $1.close })?.close ?? totalValue
        let pad = max(hi - lo, hi * 0.0025) * 0.16   // 16% of the move, floored so flat ranges don't divide-by-zero
        return (lo - pad, hi + pad)
    }
    private var chartYMin: Double { chartYBounds.min }
    private var chartYMax: Double { chartYBounds.max }

    var body: some View {
        VStack(alignment: .leading, spacing: EcilyDesign.Spacing.md) {
            chartHeader
            if holdings.isEmpty {
                emptyChartState
            } else {
                chartCanvas
                    .frame(height: 210)
                    .clipped()
                rangePicker
            }
        }
        .padding(.top, EcilyDesign.Spacing.sm)
        .task { await doLoad() }
    }

    private var emptyChartState: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(EcilyDesign.Fonts.sans(24, weight: .regular))
                .foregroundStyle(EcilyDesign.Colors.wallStreetGreen.opacity(0.85))
                .frame(width: 56, height: 56)
                .background(Circle().fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.12)))
                .overlay(Circle().stroke(EcilyDesign.Colors.wallStreetGreen.opacity(0.25), lineWidth: 1))
            VStack(spacing: 4) {
                Text("Ready to grow")
                    .font(EcilyDesign.Fonts.display(16, weight: .bold))
                    .foregroundColor(textPrimary)
                Text("Buy your first stock, your performance charts here.")
                    .font(EcilyDesign.Fonts.display(12, weight: .medium))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 168)
        .padding(.horizontal, 16)
    }

    // MARK: Chart header

    @ViewBuilder
    private var chartHeader: some View {
        if let dp = draggedPoint {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(EcilyFormat.currency(dp.close))
                        .font(EcilyDesign.Fonts.mono(28, weight: .bold))
                        .foregroundColor(textPrimary)
                        .contentTransition(.numericText())
                    Text(formatDate(dp.timestamp))
                        .font(EcilyDesign.Fonts.display(11, weight: .medium))
                        .foregroundColor(textSecondary)
                }
                Spacer()
            }
            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
        } else {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    if !holdings.isEmpty {
                        Text("PORTFOLIO VALUE")
                            .font(EcilyDesign.Fonts.display(11, weight: .bold))
                            .tracking(2)
                            .foregroundColor(textSecondary)
                            .padding(.bottom, 1)
                    }
                    Text(EcilyFormat.currency(displayValue))
                        .font(EcilyDesign.Fonts.mono(34, weight: .bold))
                        .foregroundColor(textPrimary)
                        .contentTransition(.numericText())
                        .animation(EcilyMotion.toggle, value: displayValue)
                    if holdings.isEmpty {
                        Text("BUYING POWER")
                            .font(EcilyDesign.Fonts.mono(11, weight: .bold)).tracking(1.4)
                            .foregroundColor(textSecondary)
                    } else {
                        HStack(spacing: 5) {
                            Image(systemName: isUp ? "arrow.up.right" : "arrow.down.right")
                                .font(EcilyDesign.Fonts.display(12, weight: .bold))
                            Text(String(format: "%@%.2f%%", isUp ? "+" : "", changePct))
                                .font(EcilyDesign.Fonts.mono(13, weight: .semibold))
                                .contentTransition(.numericText())
                            Text(rangeLabel)
                                .font(EcilyDesign.Fonts.display(11, weight: .medium))
                                .foregroundColor(textSecondary)
                        }
                        .foregroundColor(lineColor)
                    }
                }
                Spacer()
            }
            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
        }
    }

    // MARK: Chart canvas

    @ViewBuilder
    private var chartCanvas: some View {
        ZStack {
            if chartPoints.count >= 2 {
                Chart {
                    // $10K starting baseline, only visible when domain includes it
                    if chartYMin < AppConstants.startingPortfolioValue && AppConstants.startingPortfolioValue < chartYMax {
                        RuleMark(y: .value("Start", AppConstants.startingPortfolioValue))
                            .foregroundStyle(isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.10))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 5]))
                    }
                    ForEach(chartPoints) { pt in
                        LineMark(x: .value("T", pt.timestamp), y: .value("V", pt.close))
                            .foregroundStyle(lineGradient)
                            .interpolationMethod(.catmullRom)
                            .lineStyle(StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                        AreaMark(x: .value("T", pt.timestamp), y: .value("V", pt.close))
                            .foregroundStyle(areaGradient)
                            .interpolationMethod(.catmullRom)
                    }
                    if let dp = draggedPoint {
                        RuleMark(x: .value("T", dp.timestamp))
                            .foregroundStyle(isDark ? Color.white.opacity(0.25) : Color.black.opacity(0.18))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        PointMark(x: .value("T", dp.timestamp), y: .value("V", dp.close))
                            .foregroundStyle(lineColor)
                            .symbolSize(72)
                    }
                }
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .chartYScale(domain: chartYMin...chartYMax)
                .chartPlotStyle { $0.background(Color.clear) }
                .chartOverlay { proxy in
                    GeometryReader { geo in
                        // Glowing current-price dot (matches the reference)
                        if draggedPoint == nil, let last = chartPoints.last,
                           let plotFrame = proxy.plotFrame,
                           let xPos = proxy.position(forX: last.timestamp),
                           let yPos = proxy.position(forY: last.close) {
                            let plot = geo[plotFrame]
                            LivePriceDot(color: lineColor, paused: isChartLoading)
                                .position(x: plot.origin.x + xPos, y: plot.origin.y + yPos)
                                .allowsHitTesting(false)
                        }
                        Rectangle().fill(Color.clear).contentShape(Rectangle())
                            .gesture(DragGesture(minimumDistance: 0)
                                .onChanged { v in scrub(at: v.location, proxy: proxy, geo: geo) }
                                .onEnded { _ in scheduleRevert() })
                    }
                }
                .shadow(color: lineColor.opacity(isDark ? 0.5 : 0.22), radius: isDark ? 10 : 7, y: 1)
                .opacity(isChartLoading ? 0.45 : 1.0)
                .saturation(isChartLoading ? 0.6 : 1.0)
                .animation(.easeInOut(duration: 0.25), value: isChartLoading)
                .animation(.easeInOut(duration: 0.3), value: chartPoints.count)
            } else if !isChartLoading {
                if let error = chartError {
                    // Failed load, inline error, tap anywhere to retry.
                    // Same standard as SymbolChartCard: never a silent blank chart.
                    Button {
                        Haptics.tap()
                        triggerLoad()
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: "wifi.exclamationmark")
                                .font(EcilyDesign.Fonts.display(24))
                                .foregroundColor(EcilyDesign.Colors.error.opacity(0.75))
                            Text(error)
                                .font(EcilyDesign.Fonts.display(11, weight: .medium))
                                .foregroundColor(textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, EcilyDesign.Spacing.lg)
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.clockwise")
                                    .font(EcilyDesign.Fonts.display(11, weight: .bold))
                                Text("Tap to retry")
                                    .font(EcilyDesign.Fonts.display(13, weight: .bold))
                            }
                            .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                            .padding(.top, 2)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .transition(.opacity)
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "chart.line.flattrend.xyaxis")
                            .font(EcilyDesign.Fonts.display(24))
                            .foregroundColor(isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.10))
                        Text("AWAITING DATA")
                            .font(EcilyDesign.Fonts.mono(11, weight: .semibold))
                            .foregroundColor(textSecondary)
                            .tracking(1.4)
                    }
                }
            }
            if isChartLoading {
                // Old data stays rendered at full strength minus a gentle dim;
                // a quiet pulse bar replaces the spinner after 600ms.
                VStack {
                    Spacer()
                    ChartLoadingBar(color: lineColor)
                }
                .padding(.bottom, 6)
                .allowsHitTesting(false)
            }
        }
    }

    // MARK: Range picker, matchedGeometryEffect sliding pill

    private var rangePicker: some View {
        HStack(spacing: 2) {
            ForEach(ChartRange.allCases) { range in
                let isSel = range == selectedRange
                Button {
                    guard range != selectedRange else { return }
                    withAnimation(EcilyMotion.toggle) {
                        selectedRange = range
                    }
                    Haptics.tap()
                    triggerLoad()
                } label: {
                    ZStack {
                        if isSel {
                            Capsule()
                                .fill(EcilyDesign.Colors.wallStreetGreen)
                                .matchedGeometryEffect(id: "chartRangePill", in: rangeNamespace)
                        }
                        Text(range.rawValue)
                            .font(EcilyDesign.Typography.caption(isSel ? .black : .medium))
                            .foregroundColor(
                                isSel
                                    ? TradingPalette.void
                                    : (isDark ? Color.white.opacity(0.4) : Color(hex: "#1A1A1A").opacity(0.45))
                            )
                            .padding(.vertical, 7)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: Scrub / revert

    private func scrub(at location: CGPoint, proxy: ChartProxy, geo: GeometryProxy) {
        guard let plotFrame = proxy.plotFrame else { return }
        let plot = geo[plotFrame]
        let x = location.x - plot.origin.x
        guard x >= 0, x <= plot.size.width else { return }
        guard let date: Date = proxy.value(atX: x) else { return }
        let nearest = chartPoints.min(by: {
            abs($0.timestamp.timeIntervalSince(date)) < abs($1.timestamp.timeIntervalSince(date))
        })
        if let nearest = nearest, nearest.id != draggedPoint?.id {
            let previous = draggedPoint
            withAnimation(EcilyMotion.tap) {
                draggedPoint = nearest
            }
            // Selection feedback, the Taptic Engine rate-limits it into discrete
            // ticks. Skip ticks when points sit closer than 4pt so dense ranges
            // tick at a perceivable cadence instead of a continuous buzz.
            if let prev = previous {
                if let newX = proxy.position(forX: nearest.timestamp),
                   let oldX = proxy.position(forX: prev.timestamp),
                   abs(newX - oldX) >= 4 {
                    Haptics.tick()
                }
            } else {
                Haptics.tick()
            }
        }
    }

    private func scheduleRevert() {
        dragRevertTask?.cancel()
        dragRevertTask = Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation(.easeOut(duration: 0.2)) { draggedPoint = nil }
            }
        }
    }

    private func triggerLoad() { Task { await doLoad() } }

    private func doLoad() async {
        isChartLoading = true
        defer { isChartLoading = false }
        do {
            let pts = try await stockService.fetchPortfolioChart(holdings: holdings, cashBalance: cashBalance, range: selectedRange, snapshots: snapshots)
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.35)) {
                    chartPoints = pts
                    chartError = nil
                    draggedPoint = nil
                }
            }
        } catch {
            // Surface the failure inline with tap-to-retry, never a silent blank chart.
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.25)) {
                    chartPoints = []
                    chartError = (error as? StockError)?.errorDescription
                        ?? "Couldn't load your chart, check your connection."
                }
            }
        }
    }

    private static let dateFormatters: [String: DateFormatter] = {
        var d = [String: DateFormatter]()
        for fmt in ["h:mm a", "EEE h:mm a", "MMM d", "MMM d, yyyy", "MMM yyyy"] {
            let f = DateFormatter()
            f.dateFormat = fmt
            d[fmt] = f
        }
        return d
    }()

    private func formatDate(_ date: Date) -> String {
        let format: String
        switch selectedRange {
        case .day:                format = "h:mm a"
        case .week:               format = "EEE h:mm a"
        case .month, .threeMonth: format = "MMM d"
        case .year:               format = "MMM d, yyyy"
        case .fiveYear:           format = "MMM yyyy"
        }
        return Self.dateFormatters[format]?.string(from: date) ?? ""
    }
}
