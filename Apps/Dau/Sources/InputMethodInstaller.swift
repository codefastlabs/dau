import AppKit
import Carbon
import DauShared
import Security
import os

// The real `InputMethodInstaller` (D14, D16, D37; docs/internal/research/InputMethodInstall.md
// sections 1–6). It talks to the system through narrow interfaces, so the order of
// operations and every failure path are tested with fakes
// (Apps/Dau/Tests/DauAppTests/InputMethodInstallerTests.swift):
// - `InputMethodFiles`: the bundle inside the app and the copy in ~/Library/Input Methods;
// - `TextInputSources`: register, enable, read back;
// - `InputMethodProcesses`: is the input method running, ask it to quit, start it;
// - `SystemSettingsControl`: System Settings' Keyboard cache and the System Settings
//   process (D37, InputMethodInstall.md sections 2 and 5);
// - `InputSourceCaches`: the input source list cache of every app (D37, InputMethodInstall.md
//   section 3);
// - `OwnerCopyCheck`: whether the running copy of Dấu is the owner copy of the installed
//   input method (D37).
//
// N4: install copies Dấu's own files; enable and uninstall run only from a button the
// user clicked ("Turn On Dấu", "Turn On Again", "Uninstall"); `reconcile` replaces Dấu's own
// bundle (D7, D37). Only the owner copy copies or replaces the input method (D37). Dấu
// never selects itself as the input source, and never switches its own input source off:
// macOS blocks that from an app, the user removes it in System Settings.

let installLogger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Dau", category: "install")

// MARK: - Interfaces

/// What the installer needs from an input method bundle's Info.plist.
struct InputMethodBundleInfo: Equatable, Sendable {
    let bundleID: String
    /// CFBundleVersion, for the log. Never compared (D37).
    let version: String?
    /// CFBundleShortVersionString, for display.
    let shortVersion: String?
    /// Input mode IDs declared in ComponentInputModeDict.
    let modeIDs: [String]

    /// The Vietnamese mode (D2, D24: "….Dau.vi").
    var vietnameseModeID: String {
        modeIDs.first { $0.hasSuffix(".vi") } ?? bundleID + ".vi"
    }
}

@MainActor
protocol InputMethodFiles {
    /// The input method shipped inside the app; nil when missing or unreadable.
    var embedded: InputMethodBundleInfo? { get }
    /// Where the input method is installed (~/Library/Input Methods/DauInputMethod.app).
    var installedURL: URL { get }
    var isInstalled: Bool { get }
    /// The installed copy's Info.plist, read fresh from disk (no Bundle cache).
    var installed: InputMethodBundleInfo? { get }
    /// False when an installed copy is there but its signature is invalid or by a team
    /// other than this app's and the previous release identity's
    /// (`InputMethodSigningTeams.installed`): replaced or modified after install. True when
    /// nothing is installed.
    var installedIsGenuine: Bool { get }
    /// The installed copy's code directory hash equals the embedded one's at every
    /// architecture (D37). False when either cannot be read.
    var installedMatchesEmbedded: Bool { get }
    /// Copies the embedded bundle to a staging folder next to the destination, clears
    /// quarantine, checks the signature, then swaps it in place in one rename (or moves
    /// it there when nothing is installed).
    func installEmbedded() throws
    /// The same, but only ever swaps with an installed bundle that is there at the
    /// rename: returns false, nothing installed and no staging folder left, when there
    /// is none. Never installs anew.
    func replaceInstalledWithEmbedded() throws -> Bool
    func moveInstalledToTrash() throws
}

/// One input source as Text Input Sources reports it.
struct InputSourceEntry: Equatable, Sendable {
    let id: String
    let bundleID: String?
    /// An input mode (kTISTypeKeyboardInputMode), as opposed to the parent input method.
    let isMode: Bool
    let name: String
}

@MainActor
protocol TextInputSources: AnyObject {
    func register(_ url: URL) -> OSStatus
    /// Sources of `bundleID`; `includeDisabled` false returns the enabled ones only.
    func sources(bundleID: String, includeDisabled: Bool) -> [InputSourceEntry]
    func enable(_ id: String) -> OSStatus
    func current() -> InputSourceEntry?
    /// The IDs of `bundleID` macOS has stored as enabled (`com.apple.inputsources`
    /// › `AppleEnabledThirdPartyInputSources`; the parent's entry has no input mode, its
    /// ID is the bundle ID). This is what the next login enables, and what the user's
    /// "–" in System Settings removes. The TIS list of this process can disagree with it
    /// for a while.
    func storedEnabledIDs(bundleID: String) -> Set<String>
}

@MainActor
protocol InputMethodProcesses: AnyObject {
    func isRunning(bundleID: String) -> Bool
    /// Darwin notification the input method exits on (`InputMethodLifecycle`).
    func requestQuit(bundleID: String)
    /// Last resort when the request is not heard (an input method older than the
    /// request): ends Dấu's own input method process, nothing else.
    func forceQuit(bundleID: String)
    /// Starts the input method bundle at `bundleURL` with no window, without the user-launch
    /// path and without making it a background task of this app; returns once the process
    /// runs, the request failed or a short wait ran out.
    func launch(bundleURL: URL, bundleID: String) async -> InputMethodLaunch
}

/// What came of starting the input method after a replace (D37).
enum InputMethodLaunch: Equatable, Sendable {
    case started
    /// `open` failed: its exit status, or the error code when it could not run.
    case failed(code: Int)
    /// No answer within `SystemInputMethodProcesses.launchTimeout`.
    case timedOut

    /// The word for the log (D8: no more than this and the code).
    var word: String {
        switch self {
        case .started: "started"
        case .failed: "failed"
        case .timedOut: "timeout"
        }
    }
}

/// What "Turn On Dấu" and uninstall need from System Settings (D37, docs/internal/research/InputMethodInstall.md
/// sections 2 and 5): the enable request is only handled when System Settings has to open the
/// Keyboard extension, and its input source cache must be rebuilt to drop a removed source.
@MainActor
protocol SystemSettingsControl: AnyObject {
    /// Deletes `com.apple.IntlDataCache.le*` in the user cache folder of System
    /// Settings' Keyboard extension (uninstall). `failed` counts files that could not be
    /// removed.
    func clearKeyboardCache() -> (removed: Int, failed: Int)
    var isRunning: Bool { get }
    /// Polite request to quit (`terminate()`, never a forced end).
    func terminate()
}

/// Counts of one pass over the input source caches, for the log.
struct InputSourceCacheCounts: Equatable, Sendable {
    /// `.kbdx` files read (verification pass only).
    var checked = 0
    /// Caches that do not list the input method (verification pass only).
    var stale = 0
    /// Cache files deleted.
    var removed = 0
    /// Folders that could not be listed, `.kbdx` files that could not be read, cache files
    /// that could not be removed. Skipped, never an error of the caller.
    var failed = 0
}

