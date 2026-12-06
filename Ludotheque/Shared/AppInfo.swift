import Foundation

/// Read-only information about the running app build.
enum AppInfo {
    /// The version displayed to the user, e.g. "0.1 (1)".
    static var current: String {
        versionString(
            marketing: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
            build: Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
        )
    }

    /// Formats a marketing version and a build number for display.
    static func versionString(marketing: String?, build: String?) -> String {
        switch (marketing, build) {
        case let (marketing?, build?):
            return "\(marketing) (\(build))"
        case let (marketing?, nil):
            return marketing
        default:
            return "—"
        }
    }
}
