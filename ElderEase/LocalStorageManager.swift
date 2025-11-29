//
//  LocalStorageManager.swift
//  ElderEase
//
//  Created on 12/5/25.
//

import Foundation
import SwiftUI
import UIKit
import Combine

// MARK: - Data Models

struct JournalEntry: Identifiable, Codable {
    let id: String
    var title: String
    var text: String
    var timestamp: Date

    init(id: String = UUID().uuidString, title: String, text: String, timestamp: Date = Date()) {
        self.id = id
        self.title = title
        self.text = text
        self.timestamp = timestamp
    }
}

struct ScanEntry: Identifiable, Codable {
    let id: String
    var title: String
    var summary: String
    var category: String
    var isUrgent: Bool
    var imagePath: String? // Local file path for the image
    var detailedAnalysis: String?
    var keyVisualOverview: String?
    var timestamp: Date
    var imageData: Data? // For loading the image
    var riskLevel: String // "safe", "risk", "extreme"

    init(id: String = UUID().uuidString,
         title: String,
         summary: String,
         category: String,
         isUrgent: Bool,
         imagePath: String? = nil,
         detailedAnalysis: String? = nil,
         keyVisualOverview: String? = nil,
         timestamp: Date = Date(),
         imageData: Data? = nil,
         riskLevel: String = "safe") {
        self.id = id
        self.title = title
        self.summary = summary
        self.category = category
        self.isUrgent = isUrgent
        self.imagePath = imagePath
        self.detailedAnalysis = detailedAnalysis
        self.keyVisualOverview = keyVisualOverview
        self.timestamp = timestamp
        self.imageData = imageData
        self.riskLevel = riskLevel
    }
    
    // Legacy compatibility - for existing code that uses thumbnailURL
    var thumbnailURL: String? {
        return imagePath
    }
}

struct SimpleChatMessage: Identifiable, Codable {
    let id: String
    var content: String
    var isUser: Bool
    var timestamp: Date

    init(id: String = UUID().uuidString, content: String, isUser: Bool, timestamp: Date = Date()) {
        self.id = id
        self.content = content
        self.isUser = isUser
        self.timestamp = timestamp
    }
}

// MARK: - Local Storage Manager

class LocalStorageManager: ObservableObject {
    static let shared = LocalStorageManager()
    
    @Published var journalEntries: [JournalEntry] = []
    @Published var scanEntries: [ScanEntry] = []
    @Published var chatTranscripts: [String: [SimpleChatMessage]] = [:]
    private let journalEntriesKey = "JournalEntries"
    private let scanEntriesKey = "ScanEntries"
    private let chatTranscriptsKey = "ChatTranscripts"
    
    // Directories for storing images
    private var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private var scansImagesDirectory: URL {
        let url = documentsDirectory.appendingPathComponent("ScanImages")
        createDirectoryIfNeeded(at: url)
        return url
    }
    
    private init() {
        loadJournalEntries()
        loadScanEntries()
        loadChatTranscripts()
    }
    
    // MARK: - Directory Management
    
