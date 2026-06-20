//
//  HomeAtmosphere.swift
//  ecily
//
//  Thin compatibility wrapper. Home's backdrop is now the shared EcilyAtmosphere
//  engine (a real moving light source, MeshGradient drift on iOS 18+, time-of-
//  day key light, counter-fill, film vignette). This type preserves the old
//  public init (accent, isDark, optional hour) so any existing call sites keep
//  working while routing through the canonical atmosphere.
//
//  Prefer EcilyAtmosphere(accent:isDark:) directly on new full-screen views.
//

import SwiftUI

struct HomeAtmosphere: View {
    let accent: Color
    let isDark: Bool
    /// Injectable for previews/tests; defaults to the real clock. Forwarded to
    /// EcilyAtmosphere so the key light still warms at dawn and cools at night.
    var hour: Int = Calendar.current.component(.hour, from: Date())

    var body: some View {
        EcilyAtmosphere(accent: accent, isDark: isDark, hour: hour)
    }
}

#Preview("Home atmosphere, times of day") {
    VStack(spacing: 0) {
        HomeAtmosphere(accent: EcilyDesign.Colors.gold, isDark: true, hour: 8)
        HomeAtmosphere(accent: EcilyDesign.Colors.periwinkle, isDark: true, hour: 19)
    }
    .ignoresSafeArea()
}
