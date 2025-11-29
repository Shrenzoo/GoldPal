//
//  ThemeManager.swift
//  ElderEase
//
//  Created by Auto-Agent on 11/30/25.
//

import SwiftUI
import Combine

class ThemeManager: ObservableObject {
    // MARK: - User Preferences
    @AppStorage("userName") var userName: String = "John"
    
    // 1. High-Contrast Mode
    @AppStorage("isHighContrastEnabled") var isHighContrastEnabled: Bool = false
    
    // 2. Color-Blind Safe Themes
    public enum ColorBlindMode: String, CaseIterable, Identifiable {
        case none = "None"
        case deuteranopia = "Deuteranopia"
        case protanopia = "Protanopia"
        case tritanopia = "Tritanopia"
        var id: String { self.rawValue }
    }
    @AppStorage("colorBlindMode") var colorBlindMode: ColorBlindMode = .none
    
    // 3. Large Text Mode
    public enum TextSize: String, CaseIterable, Identifiable {
        case standard = "Standard"
        case extraLarge = "Extra Large"
        case xxl = "XXL"
        case xxxl = "XXXL"
        var id: String { self.rawValue }
    }
    @AppStorage("textSizeMode") var textSizeMode: TextSize = .standard
    
    // 4. Easy-Read Font Mode
    @AppStorage("useEasyReadFont") var useEasyReadFont: Bool = false
    
    // 5. Large Button / Touch-Assist
    @AppStorage("isTouchAssistEnabled") var isTouchAssistEnabled: Bool = false
    
    // 6. Dark Mode (Elder-Safe) -> Defaulting to TRUE to match original app theme
    @AppStorage("isDarkModeEnabled") var isDarkModeEnabled: Bool = true
    
    // 7. Cognitive-Friendly Mode
    @AppStorage("isCognitiveFriendlyEnabled") var isCognitiveFriendlyEnabled: Bool = false
    
    // 8. Audio + Visual Reinforcement
    @AppStorage("isAudioFeedbackEnabled") var isAudioFeedbackEnabled: Bool = false
    
    // MARK: - Computed Properties for UI
    
    // Colors
    var backgroundColor: Color {
        if isHighContrastEnabled {
            // High Contrast overrides everything
            return isDarkModeEnabled ? .black : .white
        }
        // Original app was strictly Black. "Elder Safe" suggested dark gray, but user wants "as before".
        // We will keep it Black for default dark mode to satisfy "as before".
        return isDarkModeEnabled ? .black : Color(white: 0.98)
    }
    
    var cardColor: Color {
        if isHighContrastEnabled {
            return isDarkModeEnabled ? .black : .white
        }
        // Original card/secondary dark
        return isDarkModeEnabled ? Color(red: 0.15, green: 0.15, blue: 0.15) : .white
    }
    
    var textColor: Color {
        if isHighContrastEnabled {
            return isDarkModeEnabled ? .white : .black
        }
        return isDarkModeEnabled ? .white : .black
    }
    
    var buttonColor: Color {
        if isHighContrastEnabled {
            return isDarkModeEnabled ? .yellow : .black
        }
        
        switch colorBlindMode {
        case .deuteranopia: return Color.blue
        case .protanopia: return Color.blue
        case .tritanopia: return Color.teal
        case .none:
            // User requested "Black and White" theme, removing Cyan.
            // In Dark Mode, buttons should be white/light gray to pop against black.
            return Color(white: 0.9)
        }
    }
    
    var buttonTextColor: Color {
        if isHighContrastEnabled {
            return isDarkModeEnabled ? .black : .white
        }
        // Black text on Light Gray/White buttons
        return .black
    }
    
    // Fonts
    func font(for style: Font.TextStyle) -> Font {
        let sizeMultiplier: CGFloat
        switch textSizeMode {
        case .standard: sizeMultiplier = 1.0
        case .extraLarge: sizeMultiplier = 1.2
        case .xxl: sizeMultiplier = 1.4
        case .xxxl: sizeMultiplier = 1.6
        }
        
        // Base size mapping
        let baseSize: CGFloat
        switch style {
        case .largeTitle: baseSize = 34
        case .title: baseSize = 28
        case .title2: baseSize = 22
        case .title3: baseSize = 20
        case .headline, .body: baseSize = 17
        case .subheadline, .callout: baseSize = 15
        case .footnote, .caption: baseSize = 13
        case .caption2: baseSize = 11
        @unknown default: baseSize = 17
        }
        
        let finalSize = baseSize * sizeMultiplier
        
        // User requested "SF Pro" for headers specifically. 
        // Font.system(design: .default) IS SF Pro.
        // We will force .default design for headers to ensure the crisp SF Pro look,
        // while allowing Easy Read to affect body text if enabled.
        
        let isHeader = [Font.TextStyle.largeTitle, .title, .title2, .title3, .headline].contains(style)
        
        if isHeader {
            // Force SF Pro (Default Design) for headers
            return Font.system(size: finalSize, weight: .bold, design: .default)
        } else {
            // Body text follows preferences
            if useEasyReadFont {
                return Font.system(size: finalSize, weight: .medium, design: .rounded)
            } else {
                return Font.system(size: finalSize, weight: .regular, design: .default)
            }
        }
    }
    
    // Layout
    var buttonHeight: CGFloat {
        if isTouchAssistEnabled { return 64 }
        return 50
    }
    
    var buttonCornerRadius: CGFloat {
        return 16
    }
    
    var iconSize: CGFloat {
        if isTouchAssistEnabled { return 32 }
        return 24
    }
}

