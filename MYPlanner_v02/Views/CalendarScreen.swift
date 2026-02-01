//
//  CalendarScreen.swift
//  MYPlanner_v02
//
//  Calendar screen for viewing schedules and scheduled practice sessions
//

import SwiftUI
import SwiftData

struct CalendarScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var words: [Word]
    @Query private var schedules: [Schedule]

    @State private var selectedDate = Date()
    @State private var currentMonth = Date()
    @State private var isWeekView = false
    @State private var showPracticeScreen = false
    @State private var selectedWord: Word?
    @State private var practiceTab: Tab = .myExpressions
    @State private var showScheduleInput = false
    @State private var selectedSchedule: Schedule?

    private var scheduledDates: Set<Date> {
        // Combine Word dates and Schedule dates
        var dates = Set(words.compactMap { $0.scheduledDate })
        schedules.forEach { schedule in
            dates.insert(Calendar.current.startOfDay(for: schedule.date))
        }
        return dates
    }

    /// 선택된 날짜의 일정들
    private var schedulesForSelectedDate: [Schedule] {
        schedules.filter { schedule in
            Calendar.current.isDate(schedule.date, inSameDayAs: selectedDate)
        }
    }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                headerView

                // Content
                ScrollView {
                    VStack(spacing: 20) {
                        CalendarGridView(
                            selectedDate: $selectedDate,
                            currentMonth: $currentMonth,
                            scheduledDates: scheduledDates,
                            isWeekView: isWeekView
                        )

                        // Schedule Input Section (날짜 선택 시)
                        selectedDateScheduleSection

                        // Schedules for selected date
                        if !schedulesForSelectedDate.isEmpty {
                            schedulesListSection
                        }

                        // Upcoming schedules (다가오는 일정 목록)
                        UpcomingSchedulesView(
                            schedules: Array(schedules),
                            onScheduleTap: { schedule in
                                selectedSchedule = schedule
                            }
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 32)
                }
            }
        }
        .preferredColorScheme(.dark)
        .accessibilityIdentifier(CalendarScreenIdentifiers.screenContainer)
        .fullScreenCover(isPresented: $showPracticeScreen) {
            PracticeScreen(selectedTab: $practiceTab, word: selectedWord)
        }
        .sheet(isPresented: $showScheduleInput) {
            ScheduleInputView(selectedDate: selectedDate) { schedule in
                selectedSchedule = schedule
            }
        }
        .sheet(item: $selectedSchedule) { schedule in
            ScheduleDetailView(schedule: schedule)
        }
    }

    // MARK: - Selected Date Schedule Section

    private var selectedDateScheduleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(formattedSelectedDate)
                    .font(.appHeading)
                    .foregroundColor(.textPrimary)

                Spacer()

                Button {
                    showScheduleInput = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                        Text("일정 추가")
                    }
                    .font(.appSmall)
                    .foregroundColor(.accentCyan)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.accentCyan.opacity(0.15))
                    .cornerRadius(8)
                }
            }
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(12)
    }

    // MARK: - Schedules List Section

    private var schedulesListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("일정")
                .font(.appSmall)
                .foregroundColor(.textSecondary)

            ForEach(schedulesForSelectedDate) { schedule in
                ScheduleCardView(schedule: schedule) {
                    selectedSchedule = schedule
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        deleteSchedule(schedule)
                    } label: {
                        Label("삭제", systemImage: "trash")
                    }
                }
            }
        }
    }

    // MARK: - Actions

    private func deleteSchedule(_ schedule: Schedule) {
        withAnimation {
            modelContext.delete(schedule)
            try? modelContext.save()
        }
    }

    private var formattedSelectedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M월 d일 (E)"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: selectedDate)
    }

    private var headerView: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.textSecondary)
                    .frame(width: 32, height: 32)
                    .background(Color.cardBackground)
                    .clipShape(Circle())
            }
            .accessibilityIdentifier(CalendarScreenIdentifiers.closeButton)

            Spacer()

            Text("Calendar")
                .font(.appHeading)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(CalendarScreenIdentifiers.titleLabel)

            Spacer()

            // View Toggle
            HStack(spacing: 0) {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isWeekView = false
                    }
                } label: {
                    Text("Month")
                        .font(.appSmall)
                        .foregroundColor(isWeekView ? .textMuted : .appBackground)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(isWeekView ? Color.clear : Color.accentCyan)
                        .cornerRadius(8)
                }
                .accessibilityIdentifier(CalendarScreenIdentifiers.monthButton)

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isWeekView = true
                    }
                } label: {
                    Text("Week")
                        .font(.appSmall)
                        .foregroundColor(isWeekView ? .appBackground : .textMuted)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(isWeekView ? Color.accentCyan : Color.clear)
                        .cornerRadius(8)
                }
                .accessibilityIdentifier(CalendarScreenIdentifiers.weekButton)
            }
            .padding(4)
            .background(Color.cardBackground)
            .cornerRadius(10)
            .accessibilityIdentifier(CalendarScreenIdentifiers.viewToggle)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

#Preview {
    CalendarScreen()
        .modelContainer(for: [Word.self, PracticeSession.self, Schedule.self, Expression.self], inMemory: true)
}
