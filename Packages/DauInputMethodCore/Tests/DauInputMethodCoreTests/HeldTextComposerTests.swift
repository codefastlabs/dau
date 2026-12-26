import DauEngine
import DauShared
import Foundation
import Testing

@testable import DauInputMethodCore

@Suite(
    "In-place mode with a client that holds only the word before the caret (answers from Grok Build logs)"
)
struct HeldTextComposerTests {
    final class Session {
        var engine = VietEngine(options: DauSettings.defaults.engineOptions)
        var composer = InPlaceComposer()
        let client = ScriptedClient()
        var now: TimeInterval = 0
        var last = InPlaceComposer.Outcome()
        var overCalls = 0

        /// Keys `gap` apart; `answers` by key index (a key that asks must have one).
        func type(
            _ keys: String, gap: TimeInterval = 0.01, answers: [Int: (Int, String)] = [:]
        ) {
            for (i, route) in routes(keys).enumerated() {
                now += gap
                if let a = answers[i] { client.answer = (a.0, a.1) }
                let (s, r, n) = (client.selections, client.reads, client.inserts.count)
                last = composer.handle(route, time: now, engine: &engine, client: client)
                if client.selections - s > 1 + last.allowedExtraAsks || client.reads - r > 1
                    || client.inserts.count - n > 1
                {
                    overCalls += 1
                }
                if answers[i] == nil, client.selections != s {
                    Issue.record("key \(i) asked with no answer set")
                }
            }
        }

        /// A key that only resets: ⌘L, or one that leaves the caret in its field (⌘S, Esc).
        func shortcut(mayLeaveField: Bool = true) {
            now += 0.5
            _ = composer.handle(.ignore, time: now, engine: &engine, client: client)
            if mayLeaveField { composer.noteFieldMayBeLeft() }
            now += 0.5
        }

        var lastInsert: (text: String, range: NSRange)? { client.inserts.last }
        /// The last insertText as "text location,length".
        var sent: String {
            guard let last = client.inserts.last else { return "-" }
            return "\(last.text) \(last.range.location),\(last.range.length)"
        }

        /// A new file in Grok Build's editor, "chiều này" typed: the D20 read at "c" answers 0,
        /// the replacements of "chiều" are on time, and "này" is where the answer (3 "nay")
        /// first differs from the caret followed from the start of the document.
        static func detected() -> Session {
            let s = Session()
            s.type(
                "chieeuf nayf",
                answers: [0: (0, ""), 4: (4, "chie"), 6: (5, "chiêu"), 11: (3, "nay")])
            return s
        }
    }

    @Test(
        "the held text is detected at the first word whose answer differs from the followed caret")
    func detection() {
        let s = Session.detected()
        #expect(s.composer.tracker.coordinates == .heldText)
        #expect(s.last.held.switched == .held)
        #expect(s.sent == "ày 1,2")
        #expect(s.overCalls == 0)
    }

    /// A new file in Grok Build's editor, keys 5 ms apart: at "s" the answer is 1 with "a", and the
    /// first answers at "j" measured there are states of one unit (`docs/internal/Compatibility.md` 5.4).
    @Test(
        "Sasng nay moj: a state of one unit at j switches to held text and gives mọ at 1,1",
        arguments: [(2, " o"), (1, "m"), (2, "mo")])
    func detectionAtFirstReplacementAfterSpace(_ location: Int, _ before: String) {
        let s = Session()
        s.type("Sasng nay moj", answers: [0: (0, ""), 2: (1, "a"), 12: (location, before)])
        #expect(s.composer.tracker.coordinates == .heldText)
        #expect(s.last.held.switched == .held)
        #expect(s.sent == "ọ 1,1")
        #expect(s.overCalls == 0)
    }

