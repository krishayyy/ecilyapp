//
//  CilyConcepts.swift
//  ecily
//
//  When Cily explains a money CONCEPT, we (1) detect which one, (2) draw a real
//  diagram from real math (FinanceMath), and (3) attach a real citation from a
//  free, keyless source (DuckDuckGo Instant Answer, then Wikipedia). No fakes.
//

import SwiftUI

// MARK: - Concept detection

enum ConceptKind: String {
    case compoundInterest, budgetRule, emergencyFund, diversification, debtPayoff

    /// Canonical term for the citation lookup.
    var sourceTerm: String {
        switch self {
        case .compoundInterest: return "Compound interest"
        case .budgetRule:       return "Budget"
        case .emergencyFund:    return "Emergency fund"
        case .diversification:  return "Diversification (finance)"
        case .debtPayoff:       return "Debt"
        }
    }
    var hasDiagram: Bool { true }
}

enum ConceptKit {
    static func detect(in text: String) -> ConceptKind? {
        let t = text.lowercased()
        if t.contains("compound interest") || t.contains("compounding") || t.contains("compound") { return .compoundInterest }
        if t.contains("50/30/20") || t.contains("50 30 20") || t.contains("budget rule")
            || t.contains("budgeting") || t.contains("how to budget") { return .budgetRule }
        if t.contains("emergency fund") || t.contains("rainy day") || t.contains("safety net") { return .emergencyFund }
        if t.contains("diversif") { return .diversification }
        if t.contains("avalanche") || t.contains("snowball") || t.contains("pay off debt")
            || t.contains("pay down debt") { return .debtPayoff }
        return nil
    }
}

// MARK: - Concept citations (free, keyless: DuckDuckGo → Wikipedia)

enum ConceptSources {
    /// Returns a real, tappable source for the concept (or nil).
    static func fetch(term: String) async -> NewsArticle? {
        if let a = await ddg(term) { return a }
        return await wiki(term)
    }

    private static func ddg(_ term: String) async -> NewsArticle? {
        guard let q = term.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://api.duckduckgo.com/?q=\(q)&format=json&no_html=1&skip_disambig=1")
        else { return nil }
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let r = try? JSONDecoder().decode(DDG.self, from: data),
              let text = r.AbstractText, !text.isEmpty,
              let link = r.AbstractURL, !link.isEmpty
        else { return nil }
        return NewsArticle(id: link, title: r.Heading ?? term,
                           publisher: r.AbstractSource ?? "DuckDuckGo", link: link, publishedAt: Date())
    }

    private static func wiki(_ term: String) async -> NewsArticle? {
        let titlePath = term.replacingOccurrences(of: " ", with: "_")
        guard let t = titlePath.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "https://en.wikipedia.org/api/rest_v1/page/summary/\(t)")
        else { return nil }
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let r = try? JSONDecoder().decode(Wiki.self, from: data),
              let link = r.content_urls?.desktop?.page
        else { return nil }
        return NewsArticle(id: link, title: r.title ?? term, publisher: "Wikipedia",
                           link: link, publishedAt: Date())
    }

    private struct DDG: Decodable {
        let Heading: String?; let AbstractText: String?; let AbstractURL: String?; let AbstractSource: String?
    }
    private struct Wiki: Decodable {
        let title: String?; let extract: String?; let content_urls: CU?
        struct CU: Decodable { let desktop: P?; struct P: Decodable { let page: String? } }
    }
}

// MARK: - Concept diagrams (real math, premium)

struct ConceptDiagram: View {
    let kind: ConceptKind
    let palette: MeetYouPalette

    var body: some View {
        switch kind {
        case .compoundInterest: GrowthCurveDiagram(palette: palette)
        case .budgetRule:       BudgetRuleDiagram(palette: palette)
        case .emergencyFund:    EmergencyFundDiagram(palette: palette)
        case .debtPayoff:       DebtPayoffDiagram(palette: palette)
        case .diversification:  DiversificationDiagram(palette: palette)
        }
    }
}

private func dollars(_ v: Double) -> String { "$" + Int(v.rounded()).formatted() }

