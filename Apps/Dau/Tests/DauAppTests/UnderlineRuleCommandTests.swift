import DauShared
import Foundation
import Testing

@testable import Dau

@Suite("Dau --underline-rule")
struct UnderlineRuleCommandTests {
    private static let terminal = "com.apple.Terminal"

    /// Runs `body` with a store of its own; its plist lives in the temporary directory, so it
    /// leaves nothing in ~/Library/Preferences.
    private func withStore(_ body: (SettingsStore) -> Void) throws {
        let name = FileManager.default.temporaryDirectory
            .appendingPathComponent("dau-tests-" + UUID().uuidString).path
        let defaults = try #require(UserDefaults(suiteName: name))
        defer {
            defaults.removePersistentDomain(forName: name)
            try? FileManager.default.removeItem(atPath: name + ".plist")
        }
        body(SettingsStore(defaults: defaults, suiteName: name))
    }

    private func store(_ rule: UnderlineRuleCommand.Rule, in store: SettingsStore)
        -> UnderlineRuleCommand.Report
    {
        UnderlineRuleCommand.run(.store(rule, bundleID: Self.terminal), in: store)
    }

    @Test("the request is read from the arguments after the program's own path")
    func arguments() {
        let read = UnderlineRuleCommand.request
        #expect(read(["Dau"]) == nil)
        #expect(read(["--underline-rule"]) == nil)
        #expect(read(["Dau", "--underline-rule", "a.b"]) == .read(bundleID: "a.b"))
        #expect(read(["Dau", "--underline-rule", "a.b", "on"]) == .store(.on, bundleID: "a.b"))
        #expect(read(["Dau", "--underline-rule", "a.b", "off"]) == .store(.off, bundleID: "a.b"))
        #expect(
            read(["Dau", "--underline-rule", "a.b", "none"]) == .store(.absent, bundleID: "a.b"))
        for values in [[], [""], ["--on"], ["a.b", "yes"], ["a.b", "on", "off"]] {
            #expect(read(["Dau", "--underline-rule"] + values) == .unreadable)
        }
    }

    @Test("each rule is stored and read back, and the line says which")
    func storesAndReads() throws {
        try withStore { settings in
            let read = UnderlineRuleCommand.Request.read(bundleID: Self.terminal)
            for rule in UnderlineRuleCommand.Rule.allCases + [.on, .absent] {
                let report = store(rule, in: settings)
                #expect(report.status == .done)
                #expect(report.line == "underline-rule: \(rule.rawValue)")
                #expect(UnderlineRuleCommand.run(read, in: settings) == report)
            }
        }
    }

    @Test(
        "a rule put back is the user's own, with its name and source",
        arguments: [true, false])
    func putsTheUsersRuleBack(underline: Bool) throws {
        try withStore { settings in
            var saved = DauSettings(typingMethod: .vni)
            saved.upsert(
                AppRule(
                    bundleID: Self.terminal, displayName: "Terminal", underline: underline,
                    source: .suggested))
            settings.save(saved)
            _ = store(underline ? .off : .on, in: settings)
            #expect(settings.load().rule(for: Self.terminal)?.underline == !underline)
            #expect(settings.load().rule(for: Self.terminal)?.source == .suggested)
            _ = store(underline ? .on : .off, in: settings)
            #expect(settings.load() == saved)
        }
    }

    @Test("with nothing saved before, nothing stays saved after the rule is gone")
    func leavesNothingSaved() throws {
        try withStore { settings in
            _ = store(.on, in: settings)
            #expect(settings.defaults.data(forKey: SettingsStore.settingsKey) != nil)
            _ = store(.absent, in: settings)
            #expect(settings.defaults.data(forKey: SettingsStore.settingsKey) == nil)
        }
    }

    @Test("reading a rule, or storing the one already there, saves nothing")
    func writesOnlyAChange() throws {
        try withStore { settings in
            _ = UnderlineRuleCommand.run(.read(bundleID: Self.terminal), in: settings)
            _ = store(.absent, in: settings)
            #expect(settings.defaults.data(forKey: SettingsStore.settingsKey) == nil)
        }
    }

    @Test("without an App Group, or with a command line it cannot read, the command fails")
    func failures() {
        let noGroup = UnderlineRuleCommand.run(.read(bundleID: Self.terminal), in: nil)
        #expect(noGroup.status.rawValue == 1)
        #expect(noGroup.line.hasPrefix("underline-rule: failed: "))
        let unreadable = UnderlineRuleCommand.run(.unreadable, in: nil)
        #expect(unreadable.status.rawValue == 2)
        #expect(unreadable.line == "usage: Dau --underline-rule <bundle ID> [on|off|none]")
    }
}
