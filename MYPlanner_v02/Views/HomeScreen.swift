//
//  HomeScreen.swift
//  MYPlanner_v02
//
//  ============================================================
//  UI: 메인 홈 화면 (Tab 1)
//  ============================================================
//
//  사용 위치:
//  - TabBarView에서 "Home" 탭 선택 시 표시
//  - 앱 시작 시 기본 화면
//
//  주요 기능:
//  - 시간대별 인사말 표시 (Good morning/afternoon/evening)
//  - 오늘의 표현 카드 표시
//  - 주간 일정 표시 (Weekly Schedule)
//  - Calendar 섹션으로 이동
//
//  포함된 컴포넌트:
//  - ExpressionCardView: 오늘의 표현 카드
//  - SectionRowView: 섹션 이동 버튼
//  - TabBarView: 하단 탭 바
//
//  2025-01-30 수정사항:
//  - StatusBarView 제거 (iOS 기본 상태 바 사용으로 이중 표시 방지)
//  - 하드코딩된 ExpressionCard를 실제 SwiftData 일정으로 교체
//

import SwiftUI
import SwiftData

struct HomeScreen: View {
    @Binding var selectedTab: Tab
    @State private var selectedSchedule: Schedule?
    @State private var showCalendarScreen = false

    // User name from AppStorage
    @AppStorage("userName") private var userName: String = "Friend"

    // SwiftData 쿼리 - 오늘 이후의 일정을 날짜순으로
    @Query(sort: \Schedule.date, order: .forward)
    private var allSchedules: [Schedule]

    /// 오늘의 일정 (첫 번째)
    private var todaySchedule: Schedule? {
        allSchedules.first { $0.isToday }
    }

    /// 다가오는 일정 (오늘 이후)
    private var upcomingSchedule: Schedule? {
        allSchedules.first { $0.isUpcoming }
    }

    /// 이번 주 일정 (오늘부터 7일)
    private var weeklySchedules: [Schedule] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: today) ?? today

        return allSchedules.filter { schedule in
            let scheduleDate = calendar.startOfDay(for: schedule.date)
            return scheduleDate >= today && scheduleDate < weekEnd
        }
    }

    var body: some View {
        ZStack {
            // Background
            Color.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Fixed Header (스크롤해도 고정)
                VStack(alignment: .leading, spacing: 8) {
                    // Title
                    Text("Home")
                        .font(.appSubheading)
                        .foregroundColor(.textPrimary)
                        .accessibilityIdentifier(HomeScreenIdentifiers.titleLabel)

                    // Greeting
                    Text(greetingText)
                        .font(.appTitle)
                        .foregroundColor(.textPrimary)
                        .accessibilityIdentifier(HomeScreenIdentifiers.greetingLabel)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 12)
                .background(Color.appBackground)

                // Scrollable Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        // Subtitle
                        Text("Today's expressions")
                            .font(.appHeading)
                            .foregroundColor(.textSecondary)
                            .padding(.bottom, 8)
                            .accessibilityIdentifier(HomeScreenIdentifiers.subtitleLabel)

                        // Expression Card - 오늘 또는 다가오는 일정 표시
                        if let schedule = todaySchedule ?? upcomingSchedule {
                            ExpressionCardView(
                                time: schedule.date.formatted(date: .omitted, time: .shortened),
                                title: schedule.title,
                                subtitle: schedule.expressions.first?.english ?? "Tap to add expressions",
                                tag: schedule.category.displayName
                            ) {
                                selectedSchedule = schedule
                            }
                            .accessibilityIdentifier(HomeScreenIdentifiers.expressionCard)
                        } else {
                            // 일정이 없을 때 기본 카드
                            EmptyScheduleCardView {
                                showCalendarScreen = true
                            }
                            .accessibilityIdentifier(HomeScreenIdentifiers.expressionCard)
                        }

                        // Weekly Schedule Section
                        WeeklyScheduleSection(
                            schedules: weeklySchedules,
                            onScheduleTap: { schedule in
                                selectedSchedule = schedule
                            },
                            onViewAllTap: {
                                showCalendarScreen = true
                            }
                        )

                        Spacer()
                            .frame(height: 100)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                }

                Spacer()

                // Tab Bar
                TabBarView(
                    selectedTab: $selectedTab,
                    accessibilityID: HomeScreenIdentifiers.tabBar
                )
            }
        }
        .accessibilityIdentifier(HomeScreenIdentifiers.screenContainer)
        .fullScreenCover(item: $selectedSchedule) { schedule in
            // 일정 상세 화면으로 이동 (표현 목록에서 연습 선택 가능)
            ScheduleDetailView(schedule: schedule)
        }
        .fullScreenCover(isPresented: $showCalendarScreen) {
            CalendarScreen()
        }
    }

    // MARK: - Computed Properties

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let greeting: String

        switch hour {
        case 0..<12:
            greeting = "Good morning"
        case 12..<17:
            greeting = "Good afternoon"
        default:
            greeting = "Good evening"
        }

        return "\(greeting), \(userName) 👋"
    }
}

