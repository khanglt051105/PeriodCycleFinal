//
//  ContentView.swift
//  AuraCycle
//
//  Created by Tấn Khang Lâm on 8/18/25.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @EnvironmentObject var authManager: AuthenticationManager

    var body: some View {
        ZStack {
            if authManager.userSession == nil {
                // If user is not logged in, show the authentication view
                AuthenticationView()
            } else if !hasCompletedOnboarding {
                // If user is logged in but hasn't onboarded, show onboarding
                OnboardingView(onComplete: {
                    hasCompletedOnboarding = true
                })
            } else {
                // If user is logged in and has onboarded, show the main app
                MainTabView()
            }
        }
    }
}
#Preview {
    ContentView()
}