/// The input source list caches of every app (D37; docs/internal/research/InputMethodInstall.md section 3).
/// Each sandboxed app (System Settings' Keyboard
/// extension too) keeps `com.apple.IntlDataCache.le*` in its own folder of the user cache
/// folder and uses it as is, even after a relaunch; a missing cache is rebuilt from disk
/// at the next `TISRegisterInputSource`. The shared cache in the folder's root refreshes
/// itself and is never touched.
@MainActor
protocol InputSourceCaches {
    /// Deletes `com.apple.IntlDataCache.le*` in every immediate subfolder of the user
    /// cache folder.
    func clearAll() -> InputSourceCacheCounts
    /// Reads every subfolder's `com.apple.IntlDataCache.le.kbdx` that is readable and
    /// deletes the caches whose bytes do not contain `marker` (UTF-8).
    func removeCaches(notMentioning marker: String) -> InputSourceCacheCounts
}

/// Code directory hash (cdhash) of each architecture slice of a bundle's main executable,
/// keyed "<cputype>/<cpusubtype>" (a universal bundle has one per slice).
typealias CodeHashes = [String: Data]

/// Whether the running copy of Dấu is the owner copy of the installed input method (D37).
@MainActor
protocol OwnerCopyCheck {
    var runningCopyIsOwner: Bool { get }
}

// MARK: - Installer

@MainActor
final class SystemInputMethodInstaller: InputMethodInstaller {
    private let files: InputMethodFiles
    private let owner: OwnerCopyCheck
    private let sources: TextInputSources
    private let processes: InputMethodProcesses
    private let settings: SystemSettingsControl
    private let caches: InputSourceCaches
    /// Deletes the App Group data (settings, app rules); true on success.
    private let deleteSharedData: @MainActor () -> Bool
    private let pause: @MainActor (Duration) async -> Void
    private let openInputSources: @MainActor () -> Void

    /// How long `enable()` waits for macOS to store Dấu as enabled: the user needs time
    /// to read the "Allow" dialog and click it (D37).
    var enableTimeout: Duration = .seconds(60)
    /// How long System Settings has to quit on request before `enable()` goes on.
    var settingsQuitTimeout: Duration = .seconds(5)
    /// How long the input method has to quit on request before it is ended.
    var quitTimeout: Duration = .seconds(2)
    // Poll intervals, not measured: whether `kTISNotifyEnabledKeyboardInputSourcesChanged`
    // arrives after the stored list is readable is unknown (`InputMethodActions` measured
    // that it does not for the selection).
    /// How often uninstall looks for the user to have removed Dấu from the input sources.
    var removalPollInterval: Duration = .milliseconds(500)
    /// Interval of the `isRunning` polls in `quitSystemSettings` and `stopInputMethod`.
    private let pollInterval: Duration = .milliseconds(100)
    /// Interval of the stored-entry poll in `enable()`.
    private let enablePollInterval: Duration = .milliseconds(250)

    init(files: InputMethodFiles, owner: OwnerCopyCheck, sources: TextInputSources, processes: InputMethodProcesses,
         settings: SystemSettingsControl, caches: InputSourceCaches,
         deleteSharedData: @escaping @MainActor () -> Bool,
         openInputSources: @escaping @MainActor () -> Void = { SystemSettings.openInputSources() },
         pause: @escaping @MainActor (Duration) async -> Void = { try? await Task.sleep(for: $0) }) {
        self.files = files
        self.owner = owner
        self.sources = sources
        self.processes = processes
        self.settings = settings
        self.caches = caches
        self.deleteSharedData = deleteSharedData
        self.openInputSources = openInputSources
        self.pause = pause
    }

    /// The installer on the real system.
    static func standard() -> SystemInputMethodInstaller {
        SystemInputMethodInstaller(files: InputMethodBundleFiles.standard(),
                                   owner: ApplicationsOwnerCopy.standard(),
                                   sources: SystemTextInputSources(),
                                   processes: SystemInputMethodProcesses(),
                                   settings: SystemSettingsProcess(),
                                   caches: UserInputSourceCaches.standard(),
                                   deleteSharedData: SharedData.delete)
    }

    func status() -> InputMethodStatus {
        guard let embedded = files.embedded else { return .unknown }
        guard files.isInstalled else { return .notInstalled }
        let mode = embedded.vietnameseModeID
        guard isEnabled(mode, of: embedded.bundleID) else {
            return .installed(version: files.installed?.shortVersion)
        }
        return sources.current()?.id == mode ? .selected : .enabled
    }

    var isOwnerCopy: Bool { owner.runningCopyIsOwner }

    func install() async throws {
        // D37: only the owner copy copies the input method, whoever calls.
        guard owner.runningCopyIsOwner else {
            installLogger.notice("event=install-refused reason=not-owner-copy")
            throw InputMethodInstallerError.notOwnerCopy
        }
        guard let embedded = files.embedded else { throw InputMethodInstallerError.unavailable }
        try files.installEmbedded()
        installLogger.notice("event=installed version=\(embedded.version ?? "?", privacy: .public)")
        // A process still running from an older copy keeps the old code until it exits.
        let stop = await stopInputMethod(embedded.bundleID)
        let status = sources.register(files.installedURL)
        installLogger.notice("event=register status=\(status)")
        guard status == noErr else { throw InputMethodInstallerError.failed("TISRegisterInputSource \(status)") }
        if let launch = await startReplacement(after: stop, bundleID: embedded.bundleID) {
            installLogger.notice("event=install-launch result=\(launch.word, privacy: .public)")
        }
    }

