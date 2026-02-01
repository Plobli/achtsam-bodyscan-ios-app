//
//  ScanSession.swift
//  Achtsam Body Scan
//
//  Created by Christopher on 13.12.25.
//

import Foundation

struct ScanSession: Codable, Identifiable {
    let id: UUID
    let date: Date
    let duration: Int
    let completed: Bool
    let mood: String?

    init(id: UUID = UUID(), date: Date = Date(), duration: Int, completed: Bool = false, mood: String? = nil) {
        self.id = id
        self.date = date
        self.duration = duration
        self.completed = completed
        self.mood = mood
    }
}

enum SessionDuration: Int, CaseIterable, Hashable {
    case short = 5
    case medium = 10
    case deep = 15
    case extended = 20

    var title: String {
        switch self {
        case .short: return "Kurzer Check-in"
        case .medium: return "Mittlere Session"
        case .deep: return "Tiefe Entspannung"
        case .extended: return "Ausführliche Reise"
        }
    }

    var audioFileName: String {
        return "\(rawValue)min_bodyscan.m4a"
    }
}
