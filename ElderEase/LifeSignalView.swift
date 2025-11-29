//
//  LifeSignalView.swift
//  ElderEase
//
//  Created by Auto-Agent on 11/30/25.
//

import SwiftUI

struct LifeSignalView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.presentationMode) var presentationMode
    
    @AppStorage("emergencyContactName") private var emergencyContactName: String = ""
    @AppStorage("emergencyContactPhone") private var emergencyContactPhone: String = ""
    @AppStorage("lastCheckInDate") private var lastCheckInDate: Double = 0
    @AppStorage("checkInIntervalHours") private var checkInIntervalHours: Double = 48.0
    
    @State private var showingAddContact = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var timeRemainingFormatted: String {
        let lastCheckIn = Date(timeIntervalSince1970: lastCheckInDate)
        let nextCheckIn = lastCheckIn.addingTimeInterval(checkInIntervalHours * 3600)
        let remaining = nextCheckIn.timeIntervalSince(Date())
        
        if remaining <= 0 {
            return "Check-in OVERDUE"
        }
        
        // Simpler, less urgent text
        let hours = Int(remaining) / 3600
        return "Due in \(hours) hours"
    }
    
    var isEmergencyContactSet: Bool {
        !emergencyContactName.isEmpty && !emergencyContactPhone.isEmpty
    }
    
    var body: some View {
        ZStack {
            themeManager.backgroundColor.ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Header
                Text("LifeSignal")
                    .font(themeManager.font(for: .largeTitle).bold())
                    .foregroundColor(themeManager.textColor)
                    .padding(.top, 40)
                
                if !isEmergencyContactSet {
                    // Onboarding / Setup State
                    VStack(spacing: 20) {
                        Image(systemName: "person.crop.circle.badge.exclamationmark")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 80, height: 80)
                            .foregroundColor(themeManager.textColor) // Black/White
                        
                        Text("Add an Emergency Contact")
                            .font(themeManager.font(for: .title2))
                            .foregroundColor(themeManager.textColor)
                            .multilineTextAlignment(.center)
                        
                        Text("We will notify this person if you don't check in.")
                            .font(themeManager.font(for: .body))
                            .foregroundColor(themeManager.textColor.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button(action: { showingAddContact = true }) {
                            Text("Set Contact")
                                .font(themeManager.font(for: .headline))
                                .foregroundColor(themeManager.buttonTextColor) // Black text
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(themeManager.buttonColor) // White btn
                                .cornerRadius(themeManager.buttonCornerRadius)
                        }
                        .padding(.horizontal)
                    }
                    .padding()
                    .background(themeManager.cardColor)
                    .cornerRadius(20)
                    .padding()
                } else {
                    // Active State
                    VStack(spacing: 40) {
                        // Check-in Status
                        VStack(spacing: 12) {
                            Text(timeRemainingFormatted)
                                .font(themeManager.font(for: .title).weight(.heavy))
                                .foregroundColor(themeManager.textColor) // B/W
                            
                            Text("Next Check-In")
                                .font(themeManager.font(for: .subheadline))
                                .foregroundColor(themeManager.textColor.opacity(0.7))
                        }
                        
                        // Check In Button
                        Button(action: {
                            checkIn()
                        }) {
                            ZStack {
                                Circle()
                                    .stroke(themeManager.textColor, lineWidth: 4) // B/W Ring
                                    .background(Circle().fill(themeManager.cardColor)) // Fill with card color
                                    .frame(width: 200, height: 200)
                                    .shadow(color: .white.opacity(0.2), radius: 10)
                                
                                Text("I'm Okay")
                                    .font(themeManager.font(for: .title))
                                    .foregroundColor(themeManager.textColor)
                                    .bold()
                            }
                        }
                        
                        // Emergency Contact Info
                        VStack(spacing: 8) {
                            Text("Emergency Contact:")
                                .font(themeManager.font(for: .caption))
                                .foregroundColor(themeManager.textColor.opacity(0.6))
                            
                            HStack {
                                Text(emergencyContactName)
                                    .font(themeManager.font(for: .headline))
                                    .foregroundColor(themeManager.textColor)
                                
                                Button(action: { showingAddContact = true }) {
                                    Image(systemName: "pencil.circle.fill")
                                        .foregroundColor(themeManager.textColor)
                                }
                            }
                        }
                    }
                }
                
                Spacer()
            }
        }
        .sheet(isPresented: $showingAddContact) {
            AddContactSheet(name: $emergencyContactName, phone: $emergencyContactPhone, isPresented: $showingAddContact, themeManager: themeManager)
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Check-In Successful"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
        }
    }
    
    func checkIn() {
        lastCheckInDate = Date().timeIntervalSince1970
        alertMessage = "You have successfully checked in! Next check-in due in \(Int(checkInIntervalHours)) hours."
        showAlert = true
        if themeManager.isAudioFeedbackEnabled {
            // Play a sound or vibrate (Placeholder)
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
    }
}

struct AddContactSheet: View {
    @Binding var name: String
    @Binding var phone: String
    @Binding var isPresented: Bool
    var themeManager: ThemeManager
    
    @State private var tempName = ""
    @State private var tempPhone = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Who should we notify?")) {
                    TextField("Name (e.g., Sarah)", text: $tempName)
                    KeyboardTypeWrapper(text: $tempPhone)
                }
            }
            .navigationTitle("Emergency Contact")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        name = tempName
                        phone = tempPhone
                        isPresented = false
                    }
                    .disabled(tempName.isEmpty || tempPhone.isEmpty)
                }
            }
        }
        .onAppear {
            tempName = name
            tempPhone = phone
        }
    }
}

// Wrapper for Phone Keyboard (standard SwiftUI modifier)
struct KeyboardTypeWrapper: View {
    @Binding var text: String
    var body: some View {
         TextField("Phone Number", text: $text)
            .keyboardType(.phonePad)
    }
}

struct LifeSignalView_Previews: PreviewProvider {
    static var previews: some View {
        LifeSignalView()
            .environmentObject(ThemeManager())
    }
}