    func enable() async throws -> EnableOutcome {
        guard let embedded = files.embedded else { throw InputMethodInstallerError.unavailable }
        guard files.isInstalled else { throw InputMethodInstallerError.failed("not installed") }
        // D37: Dấu never turns on an input method it knows is not its own, whoever calls;
        // the user reinstalls first. Before anything is cleared or registered. A copy
        // that is not the owner copy does not check the installed input method.
        if owner.runningCopyIsOwner, !files.installedIsGenuine {
            installLogger.error("event=enable-refused reason=bad-signature")
            return .needsReinstall
        }
        let bundleID = embedded.bundleID, mode = embedded.vietnameseModeID

        // Every app's input source cache goes right before registering: an app keeps a
        // cache built before Dấu was installed forever, and rebuilds a missing one from
        // disk at the register below, running or not (D37; System Settings' Keyboard
        // extension is one of them). As short a gap as possible: an app may rebuild it
        // in between.
        let cleared = caches.clearAll()
        installLogger.notice("event=enable-caches-cleared removed=\(cleared.removed) failed=\(cleared.failed)")

        // Always register: harmless, and what makes TIS list a bundle installed in this
        // session (D37).
        let registered = sources.register(files.installedURL)
        installLogger.notice("event=enable-register status=\(registered)")
        guard !sources.sources(bundleID: bundleID, includeDisabled: true).isEmpty else {
            installLogger.notice("event=enable-not-listed")
            return .notListed
        }

        // "Enabled" is what macOS has stored, not TIS's flag: right after register TIS
        // reports the mode enabled while the stored list is empty (InputMethodInstall.md section 4).
        if isEnabled(mode, of: bundleID) {
            installLogger.notice("event=enable-already-stored")
            refreshStaleCaches()
            return .enabled
        }

        // System Settings handles the enable request only when it builds the Keyboard
        // extension afresh: make it quit (InputMethodInstall.md section 2.1). Its cache went with the others above.
        await quitSystemSettings()

        // The parent only; macOS stores the mode with it. TISEnableInputSource sends the
        // request to System Settings and returns 0 whatever happens next.
        let storedBefore = sources.storedEnabledIDs(bundleID: bundleID)
        if !storedBefore.contains(bundleID) {
            let status = sources.enable(bundleID)
            installLogger.notice("event=enable id=\(bundleID, privacy: .public) status=\(status)")
        }

        // The status code proves nothing: wait for the stored entry (N4, N5). The user
        // may take a while to click Allow; "Try Again" cancels the wait.
        var waited: Duration = .zero
        while true {
            try Task.checkCancellation()
            if isEnabled(mode, of: bundleID) {
                installLogger.notice("event=enable-stored waited=\(waited.components.seconds)s")
                refreshStaleCaches()
                return .enabled
            }
            if waited >= enableTimeout { break }
            await pause(enablePollInterval)
            waited += enablePollInterval
        }
        installLogger.notice("event=enable-timeout waited=\(waited.components.seconds)s")
        return .notEnabled
    }

    func installedIsGenuine() -> Bool {
        let genuine = files.installedIsGenuine
        if !genuine { installLogger.error("event=installed-not-genuine") }
        return genuine
    }

    func reconcile() async throws -> ReconcileOutcome {
        guard owner.runningCopyIsOwner else { return .notOwnerCopy }
        guard let embedded = files.embedded else { throw InputMethodInstallerError.unavailable }
        guard files.isInstalled else { return .notInstalled }
        guard let installed = files.installed else {
            return .skipped("installed bundle unreadable")
        }
        guard installed.bundleID == embedded.bundleID else {
            // D37: IDs never change between versions; another identity means another
            // install, which needs the user (and a logout), not a silent swap.
            return .skipped("bundle ID \(installed.bundleID)")
        }
        // D37: a copy with a wrong signature or another team (`InputMethodSigningTeams`) is
        // never replaced silently; the "Reinstall" banner shows and the user decides.
        guard files.installedIsGenuine else {
            installLogger.error("event=reconcile-bad-signature")
            return .badSignature
        }
        guard !files.installedMatchesEmbedded else { return .alreadyCurrent }
        // Swap only: if another process uninstalled the input method since the checks
        // above (D16), nothing is installed again, stopped or registered (D37: the first
        // install is the user's).
        guard try files.replaceInstalledWithEmbedded() else {
            installLogger.notice("event=reconcile-gone")
            return .notInstalled
        }
        // The old process keeps the old code mapped: ask it to quit, register again
        // (harmless, keeps TIS current), then start the new bundle if the old one ran.
        let stop = await stopInputMethod(embedded.bundleID)
        let status = sources.register(files.installedURL)
        let launch = await startReplacement(after: stop, bundleID: embedded.bundleID)
        installLogger.notice("event=reconcile-replaced from=\(installed.version ?? "?", privacy: .public) to=\(embedded.version ?? "?", privacy: .public) register=\(status) launch=\(launch?.word ?? "none", privacy: .public)")
        return .replaced
    }

    func isListedInInputSources() -> Bool {
        guard let embedded = files.embedded else { return true }
        return !sources.storedEnabledIDs(bundleID: embedded.bundleID).isEmpty
    }

    func prepareUninstall() async throws {
        guard files.embedded != nil else { throw InputMethodInstallerError.unavailable }
        // Only opens the list: "–" works for the selected source too, and macOS selects a
        // keyboard itself when Dấu goes away (measured on macOS 27.2).
        openInputSources()
        installLogger.notice("event=uninstall-prepared")
    }

    func waitUntilRemovedFromInputSources() async throws {
        guard let embedded = files.embedded else { throw InputMethodInstallerError.unavailable }
        while true {
            try Task.checkCancellation()
            if sources.storedEnabledIDs(bundleID: embedded.bundleID).isEmpty { return }
            await pause(removalPollInterval)
        }
    }

    func finishUninstall(deleteSettings: Bool) async throws -> UninstallReport {
        guard let embedded = files.embedded else { throw InputMethodInstallerError.unavailable }
        let bundleID = embedded.bundleID
        // Only once the user removed Dấu from the list: a bundle gone before that leaves
        // an entry nobody can remove.
        let stored = sources.storedEnabledIDs(bundleID: bundleID)
        guard stored.isEmpty else {
            installLogger.error("event=uninstall-still-stored ids=\(stored.sorted(), privacy: .public)")
            throw InputMethodInstallerError.stillListed
        }
        var report = UninstallReport()

        // Move it to the Trash, then stop it: the input method quits only once its
        // bundle is gone from disk (InputMethodLifecycle), the running process keeps its
        // code mapped meanwhile.
        if files.isInstalled {
            try files.moveInstalledToTrash()
            report.movedToTrash = true
        }
        await stopInputMethod(bundleID)

        // System Settings' input source cache still holds the removed bundle: the "+"
        // list keeps a row without a name (and TIS keeps listing it) until the cache is
        // rebuilt, otherwise only a logout rebuilds it. Deleting it makes System Settings rebuild
        // it at once (D37, docs/internal/research/InputMethodInstall.md section 5.1).
        let cache = settings.clearKeyboardCache()
        installLogger.notice("event=uninstall-cache-cleared removed=\(cache.removed) failed=\(cache.failed)")

        // The App Group data, only when asked.
        if deleteSettings {
            report.dataDeleted = deleteSharedData()
        }
        // What macOS stored, not TIS's flag (it can stay true after the source is gone).
        report.stillEnabled = !sources.storedEnabledIDs(bundleID: bundleID).isEmpty
        installLogger.notice("event=uninstalled stillEnabled=\(report.stillEnabled) dataDeleted=\(report.dataDeleted)")
        return report
    }

    // MARK: Helpers

    /// The mode is among the entries macOS stored as enabled (D37, N4): not TIS's flag,
    /// which is true right after `TISRegisterInputSource`.
    private func isEnabled(_ mode: String, of bundleID: String) -> Bool {
        sources.storedEnabledIDs(bundleID: bundleID).contains(mode)
    }

