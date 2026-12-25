import DauEngine
import DauShared
import Foundation
import Testing

@testable import DauInputMethodCore

/// Answers `selectedRange` from a list, one answer per call, the last one kept: what the
/// app shows while it still holds a key and once it has applied it. The text before an
/// answer is `text`, cut at the answer.
final class QueuedClient: InPlaceClient {
    var answers: [NSRange] = []
    var text = ""
    private(set) var selections = 0
    private(set) var inserts: [(text: String, range: NSRange)] = []

    func selectedRange() -> NSRange {
        selections += 1
        return answers.count > 1
            ? answers.removeFirst() : answers.first ?? NSRange(location: NSNotFound, length: 0)
    }

    func text(in range: NSRange) -> String? {
        let units = Array(text.utf16)
        guard range.location >= 0, range.location + range.length <= units.count else { return nil }
        return String(
            decoding: units[range.location..<(range.location + range.length)], as: UTF16.self)
    }

    func insertText(_ text: String, replacementRange: NSRange) {
        inserts.append((text, replacementRange))
    }
    func pause(_ seconds: TimeInterval) { waitClock += seconds }
    private(set) var waitClock: TimeInterval = 0
}

/// N3 "Ngoại lệ sau phím di chuyển chưa áp": Safari holds ⇧⌥← in WebKit's key queue while
/// the input method's calls reach the page at once (`docs/internal/research/LateAnswerFixes.md`
/// 5.1). Answers below are those logged in Safari on a busy page
/// (`docs/internal/Compatibility.md` 5.10).
@Suite("InPlaceComposer: a key right after a key that moves the caret (N3)")
struct MoveKeyTests {
    struct Session {
        var engine = VietEngine(options: DauSettings.defaults.engineOptions)
        var composer = InPlaceComposer()
        let client = QueuedClient()
        var now: TimeInterval = 0
        var last = InPlaceComposer.Outcome()

        /// "Xem" typed in an empty field, the first key's D20 read answered at 0.
        static func typedXem() -> Session {
            var s = Session()
            s.client.answers = [NSRange(location: 0, length: 0)]
            s.type("Xem")
            s.client.text = "Xem"
            return s
        }

        mutating func key(_ route: KeyRoute, after seconds: TimeInterval = 0.01) {
            now += seconds
            last = composer.handle(route, time: now, engine: &engine, client: client)
        }

        mutating func type(_ keys: String, after seconds: TimeInterval = 0.01) {
            for scalar in keys.unicodeScalars { key(.character(scalar), after: seconds) }
        }
    }

