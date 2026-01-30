//
//  NotificationsSectionView.swift
//  MYPlanner_v02
//
//  Settings section for notification preferences
//

import SwiftUI

struct NotificationsSectionView: View {
    @Binding var practiceReminderEnabled: Bool
    @Binding var dailyGoalEnabled: Bool
    @Binding var reminderTime: Date
    @State private var showPermissionAlert = false

    private var notificationService: NotificationService { NotificationService.shared }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Notifications")
                .font(.appSubheading)
                .foregroundColor(.textPrimary)
                .accessibilityIdentifier(SettingsScreenIdentifiers.notificationsTitle)

            VStack(spacing: 0) {
                // Practice Reminder Toggle
                ToggleRow(
                    title: "Practice Reminders",
                    subtitle: "Get reminded to practice daily",
                    isOn: $practiceReminderEnabled,
                    accessibilityID: SettingsScreenIdentifiers.practiceReminderToggle
                )

                Divider()
                    .background(Color.strokeDark)

                // Daily Goal Toggle
                ToggleRow(
                    title: "Daily Goal Alerts",
                    subtitle: "Notification when you reach your goal",
                    isOn: $dailyGoalEnabled,
                    accessibilityID: SettingsScreenIdentifiers.dailyGoalToggle
                )

                // Reminder Time Picker (only visible when reminders enabled)
                if practiceReminderEnabled {
                    Divider()
                        .background(Color.strokeDark)

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Reminder Time")
                                .font(.appBody)
                                .foregroundColor(.textPrimary)

                            Text("When to send practice reminders")
                                .font(.appSmall)
                                .foregroundColor(.textMuted)
                        }

                        Spacer()

                        DatePicker(
                            "",
                            selection: $reminderTime,
                            displayedComponents: .hourAndMinute
                        )
                        .labelsHidden()
                        .tint(.accentCyan)
                        .accessibilityIdentifier(SettingsScreenIdentifiers.reminderTimePicker)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .background(Color.cardBackground)
            .cornerRadius(12)
        }
        .padding(16)
        .background(Color.strokeDark.opacity(0.3))
        .cornerRadius(16)
        .accessibilityIdentifier(SettingsScreenIdentifiers.notificationsSection)
        .onChange(of: practiceReminderEnabled) { _, newValue in
            handlePracticeReminderChange(enabled: newValue)
        }
        .onChange(of: dailyGoalEnabled) { _, newValue in
            notificationService.scheduleDailyGoalNotification(enabled: newValue)
        }
        .onChange(of: reminderTime) { _, newValue in
            if practiceReminderEnabled {
                notificationService.schedulePracticeReminder(at: newValue, enabled: true)
            }
        }
        .alert("Enable Notifications", isPresented: $showPermissionAlert) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) {
                practiceReminderEnabled = false
            }
        } message: {
            Text("Please enable notifications in Settings to receive practice reminders.")
        }
    }

    private func handlePracticeReminderChange(enabled: Bool) {
        if enabled && !notificationService.permissionGranted {
            Task {
                let granted = await notificationService.requestPermission()
                if granted {
                    notificationService.schedulePracticeReminder(at: reminderTime, enabled: true)
                } else {
                    showPermissionAlert = true
                }
            }
        } else {
            notificationService.schedulePracticeReminder(at: reminderTime, enabled: enabled)
        }
    }
}

private struct ToggleRow: View {
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    let accessibilityID: String

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.appBody)
                    .foregroundColor(.textPrimary)

                Text(subtitle)
                    .font(.appSmall)
                    .foregroundColor(.textMuted)
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(.accentCyan)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .accessibilityIdentifier(accessibilityID)
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        NotificationsSectionView(
            practiceReminderEnabled: .constant(true),
            dailyGoalEnabled: .constant(false),
            reminderTime: .constant(Date())
        )
        .padding()
    }
    .preferredColorScheme(.dark)
}
