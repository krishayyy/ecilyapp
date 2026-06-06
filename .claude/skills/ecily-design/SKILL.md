---
name: "Ecily Design System"
description: "Unified frontend design skill for the Ecily iOS app. Combines impeccable craft methodology, Emil Kowalski motion engineering, and taste-skill design variance rules into one. Use when designing, redesigning, or auditing any Ecily SwiftUI view — HomeView, TradingView, ProfileView, LessonView, ShopView, AICoachView, OnboardingFlowView, or any new screen."
---

# Ecily Design System

Unified skill: impeccable craft + Emil design engineering + taste-skill rules, tuned for the Ecily SwiftUI iOS app.

---

## Step 0: Always Load Context First

Before any design work, run:

```bash
IMPECCABLE_CONTEXT_DIR=/Users/krishay/Desktop/ecily node /Users/krishay/.claude/skills/impeccable/scripts/load-context.mjs
```

This loads `PRODUCT.md` (strategy) and `DESIGN.md` (visual system) from the project root. Never design without them — they are the source of truth for every decision below.

---

## Step 1: Shape Before Code

For any redesign, present a **compact shape brief** first:

1. **Scene sentence** — one specific sentence: who is the user, what device, what time of day, what mood. If the sentence doesn't force a theme/tone answer, it's not specific enough.
2. **What's being built** — scope, components, no structural changes vs full redesign.
3. **Visual lane** — which surface type (glass card / terminal card), color strategy (restrained / committed), density.
4. **Known issues** — list specific violations from the current implementation.
5. **One question** — the single most important open decision.

End with: **"Confirm or override."** Never write code before the user confirms.

---

## Part A: Absolute Bans (Hard Rules — No Exceptions)

Encounter any of these in existing or new code: stop and rewrite.

### From Impeccable
- **Side-stripe borders.** Any `Rectangle().fill(color).frame(width: 2-4)` used as a left/right accent on a card or list item. Rewrite with full border overlay, background tint, or leading icon color.
- **Gradient text.** `.foregroundStyle(LinearGradient(...))` on `Text`. Use a single solid color, emphasis via weight or size.
- **Glassmorphism as default.** `.ultraThinMaterial` or blur cards used decoratively everywhere. One purposeful use is fine. Decorative repetition is not.
- **Hero-metric template.** Big number + small label + gradient accent as a standalone centerpiece. Banned.
- **Identical card grids.** Same frame, same structure, repeated endlessly. Every card must have at least one meaningful visual differentiator (size, state, surface color, density).
- **Modal as first thought.** `.sheet` and full-screen covers are for genuine task context switches. Not for confirmations, not for info display.
- **Emoji in UI.** Never. Use SF Symbols exclusively.

### From Taste-skill
- **No pure `#000000` black.** Use `EcilyDesign.Colors.void` (`#080808`) or `Color(hex: "#1A1A1A")`.
- **No neon outer glows.** No `shadow(color: color.opacity(0.8), radius: 20)` rings. Use inner borders or tinted shadows at low opacity.
- **No oversaturated accents.** All Ecily accents are muted/pastel (periwinkle `#8B94D4`, sage `#5EA88A`, gold `#C9A96E`). Never electric or neon.
- **No 3-equal-column card grids.** Use 2-column zig-zag, asymmetric horizontal scroll, or varied sizing.
- **No gradient text headers.**

### From Emil
- **Never animate from near-zero scale.** Minimum starting scale is `0.94`. Pair with `opacity: 0`.
- **Never use ease-in on UI elements.** It starts slow — the exact moment users are watching most closely. Always ease-out or spring.
- **Never animate layout properties.** No animating `frame`, `padding`, or `offset` in ways that trigger layout recalculation. Use `offset(y:)` + `opacity` only.

---

## Part B: Design Laws (Apply to Every Screen)

### Color
- **Strategy for Ecily: Restrained with Committed moments.** Warm neutral base. Single accent carries interactive weight. Hero cards and atmospheric gradients may go Committed (accent up to 40% of surface).
- **Atmospheric gradient** on every full-screen view: `accent.opacity(0.45–0.55)` → `0.05` → `.clear` in dark. `0.22–0.30` → `0.02` → `.clear` in light. Diagonal from `.topLeading` to `UnitPoint(x: 0.9, y: 0.75)`.
- **All text is adaptive.** `textPrimary = isDark ? .white : Color(hex: "#1A1A1A")`. `textSecondary = isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45)`. Never hardcode `.white` on text.

