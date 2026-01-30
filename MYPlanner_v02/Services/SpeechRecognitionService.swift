//
//  SpeechRecognitionService.swift
//  MYPlanner_v02
//
//  Speech-to-text conversion using Apple's Speech framework
//
//  Note: Uses types from Core/Models:
//  - LocalSpeechResult (from LocalSpeechResult.swift)
//  - LocalSpeechSegment (from LocalSpeechResult.swift)
//

import Foundation
import Speech
import AVFoundation

// Local result type for this service (to avoid conflict with Core model)
struct LocalSpeechResult {
    let transcription: String
    let confidence: Float
    let segments: [LocalSpeechSegment]
    let isFinal: Bool
}

struct LocalSpeechSegment {
    let text: String
    let confidence: Float
    let timestamp: TimeInterval
    let duration: TimeInterval
}

@MainActor
@Observable
class SpeechRecognitionService {
    // MARK: - Observable Properties
    var isRecognizing = false
    var transcription = ""
    var permissionGranted = false
    var error: String?

    // MARK: - Private Properties
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var audioEngine: AVAudioEngine?

    private var onResult: ((LocalSpeechResult) -> Void)?

    // MARK: - Initialization

    init(locale: Locale = Locale(identifier: "en-US")) {
        speechRecognizer = SFSpeechRecognizer(locale: locale)
        Task {
            await checkPermission()
        }
    }

    // MARK: - Permission

    func checkPermission() async {
        let status = SFSpeechRecognizer.authorizationStatus()

        switch status {
        case .authorized:
            permissionGranted = true
        case .notDetermined:
            permissionGranted = await requestPermission()
        case .denied, .restricted:
            permissionGranted = false
        @unknown default:
            permissionGranted = false
        }
    }

    private func requestPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    // MARK: - Recognition from Audio File

    func recognizeFromFile(url: URL) async -> LocalSpeechResult? {
        print("🎙️ SpeechRecognitionService: Starting recognition from file: \(url.lastPathComponent)")

        guard permissionGranted else {
            error = "Speech recognition not authorized"
            print("❌ SpeechRecognitionService: Not authorized")
            return nil
        }

        guard let recognizer = speechRecognizer, recognizer.isAvailable else {
            error = "Speech recognizer not available"
            print("❌ SpeechRecognitionService: Recognizer not available")
            return nil
        }

        print("🎙️ SpeechRecognitionService: Recognizer available, locale: \(recognizer.locale.identifier)")

        return await withCheckedContinuation { continuation in
            let request = SFSpeechURLRecognitionRequest(url: url)
            request.shouldReportPartialResults = false

            var hasResumed = false

            recognizer.recognitionTask(with: request) { result, error in
                // Prevent multiple resumes
                guard !hasResumed else { return }

                if let error = error {
                    print("❌ SpeechRecognitionService: Recognition error: \(error.localizedDescription)")
                    hasResumed = true
                    continuation.resume(returning: nil)
                    return
                }

                guard let result = result else {
                    return
                }

                print("🎙️ SpeechRecognitionService: Got result, isFinal: \(result.isFinal), text: \(result.bestTranscription.formattedString)")

                if result.isFinal {
                    let segments = result.bestTranscription.segments.map { segment in
                        LocalSpeechSegment(
                            text: segment.substring,
                            confidence: segment.confidence,
                            timestamp: segment.timestamp,
                            duration: segment.duration
                        )
                    }

                    let avgConfidence = segments.isEmpty ? 0 :
                        segments.reduce(0) { $0 + $1.confidence } / Float(segments.count)

                    let speechResult = LocalSpeechResult(
                        transcription: result.bestTranscription.formattedString,
                        confidence: avgConfidence,
                        segments: segments,
                        isFinal: true
                    )

                    print("✅ SpeechRecognitionService: Final result - \"\(speechResult.transcription)\" (confidence: \(avgConfidence))")

                    hasResumed = true
                    continuation.resume(returning: speechResult)
                }
            }
        }
    }

    // MARK: - Real-time Recognition

    func startRealTimeRecognition(onResult: @escaping (LocalSpeechResult) -> Void) throws {
        guard permissionGranted else {
            throw LocalSpeechRecognitionError.notAuthorized
        }

        guard let recognizer = speechRecognizer, recognizer.isAvailable else {
            throw LocalSpeechRecognitionError.recognizerNotAvailable
        }

        // Cancel any ongoing recognition
        stopRecognition()

        self.onResult = onResult

        audioEngine = AVAudioEngine()
        guard let audioEngine = audioEngine else {
            throw LocalSpeechRecognitionError.audioEngineError
        }

        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else {
            throw LocalSpeechRecognitionError.requestCreationFailed
        }

        recognitionRequest.shouldReportPartialResults = true
        recognitionRequest.addsPunctuation = true

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }

