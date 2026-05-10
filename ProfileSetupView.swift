//
//  ProfileSetupView.swift
//  ecily
//
//  Shown when a user is authenticated but hasn't finished onboarding.
//  Reuses OnboardingFlowView starting at step 1 (skips the sign-in screen).

import SwiftUI

struct ProfileSetupView: View {
    var body: some View {
        // Always start at the welcome / sign-in screen.
        // SignInStep detects an already-signed-in user and shows a
        // "Welcome back, continue" button instead of Google/Apple sign-in.
        OnboardingFlowView(initialStep: 1)
    }
}