    /// One pass once Dấu is enabled (D37): a cache an app rebuilt between the clearing and
    /// the register may still miss Dấu; such caches go, and one more register makes the
    /// apps rebuild them. Never throws, never changes the outcome of `enable()`.
    ///
    /// Heuristic on an undocumented format: a cache that lists the input method is taken
    /// to contain its path, ".../Input Methods/DauInputMethod.app", as UTF-8
    /// (InputMethodInstall.md section 3.2 found the bundle name in rebuilt caches; the exact
    /// bytes are not documented and may change).
    private func refreshStaleCaches() {
        let url = files.installedURL
        let marker = url.deletingLastPathComponent().lastPathComponent + "/" + url.lastPathComponent
        let pass = caches.removeCaches(notMentioning: marker)
        installLogger.notice("event=enable-caches-checked checked=\(pass.checked) stale=\(pass.stale) removed=\(pass.removed) failed=\(pass.failed)")
        guard pass.stale > 0 else { return }
        let status = sources.register(url)
        installLogger.notice("event=enable-register-again status=\(status)")
    }

    /// Asks System Settings to quit (never forced) and waits up to `settingsQuitTimeout`.
    private func quitSystemSettings() async {
        guard settings.isRunning else {
            installLogger.notice("event=enable-settings-not-running")
            return
        }
        settings.terminate()
        var waited: Duration = .zero
        while settings.isRunning, waited < settingsQuitTimeout {
            await pause(pollInterval)
            waited += pollInterval
        }
        if settings.isRunning {
            installLogger.notice("event=enable-settings-still-running")
        } else {
            installLogger.notice("event=enable-settings-quit")
        }
    }

    /// What `stopInputMethod` found and did.
    private enum InputMethodStop {
        case notRunning
        case stopped
        case stillRunning
    }

    /// Asks the input method to quit, waits up to `quitTimeout`, then ends it.
    @discardableResult
    private func stopInputMethod(_ bundleID: String) async -> InputMethodStop {
        guard processes.isRunning(bundleID: bundleID) else { return .notRunning }
        processes.requestQuit(bundleID: bundleID)
        var waited: Duration = .zero
        while waited < quitTimeout {
            await pause(pollInterval)
            waited += pollInterval
            if !processes.isRunning(bundleID: bundleID) { return .stopped }
        }
        installLogger.notice("event=quit-timeout, ending the input method")
        processes.forceQuit(bundleID: bundleID)
        for _ in 0..<10 {
            await pause(pollInterval)
            if !processes.isRunning(bundleID: bundleID) { return .stopped }
        }
        installLogger.error("event=still-running")
        return .stillRunning
    }

    /// Starts the replaced input method when a process of the old one was stopped (D37);
    /// nil when nothing was started.
    ///
    /// Otherwise macOS starts it only when a key arrives, and the keys typed while it
    /// starts reach the app raw (docs/internal/research/IMKCapabilities.md section 4.5).
    private func startReplacement(after stop: InputMethodStop, bundleID: String) async -> InputMethodLaunch? {
        guard stop == .stopped else { return nil }
        let launch = await processes.launch(bundleURL: files.installedURL, bundleID: bundleID)
        if case .failed(let code) = launch {
            installLogger.error("event=launch-failed code=\(code)")
        }
        return launch
    }
}

// MARK: - Files

/// The real bundle files. Directories are parameters so tests run on a temp folder.
struct InputMethodBundleFiles: InputMethodFiles {
    let embeddedURL: URL
    let directory: URL
    /// Signature check of the staged copy (default: `CodeSignature.isValidAndSameTeam`, a code
    /// requirement: Apple-issued certificate, this app's team, the input method's identifier).
    var verifyStaged: (URL) -> Bool = CodeSignature.isValidAndSameTeam
    /// Signature check of the installed copy (default: `CodeSignature.isDauInputMethod`, the
    /// same requirement, which also takes the previous release identity, D37).
    var verifyInstalled: (URL) -> Bool = CodeSignature.isDauInputMethod
    /// The code directory hashes of a bundle, every architecture; nil when unreadable.
    var codeHashes: (URL) -> CodeHashes? = CodeSignature.codeHashes
    /// Default: the user's Trash (`FileManager.trashItem`).
    var trash: (URL) throws -> Void = { try FileManager.default.trashItem(at: $0, resultingItemURL: nil) }

    /// The input method inside this app.
    nonisolated static let standardEmbeddedURL = Bundle.main.bundleURL.appendingPathComponent("Contents/Library/Input Methods/DauInputMethod.app")
    /// The user's Input Methods folder.
    nonisolated static let standardDirectory = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Input Methods")

    static func standard() -> InputMethodBundleFiles {
        InputMethodBundleFiles(embeddedURL: standardEmbeddedURL, directory: standardDirectory)
    }

    /// Same file name as inside the app (D37: never changes).
    var installedURL: URL { directory.appendingPathComponent(embeddedURL.lastPathComponent) }

    var embedded: InputMethodBundleInfo? { Self.info(at: embeddedURL) }
    var installed: InputMethodBundleInfo? { Self.info(at: installedURL) }
    var isInstalled: Bool {
        (try? installedURL.checkResourceIsReachable()) == true
    }
    var installedIsGenuine: Bool { !isInstalled || verifyInstalled(installedURL) }
    var installedMatchesEmbedded: Bool {
        guard let installed = codeHashes(installedURL), let embedded = codeHashes(embeddedURL) else { return false }
        return CodeSignature.sameCode(installed, embedded)
    }

    nonisolated static func info(at url: URL) -> InputMethodBundleInfo? {
        let plist = url.appendingPathComponent("Contents/Info.plist")
        guard let data = try? Data(contentsOf: plist),
              let dict = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let bundleID = dict["CFBundleIdentifier"] as? String, !bundleID.isEmpty else { return nil }
        let modes = (dict["ComponentInputModeDict"] as? [String: Any])?["tsInputModeListKey"] as? [String: Any]
        return InputMethodBundleInfo(bundleID: bundleID,
                                     version: dict["CFBundleVersion"] as? String,
                                     shortVersion: dict["CFBundleShortVersionString"] as? String,
                                     modeIDs: modes.map { $0.keys.sorted() } ?? [])
    }

    func installEmbedded() throws {
        _ = try stageAndRename(swapOnly: false)
    }

    func replaceInstalledWithEmbedded() throws -> Bool {
        try stageAndRename(swapOnly: true)
    }

