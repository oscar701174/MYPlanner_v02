//
//  PracticeSession.swift
//  MYPlanner_v02
//
//  SwiftData model for tracking practice sessions
//

import Foundation
import SwiftData

@Model
final class PracticeSession {
    var wordExpression: String
    var score: Int
    var duration: TimeInterval
    var timestamp: Date
    var stressAccuracy: Double
    var pronunciationAccuracy: Double

    init(
        wordExpression: String,
        score: Int,
        duration: TimeInterval,
        stressAccuracy: Double = 0.0,
        pronunciationAccuracy: Double = 0.0
    ) {
        self.wordExpression = wordExpression
        self.score = score
        self.duration = duration
        self.timestamp = Date()
        self.stressAccuracy = stressAccuracy
        self.pronunciationAccuracy = pronunciationAccuracy
    }
}

extension PracticeSession {
    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }

    var dayOfWeek: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: timestamp)
    }
}

extension PracticeSession {
    static var sampleSessions: [PracticeSession] {
        let calendar = Calendar.current
        return [
            PracticeSession(
                wordExpression: "Serendipity",
                score: 92,
                duration: 45,
                stressAccuracy: 0.95,
                pronunciationAccuracy: 0.89
            ),
            {
                let session = PracticeSession(
                    wordExpression: "Ephemeral",
                    score: 78,
                    duration: 62,
                    stressAccuracy: 0.80,
                    pronunciationAccuracy: 0.76
                )
                session.timestamp = calendar.date(byAdding: .hour, value: -2, to: Date()) ?? Date()
                return session
            }(),
            {
                let session = PracticeSession(
                    wordExpression: "Ubiquitous",
                    score: 65,
                    duration: 55,
                    stressAccuracy: 0.68,
                    pronunciationAccuracy: 0.62
                )
                session.timestamp = calendar.date(byAdding: .day, value: -1, to: Date()) ?? Date()
                return session
            }(),
            {
                let session = PracticeSession(
                    wordExpression: "Paradigm",
                    score: 85,
                    duration: 38,
                    stressAccuracy: 0.88,
                    pronunciationAccuracy: 0.82
                )
                session.timestamp = calendar.date(byAdding: .day, value: -2, to: Date()) ?? Date()
                return session
            }()
        ]
    }
}
