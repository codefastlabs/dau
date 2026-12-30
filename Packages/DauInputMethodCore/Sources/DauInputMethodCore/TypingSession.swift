import AppKit
import DauEngine
import DauShared

/// What a typing session needs from the controller that owns it: `DauInputController` in the
/// input method, a fake with a hand-run clock in the unit tests.
public protocol TypingSessionHost: AnyObject {
    associatedtype Client: InPlaceClient & MarkedTextClient

    /// The client of an IMK `sender`, nil when the sender takes no text (D18).
    func makeClient(_ sender: Any?) -> Client?
    /// The sender of the session itself (`IMKInputController.client()`), nil once it is gone.
    var sessionSender: Any? { get }
    /// Runs `body` on the main thread after `wait.seconds`, unless the host is gone by then.
    func after(_ wait: TypingSessionWait, _ body: @escaping () -> Void)
    /// `PerfLog.note` with the client's app.
    func note(_ event: StaticString)
    /// The held characters went into `client` as `outcome` says; `start`: `PerfLog.now()` before.
    func heldKeysTyped(_ outcome: InPlaceComposer.Outcome, into client: Client, start: UInt64)
}

/// The waits a session asks its host for.
public enum TypingSessionWait: Equatable, Sendable {
    /// A commit request waits for the `deactivateServer` of a focus or source change.
    case commitSettle
    /// Held characters wait for the app to run a ⌘ shortcut.
    case shortcut

    public var seconds: TimeInterval {
        switch self {
        case .commitSettle: InPlaceComposer.commitSettle
        case .shortcut: ModifierCopies.shortcutWait
        }
    }
}

/// The typing state of one client session and the order in which keys, resets, commit requests
/// and expired waits act on it. It knows no InputMethodKit type: a `sender` goes back to the host.
///
/// Everything but `modifiersChanged` and `keyWhileBusy` runs inside `reentry` (D18).
public final class TypingSession<Host: TypingSessionHost> {
    /// Owns this session, and keeps itself alive while it calls it.
    private unowned let host: Host
    public let reentry = KeyReentry()
    private(set) var engine: VietEngine
    /// In-place mode (D11, D20).
    private(set) var inPlace = InPlaceComposer()
    /// Underline mode (D13).
    private(set) var composer = MarkedComposer()
    /// Underline mode is on for the current client, decided by the caller of `apply`, never
    /// per key.
    public private(set) var underline = false
    /// In underline mode, the client's app is a terminal (`TerminalApp`), decided as `underline`
    /// is.
    private var inTerminal = false
    /// The sender the marked text was sent to, so a reset that arrives with another sender (or
    /// none) still commits it where it is shown.
    private weak var markedSender: AnyObject?
    private var modifierCopies = ModifierCopies()
    /// D11 "Bản sao phím bổ trợ": characters typed after a ⌘ shortcut key, held until the client
    /// sends again the ⌘ release after it (`ModifierCopies`); nil when nothing is held.
    private var heldKeys: [Unicode.Scalar]?
    /// Tells the latest hold from older ones whose wait is still running.
    private var holdNumber: UInt64 = 0
    /// Tells the latest commit request from older ones whose wait is still running.
    private var commitRequest: UInt64 = 0

    public init(host: Host, options: EngineOptions) {
        self.host = host
        engine = VietEngine(options: options)
    }

    public var isComposing: Bool { engine.isComposing || composer.isComposing }

    // MARK: - Keys

    /// Outcome of one key, for the return value of `handle` and the perf log.
    public struct KeyResult {
        public var consumed = false
        public var kind: PerfLog.Kind = .pass
        #if DEBUG
            /// In-place mode: what the composer did (Debug perf log, `KeyTrace.InPlace`).
            public var inPlace: InPlaceComposer.Outcome?
        #endif

        public init(consumed: Bool = false, kind: PerfLog.Kind = .pass) {
            self.consumed = consumed
            self.kind = kind
        }

