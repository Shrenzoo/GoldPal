//
//  APIKeyConfigurationView.swift
//  ElderEase
//
//  Created on 12/5/25.
//

import SwiftUI

struct APIKeyConfigurationView: View {
    @State private var googleVisionAPIKey: String = ""
    @State private var googleGeminiAPIKey: String = ""
    @State private var showSaveConfirmation = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showClearChatConfirm = false
    
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let accentColor = Color.cyan
    let cardDark = Color(red: 0.15, green: 0.15, blue: 0.15)
    
    var body: some View {
        ZStack {
            primaryDark.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    // Instructions
                    VStack(alignment: .leading, spacing: 10) {
                        Text("API Configuration")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                        
                        Text("Enter your API keys to enable scanning and chat features. Keys are stored securely on your device.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(cardDark)
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .padding(.top)
                    
                    // Google Cloud Vision API Key
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Google Cloud Vision API Key")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text("Required for image scanning and analysis")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        SecureField("Enter API Key", text: $googleVisionAPIKey)
                            .padding()
                            .background(Color(white: 0.1))
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        
                        if !APIConfig.googleCloudVisionAPIKey.isEmpty {
                            Text("✓ API Key is set")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                    .padding()
                    .background(cardDark)
                    .cornerRadius(12)
                    .padding(.horizontal)
                    
                    // Google Gemini API Key
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Google Gemini API Key")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text("Required for AI chat functionality")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        SecureField("Enter API Key", text: $googleGeminiAPIKey)
                            .padding()
                            .background(Color(white: 0.1))
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        
                        if !APIConfig.googleGeminiAPIKey.isEmpty {
                            Text("✓ API Key is set")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                    .padding()
                    .background(cardDark)
                    .cornerRadius(12)
                    .padding(.horizontal)
                    
                    // Save Button
                    Button(action: saveAPIKeys) {
                        Text("Save API Keys")
                            .font(.title3.weight(.semibold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(accentColor)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
        }
        .navigationTitle("API Configuration")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Menu { Button(role: .destructive) { showClearChatConfirm = true } label: { Label("Clear Chat", systemImage: "trash") } } label: { Image(systemName: "ellipsis.circle").foregroundColor(.white) } } }
        .onAppear {
            loadAPIKeys()
        }
        .alert("API Keys Saved!", isPresented: $showSaveConfirmation) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your API keys have been saved successfully.")
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        .alert("Clear chat?", isPresented: $showClearChatConfirm) {
            Button("Delete All", role: .destructive) { LocalStorageManager.shared.chatTranscripts = [:] ; UserDefaults.standard.removeObject(forKey: "ChatTranscripts") } ; Button("Cancel", role: .cancel) {} } message: { Text("This will remove all conversations.") }
    }
    
    private func loadAPIKeys() {
        googleVisionAPIKey = APIConfig.googleCloudVisionAPIKey
        googleGeminiAPIKey = APIConfig.googleGeminiAPIKey
    }
    
    private func saveAPIKeys() {
        guard !googleVisionAPIKey.isEmpty || !googleGeminiAPIKey.isEmpty else {
            errorMessage = "Please enter at least one API key."
            showError = true
            return
        }
        
        if !googleVisionAPIKey.isEmpty {
            APIConfig.setGoogleCloudVisionAPIKey(googleVisionAPIKey)
        }
        
        if !googleGeminiAPIKey.isEmpty {
            APIConfig.setGoogleGeminiAPIKey(googleGeminiAPIKey)
        }
        
        showSaveConfirmation = true
    }
}

#Preview {
    NavigationStack {
        APIKeyConfigurationView()
    }
}

