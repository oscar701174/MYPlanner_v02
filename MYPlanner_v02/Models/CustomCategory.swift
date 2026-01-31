//
//  CustomCategory.swift
//  MYPlanner_v02
//
//  SwiftData model for user-defined categories
//  Supports CRUD operations for schedule categories
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class CustomCategory: Identifiable {
    var id: UUID
    var name: String
    var englishName: String
    var iconName: String
    var colorHex: String
    var order: Int
    var isDefault: Bool  // 기본 카테고리는 삭제 불가
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        englishName: String = "",
        iconName: String = "tag.fill",
        colorHex: String = "00D4FF",
        order: Int = 0,
        isDefault: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.englishName = englishName.isEmpty ? name : englishName
        self.iconName = iconName
        self.colorHex = colorHex
        self.order = order
        self.isDefault = isDefault
        self.createdAt = createdAt
    }

    /// SwiftUI Color from hex string
    var color: Color {
        Color(hex: colorHex)
    }

    /// SF Symbol icon name
    var icon: String {
        iconName
    }
}

// MARK: - Default Categories

extension CustomCategory {
    /// 기본 카테고리 생성 (앱 최초 실행 시)
    static func createDefaultCategories() -> [CustomCategory] {
        [
            CustomCategory(
                name: "직장",
                englishName: "Work",
                iconName: "briefcase.fill",
                colorHex: "00D4FF",
                order: 0,
                isDefault: true
            ),
            CustomCategory(
                name: "회의",
                englishName: "Meeting",
                iconName: "person.3.fill",
                colorHex: "00F5D4",
                order: 1,
                isDefault: true
            ),
            CustomCategory(
                name: "개인",
                englishName: "Personal",
                iconName: "person.fill",
                colorHex: "AF52DE",
                order: 2,
                isDefault: true
            ),
            CustomCategory(
                name: "건강",
                englishName: "Health",
                iconName: "heart.fill",
                colorHex: "FF6B8A",
                order: 3,
                isDefault: true
            ),
            CustomCategory(
                name: "기타",
                englishName: "Other",
                iconName: "tag.fill",
                colorHex: "8E8E93",
                order: 4,
                isDefault: true
            )
        ]
    }
}

// MARK: - Available Icons

extension CustomCategory {
    /// 카테고리에 사용 가능한 아이콘 목록
    static let availableIcons: [String] = [
        "briefcase.fill",
        "person.3.fill",
        "person.fill",
        "heart.fill",
        "tag.fill",
        "star.fill",
        "house.fill",
        "car.fill",
        "airplane",
        "book.fill",
        "graduationcap.fill",
        "music.note",
        "film.fill",
        "gamecontroller.fill",
        "fork.knife",
        "cup.and.saucer.fill",
        "cart.fill",
        "creditcard.fill",
        "gift.fill",
        "phone.fill",
        "envelope.fill",
        "calendar",
        "clock.fill",
        "mappin.circle.fill",
        "flag.fill"
    ]

    /// 카테고리에 사용 가능한 색상 목록
    static let availableColors: [String] = [
        "00D4FF",  // Cyan
        "00F5D4",  // Mint
        "FF5A5A",  // Red
        "FF9500",  // Orange
        "FFCC00",  // Yellow
        "34C759",  // Green
        "AF52DE",  // Purple
        "FF6B8A",  // Pink
        "5856D6",  // Indigo
        "8E8E93",  // Gray
        "007AFF",  // Blue
        "FF2D55"   // Magenta
    ]
}