        init(_ outcome: InPlaceComposer.Outcome) {
            self.init(consumed: outcome.consumed, kind: outcome.kind)
            #if DEBUG
                inPlace = outcome
            #endif
        }
    }

    /// One key-down event. `withCommand`: ⌘ is down, so an ignored key may be a shortcut the app
    /// runs later than the keys typed after it. `focus`: `KeyRouter.focusEffect`. `terminalText`:
    /// `KeyRouter.terminalText`. `isRepeat`: the key is held down.
    public func handle(
        _ route: KeyRoute, terminalText: String? = nil, withCommand: Bool,
        focus: KeyRouter.FocusEffect, time: TimeInterval, isRepeat: Bool = false,
        client: Host.Client, sender: Any
    ) -> KeyResult {
        if heldKeys != nil {
            if case .character(let key) = route {
                heldKeys?.append(key)
                return KeyResult(consumed: true, kind: .held)
            }
            typeHeldKeys(sender: sender)
        }
        let fieldWasLeft = inPlace.activation.shortcutSinceAnswer == .mayLeaveField
        let result =
            underline
            ? handleMarked(
                route, terminalText: inTerminal ? terminalText : nil, client: client, sender: sender
            )
            : KeyResult(
                inPlace.handle(
                    route, time: time, isRepeat: isRepeat, engine: &engine, client: client))
        if route == .ignore, withCommand, !underline {
            if focus == .mayLeaveField || (focus == .changesNoText && fieldWasLeft) {
                inPlace.noteFieldMayBeLeft()
            }
            if modifierCopies.shortcutKey() { holdKeys() }
        }
        return result
    }

