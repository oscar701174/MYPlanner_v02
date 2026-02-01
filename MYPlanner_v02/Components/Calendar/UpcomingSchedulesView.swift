//
//  UpcomingSchedulesView.swift
//  MYPlanner_v02
//
//  Shows upcoming schedules grouped by date
//  Replaces SelectedDateExpressionsView and UpcomingSessionsView
//

import SwiftUI
import SwiftData

struct UpcomingSchedulesView: View {
    @Environment(\.modelContext) private var modelContext
    let schedules: [Schedule]
    let onScheduleTap: (Schedule) -> Void

    /// 내일부터 7일간의 일정을 날짜별로 그룹화 (오늘 일정은 상단에서 표시되므로 제외)
    private var upcomingSchedulesByDate: [(date: Date, schedules: [Schedule])] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        // 내일부터 시작 (오늘 일정은 선택된 날짜 섹션에서 이미 표시됨)
        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: today),
              let endDate = calendar.date(byAdding: .day, value: 7, to: tomorrow) else {
            return []
        }

        // 내일부터 범위 내의 일정만 필터링
        let filteredSchedules = schedules.filter { schedule in
            let scheduleDate = calendar.startOfDay(for: schedule.date)
            return scheduleDate >= tomorrow && scheduleDate < endDate
        }

        // 날짜별로 그룹화
        let grouped = Dictionary(grouping: filteredSchedules) { schedule in
            calendar.startOfDay(for: schedule.date)
        }

        // 날짜순으로 정렬
        return grouped
            .sorted { $0.key < $1.key }
            .map { (date: $0.key, schedules: $0.value.sorted { $0.date < $1.date }) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Section Title
            Text("다가오는 일정")
                .font(.appSubheading)
                .foregroundColor(.textPrimary)

            if upcomingSchedulesByDate.isEmpty {
                emptyState
            } else {
                VStack(spacing: 16) {
                    ForEach(upcomingSchedulesByDate, id: \.date) { dateGroup in
                        dateSection(for: dateGroup)
                    }
                }
            }
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(16)
    }

    // MARK: - Date Section

    private func dateSection(for dateGroup: (date: Date, schedules: [Schedule])) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            // Date Header
            HStack(spacing: 8) {
                // Date Badge
                dateBadge(for: dateGroup.date)

                // Date Text
                VStack(alignment: .leading, spacing: 2) {
                    Text(relativeDateText(for: dateGroup.date))
                        .font(.appBodyMedium)
                        .foregroundColor(.textPrimary)

                    Text(formattedDate(for: dateGroup.date))
                        .font(.appSmall)
                        .foregroundColor(.textMuted)
                }

                Spacer()

                // Schedule count
                Text("\(dateGroup.schedules.count)개")
                    .font(.appSmall)
                    .foregroundColor(.textMuted)
            }

            // Schedule Cards
            VStack(spacing: 8) {
                ForEach(dateGroup.schedules) { schedule in
                    scheduleRow(schedule: schedule)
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
    }

    // MARK: - Actions

    private func deleteSchedule(_ schedule: Schedule) {
        withAnimation {
            modelContext.delete(schedule)
            try? modelContext.save()
        }
    }

    // MARK: - Date Badge

    private func dateBadge(for date: Date) -> some View {
        let calendar = Calendar.current
        let isTomorrow = calendar.isDateInTomorrow(date)

        return VStack(spacing: 2) {
            Text(dayOfWeek(date))
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(isTomorrow ? .appBackground : .textMuted)

            Text(dayNumber(date))
                .font(.appBodyMedium)
                .foregroundColor(isTomorrow ? .appBackground : .accentCyan)
        }
        .frame(width: 44, height: 44)
        .background(isTomorrow ? Color.accentCyan : Color.accentCyan.opacity(0.15))
        .cornerRadius(10)
    }

    // MARK: - Schedule Row

    private func scheduleRow(schedule: Schedule) -> some View {
        Button {
            onScheduleTap(schedule)
        } label: {
            HStack(spacing: 12) {
                // Category Icon (CustomCategory 우선 사용)
                Circle()
                    .fill(schedule.categoryColor.opacity(0.2))
                    .frame(width: 36, height: 36)
                    .overlay(
                        Image(systemName: schedule.categoryIcon)
                            .font(.system(size: 14))
                            .foregroundColor(schedule.categoryColor)
                    )

                // Schedule Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(schedule.title)
                        .font(.appBody)
                        .foregroundColor(.textPrimary)
                        .lineLimit(1)

                    if schedule.hasExpressions {
                        Text("\(schedule.expressions.count) 표현")
                            .font(.appSmall)
                            .foregroundColor(.accentCyan)
                    } else {
                        Text("표현 생성 대기")
                            .font(.appSmall)
                            .foregroundColor(.textMuted)
                    }
                }

                Spacer()

                // Chevron
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.textMuted)
            }
            .padding(12)
            .background(Color.strokeDark.opacity(0.5))
            .cornerRadius(10)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 40))
                .foregroundColor(.textMuted.opacity(0.5))

            Text("다가오는 일정이 없습니다")
                .font(.appBody)
                .foregroundColor(.textMuted)

            Text("일정을 추가하고 영어 표현을 연습하세요")
                .font(.appSmall)
                .foregroundColor(.textMuted.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }

    // MARK: - Helpers

    private func relativeDateText(for date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInTomorrow(date) {
            return "내일"
        } else {
            // 이번 주 내라면 요일만, 그 외에는 날짜 포함
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "ko_KR")

            let daysFromNow = calendar.dateComponents([.day], from: calendar.startOfDay(for: Date()), to: date).day ?? 0
            if daysFromNow <= 7 {
                formatter.dateFormat = "EEEE"  // 요일만
            } else {
                formatter.dateFormat = "M월 d일 (E)"  // 날짜 + 요일
            }
            return formatter.string(from: date)
        }
    }

    private func formattedDate(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M월 d일"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: date)
    }

    private func dayOfWeek(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: date)
    }

    private func dayNumber(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()

        UpcomingSchedulesView(
            schedules: [],
            onScheduleTap: { _ in }
        )
        .padding()
    }
    .preferredColorScheme(.dark)
}
