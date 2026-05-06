// Project: RodriguezMartin-ProjectPart2
// EID: mgr2696
// Course: CS329E

import SwiftUI
import PhotosUI

struct ProfileView: View {
    @StateObject private var profileViewModel = ProfileViewModel()
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var profileImage: UIImage?
    @State private var showDiscardAlert = false
    @State private var hasChanges = false

    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            DCluterTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 28) {
                    // Profile image
                    profileImageSection

                    // Name badge
                    Text(profileViewModel.profile.name.isEmpty
                         ? "Your Profile"
                         : profileViewModel.profile.name)
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundColor(DCluterTheme.primary)

                    // Form fields
                    VStack(spacing: 14) {
                        ProfileField(
                            icon: "person.fill",
                            placeholder: "Full Name",
                            text: $profileViewModel.profile.name
                        )
                        .onChange(of: profileViewModel.profile.name) { _ in hasChanges = true }

                        ProfileField(
                            icon: "envelope.fill",
                            placeholder: "Email",
                            text: $profileViewModel.profile.email
                        )
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .onChange(of: profileViewModel.profile.email) { _ in hasChanges = true }

                        ProfileField(
                            icon: "phone.fill",
                            placeholder: "+1 (XXX) XXX-XXXX",
                            text: $profileViewModel.profile.phone
                        )
                        .keyboardType(.phonePad)
                        .onChange(of: profileViewModel.profile.phone) { _ in hasChanges = true }

                        ProfileField(
                            icon: "at",
                            placeholder: "Instagram handle",
                            text: $profileViewModel.profile.instagram
                        )
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .onChange(of: profileViewModel.profile.instagram) { _ in hasChanges = true }
                    }
                    .padding(.horizontal, 24)

                    // Error message
                    if !profileViewModel.errorMessage.isEmpty {
                        Text(profileViewModel.errorMessage)
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(DCluterTheme.deleteRed)
                            .padding(.horizontal, 24)
                    }

                    // Success message
                    if profileViewModel.savedSuccessfully {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Saved successfully!")
                        }
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(DCluterTheme.successGreen)
                    }

                    // Action buttons
                    VStack(spacing: 12) {
                        Button {
                            profileViewModel.saveProfile()
                            // Persist image to Documents directory so it survives log out/in
                            if let img = profileImage {
                                profileViewModel.saveProfileImage(img)
                            }
                            hasChanges = false
                        } label: {
                            HStack {
                                if profileViewModel.isSaving {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text("Save Changes")
                                        .font(.system(size: 17, weight: .bold, design: .rounded))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(DCluterTheme.accent)
                            .foregroundColor(.white)
                            .cornerRadius(14)
                        }
                        .disabled(profileViewModel.isSaving)

                        Button {
                            if hasChanges {
                                showDiscardAlert = true
                            } else {
                                dismiss()
                            }
                        } label: {
                            Text("Discard Changes")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundColor(DCluterTheme.secondary)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                }
                .padding(.top, 24)
            }
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Discard changes?", isPresented: $showDiscardAlert) {
            Button("Discard", role: .destructive) { dismiss() }
            Button("Keep Editing", role: .cancel) {}
        } message: {
            Text("Your unsaved changes will be lost.")
        }
        .onAppear {
            profileViewModel.loadProfile()
            // Load the locally-persisted profile image so it survives log out / log in
            if profileImage == nil {
                profileImage = profileViewModel.loadProfileImage()
            }
        }
        .onChange(of: selectedPhoto) { item in
            Task {
                if let data = try? await item?.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    profileImage = img
                    hasChanges = true
                }
            }
        }
    }

    // MARK: - Profile Image Section

    private var profileImageSection: some View {
        PhotosPicker(selection: $selectedPhoto, matching: .images) {
            ZStack(alignment: .bottomTrailing) {
                Group {
                    if let img = profileImage {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(DCluterTheme.accent.opacity(0.4))
                    }
                }
                .frame(width: 100, height: 100)
                .clipShape(Circle())
                .overlay(Circle().stroke(DCluterTheme.accent, lineWidth: 2))

                ZStack {
                    Circle()
                        .fill(DCluterTheme.accent)
                        .frame(width: 28, height: 28)
                    Image(systemName: "camera.fill")
                        .font(.system(size: 13))
                        .foregroundColor(.white)
                }
                .offset(x: 4, y: 4)
            }
        }
    }
}

// MARK: - Profile Field

struct ProfileField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(DCluterTheme.accent)
                .frame(width: 22)

            TextField(placeholder, text: $text)
                .font(.system(size: 15, design: .rounded))
                .foregroundColor(DCluterTheme.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(DCluterTheme.cardBg)
                .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 2)
        )
    }
}
