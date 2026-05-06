// Project: RodriguezMartin-ProjectPart2
// EID: mgr2696
// Course: CS329E

import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    // MARK: - Request Authorization

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .badge, .sound]
        ) { granted, error in
            if granted {
                self.scheduleMonthlyReminder()
            }
            if let error = error {
                print("Notification auth error: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Schedule Monthly Reminder (1st of each month)

    func scheduleMonthlyReminder() {
        let center = UNUserNotificationCenter.current()

        // Remove existing to avoid duplicates
        center.removePendingNotificationRequests(withIdentifiers: ["dcluter.monthly"])

        let content = UNMutableNotificationContent()
        content.title = "Time to DCluter!"
        content.body = "You took a lot of photos last month. Swipe to clean up your camera roll and free up space."
        content.sound = .default
        content.badge = 1

        var dateComponents = DateComponents()
        dateComponents.day = 1
        dateComponents.hour = 10
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: "dcluter.monthly",
            content: content,
            trigger: trigger
        )

        center.add(request) { error in
            if let error = error {
                print("Monthly notification error: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Schedule Weekly Reminder (every 7 days)

    func scheduleWeeklyReminder() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["dcluter.weekly"])

        let content = UNMutableNotificationContent()
        content.title = "Your camera roll is filling up!"
        content.body = "Open DCluter to quickly swipe through and delete photos you don't need."
        content.sound = .default
        content.badge = 1

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: 7 * 24 * 60 * 60,
            repeats: true
        )
        let request = UNNotificationRequest(
            identifier: "dcluter.weekly",
            content: content,
            trigger: trigger
        )

        center.add(request) { error in
            if let error = error {
                print("Weekly notification error: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Cancel All

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    // MARK: - Check Status

    func checkAuthorizationStatus(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus == .authorized)
            }
        }
    }
}
