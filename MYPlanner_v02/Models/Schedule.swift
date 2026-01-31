//
//  Schedule.swift
//  MYPlanner_v02
//
//  SwiftData model for schedules (일정)
//  Flow: Schedule → AI generates Expressions → Practice
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class Schedule: Identifiable {
    var id: UUID
    var title: String
    var date: Date
    var categoryRaw: String
    var memo: String
    var createdAt: Date

    /// CustomCategory 참조 (옵셔널 - 마이그레이션 호환성)
    var customCategory: CustomCategory?

    /// 이 일정에서 생성된 영어 표현들
    @Relationship(deleteRule: .cascade, inverse: \Expression.schedule)
    var expressions: [Expression] = []

    /// 기존 enum Category (하위 호환성 유지)
    var category: Category {
        get { Category(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    /// 카테고리 이름 (CustomCategory 우선, 없으면 기존 Category)
    var categoryName: String {
        customCategory?.name ?? category.displayName
    }

    /// 카테고리 영문명
    var categoryEnglishName: String {
        customCategory?.englishName ?? category.englishName
    }

    /// 카테고리 아이콘
    var categoryIcon: String {
        customCategory?.iconName ?? category.icon
    }

    /// 카테고리 색상
    var categoryColor: Color {
        customCategory?.color ?? category.color
    }

    init(
        id: UUID = UUID(),
        title: String,
        date: Date = Date(),
        category: Category = .other,
        customCategory: CustomCategory? = nil,
        memo: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.date = date
        self.categoryRaw = category.rawValue
        self.customCategory = customCategory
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

// 2025-01-30: sampleSchedules 제거됨
// 실제 SwiftData를 사용하여 데이터 관리
