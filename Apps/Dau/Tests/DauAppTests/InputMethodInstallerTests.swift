import Foundation
import Testing
@testable import Dau

// The installer (D14, D16, D37) on fakes of every system interface: the order of the system
// calls, the read-backs and the failure paths. The file tests run in a temp folder.

private let imID = "com.codefastlabs.dau.inputmethod.Dau"
private let modeID = imID + ".vi"

/// One log shared by the fakes, to check the order of calls across them.
@MainActor final class Order { var log: [String] = [] }

/// Text Input Sources in memory. `log` records every call that changes something.
@MainActor
final class FakeTextInputSources: TextInputSources {
    struct Source { var entry: InputSourceEntry; var enabled: Bool }
    var all: [Source] = []
    var currentID: String?
    var log: [String] = []
    var order: Order?
    /// False: `enable` returns its status and changes nothing, as macOS may.
    var enableTakesEffect = true
    /// Enabling the parent also stores the mode, as on real Dấu
    /// (docs/internal/research/InputMethodInstall.md section 1.1).
    var enableCascadesToMode = true
    var enableStatus: OSStatus = noErr
    /// What `register` makes appear; real Dấu shows up only after `enable`.
    var registerAdds: [Source] = []
    var registerStatus: OSStatus = noErr
    /// Stored-list reads after `enable` before macOS stores Dấu as enabled, as when the
    /// user clicks Allow later; nil: never.
    var storedAfterReads: Int?
    private var storedReads = 0
    private var enableCalled = false
    /// What macOS has stored as enabled; nil follows the enabled flags.
    var stored: Set<String>?
    /// The user clicks "–" in System Settings: Dấu's entries go, stored and listed.
    func userRemovesDau() {
        stored = []
        for i in all.indices where all[i].entry.bundleID == imID { all[i].enabled = false }
        if let currentID, all.first(where: { $0.entry.id == currentID })?.entry.bundleID == imID { self.currentID = nil }
    }

    func storedEnabledIDs(bundleID: String) -> Set<String> {
        if let storedAfterReads {
            guard enableCalled else { return [] }
            storedReads += 1
            return storedReads > storedAfterReads ? [imID, modeID] : []
        }
        guard let stored else {
            return Set(all.filter { $0.entry.bundleID == bundleID && $0.enabled }.map(\.entry.id))
        }
        return stored
    }

    static func dau(enabled: Bool = false) -> [Source] {
        [Source(entry: InputSourceEntry(id: imID, bundleID: imID, isMode: false, name: "Dấu"), enabled: enabled),
         Source(entry: InputSourceEntry(id: modeID, bundleID: imID, isMode: true, name: "Dấu – Tiếng Việt"), enabled: enabled)]
    }
    static let us = Source(entry: InputSourceEntry(id: "com.apple.keylayout.US", bundleID: "com.apple.keylayout",
                                                    isMode: false, name: "U.S."), enabled: true)

    func register(_ url: URL) -> OSStatus {
        log.append("register"); order?.log.append("register")
        for s in registerAdds where !all.contains(where: { $0.entry.id == s.entry.id }) { all.append(s) }
        return registerStatus
    }

    func sources(bundleID: String, includeDisabled: Bool) -> [InputSourceEntry] {
        return all.filter { $0.entry.bundleID == bundleID && (includeDisabled || $0.enabled) }.map(\.entry)
    }

    func enable(_ id: String) -> OSStatus {
        enableCalled = true
        log.append("enable \(id)"); order?.log.append("enable \(id)")
        if enableTakesEffect, let i = all.firstIndex(where: { $0.entry.id == id }) { all[i].enabled = true }
        if enableTakesEffect, enableCascadesToMode, id == imID, let i = all.firstIndex(where: { $0.entry.id == modeID }) {
            all[i].enabled = true
        }
        return enableStatus
    }

    func current() -> InputSourceEntry? {
        all.first { $0.entry.id == currentID }?.entry
    }

}

@MainActor
final class FakeProcesses: InputMethodProcesses {
    var running = false
    /// The process exits when asked (an input method that listens for the request).
    var honoursQuit = true
    var log: [String] = []
    /// The process outlives `forceQuit` too.
    var survivesForceQuit = false
    var order: Order?

    func isRunning(bundleID: String) -> Bool { running }
    func requestQuit(bundleID: String) {
        log.append("requestQuit"); order?.log.append("requestQuit")
        if honoursQuit { running = false }
    }
    func forceQuit(bundleID: String) {
        log.append("forceQuit")
        if !survivesForceQuit { running = false }
    }
    /// The bundles `launch` was asked to start, in order.
    var launched: [URL] = []
    var launchAnswer: InputMethodLaunch = .started
    func launch(bundleURL: URL, bundleID: String) async -> InputMethodLaunch {
        log.append("launch"); order?.log.append("launch")
        launched.append(bundleURL)
        return launchAnswer
    }
}

@MainActor
final class FakeSettings: SystemSettingsControl {
    var running = false
    /// Quits when asked (false: stays, as with an unsaved-changes sheet).
    var honoursTerminate = true
    var removedFiles = 2
    var log: [String] = []
    /// Shared with the fake sources to record the order of every call.
    var order: Order?

    var isRunning: Bool { running }
    func terminate() {
        log.append("terminate"); order?.log.append("terminate")
        if honoursTerminate { running = false }
    }
    func clearKeyboardCache() -> (removed: Int, failed: Int) {
        log.append("clearCache"); order?.log.append("clearCache")
        return (removedFiles, 0)
    }
}

/// The per-app input source caches (D37): what the passes return, and what they were asked.
@MainActor
final class FakeCaches: InputSourceCaches {
    var cleared = InputSourceCacheCounts(removed: 4)
    /// What the verification pass finds (default: every cache lists Dấu).
    var checked = InputSourceCacheCounts(checked: 3)
    var markers: [String] = []
    var log: [String] = []
    var order: Order?

    func clearAll() -> InputSourceCacheCounts {
        log.append("clearCaches"); order?.log.append("clearCaches")
        return cleared
    }
    func removeCaches(notMentioning marker: String) -> InputSourceCacheCounts {
        log.append("checkCaches"); order?.log.append("checkCaches")
        markers.append(marker)
        return checked
    }
}

@MainActor
final class FakeFiles: InputMethodFiles {
    var embedded: InputMethodBundleInfo? = InputMethodBundleInfo(bundleID: imID, version: "2", shortVersion: "0.2.0", modeIDs: [modeID])
    var installed: InputMethodBundleInfo?
    var installedURL = URL(fileURLWithPath: "/tmp/does-not-matter/Input Methods/DauInputMethod.app")
    var isInstalled: Bool { installed != nil }
    var genuine = true
    var installedIsGenuine: Bool { !isInstalled || genuine }
    /// The installed copy's code equals the embedded one's at every architecture.
    var matches = false
    var installedMatchesEmbedded: Bool { isInstalled && matches }
    var installError: InputMethodInstallerError?
    var trashError: InputMethodInstallerError?
    /// Another process removes the installed bundle while the swap-only copy is staged.
    var goneDuringReplace = false
    var log: [String] = []

    func installEmbedded() throws {
        log.append("copy")
        if let installError { throw installError }
        installed = embedded
        genuine = true
        matches = true
    }

    func replaceInstalledWithEmbedded() throws -> Bool {
        log.append("copy")
        if let installError { throw installError }
        if goneDuringReplace { installed = nil }
        guard installed != nil else { return false }
        installed = embedded
        genuine = true
        matches = true
        return true
    }

    func moveInstalledToTrash() throws {
        log.append("trash")
        if let trashError { throw trashError }
        installed = nil
    }
}

