//
//  ScheduleDetailView.swift
//  MYPlanner_v02
//
//  일정 상세 화면 - AI 영어 표현 생성 및 표시
//

import SwiftUI
import SwiftData

struct ScheduleDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Bindable var schedule: Schedule

    @State private var isGenerating = false
    @State private var errorMessage: String?
    @State private var selectedExpression: Expression?
    @State private var practiceTab: Tab = .myExpressions

    // TTS Service
    @State private var ttsService = TTSService()
    @State private var listeningExpressionId: UUID?

    // AI Service
    private let aiService = AIService()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Schedule Info
                        scheduleInfoSection

                        // Generate Expressions Button
                        if schedule.expressions.isEmpty {
                            generateExpressionsSection
                        }

                        // Expressions List
                        if !schedule.expressions.isEmpty {
                            expressionsSection
                        }

                        // Error Message
                        if let error = errorMessage {
                            Text(error)
                                .font(.appSmall)
                                .foregroundColor(.accentRecording)
                                .padding()
                                .background(Color.accentRecording.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("일정 상세")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기") {
                        ttsService.stop()
                        dismiss()
                    }
                    .foregroundColor(.textSecondary)
                }

                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button(role: .destructive) {
                            deleteSchedule()
                        } label: {
                            Label("삭제", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(.textSecondary)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .fullScreenCover(item: $selectedExpression) { expression in
            PracticeScreen(
                selectedTab: $practiceTab,
                word: nil,
                expression: expression
            )
        }
    }

    // MARK: - Schedule Info Section

    private var scheduleInfoSection: some View {
        VStack(spacing: 16) {
            // Category Tag
            HStack {
                Label(schedule.category.displayName, systemImage: schedule.category.icon)
                    .font(.appSmall)
                    .foregroundColor(schedule.category.color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(schedule.category.color.opacity(0.15))
                    .cornerRadius(8)

                Spacer()
            }

            // Title
            HStack {
                Text(schedule.title)
                    .font(.appTitle)
                    .foregroundColor(.textPrimary)

                Spacer()
            }

            // Date
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.textSecondary)

                Text(schedule.displayDate)
                    .font(.appBody)
                    .foregroundColor(.textSecondary)

                Spacer()
            }

            // Memo
            if !schedule.memo.isEmpty {
                HStack {
                    Text(schedule.memo)
                        .font(.appBody)
                        .foregroundColor(.textSecondary)

                    Spacer()
                }
            }
        }
        .padding(20)
        .background(Color.cardBackground)
        .cornerRadius(16)
    }

    // MARK: - Generate Expressions Section

    private var generateExpressionsSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.system(size: 40))
                .foregroundColor(.accentCyan)

            Text("AI 영어 표현 생성")
                .font(.appHeading)
                .foregroundColor(.textPrimary)

            Text("이 일정과 관련된 유용한 영어 표현 3개를 생성합니다.")
                .font(.appBody)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)

            Button {
                generateExpressions()
            } label: {
                HStack {
                    if isGenerating {
                        ProgressView()
                            .tint(.appBackground)
                    } else {
                        Image(systemName: "wand.and.stars")
                    }

                    Text(isGenerating ? "생성 중..." : "표현 생성하기")
                }
                .font(.appBody.bold())
                .foregroundColor(.appBackground)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.accentCyan)
                .cornerRadius(12)
            }
            .disabled(isGenerating)
        }
        .padding(24)
        .background(Color.cardBackground)
        .cornerRadius(16)
    }

    // MARK: - Expressions Section

    private var expressionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("유용한 영어 표현")
                    .font(.appHeading)
                    .foregroundColor(.textPrimary)

                Spacer()

                Button {
                    generateExpressions()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 14))
                        .foregroundColor(.textSecondary)
                }
                .disabled(isGenerating)
            }

            ForEach(Array(schedule.expressions.enumerated()), id: \.element.id) { index, expression in
                ScheduleExpressionCard(
                    index: index + 1,
                    expression: expression,
                    isListening: listeningExpressionId == expression.id && ttsService.isSpeaking,
                    currentSpeakingWord: listeningExpressionId == expression.id ? ttsService.currentWord : nil,
                    onListen: {
                        if ttsService.isSpeaking && listeningExpressionId == expression.id {
                            ttsService.stop()
                            listeningExpressionId = nil
                        } else {
                            ttsService.stop()
                            listeningExpressionId = expression.id
                            ttsService.speak(expression.english)
                        }
                    },
                    onPractice: {
                        ttsService.stop()
                        selectedExpression = expression
                    },
                    onFavoriteToggle: {
                        expression.isFavorite.toggle()
                        try? modelContext.save()
                    }
                )
            }
        }
    }

    // MARK: - Actions

    private func generateExpressions() {
        isGenerating = true
        errorMessage = nil

        Task {
            do {
                // Try to call AI API
                let expressions: [String] = try await aiService.generateExpressions(
                    for: schedule.title,
                    count: 3
                )

                await MainActor.run {
                    // Clear existing expressions
                    schedule.expressions.removeAll()

                    // Add new expressions from AI
                    for expressionText in expressions {
                        let expression = Expression(
                            english: expressionText,
                            schedule: schedule
                        )
                        modelContext.insert(expression)
                        schedule.expressions.append(expression)
                    }

                    try? modelContext.save()
                    isGenerating = false
                }
            } catch AIServiceError.noAPIKey {
                await MainActor.run {
                    errorMessage = "API 키가 설정되지 않았습니다. 설정에서 API 키를 입력해주세요."
                    isGenerating = false
                    // Fallback to mock expressions
                    generateMockExpressions()
                }
            } catch {
                await MainActor.run {
                    errorMessage = "표현 생성 실패: \(error.localizedDescription)"
                    isGenerating = false
                    // Fallback to mock expressions
                    generateMockExpressions()
                }
            }
        }
    }

    private func generateMockExpressions() {
        let mockExpressions: [String] = createMockExpressions()

        // Clear existing expressions
        schedule.expressions.removeAll()

        // Add new expressions
        for expressionText in mockExpressions {
            let expression = Expression(
                english: expressionText,
                schedule: schedule
            )
            modelContext.insert(expression)
            schedule.expressions.append(expression)
        }

        try? modelContext.save()
    }

    private func createMockExpressions() -> [String] {
        // Generate context-aware expressions based on schedule
        let categoryContext: String = schedule.category.englishName.lowercased()

        // Mock expressions based on category
        switch schedule.category {
        case .meeting:
            return [
                "I need to prepare for the \(categoryContext).",
                "Let me get ready for the \(categoryContext).",
                "I have an important \(categoryContext) today."
            ]
        case .work:
            return [
                "I'm going to work on this project.",
                "I need to finish this task by today.",
                "Let me focus on my work assignments."
            ]
        case .health:
            return [
                "I'm going to exercise today.",
                "Let me take care of my health.",
                "I need to stay healthy and active."
            ]
        case .personal:
            return [
                "I have some personal matters to attend to.",
                "Let me handle this personal task.",
                "I need some time for myself."
            ]
        case .other:
            return [
                "I have something to do today.",
                "Let me take care of this task.",
                "I need to get this done."
            ]
        }
    }

    private func deleteSchedule() {
        modelContext.delete(schedule)
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - Schedule Expression Card

struct ScheduleExpressionCard: View {
    let index: Int
    let expression: Expression
    var isListening: Bool = false
    var currentSpeakingWord: String? = nil
    var onListen: (() -> Void)?
    var onPractice: (() -> Void)?
    var onFavoriteToggle: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Text("\(index)")
                    .font(.appSmall)
                    .foregroundColor(.textSecondary)
                    .frame(width: 24, height: 24)
                    .background(Color.surfaceBackground)
                    .cornerRadius(6)

                Spacer()

                Button {
                    onFavoriteToggle?()
                } label: {
                    Image(systemName: expression.isFavorite ? "star.fill" : "star")
                        .font(.system(size: 18))
                        .foregroundColor(expression.isFavorite ? .yellow : .textMuted)
                }
            }

            // English Text
            Text(expression.english)
                .font(.appBody)
                .foregroundColor(.textPrimary)

            // Accent with word highlighting
            AccentTextView(
                accent: expression.formattedAccent,
                originalText: expression.english,
                highlightedWord: isListening ? currentSpeakingWord : nil
            )

            // Action Buttons
            HStack(spacing: 12) {
                Button {
                    onListen?()
                } label: {
                    HStack {
                        Image(systemName: isListening ? "stop.fill" : "speaker.wave.2.fill")
                        Text(isListening ? "중지" : "듣기")
                    }
                    .font(.appSmall)
                    .foregroundColor(isListening ? .appBackground : .textPrimary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(isListening ? Color.accentCyan : Color.surfaceBackground)
                    .cornerRadius(8)
                }

                Button {
                    onPractice?()
                } label: {
                    HStack {
                        Image(systemName: "mic.fill")
                        Text("말하기")
                    }
                    .font(.appSmall)
                    .foregroundColor(.appBackground)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.accentCyan)
                    .cornerRadius(8)
                }
            }
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .animation(.easeInOut(duration: 0.15), value: currentSpeakingWord)
    }
}

