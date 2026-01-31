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

// 2025-01-30: sampleWords 제거됨
// 실제 SwiftData를 사용하여 데이터 관리