    /// Stages the embedded bundle and puts it at `installedURL`. `swapOnly`: only by
    /// swapping with a bundle that is there; false when there is none. Otherwise a
    /// missing destination gets the staged copy. True when the embedded bundle is in place.
    private func stageAndRename(swapOnly: Bool) throws -> Bool {
        let fm = FileManager.default
        guard (try? embeddedURL.checkResourceIsReachable()) == true else {
            throw InputMethodInstallerError.unavailable
        }
        if swapOnly {
            // Nothing to swap with: no folder made, nothing staged.
            guard isInstalled else { return false }
        } else {
            try fm.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        // Hidden, no ".app": Text Input Sources does not pick up the staging copy.
        let staging = directory.appendingPathComponent(".DauInputMethod-staging-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: staging) }
        try fm.copyItem(at: embeddedURL, to: staging)
        Quarantine.clear(staging)
        guard verifyStaged(staging) else { throw InputMethodInstallerError.invalidSignature }
        // One atomic swap: the running process never sees half a bundle. The old bundle
        // ends up at `staging` and is removed by the defer above. The rename itself says
        // whether the destination is there (ENOENT), so nothing can slip in between a
        // check and the rename.
        if renamex_np(staging.path, installedURL.path, UInt32(RENAME_SWAP)) == 0 { return true }
        let swapError = errno
        guard swapError == ENOENT else {
            throw InputMethodInstallerError.failed("swap errno \(swapError)")
        }
        // The destination is gone (the staged copy is still there: the defer removes it).
        guard !swapOnly else { return false }
        guard renamex_np(staging.path, installedURL.path, UInt32(RENAME_EXCL)) == 0 else {
            throw InputMethodInstallerError.failed("rename errno \(errno)")
        }
        return true
    }

    func moveInstalledToTrash() throws {
        try trash(installedURL)
    }
}

/// `com.apple.quarantine` on files the app copies (D37: an unsandboxed app may clear it).
enum Quarantine {
    static let attribute = "com.apple.quarantine"

    /// Removes the attribute from `url` and everything inside it.
    static func clear(_ url: URL) {
        removexattr(url.path, attribute, XATTR_NOFOLLOW)
        guard let items = FileManager.default.enumerator(at: url, includingPropertiesForKeys: nil) else { return }
        for case let item as URL in items {
            removexattr(item.path, attribute, XATTR_NOFOLLOW)
        }
    }

    static func isSet(_ url: URL) -> Bool {
        getxattr(url.path, attribute, nil, 0, 0, XATTR_NOFOLLOW) >= 0
    }
}

/// The signing teams whose input method is Dấu's own, for a host app of `hostTeamID` (D37).
struct InputMethodSigningTeams: Equatable, Sendable {
    /// The Personal Team that signed releases before the switch to Developer ID (D6). A
    /// host of another team takes an input method of this team for an older build of
    /// itself (D37, "Danh tính phát hành trước").
    static let previousReleaseTeamID = "M58DANM3ZP"

    let hostTeamID: String

    /// The copy the app stages is its own embedded input method: the host's team only.
    var staged: [String] { [hostTeamID] }

    /// An installed input method may also be the previous release identity's.
    var installed: [String] {
        hostTeamID == Self.previousReleaseTeamID ? [hostTeamID] : [hostTeamID, Self.previousReleaseTeamID]
    }
}

/// Code signature checks of the input method before it is installed.
enum CodeSignature {
    /// Valid signature (all architectures, nested code) that chains to Apple, signed by
    /// this app's team, with the input method's identifier (D37). A requirement, not a
    /// comparison of two Team IDs: two ad-hoc signatures both have no Team ID, and a team's
    /// other code (another app of the same team) has another identifier.
    static func isValidAndSameTeam(_ url: URL) -> Bool {
        isValid(url, signedByOneOf: \.staged)
    }

    /// The same requirement, with the teams of `InputMethodSigningTeams.installed`: the
    /// check of the input method already in ~/Library/Input Methods.
    static func isDauInputMethod(_ url: URL) -> Bool {
        isValid(url, signedByOneOf: \.installed)
    }

    private static func isValid(_ url: URL, signedByOneOf teams: (InputMethodSigningTeams) -> [String]) -> Bool {
        guard let host = hostTeamID(),
              let identifier = InputMethodBundleFiles.info(at: InputMethodBundleFiles.standardEmbeddedURL)?.bundleID else {
            installLogger.error("event=signature-no-host-identity")
            return false
        }
        return isValid(url, requirement: requirementText(identifier: identifier,
                                                         teamIDs: teams(InputMethodSigningTeams(hostTeamID: host))))
    }

    /// The requirement an input method must meet: Apple-issued certificate (Developer ID
    /// or Apple Development), leaf certificate of one of `teamIDs`, `identifier`. nil when
    /// there is no team or a value cannot be quoted safely.
    static func requirementText(identifier: String, teamIDs: [String]) -> String? {
        let allowed = Set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.-_")
        func quotable(_ value: String) -> Bool { !value.isEmpty && value.allSatisfy(allowed.contains) }
        guard quotable(identifier), !teamIDs.isEmpty, teamIDs.allSatisfy(quotable) else { return nil }
        let leaves = teamIDs.map { "certificate leaf[subject.OU] = \"\($0)\"" }
        let team = leaves.count == 1 ? leaves[0] : "(" + leaves.joined(separator: " or ") + ")"
        return "anchor apple generic and identifier \"\(identifier)\" and \(team)"
    }

    /// Whether the bundle at `url` is signed with get-task-allow: a Debug build (D8: Release
    /// never has it, scripts/dev/install-app.sh checks). Read from the signature, not
    /// validated. nil when there is no readable signature: nothing is claimed (N5).
    static func hasGetTaskAllow(_ url: URL) -> Bool? {
        var code: SecStaticCode?
        var raw: CFDictionary?
        guard SecStaticCodeCreateWithPath(url as CFURL, [], &code) == errSecSuccess, let code,
              SecCodeCopySigningInformation(code, SecCSFlags(rawValue: kSecCSSigningInformation), &raw) == errSecSuccess,
              let info = raw as? [String: Any], info[kSecCodeInfoIdentifier as String] != nil
        else { return nil }
        let entitlements = info[kSecCodeInfoEntitlementsDict as String] as? [String: Any]
        return entitlements?["com.apple.security.get-task-allow"] as? Bool == true
    }

    /// `url` is validly signed (all architectures, nested code, strict) and meets
    /// `requirement`; false when there is no requirement.
    static func isValid(_ url: URL, requirement text: String?) -> Bool {
        var code: SecStaticCode?
        var requirement: SecRequirement?
        guard let text,
              SecRequirementCreateWithString(text as CFString, [], &requirement) == errSecSuccess, let requirement,
              SecStaticCodeCreateWithPath(url as CFURL, [], &code) == errSecSuccess, let code else { return false }
        let flags = SecCSFlags(rawValue: SecCSFlags.RawValue(kSecCSCheckAllArchitectures | kSecCSCheckNestedCode | kSecCSStrictValidate))
        let status = SecStaticCodeCheckValidity(code, flags, requirement)
        if status != errSecSuccess {
            let theirs = teamID(of: code)
            installLogger.error("event=signature-invalid status=\(status) theirs=\(theirs ?? "-", privacy: .public)")
        }
        return status == errSecSuccess
    }

    /// The code directory hash (cdhash) of every architecture slice of the bundle at
    /// `url` (D37). nil when the bundle, its executable or one slice's signature cannot be
    /// read (not signed): nothing is claimed about such a bundle. The hash is read, the
    /// signature is not validated here (`isValidAndSameTeam` and `isDauInputMethod` do that).
    static func codeHashes(of url: URL) -> CodeHashes? {
        guard let slices = MachOSlices.read(bundle: url), !slices.isEmpty else { return nil }
        var hashes: CodeHashes = [:]
        for slice in slices {
            // Both the type and the subtype: a file may hold two slices of one type
            // (arm64 and arm64e).
            let attributes = [kSecCodeAttributeArchitecture: NSNumber(value: slice.cpuType),
                              kSecCodeAttributeSubarchitecture: NSNumber(value: slice.cpuSubtype)] as CFDictionary
            var code: SecStaticCode?
            var info: CFDictionary?
            guard SecStaticCodeCreateWithPathAndAttributes(url as CFURL, [], attributes, &code) == errSecSuccess, let code,
                  SecCodeCopySigningInformation(code, [], &info) == errSecSuccess,
                  let hash = (info as? [String: Any])?[kSecCodeInfoUnique as String] as? Data, !hash.isEmpty else { return nil }
            hashes["\(slice.cpuType)/\(slice.cpuSubtype)"] = hash
        }
        return hashes
    }

    /// The same code at every architecture: the same slices, each with the same hash.
    /// Nothing to compare is not the same.
    static func sameCode(_ a: CodeHashes, _ b: CodeHashes) -> Bool {
        !a.isEmpty && a == b
    }

    private static func teamID(of code: SecStaticCode) -> String? {
        var info: CFDictionary?
        guard SecCodeCopySigningInformation(code, SecCSFlags(rawValue: SecCSFlags.RawValue(kSecCSSigningInformation)), &info) == errSecSuccess,
              let dict = info as? [String: Any] else { return nil }
        return dict[kSecCodeInfoTeamIdentifier as String] as? String
    }

    private static func hostTeamID() -> String? {
        var me: SecCode?
        var staticMe: SecStaticCode?
        guard SecCodeCopySelf([], &me) == errSecSuccess, let me,
              SecCodeCopyStaticCode(me, [], &staticMe) == errSecSuccess, let staticMe else { return nil }
        return teamID(of: staticMe)
    }
}

/// The architecture slices of a bundle's main executable, read from the Mach-O headers
/// (<mach-o/fat.h>, <mach-o/loader.h>), fresh from disk (no `Bundle` cache).
enum MachOSlices {
    struct Slice: Equatable, Sendable {
        let cpuType: Int32
        let cpuSubtype: Int32
    }

    /// nil when the bundle has no readable Info.plist or executable.
    static func read(bundle url: URL) -> [Slice]? {
        let plist = url.appendingPathComponent("Contents/Info.plist")
        guard let data = try? Data(contentsOf: plist),
              let dict = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let name = dict["CFBundleExecutable"] as? String, !name.isEmpty else { return nil }
        return read(executable: url.appendingPathComponent("Contents/MacOS").appendingPathComponent(name))
    }

    static func read(executable url: URL) -> [Slice]? {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? handle.close() }
        guard let header = try? handle.read(upToCount: 4096) else { return nil }
        return parse(header)
    }

    /// `header`: the first bytes of the file. A universal file lists its slices big-endian
    /// (`fat_header`, then `fat_arch` or `fat_arch_64` entries); a thin one is one slice
    /// (`mach_header`, little-endian on every Mac this runs on).
    static func parse(_ header: Data) -> [Slice]? {
        let bytes = [UInt8](header)
        func word(_ offset: Int, bigEndian: Bool) -> UInt32? {
            guard offset >= 0, offset + 4 <= bytes.count else { return nil }
            let four = bytes[offset..<offset + 4]
            return (bigEndian ? Array(four) : four.reversed()).reduce(0) { $0 << 8 | UInt32($1) }
        }
        guard let magic = word(0, bigEndian: true) else { return nil }
        switch magic {
        case 0xCAFE_BABE, 0xCAFE_BABF:
            let entrySize = magic == 0xCAFE_BABE ? 20 : 32
            guard let count = word(4, bigEndian: true), count > 0, count <= 64 else { return nil }
            var slices: [Slice] = []
            for index in 0..<Int(count) {
                guard let type = word(8 + index * entrySize, bigEndian: true),
                      let subtype = word(12 + index * entrySize, bigEndian: true) else { return nil }
                slices.append(Slice(cpuType: Int32(bitPattern: type), cpuSubtype: Int32(bitPattern: subtype)))
            }
            return slices
        case 0xCFFA_EDFE, 0xCEFA_EDFE:   // MH_MAGIC_64, MH_MAGIC as stored little-endian
            guard let type = word(4, bigEndian: false), let subtype = word(8, bigEndian: false) else { return nil }
            return [Slice(cpuType: Int32(bitPattern: type), cpuSubtype: Int32(bitPattern: subtype))]
        default:
            return nil
        }
    }
}

// MARK: - Owner copy

/// The owner copy of the installed input method (D37): the bundle with Dấu's bundle ID
/// directly inside the first of `directories` that holds one (/Applications, then
/// ~/Applications). Found by bundle ID, never by file name. The running copy is the owner
/// when its code directory hashes equal that bundle's at every architecture; the path it
/// runs from is never looked at (D37: macOS may run an app from a random path).
/// Directories and the hash readers are parameters so tests run on a temp folder.
struct ApplicationsOwnerCopy: OwnerCopyCheck {
    let bundleID: String
    let directories: [URL]
    /// The running copy's code directory hashes; nil when unreadable.
    let runningHashes: () -> CodeHashes?
    var hashes: (URL) -> CodeHashes? = CodeSignature.codeHashes

