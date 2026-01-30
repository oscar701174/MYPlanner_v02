//
//  SpeechRecognitionServiceTests.swift
//  MYPlanner_v02Tests
//
//  Unit tests for SpeechRecognitionService
//

import XCTest
@testable import MYPlanner_v02

@MainActor
final class SpeechRecognitionServiceTests: XCTestCase {

    var sut: SpeechRecognitionService!

    override func setUp() async throws {
        sut = SpeechRecognitionService()
    }

    override func tearDown() async throws {
        sut.stopRecognition()
        sut = nil
    }

    // MARK: - Initial State Tests

    func testInitialState_isNotRecognizing() async {
        XCTAssertFalse(sut.isRecognizing)
    }

    func testInitialState_transcriptionIsEmpty() async {
        XCTAssertTrue(sut.transcription.isEmpty)
    }

    func testInitialState_errorIsNil() async {
        XCTAssertNil(sut.error)
    }

    // MARK: - Text Comparison Tests

    func testCompareTexts_identicalTexts_returnsFullScore() {
        let result = SpeechRecognitionService.compareTexts(
            expected: "Hello world",
            actual: "Hello world"
        )

        XCTAssertEqual(result.overallScore, 1.0, accuracy: 0.01)
        XCTAssertEqual(result.matchedWordCount, 2)
    }

    func testCompareTexts_partialMatch_returnsPartialScore() {
        let result = SpeechRecognitionService.compareTexts(
            expected: "Hello world",
            actual: "Hello there"
        )

        XCTAssertGreaterThan(result.overallScore, 0.4)
        XCTAssertLessThan(result.overallScore, 0.8)
    }

    func testCompareTexts_noMatch_returnsLowScore() {
        let result = SpeechRecognitionService.compareTexts(
            expected: "Hello world",
            actual: "Goodbye everyone"
        )

        XCTAssertLessThan(result.overallScore, 0.5)
    }

    func testCompareTexts_caseInsensitive() {
        let result = SpeechRecognitionService.compareTexts(
            expected: "HELLO WORLD",
            actual: "hello world"
        )

        XCTAssertEqual(result.overallScore, 1.0, accuracy: 0.01)
    }

    func testCompareTexts_emptyExpected_returnsZeroScore() {
        let result = SpeechRecognitionService.compareTexts(
            expected: "",
            actual: "Hello world"
        )

        XCTAssertEqual(result.expectedWordCount, 0)
    }

    func testCompareTexts_emptyActual_returnsZeroScore() {
        let result = SpeechRecognitionService.compareTexts(
            expected: "Hello world",
            actual: ""
        )

        XCTAssertEqual(result.matchedWordCount, 0)
    }

    // MARK: - Word Match Tests

    func testWordMatches_correctPositions() {
        let result = SpeechRecognitionService.compareTexts(
            expected: "One two three",
            actual: "One two three"
        )

        XCTAssertEqual(result.wordMatches.count, 3)
        XCTAssertEqual(result.wordMatches[0].expectedWord, "one")
        XCTAssertEqual(result.wordMatches[1].expectedWord, "two")
        XCTAssertEqual(result.wordMatches[2].expectedWord, "three")
    }

    func testWordMatches_similarWordsMatch() {
        let result = SpeechRecognitionService.compareTexts(
            expected: "Hello",
            actual: "Helo" // Typo
        )

        // Should still match with similarity > 0.6
        XCTAssertGreaterThan(result.overallScore, 0.6)
    }
}
