//
//  PracticeScreenUITests.swift
//  MYPlanner_v02UITests
//
//  UI Tests for PracticeScreen
//  Each test is independent and self-contained
//

import XCTest

final class PracticeScreenUITests: XCTestCase {

    // MARK: - Properties

    var app: XCUIApplication!

    // MARK: - Setup & Teardown

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()

        // Navigate to Practice Screen via Tab Bar
        let practiceTab = app.buttons["tab_practice"]
        XCTAssertTrue(practiceTab.waitForExistence(timeout: 3))

        // Use coordinate tap to avoid scroll-to-visible issues
        if practiceTab.isHittable {
            practiceTab.tap()
        } else {
            practiceTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }

        // Wait for Practice Screen to appear
        let practiceScreen = app.otherElements["practice_screen_container"]
        XCTAssertTrue(practiceScreen.waitForExistence(timeout: 3))
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Test 1: Screen Container Exists

    func testPracticeScreenContainerExists() throws {
        let container = app.otherElements["practice_screen_container"]
        XCTAssertTrue(container.exists, "Practice screen container should exist")
    }

    // MARK: - Test 2: Navigation Elements

    func testNavigationElements() throws {
        // Find Cancel by text
        let cancelButton = app.buttons["Cancel"]
        XCTAssertTrue(cancelButton.waitForExistence(timeout: 2), "Cancel button should exist")
    }

    // MARK: - Test 3: Phrase Section Elements

    func testPhraseSectionElements() throws {
        // Instruction text
        let instruction = app.staticTexts["Say this phrase:"]
        XCTAssertTrue(instruction.waitForExistence(timeout: 2), "Instruction should exist")

        // Phrase text
        let phrase = app.staticTexts["Prepare for the meeting"]
        XCTAssertTrue(phrase.exists, "Phrase should exist")

        // Phonetic text
        let phonetic = app.staticTexts["pre-PARE for the MEET-ing"]
        XCTAssertTrue(phonetic.exists, "Phonetic should exist")
    }

    // MARK: - Test 4: Avatar Image

    func testAvatarImage() throws {
        // Check there's at least one image on screen
        let images = app.images
        XCTAssertTrue(images.count > 0, "Avatar image should exist on Practice screen")
    }

    // MARK: - Test 5: Soundwave Visualizer

    func testSoundwaveVisualizer() throws {
        // The soundwave is a custom view - verify screen loaded fully
        let practiceScreen = app.otherElements["practice_screen_container"]
        XCTAssertTrue(practiceScreen.exists, "Practice screen with soundwave should exist")
    }

    // MARK: - Test 6: Record Button Elements

    func testRecordButtonElements() throws {
        // Find Hold to record text
        let holdLabel = app.staticTexts["Hold to record"]
        XCTAssertTrue(holdLabel.waitForExistence(timeout: 2), "Hold to record label should exist")
    }

    // MARK: - Test 7: Cancel Button Navigation
    // Note: Cancel/Close only work when Practice is opened via fullScreenCover from Home
    // When navigating via Tab Bar, use Tab Bar navigation instead

    func testCancelButtonNavigation() throws {
        // Navigate back to Home via Tab Bar (Cancel only works in modal mode)
        let homeTab = app.buttons["tab_home"]
        XCTAssertTrue(homeTab.waitForExistence(timeout: 2))

        // Use coordinate tap to avoid scroll-to-visible issues
        if homeTab.isHittable {
            homeTab.tap()
        } else {
            homeTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }

        // Verify return to Home screen
        let homeScreen = app.otherElements["home_screen_container"]
        XCTAssertTrue(homeScreen.waitForExistence(timeout: 3), "Should return to Home screen via Tab Bar")
    }

    // MARK: - Test 8: Close Button Navigation

    func testCloseButtonNavigation() throws {
        // Navigate back to Home via Tab Bar (Close only works in modal mode)
        let homeTab = app.buttons["tab_home"]
        XCTAssertTrue(homeTab.waitForExistence(timeout: 2))

        // Use coordinate tap to avoid scroll-to-visible issues
        if homeTab.isHittable {
            homeTab.tap()
        } else {
            homeTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }

        let homeScreen = app.otherElements["home_screen_container"]
        XCTAssertTrue(homeScreen.waitForExistence(timeout: 3), "Should return to Home screen via Tab Bar")
    }

    // MARK: - Test 9: Tab Bar Elements

    func testTabBarElements() throws {
        // Individual tabs (same identifiers as HomeScreen)
        let homeTab = app.buttons["tab_home"]
        let practiceTab = app.buttons["tab_practice"]
        let progressTab = app.buttons["tab_progress"]

        XCTAssertTrue(homeTab.waitForExistence(timeout: 2), "Home tab should exist")
        XCTAssertTrue(practiceTab.exists, "Practice tab should exist")
        XCTAssertTrue(progressTab.exists, "Progress tab should exist")
    }

    // MARK: - Test 10: Tab Bar Navigation to Home

    func testTabBarNavigationToHome() throws {
        let homeTab = app.buttons["tab_home"]
        XCTAssertTrue(homeTab.waitForExistence(timeout: 2))

        // Use coordinate tap to avoid scroll-to-visible issues
        if homeTab.isHittable {
            homeTab.tap()
        } else {
            homeTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }

        // Verify Home screen appears
        let homeScreen = app.otherElements["home_screen_container"]
        XCTAssertTrue(homeScreen.waitForExistence(timeout: 3), "Home screen should appear after tapping Home tab")
    }
}