    /// The three answers measured at "j" in the editor of Grok Build 3.31.15 (`docs/internal/Compatibility.md`
    /// 5.4): 3 with "Hoc" (on time), 4 with "Hoc " (the cache before the ⌫), 1 with " "
    /// (after the space). Each gives the range 1,2 in the held word.
    @Test(
        "Hoc ⌫j after detection: each measured answer gives Học at 1,2",
        arguments: [
            (3, "Hoc", InPlaceComposer.HeldCheck.Answer.now), (4, "Hoc ", .before),
            (1, " ", .before),
        ])
    func addMarksAfterBackspace(
        _ location: Int, _ before: String, _ expected: InPlaceComposer.HeldCheck.Answer
    ) {
        let s = Session.detected()
        s.type(". Hoc ⌫j", answers: [7: (location, before)])
        #expect(s.last.kind == .seed)
        #expect(s.sent == "ọc 1,2")
        #expect(s.last.held.answer == expected)
        #expect(s.last.held.inHeldText && s.last.held.length == 3)
        #expect(s.overCalls == 0)
    }

    @Test(
        "D4 restore at a word end, D26 double key and a key after ⌫ (D32): ranges in the held word")
    func otherReplacements() {
        // "metr" shows "mẻt"; the space restores "etr " over "ẻt", ending at the held caret.
        let s = Session.detected()
        s.type(" metr ", answers: [4: (3, "met"), 5: (3, "mẻt")])
        #expect(s.sent == "etr  1,2")
        // "car" shows "cả"; the second r undoes the mark: "ar" over "ả".
        let d = Session.detected()
        d.type(" carr", answers: [3: (2, "ca"), 4: (2, "cả")])
        #expect(d.sent == "ar 1,1")
        // "hoaf" shows "hoà"; ⌫ goes to the app, and "s" marks the "ho" left.
        let b = Session.detected()
        b.type(" hoaf", answers: [4: (3, "hoa")])
        let inserts = b.client.inserts.count
        b.type("⌫", answers: [0: (3, "hoà")])
        #expect(b.last.backspaceTarget == .letter)
        #expect(b.last.consumed == false && b.client.inserts.count == inserts)
        b.type("s", answers: [0: (2, "ho")])
        #expect(b.sent == "ó 1,1")
        #expect(s.overCalls == 0 && d.overCalls == 0 && b.overCalls == 0)
    }

    /// The app runs Return itself: the field then holds nothing, which tells neither that Return
    /// nor what ⌫ deletes, so the word keeps the letters shown.
    @Test("⌫ after a Return the app kept: the word is not restored over other text")
    func backspaceAfterKeptReturn() {
        let s = Session.detected()
        s.type(" large", answers: [3: (2, "la"), 5: (3, "lảg")])
        s.type("⌫", answers: [0: (0, "")])
        #expect(s.last.backspaceTarget == .unknown)
        s.type(" ", answers: [0: (4, "lảge")])
        #expect(s.lastInsert?.text == " " && s.lastInsert?.range.location == NSNotFound)
        #expect(s.overCalls == 0)
    }

    /// The field answers with the word before its caret, which a late client counting from the
    /// start of the document could answer too.
    @Test(
        "the caret asked for at the first character: the word the field holds is replaced in it",
        arguments: [WordEndDelivery.unknown, .withheld(givenSince: 0)], [true, false])
    func firstWordAfterUnreadAnchor(delivery: WordEndDelivery, addMarks: Bool) {
        func sent(_ keys: String, _ answers: [Int: (Int, String)]) -> String {
            let s = Session()
            s.composer.wordEndDelivery = delivery
            s.composer.addMarksEnabled = addMarks
            s.type(keys, answers: answers)
            #expect(s.overCalls == 0, "\(keys)")
            return s.sent
        }
        #expect(sent(" as", [0: (0, ""), 2: (1, "a")]) == "á 0,1")
        #expect(sent("\"oo", [0: (0, ""), 2: (1, "o")]) == "ô 0,1")
        #expect(sent("(uw", [0: (0, ""), 2: (1, "u")]) == "ư 0,1")
        #expect(sent("(ddaa", [0: (0, ""), 2: (1, "d"), 4: (2, "đa")]) == "â 1,1")
        #expect(sent("- too", [0: (0, ""), 2: (1, " "), 4: (2, "to")]) == "ô 1,1")
        guard !addMarks else { return }
        #expect(sent("as as", [0: (0, ""), 1: (1, "a"), 4: (1, "a")]) == "á 0,1")
        #expect(sent("bas bas", [0: (0, ""), 2: (2, "ba"), 6: (2, "ba")]) == "á 1,1")
    }

