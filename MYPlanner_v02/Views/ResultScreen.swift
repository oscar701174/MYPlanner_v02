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
//  2025-02-01 수정사항:
//  - 인라인 듣기/말하기 버튼 추가 (StressComparisonCard 아래)
//  - TTSService 연동: Listen 버튼으로 기대 발음 청취
//  - AudioRecordingService 연동: Speak 버튼으로 즉시 녹음
//  - 녹음 후 자동 재분석 및 결과 업데이트
//

import SwiftUI
import SwiftData

struct ResultScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Binding var selectedTab: Tab
    @State private var hasUpdatedWord = false
    @State private var isAnalyzing = true
    @State private var pronunciationScore: LocalPronunciationScore?
    @State private var speechService = SpeechRecognitionService()

    // Stress analysis results
    @State private var spokenStressResult: SpokenStressResult?
    @State private var expectedAccent: String = ""
    @State private var recognizedText: String = ""

    // TTS and Recording for inline practice
    @State private var ttsService = TTSService()
    @State private var recordingService = AudioRecordingService()
    @State private var isInlineRecording = false
    @State private var isReanalyzing = false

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
        VStack(spacing: 0) {
            // Fixed Header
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
            .padding(.bottom, 16)
            .background(Color.appBackground)

            // Scrollable Content
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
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

                    // Stress Comparison Card with inline practice buttons
                    StressComparisonCard(
                        originalText: practiceResult?.expectedPhrase ?? word?.expression ?? "",
                        expectedAccent: expectedAccent,
                        spokenStressResult: spokenStressResult,
                        wordScores: pronunciationScore?.wordScores ?? [],
                        // TTS callbacks
                        isSpeaking: ttsService.isSpeaking,
                        currentSpeakingWord: ttsService.isSpeaking ? ttsService.currentWord : nil,
                        onListenTap: { playTTS() },
                        // Recording callbacks
                        isRecording: isInlineRecording,
                        isAnalyzing: isReanalyzing,
                        onRecordPress: { startInlineRecording() },
                        onRecordRelease: { stopInlineRecordingAndReanalyze() }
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
                        // Done Button - Navigate to My Expressions
                        Button {
                            selectedTab = .myExpressions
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
    }

    // MARK: - TTS Playback

    private func playTTS() {
        if ttsService.isSpeaking {
            ttsService.stop()
        } else {
            let textToSpeak = practiceResult?.expectedPhrase ?? word?.expression ?? ""
            ttsService.speak(textToSpeak)
        }
    }

    // MARK: - Inline Recording

    private func startInlineRecording() {
        // Stop TTS if playing
        ttsService.stop()

        // Reset for new recording
        isInlineRecording = true
        recordingService.startRecording()
        print("🎤 ResultScreen: Inline recording started")
    }

    private func stopInlineRecordingAndReanalyze() {
        isInlineRecording = false
        recordingService.stopRecording()
        isReanalyzing = true

        print("🎤 ResultScreen: Inline recording stopped, starting reanalysis...")

        // Capture recording data
        let samples = recordingService.recordedSamples
        let sampleRate = Double(recordingService.recordedSampleRate)
        let recordingURL = recordingService.getRecordingURL()
        let duration = recordingService.getRecordingDuration()

        Task {
            await reanalyzeRecording(
                recordingURL: recordingURL,
                samples: samples,
                sampleRate: sampleRate,
                duration: duration
            )
        }
    }

    private func reanalyzeRecording(
        recordingURL: URL?,
        samples: [Float],
        sampleRate: Double,
        duration: TimeInterval
    ) async {
        let expectedPhrase = practiceResult?.expectedPhrase ?? word?.expression ?? ""

        // Speech recognition
        var newRecognizedText = expectedPhrase
        if let url = recordingURL {
            if let speechResult = await speechService.recognizeFromFile(url: url) {
                newRecognizedText = speechResult.transcription
                print("✅ ResultScreen: Reanalysis recognized: \"\(newRecognizedText)\"")
            }
        }

        // Calculate new score
        var speechResult: LocalSpeechResult?
        if let url = recordingURL {
            speechResult = await speechService.recognizeFromFile(url: url)
        }
        let newScore = ScoringService.calculateScore(
            expectedPhrase: expectedPhrase,
            recognitionResult: speechResult,
            recordingDuration: duration
        )

        // Analyze stress pattern
        var newStressResult: SpokenStressResult = .empty
        if !samples.isEmpty {
            newStressResult = SpokenStressAnalyzer.shared.analyzeStress(
                samples: samples,
                sampleRate: Int(sampleRate),
                recognizedText: newRecognizedText
            )
            print("🎵 ResultScreen: Reanalysis stress: \(newStressResult.accentNotation)")
        }

        // Update UI on main thread
        await MainActor.run {
            pronunciationScore = newScore
            spokenStressResult = newStressResult
            recognizedText = newRecognizedText
            isReanalyzing = false

            // Clear samples
            recordingService.clearRecordedSamples()

            print("📊 ResultScreen: Reanalysis complete - Score: \(newScore.overallScore)%")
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

// MARK: - Stress Comparison Card (MYPlanner Style + Waveform)

struct StressComparisonCard: View {
    var originalText: String  // 원본 문장 (단어 분리용)
    var expectedAccent: String
    var spokenStressResult: SpokenStressResult?
    var wordScores: [LocalWordScore]

    // TTS callbacks (Listen button)
    var isSpeaking: Bool = false
    var currentSpeakingWord: String? = nil  // 현재 발음 중인 단어 (하이라이팅용)
    var onListenTap: (() -> Void)?

    // Recording callbacks (Speak button - hold to record)
    var isRecording: Bool = false
    var isAnalyzing: Bool = false
    var onRecordPress: (() -> Void)?
    var onRecordRelease: (() -> Void)?

    // 원본 문장에서 단어 추출
    private var originalWords: [String] {
        originalText
            .components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }
            .map { $0.trimmingCharacters(in: .punctuationCharacters) }
    }

    // 단어별 expected accent (AccentFormatter 로직 사용)
    private var wordAccents: [String] {
        originalWords.map { word in
            AccentFormatter.shared.formatWord(word)
        }
    }

    // 단어별 expected stress level
    private var expectedStressLevels: [StressLevel] {
        wordAccents.map { accent in
            getStressLevelFromAccent(accent)
        }
    }

    // 단어별 spoken stress level (SpokenStressResult에서)
    private var spokenStressLevels: [StressLevel] {
        guard let result = spokenStressResult, !result.syllables.isEmpty else {
            return Array(repeating: .none, count: originalWords.count)
        }
        // SpokenStressAnalyzer는 단어 단위로 분석하므로 syllables가 단어별로 매핑됨
        return result.syllables.prefix(originalWords.count).map { $0.stressLevel }
    }

    // 단어별 비교 결과
    private var wordComparisons: [WordStressComparison] {
        zip(originalWords.indices, originalWords).map { index, word in
            let expected = index < expectedStressLevels.count ? expectedStressLevels[index] : .none
            let spoken = index < spokenStressLevels.count ? spokenStressLevels[index] : .none

            let matchStatus: StressMatchStatus
            if expected == spoken {
                matchStatus = .match
            } else if abs(expected.rawValue - spoken.rawValue) == 1 {
                matchStatus = .close
            } else {
                matchStatus = .mismatch
            }

            return WordStressComparison(
                word: word,
                expectedAccent: index < wordAccents.count ? wordAccents[index] : word,
                spokenAccent: formatSpokenWord(word, stress: spoken),
                expectedStress: expected,
                spokenStress: spoken,
                matchStatus: matchStatus
            )
        }
    }

    // 리듬 그룹 (기능어 + 내용어를 연결)
    private var expectedRhythmGroups: [RhythmGroup] {
        RhythmGroupBuilder.buildGroups(from: wordComparisons)
    }

    private var spokenRhythmGroups: [RhythmGroup] {
        RhythmGroupBuilder.buildSpokenGroups(from: wordComparisons)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Title
            Text("Stress Pattern Comparison")
                .font(.appBodyMedium)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(ResultScreenIdentifiers.stressTitle)

            // Expected Section (MYPlanner 스타일 - 단어별 강세 표시)
            VStack(alignment: .leading, spacing: 6) {
                Text("Expected")
                    .font(.appSmall)
                    .foregroundColor(.textMuted)
                    .accessibilityIdentifier(ResultScreenIdentifiers.expectedLabel)

                // 단어별 강세 하이라이팅
                expectedAccentView
            }

            // Waveform Style Comparison (개선안 3)
            waveformComparison

            // Your Speech Section (MYPlanner 스타일)
            VStack(alignment: .leading, spacing: 6) {
                Text("Your speech")
                    .font(.appSmall)
                    .foregroundColor(.textMuted)
                    .accessibilityIdentifier(ResultScreenIdentifiers.yourSpeechLabel)

                // 사용자 발음 강세 표시
                spokenAccentView
            }

            // Word-by-word Feedback (개선안 4)
            if wordComparisons.contains(where: { $0.matchStatus != .match }) {
                wordFeedbackSection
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

    // MARK: - Expected Accent View (리듬 그룹 기반 - 기능어+내용어 연결 표시)
    /// 리듬 그룹으로 표시: "couldyou" "PASS" "theSALT" "PLEASE"
    /// 기능어(could, you, the)는 다음 강세 단어에 붙어서 표시됨

    private var expectedAccentView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(expectedRhythmGroups) { group in
                    RhythmGroupText(
                        group: group,
                        isHighlighted: group.isHighlighted(currentWord: currentSpeakingWord)
                    )
                    .animation(.easeInOut(duration: 0.15), value: currentSpeakingWord)
                }
            }
        }
        .animation(.easeInOut(duration: 0.15), value: currentSpeakingWord)
    }

    /// 현재 TTS에서 발음 중인 단어인지 확인
    private func isWordHighlighted(_ word: String) -> Bool {
        guard let speakingWord = currentSpeakingWord, !speakingWord.isEmpty else {
            return false
        }
        // 대소문자 무시하고 비교, 부분 매칭도 허용
        return speakingWord.lowercased() == word.lowercased() ||
               word.lowercased().contains(speakingWord.lowercased()) ||
               speakingWord.lowercased().contains(word.lowercased())
    }

    /// 파형에서 하이라이트할 단어 인덱스들
    private var highlightedWordIndices: Set<Int> {
        guard let speakingWord = currentSpeakingWord, !speakingWord.isEmpty else {
            return []
        }
        var indices = Set<Int>()
        for (index, comparison) in wordComparisons.enumerated() {
            if isWordHighlighted(comparison.word) {
                indices.insert(index)
            }
        }
        return indices
    }

    // MARK: - Spoken Accent View (리듬 그룹 기반 - 사용자 발음 표시)
    /// 사용자 발음을 리듬 그룹으로 표시, 매칭 상태에 따른 색상 구분

    private var spokenAccentView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(spokenRhythmGroups) { group in
                    SpokenRhythmGroupText(group: group)
                }
            }
        }
    }

    // MARK: - Waveform Style Comparison (연속 리듬)

    private var waveformComparison: some View {
        VStack(spacing: 8) {
            // Listen Button (Expected 위)
            if onListenTap != nil {
                HStack {
                    Spacer()
                    MiniListenButton(
                        isSpeaking: isSpeaking,
                        isDisabled: isRecording || isAnalyzing,
                        onTap: { onListenTap?() }
                    )
                }
            }

            // Expected Waveform (위쪽)
            VStack(alignment: .leading, spacing: 4) {
                // 단어 레이블 (TTS 하이라이팅 적용)
                HStack(spacing: 0) {
                    ForEach(Array(wordComparisons.enumerated()), id: \.offset) { _, comparison in
                        let isHighlighted = isWordHighlighted(comparison.word)
                        Text(comparison.word)
                            .font(.system(size: isHighlighted ? 10 : 9, weight: isHighlighted ? .bold : .regular))
                            .foregroundColor(isHighlighted ? .accentCyan : .textMuted)
                            .frame(maxWidth: .infinity)
                            .scaleEffect(isHighlighted ? 1.1 : 1.0)
                            .animation(.easeInOut(duration: 0.1), value: isHighlighted)
                    }
                }

                // Expected 연속 웨이브 (하이라이팅 포함)
                ContinuousWaveViewWithHighlight(
                    stressLevels: wordComparisons.map { $0.expectedStress },
                    highlightedIndices: highlightedWordIndices,
                    color: .accentCyan,
                    label: "Expected"
                )
                .accessibilityIdentifier(ResultScreenIdentifiers.expectedLabel)
            }

            // 비교 아이콘 행
            HStack(spacing: 0) {
                ForEach(Array(wordComparisons.enumerated()), id: \.offset) { _, comparison in
                    Image(systemName: iconForMatchStatus(comparison.matchStatus))
                        .font(.system(size: 12))
                        .foregroundColor(colorForMatchStatus(comparison.matchStatus))
                        .frame(maxWidth: .infinity)
                }
            }

            // Your Speech Waveform (아래쪽)
            VStack(alignment: .leading, spacing: 4) {
                // Spoken 연속 웨이브 (Match 상태별 색상)
                ContinuousWaveViewWithColors(
                    stressLevels: wordComparisons.map { $0.spokenStress },
                    matchStatuses: wordComparisons.map { $0.matchStatus },
                    label: "Your speech"
                )
                .accessibilityIdentifier(ResultScreenIdentifiers.yourSpeechLabel)
            }

            // Mini Record Button (Your Speech 아래)
            if onRecordPress != nil {
                HStack {
                    Spacer()
                    MiniRecordButton(
                        isRecording: isRecording,
                        isAnalyzing: isAnalyzing,
                        isDisabled: isSpeaking,
                        onPress: { onRecordPress?() },
                        onRelease: { onRecordRelease?() }
                    )
                }
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Word Feedback Section

    private var wordFeedbackSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(wordComparisons.filter { $0.matchStatus != .match }, id: \.word) { comparison in
                HStack(spacing: 6) {
                    Image(systemName: iconForMatchStatus(comparison.matchStatus))
                        .font(.system(size: 10))
                        .foregroundColor(colorForMatchStatus(comparison.matchStatus))

                    Text(feedbackMessage(for: comparison))
                        .font(.system(size: 11))
                        .foregroundColor(.textSecondary)
                }
            }
        }
        .padding(.top, 4)
    }

    // MARK: - Helper Functions

    private func getStressLevelFromAccent(_ accent: String) -> StressLevel {
        let uppercaseCount = accent.filter { $0.isUppercase }.count
        let letterCount = accent.filter { $0.isLetter }.count

        if letterCount == 0 { return .none }

        // «markers» for secondary
        if accent.contains("«") || accent.contains("»") {
            return .secondary
        }

        let ratio = Double(uppercaseCount) / Double(letterCount)
        if ratio >= 0.5 {
            return .primary
        } else {
            return .none
        }
    }

    private func formatSpokenWord(_ word: String, stress: StressLevel) -> String {
        switch stress {
        case .primary:
            return word.uppercased()
        case .secondary:
            return "«\(word.lowercased())»"
        case .none:
            return word.lowercased()
        }
    }

    private func heightForStressLevel(_ level: StressLevel) -> CGFloat {
        switch level {
        case .primary: return 32
        case .secondary: return 20
        case .none: return 10
        }
    }

    private func colorForMatchStatus(_ status: StressMatchStatus) -> Color {
        switch status {
        case .match: return .accentMint
        case .close: return .warningYellow
        case .mismatch: return Color(hex: "FF9933")
        }
    }

    private func iconForMatchStatus(_ status: StressMatchStatus) -> String {
        switch status {
        case .match: return "checkmark.circle.fill"
        case .close: return "exclamationmark.circle.fill"
        case .mismatch: return "xmark.circle.fill"
        }
    }

    private func feedbackMessage(for comparison: WordStressComparison) -> String {
        let word = "\"\(comparison.word.capitalized)\""
        switch (comparison.expectedStress, comparison.spokenStress) {
        case (.primary, .none):
            return "\(word) - 강세를 더 세게 발음하세요"
        case (.primary, .secondary):
            return "\(word) - 강세가 약간 부족해요"
        case (.none, .primary):
            return "\(word) - 강세 없이 약하게 발음하세요"
        case (.secondary, .primary):
            return "\(word) - 강세를 조금 줄여보세요"
        case (.secondary, .none):
            return "\(word) - 약간의 강세가 필요해요"
        case (.none, .secondary):
            return "\(word) - 조금 더 약하게 발음하세요"
        default:
            return "\(word) - 강세 패턴을 확인하세요"
        }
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

// MARK: - Supporting Types

struct WordStressComparison: Identifiable {
    let id = UUID()
    let word: String
    let expectedAccent: String  // e.g., "DIN-ner"
    let spokenAccent: String    // e.g., "dinner" or "DINNER"
    let expectedStress: StressLevel
    let spokenStress: StressLevel
    let matchStatus: StressMatchStatus
}

enum StressMatchStatus {
    case match
    case close
    case mismatch
}

// MARK: - Accent Styled Text (MYPlanner 스타일)
/// 대문자는 빨간색/강조색, 소문자는 흐린색으로 표시
/// Example: "DOIng" → "DOI"(빨강) + "ng"(회색)
/// isHighlighted가 true면 글자 크기 증가 + 색상 밝게 (TTS 하이라이팅용)

struct AccentStyledText: View {
    let text: String
    let baseColor: Color
    var isHighlighted: Bool = false

    // 하이라이트 시 크기 배율
    private let highlightScale: CGFloat = 1.3

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, char in
                Text(String(char))
                    .font(.system(
                        size: fontSize(for: char),
                        weight: fontWeight(for: char)
                    ))
                    .foregroundColor(charColor(char))
            }
        }
    }

    private func fontSize(for char: Character) -> CGFloat {
        let baseSize: CGFloat = char.isUppercase ? 15 : 13
        return isHighlighted ? baseSize * highlightScale : baseSize
    }

    private func fontWeight(for char: Character) -> Font.Weight {
        if isHighlighted {
            return .bold
        }
        return char.isUppercase ? .bold : .regular
    }

    private func charColor(_ char: Character) -> Color {
        if isHighlighted {
            // 하이라이트 시 전체 밝게 (opacity 1.0)
            return baseColor
        } else if char.isUppercase {
            // 대문자는 원래 색상 (opacity 0.6)
            return baseColor.opacity(0.6)
        } else if char == "«" || char == "»" {
            return baseColor.opacity(0.3)
        } else {
            // 소문자는 더 흐리게 (opacity 0.3)
            return baseColor.opacity(0.3)
        }
    }
}

