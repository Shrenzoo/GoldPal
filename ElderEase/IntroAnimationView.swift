import SwiftUI

struct IntroAnimationView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    
    // Animation States
    @State private var phase: Int = 0
    // Phase 0: Scan
    @State private var scannerOffset: CGFloat = -120
    @State private var showScanLines: Bool = false
    
    // Phase 1: Understand
    @State private var particlesOpacity: Double = 0
    @State private var brainScale: CGFloat = 0.5
    
    // Phase 2: Connect (NEW)
    @State private var centerNodeScale: CGFloat = 0
    @State private var peripheralNodesOpacity: Double = 0
    @State private var connectionLinesTrim: CGFloat = 0
    
    // Phase 3: Journal
    @State private var bookScale: CGFloat = 0.5
    @State private var bookOpen: Bool = false
    
    // Phase 4: Welcome
    @State private var showWelcome: Bool = false
    @State private var backgroundHue: Double = 0.6 // Blue-ish start
    
    // Constants
    let accentColor = Color.cyan
    let secondaryAccent = Color.purple
    let primaryDark = Color(red: 0.05, green: 0.05, blue: 0.07)
    
    var body: some View {
        ZStack {
            // Creative Background: Breathing Gradient
            LinearGradient(
                colors: [
                    Color(hue: backgroundHue, saturation: 0.8, brightness: 0.2),
                    Color(hue: backgroundHue + 0.1, saturation: 0.7, brightness: 0.1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .onAppear {
                withAnimation(.easeInOut(duration: 5).repeatForever(autoreverses: true)) {
                    backgroundHue += 0.05
                }
            }
            
            VStack {
                Spacer()
                
                // --- Phase 0: Scanning World ---
                if phase == 0 {
                    VStack(spacing: 30) {
                        ZStack {
                            // Target
                            Image(systemName: "viewfinder")
                                .font(.system(size: 100))
                                .foregroundColor(.white.opacity(0.8))
                                .shadow(color: accentColor, radius: 10)
                            
                            // Moving Laser Line
                            Rectangle()
                                .fill(LinearGradient(colors: [.clear, accentColor, .clear], startPoint: .leading, endPoint: .trailing))
                                .frame(width: 200, height: 4)
                                .offset(y: scannerOffset)
                                .opacity(showScanLines ? 1 : 0)
                                .blur(radius: 2)
                            
                            // Environment hints
                            Image(systemName: "tree")
                                .font(.system(size: 30))
                                .foregroundColor(.green.opacity(0.6))
                                .offset(x: -60, y: 20)
                            Image(systemName: "building.2")
                                .font(.system(size: 30))
                                .foregroundColor(.gray.opacity(0.6))
                                .offset(x: 60, y: -20)
                        }
                        
                        Text("See the world clearly")
                            .font(.title.bold())
                            .foregroundColor(.white)
                            .shadow(radius: 10)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    .transition(.asymmetric(insertion: .opacity, removal: .scale.combined(with: .opacity)))
                }
                
                // --- Phase 1: Processing / Understanding ---
                if phase == 1 {
                    VStack(spacing: 30) {
                        ZStack {
                            // Active particles condensing
                            ForEach(0..<12) { i in
                                Circle()
                                    .fill(accentColor)
                                    .frame(width: 8, height: 8)
                                    .offset(x: CGFloat.random(in: -60...60), y: CGFloat.random(in: -60...60))
                                    .opacity(particlesOpacity)
                                    .scaleEffect(particlesOpacity)
                                    .animation(
                                        .spring(response: 0.5, dampingFraction: 0.5)
                                        .repeatForever(autoreverses: true)
                                        .delay(Double(i) * 0.05),
                                        value: particlesOpacity
                                    )
                            }
                            
                            Image(systemName: "brain.head.profile")
                                .font(.system(size: 90))
                                .foregroundStyle(
                                    LinearGradient(colors: [.white, accentColor], startPoint: .top, endPoint: .bottom)
                                )
                                .scaleEffect(brainScale)
                                .shadow(color: accentColor.opacity(0.5), radius: 20)
                        }
                        
                        Text("Understand every detail")
                            .font(.title.bold())
                            .foregroundColor(.white)
                            .transition(.push(from: .bottom))
                    }
                    .transition(.asymmetric(insertion: .opacity, removal: .opacity))
                }
                
                // --- Phase 2: Connection (NEW) ---
                if phase == 2 {
                    VStack(spacing: 30) {
                        ZStack {
                            // Connection Lines
                            ForEach(0..<6) { i in
                                Rectangle()
                                    .fill(secondaryAccent)
                                    .frame(width: 3, height: 70)
                                    .offset(y: -50)
                                    .rotationEffect(.degrees(Double(i) * 60))
                                    .opacity(peripheralNodesOpacity)
                            }
                            
                            // Peripheral Nodes (People)
                            ForEach(0..<6) { i in
                                Image(systemName: "person.circle.fill")
                                    .font(.title)
                                    .foregroundColor(secondaryAccent.opacity(0.8))
                                    .offset(y: -90)
                                    .rotationEffect(.degrees(Double(i) * 60))
                                    .scaleEffect(peripheralNodesOpacity)
                            }
                            
                            // Center Self
                            Image(systemName: "person.wave.2.fill")
                                .font(.system(size: 70))
                                .foregroundStyle(.white)
                                .padding(20)
                                .background(Circle().fill(secondaryAccent.opacity(0.3)))
                                .scaleEffect(centerNodeScale)
                                .shadow(color: secondaryAccent, radius: 15)
                        }
                        
                        Text("Never feel alone")
                            .font(.title.bold())
                            .foregroundColor(.white)
                            .transition(.move(edge: .bottom))
                        
                        Text("Bridge the distance with shared moments.")
                            .font(.body)
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                            .transition(.opacity)
                    }
                    .transition(.asymmetric(insertion: .scale, removal: .opacity))
                }
                
                // --- Phase 3: Journaling ---
                if phase == 3 {
                    VStack(spacing: 30) {
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: 100))
                            .foregroundStyle(
                                LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .scaleEffect(bookScale)
                            .rotation3DEffect(.degrees(bookOpen ? -10 : 0), axis: (x: 0, y: 1, z: 0))
                            .overlay(
                                Image(systemName: "star.fill")
                                    .font(.largeTitle)
                                    .foregroundColor(.yellow)
                                    .offset(x: 40, y: -40)
                                    .scaleEffect(bookScale > 0.8 ? 1.2 : 0)
                                    .animation(.spring(bounce: 0.6).delay(0.2), value: bookScale)
                            )
                        
                        Text("Keep your memories")
                            .font(.title.bold())
                            .foregroundColor(.white)
                    }
                    .transition(.move(edge: .trailing))
                }
                
                // --- Phase 4: Final Welcome ---
                if showWelcome {
                    VStack(spacing: 25) {
                        Image("download") // App Icon
                            .resizable()
                            .scaledToFit()
                            .frame(width: 160)
                            .shadow(color: accentColor.opacity(0.6), radius: 30)
                            .scaleEffect(1.1)
                            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: showWelcome)
                        
                        VStack(spacing: 12) {
                            Text("GoldPal")
                                .font(.system(size: 48, weight: .heavy))
                                .foregroundStyle(.white)
                            
                            Text("Your AI companion for a clearer world.")
                                .font(.body)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }
                        
                        Button(action: {
                            withAnimation {
                                hasCompletedOnboarding = true
                            }
                        }) {
                            Text("Get Started")
                                .font(.headline.bold())
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Capsule().fill(accentColor))
                                .shadow(color: accentColor.opacity(0.4), radius: 10, x: 0, y: 5)
                        }
                        .padding(.horizontal, 40)
                        .padding(.top, 20)
                    }
                    .transition(.opacity.combined(with: .scale))
                }
                
                Spacer()
            }
        }
        .onAppear {
            startAnimationSequence()
        }
    }
    
    func startAnimationSequence() {
        // Phase 0: Scan (0s - 2.5s)
        showScanLines = true
        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            scannerOffset = 80
        }
        
        // Phase 1: Understand (2.5s - 5.0s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                phase = 1
            }
            withAnimation(.easeIn(duration: 0.5)) {
                particlesOpacity = 1.0
                brainScale = 1.0
            }
        }
        
        // Phase 2: Connect (5.0s - 8.0s) -- NEW PHASE
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.7)) {
                phase = 2
            }
            withAnimation(.easeOut(duration: 0.6)) {
                centerNodeScale = 1.0
            }
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                peripheralNodesOpacity = 1.0
            }
        }
        
        // Phase 3: Journal (8.0s - 10.5s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 8.0) {
            withAnimation(.spring()) {
                phase = 3
                bookScale = 1.0
            }
        }
        
        // Phase 4: Welcome (10.5s+)
        DispatchQueue.main.asyncAfter(deadline: .now() + 10.5) {
            withAnimation(.easeOut(duration: 1.0)) {
                phase = 4 // Hide previous
                showWelcome = true
            }
        }
    }
}

#Preview {
    IntroAnimationView()
}
