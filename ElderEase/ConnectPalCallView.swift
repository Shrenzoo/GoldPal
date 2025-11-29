import SwiftUI

struct ConnectPalCallView: View {
    let pal: MatchedPal
    @Binding var isPresented: Bool
    
    // theme
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    
    @State private var timeString = "00:00"
    @State private var timer: Timer? = nil
    @State private var secondsElapsed = 0
    @State private var isMuted = false
    @State private var isSpeaker = false
    
    var body: some View {
        ZStack {
            // background with blur effect or dark gradient
            LinearGradient(gradient: Gradient(colors: [Color.black, Color(red: 0.1, green: 0.2, blue: 0.3)]), startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                
                Spacer()
                
                // profile
                VStack(spacing: 20) {
                    Circle()
                        .fill(Color(white: 0.8))
                        .frame(width: 150, height: 150)
                        .overlay(
                            Text(String(pal.name.prefix(1)))
                                .font(.system(size: 80, weight: .bold))
                                .foregroundColor(.black)
                        )
                        .shadow(color: .black.opacity(0.3), radius: 20)
                    
                    VStack(spacing: 8) {
                        Text(pal.name)
                            .font(.largeTitle.bold())
                            .foregroundColor(.white)
                        
                        Text("Connected")
                            .font(.title3)
                            .foregroundColor(.green)
                            .opacity(0.8)
                        
                        Text(timeString)
                            .font(.title2.monospacedDigit())
                            .foregroundColor(.white)
                            .padding(.top, 8)
                    }
                }
                
                Spacer()
                
                // Controls
                HStack(spacing: 40) {
                    // Mute
                    CallButton(icon: isMuted ? "mic.slash.fill" : "mic.fill", label: "Mute", isSelected: isMuted) {
                        isMuted.toggle()
                    }
                    
                    // end call
                    Button(action: endCall) {
                        Image(systemName: "phone.down.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding(24)
                            .background(Color.red)
                            .clipShape(Circle())
                            .shadow(radius: 10)
                    }
                    
                    // speaker
                    CallButton(icon: isSpeaker ? "speaker.wave.3.fill" : "speaker.fill", label: "Speaker", isSelected: isSpeaker) {
                        isSpeaker.toggle()
                    }
                }
                .padding(.bottom, 60)
            }
        }
        .onAppear {
            startTimer()
        }
        .onDisappear {
            stopTimer()
        }
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            secondsElapsed += 1
            let minutes = secondsElapsed / 60
            let seconds = secondsElapsed % 60
            timeString = String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func endCall() {
        stopTimer()
        isPresented = false
    }
}

struct CallButton: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .frame(width: 60, height: 60)
                    .background(isSelected ? Color.white : Color(white: 0.2))
                    .foregroundColor(isSelected ? .black : .white)
                    .clipShape(Circle())
                
                Text(label)
                    .font(.caption)
                    .foregroundColor(.white)
            }
        }
    }
}