/// Whether the running copy is the owner copy (D37).
@MainActor
final class FakeOwner: OwnerCopyCheck {
    var runningCopyIsOwner = true
}

@MainActor
struct Rig {
    let files = FakeFiles()
    let owner = FakeOwner()
    let tis = FakeTextInputSources()
    let processes = FakeProcesses()
    let settings = FakeSettings()
    let caches = FakeCaches()
    let installer: SystemInputMethodInstaller

    init(installed: InputMethodBundleInfo? = nil, sources: [FakeTextInputSources.Source] = [],
         removedByUserAfterPauses: Int? = nil) {
        files.installed = installed
        tis.all = sources + [FakeTextInputSources.us]
        let counter = Counter(), keyboardOpened = Counter(), pauses = Counter()
        self.counter = counter
        self.keyboardOpened = keyboardOpened
        self.pauses = pauses
        let tis = self.tis
        installer = SystemInputMethodInstaller(files: files, owner: owner, sources: tis, processes: processes,
                                               settings: settings, caches: caches,
                                               deleteSharedData: { counter.value += 1; return true },
                                               openInputSources: { keyboardOpened.value += 1 },
                                               // Yields, so a loop that waits can be cancelled.
                                               pause: { _ in
                                                   pauses.value += 1
                                                   if pauses.value == removedByUserAfterPauses { tis.userRemovesDau() }
                                                   await Task.yield()
                                               })
    }

    let counter: Counter
    /// How many times Keyboard settings were opened.
    let keyboardOpened: Counter
    /// How many times the installer paused (polled).
    let pauses: Counter
    @MainActor final class Counter { var value = 0 }
}

@MainActor
@Suite("Input method installer")
struct InputMethodInstallerTests {
    let old = InputMethodBundleInfo(bundleID: imID, version: "1", shortVersion: "0.1.0", modeIDs: [modeID])

    // MARK: Status

    @Test("status: unknown without the bundle in the app, then installed, enabled, selected")
    func status() {
        let rig = Rig()
        rig.files.embedded = nil
        #expect(rig.installer.status() == .unknown)
        rig.files.embedded = old
        #expect(rig.installer.status() == .notInstalled)
        rig.files.installed = old
        rig.tis.all = FakeTextInputSources.dau()
        #expect(rig.installer.status() == .installed(version: "0.1.0"))
        // Only the parent on: the mode is what the user types with.
        rig.tis.all[0].enabled = true
        #expect(rig.installer.status() == .installed(version: "0.1.0"))
        rig.tis.all[1].enabled = true
        #expect(rig.installer.status() == .enabled)
        rig.tis.currentID = modeID
        #expect(rig.installer.status() == .selected)
    }

    // MARK: Install

    @Test("install: copy, stop the old process, register, start the installed bundle")
    func install() async throws {
        let rig = Rig()
        let order = Order()
        rig.processes.order = order
        rig.tis.order = order
        rig.processes.running = true
        try await rig.installer.install()
        #expect(rig.files.log == ["copy"])
        #expect(order.log == ["requestQuit", "register", "launch"])
        #expect(rig.processes.launched == [rig.files.installedURL])
        #expect(rig.files.isInstalled)
        // Installing never enables or selects anything (N4).
        #expect(!rig.tis.log.contains { $0.hasPrefix("enable") || $0.hasPrefix("select") })
    }

    @Test("install: with no input method process running (the first install), nothing is started")
    func installNothingRunning() async throws {
        let rig = Rig()
        try await rig.installer.install()
        #expect(rig.tis.log == ["register"])
        #expect(rig.processes.log.isEmpty)
    }