        recognitionTask = recognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            Task { @MainActor in
                guard let self = self else { return }

                if let error = error {
                    self.error = error.localizedDescription
                    self.stopRecognition()
                    return
                }

                guard let result = result else { return }

                self.transcription = result.bestTranscription.formattedString

                let segments = result.bestTranscription.segments.map { segment in
                    LocalSpeechSegment(
                        text: segment.substring,
                        confidence: segment.confidence,
                        timestamp: segment.timestamp,
                        duration: segment.duration
                    )
                }

                let avgConfidence = segments.isEmpty ? 0 :
                    segments.reduce(0) { $0 + $1.confidence } / Float(segments.count)

                let speechResult = LocalSpeechResult(
                    transcription: result.bestTranscription.formattedString,
                    confidence: avgConfidence,
                    segments: segments,
                    isFinal: result.isFinal
                )

                self.onResult?(speechResult)

                if result.isFinal {
                    self.stopRecognition()
                }
            }
        }

        audioEngine.prepare()
        try audioEngine.start()
        isRecognizing = true
    }

    func stopRecognition() {
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()

        audioEngine = nil
        recognitionRequest = nil
        recognitionTask = nil
        onResult = nil

        isRecognizing = false
    }

    // MARK: - Text Comparison

    static func compareTexts(expected: String, actual: String) -> LocalTextComparisonResult {
        let expectedWords = expected.lowercased().split(separator: " ").map(String.init)
        let actualWords = actual.lowercased().split(separator: " ").map(String.init)

        var wordMatches: [LocalWordMatch] = []
        var matchedActualIndices = Set<Int>()

        for (expectedIndex, expectedWord) in expectedWords.enumerated() {
            var bestMatch: (index: Int, score: Double)? = nil

            for (actualIndex, actualWord) in actualWords.enumerated() {
                guard !matchedActualIndices.contains(actualIndex) else { continue }

                let score = stringSimilarity(expectedWord, actualWord)
                if score > 0.6 && (bestMatch == nil || score > bestMatch!.score) {
                    bestMatch = (actualIndex, score)
                }
            }

            if let match = bestMatch {
                matchedActualIndices.insert(match.index)
                wordMatches.append(LocalWordMatch(
                    expectedWord: expectedWord,
                    actualWord: actualWords[match.index],
                    score: match.score,
                    position: expectedIndex
                ))
            } else {
                wordMatches.append(LocalWordMatch(
                    expectedWord: expectedWord,
                    actualWord: nil,
                    score: 0,
                    position: expectedIndex
                ))
            }
        }

        let totalScore = wordMatches.isEmpty ? 0 :
            wordMatches.reduce(0) { $0 + $1.score } / Double(wordMatches.count)

        return LocalTextComparisonResult(
            overallScore: totalScore,
            wordMatches: wordMatches,
            expectedWordCount: expectedWords.count,
            actualWordCount: actualWords.count
        )
    }

    private static func stringSimilarity(_ s1: String, _ s2: String) -> Double {
        if s1 == s2 { return 1.0 }
        if s1.isEmpty || s2.isEmpty { return 0.0 }

        let distance = levenshteinDistance(s1, s2)
        let maxLength = max(s1.count, s2.count)
        return 1.0 - Double(distance) / Double(maxLength)
    }

    private static func levenshteinDistance(_ s1: String, _ s2: String) -> Int {
        let s1Array = Array(s1)
        let s2Array = Array(s2)
        let m = s1Array.count
        let n = s2Array.count

        if m == 0 { return n }
        if n == 0 { return m }

        var matrix = [[Int]](repeating: [Int](repeating: 0, count: n + 1), count: m + 1)

        for i in 0...m { matrix[i][0] = i }
        for j in 0...n { matrix[0][j] = j }

        for i in 1...m {
            for j in 1...n {
                let cost = s1Array[i - 1] == s2Array[j - 1] ? 0 : 1
                matrix[i][j] = min(
                    matrix[i - 1][j] + 1,
                    matrix[i][j - 1] + 1,
                    matrix[i - 1][j - 1] + cost
                )
            }
        }

        return matrix[m][n]
    }
}

// MARK: - Supporting Types (Local to this service)

struct LocalWordMatch {
    let expectedWord: String
    let actualWord: String?
    let score: Double
    let position: Int

    var isMatched: Bool { actualWord != nil }
    var isPerfect: Bool { score >= 0.95 }
    var isGood: Bool { score >= 0.8 }
    var needsWork: Bool { score < 0.6 }
}

struct LocalTextComparisonResult {
    let overallScore: Double
    let wordMatches: [LocalWordMatch]
    let expectedWordCount: Int
    let actualWordCount: Int

    var percentageScore: Int {
        Int(overallScore * 100)
    }

    var matchedWordCount: Int {
        wordMatches.filter { $0.isMatched }.count
    }
}

enum LocalSpeechRecognitionError: Error, LocalizedError {
    case notAuthorized
    case recognizerNotAvailable
    case audioEngineError
    case requestCreationFailed

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Speech recognition not authorized"
        case .recognizerNotAvailable:
            return "Speech recognizer not available"
        case .audioEngineError:
            return "Audio engine error"
        case .requestCreationFailed:
            return "Failed to create recognition request"
        }
    }
}
