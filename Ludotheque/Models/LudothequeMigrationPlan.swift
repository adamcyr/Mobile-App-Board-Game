import SwiftData

/// Ordered list of every schema version and the stages between them.
///
/// To ship a new version: append `SchemaV2.self` to `schemas` and add a stage, e.g.
/// `.lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV2.self)`.
enum LudothequeMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SchemaV1.self]
    }

    static var stages: [MigrationStage] {
        []
    }
}
