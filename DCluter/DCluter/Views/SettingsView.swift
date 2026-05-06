// Project: RodriguezMartin-ProjectPart2
// EID: mgr2696
// Course: CS329E

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    // MARK: - AppStorage (persistent settings)
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("notificationFrequency") private var notificationFrequency = "monthly"

    @State private var showSignOutAlert = false
    @State private var notificationStatus = false

    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            DCluterTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    // Appearance section
                    SettingsSection(title: "Appearance") {
                        SettingsToggleRow(
                            icon: "moon.fill",
                            iconColor: .indigo,
                            title: "Dark Mode",
                            subtitle: "Switch between light and dark appearance",
                            isOn: $isDarkMode
                        )
                    }

                    // Notifications section
                    SettingsSection(title: "Notifications") {
                        SettingsToggleRow(
                            icon: "bell.fill",
                            iconColor: DCluterTheme.accent,
                            title: "Cleaning Reminders",
                            subtitle: "Get reminded to clean your camera roll",
                            isOn: $notificationsEnabled
                        )
                        .onChange(of: notificationsEnabled) { enabled in
                            if enabled {
                                NotificationManager.shared.requestAuthorization()
                                scheduleNotification()
                            } else {
                                NotificationManager.shared.cancelAllNotifications()
                            }
                        }

                        if notificationsEnabled {
                            Divider().padding(.horizontal, 16)

                            VStack(alignment: .leading, spacing: 10) {
                                Text("Reminder Frequency")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundColor(DCluterTheme.primary)

                                Picker("Frequency", selection: $notificationFrequency) {
                                    Text("Weekly").tag("weekly")
                                    Text("Monthly (1st)").tag("monthly")
                                }
                                .pickerStyle(SegmentedPickerStyle())
                                .onChange(of: notificationFrequency) { _ in
                                    scheduleNotification()
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                        }
                    }

                    // Stats section
                    SettingsSection(title: "Your Stats") {
                        let totalDeleted = UserDefaults.standard.integer(forKey: "totalDeleted")
                        let totalBytes = UserDefaults.standard.double(forKey: "totalBytes")
                        let totalMB = totalBytes / 1_000_000

                        HStack {
                            StatCell(label: "Total Deleted", value: "\(totalDeleted)", icon: "trash.fill", color: DCluterTheme.deleteRed)
                            Divider().frame(height: 40)
                            StatCell(label: "Space Saved", value: String(format: "%.1f MB", totalMB), icon: "internaldrive.fill", color: DCluterTheme.keepBlue)
                        }
                        .padding(.vertical, 8)

                        Divider().padding(.horizontal, 16)

                        Button {
                            UserDefaults.standard.removeObject(forKey: "totalDeleted")
                            UserDefaults.standard.removeObject(forKey: "totalBytes")
                        } label: {
                            HStack {
                                Image(systemName: "arrow.counterclockwise")
                                Text("Reset Stats")
                            }
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(DCluterTheme.secondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)
                    }

                    // Account section
                    SettingsSection(title: "Account") {
                        Button {
                            showSignOutAlert = true
                        } label: {
                            HStack {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                    .font(.system(size: 16))
                                    .foregroundColor(DCluterTheme.deleteRed)
                                Text("Sign Out")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(DCluterTheme.deleteRed)
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                        }
                    }

                    // App info
                    VStack(spacing: 4) {
                        Text("DCluter")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(DCluterTheme.secondary)
                        Text("Version 1.0  •  CS 329E Final Project")
                            .font(.system(size: 11, design: .rounded))
                            .foregroundColor(DCluterTheme.secondary.opacity(0.6))
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
                .padding(.top, 20)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Sign Out", isPresented: $showSignOutAlert) {
            Button("Sign Out", role: .destructive) {
                authViewModel.signOut()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to sign out?")
        }
        .onAppear {
            NotificationManager.shared.checkAuthorizationStatus { granted in
                notificationStatus = granted
            }
        }
    }

    private func scheduleNotification() {
        if notificationFrequency == "weekly" {
            NotificationManager.shared.scheduleWeeklyReminder()
        } else {
            NotificationManager.shared.scheduleMonthlyReminder()
        }
    }
}

// MARK: - Settings Section

struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundColor(DCluterTheme.secondary)
                .padding(.horizontal, 24)
                .padding(.bottom, 6)

            VStack(spacing: 0) {
                content
            }
            .background(DCluterTheme.cardBg)
            .cornerRadius(14)
            .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Settings Toggle Row

struct SettingsToggleRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(iconColor)
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(DCluterTheme.primary)
                Text(subtitle)
                    .font(.system(size: 12, design: .rounded))
                    .foregroundColor(DCluterTheme.secondary)
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .tint(DCluterTheme.accent)
                .labelsHidden()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Stat Cell

struct StatCell: View {
    let label: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 18, weight: .black, design: .rounded))
                .foregroundColor(DCluterTheme.primary)
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(DCluterTheme.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
    }
}
