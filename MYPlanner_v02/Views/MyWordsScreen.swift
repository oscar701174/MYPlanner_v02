//
//  MyWordsScreen.swift
//  MYPlanner_v02
//
//  Screen for managing saved words
//

import SwiftUI
import SwiftData

struct MyWordsScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Word.createdAt, order: .reverse) private var words: [Word]

    @State private var searchText = ""
    @State private var selectedFilter: WordFilter = .all
    @State private var showAddWordSheet = false
    @State private var showPracticeScreen = false
    @State private var selectedWord: Word?
    @State private var practiceTab: Tab = .myExpressions

    private var filteredWords: [Word] {
        var result = words

        // Apply search filter
        if !searchText.isEmpty {
            let lowercasedSearch = searchText.lowercased()
            result = result.filter { word in
                word.expression.lowercased().contains(lowercasedSearch) ||
                word.translation.lowercased().contains(lowercasedSearch)
            }
        }

        // Apply status filter
        if let statusMatch = selectedFilter.statusMatch {
            result = result.filter { $0.status == statusMatch }
        }

        return result
    }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                headerView

                // Search Bar
                SearchBarView(searchText: $searchText, placeholder: "Search words...")
                    .padding(.horizontal, 16)
                    .padding(.top, 12)

                // Filter Pills
                FilterPillsView(selectedFilter: $selectedFilter)
                    .padding(.top, 12)

                // Content
                if filteredWords.isEmpty {
                    EmptyWordsStateView(
                        searchText: searchText,
                        filter: selectedFilter,
                        onAddWord: { showAddWordSheet = true }
                    )
                } else {
                    wordsList
                }
            }
        }
        .preferredColorScheme(.dark)
        .accessibilityIdentifier(MyWordsScreenIdentifiers.screenContainer)
        .sheet(isPresented: $showAddWordSheet) {
            AddWordSheet { expression, translation, phonetic, scheduledDate in
                addWord(
                    expression: expression,
                    translation: translation,
                    phonetic: phonetic,
                    scheduledDate: scheduledDate
                )
            }
        }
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
            .accessibilityIdentifier(MyWordsScreenIdentifiers.closeButton)

            Spacer()

            Text("My Words")
                .font(.appHeading)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(MyWordsScreenIdentifiers.titleLabel)

            Spacer()

            Button {
                showAddWordSheet = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.accentCyan)
                    .frame(width: 32, height: 32)
                    .background(Color.cardBackground)
                    .clipShape(Circle())
            }
            .accessibilityIdentifier(MyWordsScreenIdentifiers.addButton)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var wordsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(Array(filteredWords.enumerated()), id: \.element.expression) { index, word in
                    WordCardView(
                        word: word,
                        index: index,
                        onPractice: {
                            selectedWord = word
                            showPracticeScreen = true
                        },
                        onDelete: {
                            deleteWord(word)
                        }
                    )
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            deleteWord(word)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        .accessibilityIdentifier("\(MyWordsScreenIdentifiers.wordDeleteButton)\(index)")
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 32)
        }
        .accessibilityIdentifier(MyWordsScreenIdentifiers.wordsList)
    }

    private func addWord(expression: String, translation: String, phonetic: String, scheduledDate: Date?) {
        let word = Word(
            expression: expression,
            translation: translation,
            phonetic: phonetic,
            status: .notStarted,
            scheduledDate: scheduledDate
        )
        modelContext.insert(word)
    }

    private func deleteWord(_ word: Word) {
        modelContext.delete(word)
    }
}

#Preview {
    MyWordsScreen()
        .modelContainer(for: [Word.self, PracticeSession.self], inMemory: true)
}
