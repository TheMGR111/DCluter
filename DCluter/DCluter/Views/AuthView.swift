// Project: RodriguezMartin-ProjectPart2
// EID: mgr2696
// Course: CS329E

import SwiftUI
import UIKit

struct AuthView: View {
    @State private var showRegister = false

    var body: some View {
        ZStack {
            DCluterTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Brand header
                VStack(spacing: 8) {
                    Image(systemName: "rectangle.3.offgrid.fill")
                        .font(.system(size: 52, weight: .black))
                        .foregroundColor(DCluterTheme.accent)

                    Text("DCluter")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundColor(DCluterTheme.primary)

                    Text("Clean your camera roll")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(DCluterTheme.secondary)
                }
                .padding(.top, 80)
                .padding(.bottom, 48)

                // Auth form
                if showRegister {
                    RegisterView(showRegister: $showRegister)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .leading)
                        ))
                } else {
                    LoginView(showRegister: $showRegister)
                        .transition(.asymmetric(
                            insertion: .move(edge: .leading),
                            removal: .move(edge: .trailing)
                        ))
                }

                Spacer()
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: showRegister)
    }
}

// MARK: - Design System
// Colors use UIColor's adaptive trait API so they automatically respond to
// the .preferredColorScheme modifier applied at the root (dark mode toggle).
enum DCluterTheme {
    static let accent = Color(red: 0.87, green: 0.19, blue: 0.19)       // DCluter Red (same both modes)

    static let primary = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(white: 0.93, alpha: 1)
            : UIColor(red: 0.13, green: 0.13, blue: 0.15, alpha: 1)
    })

    static let secondary = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(white: 0.60, alpha: 1)
            : UIColor(red: 0.55, green: 0.55, blue: 0.60, alpha: 1)
    })

    static let background = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.09, green: 0.09, blue: 0.11, alpha: 1)
            : UIColor(red: 0.97, green: 0.97, blue: 0.98, alpha: 1)
    })

    static let cardBg = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.17, green: 0.17, blue: 0.20, alpha: 1)
            : UIColor.white
    })

    static let deleteRed = Color(red: 1.0, green: 0.23, blue: 0.19)
    static let keepBlue = Color(red: 0.0, green: 0.48, blue: 1.0)
    static let successGreen = Color(red: 0.20, green: 0.78, blue: 0.35)
}
