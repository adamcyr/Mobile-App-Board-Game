import PhotosUI
import SwiftUI
import UIKit

/// Cover photo: preview, scan the box with the camera, pick from Photos, or remove.
///
/// The scanner presentation and the Photos loading live in `GameEditorView`, on the `Form`:
/// modifiers attached to a `Section` are applied to each of its rows, so a `.fullScreenCover`
/// here would be installed several times and the camera would close right after opening.
struct EditorCoverSection: View {
    @Binding var draft: GameDraft
    @Binding var isShowingScanner: Bool
    @Binding var photoItem: PhotosPickerItem?
    let isProcessingPhoto: Bool

    @ScaledMetric(relativeTo: .body) private var previewHeight: CGFloat = 200

    var body: some View {
        Section {
            Color.clear
                .frame(height: previewHeight)
                .overlay { preview }
                .overlay {
                    if isProcessingPhoto {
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
            Text("Cadre le dessus de la boîte : l'appareil photo détecte ses bords et la recadre. Touche « Enregistrer » une fois la photo prise.")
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
}
