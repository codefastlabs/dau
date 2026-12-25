import DauEngine
import DauShared
import Foundation
import Testing

@testable import DauInputMethodCore

/// The key sequences `scripts/check-typing-change/check.sh` types through two versions of the
/// input method. The field answers at once, so a difference is Dấu's own logic
/// (`docs/internal/RealRuns.md`, "Tính offline trước").
///
/// `⌫`, `←` and `⏎` are keys. `↩` is a Return the app runs itself, which never reaches the input method.
///
/// Older versions of the input method are built with this file: it uses only `FakeDocument` and
/// `InPlaceComposer.handle`.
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

    private static func shown(_ separator: String) -> String {
        String(separator.map { $0 == "⏎" || $0 == "↩" ? "\n" : $0 })
    }

    /// The field after the keys, typed 0.2 s apart.
    func typed(_ settings: DauSettings = .defaults) -> FakeDocument {
        var engine = VietEngine(options: settings.engineOptions)
        var composer = InPlaceComposer()
        composer.addMarksEnabled = settings.addMarksToTypedWords
        let field = FakeDocument()
        for key in keys.unicodeScalars {
            field.now += 0.2
            let route: KeyRoute
            switch key {
            case "↩":
                field.defaultAction(.endWord)
                continue
            case "⌫": route = .backspace
            case "←": route = .ignore
            case "⏎": route = .endWord
            default: route = .character(key)
            }
            let outcome = composer.handle(route, time: field.now, engine: &engine, client: field)
            if !outcome.consumed { field.defaultAction(route) }
            if key == "←" { field.cursor = max(0, field.cursor - 1) }
        }
        return field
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
        for item in TypingCase.aroundUnseenReturn.prefix(300) + TypingCase.lines(300) {
            #expect(item.typed().text == item.expected, "\(item.keys)")
        }
    }

    /// One line per case: settings, keys, expected text or "-", text, calls into the app.
    /// DAU_TYPING_KEYS is a file with one sequence a line, typed instead of the lists.
    @Test("write what every case gives", .enabled(if: environment["DAU_TYPING_OUT"] != nil))
    func write() throws {
        var cases =
            TypingCase.aroundUnseenReturn + TypingCase.lines(6000) + TypingCase.editedLines(6000)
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
