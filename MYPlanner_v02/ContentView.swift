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

    var body: some View {
        Group {
            switch selectedTab {
            case .home:
                HomeScreen(selectedTab: $selectedTab)
            case .myExpressions:
                MyExpressionsScreen(selectedTab: $selectedTab)
            case .progress:
                ProgressScreen(selectedTab: $selectedTab)
            }
        }
        .onAppear {
            DataSeeder.seedIfNeeded(modelContext: modelContext)
        }
    }
}

#Preview {
    ContentView()
}
