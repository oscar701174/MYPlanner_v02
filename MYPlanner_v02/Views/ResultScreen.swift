//
//  ResultScreen.swift
//  MYPlanner_v02
//
//  Result screen showing pronunciation analysis
//

import SwiftUI
import SwiftData

struct ResultScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Binding var selectedTab: Tab
    @State private var showPractice = false
    @State private var hasUpdatedWord = false
    @State private var isAnalyzing = true
    @State private var pronunciationScore: PronunciationScore?
    @State private var speechService = SpeechRecognitionService()

    // Input data
    var word: Word?
    var practiceResult: PracticeResult?

    // Computed properties for display
    private var overallScore: Int {
        pronunciationScore?.overallScore ?? 0
    }

    private var accuracyScore: Int {
        pronunciationScore?.accuracyScore ?? 0
    }

    private var fluencyScore: Int {
        pronunciationScore?.fluencyScore ?? 0
    }

    private var displayWords: [String] {
        if let wordScores = pronunciationScore?.wordScores {
            return wordScores.map { $0.word }
        }
        return (practiceResult?.expectedPhrase ?? word?.expression ?? "Prepare for the meeting")
            .split(separator: " ")
            .map(String.init)
    }

    private var displayWordScores: [Double] {
        if let wordScores = pronunciationScore?.wordScores {
            return wordScores.map { $0.score }
        }
        return displayWords.indices.map { _ in 0.0 }
    }

    var body: some View {
        ZStack {
            // Background
            Color.appBackground
                .ignoresSafeArea()

            if isAnalyzing {
                analyzingView
            } else {
                resultView
            }
        }
        .accessibilityIdentifier(ResultScreenIdentifiers.screenContainer)
        .fullScreenCover(isPresented: $showPractice) {
            PracticeScreen(selectedTab: $selectedTab, word: word)
        }
        .task {
            await analyzeRecording()
        }
    }

    // MARK: - Analyzing View

    private var analyzingView: some View {
        VStack(spacing: 24) {
            Spacer()

            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .accentCyan))
                .scaleEffect(1.5)

            Text("Analyzing your pronunciation...")
                .font(.appBody)
                .foregroundColor(.textSecondary)

            Spacer()
        }
    }

    // MARK: - Result View

    private var resultView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Header
                HStack {
                    Text("Result")
                        .font(.appTitle)
                        .foregroundColor(.textPrimary)
                        .accessibilityIdentifier(ResultScreenIdentifiers.titleLabel)

                    Spacer()

                    Button {
                        dismiss()
                    } label: {
                        Text("\u{2715}")
                            .font(.system(size: 20))
                            .foregroundColor(.textMuted)
                    }
                    .accessibilityIdentifier(ResultScreenIdentifiers.closeButton)
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)

                // Score Circle
                ScoreCircleView(
                    score: overallScore,
                    fluencyScore: fluencyScore,
                    accuracyScore: accuracyScore
                )
                .accessibilityIdentifier(ResultScreenIdentifiers.scoreCircleContainer)

                // Feedback Section
                if let feedback = pronunciationScore?.feedback, !feedback.isEmpty {
                    feedbackSection(feedback: feedback)
                }

                // Stress Comparison Card
                StressComparisonCard(wordScores: pronunciationScore?.wordScores ?? [])
                    .accessibilityIdentifier(ResultScreenIdentifiers.stressCard)
                    .padding(.horizontal, 24)

                // Word by Word
                VStack(alignment: .leading, spacing: 12) {
                    Text("Word by word")
                        .font(.appCaption)
                        .foregroundColor(.textMuted)
                        .accessibilityIdentifier(ResultScreenIdentifiers.wordByWordLabel)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(displayWords.enumerated()), id: \.offset) { index, word in
                                WordChipView(word: word, score: displayWordScores[index])
                                    .accessibilityIdentifier("\(ResultScreenIdentifiers.wordChip)\(index)")
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)

                Spacer()
                    .frame(height: 40)

                // Action Buttons
                VStack(spacing: 16) {
                    // Try Again Button
                    Button {
                        showPractice = true
                    } label: {
                        Text("Try Again")
                            .font(.appSubheading)
                            .foregroundColor(.accentCyan)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.cardBackground)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.accentCyan, lineWidth: 1)
                            )
                    }
                    .accessibilityLabel("Try Again")
                    .accessibilityIdentifier(ResultScreenIdentifiers.tryAgainButton)

                    // Done Button
                    Button {
                        dismiss()
                    } label: {
                        Text("Done")
                            .font(.appSubheading)
                            .foregroundColor(.appBackground)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.accentCyan)
                            .cornerRadius(12)
                    }
                    .accessibilityLabel("Done")
                    .accessibilityIdentifier(ResultScreenIdentifiers.doneButton)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }

    // MARK: - Feedback Section

    private func feedbackSection(feedback: [PronunciationFeedback]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(feedback.indices, id: \.self) { index in
                let item = feedback[index]
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: feedbackIcon(for: item.severity))
                        .foregroundColor(feedbackColor(for: item.severity))
                        .font(.system(size: 14))

                    Text(item.message)
                        .font(.appSmall)
                        .foregroundColor(.textSecondary)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .padding(.horizontal, 24)
    }

    private func feedbackIcon(for severity: FeedbackSeverity) -> String {
        switch severity {
        case .positive: return "checkmark.circle.fill"
        case .suggestion: return "lightbulb.fill"
        case .warning: return "exclamationmark.triangle.fill"
        }
    }

    private func feedbackColor(for severity: FeedbackSeverity) -> Color {
        switch severity {
        case .positive: return .accentMint
        case .suggestion: return .accentCyan
        case .warning: return .accentOrange
        }
    }

    // MARK: - Analysis

    private func analyzeRecording() async {
        // Check speech recognition permission
        await speechService.checkPermission()

        guard let result = practiceResult, let recordingURL = result.recordingURL else {
            // No recording, use mock data
            await MainActor.run {
                pronunciationScore = createMockScore()
                isAnalyzing = false
                updateWordProgress()
            }
            return
        }

        // Analyze the recording
        let speechResult = await speechService.recognizeFromFile(url: recordingURL)

        // Calculate score
        let score = ScoringService.calculateScore(
            expectedPhrase: result.expectedPhrase,
            recognitionResult: speechResult,
            recordingDuration: result.recordingDuration
        )

        await MainActor.run {
            pronunciationScore = score
            isAnalyzing = false
            updateWordProgress()
        }
    }

    private func createMockScore() -> PronunciationScore {
        let words = (practiceResult?.expectedPhrase ?? word?.expression ?? "Prepare for the meeting")
            .split(separator: " ")
            .map(String.init)

        let wordScores = words.enumerated().map { index, word in
            WordScore(
                word: word,
                score: [0.9, 0.75, 0.6, 0.95, 0.8, 0.7][index % 6],
                feedback: nil
            )
        }

        return PronunciationScore(
            overallScore: 78,
            accuracyScore: 80,
            fluencyScore: 75,
            stressScore: 78,
            wordScores: wordScores,
            feedback: [
                PronunciationFeedback(
                    type: .general,
                    message: "Good effort! Keep practicing for better results.",
                    severity: .positive
                )
            ]
        )
    }

    private func updateWordProgress() {
        guard !hasUpdatedWord else { return }
        hasUpdatedWord = true

        let finalScore = overallScore

        // Update word statistics if we have a word
        if let word = word {
            word.practiceCount += 1
            word.lastPracticed = Date()

            if finalScore > word.bestScore {
                word.bestScore = finalScore
            }

            // Update status based on score
            word.status = statusForScore(finalScore, currentStatus: word.status)
        }

        // Create practice session record
        let session = PracticeSession(
            wordExpression: word?.expression ?? practiceResult?.expectedPhrase ?? "Prepare for the meeting",
            score: finalScore,
            duration: practiceResult?.recordingDuration ?? 45,
            stressAccuracy: Double(pronunciationScore?.stressScore ?? finalScore) / 100.0,
            pronunciationAccuracy: Double(pronunciationScore?.accuracyScore ?? finalScore) / 100.0
        )
        modelContext.insert(session)
    }

    private func statusForScore(_ score: Int, currentStatus: WordStatus) -> WordStatus {
        switch score {
        case 90...100:
            return .mastered
        case 70..<90:
            return .learning
        case 50..<70:
            return .needsWork
        default:
            return currentStatus == .notStarted ? .needsWork : currentStatus
        }
    }
}