// MARK: - Rhythm Group (리듬 그룹 - 기능어와 내용어를 연결하여 자연스러운 발음 표시)
/// English function words that typically attach to content words
/// 기능어(function words): 문법적 역할을 하는 약하게 발음되는 단어들
/// 내용어(content words): 의미를 담는 강하게 발음되는 단어들

enum FunctionWords {
    /// 일반적인 기능어 목록 (약하게 발음됨)
    static let list: Set<String> = [
        // Articles (관사)
        "a", "an", "the",
        // Pronouns (대명사)
        "i", "you", "he", "she", "it", "we", "they", "me", "him", "her", "us", "them",
        "my", "your", "his", "her", "its", "our", "their",
        // Prepositions (전치사)
        "to", "for", "of", "in", "on", "at", "by", "with", "from", "as",
        // Auxiliaries (조동사)
        "can", "could", "will", "would", "shall", "should", "may", "might", "must",
        "do", "does", "did", "have", "has", "had", "be", "am", "is", "are", "was", "were",
        // Conjunctions (접속사)
        "and", "or", "but", "so", "if", "that", "when", "while", "because",
        // Others
        "not", "just", "about"
    ]

    /// 단어가 기능어인지 확인
    static func isFunctionWord(_ word: String) -> Bool {
        list.contains(word.lowercased().trimmingCharacters(in: .punctuationCharacters))
    }
}

