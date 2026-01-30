//
//  NotificationService.swift
//  MYPlanner_v02
//
//  Local notification scheduling for practice reminders
//

import Foundation
import UserNotifications

@MainActor
@Observable
class NotificationService {
    // MARK: - Properties
    var permissionGranted = false

    // MARK: - Notification Identifiers
    private enum NotificationID {
        static let practiceReminder = "com.myplanner.practiceReminder"
        static let dailyGoal = "com.myplanner.dailyGoal"
        static let streakReminder = "com.myplanner.streakReminder"
    }

    // MARK: - Singleton
    static let shared = NotificationService()

    private init() {
        Task {
            await checkPermission()
        }
    }

    // MARK: - Permission

    func checkPermission() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()

        switch settings.authorizationStatus {
        case .authorized, .provisional:
            permissionGranted = true
        case .notDetermined:
            permissionGranted = await requestPermission()
        default:
            permissionGranted = false
        }
    }

    func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            permissionGranted = granted
            return granted
        } catch {
            print("Failed to request notification permission: \(error)")
            return false
        }
    }

    // MARK: - Practice Reminder

    func schedulePracticeReminder(at time: Date, enabled: Bool) {
        let center = UNUserNotificationCenter.current()

        // Remove existing practice reminders
        center.removePendingNotificationRequests(withIdentifiers: [NotificationID.practiceReminder])

        guard enabled && permissionGranted else { return }

        let content = UNMutableNotificationContent()
        content.title = "Time to Practice!"
        content.body = "Keep your streak going. Practice pronunciation for a few minutes."
        content.sound = .default
        content.badge = 1

        // Extract hour and minute from the time
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: time)

        var dateComponents = DateComponents()
        dateComponents.hour = components.hour
        dateComponents.minute = components.minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)

        let request = UNNotificationRequest(
            identifier: NotificationID.practiceReminder,
            content: content,
            trigger: trigger
        )

        center.add(request) { error in
            if let error = error {
                print("Failed to schedule practice reminder: \(error)")
            }
        }
    }

    // MARK: - Daily Goal Notification

    func scheduleDailyGoalNotification(enabled: Bool) {
        let center = UNUserNotificationCenter.current()

        // Remove existing daily goal notifications
        center.removePendingNotificationRequests(withIdentifiers: [NotificationID.dailyGoal])

        guard enabled && permissionGranted else { return }

        // This would typically be triggered when the user completes their daily goal
        // For now, we'll set up the notification infrastructure
    }

    func sendDailyGoalAchievedNotification() {
        guard permissionGranted else { return }

        let content = UNMutableNotificationContent()
        content.title = "Daily Goal Achieved!"
        content.body = "Great job! You've completed your pronunciation practice for today."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)

        let request = UNNotificationRequest(
            identifier: "\(NotificationID.dailyGoal)_\(Date().timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Streak Reminder

    func scheduleStreakReminder(currentStreak: Int) {
        guard permissionGranted && currentStreak > 0 else { return }

        let center = UNUserNotificationCenter.current()

        // Remove existing streak reminders
        center.removePendingNotificationRequests(withIdentifiers: [NotificationID.streakReminder])

        let content = UNMutableNotificationContent()
        content.title = "Don't Break Your Streak!"
        content.body = "You have a \(currentStreak)-day streak. Practice today to keep it going!"
        content.sound = .default
        content.badge = 1

        // Schedule for 8 PM if user hasn't practiced
        var dateComponents = DateComponents()
        dateComponents.hour = 20
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)

        let request = UNNotificationRequest(
            identifier: NotificationID.streakReminder,
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

    // MARK: - Word Practice Reminder

    func scheduleWordPracticeReminder(word: String, scheduledDate: Date) {
        guard permissionGranted else { return }

        let content = UNMutableNotificationContent()
        content.title = "Practice Scheduled Word"
        content.body = "Time to practice: \"\(word)\""
        content.sound = .default

        let calendar = Calendar.current
        var dateComponents = calendar.dateComponents([.year, .month, .day], from: scheduledDate)
        dateComponents.hour = 9 // 9 AM on the scheduled day
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)

        let identifier = "word_\(word.lowercased().replacingOccurrences(of: " ", with: "_"))_\(scheduledDate.timeIntervalSince1970)"

        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Clear Notifications

    func clearAllNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }

    func clearBadge() {
        UNUserNotificationCenter.current().setBadgeCount(0)
    }

    // MARK: - Pending Notifications

    func getPendingNotifications() async -> [UNNotificationRequest] {
        await UNUserNotificationCenter.current().pendingNotificationRequests()
    }
}
