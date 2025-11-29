import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @State private var page: Int = 0

    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let cardDark = Color(red: 0.15, green: 0.15, blue: 0.15)
    let accentColor = Color.cyan

    var body: some View {
        ZStack {
            primaryDark.ignoresSafeArea()
            VStack(spacing: 24) {
                TabView(selection: $page) {
                    VStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 60))
                            .foregroundColor(accentColor)
                        Text("Welcome to GoldPal")
                            .font(.largeTitle.bold())
                            .foregroundColor(.white)
                        Text("Scan, chat, and keep simple notes. We explain things in clear language.")
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .tag(0)

                    VStack(spacing: 16) {
                        Image(systemName: "doc.text.viewfinder")
                            .font(.system(size: 60))
                            .foregroundColor(accentColor)
                        Text("Scan & Understand")
                            .font(.title.bold())
                            .foregroundColor(.white)
                        Text("Use the camera or photos to scan anything. Get a short, friendly explanation.")
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .tag(1)

                    VStack(spacing: 16) {
                        Image(systemName: "book.fill")
                            .font(.system(size: 60))
                            .foregroundColor(accentColor)
                        Text("Journal & Chat")
                            .font(.title.bold())
                            .foregroundColor(.white)
                        Text("Tell the app what to remember. Chat about your scans with context.")
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))

                Spacer()

                Button(action: { hasCompletedOnboarding = true }) {
                    Text("Get Started")
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(accentColor)
                        .cornerRadius(12)
                        .padding(.horizontal, 20)
                }
                .padding(.bottom, 30)
            }
        }
    }
}

#Preview {
    OnboardingView()
}
