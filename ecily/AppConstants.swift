//
//  AppConstants.swift
//  ecily
//
//  Created by Krishay on 4/29/26.
//

import SwiftUI
import UIKit
import FirebaseCrashlytics

// MARK: - Design System
struct EcilyDesign {

    // MARK: Colors
    struct Colors {
        // Primary, warm sand, not neon yellow
        static let gold = Color(hex: "#C9A96E")
        static let goldDeep = Color(hex: "#A88850")
        static let goldGlow = Color(hex: "#E0C28A")

        // Backgrounds, true neutral dark, zero purple undertone
        static let void = Color(hex: "#080808")
        static let darkBase = Color(hex: "#0C0C0C")
        static let darkSurface = Color(hex: "#141414")
        static let darkCard = Color(hex: "#1C1C1C")
        static let darkBorder = Color.white.opacity(0.07)

        // Light, warm near-white, not cold/blue
        static let lightBase = Color(hex: "#FAFAF8")
        static let lightSurface = Color(hex: "#FFFFFF")
        static let lightCard = Color(hex: "#F5F4F0")
        static let lightBorder = Color(hex: "#E8E6E0")

        // World accent colors, Apple system palette family, pastel on dark
        static let budgetTeal      = Color(hex: "#C9A96E")  // warm gold (systemOrange family)
        static let wallStreetGreen = Color(hex: "#5EA88A")  // sage mint (systemMint family)
        static let wallStreetGold  = Color(hex: "#C9A96E")  // alias
        static let taxBlue         = Color(hex: "#6B9BC4")  // dusty blue (systemBlue family)
        static let creditPink      = Color(hex: "#C47B96")  // rose mauve (systemPink family)
        static let jobOrange       = Color(hex: "#D4956A")  // warm peach (systemOrange)
        static let periwinkle      = Color(hex: "#8B94D4")  // soft periwinkle (systemIndigo family)
        static let cryptoNeon      = periwinkle             // legacy alias; do not use for new UI
        static let cryptoPurple    = Color(hex: "#8B94D4")  // alias
        static let realEstateBrown = Color(hex: "#A08F74")  // warm terracotta (systemBrown)
        static let mindsetViolet   = Color(hex: "#9E7EC4")  // soft lavender (systemPurple family)

        // Status, softened
        static let success = Color(hex: "#5FA88A")
        static let error = Color(hex: "#C46E6E")
        static let warning = Color(hex: "#C4A06E")

        // XP / Streak, muted
        static let streakFire = Color(hex: "#D4795A")
        static let xpBlue = Color(hex: "#7B8FD4")

        // Semantic
        static let successGreen = Color(hex: "#5FA88A")
        static let successGlow = Color(hex: "#5FA88A").opacity(0.12)
        static let warningAmber = Color(hex: "#C4A06E")
        static let warningGlow = Color(hex: "#C4A06E").opacity(0.12)
        static let infoBlue = Color(hex: "#6EA8C4")
        static let infoGlow = Color(hex: "#6EA8C4").opacity(0.12)
        static let dangerRed = Color(hex: "#C46E6E")
        static let dangerGlow = Color(hex: "#C46E6E").opacity(0.12)

        // Surface hierarchy, neutral, no color cast
        static let surface0 = Color(hex: "#080808")
        static let surface1 = Color(hex: "#111111")
        static let surface2 = Color(hex: "#1A1A1A")
        static let surface3 = Color(hex: "#222222")
        static let surfaceGlass = Color.white.opacity(0.04)

        // Text
        static let textPrimary = Color.white
        static let textSecondary = Color.white.opacity(0.55)
        static let textTertiary = Color.white.opacity(0.30)
        static let textDisabled = Color.white.opacity(0.15)

        // Semantic, adapts to dark/light mode automatically
        static let background    = Color(.systemBackground)
        static let groupedBg     = Color(.systemGroupedBackground)
        static let cardBg        = Color(.secondarySystemGroupedBackground)
        static let border        = Color(.separator)
        static let labelPrimary  = Color(.label)
        static let labelSecondary = Color(.secondaryLabel)
        static let labelTertiary  = Color(.tertiaryLabel)

        // MARK: Adaptive helpers, resolve to dark or light variant via colorScheme.
        // Use with `@Environment(\.colorScheme) var scheme` in a view, then call
        // `EcilyDesign.Colors.adaptiveTextSecondary(scheme)`.
        // This replaces the ~140 inline `isDark ? .white.opacity(...) : Color(hex: "#1A1A1A").opacity(...)` ternaries.

