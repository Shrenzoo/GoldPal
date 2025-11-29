//
//  ConnectPal.swift
//  ElderEase
//
//  Created by Shreyas Pabbathi on 11/30/25.
//
import SwiftUI

// global Definition
struct MatchedPal: Identifiable {
    let id = UUID()
    let name: String
    let age: Int
    let location: String
    let interests: [String]
    let matchPercentage: Int
    let imageName: String // Placeholder for avatar
}

struct ConnectPalView: View {
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("hasCompletedConnectPalSurvey") private var hasCompletedSurvey: Bool = false
    
    //  design Constants
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let accentColor = Color.cyan
    let cardBackgroundColor = Color(white: 0.95)
    let cardCornerRadius: CGFloat = 12
    
    // matched Pals Data
    @State private var matchedPals: [MatchedPal] = []


    var body: some View {
        Group {
            if !hasCompletedSurvey {
                ConnectPalSurveyView(isCompleted: $hasCompletedSurvey)
                    .transition(.opacity)
            } else {
                mainContentView
                    .transition(.move(edge: .trailing))
            }
        }
        .animation(.easeInOut, value: hasCompletedSurvey)
        .onAppear {
            if matchedPals.isEmpty {
                matchedPals = generateMatches()
            }
        }
    }
    
    var mainContentView: some View {
        ZStack {
            primaryDark.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // header
                    HStack {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image(systemName: "chevron.left")
                                .foregroundColor(.white)
                                .font(.title3)
                                .padding()
                        }
                        
                        Text("CONNECT PAL")
                            .font(.largeTitle)
                            .fontWeight(.heavy)
                            .foregroundColor(.white)
                        
                        Spacer()
                    }
                    .padding(.top, 10)

                    Text("Your Matches")
                        .font(.title2.bold())
                        .foregroundColor(.cyan)
                        .padding(.leading, 20)
                        
                    Text("Based on your survey, we found these great companions for you!")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding(.horizontal, 20)

                    // matches List
                    ForEach(matchedPals) { pal in
                        NavigationLink(destination: ConnectPalDetailView(pal: pal)) {
                            InfoCard {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Circle()
                                            .fill(Color.gray.opacity(0.3))
                                            .frame(width: 50, height: 50)
                                            .overlay(Text(String(pal.name.prefix(1))).font(.title2.bold()).foregroundColor(.black))
                                        
                                        VStack(alignment: .leading) {
                                            Text(pal.name)
                                                .font(.headline)
                                                .foregroundColor(.black)
                                            Text("\(pal.age) years old • \(pal.location)")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                        
                                        Spacer()
                                        
                                        Text("\(pal.matchPercentage)% Match")
                                            .font(.caption.bold())
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Capsule().fill(Color.cyan))
                                    }
                                    
                                    Divider()
                                    
                                    Text("Shared Interests")
                                        .font(.caption.weight(.semibold))
                                        .foregroundColor(.gray)
                                    
                                    FlowLayout(spacing: 8) {
                                        ForEach(pal.interests, id: \.self) { interest in
                                            ChipView(text: interest)
                                        }
                                    }
                                    
                                    HStack(spacing: 12) {
                                        // visual only info badges now, actions moved to detail
                                        HStack {
                                            Image(systemName: "message.fill")
                                            Text("Chat Available")
                                        }
                                        .font(.caption)
                                        .foregroundColor(.cyan)
                                        
                                        Spacer()
                                        
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.gray)
                                    }
                                    .padding(.top, 8)
                                }
                            }
                        }
                    }
                    
                    // footer / more Info
                    InfoCard(title: "Conversation Starters") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Try asking your new pal:")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            
                            HStack {
                                Image(systemName: "quote.bubble.fill")
                                    .foregroundColor(.cyan)
                                Text("What was your favorite trip you've ever taken?")
                                    .font(.body)
                                    .italic()
                                    .foregroundColor(.black)
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    Spacer().frame(height: 40)
                }
            }
        }
        .navigationBarHidden(true)
    }
    
    func InfoCard<Content: View>(title: String? = nil, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if let title = title {
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                    .padding(.bottom, 4)
            }
            content()
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackgroundColor)
        .cornerRadius(cardCornerRadius)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 3)
        .padding(.horizontal)
    }
    
    // --- mock matching logic ---
    func generateMatches() -> [MatchedPal] {
        let cityNames = ["New York, NY", "Austin, TX", "Chicago, IL", "San Francisco, CA", "Seattle, WA", "Miami, FL"]
        let allInterests = ["Gardening", "Classical Music", "History", "Painting", "Walking", "Cooking", "Reading", "Travel", "Technology", "Knitting"]
        
        // Mock data generator
        return [
            MatchedPal(name: "Martha", age: 72, location: cityNames.randomElement()!, interests: ["Woodworking", "Gardening", "Painting"], matchPercentage: 95, imageName: ""),
            MatchedPal(name: "Robert", age: 75, location: cityNames.randomElement()!, interests: Array(allInterests.shuffled().prefix(3)), matchPercentage: 88, imageName: ""),
            MatchedPal(name: "Alice", age: 68, location: cityNames.randomElement()!, interests: Array(allInterests.shuffled().prefix(3)), matchPercentage: 82, imageName: ""),
        ]
    }
}

