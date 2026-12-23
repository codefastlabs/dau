import DauEngine
import DauShared
import Foundation
import Testing

@testable import DauInputMethodCore

/// An app that runs Return or Tab itself without giving the key to the input method, like
/// Zed: the newline lands between two keys Dấu typed at the caret, so the engine still holds
/// one word across it. A read Dấu already makes shows the boundary, and Dấu ends the word
/// before it as D4 does at Return (D4 "Ranh giới từ không tới bộ gõ").
@Suite("In-place mode after a word end the input method never saw (D4)")
struct UnseenWordEndTests {
    /// Types `before`, lets the app insert `unseen` at the caret on its own, then types `after`.
    /// `delivery` `.given`: the app gave a Return before, so only the reads made anyway show it.
    static func session(
        _ before: String, unseen: String = "\n", _ after: String,
        interval: TimeInterval = 0.08, delivery: WordEndDelivery = .unknown
    ) -> InPlaceSession {
        var s = InPlaceSession()
        s.composer.wordEndDelivery = delivery
        s.interval = interval
        s.type(before)
        s.doc.endWordText = unseen
        s.doc.defaultAction(.endWord)
        s.type(after)
        return s
    }

    @Test(
        "Return the app ran itself ends the word before it, which D4 restores",
        arguments: [
            ("Quans Sunrise", "Raats ngon ", "Quán Sunrise\nRất ngon "),
            ("windows", "carr ", "windows\ncar "),
            ("Sunrise", "ok ", "Sunrise\nok "),
            // The keys after the newline went in unchanged on "Sủnise"; a new word marks them.
            ("Sunrise", "tooi ", "Sunrise\ntôi "),
        ])
    func restoresWordBeforeUnseenReturn(_ before: String, _ after: String, _ expected: String) {
        for delivery in [WordEndDelivery.unknown, .given] {
            let s = Self.session(before, after, delivery: delivery)
            #expect(s.doc.text == expected)
            #expect(s.kinds.contains(.unseenWordEnd))
            #expect(s.overCalls == 0)
        }
    }

    @Test(
        "a Vietnamese word before the newline stays as shown",
        arguments: [
            ("Xin chaof", "cacs banj ", "Xin chào\ncác bạn "),
            ("tooi", "ddi ", "tôi\nđi "),
        ])
    func keepsVietnameseWordBeforeUnseenReturn(
        _ before: String, _ after: String, _ expected: String
    ) {
        let s = Self.session(before, after)
        #expect(s.doc.text == expected)
        #expect(s.overCalls == 0)
    }

    @Test(
        "the next line is as after a Return the input method saw, whatever word came before",
        arguments: [
            "Xin d", "t", "nh", "Quans d", "ban", "cha", "Sunrise", "Vieetj", "windows",
        ],
        ["windows ", "worry ", "was ", "Raats ", "tooi ", "ddi ", "carr "])
    func sameAsSeenReturn(_ before: String, _ after: String) {
        // The field is not classified yet, or an earlier word classified it (N3).
        for earlier in ["", "Chaof tooi "] {
            var seen = InPlaceSession()
            seen.interval = 0.08
            seen.type(earlier + before + "⏎" + after)
            for delivery in [WordEndDelivery.unknown, .given] {
                let unseen = Self.session(earlier + before, after, delivery: delivery)
                #expect(unseen.doc.text == seen.doc.text)
                #expect(unseen.overCalls == 0)
            }
        }
    }

    @Test("Tab the app turned into spaces ends the word too")
    func unseenTabAsSpaces() {
        let s = Self.session("Sunrise", unseen: "    ", "carr ")
        #expect(s.doc.text == "Sunrise    car ")
        #expect(s.overCalls == 0)
    }

    @Test("a newline with the indentation the app added ends the word")
    func unseenReturnWithIndent() {
        let s = Self.session("Sunrise", unseen: "\n  ", "Raats ")
        #expect(s.doc.text == "Sunrise\n  Rất ")
        #expect(s.overCalls == 0)
    }

    @Test(
        "keys in a burst split at the unseen newline as well",
        arguments: [
            ("Quans Sunrise", "Raats ngon ", "Quán Sunrise\nRất ngon "),
            // The check of a word past valid (D11 "Từ đã hết hợp lệ") reads at the first "d".
            ("tooi", "ddi ", "tôi\nđi "),
        ])
    func burst(_ before: String, _ after: String, _ expected: String) {
        let s = Self.session(before, after, interval: 0.02)
        #expect(s.doc.text == expected)
        #expect(s.overCalls == 0)
    }

    /// Types `before`, lets the app put `unseen` at the caret, types `after`, then lets `end`
    /// end the word; the client calls of `end` alone.
    static func ended(
        _ before: String, unseen: String = "\n", _ after: String = "",
        by end: (inout InPlaceSession) -> Void
    ) -> (session: InPlaceSession, calls: [FakeDocument.Call]) {
        var s = session(before, unseen: unseen, after)
        let count = s.doc.calls.count
        end(&s)
        return (s, Array(s.doc.calls[count...]))
    }

