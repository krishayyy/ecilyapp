# Rive Integration Guide for Cily Mascot

This guide tells you exactly what to do once you're ready to upgrade from the
hand-built fallback mascot to a Rive vector animation.  Nothing breaks before
you do these steps — the codebase already compiles and runs with the existing
`CilyMascotView` as a fallback.

---

## Status before you start

`RiveCilyView.swift` uses `#if canImport(RiveRuntime)`.
- **RiveRuntime absent** (right now): renders `CilyMascotView` (unchanged).
- **RiveRuntime present**: renders the Rive state machine from `Cily.riv`.

The two manual steps below are the only things needed to flip to the live path.

---

## Step 1 — Add the RiveRuntime Swift Package in Xcode

1. Open `ecily.xcodeproj` in Xcode.
2. Menu: **File > Add Package Dependencies…**
3. Enter the URL:
   ```
   https://github.com/rive-app/rive-ios
   ```
4. Choose **Up to Next Major Version** starting from `6.0.0`
   (or pin to the latest stable release shown on GitHub).
5. When prompted, add the `RiveRuntime` library to the **ecily** app target.
6. Build once (`Cmd+B`) to verify RiveRuntime resolves.

That's all Xcode needs.  On the next build `#if canImport(RiveRuntime)` will
be true and `RiveCilyViewLive` will compile in.

---

## Step 2 — Create and add `Cily.riv`

### 2a. Asset contract the Rive designer must follow

The Rive file must expose exactly these names.  They are defined as constants
at the top of `RiveCilyView.swift` so any future rename is a single-line fix.

| Property | Required value |
|---|---|
| **Artboard name** | `Cily` |
| **State machine name** | `CilyStateMachine` |
| **Integer input: expression** | `ExpressionIndex` |
| **Integer input: outfit** | `OutfitIndex` |
| **Trigger input (optional blink)** | `Blink` |

#### ExpressionIndex values

| Integer | CilyExpression |
|---|---|
| `0` | `.happy` |
| `1` | `.hype` |
| `2` | `.thinking` |
| `3` | `.celebrating` |
| `4` | `.sleeping` |
| `5` | `.worried` |

#### OutfitIndex values

| Integer | CilyOutfit |
|---|---|
| `0` | `.none` (no accessory) |
| `1` | `.wallStreet` (top hat + tie) |
| `2` | `.realEstate` (hard hat) |
| `3` | `.moneyMindset` (graduation cap) |
| `4` | `.crypto` (neon hood) |
| `5` | `.firstJob` (name badge) |
| `6` | `.taxTown` (glasses) |
| `7` | `.creditCity` (pink crown) |
| `8` | `.budgetCity` (calculator prop) |

#### Recommended state machine structure

```
State machine: CilyStateMachine
  Inputs:
    ExpressionIndex  (Number/Integer)
    OutfitIndex      (Number/Integer)
    Blink            (Trigger, optional)

  States (one per expression value):
    Idle_Happy       — entry: ExpressionIndex == 0
    Idle_Hype        — entry: ExpressionIndex == 1
    Idle_Thinking    — entry: ExpressionIndex == 2
    Idle_Celebrating — entry: ExpressionIndex == 3
    Idle_Sleeping    — entry: ExpressionIndex == 4
    Idle_Worried     — entry: ExpressionIndex == 5

  Outfit layers: separate nested artboard or conditional layer group
  driven by OutfitIndex.
```

> **Tip**: The existing hand-built mascot in `CilyExpression.swift` is the
> visual reference — match its colours, proportions, and per-expression mouth/
> eye shapes exactly for a pixel-consistent transition.

### 2b. Export the .riv file

1. In the Rive editor, export as `.riv` (binary format, not JSON).
2. Name the file exactly: `Cily.riv`.

### 2c. Add the .riv file to the Xcode project

1. Drag `Cily.riv` into the Xcode project navigator, inside the `ecily/`
   source folder (same level as `RiveCilyView.swift`).
2. In the "Add to targets" sheet, tick the **ecily** app target.
3. Confirm the file appears in **Build Phases > Copy Bundle Resources**.

---

## Step 3 — Flip call sites

Search the project for `CilyMascotView(` and replace with `RiveCilyView(`.
The init signature is identical:

```swift
// Before
CilyMascotView(size: 120, expression: .happy, outfit: .wallStreet)

// After
RiveCilyView(size: 120, expression: .happy, outfit: .wallStreet)
```

`CilyExpression` and `CilyOutfit` are unchanged — no other updates needed.

---

## Step 4 — Verify the RiveRuntime API signatures

`RiveCilyView.swift` uses:

```swift
RiveViewModel(fileName:stateMachineName:)
rvm.setInput(_:value:)   // Double overload for Number inputs
rvm.triggerInput(_:)     // for Trigger inputs (Blink)
rvm.view()               // returns the renderable SwiftUI view
```

These have been stable since rive-ios 5.x.  After adding the package, build
once and check for any compiler errors in `RiveCilyViewLive` — the comments
in the file flag the exact lines to verify.

---

## Nothing breaks before these steps

`#if canImport(RiveRuntime)` evaluates to `false` when the package is absent,
so the `#else` branch (`CilyMascotView`) compiles and runs normally.
The two manual steps above are the only trigger for the upgrade.
