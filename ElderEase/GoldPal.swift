//  GoldPal.swift
//  GoldPal
//
//  Created by Shreyas Pabbathi on 11/29/25.
//

import SwiftUI
import FirebaseCore
import UIKit

// MARK: - AppDelegate for Firebase Setup
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        // Initialize API keys
        APIConfig.initialize()
        return true
    }
}

// MARK: - Main App
@main
struct GoldPalApp: App {
    // Register AppDelegate for Firebase
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    @StateObject private var themeManager = ThemeManager()

    var body: some Scene {
        WindowGroup {
            SplashParentView() // Your existing main view
                .environmentObject(themeManager)
        }
    }
}

