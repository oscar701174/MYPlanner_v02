//
//  Category.swift
//  MYPlanner_v02
//
//  Category enum for schedules
//

import Foundation
import SwiftUI

enum Category: String, Codable, CaseIterable, Identifiable {
    case work = "직장"
    case meeting = "회의"
    case personal = "개인"
    case health = "건강"
    case other = "기타"

    var id: String { rawValue }

    var displayName: String { rawValue }

    var englishName: String {
        switch self {
        case .work: return "Work"
        case .meeting: return "Meeting"
        case .personal: return "Personal"
        case .health: return "Health"
        case .other: return "Other"
        }
    }

    var icon: String {
        switch self {
        case .work: return "briefcase.fill"
        case .meeting: return "person.3.fill"
        case .personal: return "person.fill"
        case .health: return "heart.fill"
        case .other: return "tag.fill"
        }
    }

    var color: Color {
        switch self {
        case .work: return .accentCyan
        case .meeting: return .accentMint
        case .personal: return .purple
        case .health: return .pink
        case .other: return .textSecondary
        }
    }
}
