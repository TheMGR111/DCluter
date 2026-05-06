// Project: RodriguezMartin-ProjectPart2
// EID: mgr2696
// Course: CS329E

import SwiftUI
import FirebaseCore
import UserNotifications

@main
struct DCluterApp: App {
    @AppStorage("isDarkMode") private var isDarkMode = false
    @StateObject private var authViewModel = AuthViewModel()

    init() {
        FirebaseApp.configure()
        NotificationManager.shared.requestAuthorization()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                .preferredColorScheme(isDarkMode ? .dark : .light)
        }
    }
}
