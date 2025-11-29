//
//  AuthView.swift
//  ElderEase
//
//  Created by Shreyas Pabbathi on 12/4/25.
//

import SwiftUI
import FirebaseAuth

struct AuthView: View {
    // MARK: - State
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isLoginMode: Bool = true
    @State private var isLoading: Bool = false
    @State private var errorMessage: String = ""
    
    @Environment(\.dismiss) var dismiss // for closing the auth screen
    
    // MARK: - design constants
    let primaryDark = Color.black
    let accentColor = Color.cyan
    let cardDark = Color(red: 0.15, green: 0.15, blue: 0.15)
    let fieldHeight: CGFloat = 55
    
    // MARK: - firebase handler
    func handleAuthAction() {
        isLoading = true
        errorMessage = ""
        
        if isLoginMode {
            // LOGIN FLOW
            FirebaseAuthService.shared.login(email: email, password: password) { result in
                DispatchQueue.main.async {
                    self.isLoading = false
                    switch result {
                    case .success(let user):
                        print("🔥 Logged in: \(user.uid)")
                        dismiss()  // Go back to MainTabView
                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                    }
                }
            }
        } else {
            // SIGN UP FLOW
            FirebaseAuthService.shared.signUp(email: email, password: password) { result in
                DispatchQueue.main.async {
                    self.isLoading = false
                    switch result {
                    case .success(let user):
                        print("🔥 Signed up: \(user.uid)")
                        dismiss()
                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }
    
    // MARK: - UI
    var body: some View {
        ZStack {
            primaryDark.ignoresSafeArea()
            
            VStack(spacing: 30) {
                
                // MARK: - title
                VStack(spacing: 6) {
                    Text(isLoginMode ? "Welcome Back!" : "Create Account")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                    
                    Text("Your smart app companion.")
                        .font(.headline)
                        .foregroundColor(.gray)
                }
                
                // MARK: - error Message
                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                // MARK: - input Fields
                VStack(spacing: 15) {
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .padding()
                        .frame(height: fieldHeight)
                        .background(cardDark)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    
                    SecureField("Password", text: $password)
                        .padding()
                        .frame(height: fieldHeight)
                        .background(cardDark)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 20)
                
                // MARK: - button
                Button(action: handleAuthAction) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .black))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(accentColor)
                            .cornerRadius(12)
                    } else {
                        Text(isLoginMode ? "Log In" : "Sign Up")
                            .font(.title3.weight(.semibold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                (email.isEmpty || password.isEmpty) ? Color.gray : accentColor
                            )
                            .cornerRadius(12)
                    }
                }
                .disabled(email.isEmpty || password.isEmpty || isLoading)
                .padding(.horizontal, 20)
                
                // MARK: - toggle Mode
                Button {
                    isLoginMode.toggle()
                    email = ""
                    password = ""
                    errorMessage = ""
                } label: {
                    Text(isLoginMode ? "New user? Sign Up" : "Already have an account? Log In")
                        .font(.subheadline)
                        .foregroundColor(accentColor)
                }
                
                Spacer()
            }
            .padding(.top, 40)
        }
    }
}

#Preview {
    AuthView()
}