    @Test("install: a failed registration throws and starts nothing")
    func installRegisterFails() async {
        let rig = Rig()
        rig.processes.running = true
        rig.tis.registerStatus = -50
        await #expect(throws: InputMethodInstallerError.failed("TISRegisterInputSource -50")) {
            try await rig.installer.install()
        }
        #expect(rig.processes.log == ["requestQuit"])
    }

    @Test("install: a failed or unanswered start does not fail the install", arguments: [
        InputMethodLaunch.failed(code: -10810), .timedOut,
    ])
    func installLaunchFails(answer: InputMethodLaunch) async throws {
        let rig = Rig()
        rig.processes.running = true
        rig.processes.launchAnswer = answer
        try await rig.installer.install()
        #expect(rig.processes.log == ["requestQuit", "launch"])
    }

    @Test("start: a bundle open cannot find is reported as failed with open's exit status")
    func launchMissingBundle() async {
        let missing = URL(fileURLWithPath: "/nonexistent/DauInputMethod.app")
        #expect(await SystemInputMethodProcesses().launch(bundleURL: missing, bundleID: "com.codefastlabs.dau.test.missing") == .failed(code: 1))
    }

    @Test("install: a failed copy or a bad signature stops before registering")
    func installFails() async {
        for error in [InputMethodInstallerError.invalidSignature, .failed("disk full")] {
            let rig = Rig()
            rig.files.installError = error
            await #expect(throws: error) { try await rig.installer.install() }
            #expect(rig.tis.log.isEmpty)
        }
        let rig = Rig()
        rig.files.embedded = nil
        await #expect(throws: InputMethodInstallerError.unavailable) { try await rig.installer.install() }
        #expect(rig.files.log.isEmpty)
    }

    // MARK: Enable

    /// What the caches report around one `enable`, and the calls that must follow.
    struct CacheScenario: Sendable, CustomTestStringConvertible {
        var name: String
        var cleared = InputSourceCacheCounts(removed: 4)
        var checked: InputSourceCacheCounts
        var registersAgain = false
        var testDescription: String { name }
    }

    @Test("enable: clear every app's cache, register, quit System Settings, enable the parent (read back from the stored entries), check the caches; a second register only when stale caches were found; cache failures change nothing",
          arguments: [
              CacheScenario(name: "caches listed Dấu", checked: InputSourceCacheCounts(checked: 3)),
              CacheScenario(name: "no stale cache", checked: InputSourceCacheCounts(checked: 5)),
              CacheScenario(name: "nothing readable", checked: InputSourceCacheCounts()),
              CacheScenario(name: "stale caches", checked: InputSourceCacheCounts(checked: 5, stale: 2, removed: 4),
                            registersAgain: true),
              CacheScenario(name: "caches that cannot be listed, read or removed",
                            cleared: InputSourceCacheCounts(removed: 0, failed: 7),
                            checked: InputSourceCacheCounts(checked: 1, stale: 1, removed: 0, failed: 3),
                            registersAgain: true),
          ])
    func enable(_ scenario: CacheScenario) async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau())
        rig.settings.running = true
        let order = Order()
        rig.settings.order = order
        rig.tis.order = order
        rig.caches.order = order
        rig.caches.cleared = scenario.cleared
        rig.caches.checked = scenario.checked
        rig.tis.storedAfterReads = 3
        #expect(try await rig.installer.enable() == .enabled)
        #expect(order.log == ["clearCaches", "register", "terminate", "enable \(imID)", "checkCaches"]
                + (scenario.registersAgain ? ["register"] : []))
        // System Settings' cache is one of the apps' caches: no separate clear.
        #expect(rig.settings.log == ["terminate"])
        #expect(!rig.settings.running)
        // The check looks for the installed bundle's folder and file name.
        #expect(rig.caches.markers == ["Input Methods/DauInputMethod.app"])
        #expect(rig.tis.currentID == nil)   // never selected (N4)
    }

    @Test("enable: TIS says enabled but nothing is stored → not enabled, status not enabled")
    func tisFlagIsNotEnough() async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau(enabled: true))
        rig.tis.stored = []
        rig.installer.enableTimeout = .seconds(1)
        #expect(rig.installer.status() == .installed(version: "0.1.0"))
        rig.tis.enableTakesEffect = false
        #expect(try await rig.installer.enable() == .notEnabled)
        #expect(rig.installer.status() == .installed(version: "0.1.0"))
        // A stored mode is what makes it enabled, whatever TIS lists.
        rig.tis.all[1].enabled = false
        rig.tis.stored = [imID, modeID]
        #expect(rig.installer.status() == .enabled)
    }

    @Test("enable: noErr but nothing stored before the deadline is not enabled, never success; no check, no second register")
    func enableReturnsOkButStillOff() async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau())
        rig.caches.cleared = InputSourceCacheCounts(failed: 7)
        rig.tis.enableTakesEffect = false
        rig.tis.enableStatus = noErr
        rig.installer.enableTimeout = .seconds(1)
        #expect(try await rig.installer.enable() == .notEnabled)
        #expect(rig.installer.status() == .installed(version: "0.1.0"))
        #expect(rig.caches.log == ["clearCaches"])
        #expect(rig.tis.log == ["register", "enable \(imID)"])
    }

    @Test("enable: stored during the wait (the user clicked Allow) counts")
    func enableLate() async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau())
        rig.tis.enableTakesEffect = false
        rig.tis.storedAfterReads = 40
        #expect(try await rig.installer.enable() == .enabled)
    }

    @Test("enable: System Settings not running → nothing to quit; one that will not quit does not stop it")
    func enableSettings() async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau())
        rig.tis.storedAfterReads = 1
        _ = try await rig.installer.enable()
        #expect(rig.settings.log.isEmpty)

        let stuck = Rig(installed: old, sources: FakeTextInputSources.dau())
        stuck.settings.running = true
        stuck.settings.honoursTerminate = false
        stuck.tis.storedAfterReads = 1
        #expect(try await stuck.installer.enable() == .enabled)
        #expect(stuck.settings.log == ["terminate"])
        #expect(stuck.tis.log.last == "enable \(imID)")
    }

    @Test("enable: not listed in TIS after registering → report a logout (D37), nothing else touched")
    func enableNotListed() async throws {
        let rig = Rig(installed: old)
        #expect(try await rig.installer.enable() == .notListed)
        #expect(rig.tis.log == ["register"])
        #expect(rig.settings.log.isEmpty)
        // The caches went before the register; no check, Dấu is not enabled.
        #expect(rig.caches.log == ["clearCaches"])
        // Registering makes it appear (same session, same ID): enabled normally.
        let again = Rig(installed: old)
        again.tis.registerAdds = FakeTextInputSources.dau()
        again.tis.storedAfterReads = 1
        #expect(try await again.installer.enable() == .enabled)
        #expect(again.tis.log == ["register", "enable \(imID)"])
    }

    @Test("enable: already stored as enabled → caches cleared before register and checked, no System Settings, no enable call; stale caches → one more register",
          arguments: [false, true])
    func enableAlreadyOn(stale: Bool) async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau(enabled: true))
        rig.settings.running = true
        let order = Order()
        rig.tis.order = order
        rig.caches.order = order
        if stale { rig.caches.checked = InputSourceCacheCounts(checked: 2, stale: 1, removed: 2) }
        #expect(try await rig.installer.enable() == .enabled)
        #expect(order.log == ["clearCaches", "register", "checkCaches"] + (stale ? ["register"] : []))
        #expect(rig.settings.log.isEmpty)
    }

    @Test("enable: not installed throws; nothing touched")
    func enableNotInstalled() async {
        let rig = Rig()
        await #expect(throws: InputMethodInstallerError.failed("not installed")) { try await rig.installer.enable() }
        #expect(rig.tis.log.isEmpty)
        #expect(rig.caches.log.isEmpty)
    }

    @Test("enable: cancelling during the wait throws CancellationError and reports nothing (Try Again)")
    func enableCancelled() async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau())
        rig.tis.enableTakesEffect = false
        let task = Task { try await rig.installer.enable() }
        await Task.yield()
        task.cancel()
        await #expect(throws: CancellationError.self) { try await task.value }
        // The user's pending Allow is not touched; a new run asks again.
        let again = Rig(installed: old, sources: FakeTextInputSources.dau())
        #expect(try await again.installer.enable() == .enabled)
    }

    // MARK: Reconcile (D37): the launch rule and `Dau --reconcile-input-method`

    @Test("reconcile: the owner copy replaces an installed input method whose code differs: copy, stop the old process, register, start the installed bundle; enabled state kept; build numbers are not compared",
          arguments: ["1", "2", "10"])
    func reconcileReplaces(installedVersion: String) async throws {
        let installed = InputMethodBundleInfo(bundleID: imID, version: installedVersion, shortVersion: nil, modeIDs: [modeID])
        let rig = Rig(installed: installed, sources: FakeTextInputSources.dau(enabled: true))
        let order = Order()
        rig.processes.order = order
        rig.tis.order = order
        rig.tis.currentID = modeID
        rig.processes.running = true
        #expect(try await rig.installer.reconcile() == .replaced)
        #expect(rig.files.log == ["copy"])
        #expect(order.log == ["requestQuit", "register", "launch"])
        #expect(rig.processes.launched == [rig.files.installedURL])
        // Neither enabled nor selected changes.
        #expect(rig.installer.status() == .selected)
        // A second run finds nothing to do.
        #expect(try await rig.installer.reconcile() == .alreadyCurrent)
        #expect(rig.files.log == ["copy"])
    }

    @Test("reconcile: an input method that ignores the request is ended after the timeout, then the installed bundle starts")
    func reconcileForceQuit() async throws {
        let rig = Rig(installed: old)
        rig.processes.running = true
        rig.processes.honoursQuit = false
        #expect(try await rig.installer.reconcile() == .replaced)
        #expect(rig.processes.log == ["requestQuit", "forceQuit", "launch"])
        #expect(!rig.processes.running)
    }

    @Test("reconcile: no input method process running → replaced and registered, nothing started (macOS starts it when a client needs it)")
    func reconcileNothingRunning() async throws {
        let rig = Rig(installed: old)
        #expect(try await rig.installer.reconcile() == .replaced)
        #expect(rig.tis.log == ["register"])
        #expect(rig.processes.log.isEmpty)
    }

    @Test("reconcile: an old process that outlives the forced quit is not started again")
    func reconcileStillRunning() async throws {
        let rig = Rig(installed: old)
        rig.processes.running = true
        rig.processes.honoursQuit = false
        rig.processes.survivesForceQuit = true
        #expect(try await rig.installer.reconcile() == .replaced)
        #expect(rig.processes.log == ["requestQuit", "forceQuit"])
    }

    @Test("reconcile: a failed start still reports replaced")
    func reconcileLaunchFails() async throws {
        let rig = Rig(installed: old)
        rig.processes.running = true
        rig.processes.launchAnswer = .failed(code: -10810)
        #expect(try await rig.installer.reconcile() == .replaced)
        #expect(rig.processes.log == ["requestQuit", "launch"])
    }

    @Test("reconcile: same code, nothing installed, another bundle ID, an unreadable bundle → untouched, nothing started even while the input method runs")
    func reconcileLeavesAlone() async throws {
        // An older build number with the same code is not replaced: versions are not compared.
        let same = Rig(installed: old)
        same.files.matches = true
        same.processes.running = true
        #expect(try await same.installer.reconcile() == .alreadyCurrent)
        let none = Rig()
        #expect(try await none.installer.reconcile() == .notInstalled)
        let other = Rig(installed: InputMethodBundleInfo(bundleID: "com.example.other", version: "1", shortVersion: nil, modeIDs: []))
        #expect(try await other.installer.reconcile() == .skipped("bundle ID com.example.other"))
        for rig in [same, none, other] {
            #expect(rig.files.log.isEmpty && rig.tis.log.isEmpty && rig.processes.log.isEmpty)
        }
    }

    @Test("reconcile: a wrong signature or another team is never replaced, even when the code differs (the banner asks)")
    func reconcileBadSignature() async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau(enabled: true))
        rig.files.genuine = false
        rig.processes.running = true
        #expect(try await rig.installer.reconcile() == .badSignature)
        #expect(rig.files.log.isEmpty && rig.tis.log.isEmpty && rig.processes.log.isEmpty)
        #expect(!rig.installer.installedIsGenuine())
        // The user's "Reinstall" installs.
        try await rig.installer.install()
        #expect(rig.files.log == ["copy"])
        #expect(try await rig.installer.reconcile() == .alreadyCurrent)
    }

    @Test("reconcile: the installed bundle removed by another process after the checks (uninstall, D16) is not installed again: nothing stopped, nothing registered")
    func reconcileGoneMeanwhile() async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau())
        rig.files.goneDuringReplace = true
        rig.processes.running = true
        #expect(try await rig.installer.reconcile() == .notInstalled)
        #expect(!rig.files.isInstalled)
        #expect(rig.tis.log.isEmpty && rig.processes.log.isEmpty)
        // The user's own install still installs anew.
        try await rig.installer.install()
        #expect(rig.files.isInstalled)
    }

    @Test("enable: the owner copy never turns on an installed input method with a wrong signature: needsReinstall, nothing cleared, registered or enabled; after Reinstall it enables (D37)")
    func enableRefusesBadSignature() async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau())
        rig.files.genuine = false
        rig.settings.running = true
        #expect(try await rig.installer.enable() == .needsReinstall)
        #expect(rig.tis.log.isEmpty && rig.caches.log.isEmpty && rig.settings.log.isEmpty && rig.files.log.isEmpty)
        #expect(rig.installer.status() == .installed(version: "0.1.0"))
        try await rig.installer.install()
        #expect(try await rig.installer.enable() == .enabled)
    }

    @Test("enable: a copy that is not the owner copy does not check the signature and enables (D37)")
    func enableNotOwnerDoesNotCheck() async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau())
        rig.files.genuine = false
        rig.owner.runningCopyIsOwner = false
        #expect(try await rig.installer.enable() == .enabled)
        #expect(rig.files.log.isEmpty)
    }

    @Test("reconcile: a copy that is not the owner copy does nothing, whatever is installed")
    func reconcileNotOwner() async throws {
        let differs = Rig(installed: old)
        let bad = Rig(installed: old)
        bad.files.genuine = false
        let none = Rig()
        let noBundle = Rig(installed: old)
        noBundle.files.embedded = nil
        for rig in [differs, bad, none, noBundle] {
            rig.owner.runningCopyIsOwner = false
            rig.processes.running = true
            #expect(try await rig.installer.reconcile() == .notOwnerCopy)
            #expect(rig.files.log.isEmpty && rig.tis.log.isEmpty && rig.processes.log.isEmpty)
        }
    }

    @Test("reconcile: the owner copy without an input method inside, or a failed copy, is an error; nothing registered")
    func reconcileFails() async {
        let noBundle = Rig(installed: old)
        noBundle.files.embedded = nil
        await #expect(throws: InputMethodInstallerError.unavailable) { try await noBundle.installer.reconcile() }
        let failing = Rig(installed: old)
        failing.files.installError = .invalidSignature
        await #expect(throws: InputMethodInstallerError.invalidSignature) { try await failing.installer.reconcile() }
        #expect(failing.tis.log.isEmpty && failing.processes.log.isEmpty)
    }

    @Test("a copy that is not the owner copy never copies the input method: install throws, nothing touched; enable and uninstall still work")
    func notOwnerNeverCopies() async throws {
        let rig = Rig()
        rig.owner.runningCopyIsOwner = false
        #expect(!rig.installer.isOwnerCopy)
        await #expect(throws: InputMethodInstallerError.notOwnerCopy) { try await rig.installer.install() }
        #expect(rig.files.log.isEmpty && rig.tis.log.isEmpty)

        // Installed by the owner copy: this copy enables it ("Turn On Again") without copying.
        let installed = Rig(installed: old, sources: FakeTextInputSources.dau())
        installed.owner.runningCopyIsOwner = false
        #expect(try await installed.installer.enable() == .enabled)
        #expect(installed.files.log.isEmpty)
        // And removes it once the user took it out of the input sources.
        installed.tis.userRemovesDau()
        let report = try await installed.installer.finishUninstall(deleteSettings: false)
        #expect(report.movedToTrash)
        #expect(installed.files.log == ["trash"])
    }

    // MARK: Uninstall (D16): prepare, wait for the user, finish

    @Test("prepare: opens the Input Sources list and touches nothing else, whether or not Dấu is selected")
    func prepare() async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau(enabled: true))
        rig.tis.currentID = modeID
        try await rig.installer.prepareUninstall()
        #expect(rig.keyboardOpened.value == 1)
        // No keyboard is selected for the user: "–" works for the selected source, and macOS picks one itself.
        #expect(rig.tis.log.isEmpty)
        #expect(rig.tis.currentID == modeID)
        #expect(rig.files.log.isEmpty)
        #expect(rig.processes.log.isEmpty)
        #expect(rig.counter.value == 0)
    }

    @Test("isListedInInputSources: reads the stored entries; true when it cannot tell")
    func isListed() {
        let listed = Rig(installed: old, sources: FakeTextInputSources.dau(enabled: true))
        #expect(listed.installer.isListedInInputSources())
        let notListed = Rig(installed: old, sources: FakeTextInputSources.dau(enabled: false))
        #expect(!notListed.installer.isListedInInputSources())
        listed.files.embedded = nil
        #expect(listed.installer.isListedInInputSources())
    }

    @Test("prepare: nothing to uninstall without the bundle inside the app")
    func prepareUnavailable() async {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau(enabled: true))
        rig.files.embedded = nil
        await #expect(throws: InputMethodInstallerError.unavailable) { try await rig.installer.prepareUninstall() }
        #expect(rig.keyboardOpened.value == 0)
    }

    @Test("wait: returns once the user removed Dấu from the input sources; it never disables anything itself")
    func waitUntilRemoved() async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau(enabled: true), removedByUserAfterPauses: 3)
        try await rig.installer.waitUntilRemovedFromInputSources()
        #expect(rig.pauses.value == 3)
        #expect(rig.tis.log.isEmpty)
        #expect(rig.files.log.isEmpty)
        // Already gone: no wait.
        try await rig.installer.waitUntilRemovedFromInputSources()
        #expect(rig.pauses.value == 3)
    }

    @Test("wait: cancelling ends the wait and removes nothing (Cancel Uninstall)")
    func waitCancelled() async {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau(enabled: true))
        let task = Task { try await rig.installer.waitUntilRemovedFromInputSources() }
        await Task.yield()
        task.cancel()
        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(rig.files.log.isEmpty)
        #expect(rig.counter.value == 0)
        #expect(rig.installer.status() == .enabled)
    }

    @Test("finish: refuses while Dấu is still in the stored input sources; nothing stopped, trashed or deleted")
    func finishWhileStored() async {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau(enabled: true))
        rig.processes.running = true
        await #expect(throws: InputMethodInstallerError.stillListed) {
            _ = try await rig.installer.finishUninstall(deleteSettings: true)
        }
        #expect(rig.files.log.isEmpty)
        #expect(rig.processes.log.isEmpty)
        #expect(rig.settings.log.isEmpty)
        #expect(rig.counter.value == 0)
        // Only the mode left over counts too.
        rig.tis.stored = [modeID]
        await #expect(throws: InputMethodInstallerError.stillListed) {
            _ = try await rig.installer.finishUninstall(deleteSettings: false)
        }
        #expect(rig.files.log.isEmpty)
    }

    @Test("finish: once removed → stop the input method and never start it again, Trash; data deleted only when the box is ticked", arguments: [false, true])
    func finish(deleteSettings: Bool) async throws {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau(enabled: true))
        rig.processes.running = true
        rig.tis.userRemovesDau()
        let report = try await rig.installer.finishUninstall(deleteSettings: deleteSettings)
        #expect(rig.processes.log == ["requestQuit"])
        #expect(rig.files.log == ["trash"])
        // The cache goes after the bundle, so the "+" list drops the row without a name.
        // Only System Settings' cache: the apps' caches are left alone on uninstall.
        #expect(rig.settings.log == ["clearCache"])
        #expect(rig.caches.log.isEmpty)
        #expect(report == UninstallReport(movedToTrash: true, stillEnabled: false, dataDeleted: deleteSettings))
        #expect(rig.counter.value == (deleteSettings ? 1 : 0))
        #expect(rig.installer.status() == .notInstalled)
        // TIS is not asked to disable anything.
        #expect(!rig.tis.log.contains { $0.hasPrefix("disable") })
    }

    @Test("finish: a failed trash throws and deletes no data")
    func finishTrashFails() async {
        let rig = Rig(installed: old, sources: FakeTextInputSources.dau(enabled: true))
        rig.tis.userRemovesDau()
        rig.files.trashError = .failed("trash")
        await #expect(throws: InputMethodInstallerError.failed("trash")) {
            _ = try await rig.installer.finishUninstall(deleteSettings: true)
        }
        #expect(rig.counter.value == 0)
    }

    @Test("finish: not installed (only listed before) still reports")
    func finishNotInstalled() async throws {
        let rig = Rig(sources: FakeTextInputSources.dau(enabled: true))
        rig.tis.userRemovesDau()
        let report = try await rig.installer.finishUninstall(deleteSettings: false)
        #expect(rig.files.log.isEmpty)
        #expect(!report.movedToTrash)
        #expect(!report.stillEnabled)
    }

    // MARK: Input source caches (temp folder)

    @Test("caches: every subfolder's IntlDataCache.le* goes; the root, other files and links stay; an unlistable folder fails")
    func cachesClearAll() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent("dau-caches-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: root) }
        let le = UserInputSourceCaches.prefix, kbdx = UserInputSourceCaches.index
        func write(_ path: String, _ text: String = "x") throws {
            let url = root.appendingPathComponent(path)
            try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(text.utf8).write(to: url)
        }
        try write(le); try write(kbdx)                                   // shared cache: untouched
        try write("com.apple.Keyboard-Settings.extension/\(le)")
        try write("com.apple.Keyboard-Settings.extension/\(kbdx)")
        try write("ru.keepcoder.Telegram/\(le)")
        try write("ru.keepcoder.Telegram/\(kbdx)")
        try write("ru.keepcoder.Telegram/other.db")
        try write("com.example.empty/other.db")
        let outside = fm.temporaryDirectory.appendingPathComponent("dau-caches-outside-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: outside) }
        try fm.createDirectory(at: outside, withIntermediateDirectories: true)
        try Data("x".utf8).write(to: outside.appendingPathComponent(le))
        try fm.createSymbolicLink(at: root.appendingPathComponent("link"), withDestinationURL: outside)
        let locked = root.appendingPathComponent("com.example.locked")
        try fm.createDirectory(at: locked, withIntermediateDirectories: true)
        try Data("x".utf8).write(to: locked.appendingPathComponent(le))
        #expect(chmod(locked.path, 0) == 0)
        defer { chmod(locked.path, 0o755) }

        let counts = UserInputSourceCaches(root: root).clearAll()
        #expect(counts == InputSourceCacheCounts(removed: 4, failed: 1))
        #expect(fm.fileExists(atPath: root.appendingPathComponent(le).path))
        #expect(fm.fileExists(atPath: root.appendingPathComponent(kbdx).path))
        #expect(try fm.contentsOfDirectory(atPath: root.appendingPathComponent("com.apple.Keyboard-Settings.extension").path).isEmpty)
        #expect(try fm.contentsOfDirectory(atPath: root.appendingPathComponent("ru.keepcoder.Telegram").path) == ["other.db"])
        #expect(try fm.contentsOfDirectory(atPath: root.appendingPathComponent("com.example.empty").path) == ["other.db"])
        #expect(fm.fileExists(atPath: outside.appendingPathComponent(le).path))   // not followed

        // No cache folder known, or none there: nothing done, nothing thrown.
        #expect(UserInputSourceCaches(root: nil).clearAll() == InputSourceCacheCounts())
        #expect(UserInputSourceCaches(root: root.appendingPathComponent("missing")).clearAll() == InputSourceCacheCounts())
    }

    @Test("caches: the check deletes only caches whose index lacks the bundle path; unreadable ones are skipped")
    func cachesRemoveStale() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent("dau-caches-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: root) }
        let le = UserInputSourceCaches.prefix, kbdx = UserInputSourceCaches.index
        let marker = "Input Methods/DauInputMethod.app"
        func write(_ path: String, _ text: String) throws {
            let url = root.appendingPathComponent(path)
            try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(text.utf8).write(to: url)
        }
        try write(kbdx, "\u{0}old")                                      // shared cache: never read
        try write("fresh/\(le)", "x")
        try write("fresh/\(kbdx)", "\u{0}\u{1}/Users/u/Library/\(marker)/Contents\u{0}")
        try write("stale/\(le)", "x")
        try write("stale/\(kbdx)", "\u{0}/Users/u/Library/Input Methods/DauProbeA1.app\u{0}")
        try write("staleIndexOnly/\(kbdx)", "nothing")
        try write("noIndex/\(le)", "x")
        try write("unreadable/\(le)", "x")
        try write("unreadable/\(kbdx)", "nothing")
        let unreadable = root.appendingPathComponent("unreadable/\(kbdx)")
        #expect(chmod(unreadable.path, 0) == 0)
        defer { chmod(unreadable.path, 0o644) }

        let counts = UserInputSourceCaches(root: root).removeCaches(notMentioning: marker)
        #expect(counts == InputSourceCacheCounts(checked: 3, stale: 2, removed: 3, failed: 0))
        #expect(try fm.contentsOfDirectory(atPath: root.appendingPathComponent("fresh").path).sorted() == [le, kbdx])
        #expect(try fm.contentsOfDirectory(atPath: root.appendingPathComponent("stale").path).isEmpty)
        #expect(try fm.contentsOfDirectory(atPath: root.appendingPathComponent("staleIndexOnly").path).isEmpty)
        #expect(try fm.contentsOfDirectory(atPath: root.appendingPathComponent("noIndex").path) == [le])
        #expect(try fm.contentsOfDirectory(atPath: root.appendingPathComponent("unreadable").path).sorted() == [le, kbdx])
        #expect(fm.fileExists(atPath: root.appendingPathComponent(kbdx).path))
    }

    // MARK: Files (temp folder)

    @Test("files: staged copy swapped in, quarantine cleared, old bundle gone, no staging left")
    func files() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent("dau-installer-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: root) }
        func makeBundle(_ url: URL, version: String, marker: String) throws {
            let contents = url.appendingPathComponent("Contents")
            try fm.createDirectory(at: contents.appendingPathComponent("MacOS"), withIntermediateDirectories: true)
            let info: [String: Any] = [
                "CFBundleIdentifier": imID, "CFBundleVersion": version, "CFBundleShortVersionString": "0.\(version).0",
                "ComponentInputModeDict": ["tsInputModeListKey": [modeID: [:]]],
            ]
            try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
                .write(to: contents.appendingPathComponent("Info.plist"))
            try Data(marker.utf8).write(to: contents.appendingPathComponent("MacOS/DauInputMethod"))
        }
        let embedded = root.appendingPathComponent("App/DauInputMethod.app")
        try makeBundle(embedded, version: "2", marker: "new")
        let quarantine = "0081;00000000;Safari;"
        #expect(setxattr(embedded.appendingPathComponent("Contents/MacOS/DauInputMethod").path, Quarantine.attribute,
                         quarantine, quarantine.utf8.count, 0, 0) == 0)
        let dir = root.appendingPathComponent("Input Methods")
        var verified: [URL] = []
        var trashed: [URL] = []
        var files = InputMethodBundleFiles(embeddedURL: embedded, directory: dir)
        files.verifySignature = { verified.append($0); return true }
        files.trash = { trashed.append($0); try fm.removeItem(at: $0) }

        #expect(!files.isInstalled)
        #expect(files.embedded?.vietnameseModeID == modeID)
        try files.installEmbedded()   // first install: creates the folder
        #expect(files.installed?.version == "2")

        try makeBundle(files.installedURL, version: "1", marker: "old")   // an older one is there
        #expect(files.installed?.version == "1")
        try files.installEmbedded()
        #expect(files.installed?.version == "2")   // read fresh, not from a Bundle cache
        let binary = files.installedURL.appendingPathComponent("Contents/MacOS/DauInputMethod")
        #expect(String(decoding: try Data(contentsOf: binary), as: UTF8.self) == "new")
        #expect(!Quarantine.isSet(binary))
        #expect(Quarantine.isSet(embedded.appendingPathComponent("Contents/MacOS/DauInputMethod")))   // the app's copy untouched
        #expect(try fm.contentsOfDirectory(atPath: dir.path) == ["DauInputMethod.app"])
        // The staged copy was checked, not the app's.
        #expect(verified.count == 2 && verified.allSatisfy { $0.lastPathComponent.hasPrefix(".DauInputMethod-staging-") })

        // A bad signature leaves the installed bundle as it was.
        files.verifySignature = { _ in false }
        #expect(throws: InputMethodInstallerError.invalidSignature) { try files.installEmbedded() }
        #expect(files.installed?.version == "2")
        #expect(try fm.contentsOfDirectory(atPath: dir.path) == ["DauInputMethod.app"])

        try files.moveInstalledToTrash()
        #expect(trashed.map(\.path) == [files.installedURL.path])
        #expect(!files.isInstalled)

        // No bundle inside the app.
        let missing = InputMethodBundleFiles(embeddedURL: root.appendingPathComponent("nope.app"), directory: dir)
        #expect(missing.embedded == nil)
        #expect(throws: InputMethodInstallerError.unavailable) { try missing.installEmbedded() }
        #expect(throws: InputMethodInstallerError.unavailable) { try missing.replaceInstalledWithEmbedded() }
    }

    @Test("files: the swap-only path (reconcile) replaces a bundle that is there and never installs anew: nothing installed, or removed while the copy is staged → false, nothing installed, no staging left, no folder made")
    func filesSwapOnly() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent("dau-installer-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: root) }
        func makeBundle(_ url: URL, version: String) throws {
            let contents = url.appendingPathComponent("Contents")
            try fm.createDirectory(at: contents.appendingPathComponent("MacOS"), withIntermediateDirectories: true)
            let info: [String: Any] = ["CFBundleIdentifier": imID, "CFBundleVersion": version]
            try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
                .write(to: contents.appendingPathComponent("Info.plist"))
            try Data(version.utf8).write(to: contents.appendingPathComponent("MacOS/DauInputMethod"))
        }
        let embedded = root.appendingPathComponent("App/DauInputMethod.app")
        try makeBundle(embedded, version: "2")
        let dir = root.appendingPathComponent("Input Methods")
        var files = InputMethodBundleFiles(embeddedURL: embedded, directory: dir)
        var staged = 0
        files.verifySignature = { _ in staged += 1; return true }

        // Nothing installed: nothing staged, the folder is not even made.
        #expect(try files.replaceInstalledWithEmbedded() == false)
        #expect(staged == 0)
        #expect(!fm.fileExists(atPath: dir.path))

        // An installed bundle is swapped for the embedded one.
        try makeBundle(files.installedURL, version: "1")
        #expect(try files.replaceInstalledWithEmbedded())
        #expect(files.installed?.version == "2")
        #expect(try fm.contentsOfDirectory(atPath: dir.path) == ["DauInputMethod.app"])

        // Another process removes the installed bundle after the copy was staged and
        // before the rename (the signature check runs in between): not installed again.
        try makeBundle(files.installedURL, version: "1")
        let installedURL = files.installedURL
        var stagedNames: [String] = []
        files.verifySignature = { url in
            stagedNames.append(url.lastPathComponent)
            try? fm.removeItem(at: installedURL)
            return true
        }
        #expect(try files.replaceInstalledWithEmbedded() == false)
        #expect(stagedNames.count == 1)
        #expect(!files.isInstalled)
        #expect(try fm.contentsOfDirectory(atPath: dir.path).isEmpty)

        // The user's install in the same race still installs.
        try makeBundle(files.installedURL, version: "1")
        try files.installEmbedded()
        #expect(files.installed?.version == "2")
        #expect(try fm.contentsOfDirectory(atPath: dir.path) == ["DauInputMethod.app"])
    }

    @Test("files: the staged copy and the installed copy go through the same signature check (D37)")
    func filesCheckStagedAndInstalledAlike() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent("dau-installer-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: root) }
        let embedded = root.appendingPathComponent("App/DauInputMethod.app")
        let contents = embedded.appendingPathComponent("Contents")
        try fm.createDirectory(at: contents.appendingPathComponent("MacOS"), withIntermediateDirectories: true)
        try PropertyListSerialization.data(fromPropertyList: ["CFBundleIdentifier": imID], format: .xml, options: 0)
            .write(to: contents.appendingPathComponent("Info.plist"))
        var files = InputMethodBundleFiles(embeddedURL: embedded, directory: root.appendingPathComponent("Input Methods"))
        var checked: [URL] = []
        files.verifySignature = { checked.append($0); return true }

        try files.installEmbedded()
        #expect(checked.count == 1 && checked[0].lastPathComponent.hasPrefix(".DauInputMethod-staging-"))
        #expect(files.installedIsGenuine)
        #expect(checked.count == 2 && checked[1].path == files.installedURL.path)
    }
}

