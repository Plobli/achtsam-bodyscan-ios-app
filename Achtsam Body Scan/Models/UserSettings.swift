//
//  UserSettings.swift
//  Achtsam Body Scan
//
//  Created by Christopher on 13.12.25.
//

import Foundation
import Combine

class UserSettings: ObservableObject {
    @Published var notificationsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(notificationsEnabled, forKey: "notificationsEnabled")
        }
    }

    @Published var notificationTime: Date {
        didSet {
            UserDefaults.standard.set(notificationTime, forKey: "notificationTime")
        }
    }

    @Published var healthKitEnabled: Bool {
        didSet {
            UserDefaults.standard.set(healthKitEnabled, forKey: "healthKitEnabled")
        }
    }

    @Published var hapticFeedbackEnabled: Bool {
        didSet {
            UserDefaults.standard.set(hapticFeedbackEnabled, forKey: "hapticFeedbackEnabled")
        }
    }

    init() {
        self.notificationsEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
        self.notificationTime = UserDefaults.standard.object(forKey: "notificationTime") as? Date ?? Calendar.current.date(bySettingHour: 19, minute: 0, second: 0, of: Date()) ?? Date()
        self.healthKitEnabled = UserDefaults.standard.bool(forKey: "healthKitEnabled")
        self.hapticFeedbackEnabled = UserDefaults.standard.bool(forKey: "hapticFeedbackEnabled")
    }
}