    @Test(
        "an arrow, a shortcut, ⌘ or ⌃ going down right after the Return: the word before it is restored",
        arguments: [
            ("Quans Sunrise", "\n", "", "Quán Sunrise\n"),
            ("windows", "\n\n", "", "windows\n\n"),
            ("Sunrise", "    ", "", "Sunrise    "),
            // "b" goes in unchanged on "Sủnise", with no read.
            ("Sunrise", "\n", "b", "Sunrise\nb"),
        ])
    func keyThatEndsNothingAfterUnseenReturn(
        _ before: String, _ unseen: String, _ after: String, _ expected: String
    ) {
        let ends: [(inout InPlaceSession) -> Void] = [
            { $0.key(.step(-1)) }, { $0.key(.move) }, { $0.key(.ignore) },
            { s in _ = s.composer.commandDown(engine: &s.engine, client: s.doc) },
            { s in _ = s.composer.controlDown(engine: &s.engine, client: s.doc) },
        ]
        for (index, end) in ends.enumerated() {
            let (s, calls) = Self.ended(before, unseen: unseen, after, by: end)
            #expect(s.doc.text == expected)
            #expect(s.doc.cursor == expected.utf16.count)
            // ⌘ or ⌃ going down ends no word but the one before the Return.
            #expect(s.engine.isComposing == (index >= 3 && !after.isEmpty))
            #expect(s.overCalls == 0)
            #expect(calls.filter { if case .read = $0 { true } else { false } }.count == 1)
            #expect(calls.filter { if case .insert = $0 { true } else { false } }.count == 1)
        }
    }

    @Test("the arrow still goes to the app, and the next key types where it left the caret")
    func arrowGoesOn() {
        var (s, _) = Self.ended("Sunrise", by: { $0.key(.step(-1)) })
        #expect(s.consumed.last == false)
        s.doc.cursor -= 1
        s.type(" vaf ")
        #expect(s.doc.text == "Sunrise và \n")
        #expect(s.overCalls == 0)
    }

    @Test(
        "no unseen word end: an arrow or shortcut keeps the word as shown (D4), and ⌘ alone goes on"
    )
    func noUnseenEndKeepsWord() {
        for route in [KeyRoute.step(-1), .move, .ignore] {
            let (s, calls) = Self.ended("Sunrise", unseen: "", by: { $0.key(route) })
            #expect(s.doc.text == "Sủnise")
            #expect(calls == [.selectedRange])
        }
        let (s, _) = Self.ended(
            "Sunrise", unseen: "",
            by: { s in _ = s.composer.commandDown(engine: &s.engine, client: s.doc) })
        #expect(s.doc.text == "Sủnise")
        #expect(s.engine.isComposing)
    }

    @Test("where Return is given, ⌃ going down and a click ask nothing")
    func givenReturnAsksNothingMore() {
        var s = InPlaceSession()
        s.composer.wordEndDelivery = .given
        s.type("Sunrise")
        let calls = s.doc.calls.count
        #expect(s.composer.controlDown(engine: &s.engine, client: s.doc) == nil)
        #expect(s.composer.endWordAtClick(engine: s.engine, client: s.doc) == nil)
        #expect(s.doc.calls.count == calls)
    }

    @Test("⌃ pressed alone, then an arrow: the arrow still looks for the Return")
    func arrowAfterControl() {
        var s = InPlaceSession()
        s.type("Sunrise")
        _ = s.composer.controlDown(engine: &s.engine, client: s.doc)
        s.doc.defaultAction(.endWord)
        s.key(.step(-1))
        #expect(s.doc.text == "Sunrise\n")
    }

    @Test("⌃ going down while ⌘ is down: a line break found then is the shortcut's own (D4)")
    func controlWhileCommandDown() {
        var s = InPlaceSession()
        s.type("Sunrise")
        _ = s.composer.commandDown(engine: &s.engine, client: s.doc)
        s.doc.defaultAction(.endWord)
        #expect(s.composer.controlDown(engine: &s.engine, client: s.doc) == nil)
        #expect(s.composer.endWordAtClick(engine: s.engine, client: s.doc) == nil)
        #expect(s.doc.text == "Sủnise\n")
    }

    @Test("a word its end would not change asks nothing", arguments: ["Vieetj", "car"])
    func unchangedWordAsksNothing(_ keys: String) {
        for route in [KeyRoute.step(-1), .move, .ignore] {
            let (_, calls) = Self.ended(keys, by: { $0.key(route) })
            #expect(calls.isEmpty)
        }
    }

    @Test("⌘ pressed alone in the word after the Return: that word goes on with its keys")
    func commandAloneInNextWord() {
        for (tapped, delivery) in [
            (false, WordEndDelivery.unknown), (true, .unknown), (true, .given),
        ] {
            var s = InPlaceSession()
            s.composer.wordEndDelivery = delivery
            s.interval = 0.08
            s.type("Sunrise")
            s.doc.defaultAction(.endWord)
            s.type("w")
            if tapped {
                // An app not known to give its Returns was asked at "w" already.
                let ended = s.composer.commandDown(engine: &s.engine, client: s.doc)
                #expect(ended?.kind == (delivery == .given ? .unseenWordEnd : nil))
                #expect(s.doc.text == "Sunrise\nư")
                s.commandUp()
                #expect(s.kinds.last == .shortcutKept)
            }
            s.type("indows ")
            #expect(s.doc.text == "Sunrise\nwindows ")
            #expect(s.overCalls == 0)
        }
    }

