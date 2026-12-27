import DauEngine
import Foundation
import Testing

@testable import DauInputMethodCore

/// D11 "⌫ trong từ" in AppKit's own text view: an app may spend a ⌫ on something the input method
/// is not told of, as Spotlight on its suggestion. The typist sees the letter still there and
/// presses ⌫ again.
@Suite("In-place mode: a ⌫ the app spends on something of its own")
struct SpentBackspaceTests {
    static func typed(
        _ keys: String, after start: String = "Xin ", interval: Double = 0.1,
        addMarks: Bool = true, appKit: Bool = true
    ) -> InPlaceSession {
        var s = InPlaceSession(start)
        s.doc.isAppKitText = appKit
        s.composer.addMarksEnabled = addMarks
        s.interval = interval
        s.type(keys)
        return s
    }

    @Test(
        "the letters deleted after it are the ones the typist sees go",
        arguments: [
            ("noi␡⌫oij ", "nội "), ("ddej␡⌫epj ", "đẹp "), ("withq␡⌫ ", "with "),
            ("tooi ␡⌫s", "tối"), ("serverr␡⌫⏎", "server\n"), ("noi␡␡⌫oij ", "nội "),
            ("noi␡⌫␡⌫hieefu ", "nhiều "), ("dd␡⌫anh ", "anh "),
        ])
    func seen(_ keys: String, _ expected: String) {
        for interval in [0.03, 0.1, 0.5] {
            let s = Self.typed(keys, interval: interval)
            #expect(s.doc.text == "Xin " + expected, "\(keys) at \(interval)")
            #expect(s.overCalls == 0)
        }
    }

    /// Keys with every kind of ⌫: a slip in the word, the word gone back to, a word deleted whole.
    static let sequences: [String] = TypingCase.words.flatMap { word in
        let keys = word.keys
        let middle = keys.index(keys.startIndex, offsetBy: keys.count / 2)
        return [
            keys + " ", keys + "q⌫ ", keys[..<middle] + "q⌫" + keys[middle...] + ".",
            keys + "⌫⌫" + keys.suffix(2) + " ", keys + " ⌫s ", keys + " ⌫⌫" + keys.suffix(1) + "⏎",
            keys + String(repeating: "⌫", count: word.shown.count) + "banj ", keys + "⌫←" + keys,
        ]
    }

    @Test(
        "wherever it comes, the text is as without it", arguments: [0.03, 0.1, 0.5], [true, false])
    func anywhere(_ interval: Double, _ addMarks: Bool) {
        var wrong: [String] = []
        for keys in Self.sequences {
            let plain = Self.typed(keys, interval: interval, addMarks: addMarks).doc.text
            for place in keys.indices {
                let spent = keys[..<place] + "␡" + keys[place...]
                let s = Self.typed(String(spent), interval: interval, addMarks: addMarks)
                if s.doc.text != plain { wrong.append("\(spent) → \(s.doc.text), not \(plain)") }
                #expect(s.overCalls == 0, "\(spent)")
                #expect(s.doc.fieldAsks <= 1, "\(spent)")
            }
        }
        #expect(wrong.isEmpty, "\(wrong.count): \(wrong.prefix(12))")
    }

    @Test("no ⌫ spent: the same text as in any other field", arguments: [0.03, 0.1, 0.5])
    func noneSpent(_ interval: Double) {
        for keys in Self.sequences {
            for addMarks in [true, false] {
                let texts = [true, false].map {
                    Self.typed(keys, interval: interval, addMarks: addMarks, appKit: $0).doc.text
                }
                #expect(texts[0] == texts[1], "\(keys)")
            }
        }
    }

