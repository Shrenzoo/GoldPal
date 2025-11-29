//
//  ProfileView.swift
//  ElderEase
//
//  Created by Auto-Agent on 11/30/25.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.presentationMode) var presentationMode
    
    // Legacy Settings State
    @State private var geminiKey: String = APIConfig.googleGeminiAPIKey
    @State private var visionKey: String = APIConfig.googleCloudVisionAPIKey
    @State private var showSaveSuccess = false
    @State private var savedKeyType = ""
    @State private var readEnabled: Bool = AppSettings.aiJournalReadEnabled
    @State private var writeEnabled: Bool = AppSettings.aiJournalWriteEnabled
    @State private var requireConfirm: Bool = AppSettings.aiJournalWriteRequireConfirmation
    
    // New Action States
    @State private var showResetSuccess = false
    @State private var showDeleteJournalAlert = false
    @State private var showDeleteScansAlert = false
    @State private var showClearChatAlert = false
    
    var body: some View {
        ZStack {
            themeManager.backgroundColor.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header with Name Edit
                    VStack(spacing: 16) {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 80, height: 80)
                            .foregroundColor(themeManager.buttonColor)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Name")
                                .font(themeManager.font(for: .caption))
                                .foregroundColor(themeManager.textColor.opacity(0.8))
                            
                            TextField("Enter Name", text: $themeManager.userName)
                                .font(themeManager.font(for: .title2))
                                .padding()
                                .background(themeManager.cardColor)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                                .foregroundColor(themeManager.textColor)
                        }
                        .padding(.horizontal)
                    }
                    .padding(.top, 20)
                    
                    // Accessibility Settings
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Display & Accessibility")
                            .font(themeManager.font(for: .headline))
                            .foregroundColor(themeManager.textColor)
                            .padding(.horizontal)
                        
                        Group {
                            // 1. High Contrast
                            ToggleRow(
                                icon: "circle.lefthalf.filled",
                                title: "High Contrast",
                                isOn: $themeManager.isHighContrastEnabled,
                                themeManager: themeManager
                            )
                            
                            // 2. Color Blind
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Image(systemName: "eye.trianglebadge.exclamationmark")
                                        .foregroundColor(themeManager.buttonColor)
                                        .frame(width: themeManager.iconSize, height: themeManager.iconSize)
                                    Text("Color Blind Mode")
                                        .font(themeManager.font(for: .body))
                                        .foregroundColor(themeManager.textColor)
                                    Spacer()
                                    Picker("Color Blind Mode", selection: $themeManager.colorBlindMode) {
                                        ForEach(ThemeManager.ColorBlindMode.allCases) { mode in
                                            Text(mode.rawValue).tag(mode)
                                        }
                                    }
                                    .pickerStyle(.menu)
                                }
                                .padding()
                                .background(themeManager.cardColor)
                                .cornerRadius(12)
                            }
                            .padding(.horizontal)
                            
                            // 3. Text Size
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Image(systemName: "textformat.size")
                                        .foregroundColor(themeManager.buttonColor)
                                        .frame(width: themeManager.iconSize, height: themeManager.iconSize)
                                    Text("Text Size")
                                        .font(themeManager.font(for: .body))
                                        .foregroundColor(themeManager.textColor)
                                    Spacer()
                                    Picker("Text Size", selection: $themeManager.textSizeMode) {
                                        ForEach(ThemeManager.TextSize.allCases) { size in
                                            Text(size.rawValue).tag(size)
                                        }
                                    }
                                    .pickerStyle(.menu)
                                }
                                .padding()
                                .background(themeManager.cardColor)
                                .cornerRadius(12)
                            }
                            .padding(.horizontal)
                            
                            // 4. Easy Read Font
                            ToggleRow(
                                icon: "textformat",
                                title: "Easy-Read Font",
                                isOn: $themeManager.useEasyReadFont,
                                themeManager: themeManager
                            )
                            
                            // 5. Touch Assist
                            ToggleRow(
                                icon: "hand.tap",
                                title: "Large Buttons / Touch Assist",
                                isOn: $themeManager.isTouchAssistEnabled,
                                themeManager: themeManager
                            )
                            
                            // 6. Dark Mode
                            ToggleRow(
                                icon: "moon.fill",
                                title: "Dark Mode",
                                isOn: $themeManager.isDarkModeEnabled,
                                themeManager: themeManager
                            )
                            
                            // 7. Cognitive Friendly
                            ToggleRow(
                                icon: "brain.head.profile",
                                title: "Cognitive Friendly Mode",
                                isOn: $themeManager.isCognitiveFriendlyEnabled,
                                themeManager: themeManager
                            )
                            
                            // 8. Audio Feedback
                            ToggleRow(
                                icon: "speaker.wave.2.fill",
                                title: "Audio Feedback",
                                isOn: $themeManager.isAudioFeedbackEnabled,
                                themeManager: themeManager
                            )
                        }
                    }
                    
                    Divider().background(Color.gray)

                    // ConnectPal & Features
                    VStack(alignment: .leading, spacing: 10) {
                        Text("ConnectPal & Features")
                            .font(themeManager.font(for: .headline))
                            .foregroundColor(themeManager.textColor)
                            .padding(.horizontal)
                        
                        VStack(spacing: 12) {
                            // Reset Survey
                            Button(action: {
                                UserDefaults.standard.set(false, forKey: "hasCompletedConnectPalSurvey")
                                showResetSuccess = true
                            }) {
                                HStack {
                                    Image(systemName: "arrow.counterclockwise")
                                    Text("Reset ConnectPal Preferences")
                                    Spacer()
                                }
                                .padding()
                                .background(themeManager.cardColor)
                                .foregroundColor(themeManager.textColor)
                                .cornerRadius(12)
                            }
                            
                            // Emergency Contacts Link
                            NavigationLink(destination: LifeSignalView()) {
                                HStack {
                                    Image(systemName: "staroflife.fill")
                                        .foregroundColor(.red)
                                    Text("Manage Emergency Contacts")
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(themeManager.cardColor)
                                .foregroundColor(themeManager.textColor)
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                    }

                    Divider().background(Color.gray)
                    
                    // Data & Privacy
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Data & Privacy")
                            .font(themeManager.font(for: .headline))
                            .foregroundColor(themeManager.textColor)
                            .padding(.horizontal)
                        
                        VStack(spacing: 12) {
                            Button(action: { showDeleteJournalAlert = true }) {
                                HStack {
                                    Image(systemName: "trash")
                                    Text("Delete All Journal Entries")
                                    Spacer()
                                }
                                .padding()
                                .background(themeManager.cardColor)
                                .foregroundColor(.red)
                                .cornerRadius(12)
                            }
                            
                            Button(action: { showDeleteScansAlert = true }) {
                                HStack {
                                    Image(systemName: "trash")
                                    Text("Delete All Scan History")
                                    Spacer()
                                }
                                .padding()
                                .background(themeManager.cardColor)
                                .foregroundColor(.red)
                                .cornerRadius(12)
                            }
                            
                            Button(action: { showClearChatAlert = true }) {
                                HStack {
                                    Image(systemName: "bubble.left.and.bubble.right")
                                    Text("Clear All Chat History")
                                    Spacer()
                                }
                                .padding()
                                .background(themeManager.cardColor)
                                .foregroundColor(.red)
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                    }

                    Divider().background(Color.gray)
                    
                    // Legacy Settings (API Keys & Permissions)
                    VStack(alignment: .leading, spacing: 10) {
                         Text("Advanced / Developer")
                            .font(themeManager.font(for: .headline))
                            .foregroundColor(themeManager.textColor)
                            .padding(.horizontal)
                        
                        // API Keys
                        VStack(spacing: 12) {
                            SecureTextFieldRow(title: "Gemini API Key", text: $geminiKey, onSave: {
                                APIConfig.setGoogleGeminiAPIKey(geminiKey)
                                savedKeyType = "Gemini"
                                showSaveSuccess = true
                            }, themeManager: themeManager)
                            
                            SecureTextFieldRow(title: "Vision API Key", text: $visionKey, onSave: {
                                APIConfig.setGoogleCloudVisionAPIKey(visionKey)
                                savedKeyType = "Vision"
                                showSaveSuccess = true
                            }, themeManager: themeManager)
                        }
                        .padding(.horizontal)
                        
                        // Journal Permissions
                        VStack(spacing: 8) {
                           ToggleRowSimple(title: "Allow AI Read", isOn: $readEnabled, themeManager: themeManager) { AppSettings.aiJournalReadEnabled = $0 }
                           ToggleRowSimple(title: "Allow AI Write", isOn: $writeEnabled, themeManager: themeManager) { AppSettings.aiJournalWriteEnabled = $0 }
                            if writeEnabled {
                                 ToggleRowSimple(title: "Require Write Confirm", isOn: $requireConfirm, themeManager: themeManager) { AppSettings.aiJournalWriteRequireConfirmation = $0 }
                            }
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Profile")
        .alert("ConnectPal Reset", isPresented: $showResetSuccess) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your preferences have been reset. You can now retake the survey.")
        }
        .alert("Delete All Journal Entries?", isPresented: $showDeleteJournalAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                LocalStorageManager.shared.deleteAllJournalEntries()
            }
        } message: {
            Text("This action cannot be undone.")
        }
        .alert("Delete All Scans?", isPresented: $showDeleteScansAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                LocalStorageManager.shared.deleteAllScanEntries()
            }
        } message: {
            Text("This will delete all scan records and images. This cannot be undone.")
        }
        .alert("Clear Chat History?", isPresented: $showClearChatAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Clear", role: .destructive) {
                LocalStorageManager.shared.deleteAllChatHistory()
            }
        } message: {
            Text("This will remove all chat logs. This cannot be undone.")
        }
    }
}

