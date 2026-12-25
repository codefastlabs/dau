import AppKit
import DauEngine
import DauShared
import Foundation

@testable import DauInputMethodCore

/// The controller's side of a `TypingSession` over fake documents: a sender is the
/// `SessionDocument` itself, and a wait runs only when the test says its time is up.
final class FakeSessionHost: TypingSessionHost {
    private(set) var session: TypingSession<FakeSessionHost>!
    /// The document of the session (`IMKInputController.client()`), nil once it is gone.
    var current: SessionDocument?
    private(set) var waits: [(wait: TypingSessionWait, body: () -> Void)] = []
    private(set) var notes: [String] = []
    private(set) var heldTyped: [InPlaceComposer.Outcome] = []
    private(set) var kinds: [PerfLog.Kind] = []
    private var unseenShortcut = UnseenShortcut()

    init(_ text: String = "", underline: Bool = false, inTerminal: Bool = false) {
        let doc = SessionDocument(text)
        current = doc
        session = TypingSession(host: self, options: DauSettings.defaults.engineOptions)
        session.apply(.defaults, underline: underline, inTerminal: inTerminal)
        session.activate()
    }

    func makeClient(_ sender: Any?) -> SessionDocument? { sender as? SessionDocument }
    var sessionSender: Any? { current }
    func after(_ wait: TypingSessionWait, _ body: @escaping () -> Void) {
        waits.append((wait, body))
    }
    func note(_ event: StaticString) { notes.append(event.description) }
    func heldKeysTyped(
        _ outcome: InPlaceComposer.Outcome, into client: SessionDocument, start: UInt64
    ) {
        heldTyped.append(outcome)
    }

    // MARK: - What IMK sends

    /// A key as `DauInputController.handle` passes it on; the app acts on a key left to it.
    @discardableResult
    func key(
        _ route: KeyRoute, terminalText: String? = nil, command: Bool = false,
        focus: KeyRouter.FocusEffect = .other
    ) -> Bool {
        let doc = current!
        doc.document.now += 0.2
        let handled = session.reentry.key {
            let result = session.handle(
                route, terminalText: terminalText, withCommand: command, focus: focus,
                time: doc.document.now, client: doc, sender: doc)
            kinds.append(result.kind)
            return result.consumed
        }
        let consumed = handled ?? session.keyWhileBusy(route, sender: doc)
        if !consumed { doc.document.defaultAction(route) }
        return consumed
    }

    /// `⌫` Backspace, `⏎` Return; anything else is a character.
    func type(_ keys: String) {
        for key in keys.unicodeScalars {
            switch key {
            case "⌫": self.key(.backspace)
            case "⏎": self.key(.endWord)
            default: self.key(.character(key))
            }
        }
    }

    /// ⌘, ⌃ and ⌥ change to `flags` on the keyboard.
    @discardableResult
    func modifiers(_ flags: NSEvent.ModifierFlags) -> PerfLog.Kind? {
        let goingDown = unseenShortcut.goingDown(flags)
        let unseen = unseenShortcut.modifiersChanged(flags)
        guard let action = session.action(goingDown: goingDown, unseenShortcut: unseen) else {
            return nil
        }
        return session.perform(action, time: current!.document.now, client: current!)
    }

    /// `inTypedClient` false: the click comes from another client than the keys.
    func mouseDown(inTypedClient: Bool = true) {
        session.reentry.run { [self] in
            kinds.append(
                session.mouseDown(
                    at: current!.document.now, sender: current, inTypedClient: inTypedClient))
        }
    }

    func commitComposition() {
        session.reentry.run { [self] in session.commitRequested(sender: current) }
    }

    func deactivateServer() {
        session.reentry.run { [self] in session.deactivate(sender: current) }
    }

    /// ⌘ goes down or up on the keyboard or as a copy the client sends again. `held`: ⌘ is down
    /// on the keyboard.
    @discardableResult
    func command(_ down: Bool, held: Bool, at time: TimeInterval) -> ModifierCopies.Change {
        let change = session.modifiersChanged(
            to: down ? .command : [], keyCode: 0x37, keyboardHolds: held ? .command : [], at: time)
        if change == .copyAfterShortcut {
            session.reentry.run { [self] in session.typeHeldKeys(sender: current) }
        }
        return change
    }

    /// Runs the oldest wait of kind `wait`, as if its time were up.
    func runOut(_ wait: TypingSessionWait) {
        guard let index = waits.firstIndex(where: { $0.wait == wait }) else { return }
        waits.remove(at: index).body()
    }
}

/// A `FakeDocument` for either mode, which can call back into the input method from inside
/// `insertText`.
final class SessionDocument: InPlaceClient, MarkedTextClient {
    let document: FakeDocument
    private(set) var marked = ""
    /// The marked range the app gives, logged in an app; nil: where the marked text stands.
    var loggedMarkedRange: NSRange?
    var onInsert: (() -> Void)?

    init(_ text: String = "") { document = FakeDocument(text) }

    var text: String { document.text }
    /// The marked text counts as selected, as in TextEdit (Compatibility.md section 6.5).
    func selectedRange() -> NSRange {
        let isLogged = !document.loggedSelections.isEmpty
        var range = document.selectedRange()
        if !isLogged, !marked.isEmpty { range.length = marked.utf16.count }
        return range
    }
    func markedRange() -> NSRange {
        loggedMarkedRange ?? NSRange(location: text.utf16.count, length: marked.utf16.count)
    }
    func text(in range: NSRange) -> String? { document.text(in: range) }
    func insertText(_ text: String, replacementRange: NSRange) {
        marked = ""
        document.insertText(text, replacementRange: replacementRange)
        onInsert?()
    }
    func setMarkedText(_ text: String, selectionRange: NSRange, replacementRange: NSRange) {
        marked = text
    }
    func pause(_ seconds: TimeInterval) { document.pause(seconds) }
    var waitClock: TimeInterval { document.waitClock }
    /// The app selects all its text.
    func selectAll() { document.selectionLength = document.text.utf16.count }
    var insertCount: Int {
        document.calls.filter { if case .insert = $0 { true } else { false } }.count
    }
}
