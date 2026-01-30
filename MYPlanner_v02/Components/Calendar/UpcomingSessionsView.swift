//
//  UpcomingSessionsView.swift
//  MYPlanner_v02
//
//  Shows upcoming scheduled practice sessions
//

import SwiftUI

struct UpcomingSessionsView: View {
    let words: [Word]
    let limit: Int

    private var upcomingSessions: [(date: Date, words: [Word])] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        // Group words by their scheduled date
        let futureWords = words.filter { word in
            guard let scheduledDate = word.scheduledDate else { return false }
            return calendar.startOfDay(for: scheduledDate) >= today
        }

        let grouped = Dictionary(grouping: futureWords) { word in
            calendar.startOfDay(for: word.scheduledDate ?? Date())
        }

        return grouped
            .sorted { $0.key < $1.key }
            .prefix(limit)
            .map { (date: $0.key, words: $0.value) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Upcoming Sessions")
                .font(.appSubheading)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(CalendarScreenIdentifiers.upcomingTitle)

            if upcomingSessions.isEmpty {
                emptyState
            } else {
                VStack(spacing: 8) {
                    ForEach(Array(upcomingSessions.enumerated()), id: \.element.date) { index, session in
                        sessionRow(session: session, index: index)
                    }
                }
            }
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(16)
        .accessibilityIdentifier(CalendarScreenIdentifiers.upcomingSection)
    }

    private var emptyState: some View {
        HStack {
            Spacer()
            VStack(spacing: 8) {
                Image(systemName: "calendar")
                    .font(.system(size: 32))
                    .foregroundColor(.textMuted)

                Text("No upcoming sessions")
                    .font(.appBody)
                    .foregroundColor(.textMuted)

                Text("Schedule words to practice")
                    .font(.appSmall)
                    .foregroundColor(.textMuted)
            }
            .padding(.vertical, 24)
            Spacer()
        }
    }

    private func sessionRow(session: (date: Date, words: [Word]), index: Int) -> some View {
        HStack(spacing: 12) {
            // Date badge
            VStack(spacing: 2) {
                Text(dayOfWeek(session.date))
                    .font(.appSmall)
                    .foregroundColor(.textMuted)

                Text(dayNumber(session.date))
                    .font(.appBodyMedium)
                    .foregroundColor(.accentCyan)
            }
            .frame(width: 44, height: 44)
            .background(Color.accentCyan.opacity(0.15))
            .cornerRadius(8)

            VStack(alignment: .leading, spacing: 4) {
                Text(formattedDate(session.date))
                    .font(.appBodyMedium)
                    .foregroundColor(.textPrimary)

                Text("\(session.words.count) \(session.words.count == 1 ? "word" : "words") scheduled")
                    .font(.appSmall)
                    .foregroundColor(.textMuted)
            }

            Spacer()

            // Word preview
            HStack(spacing: -8) {
                ForEach(session.words.prefix(3), id: \.expression) { word in
                    Circle()
                        .fill(statusColor(for: word.status))
                        .frame(width: 24, height: 24)
                        .overlay(
                            Text(String(word.expression.prefix(1)))
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(.appBackground)
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.cardBackground, lineWidth: 2)
                        )
                }
            }
        }
        .padding(12)
        .background(Color.strokeDark.opacity(0.5))
        .cornerRadius(12)
        .accessibilityIdentifier("\(CalendarScreenIdentifiers.upcomingSessionRow)\(index)")
    }

    private func dayOfWeek(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    private func dayNumber(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    private func formattedDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInTomorrow(date) {
            return "Tomorrow"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEEE, MMM d"
            return formatter.string(from: date)
        }
    }

    private func statusColor(for status: LearningStatus) -> Color {
        switch status {
        case .mastered: return .accentMint
        case .learning: return .accentCyan
        case .needsWork: return .accentOrange
        case .notStarted: return .textMuted
        }
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        UpcomingSessionsView(
            words: {
                var words = Word.sampleWords
                let calendar = Calendar.current
                words[0].scheduledDate = Date()
                words[1].scheduledDate = Date()
                words[2].scheduledDate = calendar.date(byAdding: .day, value: 1, to: Date())
                words[3].scheduledDate = calendar.date(byAdding: .day, value: 2, to: Date())
                return words
            }(),
            limit: 5
        )
        .padding()
    }
    .preferredColorScheme(.dark)
}
