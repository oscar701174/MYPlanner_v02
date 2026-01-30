//
//  ScheduleInputView.swift
//  MYPlanner_v02
//
//  일정 입력 폼 - 제목, 카테고리 선택
//

import SwiftUI
import SwiftData

struct ScheduleInputView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let selectedDate: Date
    var onSave: ((Schedule) -> Void)?

    @State private var title: String = ""
    @State private var selectedCategory: Category = .other
    @State private var memo: String = ""
    @State private var showCategoryPicker = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Date Display
                        dateSection

                        // Title Input
                        titleSection

                        // Category Selection
                        categorySection

                        // Memo Input
                        memoSection

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
            }
            .navigationTitle("새 일정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") {
                        dismiss()
                    }
                    .foregroundColor(.textSecondary)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        saveSchedule()
                    }
                    .foregroundColor(title.isEmpty ? .textMuted : .accentCyan)
                    .disabled(title.isEmpty)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Date Section

    private var dateSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("날짜")
                .font(.appSmall)
                .foregroundColor(.textSecondary)

            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.accentCyan)

                Text(formattedDate)
                    .font(.appBody)
                    .foregroundColor(.textPrimary)

                Spacer()
            }
            .padding(16)
            .background(Color.cardBackground)
            .cornerRadius(12)
        }
    }

    // MARK: - Title Section

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("제목")
                .font(.appSmall)
                .foregroundColor(.textSecondary)

            TextField("일정 제목을 입력하세요", text: $title)
                .font(.appBody)
                .foregroundColor(.textPrimary)
                .padding(16)
                .background(Color.cardBackground)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(title.isEmpty ? Color.clear : Color.accentCyan.opacity(0.5), lineWidth: 1)
                )
        }
    }

    // MARK: - Category Section

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("카테고리")
                .font(.appSmall)
                .foregroundColor(.textSecondary)

            Button {
                showCategoryPicker.toggle()
            } label: {
                HStack {
                    Image(systemName: selectedCategory.icon)
                        .foregroundColor(selectedCategory.color)

                    Text(selectedCategory.displayName)
                        .font(.appBody)
                        .foregroundColor(.textPrimary)

                    Spacer()

                    Image(systemName: "chevron.down")
                        .foregroundColor(.textSecondary)
                        .rotationEffect(.degrees(showCategoryPicker ? 180 : 0))
                }
                .padding(16)
                .background(Color.cardBackground)
                .cornerRadius(12)
            }

            if showCategoryPicker {
                VStack(spacing: 0) {
                    ForEach(Category.allCases) { category in
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedCategory = category
                                showCategoryPicker = false
                            }
                        } label: {
                            HStack {
                                Image(systemName: category.icon)
                                    .foregroundColor(category.color)
                                    .frame(width: 24)

                                Text(category.displayName)
                                    .font(.appBody)
                                    .foregroundColor(.textPrimary)

                                Spacer()

                                if category == selectedCategory {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.accentCyan)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                category == selectedCategory
                                    ? Color.accentCyan.opacity(0.1)
                                    : Color.clear
                            )
                        }

                        if category != Category.allCases.last {
                            Divider()
                                .background(Color.cardBackground)
                        }
                    }
                }
                .background(Color.surfaceBackground)
                .cornerRadius(12)
                .transition(.opacity.combined(with: .scale(scale: 0.95, anchor: .top)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: showCategoryPicker)
    }

    // MARK: - Memo Section

    private var memoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("메모 (선택)")
                .font(.appSmall)
                .foregroundColor(.textSecondary)

            TextField("메모를 입력하세요", text: $memo, axis: .vertical)
                .font(.appBody)
                .foregroundColor(.textPrimary)
                .lineLimit(3...6)
                .padding(16)
                .background(Color.cardBackground)
                .cornerRadius(12)
        }
    }

    // MARK: - Helpers

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy년 M월 d일 (E)"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: selectedDate)
    }

    private func saveSchedule() {
        let schedule = Schedule(
            title: title,
            date: selectedDate,
            category: selectedCategory,
            memo: memo
        )

        modelContext.insert(schedule)

        do {
            try modelContext.save()
            onSave?(schedule)
            dismiss()
        } catch {
            print("Failed to save schedule: \(error)")
        }
    }
}

#Preview {
    ScheduleInputView(selectedDate: Date())
        .modelContainer(for: [Schedule.self, Expression.self], inMemory: true)
}
