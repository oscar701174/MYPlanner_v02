//
//  FilterPillsView.swift
//  MYPlanner_v02
//
//  Filter pills component for filtering words by status
//

import SwiftUI

enum WordFilter: String, CaseIterable {
    case all = "All"
    case mastered = "Mastered"
    case learning = "Learning"
    case needsWork = "Needs Work"
    case notStarted = "Not Started"

    var accessibilityID: String {
        switch self {
        case .all: return MyWordsScreenIdentifiers.filterPillAll
        case .mastered: return MyWordsScreenIdentifiers.filterPillMastered
        case .learning: return MyWordsScreenIdentifiers.filterPillLearning
        case .needsWork: return MyWordsScreenIdentifiers.filterPillNeedsWork
        case .notStarted: return MyWordsScreenIdentifiers.filterPillNotStarted
        }
    }

    var statusMatch: LearningStatus? {
        switch self {
        case .all: return nil
        case .mastered: return .mastered
        case .learning: return .learning
        case .needsWork: return .needsWork
        case .notStarted: return .notStarted
        }
    }
}

struct FilterPillsView: View {
    @Binding var selectedFilter: WordFilter

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(WordFilter.allCases, id: \.rawValue) { filter in
                    FilterPill(
                        title: filter.rawValue,
                        isSelected: selectedFilter == filter,
                        accessibilityID: filter.accessibilityID
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedFilter = filter
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .accessibilityIdentifier(MyWordsScreenIdentifiers.filterPillsContainer)
    }
}

private struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let accessibilityID: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.appSmall)
                .foregroundColor(isSelected ? .appBackground : .textSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentCyan : Color.cardBackground)
                .cornerRadius(20)
        }
        .accessibilityIdentifier(accessibilityID)
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        VStack(spacing: 20) {
            FilterPillsView(selectedFilter: .constant(.all))
            FilterPillsView(selectedFilter: .constant(.learning))
        }
    }
    .preferredColorScheme(.dark)
}