/// 리듬 그룹 - 연속으로 발음되는 단어들의 묶음
struct RhythmGroup: Identifiable {
    let id = UUID()
    let words: [WordStressInfo]

    /// 그룹 내에서 가장 강한 강세 레벨
    var dominantStress: StressLevel {
        words.map(\.stressLevel).max(by: { $0.rawValue < $1.rawValue }) ?? .none
    }

    /// 그룹이 하이라이트되어야 하는지 (TTS 재생 중)
    func isHighlighted(currentWord: String?) -> Bool {
        guard let current = currentWord?.lowercased(), !current.isEmpty else { return false }
        return words.contains { word in
            word.text.lowercased() == current ||
            word.text.lowercased().contains(current) ||
            current.contains(word.text.lowercased())
        }
    }
}

struct WordStressInfo {
    let text: String
    let stressLevel: StressLevel
    let matchStatus: StressMatchStatus?
}

/// 리듬 그룹 생성기
enum RhythmGroupBuilder {
    /// 단어 배열을 리듬 그룹으로 분할
    /// 규칙: 기능어들은 다음에 오는 내용어(강세 단어)에 붙음
    /// 예: "Could you pass the salt please" → [couldyou] [PASS] [theSALT] [PLEASE]
    static func buildGroups(from comparisons: [WordStressComparison]) -> [RhythmGroup] {
        var groups: [RhythmGroup] = []
        var currentGroupWords: [WordStressInfo] = []

        for comparison in comparisons {
            let isFunctionWord = FunctionWords.isFunctionWord(comparison.word)
            let hasStress = comparison.expectedStress == .primary || comparison.expectedStress == .secondary

            let wordInfo = WordStressInfo(
                text: comparison.word,
                stressLevel: comparison.expectedStress,
                matchStatus: comparison.matchStatus
            )

            if isFunctionWord && !hasStress {
                // 기능어: 현재 그룹에 추가 (다음 강세 단어에 붙음)
                currentGroupWords.append(wordInfo)
            } else {
                // 내용어/강세 단어: 현재 축적된 기능어들과 함께 그룹 생성
                currentGroupWords.append(wordInfo)
                groups.append(RhythmGroup(words: currentGroupWords))
                currentGroupWords = []
            }
        }

        // 남은 기능어들이 있으면 마지막 그룹으로 추가
        if !currentGroupWords.isEmpty {
            groups.append(RhythmGroup(words: currentGroupWords))
        }

        return groups
    }

