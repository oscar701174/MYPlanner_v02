//
//  ScoringService.swift
//  MYPlanner_v02
//
//  Scoring algorithm for pronunciation practice
//
//  Note: Uses LocalPronunciationScore to avoid conflict with Core/Models/PronunciationScore
//

import Foundation

struct LocalPronunciationScore {
    let overallScore: Int
    let accuracyScore: Int
    let fluencyScore: Int
    let stressScore: Int
    let wordScores: [LocalWordScore]
    let feedback: [PronunciationFeedback]
}

struct LocalWordScore {
    let word: String
    let score: Double
    let feedback: String?

    var scoreCategory: LocalScoreCategory {
        switch score {
        case 0.9...1.0: return .excellent
        case 0.75..<0.9: return .good
        case 0.5..<0.75: return .needsWork
        default: return .poor
        }
    }
}

enum LocalScoreCategory {
    case excellent
    case good
    case needsWork
    case poor

    var displayName: String {
        switch self {
        case .excellent: return "Excellent"
        case .good: return "Good"
        case .needsWork: return "Needs Work"
        case .poor: return "Poor"
        }
    }
}

struct PronunciationFeedback {
    let type: FeedbackType
    let message: String
    let severity: FeedbackSeverity
}

enum FeedbackType {
    case pronunciation
    case stress
    case timing
    case general
}

enum FeedbackSeverity {
    case positive
    case suggestion
    case warning
}

class ScoringService {

    // MARK: - Main Scoring Method

    static func calculateScore(
        expectedPhrase: String,
        recognitionResult: LocalSpeechResult?,
        recordingDuration: TimeInterval
    ) -> LocalPronunciationScore {

        guard let result = recognitionResult else {
            return createEmptyScore(for: expectedPhrase)
        }

        // Calculate individual scores
        let textComparison = SpeechRecognitionService.compareTexts(
            expected: expectedPhrase,
            actual: result.transcription
        )

        let accuracyScore = calculateAccuracyScore(comparison: textComparison, confidence: result.confidence)
        let fluencyScore = calculateFluencyScore(
            expectedPhrase: expectedPhrase,
            segments: result.segments,
            duration: recordingDuration
        )
        let stressScore = calculateStressScore(segments: result.segments, expectedPhrase: expectedPhrase)

        // Calculate word-level scores
        let wordScores = calculateLocalWordScores(comparison: textComparison)

        // Generate feedback
        let feedback = generateFeedback(
            accuracyScore: accuracyScore,
            fluencyScore: fluencyScore,
            stressScore: stressScore,
            wordScores: wordScores
        )

        // Calculate overall score (weighted average)
        let overallScore = Int(
            Double(accuracyScore) * 0.5 +
            Double(fluencyScore) * 0.3 +
            Double(stressScore) * 0.2
        )

        return LocalPronunciationScore(
            overallScore: overallScore,
            accuracyScore: accuracyScore,
            fluencyScore: fluencyScore,
            stressScore: stressScore,
            wordScores: wordScores,
            feedback: feedback
        )
    }

    // MARK: - Accuracy Score

    private static func calculateAccuracyScore(comparison: LocalTextComparisonResult, confidence: Float) -> Int {
        // Base score from word matching
        let matchScore = comparison.overallScore * 100

        // Adjust based on confidence
        let confidenceMultiplier = Double(confidence) * 0.3 + 0.7 // Range: 0.7 to 1.0

        // Penalty for word count mismatch
        let countDifference = abs(comparison.expectedWordCount - comparison.actualWordCount)
        let countPenalty = min(Double(countDifference) * 5, 20)

        let finalScore = matchScore * confidenceMultiplier - countPenalty
        return max(0, min(100, Int(finalScore)))
    }

    // MARK: - Fluency Score

    private static func calculateFluencyScore(
        expectedPhrase: String,
        segments: [LocalSpeechSegment],
        duration: TimeInterval
    ) -> Int {
        guard !segments.isEmpty else { return 50 }

        let wordCount = expectedPhrase.split(separator: " ").count

        // Expected speaking rate: ~150 words per minute for clear speech
        let expectedDuration = Double(wordCount) / 2.5 // ~2.5 words per second
        let actualDuration = duration

        // Score based on timing (not too fast, not too slow)
        let timingRatio = actualDuration / expectedDuration
        var timingScore: Double

        if timingRatio >= 0.8 && timingRatio <= 1.5 {
            timingScore = 100
        } else if timingRatio < 0.8 {
            // Too fast
            timingScore = 100 - (0.8 - timingRatio) * 100
        } else {
            // Too slow
            timingScore = 100 - (timingRatio - 1.5) * 50
        }

        // Check for pauses (gaps between segments)
        var pausePenalty = 0.0
        for i in 1..<segments.count {
            let gap = segments[i].timestamp - (segments[i-1].timestamp + segments[i-1].duration)
            if gap > 0.5 { // Pause longer than 0.5 seconds
                pausePenalty += min(gap * 10, 10)
            }
        }

        let finalScore = timingScore - pausePenalty
        return max(0, min(100, Int(finalScore)))
    }

