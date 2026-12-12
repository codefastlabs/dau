import AppKit
import Carbon
import InputMethodKit
import os
import DauEngine
import DauShared
import DauInputMethodCore

/// One instance per client session, owning its own engine and composers: the input method
/// has no global mutable state.
///
/// Dấu has one input mode (D2), so there is no mode state: whatever mode ID IMK reports
/// (an old install may still have "….Dau.en" enabled) is handled as Vietnamese (D18).
///
/// The Objective-C name is pinned so Info.plist `InputMethodServerControllerClass` does not
/// depend on the Swift module name.
///
/// IMK calls every method here on the main thread, where the main run loop services the
/// IMKServer connection. Calls into main-actor AppKit types go through `onMain`, which
/// logs and refuses to run rather than trap if that ever stops being true (D18).
@objc(DauInputController)
final class DauInputController: IMKInputController {
    /// Re-read at activation and on every change notification.
    private var settings = SettingsStore.inputMethod.load()
    private lazy var engine = VietEngine(options: settings.engineOptions)
    /// In-place mode (D11, D20).
    private var inPlace = InPlaceComposer()
    /// Keeps the Darwin notification registration alive; dropped when the client closes.
    private var settingsObserver: SettingsChangeObserver?
    /// See `Fault`.
    private static let faults = OnceGate<Fault>()
    /// See `startObservingInputSource`.
    private var sourceObserver: InputSourceObserver?
    /// See `startObservingQuit`.
    private var quitObserver: NSObjectProtocol?
    /// When this controller was last activated (`ProcessInfo.systemUptime`).
    private var activatedAt: TimeInterval = 0
    /// Identity of the last client proxy seen, to reset when the client changes.
    private var clientID: ObjectIdentifier?
    private var activation = ClientActivation()
    private var clientApp: String { activation.app }
    private let perf = PerfLog()
    /// Underline mode (D13) for the current client, decided at activation and on settings
    /// changes, never per key.
    private var underline = false
    private var composer = MarkedComposer()
    /// The client the marked text was sent to, so a reset that arrives with another
    /// client (or none) still commits it where it is shown.
    private weak var markedClient: AnyObject?
    /// `handle` goes through `reentry.key`, every other entry point through `outsideKey`.
    private let reentry = KeyReentry()
    private var settingsReload = ChangeCoalescer()
    /// The selected input source seen last (`InputSourceChange`), nil if unknown.
    private var lastSourceID: String?

    // MARK: - Keys

    /// Runs `body` now, or right after the key, reset or reload that is running (`KeyReentry`).
    private func outsideKey(_ body: @escaping () -> Void) {
        reentry.run(body)
    }

    override func recognizedEvents(_ sender: Any!) -> Int {
        // Mouse downs reach `handle` so a click resets the word (D4, D11). The click itself
        // always goes to the app (handle returns false).
        let mask: NSEvent.EventTypeMask = [.keyDown, .leftMouseDown, .rightMouseDown, .otherMouseDown]
        return Int(truncatingIfNeeded: mask.rawValue)
    }

    override func handle(_ event: NSEvent!, client sender: Any!) -> Bool {
        guard let consumed = reentry.key({ handleOutsideReentry(event, client: sender) }) else {
            // D18: a key sent from inside a client call while the engine is borrowed goes to
            // the app untouched, and the word ends once the running body is done.
            reentry.run { [weak self] in _ = self?.resetComposition(client: sender) }
            return false
        }
        return consumed
    }