    /// At the second "e" of "luyện đều" the held text is "đe". The word goes on at any pace,
    /// however many edits the answer lacks. The last answer is Chromium's copy while the page has
    /// the "d" that became "đ" selected: the "e" typed next went in at the start of that range.
    @Test(
        "an answer several edits old, at a human pace: the mark still goes in at the held caret",
        arguments: [
            (1, "đ"), (1, "d"), (1, " "), (5, "luyện"), (4, "luyê"), (1, "l"), (4, "nàye"),
            (1, "e"),
        ], [0.01, 0.08])
    func answerSeveralEditsOld(_ answer: (Int, String), gap: TimeInterval) {
        let s = Session.detected()
        s.type(
            " luyeenj ddee", gap: gap,
            answers: [5: (4, "luye"), 7: (5, "luyên"), 10: (1, "d"), 12: answer])
        #expect(s.sent == "ê 1,1", "\(answer)")
        #expect(s.last.kind == .late)
        #expect(s.overCalls == 0)
    }

    /// Grok Build 3.35.11 with its page stuck: at "j" of "viết laj" it answered position 6 with
    /// six units. It holds "viết " until it cuts that to " ".
    @Test(
        "the word before the last space not cut away yet: the mark goes in the word typed",
        arguments: [(6, "viết a"), (5, "viết "), (3, " la")], [0.01, 0.08])
    func wordNotCutAwayYet(_ answer: (Int, String), gap: TimeInterval) {
        let s = Session.detected()
        s.type(
            " vieets laj", gap: gap, answers: [4: (3, "vie"), 6: (4, "viêt"), 10: answer])
        #expect(s.sent == "ạ 1,1", "\(answer)")
        #expect(s.last.kind == .late)
    }

    /// The space gives "metr" back over "mẻt" (D4), so it is a replacement, not a key at the caret.
    @Test("the same after a word given back as typed", arguments: [0.01, 0.08])
    func restoredWordNotCutAwayYet(gap: TimeInterval) {
        let s = Session.detected()
        s.type(
            " metr laj", gap: gap, answers: [4: (3, "met"), 5: (3, "mẻt"), 8: (5, "metr ")])
        #expect(s.sent == "ạ 1,1")
        #expect(s.last.kind == .late)
    }

    /// The chat box beside the editor, answering on time: position 5 of "viết o".
    @Test("a word before the caret that the field still has on time: the mark goes at the answer")
    func chatBoxOnTime() {
        let s = Session.detected()
        s.composer.reset(engine: &s.engine)
        s.type(
            "vieets of", gap: 0.08,
            answers: [0: (0, ""), 3: (3, "vie"), 5: (4, "viêt"), 8: (6, "viết o")])
        #expect(s.sent == "ò 5,1")
        #expect(s.composer.tracker.coordinates == .document)
    }

    /// The caret set anew after the held text was detected, as by a click or ⌘L.
    static func movedElsewhere() -> Session {
        let s = Session.detected()
        s.composer.reset(engine: &s.engine)
        return s
    }

    /// "đi-ban" typed in an empty chat box; the answer at "j" may lack the last letters.
    @Test(
        "from the editor to a chat box: its text shows the field, the mark goes in the word typed",
        arguments: [(6, "đi-ban"), (5, "đi-ba"), (4, "đi-b")], [0.01, 0.08])
    func chatBoxAfterEditor(_ answer: (Int, String), gap: TimeInterval) {
        let s = Self.movedElsewhere()
        s.type("ddi-banj", gap: gap, answers: [0: (0, ""), 1: (1, "d"), 7: answer])
        #expect(s.sent == "ạn 4,2", "\(answer)")
        #expect(s.last.kind == (answer.0 == 6 ? .replace : .late))
        #expect(s.composer.tracker.coordinates == .document)
        #expect(s.last.held.switched == .doc)
        #expect(s.overCalls == 0)
        // Positions go on from there: "mới" one key late.
        s.type(" moiws", gap: gap, answers: [4: (9, "đi-bạn mo"), 5: (10, "đi-bạn mơi")])
        #expect(s.sent == "ới 8,2")
    }

