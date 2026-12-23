import DauEngine
import DauShared
import Foundation
import Testing

@testable import DauInputMethodCore

@Suite(
    "In-place mode with a client that holds only the word before the caret (answers from Grok Build logs)"
)
struct HeldTextComposerTests {
    struct Session {
        var engine = VietEngine(options: DauSettings.defaults.engineOptions)
        var composer = InPlaceComposer()
        let client = ScriptedClient()
        var now: TimeInterval = 0
        var last = InPlaceComposer.Outcome()
        var overCalls = 0

        /// Keys `gap` apart; `answers` by key index (a key that asks must have one).
        mutating func type(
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
            var s = Session()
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
        var s = Session()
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
        var s = Session.detected()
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
        var s = Session.detected()
        s.type(" metr ", answers: [4: (3, "met"), 5: (3, "mẻt")])
        #expect(s.sent == "etr  1,2")
        // "car" shows "cả"; the second r undoes the mark: "ar" over "ả".
        var d = Session.detected()
        d.type(" carr", answers: [3: (2, "ca"), 4: (2, "cả")])
        #expect(d.sent == "ar 1,1")
        // "hoaf" shows "hoà"; ⌫ goes to the app with no call, and "s" marks the "ho" left.
        var b = Session.detected()
        b.type(" hoaf", answers: [4: (3, "hoa")])
        let inserts = b.client.inserts.count
        b.type("⌫")
        #expect(b.last.consumed == false && b.client.inserts.count == inserts)
        b.type("s", answers: [0: (2, "ho")])
        #expect(b.sent == "ó 1,1")
        #expect(s.overCalls == 0 && d.overCalls == 0 && b.overCalls == 0)
    }

    /// The field answers with the word before its caret, which a late client counting from the
    /// start of the document could answer too.
    @Test(
        "the caret asked for at the first character: the word the field holds is replaced in it",
        arguments: [WordEndDelivery.unknown, .withheld(givenSince: 0)], [true, false])
    func firstWordAfterUnreadAnchor(delivery: WordEndDelivery, addMarks: Bool) {
        func sent(_ keys: String, _ answers: [Int: (Int, String)]) -> String {
            var s = Session()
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
        var s = Session.detected()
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
        var s = Session.detected()
        s.type(
            " vieets laj", gap: gap, answers: [4: (3, "vie"), 6: (4, "viêt"), 10: answer])
        #expect(s.sent == "ạ 1,1", "\(answer)")
        #expect(s.last.kind == .late)
    }

    /// The space gives "metr" back over "mẻt" (D4), so it is a replacement, not a key at the caret.
    @Test("the same after a word given back as typed", arguments: [0.01, 0.08])
    func restoredWordNotCutAwayYet(gap: TimeInterval) {
        var s = Session.detected()
        s.type(
            " metr laj", gap: gap, answers: [4: (3, "met"), 5: (3, "mẻt"), 8: (5, "metr ")])
        #expect(s.sent == "ạ 1,1")
        #expect(s.last.kind == .late)
    }

    /// The chat box beside the editor, answering on time: position 5 of "viết o".
    @Test("a word before the caret that the field still has on time: the mark goes at the answer")
    func chatBoxOnTime() {
        var s = Session.detected()
        s.composer.reset(engine: &s.engine)
        s.type(
            "vieets of", gap: 0.08,
            answers: [0: (0, ""), 3: (3, "vie"), 5: (4, "viêt"), 8: (6, "viết o")])
        #expect(s.sent == "ò 5,1")
        #expect(s.composer.tracker.coordinates == .document)
    }

    @Test("an earlier word as long as the held one, read at its caret: the word typed is marked")
    func earlierWordOfTheSameLength() {
        var s = Session.detected()
        s.type(" hoc ⌫j", gap: 0.08, answers: [6: (3, "này")])
        #expect(s.sent == "ọc 1,2")
        #expect(s.last.held.answer == .before)
    }

    @Test("no text at the answer, the field changed between the two calls: the held word is used")
    func textGoneAtTheAnswer() {
        var s = Session.detected()
        s.type(" vee", gap: 0.08, answers: [3: (3, " ")])
        #expect(s.sent == "ê 1,1")
        var d = Session.detected()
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
        var s = Session.detected()
        s.type(" baj", gap: 0.08, answers: [3: (19, "😀")])
        #expect(s.sent == "ạ 18,1")
    }

    /// Monaco accepts the suggestion "ban" for "b" when "." is typed.
    @Test("an accepted suggestion spelled like an earlier word: the mark goes in that word")
    func acceptedSuggestion() {
        var s = Session.detected()
        s.type(" ban b.⌫j", gap: 0.08, answers: [8: (3, "ban")])
        #expect(s.sent == "ạn 1,2")
    }

    /// The position of one state read with the text of another fits no state.
    @Test("a text no state explains: marked in a burst, the text of the app taken after a pause")
    func unexplainedText() {
        func last(_ gap: TimeInterval) -> Session {
            var s = Session.detected()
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
        var s = Session.detected()
        s.type(" tiee", answers: [4: (219, "Sáng nay chiều này. tie")])
        #expect(s.composer.tracker.coordinates == .document)
        #expect(s.last.held.switched == .doc)
    }
}