    /// The sentences `boxes.sh --sentences` types into Spotlight itself: here with every ⌫ applied,
    /// with the first of each run spent, and with one spent before each.
    @Test("the sentences for Spotlight come out right, whichever ⌫ the app spends")
    func sentencesForSpotlight() throws {
        let file = URL(fileURLWithPath: #filePath)
            .appending(path: "../../../../../scripts/selftest/typing/spotlight-sentences.tsv")
            .standardizedFileURL
        let lines = try String(contentsOf: file, encoding: .utf8).split(separator: "\n")
        var played = 0
        for line in lines where !line.hasPrefix("#") && !line.hasPrefix("id\t") {
            let columns = line.split(separator: "\t").map(String.init)
            let (keys, expect, kept) = (columns[1], columns[2], columns[3])
            // Shortcuts, arrows of the app and the mark for its own text need the app.
            let pressed = keys.replacing(/\{wait:\d+\}/, with: "")
                .replacingOccurrences(of: "{delete}", with: "⌫")
            guard !pressed.contains(where: "{§⇱←".contains) else { continue }
            played += 1
            let withoutLook = keys.contains("{delete}")
            let firstSpent = pressed.replacing(/⌫+/) { run in
                "␡" + (withoutLook ? run.output.dropLast() : run.output)
            }
            var typings = [(pressed, expect)]
            typings.append((firstSpent, withoutLook && kept != "-" ? kept : expect))
            if !withoutLook {
                typings.append((pressed.replacingOccurrences(of: "⌫", with: "␡⌫"), expect))
            }
            for (keys, expected) in typings {
                for interval in [0.045, 0.08, 0.5] {
                    let text = Self.typed(keys, after: "", interval: interval).doc.text
                    #expect(text.trimmingCharacters(in: .whitespaces) == expected, "\(keys)")
                }
            }
        }
        #expect(played >= 40)
    }

    /// macOS made the text one letter longer behind the input method's back, so after the ⌫ the
    /// caret stands where the input method last knew it.
    @Test("a ⌫ right after a correction by macOS deleted what it deleted")
    func afterCorrection() {
        var s = InPlaceSession("Xin ")
        s.doc.isAppKitText = true
        s.type("toi ")
        s.doc.autocorrect(to: "toii")
        s.type("⌫⌫s")
        #expect(s.doc.text == "Xin tói")
        #expect(s.overCalls == 0)
    }

    /// Something else puts one character where the ⌫ deleted one: a Return the app runs itself, or a
    /// paste with the mouse. The caret is back where it was, the letter is not.
    @Test(
        "a ⌫ that deleted a letter stays, though the caret is back where it was",
        arguments: [
            ("banj⌫", "\n", "Sunrise ", "bạ\nSunrise "), ("noi⌫", "\n", "oi ", "no\noi "),
            ("law⌫", "\n", " ", "l\n "), ("with⌫", "\n", "was ", "wit\nứa "),
            ("law⌫", "x", " ", "lx "), ("noi ⌫", "\n", "s ", "noi\ns "),
            ("programming⌫", "\n", "s ", "programmin\ns "),
        ])
    func replacedUnseen(_ keys: String, _ other: String, _ next: String, _ expected: String) {
        for interval in [0.03, 0.1, 0.5] {
            for appKit in [true, false] {
                var s = InPlaceSession("")
                s.doc.isAppKitText = appKit
                s.interval = interval
                s.type(keys)
                s.doc.text += other
                s.doc.cursor += 1
                s.type(next)
                #expect(s.doc.text == expected, "at \(interval), AppKit: \(appKit)")
                #expect(s.overCalls == 0)
            }
        }
    }

    /// Text pasted from the name of a file holds its marks apart, and letters typed right after it
    /// go on from the word in that form.
    @Test(
        "after text that holds its marks apart, too",
        arguments: [
            ("bánh mì", "online␡ ⌫⌫e ", "bánh mìonline "),
            ("Hà Nội", "after␡.⌫⌫r ", "Hà Nộiafter "), ("Hà Nôi", "k␡⌫j ", "Hà Nội "),
        ])
    func marksApart(_ start: String, _ keys: String, _ expected: String) {
        for interval in [0.03, 0.1, 0.5] {
            let s = Self.typed(
                keys, after: start.decomposedStringWithCanonicalMapping, interval: interval)
            #expect(s.doc.text == expected, "\(keys) at \(interval)")
            #expect(s.overCalls == 0)
        }
    }

    @Test("a modifier pressed alone after it: the word goes on")
    func loneModifier() {
        for (keys, next, expected) in [
            ("windows␡", " ", "windows "), ("noi␡", "⌫oij", "nội"), ("tooi ␡", "⌫s", "tối"),
        ] {
            for addMarks in [true, false] where addMarks || !keys.contains(" ") {
                var s = Self.typed(keys, after: "", addMarks: addMarks)
                let outcome = s.composer.unseenShortcut(
                    time: s.doc.now, engine: &s.engine, client: s.doc)
                #expect(outcome.kind == .shortcutKept)
                s.type(next)
                #expect(s.doc.text == expected, "\(keys)⌘\(next), D20: \(addMarks)")
            }
        }
    }

    /// Edit > Undo with the mouse brings the letter back: the app is as if no ⌫ had come.
    @Test("the ⌫ undone without the input method: the word goes on as before it")
    func undoneUnseen() {
        var s = InPlaceSession("Xin ")
        s.doc.isAppKitText = true
        s.type("ddep⌫")
        s.doc.text += "p"
        s.doc.cursor += 1
        s.type("j ")
        #expect(s.doc.text == "Xin đẹp ")
    }

    @Test("calls: the field once an activation, one position a key (N3)")
    func calls() {
        for appKit in [true, false] {
            var s = InPlaceSession("Xin ")
            s.doc.isAppKitText = appKit
            s.interval = 0.5
            s.type("noi")
            #expect(s.doc.fieldAsks == 0)
            s.type("⌫⌫o ⌫⌫⌫a ⌫b")
            #expect(s.doc.fieldAsks == 1)
            #expect(s.overCalls == 0)
            s.composer.activate()
            s.type("⌫")
            #expect(s.doc.fieldAsks == 2)
        }
    }
}
