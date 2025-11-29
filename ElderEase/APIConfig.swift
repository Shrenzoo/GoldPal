//
//  APIConfig.swift
//  GoldPal
//
//  Created on 12/5/25.
//

import Foundation
import Security

private struct KeychainHelper {
    static func save(service: String, account: String, value: Data) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: value
        ]
        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }

    static func read(service: String, account: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess else { return nil }
        return item as? Data
    }

    static func delete(service: String, account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}

struct APIConfig {
    private static let visionService = "com.yourapp.GoldPal.vision"
    private static let visionAccount = "GoogleCloudVisionAPIKey"
    
    // MARK: - Google Cloud Vision API
    static var googleCloudVisionAPIKey: String {
        // 1) Try Keychain first
        if let data = KeychainHelper.read(service: visionService, account: visionAccount),
           let key = String(data: data, encoding: .utf8), !key.isEmpty {
            return key
        }
        // 2) Fallback to UserDefaults for backward compatibility
        if let key = UserDefaults.standard.string(forKey: visionAccount), !key.isEmpty {
            return key
        }
        // 3) No key set
        return ""
    }
    
    static func setGoogleCloudVisionAPIKey(_ key: String) {
        let value = key.trimmingCharacters(in: .whitespacesAndNewlines)
        let data = Data(value.utf8)
        _ = KeychainHelper.save(service: visionService, account: visionAccount, value: data)
        // Mirror to UserDefaults for existing code paths (non-sensitive environments)
        UserDefaults.standard.set(value, forKey: visionAccount)
    }
    
    // MARK: - google gemini api
    // OpenRouter API (optional). If present, chat will use OpenRouter instead of Google Gemini.
    private static let openRouterDefaultsKey = "OpenRouterAPIKey"

    static var openRouterAPIKey: String {
        if let key = UserDefaults.standard.string(forKey: openRouterDefaultsKey), !key.isEmpty {
            return key
        }
        return ""
    }

    static func setOpenRouterAPIKey(_ key: String) {
        let value = key.trimmingCharacters(in: .whitespacesAndNewlines)
        UserDefaults.standard.set(value, forKey: openRouterDefaultsKey)
    }

    // OpenRouter header requirements
    static var openRouterReferer: String {
        // Use a public URL you control; fallback to bundle identifier URL-like string
        if let url = UserDefaults.standard.string(forKey: "OpenRouterReferer"), !url.isEmpty { return url }
        let bundle = Bundle.main.bundleIdentifier ?? "com.example.GoldPal"
        return "https://\(bundle)"
    }
    static var openRouterAppName: String {
        if let name = UserDefaults.standard.string(forKey: "OpenRouterAppName"), !name.isEmpty { return name }
        return "GoldPal"
    }

    // app-owned testing key (leave empty for production; can be injected via CI/Secrets)
    private static let defaultGeminiKey: String = "" // TODO: paste your testing key here for local testing only

    static var googleGeminiAPIKey: String {
        // 1) UserDefaults override (if you ever change it from Settings)
        if let key = UserDefaults.standard.string(forKey: "GoogleGeminiAPIKey"), !key.isEmpty {
            return key
        }
        // 2) App-owned default (used when users haven’t entered a key)
        return defaultGeminiKey
    }

    static func setGoogleGeminiAPIKey(_ key: String) {
        let value = key.trimmingCharacters(in: .whitespacesAndNewlines)
        UserDefaults.standard.set(value, forKey: "GoogleGeminiAPIKey")
    }
    
    // initialize API keys if not set
    static func initialize() {
        // User should add their own Gemini API key from Google AI Studio
        
        // Seed Google Cloud Vision key securely if not set
        if googleCloudVisionAPIKey.isEmpty {
            setGoogleCloudVisionAPIKey("AIzaSyCaRH3-gyIacnlOlNTLt3SuNfq8--MB9gQ")
        }
        
        // Seed OpenRouter key for testing if provided here
        if openRouterAPIKey.isEmpty {
            setOpenRouterAPIKey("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") // optionally paste a testing key here or set via Settings/remote config
        }
    }
    
    // MARK: - api urls
    static let googleCloudVisionAPIURL = "https://vision.googleapis.com/v1/images:annotate"
}

