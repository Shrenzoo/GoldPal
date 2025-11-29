//
//  ChatView.swift
//  ElderEase
//
//  Created by Shreyas Pabbathi on 11/30/25.
//

import SwiftUI
import PhotosUI
import UIKit

struct ChatView: View {
    // Optional: If provided, this chat is about a specific image (from past scans)
    let initialImage: UIImage?
    let initialImageId: String?
    
    // --- Design Constants ---
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let accentColor = Color.white // Was Cyan
    let inputBackgroundColor = Color(red: 0.15, green: 0.15, blue: 0.15)
    let cardDark = Color(red: 0.15, green: 0.15, blue: 0.15)
    
    // State
    @State private var messages: [ChatMessage] = []
    @State private var inputPrompt: String = ""
    @State private var isLoading = false
    @State private var currentImage: UIImage? = nil
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var errorMessage: String? = nil
    @State private var pendingJournalContent: String? = nil
    @State private var pendingJournalTitle: String? = nil
    @State private var showClearConfirm = false
    
    @ObservedObject private var storageManager = LocalStorageManager.shared
    
    private let chatId: String
    
    init(initialImage: UIImage? = nil, initialImageId: String? = nil) {
        self.initialImage = initialImage
        self.initialImageId = initialImageId
        if let id = initialImageId, !id.isEmpty {
            self.chatId = "scan-\(id)"
        } else {
            self.chatId = "global"
        }
    }
    
    var body: some View {
        ZStack {
            primaryDark.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // MARK: - Chat Messages
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 15) {
                            // Initial image display (if provided)
                            if let image = currentImage ?? initialImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxHeight: 200)
                                    .cornerRadius(12)
                                    .padding(.horizontal)
                                    .padding(.top, 10)
                            }
                            
                            // Welcome message
                            if messages.isEmpty {
                                VStack(spacing: 20) {
                                    Text("GOLDPAL AI")
                                        .font(.largeTitle)
                                        .fontWeight(.heavy)
                                        .foregroundColor(.white)
                                    
                                    if initialImage != nil {
                                        Text("Ask me anything about this image!")
                                            .foregroundColor(.gray)
                                            .font(.headline)
                                    } else {
                                        Text("How can I help you today?")
                                            .foregroundColor(.gray)
                                            .font(.headline)
                                    }
                                }
                                .padding(.top, 40)
                            }
                            
                            // Chat messages
                            ForEach(messages) { message in
                                ChatBubble(message: message, accentColor: accentColor, cardDark: cardDark)
                                    .id(message.id)
                            }
                            
                            // Loading indicator
                            if isLoading {
                                HStack {
                                    ProgressView()
                                        .tint(accentColor)
                                    Text("Thinking...")
                                        .foregroundColor(.gray)
                                        .font(.subheadline)
                                }
                                .padding()
                                .id("loading")
                            }
                            
