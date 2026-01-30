//
//  SettingsScreenUITests.swift
//  MYPlanner_v02UITests
//
//  UI tests for Settings screen
//

import XCTest

final class SettingsScreenUITests: XCTestCase {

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

    func testNavigateToSettings_fromProgressScreen() throws {
        // Navigate to Progress tab
        let progressTab = app.buttons["tab_progress"]
        XCTAssertTrue(progressTab.waitForExistence(timeout: 5))
        progressTab.tap()

        // Tap settings button
        let settingsButton = app.buttons["progress_settings_button"]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 5))
        settingsButton.tap()

        // Verify settings screen appears
        let settingsContainer = app.otherElements["settings_screen_container"]
        XCTAssertTrue(settingsContainer.waitForExistence(timeout: 5))
    }

    // MARK: - Screen Elements Tests

    func testSettingsScreen_hasRequiredElements() throws {
        navigateToSettings()

        // Verify title
        let titleLabel = app.staticTexts["settings_title_label"]
        XCTAssertTrue(titleLabel.waitForExistence(timeout: 5))

        // Verify close button
        let closeButton = app.buttons["settings_close_button"]
        XCTAssertTrue(closeButton.exists)

        // Verify AI Service section
        let aiServiceSection = app.otherElements["settings_ai_service_section"]
        XCTAssertTrue(aiServiceSection.exists)

        // Verify Notifications section
        let notificationsSection = app.otherElements["settings_notifications_section"]
        XCTAssertTrue(notificationsSection.exists)
    }

    func testSettingsScreen_closeButton_dismissesScreen() throws {
        navigateToSettings()

        // Tap close button
        let closeButton = app.buttons["settings_close_button"]
        XCTAssertTrue(closeButton.waitForExistence(timeout: 5))
        closeButton.tap()

        // Verify settings screen is dismissed
        let settingsContainer = app.otherElements["settings_screen_container"]
        XCTAssertFalse(settingsContainer.waitForExistence(timeout: 2))
    }

    // MARK: - AI Service Section Tests

    func testAIServiceSection_hasProviderPicker() throws {
        navigateToSettings()

        let providerPicker = app.buttons["settings_provider_picker"]
        XCTAssertTrue(providerPicker.waitForExistence(timeout: 5))
    }

    func testAIServiceSection_hasAPIKeyField() throws {
        navigateToSettings()

        let apiKeyField = app.secureTextFields["settings_api_key_field"]
        let apiKeyFieldAlt = app.textFields["settings_api_key_field"]
        XCTAssertTrue(apiKeyField.exists || apiKeyFieldAlt.exists)
    }

    // MARK: - Notifications Section Tests

    func testNotificationsSection_hasPracticeReminderToggle() throws {
        navigateToSettings()

        let reminderToggle = app.switches["settings_practice_reminder_toggle"]
        XCTAssertTrue(reminderToggle.waitForExistence(timeout: 5))
    }

    func testNotificationsSection_hasDailyGoalToggle() throws {
        navigateToSettings()

        let goalToggle = app.switches["settings_daily_goal_toggle"]
        XCTAssertTrue(goalToggle.waitForExistence(timeout: 5))
    }

    // MARK: - About Section Tests

    func testAboutSection_hasVersionInfo() throws {
        navigateToSettings()

        // Scroll to bottom to find about section
        app.swipeUp()

        let versionLabel = app.staticTexts["settings_version_label"]
        XCTAssertTrue(versionLabel.waitForExistence(timeout: 5))
    }

    // MARK: - Helper Methods

    private func navigateToSettings() {
        // Navigate to Progress tab
        let progressTab = app.buttons["tab_progress"]
        if progressTab.waitForExistence(timeout: 5) {
            progressTab.tap()
        }

        // Tap settings button
        let settingsButton = app.buttons["progress_settings_button"]
        if settingsButton.waitForExistence(timeout: 5) {
            settingsButton.tap()
        }

        // Wait for settings screen
        let settingsContainer = app.otherElements["settings_screen_container"]
        _ = settingsContainer.waitForExistence(timeout: 5)
    }
}