// MARK: - Score Circle View

struct ScoreCircleView: View {
    let score: Int
    var fluencyScore: Int = 0
    var accuracyScore: Int = 0

    var body: some View {
        ZStack {
            // Track (background ring)
            Circle()
                .stroke(Color.strokeDark, lineWidth: 8)
                .frame(width: 160, height: 160)
                .accessibilityIdentifier(ResultScreenIdentifiers.scoreCircleTrack)

            // Yellow ring (outer) - represents fluency
            Circle()
                .trim(from: 0, to: CGFloat(fluencyScore) / 100)
                .stroke(Color.warningYellow, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .frame(width: 170, height: 170)
                .rotationEffect(.degrees(-90))

            // Cyan ring (middle) - overall score
            Circle()
                .trim(from: 0, to: CGFloat(score) / 100)
                .stroke(Color.accentCyan, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .frame(width: 160, height: 160)
                .rotationEffect(.degrees(-90))
                .accessibilityIdentifier(ResultScreenIdentifiers.scoreCircleProgress)

            // Mint ring (inner) - accuracy
            Circle()
                .trim(from: 0, to: CGFloat(accuracyScore) / 100)
                .stroke(Color.accentMint, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .frame(width: 150, height: 150)
                .rotationEffect(.degrees(-90))

            // Score Text
            VStack(spacing: 4) {
                Text("\(score)%")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.textPrimary)
                    .accessibilityIdentifier(ResultScreenIdentifiers.scoreLabel)

                HStack(spacing: 16) {
                    Text("Fluency")
                        .font(.appSmall)
                        .foregroundColor(.warningYellow)
                        .accessibilityIdentifier(ResultScreenIdentifiers.fluencyLabel)

                    Text("Accuracy")
                        .font(.appSmall)
                        .foregroundColor(.accentMint)
                        .accessibilityIdentifier(ResultScreenIdentifiers.accuracyLabel)
                }
            }
        }
        .frame(height: 200)
    }
}

// MARK: - Stress Comparison Card

struct StressComparisonCard: View {
    var wordScores: [WordScore]

    private var barCount: Int {
        min(max(wordScores.count, 4), 8)
    }

    private var expectedHeights: [CGFloat] {
        // Generate expected stress pattern (alternating)
        (0..<barCount).map { index in
            index % 2 == 1 ? CGFloat(32) : CGFloat(12)
        }
    }

    private var actualHeights: [CGFloat] {
        guard !wordScores.isEmpty else {
            return (0..<barCount).map { _ in CGFloat(16) }
        }

        return wordScores.prefix(barCount).map { wordScore in
            CGFloat(8 + wordScore.score * 24)
        }
    }

    private func colorForScore(_ score: Double) -> Color {
        switch score {
        case 0.8...1.0: return .accentMint
        case 0.6..<0.8: return .warningYellow
        default: return Color(hex: "FF9933")
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Stress Pattern Comparison")
                .font(.appBodyMedium)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(ResultScreenIdentifiers.stressTitle)

            // Expected
            VStack(alignment: .leading, spacing: 8) {
                Text("Expected")
                    .font(.appSmall)
                    .foregroundColor(.textMuted)
                    .accessibilityIdentifier(ResultScreenIdentifiers.expectedLabel)

                HStack(spacing: 10) {
                    ForEach(0..<barCount, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.accentCyan)
                            .frame(width: 20, height: expectedHeights[index])
                            .accessibilityIdentifier("\(ResultScreenIdentifiers.expectedBar)\(index)")
                    }
                }
                .frame(height: 32, alignment: .bottom)
            }

            // Your Speech
            VStack(alignment: .leading, spacing: 8) {
                Text("Your speech")
                    .font(.appSmall)
                    .foregroundColor(.textMuted)
                    .accessibilityIdentifier(ResultScreenIdentifiers.yourSpeechLabel)

                HStack(spacing: 10) {
                    ForEach(0..<barCount, id: \.self) { index in
                        let score = index < wordScores.count ? wordScores[index].score : 0.5
                        RoundedRectangle(cornerRadius: 2)
                            .fill(colorForScore(score))
                            .frame(width: 20, height: actualHeights[index])
                            .accessibilityIdentifier("\(ResultScreenIdentifiers.actualBar)\(index)")
                    }
                }
                .frame(height: 32, alignment: .bottom)
            }
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(12)
    }
}

// MARK: - Word Chip View

struct WordChipView: View {
    let word: String
    let score: Double

    private var chipColor: Color {
        switch score {
        case 0.8...1.0:
            return .accentMint
        case 0.6..<0.8:
            return .accentCyan
        case 0.4..<0.6:
            return .warningYellow
        default:
            return Color(hex: "FF804D")
        }
    }

    var body: some View {
        Text(word)
            .font(.appSmall)
            .foregroundColor(chipColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(chipColor.opacity(0.15))
            .cornerRadius(8)
    }
}

#Preview {
    ResultScreen(selectedTab: .constant(.practice))
}
