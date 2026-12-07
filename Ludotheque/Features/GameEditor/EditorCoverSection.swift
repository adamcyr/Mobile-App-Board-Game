import PhotosUI
import SwiftUI
import UIKit

/// Cover photo: preview, scan the box with the camera, pick from Photos, or remove.
struct EditorCoverSection: View {
    @Binding var draft: GameDraft

    @State private var photoItem: PhotosPickerItem?
    @State private var isShowingScanner = false
    @State private var isProcessing = false

    @ScaledMetric(relativeTo: .body) private var previewHeight: CGFloat = 200

    var body: some View {
        Section {
            Color.clear
                .frame(height: previewHeight)
                .overlay { preview }
                .overlay {
                    if isProcessing {
                        ProgressView()
                            .controlSize(.large)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.coverRadius, style: .continuous))
                .accessibilityHidden(true)

            if DocumentScannerView.isSupported {
                Button {
                    isShowingScanner = true
                } label: {
                    Label(
                        draft.coverImageData == nil ? "Prendre la boîte en photo" : "Reprendre la photo",
                        systemImage: "camera.viewfinder"
                    )
                }
            }

            PhotosPicker(selection: $photoItem, matching: .images) {
                Label("Choisir dans Photos", systemImage: "photo.on.rectangle")
            }

            if draft.coverImageData != nil {
                Button(role: .destructive) {
                    draft.coverImageData = nil
                } label: {
                    Label("Retirer la photo", systemImage: "trash")
                }
            }
        } header: {
            Text("Couverture")
        } footer: {
            Text("Cadre le dessus de la boîte : l'appareil photo détecte ses bords et la recadre.")
        }
        .onChange(of: photoItem) { _, item in
            loadPhoto(item)
        }
        .fullScreenCover(isPresented: $isShowingScanner) {
            DocumentScannerView { image in
                isShowingScanner = false
                setCover(image)
            } onCancel: {
                isShowingScanner = false
            }
            .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private var preview: some View {
        if let data = draft.coverImageData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            GeneratedCoverView(
                title: draft.name.isEmpty ? "Nouveau jeu" : draft.name,
                palette: CoverPalette.forSeed(draft.id)
            )
        }
    }

    private func setCover(_ image: UIImage) {
        draft.coverImageData = CoverImageProcessor.preparedJPEGData(from: image)
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        isProcessing = true
        Task {
            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                setCover(image)
            }
            isProcessing = false
            photoItem = nil
        }
    }
}