    private func handleOutsideReentry(_ event: NSEvent?, client sender: Any?) -> Bool {
        let start = PerfLog.now()
        let signpost = PerfLog.signposter.beginInterval("handle")
        defer { PerfLog.signposter.endInterval("handle", signpost) }

        // D18: IMK may pass nil or odd events (seen from the Emoji palette).
        guard let event else { return false }
        switch event.type {
        case .keyDown:
            break
        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            // Underline mode: commit the word where it is shown before the click moves
            // the cursor (D4: reset, no restore).
            let committed = resetComposition(client: sender)
            inPlace.noteEvent(at: event.timestamp)
            record(KeyResult(kind: committed ? .commit : .reset), start: start, eventTime: event.timestamp)
            return false
        default:
            return false
        }
        guard let sender, let client = sender as? IMKTextInput else {
            resetComposition()
            perf.note("client-not-text-input", app: clientApp)
            return false
        }
        if activation.keyNeedsActivation { activate(sender, cause: .firstKey) }
        noteClient(sender)

        // `characters` throws for non-key events; the type was checked above (D18).
        let route = KeyRouter.route(keyCode: event.keyCode,
                                    modifiers: event.modifierFlags,
                                    characters: event.characters)
        let timed = TimedClient(client)
        var result: KeyResult
        if underline {
            result = processMarked(route, client: timed)
        } else {
            let outcome = inPlace.handle(route, time: event.timestamp, engine: &engine, client: timed)
            result = KeyResult(consumed: outcome.consumed, kind: outcome.kind)
            #if DEBUG
            result.diag = outcome.attempt.map(ReplaceDiag.init)
            result.typedWordRead = outcome.typedWordRead
            result.typedWordReadProof = outcome.typedWordReadProof
            result.seedDiffers = outcome.seedDiffers
            result.backspaceWait = outcome.backspaceWait
            result.held = outcome.held
            result.answeredMidReplacement = outcome.answeredMidReplacement
            result.fieldLogFields = outcome.fieldLogFields
            #endif
        }
        result.selectedRangeNs = timed.selectedRangeNs
        result.insertTextNs = timed.callNs
        result.readNs = timed.readNs
        #if DEBUG
        result.waitNs = timed.waitNs
        result.probeNs = timed.probeNs
        #endif
        record(result, start: start, eventTime: event.timestamp)
        #if DEBUG
        // After the timing is recorded, so the extra selectedRange is not measured.
        if perf.enabled, let diag = result.diag { ReplaceDiag.log(diag, kind: result.kind, client: client, app: clientApp) }
        #endif
        return result.consumed
    }

    /// Outcome of one key, for the return value and the perf log.
    private struct KeyResult {
        var consumed = false
        var kind: PerfLog.Kind = .pass
        var selectedRangeNs: Int64 = -1
        var insertTextNs: Int64 = -1
        var readNs: Int64 = -1
        #if DEBUG
        /// Positions of the last replacement attempt of this key (Debug diagnostics).
        var diag: ReplaceDiag?
        /// D20 read of this key (Debug perf log).
        var typedWordRead: InPlaceComposer.TypedWordRead?
        var typedWordReadProof: InPlaceComposer.TypedWordReadProof?
        var seedDiffers: Bool?
        /// N3 "Ngoại lệ sau ⌫ chưa áp": what the wait did, and its time (Debug perf log).
        var backspaceWait: InPlaceComposer.BackspaceWait?
        var waitNs: Int64 = -1
        /// Held text: where positions count from, what the answer showed (in-place mode).
        var held: InPlaceComposer.HeldCheck?
        /// The answer was a replacement the app was still applying (`CursorTracker.caretBeforeReplacing`).
        var answeredMidReplacement = false
        /// The probe after a replacement and the field's classification (`InPlaceComposer.Outcome.fieldLogFields`).
        var fieldLogFields = ""
        /// Duration of that probe's `selectedRange`, -1 if none; not counted in `selectedRangeNs`.
        var probeNs: Int64 = -1
        #endif
    }

    /// Underline mode (D13, `MarkedComposer`).
    private func processMarked(_ route: KeyRoute, client: TimedClient) -> KeyResult {
        let outcome = composer.handle(route, engine: &engine, client: client)
        markedClient = composer.isComposing ? (client.client as AnyObject) : nil
        var result = KeyResult(consumed: outcome.consumed)
        switch outcome.call {
        case .none:
            if route == .ignore || route == .move { result.kind = .reset }
        case .setMarkedText:
            result.kind = .mark
        case .insertText:
            result.kind = .commit
        }
        return result
    }