@MainActor
@Suite("Tampered input method (D37)")
struct TamperedInputMethodTests {
    @Test("a copy without this app's signature shows the banner; Reinstall installs ours")
    func reinstall() async {
        let installer = FakeInputMethodInstaller(.enabled)
        installer.genuine = false
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: {})
        actions.checkInstalled()
        #expect(actions.installedTampered)
        await actions.reinstallInputMethod()
        #expect(installer.calls == ["install"])
        #expect(!actions.installedTampered)
        #expect(actions.reinstall == .idle)
    }

    @Test("a failed reinstall keeps the banner with the failure hint")
    func reinstallFails() async {
        let installer = FakeInputMethodInstaller(.enabled, failure: .invalidSignature)
        installer.genuine = false
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: {})
        actions.checkInstalled()
        await actions.reinstallInputMethod()
        #expect(actions.installedTampered)
        #expect(actions.reinstall == .failed)
    }

    @Test("launch: a copy with a wrong signature is not replaced by the launch reconcile; the banner shows (D37)")
    func launchKeepsBadCopy() async {
        let installer = FakeInputMethodInstaller(.installed(version: nil))
        installer.genuine = false
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: {})
        actions.startLaunchReconcile()
        actions.startLaunchReconcile()   // once per launch
        await actions.launchReconcileFinished()
        #expect(installer.calls == ["reconcile"])
        #expect(actions.installedTampered)
        // Every activation checks: a copy the user reinstalled clears the banner.
        installer.genuine = true
        actions.checkInstalled()
        #expect(!actions.installedTampered)
    }

    @Test("launch: a replaced copy raises no banner; a failed reconcile still checks")
    func launchReplaces() async {
        let installer = FakeInputMethodInstaller(.enabled)
        installer.reconcileOutcome = .replaced
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: {})
        actions.startLaunchReconcile()
        await actions.launchReconcileFinished()
        #expect(!actions.installedTampered)
        #expect(installer.status() == .enabled)

        let failing = FakeInputMethodInstaller(.enabled, failure: .failed("disk full"))
        failing.genuine = false
        let failingActions = InputMethodActions(installer: failing, openKeyboardSettings: {})
        failingActions.startLaunchReconcile()
        await failingActions.launchReconcileFinished()
        #expect(failingActions.installedTampered)
    }

    @Test("a copy that is not the owner copy does not check the installed input method: no banner, and Reinstall installs nothing (D37)")
    func notOwnerChecksNothing() async {
        let installer = FakeInputMethodInstaller(.enabled)
        installer.genuine = false
        installer.ownerCopy = false
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: {},
                                         shortcut: { .unknown }, englishLayout: { nil })
        actions.startLaunchReconcile()
        await actions.launchReconcileFinished()
        actions.checkInstalled()
        #expect(!actions.installedTampered)
        await actions.reinstallInputMethod()
        #expect(installer.calls == ["reconcile"])
        #expect(actions.reinstall == .idle)
        // "Turn On Again" still works from such a copy.
        installer.current = .installed(version: nil)
        #expect(await actions.enableFromBanner() == false)
        #expect(installer.calls == ["reconcile", "enable"])
        #expect(actions.banner == .enabled)
    }

    @Test("--tampered (captures): the forced banner survives the launch reconcile's check and later activations")
    func forcedBannerStays() async {
        let installer = FakeInputMethodInstaller(.enabled)
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: {})
        actions.forceTampered()
        actions.startLaunchReconcile()
        await actions.launchReconcileFinished()
        #expect(actions.installedTampered)
        actions.checkInstalled()
        #expect(actions.installedTampered)
    }

    @Test("Turn On Again on an installed copy with a wrong signature enables nothing: the Reinstall banner shows; after Reinstall, Turn On Again enables (D37)")
    func bannerEnableRefused() async {
        let installer = FakeInputMethodInstaller(.installed(version: nil))
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: {},
                                         shortcut: { .unknown }, englishLayout: { nil })
        actions.checkInstalled()
        #expect(!actions.installedTampered)
        // Replaced after the last check.
        installer.genuine = false
        #expect(await actions.enableFromBanner() == false)
        #expect(installer.status() == .installed(version: nil))
        #expect(actions.installedTampered)
        #expect(actions.banner == .idle)
        await actions.reinstallInputMethod()
        #expect(!actions.installedTampered)
        #expect(await actions.enableFromBanner() == false)
        #expect(actions.banner == .enabled)
        #expect(installer.calls == ["enable", "install", "enable"])
    }

    @Test("the real files check: nothing installed counts as genuine")
    func notInstalled() {
        let files = FakeFiles()
        #expect(files.installedIsGenuine)
        files.installed = files.embedded
        files.genuine = false
        #expect(!files.installedIsGenuine)
    }
}