    /// Spoken stress용 리듬 그룹 생성
    static func buildSpokenGroups(from comparisons: [WordStressComparison]) -> [RhythmGroup] {
        var groups: [RhythmGroup] = []
        var currentGroupWords: [WordStressInfo] = []

        for comparison in comparisons {
            let isFunctionWord = FunctionWords.isFunctionWord(comparison.word)
            let hasStress = comparison.spokenStress == .primary || comparison.spokenStress == .secondary

            let wordInfo = WordStressInfo(
                text: comparison.word,
                stressLevel: comparison.spokenStress,
                matchStatus: comparison.matchStatus
            )

            // Expected 기준으로 그룹화 (같은 구조 유지)
            let expectedHasStress = comparison.expectedStress == .primary || comparison.expectedStress == .secondary

            if isFunctionWord && !expectedHasStress {
                currentGroupWords.append(wordInfo)
            } else {
                currentGroupWords.append(wordInfo)
                groups.append(RhythmGroup(words: currentGroupWords))
                currentGroupWords = []
            }
        }

        if !currentGroupWords.isEmpty {
            groups.append(RhythmGroup(words: currentGroupWords))
        }

        return groups
    }
}

// MARK: - Rhythm Group Text View (리듬 그룹 단위로 표시 - 글자 크기 + Opacity 기반)
/// 연결된 단어들을 하나의 그룹으로 표시 (기능어 + 내용어)
/// 하이라이트 시 배경 대신 글자 크기와 opacity로 표현
/// Example: "couldyou" "PASS" "theSALT" "PLEASE"

