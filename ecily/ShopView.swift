//
//  ShopView.swift
//  ecily
//
//  Coin Shop — knowledge packs, mini-games, boosters.
//  Students spend Ecily Coins (EC) earned from lessons + streaks.

import SwiftUI

// MARK: - Catalog model

enum ShopCategory: String, CaseIterable, Identifiable {
    case knowledge = "Knowledge Packs"
    case miniGame  = "Mini-Games"
    case booster   = "Boosters"
    var id: String { rawValue }

    var sectionEyebrow: String {
        switch self {
        case .knowledge: return "DEEP DIVES"
        case .miniGame:  return "INTERACTIVE"
        case .booster:   return "POWER-UPS"
        }
    }
}

struct ShopItem: Identifiable {
    let id: String
    let category: ShopCategory
    let name: String
    let description: String
    let priceEC: Int
    let icon: String
    let accent: Color
    let bodyContent: String?     // long-form for knowledge packs
}

enum ShopCatalog {
    static let items: [ShopItem] = [
        // ── Knowledge Packs ──────────────────────────────────────────────
        ShopItem(
            id: "kp_real_estate",
            category: .knowledge,
            name: "Real Estate Investing 101",
            description: "Down payments, mortgages, REITs, cash-on-cash return",
            priceEC: 500,
            icon: "house.fill",
            accent: Color(hex: "#FF8A65"),
            bodyContent: """
**Real estate is the wealth-building tool most Americans use without ever calling it that.** A mortgage is a forced savings plan: every payment turns rent into equity, and equity is yours.

The down payment is the gate. Conventional loans want 20% to skip private mortgage insurance, but FHA loans drop that to 3.5% if you accept the insurance cost. On a $300,000 home, that's the difference between $60,000 and $10,500 cash up front. The lower your down payment, the higher your monthly payment and total interest paid.

Cash-on-cash return is the metric serious investors track. If you put $50,000 into a rental property and the property nets $5,000 a year in cash flow after every expense, your cash-on-cash is 10%. That's separate from appreciation, which is the long-term wealth engine.

REITs (Real Estate Investment Trusts) let you own real estate the same way you own stock. You buy shares of a company that owns hundreds of properties — apartments, malls, data centers, cell towers. They pay 90%+ of income as dividends by law. You get real estate exposure without ever fixing a toilet.

The deepest mistake first-time buyers make is shopping by monthly payment instead of total cost. A 30-year mortgage at 7% on $300,000 costs $419,000 in interest alone. The 15-year version cuts that to $185,000. **The same house, different timeline, $234,000 difference.**

Real estate isn't passive. It's leveraged, illiquid, and concentrated. But over 30 years, the math is hard to beat — especially when the bank pays for most of it.
"""
        ),
        ShopItem(
            id: "kp_crypto",
            category: .knowledge,
            name: "Crypto Without the Hype",
            description: "What blockchain actually does, BTC vs ETH, cold wallets",
            priceEC: 750,
            icon: "bitcoinsign.circle.fill",
            accent: Color(hex: "#A78BFA"),
            bodyContent: """
**Crypto is two things at once: a technology and a casino.** Most people only see the casino. Strip away the noise and the technology is genuinely interesting.

A blockchain is a public ledger that nobody owns. When you send Bitcoin, thousands of computers verify the transaction and write it to a database that can never be edited. That's the entire innovation: trust without a middleman. No bank, no PayPal, no Venmo holding your money.

Bitcoin is digital gold. Fixed supply (21 million ever), slow, secure, expensive to send. People hold it as a hedge against inflation and government instability.

Ethereum is digital infrastructure. Programmable. You write code that runs on the blockchain — that's how stablecoins, NFTs, and DeFi work. Think of Bitcoin as a single-purpose tool and Ethereum as an operating system.

A cold wallet is a piece of hardware (Ledger, Trezor) that stores your private keys offline. If you keep crypto on an exchange (Coinbase, Binance), the exchange holds the keys — and exchanges have collapsed. **"Not your keys, not your coins"** is the oldest rule in crypto for a reason.

Dollar-cost averaging beats timing the market. Buying $25 a week of BTC for two years removes the emotional swings — you accumulate through both peaks and crashes.

What to skip: meme coins, leverage, anything someone is DM'ing you to buy. The crypto graveyard has thousands of projects that promised the moon and went to zero. If you can't explain what a coin does in one sentence, don't buy it.

Crypto can be 1-5% of a portfolio for a teen with a 50-year horizon. More than that is gambling, not investing.
"""
        ),
        ShopItem(
            id: "kp_budget_cfo",
            category: .knowledge,
            name: "Budgeting Like a CFO",
            description: "Zero-based budgets, sinking funds, automation",
            priceEC: 400,
            icon: "chart.pie.fill",
            accent: Color(hex: "#34D399"),
            bodyContent: """
**Most budgets fail because they're a list of restrictions, not a plan.** A real budget is a forecast — a deliberate decision about where every dollar goes before the month starts.

The 50/30/20 split (50% needs, 30% wants, 20% savings) is a starting point, not a rule. For a teen with no rent, the math flips: maybe 10% needs, 40% wants, 50% savings. For someone living independently, 60% needs is sometimes the only realistic option.

Zero-based budgeting is what CFOs actually use. Every dollar of income is assigned a job before it arrives. Income minus all categories must equal zero. The discipline forces you to choose — you can't say "I'll figure it out later."

Sinking funds are the trick most people miss. Annual expenses (car insurance, holiday gifts, the dentist) blow up budgets when treated as surprises. Divide them by 12 and save monthly. **A $1,200 insurance bill becomes $100/month — invisible.** This is how people stop living paycheck to paycheck without earning more.

Automation removes willpower from the equation. Direct deposit splits paychecks: rent goes to checking, savings goes to a high-yield account, investing goes to a brokerage — all on payday before you can spend it. Treat your savings account like a bill.

Track for 30 days before adjusting. Most people are wrong about where their money goes by 20-40%. Use a simple notes app or any free tool. The act of writing transactions down catches leaks no spreadsheet can — that $7-a-day coffee that's actually $200 a month.

The deepest budgeting insight: a good budget grows your wants over time. The goal isn't permanent scarcity. It's intentional spending so future-you has more options than past-you did.
"""
        ),
        ShopItem(
            id: "kp_tax_teens",
            category: .knowledge,
            name: "Tax Hacks for Teens",
            description: "Roth IRAs, kiddie tax, custodial accounts, 1099s",
            priceEC: 600,
            icon: "doc.text.fill",
            accent: Color(hex: "#60A5FA"),
            bodyContent: """
**Teens have the single biggest tax advantage in America: time.** A Roth IRA opened at 16 has 50 years to compound — and every dollar of growth is tax-free forever.

The catch: you need earned income to contribute to a Roth IRA. Allowance doesn't count. A part-time job, freelance gigs, even babysitting reported as self-employment counts. You can contribute up to your earned income or $7,000 (2024 limit), whichever is less.

A custodial Roth IRA (parent opens it on your behalf) lets minors invest before age 18. Once you turn 18 or 21 (depends on the state), the account becomes yours. **$1,000 invested at 16 in an S&P 500 index fund becomes roughly $32,000 by 65 at historical 7% returns — and you owe zero tax on the entire $31,000 of growth.**

The kiddie tax kicks in if you have unearned income (interest, dividends, capital gains) over about $2,600. Above that threshold, the IRS taxes you at your parent's rate to prevent income shifting. Below it, your tax rate is essentially zero.

UTMA/UGMA accounts are custodial brokerage accounts — different from Roth IRAs. They're more flexible (no contribution limit, no earned-income requirement) but less tax-advantaged. Good for general investing, not retirement.

If you do gig work — Instacart, DoorDash, freelance design — you'll get a 1099 instead of a W-2. That means no taxes are withheld, and you owe self-employment tax (15.3% for Social Security and Medicare) on top of regular income tax. Set aside 25-30% of every gig payment in a separate account. Quarterly estimated payments are required if you owe more than $1,000.

A side benefit: as self-employed, you can deduct legitimate business expenses (mileage at 67¢/mile, supplies, a portion of phone/internet). Keep receipts. The standard deduction ($14,600 for singles in 2024) usually wipes out federal income tax for most teens — but self-employment tax still applies.
"""
        ),
        ShopItem(
            id: "kp_fire",
            category: .knowledge,
            name: "FIRE: Retire Early",
            description: "4% rule, savings rate math, lean vs fat FIRE",
            priceEC: 1000,
            icon: "flame.fill",
            accent: Color(hex: "#F87171"),
            bodyContent: """
**FIRE — Financial Independence, Retire Early — is a math problem, not a lifestyle.** The math is simple. The discipline is brutal.

The core insight: if you save 50% of your income, you can retire in 17 years regardless of what you earn. If you save 75%, it's under 8 years. Your savings rate is the only variable that actually matters — far more than salary, investment returns, or stock-picking skill.

The 4% rule comes from the Trinity Study. If your portfolio is 25 times your annual expenses, you can withdraw 4% per year forever (adjusted for inflation) and never run out. Spend $40,000 a year? You need $1,000,000. Spend $80,000 a year? You need $2,000,000. **The number you need to retire is determined by what you spend, not what you earn.**

Lean FIRE: live on $25-40K a year. Need ~$625K-$1M. Achievable for someone willing to live in a small town or with roommates indefinitely.

Fat FIRE: live on $100K+ a year. Need $2.5M+. Standard upper-middle-class lifestyle but no job required.

Coast FIRE: invest enough early that you stop contributing and let compounding finish the job. Save $200K by 30, never invest another dollar, retire at 65 with ~$2M.

The hidden lever in FIRE is reducing expenses, not increasing income. Cutting your spending by $1 has a bigger effect than earning $1 more — because the savings rate compounds and you also need less in retirement. **A $200/month subscription habit costs $60,000 over 20 years AND requires an extra $60,000 in your retirement portfolio. The same $200 invested becomes $340,000.**

The criticism of FIRE: it can be miserable to optimize every spending decision for a decade. The healthier version is "FI, optional RE" — build the financial independence, then choose whether to keep working. Most FIRE practitioners do keep working because the work feels different when it's optional.

Index funds are the FIRE engine. VTI or VOO. Boring. Cheap. Diversified. You don't need to pick stocks. You need to keep buying through every recession until the math finishes.
"""
        ),
        ShopItem(
            id: "kp_stock_picking",
            category: .knowledge,
            name: "Stock Picking Frameworks",
            description: "Moats, P/E ratios, why most pickers lose",
            priceEC: 800,
            icon: "chart.line.uptrend.xyaxis",
            accent: Color(hex: "#22D3EE"),
            bodyContent: """
**Most professional stock pickers underperform a simple index fund.** Over 20 years, around 90% of actively managed funds lose to the S&P 500 — net of fees. That's the most important fact in investing.

Why? Markets are efficient enough that consistently finding mispriced stocks is incredibly hard. By the time a company looks great on the news, the price already reflects that. By the time it looks terrible, the price already reflects that too.

That said, here's the framework if you want to try: look for a moat.

A moat is a durable competitive advantage. Examples:
- **Network effects** — Visa, Mastercard, Meta. The more users, the harder it is to leave.
- **Switching costs** — Microsoft Office, Salesforce. Painful and expensive to migrate away.
- **Brand power** — Apple, Coca-Cola, LVMH. Customers pay premium prices for the same underlying utility.
- **Cost advantage** — Costco, Walmart. Volume lets them undercut everyone.
- **Regulatory moat** — Lockheed Martin, utilities. Government effectively prevents competitors.

P/E ratio (price divided by earnings) tells you how much you're paying for $1 of profit. The S&P 500 historically averages ~16. A P/E of 30 means it'll take 30 years of current profits to pay back your investment — only worth it if growth is high. A P/E of 10 might mean a bargain or a value trap.

PEG ratio adjusts P/E for growth: P/E divided by expected growth rate. A PEG under 1 is generally cheap relative to growth. Above 2 is expensive.

Reading a 10-K (annual report) is where amateurs become better than amateurs. Skip the marketing pages. Read: revenue trend, operating margin trend, debt-to-equity, free cash flow, insider buying/selling. Five companies in the same industry, side by side, will reveal which one is winning.

**The biggest mistake: falling in love with a stock.** Tesla, GameStop, Nvidia — all examples of stocks where conviction overrode discipline. Have a sell rule before you buy.

If you're under 25, here's the unsentimental truth: 90% of your portfolio in VTI or VOO, 10% in single stocks for fun and to learn. The 10% teaches you what the 90% protects you from.
"""
        ),

        // ── Mini-Games ───────────────────────────────────────────────────
        ShopItem(
            id: "mg_budget_battle",
            category: .miniGame,
            name: "Budget Battle",
            description: "Allocate $1,000 across 5 categories. Beat the targets.",
            priceEC: 200,
            icon: "gamecontroller.fill",
            accent: Color(hex: "#34D399"),
            bodyContent: nil
        ),
        ShopItem(
            id: "mg_market_sprint",
            category: .miniGame,
            name: "Market Sprint",
            description: "60-second prediction game. Up or down?",
            priceEC: 300,
            icon: "timer",
            accent: Color(hex: "#F59E0B"),
            bodyContent: nil
        ),
        ShopItem(
            id: "mg_compound_quest",
            category: .miniGame,
            name: "Compound Quest",
            description: "Race the clock to find the highest-yield combo",
            priceEC: 250,
            icon: "arrow.up.right.circle.fill",
            accent: Color(hex: "#A78BFA"),
            bodyContent: nil
        ),

        // ── Boosters ─────────────────────────────────────────────────────
        ShopItem(
            id: "bs_streak_freeze",
            category: .booster,
            name: "Streak Freeze",
            description: "Skip a day without losing your streak",
            priceEC: AppConstants.streakFreezePrice,
            icon: "snowflake",
            accent: Color(hex: "#60A5FA"),
            bodyContent: nil
        ),
        ShopItem(
            id: "bs_xp_boost",
            category: .booster,
            name: "2x XP Boost",
            description: "Double XP on your next completed lesson",
            priceEC: 150,
            icon: "bolt.fill",
            accent: Color(hex: "#FBBF24"),
            bodyContent: nil
        ),
        ShopItem(
            id: "bs_skin_crypto",
            category: .booster,
            name: "Cosmetic: Crypto Cily",
            description: "Unlock a neon Cily mascot skin",
            priceEC: 300,
            icon: "paintpalette.fill",
            accent: Color(hex: "#A78BFA"),
            bodyContent: nil
        ),
    ]
}