    private func createDirectoryIfNeeded(at url: URL) {
        if !FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }
    }
    
    // MARK: - Journal Entry Management
    
    func addJournalEntry(_ entry: JournalEntry) {
        journalEntries.insert(entry, at: 0) // Most recent first
        saveJournalEntries()
    }
    
    func deleteJournalEntry(_ entry: JournalEntry) {
        journalEntries.removeAll { $0.id == entry.id }
        saveJournalEntries()
    }
    
    func updateJournalEntry(_ entry: JournalEntry) {
        if let index = journalEntries.firstIndex(where: { $0.id == entry.id }) {
            journalEntries[index] = entry
            saveJournalEntries()
        }
    }
    
    private func saveJournalEntries() {
        if let encoded = try? JSONEncoder().encode(journalEntries) {
            UserDefaults.standard.set(encoded, forKey: journalEntriesKey)
        }
    }
    
    private func loadJournalEntries() {
        if let data = UserDefaults.standard.data(forKey: journalEntriesKey),
           let decoded = try? JSONDecoder().decode([JournalEntry].self, from: data) {
            journalEntries = decoded.sorted { $0.timestamp > $1.timestamp } // Most recent first
        }
    }
    
    // MARK: - Scan Entry Management
    
    func addScanEntry(_ entry: ScanEntry, image: UIImage) {
        // Save image to file system
        let imagePath = saveImage(image, scanId: entry.id)
        
        var updatedEntry = entry
        updatedEntry.imagePath = imagePath
        updatedEntry.imageData = image.jpegData(compressionQuality: 0.8)
        
        scanEntries.insert(updatedEntry, at: 0) // Most recent first
        saveScanEntries()
    }
    
    func deleteScanEntry(_ entry: ScanEntry) {
        // Delete associated image file
        if let imagePath = entry.imagePath {
            let fullPath = scansImagesDirectory.appendingPathComponent(imagePath)
            try? FileManager.default.removeItem(at: fullPath)
        }
        
        scanEntries.removeAll { $0.id == entry.id }
        saveScanEntries()
    }
    
    func updateScanEntry(_ entry: ScanEntry) {
        if let index = scanEntries.firstIndex(where: { $0.id == entry.id }) {
            scanEntries[index] = entry
            saveScanEntries()
        }
    }
    
    func getScanImage(for entry: ScanEntry) -> UIImage? {
        if let imageData = entry.imageData, let image = UIImage(data: imageData) {
            return image
        }
        
        if let imagePath = entry.imagePath {
            let fullPath = scansImagesDirectory.appendingPathComponent(imagePath)
            if let data = try? Data(contentsOf: fullPath) {
                return UIImage(data: data)
            }
        }
        
        return nil
    }
    
    private func saveImage(_ image: UIImage, scanId: String) -> String {
        let fileName = "\(scanId).jpg"
        let fileURL = scansImagesDirectory.appendingPathComponent(fileName)
        
        if let imageData = image.jpegData(compressionQuality: 0.8) {
            try? imageData.write(to: fileURL)
            return fileName
        }
        
        return fileName
    }
    
    private func saveScanEntries() {
        // Don't save imageData in UserDefaults (too large), only metadata
        var entriesToSave = scanEntries
        for i in 0..<entriesToSave.count {
            entriesToSave[i].imageData = nil // Remove image data before saving
        }
        
        if let encoded = try? JSONEncoder().encode(entriesToSave) {
            UserDefaults.standard.set(encoded, forKey: scanEntriesKey)
        }
    }
    
    private func loadScanEntries() {
        if let data = UserDefaults.standard.data(forKey: scanEntriesKey),
           let decoded = try? JSONDecoder().decode([ScanEntry].self, from: data) {
            // Load images from file system for each entry
            var entriesWithImages = decoded
            for i in 0..<entriesWithImages.count {
                if let imagePath = entriesWithImages[i].imagePath {
                    let fullPath = scansImagesDirectory.appendingPathComponent(imagePath)
                    if let imageData = try? Data(contentsOf: fullPath) {
                        entriesWithImages[i].imageData = imageData
                    }
                }
            }
            scanEntries = entriesWithImages.sorted { $0.timestamp > $1.timestamp } // Most recent first
        }
    }
    
    // MARK: - Chat Transcript Management
    func getChatMessages(for chatId: String) -> [SimpleChatMessage] {
        return chatTranscripts[chatId] ?? []
    }

    func replaceChatMessages(_ messages: [SimpleChatMessage], for chatId: String) {
        chatTranscripts[chatId] = messages
        saveChatTranscripts()
    }

    func appendChatMessage(_ message: SimpleChatMessage, to chatId: String) {
        var arr = chatTranscripts[chatId] ?? []
        arr.append(message)
        chatTranscripts[chatId] = arr
        saveChatTranscripts()
    }

    func clearChatMessages(for chatId: String) {
        chatTranscripts[chatId] = []
        saveChatTranscripts()
    }
    
    // MARK: - Global Clear Methods (for Settings)
    
    func deleteAllJournalEntries() {
        journalEntries.removeAll()
        saveJournalEntries()
    }
    
    func deleteAllScanEntries() {
        // Also delete images
        for entry in scanEntries {
            if let imagePath = entry.imagePath {
                let fullPath = scansImagesDirectory.appendingPathComponent(imagePath)
                try? FileManager.default.removeItem(at: fullPath)
            }
        }
        scanEntries.removeAll()
        saveScanEntries()
    }
    
    func deleteAllChatHistory() {
        chatTranscripts.removeAll()
        saveChatTranscripts()
    }

    private func saveChatTranscripts() {
        do {
            let data = try JSONEncoder().encode(chatTranscripts)
            UserDefaults.standard.set(data, forKey: chatTranscriptsKey)
        } catch {
            print("❌ Failed to save chat transcripts: \(error)")
        }
    }

    private func loadChatTranscripts() {
        guard let data = UserDefaults.standard.data(forKey: chatTranscriptsKey) else { return }
        do {
            let decoded = try JSONDecoder().decode([String: [SimpleChatMessage]].self, from: data)
            chatTranscripts = decoded
        } catch {
            print("❌ Failed to load chat transcripts: \(error)")
            chatTranscripts = [:]
        }
    }
}
