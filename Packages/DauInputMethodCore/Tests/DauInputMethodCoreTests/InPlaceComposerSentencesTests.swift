import DauEngine
import DauShared
import Foundation
import Testing

@testable import DauInputMethodCore

@Suite("InPlaceComposer: a sentence starts with a capital (D46)")
struct InPlaceComposerSentencesTests {
    private static func settings(
        _ method: DauSettings.TypingMethod = .telex, addMarks: Bool = true
    ) -> DauSettings {
        DauSettings(
            typingMethod: method, addMarksToTypedWords: addMarks, capitalizeSentences: true)
    }

    /// What `keys` give after `text`, with D20 on and off, which must agree unless `keys` need it.
    private static func typed(_ keys: String, after text: String = "") -> Set<String> {
        var results: Set<String> = []
        for addMarks in [true, false] {
            var s = InPlaceSession(text, settings: settings(addMarks: addMarks))
            s.type(keys)
            #expect(s.overCalls == 0, "\(keys)")
            results.insert(s.doc.text)
        }
        return results
    }

    @Test(
        "the words macOS leaves in lower case, whose last key changes a letter, get their capital",
        arguments: [
            (
                "hoom nay vui lawms. mej naaus phowr ngon. anh veef sowms! cos banhs mif nuwax? ",
                "Hôm nay vui lắm. Mẹ nấu phở ngon. Anh về sớm! Có bánh mì nữa? "
            ),
            ("mai ddi.⏎tooi thichs.⏎nos khen⏎chij ", "Mai đi.\nTôi thích.\nNó khen\nChị "),
            ("ddi chowi thooi. ddepj quas. uwowcs mow. ", "Đi chơi thôi. Đẹp quá. Ước mơ. "),
            ("bay xa... nghe hay, v.v. banj ddi. ", "Bay xa... nghe hay, v.v. bạn đi. "),
            ("xong.\" noi (vaang) \"xin. \"hocj ", "Xong.\" Noi (vâng) \"xin. \"Học "),
        ])
    func sentences(_ keys: String, _ expected: String) {
        #expect(Self.typed(keys) == [expected])
    }

    @Test("a word D4 restores keeps the capital; a letter typed in upper case is left alone")
    func restoredAndShifted() {
        #expect(Self.typed("windows. Windows. WINDOWS. ") == ["Windows. Windows. WINDOWS. "])
        #expect(Self.typed("management. hoom ") == ["Management. Hôm "])
        #expect(Self.typed("Hoom. HOOM. hOOm ") == ["Hôm. HÔM. HÔm "])
    }

    @Test("VNI: a digit is no letter, and marks go on the capital")
    func vni() {
        var s = InPlaceSession(settings: Self.settings(.vni))
        s.type("me5 d9i. 3 ngu7o7i2. d9e5p ")
        #expect(s.doc.text == "Mẹ đi. 3 người. Đẹp ")
        #expect(s.overCalls == 0)
    }

    @Test("off by default: nothing changes, no call is added")
    func off() {
        var s = InPlaceSession()
        s.type("hoom nay. mej ddi.⏎nos ")
        #expect(s.doc.text == "hôm nay. mẹ đi.\nnó ")
    }

    @Test(
        "after a click or an arrow the text before the caret tells",
        arguments: [
            ("xin chào. ", "banj ", "xin chào. Bạn "), ("xin chào", ". banj ", "xin chào. Bạn "),
            ("xin chào.", " banj ", "xin chào. Bạn "), ("xin chào\n", "banj ", "xin chào\nBạn "),
            ("xin chào ", "banj ", "xin chào bạn "), ("xin chào..", ". banj ", "xin chào... bạn "),
            ("xin chào, v.v", ". banj ", "xin chào, v.v. bạn "), ("“", "banj ", "“Bạn "),
        ])
    func afterText(_ text: String, _ keys: String, _ expected: String) {
        #expect(Self.typed(keys, after: text) == [expected])
        #expect(Self.typed("←" + keys, after: text) == [expected])
    }

    @Test(
        "a capital taken back with one ⌫ and typed again stays as typed; another letter gets it",
        arguments: [
            ("i⌫iphone ", "iphone "), ("i⌫i⌫iphone ", "iphone "),
            ("i⌫iphone. ios ", "iphone. Ios "),
            ("xong. i⌫iphone, ddepj. ", "Xong. iphone, đẹp. "), ("xong⏎i⌫iphone ", "Xong\niphone "),
            ("d⌫ddi ", "đi "), ("a⌫banj ", "Bạn "), ("i⌫⌫iphone ", "Iphone "),
        ])
    func takenBack(_ keys: String, _ expected: String) {
        #expect(Self.typed(keys) == [expected])
    }

    @Test(
        "a first word deleted and typed again, or a mark typed by mistake, keeps the capital",
        arguments: [
            ("xong. chaop⌫⌫⌫⌫⌫chaof ", "Xong. Chào "), ("hoom⌫⌫⌫hoom ", "Hôm "),
            ("vaang ⌫⌫⌫⌫⌫vaang ", "Vâng "), ("vaang.⏎⌫⌫⌫⌫⌫⌫vaang ", "Vâng "),
            ("vaang. 5⌫vaang ", "Vâng. Vâng "), ("vaang⏎⏎⌫vui ", "Vâng\nVui "),
        ])
    func correctedWord(_ keys: String, _ expected: String) {
        #expect(Self.typed(keys) == [expected])
    }

