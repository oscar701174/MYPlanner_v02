//
//  AddWordSheet.swift
//  MYPlanner_v02
//
//  Sheet for adding a new word
//

import SwiftUI

struct AddWordSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var expression = ""
    @State private var translation = ""
    @State private var phonetic = ""
    @State private var scheduleDate: Date = Date()
    @State private var hasScheduleDate = false

    let onSave: (String, String, String, Date?) -> Void

    private var isValid: Bool {
        !expression.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Expression Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Expression")
                                .font(.appSmall)
                                .foregroundColor(.textMuted)

                            TextField("Enter word or phrase", text: $expression)
                                .font(.appBody)
                                .foregroundColor(.textPrimary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color.cardBackground)
                                .cornerRadius(12)
                                .accessibilityIdentifier(MyWordsScreenIdentifiers.addWordExpressionField)
                        }

                        // Translation Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Translation / Definition")
                                .font(.appSmall)
                                .foregroundColor(.textMuted)

                            TextField("Enter meaning (optional)", text: $translation)
                                .font(.appBody)
                                .foregroundColor(.textPrimary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color.cardBackground)
                                .cornerRadius(12)
                                .accessibilityIdentifier(MyWordsScreenIdentifiers.addWordTranslationField)
                        }

                        // Phonetic Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Phonetic")
                                .font(.appSmall)
                                .foregroundColor(.textMuted)

                            TextField("e.g., /ˈekˌsampəl/", text: $phonetic)
                                .font(.appBody)
                                .foregroundColor(.textPrimary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color.cardBackground)
                                .cornerRadius(12)
                                .accessibilityIdentifier(MyWordsScreenIdentifiers.addWordPhoneticField)
                        }

                        // Schedule Date
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Schedule Practice")
                                    .font(.appSmall)
                                    .foregroundColor(.textMuted)

                                Spacer()

                                Toggle("", isOn: $hasScheduleDate)
                                    .labelsHidden()
                                    .tint(.accentCyan)
                            }

                            if hasScheduleDate {
                                DatePicker(
                                    "Practice Date",
                                    selection: $scheduleDate,
                                    in: Date()...,
                                    displayedComponents: .date
                                )
                                .datePickerStyle(.graphical)
                                .tint(.accentCyan)
                                .padding(12)
                                .background(Color.cardBackground)
                                .cornerRadius(12)
                                .accessibilityIdentifier(MyWordsScreenIdentifiers.addWordScheduleDatePicker)
                            }
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Add Word")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.textSecondary)
                    .accessibilityIdentifier(MyWordsScreenIdentifiers.addWordCancelButton)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveWord()
                    }
                    .font(.appBodyMedium)
                    .foregroundColor(isValid ? .accentCyan : .textMuted)
                    .disabled(!isValid)
                    .accessibilityIdentifier(MyWordsScreenIdentifiers.addWordSaveButton)
                }
            }
            .toolbarBackground(Color.appBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .accessibilityIdentifier(MyWordsScreenIdentifiers.addWordSheet)
    }

    private func saveWord() {
        let trimmedExpression = expression.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedTranslation = translation.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPhonetic = phonetic.trimmingCharacters(in: .whitespacesAndNewlines)

        onSave(
            trimmedExpression,
            trimmedTranslation,
            trimmedPhonetic,
            hasScheduleDate ? scheduleDate : nil
        )
        dismiss()
    }
}

#Preview {
    AddWordSheet { expression, translation, phonetic, date in
        print("Saved: \(expression), \(translation), \(phonetic), \(String(describing: date))")
    }
}
