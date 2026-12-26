import AppKit
import DauEngine
import DauShared
import Foundation
import Testing

@testable import DauInputMethodCore

/// The key sequences `scripts/check-typing-change/check.sh` types through two versions of the
/// input method. The field answers at once, so a difference is Dấu's own logic
/// (`docs/internal/RealRuns.md`, "Tính offline trước").
///
/// `⌫`, `←` and `⏎` are keys. The app runs three others itself, and they never reach the input
/// method: `↩` Return, `␈` a ⌫, and `␗` ⌃W, of which it sees only ⌃ go down and up. Nor do two
/// clicks, as in JetBrains IDEs: `◂` puts the caret one letter back, `▣` selects the word before it.
///
/// Older versions of the input method are built with this file: it uses only `FakeDocument`,
/// `UnseenShortcut` and what `InPlaceComposer` does at a key and at ⌃.
struct TypingCase {
    let keys: String
    /// The text the field must hold; nil when only a change between versions says something.
    let expected: String?

    /// Keys and the word they give, alone and before any separator.
    static let words: [(keys: String, shown: String)] = [
        ("tooi", "tôi"), ("ddi", "đi"), ("anh", "anh"), ("Vieejt", "Việt"),
        ("nguwowif", "người"), ("dduwowngf", "đường"), ("quas", "quá"), ("banj", "bạn"),
        ("sangs", "sáng"), ("khoong", "không"), ("DDaay", "Đây"), ("giowf", "giờ"),
        ("nuwowcs", "nước"), ("uwf", "ừ"), ("ys", "ý"), ("Quans", "Quán"),
        ("tesst", "test"), ("windows", "windows"), ("Sunrise", "Sunrise"), ("user", "user"),
        ("text", "text"), ("fix", "fix"), ("new", "new"), ("design", "design"),
        ("string", "string"),
        ("server", "server"), ("review", "review"), ("browser", "browser"),
    ]
    /// What follows a word in an app that gives its Returns, and in one that runs them itself. The
    /// last one of a line is a key: Dấu learns of a hidden Return at the next key.
    static let given = [" ", ", ", ". ", "⏎"]
    static let hidden = [" ", ", ", ". ", " ↩", "↩", "↩↩"]

    /// Every word around one Return the app ran itself, then what can follow it.
    static var aroundUnseenReturn: [TypingCase] {
        words.flatMap { first in
            [("←", "\n"), ("⌫ ", " ")].map { next, text in
                TypingCase(keys: first.keys + "↩" + next, expected: first.shown + text)
            }
                + words.flatMap { second in
                    [" ", "."].map { end in
                        TypingCase(
                            keys: first.keys + "↩" + second.keys + end,
                            expected: first.shown + "\n" + second.shown + shown(end))
                    }
                }
        }
    }

    /// `count` lines of two to five words; the same ones on every run.
    static func lines(_ count: Int, seed: UInt64 = 1) -> [TypingCase] {
        var random = Seeded(state: seed)
        return (0..<count).map { _ in
            var keys = ""
            var text = ""
            let count = Int.random(in: 2...5, using: &random)
            let separators = Bool.random(using: &random) ? given : hidden
            for index in 1...count {
                let word = words.randomElement(using: &random)!
                let separator = (index == count ? given[..<3] : separators[...])
                    .randomElement(using: &random)!
                keys += word.keys + separator
                text += word.shown + shown(separator)
            }
            return TypingCase(keys: keys, expected: text)
        }
    }

    /// `count` such lines with one to three edits put anywhere.
    static func editedLines(_ count: Int) -> [TypingCase] {
        var random = Seeded(state: 2)
        return lines(count, seed: 3).map { line in
            var keys = Array(line.keys)
            for _ in 0..<Int.random(in: 1...3, using: &random) {
                let edit = ["⌫", "⌫⌫", "←"].randomElement(using: &random)!
                keys.insert(contentsOf: edit, at: Int.random(in: 1...keys.count, using: &random))
            }
            return TypingCase(keys: String(keys), expected: nil)
        }
    }

