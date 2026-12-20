import AppKit
import Carbon
import DauEngine
import DauInputMethodCore
import DauShared
import InputMethodKit
import os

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
    private var unseenShortcut = UnseenShortcut()
    private var modifierCopies = ModifierCopies()
    /// D11 "Bản sao phím bổ trợ": characters typed after a ⌘ shortcut key, held until the client sends
    /// again the ⌘ release after it (`ModifierCopies`); nil when nothing is held.
    private var heldKeys: [Unicode.Scalar]?
    /// Tells the latest hold from older ones whose wait is still running.
    private var holdNumber: UInt64 = 0
    /// Tells the latest commit request from older ones whose wait is still running.
    private var commitRequest: UInt64 = 0

    // MARK: - Keys

    /// Runs `body` now, or right after the key, reset or reload that is running (`KeyReentry`).
    private func outsideKey(_ body: @escaping () -> Void) {
        reentry.run(body)
    }

    override func recognizedEvents(_ sender: Any!) -> Int {
        // Mouse downs reach `handle` so a click resets the word (D4, D11). The click itself
        // always goes to the app (handle returns false). Modifier changes show a ⌘ shortcut
        // the app ran without sending the key here (`UnseenShortcut`), and the copies a client
        // sends again tell when it ran one it did send (`ModifierCopies`).
        let mask: NSEvent.EventTypeMask = [
            .keyDown, .flagsChanged, .leftMouseDown, .rightMouseDown, .otherMouseDown,
        ]
        return Int(truncatingIfNeeded: mask.rawValue)
    }

    override func handle(_ event: NSEvent!, client sender: Any!) -> Bool {
        var keySeq: UInt64?
        // `ModifierCopies` sees every modifier change, during a client call too, or the copies
        // after it would be taken for the keyboard's.
        let change = event?.type == .flagsChanged ? modifierChange(event) : nil
        guard
            let consumed = reentry.key({
                handleOutsideReentry(event, change: change, client: sender, keySeq: &keySeq)
            })
        else {
            // A modifier change is not a key: the word goes on (`UnseenShortcut` misses at
            // most one ⌘ going up).
            if event?.type == .flagsChanged {
                if change == .copyAfterShortcut {
                    reentry.run { [weak self] in self?.typeHeldKeys(client: sender) }
                }
                return false
            }
            // A character held after a shortcut stays behind the held ones.
            if heldKeys != nil, let event, event.type == .keyDown,
                case .character(let key) = KeyRouter.route(
                    keyCode: event.keyCode, modifiers: event.modifierFlags,
                    characters: event.characters)
            {
                heldKeys?.append(key)
                return true
            }
            // D18: a key sent from inside a client call while the engine is borrowed goes to
            // the app untouched, and the word ends once the running body is done.
            reentry.run { [weak self] in _ = self?.resetComposition(client: sender) }
            return false
        }
        #if DEBUG
            if let keySeq { perf.captureHandleTail(keySeq: keySeq) }
        #endif
        return consumed
    }

    /// `keySeq`: set to the perf log's `seq` when this call stored a key record (Debug).
    private func handleOutsideReentry(
        _ event: NSEvent?, change: ModifierCopies.Change?, client sender: Any?,
        keySeq: inout UInt64?
    ) -> Bool {
        let start = PerfLog.now()
        let signpost = PerfLog.signposter.beginInterval("handle")
        defer { PerfLog.signposter.endInterval("handle", signpost) }

        // D18: IMK may pass nil or odd events (seen from the Emoji palette).
        guard let event else { return false }
        switch event.type {
        case .keyDown:
            unseenShortcut.noteEvent(modifiers: event.modifierFlags)
        case .flagsChanged:
            // D11 "Sau phím tắt", in-place mode only: in underline mode the word is marked
            // text the app holds (D13), with no caret to check. The modifier change always
            // goes to the app. A copy the client sends again is not a key of the typist.
            let change = change ?? .keyboard
            let unseen = change == .keyboard && unseenShortcut.modifiersChanged(event.modifierFlags)
            #if DEBUG
                captureModifiers(event, change: change, unseen: unseen)
            #endif
            if change == .copyAfterShortcut { typeHeldKeys(client: sender) }
            guard unseen, !underline else { return false }
        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            unseenShortcut.noteEvent(modifiers: event.modifierFlags)
            typeHeldKeys(client: sender)
            // Underline mode: commit the word where it is shown before the click moves
            // the cursor (D4: reset, no restore).
            let committed = resetComposition(client: sender)
            inPlace.noteEvent(at: event.timestamp)
            keySeq = record(
                KeyResult(kind: committed ? .commit : .reset), start: start,
                eventTime: event.timestamp)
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

        let timed = TimedClient(client)
        if event.type == .flagsChanged {
            let outcome = inPlace.unseenShortcut(
                time: event.timestamp, engine: &engine, client: timed)
            var result = KeyResult(consumed: false, kind: outcome.kind)
            result.calls = timed.calls
            keySeq = record(result, start: start, eventTime: event.timestamp)
            return false
        }
        // `characters` throws for non-key events; the type was checked above (D18).
        let route = KeyRouter.route(
            keyCode: event.keyCode,
            modifiers: event.modifierFlags,
            characters: event.characters)
        if heldKeys != nil {
            if case .character(let key) = route {
                heldKeys?.append(key)
                keySeq = record(
                    KeyResult(consumed: true, kind: .held), start: start, eventTime: event.timestamp
                )
                return true
            }
            typeHeldKeys(client: sender)
        }
        var result: KeyResult
        if underline {
            result = processMarked(route, client: timed)
        } else {
            let outcome = inPlace.handle(
                route, time: event.timestamp, engine: &engine, client: timed)
            result = KeyResult(consumed: outcome.consumed, kind: outcome.kind)
            #if DEBUG
                result.inPlace = outcome
            #endif
        }
        result.calls = timed.calls
        keySeq = record(result, start: start, eventTime: event.timestamp)
        if route == .ignore, event.modifierFlags.contains(.command), !underline,
            modifierCopies.shortcutKey()
        {
            holdKeys()
        }
        return result.consumed
    }

    /// What a modifier change is (`ModifierCopies`), told from what the keyboard holds (HID
    /// system state).
    private func modifierChange(_ event: NSEvent?) -> ModifierCopies.Change? {
        guard let event else { return nil }
        let held = NSEvent.ModifierFlags(
            rawValue: UInt(CGEventSource.flagsState(.hidSystemState).rawValue))
        return modifierCopies.changed(
            to: event.modifierFlags, keyCode: event.keyCode, keyboardHolds: held,
            at: ProcessInfo.processInfo.systemUptime)
    }

    /// Holds the characters typed next until the app runs the shortcut, or for
    /// `ModifierCopies.shortcutWait` at most.
    private func holdKeys() {
        heldKeys = []
        holdNumber &+= 1
        let hold = holdNumber
        let target = WeakController(self)
        DispatchQueue.main.asyncAfter(deadline: .now() + ModifierCopies.shortcutWait) {
            guard DauInputController.isOnMain(.shortcutWait) else { return }
            target.controller?.holdRanOut(hold)
        }
    }

    /// The copy did not come (`ModifierCopies.waitRanOut`).
    private func holdRanOut(_ hold: UInt64) {
        outsideKey { [self] in
            guard hold == holdNumber, heldKeys != nil else { return }
            perf.note("shortcut-wait-ran-out", app: clientApp)
            typeHeldKeys(client: client())
            modifierCopies.waitRanOut()
        }
    }

    /// Ends the hold and types the held characters (`InPlaceComposer.typeHeld`), into `sender`
    /// or else the session's client (D18).
    private func typeHeldKeys(client sender: Any?) {
        guard let keys = heldKeys else { return }
        heldKeys = nil
        modifierCopies.stopWaiting()
        guard !keys.isEmpty, let target = (sender as? IMKTextInput) ?? client() else { return }
        let start = PerfLog.now()
        let timed = TimedClient(target)
        let outcome = inPlace.typeHeld(keys, engine: &engine, client: timed)
        var result = KeyResult(consumed: outcome.consumed, kind: outcome.kind)
        result.calls = timed.calls
        _ = record(result, start: start, eventTime: ProcessInfo.processInfo.systemUptime)
    }

    /// Outcome of one key, for the return value and the perf log.
    private struct KeyResult {
        var consumed = false
        var kind: PerfLog.Kind = .pass
        var calls = ClientCallTimeline()
        #if DEBUG
            /// In-place mode: what the composer did (Debug perf log, `KeyTrace.InPlace`).
            var inPlace: InPlaceComposer.Outcome?
        #endif
    }

    /// Underline mode (D13, `MarkedComposer`).
    private func processMarked(_ route: KeyRoute, client: TimedClient) -> KeyResult {
        let outcome = composer.handle(route, engine: &engine, client: client)
        markedClient = composer.isComposing ? (client.client as AnyObject) : nil
        var result = KeyResult(consumed: outcome.consumed)
        switch outcome.call {
        case .none:
            if route == .ignore || route.movesCaret { result.kind = .reset }
        case .setMarkedText:
            result.kind = .mark
        case .insertText:
            result.kind = .commit
        }
        return result
    }

    /// Debug perf log (D8): the `seq` of the key record stored, nil if none. `start`:
    #if DEBUG
        /// Logs a modifier change with the keyboard's own state (`ModifierTrace`).
        private func captureModifiers(_ event: NSEvent, change: ModifierCopies.Change, unseen: Bool)
        {
            let sinceChange = CGEventSource.secondsSinceLastEventType(
                .hidSystemState, eventType: .flagsChanged)
            let flags = event.modifierFlags
            let held = CGEventSource.flagsState(.hidSystemState)
            perf.captureModifiers {
                ModifierTrace(
                    keyCode: event.keyCode, command: flags.contains(.command),
                    shift: flags.contains(.shift),
                    commandHeld: held.contains(.maskCommand),
                    sinceKeyboardChangeNs: sinceChange.isFinite ? Int64(sinceChange * 1e9) : -1,
                    flagsRaw: UInt64(flags.rawValue), heldRaw: held.rawValue,
                    copy: change != .keyboard, unseen: unseen, app: clientApp,
                    eventNs: PerfLog.eventNs(event.timestamp), atNs: 0)
            }
        }
    #endif

    /// `PerfLog.now()` when `handle` began; `eventTime`: the event's `timestamp`. Called once
    /// every decision and client call of the key is done.
    private func record(_ result: KeyResult, start: UInt64, eventTime: TimeInterval) -> UInt64? {
        #if DEBUG
            let handleEnd = PerfLog.now()
            return perf.capture {
                KeyTrace(
                    kind: result.kind, app: clientApp, startNs: start,
                    eventNs: PerfLog.eventNs(eventTime),
                    handleEndNs: handleEnd, calls: result.calls,
                    inPlace: result.inPlace.map(KeyTrace.InPlace.init))
            }
        #else
            return nil
        #endif
    }

    // MARK: - Session state (D11 resets)

    /// Ends the word without restoring it (D4); true if text was committed. In underline mode
    /// the marked word is committed as shown, to the client it was shown in if still alive,
    /// else to `client`.
    @discardableResult
    private func resetComposition(client: Any? = nil) -> Bool {
        typeHeldKeys(client: client)
        inPlace.reset(engine: &engine)
        guard composer.isComposing else {
            composer.abandon(engine: &engine)  // resets the engine; no text to keep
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
                // The marked word (if any) is committed to the old client; characters held for
                // it have no client to go to.
                heldKeys = nil
                modifierCopies.stopWaiting()
                resetComposition()
                perf.note("client-changed", app: clientApp)
            }
            clientID = id
            inPlace.activate()  // a new client may give text (D20) even if the last did not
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
        unseenShortcut.reset()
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
            frontmost: {
                onMain(.frontmostApp) { NSWorkspace.shared.frontmostApplication?.bundleIdentifier }
                    ?? nil
            })
        if activation.appSource == .frontmost {
            perf.note("client-bundle-id-frontmost", app: clientApp)
        }
    }

    override func deactivateServer(_ sender: Any!) {
        outsideKey { [self] in
            _ = resetComposition(client: sender)
            unseenShortcut.reset()
            modifierCopies.deactivate()
            perf.note("deactivate", app: clientApp)
            #if DEBUG
                perf.drain(.deactivate)
            #endif
        }
        super.deactivateServer(sender)
    }

    /// The client wants the composition ended now: focus or input source change, or a key the
    /// app keeps for itself (Tab in Sublime Text). In-place mode waits
    /// `InPlaceComposer.commitSettle` for the `deactivateServer` of a focus or source change
    /// before the word ends as at a word boundary (D4); any other mode or word resets now.
    /// super is not called: its default would insert `composedString`, which Dấu does not use.
    override func commitComposition(_ sender: Any!) {
        outsideKey { [self] in
            perf.note("commit-composition", app: clientApp)
            typeHeldKeys(client: sender)
            guard !underline, sender is IMKTextInput, inPlace.commitRequested(engine: &engine)
            else {
                _ = resetComposition(client: sender)
                return
            }
            commitRequest &+= 1
            let request = commitRequest
            let target = WeakController(self)
            DispatchQueue.main.asyncAfter(deadline: .now() + InPlaceComposer.commitSettle) {
                guard DauInputController.isOnMain(.commitSettle) else { return }
                target.controller?.endWordOnCommit(request)
            }
        }
    }

    /// `request`: the commit request this wait is for; a newer one has its own wait.
    private func endWordOnCommit(_ request: UInt64) {
        outsideKey { [self] in
            guard request == commitRequest, !underline else { return }
            // D18: the session's client, nil once it is gone.
            guard let client = client() else {
                resetComposition()
                return
            }
            let timed = TimedClient(client)
            switch inPlace.endWordOnCommit(engine: &engine, client: timed) {
            case .none: break
            case .restored: perf.note("commit-restore", app: clientApp)
            case .restoredBeforeWhitespace: perf.note("commit-restore-whitespace", app: clientApp)
            case .reset: perf.note("commit-reset", app: clientApp)
            }
        }
    }

    override func inputControllerWillClose() {
        outsideKey { [self] in
            heldKeys = nil
            _ = resetComposition()
        }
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
            forName: .dauQuitRequested, object: nil, queue: nil
        ) { _ in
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
            let ends = InputSourceChange.endsWord(
                previous: lastSourceID, current: current,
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
        let newUnderline = UnderlineMode.isOn(
            settings: new, bundleID: clientApp,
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
            settingsLogger.notice(
                "event=menu built=\(built ? 1 : 0, privacy: .public) main=\(onMainThread ? 1 : 0, privacy: .public) app=\(self.clientApp, privacy: .public)"
            )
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
                (
                    String(localized: "Telex", comment: "Input menu: typing method name."), .telex,
                    #selector(selectTelex(_:))
                ),
                (
                    String(localized: "VNI", comment: "Input menu: typing method name."), .vni,
                    #selector(selectVNI(_:))
                ),
                (
                    String(
                        localized: "Simple Telex", comment: "Input menu: typing method name (D29)."),
                    .simpleTelex, #selector(selectSimpleTelex(_:))
                ),
            ]
            for (title, method, action) in methods {
                let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
                item.state = method == current ? .on : .off
                menu.addItem(item)
            }
            menu.addItem(.separator())
            menu.addItem(
                NSMenuItem(
                    title: String(
                        localized: "Dấu Settings…",
                        comment: "Input menu: opens the Dấu app (Settings window)."),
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
        case commitSettle = "commit-settle"
        case shortcutWait = "shortcut-wait"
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
/// perf log (D8: call kinds and times only, never the text).
private final class TimedClient: MarkedTextClient, InPlaceClient {
    let client: IMKTextInput
    private(set) var calls = ClientCallTimeline()

    init(_ client: IMKTextInput) {
        self.client = client
    }

    func selectedRange() -> NSRange {
        let start = PerfLog.now()
        let signpost = PerfLog.signposter.beginInterval("selectedRange")
        let range = client.selectedRange()
        PerfLog.signposter.endInterval("selectedRange", signpost)
        calls.record(.selectedRange, startNs: start, endNs: PerfLog.now())
        return range
    }

    func selectedRangeAfterReplacement() -> NSRange {
        let start = PerfLog.now()
        let signpost = PerfLog.signposter.beginInterval("selectedRange")
        let range = client.selectedRange()
        PerfLog.signposter.endInterval("selectedRange", signpost)
        calls.record(.probe, startNs: start, endNs: PerfLog.now())
        return range
    }

    func text(in range: NSRange) -> String? {
        let start = PerfLog.now()
        let signpost = PerfLog.signposter.beginInterval("attributedSubstring")
        // D18: the header allows nil (no document access); never force-unwrap.
        let attributed: NSAttributedString? = client.attributedSubstring(from: range)
        PerfLog.signposter.endInterval("attributedSubstring", signpost)
        calls.record(.read, startNs: start, endNs: PerfLog.now())
        return attributed?.string
    }

    func setMarkedText(_ text: String, selectionRange: NSRange, replacementRange: NSRange) {
        let start = PerfLog.now()
        let signpost = PerfLog.signposter.beginInterval("setMarkedText")
        client.setMarkedText(
            text, selectionRange: selectionRange, replacementRange: replacementRange)
        PerfLog.signposter.endInterval("setMarkedText", signpost)
        calls.record(.setMarkedText, startNs: start, endNs: PerfLog.now())
    }

    func insertText(_ text: String, replacementRange: NSRange) {
        let start = PerfLog.now()
        let signpost = PerfLog.signposter.beginInterval("insertText")
        client.insertText(text, replacementRange: replacementRange)
        PerfLog.signposter.endInterval("insertText", signpost)
        calls.record(.insertText, startNs: start, endNs: PerfLog.now())
    }

    func pause(_ seconds: TimeInterval) {
        let start = PerfLog.now()
        Thread.sleep(forTimeInterval: seconds)
        calls.notePause(startNs: start, endNs: PerfLog.now())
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
        token = DistributedNotificationCenter.default().addObserver(
            forName: name, object: nil, queue: .main
        ) { _ in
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