// MARK: - ShopView

struct ShopView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var pendingItem: ShopItem? = nil
    @State private var openedKnowledgePack: ShopItem? = nil
    @State private var openedGame: ShopItem? = nil
    @State private var toastMessage: String? = nil
    @State private var insufficientItemID: String? = nil

    private var coins: Int { userVM.user?.ecilyCoins ?? 0 }
    private var owned: Set<String> { Set(userVM.user?.ownedShopItemIDs ?? []) }

    var body: some View {
        NavigationStack {
            ZStack {
                EcilyDesign.Colors.darkBase.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        balanceHero
                            .padding(.top, 8)

                        ForEach(ShopCategory.allCases) { cat in
                            section(cat)
                        }
                    }
                    .padding(.horizontal, EcilyDesign.Spacing.md)
                    .padding(.bottom, 60)
                }

                // Toast
                if let msg = toastMessage {
                    VStack {
                        Spacer()
                        Text(msg)
                            .font(EcilyDesign.Fonts.body(13, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .background(
                                Capsule()
                                    .fill(EcilyDesign.Colors.darkSurface)
                                    .overlay(Capsule().stroke(EcilyDesign.Colors.gold.opacity(0.3), lineWidth: 1))
                            )
                            .padding(.bottom, 80)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Shop")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(EcilyDesign.Colors.darkSurface, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(EcilyDesign.Colors.gold)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .confirmationDialog(
            pendingItem.map { "Spend \($0.priceEC) EC on \($0.name)?" } ?? "Purchase?",
            isPresented: Binding(
                get: { pendingItem != nil },
                set: { if !$0 { pendingItem = nil } }
            ),
            titleVisibility: .visible,
            presenting: pendingItem
        ) { item in
            Button("Buy for \(item.priceEC) EC") { purchase(item) }
            Button("Cancel", role: .cancel) {}
        } message: { item in
            Text(item.description)
        }
        .sheet(item: $openedKnowledgePack) { pack in
            KnowledgePackReader(pack: pack)
                .environmentObject(userVM)
        }
        .sheet(item: $openedGame) { game in
            if game.id == "mg_budget_battle" {
                BudgetBattleView()
                    .environmentObject(userVM)
            } else {
                ComingSoonGameView(game: game)
            }
        }
    }

    // MARK: Sections

    private var balanceHero: some View {
        VStack(spacing: 8) {
            Text("\(coins) EC")
                .font(.system(size: 56, weight: .black, design: .rounded))
                .foregroundStyle(LinearGradient(
                    colors: [Color(hex: "#FFE066"), EcilyDesign.Colors.gold],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                .shadow(color: EcilyDesign.Colors.gold.opacity(0.3), radius: 16)
            Text("Earn coins by finishing lessons, hitting streaks, and crushing quizzes.")
                .font(EcilyDesign.Fonts.body(12))
                .foregroundColor(.white.opacity(0.5))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg)
                .fill(EcilyDesign.Colors.darkCard)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg)
                        .stroke(EcilyDesign.Colors.gold.opacity(0.2), lineWidth: 1)
                )
        )
    }

    @ViewBuilder
    private func section(_ cat: ShopCategory) -> some View {
        let items = ShopCatalog.items.filter { $0.category == cat }
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(cat.sectionEyebrow)
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundColor(.white.opacity(0.35))
                    .tracking(2)
                Spacer()
                Text(cat.rawValue)
                    .font(EcilyDesign.Fonts.body(13, weight: .semibold))
                    .foregroundColor(.white.opacity(0.5))
            }
            VStack(spacing: 8) {
                ForEach(items) { item in
                    ShopItemRow(
                        item: item,
                        isOwned: owned.contains(item.id),
                        canAfford: coins >= item.priceEC,
                        shake: insufficientItemID == item.id,
                        onTap: { handleTap(item) }
                    )
                }
            }
        }
    }

    // MARK: Actions

    private func handleTap(_ item: ShopItem) {
        if owned.contains(item.id) {
            openOwnedItem(item)
        } else if coins >= item.priceEC {
            pendingItem = item
        } else {
            // shake + toast
            withAnimation(.default) { insufficientItemID = item.id }
            toast("Need \(item.priceEC - coins) more EC — keep learning!")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                insufficientItemID = nil
            }
        }
    }

    private func purchase(_ item: ShopItem) {
        guard var u = userVM.user else { return }
        guard u.ecilyCoins >= item.priceEC else { return }
        u.ecilyCoins -= item.priceEC
        if !u.ownedShopItemIDs.contains(item.id) {
            u.ownedShopItemIDs.append(item.id)
        }

        // Apply booster effects immediately
        switch item.id {
        case "bs_streak_freeze":
            u.streakFreezeCount += 1
        case "bs_xp_boost":
            u.hasXPBoost = true
        case "bs_skin_crypto":
            if !u.unlockedCosmetics.contains("crypto_cily") {
                u.unlockedCosmetics.append("crypto_cily")
            }
        default: break
        }

        Task { await userVM.saveUser(u) }
        toast("Unlocked: \(item.name)")
        UINotificationFeedbackGenerator().notificationOccurred(.success)

        // Auto-open knowledge packs after purchase
        if item.category == .knowledge {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                openedKnowledgePack = item
            }
        }
    }

    private func openOwnedItem(_ item: ShopItem) {
        switch item.category {
        case .knowledge: openedKnowledgePack = item
        case .miniGame:  openedGame = item
        case .booster:   toast("Already unlocked")
        }
    }

    private func toast(_ msg: String) {
        withAnimation { toastMessage = msg }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation { toastMessage = nil }
        }
    }
}