### Typography
- **SF Rounded** for all body, headline, label text.
- **SF Mono** (`.monospaced`) for all prices, numbers, tickers, XP counts, percentages.
- **Allcaps labels** (e.g. "PORTFOLIO", "CONTINUE", "NOW"): use `.tracking(1.2–2.2)` with `.black` or `.semibold` weight.
- **Hierarchy through scale + weight contrast** — minimum 1.25× ratio between steps.
- Maximum 3 font sizes on one screen.

### Layout
- **Vary spacing for rhythm.** Identical padding everywhere creates monotony.
- **Cards earn their keep.** Use them only when elevation communicates hierarchy. Floating text and dividers are often better.
- **Never nest cards.**
- Screen horizontal margins: `20–28pt`. Card internal padding: `16–24pt`. Section gaps: `28–40pt`.

### Surfaces
- **HomeView, ProfileView**: Glass card — `Color.white.opacity(0.07)` dark / `Color.white.opacity(0.88)` light, accent-tinted shadow in light mode.
- **TradingView**: Terminal card — `Color(hex: "#1A1A26")` dark / `.white` light, 1px border.
- **Corner radii**: chips/badges `8pt`, cards `16pt`, hero cards `24–26pt`, sheets `32pt`.

---

## Part C: Motion Rules (Emil)

### The Animation Decision — Ask Before Writing
1. **How often will the user see this?** 100+/day → no animation. Occasional → standard spring. First-time/rare → can delight.
2. **What is its purpose?** Spatial consistency, state indication, feedback, or preventing jarring changes. If "it looks cool" is the only answer, remove it.
3. **What easing?** Entering → ease-out (spring). On-screen movement → ease-in-out. Hover/color → ease. Constant → linear. Never ease-in.
4. **How fast?** Button press: 100–160ms. Popovers/tooltips: 125–200ms. Page entry: 300–450ms. Never exceed 300ms for standard UI elements.

### Spring Parameters for Ecily
```swift
// Standard interaction
.spring(response: 0.30–0.40, dampingFraction: 0.75–0.82)

// Page entry / hero reveals
.spring(response: 0.42–0.55, dampingFraction: 0.80–0.88)

// Progress bar fills (slow reveal on appear)
.spring(response: 0.75–0.85, dampingFraction: 0.88)

// NEVER: dampingFraction < 0.65 (produces bounce — banned)
```

### Entry Animations
```swift
// Cards, rows, sections entering on appear:
.opacity(appeared ? 1 : 0)
.offset(y: appeared ? 0 : 10)  // NOT 0.96 scale — use offset
.animation(.spring(response: 0.42, dampingFraction: 0.80).delay(Double(index) * 0.07), value: appeared)

// Stagger delays: 0.06–0.08s per item. Never > 0.10s.
```

### Press Feedback — Mandatory on Every Tappable Surface
```swift
// PressableButtonStyle handles this app-wide:
.buttonStyle(PressableButtonStyle())  // scale(0.97) + brightness(-0.02)

// Every Button, every tappable card, every row — no exceptions.
```

---

## Part D: SwiftUI-Specific Rules

### Adaptive Colors — Always Compute, Never Hardcode
```swift
private var isDark: Bool { colorScheme == .dark }
private var textPrimary: Color   { isDark ? .white : Color(hex: "#1A1A1A") }
private var textSecondary: Color { isDark ? .white.opacity(0.50) : Color(hex: "#1A1A1A").opacity(0.45) }
private var textTertiary: Color  { isDark ? .white.opacity(0.28) : Color(hex: "#1A1A1A").opacity(0.28) }
```

### World Cards — Must Vary
World cards in horizontal scroll are explicitly noted in DESIGN.md as requiring variance. Three required states with distinct visual treatment:
- **Active/current**: Accent-tinted card background (`world.accentColor.opacity(0.14–0.16)`), accent border, accent glow shadow.
- **Started/in-progress**: Standard glass card, progress bar visible, full icon opacity.
- **Not started**: Standard glass card, icon `opacity(0.50)`, text `opacity(0.55)`, no progress bar, overall card `opacity(0.60–0.65)`. No lock icon — no gating metaphor.

### Chart Rules (TradingView)
- Always `.chartYScale(domain: chartYMin...chartYMax)` — never let SwiftUI default to 0-based axis.
- `chartYMin = min(lo * 0.94, startingValue * 0.96)`, `chartYMax = max(hi * 1.06, startingValue * 1.04)`.
- Always `.clipped()` on the chart canvas frame to prevent area fill bleeding.
- Always `.clipShape(RoundedRectangle(...))` on chart cards.

### File Size
Keep every Swift file under 500 lines. Extract private structs to extensions or separate files when approaching the limit.

---

## Quick Reference: Ecily Design Tokens

