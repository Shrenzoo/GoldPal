//
//  GaitGuardDashboardView.swift
//  ElderEase
//
//  Created by Shreyas Pabbathi on 11/29/25.
//
// remove the .navigationBarHidden(true)


import SwiftUI

struct JournalEntryView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject private var storageManager = LocalStorageManager.shared

    // MARK: - State
    @State private var entryTitle: String = ""
    @State private var entryText: String = ""
    @State private var isShowingSaveConfirmation: Bool = false
    @State private var isSaving: Bool = false
    @FocusState private var isFocused: Bool

    // MARK: - Constants
    private let placeholderText = "What's on your mind today?"
    private let primaryDark = Color(red: 0.08, green: 0.08, blue: 0.08)    // Softer black
    private let cardDark = Color(red: 0.15, green: 0.15, blue: 0.15)
    private let accentColor = Color.white // Was cyan

    // MARK: - Save to Local Storage
    func saveJournalEntry() {
        // Validate input
        let trimmedText = entryText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedText.isEmpty {
            return
        }

        isSaving = true

        let entry = JournalEntry(
            title: entryTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            text: trimmedText,
            timestamp: Date()
        )
        
        // Save to local storage with error handling
        do {
            storageManager.addJournalEntry(entry)
            
            // Small delay for UI feedback
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isSaving = false
                isShowingSaveConfirmation = true
            }
        } catch {
            // Handle any potential errors
            DispatchQueue.main.async {
                isSaving = false
                // Could show error alert here if needed
            }
        }
    }

    // MARK: - Body
    var body: some View {
        ZStack(alignment: .bottom) {
            primaryDark.ignoresSafeArea()

            VStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {

                        // Title Field
                        TextField("Entry Title (Optional)", text: $entryTitle)
                            .padding(.horizontal, 20)
                            .font(.title2.bold())
                            .foregroundColor(.white)
                            .submitLabel(.done)

                        // Text Editor Card
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(cardDark)

                            TextEditor(text: $entryText)
                                .padding(15)
                                .focused($isFocused)
                                .foregroundColor(.white)
                                .frame(minHeight: 250, maxHeight: 350)
                                .background(Color.clear)
                                .scrollContentBackground(.hidden)

                            if entryText.isEmpty {
                                Text(placeholderText)
                                    .foregroundColor(.gray)
                                    .padding(.top, 25)
                                    .padding(.leading, 20)
                                    .onTapGesture { isFocused = true }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 10)
                    .padding(.bottom, 120)
                }
            }

            // MARK: - Save Button Bar
            VStack {
                Button(action: {
                    isFocused = false
                    saveJournalEntry()
                }) {
                    HStack {
                        if isSaving { ProgressView().tint(.black) }
                        Text(isSaving ? "Saving..." : "Save Entry")
                            .font(.title3.weight(.semibold))
                            .foregroundColor(.black)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        entryText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        ? Color.gray
                        : accentColor
                    )
                    .cornerRadius(12)
                }
                .disabled(entryText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 25)
                .background(primaryDark.opacity(0.95))
            }
        }
        .navigationTitle("New Journal Entry")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Entry Saved!", isPresented: $isShowingSaveConfirmation) {
            Button("OK") { dismiss() }
        } message: {
            Text("Your journal entry has been safely recorded.")
        }
        .onAppear {
            // optional: auto-focus text editor
            // self.isFocused = true
        }
    }
}

#Preview {
    NavigationStack { JournalEntryView() }
}






