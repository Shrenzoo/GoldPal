//
//  SplashScreen.swift
//  ElderEase
//
//  Created by Shreyas Pabbathi on 12/3/25.
//

import SwiftUI

struct SplashScreen: View {
    @State private var logoScale: CGFloat = 0.8
    @State private var logoOpacity: Double = 0.0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            Image("download")
                .resizable()
                .scaledToFit()
                .frame(width: 220)
                .scaleEffect(logoScale)
                .opacity(logoOpacity)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                logoOpacity = 1.0
                logoScale = 1.0
            }
        }
    }
}

#Preview {
    SplashScreen()
}



