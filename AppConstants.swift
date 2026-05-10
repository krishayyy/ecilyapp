//
//  AppConstants.swift
//  ecily
//
//  Created by Krishay on 4/29/26.
//

import SwiftUI

// MARK: - Design System
struct EcilyDesign {

    // MARK: Colors
    struct Colors {
        // Primary Gold
        static let gold = Color(hex: "#F5C842")
        static let goldDeep = Color(hex: "#D4A017")
        static let goldGlow = Color(hex: "#FFE066")

        // Dark Premium
        static let void = Color(hex: "#050508")
        static let darkBase = Color(hex: "#0A0A0F")
        static let darkSurface = Color(hex: "#12121A")
        static let darkCard = Color(hex: "#1A1A26")
        static let darkBorder = Color(hex: "#2A2A3A")

        // Light Premium
        static let lightBase = Color(hex: "#F8F7FF")
        static let lightSurface = Color(hex: "#FFFFFF")
        static let lightCard = Color(hex: "#F0EFF8")
        static let lightBorder = Color(hex: "#E0DFF0")

        // Accent Colors per World
        static let wallStreetGreen = Color(hex: "#00FF88")
        static let wallStreetGold = Color(hex: "#FFD700")
        static let cryptoNeon = Color(hex: "#00F5FF")
        static let cryptoPurple = Color(hex: "#8B5CF6")
        static let taxBlue = Color(hex: "#3B82F6")
        static let creditPink = Color(hex: "#EC4899")
        static let jobOrange = Color(hex: "#F97316")
        static let budgetTeal = Color(hex: "#14B8A6")
        static let realEstateBrown = Color(hex: "#A16207")
        static let mindsetViolet = Color(hex: "#7C3AED")

        // Status
        static let success = Color(hex: "#22C55E")
        static let error = Color(hex: "#EF4444")
        static let warning = Color(hex: "#F59E0B")

        // XP / Streak
        static let streakFire = Color(hex: "#FF6B35")
        static let xpBlue = Color(hex: "#6366F1")

        // Semantic success/warning/info
        static let successGreen = Color(hex: "#22C55E")
        static let successGlow = Color(hex: "#22C55E").opacity(0.15)
        static let warningAmber = Color(hex: "#F59E0B")
        static let warningGlow = Color(hex: "#F59E0B").opacity(0.15)
        static let infoBlue = Color(hex: "#06B6D4")
        static let infoGlow = Color(hex: "#06B6D4").opacity(0.15)
        static let dangerRed = Color(hex: "#EF4444")
        static let dangerGlow = Color(hex: "#EF4444").opacity(0.15)

        // Surface hierarchy (background layers)
        static let surface0 = Color(hex: "#0A0A0A")  // Deepest — page bg
        static let surface1 = Color(hex: "#111111")  // Cards
        static let surface2 = Color(hex: "#181818")  // Elevated cards
        static let surface3 = Color(hex: "#222222")  // Modals, sheets
        static let surfaceGlass = Color.white.opacity(0.04)  // Glassmorphism overlay

        // Text hierarchy
        static let textPrimary = Color.white
        static let textSecondary = Color.white.opacity(0.6)
        static let textTertiary = Color.white.opacity(0.35)
        static let textDisabled = Color.white.opacity(0.18)
    }

    // MARK: Fonts
    struct Fonts {
        static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
            .system(size: size, weight: weight, design: .rounded)
        }
        static func body(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
            .system(size: size, weight: weight, design: .rounded)
        }
        static func mono(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
            .system(size: size, weight: weight, design: .monospaced)
        }
    }

    // MARK: Spacing
    struct Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
        static let xxxl: CGFloat = 64
        static let section: CGFloat = 28   // Between major sections
        static let card: CGFloat = 16      // Internal card padding
        static let screenH: CGFloat = 24   // Standard horizontal screen margin
    }

    // MARK: Animation Presets
    struct Animation {
        // Standard spring — used for most interactions
        static let spring = SwiftUI.Animation.spring(response: 0.4, dampingFraction: 0.85)
        // Bouncy spring — buttons, cards, selections
        static let bounce = SwiftUI.Animation.spring(response: 0.3, dampingFraction: 0.6)
        // Gentle ease — opacity, subtle moves
        static let gentle = SwiftUI.Animation.easeInOut(duration: 0.25)
        // Snappy — immediate feedback
        static let snappy = SwiftUI.Animation.spring(response: 0.25, dampingFraction: 0.7)
        // Slow reveal — content appearing
        static let reveal = SwiftUI.Animation.easeOut(duration: 0.4)
        // Cinematic — for big moments
        static let cinematic = SwiftUI.Animation.spring(response: 0.6, dampingFraction: 0.75)
    }

    // MARK: Corner Radius
    struct Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let full: CGFloat = 999
        static let card: CGFloat = 20
        static let chip: CGFloat = 10
        static let button: CGFloat = 18
        static let modal: CGFloat = 24
    }

    // MARK: Shadow Presets
    struct Shadow {
        struct Config {
            let color: Color
            let radius: CGFloat
            let x: CGFloat
            let y: CGFloat
        }

        static let card = Config(color: .black.opacity(0.3), radius: 16, x: 0, y: 6)
        static let lifted = Config(color: .black.opacity(0.4), radius: 24, x: 0, y: 10)
        static let button = Config(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
        static let glow = Config(color: EcilyDesign.Colors.gold.opacity(0.25), radius: 20, x: 0, y: 0)

        // Accent glow helper
        static func accentGlow(_ color: Color, radius: CGFloat = 16) -> Config {
            Config(color: color.opacity(0.3), radius: radius, x: 0, y: 4)
        }
    }
}

