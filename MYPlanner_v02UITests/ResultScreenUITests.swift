//
//  ResultScreenUITests.swift
//  MYPlanner_v02UITests
//
//  UI Tests for ResultScreen
//  Each test is independent and self-contained
//

import XCTest

final class ResultScreenUITests: XCTestCase {

    // MARK: - Properties

    var app: XCUIApplication!

    // MARK: - Setup & Teardown

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()

        // Note: Result Screen requires recording to be completed.
        // For now, skip these tests as recording functionality needs implementation.
        // TODO: Re-enable when recording is implemented
        throw XCTSkip("Result Screen tests require recording functionality - skipped for now")
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Test 1: Screen Container Exists

    func testResultScreenContainerExists() throws {
        let container = app.otherElements["result_screen_container"]
        XCTAssertTrue(container.exists, "Result screen container should exist")
    }

    // MARK: - Test 2: Header Elements

    func testHeaderElements() throws {
        // Title
        let titleLabel = app.staticTexts["result_title_label"]
        XCTAssertTrue(titleLabel.exists, "Title label should exist")
        XCTAssertEqual(titleLabel.label, "Result")

        // Close button
        let closeButton = app.buttons["result_close_button"]
        XCTAssertTrue(closeButton.exists, "Close button should exist")
    }

    // MARK: - Test 3: Score Circle Elements

    func testScoreCircleElements() throws {
        // Score circle container
        let scoreCircle = app.otherElements["result_score_circle_container"]
        XCTAssertTrue(scoreCircle.waitForExistence(timeout: 2), "Score circle should exist")

        // Score label
        let scoreLabel = app.staticTexts["result_score_label"]
        XCTAssertTrue(scoreLabel.exists, "Score label should exist")
        XCTAssertTrue(scoreLabel.label.contains("%"), "Score should contain percentage")
    }

    // MARK: - Test 4: Fluency and Accuracy Labels

    func testFluencyAccuracyLabels() throws {
        // Fluency label
        let fluencyLabel = app.staticTexts["result_fluency_label"]
        XCTAssertTrue(fluencyLabel.exists, "Fluency label should exist")
        XCTAssertEqual(fluencyLabel.label, "Fluency")

        // Accuracy label
        let accuracyLabel = app.staticTexts["result_accuracy_label"]
        XCTAssertTrue(accuracyLabel.exists, "Accuracy label should exist")
        XCTAssertEqual(accuracyLabel.label, "Accuracy")
    }

    // MARK: - Test 5: Score Display Value Range

    func testScoreDisplayValueRange() throws {
        let scoreLabel = app.staticTexts["result_score_label"]
        XCTAssertTrue(scoreLabel.waitForExistence(timeout: 2))

        // Verify score is between 0-100%
        let scoreText = scoreLabel.label
        let scoreValue = Int(scoreText.replacingOccurrences(of: "%", with: ""))
        XCTAssertNotNil(scoreValue, "Score should be a valid number")
        XCTAssertTrue(scoreValue! >= 0 && scoreValue! <= 100, "Score should be between 0-100")
    }

    // MARK: - Test 6: Stress Comparison Card

    func testStressComparisonCard() throws {
        // Stress card container
        let stressCard = app.otherElements["result_stress_card"]
        XCTAssertTrue(stressCard.waitForExistence(timeout: 2), "Stress card should exist")

        // Title
        let stressTitle = app.staticTexts["result_stress_title"]
        XCTAssertTrue(stressTitle.exists, "Stress title should exist")
        XCTAssertEqual(stressTitle.label, "Stress Pattern Comparison")
    }

    // MARK: - Test 7: Stress Labels

    func testStressLabels() throws {
        // Expected label
        let expectedLabel = app.staticTexts["result_expected_label"]
        XCTAssertTrue(expectedLabel.exists, "Expected label should exist")
        XCTAssertEqual(expectedLabel.label, "Expected")

        // Your speech label
        let yourSpeechLabel = app.staticTexts["result_your_speech_label"]
        XCTAssertTrue(yourSpeechLabel.exists, "Your speech label should exist")
        XCTAssertEqual(yourSpeechLabel.label, "Your speech")
    }

    // MARK: - Test 8: Word by Word Section

    func testWordByWordSection() throws {
        // Label
        let wordByWordLabel = app.staticTexts["result_word_by_word_label"]
        XCTAssertTrue(wordByWordLabel.waitForExistence(timeout: 2), "Word by word label should exist")
        XCTAssertEqual(wordByWordLabel.label, "Word by word")
    }

    // MARK: - Test 9: Try Again Button

    func testTryAgainButton() throws {
        let tryAgainButton = app.buttons["result_try_again_button"]
        XCTAssertTrue(tryAgainButton.waitForExistence(timeout: 2), "Try Again button should exist")
        XCTAssertTrue(tryAgainButton.isEnabled, "Try Again button should be enabled")
    }

    // MARK: - Test 10: Done Button

    func testDoneButton() throws {
        let doneButton = app.buttons["result_done_button"]
        XCTAssertTrue(doneButton.waitForExistence(timeout: 2), "Done button should exist")
        XCTAssertTrue(doneButton.isEnabled, "Done button should be enabled")
    }

    // MARK: - Test 11: Try Again Button Navigation

    func testTryAgainButtonNavigation() throws {
        let tryAgainButton = app.buttons["result_try_again_button"]
        XCTAssertTrue(tryAgainButton.waitForExistence(timeout: 2))

        tryAgainButton.tap()

        // Verify return to Practice screen
        let practiceScreen = app.otherElements["practice_screen_container"]
        XCTAssertTrue(practiceScreen.waitForExistence(timeout: 3), "Should return to Practice screen after Try Again")
    }

    // MARK: - Test 12: Done Button Navigation

    func testDoneButtonNavigation() throws {
        let doneButton = app.buttons["result_done_button"]
        XCTAssertTrue(doneButton.waitForExistence(timeout: 2))

        doneButton.tap()

        // Verify return to Home screen
        let homeScreen = app.otherElements["home_screen_container"]
        XCTAssertTrue(homeScreen.waitForExistence(timeout: 3), "Should return to Home screen after Done")
    }

    // MARK: - Test 13: Close Button Navigation

    func testCloseButtonNavigation() throws {
        let closeButton = app.buttons["result_close_button"]
        XCTAssertTrue(closeButton.waitForExistence(timeout: 2))

        closeButton.tap()

        // Verify return to Home screen
        let homeScreen = app.otherElements["home_screen_container"]
        XCTAssertTrue(homeScreen.waitForExistence(timeout: 3), "Should return to Home screen after Close")
    }

    // MARK: - Test 14: Score Circle Progress Visible

    func testScoreCircleProgressVisible() throws {
        // Score circle progress (animated ring)
        let progress = app.otherElements["result_score_circle_progress"]
        XCTAssertTrue(progress.waitForExistence(timeout: 2), "Score circle progress should exist")

        // Track (background ring)
        let track = app.otherElements["result_score_circle_track"]
        XCTAssertTrue(track.exists, "Score circle track should exist")
    }
}