    /// `start`: `PerfLog.now()` when `handle` began; `eventTime`: the event's `timestamp`.
    private func record(_ result: KeyResult, start: UInt64, eventTime: TimeInterval) {
        var extra = ""
        #if DEBUG
        if perf.enabled {
            // What a D20 read did on this key. Words and numbers only, never text (D8).
            if let t = result.typedWordRead {
                extra = " typed_read=\(t.trigger.rawValue) seeded=\(t.seeded ? 1 : 0)" + (result.typedWordReadProof?.logFields ?? "")
            } else {
                extra = " typed_read=none"
            }
            extra += " diff=\(result.seedDiffers.map { $0 ? "1" : "0" } ?? "-")"
            // A key that waited for the ⌫ before it: handle_ns includes wait_ns, so the
            // time without the wait is their difference (scripts/perf/perf-report.sh).
            if let wait = result.backspaceWait {
                extra += " bksp=\(wait.applied ? "applied" : "timeout") bksp_asks=\(wait.asks) bksp_wait_ns=\(result.waitNs)"
            }
            extra += result.held?.logFields ?? ""
            extra += " mid_replace=\(result.answeredMidReplacement ? 1 : 0)"
            extra += result.fieldLogFields + " probe_ns=\(result.probeNs)"
        }
        #endif
        perf.record(result.kind,
                    startNs: start,
                    eventNs: PerfLog.eventNs(eventTime),
                    handleNs: PerfLog.now() &- start,
                    selectedRangeNs: result.selectedRangeNs,
                    insertTextNs: result.insertTextNs,
                    readNs: result.readNs,
                    extra: extra,
                    app: clientApp)
    }

    // MARK: - Session state (D11 resets)

    /// Ends the word without restoring it (D4); true if text was committed. In underline mode
    /// the marked word is committed as shown, to the client it was shown in if still alive,
    /// else to `client`.
    @discardableResult
    private func resetComposition(client: Any? = nil) -> Bool {
        inPlace.reset(engine: &engine)
        guard composer.isComposing else {
            composer.abandon(engine: &engine) // resets the engine; no text to keep
            return false
        }
        let target = (markedClient as? IMKTextInput) ?? (client as? IMKTextInput)
        markedClient = nil
        guard let target else {
            // D18: no client to commit to; the app keeps or drops its marked text.
            composer.abandon(engine: &engine)
            perf.note("marked-abandoned", app: clientApp)
            return false
        }
        return composer.commit(engine: &engine, client: TimedClient(target)) == .insertText
    }

    /// Resets when the client proxy changes under this controller.
    private func noteClient(_ sender: Any) {
        let id = ObjectIdentifier(sender as AnyObject)
        if clientID != id {
            if clientID != nil {
                // The marked word (if any) is committed to the old client.
                resetComposition()
                perf.note("client-changed", app: clientApp)
            }
            clientID = id
            inPlace.activate() // a new client may give text (D20) even if the last did not
        }
    }

    override func activateServer(_ sender: Any!) {
        super.activateServer(sender)
        outsideKey { [self] in activate(sender, cause: .server) }
    }

    private enum ActivationCause {
        case server
        /// A key reached a controller IMK never activated (`ClientActivation`).
        case firstKey
    }

    private func activate(_ sender: Any?, cause: ActivationCause) {
        // A client uses this process: a user launch must not quit it (main.swift).
        NotificationCenter.default.post(name: .dauClientActivated, object: nil)
        resetComposition(client: sender)
        activatedAt = ProcessInfo.processInfo.systemUptime
        // The source this activation is for: a change notification compares with it.
        lastSourceID = readSourceID()
        inPlace.activate()
        startObservingSettings()
        startObservingInputSource()
        startObservingQuit()
        // D18: a nil sender must not keep the previous app's ID (and its underline rule).
        clientID = sender.map { ObjectIdentifier($0 as AnyObject) }
        readClientApp(sender)
        // Catch up on changes missed while no observer was registered; after `clientApp` is
        // known, so the app's rule applies (D5).
        apply(SettingsStore.inputMethod.load())
        switch cause {
        case .server: perf.note("activate", app: clientApp)
        case .firstKey: perf.note("activate-first-key", app: clientApp)
        }
        #if DEBUG
        // D8: when focus went to an app in underline mode is typing metadata, so Release
        // logs nothing per activation.
        if underline {
            settingsLogger.notice("event=underline-on app=\(self.clientApp, privacy: .public)")
        }
        #endif
    }

    /// One `bundleIdentifier()` call per activation (N3); `ClientActivation` picks the app.
    private func readClientApp(_ sender: Any?) {
        activation.activate(
            clientBundleID: { (sender as? IMKTextInput)?.bundleIdentifier() },
            frontmost: { onMain(.frontmostApp) { NSWorkspace.shared.frontmostApplication?.bundleIdentifier } ?? nil })
        if activation.appSource == .frontmost {
            perf.note("client-bundle-id-frontmost", app: clientApp)
        }
    }

