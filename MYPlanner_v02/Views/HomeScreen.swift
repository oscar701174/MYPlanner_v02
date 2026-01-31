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
//  - Calendar, Words 섹션으로 이동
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
    @State private var showMyWordsScreen = false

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

    // User name (can be dynamic)
    let userName: String = "Oscar"

    var body: some View {
        ZStack {
            // Background
            Color.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Content (iOS provides the status bar)
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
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

                        // Calendar Section
                        SectionRowView(
                            icon: "📅",
                            title: "Calendar",
                            accessibilityID: HomeScreenIdentifiers.calendarSection,
                            action: { showCalendarScreen = true }
                        )

                        // Words Section
                        SectionRowView(
                            icon: "📝",
                            title: "Words",
                            accessibilityID: HomeScreenIdentifiers.wordsSection,
                            action: { showMyWordsScreen = true }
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
            // 일정에 표현이 있으면 첫 번째 표현으로 연습
            if let expression = schedule.expressions.first {
                PracticeScreen(
                    selectedTab: $selectedTab,
                    word: nil,
                    expression: expression
                )
            } else {
                // 표현이 없으면 일정 상세 화면으로 (표현 생성 유도)
                ScheduleDetailView(schedule: schedule)
            }
        }
        .fullScreenCover(isPresented: $showCalendarScreen) {
            CalendarScreen()
        }
        .fullScreenCover(isPresented: $showMyWordsScreen) {
            MyWordsScreen()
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
