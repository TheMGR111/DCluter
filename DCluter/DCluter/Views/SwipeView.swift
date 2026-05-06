// Project: RodriguezMartin-ProjectPart2
// EID: mgr2696
// Course: CS329E

import SwiftUI
import Photos

// MARK: - Swipe Decision

enum SwipeDecision {
    case keep, delete
}

// MARK: - Swipe View

struct SwipeView: View {
    let assets: [PHAsset]
    let monthTitle: String

    @StateObject private var mediaViewModel = MediaViewModel()
    @State private var currentIndex = 0
    @State private var dragOffset: CGSize = .zero
    @State private var isDragging = false
    @State private var assetsToDelete: [PHAsset] = []
    @State private var deletedBytes: Int64 = 0
    @State private var showSuccess = false
    @State private var isDeleting = false
    @State private var hapticFeedback = UIImpactFeedbackGenerator(style: .medium)

    @Environment(\.dismiss) var dismiss

    private var remainingCount: Int { assets.count - currentIndex }
    private var progress: Double { Double(currentIndex) / Double(max(assets.count, 1)) }

    private var swipeDirection: SwipeDecision? {
        if dragOffset.width > 60 { return .keep }
        if dragOffset.width < -60 { return .delete }
        return nil
    }

    var body: some View {
        ZStack {
            DCluterTheme.background.ignoresSafeArea()

            if showSuccess {
                SuccessView(
                    sessionDeleted: assetsToDelete.count,
                    sessionBytes: deletedBytes,
                    monthTitle: monthTitle
                )
                .transition(.opacity)
            } else {
                mainContent
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !showSuccess {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                            Text(monthTitle)
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(DCluterTheme.accent)
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text("\(currentIndex + 1) / \(assets.count)")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(DCluterTheme.secondary)
                }
            }
        }
        .animation(.easeInOut(duration: 0.3), value: showSuccess)
    }

    // MARK: - Main Content