    override func deactivateServer(_ sender: Any!) {
        outsideKey { [self] in
            _ = resetComposition(client: sender)
            perf.note("deactivate", app: clientApp)
        }
        super.deactivateServer(sender)
    }

    /// The client wants the composition ended now (click elsewhere, focus change…). super is
    /// not called: its default would insert `composedString`, which Dấu does not use.
    override func commitComposition(_ sender: Any!) {
        outsideKey { [self] in
            _ = resetComposition(client: sender)
            perf.note("commit-composition", app: clientApp)
        }
    }

    override func inputControllerWillClose() {
        outsideKey { [self] in _ = resetComposition() }
        settingsObserver = nil
        sourceObserver = nil
        if let quitObserver { NotificationCenter.default.removeObserver(quitObserver) }
        quitObserver = nil
        super.inputControllerWillClose()
    }

    // MARK: - Quit requested by the host app (upgrade, uninstall)

    /// The process is about to exit (main.swift): end the word like any reset (D4), so a
    /// marked word is committed rather than left to a process that is gone.
    private func startObservingQuit() {
        guard quitObserver == nil else { return }
        let target = WeakController(self)
        quitObserver = NotificationCenter.default.addObserver(
            forName: .dauQuitRequested, object: nil, queue: nil) { _ in
            guard DauInputController.isOnMain(.quitRequest) else { return }
            target.controller?.quitRequested()
        }
    }

    private func quitRequested() {
        outsideKey { [self] in
            let committed = resetComposition(client: client() as Any?)
            if committed { perf.note("quit-commit", app: clientApp) }
        }
    }

    // MARK: - Input source changes IMK may not report

    /// Ends the word on a switch of input source that IMK does not report with
    /// `deactivateServer`/`activateServer` (Architecture.md, "Đổi nguồn đầu vào không qua
    /// `activateServer`"). `InputSourceChange` tells a real switch; a notification right
    /// after this controller's own activation is its echo (`activationEcho`) and is ignored,
    /// so keys typed right after a switch keep their word.
    private func startObservingInputSource() {
        guard sourceObserver == nil else { return }
        let target = WeakController(self)
        sourceObserver = InputSourceObserver {
            guard DauInputController.isOnMain(.inputSourceChange) else { return }
            target.controller?.inputSourceDidChange()
        }
    }

    /// Notifications this soon after an activation are taken as the echo of the switch
    /// that caused it.
    static let activationEcho: TimeInterval = 0.5

    /// One TIS read (`InputSourceChange.currentSourceID`). Without an ID every source
    /// notification ends the word, so a nil read is a fault of Dấu.
    private func readSourceID() -> String? {
        let id = InputSourceChange.currentSourceID()
        if id == nil, Self.faults.firstTime(.sourceUnread) {
            settingsLogger.error("event=source-unread")
        }
        return id
    }

    private func inputSourceDidChange() {
        outsideKey { [self] in
            let current = readSourceID()
            let ends = InputSourceChange.endsWord(previous: lastSourceID, current: current,
                                                  ownBundleID: Bundle.main.bundleIdentifier)
            lastSourceID = current
            let now = ProcessInfo.processInfo.systemUptime
            // Debug only (PerfLog): a notification that changed nothing, kept so a run can
            // tell "never delivered" from "delivered and ignored".
            if !ends, engine.isComposing || composer.isComposing {
                perf.note("source-unchanged-kept", app: clientApp)
            }
            guard ends, now - activatedAt >= Self.activationEcho else { return }
            let hadWord = engine.isComposing || composer.isComposing
            resetComposition(client: client() as Any?)
            if hadWord { perf.note("source-changed-reset", app: clientApp) }
        }
    }

    // MARK: - Shared settings

    /// Registers for the settings change notification once per controller; each controller
    /// re-reads the store itself, so no registry of live controllers is needed.
    private func startObservingSettings() {
        guard settingsObserver == nil else { return }
        let target = WeakController(self)
        // Delivered on the main queue, where IMK also calls this controller, so the
        // engine is never touched from two threads.
        settingsObserver = SettingsStore.inputMethod.observeChanges(on: .main) {
            guard DauInputController.isOnMain(.settingsChange) else { return }
            target.controller?.settingsDidChange()
        }
        if settingsObserver == nil, Self.faults.firstTime(.observeFailed) {
            settingsLogger.error("event=observe-failed (changes apply at next activation)")
        }
    }