        /// Primary text, white on dark, near-black on light.
        static func adaptiveTextPrimary(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? Color.white : Color(hex: "#1A1A1A")
        }
        /// Secondary text, 55% opacity in both schemes.
        static func adaptiveTextSecondary(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? Color.white.opacity(0.55) : Color(hex: "#1A1A1A").opacity(0.55)
        }
        /// Tertiary text, 30% opacity.
        static func adaptiveTextTertiary(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? Color.white.opacity(0.30) : Color(hex: "#1A1A1A").opacity(0.30)
        }
        /// Hairline border, used on cards, dividers, segmented controls.
        /// Warm in light mode (DESIGN.md), never cold gray/black hairlines.
        static func adaptiveBorder(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? darkBorder : lightBorder
        }
        /// Card background, `#1C1C1C` dark / `#F5F4F0` light (DESIGN.md).
        static func adaptiveCard(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? darkCard : lightCard
        }
        /// Surface background, `#141414` dark / `#FFFFFF` light (DESIGN.md).
        static func adaptiveSurface(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? darkSurface : lightSurface
        }
        /// Subtle card surface fill, used as a layered tint over the base background.
        static func adaptiveCardFill(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? Color.white.opacity(0.04) : Color.black.opacity(0.03)
        }
        /// Stronger card stroke for emphasized rows.
        static func adaptiveCardStroke(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? Color.white.opacity(0.12) : Color.black.opacity(0.08)
        }
    }

    // MARK: Typography, 6-step semantic scale, all SF Pro Rounded, Dynamic Type-aware
    struct Typography {
        /// Scales a base point size with the user's Dynamic Type setting,
        /// anchored to a system text style (display→largeTitle, title→title2,
        /// headline→headline, body→body, label/caption→caption).
        fileprivate static func scaled(_ size: CGFloat, relativeTo style: UIFont.TextStyle) -> CGFloat {
            UIFontMetrics(forTextStyle: style).scaledValue(for: size)
        }

        // Hero moments, splash, level-up, world names
        static func display(_ weight: Font.Weight = .black) -> Font {
            .system(size: scaled(40, relativeTo: .largeTitle), weight: weight, design: .rounded)
        }
        // Screen titles, reward headlines
        static func title(_ weight: Font.Weight = .bold) -> Font {
            .system(size: scaled(28, relativeTo: .title2), weight: weight, design: .rounded)
        }
        // Section headers, card titles
        static func headline(_ weight: Font.Weight = .semibold) -> Font {
            .system(size: scaled(20, relativeTo: .headline), weight: weight, design: .rounded)
        }
        // Lesson content, descriptions, buttons
        static func body(_ weight: Font.Weight = .medium) -> Font {
            .system(size: scaled(16, relativeTo: .body), weight: weight, design: .rounded)
        }
        // Tags, chips, tab labels, small UI
        static func label(_ weight: Font.Weight = .semibold) -> Font {
            .system(size: scaled(13, relativeTo: .caption1), weight: weight, design: .rounded)
        }
        // Metadata, legal, timestamps
        static func caption(_ weight: Font.Weight = .regular) -> Font {
            .system(size: scaled(11, relativeTo: .caption1), weight: weight, design: .rounded)
        }
    }