    /// /Applications, then Applications in the real home folder (the app is not sandboxed).
    nonisolated static let standardDirectories = [
        URL(fileURLWithPath: "/Applications", isDirectory: true),
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Applications", isDirectory: true),
    ]

    static func standard() -> ApplicationsOwnerCopy {
        ApplicationsOwnerCopy(bundleID: Bundle.main.bundleIdentifier ?? "",
                              directories: standardDirectories,
                              // Reads the running copy's own bundle on disk to get every
                              // architecture; where that bundle sits decides nothing.
                              runningHashes: { CodeSignature.codeHashes(of: Bundle.main.bundleURL) })
    }

    /// The bundles with `bundleID` directly inside the first directory that has one, by
    /// name. Usually one; two copies in the same folder are both candidates.
    func candidates() -> [URL] {
        guard !bundleID.isEmpty else { return [] }
        let fm = FileManager.default
        for directory in directories {
            let items = (try? fm.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.isSymbolicLinkKey])) ?? []
            let found = items.filter { item in
                // The bundle itself, not a link to one elsewhere.
                item.pathExtension == "app"
                    && (try? item.resourceValues(forKeys: [.isSymbolicLinkKey]))?.isSymbolicLink != true
                    && InputMethodBundleFiles.info(at: item)?.bundleID == bundleID
            }.sorted { $0.lastPathComponent < $1.lastPathComponent }
            if !found.isEmpty { return found }
        }
        return []
    }

    var runningCopyIsOwner: Bool {
        let candidates = candidates()
        guard !candidates.isEmpty, let running = runningHashes() else { return false }
        return candidates.contains { url in
            hashes(url).map { CodeSignature.sameCode($0, running) } ?? false
        }
    }
}

