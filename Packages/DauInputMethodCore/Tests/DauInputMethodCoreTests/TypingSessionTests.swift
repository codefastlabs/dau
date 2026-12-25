import AppKit
import DauEngine
import DauShared
import Foundation
import Testing

@testable import DauInputMethodCore

@Suite("TypingSession: characters held after a ⌘ shortcut (D11 \"Bản sao phím bổ trợ\")")
struct TypingSessionHoldTests {
    /// A session on a client that has sent a copy of ⌘ before, with `text` typed.
    private static func copyingClient(typed text: String) -> FakeSessionHost {
        let host = FakeSessionHost()
        host.command(true, held: true, at: 1)
        host.command(false, held: false, at: 1.1)
        #expect(host.command(true, held: false, at: 2) == .copy)
        #expect(host.command(false, held: false, at: 2.01) == .copy)
        host.type(text)
        return host
    }

    /// ⌘A on the keyboard: ⌘ down, the key, ⌘ up. The app has not run it yet.
    private static func commandA(_ host: FakeSessionHost, at time: TimeInterval) {
        host.command(true, held: true, at: time)
        host.key(.ignore, command: true)
        host.command(false, held: false, at: time + 0.05)
    }

    @Test("a shortcut that may move the focus counts until the field has a key")
    func shortcutMayLeaveField() {
        let host = FakeSessionHost("nay")
        host.key(.ignore, command: true)
        #expect(host.session.inPlace.activation.shortcutSinceAnswer == .other)
        for key in [KeyRoute.backspace, .endWord, .move, .step(-1), .ignore] {
            host.key(.ignore, command: true, focus: .mayLeaveField)
            #expect(host.session.inPlace.activation.shortcutSinceAnswer == .mayLeaveField)
            host.key(key)
            #expect(host.session.inPlace.activation.shortcutSinceAnswer == .other)
        }
        host.key(.ignore, command: true, focus: .changesNoText)
        #expect(host.session.inPlace.activation.shortcutSinceAnswer == .other)
        host.key(.ignore, command: true, focus: .mayLeaveField)
        host.key(.ignore, command: true, focus: .changesNoText)
        #expect(host.session.inPlace.activation.shortcutSinceAnswer == .mayLeaveField)
        host.key(.ignore, command: true, focus: .other)
        #expect(host.session.inPlace.activation.shortcutSinceAnswer == .other)
        host.current = SessionDocument("nay")
        host.type("f")
        #expect(host.session.inPlace.activation.shortcutSinceAnswer == nil)
        #expect(host.current?.text == "này")
    }

    @Test("held until the copy of the ⌘ release, then typed in one insertion over the selection")
    func typedAtCopy() {
        let host = Self.copyingClient(typed: "Hoom nay")
        let doc = host.current!
        Self.commandA(host, at: 10)
        let before = doc.document.calls.count
        host.type("Chucs")
        #expect(doc.document.calls.count == before)
        #expect(host.kinds.suffix(5).allSatisfy { $0 == .held })
        doc.selectAll()
        #expect(host.command(true, held: false, at: 10.3) == .copy)
        #expect(doc.document.calls.count == before)  // the copy of the press is not the release
        #expect(host.command(false, held: false, at: 10.31) == .copyAfterShortcut)
        #expect(doc.text == "Chúc")
        #expect(doc.document.calls.count == before + 1)
        #expect(host.heldTyped.map(\.kind) == [.heldTyped])
        host.type(" muwngf ")
        #expect(doc.text == "Chúc mừng ")
    }

    @Test("a client that never sent a copy: nothing is held")
    func noCopies() {
        let host = FakeSessionHost()
        Self.commandA(host, at: 10)
        host.type("a")
        #expect(host.waits.isEmpty)
        #expect(host.current?.text == "a")
    }

    @Test("an ignored key without ⌘ (Esc) holds nothing; nor does ⌘ with a move key")
    func notAShortcut() {
        let host = Self.copyingClient(typed: "")
        host.key(.ignore)
        host.key(.move, command: true)
        host.type("a")
        #expect(host.waits.isEmpty)
        #expect(host.current?.text == "a")
    }

    @Test("underline mode holds nothing after a shortcut")
    func underline() {
        let host = Self.copyingClient(typed: "")
        host.session.apply(.defaults, underline: true)
        Self.commandA(host, at: 10)
        host.type("a")
        #expect(host.waits.isEmpty)
        #expect(host.current?.marked == "a")
    }

