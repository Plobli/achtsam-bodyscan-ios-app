//
//  SettingsView.swift
//  Achtsam Body Scan
//
//  Created by Christopher on 13.12.25.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var settings = UserSettings()
    @State private var showTimePickerSheet = false

    private let notificationManager = NotificationManager.shared
    private let healthKitManager = HealthKitManager.shared

    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundLight
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 30) {
                        notificationSection
                        healthSection
                        generalSection
                        versionInfo
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 30)
                }
            }
            .navigationTitle("Einstellungen")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Text("Fertig")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primaryGreen)
                    }
                }
            }
            .sheet(isPresented: $showTimePickerSheet) {
                TimePickerSheet(selectedTime: $settings.notificationTime)
            }
            .onChange(of: settings.notificationTime) { _, newTime in
                if settings.notificationsEnabled {
                    notificationManager.scheduleDailyNotification(at: newTime)
                }
            }
        }
    }

    private var notificationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("ERINNERUNGEN")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.textLight)
                .padding(.horizontal, 4)

            VStack(spacing: 0) {
                SettingsToggleRow(
                    title: "Tägliche Erinnerung",
                    icon: "bell.fill",
                    isOn: $settings.notificationsEnabled
                )
                .onChange(of: settings.notificationsEnabled) { _, newValue in
                    handleNotificationToggle(newValue)
                }

                Divider()
                    .padding(.leading, 48)

                Button {
                    showTimePickerSheet = true
                } label: {
                    HStack(spacing: 16) {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.primaryGreen)
                            .frame(width: 24)

                        Text("Uhrzeit")
                            .font(.system(size: 16))
                            .foregroundColor(.textDark)

                        Spacer()

                        Text(formatTime(settings.notificationTime))
                            .font(.system(size: 15))
                            .foregroundColor(.textLight)

                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.textLight)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(Color.white)
                }
                .disabled(!settings.notificationsEnabled)
                .opacity(settings.notificationsEnabled ? 1.0 : 0.5)
            }
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        }
    }

    private var healthSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("APPLE HEALTH")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.textLight)
                .padding(.horizontal, 4)

            VStack(spacing: 0) {
                SettingsToggleRow(
                    title: "Health Integration",
                    icon: "heart.fill",
                    isOn: $settings.healthKitEnabled
                )
                .onChange(of: settings.healthKitEnabled) { _, newValue in
                    handleHealthKitToggle(newValue)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Sessions als Achtsamkeit speichern")
                        .font(.system(size: 13))
                        .foregroundColor(.textLight)
                        .padding(.horizontal, 48)
                        .padding(.top, 4)
                        .padding(.bottom, 12)
                }
            }
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        }
    }

    private var generalSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("ALLGEMEIN")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.textLight)
                .padding(.horizontal, 4)

            VStack(spacing: 0) {
                SettingsToggleRow(
                    title: "Haptisches Feedback",
                    icon: "wave.3.right",
                    isOn: $settings.hapticFeedbackEnabled
                )

                Divider()
                    .padding(.leading, 48)

                NavigationLink {
                    AboutView()
                } label: {
                    HStack(spacing: 16) {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.primaryGreen)
                            .frame(width: 24)

                        Text("Über diese App")
                            .font(.system(size: 16))
                            .foregroundColor(.textDark)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.textLight)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
            }
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        }
    }

    private var versionInfo: some View {
        Text("Version 1.0.0")
            .font(.system(size: 14))
            .foregroundColor(.textLight)
            .frame(maxWidth: .infinity)
            .padding(.top, 20)
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func handleNotificationToggle(_ enabled: Bool) {
        if enabled {
            notificationManager.requestPermission { granted in
                if granted {
                    notificationManager.scheduleDailyNotification(at: settings.notificationTime)
                } else {
                    settings.notificationsEnabled = false
                }
            }
        } else {
            notificationManager.cancelAllNotifications()
        }
    }

    private func handleHealthKitToggle(_ enabled: Bool) {
        if enabled {
            healthKitManager.requestPermission { granted in
                if !granted {
                    settings.healthKitEnabled = false
                }
            }
        }
    }
}

struct SettingsToggleRow: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.primaryGreen)
                .frame(width: 24)

            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.textDark)

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(.primaryGreen)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

struct TimePickerSheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var selectedTime: Date

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                DatePicker(
                    "",
                    selection: $selectedTime,
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.wheel)
                .labelsHidden()
                .padding()

                Spacer()
            }
            .navigationTitle("Uhrzeit wählen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fertig") {
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primaryGreen)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct AboutView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            Color.backgroundLight
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.primaryGreen)
                        .padding(.top, 40)

                    VStack(spacing: 8) {
                        Text("Achtsam Body Scan")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.textDark)

                        Text("Version 1.0.0")
                            .font(.system(size: 15))
                            .foregroundColor(.textLight)
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        Text("Über die App")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.textDark)

                        Text("Achtsam Body Scan ist deine Begleiterin für geführte Body-Scan-Meditationen. Finde Ruhe und Entspannung durch achtsame Körperwahrnehmung.")
                            .font(.system(size: 15))
                            .foregroundColor(.textLight)
                            .lineSpacing(4)

                        Text("Features")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.textDark)
                            .padding(.top, 8)

                        VStack(alignment: .leading, spacing: 12) {
                            FeatureRow(icon: "timer", text: "4 verschiedene Session-Längen")
                            FeatureRow(icon: "chart.bar.fill", text: "Detaillierte Statistiken")
                            FeatureRow(icon: "heart.fill", text: "Apple Health Integration")
                            FeatureRow(icon: "bell.fill", text: "Tägliche Erinnerungen")
                        }
                    }
                    .padding(20)
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("Über")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(.primaryGreen)
                .frame(width: 20)

            Text(text)
                .font(.system(size: 15))
                .foregroundColor(.textDark)
        }
    }
}

#Preview {
    SettingsView()
}