/// The App Group data (settings and app rules, `SettingsStore`).
enum SharedData {
    /// Deletes the App Group suite and the app's copy of it (`SettingsBackup`), then
    /// tells listeners. True on success.
    @MainActor
    static func delete() -> Bool {
        guard let suite = SettingsStore.appGroupIdentifier(),
              let store = SettingsStore.appGroup() else { return false }
        SettingsBackup(defaults: .standard, groupIdentifier: suite).remove()
        store.defaults.removePersistentDomain(forName: suite)
        store.postChange()
        return store.defaults.data(forKey: SettingsStore.settingsKey) == nil
    }
}

// MARK: - Text Input Sources

@MainActor
final class SystemTextInputSources: TextInputSources {
    func register(_ url: URL) -> OSStatus {
        TISRegisterInputSource(url as CFURL)
    }

    func sources(bundleID: String, includeDisabled: Bool) -> [InputSourceEntry] {
        list([kTISPropertyBundleID as String: bundleID], includeDisabled: includeDisabled).map(Self.entry)
    }

    func enable(_ id: String) -> OSStatus {
        guard let source = source(id) else { return OSStatus(paramErr) }
        return TISEnableInputSource(source)
    }

    func current() -> InputSourceEntry? {
        TISCopyCurrentKeyboardInputSource().map { Self.entry($0.takeRetainedValue()) }
    }

    func storedEnabledIDs(bundleID: String) -> Set<String> {
        Self.readStoredEnabledIDs(bundleID: bundleID)
    }

    /// Also used by the banner (`InputSourceStatus.query`), so every "is Dấu on" answer
    /// comes from the same place.
    nonisolated static func readStoredEnabledIDs(bundleID: String) -> Set<String> {
        let domain = "com.apple.inputsources" as CFString
        CFPreferencesAppSynchronize(domain)
        guard let entries = CFPreferencesCopyAppValue("AppleEnabledThirdPartyInputSources" as CFString, domain)
                as? [[String: Any]] else { return [] }
        return Set(entries.filter { $0["Bundle ID"] as? String == bundleID }
                          .map { $0["Input Mode"] as? String ?? bundleID })
    }

    private func list(_ filter: [String: Any], includeDisabled: Bool) -> [TISInputSource] {
        TISCreateInputSourceList(filter as CFDictionary, includeDisabled)?.takeRetainedValue() as? [TISInputSource] ?? []
    }

    private func source(_ id: String) -> TISInputSource? {
        list([kTISPropertyInputSourceID as String: id], includeDisabled: true).first
    }

    private static func entry(_ source: TISInputSource) -> InputSourceEntry {
        func string(_ key: CFString) -> String? {
            TISGetInputSourceProperty(source, key).map { Unmanaged<CFString>.fromOpaque($0).takeUnretainedValue() as String }
        }
        let id = string(kTISPropertyInputSourceID) ?? ""
        // A keyboard layout is named as the menu bar names it (`LayoutNames`); TIS's name
        // follows this process's language (Vietnamese), not the system's.
        let name = LayoutNames.system().displayName(sourceID: id, fallback: string(kTISPropertyLocalizedName) ?? "")
        return InputSourceEntry(id: id,
                                bundleID: string(kTISPropertyBundleID),
                                isMode: string(kTISPropertyInputSourceType) == (kTISTypeKeyboardInputMode as String),
                                name: name)
    }
}

// MARK: - Processes

@MainActor
final class SystemInputMethodProcesses: InputMethodProcesses {
    func isRunning(bundleID: String) -> Bool {
        NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).contains { !$0.isTerminated }
    }

    func requestQuit(bundleID: String) {
        InputMethodLifecycle.requestQuit(inputMethodBundleID: bundleID)
    }

    func forceQuit(bundleID: String) {
        for app in NSRunningApplication.runningApplications(withBundleIdentifier: bundleID) {
            app.forceTerminate()
        }
    }

    /// How long `launch(bundleURL:bundleID:)` waits for the input method process.
    /// `Dau --reconcile-input-method` exits right after the replace, so the wait keeps the
    /// process alive until the input method runs, and never holds it longer than this.
    static let launchTimeout: Duration = .seconds(3)

    /// The tool that asks LaunchServices to start the input method on its own behalf.
    static let openTool = URL(fileURLWithPath: "/usr/bin/open")

    /// Starts the input method through `open`, not `NSWorkspace`.
    ///
    /// macOS 27 counts a background-only app that an app starts through LaunchServices as a
    /// background task of that app: Dấu.app gets a "background tasks" item and stays in the
    /// Dock with "Stop Running in Background" after it quits. `open` is a tool, not an app,
    /// so no app owns the input method, as when the system starts it. `NSWorkspace` has no
    /// option to launch without that owner (docs/internal/research/InputMethodInstall.md
    /// section 6).
    /// With no process running, `open` sends no Apple event, so the input method takes this
    /// for a system launch (`LaunchOrigin`).
    ///
    /// `open` exits once LaunchServices has taken the request, before the process runs, so
    /// the answer is `.started` only when the process shows in `runningApplications`.
    func launch(bundleURL: URL, bundleID: String) async -> InputMethodLaunch {
        let open = Process()
        open.executableURL = Self.openTool
        // -g: leave the frontmost app in front; -j: launch hidden.
        open.arguments = ["-g", "-j", bundleURL.path]
        open.standardInput = FileHandle.nullDevice
        open.standardOutput = FileHandle.nullDevice
        open.standardError = FileHandle.nullDevice
        let requested = ContinuousClock.now
        let answer = FirstAnswer<InputMethodLaunch>()
        var observation: NSKeyValueObservation?
        let launch = await withCheckedContinuation { continuation in
            answer.wait(with: continuation)
            observation = NSWorkspace.shared.observe(\.runningApplications, options: [.initial]) { workspace, _ in
                if workspace.runningApplications.contains(where: { $0.bundleIdentifier == bundleID }) {
                    answer.give(.started)
                }
            }
            open.terminationHandler = { finished in
                if finished.terminationStatus != 0 { answer.give(.failed(code: Int(finished.terminationStatus))) }
            }
            do {
                try open.run()
            } catch {
                answer.give(.failed(code: (error as NSError).code))
            }
            Task {
                try? await Task.sleep(for: Self.launchTimeout)
                answer.give(.timedOut)
            }
        }
        observation?.invalidate()
        let waited = requested.duration(to: .now).components
        installLogger.notice("event=launch-answer result=\(launch.word, privacy: .public) ms=\(waited.seconds * 1000 + waited.attoseconds / 1_000_000_000_000_000)")
        return launch
    }
}