    @Test("the copy never comes: typed when the wait runs out, and the next shortcut holds nothing")
    func waitRunsOut() {
        let host = Self.copyingClient(typed: "")
        Self.commandA(host, at: 10)
        host.type("ddi")
        host.runOut(.shortcut)
        #expect(host.current?.text == "đi")
        #expect(host.notes == ["shortcut-wait-ran-out"])
        Self.commandA(host, at: 20)
        host.type("a")
        #expect(host.waits.isEmpty)
        #expect(host.current?.text == "đia")
    }

    @Test("the wait of an earlier hold does not end a later one")
    func staleWait() {
        let host = Self.copyingClient(typed: "")
        Self.commandA(host, at: 10)
        Self.commandA(host, at: 11)
        #expect(host.waits.map(\.wait) == [.shortcut, .shortcut])
        host.type("ddi")
        host.runOut(.shortcut)  // the first hold's
        #expect(host.current?.text == "")
        #expect(host.notes.isEmpty)
        host.runOut(.shortcut)
        #expect(host.current?.text == "đi")
    }

    @Test("a wait that runs out after the characters were typed does nothing")
    func waitAfterTyped() {
        let host = Self.copyingClient(typed: "")
        Self.commandA(host, at: 10)
        host.type("a")
        host.key(.endWord)
        #expect(host.current?.text == "a\n")
        #expect(host.command(true, held: false, at: 10.3) == .copy)
        #expect(host.command(false, held: false, at: 10.31) == .copy)  // no hold waits for it
        host.runOut(.shortcut)
        #expect(host.current?.text == "a\n")
        #expect(host.notes.isEmpty)
        Self.commandA(host, at: 20)
        host.type("b")
        #expect(host.current?.text == "a\n")  // still a client that sends copies
    }

    @Test("any other key types the held characters first, then acts")
    func otherKey() {
        let cases: [(KeyRoute, String)] = [
            (.endWord, "đi\n"), (.backspace, "đ"), (.move, "đi"), (.ignore, "đi"),
        ]
        for (route, text) in cases {
            let host = Self.copyingClient(typed: "")
            Self.commandA(host, at: 10)
            host.type("ddi")
            host.key(route)
            #expect(host.current?.text == text, "\(route)")
            #expect(host.current?.insertCount == 1, "\(route)")
        }
    }

    enum Ending: CaseIterable { case click, commit, deactivate, settings, reset }

    @Test("every event that ends the word types the held characters", arguments: Ending.allCases)
    func ending(_ ending: Ending) {
        let host = Self.copyingClient(typed: "")
        Self.commandA(host, at: 10)
        host.type("ddi")
        switch ending {
        case .click: host.mouseDown()
        case .commit: host.commitComposition()
        case .deactivate: host.deactivateServer()
        case .settings: host.session.apply(.defaults, underline: true)
        case .reset: host.session.reset(sender: nil)  // falls back to the session's sender
        }
        #expect(host.current?.text == "đi")
        #expect(host.current?.insertCount == 1)
        #expect(!host.session.isComposing)
    }

    @Test("a new client or a closed session: the held characters go nowhere")
    func dropped() {
        for end in [{ $0.clientChanged() }, { $0.close() }]
            as [(TypingSession<FakeSessionHost>) -> Void]
        {
            let host = Self.copyingClient(typed: "")
            Self.commandA(host, at: 10)
            host.type("ddi")
            end(host.session)
            host.runOut(.shortcut)
            #expect(host.current?.text == "")
            #expect(host.heldTyped.isEmpty)
        }
    }

    @Test("no client left when the wait runs out: no crash, nothing typed")
    func clientGone() {
        let host = Self.copyingClient(typed: "")
        let doc = host.current!
        Self.commandA(host, at: 10)
        host.type("ddi")
        host.current = nil
        host.runOut(.shortcut)
        #expect(doc.text == "")
    }

