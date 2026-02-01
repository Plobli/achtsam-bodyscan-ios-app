//
//  HomeView.swift
//  Achtsam Body Scan
//
//  Created by Christopher on 13.12.25.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var sessionManager = SessionManager()
    @State private var showSettings = false
    @State private var selectedDuration: SessionDuration?

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.backgroundCream, Color.backgroundLight],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        headerView

                        StatisticsCard(
                            sessions7Days: sessionManager.getSessionCount(forLastDays: 7),
                            sessions15Days: sessionManager.getSessionCount(forLastDays: 15),
                            sessions30Days: sessionManager.getSessionCount(forLastDays: 30)
                        )
                        .padding(.horizontal, 20)

                        sessionsListView
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.primaryGreen)
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
    }

    private var headerView: some View {
        VStack(spacing: 8) {
            Text("Achtsam Body Scan")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.textDark)

            Text("Achtsame Entspannung")
                .font(.system(size: 16))
                .foregroundColor(.textLight)
        }
        .padding(.horizontal, 20)
    }

    private var sessionsListView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Wähle deine Session")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.textDark)
                .padding(.horizontal, 20)

            VStack(spacing: 12) {
                ForEach(SessionDuration.allCases, id: \.rawValue) { duration in
                    NavigationLink(value: duration) {
                        SessionCard(duration: duration)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 20)
            .navigationDestination(for: SessionDuration.self) { duration in
                PlayerView(duration: duration)
            }
        }
    }

}

#Preview {
    HomeView()
}