    @Test("a word deleted by a shortcut or taken back after an arrow gets the capital, then not")
    func takenBackLater() {
        for addMarks in [true, false] {
            var s = InPlaceSession(settings: Self.settings(addMarks: addMarks))
            s.type("iphone")
            s.key(.ignore)
            (s.doc.text, s.doc.cursor) = ("", 0)
            s.type("i")
            #expect(s.doc.text == "I")
            s.type("⌫iphone ra mawst.")
            #expect(s.doc.text == "iphone ra mắt.")

            s = InPlaceSession(settings: Self.settings(addMarks: addMarks))
            s.type("iphone ra mawst.")
            s.key(.move)
            s.doc.cursor = 1
            s.type("⌫i")
            #expect(s.doc.text == "Iphone ra mắt.")
            s.type("⌫i")
            #expect(s.doc.text == "iphone ra mắt.")
        }
    }

    @Test("a chat field emptied by Return gives the same first letter its capital again")
    func sentMessage() {
        for addMarks in [true, false] {
            var s = InPlaceSession(settings: Self.settings(addMarks: addMarks))
            for keys in ["vaang", "vaang", "⌫vaang", "5⌫vaang"] {
                s.type(keys)
                #expect(s.doc.text == "Vâng")
                s.type("⏎")
                (s.doc.text, s.doc.cursor) = ("", 0)
            }
        }
    }

    @Test("two spaces made a full stop start a sentence; two left as they are do not")
    func fullStopForTwoSpaces() {
        for addMarks in [true, false] {
            for (makesFullStop, expected) in [(true, "Xong. Bạn "), (false, "Xong  bạn ")] {
                var s = InPlaceSession(settings: Self.settings(addMarks: addMarks))
                s.composer.twoSpacesMakeFullStop = makesFullStop
                s.type("xong  banj ")
                #expect(s.doc.text == expected)
                #expect(s.overCalls == 0)
            }
        }
    }

    @Test("one space known to a client that shows one character does not start a sentence")
    func oneCharacterShown() {
        for addMarks in [true, false] {
            var s = InPlaceSession(" ", settings: Self.settings(addMarks: addMarks))
            s.type("banj ")
            #expect(s.doc.text == " bạn ")
        }
    }

    @Test("⌫ into the sentence before, or over its mark, follows the text that is left")
    func deletedBack() {
        #expect(Self.typed("xong. ⌫⌫ banj ") == ["Xong bạn "])
        #expect(Self.typed("xong ⌫. banj ") == ["Xong. Bạn "])
        #expect(Self.typed("xong⏎⌫ banj ") == ["Xong bạn "])
    }

    @Test("a selection typed over keeps the letter as typed")
    func overSelection() {
        for addMarks in [true, false] {
            var s = InPlaceSession("xong", settings: Self.settings(addMarks: addMarks))
            s.doc.selectionLength = 4
            s.type("banj ")
            #expect(s.doc.text == "bạn ")
        }
    }

    @Test("a client that gives no text or no caret keeps letters as typed, and is asked twice only")
    func noText() {
        for addMarks in [true, false] {
            for noAccess in [true, false] {
                var s = InPlaceSession("xong. ", settings: Self.settings(addMarks: addMarks))
                s.doc.noText = !noAccess
                s.doc.noAccess = noAccess
                s.type("an ←an ←an ←an ")
                #expect(s.doc.text == "xong. an an an an ")
                let asked = s.doc.calls.filter { if case .insert = $0 { false } else { true } }
                #expect(asked.count <= 6, "\(addMarks) \(noAccess)")
            }
        }
    }

    @Test("typing on asks the app nothing more than with the option off (N3)")
    func calls() {
        let keys = "hoom nay ddi. mej ddi! windows. chij veef "
        var counts: [Int] = []
        for on in [false, true] {
            var settings = Self.settings()
            settings.capitalizeSentences = on
            var s = InPlaceSession("xong. ", settings: settings)
            s.type(keys)
            counts.append(s.doc.calls.count)
        }
        #expect(counts[0] == counts[1])
    }

    @Test("the project's key sequences give the same text as with the option off, but for capitals")
    func sameText() {
        // macOS corrects "coffee" only by its capital, which a sentence start gives it already.
        let changedByTheApp =
            TypingCase.linesWithCorrections(200).filter { !$0.keys.contains("cofffee") }
            + TypingCase.linesWithUnseenMouse(200)
        let cases =
            TypingCase.lines(200) + TypingCase.editedLines(200) + TypingCase.linesWithNoText(100)
            + TypingCase.linesWithSpentBackspaces(100) + changedByTheApp.map(\.inAppKitText)
            + changedByTheApp.map(\.inWebKitPage)
        for addMarks in [true, false] {
            let settings = DauSettings(addMarksToTypedWords: addMarks)
            for item in cases {
                let off = item.typed(settings).text
                let on = item.typed(settings) { $0.capitalizesSentences = true }.text
                #expect(on.lowercased() == off.lowercased(), "\(item.keys)")
            }
        }
    }

    @Test("turned off and on again, nothing known from before counts")
    func turnedOffAndOn() {
        var s = InPlaceSession(settings: Self.settings())
        s.type("xong. ")
        s.composer.capitalizesSentences = false
        s.type("anh ")
        s.composer.capitalizesSentences = true
        s.type("banj ")
        #expect(s.doc.text == "Xong. anh bạn ")
    }

    @Test("only in place, and not in an app for writing code")
    func session() {
        for (underline, inCodeApp, expected) in [
            (false, false, "Mẹ đi. Bạn "), (false, true, "mẹ đi. bạn "),
            (true, false, "mẹ đi. bạn "),
        ] {
            let host = FakeSessionHost()
            host.session.apply(
                Self.settings(), underline: underline, inCodeApp: inCodeApp)
            host.type("mej ddi. banj ")
            #expect(host.current?.text == expected)
        }
    }
}
