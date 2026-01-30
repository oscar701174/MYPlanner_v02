//
//  TabBarView.swift
//  MYPlanner_v02
//
//  Custom tab bar component
//  Independent component with built-in accessibility support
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
        VStack(spacing: 0) {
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
            .padding(.bottom, 34)
        }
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
        case .practice:
            MicrophoneIcon(isSelected: isSelected)
        case .progress:
            ChartIcon(isSelected: isSelected)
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

struct MicrophoneIcon: View {
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Mic head (ellipse)
            Ellipse()
                .fill(isSelected ? Color.accentCyan : Color.textMuted)
                .frame(width: 12, height: 14)

            // Mic stand (rectangle)
            Rectangle()
                .fill(isSelected ? Color.accentCyan : Color.textMuted)
                .frame(width: 4, height: 8)
        }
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