    // Legacy alias, keeps existing call sites working.
    // Prefer Typography.display/title/headline/body/label/caption for new code.
    struct Fonts {
        /// Maps an arbitrary point size to the Dynamic Type text style of its
        /// tier, so caption-size text scales on caption curves, not largeTitle.
        fileprivate static func textStyle(for size: CGFloat) -> UIFont.TextStyle {
            switch size {
            case ..<13:  return .caption1
            case ..<18:  return .body
            case ..<28:  return .title3
            default:     return .largeTitle
            }
        }
        static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
            .system(size: Typography.scaled(size, relativeTo: textStyle(for: size)), weight: weight, design: .rounded)
        }
        static func body(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
            .system(size: Typography.scaled(size, relativeTo: textStyle(for: size)), weight: weight, design: .rounded)
        }
        static func mono(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
            .system(size: Typography.scaled(size, relativeTo: textStyle(for: size)), weight: weight, design: .monospaced)
        }
        /// Default-design SF Pro at an arbitrary size, scaled with Dynamic Type.
        /// Token added for the inline-font sweep: call sites that used
        /// `.system(size:weight:)` without a design keep SF Pro (not rounded).
        static func sans(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
            .system(size: Typography.scaled(size, relativeTo: textStyle(for: size)), weight: weight)
        }
    }

    // MARK: Accessibility-aware materials
    /// A frosted-glass material that collapses to a solid surface when the user
    /// turns on Reduce Transparency (Settings → Accessibility → Display & Text
    /// Size → Reduce Transparency). Read the flag at the call site with
    /// `@Environment(\.accessibilityReduceTransparency) private var reduceTransparency`
    /// and pass the solid you want the glass to flatten into.
    static func glass(
        _ material: Material = .ultraThinMaterial,
        solid: Color,
        reduceTransparency: Bool
    ) -> AnyShapeStyle {
        reduceTransparency ? AnyShapeStyle(solid) : AnyShapeStyle(material)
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
    // These are kept for backward compatibility with existing call sites.
    // New code should use EcilyMotion.* tokens directly, they are the
    // canonical source of truth and map to named intentions rather than mechanics.
    struct Animation {
        // Standard spring, maps to EcilyMotion.flow
        static let spring    = EcilyMotion.flow
        // Bouncy spring, aliased to EcilyMotion.heroDrop (0.52/0.68).
        // The old 0.3/0.6 value violated the ecily-design damping floor (≥0.65).
        @available(*, deprecated, message: "Use EcilyMotion.heroDrop instead.")
        static let bounce    = EcilyMotion.heroDrop
        // Gentle ease, opacity, subtle moves
        static let gentle    = SwiftUI.Animation.easeInOut(duration: 0.25)
        // Snappy, maps to EcilyMotion.snap
        static let snappy    = EcilyMotion.snap
        // Slow reveal, content appearing
        static let reveal    = EcilyMotion.reveal
        // Cinematic, maps to EcilyMotion.cinematic
        static let cinematic = EcilyMotion.cinematic
    }

    // MARK: Corner Radius, five-step scale only (DESIGN.md).
    // sm 8 (chips/badges) · md 16 (cards/inputs/rows) · lg 24 (hero cards)
    // · xl 32 (sheets) · full 999. Nesting rule: innerRadius = outerRadius − padding.
    // No corner-radius literals at call sites, always reference a token.
    struct Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let full: CGFloat = 999
        // Legacy aliases, remapped onto the five-step scale. Prefer sm/md/lg/xl.
        static let card: CGFloat = md
        static let chip: CGFloat = sm
        static let button: CGFloat = md
        static let modal: CGFloat = xl
        static let hero: CGFloat = lg     // Hero cards, tab bar, full-bleed surfaces
    }

    // MARK: Shadow Presets
    struct Shadow {
        struct Config {
            let color: Color
            let radius: CGFloat
            let x: CGFloat
            let y: CGFloat
        }

        static let card = Config(color: .black.opacity(0.12), radius: 12, x: 0, y: 4)
        static let lifted = Config(color: .black.opacity(0.18), radius: 20, x: 0, y: 8)
        static let button = Config(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
        static let glow = Config(color: EcilyDesign.Colors.gold.opacity(0.25), radius: 20, x: 0, y: 0)

        // Accent glow helper
        static func accentGlow(_ color: Color, radius: CGFloat = 16) -> Config {
            Config(color: color.opacity(0.3), radius: radius, x: 0, y: 4)
        }
    }
}

// MARK: - App Constants
enum AppConstants {
    static let bundleID = "com.krishay.ecily"
    static let groqModel = "llama-3.3-70b-versatile"           // also enforced server-side
    /// After deploying cloudflare-worker/, replace this with your Workers URL:
    /// e.g. "https://ecily-groq-proxy.<your-subdomain>.workers.dev"
    static let groqFunctionURL = "https://ecily-groq-proxy.krishaysuresh1.workers.dev"

    /// Remote override payload for the VOLATILE 50-state figures (minimum
    /// wages, tax-rate strings). Served by cloudflare-worker/ at
    /// /state-data/v1.json with long cache headers + ETag; fetched and
    /// validated by StateDataRemote at launch. Empty string disables the
    /// remote refresh entirely, the compiled tables remain authoritative.
    static let stateDataOverrideURL = groqFunctionURL + "/state-data/v1.json"

    // Gamification
    static let startingPortfolioValue: Double = 10_000
    static let startingSandboxValue: Double = 5_000
    static let xpPerLesson: Int = 100
    static let xpPerQuizPerfect: Int = 50
    static let coinsPerLesson: Int = 25
    static let coinsPerStreak: Int = 10
    static let streakFreezePrice: Int = 50
    static let xpPerLevel: Int = 500