    @Test("a character typed by the client from inside a call stays behind the held ones")
    func characterWhileBusy() {
        let host = Self.copyingClient(typed: "")
        Self.commandA(host, at: 10)
        host.type("dd")
        host.session.reentry.run { #expect(host.key(.character("i"))) }
        #expect(host.current?.text == "")
        host.session.typeHeldKeys(sender: host.current)
        #expect(host.current?.text == "đi")
    }
}

@Suite("TypingSession: the app asks to end the word (commitComposition, D4)")
struct TypingSessionCommitTests {
    @Test("the word is restored when the wait ends, not before")
    func restored() {
        let host = FakeSessionHost()
        host.type("Sunrise")
        host.commitComposition()
        #expect(host.current?.text == "Sủnise")
        #expect(host.waits.map(\.wait) == [.commitSettle])
        host.runOut(.commitSettle)
        #expect(host.current?.text == "Sunrise")
        #expect(host.notes == ["commit-restore"])
    }

    @Test("deactivateServer, a click or a key during the wait: no restore")
    func endedDuringWait() {
        for end in [{ $0.deactivateServer() }, { $0.mouseDown() }, { $0.key(.move) }]
            as [(FakeSessionHost) -> Void]
        {
            let host = FakeSessionHost()
            host.type("Sunrise")
            host.commitComposition()
            end(host)
            host.runOut(.commitSettle)
            #expect(host.current?.text == "Sủnise")
            #expect(host.notes.isEmpty)
        }
    }

    @Test("a click right after a Return the app ran itself restores the word before it (D4)")
    func clickAfterWithheldReturn() {
        for (unseen, inTypedClient, expected, kind) in [
            (true, true, "Sunrise\n", PerfLog.Kind.unseenWordEnd),
            (false, true, "Sủnise", .reset), (true, false, "Sủnise\n", .reset),
        ] {
            let host = FakeSessionHost()
            host.type("Sunrise")
            if unseen { host.current?.document.defaultAction(.endWord) }
            host.mouseDown(inTypedClient: inTypedClient)
            #expect(host.current?.text == expected)
            #expect(host.kinds.last == kind)
            #expect(!host.session.isComposing)
        }
    }

    @Test("⌃ going down after such a Return restores the word and lets the next one go on")
    func controlAfterWithheldReturn() {
        let host = FakeSessionHost()
        host.type("Sunrise")
        host.current?.document.defaultAction(.endWord)
        #expect(host.modifiers(.control) == .unseenWordEnd)
        #expect(host.modifiers([]) == .shortcutKept)
        #expect(host.modifiers(.control) == nil)
        host.type("tooi ")
        #expect(host.current?.text == "Sunrise\ntôi ")
    }

    @Test("the wait of an earlier request does not end the word of a later one")
    func staleWait() {
        let host = FakeSessionHost()
        host.type("Sunrise")
        host.commitComposition()
        host.key(.move)
        host.type(" Sunrise")
        host.commitComposition()
        host.runOut(.commitSettle)  // the first request's
        #expect(host.current?.text == "Sủnise Sủnise")
        host.runOut(.commitSettle)
        #expect(host.current?.text == "Sủnise Sunrise")
    }

    @Test("underline mode, a word that stays as it is, or a sender that takes no text: ends now")
    func noWait() {
        let marked = FakeSessionHost(underline: true)
        marked.type("Sunrise")
        marked.commitComposition()
        #expect(marked.current?.text == "Sủnise")

        let plain = FakeSessionHost()
        plain.type("Vieetj")
        plain.commitComposition()
        #expect(plain.current?.text == "Việt")

        let odd = FakeSessionHost()
        odd.type("Sunrise")
        odd.session.reentry.run { odd.session.commitRequested(sender: "no client") }
        #expect(odd.current?.text == "Sủnise")

        for host in [marked, plain, odd] {
            #expect(host.waits.isEmpty && !host.session.isComposing)
        }
    }

    @Test("the client is gone when the wait ends: the word resets")
    func clientGone() {
        let host = FakeSessionHost()
        let doc = host.current!
        host.type("Sunrise")
        host.commitComposition()
        host.current = nil
        host.runOut(.commitSettle)
        #expect(doc.text == "Sủnise")
        #expect(!host.session.isComposing)
    }

    @Test("underline mode turned on during the wait: no restore")
    func modeChanged() {
        let host = FakeSessionHost()
        host.type("Sunrise")
        host.commitComposition()
        host.session.apply(.defaults, underline: true)
        host.runOut(.commitSettle)
        #expect(host.current?.text == "Sủnise")
    }
}

@Suite("TypingSession: resets and settings (D4, D13, D18)")
struct TypingSessionResetTests {
    @Test("a marked word is committed to the client that shows it, not to the event's")
    func markedClient() {
        let host = FakeSessionHost(underline: true)
        let old = host.current!
        host.type("vieet")
        #expect(old.marked == "viêt")
        let new = SessionDocument()
        host.current = new
        #expect(host.session.reset(sender: new))
        #expect(old.text == "viêt" && new.text == "")
    }

