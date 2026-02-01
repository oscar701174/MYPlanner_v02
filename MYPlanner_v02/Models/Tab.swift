//
//  Tab.swift
//  MYPlanner_v02
//
//  Tab navigation model
//

import Foundation

enum Tab: String, CaseIterable {
    case home = "Home"
    case myExpressions = "My Expressions"
    case progress = "Progress"
    case settings = "Settings"

    var iconName: String {
        switch self {
        case .home: return "house.fill"
        case .myExpressions: return "star.fill"
        case .progress: return "chart.bar.fill"
        case .settings: return "gearshape.fill"
        }
    }

    var accessibilityIdentifier: String {
        switch self {
        case .home: return "tab_home"
        case .myExpressions: return "tab_my_expressions"
        case .progress: return "tab_progress"
        case .settings: return "tab_settings"
        }
    }
}
