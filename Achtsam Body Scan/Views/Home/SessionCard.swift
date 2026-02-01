//
//  SessionCard.swift
//  Achtsam Body Scan
//
//  Created by Christopher on 13.12.25.
//

import SwiftUI

struct SessionCard: View {
    let duration: SessionDuration

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.highlightGreen)
                    .frame(width: 56, height: 56)

                VStack(spacing: 2) {
                    Text("\(duration.rawValue)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color.primaryGreen)

                    Text("Min")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color.primaryGreen)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("\(duration.rawValue) Minuten")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color.textDark)

                Text(duration.title)
                    .font(.system(size: 14))
                    .foregroundColor(Color.textLight)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.accentRose)
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [.white, Color.backgroundCream],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    VStack(spacing: 12) {
        SessionCard(duration: .short)
        SessionCard(duration: .medium)
        SessionCard(duration: .deep)
        SessionCard(duration: .extended)
    }
    .padding()
    .background(Color.backgroundLight)
}
