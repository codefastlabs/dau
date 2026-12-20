import AppKit
@testable import DauInputMethodCore
import Testing

/// The sequences are those of the Debug logs of `regression.sh` in Chrome 159 and TextEdit
/// (`docs/internal/research/ChromeShortcutOrder.md` section 1.3): each step is the event's
/// modifiers and what the keyboard held as the input method handled it.
@Suite("ModifierCopies: modifier changes a client sends again, and the copy after a ⌘ shortcut (D11)")
struct ModifierCopiesTests {
    private typealias Step = (flags: NSEvent.ModifierFlags, held: NSEvent.ModifierFlags)

    /// Lets `#expect` call the mutating methods.
    private final class Client {
        var copies = ModifierCopies()
        init() {}
        func changes(_ steps: [Step]) -> [ModifierCopies.Change] {
            var result: [ModifierCopies.Change] = []
            for step in steps { result.append(copies.changed(to: step.flags, keyboardHolds: step.held)) }
            return result
        }
        func shortcutKey() -> Bool { copies.shortcutKey() }
        var waits: Bool { copies.waitsForShortcut }
    }

    /// ⇧ for a capital letter, sent again by the page.
    private static func learned() -> Client {
        let client = Client()
        _ = client.changes([(.shift, .shift), ([], []), (.shift, []), ([], [])])
        return client
    }

    @Test("idle page: each change comes again at once, and the ⌘ release copy ends the wait")
    func idlePage() {
        let copies = Client()
        #expect(copies.changes([(.command, .command), (.command, .command)]) == [.keyboard, .copy])
        #expect(copies.shortcutKey())
        #expect(copies.changes([([], []), ([], [])]) == [.keyboard, .copyAfterShortcut])
        #expect(!copies.waits)
    }

    /// `select-all` with `--busy 900:1000`: "C" and "h" were typed before the page returned ⌘A.
    @Test("busy page: the copies come after the next keys, and only the ⌘ release after the key ends the wait")
    func busyPage() {
        let copies = Self.learned()
        #expect(copies.changes([(.command, .command)]) == [.keyboard])
        #expect(copies.shortcutKey())
        #expect(copies.changes([([], []), (.shift, .shift), ([], [])]) == [.keyboard, .keyboard, .keyboard])
        #expect(copies.changes([(.command, [])]) == [.copy])
        #expect(copies.waits)
        #expect(copies.changes([([], [])]) == [.copyAfterShortcut])
        #expect(copies.changes([(.shift, []), ([], [])]) == [.copy, .copy])
    }

    @Test("a ⇧ release copied after the shortcut key but typed before it does not end the wait")
    func copyOfEarlierRelease() {
        let copies = Self.learned()
        _ = copies.changes([(.shift, .shift), ([], []), (.command, .command)])
        #expect(copies.shortcutKey())
        _ = copies.changes([([], [])])
        #expect(copies.changes([(.shift, []), ([], []), (.command, [])]) == [.copy, .copy, .copy])
        #expect(copies.waits)
        #expect(copies.changes([([], [])]) == [.copyAfterShortcut])
    }

    /// `undo-redo` at 10 ms: the keyboard state lags the events, and ⌘⇧Z follows ⌘Z.
    @Test("⌘Z then ⌘⇧Z at 10 ms: each wait ends at the copy of the ⌘ release after its own key")
    func undoThenRedo() {
        let copies = Client()
        #expect(copies.changes([(.command, .command), (.command, .command)]) == [.keyboard, .copy])
        #expect(copies.shortcutKey())
        #expect(copies.changes([([], .command), ([], [])]) == [.keyboard, .copyAfterShortcut])
        #expect(copies.changes([(.command, []), ([.command, .shift], [])]) == [.keyboard, .keyboard])
        #expect(copies.shortcutKey())
        #expect(copies.changes([(.command, []), ([.command, .shift], []), (.command, []), ([], [])])
            == [.copy, .copy, .keyboard, .keyboard])
        #expect(copies.changes([(.command, []), ([], [])]) == [.copy, .copyAfterShortcut])
    }

    @Test("TextEdit sends nothing again: no wait")
    func noCopies() {
        let copies = Client()
        #expect(copies.changes([(.command, .command), ([], []), (.shift, .shift), ([], [])])
            == [.keyboard, .keyboard, .keyboard, .keyboard])
        #expect(!copies.copies.sendsCopies)
        #expect(!copies.shortcutKey())
    }

    @Test("a client that sends copies, seen first at the shortcut key: no wait for that shortcut")
    func notLearnedYet() {
        let copies = Client()
        _ = copies.changes([(.command, .command)])
        #expect(!copies.shortcutKey())
    }
}