    /// Changes that come in a burst are read once (`ChangeCoalescer`).
    private func settingsDidChange() {
        guard settingsReload.noteChange() else { return }
        let target = WeakController(self)
        DispatchQueue.main.asyncAfter(deadline: .now() + ChangeCoalescer.delay) {
            guard DauInputController.isOnMain(.settingsReload) else { return }
            target.controller?.reloadSettings()
        }
    }

    private func reloadSettings() {
        settingsReload.willReload()
        outsideKey { [self] in apply(SettingsStore.inputMethod.load()) }
    }

    /// Applies new settings to this controller. A change of engine options in the middle
    /// of a word drops the word first (`EngineSettings.apply`).
    private func apply(_ new: DauSettings) {
        let newUnderline = UnderlineMode.isOn(settings: new, bundleID: clientApp,
                                              debugForced: Self.debugForcedUnderline())
        if newUnderline != underline || new.engineOptions != engine.options {
            // D4: a settings change ends the word without restoring it; a marked word is
            // committed as shown before the engine is reset or the mode switches.
            resetComposition(client: client() as Any?)
        }
        settings = new
        underline = newUnderline
        if EngineSettings.apply(new, to: &engine) {
            inPlace.reset(engine: &engine)
            perf.note("options-changed", app: clientApp)
        }
        // D20 "Thêm dấu cho từ đã gõ" (D15: on by default). Read here, never per key.
        inPlace.addMarksEnabled = new.addMarksToTypedWords
    }

    /// Bundle IDs forced into underline mode for trials (`UnderlineMode.debugForceKey`).
    private static func debugForcedUnderline() -> [String] {
        debugList(UnderlineMode.debugForceKey)
    }

    /// Debug builds only: the array of bundle IDs under global defaults key `key`. Read at
    /// activation and on settings changes, never per key. Release builds read nothing.
    private static func debugList(_ key: String) -> [String] {
        #if DEBUG
        let any = kCFPreferencesAnyApplication
        // Pick up a `defaults write -g` made since the last read.
        CFPreferencesAppSynchronize(any)
        let value = CFPreferencesCopyAppValue(key as CFString, any)
        return (value as? [Any])?.compactMap { $0 as? String } ?? []
        #else
        return []
        #endif
    }

    // MARK: - Input mode (D2)

    /// IMK reports the selected input mode here. Dấu has one mode (D2), so any value, even an
    /// old "….Dau.en" ID or garbage, only ends the word without a restore (D4, D18).
    override func setValue(_ value: Any!, forTag tag: Int, client sender: Any!) {
        // D18: a nil value carries nothing to store; super is not given it.
        if let value { super.setValue(value, forTag: tag, client: sender) }
        guard tag == kTextServiceInputModePropertyTag else { return }
        outsideKey { [self] in _ = resetComposition(client: sender) }
    }

    // MARK: - Input menu

    override func menu() -> NSMenu! {
        let menu = buildMenu()
        logMenuRequest(built: menu != nil)
        return menu
    }

    /// Without a menu, macOS shows only a dimmed placeholder row under the "Dấu" heading.
    /// Release logs only that failure, with no app (D8).
    private func logMenuRequest(built: Bool) {
        let onMainThread = Thread.isMainThread
        if !built, Self.faults.firstTime(.menuNil) {
            settingsLogger.error("event=menu-nil main=\(onMainThread ? 1 : 0, privacy: .public)")
        }
        #if DEBUG
        settingsLogger.notice("event=menu built=\(built ? 1 : 0, privacy: .public) main=\(onMainThread ? 1 : 0, privacy: .public) app=\(self.clientApp, privacy: .public)")
        #endif
    }

