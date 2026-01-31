//
//  WordCardView.swift
//  MYPlanner_v02
//
//  Card component for displaying a word with actions
//

import SwiftUI

struct WordCardView: View {
    let word: Word
    let index: Int
    let onPractice: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Status indicator
            statusIndicator

            // Word info
            VStack(alignment: .leading, spacing: 4) {
                Text(word.expression)
                    .font(.appBodyMedium)
                    .foregroundColor(.textPrimary)
                    .accessibilityIdentifier("\(MyWordsScreenIdentifiers.wordExpression)\(index)")

                if !word.translation.isEmpty {
                    Text(word.translation)
                        .font(.appSmall)
                        .foregroundColor(.textMuted)
                        .lineLimit(1)
                        .accessibilityIdentifier("\(MyWordsScreenIdentifiers.wordTranslation)\(index)")
                }

                HStack(spacing: 8) {
                    // Status badge
                    Text(word.status.displayName)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(statusColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(statusColor.opacity(0.15))
                        .cornerRadius(4)
                        .accessibilityIdentifier("\(MyWordsScreenIdentifiers.wordStatus)\(index)")

                    if word.practiceCount > 0 {
                        Text("\(word.practiceCount) practices")
                            .font(.system(size: 10))
                            .foregroundColor(.textMuted)
                    }

                    if word.bestScore > 0 {
                        Text("Best: \(word.bestScore)%")
                            .font(.system(size: 10))
                            .foregroundColor(.accentMint)
                    }
                }
            }

            Spacer()

            // Practice button
            Button(action: onPractice) {
                Image(systemName: "play.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.accentCyan)
                    .frame(width: 36, height: 36)
                    .background(Color.accentCyan.opacity(0.15))
                    .clipShape(Circle())
            }
            .accessibilityIdentifier("\(MyWordsScreenIdentifiers.wordPracticeButton)\(index)")
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .accessibilityIdentifier("\(MyWordsScreenIdentifiers.wordCard)\(index)")
    }

    private var statusIndicator: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(statusColor)
            .frame(width: 4, height: 44)
    }

    private var statusColor: Color {
        switch word.status {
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
        VStack(spacing: 12) {
            // Preview with sample Word (not from database)
            WordCardView(
                word: Word(
                    expression: "Serendipity",
                    translation: "Finding good things by chance",
                    phonetic: "/ˌserənˈdɪpɪti/",
                    status: .learning
                ),
                index: 0,
                onPractice: {},
                onDelete: {}
            )
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}