    private func handleMarked(
        _ route: KeyRoute, terminalText: String?, client: Host.Client, sender: Any
    ) -> KeyResult {
        let outcome = composer.handle(
            route, terminalText: terminalText, engine: &engine, client: client)
        markedSender = composer.isComposing ? (sender as AnyObject) : nil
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

    /// A key that arrives while `reentry` is busy; returns whether it is consumed. A character
    /// typed while others are held stays behind them. Any other key goes to the app untouched, as
    /// the engine is borrowed, and the word ends once the running body is done (D18).
    public func keyWhileBusy(_ route: KeyRoute, sender: Any?) -> Bool {
        if heldKeys != nil, case .character(let key) = route {
            heldKeys?.append(key)
            return true
        }
        reentry.run { self.reset(sender: sender) }
        return false
    }

    // MARK: - ⌘, ⌃ and ⌥ on their own

    /// What a change of ⌘, ⌃ or ⌥ on the keyboard asks of the session (`UnseenShortcut`).
    public enum ModifierAction: Equatable {
        /// Underline mode, one of them went down: the word is committed as shown, as at the
        /// shortcut itself. The app may drop a key given back in the same event as a commit (⌃W in
        /// Terminal), or run the shortcut before the input method sees it (⌘V there; D13).
        case commitMarkedWord
        /// In-place mode: `InPlaceComposer.commandDown`.
        case commandDown
        /// In-place mode: `InPlaceComposer.controlDown`.
        case controlDown
        /// In-place mode: `InPlaceComposer.unseenShortcut`.
        case unseenShortcut
    }

    /// nil when the change asks nothing. `goingDown` and `unseenShortcut`: what `UnseenShortcut`
    /// says of the change.
    public func action(goingDown: NSEvent.ModifierFlags, unseenShortcut: Bool) -> ModifierAction? {
        if underline { return goingDown.isEmpty ? nil : .commitMarkedWord }
        if goingDown.contains(.command) { return .commandDown }
        if unseenShortcut { return .unseenShortcut }
        return goingDown.contains(.control) ? .controlDown : nil
    }

    /// nil: nothing was sent and the word goes on.
    public func perform(_ action: ModifierAction, time: TimeInterval, client: Host.Client)
        -> PerfLog.Kind?
    {
        switch action {
        case .commitMarkedWord: reset(sender: host.sessionSender) ? .commit : nil
        case .commandDown: inPlace.commandDown(engine: &engine, client: client)?.kind
        case .controlDown: inPlace.controlDown(engine: &engine, client: client)?.kind
        case .unseenShortcut:
            inPlace.unseenShortcut(time: time, engine: &engine, client: client).kind
        }
    }

    /// A mouse button went down: the word ends where it is shown before the click moves the
    /// caret, or as at a Return the app ran itself (D4). Says whether marked text was committed
    /// or that word replaced, else `.reset`. `inTypedClient`: `sender` is the client the word was
    /// typed in; no other is asked for it.
    public func mouseDown(at time: TimeInterval, sender: Any?, inTypedClient: Bool)
        -> PerfLog.Kind
    {
        var ended: PerfLog.Kind?
        if inTypedClient, !underline, heldKeys == nil, let client = host.makeClient(sender) {
            ended = inPlace.endWordAtClick(engine: engine, client: client)?.kind
        }
        let committed = reset(sender: sender)
        inPlace.noteEvent(at: time)
        return committed ? .commit : ended ?? .reset
    }

    /// A mouse button went down before this key and `client` did not tell (`UnseenClick`). In underline
    /// mode the client ends the marked text itself.
    public func clickedUnseen(client: Host.Client, sender: Any?) {
        guard !underline else { return }
        typeHeldKeys(sender: sender)
        inPlace.clickedUnseen(engine: &engine, client: client)
    }

    // MARK: - Characters held after a ⌘ shortcut (D11 "Bản sao phím bổ trợ")

    /// What a modifier change is (`ModifierCopies.changed`). Call it for every change, while
    /// `reentry` is busy too, or the copies after it would be taken for the keyboard's; after
    /// `.copyAfterShortcut`, call `typeHeldKeys`.
    public func modifiersChanged(
        to flags: NSEvent.ModifierFlags, keyCode: UInt16,
        keyboardHolds held: NSEvent.ModifierFlags, at time: TimeInterval
    ) -> ModifierCopies.Change {
        modifierCopies.changed(to: flags, keyCode: keyCode, keyboardHolds: held, at: time)
    }

    /// Holds the characters typed next until the app runs the shortcut, or for
    /// `ModifierCopies.shortcutWait` at most.
    private func holdKeys() {
        heldKeys = []
        holdNumber &+= 1
        let hold = holdNumber
        host.after(.shortcut) { [weak self] in self?.holdRanOut(hold) }
    }

    /// The copy did not come (`ModifierCopies.waitRanOut`).
    private func holdRanOut(_ hold: UInt64) {
        reentry.run { [self] in
            guard hold == holdNumber, heldKeys != nil else { return }
            host.note("shortcut-wait-ran-out")
            typeHeldKeys(sender: host.sessionSender)
            modifierCopies.waitRanOut()
        }
    }

    /// Ends the hold and types the held characters (`InPlaceComposer.typeHeld`), into `sender`
    /// or else the session's own (D18).
    public func typeHeldKeys(sender: Any?) {
        guard let keys = heldKeys else { return }
        dropHeldKeys()
        guard !keys.isEmpty,
            let client = host.makeClient(sender) ?? host.makeClient(host.sessionSender)
        else { return }
        let start = PerfLog.now()
        let outcome = inPlace.typeHeld(keys, engine: &engine, client: client)
        host.heldKeysTyped(outcome, into: client, start: start)
    }

    private func dropHeldKeys() {
        heldKeys = nil
        modifierCopies.stopWaiting()
    }

    // MARK: - Session events

    /// Ends the word without restoring it (D4); true if text was committed. In underline mode
    /// the marked word is committed as shown, to the sender it was shown in if still alive,
    /// else to `sender`.
    @discardableResult
    public func reset(sender: Any?) -> Bool {
        typeHeldKeys(sender: sender)
        inPlace.reset(engine: &engine)
        guard composer.isComposing else {
            composer.abandon(engine: &engine)  // resets the engine; no text to keep
            return false
        }
        let client = host.makeClient(markedSender) ?? host.makeClient(sender)
        markedSender = nil
        guard let client else {
            // D18: no client to commit to; the app keeps or drops its marked text.
            composer.abandon(engine: &engine)
            host.note("marked-abandoned")
            return false
        }
        return composer.commit(engine: &engine, client: client) == .insertText
    }

    /// A new client may give text (D20) even if the last one did not. `wordEndDelivery`: what
    /// the client's app is known to do with Return and Tab.
    public func activate(wordEndDelivery: WordEndDelivery = .unknown) {
        inPlace.activate()
        inPlace.wordEndDelivery = wordEndDelivery
    }

    /// What this session knows by now of the app's Return and Tab; to keep for its next one.
    public var wordEndDelivery: WordEndDelivery { inPlace.wordEndDelivery }

    /// The client proxy changed under the controller: the marked word (if any) is committed to
    /// the old client; characters held for it have no client to go to.
    public func clientChanged() {
        dropHeldKeys()
        reset(sender: nil)
    }

    public func deactivate(sender: Any?) {
        reset(sender: sender)
        modifierCopies.deactivate()
    }

    /// The controller closes: held characters have no client to go to.
    public func close() {
        dropHeldKeys()
        reset(sender: nil)
    }

    /// Applies new settings. A change of mode or engine options in the middle of a word ends the
    /// word without restoring it (D4); a marked word is committed as shown before that.
    /// `inTerminal`: the client's app is a terminal, needed in underline mode only. `inCodeApp`:
    /// it is a `CodeApp`, needed only while `DauSettings.capitalizeSentences` or
    /// `twoSpacesMakeFullStop`, the setting of macOS (D47).
    public func apply(
        _ settings: DauSettings, underline newUnderline: Bool,
        inTerminal newInTerminal: Bool = false, inCodeApp: Bool = false,
        twoSpacesMakeFullStop: Bool = false
    ) {
        if newUnderline != underline || settings.engineOptions != engine.options {
            reset(sender: host.sessionSender)
        }
        underline = newUnderline
        inTerminal = newInTerminal
        if EngineSettings.apply(settings, to: &engine) {
            inPlace.reset(engine: &engine)
            host.note("options-changed")
        }
        // D20 "Thêm dấu cho từ đã gõ" (D15: on by default). Read here, never per key.
        inPlace.addMarksEnabled = settings.addMarksToTypedWords
        inPlace.capitalizesSentences = settings.capitalizeSentences && !inCodeApp
        inPlace.twoSpacesMakeFullStop = twoSpacesMakeFullStop && !inCodeApp
    }

    // MARK: - Commit asked by the app (D4 "Khi app đòi chốt từ")

    /// The client wants the composition ended now (`commitComposition`). In-place mode waits
    /// `InPlaceComposer.commitSettle` for the `deactivateServer` of a focus or source change
    /// before the word ends as at a word boundary; any other mode or word resets now.
    public func commitRequested(sender: Any?) {
        typeHeldKeys(sender: sender)
        guard !underline, host.makeClient(sender) != nil, inPlace.commitRequested(engine: &engine)
        else {
            reset(sender: sender)
            return
        }
        commitRequest &+= 1
        let request = commitRequest
        host.after(.commitSettle) { [weak self] in self?.endWordOnCommit(request) }
    }

    /// `request`: the commit request this wait is for; a newer one has its own wait.
    private func endWordOnCommit(_ request: UInt64) {
        reentry.run { [self] in
            guard request == commitRequest, !underline else { return }
            guard let client = host.makeClient(host.sessionSender) else {
                reset(sender: nil)
                return
            }
            switch inPlace.endWordOnCommit(engine: &engine, client: client) {
            case .none: break
            case .restored: host.note("commit-restore")
            case .restoredBeforeWhitespace: host.note("commit-restore-whitespace")
            case .reset: host.note("commit-reset")
            }
        }
    }
}
