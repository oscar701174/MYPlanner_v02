//
//  TabBarView.swift
//  MYPlanner_v02
//
//  ============================================================
//  Component: 커스텀 탭 바
//  ============================================================
//
//  사용 위치:
//  - HomeScreen, MyExpressionsScreen, ProgressScreen 하단에 표시
//  - PracticeScreen 하단에 표시
//
//  주요 기능:
//  - 3개 탭 표시 (Home, My Expressions, Progress)
//  - 선택된 탭 상태 관리 (@Binding selectedTab)
//  - 접근성 지원 (accessibilityIdentifier)
//
//  포함된 컴포넌트:
//  - TabBarItem: 개별 탭 버튼
//  - TabBarIcon: 탭별 아이콘 (HomeIcon, StarIcon, ChartIcon)
//  - Triangle: 홈 아이콘의 지붕 모양
//
//  레이아웃:
//  - 상단 패딩: 12pt
//  - 하단 패딩: 8pt (iOS Safe Area가 추가 여백 제공)
//
//  2025-01-30 수정사항:
//  - 하단 패딩 34pt → 8pt로 변경 (Safe Area 중복 방지)
//

import SwiftUI

struct TabBarView: View {
    // MARK: - Properties
    @Binding var selectedTab: Tab
    let accessibilityID: String

    // MARK: - Initializer
    init(selectedTab: Binding<Tab>, accessibilityID: String = "tab_bar") {
        self._selectedTab = selectedTab
        self.accessibilityID = accessibilityID
    }

    // MARK: - Body
    var body: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { tab in
                TabBarItem(
                    tab: tab,
                    isSelected: selectedTab == tab
                ) {
                    selectedTab = tab
                }
            }
        }
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(Color.cardBackground)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(accessibilityID)
    }
}

struct TabBarItem: View {
    let tab: Tab
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                TabBarIcon(tab: tab, isSelected: isSelected)
                    .frame(width: 24, height: 24)

                Text(tab.rawValue)
                    .font(isSelected ? .appTabBarSelected : .appTabBar)
                    .foregroundColor(isSelected ? .accentCyan : .textMuted)
            }
            .frame(maxWidth: .infinity)
        }
        .accessibilityIdentifier(tab.accessibilityIdentifier)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct TabBarIcon: View {
    let tab: Tab
    let isSelected: Bool

    var body: some View {
        switch tab {
        case .home:
            HomeIcon(isSelected: isSelected)
        case .myExpressions:
            StarIcon(isSelected: isSelected)
        case .progress:
            ChartIcon(isSelected: isSelected)
        case .settings:
            SettingsIcon(isSelected: isSelected)
        }
    }
}

// MARK: - Custom Icons

struct HomeIcon: View {
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Roof (triangle)
            Triangle()
                .fill(isSelected ? Color.accentCyan : Color.textMuted)
                .frame(width: 20, height: 10)

            // Base (rectangle)
            Rectangle()
                .fill(isSelected ? Color.accentCyan : Color.textMuted)
                .frame(width: 14, height: 12)
        }
    }
}

struct StarIcon: View {
    let isSelected: Bool

    var body: some View {
        Image(systemName: isSelected ? "star.fill" : "star")
            .font(.system(size: 22))
            .foregroundColor(isSelected ? Color.accentCyan : Color.textMuted)
    }
}

struct ChartIcon: View {
    let isSelected: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            Rectangle()
                .fill(isSelected ? Color.accentCyan : Color.textMuted)
                .frame(width: 5, height: 8)

            Rectangle()
                .fill(isSelected ? Color.accentCyan : Color.textMuted)
                .frame(width: 5, height: 14)

            Rectangle()
                .fill(isSelected ? Color.accentCyan : Color.textMuted)
                .frame(width: 5, height: 20)
        }
    }
}

struct SettingsIcon: View {
    let isSelected: Bool

    var body: some View {
        Image(systemName: isSelected ? "gearshape.fill" : "gearshape")
            .font(.system(size: 22))
            .foregroundColor(isSelected ? Color.accentCyan : Color.textMuted)
    }
}

// MARK: - Triangle Shape

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    VStack {
        Spacer()
        TabBarView(selectedTab: .constant(.home))
    }
    .background(Color.appBackground)
}