// MARK: - Item Row

private struct ShopItemRow: View {
    let item: ShopItem
    let isOwned: Bool
    let canAfford: Bool
    let shake: Bool
    let onTap: () -> Void

    @State private var shakeOffset: CGFloat = 0

    var body: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onTap()
        }) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(item.accent.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: item.icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(item.accent)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name)
                        .font(EcilyDesign.Fonts.body(14, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(item.description)
                        .font(EcilyDesign.Fonts.body(11))
                        .foregroundColor(.white.opacity(0.5))
                        .lineLimit(2)
                }

                Spacer(minLength: 8)

                if isOwned {
                    Text("OWNED")
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .tracking(1)
                        .foregroundColor(EcilyDesign.Colors.success)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(EcilyDesign.Colors.success.opacity(0.12)))
                } else {
                    HStack(spacing: 3) {
                        Text("\(item.priceEC)")
                            .font(EcilyDesign.Fonts.mono(13, weight: .bold))
                        Text("EC")
                            .font(EcilyDesign.Fonts.mono(10))
                            .opacity(0.6)
                    }
                    .foregroundColor(canAfford ? EcilyDesign.Colors.gold : .white.opacity(0.3))
                }
            }
            .padding(EcilyDesign.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    .fill(EcilyDesign.Colors.darkCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                            .stroke(
                                isOwned
                                    ? EcilyDesign.Colors.success.opacity(0.3)
                                    : EcilyDesign.Colors.darkBorder,
                                lineWidth: 1
                            )
                    )
            )
            .offset(x: shakeOffset)
        }
        .buttonStyle(.plain)
        .onChange(of: shake) { _, newValue in
            guard newValue else { return }
            withAnimation(.default) { shakeOffset = -8 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.07) {
                withAnimation(.default) { shakeOffset = 8 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.07) {
                    withAnimation(.default) { shakeOffset = 0 }
                }
            }
        }
    }
}

