//
//  SearchBarView.swift
//  MYPlanner_v02
//
//  Search bar component for filtering words
//

import SwiftUI

struct SearchBarView: View {
    @Binding var searchText: String
    let placeholder: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.textMuted)
                .font(.system(size: 16))

            TextField(placeholder, text: $searchText)
                .font(.appBody)
                .foregroundColor(.textPrimary)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .accessibilityIdentifier(MyWordsScreenIdentifiers.searchField)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.textMuted)
                        .font(.system(size: 16))
                }
                .accessibilityIdentifier(MyWordsScreenIdentifiers.searchClearButton)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .accessibilityIdentifier(MyWordsScreenIdentifiers.searchBar)
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        VStack {
            SearchBarView(searchText: .constant(""), placeholder: "Search words...")
            SearchBarView(searchText: .constant("test"), placeholder: "Search words...")
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}
