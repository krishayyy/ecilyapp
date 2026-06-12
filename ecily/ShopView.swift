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
        case .knowledge: return "GO DEEPER"
        case .miniGame:  return "PRESS PLAY"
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
            description: "How the bank ends up buying your house for you",
            priceEC: 500,
            icon: "house.fill",
            accent: EcilyDesign.Colors.realEstateBrown,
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
            description: "What it actually is — minus the guy in your DMs",
            priceEC: 750,
            icon: "bitcoinsign.circle.fill",
            accent: EcilyDesign.Colors.periwinkle,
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
            description: "Tell your money where to go before it ghosts you",
            priceEC: 400,
            icon: "chart.pie.fill",
            accent: EcilyDesign.Colors.wallStreetGreen,
            bodyContent: """
**Most budgets fail because they're a list of restrictions, not a plan.** A real budget is a forecast — a deliberate decision about where every dollar goes before the month starts.

The 50/30/20 split (50% needs, 30% wants, 20% savings) is a starting point, not a rule. For a teen with no rent, the math flips: maybe 10% needs, 40% wants, 50% savings. For someone living independently, 60% needs is sometimes the only realistic option.

Zero-based budgeting is what CFOs actually use. Every dollar of income is assigned a job before it arrives. Income minus all categories must equal zero. The discipline forces you to choose — you can't say "I'll figure it out later."

Sinking funds are the trick most people miss. Annual expenses (car insurance, holiday gifts, the dentist) blow up budgets when treated as surprises. Divide them by 12 and save monthly. **A $1,200 insurance bill becomes $100/month — invisible.** This is how people stop living paycheck to paycheck without earning more.

Automation removes willpower from the equation. Direct deposit splits paychecks: rent goes to checking, savings goes to a high-yield account, investing goes to a brokerage — all on payday before you can spend it. Treat your savings account like a bill.

Track for 30 days before adjusting. Most people are wrong about where their money goes — usually by more than they'd guess. Use a simple notes app or any free tool. The act of writing transactions down catches leaks no spreadsheet can — that $7-a-day coffee that's actually $200 a month.

The deepest budgeting insight: a good budget grows your wants over time. The goal isn't permanent scarcity. It's intentional spending so future-you has more options than past-you did.
"""
        ),
        ShopItem(
            id: "kp_tax_teens",
            category: .knowledge,
            name: "Tax Hacks for Teens",
            description: "Your age is a cheat code. Here's how to use it.",
            priceEC: 600,
            icon: "doc.text.fill",
            accent: EcilyDesign.Colors.taxBlue,
            bodyContent: """
**Teens have the single biggest tax advantage in America: time.** A Roth IRA opened at 16 has 50 years to compound — and every dollar of growth is tax-free forever.

The catch: you need earned income to contribute to a Roth IRA. Allowance doesn't count. A part-time job, freelance gigs, even babysitting reported as self-employment counts. You can contribute up to your earned income or $7,000 (2024 limit), whichever is less.

A custodial Roth IRA (parent opens it on your behalf) lets minors invest before age 18. Once you turn 18 or 21 (depends on the state), the account becomes yours. **$1,000 invested at 16 in an S&P 500 index fund becomes roughly $27,500 by 65 at a historical 7% annual return — and you owe zero tax on the $26,500 of growth.**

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
            description: "The math behind quitting work way before 65",
            priceEC: 1000,
            icon: "flame.fill",
            accent: EcilyDesign.Colors.streakFire,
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
            description: "How the pros do it — and why they still lose",
            priceEC: 800,
            icon: "chart.line.uptrend.xyaxis",
            accent: EcilyDesign.Colors.infoBlue,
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
            description: "Split $1,000 five ways without blowing it. Go.",
            priceEC: 0,
            icon: "gamecontroller.fill",
            accent: EcilyDesign.Colors.budgetTeal,
            bodyContent: nil
        ),
        ShopItem(
            id: "mg_market_sprint",
            category: .miniGame,
            name: "Market Sprint",
            description: "Up or down? Trust your gut, beat the clock.",
            priceEC: 0,
            icon: "timer",
            accent: EcilyDesign.Colors.warning,
            bodyContent: nil
        ),
        ShopItem(
            id: "mg_compound_quest",
            category: .miniGame,
            name: "Compound Quest",
            description: "Dial in the rate and years 'til the number clicks",
            priceEC: 0,
            icon: "arrow.up.right.circle.fill",
            accent: EcilyDesign.Colors.mindsetViolet,
            bodyContent: nil
        ),
        ShopItem(
            id: "mg_cashflow_30",
            category: .miniGame,
            name: "Cashflow: 30 Days",
            description: "Pick a life, live a month. Every choice bites back.",
            priceEC: 0,
            icon: "calendar.badge.clock",
            accent: EcilyDesign.Colors.success,
            bodyContent: nil
        ),

        // ── Boosters ─────────────────────────────────────────────────────
        ShopItem(
            id: "bs_streak_freeze",
            category: .booster,
            name: "Streak Freeze",
            description: "Life happened? Miss a day, keep your streak.",
            priceEC: AppConstants.streakFreezePrice,
            icon: "snowflake",
            accent: EcilyDesign.Colors.infoBlue,
            bodyContent: nil
        ),
        ShopItem(
            id: "bs_xp_boost",
            category: .booster,
            name: "2x XP Boost",
            description: "Next lesson counts double. Pick a big one.",
            priceEC: 150,
            icon: "bolt.fill",
            accent: EcilyDesign.Colors.xpBlue,
            bodyContent: nil
        ),
        ShopItem(
            id: "bs_skin_crypto",
            category: .booster,
            name: "Cosmetic: Crypto Cily",
            description: "Give me a neon glow-up. Purely for the drip.",
            priceEC: 300,
            icon: "paintpalette.fill",
            accent: EcilyDesign.Colors.periwinkle,
            bodyContent: nil
        ),
    ]
}

// MARK: - ShopView

struct ShopView: View {
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }
    private var bg: Color       { isDark ? EcilyDesign.Colors.darkBase    : EcilyDesign.Colors.lightBase }
    private var cardBg: Color   { isDark ? EcilyDesign.Colors.darkCard    : Color.white }
    private var surface: Color  { isDark ? EcilyDesign.Colors.darkSurface : Color(hex: "#EEECEA") }
    private var border: Color   { isDark ? EcilyDesign.Colors.darkBorder  : EcilyDesign.Colors.lightBorder }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50) }
    private var textTertiary: Color  { isDark ? .white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.30) }

    @State private var pendingItem: ShopItem? = nil
    @State private var openedKnowledgePack: ShopItem? = nil
    @State private var openedGame: ShopItem? = nil
    @State private var toastMessage: String? = nil
    @State private var insufficientItemID: String? = nil
    @State private var toastTask: Task<Void, Never>? = nil
    @StateObject private var choreo = ChoreoBag()

    private var coins: Int { userVM.user?.ecilyCoins ?? 0 }
    private var owned: Set<String> { Set(userVM.user?.ownedShopItemIDs ?? []) }

    var body: some View {
        NavigationStack {
            ZStack {
                bg.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 34) {
                        VStack(spacing: 10) {
                            balanceHero
                            earnHint
                        }
                        .padding(.top, 8)

                        ForEach(ShopCategory.allCases) { cat in
                            section(cat)
                        }
                    }
                    .padding(.horizontal, EcilyDesign.Spacing.md)
                    .padding(.bottom, 60)
                }

                // Toast — material + elevation so it floats instead of pasting on
                if let msg = toastMessage {
                    VStack {
                        Spacer()
                        Text(msg)
                            .font(EcilyDesign.Fonts.body(13, weight: .semibold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .background(
                                Capsule()
                                    .fill(.thinMaterial)
                                    .overlay(Capsule().fill(surface.opacity(0.4)))
                                    .overlay(Capsule().stroke(EcilyDesign.Colors.gold.opacity(0.3), lineWidth: 1))
                                    .shadow(color: .black.opacity(isDark ? 0.35 : 0.12), radius: 16, y: 6)
                            )
                            .padding(.bottom, 80)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Shop")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(surface, for: .navigationBar)
            .toolbarColorScheme(isDark ? .dark : .light, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(EcilyDesign.Colors.gold)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(32)
        // Purchase is a designed moment — custom sheet, not a system action sheet.
        .sheet(item: $pendingItem) { item in
            PurchaseConfirmSheet(item: item, balance: coins) {
                purchase(item)
            }
            // Second detent gives Dynamic Type room to expand past the fixed height.
            .presentationDetents([.height(360), .medium])
            .presentationCornerRadius(32)
            .presentationBackground(.thinMaterial)
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $openedKnowledgePack) { pack in
            KnowledgePackReader(pack: pack)
                .environmentObject(userVM)
                .presentationCornerRadius(32)
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $openedGame) { game in
            Group {
                if game.id == "mg_budget_battle" {
                    BudgetBattleView()
                        .environmentObject(userVM)
                } else if game.id == "mg_market_sprint" {
                    MarketSprintGameView(game: game)
                        .environmentObject(userVM)
                } else if game.id == "mg_compound_quest" {
                    CompoundQuestGameView(game: game)
                        .environmentObject(userVM)
                } else if game.id == "mg_cashflow_30" {
                    CashflowGameView()
                        .environmentObject(userVM)
                } else {
                    ComingSoonGameView(game: game)
                }
            }
            .presentationCornerRadius(32)
            .presentationDragIndicator(.visible)
        }
        .onDisappear {
            toastTask?.cancel()
            choreo.cancelAll()
        }
    }

    // MARK: Sections

    private var balanceHero: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(EcilyDesign.Colors.gold.opacity(0.14))
                    .frame(width: 44, height: 44)
                Image(systemName: "dollarsign.circle.fill")
                    .font(EcilyDesign.Fonts.display(20, weight: .bold))
                    .foregroundColor(EcilyDesign.Colors.gold)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Your stash")
                    .font(EcilyDesign.Fonts.body(11, weight: .semibold))
                    .foregroundColor(textTertiary)
                    .tracking(0.5)
                Text("\(coins) EC")
                    .font(EcilyDesign.Fonts.display(30, weight: .black))
                    .foregroundColor(EcilyDesign.Colors.gold)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(EcilyMotion.fill, value: coins)
            }

            Spacer(minLength: 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg)
                .fill(cardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: EcilyDesign.Radius.lg)
                        .stroke(EcilyDesign.Colors.gold.opacity(0.18), lineWidth: 1)
                )
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Your stash")
        .accessibilityValue("\(coins) Ecily Coins")
    }

    // Earn-hint lives below the card as one quiet full-width line — never a
    // cramped right-column caption inside the hero.
    private var earnHint: some View {
        Text("Lessons, streaks, quizzes — show up, coins show up.")
            .font(EcilyDesign.Fonts.body(11))
            .foregroundColor(textTertiary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
    }

    @ViewBuilder
    private func section(_ cat: ShopCategory) -> some View {
        let items = ShopCatalog.items.filter { $0.category == cat }
        VStack(alignment: .leading, spacing: 14) {
            Text(cat.sectionEyebrow)
                .font(EcilyDesign.Fonts.display(11, weight: .black))
                .foregroundColor(textTertiary)
                .tracking(2)
            VStack(spacing: 12) {
                ForEach(items) { item in
                    ShopItemRow(
                        item: item,
                        // Knowledge packs: one calm accent across all six icons —
                        // ownership state, not icon hue, differentiates the rows.
                        iconTint: cat == .knowledge ? userVM.accentColor : item.accent,
                        isKnowledge: cat == .knowledge,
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
        } else if item.priceEC == 0 {
            // Free item — auto-mark as owned so it shows up that way in the shop UI
            if var u = userVM.user, !u.ownedShopItemIDs.contains(item.id) {
                u.ownedShopItemIDs.append(item.id)
                Task { await userVM.saveUser(u) }
            }
            openOwnedItem(item)
        } else if coins >= item.priceEC {
            pendingItem = item
        } else {
            // shake + toast
            insufficientItemID = item.id
            toast("So close — \(item.priceEC - coins) EC short. Go grab it.")
            choreo.run(after: 0.4) {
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
        toast("\(item.name) — yours now. Enjoy.")
        // Success haptic already fired at the confirm tap in PurchaseConfirmSheet —
        // a second one here would read as a stutter, not a celebration.

        // Auto-open knowledge packs after purchase
        if item.category == .knowledge {
            choreo.run(after: 0.5) {
                openedKnowledgePack = item
            }
        }
    }

    private func openOwnedItem(_ item: ShopItem) {
        switch item.category {
        case .knowledge: openedKnowledgePack = item
        case .miniGame:  openedGame = item
        case .booster:   toast("You already got this one.")
        }
    }

    private func toast(_ msg: String) {
        // Cancellable hold — back-to-back toasts restart cleanly mid-flight
        toastTask?.cancel()
        withAnimation(EcilyMotion.snap) { toastMessage = msg }
        toastTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.25)) { toastMessage = nil }
        }
    }
}

// MARK: - Purchase Confirm Sheet

/// Custom commit-of-value moment — item art, price, balance delta, then a
/// celebratory checkmark state. Replaces the system confirmation dialog.
private struct PurchaseConfirmSheet: View {
    let item: ShopItem
    let balance: Int
    let onConfirm: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var confirmed = false
    @StateObject private var choreo = ChoreoBag()

    private var isDark: Bool { colorScheme == .dark }
    private var textPrimary: Color { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { EcilyDesign.Colors.adaptiveTextSecondary(colorScheme) }
    private var balanceAfter: Int { balance - item.priceEC }

    var body: some View {
        VStack(spacing: 0) {
            // Item art — 64pt accent-tinted chip
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(item.accent.opacity(0.15))
                    .frame(width: 64, height: 64)
                Image(systemName: item.icon)
                    .font(EcilyDesign.Fonts.display(26, weight: .semibold))
                    .foregroundColor(item.accent)
            }
            .padding(.top, 30)

            Text(item.name)
                .font(EcilyDesign.Fonts.display(20, weight: .bold))
                .foregroundColor(textPrimary)
                .multilineTextAlignment(.center)
                .padding(.top, 16)

            Text(item.description)
                .font(EcilyDesign.Fonts.body(13))
                .foregroundColor(textSecondary)
                .multilineTextAlignment(.center)
                .padding(.top, 5)
                .padding(.horizontal, 32)

            // Price + balance delta
            VStack(spacing: 4) {
                Text("\(item.priceEC) EC")
                    .font(EcilyDesign.Fonts.mono(18, weight: .bold))
                    .foregroundColor(EcilyDesign.Colors.gold)
                Text("Balance after: \(balanceAfter) EC")
                    .font(EcilyDesign.Fonts.mono(12))
                    .foregroundColor(textSecondary)
            }
            .padding(.top, 18)

            Spacer(minLength: 16)

            // Primary CTA — Capsule per DESIGN spec, swaps to checkmark on confirm
            Button {
                guard !confirmed else { return }
                // Celebration lands at the moment of commitment — haptic fires
                // with the checkmark morph, not 0.6s later with the toast.
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                withAnimation(EcilyMotion.reducedIfNeeded(EcilyMotion.snap, reduceMotion: reduceMotion)) {
                    confirmed = true
                }
                choreo.run(after: 0.6) {
                    dismiss()
                    onConfirm()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: confirmed ? "checkmark.circle.fill" : "bolt.fill")
                        .font(EcilyDesign.Fonts.display(14, weight: .bold))
                        .contentTransition(.symbolEffect(.replace))
                    Text(confirmed ? "Yours now" : "Buy for \(item.priceEC) EC")
                        .font(EcilyDesign.Fonts.body(16, weight: .bold))
                }
                .foregroundColor(EcilyDesign.Colors.darkBase)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(
                    Capsule()
                        .fill(confirmed ? EcilyDesign.Colors.success : item.accent)
                        .shadow(
                            color: (confirmed ? EcilyDesign.Colors.success : item.accent).opacity(0.45),
                            radius: 14, y: 5
                        )
                )
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.horizontal, EcilyDesign.Spacing.lg)

            Button("Not now") { dismiss() }
                .font(EcilyDesign.Fonts.body(14, weight: .medium))
                .foregroundColor(textSecondary)
                .buttonStyle(PressableButtonStyle())
                .padding(.top, 12)
                .padding(.bottom, 18)
                .opacity(confirmed ? 0 : 1)
        }
        .onDisappear { choreo.cancelAll() }
    }
}

// MARK: - Item Row

private struct ShopItemRow: View {
    let item: ShopItem
    let iconTint: Color
    let isKnowledge: Bool
    let isOwned: Bool
    let canAfford: Bool
    let shake: Bool
    let onTap: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var isDark: Bool { colorScheme == .dark }
    private var cardBg: Color   { isDark ? EcilyDesign.Colors.darkCard    : Color.white }
    private var border: Color   { isDark ? EcilyDesign.Colors.darkBorder  : EcilyDesign.Colors.lightBorder }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50) }

    @State private var shakeTick = 0

    var body: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onTap()
        }) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(iconTint.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: item.icon)
                        .font(EcilyDesign.Fonts.display(18, weight: .semibold))
                        .foregroundColor(iconTint)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name)
                        .font(EcilyDesign.Fonts.body(14, weight: .bold))
                        .foregroundColor(textPrimary)
                        // Long pack names ("Real Estate Investing 101") get a
                        // second line at accessibility sizes instead of clipping.
                        .lineLimit(2)
                    Text(item.description)
                        .font(EcilyDesign.Fonts.body(11))
                        .foregroundColor(textSecondary)
                        .lineLimit(2)
                }

                Spacer(minLength: 8)

                if isOwned {
                    Text("OWNED")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .tracking(1)
                        .foregroundColor(EcilyDesign.Colors.success)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(EcilyDesign.Colors.success.opacity(0.12)))
                } else if item.priceEC == 0 {
                    // Free tier — deliberate PLAY chip, never "0 EC"
                    Text("PLAY")
                        .font(EcilyDesign.Fonts.display(10, weight: .black))
                        .tracking(1)
                        .foregroundColor(item.accent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(item.accent.opacity(0.12)))
                } else if isKnowledge {
                    // Knowledge packs carry their price in a bordered chip —
                    // the structural tell that this row is a purchasable read.
                    HStack(spacing: 3) {
                        Text("\(item.priceEC)")
                            .font(EcilyDesign.Fonts.mono(13, weight: .bold))
                        Text("EC")
                            .font(EcilyDesign.Fonts.mono(10))
                            .opacity(0.6)
                    }
                    .foregroundColor(canAfford ? EcilyDesign.Colors.gold : textPrimary.opacity(0.3))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .stroke(
                                (canAfford ? EcilyDesign.Colors.gold : textPrimary.opacity(0.2)).opacity(0.35),
                                lineWidth: 1
                            )
                    )
                } else {
                    HStack(spacing: 3) {
                        Text("\(item.priceEC)")
                            .font(EcilyDesign.Fonts.mono(13, weight: .bold))
                        Text("EC")
                            .font(EcilyDesign.Fonts.mono(10))
                            .opacity(0.6)
                    }
                    .foregroundColor(canAfford ? EcilyDesign.Colors.gold : textPrimary.opacity(0.3))
                }
            }
            .padding(EcilyDesign.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                    // Owned knowledge packs sit on an accent-tinted surface —
                    // the shelf reads "in your library" at a glance.
                    .fill(
                        (isKnowledge && isOwned)
                            ? iconTint.opacity(isDark ? 0.10 : 0.06)
                            : cardBg
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: EcilyDesign.Radius.md)
                            .stroke(
                                isOwned
                                    ? EcilyDesign.Colors.success.opacity(0.3)
                                    : border,
                                lineWidth: 1
                            )
                    )
            )
            // Crisp decaying-oscillation shake on insufficient funds
            .keyframeAnimator(initialValue: CGFloat(0), trigger: shakeTick) { view, x in
                view.offset(x: x)
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(CGFloat(-7), duration: EcilyMotion.impactShakeDuration * 0.2)
                    LinearKeyframe(CGFloat(6),  duration: EcilyMotion.impactShakeDuration * 0.2)
                    LinearKeyframe(CGFloat(-4), duration: EcilyMotion.impactShakeDuration * 0.2)
                    LinearKeyframe(CGFloat(2),  duration: EcilyMotion.impactShakeDuration * 0.2)
                    LinearKeyframe(CGFloat(0),  duration: EcilyMotion.impactShakeDuration * 0.2)
                }
            }
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(item.name). \(item.description)")
        .accessibilityValue(
            isOwned
                ? "Owned"
                : item.priceEC == 0
                    ? "Free"
                    : canAfford
                        ? "\(item.priceEC) Ecily Coins"
                        : "\(item.priceEC) Ecily Coins, not enough coins"
        )
        .accessibilityHint(
            isOwned || item.priceEC == 0
                ? "Opens this item"
                : canAfford
                    ? "Shows purchase confirmation"
                    : "Earn more coins from lessons and streaks"
        )
        .onChange(of: shake) { _, newValue in
            guard newValue else { return }
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            guard !reduceMotion else { return }
            shakeTick += 1
        }
    }
}

// MARK: - Knowledge Pack Reader

struct KnowledgePackReader: View {
    let pack: ShopItem
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var hasMarkedRead = false

    private var isDark: Bool { colorScheme == .dark }
    private var bg: Color       { isDark ? EcilyDesign.Colors.darkBase    : EcilyDesign.Colors.lightBase }
    private var surface: Color  { isDark ? EcilyDesign.Colors.darkSurface : Color(hex: "#EEECEA") }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50) }

    private var paragraphs: [String] {
        (pack.bodyContent ?? "").components(separatedBy: "\n\n")
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                bg.ignoresSafeArea()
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
                                    .shadow(color: pack.accent.opacity(0.28), radius: 12, y: 4)
                                Image(systemName: pack.icon)
                                    .font(EcilyDesign.Fonts.display(32, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            Text("KNOWLEDGE PACK")
                                .font(EcilyDesign.Fonts.display(10, weight: .black))
                                .tracking(2)
                                .foregroundColor(EcilyDesign.Colors.gold)
                            Text(pack.name)
                                .font(EcilyDesign.Fonts.display(28, weight: .black))
                                .foregroundColor(textPrimary)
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

                        // CTA — Capsule primary per DESIGN spec; de-emphasizes once read
                        Button {
                            markAsRead()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: hasMarkedRead ? "checkmark.circle.fill" : "bolt.fill")
                                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                                    .contentTransition(.symbolEffect(.replace))
                                Text(hasMarkedRead ? "Locked in · +50 XP banked" : "Got it · +50 XP")
                                    .font(EcilyDesign.Fonts.body(15, weight: .bold))
                            }
                            .foregroundColor(EcilyDesign.Colors.darkBase)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(hasMarkedRead ? EcilyDesign.Colors.success : EcilyDesign.Colors.gold)
                                    .shadow(
                                        color: hasMarkedRead ? .clear : EcilyDesign.Colors.gold.opacity(0.45),
                                        radius: 14, y: 5
                                    )
                            )
                            .opacity(hasMarkedRead ? 0.85 : 1)
                        }
                        .buttonStyle(PressableButtonStyle())
                        .disabled(hasMarkedRead)
                        .animation(EcilyMotion.toggle, value: hasMarkedRead)
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, EcilyDesign.Spacing.md)
                    .padding(.bottom, 40)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(surface, for: .navigationBar)
            .toolbarColorScheme(isDark ? .dark : .light, for: .navigationBar)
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
            Text(stripped)
                .font(EcilyDesign.Fonts.display(17, weight: .semibold))
                .italic()
                .foregroundColor(textPrimary)
                .lineSpacing(6)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(EcilyDesign.Colors.gold.opacity(0.08))
                        .overlay(RoundedRectangle(cornerRadius: 12)
                            .stroke(EcilyDesign.Colors.gold.opacity(0.30), lineWidth: 1))
                )
                .padding(.vertical, 4)
        } else {
            // Regular paragraph with optional inline bold
            Text(attributedFromMarkdownBold(trimmed))
                .font(EcilyDesign.Fonts.body(15))
                .foregroundColor(textPrimary.opacity(0.85))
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
                bold.font = EcilyDesign.Fonts.display(15, weight: .bold)
                bold.foregroundColor = EcilyDesign.Colors.adaptiveTextPrimary(colorScheme)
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
        u.level = max(1, u.xp / AppConstants.xpPerLevel + 1)
        Task { await userVM.saveUser(u) }
        hasMarkedRead = true
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}

// MARK: - Market Sprint

private struct MarketSprintGameView: View {
    let game: ShopItem
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isDark: Bool { colorScheme == .dark }
    private var bg: Color            { isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50) }
    private var textTertiary: Color  { isDark ? .white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.30) }

    private let stocks: [(ticker: String, price: Double, name: String)] = [
        ("AAPL", 189.50, "Apple"), ("TSLA", 248.30, "Tesla"),
        ("GOOGL", 175.20, "Google"), ("MSFT", 415.80, "Microsoft"),
        ("AMZN", 196.10, "Amazon"), ("NVDA", 890.40, "Nvidia"),
        ("META", 510.70, "Meta"), ("NFLX", 628.90, "Netflix"),
        ("COIN", 225.60, "Coinbase"), ("SPOT", 336.80, "Spotify")
    ]

    /// A signal that the player can reason about. Each round bundles a 7-point
    /// price history, a news headline, and a "true" probability the price goes up.
    /// The correct guess matches the dominant signal — so paying attention beats coin-flipping.
    private struct MarketSignal {
        let ticker: String
        let companyName: String
        let priceHistory: [Double]   // 7 most-recent points, oldest → newest
        let headline: String
        let bullishProbability: Double  // 0.0 = certain DOWN, 1.0 = certain UP
    }

    @State private var round = 0
    @State private var score = 0
    @State private var phase: Phase = .question
    @State private var timeLeft = 8
    @State private var correct: Bool? = nil
    @State private var timer: Timer? = nil
    @State private var actualDirection: Bool = false
    @State private var signal: MarketSignal? = nil
    @State private var rewardSaved = false
    @StateObject private var choreo = ChoreoBag()

    enum Phase { case question, feedback, done }

    var body: some View {
        ZStack {
            bg.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button("Quit") { dismiss() }
                        .font(EcilyDesign.Fonts.body(15))
                        .foregroundColor(textSecondary)
                    Spacer()
                    Text("Round \(min(round + 1, 10)) of 10")
                        .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                        .foregroundColor(textSecondary)
                    Spacer()
                    Text("Score: \(score)")
                        .font(EcilyDesign.Fonts.body(15, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.gold)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 16)

                if phase == .done { doneView } else { questionView }
            }
        }
        .onAppear { startRound() }
        .onDisappear {
            timer?.invalidate()
            choreo.cancelAll()
            // Save reward even if user swipes away instead of tapping Done
            if phase == .done && !rewardSaved {
                let xp = score >= 10 ? 100 : score >= 8 ? 75 : 50
                let coins = score >= 10 ? 50 : score >= 8 ? 35 : 25
                saveReward(xp: xp, coins: coins)
            }
        }
    }

    /// Generate a fresh market signal with consistent (chart, headline, outcome).
    /// 70% of rounds: trend and headline AGREE — observation wins.
    /// 30% of rounds: they DISAGREE — sentiment vs fundamentals teaching moment.
    private func generateSignal() -> (MarketSignal, Bool) {
        let stock = stocks.randomElement() ?? ("AAPL", 189.50, "Apple")
        let isTrendingUp = Bool.random()

        // Build a 7-point chart that visibly trends in the chosen direction.
        var history: [Double] = []
        var price = stock.price * (isTrendingUp ? 0.94 : 1.06)
        for _ in 0..<7 {
            let trendStep = isTrendingUp ? 0.012 : -0.012
            let noise = Double.random(in: -0.008...0.008)
            price *= (1 + trendStep + noise)
            history.append(price)
        }

        let bullishHeadlines = [
            "Q3 earnings beat estimates",
            "Major contract win announced",
            "Analyst upgrade to BUY",
            "CEO buys $5M in stock",
            "New product launch sells out",
            "Institutional buyers loading up"
        ]
        let bearishHeadlines = [
            "Q3 earnings miss expectations",
            "Insider selling reported",
            "Analyst downgrade to SELL",
            "Lawsuit filed against company",
            "Key executive departs",
            "Supply chain issues disclosed"
        ]

        let headlineAgrees = Double.random(in: 0...1) < 0.70
        let headlineBullish = headlineAgrees ? isTrendingUp : !isTrendingUp
        let headline = headlineBullish
            ? (bullishHeadlines.randomElement() ?? "Q3 earnings beat estimates")
            : (bearishHeadlines.randomElement() ?? "Q3 earnings miss expectations")

        // Outcome probability — when signals agree, ~80% in the direction of the
        // trend. When they disagree, trend (the chart) wins ~60% — fundamentals
        // beat sentiment more often than not.
        let prob: Double = headlineAgrees ? 0.80 : 0.60
        let outcome = Double.random(in: 0...1) < prob ? isTrendingUp : !isTrendingUp

        let sig = MarketSignal(
            ticker: stock.ticker,
            companyName: stock.name,
            priceHistory: history,
            headline: headline,
            bullishProbability: prob
        )
        return (sig, outcome)
    }

    private var questionView: some View {
        VStack(spacing: 20) {
            if let s = signal {
                // Question block — slides in like a card deal on each round
                VStack(spacing: 20) {
                    // Ticker + current price
                    VStack(spacing: 4) {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(s.ticker)
                                .font(EcilyDesign.Fonts.display(34, weight: .black))
                                .foregroundColor(textPrimary)
                            Text(s.companyName)
                                .font(EcilyDesign.Fonts.body(13))
                                .foregroundColor(textTertiary)
                        }
                        Text("$\(String(format: "%.2f", s.priceHistory.last ?? 0))")
                            .font(EcilyDesign.Fonts.display(22, weight: .bold))
                            .foregroundColor(textSecondary)
                    }
                    .padding(.top, 8)

                    // Mini chart — 7 most-recent points. VoiceOver gets the
                    // same signal sighted players read off the line: start,
                    // end, and direction.
                    MiniChart(points: s.priceHistory, isDark: isDark)
                        .frame(height: 80)
                        .padding(.horizontal, 28)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Seven day price chart")
                        .accessibilityValue(chartSummary(s.priceHistory))

                    // News headline card
                    HStack(spacing: 10) {
                        Image(systemName: "newspaper.fill")
                            .font(EcilyDesign.Fonts.sans(13, weight: .bold))
                            .foregroundColor(EcilyDesign.Colors.gold)
                        Text(s.headline)
                            .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                            .foregroundColor(textPrimary)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(EcilyDesign.Colors.gold.opacity(isDark ? 0.10 : 0.08))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(EcilyDesign.Colors.gold.opacity(0.25), lineWidth: 1))
                    )
                    .padding(.horizontal, 24)

                    Text("UP or DOWN next?")
                        .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                        .foregroundColor(textTertiary)
                        .padding(.top, 2)
                }
                .id(round)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
            }

            // Timer — ring drains continuously, not in discrete chunks
            ZStack {
                Circle().stroke(textPrimary.opacity(0.1), lineWidth: 5).frame(width: 48, height: 48)
                Circle()
                    .trim(from: 0, to: CGFloat(timeLeft) / CGFloat(roundSeconds))
                    .stroke(timeLeft <= 2 ? EcilyDesign.Colors.error : EcilyDesign.Colors.gold, lineWidth: 5)
                    .frame(width: 48, height: 48)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: timeLeft)
                Text("\(timeLeft)")
                    .font(EcilyDesign.Fonts.display(17, weight: .black))
                    .foregroundColor(textPrimary)
            }

            if let result = correct, phase == .feedback {
                Text(result ? "Called it! +1" : "Nope. Next one.")
                    .font(EcilyDesign.Fonts.display(20, weight: .black))
                    .foregroundColor(result ? EcilyDesign.Colors.success : EcilyDesign.Colors.error)
                    .transition(.scale.combined(with: .opacity))
            }

            HStack(spacing: 14) {
                gameButton(label: "UP", icon: "arrow.up.circle.fill", color: EcilyDesign.Colors.success) { guess(up: true) }
                gameButton(label: "DOWN", icon: "arrow.down.circle.fill", color: EcilyDesign.Colors.error) { guess(up: false) }
            }
            .padding(.horizontal, 28)
            .disabled(phase == .feedback)
            .opacity(phase == .feedback ? 0.4 : 1)

            Spacer(minLength: 0)
        }
    }

    private func gameButton(label: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon).font(EcilyDesign.Fonts.display(36)).foregroundColor(color)
                Text(label).font(EcilyDesign.Fonts.display(18, weight: .black)).foregroundColor(textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
            .background(RoundedRectangle(cornerRadius: 20).fill(color.opacity(0.12))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(color.opacity(0.4), lineWidth: 1.5)))
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var doneView: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: score >= 8 ? "flame.fill" : score >= 5 ? "chart.line.uptrend.xyaxis" : "chart.line.downtrend.xyaxis")
                .font(EcilyDesign.Fonts.display(52, weight: .semibold))
                .foregroundColor(score >= 8 ? EcilyDesign.Colors.streakFire : score >= 5 ? EcilyDesign.Colors.wallStreetGreen : textSecondary)
                .symbolRenderingMode(.hierarchical)
            Text(score >= 8 ? "You read the tape." : score >= 5 ? "Solid instincts." : "Eh, gut needs reps.")
                .font(EcilyDesign.Fonts.display(28, weight: .black)).foregroundColor(textPrimary)
            Text("\(score) out of 10 correct")
                .font(EcilyDesign.Fonts.body(16)).foregroundColor(textSecondary)
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "chart.pie.fill")
                    .font(EcilyDesign.Fonts.display(14, weight: .bold))
                    .foregroundColor(EcilyDesign.Colors.wallStreetGreen)
                    .padding(.top, 2)
                Text("Real markets are nowhere near this readable. Even professionals guess wrong constantly — which is why most of your real money belongs in boring index funds, not predictions.")
                    .font(EcilyDesign.Fonts.body(13))
                    .foregroundColor(textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 16).fill(EcilyDesign.Colors.wallStreetGreen.opacity(0.08)))
            .padding(.horizontal, 28)
            let xp = score >= 10 ? 100 : score >= 8 ? 75 : 50
            let coins = score >= 10 ? 50 : score >= 8 ? 35 : 25
            Text("+\(xp) XP  •  +\(coins) EC")
                .font(EcilyDesign.Fonts.display(20, weight: .black))
                .foregroundColor(EcilyDesign.Colors.gold)
                .padding(.vertical, 16).frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(EcilyDesign.Colors.gold.opacity(0.1)))
                .padding(.horizontal, 28)
            Button("Done") { awardAndDismiss(xp: xp, coins: coins) }
                .font(EcilyDesign.Fonts.body(17, weight: .bold))
                .foregroundColor(EcilyDesign.Colors.darkBase)
                .frame(maxWidth: .infinity).padding(.vertical, 16)
                .background(
                    Capsule()
                        .fill(EcilyDesign.Colors.gold)
                        .shadow(color: EcilyDesign.Colors.gold.opacity(0.45), radius: 14, y: 5)
                )
                .padding(.horizontal, 28)
                .buttonStyle(PressableButtonStyle())
            Spacer()
        }
    }

    // VoiceOver users hear the ticker, chart summary, and headline serially —
    // give them double the clock so the game tests judgment, not screen-reader speed.
    private var roundSeconds: Int { UIAccessibility.isVoiceOverRunning ? 16 : 8 }

    private func startRound() {
        let (sig, outcome) = generateSignal()
        signal = sig
        actualDirection = outcome
        timeLeft = roundSeconds
        phase = .question
        correct = nil
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                if timeLeft > 0 {
                    timeLeft -= 1
                } else {
                    // Time ran out — count it as a miss (no auto-correct hack)
                    guess(up: !actualDirection)
                }
            }
        }
    }

    private func chartSummary(_ points: [Double]) -> String {
        guard let first = points.first, let last = points.last, first != 0 else { return "No data" }
        let pct = abs((last - first) / first * 100)
        let direction = last >= first ? "up" : "down"
        return String(format: "Moved from $%.2f to $%.2f — trending %@ %.1f percent", first, last, direction, pct)
    }

    private func guess(up: Bool) {
        timer?.invalidate()
        correct = up == actualDirection
        if correct == true { score += 1 }
        withAnimation { phase = .feedback }
        UIAccessibility.post(
            notification: .announcement,
            argument: (correct == true ? "Called it. " : "Nope. ") + "Score \(score) of \(min(round + 1, 10))."
        )
        choreo.run(after: 1.2) {
            if round + 1 >= 10 {
                round += 1
                withAnimation { phase = .done }
            } else {
                // Card-deal transition into the next round
                withAnimation(EcilyMotion.reducedIfNeeded(EcilyMotion.flow, reduceMotion: reduceMotion)) {
                    round += 1
                    startRound()
                }
            }
        }
    }

    private func saveReward(xp: Int, coins: Int) {
        guard !rewardSaved, var u = userVM.user else { return }
        rewardSaved = true
        u.xp += xp
        u.ecilyCoins += coins
        u.level = max(1, u.xp / AppConstants.xpPerLevel + 1)
        Task { await userVM.saveUser(u) }
    }

    private func awardAndDismiss(xp: Int, coins: Int) {
        saveReward(xp: xp, coins: coins)
        dismiss()
    }
}

// MARK: - Mini Chart (for MarketSprint)

private struct MiniChart: View {
    let points: [Double]
    let isDark: Bool

    var body: some View {
        GeometryReader { geo in
            let minVal = points.min() ?? 0
            let maxVal = points.max() ?? 1
            let range = max(0.0001, maxVal - minVal)
            let trending = (points.last ?? 0) > (points.first ?? 0)
            let lineColor = trending ? EcilyDesign.Colors.success : EcilyDesign.Colors.error

            ZStack {
                // Fill under the line
                Path { path in
                    guard !points.isEmpty else { return }
                    let stepX = geo.size.width / CGFloat(points.count - 1)
                    path.move(to: CGPoint(x: 0, y: geo.size.height))
                    for (i, p) in points.enumerated() {
                        let x = CGFloat(i) * stepX
                        let y = geo.size.height - CGFloat((p - minVal) / range) * geo.size.height
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                    path.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height))
                    path.closeSubpath()
                }
                .fill(LinearGradient(
                    colors: [lineColor.opacity(0.25), lineColor.opacity(0.01)],
                    startPoint: .top, endPoint: .bottom
                ))

                // The line itself
                Path { path in
                    guard !points.isEmpty else { return }
                    let stepX = geo.size.width / CGFloat(points.count - 1)
                    for (i, p) in points.enumerated() {
                        let x = CGFloat(i) * stepX
                        let y = geo.size.height - CGFloat((p - minVal) / range) * geo.size.height
                        if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
                        else { path.addLine(to: CGPoint(x: x, y: y)) }
                    }
                }
                .stroke(lineColor, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

                // Last dot
                if let last = points.last {
                    let x = geo.size.width
                    let y = geo.size.height - CGFloat((last - minVal) / range) * geo.size.height
                    Circle()
                        .fill(lineColor)
                        .frame(width: 8, height: 8)
                        .position(x: x, y: y)
                }
            }
        }
    }
}

// MARK: - Compound Quest

private struct CompoundQuestGameView: View {
    let game: ShopItem
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }
    private var bg: Color            { isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50) }
    private var textTertiary: Color  { isDark ? .white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.30) }

    private struct Round { let principal: Double; let targetMultiplier: Double }
    private let rounds: [Round] = [
        Round(principal: 1000, targetMultiplier: 1.5),
        Round(principal: 2000, targetMultiplier: 2.0),
        Round(principal: 500,  targetMultiplier: 3.0),
        Round(principal: 1500, targetMultiplier: 2.5),
        Round(principal: 3000, targetMultiplier: 4.0)
    ]

    @State private var roundIndex = 0
    @State private var score = 0
    @State private var rate: Double = 5.0
    @State private var years: Double = 10.0
    @State private var phase: Phase = .playing
    @State private var rewardSaved = false

    enum Phase { case playing, done }

    private var current: Round { rounds[roundIndex] }
    private var target: Double { current.principal * current.targetMultiplier }
    private var result: Double { current.principal * pow(1 + rate / 100, years) }
    private var diff: Double { abs(result - target) / target }
    private var isClose: Bool { diff < 0.05 }

    var body: some View {
        ZStack {
            bg.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button("Quit") { dismiss() }
                        .font(EcilyDesign.Fonts.body(15))
                        .foregroundColor(textSecondary)
                    Spacer()
                    Text("Round \(roundIndex + 1) of \(rounds.count)")
                        .font(EcilyDesign.Fonts.body(14, weight: .semibold))
                        .foregroundColor(textSecondary)
                    Spacer()
                    Text("Score: \(score)")
                        .font(EcilyDesign.Fonts.body(15, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.gold)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 16)

                if phase == .done { doneView } else { playView }
            }
        }
        .onDisappear {
            // Save reward even if user swipes away instead of tapping Done
            if phase == .done && !rewardSaved {
                let xp = score >= 5 ? 100 : score >= 3 ? 75 : 50
                let coins = score >= 5 ? 50 : score >= 3 ? 35 : 25
                saveReward(xp: xp, coins: coins)
            }
        }
    }

    private var playView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                VStack(spacing: 6) {
                    Text("Grow $\(Int(current.principal)) to reach:")
                        .font(EcilyDesign.Fonts.body(15)).foregroundColor(textSecondary)
                    Text("$\(Int(target))")
                        .font(EcilyDesign.Fonts.display(44, weight: .black))
                        .foregroundColor(EcilyDesign.Colors.gold)
                }
                .padding(.top, 12)
                VStack(spacing: 6) {
                    Text("Your result").font(EcilyDesign.Fonts.body(12)).foregroundColor(textTertiary)
                    Text("$\(String(format: "%.0f", result))")
                        .font(EcilyDesign.Fonts.display(32, weight: .black))
                        .foregroundColor(isClose ? EcilyDesign.Colors.success : textPrimary)
                    if isClose {
                        Text("Nailed it — tap Submit").font(EcilyDesign.Fonts.body(13)).foregroundColor(EcilyDesign.Colors.success)
                    } else {
                        Text("\(Int(diff * 100))% off target").font(EcilyDesign.Fonts.body(12)).foregroundColor(textTertiary)
                    }
                }
                VStack(spacing: 20) {
                    sliderRow(label: "Rate", value: $rate, range: 1...20, format: { "\(Int($0))%" })
                    sliderRow(label: "Years", value: $years, range: 1...40, format: { "\(Int($0)) yr" })
                }
                .padding(.horizontal, 24)
                Text("A = P × (1 + r)^t")
                    .font(EcilyDesign.Fonts.display(13)).foregroundColor(textTertiary)
                Button(isClose ? "Submit" : "Submit Anyway") { submitRound() }
                    .font(EcilyDesign.Fonts.body(17, weight: .bold))
                    .foregroundColor(EcilyDesign.Colors.darkBase)
                    .frame(maxWidth: .infinity).padding(.vertical, 16)
                    .background(
                        Capsule()
                            .fill(isClose ? EcilyDesign.Colors.success : EcilyDesign.Colors.gold.opacity(0.6))
                            .shadow(
                                color: (isClose ? EcilyDesign.Colors.success : EcilyDesign.Colors.gold).opacity(isClose ? 0.45 : 0.25),
                                radius: 14, y: 5
                            )
                    )
                    .padding(.horizontal, 24)
                    .buttonStyle(PressableButtonStyle())
                    .animation(.easeInOut(duration: 0.2), value: isClose)
                Spacer().frame(height: 40)
            }
        }
    }

    private func sliderRow(label: String, value: Binding<Double>, range: ClosedRange<Double>, format: (Double) -> String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label).font(EcilyDesign.Fonts.body(14, weight: .semibold)).foregroundColor(textSecondary)
                Spacer()
                Text(format(value.wrappedValue))
                    .font(EcilyDesign.Fonts.display(16, weight: .black))
                    .foregroundColor(EcilyDesign.Colors.gold).frame(width: 60, alignment: .trailing)
            }
            Slider(value: value, in: range, step: 1).tint(EcilyDesign.Colors.gold)
        }
    }

    private var doneView: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: score >= 4 ? "dollarsign.circle.fill" : score >= 2 ? "chart.bar.fill" : "book.fill")
                .font(EcilyDesign.Fonts.display(52, weight: .semibold))
                .foregroundColor(score >= 4 ? EcilyDesign.Colors.gold : EcilyDesign.Colors.wallStreetGreen)
                .symbolRenderingMode(.hierarchical)
            Text(score >= 4 ? "Compounding bows to you." : score >= 2 ? "You're getting the feel." : "The curve's tricky — run it back.")
                .font(EcilyDesign.Fonts.display(28, weight: .black)).foregroundColor(textPrimary)
            Text("\(score) of \(rounds.count) rounds correct")
                .font(EcilyDesign.Fonts.body(16)).foregroundColor(textSecondary)
            let xp = score >= 5 ? 100 : score >= 3 ? 75 : 50
            let coins = score >= 5 ? 50 : score >= 3 ? 35 : 25
            Text("+\(xp) XP  •  +\(coins) EC")
                .font(EcilyDesign.Fonts.display(20, weight: .black))
                .foregroundColor(EcilyDesign.Colors.gold)
                .padding(.vertical, 16).frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(EcilyDesign.Colors.gold.opacity(0.1)))
                .padding(.horizontal, 28)
            Button("Done") { awardAndDismiss(xp: xp, coins: coins) }
                .font(EcilyDesign.Fonts.body(17, weight: .bold))
                .foregroundColor(EcilyDesign.Colors.darkBase)
                .frame(maxWidth: .infinity).padding(.vertical, 16)
                .background(
                    Capsule()
                        .fill(EcilyDesign.Colors.gold)
                        .shadow(color: EcilyDesign.Colors.gold.opacity(0.45), radius: 14, y: 5)
                )
                .padding(.horizontal, 28)
                .buttonStyle(PressableButtonStyle())
            Spacer()
        }
    }

    private func submitRound() {
        if isClose { score += 1 }
        UIImpactFeedbackGenerator(style: isClose ? .medium : .light).impactOccurred()
        if roundIndex + 1 < rounds.count { roundIndex += 1; rate = 5.0; years = 10.0 }
        else { withAnimation { phase = .done } }
    }

    private func saveReward(xp: Int, coins: Int) {
        guard !rewardSaved, var u = userVM.user else { return }
        rewardSaved = true
        u.xp += xp
        u.ecilyCoins += coins
        u.level = max(1, u.xp / AppConstants.xpPerLevel + 1)
        Task { await userVM.saveUser(u) }
    }

    private func awardAndDismiss(xp: Int, coins: Int) {
        saveReward(xp: xp, coins: coins)
        dismiss()
    }
}

// MARK: - Coming-soon placeholder

private struct ComingSoonGameView: View {
    let game: ShopItem
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }
    private var bg: Color            { isDark ? EcilyDesign.Colors.darkBase : EcilyDesign.Colors.lightBase }
    private var textPrimary: Color   { EcilyDesign.Colors.adaptiveTextPrimary(colorScheme) }
    private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.50) }

    var body: some View {
        ZStack {
            bg.ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: game.icon)
                    .font(EcilyDesign.Fonts.display(48))
                    .foregroundColor(game.accent)
                Text(game.name)
                    .font(EcilyDesign.Fonts.display(28, weight: .black))
                    .foregroundColor(textPrimary)
                Text("Cooking this one up. Back soon.")
                    .font(EcilyDesign.Fonts.body(14))
                    .foregroundColor(textSecondary)
                Button("Done") { dismiss() }
                    .font(EcilyDesign.Fonts.body(15, weight: .semibold))
                    .foregroundColor(EcilyDesign.Colors.gold)
                    .buttonStyle(PressableButtonStyle())
                    .padding(.top, 12)
            }
        }
    }
}