struct RhythmGroupText: View {
    let group: RhythmGroup
    var isHighlighted: Bool = false

    // 하이라이트 시 크기 배율
    private let highlightScale: CGFloat = 1.25

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(group.words.enumerated()), id: \.offset) { _, wordInfo in
                Text(displayText(for: wordInfo))
                    .font(.system(size: fontSize(for: wordInfo), weight: fontWeight(for: wordInfo)))
                    .foregroundColor(textColor(for: wordInfo))
            }
        }
    }

    private func displayText(for info: WordStressInfo) -> String {
        switch info.stressLevel {
        case .primary:
            return info.text.uppercased()
        case .secondary:
            return info.text.capitalized
        case .none:
            return info.text.lowercased()
        }
    }

    private func fontSize(for info: WordStressInfo) -> CGFloat {
        let baseSize: CGFloat = switch info.stressLevel {
        case .primary: 18
        case .secondary: 15
        case .none: 12
        }
        return isHighlighted ? baseSize * highlightScale : baseSize
    }

    private func fontWeight(for info: WordStressInfo) -> Font.Weight {
        if isHighlighted {
            switch info.stressLevel {
            case .primary: return .heavy
            case .secondary: return .bold
            case .none: return .medium
            }
        }
        switch info.stressLevel {
        case .primary: return .bold
        case .secondary: return .semibold
        case .none: return .light
        }
    }

    private func textColor(for info: WordStressInfo) -> Color {
        if isHighlighted {
            // 하이라이트 시: 밝은 민트색
            return .accentMint
        }

        // 강세 레벨에 따른 색상 + opacity
        switch info.stressLevel {
        case .primary:
            return .accentCyan  // 밝은 시안
        case .secondary:
            return .accentCyan.opacity(0.65)  // 약간 흐린 시안
        case .none:
            return .textMuted.opacity(0.6)  // 흐린 회색
        }
    }
}

// MARK: - Spoken Rhythm Group Text View (사용자 발음 리듬 그룹)
/// 매칭 상태에 따른 색상 표시

struct SpokenRhythmGroupText: View {
    let group: RhythmGroup

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(group.words.enumerated()), id: \.offset) { _, wordInfo in
                Text(displayText(for: wordInfo))
                    .font(.system(size: fontSize(for: wordInfo), weight: fontWeight(for: wordInfo)))
                    .foregroundColor(textColor(for: wordInfo))
            }
        }
        .padding(.horizontal, 2)
        .padding(.vertical, 2)
    }

    private func displayText(for info: WordStressInfo) -> String {
        switch info.stressLevel {
        case .primary:
            return info.text.uppercased()
        case .secondary:
            return info.text.capitalized
        case .none:
            return info.text.lowercased()
        }
    }

    private func fontSize(for info: WordStressInfo) -> CGFloat {
        switch info.stressLevel {
        case .primary: return 18
        case .secondary: return 15
        case .none: return 12
        }
    }

    private func fontWeight(for info: WordStressInfo) -> Font.Weight {
        switch info.stressLevel {
        case .primary: return .bold
        case .secondary: return .semibold
        case .none: return .light
        }
    }

    private func textColor(for info: WordStressInfo) -> Color {
        guard let status = info.matchStatus else { return .textMuted }
        switch status {
        case .match:
            return .accentMint
        case .close:
            return .warningYellow
        case .mismatch:
            return Color(hex: "FF9933")
        }
    }
}

// MARK: - Word Stress Text (학습 효율 강화 - 단어별 크기/색상으로 강세 표시)
/// 강세 단어는 크고 밝게, 비강세 단어는 작고 흐리게 표시
/// Example: "could you PASS the SALT PLEASE" → could(작음), you(작음), PASS(큼), the(작음), SALT(큼), PLEASE(큼)

