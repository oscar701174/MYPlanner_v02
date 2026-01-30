//
//  AppTypography.swift
//  MYPlanner_v02
//
//  Design System - Typography
//

import SwiftUI

extension Font {
    // MARK: - Title Fonts
    static let appTitle = Font.system(size: 28, weight: .bold)
    static let appHeading = Font.system(size: 22, weight: .semibold)
    static let appSubheading = Font.system(size: 17, weight: .semibold)

    // MARK: - Body Fonts
    static let appBody = Font.system(size: 16, weight: .regular)
    static let appBodyMedium = Font.system(size: 16, weight: .medium)

    // MARK: - Caption Fonts
    static let appCaption = Font.system(size: 14, weight: .regular)
    static let appCaptionBold = Font.system(size: 14, weight: .bold)
    static let appCaptionSemibold = Font.system(size: 14, weight: .semibold)

    // MARK: - Small Fonts
    static let appSmall = Font.system(size: 12, weight: .regular)
    static let appSmallSemibold = Font.system(size: 12, weight: .semibold)

    // MARK: - Button Fonts
    static let appButton = Font.system(size: 17, weight: .semibold)
    static let appButtonSmall = Font.system(size: 14, weight: .semibold)

    // MARK: - Tab Bar
    static let appTabBar = Font.system(size: 12, weight: .regular)
    static let appTabBarSelected = Font.system(size: 12, weight: .semibold)

    // MARK: - Score
    static let appScore = Font.system(size: 34, weight: .bold)

    // MARK: - Time
    static let appTime = Font.system(size: 15, weight: .semibold)
}

// MARK: - View Modifier for Typography
struct AppTextStyle: ViewModifier {
    let font: Font
    let color: Color

    func body(content: Content) -> some View {
        content
            .font(font)
            .foregroundColor(color)
    }
}

extension View {
    func appTextStyle(font: Font, color: Color = .textPrimary) -> some View {
        modifier(AppTextStyle(font: font, color: color))
    }
}
