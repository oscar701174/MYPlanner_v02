//
//  ProgressScreen.swift
//  MYPlanner_v02
//
//  ============================================================
//  UI: 학습 진행 상황 화면 (Tab 3)
//  ============================================================
//
//  사용 위치:
//  - TabBarView에서 "Progress" 탭 선택 시 표시
//
//  주요 기능:
//  - 총 연습 횟수, 연속 학습일, 평균 점수 표시
//  - 주간 학습 차트
//  - 최근 연습 세션 목록
//
//  포함된 컴포넌트:
//  - StatsCardView: 통계 카드 (3개 항목)
//  - StatItemView: 개별 통계 항목
//  - WeeklyChartView: 주간 막대 차트
//  - RecentSessionsView: 최근 세션 목록
//  - SessionCardView: 개별 세션 카드
//
//  2025-01-30 수정사항:
//  - StatusBarView 제거 (iOS 기본 상태 바 사용으로 이중 표시 방지)
//  - Sample data 제거, 실제 SwiftData 쿼리로 교체
//

import SwiftUI
import SwiftData

struct ProgressScreen: View {
    @Binding var selectedTab: Tab
    @State private var showSettingsScreen = false

    // SwiftData 쿼리 - 최신순 정렬
    @Query(sort: \PracticeSession.timestamp, order: .reverse)
    private var allSessions: [PracticeSession]

    // MARK: - Computed Properties (실제 데이터 기반)

    /// 총 연습 횟수
    private var totalPractices: Int {
        allSessions.count
    }

    /// 연속 학습일 (Streak) 계산
    private var streak: Int {
        calculateStreak()
    }

    /// 평균 점수
    private var avgScore: Int {
        guard !allSessions.isEmpty else { return 0 }
        let total = allSessions.reduce(0) { $0 + $1.score }
        return total / allSessions.count
    }

    /// 주간 데이터 (월~일, 각 요일의 평균 점수를 0~1로 정규화)
    private var weeklyData: [CGFloat] {
        calculateWeeklyData()
    }

    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Content (iOS provides the status bar)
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
                        RecentSessionsView(sessions: Array(allSessions.prefix(5)))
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

    // MARK: - Helper Methods

    /// 연속 학습일 계산
    private func calculateStreak() -> Int {
        guard !allSessions.isEmpty else { return 0 }

        let calendar = Calendar.current
        var streak = 0
        var currentDate = calendar.startOfDay(for: Date())

        // 날짜별로 그룹화
        let sessionsByDay = Dictionary(grouping: allSessions) { session in
            calendar.startOfDay(for: session.timestamp)
        }

        // 오늘부터 역순으로 연속된 날짜 카운트
        while sessionsByDay[currentDate] != nil {
            streak += 1
            guard let previousDay = calendar.date(byAdding: .day, value: -1, to: currentDate) else { break }
            currentDate = previousDay
        }

        return streak
    }

    /// 주간 데이터 계산 (월~일)
    private func calculateWeeklyData() -> [CGFloat] {
        let calendar = Calendar.current
        let today = Date()

        // 이번 주 월요일 찾기
        var weekStart = today
        while calendar.component(.weekday, from: weekStart) != 2 { // 2 = Monday
            guard let prevDay = calendar.date(byAdding: .day, value: -1, to: weekStart) else { break }
            weekStart = prevDay
        }
        weekStart = calendar.startOfDay(for: weekStart)

        var weeklyScores: [CGFloat] = Array(repeating: 0, count: 7)

        for dayOffset in 0..<7 {
            guard let dayDate = calendar.date(byAdding: .day, value: dayOffset, to: weekStart) else { continue }
            let dayStart = calendar.startOfDay(for: dayDate)
            guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { continue }

            // 해당 날짜의 세션들
            let daySessions = allSessions.filter { session in
                session.timestamp >= dayStart && session.timestamp < dayEnd
            }

            if !daySessions.isEmpty {
                let avgScore = daySessions.reduce(0) { $0 + $1.score } / daySessions.count
                weeklyScores[dayOffset] = CGFloat(avgScore) / 100.0
            }
        }

        return weeklyScores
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
    let sessions: [PracticeSession]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Sessions")
                .font(.appCaption)
                .fontWeight(.bold)
                .foregroundColor(.textMuted)
                .accessibilityIdentifier(ProgressScreenIdentifiers.recentSessionsTitle)

            if sessions.isEmpty {
                // 데이터가 없을 때 표시
                Text("No practice sessions yet")
                    .font(.appBody)
                    .foregroundColor(.textMuted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
            } else {
                ForEach(Array(sessions.enumerated()), id: \.element.id) { index, session in
                    SessionCardView(
                        title: session.wordExpression,
                        score: "\(session.score)%",
                        date: session.relativeDate
                    )
                    .accessibilityIdentifier("\(ProgressScreenIdentifiers.sessionCard)\(index)")
                }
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
        .modelContainer(for: [PracticeSession.self], inMemory: true)
}
