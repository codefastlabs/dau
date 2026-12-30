import AppKit
import DauShared
import Testing
import WebKit

@testable import DauInputMethodCore

@Suite("FieldAnswers: what a field's answers may lack, told by what it declares")
struct FieldAnswersTests {
    @Test("a text view, rich or plain, and the editor of a text field; a page of WebKit")
    @MainActor
    func macOSFields() throws {
        let plain = NSTextView()
        plain.isRichText = false
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 100, height: 40), styleMask: [],
            backing: .buffered,
            defer: true)
        let editor = try #require(window.fieldEditor(true, for: NSTextField()) as? NSTextView)
        for view in [NSTextView(), plain, editor] {
            #expect(
                FieldAnswers(attributes: view.validAttributesForMarkedText().map(\.rawValue))
                    == .complete)
        }
        let page = try #require(WKWebView() as NSView as? NSTextInputClient)
        #expect(
            FieldAnswers(attributes: page.validAttributesForMarkedText().map(\.rawValue))
                == .lackKeys)
    }

    @Test("the message box of Messages, a Mac Catalyst app: macOS corrects words in it too")
    func macCatalyst() {
        #expect(
            FieldAnswers(attributes: [
                "NSUnderline", "NSUnderlineColor", "NSMarkedClauseSegment", "NSTextAlternatives",
                "NSDictationHiliteMarkedText", "NSColor", "NSBackgroundColor",
            ]) == .lackKeys)
    }

    /// Lists of InPlaceSupport.md, section 2, then a font with no language and an empty list.
    @Test(
        "pages of other browsers and apps that draw their own text",
        arguments: [
            ["NSUnderline", "NSUnderlineColor", "NSMarkedClauseSegment"],
            [
                "NSUnderline", "NSUnderlineColor", "NSMarkedClauseSegment",
                "NSTextInputReplacementRangeAttributeName", "NSDictationHiliteMarkedText",
            ],
            ["NSUnderline", "NSUnderlineColor", "NSColor", "NSBackgroundColor"],
            ["NSUnderline"], ["NSFont", "NSUnderline"], [],
        ])
    func others(_ attributes: [String]) {
        #expect(FieldAnswers(attributes: attributes) == .late)
    }

    /// macOS corrects the word ("Trangg" to "Trang"), and ⌫ goes back over it: the text left is then
    /// one a page of Chromium could answer late with. These fields never do.
    @Test(
        "a word typed after ⌫ went back over a word macOS corrected",
        arguments: [
            ("bieenr Nha Trangg ✎⌫⌫⌫⌫⌫⌫oong ", "biển Nha ông "),
            ("bieenr Nha Trangg ✎⌫⌫⌫⌫⌫⌫aam nhacj ", "biển Nha âm nhạc "),
            ("bieenr Nha Trangg ✎⌫⌫⌫⌫⌫⌫⌫ ddi ", "biển Nha đi "),
            ("Trangg ✎⌫⌫ys ", "Traný "), ("bieenr Nha Trangg ✎⌫ddi ", "biển Nha Trangđi "),
            ("bieenr Nha Trangg ✎⌫⌫⌫⌫⌫ddi ", "biển Nha Tđi "),
        ])
    func overCorrectedWord(_ keys: String, _ expected: String) {
        for kind in ["▭", "▱"] {
            for addMarks in [true, false] {
                var settings = DauSettings.defaults
                settings.addMarksToTypedWords = addMarks
                let field = TypingCase(keys: kind + keys, expected: nil).typed(settings)
                #expect(field.text == expected, "\(kind), D20: \(addMarks)")
                #expect(field.fieldAsks <= 1)
            }
        }
    }

    /// macOS may change the word before only once the next one has begun. The word typed so far still
    /// stands whole before the caret, and goes on there with all its keys.
    @Test(
        "the word before changes while the next one is typed",
        arguments: [
            ("Trangg", "Trang"), ("nhanhh", "nhanh"), ("hoc", "học"), ("vn", "Việt Nam"),
            ("ko", "không"),
        ])
    func changedMidWord(_ typed: String, _ left: String) {
        for (keys, word) in [("server", "server"), ("dduwowngf", "đường"), ("Ddaf", "Đà")] {
            for before in 1..<keys.count {
                for interval in [0.02, 0.1] {
                    for isAppKit in [true, false] {
                        var s = InPlaceSession("Xin ")
                        (s.doc.isAppKitText, s.doc.isWebKitPage) = (isAppKit, !isAppKit)
                        s.interval = interval
                        s.type(typed + " " + keys.prefix(before))
                        let rest = s.doc.text.dropFirst(("Xin " + typed).count)
                        s.doc.text = "Xin " + left + rest
                        s.doc.cursor = s.doc.text.utf16.count
                        s.type(keys.dropFirst(before) + " ")
                        #expect(
                            s.doc.text == "Xin " + left + " " + word + " ",
                            "\(typed), after \(before) keys, AppKit: \(isAppKit)")
                        #expect(s.overCalls == 0)
                    }
                }
            }
        }
    }

    /// WebKit may lack a ⌫, never a letter typed: its text is not that of before with the latest letter
    /// added, as a cache of Chromium holds. In a burst it may lack every ⌫, and the text is the same.
    @Test("⌫ goes back over a word macOS made longer, in a line that began with a slip")
    func overLongerWord() {
        for interval in [0.08, 0.2] {
            var s = InPlaceSession()
            s.doc.isWebKitPage = true
            s.interval = interval
            s.type("x⌫anh ko ")
            s.doc.autocorrect(to: "không")
            s.type("⌫⌫⌫⌫⌫⌫as")
            #expect(s.doc.text == "anh á", "\(interval)")
            #expect(s.overCalls == 0)
        }
    }

    @Test("the word macOS shortened goes on after a ⌫, in a burst too")
    func intoShortenedWord() {
        for isAppKit in [true, false] {
            for interval in [0.03, 0.2] {
                var s = InPlaceSession()
                (s.doc.isAppKitText, s.doc.isWebKitPage) = (isAppKit, !isAppKit)
                s.interval = interval
                s.type("Trangg ")
                s.doc.autocorrect(to: "Trang")
                s.type("⌫as")
                #expect(s.doc.text == "Trấng", "AppKit: \(isAppKit), \(interval)")
                #expect(s.overCalls == 0)
            }
        }
    }

    /// The sentences `boxes.sh --sentences` types into TextEdit and Safari: here macOS takes the doubled
    /// letter out at the space, or leaves it, as it does with some words.
    @Test("the sentences with a slip come out right, whether macOS corrects it or not")
    func sentencesWithSlips() throws {
        let file = URL(fileURLWithPath: #filePath)
            .appending(path: "../../../../../scripts/selftest/typing/correction-sentences.tsv")
            .standardizedFileURL
        let lines = try String(contentsOf: file, encoding: .utf8).split(separator: "\n")
        var played = 0
        for line in lines where !line.hasPrefix("#") && !line.hasPrefix("id\t") {
            let columns = line.split(separator: "\t").map(String.init)
            let keys = columns[1].replacing(/\{wait:\d+\}/, with: "")
            for corrects in [true, false] {
                // What ⌫ goes back over is the corrected word.
                guard corrects || !keys.contains("⌫") else { continue }
                let expected =
                    corrects ? columns[2].replacing(/(\p{L})\1\b/) { $0.output.1 } : columns[2]
                played += 1
                for (isAppKit, interval) in [
                    (true, 0.025), (true, 0.08), (false, 0.025), (false, 0.08),
                ] {
                    var s = InPlaceSession()
                    s.composer.twoSpacesMakeFullStop = true
                    (s.doc.isAppKitText, s.doc.isWebKitPage) = (isAppKit, !isAppKit)
                    s.interval = interval
                    for key in keys {
                        s.type(String(key))
                        let word = s.doc.text.dropLast().split(separator: " ").last ?? ""
                        if corrects, key == " ", word.count > 1, word.last == word.dropLast().last {
                            s.doc.autocorrect(to: String(word.dropLast()))
                        }
                    }
                    #expect(
                        s.doc.text == expected,
                        "\(columns[0]), \(corrects), \(isAppKit), \(interval)")
                    #expect(s.overCalls == 0)
                }
            }
        }
        #expect(played >= 50)
    }

    /// The letters to replace are gone, or a word is typed over: the word starts over from the text the
    /// app holds, and nothing that stands before it goes.
    @Test(
        "the word changes while it is typed, and no one tells: an undo with the mouse, a selection",
        arguments: [
            ("anh hoc↶j ", "anh họ "), ("em khong↶↶s ", "em khó "), ("ddi with↶ ", "đi ưit "),
            ("text windows↶ ", "text ưindow "), ("banj aa▣a ", "bạn a "), ("x⌫aa▣a ", "a "),
            ("hocj aa▣as ", "học á "), ("em hoc▣s ", "em s "), ("anh hoc▣dduwowngf ", "anh đường "),
            ("ys ys↶↶ys ", "ý ý "),
        ])
    func changedWord(_ keys: String, _ expected: String) {
        for kind in ["▭", "▱"] {
            for addMarks in [true, false] {
                var settings = DauSettings.defaults
                settings.addMarksToTypedWords = addMarks
                let field = TypingCase(keys: kind + keys, expected: nil).typed(settings)
                #expect(field.text == expected, "\(kind), D20: \(addMarks)")
                #expect(field.fieldAsks <= 1)
            }
        }
    }

    /// The word reads the same with its marks apart, but its letters are then not one unit each.
    @Test("the app keeps a letter apart from its marks: the word starts over from its units")
    func decomposedWord() {
        for isAppKit in [true, false] {
            var s = InPlaceSession("Xin ")
            (s.doc.isAppKitText, s.doc.isWebKitPage) = (isAppKit, !isAppKit)
            s.type("tooi")
            s.doc.text = s.doc.text.decomposedStringWithCanonicalMapping
            s.doc.cursor = s.doc.text.utf16.count
            s.type("s ")
            #expect(s.doc.text == "Xin tối ", "AppKit: \(isAppKit)")
            #expect(s.overCalls == 0)
        }
    }

    @Test(
        "a suggestion of the app after the word goes with the key, also where macOS moved the word",
        arguments: [
            ("Trang", "hoc", "j", "học"), ("Trangg", "hoc", "j", "học"),
            ("Trangg", "ddo", "o", "đô"),
        ])
    func suggestion(_ before: String, _ typed: String, _ key: String, _ expected: String) {
        for isAppKit in [true, false] {
            var s = InPlaceSession("Xin ")
            (s.doc.isAppKitText, s.doc.isWebKitPage) = (isAppKit, !isAppKit)
            s.type(before + " " + typed)
            s.doc.text = "Xin Trang" + s.doc.text.dropFirst(("Xin " + before).count) + "vien"
            s.doc.cursor = s.doc.text.utf16.count
            s.doc.selectionLength = 4
            s.type(key + " ")
            #expect(s.doc.text == "Xin Trang " + expected + " ", "AppKit: \(isAppKit)")
            #expect(s.overCalls == 0)
        }
    }

    @Test(
        "where an answer may be late: nowhere, ahead of the followed caret after a ⌫, or anywhere",
        arguments: [
            (FieldAnswers.complete, false, false), (.lackKeys, false, true),
            (.late, true, true),
        ])
    func mayBeLate(_ answers: FieldAnswers, _ behind: Bool, _ ahead: Bool) {
        var tracker = CursorTracker()
        tracker.answers = answers
        tracker.anchor(at: 5)
        tracker.typedAtCaret("a")
        #expect(tracker.mayBeLate(at: 7) == behind)
        tracker.backspaceOutsideWord()
        #expect(tracker.mayBeLate(at: 4) == behind)
        #expect(tracker.mayBeLate(at: 5) == behind)
        #expect(tracker.mayBeLate(at: 6) == ahead)
    }

    @Test("asked once an activation, when it first matters: at a ⌫, or at an answer elsewhere")
    func asks() {
        for (first, corrected) in [("chaof nn⌫⌫", nil), ("Trangg ", "Trang")] {
            var s = InPlaceSession("Xin ")
            s.doc.isAppKitText = true
            s.type("ban ")
            #expect(s.doc.fieldAsks == 0)
            s.type(first)
            if let corrected { s.doc.autocorrect(to: corrected) }
            s.type("ddi aam ⌫ ")
            #expect(s.doc.fieldAsks == 1)
            #expect(s.composer.tracker.answers == .complete)
            #expect(s.doc.text.hasSuffix(" đi âm "))
            #expect(s.overCalls == 0)
            s.composer.activate()
            #expect(s.composer.tracker.answers == .late)
        }
    }

    /// The app selects the word on its own, in the very range "aa" was replaced in.
    @Test("a first word selected with nothing told, then typed over: no mark for that word")
    func firstWordSelectedUnseen() {
        var s = InPlaceSession()
        s.doc.isAppKitText = true
        s.type("aa")
        (s.doc.cursor, s.doc.selectionLength) = (1, 1)
        s.type("s ")
        #expect(s.doc.text == "s ")
    }
}
