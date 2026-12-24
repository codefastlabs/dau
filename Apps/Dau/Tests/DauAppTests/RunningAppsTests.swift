import Foundation
import Testing

@testable import Dau

@MainActor
@Suite("Waiting for an app to be gone (RunningApps)")
struct RunningAppsTests {
    private static let finder = "com.apple.finder"

    @Test("an app that does not run is gone at once, whatever the timeout")
    func notRunning() async {
        #expect(
            await RunningApps.waitUntilGone(
                "com.codefastlabs.dau.test.missing", timeout: .seconds(600)))
    }

    @Test(
        "an app that keeps running answers false once the timeout passes",
        .enabled("Finder runs") { await RunningApps.contain(finder) })
    func outlivesTimeout() async {
        #expect(await !RunningApps.waitUntilGone(Self.finder, timeout: .milliseconds(20)))
    }
}
