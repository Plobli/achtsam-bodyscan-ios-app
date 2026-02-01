//
//  PlayerView.swift
//  Achtsam Body Scan
//
//  Created by Christopher on 13.12.25.
//

import SwiftUI

struct PlayerView: View {
    let duration: SessionDuration
    @Environment(\.dismiss) var dismiss
    @StateObject private var audioPlayer: AudioPlayerManager
    @StateObject private var sessionManager = SessionManager()
    @StateObject private var settings = UserSettings()
    @State private var showCompletion = false
    @State private var sessionStartTime = Date()

    private let healthKitManager = HealthKitManager.shared
    private let hapticManager = HapticManager.shared

    init(duration: SessionDuration) {
        self.duration = duration
        _audioPlayer = StateObject(wrappedValue: AudioPlayerManager(duration: duration))
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.backgroundCream, Color.backgroundLight],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                titleSection

                progressCircle

                timerDisplay

                Spacer()

                controlButtons

                Spacer()
            }
            .padding(.horizontal, 30)
            .padding(.vertical, 20)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    hapticManager.playButtonTap()
                    audioPlayer.stop()
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.textDark)
                }
            }
        }
        .onAppear {
            sessionStartTime = Date()
            audioPlayer.loadAudio(for: duration) {
                completeSession()
            }
            hapticManager.playHeavyImpact()
            audioPlayer.play()
        }
        .onDisappear {
            audioPlayer.cleanup()
        }
        .fullScreenCover(isPresented: $showCompletion) {
            CompletionView(duration: duration, streak: sessionManager.getCurrentStreak())
        }
    }

    private var titleSection: some View {
        VStack(spacing: 8) {
            Text("\(duration.rawValue) Minuten Body Scan")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.textDark)

            Text(duration.title)
                .font(.system(size: 16))
                .foregroundColor(.textLight)
        }
    }

    private var progressCircle: some View {
        ZStack {
            Circle()
                .stroke(Color.highlightGreen, lineWidth: 12)
                .frame(width: 220, height: 220)

            Circle()
                .trim(from: 0, to: audioPlayer.progress)
                .stroke(
                    Color.primaryGreen,
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .frame(width: 220, height: 220)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.1), value: audioPlayer.progress)

            VStack(spacing: 8) {
                Text("\(Int(audioPlayer.progress * 100))%")
                    .font(.system(size: 42, weight: .bold))
                    .foregroundColor(.primaryGreen)

                Text("Fortschritt")
                    .font(.system(size: 14))
                    .foregroundColor(.textLight)
            }
        }
    }

    private var timerDisplay: some View {
        HStack(spacing: 4) {
            Text(formatTime(audioPlayer.currentTime))
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.textDark)

            Text("von")
                .font(.system(size: 14))
                .foregroundColor(.textLight)

            Text(formatTime(audioPlayer.duration))
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.textDark)
        }
    }

    private var controlButtons: some View {
        HStack(spacing: 40) {
            Button {
                hapticManager.playButtonTap()
                audioPlayer.skipBackward()
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 60, height: 60)
                        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)

                    Image(systemName: "gobackward.15")
                        .font(.system(size: 24))
                        .foregroundColor(.textDark)
                }
            }

            Button {
                hapticManager.playMediumImpact()
                if audioPlayer.isPlaying {
                    audioPlayer.pause()
                } else {
                    audioPlayer.play()
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.primaryGreen)
                        .frame(width: 80, height: 80)
                        .shadow(color: Color.primaryGreen.opacity(0.3), radius: 12, x: 0, y: 6)

                    Image(systemName: audioPlayer.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                        .offset(x: audioPlayer.isPlaying ? 0 : 3)
                }
            }

            Button {
                hapticManager.playButtonTap()
                audioPlayer.stop()
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 60, height: 60)
                        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)

                    Image(systemName: "stop.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.accentRose)
                }
            }
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private func completeSession() {
        let session = ScanSession(
            duration: duration.rawValue,
            completed: true
        )
        sessionManager.addSession(session)

        if settings.healthKitEnabled {
            let sessionDuration = TimeInterval(duration.rawValue * 60)
            healthKitManager.saveMindfulSession(
                startDate: sessionStartTime,
                duration: sessionDuration
            ) { success in
                if success {
                    print("Session saved to HealthKit")
                }
            }
        }

        hapticManager.playSuccess()
        showCompletion = true
    }
}

#Preview {
    NavigationStack {
        PlayerView(duration: .medium)
    }
}