#Preview {
    HomeScreen(selectedTab: .constant(.home))
        .modelContainer(for: [Schedule.self, Expression.self], inMemory: true)
}

// MARK: - Weekly Schedule Section

struct WeeklyScheduleSection: View {
    let schedules: [Schedule]
    var onScheduleTap: ((Schedule) -> Void)?
    var onViewAllTap: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Text("This Week")
                    .font(.appHeading)
                    .foregroundColor(.textSecondary)

                Spacer()

                Button {
                    onViewAllTap?()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.system(size: 12))
                        Text("Schedule")
                            .font(.appSmall)
                    }
                    .foregroundColor(.accentCyan)
                }
            }

            if schedules.isEmpty {
                // 일정 없음
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.textMuted)
                    Text("No schedules this week")
                        .font(.appBody)
                        .foregroundColor(.textMuted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color.cardBackground)
                .cornerRadius(12)
            } else {
                // 주간 일정 리스트
                VStack(spacing: 8) {
                    ForEach(schedules.prefix(5)) { schedule in
                        WeeklyScheduleRow(schedule: schedule) {
                            onScheduleTap?(schedule)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Weekly Schedule Row

struct WeeklyScheduleRow: View {
    let schedule: Schedule
    var onTap: (() -> Void)?

    private var dayText: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(schedule.date) {
            return "Today"
        } else if calendar.isDateInTomorrow(schedule.date) {
            return "Tomorrow"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "E"  // "Mon", "Tue", etc.
            return formatter.string(from: schedule.date)
        }
    }

    private var dateText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return formatter.string(from: schedule.date)
    }

    private var timeText: String {
        schedule.date.formatted(date: .omitted, time: .shortened)
    }

    var body: some View {
        Button {
            onTap?()
        } label: {
            HStack(spacing: 12) {
                // 날짜/요일
                VStack(spacing: 2) {
                    Text(dayText)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(schedule.isToday ? .accentCyan : .textMuted)
                    Text(dateText)
                        .font(.system(size: 10))
                        .foregroundColor(.textMuted)
                }
                .frame(width: 50)

                // 카테고리 아이콘
                Image(systemName: schedule.categoryIcon)
                    .font(.system(size: 14))
                    .foregroundColor(schedule.categoryColor)
                    .frame(width: 24)

                // 일정 정보
                VStack(alignment: .leading, spacing: 2) {
                    Text(schedule.title)
                        .font(.appBodyMedium)
                        .foregroundColor(.textPrimary)
                        .lineLimit(1)

                    HStack(spacing: 4) {
                        Text(timeText)
                            .font(.appSmall)
                            .foregroundColor(.textMuted)

                        if !schedule.expressions.isEmpty {
                            Text("•")
                                .foregroundColor(.textMuted)
                            Text("\(schedule.expressions.count) expressions")
                                .font(.appSmall)
                                .foregroundColor(.accentCyan)
                        }
                    }
                }

                Spacer()

                // 화살표
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.textMuted)
            }
            .padding(12)
            .background(Color.cardBackground)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        schedule.isToday ? Color.accentCyan.opacity(0.3) : Color.clear,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Empty Schedule Card View

struct EmptyScheduleCardView: View {
    let onAddSchedule: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 40))
                .foregroundColor(.textMuted)

            Text("No schedules for today")
                .font(.appBody)
                .foregroundColor(.textSecondary)

            Button(action: onAddSchedule) {
                Text("Add Schedule")
                    .font(.appButtonSmall)
                    .foregroundColor(.appBackground)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.accentCyan)
                    .cornerRadius(16)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 180)
        .background(Color.cardBackground)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.strokeAccent.opacity(0.3), lineWidth: 1)
        )
    }
}