    @Test(
        "⌘ alone after a Return whose word stays as shown: the next word goes on, D20 on or off",
        arguments: [("Quans", "d", "di ", "Quán\nđi "), ("Vieetj", "v", "ieetj ", "Việt\nviệt ")])
    func commandAloneAfterUnchangedWord(
        _ before: String, _ start: String, _ rest: String, _ expected: String
    ) {
        for addMarks in [true, false] {
            var s = InPlaceSession()
            s.interval = 0.08
            s.composer.addMarksEnabled = addMarks
            s.type(before)
            s.doc.defaultAction(.endWord)
            s.type(start)
            let calls = s.doc.calls.count
            #expect(s.composer.commandDown(engine: &s.engine, client: s.doc) == nil)
            #expect(s.doc.calls.count == calls + 2)  // one ask, one read, nothing sent
            s.commandUp()
            s.type(rest)
            #expect(s.doc.text == expected)
            #expect(s.overCalls == 0)
        }
    }

    @Test("a second ⌘ key while ⌘ is held does not take pasted whitespace for a word end")
    func secondCommandKeyAfterPaste() {
        for route in [KeyRoute.move, .ignore] {
            var s = InPlaceSession()
            s.interval = 0.08
            s.type("Sunrise")
            _ = s.composer.commandDown(engine: &s.engine, client: s.doc)
            s.doc.endWordText = " "
            s.doc.defaultAction(.endWord)
            let calls = s.doc.calls.count
            s.key(route)
            #expect(s.doc.text == "Sủnise ")
            #expect(s.doc.calls.count == calls)
        }
    }

    @Test("whitespace a ⌘ shortcut put in (⌘V) is not a word end: the word stays as shown")
    func pastedWhitespace() {
        for pasted in [" ", "\n"] {
            var s = InPlaceSession()
            s.interval = 0.08
            s.type("Sunrise")
            #expect(s.composer.commandDown(engine: &s.engine, client: s.doc) == nil)
            s.doc.endWordText = pasted
            s.doc.defaultAction(.endWord)
            s.commandUp()
            #expect(s.doc.text == "Sủnise" + pasted)
            #expect(s.kinds.last == .reset)
            #expect(!s.engine.isComposing)
            #expect(s.overCalls == 0)
        }
    }

    @Test("text other than whitespace after the word is left alone at an arrow")
    func arrowAfterOtherText() {
        let (s, calls) = Self.ended("Sunrise", unseen: "-", by: { $0.key(.step(-1)) })
        #expect(s.doc.text == "Sủnise-")
        #expect(!calls.contains { if case .insert = $0 { true } else { false } })
    }

    // MARK: Guards against a false split

    @Test("punctuation the app inserted is not a word end Dấu missed")
    func punctuationIsNotSplit() {
        let s = Self.session("Sunrise", unseen: "-", "Raats ")
        #expect(!s.kinds.contains(.unseenWordEnd))
        #expect(s.doc.text.hasPrefix("Sủnise-"))
    }

    @Test("a space the app put before letters it had already answered for is not split")
    func spaceBeforeLastAnswerIsNotSplit() {
        var s = InPlaceSession()
        s.interval = 0.08
        // The check of "Sủni" (D11 "Từ đã hết hợp lệ") asks at "s": the app answers there.
        s.type("Sunrise")
        // The app puts a space before "ise", where letters typed before that answer are.
        s.doc.text = "Sủn ise"
        s.doc.cursor = 7
        s.type("Raats ")
        #expect(!s.kinds.contains(.unseenWordEnd))
        #expect(s.overCalls == 0)
    }

    @Test("a word the app changed before its newline is not split")
    func changedWordIsNotSplit() {
        var s = InPlaceSession()
        s.interval = 0.08
        s.type("Sunrise")
        // The app rewrites the word (autocorrect) and adds the newline.
        s.doc.text = "Sonrise\n"
        s.doc.cursor = 8
        s.type("Raats ")
        #expect(!s.kinds.contains(.unseenWordEnd))
        #expect(s.doc.text.hasPrefix("Sonrise\n"))
        #expect(s.overCalls == 0)
    }

    @Test("letters after the newline that Dấu did not type are not split")
    func otherLettersAreNotSplit() {
        var s = InPlaceSession()
        s.interval = 0.08
        s.type("Sunrise")
        // The app adds a newline and a letter of its own.
        s.doc.text = "Sủnise\nX"
        s.doc.cursor = 8
        s.type("Raats ")
        #expect(!s.kinds.contains(.unseenWordEnd))
        #expect(s.doc.text.hasPrefix("Sủnise\nX"))
        #expect(s.overCalls == 0)
    }
}
