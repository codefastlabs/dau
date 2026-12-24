import Foundation
import Testing

@testable import Dau

@Suite("Changes of a preference made by another process (PreferenceChanges)")
struct PreferenceChangesTests {
    private let domain = "com.codefastlabs.dau.test.\(UUID().uuidString)"
    private let key = "List"

    private func defaults(_ arguments: String...) throws {
        let tool = Process()
        tool.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
        tool.arguments = arguments
        try tool.run()
        tool.waitUntilExit()
    }

    private func stored() -> String? {
        CFPreferencesAppSynchronize(domain as CFString)
        return CFPreferencesCopyAppValue(key as CFString, domain as CFString) as? String
    }

    @Test("a write by another process is told, and the new value can be read then")
    func otherProcess() async throws {
        defer { try? defaults("delete", domain) }
        var seen: [String?] = []
        for await _ in PreferenceChanges.stream(domain: domain, key: key, timeout: .seconds(20)) {
            seen.append(stored())
            if seen.last == "on" { break }
            if seen.count == 1 { try defaults("write", domain, key, "on") }
        }
        #expect(seen.first == .some(nil))
        #expect(seen.last == "on")
    }

    @Test("without a change it gives one element and ends after the timeout")
    func timeout() async {
        var elements = 0
        for await _ in PreferenceChanges.stream(
            domain: domain, key: key, timeout: .milliseconds(20))
        {
            elements += 1
        }
        #expect(elements == 1)
    }
}
