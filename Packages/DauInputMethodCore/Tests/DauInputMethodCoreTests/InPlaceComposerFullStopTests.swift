import DauEngine
import DauShared
import Foundation
import Testing

@testable import DauInputMethodCore

/// What macOS does with two spaces was measured by asking AppKit and InputMethodKit on macOS 27.3
/// (`docs/internal/research/IMKAPINotes.md`).
@Suite("InPlaceComposer: two spaces make a full stop (D47)")
struct InPlaceComposerFullStopTests {
    private static func session(_ text: String = "", settings: DauSettings = .defaults)
        -> InPlaceSession
    {
        var s = InPlaceSession(text, settings: settings)
        s.composer.twoSpacesMakeFullStop = true
        return s
    }

    @Test(
        "between any two words, at any pace, with D20 and D46 on or off",
        arguments: [true, false], [true, false])
    func betweenWords(addMarks: Bool, capitalizes: Bool) {
        let settings = DauSettings(addMarksToTypedWords: addMarks, capitalizeSentences: capitalizes)
        let paces = [0.005, 0.1, 0.39]
        for (i, first) in TypingCase.words.enumerated() {
            for (j, second) in TypingCase.words.enumerated() {
                var s = Self.session(settings: settings)
                s.interval = paces[(i + j) % paces.count]
                s.type(first.keys + "  " + second.keys + " ")
                let text = capitalizes ? s.doc.text.lowercased() : s.doc.text
                let expected = first.shown + ". " + second.shown + " "
                #expect(
                    text == (capitalizes ? expected.lowercased() : expected),
                    "\(first.keys), \(second.keys), \(s.interval)")
                #expect(s.overCalls == 0)
            }
        }
    }

    @Test("the second space asks once, reads once and replaces the first (N3)")
    func calls() {
        var s = Self.session()
        // The marks tell what kind of field it is first, which takes calls of its own.
        s.type("mej naaus phowr ")
        let before = s.doc.calls.count
        s.type(" ")
        #expect(s.doc.text == "mẹ nấu phở. ")
        #expect(
            s.calls(since: before) == [
                .selectedRange, .read(NSRange(location: 0, length: 11)),
                .insert(". ", NSRange(location: 10, length: 1)),
            ])
    }

    @Test(
        "after what macOS makes a full stop, and not after a mark or a space",
        arguments: [
            ("xong ", true), ("2026 ", true), ("(xong) ", true), ("“xong” ", true),
            ("xong… ", true), ("3+ ", true), ("🇻🇳 ", true), ("“xong.”) ", true),
            ("", false), (" ", false), ("xong", false), ("xong  ", false), ("xong\t", false),
            ("xong\u{A0}", false), ("xong\n ", false), ("xong\u{A0} ", false), ("- ", false),
            ("xong. ", false), ("xong, ", false), ("xong! ", false), ("xong? ", false),
            ("xong: ", false), ("xong; ", false), ("xong – ", false), ("v.v. ", false),
            ("“xong.” ", false), ("\"xong!\" ", false), ("a “ ", false), ("\u{200B} ", false),
        ])
    func rule(_ text: String, _ makesFullStop: Bool) {
        #expect(InPlaceComposer.takesFullStop(text) == makesFullStop)
    }

    @Test(
        "the text typed here decides",
        arguments: [
            ("xong   ", "xong.  "), ("xong    ", "xong.   "), ("xong,  ", "xong,  "),
            ("xong.  ", "xong.  "), ("xong⏎  ", "xong\n  "), ("  ", "  "), ("xong ←  ", "xong   "),
            ("xong ⌫  ", "xong. "), ("xong  ⌫ ", "xong. "), ("xong  ⌫  ", "xong.  "),
            ("ddi  veef  ", "đi. về. "), ("(xong)  ", "(xong). "), ("windows  ", "windows. "),
        ])
    func typed(_ keys: String, _ expected: String) {
        var s = Self.session()
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.overCalls == 0)
    }

    @Test("⌫ back into the word before the full stop, then a mark: the word gets it (D20)")
    func markAfterBackspace() {
        var s = Self.session()
        s.type("hoc  ⌫⌫j")
        #expect(s.doc.text == "học")
    }

    @Test("not when the setting of macOS is off, the spaces are apart or the key is held down")
    func notMade() {
        var off = InPlaceSession()
        off.type("xong  ")
        #expect(off.doc.text == "xong  ")

        var apart = Self.session()
        apart.type("xong ")
        apart.interval = InPlaceComposer.fullStopWindow + 0.01
        apart.type(" ")
        #expect(apart.doc.text == "xong  ")

        var held = Self.session()
        held.type("xong ")
        for _ in 0..<3 {
            held.doc.now += 0.08
            _ = held.composer.handle(
                .character(" "), time: held.doc.now, isRepeat: true, engine: &held.engine,
                client: held.doc)
        }
        #expect(held.doc.text == "xong    ")
    }

    @Test("not after a click, over a selection, or where the app shows no text or another text")
    func notKnown() {
        var clicked = Self.session()
        clicked.type("xong ")
        clicked.click()
        clicked.type(" ")
        #expect(clicked.doc.text == "xong  ")

        for (change, expected) in [
            ({ $0.noText = true }, "xong  "), ({ $0.noAccess = true }, "xong  "),
            ({ $0.oddText = "\u{FFFC}" }, "xong  "), ({ $0.selectionLength = 1 }, "xong "),
        ] as [((FakeDocument) -> Void, String)] {
            var s = Self.session()
            s.type("xong ")
            change(s.doc)
            s.type(" ")
            #expect(s.doc.text == expected)
            #expect(s.overCalls == 0)
        }
    }

    @Test("a field that never gives text keeps D20 reading in the next one")
    func failedReadsNotCounted() {
        var s = Self.session()
        s.type("xong ")
        s.doc.noText = true
        for _ in 0..<4 { s.type("xong  ") }
        #expect(!s.composer.readUnavailable)
    }

    /// macOS corrects the word at the first space (`docs/internal/Compatibility.md` 6.1) in the
    /// fields that are never late with typed text (`FieldAnswers`). In any other a caret that moved
    /// is taken for the answer of an app that is late, which may show an earlier word.
    @Test(
        "after macOS corrected the word: a full stop, unless the caret moved where it may be late",
        arguments: [
            ("hoc ", "học", "học. ", "học. "), ("Trangg ", "Trang", "Trang. ", "Trang  "),
            ("vn ", "Việt Nam", "Việt Nam. ", "Việt Nam  "),
        ])
    func corrected(_ keys: String, _ word: String, _ expected: String, _ whereLate: String) {
        for (isAppKit, isWebKit) in [(true, false), (false, true), (false, false)] {
            var s = Self.session()
            (s.doc.isAppKitText, s.doc.isWebKitPage) = (isAppKit, isWebKit)
            s.type("anh " + keys)
            s.doc.autocorrect(to: word)
            s.type(" ")
            let text = "anh " + (isAppKit || isWebKit ? expected : whereLate)
            #expect(s.doc.text == text, "AppKit: \(isAppKit), WebKit: \(isWebKit)")
            s.type("banj ")
            #expect(s.doc.text == text + "bạn ")
            #expect(s.doc.fieldAsks <= 1)
            #expect(s.overCalls == 0)
        }
    }

    @Test(
        "in a page of WebKit only a ⌫ right before keeps the two spaces after a longer word",
        arguments: [("x⌫anh vn ", "anh Việt Nam. bạn "), ("anh vnn⌫ ", "anh Việt Nam  bạn ")])
    func correctedAfterBackspace(_ keys: String, _ expected: String) {
        var s = Self.session()
        s.doc.isWebKitPage = true
        s.type(keys)
        s.doc.autocorrect(to: "Việt Nam")
        s.type(" banj ")
        #expect(s.doc.text == expected)
        #expect(s.overCalls == 0)
    }

    @Test("the lines of the typing sweep, with two spaces in them, come out with full stops")
    func sweepLines() {
        for addMarks in [true, false] {
            let settings = DauSettings(addMarksToTypedWords: addMarks)
            for item in TypingCase.linesWithTwoSpaces(1500) {
                let typed = item.typed(settings) { $0.twoSpacesMakeFullStop = true }.text
                let keys = item.keys.replacingOccurrences(of: "  ", with: ". ")
                let asked = TypingCase(keys: keys, expected: nil).typed(settings).text
                #expect(typed == asked, "\(item.keys)")
            }
        }
    }

    @Test("a word macOS corrects at the first space gets the full stop typed after it would")
    func sweepCorrections() {
        for addMarks in [true, false] {
            let settings = DauSettings(addMarksToTypedWords: addMarks)
            for item in TypingCase.linesWithCorrections(600) {
                let twoSpaces = item.keys.replacingOccurrences(of: " ✎", with: " ✎ ")
                let fullStop = item.keys.replacingOccurrences(of: " ✎", with: ".✎ ")
                for kind in ["▭", "▱"] {
                    let typed = TypingCase(keys: kind + twoSpaces, expected: nil)
                        .typed(settings) { $0.twoSpacesMakeFullStop = true }.text
                    let asked = TypingCase(keys: kind + fullStop, expected: nil).typed(settings)
                        .text
                    #expect(typed == asked, "\(kind)\(twoSpaces)")
                }
            }
        }
    }

    @Test("only in place, and not in an app for writing code")
    func session() {
        for (underline, inCodeApp, expected) in [
            (false, false, "mẹ đi. bạn "), (false, true, "mẹ đi  bạn "),
            (true, false, "mẹ đi  bạn "),
        ] {
            let host = FakeSessionHost()
            host.session.apply(
                .defaults, underline: underline, inCodeApp: inCodeApp, twoSpacesMakeFullStop: true)
            host.type("mej ddi  banj ")
            #expect(host.current?.text == expected)
        }
    }
}
