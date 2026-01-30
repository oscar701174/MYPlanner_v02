//
//  EmptyWordsStateView.swift
//  MYPlanner_v02
//
//  Empty state component for MyWords screen
//

import SwiftUI

struct EmptyWordsStateView: View {
    let searchText: String
    let filter: WordFilter
    let onAddWord: () -> Void

    private var icon: String {
        if !searchText.isEmpty {
            return "magnifyingglass"
        } else if filter != .all {
            return "text.badge.checkmark"
        } else {
            return "book.closed"
        }
    }

    private var title: String {
        if !searchText.isEmpty {
            return "No Results"
        } else if filter != .all {
            return "No \(filter.rawValue) Words"
        } else {
            return "No Words Yet"
        }
    }

    private var message: String {
        if !searchText.isEmpty {
            return "No words match \"\(searchText)\""
        } else if filter != .all {
            return "You don't have any words with this status"
        } else {
            return "Add words to start practicing pronunciation"
        }
    }

    private var showAddButton: Bool {
        searchText.isEmpty && filter == .all
    }

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.textMuted)
                .accessibilityIdentifier(MyWordsScreenIdentifiers.emptyStateIcon)

            Text(title)
                .font(.appSubheading)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(MyWordsScreenIdentifiers.emptyStateTitle)

            Text(message)
                .font(.appBody)
                .foregroundColor(.textMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .accessibilityIdentifier(MyWordsScreenIdentifiers.emptyStateMessage)

            if showAddButton {
                Button(action: onAddWord) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                        Text("Add Your First Word")
                    }
                    .font(.appButton)
                    .foregroundColor(.appBackground)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(Color.accentCyan)
                    .cornerRadius(12)
                }
                .padding(.top, 8)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .accessibilityIdentifier(MyWordsScreenIdentifiers.emptyStateContainer)
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        VStack(spacing: 40) {
            EmptyWordsStateView(searchText: "", filter: .all, onAddWord: {})
            Divider()
            EmptyWordsStateView(searchText: "test", filter: .all, onAddWord: {})
        }
    }
    .preferredColorScheme(.dark)
}
