//
//  SymbolChartCard.swift
//  ecily
//
//  Single-symbol price chart used in StockDetailSheet — line/candle styles,
//  scrubbing, range picker, and inline error retry.
//  Extracted from TradingView.swift (mechanical split, no redesign).

import SwiftUI
import Charts

struct SymbolChartCard: View {
    let symbol: String
    let isUp: Bool
    @EnvironmentObject private var stockService: StockService
    @Environment(\.colorScheme) private var colorScheme
    @Namespace private var rangeNamespace

    enum ChartStyle { case line, candle }

    @State private var selectedRange: ChartRange = .day
    @State private var chartPoints: [ChartPoint] = []
    @State private var isChartLoading = false
    @State private var draggedPoint: ChartPoint?
    @State private var dragRevertTask: Task<Void, Never>?
    @State private var scrubHaptic = UISelectionFeedbackGenerator()
    @State private var chartStyle: ChartStyle = .line
    @State private var chartError: String?

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.40) : Color(hex: "#1A1A1A").opacity(0.45) }

    private var firstClose: Double  { chartPoints.first?.close ?? 0 }
    private var lastClose: Double   { chartPoints.last?.close ?? 0 }
    private var change: Double      { lastClose - firstClose }
    private var changePct: Double   { firstClose > 0 ? (change / firstClose) * 100 : 0 }
    private var rangeIsUp: Bool     { change >= 0 }
    private var lineColor: Color    { rangeIsUp ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error }

    private var hasOHLC: Bool { chartPoints.contains { $0.hasOHLC } }
    private var showCandles: Bool { chartStyle == .candle && hasOHLC }
    private var candleWidth: CGFloat {
        guard chartPoints.count > 0 else { return 5 }
        return max(2, min(7, 320 / CGFloat(chartPoints.count)))
    }
    private func candleColor(_ pt: ChartPoint) -> Color {
        (pt.close >= (pt.open ?? pt.close)) ? EcilyDesign.Colors.wallStreetGreen : EcilyDesign.Colors.error
    }

    // Y-axis domain — spans the full move; uses high/low extremes in candle mode.
    // Frame the price action tightly — pad relative to the actual range, not the
    // absolute price, so a $5 day on a $200 stock fills the card instead of squishing.
    private var dataLo: Double {
        showCandles ? (chartPoints.compactMap(\.low).min() ?? lastClose)
                    : (chartPoints.map(\.close).min() ?? lastClose)
    }
    private var dataHi: Double {
        showCandles ? (chartPoints.compactMap(\.high).max() ?? lastClose)
                    : (chartPoints.map(\.close).max() ?? lastClose)
    }
    private var chartYMin: Double { dataLo - max((dataHi - dataLo) * 0.16, 0.01) }
    private var chartYMax: Double { dataHi + max((dataHi - dataLo) * 0.16, 0.01) }

    var body: some View {
        VStack(spacing: EcilyDesign.Spacing.sm) {
            chartHeader
            chartCanvas
                .frame(height: 210)
            rangePicker
        }
        .padding(EcilyDesign.Spacing.md)
        .background(tradingCard(isDark))
        .clipShape(RoundedRectangle(cornerRadius: EcilyDesign.Radius.md, style: .continuous))
        .compositingGroup()
        .task { await doLoad() }
    }

    @ViewBuilder
    private var chartHeader: some View {
        if let dp = draggedPoint {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(String(format: "$%.2f", dp.close))
                        .font(EcilyDesign.Fonts.display(22, weight: .bold))
                        .foregroundColor(textPrimary)
                        .contentTransition(.numericText())
                    Text(formatDate(dp.timestamp))
                        .font(EcilyDesign.Fonts.display(10, weight: .medium))
                        .foregroundColor(textSecondary)
                }
                Spacer()
                Image(systemName: "hand.draw")
                    .font(EcilyDesign.Fonts.display(12))
                    .foregroundColor(textSecondary)
            }
            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
        } else if chartPoints.count >= 2 {
            // No duplicate price — the hero already owns that. Just the range move + toggle.
            HStack {
                HStack(spacing: 5) {
                    Image(systemName: rangeIsUp ? "arrow.up.right" : "arrow.down.right")
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                    Text(String(format: "%@%.2f%%", rangeIsUp ? "+" : "", changePct))
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .contentTransition(.numericText())
                    Text(selectedRange.rawValue)
                        .font(EcilyDesign.Fonts.display(11, weight: .bold))
                        .foregroundColor(textSecondary)
                }
                .foregroundColor(lineColor)
                Spacer()
                if hasOHLC { styleToggle }
            }
            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 4)), removal: .opacity))
        }
    }

    // Line / candle toggle — both render the same real Yahoo OHLC data.
    private var styleToggle: some View {
        HStack(spacing: 0) {
            ForEach([(ChartStyle.line, "chart.xyaxis.line"), (ChartStyle.candle, "chart.bar.fill")], id: \.1) { style, icon in
                let sel = chartStyle == style
                Button {
                    withAnimation(EcilyMotion.toggle) { chartStyle = style }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    Image(systemName: icon)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(sel ? Color(hex: "#050508") : textSecondary)
                        .frame(width: 30, height: 26)
                        .background(
                            ZStack {
                                if sel {
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .fill(EcilyDesign.Colors.wallStreetGreen)
                                        .matchedGeometryEffect(id: "styleToggle", in: rangeNamespace)
                                }
                            }
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .background(RoundedRectangle(cornerRadius: 9, style: .continuous)
            .fill(isDark ? Color.white.opacity(0.05) : Color(hex: "#F0EFEA")))
    }

    @ViewBuilder
    private var chartCanvas: some View {
        ZStack {
            if chartPoints.count >= 2 {
                Chart {
                    if showCandles {
                        ForEach(chartPoints) { pt in
                            if let o = pt.open, let h = pt.high, let l = pt.low {
                                RuleMark(x: .value("T", pt.timestamp),
                                         yStart: .value("Low", l), yEnd: .value("High", h))
                                    .foregroundStyle(candleColor(pt).opacity(0.85))
                                    .lineStyle(StrokeStyle(lineWidth: 1.1))
                                RectangleMark(x: .value("T", pt.timestamp),
                                              yStart: .value("Open", o), yEnd: .value("Close", pt.close),
                                              width: .fixed(candleWidth))
                                    .foregroundStyle(candleColor(pt))
                                    .cornerRadius(1)
                            }
                        }
                    } else {
                        ForEach(chartPoints) { pt in
                            LineMark(x: .value("T", pt.timestamp), y: .value("V", pt.close))
                                .foregroundStyle(lineColor)
                                .interpolationMethod(.catmullRom)
                                .lineStyle(StrokeStyle(lineWidth: 2.6, lineCap: .round))
                            AreaMark(x: .value("T", pt.timestamp), y: .value("V", pt.close))
                                .foregroundStyle(LinearGradient(
                                    colors: [lineColor.opacity(isDark ? 0.22 : 0.12),
                                             lineColor.opacity(0.02),
                                             Color.clear],
                                    startPoint: .top, endPoint: .bottom))
                                .interpolationMethod(.catmullRom)
                        }
                    }
                    if let dp = draggedPoint {
                        RuleMark(x: .value("T", dp.timestamp))
                            .foregroundStyle(isDark ? Color.white.opacity(0.25) : Color.black.opacity(0.15))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        if !showCandles {
                            PointMark(x: .value("T", dp.timestamp), y: .value("V", dp.close))
                                .foregroundStyle(lineColor)
                                .symbolSize(72)
                        }
                    }
                }
                .chartXAxis(.hidden)
                .chartYScale(domain: chartYMin...chartYMax)
                .chartYAxis {
                    AxisMarks(position: .leading, values: .automatic(desiredCount: 2)) { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                            .foregroundStyle(isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                        AxisValueLabel {
                            if let v = value.as(Double.self) {
                                Text(EcilyFormat.currency(v, compact: true))
                                    .font(EcilyDesign.Fonts.display(9, weight: .medium))
                                    .foregroundColor(textSecondary)
                            }
                        }
                    }
                }
                .chartPlotStyle { $0.background(Color.clear) }
                .chartOverlay { proxy in
                    GeometryReader { geo in
                        // Glowing current-price dot — line mode only (candles have their own marks)
                        if draggedPoint == nil, !showCandles, let last = chartPoints.last,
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
                .shadow(color: showCandles ? .clear : lineColor.opacity(isDark ? 0.45 : 0.0), radius: 9, y: 1)
                .opacity(isChartLoading ? 0.45 : 1.0)
                .saturation(isChartLoading ? 0.6 : 1.0)
                .animation(.easeInOut(duration: 0.25), value: isChartLoading)
            } else if !isChartLoading {
                if let error = chartError {
                    // Failed load — inline error, tap anywhere to retry.
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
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
                                    .font(EcilyDesign.Fonts.display(9, weight: .bold))
                                Text("TAP TO RETRY")
                                    .font(EcilyDesign.Fonts.display(10, weight: .black))
                                    .tracking(1.2)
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
                            .font(EcilyDesign.Fonts.display(28))
                            .foregroundColor(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.08))
                        Text("AWAITING MARKET DATA")
                            .font(EcilyDesign.Fonts.display(10, weight: .semibold))
                            .foregroundColor(textSecondary)
                            .tracking(1.2)
                    }
                }
            }
            if isChartLoading {
                // Quiet pulse bar after 600ms — never a spinner over a live chart.
                VStack {
                    Spacer()
                    ChartLoadingBar(color: lineColor)
                }
                .padding(.bottom, 6)
                .allowsHitTesting(false)
            }
        }
    }

    private var rangePicker: some View {
        HStack(spacing: 2) {
            ForEach(ChartRange.allCases) { range in
                let isSel = range == selectedRange
                Button {
                    guard range != selectedRange else { return }
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.75)) {
                        selectedRange = range
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    triggerLoad()
                } label: {
                    ZStack {
                        if isSel {
                            Capsule()
                                .fill(EcilyDesign.Colors.wallStreetGreen)
                                .matchedGeometryEffect(id: "symbolRangePill", in: rangeNamespace)
                        }
                        Text(range.rawValue)
                            .font(EcilyDesign.Typography.caption(isSel ? .black : .medium))
                            .foregroundColor(
                                isSel
                                    ? Color(hex: "#050508")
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
            withAnimation(.spring(response: 0.2, dampingFraction: 0.75)) {
                draggedPoint = nearest
            }
            // Selection feedback — the Taptic Engine rate-limits it into discrete
            // ticks. Skip ticks when points sit closer than 4pt so dense ranges
            // tick at a perceivable cadence instead of a continuous buzz.
            if let prev = previous {
                if let newX = proxy.position(forX: nearest.timestamp),
                   let oldX = proxy.position(forX: prev.timestamp),
                   abs(newX - oldX) >= 4 {
                    scrubHaptic.selectionChanged()
                }
            } else {
                scrubHaptic.prepare()
                scrubHaptic.selectionChanged()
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
            let pts = try await stockService.fetchChart(symbol: symbol, range: selectedRange)
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.35)) {
                    chartPoints = pts
                    chartError = nil
                    draggedPoint = nil
                }
            }
        } catch {
            // Surface the failure inline with tap-to-retry — never a silent blank chart.
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.25)) {
                    chartPoints = []
                    chartError = (error as? StockError)?.errorDescription
                        ?? "Couldn't load the chart — check your connection."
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
