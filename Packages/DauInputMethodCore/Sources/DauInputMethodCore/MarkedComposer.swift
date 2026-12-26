import AppKit
import DauEngine
import DauShared

/// The client calls underline mode makes. `IMKTextInput` in the input method, a recording fake in
/// the unit tests.
public protocol MarkedTextClient {
    /// This and `markedRange` are asked in an app that is a terminal only (`isTerminalView`).
    func selectedRange() -> NSRange
    func markedRange() -> NSRange
    func setMarkedText(_ text: String, selectionRange: NSRange, replacementRange: NSRange)
    func insertText(_ text: String, replacementRange: NSRange)
}

/// Underline mode (D13): the word being typed is marked text, committed when it ends.
///
/// Every call targets the client's marked range or selection (`replacementRange` =
/// NSNotFound), so a key still in flight in an app that applies keys asynchronously cannot
/// misplace a replacement. Which call each key makes: Architecture.md, "Chế độ gạch chân" (N3).
/// `text` mirrors the engine's `screen` for the word, so every engine `Action` applies to it.
public struct MarkedComposer {
    /// The marked text shown in the app (empty: none).
    private(set) var text: [Unicode.Scalar] = []
    /// The word grew past `maxMarkedLength` (only after D33): its start was committed and
    /// the rest of the word is typed at the caret (`typeCharacter`) until the word ends.
    private(set) var detached = false

    /// Keeps a pasted-like run of letters (a URL, a hash) from growing the marked text
    /// without bound; longer than any word the engine tracks (D33).
    static let maxMarkedLength = TextBuffer.capacity

    static let notFound = NSRange(location: NSNotFound, length: NSNotFound)

    public init() {}

    public enum Call: Equatable {
        case none
        case setMarkedText
        case insertText
    }

    public struct Outcome: Equatable {
        /// Whether `handle` returns true (key consumed).
        public internal(set) var consumed: Bool
        /// The call that changed the client's text at this key (N3).
        public internal(set) var call: Call
    }

    public var isComposing: Bool { !text.isEmpty }

    /// One key in underline mode. `terminalText`: in an app that is a terminal,
    /// `KeyRouter.terminalText` of the key; nil in any other app.
    public mutating func handle(
        _ route: KeyRoute, terminalText: String? = nil, engine: inout VietEngine,
        client: some MarkedTextClient
    ) -> Outcome {
        switch route {
        case .ignore, .move, .step:
            // D4: the word ends without a restore; what is shown is committed as is.
            return commit(before: terminalText, engine: &engine, client: client)

        case .endWord:
            let action = engine.endWord()
            if !detached, !text.isEmpty, case .replace(let deleteCount, let insert) = action {
                // On failure, what is shown is committed unchanged rather than guessed at.
                _ = apply(deleteCount: deleteCount, insert: insert)
            }
            return commit(before: terminalText, engine: &engine, client: client)

        case .backspace:
            return backspace(engine: &engine, client: client)

        case .character(let scalar):
            return character(scalar, engine: &engine, client: client)
        }
    }

    /// Commits what is shown, if anything, and resets the engine: every reset event in
    /// underline mode.
    @discardableResult
    public mutating func commit(engine: inout VietEngine, client: some MarkedTextClient) -> Call {
        commit(before: nil, engine: &engine, client: client).call
    }

    /// `commit` at a key that ends the word. The app then handles the key, as Return may send a
    /// message. Terminal drops a key given back after a commit, and a second insertion at that key,
    /// so in the view of a terminal what the key types goes in with the word (D13).
    private mutating func commit(
        before terminalText: String?, engine: inout VietEngine, client: some MarkedTextClient
    ) -> Outcome {
        engine.reset()
        detached = false
        guard !text.isEmpty else { return Outcome(consumed: false, call: .none) }
        let word = Self.string(text)
        text.removeAll()
        if let terminalText, Self.isTerminalView(client) {
            client.insertText(word + terminalText, replacementRange: Self.notFound)
            return Outcome(consumed: true, call: .insertText)
        }
        client.insertText(word, replacementRange: Self.notFound)
        return Outcome(consumed: false, call: .insertText)
    }

    /// Whether the marked word is in the view of a terminal that puts its caret right after it, as
    /// Terminal does. A text box of the same app, such as its find bar, gives the whole word as its
    /// selection. The other terminals place the caret elsewhere, and one rule does not fit them:
    /// some pass the key on, some keep what it types in the command being edited (D13).
    private static func isTerminalView(_ client: some MarkedTextClient) -> Bool {
        let marked = ClientRange.sanitized(client.markedRange())
        guard marked.location != NSNotFound, marked.length > 0 else { return false }
        return client.selectedRange() == NSRange(location: marked.upperBound, length: 0)
    }

    /// Forgets the marked text without any client call: only when there is no client
    /// left to commit to (D18). The app keeps or drops its marked text itself.
    public mutating func abandon(engine: inout VietEngine) {
        engine.reset()
        text.removeAll()
        detached = false
    }

