//
//  Word.swift
//  MYPlanner_v02
//
//  SwiftData model for vocabulary words/expressions
//

import Foundation
import SwiftData

enum LearningStatus: String, Codable, CaseIterable {
    case notStarted = "Not Started"
    case learning = "Learning"
    case needsWork = "Needs Work"
    case mastered = "Mastered"

    var displayName: String { rawValue }

    var sortOrder: Int {
        switch self {
        case .needsWork: return 0
        case .learning: return 1
        case .notStarted: return 2
        case .mastered: return 3
        }
    }
}

@Model
final class Word {
    var expression: String
    var translation: String
    var phonetic: String
    var statusRaw: String
    var practiceCount: Int
    var lastPracticed: Date?
    var scheduledDate: Date?
    var bestScore: Int
    var createdAt: Date

    var status: LearningStatus {
        get { LearningStatus(rawValue: statusRaw) ?? .notStarted }
        set { statusRaw = newValue.rawValue }
    }

    init(
        expression: String,
        translation: String = "",
        phonetic: String = "",
        status: LearningStatus = .notStarted,
        scheduledDate: Date? = nil
    ) {
        self.expression = expression
        self.translation = translation
        self.phonetic = phonetic
        self.statusRaw = status.rawValue
        self.practiceCount = 0
        self.lastPracticed = nil
        self.scheduledDate = scheduledDate
        self.bestScore = 0
        self.createdAt = Date()
    }
}

extension Word {
    static var sampleWords: [Word] {
        [
            {
                let word = Word(expression: "Serendipity", translation: "Finding good things by chance", phonetic: "/ˌserənˈdɪpɪti/", status: .mastered)
                word.practiceCount = 12
                word.bestScore = 92
                word.lastPracticed = Calendar.current.date(byAdding: .day, value: -1, to: Date())
                return word
            }(),
            {
                let word = Word(expression: "Ephemeral", translation: "Lasting a very short time", phonetic: "/ɪˈfemərəl/", status: .learning)
                word.practiceCount = 5
                word.bestScore = 75
                word.lastPracticed = Calendar.current.date(byAdding: .day, value: -2, to: Date())
                return word
            }(),
            {
                let word = Word(expression: "Ubiquitous", translation: "Present everywhere", phonetic: "/juːˈbɪkwɪtəs/", status: .needsWork)
                word.practiceCount = 3
                word.bestScore = 58
                word.lastPracticed = Calendar.current.date(byAdding: .day, value: -3, to: Date())
                return word
            }(),
            {
                let word = Word(expression: "Mellifluous", translation: "Sweet sounding", phonetic: "/məˈlɪfluəs/", status: .notStarted)
                word.practiceCount = 0
                word.bestScore = 0
                return word
            }(),
            {
                let word = Word(expression: "Paradigm", translation: "A typical example or pattern", phonetic: "/ˈpærəˌdaɪm/", status: .learning)
                word.practiceCount = 7
                word.bestScore = 81
                word.lastPracticed = Date()
                return word
            }()
        ]
    }
}
