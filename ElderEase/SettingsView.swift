import SwiftUI

struct SettingsView: View {
    @State private var geminiKey: String = APIConfig.googleGeminiAPIKey
    @State private var visionKey: String = APIConfig.googleCloudVisionAPIKey
    @State private var showSaveSuccess = false
    @State private var savedKeyType = ""

    @State private var readEnabled: Bool = AppSettings.aiJournalReadEnabled
    @State private var writeEnabled: Bool = AppSettings.aiJournalWriteEnabled
    @State private var requireConfirm: Bool = AppSettings.aiJournalWriteRequireConfirmation
    
    // Design constants
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let cardDark = Color(red: 0.15, green: 0.15, blue: 0.15)
    let accentColor = Color.white
    //change color to white for the gray texts

    var body: some View {
        ZStack {
            primaryDark.ignoresSafeArea()
            
            Form {
                Section(header: Text("AI & Journal Permissions").foregroundStyle(.white)) {
                    Toggle("Allow AI to read journal", isOn: $readEnabled)
                        .foregroundColor(.cyan)
                        .onChange(of: readEnabled) { _, v in AppSettings.aiJournalReadEnabled = v }
                    
                    Toggle("Allow AI to write to journal", isOn: $writeEnabled)
                        .foregroundColor(.cyan)
                        .onChange(of: writeEnabled) { _, v in AppSettings.aiJournalWriteEnabled = v }
                    
                    if writeEnabled {
                        Toggle("Require confirmation before writing", isOn: $requireConfirm)
                            .foregroundColor(.cyan)
                            .onChange(of: requireConfirm) { _, v in AppSettings.aiJournalWriteRequireConfirmation = v }
                    }
                }
                .listRowBackground(cardDark)
                
                Section(header: Text("ConnectPal Settings").foregroundStyle(.white)) {
                    Button(action: {
                        UserDefaults.standard.set(false, forKey: "hasCompletedConnectPalSurvey")
                        // Optional: Trigger a refresh or alert
                    }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                                .foregroundColor(.cyan)
                            Text("Reset Survey & Preferences")
                                .foregroundColor(.cyan)
                        }
                    }
                }
                .listRowBackground(cardDark)
    
                Section(header: Text("API Configuration").foregroundStyle(.white), 
                       footer: Text("Get your FREE Gemini API key from Google AI Studio. Quick and easy setup!")) {
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "sparkles")
                                .foregroundColor(.white)
                            Text("Gemini AI (Chat)")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                        
                        if !geminiKey.isEmpty {
                            Text("✓ Gemini API key is configured")
                                .font(.caption)
                                .foregroundColor(.green)
                        } else {
                            Text("⚠️ Add your FREE Gemini API key")
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                        
                        SecureField("Gemini API Key", text: $geminiKey)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                            .font(.caption)
                        
                        Button(action: { 
                            APIConfig.setGoogleGeminiAPIKey(geminiKey)
                            savedKeyType = "Gemini"
                            showSaveSuccess = true
                        }) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Save Gemini Key")
                            }
                            .foregroundColor(.green)
                        }
                        
                        Link("Get FREE Gemini Key →", destination: URL(string: "https://aistudio.google.com/app/apikey")!)
                            .font(.caption2)
                            .foregroundColor(.cyan)
                    }
                    .padding(.vertical, 4)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "eye.fill")
                                .foregroundColor(.cyan)
                            Text("Google Vision API (Scan)")
                                .font(.headline)
                                .foregroundColor(.cyan)
                        }
                        
                        SecureField("Vision API Key", text: $visionKey)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                            .font(.caption)
                        
                        Button(action: { 
                            APIConfig.setGoogleCloudVisionAPIKey(visionKey)
                            savedKeyType = "Vision"
                            showSaveSuccess = true
                        }) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Save Vision Key")
                            }
                            .foregroundColor(.green)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .listRowBackground(cardDark)

                Section(header: Text("About GoldPal").foregroundStyle(.white)) {
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.cyan)
                        VStack(alignment: .leading) {
                            Text("GoldPal")
                                .font(.headline)
                                .foregroundColor(.cyan)
                            Text("Version 1.0")
                                .font(.caption)
                                .foregroundColor(.cyan)
                        }
                    }
                    
                    HStack {
                        Image(systemName: "shield.fill")
                            .foregroundColor(.green)
                        Text("Your data is stored locally and securely")
                            .font(.caption)
                            .foregroundColor(.cyan)
                    }
                }
                .listRowBackground(cardDark)
            }
            .background(primaryDark)
            .scrollContentBackground(.hidden)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .alert("\(savedKeyType) API Key Saved!", isPresented: $showSaveSuccess) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Your \(savedKeyType) API key has been saved successfully.")
            }
        }
    }
}

#Preview {
    NavigationStack { SettingsView() }
}
