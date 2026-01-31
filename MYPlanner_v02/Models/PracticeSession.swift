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

    /// 상대적 날짜 표시 (Today, Yesterday, 2 days ago 등)
    var relativeDate: String {
        let calendar = Calendar.current
        let now = Date()

        if calendar.isDateInToday(timestamp) {
            return "Today"
        } else if calendar.isDateInYesterday(timestamp) {
            return "Yesterday"
        } else {
            let components = calendar.dateComponents([.day], from: timestamp, to: now)
            if let days = components.day, days < 7 {
                return "\(days) days ago"
            } else {
                let formatter = DateFormatter()
                formatter.dateFormat = "MMM d"
                return formatter.string(from: timestamp)
            }
        }
    }
}

// 2025-01-30: sampleSessions 제거됨
// 실제 SwiftData를 사용하여 데이터 관리