    // MARK: - Stress Score

    private static func calculateStressScore(segments: [LocalSpeechSegment], expectedPhrase: String) -> Int {
        guard !segments.isEmpty else { return 50 }

        // Simplified stress analysis based on segment durations
        // In a real implementation, this would analyze pitch and amplitude patterns

        let avgDuration = segments.map { $0.duration }.reduce(0, +) / Double(segments.count)
        var stressPatternScore = 0.0

        // Check if stressed syllables (longer duration) align with expected stress patterns
        // This is a simplified heuristic
        for segment in segments {
            if segment.duration > avgDuration * 1.2 {
                // This segment is likely stressed
                // In production, compare with expected stress patterns
                stressPatternScore += segment.confidence > 0.7 ? 15 : 10
            } else {
                stressPatternScore += segment.confidence > 0.7 ? 10 : 5
            }
        }

        let normalizedScore = (stressPatternScore / Double(segments.count)) * 10
        return max(0, min(100, Int(normalizedScore)))
    }

    // MARK: - Word Scores

    private static func calculateLocalWordScores(comparison: LocalTextComparisonResult) -> [LocalWordScore] {
        comparison.wordMatches.map { match in
            let feedback: String?

            if match.isPerfect {
                feedback = nil
            } else if match.isGood {
                feedback = "Good pronunciation"
            } else if match.needsWork {
                feedback = "Try to articulate more clearly"
            } else if !match.isMatched {
                feedback = "Word not recognized"
            } else {
                feedback = "Needs practice"
            }

            return LocalWordScore(
                word: match.expectedWord,
                score: match.score,
                feedback: feedback
            )
        }
    }

    // MARK: - Feedback Generation

    private static func generateFeedback(
        accuracyScore: Int,
        fluencyScore: Int,
        stressScore: Int,
        wordScores: [LocalWordScore]
    ) -> [PronunciationFeedback] {
        var feedback: [PronunciationFeedback] = []

        // Overall feedback
        let overallScore = (accuracyScore + fluencyScore + stressScore) / 3
        if overallScore >= 90 {
            feedback.append(PronunciationFeedback(
                type: .general,
                message: "Excellent pronunciation! Keep up the great work.",
                severity: .positive
            ))
        } else if overallScore >= 75 {
            feedback.append(PronunciationFeedback(
                type: .general,
                message: "Good job! A few areas to polish.",
                severity: .positive
            ))
        }

        // Accuracy feedback
        if accuracyScore < 70 {
            feedback.append(PronunciationFeedback(
                type: .pronunciation,
                message: "Focus on pronouncing each word clearly and completely.",
                severity: .suggestion
            ))
        }

        // Fluency feedback
        if fluencyScore < 70 {
            feedback.append(PronunciationFeedback(
                type: .timing,
                message: "Try to maintain a steady pace without long pauses.",
                severity: .suggestion
            ))
        } else if fluencyScore < 50 {
            feedback.append(PronunciationFeedback(
                type: .timing,
                message: "Your speaking pace needs adjustment. Practice at a natural rhythm.",
                severity: .warning
            ))
        }

        // Stress feedback
        if stressScore < 70 {
            feedback.append(PronunciationFeedback(
                type: .stress,
                message: "Pay attention to word stress patterns.",
                severity: .suggestion
            ))
        }

        // Word-specific feedback
        let problemWords = wordScores.filter { $0.scoreCategory == .poor || $0.scoreCategory == .needsWork }
        if !problemWords.isEmpty {
            let wordList = problemWords.map { $0.word }.joined(separator: ", ")
            feedback.append(PronunciationFeedback(
                type: .pronunciation,
                message: "Practice these words: \(wordList)",
                severity: .suggestion
            ))
        }

        return feedback
    }

    // MARK: - Empty Score

    private static func createEmptyScore(for phrase: String) -> LocalPronunciationScore {
        let words = phrase.split(separator: " ").map { String($0) }
        let wordScores = words.map { word in
            LocalWordScore(word: word, score: 0, feedback: "Not recognized")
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
                    message: "Speech could not be recognized. Please try again.",
                    severity: .warning
                )
            ]
        )
    }
}
