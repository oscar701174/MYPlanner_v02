//
//  ResultScreen.swift
//  MYPlanner_v02
//
//  ============================================================
//  UI: 발음 분석 결과 화면 (Full Screen Cover로 표시)
//  ============================================================
//
//  사용 위치:
//  - PracticeScreen에서 녹음 완료 후 fullScreenCover로 표시
//
//  주요 기능:
//  - 음성 인식 결과 분석 및 점수 계산
//  - 강세 패턴 비교 (Expected vs Spoken)
//  - 단어별 발음 정확도 표시
//  - PracticeRecord 저장 (Expression 연습 기록)
//
//  포함된 컴포넌트:
//  - ScoreCircleView: 점수 원형 게이지 (Fluency/Accuracy)
//  - StressComparisonCard: 강세 패턴 비교 차트
//  - WordChipView: 단어별 점수 칩
//
//  데이터 흐름:
//  1. PracticeScreen → PracticeResult (녹음 데이터)
//  2. SpeechRecognitionService → 음성 인식
//  3. SpokenStressAnalyzer → 강세 분석
//  4. ScoringService → 점수 계산
//  5. PracticeRecord 저장 → SwiftData
//
//  SwiftUI 패턴:
//  - fullScreenCover(isPresented:) + expression 전달로 Try Again 지원
//  - @Environment(\.modelContext)로 SwiftData 저장
//  - Task + async/await로 비동기 분석
//
//  2025-01-30 수정사항:
//  - recognizedText @State 추가
//  - PracticeRecord 저장 로직 추가 (updateWordProgress)
//  - Try Again 시 expression 전달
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
    @State private var pronunciationScore: LocalPronunciationScore?
    @State private var speechService = SpeechRecognitionService()

    // Stress analysis results
    @State private var spokenStressResult: SpokenStressResult?
    @State private var expectedAccent: String = ""
    @State private var recognizedText: String = ""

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
            PracticeScreen(
                selectedTab: $selectedTab,
                word: word,
                expression: practiceResult?.expression
            )
        }
        .task {
            print("📊 ResultScreen: .task started")
            await analyzeRecording()
            print("📊 ResultScreen: .task completed")
        }
        .onAppear {
            print("📊 ResultScreen: onAppear called")
            print("📊 ResultScreen: practiceResult = \(practiceResult != nil ? "exists" : "nil")")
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
                StressComparisonCard(
                    expectedAccent: expectedAccent,
                    spokenStressResult: spokenStressResult,
                    wordScores: pronunciationScore?.wordScores ?? []
                )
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

        guard let result = practiceResult else {
            print("⚠️ ResultScreen: No practice result available")
            await MainActor.run {
                pronunciationScore = createMockScore()
                isAnalyzing = false
                updateWordProgress()
            }
            return
        }

        guard let recordingURL = result.recordingURL else {
            print("⚠️ ResultScreen: No recording URL available")
            await MainActor.run {
                pronunciationScore = createMockScore()
                isAnalyzing = false
                updateWordProgress()
            }
            return
        }

        // Verify the file exists
        guard FileManager.default.fileExists(atPath: recordingURL.path) else {
            print("⚠️ ResultScreen: Recording file does not exist at \(recordingURL.path)")
            await MainActor.run {
                pronunciationScore = createMockScore()
                isAnalyzing = false
                updateWordProgress()
            }
            return
        }

        print("🎤 ResultScreen: Analyzing recording from \(recordingURL.lastPathComponent)")
        print("🎤 ResultScreen: Expected phrase: \(result.expectedPhrase)")
        print("🎤 ResultScreen: Recording duration: \(result.recordingDuration)s")

        // Analyze the recording
        let speechResult = await speechService.recognizeFromFile(url: recordingURL)

        if let speechResult = speechResult {
            print("✅ ResultScreen: Speech recognized: \"\(speechResult.transcription)\"")
            print("✅ ResultScreen: Confidence: \(speechResult.confidence)")
        } else {
            print("❌ ResultScreen: Speech recognition failed or returned nil")
        }

        // Calculate score
        let score = ScoringService.calculateScore(
            expectedPhrase: result.expectedPhrase,
            recognitionResult: speechResult,
            recordingDuration: result.recordingDuration
        )

        print("📊 ResultScreen: Score calculated - Overall: \(score.overallScore), Accuracy: \(score.accuracyScore), Fluency: \(score.fluencyScore)")

        // Analyze spoken stress patterns using SpokenStressAnalyzer
        var stressResult: SpokenStressResult = .empty
        let finalRecognizedText = speechResult?.transcription ?? result.expectedPhrase

        if !result.recordedSamples.isEmpty {
            print("🎵 ResultScreen: Analyzing stress with \(result.recordedSamples.count) samples at \(result.sampleRate)Hz")

            stressResult = SpokenStressAnalyzer.shared.analyzeStress(
                samples: result.recordedSamples,
                sampleRate: result.sampleRate,
                recognizedText: finalRecognizedText
            )

            print("🎵 ResultScreen: Spoken stress notation: \(stressResult.accentNotation)")
            print("🎵 ResultScreen: Syllables analyzed: \(stressResult.syllables.count)")
        } else {
            print("⚠️ ResultScreen: No audio samples available for stress analysis")
        }

        // Get expected accent from AccentFormatter
        let expectedAccentNotation = AccentFormatter.shared.format(result.expectedPhrase)
        print("🎵 ResultScreen: Expected accent: \(expectedAccentNotation)")

        await MainActor.run {
            pronunciationScore = score
            spokenStressResult = stressResult
            expectedAccent = expectedAccentNotation
            recognizedText = finalRecognizedText
            isAnalyzing = false
            updateWordProgress()
        }
    }

    /// Create a score for when speech recognition fails
    private func createMockScore() -> LocalPronunciationScore {
        let words = (practiceResult?.expectedPhrase ?? word?.expression ?? "Prepare for the meeting")
            .split(separator: " ")
            .map(String.init)

        let wordScores = words.map { word in
            LocalWordScore(
                word: word,
                score: 0.0,
                feedback: "음성을 인식하지 못했습니다"
            )
        }

        return LocalPronunciationScore(
            overallScore: 0,
            accuracyScore: 0,
            fluencyScore: 0,
            stressScore: 0,
            wordScores: wordScores,
            feedback: [
                PronunciationFeedback(
                    type: .general,
                    message: "음성을 인식하지 못했습니다. 마이크에 가까이 대고 다시 시도해 주세요.",
                    severity: .warning
                ),
                PronunciationFeedback(
                    type: .pronunciation,
                    message: "조용한 환경에서 천천히 또박또박 말해보세요.",
                    severity: .suggestion
                )
            ]
        )
    }

    /// 연습 결과를 저장하고 Word/Expression 진행 상태를 업데이트
    ///
    /// 이 함수는 다음 작업을 수행합니다:
    /// 1. Word가 있으면 practiceCount, lastPracticed, bestScore 업데이트
    /// 2. Expression이 있으면 PracticeRecord 생성 및 저장
    /// 3. PracticeSession 생성 (전체 연습 기록)
    ///
    /// 중요: hasUpdatedWord 플래그로 중복 저장 방지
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

        // Save practice record for Expression
        // 2025-01-30: Expression 연습 기록을 SwiftData에 저장
        // MyExpressionsScreen에서 마지막 연습 결과를 표시하기 위해 필요
        if let expression = practiceResult?.expression {
            // Convert LocalWordScore to WordResult
            let wordResults: [WordResult] = pronunciationScore?.wordScores.map { localScore in
                WordResult(
                    originalWord: localScore.word,
                    recognizedWord: localScore.word, // Use same word as we don't have separate recognized word
                    confidence: Float(localScore.score / 100.0),
                    status: localScore.score >= 70 ? .correct : (localScore.score >= 40 ? .mispronounced : .missing)
                )
            } ?? []

            let practiceRecord = PracticeRecord(
                expression: expression,
                overallAccuracy: Float(finalScore) / 100.0,
                recognizedText: recognizedText,
                originalText: practiceResult?.expectedPhrase ?? expression.english,
                engineType: "apple",
                wordResults: wordResults,
                spokenAccent: spokenStressResult?.accentNotation
            )

            modelContext.insert(practiceRecord)
            expression.isPracticed = true

            print("📝 ResultScreen: Saved PracticeRecord for expression: \(expression.english)")
            print("📝 ResultScreen: Accuracy: \(practiceRecord.overallAccuracy), Recognized: \(recognizedText)")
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

    private func statusForScore(_ score: Int, currentStatus: LearningStatus) -> LearningStatus {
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
    var expectedAccent: String
    var spokenStressResult: SpokenStressResult?
    var wordScores: [LocalWordScore]

    // Parse expected accent to get stress levels
    private var expectedStressLevels: [StressLevel] {
        parseAccentToStressLevels(expectedAccent)
    }

    // Get spoken stress levels from SpokenStressAnalyzer
    private var spokenStressLevels: [StressLevel] {
        guard let result = spokenStressResult, !result.syllables.isEmpty else {
            return []
        }
        return result.syllables.map { $0.stressLevel }
    }

    private var barCount: Int {
        let maxBars = max(expectedStressLevels.count, spokenStressLevels.count)
        return min(max(maxBars, 4), 12)
    }

    // Convert StressLevel to bar height
    private func heightForStressLevel(_ level: StressLevel) -> CGFloat {
        switch level {
        case .primary: return 32
        case .secondary: return 20
        case .none: return 10
        }
    }

    // Parse accent notation to stress levels
    // UPPERCASE = primary, «markers» = secondary, lowercase = none
    private func parseAccentToStressLevels(_ accent: String) -> [StressLevel] {
        var levels: [StressLevel] = []
        var currentWord = ""
        var inSecondary = false

        for char in accent {
            if char == "«" {
                // Start of secondary stress marker
                if !currentWord.isEmpty {
                    levels.append(stressLevelForWord(currentWord))
                    currentWord = ""
                }
                inSecondary = true
            } else if char == "»" {
                // End of secondary stress marker
                if !currentWord.isEmpty {
                    levels.append(.secondary)
                    currentWord = ""
                }
                inSecondary = false
            } else if char == "-" {
                // Syllable separator
                if !currentWord.isEmpty {
                    if inSecondary {
                        levels.append(.secondary)
                    } else {
                        levels.append(stressLevelForWord(currentWord))
                    }
                    currentWord = ""
                }
            } else if char.isLetter {
                currentWord.append(char)
            }
        }

        // Handle remaining word
        if !currentWord.isEmpty {
            if inSecondary {
                levels.append(.secondary)
            } else {
                levels.append(stressLevelForWord(currentWord))
            }
        }

        return levels
    }

    private func stressLevelForWord(_ word: String) -> StressLevel {
        let uppercaseCount = word.filter { $0.isUppercase }.count
        let totalCount = word.count

        if totalCount == 0 { return .none }

        let ratio = Double(uppercaseCount) / Double(totalCount)
        if ratio >= 0.5 {
            return .primary
        } else {
            return .none
        }
    }

    private func colorForStressMatch(expected: StressLevel, spoken: StressLevel) -> Color {
        if expected == spoken {
            return .accentMint  // Match
        } else if abs(expected.rawValue - spoken.rawValue) == 1 {
            return .warningYellow  // Close
        } else {
            return Color(hex: "FF9933")  // Mismatch
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Stress Pattern Comparison")
                .font(.appBodyMedium)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(ResultScreenIdentifiers.stressTitle)

            // Expected stress pattern
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Expected")
                        .font(.appSmall)
                        .foregroundColor(.textMuted)
                    Spacer()
                    Text(expectedAccent.isEmpty ? "-" : expectedAccent)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(.textMuted)
                        .lineLimit(1)
                }
                .accessibilityIdentifier(ResultScreenIdentifiers.expectedLabel)

                HStack(spacing: 6) {
                    ForEach(0..<barCount, id: \.self) { index in
                        let level = index < expectedStressLevels.count ? expectedStressLevels[index] : .none
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.accentCyan)
                            .frame(width: 16, height: heightForStressLevel(level))
                            .accessibilityIdentifier("\(ResultScreenIdentifiers.expectedBar)\(index)")
                    }
                }
                .frame(height: 32, alignment: .bottom)
            }

            // Your speech stress pattern
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Your speech")
                        .font(.appSmall)
                        .foregroundColor(.textMuted)
                    Spacer()
                    Text(spokenStressResult?.accentNotation ?? "-")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(.textMuted)
                        .lineLimit(1)
                }
                .accessibilityIdentifier(ResultScreenIdentifiers.yourSpeechLabel)

                HStack(spacing: 6) {
                    ForEach(0..<barCount, id: \.self) { index in
                        let spokenLevel = index < spokenStressLevels.count ? spokenStressLevels[index] : .none
                        let expectedLevel = index < expectedStressLevels.count ? expectedStressLevels[index] : .none

                        RoundedRectangle(cornerRadius: 2)
                            .fill(colorForStressMatch(expected: expectedLevel, spoken: spokenLevel))
                            .frame(width: 16, height: heightForStressLevel(spokenLevel))
                            .accessibilityIdentifier("\(ResultScreenIdentifiers.actualBar)\(index)")
                    }
                }
                .frame(height: 32, alignment: .bottom)
            }

            // Legend
            HStack(spacing: 16) {
                legendItem(color: .accentMint, label: "Match")
                legendItem(color: .warningYellow, label: "Close")
                legendItem(color: Color(hex: "FF9933"), label: "Needs work")
            }
            .font(.system(size: 10))
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(12)
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .foregroundColor(.textMuted)
        }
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
    ResultScreen(selectedTab: .constant(.myExpressions))
}
