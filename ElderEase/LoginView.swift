import SwiftUI

struct LoginView: View {
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let cardDark = Color(red: 0.15, green: 0.15, blue: 0.15)
    let accentColor = Color.cyan

    // Public API: parent can observe this or use onLoginSuccess
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var isSecure: Bool = true
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var showSuccess: Bool = false

    // Callback when login succeeds
    var onLoginSuccess: (() -> Void)?

    private let allowedUsername = "GoldPal"
    private let allowedPassword = "pass1"

    var body: some View {
        ZStack {
            // Subtle gradient background
            primaryDark.ignoresSafeArea()

            VStack(spacing: 24) {
                // Logo / Title
                VStack(spacing: 8) {
                    Image(systemName: "eye.circle.fill")
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, accentColor)
                        .font(.system(size: 64))
                        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                    Text("GoldPal")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 3)
                    Text("Welcome back")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.9))
                }
                .padding(.top, 12)

                // Card container
                VStack(spacing: 16) {
                    // Username field
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Username")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.cyan)
                        TextField("Enter username", text: $username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .foregroundColor(.white)
                            .padding(12)
                            .background(cardDark, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(errorMessage != nil && username.isEmpty ? Color.red : Color.white.opacity(0.08), lineWidth: 1)
                            )
                    }

                    // Password field
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Password")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.cyan)
                        HStack {
                            Group {
                                if isSecure {
                                    SecureField("Enter password", text: $password)
                                } else {
                                    TextField("Enter password", text: $password)
                                }
                            }
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .foregroundColor(.white)

                            Button(action: { withAnimation { isSecure.toggle() } }) {
                                Image(systemName: isSecure ? "eye.slash" : "eye")
                                    .foregroundStyle(.secondary)
                            }
                            .accessibilityLabel(isSecure ? "Show password" : "Hide password")
                        }
                        .padding(12)
                        .background(cardDark, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(errorMessage != nil && password.isEmpty ? Color.red : Color.white.opacity(0.08), lineWidth: 1)
                        )
                    }

                    if let errorMessage = errorMessage, !errorMessage.isEmpty {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.yellow)
                            Text(errorMessage)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                        .padding(.horizontal, 4)
                        .transition(.opacity)
                    }

                    Button(action: login) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .tint(.white)
                            }
                            Text("Log In")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 6)
                    }
                    .disabled(isLoading)
                    .buttonStyle(.plain)
                    .accessibilityLabel("Log In")
                }
                .padding(20)
                .background(cardDark, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
                .padding(.horizontal)

                Spacer(minLength: 8)

                Text("By logging in, you agree to the Terms & Privacy Policy.")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.bottom, 8)
            }
            .padding(.top, 40)
            .padding(.bottom, 16)
            .alert("Success", isPresented: $showSuccess, actions: {
                Button("Continue") { onLoginSuccess?() }
            }, message: {
                Text("You are now logged in.")
            })
        }
    }

    private func login() {
        // Basic validation
        guard !username.isEmpty else {
            withAnimation {
                errorMessage = "Username cannot be empty."
            }
            return
        }
        guard !password.isEmpty else {
            withAnimation {
                errorMessage = "Password cannot be empty."
            }
            return
        }

        withAnimation { errorMessage = nil; isLoading = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            let isValid = username == allowedUsername && password == allowedPassword
            isLoading = false
            if isValid {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation { showSuccess = true }
            } else {
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                withAnimation {
                    errorMessage = "Invalid credentials. Try \"GoldPal\" and the correct password."
                }
            }
        }
    }
}

#Preview {
    LoginView(onLoginSuccess: { })
        .preferredColorScheme(.dark)
}
