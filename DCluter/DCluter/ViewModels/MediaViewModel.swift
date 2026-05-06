// Project: RodriguezMartin-ProjectPart2
// EID: mgr2696
// Course: CS329E

import Foundation
import Photos
import UIKit

class MediaViewModel: NSObject, ObservableObject, PHPhotoLibraryChangeObserver {
    @Published var authorizationStatus: PHAuthorizationStatus = .notDetermined
    @Published var groupedMedia: [(key: String, date: Date, assets: [PHAsset])] = []
    @Published var isLoading = false

    private let imageManager = PHImageManager.default()

    deinit {
        PHPhotoLibrary.shared().unregisterChangeObserver(self)
    }

    // MARK: - PHPhotoLibraryChangeObserver
    // Called automatically by PhotoKit whenever the library changes (e.g. after deletion).
    // This removes any empty months without requiring a log-out/log-in cycle.
    func photoLibraryDidChange(_ changeInstance: PHChange) {
        DispatchQueue.main.async {
            self.fetchAssets()
        }
    }

    // MARK: - Authorization

    func requestAuthorization() {
        PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
            DispatchQueue.main.async {
                self.authorizationStatus = status
                if status == .authorized || status == .limited {
                    PHPhotoLibrary.shared().register(self)
                    self.fetchAssets()
                }
            }
        }
    }

    // MARK: - Fetching

    func fetchAssets() {
        isLoading = true
        DispatchQueue.global(qos: .userInitiated).async {
            let options = PHFetchOptions()
            options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
            options.predicate = NSPredicate(
                format: "mediaType == %d || mediaType == %d",
                PHAssetMediaType.image.rawValue,
                PHAssetMediaType.video.rawValue
            )

            let result = PHAsset.fetchAssets(with: options)
            var assets: [PHAsset] = []
            result.enumerateObjects { asset, _, _ in
                assets.append(asset)
            }

            let grouped = self.groupByMonth(assets: assets)
            DispatchQueue.main.async {
                self.groupedMedia = grouped
                self.isLoading = false
            }
        }
    }

    private func groupByMonth(assets: [PHAsset]) -> [(key: String, date: Date, assets: [PHAsset])] {
        var groups: [String: (date: Date, assets: [PHAsset])] = [:]
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"

        for asset in assets {
            guard let date = asset.creationDate else { continue }
            let components = calendar.dateComponents([.year, .month], from: date)
            let key = formatter.string(from: date)
            if groups[key] != nil {
                groups[key]!.assets.append(asset)
            } else {
                let monthStart = calendar.date(from: components) ?? date
                groups[key] = (date: monthStart, assets: [asset])
            }
        }

        return groups
            .map { (key: $0.key, date: $0.value.date, assets: $0.value.assets) }
            .sorted { $0.date > $1.date }
    }

    // MARK: - Image Loading

    func loadImage(for asset: PHAsset, targetSize: CGSize, completion: @escaping (UIImage?) -> Void) {
        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.isNetworkAccessAllowed = true
        options.isSynchronous = false

        imageManager.requestImage(
            for: asset,
            targetSize: targetSize,
            contentMode: .aspectFill,
            options: options
        ) { image, _ in
            DispatchQueue.main.async {
                completion(image)
            }
        }
    }

    // MARK: - Video Thumbnail

    func loadVideoThumbnail(for asset: PHAsset, completion: @escaping (UIImage?) -> Void) {
        let options = PHImageRequestOptions()
        options.deliveryMode = .fastFormat
        options.isNetworkAccessAllowed = true

        imageManager.requestImage(
            for: asset,
            targetSize: CGSize(width: 400, height: 600),
            contentMode: .aspectFill,
            options: options
        ) { image, _ in
            DispatchQueue.main.async {
                completion(image)
            }
        }
    }

    // MARK: - File Size Calculation

    func fetchFileSizes(for assets: [PHAsset], completion: @escaping (Int64) -> Void) {
        DispatchQueue.global(qos: .utility).async {
            var totalBytes: Int64 = 0
            let group = DispatchGroup()

            for asset in assets {
                let resources = PHAssetResource.assetResources(for: asset)
                for resource in resources {
                    group.enter()
                    let options = PHAssetResourceRequestOptions()
                    options.isNetworkAccessAllowed = true
                    if let fileSize = resource.value(forKey: "fileSize") as? Int64 {
                        totalBytes += fileSize
                        group.leave()
                    } else {
                        var accum: Int64 = 0
                        PHAssetResourceManager.default().requestData(
                            for: resource,
                            options: options,
                            dataReceivedHandler: { data in accum += Int64(data.count) },
                            completionHandler: { _ in
                                totalBytes += accum
                                group.leave()
                            }
                        )
                    }
                }
            }

            group.notify(queue: .main) {
                completion(totalBytes)
            }
        }
    }

    // MARK: - Deletion

    func deleteAssets(_ assets: [PHAsset], completion: @escaping (Bool) -> Void) {
        PHPhotoLibrary.shared().performChanges({
            PHAssetChangeRequest.deleteAssets(assets as NSFastEnumeration)
        }) { success, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Delete error: \(error.localizedDescription)")
                }
                completion(success)
            }
        }
    }
}
