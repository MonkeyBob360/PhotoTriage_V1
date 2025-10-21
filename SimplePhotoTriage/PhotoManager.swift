// --- PhotoManager.swift ---
import Foundation
import Photos
import AppKit

/// A helper class that wraps PhotoKit operations (fetching assets, creating albums, adding assets).
final class PhotoManager {
    static let shared = PhotoManager()
    private init() {}

    // Request read+write access
    func requestAuthorization(completion: @escaping (PHAuthorizationStatus) -> Void) {
        PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
            DispatchQueue.main.async {
                completion(status)
            }
        }
    }

    // Fetch assets in a year/month range (month is 1...12)
    func fetchAssets(year: Int, month: Int) -> [PHAsset] {
        let calendar = Calendar.current
        guard let start = calendar.date(from: DateComponents(year: year, month: month, day: 1)),
              let end = calendar.date(byAdding: .month, value: 1, to: start)
        else { return [] }

        let opts = PHFetchOptions()
        opts.predicate = NSPredicate(format: "mediaType == %d AND creationDate >= %@ AND creationDate < %@", PHAssetMediaType.image.rawValue, start as NSDate, end as NSDate)
        opts.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: true)]

        let result = PHAsset.fetchAssets(with: opts)
        var assets: [PHAsset] = []
        result.enumerateObjects { (a, _, _) in assets.append(a) }
        return assets
    }


    // Fetch available years/months present in the library
    func availableYearsAndMonths() -> [(year: Int, months: Set<Int>)] {
        let opts = PHFetchOptions()
        opts.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.image.rawValue)
        let result = PHAsset.fetchAssets(with: opts)
        var map: [Int: Set<Int>] = [:]
        let cal = Calendar.current
        result.enumerateObjects { asset, _, _ in
            if let d = asset.creationDate {
                let comps = cal.dateComponents([.year, .month], from: d)
                if let y = comps.year, let m = comps.month {
                    map[y, default: []].insert(m)
                }
            }
        }
        return map.map { ($0.key, $0.value) }.sorted { $0.year < $1.year }
    }

    // Get or create album by name
    func getOrCreateAlbum(named name: String, completion: @escaping (PHAssetCollection?) -> Void) {

           // 1️⃣ Try to fetch an existing album with this name
           let fetchOptions = PHFetchOptions()
           fetchOptions.predicate = NSPredicate(format: "localizedTitle = %@", name)
           let collections = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .albumRegular, options: fetchOptions)

           if let existing = collections.firstObject {
               // ✅ Album exists, return it
               completion(existing)
               return
           }

           // 2️⃣ Album does not exist — create it
           var placeholder: PHObjectPlaceholder?
           PHPhotoLibrary.shared().performChanges({
               let request = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: name)
               placeholder = request.placeholderForCreatedAssetCollection
           }, completionHandler: { success, error in
               if success, let localId = placeholder?.localIdentifier {
                   // Fetch the newly created album to return it
                   let newCollection = PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [localId], options: nil).firstObject
                   DispatchQueue.main.async { completion(newCollection) }
               } else {
                   print("❌ Failed to create album '\(name)': \(error?.localizedDescription ?? "unknown error")")
                   DispatchQueue.main.async { completion(nil) }
               }
           })
       }
   

    // Add asset to album
    func add(_ asset: PHAsset, to album: PHAssetCollection, completion: ((Bool, Error?) -> Void)? = nil) {
        PHPhotoLibrary.shared().performChanges({
            if let req = PHAssetCollectionChangeRequest(for: album) {
                req.addAssets([asset] as NSArray)
            }
        }, completionHandler: { success, error in
            completion?(success, error)
        })
    }
}

