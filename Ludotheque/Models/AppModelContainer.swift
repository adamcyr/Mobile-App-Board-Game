import SwiftData

/// Builds the app's SwiftData container from the current versioned schema.
enum AppModelContainer {
    static func make(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(versionedSchema: SchemaV1.self)
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            // iCloud sync is a planned feature; keep it explicitly off until then.
            cloudKitDatabase: .none
        )
        return try ModelContainer(
            for: schema,
            migrationPlan: LudothequeMigrationPlan.self,
            configurations: configuration
        )
    }
}
