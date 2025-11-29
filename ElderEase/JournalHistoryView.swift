//
//  JournalHistoryView.swift
//  ElderEase
//
//  Created on 12/5/25.
//

import SwiftUI

struct JournalHistoryView: View {
    @ObservedObject private var storageManager = LocalStorageManager.shared
    
    // --- Design Constants ---
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let cardDark = Color(red: 0.15, green: 0.15, blue: 0.15)
    let accentColor = Color.white // Was Color.cyan
    let cardCornerRadius: CGFloat = 12
    
    var body: some View {
        ZStack {
            primaryDark.ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                // MARK: - Title
                Text("Journal History")
                    .font(.largeTitle)
                    .fontWeight(.heavy)
                    .foregroundColor(.white)
                    .padding(.top, 40)
                    .padding(.bottom, 20)
                    .padding(.leading, 20)
                
                // MARK: - Calendar Widget
                NavigationLink(destination: CalendarView()) {
                    HStack {
                        Image(systemName: "calendar")
                            .font(.system(size: 40))
                            .foregroundColor(accentColor)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Calendar View")
                                .font(.headline)
                                .foregroundColor(.white)
                            Text("See your entries by date")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .background(cardDark)
                    .cornerRadius(cardCornerRadius)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
                .buttonStyle(.plain)
                
                // MARK: - Journal Entries List
                if storageManager.journalEntries.isEmpty {
                    Spacer()
                    VStack(spacing: 20) {
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("No journal entries yet")
                            .foregroundColor(.gray)
                            .font(.headline)
                        Text("Start writing your thoughts and memories!")
                            .foregroundColor(.gray.opacity(0.7))
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach(storageManager.journalEntries) { entry in
                                NavigationLink(destination: JournalDetailView(entry: entry)) {
                                    JournalEntryCard(entry: entry, cardDark: cardDark, accentColor: accentColor, cardCornerRadius: cardCornerRadius)
                                }
                                .buttonStyle(.plain)
                            }
                            .onDelete(perform: deleteEntries)
                        }
                        .padding(.horizontal)
                        .padding(.vertical)
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Helper Functions
    func deleteEntries(at offsets: IndexSet) {
        // Since the UI list is identical order to storageManager.journalEntries (sorted),
        // we can find the entries by index and delete them.
        offsets.forEach { index in
            let entry = storageManager.journalEntries[index]
            storageManager.deleteJournalEntry(entry)
        }
    }
}

// MARK: - Journal Entry Card
struct JournalEntryCard: View {
    let entry: JournalEntry
    let cardDark: Color
    let accentColor: Color
    let cardCornerRadius: CGFloat
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Title
            if !entry.title.isEmpty {
                Text(entry.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .lineLimit(2)
            }
            
            // Preview text
            Text(entry.text)
                .font(.subheadline)
                .foregroundColor(.gray)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
            
            // Timestamp
            Text(formatDate(entry.timestamp))
                .font(.caption)
                .foregroundColor(.gray.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(15)
        .background(cardDark)
        .cornerRadius(cardCornerRadius)
        .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Journal Detail View
struct JournalDetailView: View {
    let entry: JournalEntry
    @ObservedObject private var storageManager = LocalStorageManager.shared
    @Environment(\.dismiss) var dismiss
    
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let cardDark = Color(red: 0.15, green: 0.15, blue: 0.15)
    let accentColor = Color.cyan
    
    var body: some View {
        ZStack {
            primaryDark.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Date
                    Text(formatDate(entry.timestamp))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    
                    // Title
                    if !entry.title.isEmpty {
                        Text(entry.title)
                            .font(.largeTitle.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                    }
                    
                    // Content
                    Text(entry.text)
                        .font(.body)
                        .foregroundColor(.white)
                        .lineSpacing(6)
                        .padding(20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(cardDark)
                        .cornerRadius(12)
                        .padding(.horizontal, 20)
                    
                    // Delete button
                    Button(action: {
                        storageManager.deleteJournalEntry(entry)
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Delete Entry")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(cardDark)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
        }
        .navigationTitle(entry.title.isEmpty ? "Journal Entry" : entry.title)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    NavigationStack {
        JournalHistoryView()
    }
}

