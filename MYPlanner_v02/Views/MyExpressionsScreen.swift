//
//  MyExpressionsScreen.swift
//  MYPlanner_v02
//
//  즐겨찾기한 영어 표현 목록 - 원래 MYPlanner의 My Words 탭과 유사
//

import SwiftUI
import SwiftData

struct MyExpressionsScreen: View {
    @Environment(\.modelContext) private var modelContext
    @Binding var selectedTab: Tab

    @Query(filter: #Predicate<Expression> { $0.isFavorite == true },
           sort: \Expression.createdAt, order: .reverse)
    private var favoriteExpressions: [Expression]

    @State private var selectedExpression: Expression?
    @State private var practiceTab: Tab = .myExpressions

    // TTS Service
    @State private var ttsService = TTSService()
    @State private var listeningExpressionId: UUID?

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                headerView

                // Content
                if favoriteExpressions.isEmpty {
                    emptyStateView
                } else {
                    expressionsList
                }

                Spacer(minLength: 0)

                // Tab Bar
                TabBarView(selectedTab: $selectedTab)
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

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Text("My Expressions")
                .font(.appTitle)
                .foregroundColor(.textPrimary)

            Spacer()

            if !favoriteExpressions.isEmpty {
                Text("\(favoriteExpressions.count)")
                    .font(.appSmall)
                    .foregroundColor(.accentCyan)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.accentCyan.opacity(0.15))
                    .cornerRadius(12)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "star")
                .font(.system(size: 60))
                .foregroundColor(.textMuted)

            Text("즐겨찾기한 표현이 없습니다")
                .font(.appHeading)
                .foregroundColor(.textPrimary)

            Text("일정에서 생성된 영어 표현을 즐겨찾기하면\n여기에 모아서 연습할 수 있습니다.")
                .font(.appBody)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding(24)
    }

    // MARK: - Expressions List

    private var expressionsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(Array(favoriteExpressions.enumerated()), id: \.element.id) { index, expression in
                    MyExpressionCard(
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
                        onDelete: {
                            modelContext.delete(expression)
                            try? modelContext.save()
                        }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 100)
        }
    }
}

// MARK: - My Expression Card (Original MYPlanner Style)

struct MyExpressionCard: View {
    let index: Int
    let expression: Expression
    var isListening: Bool = false
    var currentSpeakingWord: String? = nil
    var onListen: (() -> Void)?
    var onPractice: (() -> Void)?
    var onDelete: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header: Index + English text + Practice count + Favorite
            HStack(alignment: .top) {
                Text("\(index). \(expression.english)")
                    .font(.appBody)
                    .foregroundColor(.textPrimary)

                Spacer()

                // Practice count badge
                if expression.practiceCount > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 10))
                        Text("\(expression.practiceCount)")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(.accentCyan)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.accentCyan.opacity(0.15))
                    .cornerRadius(8)
                }

                // Favorite star
                Image(systemName: "star.fill")
                    .font(.system(size: 18))
                    .foregroundColor(.yellow)
            }

            // Listen button + Accent text with word highlighting
            HStack(spacing: 12) {
                Button {
                    onListen?()
                } label: {
                    Text(isListening ? "중지" : "듣기")
                        .font(.appSmall)
                        .foregroundColor(isListening ? .appBackground : .textPrimary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(isListening ? Color.accentCyan : Color.surfaceBackground)
                        .cornerRadius(8)
                }

                // Accent text with word highlighting (connected speech - no spaces)
                AccentHighlightText(
                    accent: expression.formattedAccent,
                    originalText: expression.english,
                    highlightedWord: isListening ? currentSpeakingWord : nil
                )
            }

            // Speak button + Last practice result
            HStack(spacing: 12) {
                Button {
                    onPractice?()
                } label: {
                    Text("말하기")
                        .font(.appSmall)
                        .foregroundColor(.appBackground)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.accentCyan)
                        .cornerRadius(8)
                }

                // Last practice result (if available)
                if let lastRecord = expression.lastPracticeRecord {
                    LastPracticeResultView(record: lastRecord)
                }
            }

            // Delete button
            HStack {
                Spacer()
                Button {
                    onDelete?()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "trash")
                            .font(.system(size: 12))
                        Text("삭제")
                            .font(.appSmall)
                    }
                    .foregroundColor(.errorRed)
                }
            }
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.textMuted.opacity(0.2), lineWidth: 1)
        )
        .animation(.easeInOut(duration: 0.15), value: currentSpeakingWord)
    }
}

// MARK: - Accent Highlight Text (Connected Speech with Word Highlighting)

struct AccentHighlightText: View {
    let accent: String
    let originalText: String
    let highlightedWord: String?

    var body: some View {
        // Display accent text with highlighting
        // The accent is already formatted without spaces (connected speech)
        if let highlighted = highlightedWord?.lowercased(), !highlighted.isEmpty {
            highlightedAccentText
        } else {
            // Show accent without spaces (connected speech)
            Text(accent)
                .font(.appSmall)
                .foregroundColor(.accentCyan)
        }
    }

    private var highlightedAccentText: some View {
        // For now, show the accent with the current word highlighted
        // TTS gives us words, we need to find them in the accent text
        let words = originalText.split(separator: " ").map(String.init)
        let currentWord = highlightedWord?.lowercased() ?? ""

        return HStack(spacing: 0) {
            ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                let isHighlighted = word.lowercased().contains(currentWord) ||
                    currentWord.contains(word.lowercased())

                // Get formatted word from accent
                let formattedWord = AccentFormatter.shared.formatWord(word, isFirstWord: index == 0)

                Text(formattedWord)
                    .font(.appSmall)
                    .foregroundColor(isHighlighted ? .accentMint : .accentCyan)
                    .fontWeight(isHighlighted ? .bold : .regular)
            }
        }
    }
}

// MARK: - Last Practice Result View

struct LastPracticeResultView: View {
    let record: PracticeRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Recognized text in accent format
            Text(AccentFormatter.shared.format(record.recognizedText))
                .font(.appSmall)
                .foregroundColor(.textSecondary)

            // Score with grade emoji
            HStack(spacing: 4) {
                Text(record.grade.emoji)
                    .font(.system(size: 12))
                Text("\(Int(record.overallAccuracy * 100))%")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(gradeColor)
            }
        }
    }

    private var gradeColor: Color {
        switch record.grade {
        case .excellent: return .green
        case .good: return .accentCyan
        case .fair: return .orange
        case .needsPractice: return .errorRed
        }
    }
}

#Preview {
    MyExpressionsScreen(selectedTab: .constant(.myExpressions))
        .modelContainer(for: [Expression.self, Schedule.self, PracticeRecord.self], inMemory: true)
}
