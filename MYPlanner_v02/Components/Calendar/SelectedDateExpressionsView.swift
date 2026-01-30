//
//  SelectedDateExpressionsView.swift
//  MYPlanner_v02
//
//  Shows expressions scheduled for the selected date
//

import SwiftUI

struct SelectedDateExpressionsView: View {
    let selectedDate: Date
    let words: [Word]
    let onPractice: (Word) -> Void

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: selectedDate)
    }

    private var filteredWords: [Word] {
        words.filter { word in
            guard let scheduledDate = word.scheduledDate else { return false }
            return Calendar.current.isDate(scheduledDate, inSameDayAs: selectedDate)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(formattedDate)
                .font(.appSubheading)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(CalendarScreenIdentifiers.selectedDateLabel)

            if filteredWords.isEmpty {
                emptyState
            } else {
                VStack(spacing: 8) {
                    ForEach(Array(filteredWords.enumerated()), id: \.element.expression) { index, word in
                        expressionRow(word: word, index: index)
                    }
                }
            }
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(16)
        .accessibilityIdentifier(CalendarScreenIdentifiers.selectedDateSection)
    }

    private var emptyState: some View {
        HStack {
            Spacer()
            VStack(spacing: 8) {
                Image(systemName: "calendar.badge.plus")
                    .font(.system(size: 32))
                    .foregroundColor(.textMuted)

                Text("No expressions scheduled")
                    .font(.appBody)
                    .foregroundColor(.textMuted)
            }
            .padding(.vertical, 24)
            Spacer()
        }
        .accessibilityIdentifier(CalendarScreenIdentifiers.noExpressionsLabel)
    }

    private func expressionRow(word: Word, index: Int) -> some View {
        HStack(spacing: 12) {
            // Status indicator
            Circle()
                .fill(statusColor(for: word.status))
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 2) {
                Text(word.expression)
                    .font(.appBodyMedium)
                    .foregroundColor(.textPrimary)

                if !word.phonetic.isEmpty {
                    Text(word.phonetic)
                        .font(.appSmall)
                        .foregroundColor(.textMuted)
                }
            }

            Spacer()

            Button {
                onPractice(word)
            } label: {
                Text("Practice")
                    .font(.appSmall)
                    .foregroundColor(.accentCyan)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.accentCyan.opacity(0.15))
                    .cornerRadius(8)
            }
            .accessibilityIdentifier("\(CalendarScreenIdentifiers.practiceButton)\(index)")
        }
        .padding(12)
        .background(Color.strokeDark.opacity(0.5))
        .cornerRadius(12)
        .accessibilityIdentifier("\(CalendarScreenIdentifiers.expressionRow)\(index)")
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
        SelectedDateExpressionsView(
            selectedDate: Date(),
            words: Word.sampleWords.map { word in
                word.scheduledDate = Date()
                return word
            },
            onPractice: { _ in }
        )
        .padding()
    }
    .preferredColorScheme(.dark)
}
