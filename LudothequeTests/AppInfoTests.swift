import Testing
@testable import Ludotheque

struct AppInfoTests {
    @Test func formatsMarketingVersionAndBuild() {
        #expect(AppInfo.versionString(marketing: "0.1", build: "1") == "0.1 (1)")
    }

    @Test func formatsMarketingVersionWithoutBuild() {
        #expect(AppInfo.versionString(marketing: "0.1", build: nil) == "0.1")
    }

    @Test func fallsBackToDashWhenUnknown() {
        #expect(AppInfo.versionString(marketing: nil, build: "1") == "—")
        #expect(AppInfo.versionString(marketing: nil, build: nil) == "—")
    }
}
