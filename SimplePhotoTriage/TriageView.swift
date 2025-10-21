import SwiftUI
import AppKit

struct TriageView: View {
    @EnvironmentObject var model: PhotoSorterModel
    @Binding var showLegend: Bool
    var onKeyAction: (NSEvent) -> Void

    var body: some View {
        ZStack(alignment: .topLeading) { // 🔹 Align everything to top-left
            Color.clear.edgesIgnoringSafeArea(.all)

            // 🖼️ Main image area
            VStack(spacing: 8) {
                if let img = model.currentImage {
                    GeometryReader { geo in
                        Image(nsImage: img)
                            .resizable()
                            .scaledToFit()
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                    }
                } else {
                    VStack {
                        Text("Image loading....")
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }

            // ❓ Button + Legend stack (top-left)
            VStack(alignment: .leading, spacing: 8) {
                Button(action: { showLegend.toggle() }) {
                    Image(systemName: "questionmark.circle.fill")
                        .foregroundColor(.white)
                        .font(.title2)
                }
                .buttonStyle(PlainButtonStyle())

                if showLegend {
                    legendOverlay
                        .transition(.opacity)
                }
            }
            .padding([.top, .leading], 20)
            .animation(.easeInOut(duration: 0.25), value: showLegend)
            .zIndex(1)

            // ⌨️ Invisible key catcher
            KeyCatcherView { event in
                onKeyAction(event)
            }
            .frame(width: 0, height: 0)
        }
    }

    // MARK: - Legend Overlay View

    private var legendOverlay: some View {
        VStack(alignment: .leading, spacing: 8) {
            Group {
                HStack { Text("↑").bold(); Text("Favorite (adds to 'Favorite' album)") }
                HStack { Text("↓").bold(); Text("Delete Later (adds to 'Delete Later' album)") }
                HStack { Text("→").bold(); Text("Next photo") }
                HStack { Text("←").bold(); Text("Previous photo") }
            }
            Divider()
            Text("Press (?) to Hide")
                .font(.caption2)
                .foregroundColor(.white.opacity(0.8))
        }
        .padding(14)
        .background(Color.black.opacity(0.65))
        .cornerRadius(10)
        .frame(maxWidth: 300, alignment: .leading)
        .foregroundColor(.white)
    }
}

