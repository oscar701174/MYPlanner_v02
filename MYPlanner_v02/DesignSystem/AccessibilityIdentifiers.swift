//
//  AccessibilityIdentifiers.swift
//  MYPlanner_v02
//
//  Accessibility Identifiers for UI Testing
//

import Foundation

// MARK: - Home Screen Identifiers
enum HomeScreenIdentifiers {
    static let screenContainer = "home_screen_container"
    static let statusBar = "home_status_bar"
    static let timeLabel = "home_time_label"
    static let titleLabel = "home_title_label"
    static let greetingLabel = "home_greeting_label"
    static let subtitleLabel = "home_subtitle_label"

    // Expression Card
    static let expressionCard = "home_expression_card"
    static let meetingTitleLabel = "home_meeting_title_label"
    static let meetingSubtitleLabel = "home_meeting_subtitle_label"
    static let businessTag = "home_business_tag"
    static let practiceButton = "home_practice_button"
    static let avatarImage = "home_avatar_image"

    // Sections
    static let calendarSection = "home_calendar_section"
    static let calendarLabel = "home_calendar_label"
    static let calendarArrow = "home_calendar_arrow"
    static let wordsSection = "home_words_section"
    static let wordsLabel = "home_words_label"
    static let wordsArrow = "home_words_arrow"

    // Tab Bar
    static let tabBar = "home_tab_bar"
    static let homeTab = "tab_home"
    static let practiceTab = "tab_practice"
    static let progressTab = "tab_progress"
}

// MARK: - Practice Screen Identifiers
enum PracticeScreenIdentifiers {
    static let screenContainer = "practice_screen_container"
    static let statusBar = "practice_status_bar"
    static let timeLabel = "practice_time_label"

    // Navigation
    static let cancelButton = "practice_cancel_button"
    static let closeButton = "practice_close_button"

    // Phrase Section
    static let instructionLabel = "practice_instruction_label"
    static let phraseLabel = "practice_phrase_label"
    static let phoneticLabel = "practice_phonetic_label"

    // Avatar
    static let avatarImage = "practice_avatar_image"

    // Soundwave
    static let soundwaveContainer = "practice_soundwave_container"
    static let soundwaveBar = "practice_soundwave_bar_"

    // Recording
    static let recordButton = "practice_record_button"
    static let recordIcon = "practice_record_icon"
    static let stopRecordingLabel = "practice_stop_recording_label"
    static let holdToRecordLabel = "practice_hold_to_record_label"

    // Tab Bar
    static let tabBar = "practice_tab_bar"
    static let homeTab = "tab_home"
    static let practiceTab = "tab_practice"
    static let progressTab = "tab_progress"
}

// MARK: - Result Screen Identifiers
enum ResultScreenIdentifiers {
    static let screenContainer = "result_screen_container"
    static let statusBar = "result_status_bar"
    static let timeLabel = "result_time_label"

    // Header
    static let titleLabel = "result_title_label"
    static let closeButton = "result_close_button"

    // Score Circle
    static let scoreCircleContainer = "result_score_circle_container"
    static let scoreCircleTrack = "result_score_circle_track"
    static let scoreCircleProgress = "result_score_circle_progress"
    static let scoreLabel = "result_score_label"
    static let fluencyLabel = "result_fluency_label"
    static let accuracyLabel = "result_accuracy_label"

    // Stress Comparison
    static let stressCard = "result_stress_card"
    static let stressTitle = "result_stress_title"
    static let expectedLabel = "result_expected_label"
    static let yourSpeechLabel = "result_your_speech_label"
    static let expectedBar = "result_expected_bar_"
    static let actualBar = "result_actual_bar_"

    // Word by Word
    static let wordByWordLabel = "result_word_by_word_label"
    static let wordChip = "result_word_chip_"

    // Buttons
    static let tryAgainButton = "result_try_again_button"
    static let doneButton = "result_done_button"
}

// MARK: - Progress Screen Identifiers
enum ProgressScreenIdentifiers {
    static let screenContainer = "progress_screen_container"
    static let statusBar = "progress_status_bar"

    // Header
    static let titleLabel = "progress_title_label"
    static let settingsButton = "progress_settings_button"

    // Stats Overview
    static let statsCard = "progress_stats_card"
    static let totalPracticesLabel = "progress_total_practices_label"
    static let totalPracticesValue = "progress_total_practices_value"
    static let streakLabel = "progress_streak_label"
    static let streakValue = "progress_streak_value"
    static let avgScoreLabel = "progress_avg_score_label"
    static let avgScoreValue = "progress_avg_score_value"

    // Weekly Chart
    static let weeklyChartCard = "progress_weekly_chart_card"
    static let weeklyChartTitle = "progress_weekly_chart_title"
    static let chartBar = "progress_chart_bar_"
    static let chartDayLabel = "progress_chart_day_"

    // Recent Sessions
    static let recentSessionsTitle = "progress_recent_sessions_title"
    static let sessionCard = "progress_session_card_"

    // Tab Bar
    static let tabBar = "progress_tab_bar"
}

// MARK: - Settings Screen Identifiers
enum SettingsScreenIdentifiers {
    static let screenContainer = "settings_screen_container"
    static let statusBar = "settings_status_bar"

    // Header
    static let titleLabel = "settings_title_label"
    static let closeButton = "settings_close_button"