    // MARK: - Keys

    private mutating func character(
        _ scalar: Unicode.Scalar, engine: inout VietEngine,
        client: some MarkedTextClient
    ) -> Outcome {
        if detached {
            // D33: the rest of an over-long word goes in as typed.
            let action = engine.handle(scalar)
            if !engine.isComposing { detached = false }
            if case .replace = action {
                // The engine never replaces in overflow; if it did, the text it would edit
                // is already committed: start over with the key as typed.
                engine.reset()
                detached = false
            }
            return typeCharacter(scalar, client: client)
        }

        let action = engine.handle(scalar)
        switch action {
        case .passThrough:
            if engine.isComposing {
                text.append(scalar)
            } else if text.isEmpty {
                // Not in a word (punctuation, a space between words).
                return typeCharacter(scalar, client: client)
            } else {
                // The word ended with nothing to restore: commit it with the key, one call.
                text.append(scalar)
            }
        case .replace(let deleteCount, let insert):
            if !apply(deleteCount: deleteCount, insert: insert) {
                // Cannot happen while `text` mirrors the engine's screen: keep what is shown
                // and add the key as typed, in one call (D13).
                text.append(scalar)
                let call = commit(engine: &engine, client: client)
                return Outcome(consumed: call == .insertText, call: call)
            }
        }

        if !engine.isComposing {
            // Word ended (D4 boundary, restored if needed): the key is part of `text`.
            detached = false
            let string = Self.string(text)
            text.removeAll()
            client.insertText(string, replacementRange: Self.notFound)
            return Outcome(consumed: true, call: .insertText)
        }
        if text.count > Self.maxMarkedLength {
            // Commit the long run now; the rest of the word is `detached`.
            let string = Self.string(text)
            text.removeAll()
            detached = true
            client.insertText(string, replacementRange: Self.notFound)
            return Outcome(consumed: true, call: .insertText)
        }
        showMarked(client)
        return Outcome(consumed: true, call: .setMarkedText)
    }

    private mutating func backspace(engine: inout VietEngine, client: some MarkedTextClient)
        -> Outcome
    {
        if detached || text.isEmpty {
            // Nothing marked: the app deletes a character of committed text itself.
            engine.backspace()
            if !engine.isComposing { detached = false }
            return Outcome(consumed: false, call: .none)
        }
        // The last character marked goes, marks included, as the engine drops it (D32).
        text.removeLast()
        engine.backspace()
        if !engine.isComposing && !text.isEmpty {
            // The engine dropped the word but letters are still shown: keep them.
            let string = Self.string(text)
            text.removeAll()
            client.insertText(string, replacementRange: Self.notFound)
            return Outcome(consumed: true, call: .insertText)
        }
        // Empty text clears the marked text: the word is gone.
        showMarked(client)
        return Outcome(consumed: true, call: .setMarkedText)
    }

    // MARK: - Helpers

    /// One `insertText` at the caret of a character outside any marked word (N3, "Vì sao Dấu
    /// tự chèn ký tự").
    private func typeCharacter(_ scalar: Unicode.Scalar, client: some MarkedTextClient) -> Outcome {
        client.insertText(String(Character(scalar)), replacementRange: Self.notFound)
        return Outcome(consumed: true, call: .insertText)
    }

    /// Applies an engine replacement to the marked text; false, with the text unchanged, if
    /// it would delete more than is marked.
    private mutating func apply(deleteCount: Int, insert: TextBuffer) -> Bool {
        guard deleteCount >= 0, deleteCount <= text.count else { return false }
        text.removeLast(deleteCount)
        text.append(contentsOf: insert)
        return true
    }

    private func showMarked(_ client: some MarkedTextClient) {
        let string = Self.string(text)
        client.setMarkedText(
            string,
            selectionRange: NSRange(location: string.utf16.count, length: 0),
            replacementRange: Self.notFound)
    }

    /// The marked text as the app gets it. A string that names no look is drawn in the app's own: a
    /// background over the word in AppKit, CapCut and LibreOffice (D13). InputMethodKit's
    /// `mark(forStyle:at:)` adds a near-black color to the underline, lost in a dark field.
    public static func underlined(_ text: String) -> NSAttributedString {
        NSAttributedString(
            string: text, attributes: [.underlineStyle: NSUnderlineStyle.single.rawValue])
    }

    static func string(_ scalars: [Unicode.Scalar]) -> String {
        var view = String.UnicodeScalarView()
        view.append(contentsOf: scalars)
        return String(view)
    }
}

/// Whether underline mode is on for a client app: the app's rule asks for it (D5, D13).
public enum UnderlineMode {
    public static func isOn(settings: DauSettings, bundleID: String) -> Bool {
        guard !bundleID.isEmpty, bundleID != "?" else { return false }
        return settings.rule(for: bundleID)?.underline ?? false
    }
}
