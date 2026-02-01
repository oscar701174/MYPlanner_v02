//
//  ContentView.swift
//  MYPlanner_v02
//
//  Created by oscar on 1/29/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab: Tab = .home
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                // Main App Content
                mainContent
            } else {
                // Onboarding for first-time users
                OnboardingScreen()
            }
        }
        .onAppear {
            DataSeeder.seedIfNeeded(modelContext: modelContext)
        }
    }

    private var mainContent: some View {
        Group {
            switch selectedTab {
            case .home:
                HomeScreen(selectedTab: $selectedTab)
            case .myExpressions:
                MyExpressionsScreen(selectedTab: $selectedTab)
            case .progress:
                ProgressScreen(selectedTab: $selectedTab)
            case .settings:
                SettingsTabScreen(selectedTab: $selectedTab)
            }
        }
    }
}

#Preview {
    ContentView()
}
