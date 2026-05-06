// Project: RodriguezMartin-ProjectPart2
// EID: mgr2696
// Course: CS329E

import SwiftUI
import Photos
import UIKit

struct LibraryView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var mediaViewModel = MediaViewModel()
    @StateObject private var profileViewModel = ProfileViewModel()
    @State private var showProfile = false
    @State private var showSettings = false
    @State private var profileImage: UIImage?

    var body: some View {
        NavigationStack {
            ZStack {
                DCluterTheme.background.ignoresSafeArea()

                Group {
                    if mediaViewModel.authorizationStatus == .denied ||
                        mediaViewModel.authorizationStatus == .restricted {
                        PhotoPermissionDeniedView()
                    } else if mediaViewModel.isLoading {
                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.4)
                                .tint(DCluterTheme.accent)
                            Text("Loading your library...")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundColor(DCluterTheme.secondary)
                        }
                    } else if mediaViewModel.groupedMedia.isEmpty {
                        EmptyLibraryView()
                    } else {
                        libraryList
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    profileButton
                }
                ToolbarItem(placement: .principal) {
                    Text("DCluter")
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundColor(DCluterTheme.accent)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    settingsButton
                }
            }
            .navigationDestination(isPresented: $showProfile) {
                ProfileView()
            }
            .navigationDestination(isPresented: $showSettings) {
                SettingsView()
            }
        }
        .onAppear {
            if mediaViewModel.authorizationStatus == .notDetermined {
                mediaViewModel.requestAuthorization()
            } else if mediaViewModel.authorizationStatus == .authorized ||
                        mediaViewModel.authorizationStatus == .limited {
                mediaViewModel.fetchAssets()
            }
            // Reload profile photo each time library appears (e.g. returning from ProfileView)
            profileImage = profileViewModel.loadProfileImage()
        }
    }

    // MARK: - Library List

    private var libraryList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                // Stats header
                statsBar

                // Month rows
                ForEach(mediaViewModel.groupedMedia, id: \.key) { group in
                    NavigationLink {
                        SwipeView(
                            assets: group.assets,
                            monthTitle: group.key
                        )
                    } label: {
                        MonthRowView(
                            monthTitle: group.key,
                            count: group.assets.count,
                            sampleAsset: group.assets.first,
                            mediaViewModel: mediaViewModel
                        )
                    }
                    .buttonStyle(PlainButtonStyle())

                    Divider()
                        .padding(.horizontal, 20)
                }
            }
            .padding(.bottom, 24)
        }
    }

    // MARK: - Stats Bar

    private var statsBar: some View {
        HStack(spacing: 0) {
            StatPill(
                icon: "photo.on.rectangle",
                label: "Total",
                value: "\(mediaViewModel.groupedMedia.reduce(0) { $0 + $1.assets.count })"
            )
            Divider().frame(height: 30)
            StatPill(
                icon: "calendar",
                label: "Months",
                value: "\(mediaViewModel.groupedMedia.count)"
            )
            Divider().frame(height: 30)
            StatPill(
                icon: "trash.fill",
                label: "Deleted",
                value: "\(UserDefaults.standard.integer(forKey: "totalDeleted"))"
            )
        }
        .padding(.vertical, 14)
        .background(DCluterTheme.cardBg)
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
        .padding(.bottom, 8)
    }

    // MARK: - Toolbar Buttons

    private var profileButton: some View {
        Button {
            showProfile = true
        } label: {
            ZStack {
                Circle()
                    .fill(DCluterTheme.accent.opacity(0.15))
                    .frame(width: 34, height: 34)

                if let img = profileImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 34, height: 34)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(DCluterTheme.accent, lineWidth: 1.5))
                } else {
                    Image(systemName: "person.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(DCluterTheme.accent)
                }
            }
        }
    }

    private var settingsButton: some View {
        Button {
            showSettings = true
        } label: {
            Image(systemName: "gearshape.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(DCluterTheme.accent)
        }
    }
}

// MARK: - Month Row View

struct MonthRowView: View {
    let monthTitle: String
    let count: Int
    let sampleAsset: PHAsset?
    let mediaViewModel: MediaViewModel
    @State private var thumbnail: UIImage?

    var body: some View {
        HStack(spacing: 16) {
            // Thumbnail
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.gray.opacity(0.15))
                    .frame(width: 62, height: 62)

                if let thumb = thumbnail {
                    Image(uiImage: thumb)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 62, height: 62)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                } else {
                    Image(systemName: "photo")
                        .foregroundColor(DCluterTheme.secondary)
                }
            }

            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(monthTitle)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(DCluterTheme.primary)
                Text("\(count) item\(count == 1 ? "" : "s")")
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(DCluterTheme.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(DCluterTheme.secondary.opacity(0.6))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .onAppear {
            guard let asset = sampleAsset else { return }
            mediaViewModel.loadImage(for: asset, targetSize: CGSize(width: 124, height: 124)) { img in
                thumbnail = img
            }
        }
    }
}

// MARK: - Stat Pill

struct StatPill: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundColor(DCluterTheme.accent)
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(DCluterTheme.primary)
            Text(label)
                .font(.system(size: 11, weight: .regular, design: .rounded))
                .foregroundColor(DCluterTheme.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Empty / Permission Views

struct EmptyLibraryView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.stack")
                .font(.system(size: 56))
                .foregroundColor(DCluterTheme.accent.opacity(0.4))
            Text("No media found")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(DCluterTheme.primary)
            Text("Your photo library appears to be empty.")
                .font(.system(size: 14, design: .rounded))
                .foregroundColor(DCluterTheme.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

struct PhotoPermissionDeniedView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "lock.fill")
                .font(.system(size: 48))
                .foregroundColor(DCluterTheme.accent)
            Text("Photo Access Required")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(DCluterTheme.primary)
            Text("Please enable photo library access in Settings to use DCluter.")
                .font(.system(size: 14, design: .rounded))
                .foregroundColor(DCluterTheme.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundColor(.white)
            .padding(.horizontal, 32)
            .padding(.vertical, 12)
            .background(DCluterTheme.accent)
            .cornerRadius(12)
        }
        .padding(40)
    }
}
