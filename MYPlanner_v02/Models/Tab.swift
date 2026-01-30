//
//  Tab.swift
//  MYPlanner_v02
//
//  Tab navigation model
//

import Foundation

enum Tab: String, CaseIterable {
    case home = "Home"
    case practice = "Practice"
    case progress = "Progress"

    var iconName: String {
        switch self {
        case .home: return "house.fill"
        case .practice: return "mic.fill"
        case .progress: return "chart.bar.fill"
        }
    }

    var accessibilityIdentifier: String {
        switch self {
        case .home: return "tab_home"
        case .practice: return "tab_practice"
        case .progress: return "tab_progress"
        }
    }
}