    /// `count` lines of whole words, a third of them after the start of another word that ⌃W
    /// deletes.
    static func linesWithDeletedWords(_ count: Int) -> [TypingCase] {
        linesWithSlips(count, seed: 4) { word, random in
            let started = words.randomElement(using: &random)!.keys
            return started.prefix(Int.random(in: 1...started.count, using: &random)) + "␗"
                + word.keys
        }
    }

    /// `count` such lines where a slip is one or two last keys, deleted by ⌫ and typed again. The
    /// text must be the one ⌫ gives when the input method sees it.
    static func linesWithUnseenBackspaces(_ count: Int) -> [TypingCase] {
        linesWithSlips(count, seed: 5) { word, random in
            let retyped = word.keys.suffix(Int.random(in: 1...2, using: &random))
            return word.keys + String(repeating: "␈", count: retyped.count) + retyped
        }.map { line in
            let seen = line.keys.replacingOccurrences(of: "␈", with: "⌫")
            return TypingCase(
                keys: line.keys, expected: TypingCase(keys: seen, expected: nil).typed().text)
        }
    }

    /// `count` lines whose last word, a slip and its ⌫ in half of them, is clicked into or selected
    /// by a click the input method does not see, then deleted from or typed over. The text should be
    /// the one a click it sees gives.
    static func linesWithUnseenClicks(_ count: Int) -> [TypingCase] {
        var random = Seeded(state: 6)
        return (0..<count).map { _ in
            let word = words.randomElement(using: &random)!
            let other = words.randomElement(using: &random)!.keys
            let back = String(
                repeating: "◂", count: Int.random(in: 1...word.shown.count, using: &random))
            let after = ["▣" + other, "▣⌫" + other, back, back + "⌫", back + other]
                .randomElement(using: &random)!
            let keys =
                words.randomElement(using: &random)!.keys + " " + word.keys
                + (Bool.random(using: &random) ? "q⌫" : "") + after + " "
            return TypingCase(
                keys: keys,
                expected: TypingCase(keys: keys, expected: nil).typed(seesClicks: true).text)
        }
    }

    private static func linesWithSlips(
        _ count: Int, seed: UInt64,
        slip: ((keys: String, shown: String), inout Seeded) -> String
    ) -> [TypingCase] {
        var random = Seeded(state: seed)
        return (0..<count).map { _ in
            var keys = ""
            var text = ""
            for _ in 0..<Int.random(in: 3...6, using: &random) {
                let word = words.randomElement(using: &random)!
                let separator = given[..<3].randomElement(using: &random)!
                let slips = Int.random(in: 0..<3, using: &random) == 0
                keys += (slips ? slip(word, &random) : word.keys) + separator
                text += word.shown + separator
            }
            return TypingCase(keys: keys, expected: text)
        }
    }

    private static func shown(_ separator: String) -> String {
        String(separator.map { $0 == "⏎" || $0 == "↩" ? "\n" : $0 })
    }

    /// The field after the keys, typed 0.2 s apart, and 0.5 s after a click.
    func typed(_ settings: DauSettings = .defaults, seesClicks: Bool = false) -> FakeDocument {
        var engine = VietEngine(options: settings.engineOptions)
        var composer = InPlaceComposer()
        composer.addMarksEnabled = settings.addMarksToTypedWords
        let field = FakeDocument()
        let client: any InPlaceClient =
            keys.contains(where: "␈␗◂▣".contains) ? FieldCuttingRanges(document: field) : field
        var modifiers = UnseenShortcut()
        for key in keys.unicodeScalars {
            field.now += 0.2
            let route: KeyRoute
            switch key {
            case "↩":
                field.defaultAction(.endWord)
                continue
            case "␈":
                field.defaultAction(.backspace)
                continue
            case "␗":
                _ = composer.controlDown(engine: &engine, client: client)
                _ = modifiers.modifiersChanged(.control)
                field.deleteWordBeforeCursor()
                if modifiers.modifiersChanged([]) {
                    _ = composer.unseenShortcut(
                        time: field.now, engine: &engine, client: client)
                }
                continue
            case "◂", "▣":
                field.now += 0.3
                if seesClicks {
                    _ = composer.handle(.ignore, time: field.now, engine: &engine, client: client)
                }
                if key == "◂" {
                    field.cursor = max(0, field.cursor - 1)
                } else {
                    field.selectWordBeforeCursor()
                }
                continue
            case "⌫": route = .backspace
            case "←": route = .ignore
            case "⏎": route = .endWord
            default: route = .character(key)
            }
            let outcome = composer.handle(route, time: field.now, engine: &engine, client: client)
            if !outcome.consumed { field.defaultAction(route) }
            if key == "←" { field.cursor = max(0, field.cursor - 1) }
        }
        return field
    }
}

