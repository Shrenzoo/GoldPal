//
//  MainTabView.swift
//  ElderEase
//
//  Created by Shreyas Pabbathi on 11/30/25.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            
            // Home Tab (Tag 0)
            NavigationStack {
                HomeScreen()
            }
            .tabItem {
                Image(systemName: "house.fill") // iOS-style home
                Text("Home")
            }
            .tag(0)
            
            // Chat Tab (Tag 1)
            NavigationStack {
                ChatView()
            }
            .tabItem {
                Image(systemName: "bubble.left.and.bubble.right.fill") // iOS-style chat
                Text("Chat")
            }
            .tag(1)
            
            // Journal History Tab (Tag 2)
            NavigationStack {
                JournalHistoryView()
            }
            .tabItem {
                Image(systemName: "book.fill") // Journal/Book symbol
                Text("Journal")
            }
            .tag(2)
            
            // Past Scans Tab (Tag 3)
            NavigationStack {
                PastScansView() // The newly designed list view
            }
            .tabItem {
                Image(systemName: "doc.text.viewfinder") // Scanning/History symbol
                Text("Scans")
            }
            // Calendar Tab (Tag 5)
            NavigationStack {
                CalendarView()
            }
            .tabItem {
                Image(systemName: "calendar")
                Text("Cal")
            }
            .tag(5)
        }
        .accentColor(.white) // Active tab color matches your B/W theme
    }
}
