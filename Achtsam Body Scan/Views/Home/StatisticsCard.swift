//
//  StatisticsCard.swift
//  Achtsam Body Scan
//
//  Created by Christopher on 13.12.25.
//

import SwiftUI

struct StatisticsCard: View {
    let sessions7Days: Int
    let sessions15Days: Int
    let sessions30Days: Int

    var body: some View {
        VStack(spacing: 16) {
            Text("Deine Statistik")
                .font(.headline)
                .foregroundColor(Color.textDark)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 12) {
                StatItem(value: sessions7Days, label: "7 Tage")
                StatItem(value: sessions15Days, label: "15 Tage")
                StatItem(value: sessions30Days, label: "30 Tage")
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [.white, Color.backgroundCream],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
    }
}

struct StatItem: View {
    let value: Int
    let label: String

    var body: some View {
        VStack(spacing: 8) {
            Text("\(value)")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color.primaryGreen)

            Text(label)
                .font(.system(size: 13))
                .foregroundColor(Color.textLight)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.highlightGreen)
        .cornerRadius(12)
    }
}

#Preview {
    StatisticsCard(sessions7Days: 5, sessions15Days: 12, sessions30Days: 24)
        .padding()
}
