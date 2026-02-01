//
//  Color+Extension.swift
//  Achtsam Body Scan
//
//  Created by Christopher on 13.12.25.
//

import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    static let primaryGreen = Color(hex: "#8BA888")
    static let accentRose = Color(hex: "#D4A5A5")
    static let backgroundCream = Color(hex: "#FAF8F5")
    static let backgroundLight = Color(hex: "#F0EDE8")
    static let textDark = Color(hex: "#2C3E50")
    static let textLight = Color(hex: "#7F8C8D")
    static let highlightGreen = Color(hex: "#E8F4E8")
}
