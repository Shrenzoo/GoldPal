import SwiftUI

struct ConnectPalChatView: View {
    let pal: MatchedPal
    @Environment(\.presentationMode) var presentationMode
    
    // theme
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let accentColor = Color.cyan
    
    @State private var messageText: String = ""
    @State private var messages: [Message] = []
    
    @State private var pendingJournalAction: (() -> Void)? = nil
    @State private var showConfirmAlert: Bool = false
    @State private var alertMessage: String = ""
    
    struct Message: Identifiable {
        let id = UUID()
        let text: String
        let isMe: Bool
        let timestamp: Date
    }
    
    var body: some View {
        ZStack {
            primaryDark.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack(spacing: 12) {
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.cyan)
                    }
                    
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 40, height: 40)
                        .overlay(Text(String(pal.name.prefix(1))).font(.headline).foregroundColor(.black))
                    
                    VStack(alignment: .leading) {
                        Text(pal.name)
                            .font(.headline)
                            .foregroundColor(.white)
                        Text("Online")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        // call action could go here or just visual
                    }) {
                        Image(systemName: "phone.fill")
                            .foregroundColor(.cyan)
                    }
                }
                .padding()
                .background(Color(white: 0.15))
                
                // messages List
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(messages) { msg in
                                HStack {
                                    if msg.isMe { Spacer() }
                                    
                                    Text(msg.text)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 10)
                                        .background(msg.isMe ? accentColor : Color(white: 0.2))
                                        .foregroundColor(msg.isMe ? .black : .white)
                                        .cornerRadius(16)
                                        .cornerRadius(msg.isMe ? 2 : 16, corners: .bottomRight)
                                        .cornerRadius(!msg.isMe ? 2 : 16, corners: .bottomLeft)
                                    
                                    if !msg.isMe { Spacer() }
                                }
                                .padding(.horizontal)
                                .id(msg.id)
                            }
                        }
                        .padding(.top)
                    }
                    .onChange(of: messages.count) { _ in
                        if let last = messages.last {
                            withAnimation {
                                proxy.scrollTo(last.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                // input Area
                HStack(spacing: 12) {
                    TextField("Type a message...", text: $messageText)
                        .padding(12)
                        .background(Color(white: 0.2))
                        .cornerRadius(20)
                        .foregroundColor(.white)
                    
                    Button(action: sendMessage) {
                        Image(systemName: "paperplane.fill")
                            .font(.title3)
                            .foregroundColor(messageText.isEmpty ? .gray : accentColor)
                            .padding(8)
                            .background(Color(white: 0.2))
                            .clipShape(Circle())
                    }
                    .disabled(messageText.isEmpty)
                }
                .padding()
                .background(Color(white: 0.1))
            }
        }
        .navigationBarHidden(true)
        .alert("Confirm Journal Change", isPresented: $showConfirmAlert) {
            Button("Cancel", role: .cancel) {
                pendingJournalAction = nil
            }
            Button("Confirm", role: .destructive) {
                pendingJournalAction?()
                pendingJournalAction = nil
            }
        } message: {
            Text(alertMessage)
        }
        .onAppear {
            // initial greeting
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                messages.append(Message(text: "Hi there! I saw we both like \(pal.interests.first ?? "similar things"). How are you?", isMe: false, timestamp: Date()))
            }
        }
    }
    
    private func sendMessage() {
        guard !messageText.isEmpty else { return }
        let text = messageText
        messages.append(Message(text: text, isMe: true, timestamp: Date()))
        messageText = ""
        
        handleJournalCommandIfNeeded(from: text)
        
        // auto reply simulation
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            messages.append(Message(text: "That's wonderful! Tell me more about that.", isMe: false, timestamp: Date()))
        }
    }
    
    private func handleJournalCommandIfNeeded(from input: String) {
        // only proceed if write is enabled
        guard AppSettings.aiJournalWriteEnabled else { return }
        let lower = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if lower.hasPrefix("delete journal ") {
            let id = String(input.dropFirst("delete journal ".count)).trimmingCharacters(in: .whitespaces)
            attemptJournalDeletion(id: id)
        } else if lower.hasPrefix("edit journal ") {
            let remainder = String(input.dropFirst("edit journal ".count))
            // expect format: <id>: <new text>
            if let colonRange = remainder.firstIndex(of: ":") {
                let id = remainder[..<colonRange].trimmingCharacters(in: .whitespaces)
                let newText = remainder[remainder.index(after: colonRange)...].trimmingCharacters(in: .whitespaces)
                attemptJournalEdit(id: String(id), newText: newText)
            }
        }
    }
    
    private func attemptJournalDeletion(id: String) {
        let manager = LocalStorageManager.shared
        guard let entry = manager.journalEntries.first(where: { $0.id == id }) else {
            messages.append(Message(text: "Could not find journal entry with id: \(id)", isMe: false, timestamp: Date()))
            return
        }
        let perform = { manager.deleteJournalEntry(entry); messages.append(Message(text: "Deleted journal entry: \(entry.title)", isMe: false, timestamp: Date())) }
        if AppSettings.aiJournalWriteRequireConfirmation {
            alertMessage = "Delete journal entry ‘\(entry.title)’? This cannot be undone."
            pendingJournalAction = perform
            showConfirmAlert = true
        } else {
            perform()
        }
    }
    
    private func attemptJournalEdit(id: String, newText: String) {
        let manager = LocalStorageManager.shared
        guard var entry = manager.journalEntries.first(where: { $0.id == id }) else {
            messages.append(Message(text: "Could not find journal entry with id: \(id)", isMe: false, timestamp: Date()))
            return
        }
        let perform = {
            entry.text = newText
            manager.updateJournalEntry(entry)
            messages.append(Message(text: "Updated journal entry: \(entry.title)", isMe: false, timestamp: Date()))
        }
        if AppSettings.aiJournalWriteRequireConfirmation {
            alertMessage = "Update journal entry ‘\(entry.title)’ with new text?"
            pendingJournalAction = perform
            showConfirmAlert = true
        } else {
            perform()
        }
    }
}

// helper extension for specific corner radius
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}
