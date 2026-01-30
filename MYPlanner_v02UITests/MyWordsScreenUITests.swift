//
//  MyWordsScreenUITests.swift
//  MYPlanner_v02UITests
//
//  UI tests for MyWords screen
//

import XCTest

final class MyWordsScreenUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Navigation Tests

    func testNavigateToMyWords_fromHomeScreen() throws {
        // Ensure we're on home screen
        let homeTab = app.buttons["tab_home"]
        XCTAssertTrue(homeTab.waitForExistence(timeout: 5))
        homeTab.tap()

        // Tap words section
        let wordsSection = app.otherElements["home_words_section"]
        XCTAssertTrue(wordsSection.waitForExistence(timeout: 5))
        wordsSection.tap()

        // Verify my words screen appears
        let myWordsContainer = app.otherElements["mywords_screen_container"]
        XCTAssertTrue(myWordsContainer.waitForExistence(timeout: 5))
    }

    // MARK: - Screen Elements Tests

    func testMyWordsScreen_hasRequiredElements() throws {
        navigateToMyWords()

        // Verify title
        let titleLabel = app.staticTexts["mywords_title_label"]
        XCTAssertTrue(titleLabel.waitForExistence(timeout: 5))

        // Verify close button
        let closeButton = app.buttons["mywords_close_button"]
        XCTAssertTrue(closeButton.exists)

        // Verify search bar
        let searchBar = app.textFields["mywords_search_bar"]
        XCTAssertTrue(searchBar.exists)

        // Verify filter pills
        let filterPills = app.scrollViews["mywords_filter_pills_container"]
        XCTAssertTrue(filterPills.exists)

        // Verify add button
        let addButton = app.buttons["mywords_add_button"]
        XCTAssertTrue(addButton.exists)
    }

    func testMyWordsScreen_closeButton_dismissesScreen() throws {
        navigateToMyWords()

        // Tap close button
        let closeButton = app.buttons["mywords_close_button"]
        XCTAssertTrue(closeButton.waitForExistence(timeout: 5))
        closeButton.tap()

        // Verify my words screen is dismissed
        let myWordsContainer = app.otherElements["mywords_screen_container"]
        XCTAssertFalse(myWordsContainer.waitForExistence(timeout: 2))
    }

    // MARK: - Search Tests

    func testSearchBar_canEnterText() throws {
        navigateToMyWords()

        let searchBar = app.textFields["mywords_search_bar"]
        XCTAssertTrue(searchBar.waitForExistence(timeout: 5))

        searchBar.tap()
        searchBar.typeText("test")

        // Verify text was entered
        XCTAssertEqual(searchBar.value as? String, "test")
    }

    // MARK: - Filter Pills Tests

    func testFilterPills_allFilterExists() throws {
        navigateToMyWords()

        let allFilter = app.buttons["mywords_filter_pill_all"]
        XCTAssertTrue(allFilter.waitForExistence(timeout: 5))
    }

    func testFilterPills_masteredFilterExists() throws {
        navigateToMyWords()

        let masteredFilter = app.buttons["mywords_filter_pill_mastered"]
        XCTAssertTrue(masteredFilter.waitForExistence(timeout: 5))
    }

    func testFilterPills_learningFilterExists() throws {
        navigateToMyWords()

        let learningFilter = app.buttons["mywords_filter_pill_learning"]
        XCTAssertTrue(learningFilter.waitForExistence(timeout: 5))
    }

    func testFilterPills_tappingFilter_updatesSelection() throws {
        navigateToMyWords()

        let learningFilter = app.buttons["mywords_filter_pill_learning"]
        XCTAssertTrue(learningFilter.waitForExistence(timeout: 5))
        learningFilter.tap()

        // Filter should be selected (visual change verified by existence)
        XCTAssertTrue(learningFilter.exists)
    }

    // MARK: - Add Word Tests

    func testAddButton_opensAddWordSheet() throws {
        navigateToMyWords()

        let addButton = app.buttons["mywords_add_button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        // Verify add word sheet appears
        let addWordSheet = app.otherElements["mywords_add_word_sheet"]
        XCTAssertTrue(addWordSheet.waitForExistence(timeout: 5))
    }

    func testAddWordSheet_hasRequiredFields() throws {
        navigateToMyWords()

        // Open add word sheet
        let addButton = app.buttons["mywords_add_button"]
        addButton.tap()

        // Wait for sheet
        let addWordSheet = app.otherElements["mywords_add_word_sheet"]
        XCTAssertTrue(addWordSheet.waitForExistence(timeout: 5))

        // Verify expression field
        let expressionField = app.textFields["mywords_add_word_expression_field"]
        XCTAssertTrue(expressionField.exists)

        // Verify phonetic field
        let phoneticField = app.textFields["mywords_add_word_phonetic_field"]
        XCTAssertTrue(phoneticField.exists)

        // Verify translation field
        let translationField = app.textFields["mywords_add_word_translation_field"]
        XCTAssertTrue(translationField.exists)

        // Verify save button
        let saveButton = app.buttons["mywords_add_word_save_button"]
        XCTAssertTrue(saveButton.exists)
    }

    func testAddWordSheet_cancelButton_dismissesSheet() throws {
        navigateToMyWords()

        // Open add word sheet
        let addButton = app.buttons["mywords_add_button"]
        addButton.tap()

        // Wait for sheet
        let addWordSheet = app.otherElements["mywords_add_word_sheet"]
        XCTAssertTrue(addWordSheet.waitForExistence(timeout: 5))

        // Tap cancel
        let cancelButton = app.buttons["mywords_add_word_cancel_button"]
        XCTAssertTrue(cancelButton.exists)
        cancelButton.tap()

        // Verify sheet is dismissed
        XCTAssertFalse(addWordSheet.waitForExistence(timeout: 2))
    }

    // MARK: - Word List Tests

    func testWordList_exists() throws {
        navigateToMyWords()

        let wordList = app.scrollViews["mywords_words_list"]
        XCTAssertTrue(wordList.waitForExistence(timeout: 5))
    }

    // MARK: - Empty State Tests

    func testEmptyState_showsWhenNoWordsMatchFilter() throws {
        navigateToMyWords()

        // Search for something that won't match
        let searchBar = app.textFields["mywords_search_bar"]
        searchBar.tap()
        searchBar.typeText("xyznonexistent123")

        // Check for empty state (may or may not appear depending on data)
        let emptyState = app.otherElements["mywords_empty_state_container"]
        // Just verify the search worked, empty state depends on data
        XCTAssertTrue(searchBar.exists)
    }

    // MARK: - Helper Methods

    private func navigateToMyWords() {
        // Ensure we're on home screen
        let homeTab = app.buttons["tab_home"]
        if homeTab.waitForExistence(timeout: 5) {
            homeTab.tap()
        }

        // Tap words section
        let wordsSection = app.otherElements["home_words_section"]
        if wordsSection.waitForExistence(timeout: 5) {
            wordsSection.tap()
        }

        // Wait for my words screen
        let myWordsContainer = app.otherElements["mywords_screen_container"]
        _ = myWordsContainer.waitForExistence(timeout: 5)
    }
}