struct WordStressText: View {
    let word: String
    let stressLevel: StressLevel
    var isHighlighted: Bool = false

    var body: some View {
        Text(displayText)
            .font(.system(size: fontSize, weight: fontWeight))
            .foregroundColor(textColor)
    }

    // 강세 레벨에 따른 표시 텍스트
    private var displayText: String {
        switch stressLevel {
        case .primary:
            return word.uppercased()
        case .secondary:
            return word.capitalized
        case .none:
            return word.lowercased()
        }
    }

    // 강세 레벨에 따른 글자 크기
    private var fontSize: CGFloat {
        let baseSize: CGFloat = switch stressLevel {
        case .primary: 18
        case .secondary: 15
        case .none: 13
        }
        return isHighlighted ? baseSize * 1.2 : baseSize
    }

    // 강세 레벨에 따른 글자 두께
    private var fontWeight: Font.Weight {
        if isHighlighted {
            return .bold
        }
        switch stressLevel {
        case .primary: return .bold
        case .secondary: return .semibold
        case .none: return .regular
        }
    }

    // 강세 레벨에 따른 색상
    private var textColor: Color {
        if isHighlighted {
            return .accentMint  // 하이라이트 시 밝은 민트색
        }
        switch stressLevel {
        case .primary:
            return .accentCyan  // 강세: 밝은 시안
        case .secondary:
            return .accentCyan.opacity(0.7)  // 중간 강세: 약간 흐린 시안
        case .none:
            return .textMuted  // 비강세: 흐린 회색
        }
    }
}

// MARK: - Spoken Word Stress Text (사용자 발음 - 매칭 상태에 따른 색상)
/// 사용자가 발음한 강세 패턴을 표시, 기대 강세와 비교하여 색상 구분

struct SpokenWordStressText: View {
    let word: String
    let stressLevel: StressLevel
    let matchStatus: StressMatchStatus

    var body: some View {
        Text(displayText)
            .font(.system(size: fontSize, weight: fontWeight))
            .foregroundColor(textColor)
    }

    // 강세 레벨에 따른 표시 텍스트
    private var displayText: String {
        switch stressLevel {
        case .primary:
            return word.uppercased()
        case .secondary:
            return word.capitalized
        case .none:
            return word.lowercased()
        }
    }

    // 강세 레벨에 따른 글자 크기
    private var fontSize: CGFloat {
        switch stressLevel {
        case .primary: return 18
        case .secondary: return 15
        case .none: return 13
        }
    }

    // 강세 레벨에 따른 글자 두께
    private var fontWeight: Font.Weight {
        switch stressLevel {
        case .primary: return .bold
        case .secondary: return .semibold
        case .none: return .regular
        }
    }

    // 매칭 상태에 따른 색상
    private var textColor: Color {
        switch matchStatus {
        case .match:
            return .accentMint  // 일치: 밝은 민트
        case .close:
            return .warningYellow  // 근접: 노란색
        case .mismatch:
            return Color(hex: "FF9933")  // 불일치: 주황색
        }
    }
}

// MARK: - Continuous Wave View With Highlight (TTS 하이라이팅 지원)
/// 강세 패턴을 연속된 파형으로 시각화하며, 특정 구간 하이라이트 가능

struct ContinuousWaveViewWithHighlight: View {
    let stressLevels: [StressLevel]
    var highlightedIndices: Set<Int> = []
    let color: Color
    let label: String

    var body: some View {
        GeometryReader { geometry in
            let totalWidth = geometry.size.width
            let segmentWidth = totalWidth / CGFloat(max(stressLevels.count, 1))

            Canvas { context, size in
                let centerY = size.height / 2
                let maxAmplitude = size.height / 2 - 4

                // 각 세그먼트별로 그리기 (하이라이트 구간 구분)
                for (index, level) in stressLevels.enumerated() {
                    let isHighlighted = highlightedIndices.contains(index)
                    let segmentColor = isHighlighted ? Color.accentMint : color
                    let amplitude = amplitudeForLevel(level, maxAmplitude: maxAmplitude)
                    let startX = CGFloat(index) * segmentWidth
                    let endX = startX + segmentWidth
                    let midX = (startX + endX) / 2

                    // 이전/다음 진폭 계산
                    let prevAmplitude: CGFloat = index > 0
                        ? amplitudeForLevel(stressLevels[index - 1], maxAmplitude: maxAmplitude) * 0.5
                        : amplitude * 0.2

                    let nextAmplitude: CGFloat = index < stressLevels.count - 1
                        ? amplitudeForLevel(stressLevels[index + 1], maxAmplitude: maxAmplitude) * 0.5
                        : amplitude * 0.2

                    // 웨이브 경로
                    var path = Path()
                    path.move(to: CGPoint(x: startX, y: centerY - prevAmplitude))
                    path.addQuadCurve(
                        to: CGPoint(x: midX, y: centerY - amplitude),
                        control: CGPoint(x: startX + segmentWidth * 0.3, y: centerY - amplitude * 0.8)
                    )
                    path.addQuadCurve(
                        to: CGPoint(x: endX, y: centerY - nextAmplitude),
                        control: CGPoint(x: endX - segmentWidth * 0.3, y: centerY - amplitude * 0.8)
                    )

                    // 채우기 경로
                    var fillPath = path
                    fillPath.addLine(to: CGPoint(x: endX, y: centerY))
                    fillPath.addLine(to: CGPoint(x: startX, y: centerY))
                    fillPath.closeSubpath()

                    let fillOpacity: Double = isHighlighted ? 0.4 : 0.2
                    let strokeWidth: CGFloat = isHighlighted ? 3.0 : 2.0

                    context.fill(fillPath, with: .color(segmentColor.opacity(fillOpacity)))
                    context.stroke(path, with: .color(segmentColor), lineWidth: strokeWidth)

                    // 강세 포인트 (primary만)
                    if level == .primary {
                        let pointSize: CGFloat = isHighlighted ? 10 : 8
                        let pointRect = CGRect(x: midX - pointSize/2, y: centerY - amplitude - pointSize/2, width: pointSize, height: pointSize)
                        context.fill(Circle().path(in: pointRect), with: .color(segmentColor))
                    }
                }

                // 중앙 기준선
                var baseLine = Path()
                baseLine.move(to: CGPoint(x: 0, y: centerY))
                baseLine.addLine(to: CGPoint(x: totalWidth, y: centerY))
                context.stroke(baseLine, with: .color(color.opacity(0.3)), lineWidth: 1)
            }
        }
        .frame(height: 50)
    }