    /// ⌘L moved the focus and no answer tells: at "d" the empty chat box answers with the space
    /// typed last in the editor. At the next key the page has the "d", or Chromium adds it to
    /// that space.
    @Test(
        "after ⌘L the text of the editor is not taken for the chat box's",
        arguments: [(1, "d"), (2, " d")])
    func chatBoxAnswersAsEditor(_ answer: (Int, String)) {
        let s = Session.detected()
        s.type(" ", gap: 0.08)
        s.shortcut()
        s.type("ddi-banj", gap: 0.08, answers: [0: (1, " "), 1: answer, 7: (6, "đi-ban")])
        #expect(s.client.inserts.map(\.text).suffix(7) == ["đ", "i", "-", "b", "a", "n", "ạn"])
        #expect(s.client.inserts.suffix(7).first?.range == NSRange(location: 0, length: 1))
        #expect(s.sent == "ạn 4,2")
        #expect(s.composer.tracker.coordinates == .document)
        #expect(s.overCalls == 0)
    }

    /// "nầy" for "này" + "a" would go to an empty chat box, which drops it.
    @Test("after ⌘L from the end of a word, the first letter marks nothing", arguments: ["a", "s"])
    func firstLetterAfterCommand(key: String) {
        let s = Session.detected()
        s.shortcut()
        s.type(key, gap: 0.08, answers: [0: (3, "này")])
        #expect(s.last.kind == .seedNone)
        #expect(s.lastInsert?.text == key && s.lastInsert?.range.location == NSNotFound)
        s.type(
            "angs", gap: 0.08,
            answers: key == "s" ? [3: (4, "sang")] : [0: (1, "a"), 3: (3, "âng")])
        #expect(s.sent == (key == "s" ? "áng 1,3" : "ấng 0,3"))
        #expect(s.overCalls == 0)
    }

    /// "(" at the caret asks where it is, and the chat box answers with "này" of the editor.
    @Test("after ⌘L a first \"(\" stays before the word")
    func parenthesisAfterCommand() {
        let s = Session.detected()
        s.shortcut()
        s.type("(ddi", gap: 0.08, answers: [0: (3, "này"), 2: (2, "(d")])
        #expect(s.client.inserts.suffix(2).first?.range == NSRange(location: 1, length: 1))
        #expect(s.overCalls == 0)
    }

    @Test("⌘L then ⌫: the text of the chat box is marked")
    func markAfterCommandAndBackspace() {
        let s = Session.detected()
        s.shortcut()
        s.type("⌫j", gap: 0.4, answers: [1: (3, "hoc")])
        #expect(s.sent == "ọc 1,2")
    }

    @Test("⌘S and Esc keep the word: the key after them marks it")
    func markAfterShortcutInField() {
        let s = Session.detected()
        s.shortcut(mayLeaveField: false)
        s.type("s", gap: 0.08, answers: [0: (3, "này")])
        #expect(s.sent == "áy 1,2")
    }

    @Test("a chat box with text in it is known from the first read")
    func chatBoxWithText() {
        let s = Self.movedElsewhere()
        s.type("baj", gap: 0.08, answers: [0: (4, "nay "), 2: (5, "nay b")])
        #expect(s.composer.tracker.coordinates == .document)
        #expect(s.sent == "ạ 5,1")
    }

    /// Return is delivered, so no key asked for the position before the first replacement: what
    /// it deleted is not known.
    @Test("late answers while the first replacement deleted text not known")
    func firstReplacementNotFollowed() {
        let s = Session()
        s.composer.wordEndDelivery = .given
        s.type(
            "chieeuf nayf", answers: [0: (0, ""), 4: (4, "chie"), 6: (5, "chiêu"), 11: (3, "nay")])
        s.composer.reset(engine: &s.engine)
        s.type("(vieets", gap: 0.08, answers: [4: (4, "(vie"), 6: (4, "(vie")])
        #expect(s.sent == "ết 3,2")
        #expect(s.composer.tracker.coordinates == .document)
    }

