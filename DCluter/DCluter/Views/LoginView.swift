// Project: RodriguezMartin-ProjectPart2
// EID: mgr2696
// Course: CS329E

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Binding var showRegister: Bool

    @State private var email = ""
    @State private var password = ""
    @FocusState private var focusedField: AuthField?

    enum AuthField { case email, password }

    var body: some View {
        VStack(spacing: 20) {
            // Fields
            VStack(spacing: 14) {
                DCluterTextField(
                    placeholder: "Email",
                    text: $email,
                    systemIcon: "envelope.fill"
                )
                .focused($focusedField, equals: .email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

                DCluterSecureField(
                    placeholder: "Password",
                    text: $password,
                    systemIcon: "lock.fill"
                )
                .focused($focusedField, equals: .password)
            }
            .padding(.horizontal, 28)

            // Error
            if !authViewModel.errorMessage.isEmpty {
                Text(authViewModel.errorMessage)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(DCluterTheme.deleteRed)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }

            // Login button
            Button {
                focusedField = nil
                authViewModel.login(email: email, password: password)
            } label: {
                HStack {
                    if authViewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Login")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(DCluterTheme.accent)
                )
                .foregroundColor(.white)
            }
            .disabled(email.isEmpty || password.isEmpty || authViewModel.isLoading)
            .opacity(email.isEmpty || password.isEmpty ? 0.6 : 1.0)
            .padding(.horizontal, 28)

            // Toggle to register
            Button {
                authViewModel.errorMessage = ""
                showRegister = true
            } label: {
                HStack(spacing: 4) {
                    Text("Don't have an account?")
                        .foregroundColor(DCluterTheme.secondary)
                    Text("Register")
                        .foregroundColor(DCluterTheme.accent)
                        .fontWeight(.semibold)
                }
                .font(.system(size: 14, design: .rounded))
            }
            .padding(.top, 4)
        }
    }
}

// MARK: - Shared Field Components

struct DCluterTextField: View {
    let placeholder: String
    @Binding var text: String
    var systemIcon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemIcon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(DCluterTheme.accent)
                .frame(width: 22)

            TextField(placeholder, text: $text)
                .font(.system(size: 16, design: .rounded))
                .foregroundColor(DCluterTheme.primary)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(DCluterTheme.cardBg)
                .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
        )
    }
}

struct DCluterSecureField: View {
    let placeholder: String
    @Binding var text: String
    var systemIcon: String
    @State private var isVisible = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemIcon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(DCluterTheme.accent)
                .frame(width: 22)

            Group {
                if isVisible {
                    TextField(placeholder, text: $text)
                } else {
                    SecureField(placeholder, text: $text)
                }
            }
            .font(.system(size: 16, design: .rounded))
            .foregroundColor(DCluterTheme.primary)

            Button {
                isVisible.toggle()
            } label: {
                Image(systemName: isVisible ? "eye.slash.fill" : "eye.fill")
                    .font(.system(size: 14))
                    .foregroundColor(DCluterTheme.secondary)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(DCluterTheme.cardBg)
                .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
        )
    }
}
