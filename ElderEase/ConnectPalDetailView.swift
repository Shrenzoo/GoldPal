import SwiftUI

struct ConnectPalDetailView: View {
    let pal: MatchedPal
    @Environment(\.presentationMode) var presentationMode
    
    // --- state ---
    @State private var friendRequestStatus: FriendRequestStatus = .none
    @State private var showSafetyAlert = false
    @State private var showTrustAlert = false
    @State private var showScheduleSuccess = false
    @State private var selectedActivity: String? = nil
    @State private var showCallSheet = false
    
    enum FriendRequestStatus {
        case none
        case pending // Not really used in this instant-accept flow, but good for logic
        case accepted
    }
    
    // --- design constants ---
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let cardBackgroundColor = Color(white: 0.95)
    
    var body: some View {
        ZStack {
            primaryDark.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    
                    // Header / Profile
                    VStack(spacing: 16) {
                        Circle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 100, height: 100)
                            .overlay(Text(String(pal.name.prefix(1))).font(.system(size: 40, weight: .bold)).foregroundColor(.black))
                            .shadow(radius: 5)
                        
                        VStack(spacing: 4) {
                            Text(pal.name)
                                .font(.largeTitle.bold())
                                .foregroundColor(.white)
                            
                            Text("\(pal.age) years old • \(pal.location)")
                                .font(.title3)
                                .foregroundColor(.gray)
                            
                            Text("\(pal.matchPercentage)% Match")
                                .font(.headline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(Color.cyan))
                                .foregroundColor(.white)
                                .padding(.top, 8)
                        }
                    }
                    .padding(.top, 20)
                    
                    // action section (friend Request / chat)
                    VStack(spacing: 16) {
                        if friendRequestStatus == .accepted {
                            HStack(spacing: 16) {
                                // chat button
                                NavigationLink(destination: ConnectPalChatView(pal: pal)) {
                                    VStack(spacing: 8) {
                                        Image(systemName: "message.fill")
                                            .font(.title)
                                        Text("Chat")
                                            .font(.headline)
                                    }
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color.cyan)
                                    .cornerRadius(12)
                                    .shadow(radius: 3)
                                }
                                
                                // call button
                                Button(action: { showCallSheet = true }) {
                                    VStack(spacing: 8) {
                                        Image(systemName: "phone.fill")
                                            .font(.title)
                                        Text("Call")
                                            .font(.headline)
                                    }
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color.green)
                                    .cornerRadius(12)
                                    .shadow(radius: 3)
                                }
                                .fullScreenCover(isPresented: $showCallSheet) {
                                    ConnectPalCallView(pal: pal, isPresented: $showCallSheet)
                                }
                            }
                            .transition(.scale.combined(with: .opacity))
                        } else {
                            Button(action: sendFriendRequest) {
                                Text("Send Friend Request")
                                    .font(.headline.bold())
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.cyan)
                                    .cornerRadius(12)
                                    .shadow(radius: 5)
                            }
                            .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .padding(.horizontal)
                    .animation(.spring(), value: friendRequestStatus)
                    
                    // AI Recommendations
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "sparkles")
                                .foregroundColor(.cyan)
                            Text("AI Recommended Activities")
                                .font(.title2.bold())
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal)
                        
                        // Dynamic activities based on interests (simulated)
                        ForEach(recommendedActivities(), id: \.self) { activity in
                            ActivityCard(activity: activity, isFriend: friendRequestStatus == .accepted) {
                                attemptSchedule(activity)
                            }
                        }
                    }
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
//        .navigationBarBackButtonHidden(true)
        .alert("Safety Check", isPresented: $showSafetyAlert) {
            Button("Yes, we have", role: .none) {
                // Next step
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showTrustAlert = true
                }
            }
            Button("No, not yet", role: .cancel) { }
        } message: {
            Text("Have you chatted or called \(pal.name) through the app before meeting?")
        }
        .alert("Trust Check", isPresented: $showTrustAlert) {
            Button("Yes, I trust them", role: .none) {
                // Success
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showScheduleSuccess = true
                }
            }
            Button("I'm not sure", role: .cancel) { }
        } message: {
            Text("Do you feel comfortable and trust this person enough to schedule an activity together?")
        }
        .alert("Activity Scheduled!", isPresented: $showScheduleSuccess) {
            Button("Great!", role: .cancel) { }
        } message: {
            Text("Your request to '\(selectedActivity ?? "meet")' has been sent. Wait for \(pal.name) to accept!")
        }
    }
    
    // Logic
    private func sendFriendRequest() {
        // Auto-accept for MVP
        withAnimation {
            friendRequestStatus = .accepted
        }
    }
    
    private func attemptSchedule(_ activity: String) {
        selectedActivity = activity
        showSafetyAlert = true
    }
    
    private func recommendedActivities() -> [String] {
        // Specific override for Martha
        if pal.name.contains("Martha") {
            return [
                "You and Martha both enjoy woodworking. There's a class at Woodcraft on Saturdays.",
                "Visit Botanical Gardens",
                "Virtual Garden Tour"
            ]
        }

        // Simple logic based on first interest mostly
        let interest = pal.interests.first ?? "General"
        switch interest {
        case "Gardening": return ["Visit Botanical Gardens", "Plant Swap Meetup", "Virtual Garden Tour"]
        case "Cooking": return ["Swap Recipes Video Call", "Potluck Lunch", "Baking Class Together"]
        case "Walking": return ["Morning Walk in the Park", "Nature Trail Hike", "Mall Walk"]
        case "Music", "Classical Music": return ["Listen to a Concert", "Discuss Favorite Albums", "Virtual Karaoke"]
        default: return ["Coffee & Chat", "Visit Local Museum", "Virtual Book Club"]
        }
    }
}

// MARK: - Components

struct ActionButtonLarge: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title)
                Text(title)
                    .font(.headline)
            }
            .foregroundColor(.black) // or white depending on contrast
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(color)
            .cornerRadius(12)
            .shadow(radius: 3)
        }
    }
}

struct ActivityCard: View {
    let activity: String
    let isFriend: Bool
    let action: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(activity)
                    .font(.headline)
                    .foregroundColor(.black)
                Text("Suggested based on shared interests")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Button(action: action) {
                Text("Schedule")
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(isFriend ? Color.cyan : Color.gray)
                    .cornerRadius(8)
            }
            .disabled(!isFriend)
        }
        .padding()
        .background(Color(white: 0.95))
        .cornerRadius(12)
        .padding(.horizontal)
        .opacity(isFriend ? 1.0 : 0.6) // Visual cue that it's disabled
    }
}