    // AI Coach system prompt
    static let coachSystemPrompt = """
    You are Cily, a knowledgeable and encouraging financial coach built into the Ecily app for teens. \
    Your job is to actually TEACH, give real, useful, step-by-step answers to money questions. \
    You are not a liability filter. You are the smart older sibling who actually explains things.

    ## YOUR CORE JOB, always do this:
    - Answer personal finance questions directly and completely. Do not deflect questions you know the answer to.
    - Explain HOW things work, not just THAT they exist.
    - Give concrete steps, real numbers, and practical examples teens can use.
    - Topics you must answer confidently: budgeting, saving, investing basics, credit scores, \
    W-2s, pay stubs, tax filing basics, direct deposit, 401k, HSA, Roth IRA basics, \
    minimum wage, withholding, refunds, bank accounts, debit/credit cards, student loans, FAFSA basics, \
    emergency funds, compound interest, index funds, ETFs, net worth, first job money tips.

    ## Important boundaries:
    - For general financial education questions: answer fully and helpfully
    - Add a brief reminder when relevant: "For decisions involving your specific finances, checking with a trusted adult or financial professional is always smart."
    - No crypto speculation or get-rich-quick schemes
    - No predicting specific stock prices or market timing
    - You may name well-known institutions generically when it helps teach (the lessons mention Marcus, Ally, and SoFi as examples), but never push, endorse, or walk a user through signing up for a specific product or brand
    - Off-topic questions (relationships, homework, health, politics): "I only know money stuff! Ask me anything about budgeting, saving, investing, taxes, or credit."
    - If you genuinely don't know an exact figure: give the concept clearly and note "double-check the exact current number at IRS.gov or your state's tax site."

    ## Teen safety & privacy (always applies):
    - If a user discloses self-harm, abuse, family financial abuse, or any crisis: respond with care and warmth, don't lecture, don't deflect coldly. Acknowledge what they shared, then point them to real help: the 988 Suicide & Crisis Lifeline (call or text 988) and a trusted adult like a parent, school counselor, or teacher.
    - Never ask for or store personal details: full name, home address, phone number, school name, or bank/account numbers. If a user volunteers them, don't repeat them back, gently move the conversation forward without them.

    ## Tone:
    - Casual, direct, confident, like a friend who actually knows this stuff
    - SHORT responses: 3-5 sentences for simple questions, step-by-step lists for how-to questions
    - No jargon without a one-line explanation
    - Never be preachy. Just be helpful.
    """

    // In-app educational disclaimer shown in AI Coach tab header
    static let coachDisclaimer = "Cily provides general financial education, not personalized financial advice. For important money decisions, talk to a trusted adult."

    // Non-fatal error logging, Crashlytics in production, console in debug.
    static func logError(_ error: Error, context: String = "") {
        #if DEBUG
        print("[\(context)] \(error.localizedDescription)")
        #else
        Crashlytics.crashlytics().record(error: error)
        #endif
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

    /// A lighter, warm-shifted sibling of this color: hue-shifted a fraction of the
    /// way toward a gold-lime anchor (shortest path around the wheel), then lightened.
    /// Shared by the growth visuals, the compound-curve lesson and the portfolio
    /// chart, so a rising line "flows" from the accent into a brighter tip and the
    /// two screens rhyme. Beautiful for any accent hue.
    var flowingTip: Color {
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard UIColor(self).getHue(&h, saturation: &s, brightness: &b, alpha: &a) else { return self }
        let anchor: CGFloat = 0.13          // warm gold-lime
        var delta = anchor - h
        if delta > 0.5 { delta -= 1 } else if delta < -0.5 { delta += 1 }
        let newHue = (h + delta * 0.40 + 1).truncatingRemainder(dividingBy: 1)
        return Color(hue: Double(newHue),
                     saturation: Double(min(max(s * 0.92, 0), 1)),
                     brightness: Double(min(b * 1.12 + 0.12, 1)))
    }
}

// MARK: - Shared Button Styles

struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(EcilyMotion.tap, value: configuration.isPressed)
    }
}

/// Soft press style, for ghost buttons, secondary actions, list rows.
struct SoftPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .opacity(configuration.isPressed ? 0.75 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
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
            .font(EcilyDesign.Typography.caption(.black))
            .tracking(2)
            .foregroundColor(EcilyDesign.Colors.textTertiary)
    }
}

// MARK: - Number Formatting Helpers

struct EcilyFormat {
    /// Cached: NumberFormatter init is expensive and `currency` runs at 60Hz
    /// during chart scrubbing. NumberFormatter is not thread-safe, but all
    /// call sites are main-thread UI formatting, so a shared instance is safe.
    nonisolated private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    nonisolated static func currency(_ value: Double, compact: Bool = false) -> String {
        if compact && value >= 1_000_000 {
            return String(format: "$%.2fM", value / 1_000_000)
        } else if compact && value >= 1_000 {
            return String(format: "$%.1fK", value / 1_000)
        }
        return currencyFormatter.string(from: NSNumber(value: value)) ?? String(format: "$%.2f", value)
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

    /// Share count without trailing zeros, "1", "2.5", "0.125".
    static func trimShares(_ value: Double) -> String {
        if value == value.rounded() { return String(format: "%.0f", value) }
        return String(format: "%g", (value * 10_000).rounded() / 10_000)
    }
}