/// Resumes one continuation with whichever answer comes first; later answers are dropped.
private final class FirstAnswer<Value: Sendable>: Sendable {
    private let continuation = OSAllocatedUnfairLock<CheckedContinuation<Value, Never>?>(initialState: nil)

    func wait(with continuation: CheckedContinuation<Value, Never>) {
        self.continuation.withLock { $0 = continuation }
    }

    func give(_ value: Value) {
        let waiting = continuation.withLock { stored in
            defer { stored = nil }
            return stored
        }
        waiting?.resume(returning: value)
    }
}

// MARK: - System Settings

@MainActor
final class SystemSettingsProcess: SystemSettingsControl {
    static let bundleID = "com.apple.systempreferences"

    var isRunning: Bool {
        NSRunningApplication.runningApplications(withBundleIdentifier: Self.bundleID).contains { !$0.isTerminated }
    }

    func terminate() {
        for app in NSRunningApplication.runningApplications(withBundleIdentifier: Self.bundleID) {
            app.terminate()
        }
    }

    func clearKeyboardCache() -> (removed: Int, failed: Int) {
        guard let folder = Self.cacheFolder() else {
            installLogger.error("event=cache-folder-unknown")
            return (0, 0)
        }
        let fm = FileManager.default
        let names = (try? fm.contentsOfDirectory(atPath: folder.path)) ?? []
        var removed = 0, failed = 0
        for name in names where name.hasPrefix("com.apple.IntlDataCache.le") {
            do {
                try fm.removeItem(at: folder.appendingPathComponent(name))
                removed += 1
            } catch {
                failed += 1
                installLogger.error("event=cache-remove-failed name=\(name, privacy: .public) error=\(error.localizedDescription, privacy: .public)")
            }
        }
        return (removed, failed)
    }

    /// `$(getconf DARWIN_USER_CACHE_DIR)/com.apple.Keyboard-Settings.extension`.
    nonisolated static func cacheFolder() -> URL? {
        UserInputSourceCaches.userCacheFolder()?
            .appendingPathComponent("com.apple.Keyboard-Settings.extension", isDirectory: true)
    }
}

// MARK: - Input source caches

/// The real caches. `root` is a parameter so tests run on a temp folder.
struct UserInputSourceCaches: InputSourceCaches {
    static let prefix = "com.apple.IntlDataCache.le"
    static let index = prefix + ".kbdx"

    /// The user cache folder (`$(getconf DARWIN_USER_CACHE_DIR)`); nil when unknown.
    let root: URL?

    static func standard() -> UserInputSourceCaches {
        UserInputSourceCaches(root: userCacheFolder())
    }

    nonisolated static func userCacheFolder() -> URL? {
        var buffer = [CChar](repeating: 0, count: Int(PATH_MAX) + 1)
        guard confstr(_CS_DARWIN_USER_CACHE_DIR, &buffer, buffer.count) > 0 else { return nil }
        let path = String(decoding: buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }, as: UTF8.self)
        return URL(fileURLWithPath: path, isDirectory: true)
    }

    func clearAll() -> InputSourceCacheCounts {
        var counts = InputSourceCacheCounts()
        for folder in subfolders() {
            removeCacheFiles(in: folder, into: &counts)
        }
        return counts
    }

    func removeCaches(notMentioning marker: String) -> InputSourceCacheCounts {
        var counts = InputSourceCacheCounts()
        let needle = Data(marker.utf8)
        let fm = FileManager.default
        for folder in subfolders() {
            let index = folder.appendingPathComponent(Self.index)
            // Missing, or out of reach (some folders are protected): nothing to check.
            guard fm.isReadableFile(atPath: index.path) else { continue }
            let data: Data
            do {
                data = try Data(contentsOf: index, options: .mappedIfSafe)
            } catch {
                counts.failed += 1
                installLogger.error("event=cache-read-failed folder=\(folder.lastPathComponent, privacy: .public) code=\((error as NSError).code)")
                continue
            }
            counts.checked += 1
            guard data.range(of: needle) == nil else { continue }
            counts.stale += 1
            removeCacheFiles(in: folder, into: &counts)
        }
        return counts
    }

    /// Immediate subfolders of `root`, symbolic links excluded. Files in `root` itself
    /// (the shared cache) are never returned.
    private func subfolders() -> [URL] {
        guard let root else {
            installLogger.error("event=cache-folder-unknown")
            return []
        }
        do {
            return try FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey])
                .filter {
                    let values = try? $0.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])
                    return values?.isDirectory == true && values?.isSymbolicLink != true
                }
                .sorted { $0.lastPathComponent < $1.lastPathComponent }
        } catch {
            installLogger.error("event=cache-root-unlisted code=\((error as NSError).code)")
            return []
        }
    }

    /// Deletes `com.apple.IntlDataCache.le*` in `folder`; a folder that cannot be listed
    /// or a file that cannot be removed is skipped and counted as failed. Logs folder and
    /// file names only.
    private func removeCacheFiles(in folder: URL, into counts: inout InputSourceCacheCounts) {
        let fm = FileManager.default
        let names: [String]
        do {
            names = try fm.contentsOfDirectory(atPath: folder.path)
        } catch {
            counts.failed += 1
            installLogger.error("event=cache-folder-unlisted folder=\(folder.lastPathComponent, privacy: .public) code=\((error as NSError).code)")
            return
        }
        for name in names where name.hasPrefix(Self.prefix) {
            do {
                try fm.removeItem(at: folder.appendingPathComponent(name))
                counts.removed += 1
            } catch {
                counts.failed += 1
                installLogger.error("event=cache-remove-failed folder=\(folder.lastPathComponent, privacy: .public) name=\(name, privacy: .public) code=\((error as NSError).code)")
            }
        }
    }
}
