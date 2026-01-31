//
//  CategoryService.swift
//  MYPlanner_v02
//
//  Service for managing custom categories (CRUD operations)
//  Follows Single Responsibility Principle
//

import Foundation
import SwiftData

/// 카테고리 관리 서비스
/// 단일 책임: 카테고리 CRUD 작업만 담당
@MainActor
final class CategoryService {

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Read Operations

    /// 모든 카테고리 조회 (정렬 순서대로)
    func fetchAllCategories() -> [CustomCategory] {
        let descriptor = FetchDescriptor<CustomCategory>(
            sortBy: [SortDescriptor(\.order, order: .forward)]
        )

        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("❌ [CategoryService] Failed to fetch categories: \(error)")
            return []
        }
    }

    /// 카테고리 존재 여부 확인
    func hasCategories() -> Bool {
        let descriptor = FetchDescriptor<CustomCategory>()
        do {
            let count = try modelContext.fetchCount(descriptor)
            return count > 0
        } catch {
            return false
        }
    }

    /// 이름으로 카테고리 찾기
    func findCategory(byName name: String) -> CustomCategory? {
        let descriptor = FetchDescriptor<CustomCategory>(
            predicate: #Predicate { $0.name == name }
        )

        do {
            return try modelContext.fetch(descriptor).first
        } catch {
            return nil
        }
    }

    // MARK: - Create Operations

    /// 새 카테고리 추가
    @discardableResult
    func addCategory(
        name: String,
        englishName: String = "",
        iconName: String = "tag.fill",
        colorHex: String = "00D4FF"
    ) -> CustomCategory? {
        // 중복 이름 체크
        if findCategory(byName: name) != nil {
            print("⚠️ [CategoryService] Category with name '\(name)' already exists")
            return nil
        }

        let maxOrder = fetchAllCategories().map(\.order).max() ?? -1

        let category = CustomCategory(
            name: name,
            englishName: englishName,
            iconName: iconName,
            colorHex: colorHex,
            order: maxOrder + 1,
            isDefault: false
        )

        modelContext.insert(category)
        save()

        print("✅ [CategoryService] Added category: \(name)")
        return category
    }

    /// 기본 카테고리 초기화 (앱 최초 실행 시)
    func initializeDefaultCategories() {
        guard !hasCategories() else {
            print("ℹ️ [CategoryService] Categories already exist, skipping initialization")
            return
        }

        let defaults = CustomCategory.createDefaultCategories()
        for category in defaults {
            modelContext.insert(category)
        }

        save()
        print("✅ [CategoryService] Initialized \(defaults.count) default categories")
    }

    // MARK: - Update Operations

    /// 카테고리 수정
    func updateCategory(
        _ category: CustomCategory,
        name: String? = nil,
        englishName: String? = nil,
        iconName: String? = nil,
        colorHex: String? = nil
    ) {
        if let name = name {
            // 중복 이름 체크 (자기 자신 제외)
            if let existing = findCategory(byName: name), existing.id != category.id {
                print("⚠️ [CategoryService] Category with name '\(name)' already exists")
                return
            }
            category.name = name
        }

        if let englishName = englishName {
            category.englishName = englishName
        }

        if let iconName = iconName {
            category.iconName = iconName
        }

        if let colorHex = colorHex {
            category.colorHex = colorHex
        }

        save()
        print("✅ [CategoryService] Updated category: \(category.name)")
    }

    /// 카테고리 순서 변경
    func reorderCategories(_ categories: [CustomCategory]) {
        for (index, category) in categories.enumerated() {
            category.order = index
        }
        save()
        print("✅ [CategoryService] Reordered \(categories.count) categories")
    }

    // MARK: - Delete Operations

    /// 카테고리 삭제
    /// - 최소 1개의 카테고리는 유지되어야 함
    /// - 해당 카테고리를 사용하는 일정들은 다른 카테고리로 이전됨
    /// - Returns: 삭제 성공 여부
    func deleteCategory(_ category: CustomCategory) -> Bool {
        let allCategories = fetchAllCategories()

        // 최소 1개의 카테고리 유지
        if allCategories.count <= 1 {
            print("⚠️ [CategoryService] Cannot delete last category")
            return false
        }

        // 해당 카테고리를 사용하는 일정들을 다른 카테고리로 이전
        migrateSchedules(from: category)

        modelContext.delete(category)
        save()

        print("✅ [CategoryService] Deleted category: \(category.name)")
        return true
    }

    /// 삭제될 카테고리를 사용하는 일정 개수 조회
    func countSchedulesUsingCategory(_ category: CustomCategory) -> Int {
        let schedules = fetchSchedulesUsingCategory(category)
        return schedules.count
    }

    /// 특정 카테고리를 사용하는 일정 조회
    private func fetchSchedulesUsingCategory(_ category: CustomCategory) -> [Schedule] {
        let descriptor = FetchDescriptor<Schedule>()

        do {
            let allSchedules = try modelContext.fetch(descriptor)
            // 메모리에서 필터링 (SwiftData #Predicate는 optional relationship 비교 제한)
            return allSchedules.filter { $0.customCategory?.id == category.id }
        } catch {
            print("❌ [CategoryService] Failed to fetch schedules: \(error)")
            return []
        }
    }

    /// 카테고리 삭제 시 일정을 다른 카테고리로 이전
    private func migrateSchedules(from category: CustomCategory) {
        // 대체 카테고리 찾기: "기타" > 첫 번째 다른 카테고리
        let fallbackCategory = findFallbackCategory(excluding: category)

        guard let fallback = fallbackCategory else {
            print("⚠️ [CategoryService] No fallback category found")
            return
        }

        // 해당 카테고리를 사용하는 일정 조회
        let schedules = fetchSchedulesUsingCategory(category)

        for schedule in schedules {
            schedule.customCategory = fallback
        }

        if !schedules.isEmpty {
            print("✅ [CategoryService] Migrated \(schedules.count) schedules to '\(fallback.name)'")
        }
    }

    /// 대체 카테고리 찾기 (기타 카테고리 우선)
    private func findFallbackCategory(excluding category: CustomCategory) -> CustomCategory? {
        let allCategories = fetchAllCategories()

        // "기타(Other)" 카테고리 우선
        if let other = allCategories.first(where: { $0.englishName == "Other" && $0.id != category.id }) {
            return other
        }

        // 없으면 첫 번째 다른 카테고리
        return allCategories.first { $0.id != category.id }
    }

    // MARK: - Private

    private func save() {
        do {
            try modelContext.save()
        } catch {
            print("❌ [CategoryService] Failed to save: \(error)")
        }
    }
}
