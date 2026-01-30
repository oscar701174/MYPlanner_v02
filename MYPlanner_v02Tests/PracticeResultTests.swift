//
//  PracticeResultTests.swift
//  MYPlanner_v02Tests
//
//  Unit tests for PracticeResult model
//

import XCTest
@testable import MYPlanner_v02

final class PracticeResultTests: XCTestCase {

    // MARK: - Initialization Tests

    func testInit_withAllParameters() {
        let url = URL(fileURLWithPath: "/tmp/test.m4a")
        let result = PracticeResult(
            recordingURL: url,
            expectedPhrase: "Hello world",
            recordingDuration: 2.5,
            word: nil
        )

        XCTAssertEqual(result.recordingURL, url)
        XCTAssertEqual(result.expectedPhrase, "Hello world")
        XCTAssertEqual(result.recordingDuration, 2.5)
        XCTAssertNil(result.word)
    }

    func testInit_withNilRecordingURL() {
        let result = PracticeResult(
            recordingURL: nil,
            expectedPhrase: "Test phrase",
            recordingDuration: 1.0,
            word: nil
        )

        XCTAssertNil(result.recordingURL)
    }

    // MARK: - Analyzed State Tests

    func testIsAnalyzed_initiallyFalse() {
        let result = PracticeResult(
            recordingURL: nil,
            expectedPhrase: "Test",
            recordingDuration: 1.0,
            word: nil
        )

        XCTAssertFalse(result.isAnalyzed)
    }

    func testIsAnalyzed_trueWhenScoreSet() {
        var result = PracticeResult(
            recordingURL: nil,
            expectedPhrase: "Test",
            recordingDuration: 1.0,
            word: nil
        )

        result.pronunciationScore = LocalPronunciationScore(
            overallScore: 85,
            accuracyScore: 88,
            fluencyScore: 82,
            stressScore: 85,
            wordScores: [],
            feedback: []
        )

        XCTAssertTrue(result.isAnalyzed)
    }

    // MARK: - Transcription Tests

    func testTranscription_initiallyNil() {
        let result = PracticeResult(
            recordingURL: nil,
            expectedPhrase: "Test",
            recordingDuration: 1.0,
            word: nil
        )

        XCTAssertNil(result.transcription)
    }

    func testTranscription_canBeSet() {
        var result = PracticeResult(
            recordingURL: nil,
            expectedPhrase: "Test",
            recordingDuration: 1.0,
            word: nil
        )

        result.transcription = "Recognized text"

        XCTAssertEqual(result.transcription, "Recognized text")
    }
}
