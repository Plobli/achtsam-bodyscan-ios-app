//
//  NotificationManager.swift
//  Achtsam Body Scan
//
//  Created by Christopher on 13.12.25.
//

import Foundation
import UserNotifications
import Combine

class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    private init() {}

    func requestPermission(completion: @escaping (Bool) -> Void) {
        print("🔔 Requesting notification permission...")
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("❌ Notification permission error: \(error)")
                } else {
                    print("✅ Notification permission granted: \(granted)")
                }
                completion(granted)
            }
        }
    }

    func scheduleDailyNotification(at time: Date) {
        print("🔔 Scheduling daily notification for: \(time)")
        cancelAllNotifications()

        let content = UNMutableNotificationContent()
        content.title = "Zeit für Achtsamkeit"
        content.body = "Nimm dir einen Moment für deinen Body Scan 🧘‍♀️"
        content.sound = .default

        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: time)
        print("🔔 Components: hour=\(components.hour ?? 0), minute=\(components.minute ?? 0)")

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "dailyBodyScan", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Failed to schedule notification: \(error)")
            } else {
                print("✅ Benachrichtigung geplant für \(components.hour ?? 0):\(String(format: "%02d", components.minute ?? 0)) Uhr")

                // Verify the notification was scheduled
                UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
                    print("📋 Pending notifications: \(requests.count)")
                    for request in requests {
                        print("  - \(request.identifier): \(request.trigger.debugDescription)")
                    }
                }
            }
        }
    }

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    func checkPermissionStatus(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus == .authorized)
            }
        }
    }
}
