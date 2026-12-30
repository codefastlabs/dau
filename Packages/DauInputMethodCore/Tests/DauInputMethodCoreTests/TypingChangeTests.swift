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
/// method: `↩` Return, `␈` a ⌫, and `␗` ⌃W, of which it sees only ⌃ go down and up. Nor does what
/// the person does with the mouse in an app that tells of no click, as JetBrains IDEs: `◂` puts the
/// caret one letter back, `▣` selects the word before it, `↶` undoes the last change, `◎` clicks where the caret is. At `✎` macOS
/// corrects the word before the last character (`corrections`), and from `⊘` on the field gives no
/// text. `▭` at the start makes the field AppKit's own text view, and so does `␡`, a ⌫ the app
/// spends there on a suggestion of its own. `▱` at the start makes it a page of WebKit.
///
/// Older versions of the input method are built with this file: it uses only `FakeDocument`,
/// `UnseenShortcut` and what `InPlaceComposer` does at a key and at ⌃.
struct TypingCase {
    let keys: String
    /// The text the field must hold; nil when only a change between versions says something.
    let expected: String?
    /// It must hold what these keys give at the same settings, the input method told of the mouse.
    var asTold: String?
    /// What must come out rests on D20. With D20 off `expected` says nothing, and what `asTold` gives
    /// with it on is right too: the letters may go on in the word before the caret or start a new one.
    var needsD20 = false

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
        ("SDDT", "SĐT"), ("HDDD", "HDD"), ("ATLDD", "ATLĐ"), ("GDDDDT", "GDĐT"),
        ("5000dd", "5000đ"),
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

    static let vniTones: [Unicode.Scalar: String] = [
        "\u{301}": "1", "\u{300}": "2", "\u{309}": "3", "\u{303}": "4", "\u{323}": "5",
    ]
    static let vniMarks: [Unicode.Scalar: String] = [
        "\u{302}": "6", "\u{31B}": "7", "\u{306}": "8", "đ": "d9", "Đ": "D9",
    ]
    /// The words in VNI: a mark is the digit after its letter, the tone the one that ends the word.
    static let vniWords = words.map { word in
        var (keys, tone) = ("", "")
        for scalar in word.shown.decomposedStringWithCanonicalMapping.unicodeScalars {
            if let digit = vniTones[scalar] {
                tone = digit
            } else {
                keys += vniMarks[scalar] ?? String(scalar)
            }
        }
        return (keys: keys + tone, shown: word.shown)
    }