    private var mainContent: some View {
        VStack(spacing: 0) {
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.15))
                        .frame(height: 4)
                    Rectangle()
                        .fill(DCluterTheme.accent)
                        .frame(width: geo.size.width * progress, height: 4)
                        .animation(.spring(response: 0.4), value: progress)
                }
            }
            .frame(height: 4)

            // Card stack
            GeometryReader { geo in
                ZStack {
                    // Background cards (stack effect)
                    ForEach(min(currentIndex + 2, assets.count - 1) ..> currentIndex, id: \.self) { index in
                        let stackOffset = CGFloat(index - currentIndex)
                        AssetCardView(
                            asset: assets[index],
                            mediaViewModel: mediaViewModel,
                            isVideo: assets[index].mediaType == .video
                        )
                        .scaleEffect(1.0 - stackOffset * 0.04)
                        .offset(y: stackOffset * 8)
                        .zIndex(Double(-stackOffset))
                    }

                    // Top card (draggable)
                    if currentIndex < assets.count {
                        AssetCardView(
                            asset: assets[currentIndex],
                            mediaViewModel: mediaViewModel,
                            isVideo: assets[currentIndex].mediaType == .video
                        )
                        .offset(dragOffset)
                        .rotationEffect(.degrees(Double(dragOffset.width) * 0.035), anchor: .bottom)
                        .zIndex(1)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    dragOffset = value.translation
                                    isDragging = true
                                }
                                .onEnded { value in
                                    handleDragEnd(translation: value.translation)
                                }
                        )
                        .overlay(swipeIndicatorOverlay)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }

            // Buttons
            actionButtons
                .padding(.horizontal, 40)
                .padding(.bottom, 36)
        }
    }

    // MARK: - Swipe Indicators
    // Keep border and label as separate layers inside ZStack — avoids shape overlay issues.

    private var keepOpacity: Double { max(0, min((dragOffset.width - 40) / 60.0, 1.0)) }
    private var deleteOpacity: Double { max(0, min((-dragOffset.width - 40) / 60.0, 1.0)) }

    private var swipeIndicatorOverlay: some View {
        ZStack {
            // KEEP — right swipe (blue)
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(DCluterTheme.keepBlue, lineWidth: 5)
                .opacity(keepOpacity)

            VStack {
                HStack {
                    Spacer()
                    Text("KEEP")
                        .font(.system(size: 40, weight: .black, design: .rounded))
                        .foregroundColor(DCluterTheme.keepBlue)
                        .rotationEffect(.degrees(-20))
                        .padding(20)
                }
                Spacer()
            }
            .opacity(keepOpacity)

            // DELETE — left swipe (red)
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(DCluterTheme.deleteRed, lineWidth: 5)
                .opacity(deleteOpacity)

            VStack {
                HStack {
                    Text("DELETE")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundColor(DCluterTheme.deleteRed)
                        .rotationEffect(.degrees(20))
                        .padding(20)
                    Spacer()
                }
                Spacer()
            }
            .opacity(deleteOpacity)
        }
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: 40) {
            // DELETE
            Button {
                hapticFeedback.impactOccurred()
                processDecision(.delete)
            } label: {
                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(DCluterTheme.deleteRed.opacity(0.12))
                            .frame(width: 64, height: 64)
                        Image(systemName: "xmark")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(DCluterTheme.deleteRed)
                    }
                    Text("DELETE")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(DCluterTheme.deleteRed)
                }
            }
            .disabled(currentIndex >= assets.count || isDeleting)

            Spacer()

            // Undo button
            if !assetsToDelete.isEmpty || currentIndex > 0 {
                Button {
                    undoLast()
                } label: {
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(DCluterTheme.secondary.opacity(0.12))
                                .frame(width: 44, height: 44)
                            Image(systemName: "arrow.uturn.backward")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(DCluterTheme.secondary)
                        }
                        Text("UNDO")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundColor(DCluterTheme.secondary)
                    }
                }
            }

            Spacer()

            // KEEP
            Button {
                hapticFeedback.impactOccurred()
                processDecision(.keep)
            } label: {
                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(DCluterTheme.keepBlue.opacity(0.12))
                            .frame(width: 64, height: 64)
                        Image(systemName: "heart.fill")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(DCluterTheme.keepBlue)
                    }
                    Text("KEEP")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(DCluterTheme.keepBlue)
                }
            }
            .disabled(currentIndex >= assets.count || isDeleting)
        }
    }

    // MARK: - Logic

    private func handleDragEnd(translation: CGSize) {
        isDragging = false
        let threshold: CGFloat = 100

        if translation.width > threshold {
            animateCard(direction: .keep)
        } else if translation.width < -threshold {
            animateCard(direction: .delete)
        } else {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                dragOffset = .zero
            }
        }
    }

    private func animateCard(direction: SwipeDecision) {
        let screenWidth = UIScreen.main.bounds.width
        let targetX: CGFloat = direction == .keep ? screenWidth * 1.5 : -screenWidth * 1.5

        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            dragOffset = CGSize(width: targetX, height: 0)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            processDecision(direction)
            dragOffset = .zero
        }
    }

    private func processDecision(_ decision: SwipeDecision) {
        guard currentIndex < assets.count else { return }
        let asset = assets[currentIndex]

        if decision == .delete {
            assetsToDelete.append(asset)
        }

        withAnimation(.spring(response: 0.3)) {
            currentIndex += 1
        }

        // Check completion
        if currentIndex >= assets.count {
            finalizeSession()
        }
    }

    private func undoLast() {
        guard currentIndex > 0 else { return }
        let prevAsset = assets[currentIndex - 1]
        assetsToDelete.removeAll { $0.localIdentifier == prevAsset.localIdentifier }
        withAnimation {
            currentIndex -= 1
        }
    }

    private func finalizeSession() {
        guard !assetsToDelete.isEmpty else {
            withAnimation { showSuccess = true }
            return
        }

        isDeleting = true
        mediaViewModel.fetchFileSizes(for: assetsToDelete) { bytes in
            self.deletedBytes = bytes

            self.mediaViewModel.deleteAssets(self.assetsToDelete) { success in
                self.isDeleting = false
                if success {
                    self.updateAllTimeStats()
                }
                withAnimation { self.showSuccess = true }
            }
        }
    }

    private func updateAllTimeStats() {
        let prevTotal = UserDefaults.standard.integer(forKey: "totalDeleted")
        let prevBytes = UserDefaults.standard.double(forKey: "totalBytes")
        UserDefaults.standard.set(prevTotal + assetsToDelete.count, forKey: "totalDeleted")
        UserDefaults.standard.set(prevBytes + Double(deletedBytes), forKey: "totalBytes")
    }
}

// MARK: - Helper: Countdown range operator (exclusive end)

infix operator ..>: RangeFormationPrecedence
func ..> (lhs: Int, rhs: Int) -> [Int] {
    guard lhs > rhs else { return [] }
    return Array(rhs ..< lhs).reversed()
}

// MARK: - Asset Card View

struct AssetCardView: View {
    let asset: PHAsset
    let mediaViewModel: MediaViewModel
    let isVideo: Bool

    @State private var image: UIImage?

    var body: some View {
        ZStack {
            // Background fill
            Color.gray.opacity(0.12)

            // Media image — fills and crops to the card frame
            if let img = image {
                Image(uiImage: img)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ProgressView()
                    .tint(DCluterTheme.accent)
            }

            // Video duration badge at bottom
            if isVideo {
                VStack {
                    Spacer()
                    HStack {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.white)
                            .shadow(radius: 4)
                        Text(formatDuration(asset.duration))
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(radius: 4)
                        Spacer()
                    }
                    .padding(16)
                    .background(
                        LinearGradient(
                            colors: [.clear, .black.opacity(0.5)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
            }
        }
        // Fill the proposed size from the parent, then clip everything inside to the rounded rect
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 6)
        .onAppear {
            mediaViewModel.loadImage(
                for: asset,
                targetSize: CGSize(width: 600, height: 900)
            ) { img in
                image = img
            }
        }
    }

    private func formatDuration(_ seconds: Double) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d", mins, secs)
    }
}
