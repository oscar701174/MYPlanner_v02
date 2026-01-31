//
//  DataSeeder.swift
//  MYPlanner_v02
//
//  ============================================================
//  Service: 앱 초기 설정 (Sample Data 제거됨)
//  ============================================================
//
//  2025-01-30: Sample data seeding 제거
//  - 새 앱 설치 시 빈 상태로 시작
//  - 사용자가 직접 데이터 생성
//

import Foundation
import SwiftData

struct DataSeeder {
    private static let hasSeededKey = "hasSeededInitialData"

    /// 앱 초기 설정 (현재는 빈 함수 - sample data 없음)
    static func seedIfNeeded(modelContext: ModelContext) {
        // 2025-01-30: Sample data seeding 제거
        // 새 앱 설치 시 빈 상태로 시작
        // 사용자가 Calendar에서 일정 추가 → AI로 표현 생성 → 연습
    }

    /// Resets seeding flag (for testing purposes)
    static func resetSeedingFlag() {
        UserDefaults.standard.removeObject(forKey: hasSeededKey)
    }
}