/// `document` for an app that runs ⌫ or ⌃W itself, or tells of no click: a range that counts letters the input method did
/// not see go is cut at the end of the text.
private struct FieldCuttingRanges: InPlaceClient {
    let document: FakeDocument

    func selectedRange() -> NSRange { document.selectedRange() }
    func text(in range: NSRange) -> String? { document.text(in: range) }
    func pause(_ seconds: TimeInterval) { document.pause(seconds) }
    var waitClock: TimeInterval { document.waitClock }

    func insertText(_ text: String, replacementRange range: NSRange) {
        var cut = range
        if range.location != NSNotFound {
            let end = document.text.utf16.count
            cut.location = min(range.location, end)
            cut.length = min(range.length, end - cut.location)
        }
        document.insertText(text, replacementRange: cut)
    }
}

extension FakeDocument {
    /// A double click on the word that ends at the cursor.
    fileprivate func selectWordBeforeCursor() {
        selectionLength =
            Array(text.utf16)[..<cursor].reversed().prefix {
                $0 != 0x20 && $0 != 0x0A
            }.count
    }

    /// ⌃W of a shell: the spaces before the cursor go, then the word before them.
    fileprivate func deleteWordBeforeCursor() {
        var kept = Array(text.utf16)[..<cursor]
        let after = Array(text.utf16)[cursor...]
        while kept.last == 0x20 { kept.removeLast() }
        while let unit = kept.last, unit != 0x20, unit != 0x0A { kept.removeLast() }
        text = String(decoding: kept + after, as: UTF16.self)
        cursor = kept.count
    }
}

/// SplitMix64: the same cases on every machine.
private struct Seeded: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

@Suite("Key sequences typed through two versions of the input method")
struct TypingChangeTests {
    static let environment = ProcessInfo.processInfo.environment

    @Test("words, unseen Returns and lines come out as the list says")
    func expectedText() {
        for item in TypingCase.aroundUnseenReturn.prefix(300) + TypingCase.lines(300)
            + TypingCase.linesWithDeletedWords(300)
        {
            #expect(item.typed().text == item.expected, "\(item.keys)")
        }
    }

    /// One line per case: settings, keys, expected text or "-", text, calls into the app.
    /// DAU_TYPING_KEYS is a file with one sequence a line, typed instead of the lists.
    @Test("write what every case gives", .enabled(if: environment["DAU_TYPING_OUT"] != nil))
    func write() throws {
        var cases =
            TypingCase.aroundUnseenReturn + TypingCase.lines(6000) + TypingCase.editedLines(6000)
            + TypingCase.linesWithDeletedWords(2000) + TypingCase.linesWithUnseenBackspaces(2000)
            + TypingCase.linesWithUnseenClicks(2000)
        if let path = Self.environment["DAU_TYPING_KEYS"] {
            cases = try String(contentsOfFile: path, encoding: .utf8).split(separator: "\n")
                .map { TypingCase(keys: String($0), expected: nil) }
        }
        var noMarks = DauSettings.defaults
        noMarks.addMarksToTypedWords = false
        var out = ""
        for (name, settings) in [("mặc định", DauSettings.defaults), ("tắt D20", noMarks)] {
            for item in cases {
                let field = item.typed(settings)
                let fields = [
                    name, item.keys, item.expected ?? "-", field.text, String(field.calls.count),
                ]
                out +=
                    fields.map { $0.replacingOccurrences(of: "\n", with: "⏎") }
                    .joined(separator: "\t") + "\n"
            }
        }
        try out.write(
            toFile: Self.environment["DAU_TYPING_OUT"]!, atomically: true, encoding: .utf8)
    }
}
