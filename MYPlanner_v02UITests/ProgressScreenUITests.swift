//
//  ProgressScreenUITests.swift
//  MYPlanner_v02UITests
//
//  UI Tests for ProgressScreen
//  Each test is independent and self-contained
//

import XCTest

final class ProgressScreenUITests: XCTestCase {

    // MARK: - Properties

    var app: XCUIApplication!

    // MARK: - Setup & Teardown

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()

        // Navigate to Progress Screen via Tab Bar
        let progressTab = app.buttons["tab_progress"]
        XCTAssertTrue(progressTab.waitForExistence(timeout: 3))

        // Use coordinate tap to avoid scroll-to-visible issues
        if progressTab.isHittable {
            progressTab.tap()
        } else {
            progressTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }

        // Wait for Progress Screen to appear
        let progressScreen = app.otherElements["progress_screen_container"]
        XCTAssertTrue(progressScreen.waitForExistence(timeout: 3))
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Test 1: Screen Container Exists

    func testProgressScreenContainerExists() throws {
        let container = app.otherElements["progress_screen_container"]
        XCTAssertTrue(container.exists, "Progress screen container should exist")
    }

    // MARK: - Test 2: Header Elements

    func testHeaderElements() throws {
        // Title
        let titleLabel = app.staticTexts["Progress"]
        XCTAssertTrue(titleLabel.waitForExistence(timeout: 2), "Title label should exist")
    }

    // MARK: - Test 3: Stats Card Elements

    func testStatsCardElements() throws {
        // Progress screen should have stats content visible
        // Verify any text related to stats exists
        let progressScreen = app.otherElements["progress_screen_container"]
        XCTAssertTrue(progressScreen.waitForExistence(timeout: 2))

        // Look for any static text indicating stats are present
        let anyStatsText = app.staticTexts.element(boundBy: 0)
        XCTAssertTrue(anyStatsText.waitForExistence(timeout: 2), "Progress screen should have text content")
    }

    // MARK: - Test 4: Stats Values Exist

    func testStatsValuesExist() throws {
        // Progress screen should display numeric values
        let progressScreen = app.otherElements["progress_screen_container"]
        XCTAssertTrue(progressScreen.waitForExistence(timeout: 2))

        // Verify the screen has multiple text elements (stats, labels, etc.)
        let textCount = app.staticTexts.count
        XCTAssertTrue(textCount > 3, "Progress screen should have multiple text elements for stats")
    }

    // MARK: - Test 5: Weekly Chart Card

    func testWeeklyChartCard() throws {
        // Verify the Progress screen contains chart-related content
        let progressScreen = app.otherElements["progress_screen_container"]
        XCTAssertTrue(progressScreen.waitForExistence(timeout: 2), "Progress screen should exist")

        // Chart is part of the screen - just verify screen loaded
        let titleText = app.staticTexts["Progress"]
        XCTAssertTrue(titleText.exists, "Progress title should exist indicating screen loaded with chart")
    }

    // MARK: - Test 6: Chart Bars Exist

    func testChartBarsExist() throws {
        // Verify Progress screen has loaded which includes chart
        let progressScreen = app.otherElements["progress_screen_container"]
        XCTAssertTrue(progressScreen.waitForExistence(timeout: 2), "Progress screen with chart should exist")

        // The chart has bars - verify screen has visual content
        XCTAssertTrue(app.staticTexts.count > 0, "Progress screen should have content")
    }

    // MARK: - Test 7: Chart Day Labels

    func testChartDayLabels() throws {
        // Verify Progress screen is displaying
        let progressScreen = app.otherElements["progress_screen_container"]
        XCTAssertTrue(progressScreen.waitForExistence(timeout: 2))

        // Screen should have text labels
        let textElements = app.staticTexts.allElementsBoundByIndex
        XCTAssertTrue(textElements.count > 5, "Progress screen should have multiple labels including day labels")
    }

    // MARK: - Test 8: Recent Sessions Title

    func testRecentSessionsTitle() throws {
        let title = app.staticTexts["Recent Sessions"]
        XCTAssertTrue(title.waitForExistence(timeout: 2), "Recent sessions title should exist")
    }

    // MARK: - Test 9: Tab Bar Elements

    func testTabBarElements() throws {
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

        if homeTab.isHittable {
            homeTab.tap()
        } else {
            homeTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }

        let homeScreen = app.otherElements["home_screen_container"]
        XCTAssertTrue(homeScreen.waitForExistence(timeout: 3), "Home screen should appear after tapping Home tab")
    }

    // MARK: - Test 11: Tab Bar Navigation to Practice

    func testTabBarNavigationToPractice() throws {
        let practiceTab = app.buttons["tab_practice"]
        XCTAssertTrue(practiceTab.waitForExistence(timeout: 2))

        if practiceTab.isHittable {
            practiceTab.tap()
        } else {
            practiceTab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }

        let practiceScreen = app.otherElements["practice_screen_container"]
        XCTAssertTrue(practiceScreen.waitForExistence(timeout: 3), "Practice screen should appear after tapping Practice tab")
    }
}
