//
//  PastScansView.swift
//  ElderEase
//
//  Created by Shreyas Pabbathi on 11/30/25.
//

import SwiftUI
import UIKit

struct PastScansView: View {
    @ObservedObject private var storageManager = LocalStorageManager.shared
    
    // --- Design Constants ---
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let cardDark = Color(red: 0.2, green: 0.2, blue: 0.2)
    let accentColor = Color.white // Was Cyan
    let warningColor = Color.red
    let safeColor = Color.green
    let cardCornerRadius: CGFloat = 12

    var body: some View {
        ZStack {
            primaryDark.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // MARK: - Title
                Text("Past Scans")
                    .font(.largeTitle)
                    .fontWeight(.heavy)
                    .foregroundColor(.white)
                    .padding(.top, 40)
                    .padding(.bottom, 20)
                    .padding(.leading, 20)

                // MARK: - Scan List
                if storageManager.scanEntries.isEmpty {
                    Spacer()
                    VStack(spacing: 20) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("No scans yet")
                            .foregroundColor(.gray)
                            .font(.headline)
                        Text("Start scanning images to see your history here!")
                            .foregroundColor(.gray.opacity(0.7))
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach(storageManager.scanEntries) { scan in
                                VStack(spacing: 8) {
                                    NavigationLink(destination: PastScanDetailView(scan: scan)) {
                                        ScanRowCard(
                                            scan: scan,
                                            accentColor: accentColor,
                                            warningColor: warningColor,
                                            cardCornerRadius: cardCornerRadius,
                                            storageManager: storageManager
                                        )
                                    }
                                    .buttonStyle(.plain)

                                    HStack {
                                        NavigationLink {
                                            if let image = storageManager.getScanImage(for: scan) {
                                                ChatView(initialImage: image, initialImageId: scan.id)
                                            }
                                        } label: {
                                            HStack(spacing: 6) {
                                                Image(systemName: "bubble.left.and.bubble.right.fill")
                                                    .foregroundColor(.black)
                                                Text("Chat with AI")
                                                    .foregroundColor(.black)
                                                    .font(.subheadline.weight(.semibold))
                                            }
                                            .padding(.vertical, 8)
                                            .frame(maxWidth: .infinity)
                                            .background(Color.white) // Was Cyan
                                            .cornerRadius(10)
                                        }
                                    }
                                }
                            }
                            .onDelete(perform: deleteScans) // Add Swipe to delete
                        }
                        .padding(.horizontal)
                        .padding(.vertical)
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // Helper for Deletion
    func deleteScans(at offsets: IndexSet) {
        offsets.forEach { index in
            let entry = storageManager.scanEntries[index]
            storageManager.deleteScanEntry(entry)
        }
    }
}

// MARK: - Scan Row Card
struct ScanRowCard: View {
    let scan: ScanEntry
    let accentColor: Color
    let warningColor: Color
    let cardCornerRadius: CGFloat
    let storageManager: LocalStorageManager
    
    @State private var isPressed = false
    @State private var thumbnailImage: UIImage? = nil
    
    var body: some View {
        HStack(spacing: 15) {
            Group {
                if let image = thumbnailImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                    .frame(width: 60, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                } else {
                    Image(systemName: scan.isUrgent ? "exclamationmark.triangle.fill" : "doc.text")
                        .font(.title2)
                        .foregroundColor(scan.isUrgent ? warningColor : accentColor)
                        .frame(width: 60, height: 60)
                        .background(Color(white: 0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(scan.isUrgent ? warningColor : accentColor, lineWidth: 2)
            )
            .onAppear {
                thumbnailImage = storageManager.getScanImage(for: scan)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(scan.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(scan.summary)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(2)
                
                Text(scan.category)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 15)
        .background(Color(red: 0.15, green: 0.15, blue: 0.15))
        .cornerRadius(cardCornerRadius)
        .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .onLongPressGesture(minimumDuration: 0.0, pressing: { pressing in
            withAnimation(.easeOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}

// MARK: - Scan Detail View
struct PastScanDetailView: View {
    let scan: ScanEntry
    @ObservedObject private var storageManager = LocalStorageManager.shared
    @State private var scannedImage: UIImage? = nil
    @State private var showChatView = false
    
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let accentColor = Color.white // Was Cyan
    let cardDark = Color(red: 0.15, green: 0.15, blue: 0.15)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            primaryDark.ignoresSafeArea()
            
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 20) {
                        // Image
                        if let image = scannedImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .cornerRadius(12)
                                .padding(.horizontal, 20)
                                .padding(.top, 10)
                                .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        
                        // Original AI explanation (first response)
                        let originalExplanation: String = {
                            if let detailed = scan.detailedAnalysis, !detailed.isEmpty {
                                return detailed
                            } else {
                                return scan.summary
                            }
                        }()
                        DetailCard(title: "Original AI Explanation", content: originalExplanation)
                            .padding(.horizontal, 20)

                        // GoldPal AI quick action
                        if scannedImage != nil {
                            NavigationLink {
                                if let image = scannedImage {
                                    ChatView(initialImage: image, initialImageId: scan.id)
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "sparkles")
                                        .font(.title2)
                                        .foregroundColor(.black)
                                        .padding(8)
                                        .background(accentColor.opacity(0.9))
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("GoldPal AI")
                                            .font(.headline)
                                            .foregroundColor(.white)
                                        Text("Chat about this scan")
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding(16)
                                .background(cardDark)
                                .cornerRadius(12)
                                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Explanation Card
                        if let detailedAnalysis = scan.detailedAnalysis {
                            DetailCard(title: "Explanation", content: detailedAnalysis)
                                .padding(.horizontal, 20)
                        }
                        
                        // Key Visual Overview
                        if let overview = scan.keyVisualOverview {
                            DetailCard(title: "Key Visual Overview", content: overview)
                                .padding(.horizontal, 20)
                        }
                        
                        Spacer().frame(height: 100)
                    }
                    .padding(.bottom, 20)
                }
            }
            
            // Action Bar
            VStack {
                Button(action: {
                    if scannedImage != nil {
                        showChatView = true
                    }
                }) {
                    Text("GoldPal AI")
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(accentColor)
                        .cornerRadius(12)
                }
                .disabled(scannedImage == nil)
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 20)
                .background(primaryDark.opacity(0.95))
            }
        }
        .navigationTitle(scan.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            scannedImage = storageManager.getScanImage(for: scan)
        }
        .navigationDestination(isPresented: $showChatView) {
            if let image = scannedImage {
                ChatView(initialImage: image, initialImageId: scan.id)
            }
        }
    }
}

// Helper view for cards
struct DetailCard: View {
    let title: String
    let content: String
    let cardDark = Color(red: 0.15, green: 0.15, blue: 0.15)
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(content)
                .font(.body)
                .foregroundColor(.gray)
                .lineSpacing(4)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardDark)
        .cornerRadius(18)
    }
}

#Preview {
    NavigationStack {
        PastScansView()
    }
}

