//
//  ScoringServiceTests.swift
//  MYPlanner_v02Tests
//
//  Unit tests for ScoringService
//

import XCTest
@testable import MYPlanner_v02

final class ScoringServiceTests: XCTestCase {

    // MARK: - Score Calculation Tests

    func testCalculateScore_withNilRecognitionResult_returnsZeroScore() {
        let score = ScoringService.calculateScore(
            expectedPhrase: "Hello world",
            recognitionResult: nil,
            recordingDuration: 2.0
        )

        XCTAssertEqual(score.overallScore, 0)
        XCTAssertEqual(score.accuracyScore, 0)
        XCTAssertEqual(score.fluencyScore, 0)
    }

    func testCalculateScore_withPerfectMatch_returnsHighScore() {
        let recognitionResult = LocalSpeechResult(
            transcription: "Hello world",
            confidence: 0.95,
            segments: [
                LocalSpeechSegment(text: "Hello", confidence: 0.95, timestamp: 0, duration: 0.5),
                LocalSpeechSegment(text: "world", confidence: 0.95, timestamp: 0.5, duration: 0.5)
            ],
            isFinal: true
        )

        let score = ScoringService.calculateScore(
            expectedPhrase: "Hello world",
            recognitionResult: recognitionResult,
            recordingDuration: 1.0
        )

        XCTAssertGreaterThan(score.overallScore, 70)
        XCTAssertGreaterThan(score.accuracyScore, 70)
    }

    func testCalculateScore_withPartialMatch_returnsMediumScore() {
        let recognitionResult = LocalSpeechResult(
            transcription: "Hello there",
            confidence: 0.8,
            segments: [
                LocalSpeechSegment(text: "Hello", confidence: 0.9, timestamp: 0, duration: 0.5),
                LocalSpeechSegment(text: "there", confidence: 0.7, timestamp: 0.5, duration: 0.5)
            ],
            isFinal: true
        )

        let score = ScoringService.calculateScore(
            expectedPhrase: "Hello world",
            recognitionResult: recognitionResult,
            recordingDuration: 1.0
        )

        // Should have partial accuracy due to "there" vs "world" mismatch
        XCTAssertGreaterThan(score.overallScore, 30)
        XCTAssertLessThan(score.overallScore, 90)
    }

    func testCalculateScore_withNoMatch_returnsLowScore() {
        let recognitionResult = LocalSpeechResult(
            transcription: "Goodbye everyone",
            confidence: 0.9,
            segments: [
                LocalSpeechSegment(text: "Goodbye", confidence: 0.9, timestamp: 0, duration: 0.5),
                LocalSpeechSegment(text: "everyone", confidence: 0.9, timestamp: 0.5, duration: 0.5)
            ],
            isFinal: true
        )

        let score = ScoringService.calculateScore(
            expectedPhrase: "Hello world",
            recognitionResult: recognitionResult,
            recordingDuration: 1.0
        )

        XCTAssertLessThan(score.accuracyScore, 50)
    }

    // MARK: - Word Score Tests

    func testWordScores_matchExpectedWordCount() {
        let recognitionResult = LocalSpeechResult(
            transcription: "One two three",
            confidence: 0.9,
            segments: [
                LocalSpeechSegment(text: "One", confidence: 0.9, timestamp: 0, duration: 0.3),
                LocalSpeechSegment(text: "two", confidence: 0.9, timestamp: 0.3, duration: 0.3),
                LocalSpeechSegment(text: "three", confidence: 0.9, timestamp: 0.6, duration: 0.3)
            ],
            isFinal: true
        )

        let score = ScoringService.calculateScore(
            expectedPhrase: "One two three",
            recognitionResult: recognitionResult,
            recordingDuration: 1.0
        )

        XCTAssertEqual(score.wordScores.count, 3)
    }

    // MARK: - Feedback Tests

    func testFeedback_highScore_containsPositiveFeedback() {
        let recognitionResult = LocalSpeechResult(
            transcription: "Hello world",
            confidence: 0.98,
            segments: [
                LocalSpeechSegment(text: "Hello", confidence: 0.98, timestamp: 0, duration: 0.4),
                LocalSpeechSegment(text: "world", confidence: 0.98, timestamp: 0.4, duration: 0.4)
            ],
            isFinal: true
        )

        let score = ScoringService.calculateScore(
            expectedPhrase: "Hello world",
            recognitionResult: recognitionResult,
            recordingDuration: 0.8
        )

        let hasPositiveFeedback = score.feedback.contains { $0.severity == .positive }
        XCTAssertTrue(hasPositiveFeedback || score.overallScore >= 90)
    }
}
