//
//  HapticManager.swift
//  Achtsam Body Scan
//
//  Verwaltet haptisches Feedback für verschiedene Interaktionen
//

import Foundation
import UIKit
import Combine

class HapticManager: ObservableObject {
    static let shared = HapticManager()

    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactMedium = UIImpactFeedbackGenerator(style: .medium)
    private let impactHeavy = UIImpactFeedbackGenerator(style: .heavy)
    private let notificationGenerator = UINotificationFeedbackGenerator()
    private let selectionGenerator = UISelectionFeedbackGenerator()

    private var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: "hapticFeedbackEnabled")
    }

    private init() {
        // Prepare generators for reduced latency
        impactLight.prepare()
        impactMedium.prepare()
        impactHeavy.prepare()
        notificationGenerator.prepare()
        selectionGenerator.prepare()
    }

    // MARK: - Public Methods

    /// Leichtes Feedback für Button-Taps
    func playButtonTap() {
        guard isEnabled else { return }
        impactLight.impactOccurred()
        impactLight.prepare()
    }

    /// Mittleres Feedback für wichtige Aktionen (Play/Pause)
    func playMediumImpact() {
        guard isEnabled else { return }
        impactMedium.impactOccurred()
        impactMedium.prepare()
    }

    /// Starkes Feedback für Session-Start
    func playHeavyImpact() {
        guard isEnabled else { return }
        impactHeavy.impactOccurred()
        impactHeavy.prepare()
    }

    /// Erfolgs-Feedback für abgeschlossene Sessions
    func playSuccess() {
        guard isEnabled else { return }
        notificationGenerator.notificationOccurred(.success)
        notificationGenerator.prepare()
    }

    /// Warnungs-Feedback
    func playWarning() {
        guard isEnabled else { return }
        notificationGenerator.notificationOccurred(.warning)
        notificationGenerator.prepare()
    }

    /// Fehler-Feedback
    func playError() {
        guard isEnabled else { return }
        notificationGenerator.notificationOccurred(.error)
        notificationGenerator.prepare()
    }

    /// Auswahl-Feedback für Navigation
    func playSelection() {
        guard isEnabled else { return }
        selectionGenerator.selectionChanged()
        selectionGenerator.prepare()
    }
}
