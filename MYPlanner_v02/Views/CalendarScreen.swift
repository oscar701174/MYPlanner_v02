//
//  CalendarScreen.swift
//  MYPlanner_v02
//
//  Calendar screen for viewing scheduled practice sessions
//

import SwiftUI
import SwiftData

struct CalendarScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Query private var words: [Word]

    @State private var selectedDate = Date()
    @State private var currentMonth = Date()
    @State private var isWeekView = false
    @State private var showPracticeScreen = false
    @State private var selectedWord: Word?
    @State private var practiceTab: Tab = .practice

    private var scheduledDates: Set<Date> {
        Set(words.compactMap { $0.scheduledDate })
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

                        SelectedDateExpressionsView(
                            selectedDate: selectedDate,
                            words: Array(words),
                            onPractice: { word in
                                selectedWord = word
                                showPracticeScreen = true
                            }
                        )

                        UpcomingSessionsView(
                            words: Array(words),
                            limit: 5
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
        .modelContainer(for: [Word.self, PracticeSession.self], inMemory: true)
}