    private func amplitudeForLevel(_ level: StressLevel, maxAmplitude: CGFloat) -> CGFloat {
        switch level {
        case .primary: return maxAmplitude
        case .secondary: return maxAmplitude * 0.5
        case .none: return maxAmplitude * 0.15
        }
    }
}

// MARK: - Continuous Wave View (연속 리듬 웨이브)
/// 강세 패턴을 연속된 파형으로 시각화

struct ContinuousWaveView: View {
    let stressLevels: [StressLevel]
    let color: Color
    let label: String

    var body: some View {
        GeometryReader { geometry in
            let totalWidth = geometry.size.width
            let segmentWidth = totalWidth / CGFloat(max(stressLevels.count, 1))

            Canvas { context, size in
                let centerY = size.height / 2
                let maxAmplitude = size.height / 2 - 4

                var path = Path()
                path.move(to: CGPoint(x: 0, y: centerY))

                for (index, level) in stressLevels.enumerated() {
                    let amplitude = amplitudeForLevel(level, maxAmplitude: maxAmplitude)
                    let startX = CGFloat(index) * segmentWidth
                    let endX = startX + segmentWidth

                    // 각 단어 구간에 대해 부드러운 곡선 생성
                    let midX = (startX + endX) / 2

                    // 이전 레벨과 현재 레벨을 연결하는 베지어 곡선
                    let prevAmplitude: CGFloat
                    if index > 0 {
                        prevAmplitude = amplitudeForLevel(stressLevels[index - 1], maxAmplitude: maxAmplitude)
                    } else {
                        prevAmplitude = amplitude * 0.3
                    }

                    // 상승 곡선
                    path.addQuadCurve(
                        to: CGPoint(x: midX, y: centerY - amplitude),
                        control: CGPoint(x: startX + segmentWidth * 0.25, y: centerY - prevAmplitude)
                    )

                    // 하강 곡선
                    let nextAmplitude: CGFloat
                    if index < stressLevels.count - 1 {
                        nextAmplitude = amplitudeForLevel(stressLevels[index + 1], maxAmplitude: maxAmplitude)
                    } else {
                        nextAmplitude = amplitude * 0.3
                    }

                    path.addQuadCurve(
                        to: CGPoint(x: endX, y: centerY - nextAmplitude * 0.5),
                        control: CGPoint(x: endX - segmentWidth * 0.25, y: centerY - amplitude)
                    )
                }

                // 웨이브 아래 영역 채우기
                var fillPath = path
                fillPath.addLine(to: CGPoint(x: totalWidth, y: centerY))
                fillPath.addLine(to: CGPoint(x: 0, y: centerY))
                fillPath.closeSubpath()

                context.fill(fillPath, with: .color(color.opacity(0.2)))

                // 웨이브 선 그리기
                context.stroke(path, with: .color(color), lineWidth: 2)

                // 강세 포인트 표시
                for (index, level) in stressLevels.enumerated() {
                    if level == .primary {
                        let amplitude = amplitudeForLevel(level, maxAmplitude: maxAmplitude)
                        let x = CGFloat(index) * segmentWidth + segmentWidth / 2
                        let y = centerY - amplitude

                        // 강세 점
                        let pointRect = CGRect(x: x - 4, y: y - 4, width: 8, height: 8)
                        context.fill(Circle().path(in: pointRect), with: .color(color))
                    }
                }

                // 중앙 기준선
                var baseLine = Path()
                baseLine.move(to: CGPoint(x: 0, y: centerY))
                baseLine.addLine(to: CGPoint(x: totalWidth, y: centerY))
                context.stroke(baseLine, with: .color(color.opacity(0.3)), lineWidth: 1)
            }
        }
        .frame(height: 50)
    }

    private func amplitudeForLevel(_ level: StressLevel, maxAmplitude: CGFloat) -> CGFloat {
        switch level {
        case .primary: return maxAmplitude
        case .secondary: return maxAmplitude * 0.5
        case .none: return maxAmplitude * 0.15
        }
    }
}

// MARK: - Continuous Wave View With Colors (매치 상태별 색상)

struct ContinuousWaveViewWithColors: View {
    let stressLevels: [StressLevel]
    let matchStatuses: [StressMatchStatus]
    let label: String