@MainActor
@Suite("Uninstall flow (D16)")
struct UninstallFlowTests {
    func settle(_ condition: () -> Bool) async {
        for _ in 0..<400 where !condition() { try? await Task.sleep(for: .milliseconds(5)) }
    }

    @Test("prepare, the sheet while the user removes Dấu, then finish: nothing removed before the entry is gone; nothing is switched or restored")
    func waitsThenFinishes() async {
        let installer = FakeInputMethodInstaller(.selected)
        installer.stillListed = true
        installer.uninstallReport = UninstallReport(movedToTrash: true, stillEnabled: false, dataDeleted: true)
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: {})
        let run = Task { await actions.performUninstall(deleteSettings: true) }
        await settle { actions.isShowingUninstallSheet }
        #expect(actions.isShowingUninstallSheet)
        #expect(actions.isUninstalling)
        #expect(installer.calls == ["prepareUninstall", "wait"])
        #expect(installer.status() == .selected)

        installer.stillListed = false   // the user clicked "–"
        let outcome = await run.value
        #expect(outcome == .done(UninstallReport(movedToTrash: true, stillEnabled: false, dataDeleted: true)))
        #expect(installer.calls == ["prepareUninstall", "wait", "finish+data"])
        #expect(!actions.isShowingUninstallSheet)
        #expect(!actions.isUninstalling)
    }

    @Test("Cancel Uninstall: the sheet closes and nothing is removed or switched")
    func cancel() async {
        let installer = FakeInputMethodInstaller(.enabled)
        installer.stillListed = true
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: {})
        let run = Task { await actions.performUninstall(deleteSettings: true) }
        await settle { actions.isShowingUninstallSheet }
        actions.cancelUninstall()
        #expect(await run.value == .cancelled)
        #expect(installer.calls == ["prepareUninstall", "wait"])
        #expect(installer.status() == .enabled)
        #expect(!actions.isShowingUninstallSheet)
        #expect(!actions.isUninstalling)
        // A later uninstall starts again.
        installer.stillListed = false
        #expect(await actions.performUninstall(deleteSettings: false) == .done(UninstallReport()))
    }

    @Test("the sheet's hint follows whether Dấu is the selected input source")
    func selectedHint() async {
        let installer = FakeInputMethodInstaller(.selected)
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: {})
        #expect(!actions.dauIsSelected)
        actions.refreshDauIsSelected()
        #expect(actions.dauIsSelected)
        installer.current = .enabled   // the user chose another keyboard
        actions.refreshDauIsSelected()
        #expect(!actions.dauIsSelected)
        // The sheet reads it when it shows, and it is cleared when the sheet closes.
        installer.current = .selected
        installer.stillListed = true
        let run = Task { await actions.performUninstall(deleteSettings: false) }
        await settle { actions.isShowingUninstallSheet }
        #expect(actions.dauIsSelected)
        actions.cancelUninstall()
        _ = await run.value
        #expect(!actions.dauIsSelected)
    }

    @Test("while the sheet waits, the hint follows the selection even when no notification comes")
    func selectionPolled() async {
        let installer = FakeInputMethodInstaller(.selected)
        installer.stillListed = true
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: {})
        actions.selectionPollInterval = .milliseconds(5)
        let run = Task { await actions.performUninstall(deleteSettings: false) }
        await settle { actions.dauIsSelected }
        #expect(actions.dauIsSelected)
        installer.current = .enabled   // the user switched away; no refresh call, no notification
        await settle { !actions.dauIsSelected }
        #expect(!actions.dauIsSelected)
        installer.current = .selected   // and back
        await settle { actions.dauIsSelected }
        #expect(actions.dauIsSelected)
        actions.cancelUninstall()
        _ = await run.value
        #expect(!actions.dauIsSelected)
    }

    @Test("Dấu installed but not among the input sources: no System Settings, no sheet, straight to the removal (D16)")
    func notListedSkipsTheSheet() async {
        let installer = FakeInputMethodInstaller(.installed(version: nil))
        installer.stillListed = false
        installer.uninstallReport = UninstallReport(movedToTrash: true, stillEnabled: false, dataDeleted: true)
        var opened = 0
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: { opened += 1 }, openInputSources: { opened += 1 })
        let outcome = await actions.performUninstall(deleteSettings: true)
        #expect(outcome == .done(UninstallReport(movedToTrash: true, stillEnabled: false, dataDeleted: true)))
        #expect(installer.calls == ["finish+data"])
        #expect(opened == 0)
        #expect(!actions.isShowingUninstallSheet)
        #expect(!actions.isUninstalling)
    }

    @Test("Dấu listed: prepare (opens System Settings) and the sheet (D16)")
    func listedKeepsTheSheet() async {
        let installer = FakeInputMethodInstaller(.enabled)
        installer.stillListed = true
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: {})
        let run = Task { await actions.performUninstall(deleteSettings: false) }
        await settle { actions.isShowingUninstallSheet }
        #expect(installer.calls == ["prepareUninstall", "wait"])
        actions.cancelUninstall()
        #expect(await run.value == .cancelled)
    }

    @Test("a failed preparation or finish ends in the failure alert, no sheet left")
    func failure() async {
        let installer = FakeInputMethodInstaller(.enabled, failure: .unavailable)
        let actions = InputMethodActions(installer: installer, openKeyboardSettings: {})
        #expect(await actions.performUninstall(deleteSettings: false) == .failed)
        #expect(!actions.isShowingUninstallSheet)
        #expect(!actions.isUninstalling)
    }

    @Test("\"Mở System Settings\" on the sheet opens the Input Sources list, not the plain Keyboard pane")
    func openInputSources() {
        final class Opened { var keyboard = 0, sources = 0 }
        let opened = Opened()
        let actions = InputMethodActions(installer: FakeInputMethodInstaller(.enabled),
                                         openKeyboardSettings: { opened.keyboard += 1 },
                                         openInputSources: { opened.sources += 1 })
        actions.showInputSources()
        #expect(opened.sources == 1)
        #expect(opened.keyboard == 0)
    }
}