    @Test("a one-letter word after one character, on time in the chat box")
    func oneLetterWordOnTime() {
        let s = Self.movedElsewhere()
        s.type("dd", gap: 0.08, answers: [0: (1, "("), 1: (2, "(d")])
        #expect(s.sent == "đ 1,1")
        #expect(s.composer.tracker.coordinates == .document)
    }

    /// "ò. " is also as long as the held "hoc": five keys late, not on time.
    @Test("a late answer of the chat box at the followed caret does not make the app on time")
    func lateAtFollowedCaret() {
        let s = Self.movedElsewhere()
        s.type("of. hocj", gap: 0.08, answers: [0: (0, ""), 1: (0, ""), 7: (3, "ò. ")])
        #expect(s.sent == "ọc 4,2")
        #expect(s.composer.tracker.coordinates == .document)
    }

    /// After "(" the editor holds "(ca" until it cuts that to "ca": lacking the "(c" and "a" that
    /// a document answering "(ca" does not lack. "(c" lacks one key in both.
    @Test(
        "the first word after one character: the field in which the answer is less late",
        arguments: [
            (3, "(ca", "ả 2,1", CursorTracker.Coordinates.document), (2, "ca", "ả 1,1", .heldText),
            (2, "(c", "ả 1,1", .heldText),
        ])
    func firstWordAfterOneCharacter(
        location: Int, read: String, sent: String, coordinates: CursorTracker.Coordinates
    ) {
        let s = Self.movedElsewhere()
        s.type("car", gap: 0.08, answers: [0: (1, "("), 2: (location, read)])
        #expect(s.sent == sent)
        #expect(s.composer.tracker.coordinates == coordinates)
        #expect(s.overCalls == 0)
    }

    @Test("a click in the editor costs one read, until the text shows the held word")
    func heldTextConfirmedOnce() {
        let s = Self.movedElsewhere()
        s.type(" ho", gap: 0.08, answers: [0: (3, "này")])
        let reads = s.client.reads
        s.type("cj", gap: 0.08, answers: [1: (3, "hoc")])
        #expect(s.sent == "ọc 1,2" && s.client.reads == reads + 1)
        s.type(" vieets", gap: 0.08, answers: [4: (3, "vie"), 6: (4, "viêt")])
        #expect(s.sent == "ết 2,2" && s.client.reads == reads + 1)
        #expect(s.composer.tracker.coordinates == .heldText)
    }

    /// "ban" three keys back in both fields; "đi-" three keys back in both, before the editor
    /// cuts it to "-".
    @Test(
        "an answer both fields could give, as late in each: the field followed stays",
        arguments: [("ban baj", 6, 3, "ban", "ạ 1,1"), ("ddi-banj", 7, 3, "đi-", "ạn 1,2")])
    func answerOfEitherField(
        _ keys: String, _ key: Int, _ location: Int, _ read: String, _ sent: String
    ) {
        let s = Self.movedElsewhere()
        s.type(
            keys, gap: 0.08, answers: [0: (0, ""), 1: (1, "d"), key: (location, read)])
        #expect(s.sent == sent)
        #expect(s.composer.tracker.coordinates == .heldText)
    }

    @Test("a word typed in a burst right after a letter, one key late: the editor stays the editor")
    func afterLetterInBurst() {
        let s = Self.movedElsewhere()
        s.type(
            "ddeeuf", gap: 0.01,
            answers: [
                0: (1, "a"), 1: (1, "a"), 2: (2, "ađ"), 3: (2, "ađ"), 4: (3, "ađê"), 5: (3, "ađê"),
            ])
        #expect(s.sent == "ều 2,2")
        #expect(s.composer.tracker.coordinates == .heldText)
    }

