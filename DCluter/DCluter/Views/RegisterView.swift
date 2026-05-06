// Project: RodriguezMartin-ProjectPart2
// EID: mgr2696
// Course: CS329E

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Binding var showRegister: Bool

    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var validationError = ""
    @FocusState private var focusedField: RegField?

    enum RegField { case email, password, confirm }

    private var passwordsMatch: Bool { password == confirmPassword }
    private var canSubmit: Bool {
        !email.isEmpty && !password.isEmpty && !confirmPassword.isEmpty && passwordsMatch
    }

    var body: some View {
        VStack(spacing: 20) {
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

                DCluterSecureField(
                    placeholder: "Retype Password",
                    text: $confirmPassword,
                    systemIcon: "lock.rotation"
                )
                .focused($focusedField, equals: .confirm)
                .onChange(of: confirmPassword) { _ in
                    validationError = (!confirmPassword.isEmpty && !passwordsMatch)
                        ? "Passwords do not match."
                        : ""
                }
            }
            .padding(.horizontal, 28)

            // Validation / error message
            let displayError = validationError.isEmpty ? authViewModel.errorMessage : validationError
            if !displayError.isEmpty {
                Text(displayError)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(DCluterTheme.deleteRed)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }

            // Password strength indicator
            if !password.isEmpty {
                PasswordStrengthBar(password: password)
                    .padding(.horizontal, 28)
            }

            // Create account button
            Button {
                focusedField = nil
                guard passwordsMatch else {
                    validationError = "Passwords do not match."
                    return
                }
                guard password.count >= 6 else {
                    validationError = "Password must be at least 6 characters."
                    return
                }
                authViewModel.register(email: email, password: password)
            } label: {
                HStack {
                    if authViewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Create an Account")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(canSubmit ? DCluterTheme.accent : DCluterTheme.secondary)
                )
                .foregroundColor(.white)
            }
            .disabled(!canSubmit || authViewModel.isLoading)
            .padding(.horizontal, 28)

            // Toggle to login
            Button {
                authViewModel.errorMessage = ""
                showRegister = false
            } label: {
                HStack(spacing: 4) {
                    Text("Already have an account?")
                        .foregroundColor(DCluterTheme.secondary)
                    Text("Login")
                        .foregroundColor(DCluterTheme.accent)
                        .fontWeight(.semibold)
                }
                .font(.system(size: 14, design: .rounded))
            }
            .padding(.top, 4)
        }
    }
}

// MARK: - Password Strength Bar
struct PasswordStrengthBar: View {
    let password: String

    private var strength: Int {
        var score = 0
        if password.count >= 8 { score += 1 }
        if password.contains(where: { $0.isUppercase }) { score += 1 }
        if password.contains(where: { $0.isNumber }) { score += 1 }
        if password.contains(where: { !$0.isLetter && !$0.isNumber }) { score += 1 }
        return score
    }

    private var strengthLabel: String {
        switch strength {
        case 0...1: return "Weak"
        case 2: return "Fair"
        case 3: return "Good"
        default: return "Strong"
        }
    }

    private var strengthColor: Color {
        switch strength {
        case 0...1: return DCluterTheme.deleteRed
        case 2: return .orange
        case 3: return .yellow
        default: return DCluterTheme.successGreen
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                ForEach(0..<4) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(index < strength ? strengthColor : Color.gray.opacity(0.2))
                        .frame(height: 4)
                }
            }
            Text(strengthLabel)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(strengthColor)
        }
    }
}