// MARK: - Knowledge Pack Reader

struct KnowledgePackReader: View {
    let pack: ShopItem
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var hasMarkedRead = false

    private var paragraphs: [String] {
        (pack.bodyContent ?? "").components(separatedBy: "\n\n")
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                EcilyDesign.Colors.darkBase.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        // Hero
                        VStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(LinearGradient(
                                        colors: [pack.accent, pack.accent.opacity(0.6)],
                                        startPoint: .topLeading, endPoint: .bottomTrailing
                                    ))
                                    .frame(width: 78, height: 78)
                                    .shadow(color: pack.accent.opacity(0.5), radius: 18)
                                Image(systemName: pack.icon)
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            Text("KNOWLEDGE PACK")
                                .font(.system(size: 10, weight: .black, design: .rounded))
                                .tracking(2)
                                .foregroundColor(EcilyDesign.Colors.gold)
                            Text(pack.name)
                                .font(.system(size: 28, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 16)

                        // Body
                        VStack(alignment: .leading, spacing: 22) {
                            ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, p in
                                renderParagraph(p)
                            }
                        }
                        .padding(.horizontal, 4)

                        // CTA
                        Button {
                            markAsRead()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: hasMarkedRead ? "checkmark.circle.fill" : "bolt.fill")
                                    .font(.system(size: 14, weight: .bold))
                                Text(hasMarkedRead ? "Read · +50 XP earned" : "Mark as read · +50 XP")
                                    .font(EcilyDesign.Fonts.body(15, weight: .bold))
                            }
                            .foregroundColor(EcilyDesign.Colors.darkBase)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                                    .fill(hasMarkedRead ? EcilyDesign.Colors.success : EcilyDesign.Colors.gold)
                            )
                        }
                        .disabled(hasMarkedRead)
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, EcilyDesign.Spacing.md)
                    .padding(.bottom, 40)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(EcilyDesign.Colors.darkSurface, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundColor(EcilyDesign.Colors.gold)
                }
            }
        }
        .onAppear {
            hasMarkedRead = (userVM.user?.ownedShopItemIDs.contains(pack.id + "_read") ?? false)
        }
    }

    @ViewBuilder
    private func renderParagraph(_ raw: String) -> some View {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasPrefix("**") && trimmed.hasSuffix("**") {
            // Pull-quote callout
            let stripped = String(trimmed.dropFirst(2).dropLast(2))
            HStack(alignment: .top, spacing: 12) {
                Rectangle()
                    .fill(EcilyDesign.Colors.gold)
                    .frame(width: 3)
                Text(stripped)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .italic()
                    .foregroundColor(.white)
                    .lineSpacing(6)
            }
            .padding(.vertical, 6)
        } else {
            // Regular paragraph with optional inline bold
            Text(attributedFromMarkdownBold(trimmed))
                .font(EcilyDesign.Fonts.body(15))
                .foregroundColor(.white.opacity(0.85))
                .lineSpacing(7)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func attributedFromMarkdownBold(_ s: String) -> AttributedString {
        // Replace **bold** → bold runs
        var result = AttributedString()
        var remaining = s[s.startIndex...]
        while let openRange = remaining.range(of: "**") {
            // Pre-bold
            let pre = AttributedString(String(remaining[remaining.startIndex..<openRange.lowerBound]))
            result += pre
            // After opening
            let afterOpen = remaining[openRange.upperBound...]
            if let closeRange = afterOpen.range(of: "**") {
                var bold = AttributedString(String(afterOpen[afterOpen.startIndex..<closeRange.lowerBound]))
                bold.font = .system(size: 15, weight: .bold, design: .rounded)
                bold.foregroundColor = .white
                result += bold
                remaining = afterOpen[closeRange.upperBound...]
            } else {
                // Unbalanced — append rest as-is
                result += AttributedString(String(afterOpen))
                return result
            }
        }
        result += AttributedString(String(remaining))
        return result
    }

    private func markAsRead() {
        guard !hasMarkedRead, var u = userVM.user else { return }
        let readKey = pack.id + "_read"
        guard !u.ownedShopItemIDs.contains(readKey) else { return }
        u.ownedShopItemIDs.append(readKey)
        u.xp += 50
        u.level = max(1, u.xp / 500 + 1)
        Task { await userVM.saveUser(u) }
        hasMarkedRead = true
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}

// MARK: - Coming-soon placeholder

private struct ComingSoonGameView: View {
    let game: ShopItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            EcilyDesign.Colors.darkBase.ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: game.icon)
                    .font(.system(size: 48))
                    .foregroundColor(game.accent)
                Text(game.name)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                Text("Coming soon — stay tuned.")
                    .font(EcilyDesign.Fonts.body(14))
                    .foregroundColor(.white.opacity(0.5))
                Button("Done") { dismiss() }
                    .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.gold)
                    .padding(.top, 12)
            }
        }
    }
}
