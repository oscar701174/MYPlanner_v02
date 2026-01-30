//
//  Schedule.swift
//  MYPlanner_v02
//
//  SwiftData model for schedules (일정)
//  Flow: Schedule → AI generates Expressions → Practice
//

import Foundation
import SwiftData

@Model
final class Schedule: Identifiable {
    var id: UUID
    var title: String
    var date: Date
    var categoryRaw: String
    var memo: String
    var createdAt: Date

    /// 이 일정에서 생성된 영어 표현들
    @Relationship(deleteRule: .cascade, inverse: \Expression.schedule)
    var expressions: [Expression] = []

    var category: Category {
        get { Category(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        title: String,
        date: Date = Date(),
        category: Category = .other,
        memo: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.date = date
        self.categoryRaw = category.rawValue
        self.memo = memo
        self.createdAt = createdAt
    }
}

// MARK: - Expression Helpers

extension Schedule {
    /// 표현이 있는지 확인
    var hasExpressions: Bool {
        !expressions.isEmpty
    }

    /// 즐겨찾기된 표현들
    var favoriteExpressions: [Expression] {
        expressions.filter { $0.isFavorite }
    }

    /// 연습한 표현들
    var practicedExpressions: [Expression] {
        expressions.filter { $0.isPracticed }
    }

    /// 연습 진행률 (0.0 ~ 1.0)
    var practiceProgress: Double {
        guard hasExpressions else { return 0.0 }
        return Double(practicedExpressions.count) / Double(expressions.count)
    }
}

// MARK: - Date Helpers

extension Schedule {
    /// 오늘 일정인지 확인
    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    /// 지난 일정인지 확인
    var isPast: Bool {
        date < Calendar.current.startOfDay(for: Date())
    }

    /// 다가오는 일정인지 확인
    var isUpcoming: Bool {
        date >= Calendar.current.startOfDay(for: Date())
    }

    /// 표시용 날짜 문자열
    var displayDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: date)
    }
}

// MARK: - Sample Data

extension Schedule {
    static var sampleSchedules: [Schedule] {
        [
            {
                let schedule = Schedule(
                    title: "제품 회의 준비",
                    date: Date(),
                    category: .meeting,
                    memo: "Q1 제품 로드맵 발표"
                )
                return schedule
            }(),
            {
                let schedule = Schedule(
                    title: "요가 수업",
                    date: Calendar.current.date(byAdding: .day, value: 1, to: Date())!,
                    category: .health,
                    memo: "오후 6시 수업"
                )
                return schedule
            }(),
            {
                let schedule = Schedule(
                    title: "팀 점심 식사",
                    date: Calendar.current.date(byAdding: .day, value: 2, to: Date())!,
                    category: .work,
                    memo: "신입 환영회"
                )
                return schedule
            }()
        ]
    }
}
