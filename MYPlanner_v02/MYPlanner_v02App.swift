//
//  MYPlanner_v02App.swift
//  MYPlanner_v02
//
//  Created by oscar on 1/29/26.
//

import SwiftUI
import SwiftData

@main
struct MYPlanner_v02App: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
            Word.self,
            PracticeSession.self,
            Schedule.self,
            Expression.self,
            PracticeRecord.self,
            CustomCategory.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