    /// " a" is as long as a document of two units, but a document would hold "á a" there.
    @Test("text that would put the caret elsewhere in a document is the held text before its cut")
    func untrimmedAfterReset() {
        let s = Self.movedElsewhere()
        s.type("as", gap: 0.08, answers: [0: (0, ""), 1: (1, "a")])
        s.composer.reset(engine: &s.engine)
        s.type(" as", gap: 0.08, answers: [0: (1, "á"), 2: (2, " a")])
        #expect(s.sent == "á 0,1")
        #expect(s.composer.tracker.coordinates == .heldText)
    }

    /// After Esc nothing before " " is known, and the page still shows "nay" two keys later.
    @Test("the state before the first key after a reset is a late answer too")
    func stateBeforeFirstKey() {
        let s = Self.movedElsewhere()
        s.type("nay", gap: 0.08, answers: [0: (1, " ")])
        s.composer.reset(engine: &s.engine)
        s.type(" dd", gap: 0.08, answers: [0: (3, "nay"), 2: (3, "nay")])
        #expect(s.sent == "đ 0,1")
        #expect(s.composer.tracker.coordinates == .heldText)
    }

    /// The check of a word past valid (D11) reads "viết. hel" at the "o" of "hello".
    @Test("a word that is not Vietnamese, one key late in the chat box: no re-seed from old text")
    func lockedWordInChatBox() {
        let s = Self.movedElsewhere()
        s.type(
            "vieets. hello", gap: 0.08,
            answers: [0: (0, ""), 3: (3, "vie"), 5: (4, "viêt"), 12: (9, "viết. hel")])
        #expect(s.composer.tracker.coordinates == .document)
        #expect(s.composer.tracker.followed.caret == 11)
    }

    @Test("an earlier word as long as the held one, read at its caret: the word typed is marked")
    func earlierWordOfTheSameLength() {
        let s = Session.detected()
        s.type(" hoc ⌫j", gap: 0.08, answers: [6: (3, "này")])
        #expect(s.sent == "ọc 1,2")
        #expect(s.last.held.answer == .before)
    }

    @Test("no text at the answer, the field changed between the two calls: the held word is used")
    func textGoneAtTheAnswer() {
        let s = Session.detected()
        s.type(" vee", gap: 0.08, answers: [3: (3, " ")])
        #expect(s.sent == "ê 1,1")
        let d = Session.detected()
        d.type(
            " chieeuf hoc ⌫j", gap: 0.08,
            answers: [5: (4, "chie"), 7: (5, "chiêu"), 14: (5, "này")])
        #expect(d.sent == "ọc 1,2")
        #expect(s.overCalls == 0 && d.overCalls == 0)
    }

    /// The chat box beside the editor counts from its start; its text may be unreadable at an
    /// emoji. Position 19 is of no word typed.
    @Test("no text at a position no held word had: not the held word's place")
    func unreadableTextOfAnotherField() {
        let s = Session.detected()
        s.type(" baj", gap: 0.08, answers: [3: (19, "😀")])
        #expect(s.sent == "ạ 18,1")
    }

    /// Monaco accepts the suggestion "ban" for "b" when "." is typed.
    @Test("an accepted suggestion spelled like an earlier word: the mark goes in that word")
    func acceptedSuggestion() {
        let s = Session.detected()
        s.type(" ban b.⌫j", gap: 0.08, answers: [8: (3, "ban")])
        #expect(s.sent == "ạn 1,2")
    }

    /// The position of one state read with the text of another fits no state.
    @Test("a text no state explains: marked in a burst, the text of the app taken after a pause")
    func unexplainedText() {
        func last(_ gap: TimeInterval) -> Session {
            let s = Session.detected()
            s.type(" luyeen", answers: [5: (4, "luye")])
            s.type("j", gap: gap, answers: [0: (4, "tuyê")])
            return s
        }
        #expect(last(0.01).sent == "ện 3,2")
        #expect(last(0.08).last.kind == .resync)
    }

    @Test(
        "an answer that shows the document: back to its coordinates, the key handled as a mismatch there"
    )
    func switchBack() {
        let s = Session.detected()
        s.type(" tiee", answers: [4: (219, "Sáng nay chiều này. tie")])
        #expect(s.composer.tracker.coordinates == .document)
        #expect(s.last.held.switched == .doc)
    }
}
