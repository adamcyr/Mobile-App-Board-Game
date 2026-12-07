import SwiftUI

/// App settings. Backup (export / import) will live here.
struct SettingsView: View {
    var body: some View {
        NavigationStack {
            Form {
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
