import SwiftUI

struct ConnectPalSurveyView: View {
    @Binding var isCompleted: Bool
    
    // Theme Constants
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let cardBackgroundColor = Color(white: 0.95)
    let accentColor = Color.white // Was cyan
    
    // State for answers
    @State private var q1_connectionPreference: String = ""
    @State private var q2_topics: Set<String> = []
    @State private var q3_timePreference: String = ""
    @State private var q4_frequency: String = ""
    @State private var q5_personality: String = ""
    @State private var q6_conversationStyle: String = ""
    @State private var q7_goals: Set<String> = []
    @State private var q8_partnerPreference: String = ""
    @State private var q9_comfortLevel: String = ""
    @State private var q10_helpPreference: String = ""
    
    @State private var isSubmitting = false

    var body: some View {
        ZStack {
            primaryDark.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "person.2.wave.2.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(.white)
                            .padding(.bottom, 8)
                        
                        Text("Welcome to ConnectPal")
                            .font(.largeTitle.bold())
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                        
                        Text("Let's get to know you better to find your perfect connection.")
                            .font(.body)
                            .foregroundStyle(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 20)
                    
                    // Questions
                    Group {
                        SingleSelectQuestion(
                            title: "1. How do you prefer to connect with others?",
                            options: ["Talking on the phone", "Messaging at my own pace", "Video calls", "I’m not sure yet"],
                            selection: $q1_connectionPreference
                        )
                        
                        MultiSelectQuestion(
                            title: "2. What are some things you enjoy talking about?",
                            options: ["Family or grandchildren", "Life experiences or memories", "Music or movies", "Cooking or food", "Walking, light exercise, or staying active", "Faith or spirituality", "Reading or writing", "Gardening or nature", "Sports", "Just casual conversation"],
                            selections: $q2_topics
                        )
                        
                        SingleSelectQuestion(
                            title: "3. When do you usually feel most comfortable talking?",
                            options: ["Morning", "Afternoon", "Evening", "No preference"],
                            selection: $q3_timePreference
                        )
                        
                        SingleSelectQuestion(
                            title: "4. How often would you like to connect with someone?",
                            options: ["Every day", "A few times a week", "Once a week", "Occasionally"],
                            selection: $q4_frequency
                        )
                        
                        SingleSelectQuestion(
                            title: "5. How would you describe your personality?",
                            options: ["Very talkative", "Friendly but quiet", "I listen more than I talk", "It depends on the day"],
                            selection: $q5_personality
                        )
                    }
                    
                    Group {
                        SingleSelectQuestion(
                            title: "6. What kind of conversations do you enjoy most?",
                            options: ["Light and friendly chats", "Deep or meaningful conversations", "Sharing life stories", "Mostly listening and keeping company"],
                            selection: $q6_conversationStyle
                        )
                        
                        MultiSelectQuestion(
                            title: "7. What are you hoping to get from ConnectPal?",
                            options: ["Friendship", "Someone to talk to regularly", "Emotional support", "Sharing memories and experiences", "Feeling less alone"],
                            selections: $q7_goals
                        )
                        
                        SingleSelectQuestion(
                            title: "8. Would you prefer to connect with someone who is:",
                            options: ["Around my age", "From my local area", "Has similar hobbies", "Has different life experiences", "No preference"],
                            selection: $q8_partnerPreference
                        )
                        
                        SingleSelectQuestion(
                            title: "9. How comfortable are you meeting new people?",
                            options: ["Very comfortable", "Somewhat comfortable", "A little nervous, but willing", "Not sure yet"],
                            selection: $q9_comfortLevel
                        )
                        
                        SingleSelectQuestion(
                            title: "10. How would you like ConnectPal to help you connect?",
                            options: ["Suggest people I might like", "Let me choose who to talk to", "A mix of both"],
                            selection: $q10_helpPreference
                        )
                    }
                    
                    // Submit Button
                    Button(action: submitSurvey) {
                        HStack {
                            if isSubmitting {
                                ProgressView()
                                    .tint(.black)
                            } else {
                                Text("Find My Pal")
                                    .font(.headline)
                                    .fontWeight(.bold)
                            }
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(accentColor)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                    .disabled(isSubmitting)
                }
                .padding()
            }
        }
    }
    
    private func submitSurvey() {
        // Simulate networking/processing delay
        withAnimation { isSubmitting = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation {
                isSubmitting = false
                isCompleted = true
            }
        }
    }
}

// MARK: - Helper Views

struct SingleSelectQuestion: View {
    let title: String
    let options: [String]
    @Binding var selection: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(.black)
                .fixedSize(horizontal: false, vertical: true)
            
            ForEach(options, id: \.self) { option in
                Button(action: { selection = option }) {
                    HStack {
                        Text(option)
                            .foregroundColor(.black)
                            .multilineTextAlignment(.leading)
                        Spacer()
                        if selection == option {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.black)
                        } else {
                            Image(systemName: "circle")
                                .foregroundColor(.gray)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(selection == option ? Color.black : Color.gray.opacity(0.2), lineWidth: 1)
                    )
                }
            }
        }
        .padding()
        .background(Color(white: 0.95))
        .cornerRadius(12)
    }
}

struct MultiSelectQuestion: View {
    let title: String
    let options: [String]
    @Binding var selections: Set<String>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(.black)
                .fixedSize(horizontal: false, vertical: true)
            
            ForEach(options, id: \.self) { option in
                Button(action: {
                    if selections.contains(option) {
                        selections.remove(option)
                    } else {
                        selections.insert(option)
                    }
                }) {
                    HStack {
                        Text(option)
                            .foregroundColor(.black)
                            .multilineTextAlignment(.leading)
                        Spacer()
                        if selections.contains(option) {
                            Image(systemName: "checkmark.square.fill")
                                .foregroundColor(.black)
                        } else {
                            Image(systemName: "square")
                                .foregroundColor(.gray)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(selections.contains(option) ? Color.black : Color.gray.opacity(0.2), lineWidth: 1)
                    )
                }
            }
        }
        .padding()
        .background(Color(white: 0.95))
        .cornerRadius(12)
    }
}

#Preview {
    ConnectPalSurveyView(isCompleted: .constant(false))
}