// helper for flow layout of chips
struct FlowLayout: Layout {
    var spacing: CGFloat
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        if rows.isEmpty { return .zero }
        return CGSize(width: proposal.width ?? 0, height: rows.last!.maxY)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        for row in rows {
            for element in row.elements {
                element.subview.place(at: CGPoint(x: bounds.minX + element.x, y: bounds.minY + element.y), proposal: proposal)
            }
        }
    }
    
    struct Row {
        var elements: [Element]
        var maxY: CGFloat
    }
    
    struct Element {
        var subview: LayoutSubview
        var x: CGFloat
        var y: CGFloat
    }
    
    func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var currentRowMaxHeight: CGFloat = 0
        var currentElements: [Element] = []
        
        let maxWidth = proposal.width ?? 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            
            if currentX + size.width > maxWidth {
                // New row
                rows.append(Row(elements: currentElements, maxY: currentY + currentRowMaxHeight))
                currentX = 0
                currentY += currentRowMaxHeight + spacing
                currentRowMaxHeight = 0
                currentElements = []
            }
            
            currentElements.append(Element(subview: subview, x: currentX, y: currentY))
            currentX += size.width + spacing
            currentRowMaxHeight = max(currentRowMaxHeight, size.height)
        }
        
        if !currentElements.isEmpty {
            rows.append(Row(elements: currentElements, maxY: currentY + currentRowMaxHeight))
        }
        
        return rows
    }
}

// MARK: Supporting Views
struct PalRow: View {
    let name: String
    let relationship: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(name).fontWeight(.semibold).foregroundColor(.black)
                Text(relationship).font(.subheadline).foregroundColor(.gray)
            }
            Spacer()
            ActionButtonSmall(title: "Call", color: .white) { print("Calling \(name)") }
            ActionButtonSmall(title: "Message", color: .white) { print("Messaging \(name)") }
        }
    }
}

struct ActionButtonSmall: View {
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.black)
                .padding(.horizontal, 15)
                .padding(.vertical, 8)
                .background(color)
                .cornerRadius(8)
        }
    }
}

struct ChipView: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(.black)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(white: 0.85))
            .cornerRadius(15)
    }
}

struct ActivityItem: View {
    let iconName: String
    let label: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: iconName)
                .font(.title2)
                .foregroundColor(.cyan)
            
            Text(label)
                .font(.subheadline)
                .foregroundColor(.black)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onTapGesture {
            print("Tapped activity: \(label)")
        }
    }
}

#Preview {
    NavigationStack {
        ConnectPalView()
    }
}