@MainActor
@Suite("Uninstall result alert (D16)")
struct UninstallResultAlertTests {
    private let report = UninstallReport(movedToTrash: true, stillEnabled: false, dataDeleted: true)

    @Test("With the app in the Trash, the alert says Dấu was removed and only quits")
    func appMovedToTrash() {
        let alert = UninstallAlert.done(report, appMovedToTrash: true)
        #expect(alert.messageText == String(localized: "Dấu was removed"))
        #expect(alert.buttons.map(\.title) == [String(localized: "Quit Dấu")])
        #expect(alert.informativeText.contains(String(localized: "Settings and app rules were deleted.")))
        #expect(!alert.informativeText.contains("Finder"))
    }

    @Test("Without an input method to remove, the alert names only the app")
    func onlyTheAppMoved() {
        let alert = UninstallAlert.done(UninstallReport(), appMovedToTrash: true)
        let trash = SystemUINames.system().trash
        #expect(alert.informativeText == String(localized: "The Dấu app was moved to \(trash)."))
    }

    @Test("When the app could not move itself, the alert offers Finder to drag it to the Trash")
    func appLeftBehind() {
        let alert = UninstallAlert.done(report, appMovedToTrash: false)
        #expect(alert.messageText == String(localized: "Dấu’s input method was removed"))
        #expect(alert.buttons.map(\.title) == [String(localized: "Show in Finder")])
        #expect(alert.informativeText.contains("Finder"))
    }
}

