//
//  DataSeeder.swift
//  MYPlanner_v02
//
//  Seeds initial sample data on first launch
//

import Foundation
import SwiftData

struct DataSeeder {
    private static let hasSeededKey = "hasSeededInitialData"

    static func seedIfNeeded(modelContext: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: hasSeededKey) else {
            return
        }

        seedSampleWords(modelContext: modelContext)
        seedSampleSessions(modelContext: modelContext)

        UserDefaults.standard.set(true, forKey: hasSeededKey)
    }

    private static func seedSampleWords(modelContext: ModelContext) {
        let calendar = Calendar.current
        let today = Date()

        let sampleWords: [(expression: String, translation: String, phonetic: String, status: LearningStatus, practiceCount: Int, bestScore: Int, scheduledOffset: Int?)] = [
            ("Serendipity", "Finding good things by chance", "/ˌserənˈdɪpɪti/", .mastered, 12, 92, nil),
            ("Ephemeral", "Lasting a very short time", "/ɪˈfemərəl/", .learning, 5, 75, 0),
            ("Ubiquitous", "Present everywhere", "/juːˈbɪkwɪtəs/", .needsWork, 3, 58, 1),
            ("Mellifluous", "Sweet sounding", "/məˈlɪfluəs/", .notStarted, 0, 0, 2),
            ("Paradigm", "A typical example or pattern", "/ˈpærəˌdaɪm/", .learning, 7, 81, 0),
            ("Eloquent", "Fluent and persuasive", "/ˈeləkwənt/", .learning, 4, 70, 3),
            ("Resilient", "Able to recover quickly", "/rɪˈzɪliənt/", .mastered, 15, 95, nil),
            ("Pragmatic", "Dealing with things sensibly", "/præɡˈmætɪk/", .needsWork, 2, 45, 1),
            ("Benevolent", "Well-meaning and kindly", "/bəˈnevələnt/", .notStarted, 0, 0, 4),
            ("Meticulous", "Very careful and precise", "/məˈtɪkjələs/", .learning, 6, 78, 2)
        ]

        for wordData in sampleWords {
            let word = Word(
                expression: wordData.expression,
                translation: wordData.translation,
                phonetic: wordData.phonetic,
                status: wordData.status,
                scheduledDate: wordData.scheduledOffset.map { calendar.date(byAdding: .day, value: $0, to: today) } ?? nil
            )
            word.practiceCount = wordData.practiceCount
            word.bestScore = wordData.bestScore

            if wordData.practiceCount > 0 {
                word.lastPracticed = calendar.date(byAdding: .day, value: -wordData.practiceCount / 2, to: today)
            }

            modelContext.insert(word)
        }
    }

    private static func seedSampleSessions(modelContext: ModelContext) {
        let calendar = Calendar.current
        let today = Date()

        let sampleSessions: [(expression: String, score: Int, duration: TimeInterval, dayOffset: Int, hourOffset: Int)] = [
            ("Serendipity", 92, 45, 0, -1),
            ("Paradigm", 81, 38, 0, -3),
            ("Ephemeral", 75, 62, -1, -2),
            ("Resilient", 95, 30, -1, -5),
            ("Ubiquitous", 58, 55, -2, -1),
            ("Eloquent", 70, 48, -2, -4),
            ("Meticulous", 78, 42, -3, -2),
            ("Serendipity", 88, 40, -3, -6),
            ("Pragmatic", 45, 70, -4, -3),
            ("Paradigm", 76, 44, -5, -1)
        ]

        for sessionData in sampleSessions {
            let session = PracticeSession(
                wordExpression: sessionData.expression,
                score: sessionData.score,
                duration: sessionData.duration,
                stressAccuracy: Double(sessionData.score) / 100.0 * 0.95,
                pronunciationAccuracy: Double(sessionData.score) / 100.0 * 0.90
            )

            if let date = calendar.date(byAdding: .day, value: sessionData.dayOffset, to: today),
               let finalDate = calendar.date(byAdding: .hour, value: sessionData.hourOffset, to: date) {
                session.timestamp = finalDate
            }

            modelContext.insert(session)
        }
    }

    /// Resets seeding flag (for testing purposes)
    static func resetSeedingFlag() {
        UserDefaults.standard.removeObject(forKey: hasSeededKey)
    }
}