                            if let error = errorMessage {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.red)
                                    Text(error)
                                        .foregroundColor(.red)
                                        .font(.subheadline)
                                }
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(8)
                                .padding(.horizontal)
                                .id("error")
                            }
                        }
                        .padding(.bottom, 10)
                    }
                    .onChange(of: messages.count) { _, _ in
                        if let lastMessage = messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                    .onChange(of: isLoading) { _, newValue in
                        if newValue {
                            withAnimation {
                                proxy.scrollTo("loading", anchor: .bottom)
                            }
                        }
                    }
                }
                
                // MARK: - Input Bar
                VStack(spacing: 0) {
                    Divider().background(Color.gray.opacity(0.3))
                    
                    HStack(spacing: 10) {
                        // Image picker button (only if no initial image)
                        if initialImage == nil {
                            PhotosPicker(
                                selection: $selectedItem,
                                matching: .images,
                                photoLibrary: .shared()
                            ) {
                                Image(systemName: "photo")
                                    .font(.system(size: 24))
                                    .foregroundColor(accentColor)
                            }
                            .onChange(of: selectedItem) { _, newItem in
                                Task {
                                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                                       let uiimg = UIImage(data: data) {
                                        currentImage = uiimg
                                    }
                                }
                            }
                        }
                        
                        // Text Field
                        TextField(
                            initialImage != nil ? "Ask about this image..." : "Ask me anything...",
                            text: $inputPrompt,
                            axis: .vertical
                        )
                        .padding(12)
                        .background(inputBackgroundColor)
                        .foregroundColor(.white)
                        .cornerRadius(20)
                        .tint(accentColor)
                        .lineLimit(1...5)
                        
                        // Submit Button
                        Button(action: sendMessage) {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor((inputPrompt.isEmpty && currentImage == nil && initialImage == nil) ? .gray : accentColor)
                        }
                        .disabled(inputPrompt.isEmpty && currentImage == nil && initialImage == nil || isLoading)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                    .background(primaryDark)
                }
            }
        }
        .navigationTitle(initialImage != nil ? "Chat About Scan" : "AI Assistant")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack {
                     NavigationLink(destination: CalendarView()) {
                        Image(systemName: "calendar")
                            .foregroundColor(.white)
                    }
                    
                    Menu {
                        Button(role: .destructive) {
                            showClearConfirm = true
                        } label: {
                            Label("Clear Chat", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .onAppear {
            if initialImage != nil {
                currentImage = initialImage
            }
            // Load persisted chat history for this chatId
            let persisted = LocalStorageManager.shared.getChatMessages(for: chatId)
            if !persisted.isEmpty {
                self.messages = persisted.map { ChatMessage(content: $0.content, isUser: $0.isUser) }
            } else if let sid = initialImageId, let scan = LocalStorageManager.shared.scanEntries.first(where: { $0.id == sid }) {
                // Pre-seed with the original AI explanation for this scan
                let df = DateFormatter()
                df.dateStyle = .medium
                df.timeStyle = .short
                let when = df.string(from: scan.timestamp)
                var intro = "Original AI explanation from your scan (\(when)):\n\n"
                if let detailed = scan.detailedAnalysis, !detailed.isEmpty {
                    intro += detailed
                } else {
                    intro += scan.summary
                }
                self.messages = [ChatMessage(content: intro, isUser: false)]
                persistMessages()
            }
        }
        .onChange(of: messages.count) { _, _ in
            persistMessages()
        }
        .onDisappear {
            persistMessages()
        }
        .alert("Clear chat?", isPresented: $showClearConfirm) {
            Button("Delete All", role: .destructive) {
                messages.removeAll()
                errorMessage = nil
                pendingJournalContent = nil
                pendingJournalTitle = nil
                LocalStorageManager.shared.clearChatMessages(for: chatId)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will remove the conversation for this chat.")
        }
    }
    
    // MARK: - Send Message
    func sendMessage() {
        guard !inputPrompt.isEmpty || currentImage != nil || initialImage != nil else { return }

        let originalPrompt = inputPrompt
        let imageCandidate = currentImage ?? initialImage

        let userMessage = ChatMessage(
            content: originalPrompt.isEmpty ? "Tell me about this image" : originalPrompt,
            isUser: true
        )
        messages.append(userMessage)

        // Handle confirmation for pending journal write
        if let pending = pendingJournalContent {
            let reply = originalPrompt.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if ["yes", "y", "ok", "okay", "confirm", "sure"].contains(reply) {
                let title = pendingJournalTitle ?? makeJournalTitle(from: pending)
                saveJournal(content: pending, title: title)
                pendingJournalContent = nil
                pendingJournalTitle = nil
                persistMessages()
                return
            } else if ["no", "n", "cancel", "stop"].contains(reply) {
                messages.append(ChatMessage(content: "Okay, I won't add that to your journal.", isUser: false))
                pendingJournalContent = nil
                pendingJournalTitle = nil
                persistMessages()
                return
            }
        }

        // Clear input and previous error
        inputPrompt = ""
        errorMessage = nil

        // If the user asked to add something to the journal, handle it locally and stop
        if tryHandleJournalAdd(originalPrompt) {
            return
        }

        // Build prompt (with optional journal reading context)
        let basePrompt = originalPrompt.isEmpty ? "Please describe what you see in this image and help me understand it." : originalPrompt
        let withHistory = buildPromptWithConversationHistory(from: basePrompt)
        let prompt = buildPromptWithJournalContext(from: withHistory)

        // Decide whether to include an image with this message.
        // If the prompt clearly isn't about the image, send text-only even if an image is loaded.
        let shouldUseImage = isPromptImageRelated(originalPrompt)
        let imageToSend: UIImage? = shouldUseImage ? imageCandidate : nil

        isLoading = true

        if let image = imageToSend {
            // Image-based chat
            GoogleGeminiService.shared.sendMessageWithImage(prompt, image: image) { result in
                isLoading = false
                switch result {
                case .success(let response):
                    messages.append(ChatMessage(content: response, isUser: false))
                    errorMessage = nil
                case .failure(let error):
                    errorMessage = "Error: \(error.localizedDescription)"
                    messages.append(ChatMessage(content: "I'm having trouble responding right now. Please check your internet connection and API settings.", isUser: false))
                }
            }
        } else {
            // Text-only chat
            GoogleGeminiService.shared.sendMessage(prompt) { result in
                isLoading = false
                switch result {
                case .success(let response):
                    messages.append(ChatMessage(content: response, isUser: false))
                    errorMessage = nil
                case .failure(let error):
                    errorMessage = "Error: \(error.localizedDescription)"
                    messages.append(ChatMessage(content: "I'm having trouble responding right now. Please check your internet connection and API settings.", isUser: false))
                }
            }
        }
    }
    
    // MARK: - Image Intent Heuristic
    private func isPromptImageRelated(_ text: String) -> Bool {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if t.isEmpty { return (currentImage ?? initialImage) != nil }
        let keywords = [
            "this image", "the image", "photo", "picture", "screenshot", "scan",
            "what is in this", "describe this", "analyze this", "about this image",
            "look at this", "see this"
        ]
        return keywords.contains(where: { t.contains($0) })
    }
    
    // MARK: - Journal Context Injection
    private func buildPromptWithJournalContext(from userPrompt: String) -> String {
        // Only add context if the setting is enabled and there are entries
        guard (AppSettings.aiJournalAccessEnabled || AppSettings.aiJournalReadEnabled),
              !storageManager.journalEntries.isEmpty else {
            return userPrompt
        }

        let calendar = Calendar.current
        let now = Date()

        // Prefer today's entries; if none, fall back to the most recent few
        let todaysEntries = storageManager.journalEntries.filter { calendar.isDateInToday($0.timestamp) }
        let selectedEntries: [JournalEntry]
        if todaysEntries.isEmpty {
            selectedEntries = Array(storageManager.journalEntries.prefix(5))
        } else {
            selectedEntries = Array(todaysEntries.prefix(5))
        }

        // Format entries succinctly (most recent first)
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .short

        let formatted: [String] = selectedEntries.map { entry in
            let dateStr = df.string(from: entry.timestamp)
            let titlePart = entry.title.isEmpty ? "" : " — \(entry.title)"
            let textOneLine = entry.text.replacingOccurrences(of: "\n", with: " ")
            let trimmed = textOneLine.count > 240 ? String(textOneLine.prefix(240)) + "…" : textOneLine
            return "- [\(dateStr)\(calendar.isDateInToday(entry.timestamp) ? ", today" : "")]\(titlePart): \(trimmed)"
        }

        // Current date/time for grounding
        let nowStr = DateFormatter.localizedString(from: now, dateStyle: .full, timeStyle: .short)

        let instruction = """
        You can use the user's recent journal entries to help answer their question. Today is \(nowStr).
        Journal context (most recent first):
        \(formatted.joined(separator: "\n"))

        If the user asks about plans or what they need to do today, look for entries that mention plans for today or upcoming tasks. If something relevant is found, answer briefly and warmly. For example: "You are going to your friend's house today — have a great time!" If nothing relevant is found, say you don't see anything in the journal about today.
        Now answer the user's question:
        """

        return instruction + "\n" + userPrompt
    }
    
    // MARK: - Conversation History Injection
    private func buildPromptWithConversationHistory(from userPrompt: String) -> String {
        // Take up to the last 20 messages for context, excluding the just-appended user message
        let prior = Array(messages.dropLast(1).suffix(20))
        if prior.isEmpty { return userPrompt }

        let transcript = prior.map { msg in
            let role = msg.isUser ? "User" : "Assistant"
            // Collapse newlines for compactness
            let content = msg.content.replacingOccurrences(of: "\n", with: " ")
            return "\(role): \(content)"
        }.joined(separator: "\n")

        let instruction = """
        Use the recent conversation for context. If the user refers to something implicitly (like "that", "this", or "it"), resolve it to the most recent relevant content in the conversation.
        Recent conversation:
        \(transcript)

        Current user:
        """

        return instruction + userPrompt
    }
    
    // MARK: - Journal Add via Chat
    private func tryHandleJournalAdd(_ text: String) -> Bool {
        // Respect settings: use only the write toggle to gate journal writing
        let canWrite = AppSettings.aiJournalWriteEnabled
        guard canWrite else { return false }

        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }

        // Normalize quotes to handle both ' and "
        let normalized = trimmed.replacingOccurrences(of: "\u{201C}", with: "\"") // left smart quote
                               .replacingOccurrences(of: "\u{201D}", with: "\"") // right smart quote
                               .replacingOccurrences(of: "\u{2018}", with: "'")   // left single
                               .replacingOccurrences(of: "\u{2019}", with: "'")   // right single

        let lower = normalized.lowercased()

        // Patterns to capture content
        let patterns: [String] = [
            #"add(?:\s+that)?\s+(.+?)\s+to\s+(?:my\s+)?journal\.?$"#,
            #"save(?:\s+that)?\s+(.+?)\s+to\s+(?:my\s+)?journal\.?$"#,
            #"put(?:\s+that)?\s+(.+?)\s+(?:in|into)\s+(?:my\s+)?journal\.?$"#,
            #"write(?:\s+down)?(?:\s+that)?\s+(.+?)\s+(?:in|to|into)\s+(?:my\s+)?journal\.?$"#,
            #"record(?:\s+that)?\s+(.+?)\s+(?:in|to|into)\s+(?:my\s+)?journal\.?$"#,
            #"log(?:\s+that)?\s+(.+?)\s+(?:in|to|into)\s+(?:my\s+)?journal\.?$"#,
            #"append(?:\s+that)?\s+(.+?)\s+to\s+(?:my\s+)?journal\.?$"#,
            #"include(?:\s+that)?\s+(.+?)\s+(?:in|to|into)\s+(?:my\s+)?journal\.?$"#,
            #"store(?:\s+that)?\s+(.+?)\s+(?:in|to|into)\s+(?:my\s+)?journal\.?$"#,
            #"keep(?:\s+that)?\s+(.+?)\s+(?:in|to|into)\s+(?:my\s+)?journal\.?$"#,
            #"pin(?:\s+that)?\s+(.+?)\s+to\s+(?:my\s+)?journal\.?$"#,
            #"stick(?:\s+that)?\s+(.+?)\s+(?:in|to|into)\s+(?:my\s+)?journal\.?$"#,
            #"create\s+(?:a\s+)?journal\s+entry(?:\s+(?:for|about))?\s+(.+)$"#,
            #"new\s+journal\s+entry:\s*(.+)$"#,
            #"add\s+to\s+journal:\s*(.+)$"#,
            #"add\s+(.+?)\s+as\s+a\s+note\.?$"#,
            #"make\s+a\s+note(?:\s+that)?\s+(.+)$"#,
            #"make\s+a\s+note\s+of\s+(.+)$"#,
            #"note(?:\s+that)?\s+(.+)$"#,
            #"note\s+to\s+self:\s*(.+)$"#,
            #"jot(?:\s+down)?(?:\s+that)?\s+(.+)$"#,
            #"write\s+(.+?)\s+down$"#,
            #"remember(?:\s+that)?\s+(.+)$"#,
            #"remember\s+to\s+(.+)$"#,
            #"journal:\s*(.+)$"#,
            #"diary:\s*(.+)$"#,
            #"memo:\s*(.+)$"#
        ]

        var extracted: String? = extractQuotedContent(from: normalized)
        if extracted == nil {
            extracted = matchFirst(in: lower, original: normalized, patterns: patterns)
        }

        guard var content = extracted?.trimmingCharacters(in: .whitespacesAndNewlines), !content.isEmpty else {
            return false
        }

        // Remove leading filler words
        let fillers = ["please", "can you", "could you", "would you", "that", "to my journal", "in my journal", "to the journal", "in the journal"]
        for f in fillers {
            if content.lowercased().hasPrefix(f + " ") {
                content = String(content.dropFirst(f.count)).trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }

        // Resolve pronoun/ambiguous references using recent conversation
        let pronouns = ["that", "this", "it", "the above", "the previous", "the last one"]
        if content.count < 3 || pronouns.contains(content.lowercased()) {
            if let resolved = extractContentFromHistory() {
                content = resolved
            }
        }

        let genericWords: Set<String> = [
            "something","anything","stuff","it","this","that","thing","the thing",
            "note","notes","entry","journal","journal entry"
        ]
        let onlyWords = content.lowercased().split(separator: " ")
        let isGeneric = onlyWords.allSatisfy { genericWords.contains(String($0)) } || content.count < 3
        if isGeneric {
            messages.append(ChatMessage(content: "What would you like me to write in your journal?", isUser: false))
            persistMessages()
            return true
        }

        let title = makeJournalTitle(from: content)

        if AppSettings.aiJournalWriteRequireConfirmation {
            // Stage for confirmation
            pendingJournalContent = content
            pendingJournalTitle = title
            messages.append(ChatMessage(content: "I can add this to your journal:\n\"\(content)\"\n\nReply 'yes' to confirm or 'no' to cancel.", isUser: false))
            persistMessages()
            return true
        } else {
            saveJournal(content: content, title: title)
            return true
        }
    }

    private func extractQuotedContent(from text: String) -> String? {
        // Matches "..." or '...'
        let patterns = [#"\"([^\"]+)\""#, #"'([^']+)'"#]
        for p in patterns {
            if let regex = try? NSRegularExpression(pattern: p, options: []) {
                let range = NSRange(text.startIndex..<text.endIndex, in: text)
                if let match = regex.firstMatch(in: text, options: [], range: range), match.numberOfRanges > 1,
                   let r = Range(match.range(at: 1), in: text) {
                    return String(text[r])
                }
            }
        }
        return nil
    }

    private func matchFirst(in lower: String, original: String, patterns: [String]) -> String? {
        for p in patterns {
            if let regex = try? NSRegularExpression(pattern: p, options: [.caseInsensitive]) {
                let range = NSRange(lower.startIndex..<lower.endIndex, in: lower)
                if let match = regex.firstMatch(in: lower, options: [], range: range), match.numberOfRanges > 1,
                   let r = Range(match.range(at: 1), in: original) {
                    return String(original[r]).trimmingCharacters(in: .whitespacesAndNewlines)
                }
            }
        }
        return nil
    }

    private func extractContentFromHistory() -> String? {
        // Look back through prior messages (excluding the just-appended user message)
        let prior = messages.dropLast(1).reversed()
        // Prefer meaningful user messages
        for msg in prior where msg.isUser {
            let text = msg.content.trimmingCharacters(in: .whitespacesAndNewlines)
            if isMeaningfulUserText(text) {
                return prioritizeQuotedOrSentence(from: text)
            }
        }
        // Fallback: assistant messages (avoid confirmations)
        for msg in prior where !msg.isUser {
            let text = msg.content.trimmingCharacters(in: .whitespacesAndNewlines)
            if !text.lowercased().hasPrefix("i can add this to your journal:") &&
               !text.lowercased().contains("reply 'yes' to confirm") &&
               text.count >= 8 {
                return prioritizeQuotedOrSentence(from: text)
            }
        }
        return nil
    }

    private func isMeaningfulUserText(_ text: String) -> Bool {
        let lower = text.lowercased()
        let trivial = ["yes","y","ok","okay","no","n","cancel","stop","thanks","thank you","cool","great"]
        if trivial.contains(lower) { return false }
        return text.count >= 6
    }

    private func prioritizeQuotedOrSentence(from text: String) -> String {
        if let quoted = extractQuotedContent(from: text) { return quoted }
        // Otherwise take the first sentence
        let separators = CharacterSet(charactersIn: ".!?\n")
        let firstSentence = text.components(separatedBy: separators).first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? text
        return firstSentence
    }

    private func saveJournal(content: String, title: String) {
        let entry = JournalEntry(title: title, text: content)
        LocalStorageManager.shared.addJournalEntry(entry)
        messages.append(ChatMessage(content: "I added this to your journal:\n\"\(content)\"", isUser: false))
        persistMessages()
    }
    
    private func persistMessages() {
        let simple = messages.map { SimpleChatMessage(id: $0.id, content: $0.content, isUser: $0.isUser, timestamp: $0.timestamp) }
        LocalStorageManager.shared.replaceChatMessages(simple, for: chatId)
    }

    private func makeJournalTitle(from text: String) -> String {
        let separators = CharacterSet(charactersIn: ".!?\n")
        let firstSentence = text.components(separatedBy: separators).first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? text
        let words = firstSentence.split(separator: " ")
        let title = words.prefix(8).joined(separator: " ")
        return title.isEmpty ? "Journal Note" : title
    }
}

// MARK: - Chat Bubble
struct ChatBubble: View {
    let message: ChatMessage
    let accentColor: Color
    let cardDark: Color
    
    var body: some View {
        HStack {
            if message.isUser {
                Spacer(minLength: 50)
            }
            
            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .foregroundColor(message.isUser ? .black : .white)
                    .padding(12)
                    .background(message.isUser ? accentColor : cardDark)
                    .cornerRadius(16)
                
                Text(formatTime(message.timestamp))
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            
            if !message.isUser {
                Spacer(minLength: 50)
            }
        }
        .padding(.horizontal)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    NavigationStack {
        ChatView()
    }
}

