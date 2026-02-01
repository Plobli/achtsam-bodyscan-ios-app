//
//  SessionManager.swift
//  Achtsam Body Scan
//
//  Created by Christopher on 13.12.25.
//

import Foundation
import Combine

class SessionManager: ObservableObject {
    @Published var sessions: [ScanSession] = []

    private let userDefaults = UserDefaults.standard
    private let sessionsKey = "bodyScanSessions"

    init() {
        loadSessions()
    }

    func loadSessions() {
        if let data = userDefaults.data(forKey: sessionsKey),
           let decoded = try? JSONDecoder().decode([ScanSession].self, from: data) {
            sessions = decoded
        }
    }

    func saveSessions() {
        if let encoded = try? JSONEncoder().encode(sessions) {
            userDefaults.set(encoded, forKey: sessionsKey)
        }
    }

    func addSession(_ session: ScanSession) {
        guard session.completed else { return }
        sessions.append(session)
        saveSessions()
    }

    func getSessionCount(forLastDays days: Int) -> Int {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()

        return sessions.filter { session in
            session.completed && session.date >= startDate
        }.count
    }

    func getCurrentStreak() -> Int {
        guard !sessions.isEmpty else { return 0 }

        let calendar = Calendar.current
        let completedSessions = sessions.filter { $0.completed }.sorted { $0.date > $1.date }

        guard !completedSessions.isEmpty else { return 0 }

        var streak = 0
        var currentDate = calendar.startOfDay(for: Date())

        let sessionDates = Set(completedSessions.map { calendar.startOfDay(for: $0.date) })

        while sessionDates.contains(currentDate) {
            streak += 1
            currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
        }

        return streak
    }
}