// MARK: - Accent Text View (Word-by-word highlighting)

struct AccentTextView: View {
    let accent: String
    let originalText: String
    let highlightedWord: String?

    var body: some View {
        // Display the formatted accent notation directly
        // accent is already in connected speech format: "LetmeHANdlethisPERsonalTASK."
        if let highlightedWord = highlightedWord, !highlightedWord.isEmpty {
            // When highlighting, show word-by-word with highlight
            let words = originalText.split(separator: " ").map(String.init)

            HStack(spacing: 4) {
                ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                    let isHighlighted = highlightedWord.lowercased() == word.lowercased() ||
                        word.lowercased().contains(highlightedWord.lowercased())

                    // Format individual word with accent
                    let formattedWord = AccentFormatter.shared.formatWord(word, isFirstWord: index == 0)

                    Text(formattedWord)
                        .font(.appSmall)
                        .foregroundColor(isHighlighted ? .accentMint : .accentCyan)
                        .fontWeight(isHighlighted ? .bold : .regular)
                        .scaleEffect(isHighlighted ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 0.1), value: isHighlighted)
                }
            }
        } else {
            // No highlighting - show connected accent notation
            Text(accent)
                .font(.appSmall)
                .foregroundColor(.accentCyan)
        }
    }
}

#Preview {
    let schedule = Schedule(
        title: "제품 회의 준비",
        category: .meeting,
        memo: "Q1 로드맵 발표"
    )

    return ScheduleDetailView(schedule: schedule)
        .modelContainer(for: [Schedule.self, Expression.self, PracticeRecord.self], inMemory: true)
}