@MainActor
@Suite("Banner enable (N4)")
struct BannerEnableTests {
    final class Opened { var count = 0 }
    func settle(_ condition: () -> Bool) async {
        for _ in 0..<400 where !condition() { try? await Task.sleep(for: .milliseconds(5)) }
    }
    let control = InputSourceShortcut(keys: ["⌃", "Space"], globeKey: false)

    func actions(_ installer: FakeInputMethodInstaller, opened: Opened = Opened(),
                 shortcut: InputSourceShortcut.Reading = .unknown) -> InputMethodActions {
        let control = self.control
        return InputMethodActions(installer: installer, openKeyboardSettings: { opened.count += 1 },
                                  shortcut: { shortcut == .unknown ? .shortcut(control) : shortcut },
                                  englishLayout: { "U.S." })
    }

    @Test("Turn On Again enables and reads back; the confirmation names the real shortcut and has no undo")
    func enable() async {
        let installer = FakeInputMethodInstaller(.installed(version: nil))
        let actions = actions(installer)
        #expect(await actions.enableFromBanner() == false)
        #expect(actions.banner == .enabled)
        #expect(actions.shortcut == .shortcut(control))
        #expect(actions.englishLayout == "U.S.")
        #expect(installer.calls == ["enable"])
    }

    @Test("Hide closes the confirmation for this session")
    func dismiss() async {
        let actions = actions(FakeInputMethodInstaller(.installed(version: nil)))
        actions.dismissBanner()   // nothing to hide yet
        #expect(actions.banner == .idle)
        _ = await actions.enableFromBanner()
        #expect(actions.banner == .enabled)
        actions.dismissBanner()
        #expect(actions.banner == .idle)
    }

