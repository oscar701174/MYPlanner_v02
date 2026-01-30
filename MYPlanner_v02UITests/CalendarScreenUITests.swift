//
//  CalendarScreenUITests.swift
//  MYPlanner_v02UITests
//
//  UI tests for Calendar screen
//

import XCTest

final class CalendarScreenUITests: XCTestCase {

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

    func testNavigateToCalendar_fromHomeScreen() throws {
        // Ensure we're on home screen
        let homeTab = app.buttons["tab_home"]
        XCTAssertTrue(homeTab.waitForExistence(timeout: 5))
        homeTab.tap()

        // Tap calendar section
        let calendarSection = app.otherElements["home_calendar_section"]
        XCTAssertTrue(calendarSection.waitForExistence(timeout: 5))
        calendarSection.tap()

        // Verify calendar screen appears
        let calendarContainer = app.otherElements["calendar_screen_container"]
        XCTAssertTrue(calendarContainer.waitForExistence(timeout: 5))
    }

    // MARK: - Screen Elements Tests

    func testCalendarScreen_hasRequiredElements() throws {
        navigateToCalendar()

        // Verify title
        let titleLabel = app.staticTexts["calendar_title_label"]
        XCTAssertTrue(titleLabel.waitForExistence(timeout: 5))

        // Verify close button
        let closeButton = app.buttons["calendar_close_button"]
        XCTAssertTrue(closeButton.exists)

        // Verify view mode toggle
        let viewModeToggle = app.segmentedControls["calendar_view_toggle"]
        XCTAssertTrue(viewModeToggle.exists)

        // Verify calendar grid
        let calendarGrid = app.otherElements["calendar_grid"]
        XCTAssertTrue(calendarGrid.exists)
    }

    func testCalendarScreen_closeButton_dismissesScreen() throws {
        navigateToCalendar()

        // Tap close button
        let closeButton = app.buttons["calendar_close_button"]
        XCTAssertTrue(closeButton.waitForExistence(timeout: 5))
        closeButton.tap()

        // Verify calendar screen is dismissed
        let calendarContainer = app.otherElements["calendar_screen_container"]
        XCTAssertFalse(calendarContainer.waitForExistence(timeout: 2))
    }

    // MARK: - View Mode Tests

    func testViewModeToggle_switchesBetweenMonthAndWeek() throws {
        navigateToCalendar()

        let viewModeToggle = app.segmentedControls["calendar_view_toggle"]
        XCTAssertTrue(viewModeToggle.waitForExistence(timeout: 5))

        // Toggle should have Month and Week options
        let monthButton = viewModeToggle.buttons["Month"]
        let weekButton = viewModeToggle.buttons["Week"]

        XCTAssertTrue(monthButton.exists)
        XCTAssertTrue(weekButton.exists)

        // Tap Week
        weekButton.tap()

        // Tap Month
        monthButton.tap()
    }

    // MARK: - Calendar Navigation Tests

    func testCalendarNavigation_previousMonth() throws {
        navigateToCalendar()

        let previousButton = app.buttons["calendar_previous_month_button"]
        XCTAssertTrue(previousButton.waitForExistence(timeout: 5))
        previousButton.tap()

        // Verify month label changed (just verify it still exists)
        let monthLabel = app.staticTexts["calendar_month_label"]
        XCTAssertTrue(monthLabel.exists)
    }

    func testCalendarNavigation_nextMonth() throws {
        navigateToCalendar()

        let nextButton = app.buttons["calendar_next_month_button"]
        XCTAssertTrue(nextButton.waitForExistence(timeout: 5))
        nextButton.tap()

        // Verify month label changed (just verify it still exists)
        let monthLabel = app.staticTexts["calendar_month_label"]
        XCTAssertTrue(monthLabel.exists)
    }

    // MARK: - Selected Date Section Tests

    func testSelectedDateSection_exists() throws {
        navigateToCalendar()

        // Scroll down to see selected date expressions
        app.swipeUp()

        let selectedDateSection = app.otherElements["calendar_selected_date_section"]
        XCTAssertTrue(selectedDateSection.waitForExistence(timeout: 5))
    }

    // MARK: - Upcoming Sessions Tests

    func testUpcomingSessions_exists() throws {
        navigateToCalendar()

        // Scroll down to see upcoming sessions
        app.swipeUp()

        let upcomingSection = app.otherElements["calendar_upcoming_section"]
        XCTAssertTrue(upcomingSection.waitForExistence(timeout: 5))
    }

    // MARK: - Helper Methods

    private func navigateToCalendar() {
        // Ensure we're on home screen
        let homeTab = app.buttons["tab_home"]
        if homeTab.waitForExistence(timeout: 5) {
            homeTab.tap()
        }

        // Tap calendar section
        let calendarSection = app.otherElements["home_calendar_section"]
        if calendarSection.waitForExistence(timeout: 5) {
            calendarSection.tap()
        }

        // Wait for calendar screen
        let calendarContainer = app.otherElements["calendar_screen_container"]
        _ = calendarContainer.waitForExistence(timeout: 5)
    }
}
