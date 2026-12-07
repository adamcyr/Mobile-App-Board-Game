import PhotosUI
import SwiftData
import SwiftUI
import UIKit

/// Add / edit form for a game, presented as a sheet.
/// Works on a `GameDraft` copy: nothing is saved until the user taps Ajouter / Enregistrer.
struct GameEditorView: View {
    let mode: GameEditorMode
    /// Called when the user deletes the game (edit mode). The caller performs the deletion,
    /// after it has stopped displaying the game.
    var onDelete: (() -> Void)?

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var draft: GameDraft
    private let originalDraft: GameDraft

    @State private var isConfirmingDiscard = false
    @State private var isConfirmingDeletion = false
    @State private var isShowingScanner = false
    @State private var photoItem: PhotosPickerItem?
    @State private var isProcessingPhoto = false

    init(mode: GameEditorMode, onDelete: (() -> Void)? = nil) {
        self.mode = mode
        self.onDelete = onDelete
        let initialDraft: GameDraft
        switch mode {
        case .add:
            initialDraft = GameDraft()
        case let .edit(game):
            initialDraft = GameDraft(game: game)
        }
        originalDraft = initialDraft
        _draft = State(initialValue: initialDraft)
    }

    var body: some View {
        NavigationStack {
            Form {
                EditorCoverSection(
                    draft: $draft,
                    isShowingScanner: $isShowingScanner,
                    photoItem: $photoItem,
                    isProcessingPhoto: isProcessingPhoto
                )
                EditorIdentitySection(draft: $draft)
                EditorPlayersSection(draft: $draft)
                EditorPlayTimeSection(draft: $draft)
                EditorComplexitySection(draft: $draft)
                EditorPlayStylesSection(draft: $draft)
                EditorMechanicsSection(draft: $draft)
                EditorStatusSection(draft: $draft)
                EditorRulesSection(draft: $draft)
                EditorSetupStepsSection(draft: $draft)
                EditorNotesSection(draft: $draft)

                if mode.isEditing {
                    deleteSection
                }
            }
            // Presentations stay on the Form, never on a Section (see EditorCoverSection).
            .fullScreenCover(isPresented: $isShowingScanner) {
                DocumentScannerView { image in
                    setCover(image)
                    isShowingScanner = false
                } onCancel: {
                    isShowingScanner = false
                }
                .ignoresSafeArea()
            }
            .onChange(of: photoItem) { _, item in
                loadPhoto(item)
            }
            .navigationTitle(mode.isEditing ? "Modifier le jeu" : "Nouveau jeu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler", action: cancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(mode.isEditing ? "Enregistrer" : "Ajouter", action: save)
                        .disabled(!draft.isValid)
                }
            }
            .interactiveDismissDisabled(hasChanges)
            .confirmationDialog(
                "Abandonner les modifications ?",
                isPresented: $isConfirmingDiscard,
                titleVisibility: .visible
            ) {
                Button("Abandonner", role: .destructive) {
                    dismiss()
                }
                Button("Continuer à modifier", role: .cancel) {}
            }
        }
    }

    private var deleteSection: some View {
        Section {
            Button("Supprimer ce jeu", role: .destructive) {
                isConfirmingDeletion = true
            }
            .confirmationDialog(
                "Supprimer ce jeu ?",
                isPresented: $isConfirmingDeletion,
                titleVisibility: .visible
            ) {
                Button("Supprimer", role: .destructive) {
                    onDelete?()
                    dismiss()
                }
            } message: {
                Text("Cette action est irréversible.")
            }
        }
    }

    private var hasChanges: Bool {
        draft != originalDraft
    }

    private func cancel() {
        if hasChanges {
            isConfirmingDiscard = true
        } else {
            dismiss()
        }
    }

    private func setCover(_ image: UIImage) {
        draft.coverImageData = CoverImageProcessor.preparedJPEGData(from: image)
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        isProcessingPhoto = true
        Task {
            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                setCover(image)
            }
            isProcessingPhoto = false
            photoItem = nil
        }
    }

    private func save() {
        guard draft.isValid else { return }
        switch mode {
        case .add:
            modelContext.insert(draft.makeGame())
        case let .edit(game):
            draft.apply(to: game)
        }
        try? modelContext.save()
        dismiss()
    }
}

#Preview("Add") {
    GameEditorView(mode: .add)
        .modelContainer(PreviewSampleData.container)
}

#Preview("Edit") {
    GameEditorView(mode: .edit(PreviewSampleData.game))
        .modelContainer(PreviewSampleData.container)
}