private func conceptCard<Content: View>(_ palette: MeetYouPalette,
                                        @ViewBuilder _ content: () -> Content) -> some View {
    VStack(alignment: .leading, spacing: 12, content: content)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(palette.isDark ? Color.white.opacity(0.04) : Color.black.opacity(0.025))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(palette.pillStroke, lineWidth: 1))
        )
}

/// Real compound-growth curve from FinanceMath: $100/month at ~7%/yr.
struct GrowthCurveDiagram: View {
    let palette: MeetYouPalette
    private let years = 20

    private var grown: [Double] { (0...years).map { FinanceMath.futureValue(monthly: 100, years: Double($0), annualRate: 0.07) } }
    private var paidIn: [Double] { (0...years).map { 100.0 * 12 * Double($0) } }

    private func point(_ vals: [Double], _ i: Int, size: CGSize, maxV: Double) -> CGPoint {
        let x = size.width * CGFloat(i) / CGFloat(years)
        let y = size.height * (1 - CGFloat(vals[i] / maxV))
        return CGPoint(x: x, y: y)
    }

    var body: some View {
        conceptCard(palette) {
            Text("How $100 a month grows")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(palette.ink)

            GeometryReader { geo in
                let maxV = grown.last ?? 1
                ZStack {
                    // area under the growth curve
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: geo.size.height))
                        for i in 0...years { p.addLine(to: point(grown, i, size: geo.size, maxV: maxV)) }
                        p.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height))
                        p.closeSubpath()
                    }
                    .fill(LinearGradient(colors: palette.tintFillColors.map { $0.opacity(0.22) },
                                         startPoint: .top, endPoint: .bottom))
                    // what you put in (flat-ish, dashed grey)
                    Path { p in
                        p.move(to: point(paidIn, 0, size: geo.size, maxV: maxV))
                        for i in 1...years { p.addLine(to: point(paidIn, i, size: geo.size, maxV: maxV)) }
                    }
                    .stroke(palette.soft, style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                    // the growth curve
                    Path { p in
                        p.move(to: point(grown, 0, size: geo.size, maxV: maxV))
                        for i in 1...years { p.addLine(to: point(grown, i, size: geo.size, maxV: maxV)) }
                    }
                    .stroke(palette.tintGradient, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                }
            }
            .frame(height: 120)

            HStack {
                Text("Now").font(.system(size: 11, weight: .medium)).foregroundColor(palette.soft)
                Spacer()
                Text("20 years").font(.system(size: 11, weight: .medium)).foregroundColor(palette.soft)
            }

            Text("You'd put in \(dollars(paidIn.last ?? 0)) — it could become \(dollars(grown.last ?? 0)) at about 7% a year, reinvested. That gap is compounding.")
                .font(.system(size: 12.5, weight: .regular))
                .foregroundColor(palette.soft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// The 50/30/20 rule as a clean segmented bar.
struct BudgetRuleDiagram: View {
    let palette: MeetYouPalette

    private var segs: [(label: String, pct: Double, color: Color)] {
        [("Needs", 0.5, palette.ink.opacity(0.22)),
         ("Wants", 0.3, palette.tintSolid.opacity(0.5)),
         ("Save",  0.2, palette.tintSolid)]
    }

    var body: some View {
        conceptCard(palette) {
            Text("The 50/30/20 rule")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(palette.ink)

            GeometryReader { geo in
                HStack(spacing: 3) {
                    ForEach(segs, id: \.label) { s in
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(s.color)
                            .frame(width: max(geo.size.width * s.pct - 3, 0))
                            .overlay(
                                Text("\(Int(s.pct * 100))%")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(s.label == "Needs" ? palette.ink.opacity(0.6) : .white)
                            )
                    }
                }
            }
            .frame(height: 44)

            HStack(spacing: 14) {
                ForEach(segs, id: \.label) { s in
                    HStack(spacing: 5) {
                        Circle().fill(s.color).frame(width: 8, height: 8)
                        Text(s.label).font(.system(size: 12, weight: .medium)).foregroundColor(palette.soft)
                    }
                }
            }
            Text("Half on needs, a third on wants, a fifth straight to savings.")
                .font(.system(size: 12.5, weight: .regular))
                .foregroundColor(palette.soft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Emergency fund: the 3–6 month target zone on a runway bar.
struct EmergencyFundDiagram: View {
    let palette: MeetYouPalette

    var body: some View {
        conceptCard(palette) {
            Text("Aim for 3–6 months of expenses")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(palette.ink)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(palette.ink.opacity(0.08)).frame(height: 16)
                    Capsule().fill(palette.tintGradient)
                        .frame(width: geo.size.width * 0.5, height: 16)
                        .offset(x: geo.size.width * 0.5)
                }
            }
            .frame(height: 16)

            HStack {
                Text("0").font(.system(size: 11, weight: .medium)).foregroundColor(palette.soft)
                Spacer()
                Text("3 mo").font(.system(size: 11, weight: .semibold)).foregroundColor(palette.tintSolid)
                Spacer()
                Text("6 mo").font(.system(size: 11, weight: .semibold)).foregroundColor(palette.tintSolid)
            }

            Text("Enough cash to cover 3 to 6 months if income stops. Start with one month and build up.")
                .font(.system(size: 12.5, weight: .regular))
                .foregroundColor(palette.soft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Debt payoff: avalanche vs snowball as two declining balances.
struct DebtPayoffDiagram: View {
    let palette: MeetYouPalette
    private let months = 24
    private let start = 5000.0

    private var avalanche: [Double] { (0...months).map { max(0, start * (1 - Double($0) / 20)) } }
    private var snowball: [Double]  { (0...months).map { max(0, start * (1 - Double($0) / 24)) } }

    private func point(_ vals: [Double], _ i: Int, size: CGSize) -> CGPoint {
        CGPoint(x: size.width * CGFloat(i) / CGFloat(months),
                y: size.height * (1 - CGFloat(vals[i] / start)))
    }

    var body: some View {
        conceptCard(palette) {
            Text("Two ways to clear debt")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(palette.ink)

            GeometryReader { geo in
                ZStack {
                    Path { p in
                        p.move(to: point(snowball, 0, size: geo.size))
                        for i in 1...months { p.addLine(to: point(snowball, i, size: geo.size)) }
                    }
                    .stroke(palette.soft, style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
                    Path { p in
                        p.move(to: point(avalanche, 0, size: geo.size))
                        for i in 1...months { p.addLine(to: point(avalanche, i, size: geo.size)) }
                    }
                    .stroke(palette.tintGradient, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                }
            }
            .frame(height: 100)

            HStack(spacing: 14) {
                HStack(spacing: 5) {
                    Capsule().fill(palette.tintSolid).frame(width: 14, height: 3)
                    Text("Avalanche").font(.system(size: 12, weight: .medium)).foregroundColor(palette.soft)
                }
                HStack(spacing: 5) {
                    Capsule().fill(palette.soft).frame(width: 14, height: 3)
                    Text("Snowball").font(.system(size: 12, weight: .medium)).foregroundColor(palette.soft)
                }
            }

            Text("Avalanche (highest rate first) usually costs less. Snowball (smallest balance first) feels better and keeps you going.")
                .font(.system(size: 12.5, weight: .regular))
                .foregroundColor(palette.soft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Diversification: one bet vs a spread.
struct DiversificationDiagram: View {
    let palette: MeetYouPalette

    var body: some View {
        conceptCard(palette) {
            Text("Don't put it all in one place")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(palette.ink)

            VStack(alignment: .leading, spacing: 10) {
                bar(label: "One stock",
                    segments: [(1.0, EcilyDesign.Colors.error.opacity(0.7))])
                bar(label: "Spread out",
                    segments: Array(repeating: (0.2, palette.tintSolid), count: 5)
                        .enumerated().map { (i, s) in (s.0, palette.tintSolid.opacity(0.45 + Double(i) * 0.11)) })
            }

            Text("If your one bet drops, you drop with it. A mix cushions the hit from any single loser.")
                .font(.system(size: 12.5, weight: .regular))
                .foregroundColor(palette.soft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func bar(label: String, segments: [(Double, Color)]) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.system(size: 11, weight: .medium)).foregroundColor(palette.soft)
            GeometryReader { geo in
                HStack(spacing: 3) {
                    ForEach(Array(segments.enumerated()), id: \.offset) { _, seg in
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(seg.1)
                            .frame(width: max(geo.size.width * seg.0 - 3, 0))
                    }
                }
            }
            .frame(height: 22)
        }
    }
}