    @Test("arrows, Home, End and the page keys move the caret, with any modifier")
    func routes() {
        #expect(
            KeyRouter.route(
                keyCode: 0x7B, modifiers: [.shift, .option, .function, .numericPad],
                characters: "\u{F702}") == .move)
        #expect(
            KeyRouter.route(
                keyCode: 0x7C, modifiers: [.command, .function, .numericPad],
                characters: "\u{F703}") == .move)
        #expect(
            KeyRouter.route(keyCode: 0x73, modifiers: .function, characters: "\u{F729}") == .move)
        #expect(
            KeyRouter.route(keyCode: 0x79, modifiers: .function, characters: "\u{F72D}") == .move)
        #expect(KeyRouter.route(keyCode: 0x35, modifiers: [], characters: "\u{1B}") == .ignore)
        #expect(
            KeyRouter.route(keyCode: 0x75, modifiers: .function, characters: "\u{F728}") == .ignore)
    }

    @Test("Xem ⇧⌥← X: the X waits until the page shows the selection, then overtypes it")
    func waitsForSelection() {
        var s = Session.typedXem()
        s.key(.move)
        s.client.answers = [
            NSRange(location: 3, length: 0), NSRange(location: 3, length: 0),
            NSRange(location: 0, length: 3),
        ]
        s.type("X")
        #expect(s.last.kind == .overtype)
        #expect(s.last.consumed == false)
        #expect(s.last.backspaceWait?.applied == true)
        #expect(s.last.backspaceWait?.asks == 2)
        #expect(s.client.inserts.map(\.text) == ["X", "e", "m"])
    }

    @Test(
        "an arrow that left the caret where it was: the key waits the whole limit once, then goes on"
    )
    func arrowThatDidNotMove() {
        var s = Session.typedXem()
        s.key(.move)
        s.client.answers = [NSRange(location: 3, length: 0)]
        s.type("X")
        #expect(s.last.backspaceWait?.applied == false)
        #expect((s.last.backspaceWait?.waited ?? 0) >= InPlaceComposer.backspaceWaitLimit)
        #expect(s.last.consumed == true)
        s.client.answers = []
        s.type("i")
        #expect(s.last.backspaceWait == nil)
    }

    @Test(
        "a wait for a ⌫ that ran out with the same answer at every ask: no key waits on that client until the next activation"
    )
    func answersStillWhileWaiting() {
        var s = Session.typedXem()
        s.client.answers = [NSRange(location: 3, length: 0)]
        s.key(.backspace)
        s.type("X")
        #expect(s.last.backspaceWait?.applied == false)
        // The ⌫ and "X" (Telex's tilde) applied: the field holds "Xẽ", followed at 2.
        #expect(s.composer.tracker.followed.caret == 2)
        s.client.text = "Xẽ"
        s.client.answers = [NSRange(location: 2, length: 0)]
        s.key(.move)
        let asked = s.client.selections
        s.type("Y")
        #expect(s.last.backspaceWait == nil)
        #expect(s.client.selections - asked <= 1)  // the D20 read only
        s.composer.activate()
        s.type("Z")
        let caret = s.composer.tracker.followed.caret ?? -1
        s.key(.move)
        s.client.answers = [NSRange(location: caret, length: 0)]
        s.type("W")
        #expect(caret >= 0)
        #expect(s.last.backspaceWait != nil)
    }

    @Test("a wait that saw the answer move: the client keeps being waited on")
    func answersMoveWhileWaiting() {
        var s = Session.typedXem()
        s.key(.move)
        s.client.answers = [NSRange(location: 3, length: 0), NSRange(location: 0, length: 3)]
        s.type("X")
        #expect(s.last.backspaceWait?.applied == true)
        s.client.text = "X"
        s.client.answers = [NSRange(location: 1, length: 0)]
        s.type("in")
        s.key(.move)
        s.client.text = "Xin"
        s.client.answers = [NSRange(location: 3, length: 0), NSRange(location: 0, length: 3)]
        s.type("A")
        #expect(s.last.backspaceWait?.applied == true)
    }

    @Test("a move key that left the caret where it was teaches nothing: the next move still waits")
    func stillAfterMoveKeyTeachesNothing() {
        var s = Session.typedXem()
        s.key(.move)
        s.client.answers = [NSRange(location: 3, length: 0)]
        s.type("X")
        #expect(s.last.backspaceWait?.applied == false)
        // x is Telex's tilde: the field holds "Xẽm", followed at 3.
        s.client.text = "Xẽm"
        s.client.answers = [NSRange(location: 3, length: 0)]
        s.key(.move)
        s.type("Y")
        #expect(s.last.backspaceWait != nil)
    }

    @Test("a key later than the wait window, or after a click, does not wait")
    func noWait() {
        var late = Session.typedXem()
        late.key(.move)
        late.client.answers = [NSRange(location: 3, length: 0)]
        late.type("X", after: InPlaceComposer.backspaceWaitWindow)
        #expect(late.last.backspaceWait == nil)

        var clicked = Session.typedXem()
        clicked.key(.move)
        clicked.composer.noteEvent(at: clicked.now + 0.005)
        clicked.client.answers = [NSRange(location: 3, length: 0)]
        clicked.type("X")
        #expect(clicked.last.backspaceWait == nil)
    }

    @Test("a caret not followed before the arrow: nothing to wait for")
    func caretUnknown() {
        var s = Session()
        s.key(.move)
        s.client.answers = [NSRange(location: 3, length: 0)]
        s.type("X")
        #expect(s.last.backspaceWait == nil)
    }

    /// "Tooi yeeu Ha Nooij←←←←f" (regression case `arrow-edit`), keys 80 ms apart; `f` gets
    /// `carets` as the first answers.
    static func arrowEdit(answeredFirst carets: [Int]) -> InPlaceSession {
        var s = InPlaceSession()
        s.interval = 0.08
        s.type("Tooi yeeu Ha Nooij")
        for _ in 0..<4 {
            s.key(.step(-1))
            s.doc.cursor -= 1
        }
        s.doc.loggedSelections = carets.map { NSRange(location: $0, length: 0) }
        s.type("f")
        return s
    }

    /// Safari, busy page (`docs/internal/Compatibility.md` 5.1, case `arrow-edit`): the first
    /// answer was 13 or 12, then the page took the rest of the run one key at a time.
    @Test(
        "Ha Nooij ←←←← f with the first answers inside the run: the f waits for the whole run",
        arguments: [[13, 12, 11], [12, 11]])
    func arrowRunHeld(carets: [Int]) {
        let s = Self.arrowEdit(answeredFirst: carets)
        #expect(s.doc.text == "Tôi yêu Hà Nội")
        #expect(s.waits.last??.applied == true)
        #expect(s.waits.last??.asks == carets.count)
    }

    @Test("Ha Nooij ←←←← f with the caret at the end of the run: no wait")
    func arrowRunApplied() {
        let s = Self.arrowEdit(answeredFirst: [])
        #expect(s.doc.text == "Tôi yêu Hà Nội")
        #expect(s.waits.last == .some(nil))
    }

    /// Chrome's answers, as in `InPlaceComposerTests.backspaceNeverShown`.
    @Test(
        "an answer from before the run that never moves: one wait within the limit, then the answer stands as without waiting"
    )
    func arrowRunNeverShown() {
        let s = Self.arrowEdit(answeredFirst: Array(repeating: 14, count: 100))
        let wait = s.waits.last ?? nil
        #expect(wait?.applied == false)
        #expect(
            (wait?.waited ?? 1) < InPlaceComposer.backspaceWaitLimit
                + InPlaceComposer.backspaceWaitStep)
        // The D20 read took the answer before the run, as with no wait.
        #expect(s.doc.text == "Tôi yêu Ha Nồi")
    }

    @Test(
        "a run of ← whose answer never moves teaches nothing (N3 \"Chỉ chờ khi có ích\"): the next move still waits"
    )
    func stillAfterStepRunTeachesNothing() {
        var s = Session.typedXem()
        s.key(.step(-1))
        s.key(.step(-1))
        s.client.answers = [NSRange(location: 3, length: 0)]
        s.type("X")
        #expect(s.last.backspaceWait?.applied == false)
        let caret = s.composer.tracker.followed.caret ?? -1
        #expect(caret >= 0)
        s.key(.step(-1))
        s.client.answers = [NSRange(location: caret, length: 0)]
        s.type("Y")
        #expect(s.last.backspaceWait != nil)
    }

    @Test("⇧← ⇧← X in an app that applies keys at once: no wait, the X overtypes both letters")
    func shiftArrowRunApplied() {
        var s = Session.typedXem()
        s.key(.move)
        s.key(.move)
        s.client.answers = [NSRange(location: 1, length: 2)]
        s.type("X")
        #expect(s.last.kind == .overtype)
        #expect(s.last.backspaceWait == nil)
    }

    @Test("⇧← ⇧← X while the app holds the run: the X waits as for one key, until the answer moves")
    func shiftArrowRunHeld() {
        var s = Session.typedXem()
        s.key(.move)
        s.key(.move)
        s.client.answers = [NSRange(location: 3, length: 0), NSRange(location: 1, length: 2)]
        s.type("X")
        #expect(s.last.kind == .overtype)
        #expect(s.last.backspaceWait?.applied == true)
        #expect(s.last.backspaceWait?.asks == 1)
    }

    @Test("one plain ←: any other answer is the key applied, as for every single move key")
    func singleStep() {
        var s = Session.typedXem()
        s.key(.step(-1))
        s.client.answers = [NSRange(location: 3, length: 0), NSRange(location: 1, length: 0)]
        s.type("X")
        #expect(s.last.backspaceWait?.applied == true)
        #expect(s.last.backspaceWait?.asks == 1)
    }

    @Test(
        "a run of ← past the start of the text: the key waits the whole limit once, takes the last answer, and later runs still wait"
    )
    func stepRunPastStart() {
        var s = Session.typedXem()
        for _ in 0..<4 { s.key(.step(-1)) }
        s.client.answers = [NSRange(location: 1, length: 0), NSRange(location: 0, length: 0)]
        s.type("X")
        #expect(s.last.backspaceWait?.applied == false)
        #expect((s.last.backspaceWait?.waited ?? 0) >= InPlaceComposer.backspaceWaitLimit)
        let caret = s.composer.tracker.followed.caret ?? -1
        #expect(caret >= 0)
        s.key(.step(-1))
        s.key(.step(-1))
        s.client.answers = [NSRange(location: caret, length: 0)]
        s.type("Y")
        #expect(s.last.backspaceWait != nil)
    }
}