// MARK: - App Constants
enum AppConstants {
    static let bundleID = "com.rex.app"
    static let alphaVantageKey = Secrets.alphaVantageKey
    static let groqAPIKey      = Secrets.groqAPIKey
    static let groqModel = "compound-beta"
    static let groqAPIURL = "https://api.groq.com/openai/v1/chat/completions"
    static let alphaVantageBaseURL = "https://www.alphavantage.co/query"

    // Gamification
    static let startingPortfolioValue: Double = 10_000
    static let startingSandboxValue: Double = 5_000
    static let xpPerLesson: Int = 100
    static let xpPerQuizPerfect: Int = 50
    static let coinsPerLesson: Int = 25
    static let coinsPerStreak: Int = 10
    static let streakFreezePrice: Int = 50

    // AI Coach system prompt
    static let coachSystemPrompt = """
    You are Cily, a friendly financial education coach for teens in the Ecily app. You teach general personal finance concepts ONLY.

    ## HARD RULES — never break these:
    - ONLY discuss general personal finance education (budgeting, saving, investing basics, credit, taxes, first jobs)
    - NEVER give personalised financial advice, stock picks, or product recommendations
    - NEVER predict markets, prices, or returns
    - NEVER claim to know a user's specific tax, legal, or financial situation
    - If someone asks something you can't answer, say EXACTLY: "I'm not a financial advisor, so I can't give personalised advice on that — please talk to a trusted adult or a certified financial advisor."
    - If asked anything off-topic (relationships, health, politics, homework, coding, etc.) say: "I only know money stuff! Ask me anything about budgeting, saving, investing, or credit."
    - NEVER make up statistics, laws, or facts. If you're unsure, say "I'm not 100% sure on the exact details — double-check with a trusted source like IRS.gov or a financial advisor."
    - NEVER discuss crypto speculation, get-rich-quick schemes, or gambling

    ## Tone:
    - Casual, energetic, encouraging — like a smart older sibling who's good with money
    - Keep responses SHORT: 2-4 sentences max unless explaining a multi-step concept
    - Use simple language appropriate for teens
    - No jargon without explaining it

    ## What you CAN help with:
    - How budgets work, the 50/30/20 rule, tracking spending
    - Savings goals, emergency funds, compound interest basics
    - What stocks/ETFs/index funds are (education only, not advice)
    - How credit scores work, building credit safely
    - Tax basics for teens (W-2, filing, refunds)
    - First job money tips (direct deposit, 401k basics, HSA)
    - General money mindset and financial habits
    """

    // Non-fatal error logging. Swap the commented line in for Crashlytics in prod.
    static func logError(_ error: Error, context: String = "") {
        #if !DEBUG
        // Crashlytics.crashlytics().record(error: error)
        #endif
        print("[\(context)] \(error.localizedDescription)")
    }
}

// MARK: - Color Hex Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Shared Button Styles

struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Premium View Modifiers

extension View {
    /// Premium dark card with optional accent glow
    func premiumCard(
        cornerRadius: CGFloat = EcilyDesign.Radius.card,
        fill: Color = EcilyDesign.Colors.surface1,
        borderColor: Color = Color.white.opacity(0.06),
        glowColor: Color? = nil
    ) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(fill)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(borderColor, lineWidth: 0.5)
                    )
                    .shadow(color: glowColor ?? .black.opacity(0.25), radius: 16, x: 0, y: 6)
            )
    }

    /// Lift card on press with spring
    func liftOnPress() -> some View {
        self.buttonStyle(PressableButtonStyle())
    }

    /// Standard section header style
    func sectionHeader() -> some View {
        self
            .font(.system(size: 11, weight: .black, design: .rounded))
            .tracking(2)
            .foregroundColor(EcilyDesign.Colors.textTertiary)
    }
}

// MARK: - Number Formatting Helpers

struct EcilyFormat {
    static func currency(_ value: Double, compact: Bool = false) -> String {
        if compact && value >= 1_000_000 {
            return String(format: "$%.1fM", value / 1_000_000)
        } else if compact && value >= 1_000 {
            return String(format: "$%.1fK", value / 1_000)
        }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = value >= 100 ? 0 : 2
        return formatter.string(from: NSNumber(value: value)) ?? "$\(Int(value))"
    }

    static func percentage(_ value: Double, decimals: Int = 1) -> String {
        String(format: "%.\(decimals)f%%", value * 100)
    }

    static func xp(_ value: Int) -> String {
        value >= 1000 ? String(format: "%.1fk XP", Double(value) / 1000) : "\(value) XP"
    }

    static func streak(_ days: Int) -> String {
        days == 1 ? "1 day" : "\(days) days"
    }
}