```swift
// Accents
EcilyDesign.Colors.gold           // #C9A96E
EcilyDesign.Colors.wallStreetGreen // #5EA88A
EcilyDesign.Colors.xpBlue         // #7B8FD4
EcilyDesign.Colors.error          // #C46E6E
EcilyDesign.Colors.warning        // #C4A06E

// Surfaces (dark)
EcilyDesign.Colors.void           // #080808
EcilyDesign.Colors.darkBase       // #0C0C0C
EcilyDesign.Colors.darkSurface    // #141414
EcilyDesign.Colors.darkCard       // #1C1C1C

// Surfaces (light)
EcilyDesign.Colors.lightBase      // #FAFAF8

// Spacing
EcilyDesign.Spacing.xs  // 4
EcilyDesign.Spacing.sm  // 8
EcilyDesign.Spacing.md  // 16
EcilyDesign.Spacing.lg  // 24
EcilyDesign.Spacing.xl  // 32

// Radii
EcilyDesign.Radius.sm   // 8
EcilyDesign.Radius.md   // 16
EcilyDesign.Radius.lg   // 24
EcilyDesign.Radius.full // 999
```

---

## Part F: iOS HIG Compliance (Device Safety Rules)

These are mechanical rules — not taste decisions. Violating them causes real bugs on device or App Store rejection.

### Safe Areas & Layout
- **Never hardcode top/bottom insets.** Always use `.safeAreaInset` or `safeAreaPadding`. Content behind the Dynamic Island or home indicator is untappable.
- **Tab bar height is 83pt on iPhone 14+ (home-indicator devices), 49pt on older.** Never position floating elements at `y: UIScreen.main.bounds.height - 88` — use `.safeAreaInset(edge: .bottom)` instead. Ecily already does this correctly — don't regress.
- **Dynamic Island clearance:** Top safe area is 59pt on iPhone 14 Pro/15/16. Any custom status bar or header must respect `.safeAreaInset(edges: .top)`.
- **Landscape support:** Ecily is portrait-locked — no action needed, but never remove `UIInterfaceOrientationMask` from Info.plist.

### Touch Targets
- **Minimum tap target: 44×44pt.** This applies to every tappable element — icon buttons, chips, row items, close buttons. If a visual element is smaller (e.g., 30pt icon), wrap it in a `.frame(width: 44, height: 44)` with `.contentShape(Rectangle())`.
- **Minimum spacing between adjacent targets: 8pt.** Stack of chips in a `HStack` must have at least `spacing: 8`.

### Sheets & Modals
- **Sheet corner radius is 32pt** — already in Part B. Don't use values below 28pt; they look wrong against the system chrome.
- **Use `.presentationDetents([.medium, .large])` on sheets** where partial display is appropriate (confirmations, quick-actions). Full `.large` for task-context switches only.
- **`.presentationDragIndicator(.visible)`** on every sheet — system convention, users expect the pill.
- **Never block the first `.medium` detent** with content that overflows — test at both heights.

### Typography & Accessibility
- **Minimum body text: 13pt.** Labels, timestamps, and captions are exempt down to 10pt if using `.monospaced` (data display).
- **Support Dynamic Type on primary text.** Use `EcilyDesign.Fonts.body(_:)` — if it wraps `.system(size:design:)` without `relativeTo:`, add it: `.font(.system(size: base, weight: w, design: .rounded).leading(.standard))` + `.dynamicTypeSize(.xSmall ... .xxxLarge)`.
- **Never clip text with `.lineLimit(1)` on user-generated content** (names, lesson titles). Use `.lineLimit(2)` minimum, or `.truncationMode(.tail)`.

### Scroll & List
- **`LazyVStack` inside `ScrollView` must have `.padding(.bottom, X)` ≥ the tab bar height** so the last item is not obscured. Ecily uses `.padding(.bottom, 88)` — keep it.
- **`ScrollView` with a keyboard-visible input:** wrap in `.ignoresSafeArea(.keyboard, edges: .bottom)` or let the `safeAreaInset` handle it — never hardcode a `.padding(.bottom, keyboardHeight)` offset.

### Performance (Device-Specific)
- **Avoid `UIScreen.main.bounds`** — deprecated on multi-window. Use `GeometryReader` or the environment's `\.horizontalSizeClass`.
- **`@State` arrays driving `ForEach` must use stable IDs.** Never `ForEach(array.indices, id: \.self)` on mutable arrays — causes identity bugs on insert/remove.
- **`LazyVStack` is correct for message lists and world grids.** Never swap to `VStack` — it renders all children immediately.

---

## Part G: Reference Benchmarks (Duolingo + Robinhood)

