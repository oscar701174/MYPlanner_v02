//
//  ProgressScreen.swift
//  MYPlanner_v02
//
//  Progress screen showing learning analytics
//

import SwiftUI

struct ProgressScreen: View {
    @Binding var selectedTab: Tab
    @State private var showSettingsScreen = false

    // Sample data
    let totalPractices = 47
    let streak = 5
    let avgScore = 85
    let weeklyData: [CGFloat] = [0.6, 0.8, 0.4, 0.9, 0.7, 0.0, 0.0]

    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Status Bar
                StatusBarView()
                    .accessibilityIdentifier(ProgressScreenIdentifiers.statusBar)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Header
                        HStack {
                            Text("Progress")
                                .font(.appTitle)
                                .foregroundColor(.textPrimary)
                                .accessibilityIdentifier(ProgressScreenIdentifiers.titleLabel)

                            Spacer()

                            Button {
                                showSettingsScreen = true
                            } label: {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(.textMuted)
                                    .frame(width: 36, height: 36)
                                    .background(Color.cardBackground)
                                    .clipShape(Circle())
                            }
                            .accessibilityIdentifier(ProgressScreenIdentifiers.settingsButton)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 16)

                        // Stats Card
                        StatsCardView(
                            totalPractices: totalPractices,
                            streak: streak,
                            avgScore: avgScore
                        )
                        .accessibilityIdentifier(ProgressScreenIdentifiers.statsCard)
                        .padding(.horizontal, 24)

                        // Weekly Chart
                        WeeklyChartView(data: weeklyData)
                            .accessibilityIdentifier(ProgressScreenIdentifiers.weeklyChartCard)
                            .padding(.horizontal, 24)

                        // Recent Sessions
                        RecentSessionsView()
                            .padding(.horizontal, 24)

                        Spacer()
                            .frame(height: 40)
                    }
                }

                // Tab Bar
                TabBarView(
                    selectedTab: $selectedTab,
                    accessibilityID: ProgressScreenIdentifiers.tabBar
                )
            }
        }
        .accessibilityIdentifier(ProgressScreenIdentifiers.screenContainer)
        .fullScreenCover(isPresented: $showSettingsScreen) {
            SettingsScreen()
        }
    }
}

// MARK: - Stats Card View

struct StatsCardView: View {
    let totalPractices: Int
    let streak: Int
    let avgScore: Int

    var body: some View {
        HStack(spacing: 0) {
            // Total Practices
            StatItemView(
                value: "\(totalPractices)",
                label: "Total Practices",
                valueID: ProgressScreenIdentifiers.totalPracticesValue,
                labelID: ProgressScreenIdentifiers.totalPracticesLabel
            )

            Divider()
                .frame(width: 1, height: 50)
                .background(Color.strokeDark)

            // Streak
            StatItemView(
                value: "\(streak)",
                label: "Day Streak",
                icon: "flame.fill",
                iconColor: .warningYellow,
                valueID: ProgressScreenIdentifiers.streakValue,
                labelID: ProgressScreenIdentifiers.streakLabel
            )

            Divider()
                .frame(width: 1, height: 50)
                .background(Color.strokeDark)

            // Average Score
            StatItemView(
                value: "\(avgScore)%",
                label: "Avg Score",
                valueID: ProgressScreenIdentifiers.avgScoreValue,
                labelID: ProgressScreenIdentifiers.avgScoreLabel
            )
        }
        .padding(.vertical, 16)
        .background(Color.cardBackground)
        .cornerRadius(16)
    }
}

// MARK: - Stat Item View

struct StatItemView: View {
    let value: String
    let label: String
    var icon: String? = nil
    var iconColor: Color = .accentCyan
    let valueID: String
    let labelID: String

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundColor(iconColor)
                }
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.textPrimary)
            }

            Text(label)
                .font(.appSmall)
                .foregroundColor(.textMuted)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Weekly Chart View

struct WeeklyChartView: View {
    let data: [CGFloat]
    private let days = ["M", "T", "W", "T", "F", "S", "S"]
    private let maxHeight: CGFloat = 100

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("This Week")
                .font(.appBodyMedium)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(ProgressScreenIdentifiers.weeklyChartTitle)

            HStack(alignment: .bottom, spacing: 16) {
                ForEach(0..<7, id: \.self) { index in
                    VStack(spacing: 8) {
                        // Bar
                        RoundedRectangle(cornerRadius: 4)
                            .fill(data[index] > 0 ? Color.accentCyan : Color.strokeDark)
                            .frame(width: 24, height: max(8, data[index] * maxHeight))

                        // Day label
                        Text(days[index])
                            .font(.appSmall)
                            .foregroundColor(.textMuted)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: maxHeight + 30, alignment: .bottom)
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(16)
    }
}

// MARK: - Recent Sessions View

struct RecentSessionsView: View {
    // Sample session data
    private let sessions = [
        ("Team Meeting", "92%", "Today"),
        ("Client Presentation", "88%", "Yesterday"),
        ("Weekly Standup", "95%", "2 days ago")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Sessions")
                .font(.appCaption)
                .fontWeight(.bold)
                .foregroundColor(.textMuted)
                .accessibilityIdentifier(ProgressScreenIdentifiers.recentSessionsTitle)

            ForEach(Array(sessions.enumerated()), id: \.offset) { index, session in
                SessionCardView(
                    title: session.0,
                    score: session.1,
                    date: session.2
                )
                .accessibilityIdentifier("\(ProgressScreenIdentifiers.sessionCard)\(index)")
            }
        }
    }
}

// MARK: - Session Card View

struct SessionCardView: View {
    let title: String
    let score: String
    let date: String

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.appBody)
                    .foregroundColor(.textPrimary)

                Text(date)
                    .font(.appSmall)
                    .foregroundColor(.textMuted)
            }

            Spacer()

            Text(score)
                .font(.appSubheading)
                .foregroundColor(.accentMint)
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(12)
    }
}

#Preview {
    ProgressScreen(selectedTab: .constant(.progress))
}