    @Test("the client changed: the marked word goes to the client that shows it")
    func clientChanged() {
        let host = FakeSessionHost(underline: true)
        let old = host.current!
        host.type("vieet")
        host.current = SessionDocument()
        host.session.clientChanged()
        #expect(old.text == "viêt" && host.current?.text == "")
    }

    @Test(
        "underline: ⌃, ⌥ or ⌘ going down commits the word as shown, so the shortcut finds none",
        arguments: [NSEvent.ModifierFlags.control, .option, .command])
    func modifierCommitsMarkedWord(_ modifier: NSEvent.ModifierFlags) {
        let host = FakeSessionHost(underline: true)
        // Not restored, as a shortcut restores nothing (D4).
        host.type("chaof Sunrise")
        let shown = host.current!.marked
        #expect(shown != "Sunrise")
        #expect(host.modifiers(modifier) == .commit)
        #expect(host.current?.text == "chào " + shown)
        #expect(host.current?.marked == "")
        #expect(!host.session.isComposing)
        let inserts = host.current?.insertCount
        host.key(.ignore)
        #expect(host.modifiers([]) == nil)
        #expect(host.current?.insertCount == inserts)
        host.type(" as ")
        #expect(host.current?.text == "chào " + shown + " á ")
    }

    @Test("underline: a modifier outside a word, or ⇧ in one, sends nothing")
    func modifierSendsNothing() {
        let host = FakeSessionHost(underline: true)
        #expect(host.modifiers(.control) == nil)
        #expect(host.modifiers([]) == nil)
        host.type("chaof b")
        let inserts = host.current?.insertCount
        #expect(host.modifiers(.shift) == nil)
        #expect(host.modifiers([]) == nil)
        #expect(host.current?.insertCount == inserts)
        #expect(host.current?.marked == "b")
    }

    @Test("underline: a key goes in as text only in an app that is a terminal, at its view")
    func keyInTerminal() {
        /// The text after "banj" and Return; `isTerminalView`: with the answers of Terminal.
        func text(inTerminal: Bool, isTerminalView: Bool) -> String? {
            let host = FakeSessionHost(underline: true, inTerminal: inTerminal)
            host.type("banj")
            if isTerminalView {
                host.current?.document.loggedSelections = [NSRange(location: 295, length: 0)]
                host.current?.loggedMarkedRange = NSRange(location: 292, length: 3)
            }
            host.key(.endWord, terminalText: "\r")
            return host.current?.text
        }
        #expect(text(inTerminal: true, isTerminalView: true) == "bạn\r")
        #expect(text(inTerminal: true, isTerminalView: false) == "bạn\n")
        #expect(text(inTerminal: false, isTerminalView: true) == "bạn\n")

        let inPlace = FakeSessionHost(inTerminal: true)
        inPlace.type("banj")
        #expect(!inPlace.key(.endWord, terminalText: "\r"))
        #expect(inPlace.current?.text == "bạn\n")
    }

    @Test(
        "in place: after ⌃, ⌥ or ⌘ with no key seen, the word goes on only if the caret has not moved",
        arguments: [NSEvent.ModifierFlags.control, .option, .command])
    func unseenShortcut(_ modifier: NSEvent.ModifierFlags) {
        for moved in [false, true] {
            let host = FakeSessionHost()
            host.type("vieet")
            #expect(host.modifiers(modifier) == nil)
            if moved { host.current!.document.cursor = 0 }
            #expect(host.modifiers([]) == (moved ? .reset : .shortcutKept))
            #expect(host.session.isComposing == !moved)
        }
    }

    @Test("⌘ goes down after a Return the app ran itself: the word before it is restored, once")
    func commandDownAfterUnseenReturn() {
        let host = FakeSessionHost()
        let doc = host.current!
        host.type("Sunrise")
        #expect(host.session.perform(.commandDown, time: 1, client: doc) == nil)
        #expect(host.session.isComposing)
        doc.document.defaultAction(.endWord)
        #expect(host.session.perform(.commandDown, time: 1, client: doc) == .unseenWordEnd)
        #expect(doc.text == "Sunrise\n")
        #expect(!host.session.isComposing)
        #expect(host.session.perform(.commandDown, time: 1, client: doc) == nil)
        #expect(host.session.perform(.unseenShortcut, time: 1, client: doc) == .shortcutKept)
    }

