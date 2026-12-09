import SwiftUI

/// App settings: backup import, sample games, about.
struct SettingsView: View {
    var body: some View {
        NavigationStack {
            Form {
                BackupSection()
                SampleGamesSection()

                Section("À propos") {
                    LabeledContent("Version", value: AppInfo.current)
                }
            }
            .navigationTitle("Réglages")
        }
    }
}

#Preview {
    SettingsView()
        .modelContainer(PreviewSampleData.container)
}
