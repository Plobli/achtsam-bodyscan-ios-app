//
//  AudioPlayerManager.swift
//  Achtsam Body Scan
//
//  Created by Christopher on 13.12.25.
//

import Foundation
import AVFoundation
import Combine
import MediaPlayer

class AudioPlayerManager: NSObject, ObservableObject {
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var progress: Double = 0

    private var audioPlayer: AVAudioPlayer?
    private var timer: Timer?
    private var sessionDuration: Int
    private var sessionTitle: String = ""
    private var onCompletion: (() -> Void)?

    init(duration: SessionDuration) {
        self.sessionDuration = duration.rawValue
        self.sessionTitle = duration.title
        super.init()
        setupAudioSession()
        setupRemoteCommandCenter()
    }

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .default,
                options: [.mixWithOthers]
            )
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to set up audio session: \(error)")
        }
    }

    private func setupRemoteCommandCenter() {
        let commandCenter = MPRemoteCommandCenter.shared()

        // Play Command
        commandCenter.playCommand.isEnabled = true
        commandCenter.playCommand.addTarget { [weak self] _ in
            self?.play()
            return .success
        }

        // Pause Command
        commandCenter.pauseCommand.isEnabled = true
        commandCenter.pauseCommand.addTarget { [weak self] _ in
            self?.pause()
            return .success
        }

        // Skip Backward Command
        commandCenter.skipBackwardCommand.isEnabled = true
        commandCenter.skipBackwardCommand.preferredIntervals = [15]
        commandCenter.skipBackwardCommand.addTarget { [weak self] _ in
            self?.skipBackward()
            return .success
        }

        // Toggle Play/Pause Command
        commandCenter.togglePlayPauseCommand.isEnabled = true
        commandCenter.togglePlayPauseCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            if self.isPlaying {
                self.pause()
            } else {
                self.play()
            }
            return .success
        }
    }

    private func updateNowPlayingInfo() {
        var nowPlayingInfo = [String: Any]()
        nowPlayingInfo[MPMediaItemPropertyTitle] = "\(sessionDuration) Minuten Body Scan"
        nowPlayingInfo[MPMediaItemPropertyArtist] = "Achtsam Body Scan"
        nowPlayingInfo[MPMediaItemPropertyAlbumTitle] = sessionTitle
        nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = currentTime
        nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = duration
        nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = isPlaying ? 1.0 : 0.0

        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
    }

    func loadAudio(for duration: SessionDuration, completion: @escaping () -> Void) {
        self.onCompletion = completion

        guard let url = Bundle.main.url(forResource: duration.audioFileName.replacingOccurrences(of: ".m4a", with: ""), withExtension: "m4a") else {
            print("Audio file not found: \(duration.audioFileName)")
            createSilentAudio(duration: TimeInterval(duration.rawValue * 60))
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = self
            audioPlayer?.prepareToPlay()
            self.duration = audioPlayer?.duration ?? TimeInterval(duration.rawValue * 60)
        } catch {
            print("Failed to load audio: \(error)")
            createSilentAudio(duration: TimeInterval(duration.rawValue * 60))
        }
    }

    private func createSilentAudio(duration: TimeInterval) {
        self.duration = duration
    }

    func play() {
        audioPlayer?.play()
        isPlaying = true
        startTimer()
        updateNowPlayingInfo()
    }

    func pause() {
        audioPlayer?.pause()
        isPlaying = false
        stopTimer()
        updateNowPlayingInfo()
    }

    func stop() {
        audioPlayer?.stop()
        audioPlayer?.currentTime = 0
        isPlaying = false
        currentTime = 0
        progress = 0
        stopTimer()
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    func skipBackward() {
        if let player = audioPlayer {
            let newTime = max(player.currentTime - 15, 0)
            player.currentTime = newTime
            currentTime = newTime
        } else {
            currentTime = max(currentTime - 15, 0)
        }
        updateProgress()
        updateNowPlayingInfo()
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateProgress()
            self?.updateNowPlayingInfo()
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func updateProgress() {
        guard let player = audioPlayer else {
            currentTime += 1.0
            if currentTime >= duration {
                currentTime = duration
                sessionCompleted()
            }
            progress = duration > 0 ? currentTime / duration : 0
            return
        }

        currentTime = player.currentTime
        progress = duration > 0 ? currentTime / duration : 0
    }

    private func sessionCompleted() {
        isPlaying = false
        stopTimer()
        onCompletion?()
    }

    func cleanup() {
        stop()
        audioPlayer = nil
    }
}

extension AudioPlayerManager: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if flag {
            sessionCompleted()
        }
    }
}