    @Test("a keyboard change before deactivateServer has no copy after it")
    func deactivateForgetsKeyboardChanges() {
        for deactivates in [false, true] {
            let host = FakeSessionHost()
            host.command(true, held: true, at: 1)
            host.command(false, held: false, at: 1.1)
            if deactivates { host.deactivateServer() }
            #expect(host.command(true, held: false, at: 2) == (deactivates ? .keyboard : .copy))
        }
    }

    @Test("the client that shows it is gone: committed to the event's, or dropped with no client")
    func markedClientGone() {
        for hasSender in [true, false] {
            let host = FakeSessionHost(underline: true)
            host.type("vieet")
            let new = SessionDocument()
            host.current = nil
            #expect(host.session.reset(sender: hasSender ? new : nil) == hasSender)
            #expect(new.text == (hasSender ? "viêt" : ""))
            #expect(host.notes == (hasSender ? [] : ["marked-abandoned"]))
            #expect(!host.session.isComposing)
        }
    }

    @Test("new engine options end the word as shown; the same settings again keep it")
    func settingsMidWord() {
        let host = FakeSessionHost()
        host.type("vieet")
        host.session.apply(.defaults, underline: false)
        #expect(host.session.isComposing)
        var vni = DauSettings.defaults
        vni.typingMethod = .vni
        host.session.apply(vni, underline: false)
        #expect(!host.session.isComposing)
        #expect(host.notes == ["options-changed"])
        host.type(" vie65t")
        #expect(host.current?.text == "viêt việt")
    }

    @Test("D20 follows the setting")
    func addMarks() {
        for on in [true, false] {
            let host = FakeSessionHost("toi")
            var settings = DauSettings.defaults
            settings.addMarksToTypedWords = on
            host.session.apply(settings, underline: false)
            host.type("s")
            #expect(host.current?.text == (on ? "tói" : "tois"))
        }
    }
}

@Suite("TypingSession: the client calls back from inside insertText (D18, KeyReentry)")
struct TypingSessionReentryTests {
    @Test("in-place: a commit request from inside a key's insertText runs after the key")
    func commitDuringInsert() {
        let host = FakeSessionHost()
        host.type("to")
        var calledBack = 0
        host.current?.onInsert = {
            calledBack += 1
            host.commitComposition()
            host.deactivateServer()
        }
        host.type("o")
        #expect(calledBack == 1)
        #expect(host.current?.text == "tô")
        #expect(!host.session.isComposing && !host.session.reentry.isBusy)
    }

    @Test("underline: a reset commits the word once, however often the client asks from inside it")
    func commitDuringResetCommit() {
        let host = FakeSessionHost(underline: true)
        host.type("vieet")
        var calledBack = 0
        host.current?.onInsert = {
            calledBack += 1
            host.commitComposition()
            host.deactivateServer()
        }
        host.mouseDown()
        #expect(calledBack == 1)
        #expect(host.current?.text == "viêt")
        #expect(!host.session.isComposing && !host.session.reentry.isBusy)
    }

    @Test(
        "in-place: a key the client sends from inside a key's insertText goes to the app; the word ends"
    )
    func keyDuringInsert() {
        let host = FakeSessionHost()
        host.type("to")
        var consumed: Bool?
        host.current?.onInsert = {
            host.current?.onInsert = nil
            consumed = host.key(.character("i"))
        }
        host.type("o")
        #expect(consumed == false)
        #expect(host.current?.text == "tôi")
        #expect(!host.session.isComposing)
    }

    @Test("a key typed by the client while a reset commits is left to the app")
    func keyDuringResetCommit() {
        let host = FakeSessionHost(underline: true)
        host.type("ddi")
        var consumed: Bool?
        host.current?.onInsert = {
            host.current?.onInsert = nil
            consumed = host.key(.character("a"))
        }
        host.mouseDown()
        #expect(consumed == false)
        #expect(host.current?.text == "đia")
        #expect(!host.session.isComposing)
    }
}
