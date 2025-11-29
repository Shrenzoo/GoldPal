//
//  SplashParentView.swift
//  ElderEase
//
//  Created by Shreyas Pabbathi on 12/3/25.
//

import SwiftUI

struct SplashParentView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @AppStorage("isAuthenticated") private var isAuthenticated: Bool = false
    @State private var showMainView = false

    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                IntroAnimationView()
            } else if !isAuthenticated {
                // Show the new polished login screen until authenticated
                LoginView {
                    withAnimation {
                        isAuthenticated = true
                    }
                }
            } else if showMainView {
                MainTabView()
            } else {
                SplashScreen()
                    .onAppear {
                        // Delay must match your SplashScreen animation timing
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            withAnimation {
                                showMainView = true
                            }
                        }
                    }
            }
        }
    }
}

#Preview {
    SplashParentView()
}