    private func buildMenu() -> NSMenu? {
        let current = settings.typingMethod
        return onMain(.menu) { () -> NSMenu in
            // The system puts these under its own "Dấu" heading and ends the input menu
            // with its "Open Keyboard Settings…": no heading of ours, no item of ours for
            // Keyboard settings (N1; artboard Main).
            let menu = NSMenu()
            menu.autoenablesItems = false
            let methods: [(String, DauSettings.TypingMethod, Selector)] = [
                (String(localized: "Telex", comment: "Input menu: typing method name."), .telex, #selector(selectTelex(_:))),
                (String(localized: "VNI", comment: "Input menu: typing method name."), .vni, #selector(selectVNI(_:))),
                (String(localized: "Simple Telex", comment: "Input menu: typing method name (D29)."), .simpleTelex, #selector(selectSimpleTelex(_:))),
            ]
            for (title, method, action) in methods {
                let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
                item.state = method == current ? .on : .off
                menu.addItem(item)
            }
            menu.addItem(.separator())
            menu.addItem(NSMenuItem(title: String(localized: "Dấu Settings…", comment: "Input menu: opens the Dấu app (Settings window)."),
                                    action: #selector(openHostApp(_:)), keyEquivalent: ""))
            return menu
        }
    }

    // IMK calls menu actions on the controller with an info dictionary as the argument
    // (kIMKCommandMenuItemName, kIMKCommandClientName); it is not needed here.
    @objc func selectTelex(_ sender: Any?) { selectOnMain(.telex) }
    @objc func selectVNI(_ sender: Any?) { selectOnMain(.vni) }
    @objc func selectSimpleTelex(_ sender: Any?) { selectOnMain(.simpleTelex) }

    /// Menu actions run on the main thread only (D18); anywhere else they do nothing.
    private func selectOnMain(_ method: DauSettings.TypingMethod) {
        // The non-Sendable controller enters the @MainActor closure; `onMain` runs the
        // closure only when already on the main thread.
        nonisolated(unsafe) let controller = self
        _ = onMain(.selectMethod) { controller.setTypingMethod(method) }
    }

    /// Writes through the shared store, so the Settings app (and every other controller)
    /// reloads from the change notification.
    private func setTypingMethod(_ method: DauSettings.TypingMethod) {
        let store = SettingsStore.inputMethod
        var new = store.load()
        new.typingMethod = method
        store.save(new)
        outsideKey { [self] in
            resetComposition(client: client() as Any?)
            apply(new)
        }
    }

    /// "Dấu Settings…": opens the host app, whose main window is Settings (UI.md).
    @objc func openHostApp(_ sender: Any?) {
        _ = onMain(.openHostApp) { HostApp.open(logger: settingsLogger) }
    }

    /// Runs `body` on the main actor if already on the main thread; returns nil otherwise
    /// instead of trapping (D18).
    private func onMain<T>(_ site: OffMainSite, _ body: @MainActor () -> T) -> T? {
        guard Self.isOnMain(site) else { return nil }
        nonisolated(unsafe) var result: T?
        MainActor.assumeIsolated { result = body() }
        return result
    }

    // MARK: - Faults of Dấu

    /// Faults that can recur on every key or activation, logged once per process (`OnceGate`,
    /// D8). What a client app answers per key is app behaviour and goes to `PerfLog` instead.
    private enum Fault: Hashable, Sendable {
        case offMain(OffMainSite)
        case sourceUnread
        case observeFailed
        case menuNil
    }

    /// Where the controller ran off the main thread. IMK calls it on the main thread and its
    /// observers are delivered on the main queue, so any of these is a broken invariant.
    private enum OffMainSite: String, Sendable {
        case menu
        case selectMethod = "select-method"
        case openHostApp = "open-host-app"
        case frontmostApp = "frontmost-app"
        case settingsChange = "settings-change"
        case settingsReload = "settings-reload"
        case inputSourceChange = "input-source-change"
        case quitRequest = "quit-request"
    }

    /// True on the main thread. Otherwise the caller skips its work (D18), and the first
    /// time per site the fault is logged.
    private static func isOnMain(_ site: OffMainSite) -> Bool {
        if Thread.isMainThread { return true }
        if faults.firstTime(.offMain(site)) {
            settingsLogger.fault("event=off-main site=\(site.rawValue, privacy: .public)")
        }
        return false
    }
}

/// `IMKTextInput` as the client of either mode, timing each call of the key for the
/// perf log (D8: durations only, never the text).
private final class TimedClient: MarkedTextClient, InPlaceClient {
    let client: IMKTextInput
    /// Duration of the `insertText` or `setMarkedText` call of the key, -1 if none.
    private(set) var callNs: Int64 = -1
    private(set) var selectedRangeNs: Int64 = -1
    /// Duration of the `attributedSubstring` call (D20), -1 if none.
    private(set) var readNs: Int64 = -1
    /// N3 "Ngoại lệ sau ⌫ chưa áp": from the first pause to the end of the last
    /// `selectedRange` asked after it, -1 if the key did not wait.
    private(set) var waitNs: Int64 = -1
    private var waitStart: UInt64?

    init(_ client: IMKTextInput) {
        self.client = client
    }

    func selectedRange() -> NSRange {
        let start = PerfLog.now()
        let signpost = PerfLog.signposter.beginInterval("selectedRange")
        let range = client.selectedRange()
        PerfLog.signposter.endInterval("selectedRange", signpost)
        selectedRangeNs = Int64(PerfLog.now() &- start)
        if let waitStart { waitNs = Int64(PerfLog.now() &- waitStart) }
        return range
    }

    /// Duration of the `selectedRange` asked after a replacement, -1 if none.
    private(set) var probeNs: Int64 = -1

    func selectedRangeAfterReplacement() -> NSRange {
        let start = PerfLog.now()
        let signpost = PerfLog.signposter.beginInterval("selectedRange")
        let range = client.selectedRange()
        PerfLog.signposter.endInterval("selectedRange", signpost)
        probeNs = Int64(PerfLog.now() &- start)
        return range
    }

    func text(in range: NSRange) -> String? {
        let start = PerfLog.now()
        let signpost = PerfLog.signposter.beginInterval("attributedSubstring")
        // D18: the header allows nil (no document access); never force-unwrap.
        let attributed: NSAttributedString? = client.attributedSubstring(from: range)
        PerfLog.signposter.endInterval("attributedSubstring", signpost)
        readNs = Int64(PerfLog.now() &- start)
        return attributed?.string
    }

    func setMarkedText(_ text: String, selectionRange: NSRange, replacementRange: NSRange) {
        let start = PerfLog.now()
        let signpost = PerfLog.signposter.beginInterval("setMarkedText")
        client.setMarkedText(text, selectionRange: selectionRange, replacementRange: replacementRange)
        PerfLog.signposter.endInterval("setMarkedText", signpost)
        callNs = Int64(PerfLog.now() &- start)
    }

    func insertText(_ text: String, replacementRange: NSRange) {
        let start = PerfLog.now()
        let signpost = PerfLog.signposter.beginInterval("insertText")
        client.insertText(text, replacementRange: replacementRange)
        PerfLog.signposter.endInterval("insertText", signpost)
        callNs = Int64(PerfLog.now() &- start)
    }

    func pause(_ seconds: TimeInterval) {
        if waitStart == nil { waitStart = PerfLog.now() }
        Thread.sleep(forTimeInterval: seconds)
    }

    var waitClock: TimeInterval { ProcessInfo.processInfo.systemUptime }
}

/// Observes the distributed notification for a change of the selected keyboard input
/// source (`kTISNotifySelectedKeyboardInputSourceChanged`) on the main queue; removes
/// itself when released.
private final class InputSourceObserver {
    private let token: NSObjectProtocol

    init(_ handler: @escaping @Sendable () -> Void) {
        let name = Notification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String)
        token = DistributedNotificationCenter.default().addObserver(forName: name, object: nil, queue: .main) { _ in
            handler()
        }
    }

    deinit {
        DistributedNotificationCenter.default().removeObserver(token)
    }
}

/// Weak reference that can cross into the `@Sendable` settings handler. Only
/// dereferenced on the main thread (see `startObservingSettings`).
private final class WeakController: @unchecked Sendable {
    weak var controller: DauInputController?
    init(_ controller: DauInputController) { self.controller = controller }
}

extension Notification.Name {
    /// Posted on the main thread just before the process exits at the host app's
    /// request (main.swift).
    static let dauQuitRequested = Notification.Name("DauQuitRequested")
    /// Posted on the main thread when IMK activates any controller
    /// (`InputMethodAppDelegate`: a user launch quits only if none was activated).
    static let dauClientActivated = Notification.Name("DauClientActivated")
}
