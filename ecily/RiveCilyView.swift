// RiveCilyView.swift
// ecily
//
// Drop-in Rive-powered wrapper for the Cily mascot.
//
// COMPILE STATUS:
//   • RiveRuntime ABSENT  → compiles via #else, renders CilyMascotView (existing fallback).
//   • RiveRuntime PRESENT → compiles via #if, drives a Rive state machine.
//
// USAGE (call site):
//   // Before (existing):
//   CilyMascotView(size: 120, expression: .happy, outfit: .wallStreet)
//
//   // After (drop-in):
//   RiveCilyView(size: 120, expression: .happy, outfit: .wallStreet)
//
// The public initialiser signature is IDENTICAL to CilyMascotView.

import SwiftUI

// ---------------------------------------------------------------------------
// MARK: - Rive Asset Contract
//
// The .riv file MUST expose exactly these names for RiveCilyView to drive it.
// Share this section with the Rive designer.
// ---------------------------------------------------------------------------

/// Artboard name in Cily.riv
private let kRiveArtboard      = "Cily"

/// State machine name inside the artboard
private let kRiveStateMachine  = "CilyStateMachine"

/// Boolean / trigger input names per expression.
/// The state machine should have one boolean input named "Expression" set via
/// the integer constant below, OR individual trigger inputs listed here.
/// Either convention works — choose one with the designer and keep it consistent.
///
/// Recommended convention: a single Integer input "ExpressionIndex" whose
/// values map to CilyExpression cases as defined in kRiveExpressionIndex.
private let kRiveInputExpression   = "ExpressionIndex"   // Integer input
private let kRiveInputOutfit       = "OutfitIndex"        // Integer input
private let kRiveInputBlink        = "Blink"              // Trigger input (optional)

/// Integer values for ExpressionIndex — must match the Rive state machine's
/// integer comparison conditions exactly.
private enum RiveExpressionIndex {
    static let happy       = 0
    static let hype        = 1
    static let thinking    = 2
    static let celebrating = 3
    static let sleeping    = 4
    static let worried     = 5
}

/// Integer values for OutfitIndex
private enum RiveOutfitIndex {
    static let none         = 0
    static let wallStreet   = 1
    static let realEstate   = 2
    static let moneyMindset = 3
    static let crypto       = 4
    static let firstJob     = 5
    static let taxTown      = 6
    static let creditCity   = 7
    static let budgetCity   = 8
}

// ---------------------------------------------------------------------------
// MARK: - RiveCilyView  (public drop-in, mirrors CilyMascotView exactly)
// ---------------------------------------------------------------------------

/// A SwiftUI view that renders the Cily mascot.
///
/// When RiveRuntime is present the mascot is driven by a Rive state machine
/// (vector animation, expression changes, outfit overlays).  When it is absent
/// the view falls back to the existing hand-built `CilyMascotView`.
///
/// - Parameters:
///   - size:       Diameter of the mascot circle (same as `CilyMascotView`).
///   - expression: Current emotional state (`CilyExpression`).
///   - outfit:     World-specific accessory overlay (`CilyOutfit`, default `.none`).
struct RiveCilyView: View {

    let size: CGFloat
    let expression: CilyExpression
    var outfit: CilyOutfit

    init(size: CGFloat,
         expression: CilyExpression,
         outfit: CilyOutfit = .none) {
        self.size       = size
        self.expression = expression
        self.outfit     = outfit
    }

    var body: some View {
#if canImport(RiveRuntime)
        RiveCilyViewLive(size: size, expression: expression, outfit: outfit)
#else
        CilyMascotView(size: size, expression: expression, outfit: outfit)
#endif
    }
}

// ---------------------------------------------------------------------------
// MARK: - Live Rive implementation  (compiled only when RiveRuntime is present)
// ---------------------------------------------------------------------------

#if canImport(RiveRuntime)
import RiveRuntime

/// Internal view that owns and drives the RiveViewModel.
/// Kept private; callers always use `RiveCilyView`.
private struct RiveCilyViewLive: View {

    let size: CGFloat
    let expression: CilyExpression
    let outfit: CilyOutfit

    // RiveViewModel owns the Rive file + state machine lifetime.
    // StateObject is correct here: this view owns the VM.
    // NOTE: verify `RiveViewModel(fileName:stateMachineName:)` signature
    //       against the installed RiveRuntime version — the parameter labels
    //       have been stable since rive-ios 5.x but confirm before shipping.
    @StateObject private var rvm = RiveViewModel(
        fileName: "Cily",                   // "Cily.riv" added to bundle (no extension)
        stateMachineName: kRiveStateMachine
    )

    var body: some View {
        rvm.view()                           // Returns a UIViewRepresentable/SwiftUI view
            .frame(width: size, height: size * 1.5)
            .onAppear { applyState() }
            .onChange(of: expression) { _ in applyState() }
            .onChange(of: outfit)     { _ in applyState() }
    }

    // MARK: State machine helpers

    private func applyState() {
        setExpressionInput()
        setOutfitInput()
    }

    private func setExpressionInput() {
        let index: Int
        switch expression {
        case .happy:       index = RiveExpressionIndex.happy
        case .hype:        index = RiveExpressionIndex.hype
        case .thinking:    index = RiveExpressionIndex.thinking
        case .celebrating: index = RiveExpressionIndex.celebrating
        case .sleeping:    index = RiveExpressionIndex.sleeping
        case .worried:     index = RiveExpressionIndex.worried
        }
        // setInput(_:value:) — verify label form against RiveRuntime docs.
        // Alternatives seen in the SDK: setInput(_:value:) for Bool/Double,
        // triggerInput(_:) for triggers.  Integer inputs use Double overload.
        rvm.setInput(kRiveInputExpression, value: Double(index))
    }

    private func setOutfitInput() {
        let index: Int
        switch outfit {
        case .none:         index = RiveOutfitIndex.none
        case .wallStreet:   index = RiveOutfitIndex.wallStreet
        case .realEstate:   index = RiveOutfitIndex.realEstate
        case .moneyMindset: index = RiveOutfitIndex.moneyMindset
        case .crypto:       index = RiveOutfitIndex.crypto
        case .firstJob:     index = RiveOutfitIndex.firstJob
        case .taxTown:      index = RiveOutfitIndex.taxTown
        case .creditCity:   index = RiveOutfitIndex.creditCity
        case .budgetCity:   index = RiveOutfitIndex.budgetCity
        }
        rvm.setInput(kRiveInputOutfit, value: Double(index))
    }
}

#endif  // canImport(RiveRuntime)

// ---------------------------------------------------------------------------
// MARK: - Preview
// ---------------------------------------------------------------------------

#Preview("RiveCilyView – fallback") {
    VStack(spacing: 20) {
        ForEach([CilyExpression.happy, .hype, .thinking, .celebrating, .sleeping, .worried], id: \.self) { expr in
            RiveCilyView(size: 80, expression: expr)
        }
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("RiveCilyView – with outfit") {
    RiveCilyView(size: 120, expression: .celebrating, outfit: .wallStreet)
        .padding()
}
