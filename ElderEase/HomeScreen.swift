//
//  HomeScreen.swift
//  ElderEase
//
//  Created by Shreyas Pabbathi on 11/29/25.
//
import SwiftUI
import PhotosUI
import AVFoundation
import UIKit

struct HomeScreen: View {
    // --- Colors ---
    let primaryDark = Color.black
    let buttonBackgroundColor = Color(white: 0.85)   // light gray buttons
    let borderColor = Color(white: 0.4)
    let cornerRadius: CGFloat = 18

    // MARK: - Logo
    func CameraLogo() -> some View {
        let logoSize: CGFloat = 120
        return Image("download")  // Only use the name, no .png extension
            .resizable()
            .scaledToFit()
            .frame(width: logoSize, height: logoSize)
            .padding(.top, 50)
    }

    // MARK: - Compact Button
    struct CompactActionButton: View {
        let title: String
        let icon: String // Added icon support
        var themeManager: ThemeManager

        var body: some View {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(themeManager.buttonTextColor)
                Text(title)
                    .font(themeManager.font(for: .headline))
                    .foregroundColor(themeManager.buttonTextColor)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(themeManager.buttonColor)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
    }

    @EnvironmentObject var themeManager: ThemeManager

    // MARK: - Greeting Logic
    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 18 { return "Good afternoon" }
        return "Good evening"
    }

    var body: some View {
        ZStack {
            themeManager.backgroundColor.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header (Profile + Greeting)
                HStack {
                    NavigationLink(destination: ProfileView()) {
                        HStack(spacing: 12) {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .frame(width: 40, height: 40)
                                .foregroundColor(themeManager.buttonColor)
                            
                            VStack(alignment: .leading) {
                                Text("\(greeting),")
                                    .font(themeManager.font(for: .caption))
                                    .foregroundColor(themeManager.textColor.opacity(0.8))
                                Text(themeManager.userName)
                                    .font(themeManager.font(for: .title2).weight(.bold))
                                    .foregroundColor(themeManager.textColor)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 20)

                ScrollView {
                    VStack(spacing: 30) {
                        // LifeSignal Box
                        VStack(alignment: .leading, spacing: 12) {
                             HStack {
                                Text("LifeSignal")
                                    .font(themeManager.font(for: .headline))
                                    .foregroundColor(themeManager.textColor)
                                Spacer()
                                Image(systemName: "heart.text.square")
                                    .foregroundColor(themeManager.textColor) // Black/White style
                            }
                            
                            // Updated text as requested
                            Text("Next check-in due: Tomorrow") 
                                .font(themeManager.font(for: .subheadline))
                                .foregroundColor(themeManager.textColor.opacity(0.8))
                            
                            NavigationLink(destination: LifeSignalView()) {
                                Text("Status: Good") // Changed to non-button look or simple status
                                    .font(themeManager.font(for: .headline))
                                    .foregroundColor(themeManager.buttonTextColor) // Black text
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color.white) // White button on dark card
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.black, lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding()
                        .background(themeManager.cardColor)
                        .cornerRadius(themeManager.buttonCornerRadius)
                        .shadow(color: Color.white.opacity(0.1), radius: 5, x: 0, y: 2) // Subtle light shadow
                        .padding(.horizontal)
                        .padding(.top, 30) // Increased spacing from Profile

                        // Logo
                        CameraLogo()
                            .frame(width: 120, height: 120)
                            .padding(.vertical, 10)

                        // Main Actions Grid
                        VStack(spacing: 20) {
                            // 2x2 Grid for Core Tools
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                                NavigationLink(destination: JournalEntryView()) {
                                    CompactActionButton(title: "Journal", icon: "book.fill", themeManager: themeManager)
                                }
                                .buttonStyle(.plain)

                                NavigationLink(destination: ScanView()) {
                                    CompactActionButton(title: "Scan", icon: "camera.viewfinder", themeManager: themeManager)
                                }
                                .buttonStyle(.plain)
                                
                                NavigationLink(destination: ChatView()) {
                                    CompactActionButton(title: "GoldPal AI", icon: "bubble.left.and.bubble.right.fill", themeManager: themeManager)
                                }
                                .buttonStyle(.plain)

                                NavigationLink(destination: CalendarView()) {
                                    CompactActionButton(title: "Cal", icon: "calendar", themeManager: themeManager)
                                }
                                .buttonStyle(.plain)
                            }
                            
                            // Full Width "Connect Pal" Button
                            NavigationLink(destination: ConnectPalView()) {
                                HStack(spacing: 12) {
                                    Image(systemName: "person.2.fill")
                                        .font(.title2)
                                    Text("Connect Pal")
                                        .font(themeManager.font(for: .headline))
                                        .fontWeight(.bold)
                                }
                                .foregroundColor(themeManager.buttonTextColor)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(themeManager.buttonColor)
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                )
                                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 20)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Preview
#Preview {
    NavigationView {
        HomeScreen()
            .environmentObject(ThemeManager())
    }
}

