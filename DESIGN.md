# Ecily — Design System

## Color Strategy
**Restrained with Committed moments.** Warm neutral base tinted toward the user's accent. Single accent color carries all interactive weight (≤10% of surface normally, up to 40% on hero cards and atmospheric gradients).

### Palette

**Neutrals (dark mode)**
- Void (deepest bg): `#080808`
- Base: `#0C0C0C`
- Surface: `#141414`
- Card: `#1C1C1C`
- Border: `rgba(255,255,255,0.07)`

**Neutrals (light mode)**
- Base: `#FAFAF8` — warm off-white, never cold
- Surface: `#FFFFFF`
- Card: `#F5F4F0`
- Border: `#E8E6E0`

**Accent (default periwinkle)**
`#8B94D4` — soft periwinkle. User-selectable: sage `#5EA88A`, gold `#C9A96E`, rose `#C47B96`, peach `#D4956A`, lavender `#9E7EC4`

**World accents** (each world has its own color identity)
- Budget City: `#C9A96E` (warm gold)
- Wall Street: `#5EA88A` (sage mint)
- Tax Town: `#6B9BC4` (dusty blue)
- Credit City: `#C47B96` (rose mauve)
- First Job: `#D4956A` (warm peach)
- Crypto Zone: `#8B94D4` (soft periwinkle)
- Real Estate: `#A08F74` (warm terracotta)
- Money Mindset: `#9E7EC4` (soft lavender)

**Status**
- Success: `#5FA88A`
- Error: `#C46E6E`
- Warning: `#C4A06E`
- XP Blue: `#7B8FD4`
- Streak Fire: `#D4795A`

## Typography
System `.rounded` design for all body/display text. `.monospaced` for numbers, prices, tickers, codes.

- Display (hero numbers, names): SF Rounded, 42-46px bold, tracking -0.5
- Title (card headers): SF Rounded, 17-24px semibold/bold
- Body: SF Rounded, 13-15px regular/medium
- Label/caption: SF Rounded, 10-12px, tracking 0.5-2 for allcaps labels
- Numbers/prices: SF Mono, any size

**Key rules:**
- Allcaps monospaced labels (e.g. "TOTAL VALUE", "POSITIONS") use tracking 1.2-2.0
- Never more than 3 font sizes on one screen
- Body text is always adaptive (textPrimary/textSecondary) — never hardcoded .white

## Spacing
xs: 4, sm: 8, md: 16, lg: 24, xl: 32, xxl: 48
Section gaps: 28-40px. Card padding: 16-24px. Screen horizontal margin: 20-28px.
Vary padding for rhythm — uniform padding everywhere creates monotony.

## Corner Radius
- sm: 8 (chips, badges)
- md: 16 (cards, inputs)
- lg: 24 (hero cards)
- xl: 32 (sheets, modals)
- full: 999 (capsules, pills)

## Components

### Cards
Two types:
1. **Glass card** (HomeView, ProfileView hero): `rgba(white, 0.07)` dark / `rgba(white, 0.88)` light, accent-tinted shadow in light mode
2. **Terminal card** (TradingView): `#1A1A26` dark / `#FFFFFF` light, 1px border, subtle shadow in light mode

Never nest cards. Side-stripe accents are banned — use full borders, icon color, or background tints instead.

### Buttons
Primary CTA: Capsule, accent fill, accent shadow (color.opacity(0.45), radius 14, y 5)
Secondary: Ghost with accent border
Destructive: Error color text only (no fill background)
All buttons: `PressableButtonStyle` (scale 0.97, brightness -0.02 on press)

### Progress Bars
Height 2-8px. Track: `rgba(white/black, 0.07-0.10)`. Fill: world accent or user accent. Never animated width unless spring-driven.

### Tab Bar
Floating pill, ultra-thin material + surface overlay, per-tab accent color, matchedGeometryEffect sliding dot indicator.

## Motion
- Most interactions: `spring(response: 0.3-0.4, dampingFraction: 0.75-0.85)`
- List stagger: 0.04-0.07s per item delay
- Page entry: opacity + offset(y: 8-24) → identity
- Content transitions: `.numericText()` for prices/numbers
- No bounce (dampingFraction > 0.65 always)
- No layout property animation

## Atmospheric Background
Every full-screen view uses a diagonal gradient from top-leading: accent color fading to clear over ~80% of screen. This ties the screen to the user's accent theme without being loud.

Dark: accent.opacity(0.45-0.55) → accent.opacity(0.05) → .clear
Light: accent.opacity(0.22-0.30) → accent.opacity(0.02) → .clear

## Dark vs Light Philosophy
Dark mode is the default emotional register — teens use phones at night, in dim rooms. The terminal aesthetic of TradingView is intentionally dark-first. HomeView and ProfileView adapt gracefully to light. No surface is "broken" in either mode.

## AI-Slop Rules (specific to this project)
- No neon on dark backgrounds (all accents are muted/pastel, not electric)
- No gradient text (use solid accent color only)
- No emoji in UI (use SF Symbols exclusively)
- No center-aligned hero text on full-screen cards
- No identical card grids (world cards vary; they're horizontal scrolls or vertical lists with variance)
- No hero-metric template (big number + small label + gradient = banned)
- Finance + gold/navy = first-order category reflex — this app intentionally breaks that