Before shipping any screen, hold it up against these reference bars. These are pass/fail checks, not aspirational goals.

### Duolingo Benchmark (applies to: HomeView, LessonView, OnboardingFlowView)

Duolingo is the direct category reference for Ecily's learning surfaces. A screen passes if it matches or exceeds these bars:

| Check | Duolingo Standard | Pass Condition |
|---|---|---|
| **Mascot presence** | Owl appears on streak, level-up, empty state, error | Cily appears in AICoachView empty state and celebration moments — not on every screen |
| **XP / streak visibility** | Streak and XP always visible in header | HomeView header shows both — never remove them for "clean" redesigns |
| **Progress bar immediacy** | Bar fills on screen entry, spring animation, <500ms | Every world card progress bar animates on `.onAppear` |
| **World/unit differentiation** | Each world has a distinct accent, not just a different number | World cards use `world.accentColor` throughout — never default to app-wide gold on all cards |
| **Celebration moments** | Level-up, streak milestone, lesson complete have a distinct visual moment | These screens must not be a plain text confirmation — minimum: accent burst, mascot, sound |
| **Empty state quality** | Empty states are inviting, not just "nothing here" | AICoachView emptyState already passes; any new empty state must match this standard |
| **Button hierarchy** | One primary CTA per screen, clearly dominant | Never two gold-filled buttons on one screen |

**Duolingo AI-tell failure modes** (things Duolingo would never do that AI generates):
- Generic "Great job!" toast with no animation
- Progress bar that resets to 0 on re-entry instead of remembering state
- Identical card layout for both "completed" and "locked" worlds
- A "Start" button that leads to the exact same screen as "Continue"

---

### Robinhood Benchmark (applies to: TradingView, portfolio charts, price displays)

Robinhood is the direct category reference for Ecily's trading surfaces. A screen passes if it matches or exceeds these bars:

| Check | Robinhood Standard | Pass Condition |
|---|---|---|
| **Dollar value primary** | Portfolio value shown as `$X,XXX.XX` — always the biggest number on screen | Chart header primary text is always the dollar value, not the % change |
| **P&L color immediacy** | Green/red is applied to the change number within 1 render cycle | `isUp` drives `lineColor` synchronously — no flash of wrong color |
| **Chart domain includes start** | Y-axis always includes the starting value — user can see the full journey | `chartYMin`/`chartYMax` always span `startingPortfolioValue` — already fixed, don't regress |
| **Range selector is sticky** | Selected range persists across tab switches | `selectedRange` in `TradingView` persists via `@State` — confirm it survives tab nav |
| **Price format** | `$X,XXX.XX` — always 2 decimal places, comma separator | `EcilyFormat.currency()` handles this — never use raw `String(format: "%.2f", value)` |
| **Scrubbing feels physical** | Dragging on chart gives instant, lag-free value update | `DragGesture` inside chart overlay updates state synchronously — no `DispatchQueue.main.async` delay |
| **Empty holdings state** | Clear CTA to start investing — not just a blank portfolio | `emptyHoldings` view must have a button leading directly to DiscoverTab |

**Robinhood AI-tell failure modes**:
- Y-axis that starts at 0, making a $200 swing look like a 100% drop
- Chart that shows the stock price instead of the portfolio value
- "Up 2.3%" as the only metric — no dollar amount shown
- Dark terminal cards that look broken in light mode

---

## Part E: The Quality Bar

Before calling any design done, pass all three checks:

**1. Impeccable product slop test**
Would a user fluent in Linear, Robinhood, or Duolingo sit down and trust this screen, or pause at something subtly off? If they'd pause — find it and fix it.

**2. Taste-skill AI tell check**
- No emoji, no gradient text, no neon, no pure black, no 3-equal-column grid, no generic "hero number + label" template.
- Is the layout asymmetric enough? `DESIGN_VARIANCE: 8` means avoid centered, symmetric compositions.

**3. Emil motion audit**
- Every animation has a stated purpose.
- No `dampingFraction < 0.65`.
- No starting scales below `0.94`.
- Every card and button has `PressableButtonStyle`.
- Stagger delays between `0.06–0.08s`.

---

## Source Skills

This skill distills:
- `impeccable` — craft methodology, absolute bans, shape flow, product register
- `taste-skill` — design variance 8, motion intensity 6, visual density 4, AI tell detection
- `emil-design-eng` — spring physics, animation decision framework, press feedback, performance rules
- iOS HIG — safe area rules, touch targets, sheet conventions, Dynamic Island clearance
- Duolingo + Robinhood — category reference benchmarks for learning and trading surfaces

For deep reference on any individual skill, invoke it directly.