// MARK: - Helper Views

struct ToggleRow: View {
    let icon: String
    let title: String
    @Binding var isOn: Bool
    var themeManager: ThemeManager
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(themeManager.buttonColor)
                .frame(width: themeManager.iconSize, height: themeManager.iconSize)
            
            Text(title)
                .font(themeManager.font(for: .body))
                .foregroundColor(themeManager.textColor)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(themeManager.buttonColor)
        }
        .padding()
        .background(themeManager.cardColor)
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

struct ToggleRowSimple: View {
    let title: String
    @Binding var isOn: Bool
    var themeManager: ThemeManager
    var onChange: (Bool) -> Void
    
    var body: some View {
        HStack {
            Text(title)
                .font(themeManager.font(for: .body))
                .foregroundColor(themeManager.textColor)
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .onChange(of: isOn) { _, newValue in onChange(newValue) }
                .tint(themeManager.buttonColor)
        }
        .padding()
        .background(themeManager.cardColor)
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

struct SecureTextFieldRow: View {
    let title: String
    @Binding var text: String
    let onSave: () -> Void
    var themeManager: ThemeManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(themeManager.font(for: .caption))
                .foregroundColor(themeManager.textColor)
            
            HStack {
                SecureField("Enter Key", text: $text)
                    .textFieldStyle(.plain)
                    .foregroundColor(themeManager.textColor)
                
                Button(action: onSave) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            .padding()
            .background(themeManager.cardColor)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
    }
}