    @Test("waits for the user's Allow; Try Again cancels the old wait and asks again")
    func waitAndRetry() async {
        let installer = FakeInputMethodInstaller(.installed(version: nil))
        installer.enableWaits = true
        let actions = actions(installer)
        let first = Task { await actions.enableFromBanner() }
        await settle { installer.enableWaiting }
        #expect(actions.banner == .working)
        let second = Task { await actions.enableFromBanner() }
        #expect(await first.value == false)   // cancelled, left the state alone
        #expect(actions.banner == .working)
        await settle { installer.enableWaiting }
        #expect(installer.calls == ["enable", "enable"])
        installer.release = .enabled
        _ = await second.value
        #expect(actions.banner == .enabled)
    }

    @Test("macOS keeps Dấu off → the not-enabled banner (no automatic opening of System Settings); Dấu appearing clears it")
    func stillOff() async {
        let opened = Opened()
        let installer = FakeInputMethodInstaller(.installed(version: nil))
        installer.enableOutcome = .notEnabled
        let actions = actions(installer, opened: opened)
        _ = await actions.enableFromBanner()
        #expect(actions.banner == .notEnabled)
        #expect(opened.count == 0)
        actions.inputSourcesChanged(isEnabled: true)
        #expect(actions.banner == .idle)
    }

    @Test("an error shows the same banner as a wait that ended; not listed opens the onboarding")
    func errorAndNotListed() async {
        let failing = actions(FakeInputMethodInstaller(.installed(version: nil), failure: .unavailable))
        #expect(await failing.enableFromBanner() == false)
        #expect(failing.banner == .failed)

        let installer = FakeInputMethodInstaller(.installed(version: nil))
        installer.enableOutcome = .notListed
        let notListed = actions(installer)
        #expect(await notListed.enableFromBanner() == true)
        #expect(notListed.banner == .idle)
    }
}

@Suite("Input source caches")
struct UserInputSourceCachesTests {
    @Test("a folder macOS keeps closed or that vanished is skipped; no permission or other errors count as failures",
          arguments: [(NSFileReadNoSuchFileError, true), (NSFileReadNoPermissionError, false),
                      (NSFileReadUnknownError, false)])
    func closedFolder(code: Int, skipped: Bool) {
        #expect(UserInputSourceCaches.isClosedToDau(NSError(domain: NSCocoaErrorDomain, code: code)) == skipped)
    }

    @Test("a POSIX error with the same number is not taken for a closed folder")
    func otherDomain() {
        #expect(!UserInputSourceCaches.isClosedToDau(NSError(domain: NSPOSIXErrorDomain, code: NSFileReadNoSuchFileError)))
    }
}
