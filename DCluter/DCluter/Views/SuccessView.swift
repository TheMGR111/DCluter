// Project: RodriguezMartin-ProjectPart2
// EID: mgr2696
// Course: CS329E

import SwiftUI

struct SuccessView: View {
    let sessionDeleted: Int
    let sessionBytes: Int64
    let monthTitle: String

    @Environment(\.dismiss) var dismiss

    private var sessionMB: Double { Double(sessionBytes) / 1_000_000 }
    private var totalDeleted: Int { UserDefaults.standard.integer(forKey: "totalDeleted") }
    private var totalMB: Double { UserDefaults.standard.double(forKey: "totalBytes") / 1_000_000 }

    @State private var animateIn = false
    @State private var confettiOpacity: Double = 0

    var body: some View {
        ZStack {
            DCluterTheme.background.ignoresSafeArea()

            // Confetti-style background decoration
            confettiBackground

            ScrollView {
                VStack(spacing: 32) {
                    Spacer().frame(height: 40)

                    // Success icon
                    ZStack {
                        Circle()
                            .fill(DCluterTheme.successGreen.opacity(0.15))
                            .frame(width: 110, height: 110)
                        Circle()
                            .fill(DCluterTheme.successGreen.opacity(0.25))
                            .frame(width: 80, height: 80)
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 52))
                            .foregroundColor(DCluterTheme.successGreen)
                    }
                    .scaleEffect(animateIn ? 1.0 : 0.4)
                    .opacity(animateIn ? 1.0 : 0)

                    // Title
                    VStack(spacing: 8) {
                        Text("Congrats!")
                            .font(.system(size: 40, weight: .black, design: .rounded))
                            .foregroundColor(DCluterTheme.primary)

                        Text("\(monthTitle) is cleaned up")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(DCluterTheme.secondary)
                    }
                    .offset(y: animateIn ? 0 : 30)
                    .opacity(animateIn ? 1 : 0)

                    // Session stats card
                    VStack(spacing: 0) {
                        Text("This Session")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundColor(DCluterTheme.secondary)
                            .padding(.top, 16)

                        HStack(spacing: 0) {
                            SessionStat(
                                value: "\(sessionDeleted)",
                                label: "items deleted",
                                icon: "trash.fill",
                                color: DCluterTheme.deleteRed
                            )
                            Divider().frame(height: 50)
                            SessionStat(
                                value: String(format: "%.1f", sessionMB),
                                label: "MB saved",
                                icon: "internaldrive.fill",
                                color: DCluterTheme.keepBlue
                            )
                        }
                        .padding(.vertical, 20)
                    }
                    .background(DCluterTheme.cardBg)
                    .cornerRadius(18)
                    .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
                    .padding(.horizontal, 24)
                    .scaleEffect(animateIn ? 1.0 : 0.9)
                    .opacity(animateIn ? 1 : 0)

                    // All-time stats card
                    VStack(spacing: 12) {
                        Text("All-Time with DCluter")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(DCluterTheme.secondary)

                        HStack(spacing: 20) {
                            AllTimeStat(
                                value: "\(totalDeleted)",
                                label: "total items deleted"
                            )
                            AllTimeStat(
                                value: String(format: "%.1f MB", totalMB),
                                label: "total space saved"
                            )
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(DCluterTheme.accent.opacity(0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(DCluterTheme.accent.opacity(0.2), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal, 24)
                    .opacity(animateIn ? 1 : 0)
                    .offset(y: animateIn ? 0 : 20)

                    if sessionDeleted == 0 {
                        Text("You kept everything — no worries!")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundColor(DCluterTheme.secondary)
                            .italic()
                            .multilineTextAlignment(.center)
                    } else {
                        Text("Enjoy :)")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(DCluterTheme.secondary)
                    }

                    // Return Home
                    Button {
                        dismiss()
                        dismiss() // dismiss twice to go back to Library
                    } label: {
                        HStack {
                            Image(systemName: "house.fill")
                            Text("Return Home")
                                .font(.system(size: 17, weight: .bold, design: .rounded))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(DCluterTheme.accent)
                        .foregroundColor(.white)
                        .cornerRadius(14)
                    }
                    .padding(.horizontal, 24)
                    .opacity(animateIn ? 1 : 0)

                    Spacer().frame(height: 32)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
                animateIn = true
            }
            withAnimation(.easeIn(duration: 0.3).delay(0.4)) {
                confettiOpacity = 1
            }
        }
    }

    // MARK: - Confetti Background

    private var confettiBackground: some View {
        ZStack {
            ForEach(0..<12, id: \.self) { i in
                Circle()
                    .fill(confettiColor(i))
                    .frame(width: CGFloat.random(in: 6...14))
                    .position(
                        x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                        y: CGFloat.random(in: 0...300)
                    )
                    .opacity(confettiOpacity * Double.random(in: 0.3...0.8))
            }
        }
        .allowsHitTesting(false)
    }

    private func confettiColor(_ index: Int) -> Color {
        let colors: [Color] = [
            DCluterTheme.accent, DCluterTheme.keepBlue,
            DCluterTheme.successGreen, .yellow, .orange, .purple
        ]
        return colors[index % colors.count]
    }
}

// MARK: - Stat Sub-views

struct SessionStat: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundColor(DCluterTheme.primary)
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(DCluterTheme.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 8)
    }
}

struct AllTimeStat: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(DCluterTheme.accent)
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(DCluterTheme.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}