    /// `count` lines of two to five words; the same ones on every run.
    static func lines(
        _ count: Int, seed: UInt64 = 1, of words: [(keys: String, shown: String)] = words
    ) -> [TypingCase] {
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
    static func editedLines(
        _ count: Int, of words: [(keys: String, shown: String)] = words
    ) -> [TypingCase] {
        var random = Seeded(state: 2)
        return lines(count, seed: 3, of: words).map { line in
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

    /// `count` such lines in AppKit's text view, where the app spends the first ⌫ on a suggestion of
    /// its own, as Spotlight does, and the person presses ⌫ again. The text must be the one without
    /// that ⌫.
    static func linesWithSpentBackspaces(_ count: Int) -> [TypingCase] {
        linesWithSlips(count, seed: 8) { word, random in
            let retyped = word.keys.suffix(Int.random(in: 1...2, using: &random))
            return word.keys + "␡" + String(repeating: "⌫", count: retyped.count) + retyped
        }.map { line in
            TypingCase(
                keys: line.keys, expected: nil,
                asTold: line.keys.replacingOccurrences(of: "␡", with: ""))
        }
    }

    /// The same line in AppKit's own text view. An undo right after a ⌫ leaves there what the person
    /// had before both.
    var inAppKitText: TypingCase {
        TypingCase(
            keys: "▭" + keys, expected: expected,
            asTold: asTold.map { "▭" + $0.replacingOccurrences(of: "⌫↶", with: "") },
            needsD20: needsD20)
    }

    /// The same line in a page of WebKit.
    var inWebKitPage: TypingCase {
        TypingCase(
            keys: "▱" + keys, expected: expected, asTold: asTold.map { "▱" + $0 },
            needsD20: needsD20)
    }

    /// `count` lines whose last word, a slip and its ⌫ in half of them, is clicked into, selected, or
    /// taken back by an undo with the mouse, and goes on or ends after that.
    static func linesWithUnseenMouse(
        _ count: Int, of words: [(keys: String, shown: String)] = words
    ) -> [TypingCase] {
        var random = Seeded(state: 6)
        return (0..<count).map { _ in
            let word = words.randomElement(using: &random)!
            let other = words.randomElement(using: &random)!.keys
            let back = String(
                repeating: "◂", count: Int.random(in: 1...word.shown.count, using: &random))
            let after = [
                "▣" + other, "▣⌫" + other, back, back + "⌫", back + other,
                "↶", "↶" + word.keys.suffix(1), "↶↶" + word.keys.suffix(2), "↶⌫",
            ].randomElement(using: &random)!
            let keys =
                words.randomElement(using: &random)!.keys + " " + word.keys
                + (Bool.random(using: &random) ? "q⌫" : "") + after + " "
            return TypingCase(
                keys: keys, expected: nil, asTold: keys, needsD20: after.hasPrefix("↶"))
        }
    }

    /// `count` lines with one word macOS corrects at the space after it. In a quarter of them the word
    /// lacked only its tone, and ⌫ and the tone key come too late: the text stays (D20 "Từ hệ thống
    /// vừa sửa"). A new word follows in another quarter, ⌫ goes back into the word in the third, and
    /// deletes it all, a new word in its place, in the last.
    static func linesWithCorrections(_ count: Int) -> [TypingCase] {
        var random = Seeded(state: 7)
        return (0..<count).map { _ in
            let word = corrections.randomElement(using: &random)!
            let next = words.randomElement(using: &random)!
            switch Int.random(in: 0..<4, using: &random) {
            case 0:
                let late = tonedWords.randomElement(using: &random)!
                return TypingCase(
                    keys: late.keys.dropLast() + " ✎⌫" + late.keys.suffix(1) + " ",
                    expected: late.shown + " ", needsD20: true)
            case 1:
                return TypingCase(
                    keys: word.keys + " ✎" + next.keys + " ",
                    expected: word.corrected + " " + next.shown + " ")
            case 2:
                let first = words.randomElement(using: &random)!
                let deleted = String(repeating: "⌫", count: word.corrected.count + 1)
                return TypingCase(
                    keys: first.keys + " " + word.keys + " ✎" + deleted + next.keys + " ",
                    expected: first.shown + " " + next.shown + " ")
            default:
                let edit = [
                    "⌫" + word.keys.suffix(1), "⌫⌫" + word.keys.suffix(2), "⌫⌫" + next.keys,
                ]
                .randomElement(using: &random)!
                return TypingCase(keys: word.keys + " ✎" + edit + " ", expected: nil)
            }
        }
    }

    /// The words that end with their tone key. One that ends in c, p or t is left out: without its tone
    /// it is no word, and its end gives the keys back (D4).
    static let tonedWords = words.filter {
        "sfrxj".contains($0.keys.last!) && $0.keys != $0.shown && !"cpt".contains($0.shown.last!)
    }

    /// What macOS was seen to make of a word (`docs/internal/Compatibility.md` 6.1, D20), then the words
    /// that lack only their tone, as "hoc" does.
    static let corrections: [(keys: String, shown: String, corrected: String)] =
        [
            ("hoc", "hoc", "học"), ("cat", "cat", "cắt"), ("carr", "car", "cả"),
            ("ddi", "đi", "dì"),
            ("vieet", "vieet", "việt"), ("ddep", "ddep", "đẹp"), ("ddungsg", "ddungsg", "đúng"),
            ("cofffee", "coffee", "Coffee"), ("Trangg", "Trangg", "Trang"),
        ]
        + tonedWords.map { word in
            var bare = word.shown.decomposedStringWithCanonicalMapping.unicodeScalars
            bare.removeAll { vniTones[$0] != nil }
            return (
                String(word.keys.dropLast()), String(bare).precomposedStringWithCanonicalMapping,
                word.shown
            )
        }

    /// What macOS makes of `word`; the capital of a sentence start (D46) stays.
    private static func corrected(_ word: String) -> String? {
        if let known = corrections.first(where: { $0.shown == word }) { return known.corrected }
        let typed = word.prefix(1).lowercased() + word.dropFirst()
        return corrections.first { $0.shown == typed }
            .map { $0.corrected.prefix(1).uppercased() + $0.corrected.dropFirst() }
    }

    /// `lines` where some words have two spaces after them, a third of them with one or two ⌫ at the
    /// end and the word typed again after that.
    static func linesWithTwoSpaces(_ count: Int) -> [TypingCase] {
        var random = Seeded(state: 9)
        return (0..<count).map { _ in
            var (keys, text) = ("", "")
            for _ in 0..<Int.random(in: 2...4, using: &random) {
                let word = words.randomElement(using: &random)!
                let separator = ["  ", " ", ", ", "⏎"].randomElement(using: &random)!
                keys += word.keys + separator
                text += word.shown + shown(separator)
            }
            guard Int.random(in: 0..<3, using: &random) == 0 else {
                return TypingCase(keys: keys, expected: text)
            }
            let back = ["⌫", "⌫⌫"].randomElement(using: &random)!
            let last = [0, 1].map { _ in words.randomElement(using: &random)!.keys }
            return TypingCase(
                keys: keys + last[0] + "  " + back + last[1] + "  ", expected: nil)
        }
    }

    /// `lines` in a field that gives no text, and `editedLines` where only a change says something.
    static func linesWithNoText(_ count: Int) -> [TypingCase] {
        (lines(count).filter { !$0.keys.contains("↩") } + editedLines(count)).map {
            TypingCase(keys: "⊘" + $0.keys, expected: $0.expected)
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

    /// The field after the keys, typed 0.2 s apart, and 0.5 s after the mouse. `prepare` sets what an
    /// older version, which this file is built with too, does not have.
    func typed(
        _ settings: DauSettings = .defaults, toldOfMouse: Bool = false,
        prepare: (inout InPlaceComposer) -> Void = { _ in }
    ) -> FakeDocument {
        var engine = VietEngine(options: settings.engineOptions)
        var composer = InPlaceComposer()
        composer.addMarksEnabled = settings.addMarksToTypedWords
        prepare(&composer)
        let field = FakeDocument()
        field.isAppKitText = keys.contains(where: "▭␡".contains)
        field.isWebKitPage = keys.hasPrefix("▱")
        let client: any InPlaceClient =
            keys.contains(where: "␈␗◂▣↶◎✎".contains) ? FieldCuttingRanges(document: field) : field
        var clickedUnseen = false
        var modifiers = UnseenShortcut()
        var changes: [(text: String, cursor: Int)] = []
        for key in keys.unicodeScalars {
            field.now += 0.2
            let before = (text: field.text, cursor: field.cursor)
            defer { if field.text != before.text, key != "↶" { changes.append(before) } }
            let route: KeyRoute
            switch key {
            case "▭", "▱": continue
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
            case "◂", "▣", "↶", "◎":
                field.now += 0.3
                if toldOfMouse {
                    _ = composer.handle(.ignore, time: field.now, engine: &engine, client: client)
                } else {
                    clickedUnseen = true
                }
                switch key {
                case "◂": field.cursor = max(0, field.cursor - 1)
                case "▣": field.selectWordBeforeCursor()
                case "◎": field.selectionLength = 0
                default:
                    guard let last = changes.popLast() else { continue }
                    (field.text, field.cursor, field.selectionLength) = (last.text, last.cursor, 0)
                }
                continue
            case "✎":
                field.now -= 0.2  // It corrects as it takes that character.
                if let corrected = Self.corrected(field.wordBeforeLastCharacter()) {
                    field.autocorrect(to: corrected)
                }
                continue
            case "⊘":
                field.noText = true
                continue
            case "⌫": route = .backspace
            case "␡":
                field.spentBackspaces += 1
                route = .backspace
            case "←": route = .ignore
            case "⏎": route = .endWord
            default: route = .character(key)
            }
            if clickedUnseen { composer.clickedUnseen(engine: &engine, client: client) }
            clickedUnseen = false
            let outcome = composer.handle(route, time: field.now, engine: &engine, client: client)
            if !outcome.consumed { field.defaultAction(route) }
            if key == "←" { field.cursor = max(0, field.cursor - 1) }
        }
        return field
    }

    /// The texts that are right at `settings`; none when only a change between versions says something.
    func expected(_ settings: DauSettings) -> [String] {
        let lacksD20 = needsD20 && !settings.addMarksToTypedWords
        guard let asTold else { return lacksD20 ? [] : expected.map { [$0] } ?? [] }
        var tries = [settings]
        if lacksD20 {
            var withD20 = settings
            withD20.addMarksToTypedWords = true
            tries.append(withD20)
        }
        let told = TypingCase(keys: asTold, expected: nil)
        return tries.map { told.typed($0, toldOfMouse: true).text }
    }
}

/// A version of the input method that counts the clicks of the login session (`UnseenClick`) takes one
/// before the next key; an older one, which this file is built with too, knows of none.
private protocol ClickCounting {
    mutating func clickedUnseen(engine: inout VietEngine, client: some InPlaceClient)
}

extension ClickCounting {
    mutating func clickedUnseen(engine: inout VietEngine, client: some InPlaceClient) {}
}

extension InPlaceComposer: ClickCounting {}

/// `document` for an app that changes its text without the input method: a range that counts letters
/// that are gone is cut at the end of the text.
private struct FieldCuttingRanges: InPlaceClient {
    let document: FakeDocument

    func selectedRange() -> NSRange { document.selectedRange() }
    func text(in range: NSRange) -> String? { document.text(in: range) }
    func pause(_ seconds: TimeInterval) { document.pause(seconds) }
    var waitClock: TimeInterval { document.waitClock }
    var attributesForMarkedText: [String] { document.attributesForMarkedText }
    var answersAtOnce: Bool { document.answersAtOnce }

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
    fileprivate func wordBeforeLastCharacter() -> String {
        var letters = Array(String(decoding: Array(text.utf16)[..<cursor], as: UTF16.self))
        var word: [Character] = []
        _ = letters.popLast()
        while let last = letters.popLast(), last.isLetter || last.isNumber {
            word.insert(last, at: 0)
        }
        return String(word)
    }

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

extension DauSettings {
    fileprivate static let vni = DauSettings(typingMethod: .vni)
}

@Suite("Key sequences typed through two versions of the input method")
struct TypingChangeTests {
    static let environment = ProcessInfo.processInfo.environment

    @Test("words, unseen Returns and lines come out as the list says")
    func expectedText() {
        var cases: [TypingCase] = Array(TypingCase.aroundUnseenReturn.prefix(300))
        cases += TypingCase.lines(300) + TypingCase.linesWithDeletedWords(300)
        cases += TypingCase.linesWithNoText(300).filter { $0.expected != nil }
        cases += TypingCase.linesWithSpentBackspaces(300)
        for item in cases + cases.map(\.inAppKitText) {
            #expect(item.expected(.defaults).contains(item.typed().text), "\(item.keys)")
        }
        for item in TypingCase.linesWithCorrections(300) where item.expected != nil {
            for typed in [item.inAppKitText, item.inWebKitPage] {
                #expect(typed.expected(.defaults).contains(typed.typed().text), "\(typed.keys)")
            }
        }
        for item in TypingCase.lines(300, of: TypingCase.vniWords) {
            #expect(item.typed(.vni).text == item.expected, "\(item.keys)")
        }
    }

    @Test(
        "a word picked with a mouse the app does not tell of, then ⌫: the next d is a letter (D31)",
        arguments: [
            "browser SDDT▣⌫design ", "browser SDDTq⌫▣⌫design ", "browser HDDD▣⌫design ",
            "browser GDDDDT▣⌫design ",
        ])
    func letterAfterUnseenDeletion(_ keys: String) {
        #expect(TypingCase(keys: keys, expected: nil).typed().text == "browser design ")
    }

    /// WebKit tells of no undo, and a click it does not tell of was not in its text (D11 "Cú bấm không báo").
    @Test(
        "⌫ undone from the menu in an abbreviation, in a page of WebKit: the next D is a letter (D31)",
        arguments: [("▱SDDT HDDDq⌫↶D ", "SĐT HDDqD "), ("▱banj HDDDq⌫↶D ", "bạn HDDqD ")])
    func letterAfterUndoneBackspace(_ keys: String, _ text: String) {
        #expect(TypingCase(keys: keys, expected: nil).typed().text == text)
    }

    /// One line per case: settings, keys, the right texts with "¦" between them or "-", text, calls
    /// into the app.
    /// DAU_TYPING_KEYS is a file with one sequence a line, typed instead of the lists.
    @Test("write what every case gives", .enabled(if: environment["DAU_TYPING_OUT"] != nil))
    func write() throws {
        let changedUnseen =
            TypingCase.linesWithUnseenBackspaces(2000) + TypingCase.linesWithUnseenMouse(3000)
            + TypingCase.linesWithCorrections(2000)
        var cases =
            TypingCase.aroundUnseenReturn + TypingCase.lines(6000) + TypingCase.editedLines(6000)
            + TypingCase.linesWithDeletedWords(2000) + changedUnseen
            + TypingCase.linesWithNoText(750) + TypingCase.linesWithSpentBackspaces(2000)
            + TypingCase.linesWithTwoSpaces(1500)
        var vniCases =
            TypingCase.lines(1500, of: TypingCase.vniWords)
            + TypingCase.editedLines(1500, of: TypingCase.vniWords)
            + TypingCase.linesWithUnseenMouse(1500, of: TypingCase.vniWords)
        cases += cases.filter { !$0.keys.contains("␡") }.map(\.inAppKitText)
        cases += changedUnseen.map(\.inWebKitPage)
        vniCases += vniCases.map(\.inAppKitText)
        if let path = Self.environment["DAU_TYPING_KEYS"] {
            cases = try String(contentsOfFile: path, encoding: .utf8).split(separator: "\n")
                .map { TypingCase(keys: String($0), expected: nil) }
            vniCases = []
        }
        var noMarks = DauSettings.defaults
        noMarks.addMarksToTypedWords = false
        var out = ""
        for (name, settings, cases) in [
            ("mặc định", DauSettings.defaults, cases), ("tắt D20", noMarks, cases),
            ("VNI", .vni, vniCases),
        ] {
            for item in cases {
                let field = item.typed(settings)
                let right = item.expected(settings).joined(separator: "¦")
                let fields = [
                    name, item.keys, right.isEmpty ? "-" : right, field.text,
                    String(field.calls.count),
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
