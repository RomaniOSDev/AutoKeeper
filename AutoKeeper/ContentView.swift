//
//  ContentView.swift
//  AutoKeeper
//
//  Created by Роман Главацкий on 20.11.2025.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    var body: some View {
        if hasSeenOnboarding {
            GarageView()
        } else {
            OnboardingView()
        }
    }
}

#Preview {
    ContentView()
}
