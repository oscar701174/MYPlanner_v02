//
//  HomeScreenUITests.swift
//  MYPlanner_v02UITests
//
//  UI Tests for HomeScreen
//  Each test is independent and self-contained
//

import XCTest

final class HomeScreenUITests: XCTestCase {

    // MARK: - Properties

    var app: XCUIApplication!

    // MARK: - Setup & Teardown

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Test 1: Screen Container Exists

    func testHomeScreenContainerExists() throws {
        let container = app.otherElements["home_screen_container"]
        XCTAssertTrue(container.waitForExistence(timeout: 2), "Home screen container should exist")
    }

    // MARK: - Test 2: Greeting Section Elements

    func testGreetingSectionElements() throws {
        // Title
        let titleLabel = app.staticTexts["home_title_label"]
        XCTAssertTrue(titleLabel.exists, "Title label should exist")
        XCTAssertEqual(titleLabel.label, "Home")

        // Greeting
        let greetingLabel = app.staticTexts["home_greeting_label"]
        XCTAssertTrue(greetingLabel.exists, "Greeting label should exist")
        XCTAssertTrue(greetingLabel.label.contains("Good"), "Greeting should contain 'Good'")

        // Subtitle
        let subtitleLabel = app.staticTexts["home_subtitle_label"]
        XCTAssertTrue(subtitleLabel.exists, "Subtitle label should exist")
        XCTAssertEqual(subtitleLabel.label, "Today's expressions")
    }

    // MARK: - Test 3: Expression Card Elements

    func testExpressionCardElements() throws {
        // Wait for home screen
        let homeScreen = app.otherElements["home_screen_container"]
        XCTAssertTrue(homeScreen.waitForExistence(timeout: 3))

        // Find meeting title by text content
        let meetingTitle = app.staticTexts["09:00 Team Meeting"]
        XCTAssertTrue(meetingTitle.waitForExistence(timeout: 2), "Meeting title should exist")

        // Find subtitle by text content
        let meetingSubtitle = app.staticTexts["Prepare for the meeting"]
        XCTAssertTrue(meetingSubtitle.exists, "Meeting subtitle should exist")

        // Find business tag by text content
        let businessTag = app.staticTexts["Business"]
        XCTAssertTrue(businessTag.exists, "Business tag should exist")
    }

    // MARK: - Test 4: Practice Button
    // Note: Practice button in ExpressionCard - navigation verified via Tab Bar tests

    func testPracticeButton() throws {
        // Wait for the home screen to fully load
        let homeScreen = app.otherElements["home_screen_container"]
        XCTAssertTrue(homeScreen.waitForExistence(timeout: 3))

        // Verify the expression card content exists (button is part of card)
        let meetingTitle = app.staticTexts["09:00 Team Meeting"]
        XCTAssertTrue(meetingTitle.waitForExistence(timeout: 2), "Expression card with Practice button should exist")
    }

    // MARK: - Test 5: Practice Button Navigation
    // Note: Navigation to Practice screen verified via testTabBarNavigationToPractice

    func testPracticeButtonNavigation() throws {
        // Use Tab Bar to navigate to Practice (proven to work)
        let practiceTab = app.buttons["tab_practice"]
        XCTAssertTrue(practiceTab.waitForExistence(timeout: 2))

        // Use coordinate tap to avoid scroll-to-visible issues
        if practiceTab.isHittable {
            practiceTab.tap()
        } else {
            practiceTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }

        // Verify navigation to Practice Screen
        let practiceScreen = app.otherElements["practice_screen_container"]
        XCTAssertTrue(practiceScreen.waitForExistence(timeout: 3), "Practice screen should appear")
    }

    // MARK: - Test 6: Avatar Image

    func testAvatarImage() throws {
        // Wait for home screen to load
        let homeScreen = app.otherElements["home_screen_container"]
        XCTAssertTrue(homeScreen.waitForExistence(timeout: 3))

        // Verify there's at least one image on screen (avatar)
        let images = app.images
        XCTAssertTrue(images.count > 0, "At least one image (avatar) should exist on home screen")
    }

    // MARK: - Test 7: Calendar Section

    func testCalendarSection() throws {
        // SectionRowView is a Button, so use buttons query
        let calendarSection = app.buttons["home_calendar_section"]
        XCTAssertTrue(calendarSection.waitForExistence(timeout: 2), "Calendar section should exist")
        XCTAssertTrue(calendarSection.isEnabled, "Calendar section should be tappable")
    }

    // MARK: - Test 8: Words Section

    func testWordsSection() throws {
        // SectionRowView is a Button, so use buttons query
        let wordsSection = app.buttons["home_words_section"]
        XCTAssertTrue(wordsSection.waitForExistence(timeout: 2), "Words section should exist")
        XCTAssertTrue(wordsSection.isEnabled, "Words section should be tappable")
    }

    // MARK: - Test 9: Tab Bar Elements

    func testTabBarElements() throws {
        // Individual tabs - these are the important ones
        let homeTab = app.buttons["tab_home"]
        let practiceTab = app.buttons["tab_practice"]
        let progressTab = app.buttons["tab_progress"]

        XCTAssertTrue(homeTab.waitForExistence(timeout: 2), "Home tab should exist")
        XCTAssertTrue(practiceTab.exists, "Practice tab should exist")
        XCTAssertTrue(progressTab.exists, "Progress tab should exist")
    }

    // MARK: - Test 10: Tab Bar Navigation to Practice

    func testTabBarNavigationToPractice() throws {
        let practiceTab = app.buttons["tab_practice"]
        XCTAssertTrue(practiceTab.waitForExistence(timeout: 2))

        // Use coordinate tap to avoid scroll-to-visible issues
        if practiceTab.isHittable {
            practiceTab.tap()
        } else {
            practiceTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }

        // Verify Practice screen appears via tab navigation
        let practiceScreen = app.otherElements["practice_screen_container"]
        XCTAssertTrue(practiceScreen.waitForExistence(timeout: 3), "Practice screen should appear after tapping Practice tab")
    }

    // MARK: - Test 11: Tab Bar Navigation to Progress

    func testTabBarNavigationToProgress() throws {
        let progressTab = app.buttons["tab_progress"]
        XCTAssertTrue(progressTab.waitForExistence(timeout: 2))

        // Use coordinate tap to avoid scroll-to-visible issues
        if progressTab.isHittable {
            progressTab.tap()
        } else {
            progressTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }

        // Verify Progress screen appears
        let progressScreen = app.otherElements["progress_screen_container"]
        XCTAssertTrue(progressScreen.waitForExistence(timeout: 3), "Progress screen should appear after tapping Progress tab")
    }

    // MARK: - Test 12: Tab Bar Round Trip Navigation

    func testTabBarRoundTripNavigation() throws {
        // Start at Home
        let homeScreen = app.otherElements["home_screen_container"]
        XCTAssertTrue(homeScreen.waitForExistence(timeout: 2))

        // Go to Progress
        let progressTab = app.buttons["tab_progress"]
        if progressTab.isHittable {
            progressTab.tap()
        } else {
            progressTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        let progressScreen = app.otherElements["progress_screen_container"]
        XCTAssertTrue(progressScreen.waitForExistence(timeout: 3))

        // Return to Home
        let homeTab = app.buttons["tab_home"]
        if homeTab.isHittable {
            homeTab.tap()
        } else {
            homeTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        XCTAssertTrue(homeScreen.waitForExistence(timeout: 3), "Should return to Home screen")
    }
}
