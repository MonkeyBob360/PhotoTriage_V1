import SwiftUI
import Photos

struct GridPreviewView: View {
    let assets: [PHAsset]
    let selectedAsset: PHAsset?
    let onSelect: (PHAsset) -> Void
    @EnvironmentObject var model: PhotoSorterModel

    private let thumbSize = CGSize(width: 60, height: 60)

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVGrid(
                    columns: Array(repeating: GridItem(.fixed(thumbSize.width), spacing: 10), count: 4),
                    spacing: 10
                ) {
                    ForEach(assets, id: \.localIdentifier) { asset in
                        ThumbnailView(asset: asset, size: thumbSize, isSelected: asset == selectedAsset)
                            .id(asset.localIdentifier) // 🔹 Important for scroll target
                            .onTapGesture { onSelect(asset) }
                    }
                }
                .padding(6)
            }
            .onChange(of: selectedAsset?.localIdentifier) { id, newValue in
                // 🔹 Smoothly scroll when selection changes
                if let id = id {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        proxy.scrollTo(id, anchor: .center)
                    }
                }
            }
        }
        .frame(minWidth: 300, maxWidth: 400)
    }
}


private struct ThumbnailView: View {
    let asset: PHAsset
    let size: CGSize
    let isSelected: Bool

    @EnvironmentObject var model: PhotoSorterModel
    @State private var image: NSImage? = nil
    private let imageManager = PHCachingImageManager()

    var body: some View {
        ZStack(alignment: .topTrailing) {
            if let image = image {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()
                    .cornerRadius(6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 3)
                    )
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: size.width, height: size.height)
                    .cornerRadius(6)
                    .overlay(ProgressView().scaleEffect(0.5))
            }

            // Status indicator
            if let type = model.albumType(for: asset) {
                Circle()
                    .fill(color(for: type))
                    .frame(width: 20, height: 20)
                    .padding(4)
            }
        }
        .onAppear(perform: loadThumbnail)
    }

    private func loadThumbnail() {
        let opts = PHImageRequestOptions()
        opts.isNetworkAccessAllowed = true
        opts.deliveryMode = .fastFormat
        imageManager.requestImage(for: asset,
                                  targetSize: CGSize(width: size.width*2, height: size.height*2),
                                  contentMode: .aspectFill,
                                  options: opts) { img, _ in
            DispatchQueue.main.async { self.image = img }
        }
    }

    private func color(for type: PhotoSorterModel.AlbumType) -> Color {
        switch type {
        case .favorite: return .green
        case .deleteLater: return .red
        }
    }
}

// MARK: - Helper extension to determine album type
extension PhotoSorterModel {
    func albumType(for asset: PHAsset) -> AlbumType? {
        if undoStack.contains(where: { $0.0 == asset && $0.1 == favoriteAlbum }) { return .favorite }
        if undoStack.contains(where: { $0.0 == asset && $0.1 == deleteLaterAlbum }) { return .deleteLater }
        return nil
    }
}

