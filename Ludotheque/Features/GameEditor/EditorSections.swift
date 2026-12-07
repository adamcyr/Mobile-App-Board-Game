import SwiftUI

// Small form sections of the game editor. Each edits a binding to the draft.

/// Validation messages shown in a section footer.
struct ValidationMessages: View {
    let issues: [GameDraft.Issue]

    var body: some View {
        if !issues.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(issues, id: \.self) { issue in
                    Label(issue.message, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                }
            }
        }
    }
}

struct EditorIdentitySection: View {
    @Binding var draft: GameDraft

    var body: some View {
        Section {
            TextField("Nom du jeu", text: $draft.name)
                .textInputAutocapitalization(.words)
                .font(.headline)
            TextField("Éditeur", text: $draft.publisher)
                .textInputAutocapitalization(.words)
            TextField("Année de sortie", text: $draft.yearText)
                .keyboardType(.numberPad)
        } header: {
            Text("Jeu")
        } footer: {
            ValidationMessages(issues: draft.issues.filter { $0 == .invalidYear })
        }
    }
}

struct EditorPlayersSection: View {
    @Binding var draft: GameDraft

    var body: some View {
        Section {
            Stepper(value: $draft.minPlayers, in: 1...20) {
                LabeledContent("Minimum", value: "\(draft.minPlayers)")
            }
            Stepper(value: $draft.maxPlayers, in: 1...20) {
                LabeledContent("Maximum", value: "\(draft.maxPlayers)")
            }
            Toggle("Nombre idéal connu", isOn: $draft.hasBestPlayerCount)
            if draft.hasBestPlayerCount {
                Stepper(value: $draft.bestPlayerCount, in: 1...20) {
                    LabeledContent("Idéal", value: "\(draft.bestPlayerCount)")
                }
            }
        } header: {
            Text("Joueurs")
        } footer: {
            ValidationMessages(issues: draft.issues.filter { $0 == .playerRange || $0 == .bestPlayerCount })
        }
    }
}

struct EditorPlayTimeSection: View {
    @Binding var draft: GameDraft

    var body: some View {
        Section {
            Stepper(value: $draft.minPlayTime, in: 5...600, step: 5) {
                LabeledContent("Minimum", value: "\(draft.minPlayTime) min")
            }
            Stepper(value: $draft.maxPlayTime, in: 5...600, step: 5) {
                LabeledContent("Maximum", value: "\(draft.maxPlayTime) min")
            }
            Stepper(value: $draft.minAge, in: 0...21) {
                LabeledContent("Âge minimum", value: "\(draft.minAge) ans")
            }
        } header: {
            Text("Durée et âge")
        } footer: {
            ValidationMessages(issues: draft.issues.filter { $0 == .playTimeRange })
        }
    }
}

struct EditorComplexitySection: View {
    @Binding var draft: GameDraft

    var body: some View {
        Section {
            Picker("Complexité", selection: $draft.complexity) {
                ForEach(Complexity.allCases) { level in
                    Text("\(level.rawValue)")
                        .tag(level)
                        .accessibilityLabel(level.label)
                }
            }
            .pickerStyle(.segmented)
        } header: {
            Text("Complexité")
        } footer: {
            Text(draft.complexity.label)
        }
    }
}

struct EditorPlayStylesSection: View {
    @Binding var draft: GameDraft

    var body: some View {
        Section("Style de jeu") {
            ForEach(PlayStyle.allCases) { style in
                Toggle(isOn: binding(for: style)) {
                    Label(style.label, systemImage: style.systemImage)
                }
            }
        }
    }

    private func binding(for style: PlayStyle) -> Binding<Bool> {
        Binding(
            get: { draft.playStyles.contains(style) },
            set: { isOn in
                if isOn {
                    draft.playStyles.insert(style)
                } else {
                    draft.playStyles.remove(style)
                }
            }
        )
    }
}

struct EditorMechanicsSection: View {
    @Binding var draft: GameDraft

    @State private var newMechanic = ""

    var body: some View {
        Section {
            ForEach(draft.mechanics, id: \.self) { mechanic in
                Text(mechanic)
            }
            .onDelete { offsets in
                draft.mechanics.remove(atOffsets: offsets)
            }

            HStack {
                TextField("Ajouter une mécanique", text: $newMechanic)
                    .submitLabel(.done)
                    .onSubmit(addMechanic)
                Button(action: addMechanic) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
                .buttonStyle(.borderless)
                .disabled(newMechanic.trimmingCharacters(in: .whitespaces).isEmpty)
                .accessibilityLabel("Ajouter la mécanique")
            }
        } header: {
            Text("Mécaniques")
        } footer: {
            Text("Par exemple : deck-building, placement d'ouvriers, bluff, draft.")
        }
    }

    private func addMechanic() {
        if draft.addMechanic(newMechanic) {
            newMechanic = ""
        }
    }
}

struct EditorStatusSection: View {
    @Binding var draft: GameDraft

    var body: some View {
        Section("Statut") {
            Picker("Statut", selection: $draft.status) {
                ForEach(GameStatus.allCases) { status in
                    Label(status.label, systemImage: status.systemImage)
                        .tag(status)
                }
            }
            if draft.status == .loaned {
                TextField("Prêté à", text: $draft.loanedTo)
                    .textInputAutocapitalization(.words)
                DatePicker("Depuis le", selection: $draft.loanedSince, displayedComponents: .date)
            }
            Toggle(isOn: $draft.isFavorite) {
                Label("Favori", systemImage: "heart")
            }
        }
    }
}

struct EditorRulesSection: View {
    @Binding var draft: GameDraft

    var body: some View {
        Section {
            TextEditor(text: $draft.rulesOverview)
                .frame(minHeight: 180)
                .accessibilityLabel("Survol des règles")
        } header: {
            Text("Survol des règles")
        } footer: {
            Text(verbatim: "Markdown : « ## Titre » pour une section, « - » ou « 1. » pour une liste, « **gras** ».")
        }
    }
}

struct EditorSetupStepsSection: View {
    @Binding var draft: GameDraft

    var body: some View {
        Section {
            ForEach($draft.setupSteps) { $step in
                TextField("Étape", text: $step.text, axis: .vertical)
            }
            .onDelete { offsets in
                draft.setupSteps.remove(atOffsets: offsets)
            }
            .onMove { offsets, destination in
                draft.setupSteps.move(fromOffsets: offsets, toOffset: destination)
            }

            Button {
                draft.setupSteps.append(SetupStep(text: ""))
            } label: {
                Label("Ajouter une étape", systemImage: "plus")
            }
        } header: {
            HStack {
                Text("Mise en place")
                Spacer()
                if draft.setupSteps.count > 1 {
                    EditButton()
                        .font(.footnote.weight(.semibold))
                }
            }
        } footer: {
            Text("Glisse une étape vers la gauche pour la supprimer. « Modifier » permet de les réordonner.")
        }
    }
}

struct EditorNotesSection: View {
    @Binding var draft: GameDraft

    var body: some View {
        Section("Notes personnelles") {
            TextEditor(text: $draft.notes)
                .frame(minHeight: 100)
                .accessibilityLabel("Notes personnelles")
        }
    }
}