    var body: some View {
        GeometryReader { geometry in
            let totalWidth = geometry.size.width
            let segmentWidth = totalWidth / CGFloat(max(stressLevels.count, 1))

            Canvas { context, size in
                let centerY = size.height / 2
                let maxAmplitude = size.height / 2 - 4

                // 각 세그먼트를 개별적으로 그리기 (색상별로)
                for (index, level) in stressLevels.enumerated() {
                    let color = colorForStatus(index < matchStatuses.count ? matchStatuses[index] : .mismatch)
                    let amplitude = amplitudeForLevel(level, maxAmplitude: maxAmplitude)
                    let startX = CGFloat(index) * segmentWidth
                    let endX = startX + segmentWidth
                    let midX = (startX + endX) / 2

                    // 이전/다음 진폭 계산
                    let prevAmplitude: CGFloat = index > 0
                        ? amplitudeForLevel(stressLevels[index - 1], maxAmplitude: maxAmplitude) * 0.5
                        : amplitude * 0.2

                    let nextAmplitude: CGFloat = index < stressLevels.count - 1
                        ? amplitudeForLevel(stressLevels[index + 1], maxAmplitude: maxAmplitude) * 0.5
                        : amplitude * 0.2

                    // 웨이브 경로
                    var path = Path()
                    path.move(to: CGPoint(x: startX, y: centerY - prevAmplitude))
                    path.addQuadCurve(
                        to: CGPoint(x: midX, y: centerY - amplitude),
                        control: CGPoint(x: startX + segmentWidth * 0.3, y: centerY - amplitude * 0.8)
                    )
                    path.addQuadCurve(
                        to: CGPoint(x: endX, y: centerY - nextAmplitude),
                        control: CGPoint(x: endX - segmentWidth * 0.3, y: centerY - amplitude * 0.8)
                    )

                    // 채우기 경로
                    var fillPath = path
                    fillPath.addLine(to: CGPoint(x: endX, y: centerY))
                    fillPath.addLine(to: CGPoint(x: startX, y: centerY))
                    fillPath.closeSubpath()

                    context.fill(fillPath, with: .color(color.opacity(0.25)))
                    context.stroke(path, with: .color(color), lineWidth: 2.5)

                    // 강세 포인트 (primary만)
                    if level == .primary {
                        let pointRect = CGRect(x: midX - 4, y: centerY - amplitude - 4, width: 8, height: 8)
                        context.fill(Circle().path(in: pointRect), with: .color(color))
                    }
                }

                // 중앙 기준선
                var baseLine = Path()
                baseLine.move(to: CGPoint(x: 0, y: centerY))
                baseLine.addLine(to: CGPoint(x: totalWidth, y: centerY))
                context.stroke(baseLine, with: .color(Color.strokeDark), lineWidth: 1)
            }
        }
        .frame(height: 50)
    }

    private func amplitudeForLevel(_ level: StressLevel, maxAmplitude: CGFloat) -> CGFloat {
        switch level {
        case .primary: return maxAmplitude
        case .secondary: return maxAmplitude * 0.5
        case .none: return maxAmplitude * 0.15
        }
    }

    private func colorForStatus(_ status: StressMatchStatus) -> Color {
        switch status {
        case .match: return .accentMint
        case .close: return .warningYellow
        case .mismatch: return Color(hex: "FF9933")
        }
    }
}

// MARK: - Array Safe Subscript Extension

extension Array {
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

// MARK: - Mini Listen Button (작은 듣기 버튼)

struct MiniListenButton: View {
    let isSpeaking: Bool
    var isDisabled: Bool = false
    var onTap: () -> Void

    var body: some View {
        Button {
            onTap()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: isSpeaking ? "stop.fill" : "speaker.wave.2.fill")
                    .font(.system(size: 10))
                Text(isSpeaking ? "Stop" : "Listen")
                    .font(.system(size: 11, weight: .medium))
            }
            .foregroundColor(isSpeaking ? .accentOrange : .accentCyan)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                (isSpeaking ? Color.accentOrange : Color.accentCyan)
                    .opacity(0.15)
            )
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSpeaking ? Color.accentOrange : Color.accentCyan,
                        lineWidth: 1
                    )
            )
        }
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.5 : 1.0)
    }
}

// MARK: - Mini Record Button (홀드하여 녹음)

struct MiniRecordButton: View {
    let isRecording: Bool
    var isAnalyzing: Bool = false
    var isDisabled: Bool = false
    var onPress: () -> Void
    var onRelease: () -> Void

    @State private var isPressed = false

    var body: some View {
        HStack(spacing: 4) {
            if isAnalyzing {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .accentMint))
                    .scaleEffect(0.6)
                    .frame(width: 12, height: 12)
                Text("Analyzing...")
                    .font(.system(size: 11, weight: .medium))
            } else {
                ZStack {
                    // Recording pulse
                    if isRecording {
                        Circle()
                            .fill(Color.white.opacity(0.4))
                            .frame(width: 14, height: 14)
                            .scaleEffect(isRecording ? 1.3 : 1.0)
                            .animation(
                                .easeInOut(duration: 0.5).repeatForever(autoreverses: true),
                                value: isRecording
                            )
                    }
                    Circle()
                        .fill(Color.white)
                        .frame(width: 8, height: 8)
                }
                Text(isRecording ? "Recording..." : "Hold to Speak")
                    .font(.system(size: 11, weight: .medium))
            }
        }
        .foregroundColor(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isRecording ? Color.accentRecording : Color.accentMint)
                .shadow(
                    color: isRecording ? Color.accentRecording.opacity(0.5) : Color.clear,
                    radius: isRecording ? 6 : 0
                )
        )
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isPressed)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    guard !isDisabled && !isAnalyzing else { return }
                    if !isPressed {
                        isPressed = true
                        onPress()
                    }
                }
                .onEnded { _ in
                    guard !isDisabled && !isAnalyzing else { return }
                    isPressed = false
                    onRelease()
                }
        )
        .disabled(isDisabled || isAnalyzing)
        .opacity((isDisabled || isAnalyzing) ? 0.7 : 1.0)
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
