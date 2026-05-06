// Project: RodriguezMartin-ProjectPart2
// EID: mgr2696
// Course: CS329E

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        Group {
            if authViewModel.isSignedIn {
                LibraryView()
            } else {
                AuthView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authViewModel.isSignedIn)
    }
}
