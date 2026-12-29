import Foundation
import UserNotifications

/// The optional once-a-day study reminder.
enum Reminder {
    private static let identifier = "daily-reminder"

    /// Asks for permission if needed and schedules the reminder. Returns `false` when the
    /// learner has not allowed notifications.
    static func enable(minutesAfterMidnight: Int) async -> Bool {
        let center = UNUserNotificationCenter.current()
        guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else {
            return false
        }
        let content = UNMutableNotificationContent()
        content.title = "A few minutes of Tibetan"
        content.body = "Your review is ready."
        content.sound = .default

        var time = DateComponents()
        time.hour = minutesAfterMidnight / 60
        time.minute = minutesAfterMidnight % 60
        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)

        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        do {
            try await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
            return true
        } catch {
            return false
        }
    }

    static func disable() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