    // AI Service Section
    static let aiServiceSection = "settings_ai_service_section"
    static let aiServiceTitle = "settings_ai_service_title"
    static let providerPicker = "settings_provider_picker"
    static let apiKeyField = "settings_api_key_field"
    static let apiKeyToggle = "settings_api_key_toggle"
    static let saveKeyButton = "settings_save_key_button"
    static let testConnectionButton = "settings_test_connection_button"
    static let connectionStatus = "settings_connection_status"

    // Notifications Section
    static let notificationsSection = "settings_notifications_section"
    static let notificationsTitle = "settings_notifications_title"
    static let practiceReminderToggle = "settings_practice_reminder_toggle"
    static let dailyGoalToggle = "settings_daily_goal_toggle"
    static let reminderTimePicker = "settings_reminder_time_picker"

    // About Section
    static let aboutSection = "settings_about_section"
    static let aboutTitle = "settings_about_title"
    static let versionLabel = "settings_version_label"
    static let privacyPolicyButton = "settings_privacy_policy_button"
    static let termsButton = "settings_terms_button"
    static let feedbackButton = "settings_feedback_button"

    // Data Management Section
    static let dangerZoneSection = "settings_danger_zone_section"
    static let dangerZoneTitle = "settings_danger_zone_title"
    static let clearDataButton = "settings_clear_data_button"
    static let clearDataConfirmation = "settings_clear_data_confirmation"

    // Voice Section
    static let voiceSection = "settings_voice_section"
    static let voiceTitle = "settings_voice_title"
    static let currentVoiceLabel = "settings_current_voice_label"
    static let voiceQualityLabel = "settings_voice_quality_label"
    static let downloadVoicesButton = "settings_download_voices_button"
    static let testVoiceButton = "settings_test_voice_button"
}

// MARK: - Calendar Screen Identifiers
enum CalendarScreenIdentifiers {
    static let screenContainer = "calendar_screen_container"
    static let statusBar = "calendar_status_bar"

    // Header
    static let titleLabel = "calendar_title_label"
    static let closeButton = "calendar_close_button"
    static let viewToggle = "calendar_view_toggle"
    static let monthButton = "calendar_month_button"
    static let weekButton = "calendar_week_button"

    // Calendar Grid
    static let calendarGrid = "calendar_grid"
    static let monthLabel = "calendar_month_label"
    static let previousMonthButton = "calendar_previous_month_button"
    static let nextMonthButton = "calendar_next_month_button"
    static let weekdayLabel = "calendar_weekday_"
    static let dayCell = "calendar_day_cell_"
    static let selectedDayCell = "calendar_selected_day_cell"
    static let todayCell = "calendar_today_cell"
    static let dotIndicator = "calendar_dot_indicator_"

    // Selected Date Expressions
    static let selectedDateSection = "calendar_selected_date_section"
    static let selectedDateLabel = "calendar_selected_date_label"
    static let expressionRow = "calendar_expression_row_"
    static let practiceButton = "calendar_practice_button_"
    static let noExpressionsLabel = "calendar_no_expressions_label"

    // Upcoming Sessions
    static let upcomingSection = "calendar_upcoming_section"
    static let upcomingTitle = "calendar_upcoming_title"
    static let upcomingSessionRow = "calendar_upcoming_session_"
}

// MARK: - MyWords Screen Identifiers
enum MyWordsScreenIdentifiers {
    static let screenContainer = "mywords_screen_container"
    static let statusBar = "mywords_status_bar"

    // Header
    static let titleLabel = "mywords_title_label"
    static let closeButton = "mywords_close_button"
    static let addButton = "mywords_add_button"

    // Search
    static let searchBar = "mywords_search_bar"
    static let searchField = "mywords_search_field"
    static let searchClearButton = "mywords_search_clear_button"

    // Filter Pills
    static let filterPillsContainer = "mywords_filter_pills_container"
    static let filterPillAll = "mywords_filter_pill_all"
    static let filterPillMastered = "mywords_filter_pill_mastered"
    static let filterPillLearning = "mywords_filter_pill_learning"
    static let filterPillNeedsWork = "mywords_filter_pill_needswork"
    static let filterPillNotStarted = "mywords_filter_pill_notstarted"

    // Word Cards
    static let wordsList = "mywords_words_list"
    static let wordCard = "mywords_word_card_"
    static let wordExpression = "mywords_word_expression_"
    static let wordTranslation = "mywords_word_translation_"
    static let wordStatus = "mywords_word_status_"
    static let wordPracticeButton = "mywords_word_practice_button_"
    static let wordDeleteButton = "mywords_word_delete_button_"

    // Empty State
    static let emptyStateContainer = "mywords_empty_state_container"
    static let emptyStateIcon = "mywords_empty_state_icon"
    static let emptyStateTitle = "mywords_empty_state_title"
    static let emptyStateMessage = "mywords_empty_state_message"

    // Add Word Sheet
    static let addWordSheet = "mywords_add_word_sheet"
    static let addWordTitle = "mywords_add_word_title"
    static let addWordExpressionField = "mywords_add_word_expression_field"
    static let addWordTranslationField = "mywords_add_word_translation_field"
    static let addWordPhoneticField = "mywords_add_word_phonetic_field"
    static let addWordScheduleDatePicker = "mywords_add_word_schedule_date_picker"
    static let addWordCancelButton = "mywords_add_word_cancel_button"
    static let addWordSaveButton = "mywords_add_word_save_button"
}
