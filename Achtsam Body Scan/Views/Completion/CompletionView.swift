//
//  CompletionView.swift
//  Achtsam Body Scan
//
//  Created by Christopher on 13.12.25.
//

import SwiftUI

struct CompletionView: View {
    let duration: SessionDuration
    let streak: Int
    @Environment(\.dismiss) var dismiss
    @State private var selectedMood: String? = nil

    private let moods = [
        ("😌", "Entspannt"),
        ("😊", "Glücklich"),
        ("🙂", "Zufrieden"),
        ("😐", "Neutral"),
        ("😔", "Müde")
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.backgroundCream, Color.backgroundLight],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 30) {
                Spacer()

                successIcon

                VStack(spacing: 12) {
                    Text("Geschafft!")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.textDark)

                    Text("\(duration.rawValue) Minuten Body Scan abgeschlossen")
                        .font(.system(size: 17))
                        .foregroundColor(.textLight)
                        .multilineTextAlignment(.center)
                }

                if streak > 0 {
                    streakBadge
                }

                moodSelector

                Spacer()

                finishButton
            }
            .padding(.horizontal, 40)
            .padding(.vertical, 40)
        }
    }

    private var successIcon: some View {
        ZStack {
            Circle()
                .fill(Color.highlightGreen)
                .frame(width: 120, height: 120)

            Image(systemName: "checkmark")
                .font(.system(size: 60, weight: .bold))
                .foregroundColor(.primaryGreen)
        }
    }

    private var streakBadge: some View {
        VStack(spacing: 8) {
            Text("🔥")
                .font(.system(size: 40))

            Text("\(streak) Tage in Folge")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.textDark)
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 30)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
    }

    private var moodSelector: some View {
        VStack(spacing: 16) {
            Text("Wie fühlst du dich jetzt?")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.textLight)

            HStack(spacing: 12) {
                ForEach(moods, id: \.0) { mood in
                    Button {
                        selectedMood = mood.0
                    } label: {
                        VStack(spacing: 6) {
                            Text(mood.0)
                                .font(.system(size: 32))

                            Text(mood.1)
                                .font(.system(size: 11))
                                .foregroundColor(selectedMood == mood.0 ? .primaryGreen : .textLight)
                        }
                        .frame(width: 60, height: 70)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selectedMood == mood.0 ? Color.highlightGreen : Color.white)
                                .shadow(color: .black.opacity(selectedMood == mood.0 ? 0.1 : 0.05), radius: 4, x: 0, y: 2)
                        )
                    }
                }
            }
        }
        .padding(.top, 10)
    }

    private var finishButton: some View {
        Button {
            dismiss()
        } label: {
            Text("Fertig")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.primaryGreen)
                .cornerRadius(16)
                .shadow(color: Color.primaryGreen.opacity(0.3), radius: 12, x: 0, y: 6)
        }
    }
}

#Preview {
    CompletionView(duration: .medium, streak: 5)
}
