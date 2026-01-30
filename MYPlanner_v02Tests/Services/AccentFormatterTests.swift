//
//  AccentFormatterTests.swift
//  MYPlanner_v02Tests
//
//  Test AccentFormatter with connected speech (no spaces)
//

import XCTest
@testable import MYPlanner_v02

final class AccentFormatterTests: XCTestCase {

    var formatter: AccentFormatter!

    override func setUp() {
        super.setUp()
        // Load CMU Dictionary
        CMUDictionaryService.shared.load()
        formatter = AccentFormatter.shared
    }

    override func tearDown() {
        formatter = nil
        super.tearDown()
    }

    // MARK: - Basic Format Tests

    func test_format_singleWord_prepare() {
        // When
        let result = formatter.formatWord("prepare")

        // Then - should have primary stress on second syllable
        XCTAssertTrue(result.contains(where: { $0.isUppercase }), "Should have uppercase for stress: \(result)")
    }

    func test_format_singleWord_meeting() {
        // When
        let result = formatter.formatWord("meeting")

        // Then - MEET should be uppercase
        XCTAssertTrue(result.uppercased().contains("MEET"), "Result: \(result)")
    }

    func test_format_functionWord_the() {
        // When
        let result = formatter.formatWord("the")

        // Then - function words should be lowercase
        XCTAssertEqual(result, "the")
    }

    func test_format_functionWord_for() {
        // When
        let result = formatter.formatWord("for")

        // Then
        XCTAssertEqual(result, "for")
    }

    // MARK: - Connected Speech Tests (No Spaces)

    func test_format_sentence_noSpaces() {
        // Given
        let sentence = "I have a meeting"

        // When
        let result = formatter.format(sentence)

        // Then - should NOT contain spaces
        XCTAssertFalse(result.contains(" "), "Connected speech should not have spaces: \(result)")
    }

    func test_format_sentence_prepareForTheMeeting() {
        // Given
        let sentence = "Prepare for the meeting"

        // When
        let result = formatter.format(sentence)

        // Then
        // - No spaces (connected speech)
        // - Has uppercase letters (stress marking)
        // - Contains all original characters
        XCTAssertFalse(result.contains(" "), "Should not have spaces: \(result)")
        XCTAssertTrue(result.contains(where: { $0.isUppercase }), "Should have stress marks: \(result)")

        let lowercaseResult = result.lowercased().replacingOccurrences(of: "«", with: "").replacingOccurrences(of: "»", with: "")
        XCTAssertTrue(lowercaseResult.contains("prepare"), "Should contain 'prepare': \(result)")
        XCTAssertTrue(lowercaseResult.contains("meeting"), "Should contain 'meeting': \(result)")
    }

    // MARK: - Contraction Tests

    func test_format_contraction_ill() {
        // When
        let result = formatter.formatWord("I'll")

        // Then - Should handle contraction
        XCTAssertTrue(result.contains("'"), "Should preserve apostrophe: \(result)")
    }

    func test_format_contraction_dont() {
        // When
        let result = formatter.formatWord("don't")

        // Then
        XCTAssertTrue(result.uppercased().contains("DON"), "Result: \(result)")
    }

    func test_format_contraction_cant() {
        // When
        let result = formatter.formatWord("can't")

        // Then
        XCTAssertTrue(result.uppercased().contains("CAN"), "Result: \(result)")
    }

    // MARK: - Sentence with Contractions

    func test_format_sentenceWithContraction() {
        // Given
        let sentence = "I'll be doing some yoga exercises"

        // When
        let result = formatter.format(sentence)

        // Then
        XCTAssertFalse(result.contains(" "), "Should not have spaces: \(result)")
        XCTAssertTrue(result.contains(where: { $0.isUppercase }), "Should have stress: \(result)")
    }

    // MARK: - Punctuation Tests

    func test_format_preservesPunctuation() {
        // Given
        let sentence = "Let me handle this personal task."

        // When
        let result = formatter.format(sentence)

        // Then
        XCTAssertTrue(result.hasSuffix("."), "Should preserve period: \(result)")
        XCTAssertFalse(result.contains(" "), "Should not have spaces: \(result)")
    }

    // MARK: - First Word Capitalization

    func test_format_firstWordCapitalized() {
        // When
        let result = formatter.formatWord("i", isFirstWord: true)

        // Then - First word should be capitalized
        XCTAssertTrue(result.first?.isUppercase ?? false, "First word should be capitalized: \(result)")
    }

    // MARK: - Test 150 Sentences (Sample)

    func testAccentFormatter_sampleSentences() {
        let sentences = [
            "I need to prepare for the meeting.",
            "She is cooking dinner tonight.",
            "He wants to buy a new computer.",
            "We are going to the grocery store.",
            "They finished their homework early.",
            "The project deadline is tomorrow.",
            "Please send me the updated report.",
            "I booked a flight to New York.",
            "The hotel has a beautiful view.",
            "I have a doctor appointment tomorrow."
        ]

        print("\n" + String(repeating: "=", count: 80))
        print("ACCENT FORMATTER TEST RESULTS - CONNECTED SPEECH (NO SPACES)")
        print(String(repeating: "=", count: 80) + "\n")

        for (index, sentence) in sentences.enumerated() {
            let formatted = formatter.format(sentence)
            print("[\(String(format: "%02d", index + 1))] \(sentence)")
            print("      → \(formatted)")
            print("")

            // Verify no spaces (connected speech)
            let textPart = formatted.trimmingCharacters(in: CharacterSet.punctuationCharacters)
            XCTAssertFalse(textPart.contains(" "), "Should not have spaces in: \(formatted)")

            // Verify has stress marking
            XCTAssertTrue(formatted.contains(where: { $0.isUppercase }), "Should have stress in: \(formatted)")
        }

        print(String(repeating: "=", count: 80))
        print("TEST COMPLETE: \(sentences.count) sentences processed")
        print(String(repeating: "=", count: 80))
    }

    // MARK: - Individual Word Tests

    func testCommonWords() {
        let testWords = [
            "prepare",
            "meeting",
            "computer",
            "beautiful",
            "important"
        ]

        print("\n" + String(repeating: "=", count: 50))
        print("INDIVIDUAL WORD TESTS")
        print(String(repeating: "=", count: 50) + "\n")

        for word in testWords {
            let result = formatter.formatWord(word)
            print("\(word) → \(result)")

            // Should have some uppercase (stress)
            XCTAssertTrue(result.contains(where: { $0.isUppercase }), "\(word) should have stress: \(result)")
        }
    }
}
