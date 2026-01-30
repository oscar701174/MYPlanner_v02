//
//  CalendarGridView.swift
//  MYPlanner_v02
//
//  Calendar grid component for month/week view
//

import SwiftUI

struct CalendarGridView: View {
    @Binding var selectedDate: Date
    @Binding var currentMonth: Date
    let scheduledDates: Set<Date>
    let isWeekView: Bool

    private let calendar = Calendar.current
    private let weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    var body: some View {
        VStack(spacing: 16) {
            // Month Navigation
            HStack {
                Button {
                    navigateMonth(by: -1)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.accentCyan)
                        .frame(width: 36, height: 36)
                        .background(Color.cardBackground)
                        .clipShape(Circle())
                }
                .accessibilityIdentifier(CalendarScreenIdentifiers.previousMonthButton)

                Spacer()

                Text(monthYearString)
                    .font(.appSubheading)
                    .foregroundColor(.textPrimary)
                    .accessibilityIdentifier(CalendarScreenIdentifiers.monthLabel)

                Spacer()

                Button {
                    navigateMonth(by: 1)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.accentCyan)
                        .frame(width: 36, height: 36)
                        .background(Color.cardBackground)
                        .clipShape(Circle())
                }
                .accessibilityIdentifier(CalendarScreenIdentifiers.nextMonthButton)
            }

            // Weekday Headers
            HStack(spacing: 0) {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.appSmall)
                        .foregroundColor(.textMuted)
                        .frame(maxWidth: .infinity)
                        .accessibilityIdentifier("\(CalendarScreenIdentifiers.weekdayLabel)\(day)")
                }
            }

            // Calendar Grid
            if isWeekView {
                weekGrid
            } else {
                monthGrid
            }
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(16)
        .accessibilityIdentifier(CalendarScreenIdentifiers.calendarGrid)
    }

    private var monthGrid: some View {
        let days = generateMonthDays()
        let rows = days.chunked(into: 7)

        return VStack(spacing: 8) {
            ForEach(0..<rows.count, id: \.self) { rowIndex in
                HStack(spacing: 0) {
                    ForEach(0..<rows[rowIndex].count, id: \.self) { dayIndex in
                        let dayInfo = rows[rowIndex][dayIndex]
                        dayCell(for: dayInfo)
                    }
                }
            }
        }
    }

    private var weekGrid: some View {
        let days = generateWeekDays()

        return HStack(spacing: 0) {
            ForEach(0..<days.count, id: \.self) { index in
                dayCell(for: days[index])
            }
        }
    }

    private func dayCell(for dayInfo: DayInfo) -> some View {
        let isSelected = calendar.isDate(dayInfo.date, inSameDayAs: selectedDate)
        let isToday = calendar.isDateInToday(dayInfo.date)
        let hasScheduled = scheduledDates.contains { calendar.isDate($0, inSameDayAs: dayInfo.date) }

        return Button {
            if dayInfo.isCurrentMonth {
                selectedDate = dayInfo.date
            }
        } label: {
            VStack(spacing: 4) {
                Text("\(dayInfo.day)")
                    .font(.appBodyMedium)
                    .foregroundColor(dayTextColor(isSelected: isSelected, isCurrentMonth: dayInfo.isCurrentMonth, isToday: isToday))

                // Dot indicator
                Circle()
                    .fill(hasScheduled ? Color.accentCyan : Color.clear)
                    .frame(width: 6, height: 6)
                    .accessibilityIdentifier("\(CalendarScreenIdentifiers.dotIndicator)\(dayInfo.day)")
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(Color.accentCyan)
                            .frame(width: 40, height: 40)
                    } else if isToday {
                        Circle()
                            .stroke(Color.accentCyan, lineWidth: 1)
                            .frame(width: 40, height: 40)
                    }
                }
            )
        }
        .disabled(!dayInfo.isCurrentMonth)
        .accessibilityIdentifier(isSelected ? CalendarScreenIdentifiers.selectedDayCell : (isToday ? CalendarScreenIdentifiers.todayCell : "\(CalendarScreenIdentifiers.dayCell)\(dayInfo.day)"))
    }

    private func dayTextColor(isSelected: Bool, isCurrentMonth: Bool, isToday: Bool) -> Color {
        if isSelected {
            return .appBackground
        } else if !isCurrentMonth {
            return .textMuted.opacity(0.5)
        } else if isToday {
            return .accentCyan
        } else {
            return .textPrimary
        }
    }

    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentMonth)
    }

    private func navigateMonth(by months: Int) {
        if let newDate = calendar.date(byAdding: .month, value: months, to: currentMonth) {
            currentMonth = newDate
        }
    }

    private func generateMonthDays() -> [DayInfo] {
        var days: [DayInfo] = []

        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth),
              let firstWeekday = calendar.dateComponents([.weekday], from: monthInterval.start).weekday else {
            return days
        }

        // Previous month days
        let daysFromPreviousMonth = firstWeekday - 1
        if daysFromPreviousMonth > 0, let previousMonth = calendar.date(byAdding: .day, value: -daysFromPreviousMonth, to: monthInterval.start) {
            for i in 0..<daysFromPreviousMonth {
                if let date = calendar.date(byAdding: .day, value: i, to: previousMonth) {
                    days.append(DayInfo(date: date, day: calendar.component(.day, from: date), isCurrentMonth: false))
                }
            }
        }

        // Current month days
        let daysInMonth = calendar.range(of: .day, in: .month, for: currentMonth)?.count ?? 0
        for day in 1...daysInMonth {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: monthInterval.start) {
                days.append(DayInfo(date: date, day: day, isCurrentMonth: true))
            }
        }

        // Next month days to complete the grid
        let remainingDays = (7 - days.count % 7) % 7
        if remainingDays > 0, let nextMonthStart = calendar.date(byAdding: .day, value: daysInMonth, to: monthInterval.start) {
            for i in 0..<remainingDays {
                if let date = calendar.date(byAdding: .day, value: i, to: nextMonthStart) {
                    days.append(DayInfo(date: date, day: i + 1, isCurrentMonth: false))
                }
            }
        }

        return days
    }

    private func generateWeekDays() -> [DayInfo] {
        var days: [DayInfo] = []
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: selectedDate) else {
            return days
        }

        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: i, to: weekInterval.start) {
                let isCurrentMonth = calendar.isDate(date, equalTo: currentMonth, toGranularity: .month)
                days.append(DayInfo(date: date, day: calendar.component(.day, from: date), isCurrentMonth: isCurrentMonth))
            }
        }

        return days
    }
}

private struct DayInfo {
    let date: Date
    let day: Int
    let isCurrentMonth: Bool
}

private extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        CalendarGridView(
            selectedDate: .constant(Date()),
            currentMonth: .constant(Date()),
            scheduledDates: [Date(), Calendar.current.date(byAdding: .day, value: 2, to: Date())!],
            isWeekView: false
        )
        .padding()
    }
    .preferredColorScheme(.dark)
}
