import Foundation
import DauEngine
import DauShared
@testable import DauInputMethodCore
import Testing

/// A text document seen through `IMKTextInput` with document access (TSMDocumentAccess),
/// cursor at the end unless moved. Records every call so the tests can check N3.
///
/// `lag` models an app that applies keys asynchronously (WebKit, Chromium, terminals):
/// for `lag` seconds after any edit, `selectedRange` and `text(in:)` still answer from
/// the document as it was before that edit. `staleText` makes only the text lag (the
/// selection is fresh), the case seen in Safari.
private final class FakeDocument: InPlaceClient {
    enum Call: Equatable {
        case selectedRange
        case read(NSRange)
        case insert(String, NSRange?)
    }

    var text = ""
    var cursor: Int
    var calls: [Call] = []
    /// Answer `text(in:)` with nil (no document access for text).
    var noText = false
    /// Answer `selectedRange` with NSNotFound (no document access at all).
    var noAccess = false
    /// Answer `text(in:)` with this instead (odd client, D18).
    var oddText: String?
    /// Length of the selection ending at the cursor that `selectedRange` reports; text
    /// inserted at the caret replaces it.
    var selectionLength = 0

    var lag: TimeInterval = 0
    var staleText = false
    /// Chromium/Electron (docs/internal/history/CompatibilityFixed.md): the app runs its own Delete for ⌫ even
    /// when the input method consumed the key, after the input method's `insertText`
    /// (`render_widget_host_view_cocoa.mm` forwards the raw key-down to the page after
    /// `interpretKeyEvents:` unless there is marked text).
    var deletesConsumedBackspace = false
    private var lastEdit: TimeInterval = -.infinity
    private var previous: (text: String, cursor: Int, selectionLength: Int) = ("", 0, 0)
    /// Current time of the scripted session.
    var now: TimeInterval = 0

    init(_ text: String = "") {
        self.text = text
        cursor = text.utf16.count
    }

    private var stale: Bool { now - lastEdit < lag }

    /// The input method waits (N3 "Ngoại lệ sau ⌫ chưa áp"): the session clock moves on.
    func pause(_ seconds: TimeInterval) { now += seconds }
    var waitClock: TimeInterval { now }

    private func edit(_ body: () -> Void) {
        if !stale { previous = (text, cursor, selectionLength) }
        body()
        lastEdit = now
    }

    func selectedRange() -> NSRange {
        calls.append(.selectedRange)
        if noAccess { return NSRange(location: NSNotFound, length: NSNotFound) }
        let (end, length) = stale && !staleText ? (previous.cursor, previous.selectionLength) : (cursor, selectionLength)
        return NSRange(location: end - length, length: length)
    }

    func text(in range: NSRange) -> String? {
        calls.append(.read(range))
        if noText { return nil }
        if let oddText { return oddText }
        let source = stale ? previous.text : text
        let utf16 = Array(source.utf16)
        guard range.location >= 0, range.location + range.length <= utf16.count else { return nil }
        return String(decoding: utf16[range.location..<(range.location + range.length)], as: UTF16.self)
    }

    func insertText(_ string: String, replacementRange: NSRange) {
        let range: NSRange
        if replacementRange.location == NSNotFound {
            range = NSRange(location: cursor - selectionLength, length: selectionLength)
            calls.append(.insert(string, nil))
        } else {
            range = replacementRange
            calls.append(.insert(string, replacementRange))
        }
        edit {
            let ns = NSMutableString(string: text)
            ns.replaceCharacters(in: range, with: string)
            text = ns as String
            cursor = range.location + string.utf16.count
            selectionLength = 0
        }
    }

    /// macOS autocorrect (D4 "Giới hạn đã biết", D20 "Từ hệ thống vừa sửa"): right after a
    /// word-ending character, the app replaces the word before it with `word`, behind the
    /// input method's back. The cursor stays after the character.
    func autocorrect(to word: String) {
        let before = String(decoding: Array(text.utf16)[..<cursor], as: UTF16.self)
        let after = String(decoding: Array(text.utf16)[cursor...], as: UTF16.self)
        var head = before.unicodeScalars
        guard let ending = head.popLast() else { return }
        while let last = head.last, CharacterSet.alphanumerics.contains(last) { head.removeLast() }
        let corrected = String(head) + word + String(Character(ending))
        edit {
            text = corrected + after
            cursor = corrected.utf16.count
        }
    }

    /// What the app types for an end-word key (Return; "\t" for Tab).
    var endWordText = "\n"

    /// What the app does with a key the input method did not consume.
    func defaultAction(_ route: KeyRoute) {
        switch route {
        case .character(let c):
            insertText(String(Character(c)), replacementRange: NSRange(location: NSNotFound, length: NSNotFound))
            calls.removeLast()
        case .backspace:
            guard cursor > 0 else { return }
            edit {
                let ns = NSMutableString(string: text)
                ns.deleteCharacters(in: NSRange(location: cursor - 1, length: 1))
                text = ns as String
                cursor -= 1
            }
        case .endWord:
            insertText(endWordText, replacementRange: NSRange(location: NSNotFound, length: NSNotFound))
            calls.removeLast()
        case .ignore:
            break
        }
    }
}

/// In-place mode end to end: keys → composer → fake document.
private struct Session {
    var engine: VietEngine
    var composer = InPlaceComposer()
    let doc: FakeDocument
    var kinds: [PerfLog.Kind] = []
    var consumed: [Bool] = []
    /// What waiting for the ⌫ before each key did (N3 "Ngoại lệ sau ⌫ chưa áp"), nil: no wait.
    var waits: [InPlaceComposer.BackspaceWait?] = []
    /// `selectedRange` calls of each key.
    var selectionCounts: [Int] = []
    #if DEBUG
    var traces: [InPlaceComposer.TypedWordRead?] = []
    var diffs: [Bool?] = []
    #endif
    /// Keys that made more than one `insertText` or `selectedRange`, or more than one read
    /// (must stay 0, N3).
    var overCalls = 0
    /// Seconds between keys.
    var interval: TimeInterval = 0.2

    init(_ text: String = "", settings: DauSettings = .defaults) {
        engine = VietEngine(options: settings.engineOptions)
        composer.addMarksEnabled = settings.addMarksToTypedWords
        doc = FakeDocument(text)
    }

    mutating func key(_ route: KeyRoute) {
        doc.now += interval
        let before = doc.calls.count
        let outcome = composer.handle(route, time: doc.now, engine: &engine, client: doc)
        let made = doc.calls[before...]
        let inserts = made.filter { if case .insert = $0 { true } else { false } }.count
        let selections = made.filter { $0 == .selectedRange }.count
        let reads = made.filter { if case .read = $0 { true } else { false } }.count
        if inserts > 1 || selections > 1 + (outcome.backspaceWait?.asks ?? 0) || reads > 1 { overCalls += 1 }
        kinds.append(outcome.kind)
        consumed.append(outcome.consumed)
        waits.append(outcome.backspaceWait)
        selectionCounts.append(selections)
        #if DEBUG
        traces.append(outcome.typedWordRead)
        diffs.append(outcome.seedDiffers)
        #endif
        if leftToApp(route, outcome) || (route == .backspace && doc.deletesConsumedBackspace) {
            doc.defaultAction(route)
        }
    }

    /// `⌫` Backspace, `←` an arrow (reset), `⏎` Return; anything else is a character.
    mutating func type(_ keys: String) {
        for c in keys.unicodeScalars {
            switch c {
            case "⌫": key(.backspace)
            case "←": key(.ignore)
            case "⏎": key(.endWord)
            default: key(.character(c))
            }
        }
    }

    /// Text already in the app before the session (the engine knows nothing about it).
    var reads: Int { doc.calls.filter { if case .read = $0 { true } else { false } }.count }
}

@Suite("InPlaceComposer (method A, D20)")
struct InPlaceComposerTests {
    // MARK: Method A, unchanged behaviour

    @Test("the sample sentence, one insertText and at most one selectedRange per key")
    func sample() {
        var s = Session()
        s.type("windows carr tooi yeeu tieengs Vieetj, Sunrise ")
        #expect(s.doc.text == "windows car tôi yêu tiếng Việt, Sunrise ")
        #expect(s.overCalls == 0)
        // Words start after a Space typed here: no D20 read. The words that stop being
        // Vietnamese (windows, carr, Sunrise) are checked once each against the app's
        // text (D11).
        #expect(s.reads <= 3)
    }

    @Test("an app that moves the text under the word is caught (D11 mismatch)")
    func mismatch() {
        var s = Session()
        s.type("tooi")
        #expect(s.doc.text == "tôi")
        // The app inserts text before the word behind the input method's back.
        s.doc.text = "xx" + s.doc.text
        s.doc.cursor += 2
        s.type("s")
        // Re-synced from the text before the cursor ("xxtôi", not a syllable): nothing
        // replaced at the old position, the key goes in as typed.
        #expect(s.kinds.last == .resyncPass)
        #expect(s.doc.text == "xxtôis")
        #expect(s.overCalls == 0)
    }

    @Test("a click the app did not report — the word is re-read and the key applies (D11)")
    func resyncAfterUnreportedClick() {
        var s = Session()
        s.type("oo")
        #expect(s.doc.text == "ô")
        // Chrome's address bar: a click selects everything and the next key replaces it,
        // but the input method is not told; the engine still holds "ô".
        s.doc.text = ""
        s.doc.cursor = 0
        s.type("is")
        // "ôi" + s would replace two letters at a cursor that is not there: mismatch,
        // then the real word "i" is read and the key applies to it.
        #expect(s.doc.text == "í")
        #expect(s.kinds.last == .resync)
        #expect(s.overCalls == 0)
    }

    @Test("a re-synced word the key only adds to (d + w → dư) is written once (D11)")
    func resyncAppends() {
        var s = Session()
        s.type("oo")
        // The app's text changed behind the input method's back: "x d" now.
        s.doc.text = "x d"
        s.doc.cursor = 3
        s.type("w")
        #expect(s.doc.text == "x dư")
        #expect(s.kinds.last == .resync)
        #expect(s.overCalls == 0)
    }

    @Test("⌘A the input method never sees — tốt, select all, toots → tốt (D11)")
    func selectAllUnseen() {
        var s = Session()
        s.type("toots")
        #expect(s.doc.text == "tốt")
        // Chrome's address bar: ⌘A is a menu shortcut, the input method never gets it;
        // the next key replaces the selection.
        s.doc.text = ""
        s.doc.cursor = 0
        s.type("toots")
        #expect(s.doc.text == "tốt")
        #expect(s.overCalls == 0)
    }

    @Test("⌘A unseen, then the app autocompletes after t — toots → tốt (D11)")
    func selectAllThenAutocomplete() {
        var s = Session()
        s.type("toots")
        s.doc.text = ""
        s.doc.cursor = 0
        s.type("t")
        // Chrome's address bar selects a suggestion after the t ("t|witter.com"); the
        // fake reports a selection that ends at its cursor.
        s.doc.text = "twitter.com"
        s.doc.cursor = 11
        s.doc.selectionLength = 10
        s.type("o")
        #expect(s.kinds.last == .resyncPass)
        // Chrome typed the o over its suggestion (the fake cannot): "to", no selection.
        s.doc.text = "to"
        s.doc.cursor = 2
        s.doc.selectionLength = 0
        s.type("ots")
        #expect(s.doc.text == "tốt")
        #expect(s.overCalls == 0)
    }

    @Test("a real English word is checked once and left as typed (D11)")
    func englishWordCheckedOnce() {
        var s = Session()
        s.type("windows ")
        #expect(s.doc.text == "windows ")
        #expect(s.reads <= 1)
        #expect(s.overCalls == 0)
    }

    @Test("keys faster than settleInterval do not re-sync (stale snapshot) (D11)")
    func noResyncWhenFast() {
        // Not at the start of a document: there, keys in one burst and an answer from
        // before all of them are an app that is slow to start
        // (`RapidKeysTests.firstWordOfEmptyDocument`).
        var s = Session("xy ")
        s.interval = 0.01
        s.type("oo")
        s.doc.text = ""
        s.doc.cursor = 0
        s.type("is")
        #expect(s.kinds.last == .mismatch)
        #expect(s.doc.text == "is")
    }

    // MARK: D20 examples (Decisions.md)

    @Test("viet + j → vietj (not a valid syllable: the key goes in as typed) (D20)")
    func vietJ() {
        var s = Session("viet")
        s.type("j")
        #expect(s.doc.text == "vietj")
        // D20 (c): "vietj" is not a prefix, so the j starts a new word (same text).
        #expect(s.kinds == [.seedNone])
        // The key is typed at the caret by the input method (N3).
        #expect(s.doc.calls == [.selectedRange, .read(NSRange(location: 0, length: 4)), .insert("j", nil)])
    }

    @Test("viet + e + j → việt (D20)")
    func vietEJ() {
        var s = Session("viet")
        s.type("ej")
        #expect(s.doc.text == "việt")
        #expect(s.kinds == [.seed, .replace])
        #expect(s.overCalls == 0)
        // Only the first key reads; the second is a normal in-word replacement.
        #expect(s.reads == 1)
    }

    @Test("cả + r → car; the word then restores and locks as typed (D20 + D26)")
    func doubleUndo() {
        var s = Session("cả")
        s.type("r")
        #expect(s.doc.text == "car")
        s.type("s ")
        #expect(s.doc.text == "cars ")
    }

    @Test("the ⌫ that deletes the double key's letter goes to the app with no call (N3); the next key marks again (D26)",
          arguments: [
            ("carr", "car", "ca", "r", "cả"), ("aaa", "aa", "a", "a", "â"), ("ddd", "dd", "d", "d", "đ"),
            ("nhaamff", "nhâmf", "nhâm", "f", "nhầm"), ("bass", "bas", "ba", "f", "bà"),
            ("tooiss", "tôis", "tôi", "f", "tồi"), ("tesst⌫", "tes", "te", "s", "té"),
          ])
    func backspaceReleasesDoubleLock(_ typed: String, _ locked: String, _ afterBackspace: String,
                                     _ key: String, _ expected: String) {
        for var s in Self.sessions() {
            s.type(typed)
            #expect(s.doc.text == locked)
            let before = s.doc.calls.count
            s.type("⌫")
            #expect(s.doc.text == afterBackspace)
            #expect(s.consumed.last == false)
            #expect(s.kinds.last == .pass)
            #expect(s.doc.calls.count == before, "the releasing ⌫ made a call: \(Array(s.doc.calls[before...]))")
            let beforeKey = s.doc.calls.count
            s.type(key)
            #expect(s.doc.text == expected)
            #expect(s.kinds.last == .replace)
            // An ordinary in-word replacement: one selectedRange, one insertText.
            #expect(s.doc.calls.count == beforeKey + 2)
            #expect(s.overCalls == 0)
        }
    }

    @Test("while the double key's letter is shown, ⌫ keeps the lock — tesst⌫s → tess (D26)")
    func backspaceKeepsDoubleLock() {
        for var s in Self.sessions() {
            s.type("tesst⌫s ")
            #expect(s.doc.text == "tess ")
            #expect(s.overCalls == 0)
        }
    }

    @Test("cả + r → car, ⌫ → ca, r → cả (D20 + D26 + D32)")
    func seededDoubleThenBackspace() {
        var s = Session("cả")
        s.type("r⌫r ")
        #expect(s.doc.text == "cả ")
        #expect(s.overCalls == 0)
    }

    @Test("hoc + f → hòc, the word end restores hocf (D20 + D30/D31)")
    func hocF() {
        var s = Session("hoc")
        s.type("f")
        #expect(s.doc.text == "hòc")
        s.type(" ")
        #expect(s.doc.text == "hocf ")
    }

    @Test("hoc, Space, ⌫, j → học (D20)")
    func k7() {
        var s = Session()
        s.type("hoc ⌫j")
        #expect(s.doc.text == "học")
        #expect(s.kinds.last == .seed)
        s.type(" ")
        #expect(s.doc.text == "học ")
        #expect(s.overCalls == 0)
    }

    @Test("the word is read only up to the cursor, with text before it (D20)")
    func wordAfterText() {
        var s = Session("xin chao")
        s.type("f")
        #expect(s.doc.text == "xin chào")
        #expect(s.doc.calls.contains(.read(NSRange(location: 0, length: 8))))
    }

    @Test("VNI digits are mark keys (D20, D36)")
    func vni() {
        var settings = DauSettings.defaults
        settings.typingMethod = .vni
        var s = Session("Viet", settings: settings)
        s.type("65")
        #expect(s.doc.text == "Việt")
    }

    @Test("decomposed (NFD) text is replaced over its decomposed length (D20)")
    func decomposed() {
        var s = Session("vie\u{0302}t")
        s.type("j")
        #expect(s.doc.text.unicodeScalars.map(\.value) == "việt".unicodeScalars.map(\.value))
    }

    // MARK: D20, when not to read (N3)

    @Test("with adding marks off: no read, the key starts a new word (D20)")
    func off() {
        var settings = DauSettings.defaults
        settings.addMarksToTypedWords = false
        var s = Session("hoc", settings: settings)
        s.type("j")
        #expect(s.doc.text == "hocj")
        #expect(s.doc.calls == [.insert("j", nil)])
    }

    @Test("adding marks to typed words is on by default (D15)")
    func defaultOn() {
        #expect(DauSettings.defaults.addMarksToTypedWords)
        #expect(InPlaceComposer().addMarksEnabled)
    }

    @Test("a plain letter reads too and joins a valid prefix; no read inside a word (D20)")
    func letterReadsOnce() {
        var s = Session("ho")
        s.type("c")      // not a mark key: reads "ho", "hoc" is a valid prefix (D20, plain letter)
        #expect(s.reads == 1)
        #expect(s.kinds == [.seedPass])
        s.type("j")      // inside the word "hoc" (engine tracks it): normal key
        #expect(s.doc.text == "học")
        #expect(s.reads == 1)
        #expect(s.overCalls == 0)
    }

    @Test("no read after a word-ending key typed here; read again after a reset")
    func knownBoundary() {
        var s = Session()
        s.type("hoc ")
        s.type("a")      // after Space typed here: known, no read
        #expect(s.reads == 0)
        s.type("←")
        s.type("f")      // after an arrow: unknown, read the word before the cursor ("a") → seeded
        #expect(s.reads == 1)
        #expect(s.doc.text == "hoc à")
    }

    @Test("a read that finds no word is not repeated for the next key")
    func noWordFound() {
        var s = Session("xin, ")
        s.type("a")
        #expect(s.kinds == [.seedNone])
        #expect(s.reads == 1)
        s.type("s")
        #expect(s.doc.text == "xin, á")
        #expect(s.reads == 1)
    }

    @Test("start of the document: one selectedRange, no read")
    func startOfDocument() {
        var s = Session()
        s.type("a")
        #expect(s.doc.calls == [.selectedRange, .insert("a", nil)])
        #expect(s.kinds == [.seedNone])
    }

    @Test("a word longer than the read is not Vietnamese: the key and the rest go in as typed (D20 b)")
    func longWord() {
        var s = Session("abcdefghijklmnopqrstu")
        s.type("s")
        #expect(s.doc.text == "abcdefghijklmnopqrstus")
        #expect(s.kinds == [.seedPass])
        s.type("as ")
        #expect(s.doc.text == "abcdefghijklmnopqrstusas ")
        #expect(s.reads == 1)
        #expect(s.overCalls == 0)
    }

    @Test("a selection: no read, the key goes to the app, which replaces it (N3)")
    func selection() {
        var s = Session("hoc")
        s.doc.selectionLength = 3
        s.type("j")
        #expect(s.doc.calls == [.selectedRange])
        #expect(s.kinds == [.overtype])
        #expect(s.doc.text == "j")
    }

    // MARK: D18, odd clients

    @Test("no document access → no read; after two such keys in a row, no read again until activation (D18, D20)")
    func noAccess() {
        var s = Session("hoc")
        s.doc.noAccess = true
        s.type("j")
        #expect(s.doc.text == "hocj")
        // Each key is typed at the caret (N3); only the reads stop.
        #expect(s.doc.calls == [.selectedRange, .insert("j", nil)])
        s.type("←s")
        #expect(s.doc.calls == [.selectedRange, .insert("j", nil), .selectedRange, .insert("s", nil)])
        s.type("←s")
        #expect(s.doc.calls.filter { $0 == .selectedRange }.count == 2)
        s.composer.activate()
        s.type("←s")
        #expect(s.doc.calls.filter { $0 == .selectedRange }.count == 3)
    }

    @Test("nil text → no seed, key typed as it is; after two in a row, no read again until activation (D18, D20)")
    func nilText() {
        var s = Session("hoc")
        s.doc.noText = true
        s.type("j")
        #expect(s.doc.text == "hocj")
        s.type("←s")
        #expect(s.reads == 2)
        s.type("←s")
        #expect(s.reads == 2)
    }

    @Test("a read that gives text starts the count over — fail, text, fail still reads (D20)")
    func failedReadsStartOver() {
        var s = Session("hoc")
        s.doc.noText = true
        s.type("j")  // fails (1)
        s.doc.noText = false
        s.type("⌫←f")  // the read gives text: the count starts over
        #expect(s.doc.text == "hòc")
        s.doc.noText = true
        s.type("←z")  // fails (1 again): "hòcz"
        s.doc.noText = false
        s.type("⌫←z")  // still reads
        #expect(s.doc.text == "hoc")
        #expect(s.reads == 4)
    }

    @Test("text of the wrong length, or not letters, is not seeded (D18)")
    func oddText() {
        var s = Session("hoc")
        s.doc.oddText = "ho"
        s.type("j")
        #expect(s.doc.text == "hocj")
        var t = Session("hoc")
        t.doc.oddText = "h\u{1F600}"   // a surrogate pair: 3 UTF-16 units, not letters
        t.type("j")
        #expect(t.doc.text == "hocj")
    }

    // MARK: Backspace (D32) in apps that delete even a consumed ⌫ (docs/internal/history/CompatibilityFixed.md)

    /// Both kinds of app: one that honours a consumed key (AppKit, WebKit, Firefox) and
    /// one that runs its own Delete anyway (Chromium, Electron).
    private static func sessions(_ text: String = "") -> [Session] {
        var honours = Session(text)
        honours.interval = 0.12
        var chromium = Session(text)
        chromium.interval = 0.12
        chromium.doc.deletesConsumedBackspace = true
        return [honours, chromium]
    }

    @Test("hoaf ⌫ → hò in both kinds of app; the ⌫ is left to the app, same calls (N3)")
    func backspaceTone() {
        for var s in Self.sessions() {
            s.type("hoaf")
            let before = s.doc.calls.count
            s.type("⌫")
            #expect(s.doc.text == "hò")
            #expect(s.consumed.last == false)
            #expect(s.kinds.last == .replace)
            // The replacement keeps the last character for the app's own Delete.
            #expect(Array(s.doc.calls[before...]) == [.selectedRange, .insert("òà", NSRange(location: 1, length: 2))])
            s.type(" ")
            #expect(s.doc.text == "hò ")
            #expect(s.overCalls == 0)
        }
    }

    @Test("model of FakeDocument.deletesConsumedBackspace: after a consumed ⌫ the app still deletes one letter")
    func fakeDeletesConsumedBackspace() {
        // Checks the fake, not the composer: replace "oà" with "ò" and consume the key, as
        // 0ac50c3 did. The fake still deletes, giving the "h" measured in Chrome, Edge and
        // VS Code.
        let doc = FakeDocument("hoà")
        doc.deletesConsumedBackspace = true
        doc.insertText("ò", replacementRange: NSRange(location: 1, length: 2))
        doc.defaultAction(.backspace)
        #expect(doc.text == "h")
    }

    @Test("longer words: D32 with ⌫ that passes, ⌫ that re-places the tone, keys after it",
          arguments: [
            ("hoaf⌫ ", "hò "), ("hoaf⌫a ", "hoà "), ("vieetj⌫⌫ ", "vị "),
            ("vieetj⌫s ", "việs "), ("tieengs⌫⌫ ", "tiế "), ("thuyr⌫ ", "thủ "),
            ("hoaf⌫⌫⌫ ", " "),
          ])
    func backspaceWords(_ keys: String, _ expected: String) {
        var engineOnly = VietEngine()
        var shown = ""
        for c in keys.unicodeScalars {
            let action = c == "⌫" ? engineOnly.backspace() : engineOnly.handle(c)
            switch action {
            case .passThrough:
                if c == "⌫" { if !shown.isEmpty { shown.unicodeScalars.removeLast() } } else { shown.unicodeScalars.append(c) }
            case .replace(let n, let insert):
                shown.unicodeScalars.removeLast(n)
                shown += insert.description
            }
        }
        // The engine's own answer (DauEngine tests check it against Decisions.md).
        #expect(shown == expected)
        for var s in Self.sessions() {
            s.type(keys)
            #expect(s.doc.text == expected, "deletesConsumedBackspace=\(s.doc.deletesConsumedBackspace)")
            #expect(s.overCalls == 0)
            #expect(!s.kinds.contains(.mismatch))
        }
    }

    @Test("text after the cursor is kept")
    func backspaceBeforeText() {
        for var s in Self.sessions(" xyz") {
            s.doc.cursor = 0
            s.type("hoaf⌫ ")
            #expect(s.doc.text == "hò  xyz")
        }
    }

    @Test("a word read by D20 (decomposed in the app), then ⌫ that re-places the tone")
    func backspaceAfterSeed() {
        for var s in Self.sessions("xin cha\u{0300}o") {
            s.type("←")
            s.type("s")   // D20 reads "chào" (NFD) → "cháo", rewritten precomposed
            #expect(s.kinds.last == .seed)
            #expect(s.doc.text == "xin cháo")
            s.type("⌫ ")  // "chá" is not a syllable: D4 restores what was shown after ⌫
            #expect(s.doc.text == "xin chá ")
            #expect(s.kinds.contains(.mismatch) == false)
        }
        for var s in Self.sessions("hoa") {
            s.type("f⌫")  // D20 → "hoà", ⌫ → "hò"
            #expect(s.kinds == [.seed, .replace])
            #expect(s.doc.text == "hò")
        }
    }

    @Test("stale snapshot right after a ⌫ the app deleted: the next ⌫ waits until the app has it (N3), same text as on time")
    func backspaceStale() {
        for var s in Self.sessions() {
            s.type("vieetj")
            #expect(s.doc.text == "việt")
            // The app answers from a snapshot 25 ms old; the next two ⌫ come 10 ms apart.
            s.doc.lag = 0.025
            s.interval = 0.01
            s.type("⌫⌫")
            // The second ⌫ sees the cursor before the first deletion: it asks again until
            // the answer has it (15 ms more of the snapshot), then D32 replaces as on time.
            #expect(s.kinds.suffix(2) == [.pass, .replace])
            #expect(s.waits.last??.applied == true)
            #expect(s.waits.last??.asks == 8)
            #expect(s.doc.text == "vị")
            #expect(s.overCalls == 0)
        }
    }

    /// N3 "Ngoại lệ sau ⌫ chưa áp", the limit runs out: the key goes on as it did without
    /// the wait. Here the text read with the deletion is the engine's word, so the app is
    /// only late (keys in a burst): D32 replaces at the followed position.
    @Test("stale snapshot right after a ⌫, older than the wait limit: as without the wait (late answer)")
    func backspaceStaleTimeout() {
        for var s in Self.sessions() {
            s.type("vieetj")
            s.doc.lag = 1.0
            s.interval = 0.01
            s.type("⌫⌫")
            #expect(s.kinds.suffix(2) == [.pass, .late])
            #expect(s.waits.last??.applied == false)
            #expect((s.waits.last??.waited ?? 0) >= InPlaceComposer.backspaceWaitLimit)
            #expect((s.waits.last??.waited ?? 1) < InPlaceComposer.backspaceWaitLimit + InPlaceComposer.backspaceWaitStep * 1.5)
            #expect(s.doc.text == "vị")
            #expect(s.overCalls == 0)
        }
    }

    @Test("an app on time: no key waits, whatever the pace; a character right after ⌫ asks one selectedRange (N3)")
    func noWaitOnTime() {
        let keys = "Hoc ⌫j tieesng Anh khoong⌫g khos, hoaf⌫ ⌫⌫ "
        for interval in [0.005, 0.03, 0.12, 0.5] {
            for var s in Self.sessions() {
                s.interval = interval
                s.type(keys)
                #expect(s.waits.allSatisfy { $0 == nil })
                #expect(s.overCalls == 0)
                // A character key right after a ⌫ asks once (to see the ⌫ applied) when it
                // comes within the wait limit, the reads of its path included; later, as any
                // character typed at the caret, not at all ("g" of khoong⌫g).
                let scalars = Array(keys.unicodeScalars)
                for index in 1..<scalars.count where scalars[index - 1] == "⌫" && scalars[index] != "⌫" {
                    #expect(s.selectionCounts[index] <= 1, "key \(index), \(interval) s")
                }
                let afterDelete = scalars.indices.first { $0 > 0 && scalars[$0 - 1] == "⌫" && scalars[$0] == "g" }!
                #expect(s.selectionCounts[afterDelete] == (interval < InPlaceComposer.backspaceWaitWindow ? 1 : 0))
            }
        }
    }

    // MARK: Asynchronous apps: stale snapshot

    @Test("stale snapshot (keys faster than the app): D20 reads, no damage")
    func staleFast() {
        var s = Session()
        s.doc.lag = 0.05
        s.interval = 0.01
        s.type("hoc ⌫j")
        // Keys 10 ms apart: D20 does not wait (D20, "Phạm vi"); the answer goes through
        // the late-answer proof.
        #expect(s.doc.text == "học")
        #expect(s.reads <= 1)
        #expect(s.overCalls == 0)
    }

    @Test("stale text with a fresh selection (Safari): no damage when keys are fast")
    func staleTextFast() {
        // "tôi" was produced by a replacement just before: the text read is still "to"
        // while the cursor is already after "tôi". D20 reads, cannot trust that text and
        // leaves the word as it is.
        var s = Session()
        s.doc.lag = 0.05
        s.doc.staleText = true
        s.interval = 0.02
        s.type("tooi ⌫s")
        #expect(s.doc.text == "tôis")
        #expect(s.reads == 1)
        #expect(s.overCalls == 0)
    }

    @Test("same keys once the app has settled: D20 applies")
    func settled() {
        var s = Session()
        s.doc.lag = 0.05
        s.doc.staleText = true
        s.interval = 0.1
        s.type("tooi ⌫s")
        #expect(s.doc.text == "tối")
        #expect(s.reads == 1)
    }

    @Test("settle interval: above the 10–20 ms lag of asynchronous apps, below a person going back to a word")
    func settleInterval() {
        #expect(InPlaceComposer.settleInterval >= 0.05)
        #expect(InPlaceComposer.settleInterval <= 0.15)
    }

    // MARK: Mark keys

    @Test("mark keys per typing method")
    func markKeys() {
        for c in "sfrxjzaeowdSFRXJZAEOWD".unicodeScalars {
            #expect(InPlaceComposer.isMarkKey(c, method: .telex))
            #expect(InPlaceComposer.isMarkKey(c, method: .simpleTelex))
            #expect(!InPlaceComposer.isMarkKey(c, method: .vni))
        }
        for c in "bcghklmnpqtuvy1".unicodeScalars {
            #expect(!InPlaceComposer.isMarkKey(c, method: .telex))
        }
        for c in "0123456789".unicodeScalars {
            #expect(InPlaceComposer.isMarkKey(c, method: .vni))
        }
        #expect(!InPlaceComposer.isMarkKey("ă", method: .telex))
    }

    @Test("trailing word: letters, combining marks and digits before the cursor")
    func trailingWord() {
        #expect(InPlaceComposer.trailingWord("xin chào") == Array("chào".unicodeScalars))
        #expect(InPlaceComposer.trailingWord("a, ") == [])
        #expect(InPlaceComposer.trailingWord("vie\u{0302}t") == Array("vie\u{0302}t".unicodeScalars))
        #expect(InPlaceComposer.trailingWord("") == [])
    }
}

/// D20, "Chữ cái gõ sát chữ có sẵn": the first plain letter after a
/// reset also reads the word before the cursor, and joins it only while the word with
/// that letter is still a valid prefix (D30); otherwise the letter starts a new word.
/// `⟦x⟧` in the names is the text before the cursor after a click.
@Suite("InPlaceComposer: plain letter next to existing text (D20)")
struct InPlaceComposerLetterTests {
    private static func telex(_ text: String) -> Session { Session(text) }

    @Test("joins when the word stays a valid prefix", arguments: [
        ("q", "uer ", "quẻ "),
        ("q", "uas ", "quá "),
        ("g", "ias ", "giá "),
        ("ngh", "ieengx ", "nghiễng "),
        ("tiê", "ngs ", "tiếng "),
        ("ba", "nj ", "bạn "),
        ("Ng", "uyeenx ", "Nguyễn "),
    ])
    func joins(_ before: String, _ keys: String, _ expected: String) {
        var s = Self.telex(before)
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.reads == 1)
        #expect(s.kinds.first == .seedPass || s.kinds.first == .seed)
        #expect(s.overCalls == 0)
    }

    @Test("starts a new word when the joined word is not a valid prefix", arguments: [
        ("tôi", "laf ", "tôilà "),
        ("sắc", "mauf ", "sắcmàu "),
        ("Xin chào", "banj ", "Xin chàobạn "),
    ])
    func newWord(_ before: String, _ keys: String, _ expected: String) {
        var s = Self.telex(before)
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.reads == 1)
        #expect(s.kinds.first == .seedNone)
        #expect(s.overCalls == 0)
    }

    @Test("a letter that does not join makes nothing beyond the read but typing it at the caret")
    func rejectedLetterCalls() {
        var s = Self.telex("tôi")
        s.type("l")
        #expect(s.doc.calls == [.selectedRange, .read(NSRange(location: 0, length: 3)), .insert("l", nil)])
        #expect(s.consumed == [true])
        #expect(s.doc.text == "tôil")
        // The new word is tracked from the letter alone: the next mark key does not read.
        s.type("af")
        #expect(s.doc.text == "tôilà")
        #expect(s.reads == 1)
    }

    @Test("VNI: ⟦q⟧ue3 → quẻ")
    func vni() {
        var settings = DauSettings.defaults
        settings.typingMethod = .vni
        var s = Session("q", settings: settings)
        s.type("ue3 ")
        #expect(s.doc.text == "quẻ ")
        #expect(s.reads == 1)
    }

    @Test("after ⌫ over a Space: ba␣⌫nj → bạn, ddi␣⌫hocj → đihọc")
    func afterBackspace() {
        var s = Session()
        s.type("ba ⌫nj ")
        #expect(s.doc.text == "bạn ")
        var t = Session()
        t.type("ddi ⌫hocj ")
        #expect(t.doc.text == "đihọc ")
        #expect(s.overCalls == 0 && t.overCalls == 0)
    }

    @Test("known limit (D20): a new word glued to a Vietnamese word joins while a prefix is valid",
          arguments: [
              ("#hà", "nooij ", "#hànooij "),
              ("ba", "nawm ", "banawm "),
              ("HÀ", "NOOIJ ", "HÀNOOIJ "),
          ])
    func knownLimit(_ before: String, _ keys: String, _ expected: String) {
        var s = Self.telex(before)
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.kinds.first == .seedPass || s.kinds.first == .seed)
        // One D20 read, and at most one D11 check once the joined word stops being a prefix.
        #expect(s.reads <= 2)
        #expect(s.overCalls == 0)
    }

    @Test("duow␣⌫c shows dươc mid-word, the word end restores duơc (D31)")
    func duowc() {
        var s = Session()
        s.type("duow ⌫c")
        #expect(s.doc.text == "dươc")
        s.type(" ")
        #expect(s.doc.text == "duơc ")
    }

    @Test("a sentence with no reset reads at most once, at the first key")
    func sentence() {
        var s = Session("Xin chào ")
        s.type("tooi laf sinh vieen ")
        #expect(s.doc.text == "Xin chào tôi là sinh viên ")
        #expect(s.reads == 1)
        #expect(s.doc.calls.first == .selectedRange)
        var empty = Session()
        empty.type("tooi laf sinh vieen ")
        #expect(empty.reads == 0)   // start of the document: selectedRange only
        #expect(empty.doc.text == "tôi là sinh viên ")
    }

    @Test("reads at the first letter after an arrow, once, not mid-word")
    func readsAfterReset() {
        var s = Session()
        s.type("xin")           // start of the document: selectedRange only, no text to read
        #expect(s.reads == 0)
        s.type("←")
        let before = s.doc.calls.count
        s.type("b")             // unknown again: reads "xin", "xinb" is not a prefix
        #expect(s.reads == 1)
        s.type("cn")            // mid-word: no more reads
        #expect(s.reads == 1)
        // selectedRange + read of that key only, then each letter typed at the caret (N3).
        #expect(s.doc.calls.count == before + 2 + 3)
        #expect(s.doc.calls.filter { $0 == .selectedRange }.count == 2)
        #expect(s.doc.text == "xinbcn")
    }

    @Test("no read after a known no-word (Space typed here)")
    func noReadAfterSpace() {
        var s = Session()
        s.type("hoc ")
        let before = s.doc.calls.count
        s.type("q")
        #expect(Array(s.doc.calls[before...]) == [.insert("q", nil)])
    }

    @Test("with adding marks off: a letter reads nothing (D20)")
    func off() {
        var settings = DauSettings.defaults
        settings.addMarksToTypedWords = false
        var s = Session("q", settings: settings)
        s.type("uer ")
        #expect(s.reads == 0)
        #expect(s.kinds.first == .pass)
        #expect(s.doc.text == "quer ")
    }

    @Test("keys under 50 ms apart: a letter still reads (D20 does not wait)")
    func burstReads() {
        var s = Session("q")
        s.interval = 0.01
        s.composer.noteEvent(at: 0.0)
        s.type("uer")
        #expect(s.reads == 1)
        #expect(s.doc.text == "quẻ")
        #expect(s.overCalls == 0)
    }

    /// Cases B33 and C12 of docs/internal/research/EditingTypedText.md, and the sentence of the
    /// real-app check of D20 at 5 and 30 ms.
    @Test("keys 30 ms apart: a mark after ⌫ over Space or after an arrow applies (D20 does not wait)",
          arguments: [("ban ⌫f ", "bàn "), ("tooi←s", "tối"),
                       ("Hoc ⌫j tieesng Vieejt cungf ban ⌫j thaajt vui ", "Học tiếng Việt cùng bạn thật vui ")])
    func burstMarkAfterReset(_ keys: String, _ expected: String) {
        var s = Session()
        s.interval = 0.03
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.overCalls == 0)
    }

    @Test("Return or Tab, then a word: the read finds no word, nothing is joined", arguments: ["\n", "\t"])
    func afterEndWord(_ key: String) {
        var s = Session()
        s.doc.endWordText = key
        s.type("ba⏎")
        s.type("nj ")
        #expect(s.doc.text == "ba" + key + "nj ")
        #expect(s.reads == 1)
        #expect(s.kinds[3] == .seedNone)
    }

    @Test("a selection: no seed, the letter goes to the app, which replaces it (N3)")
    func selection() {
        var s = Session("q")
        s.doc.selectionLength = 1
        s.type("u")
        #expect(s.doc.calls == [.selectedRange])
        #expect(s.kinds == [.overtype])
        #expect(s.doc.text == "u")
    }

    @Test("no document access → no read; two keys in a row without it, then no read until activation (D18, D20)")
    func noAccess() {
        var s = Session("q")
        s.doc.noAccess = true
        s.type("u←e←a")
        #expect(s.reads == 0)
        #expect(s.doc.calls.filter { $0 == .selectedRange }.count == 2)
    }

    @Test("a word that fills the read is not Vietnamese: the letters belong to it (D20 b)")
    func longWord() {
        var s = Session("abcdefghijklmnopq")
        s.type("u")
        #expect(s.doc.text == "abcdefghijklmnopqu")
        #expect(s.kinds == [.seedPass])
        s.type("as ")
        #expect(s.doc.text == "abcdefghijklmnopquas ")
        #expect(s.reads == 1)
    }

    @Test("a seeded 7-letter word plus a letter is past the longest syllable (D33): new word")
    func overflow() {
        var s = Session("nghiêng")
        s.type("bans ")
        #expect(s.doc.text == "nghiêngbán ")
        #expect(s.kinds.first == .seedNone)
    }

    #if DEBUG
    @Test("trace: trigger, seeded, and whether the seed changes the word shown")
    func trace() {
        // q + u: the key itself looks the same, the next keys show the difference.
        var s = Session("q")
        s.type("uer")
        #expect(s.doc.text == "quẻ")
        #expect(s.diffs == [false, false, true])
        #expect(s.traces.first == InPlaceComposer.TypedWordRead(trigger: .letter, seeded: true))
        #expect(s.traces.dropFirst().allSatisfy { $0 == nil })

        // tôi + l: read, not joined: not seeded, no diff.
        var l = Session("tôi")
        l.type("la")
        #expect(l.traces == [InPlaceComposer.TypedWordRead(trigger: .letter, seeded: false), nil])
        #expect(l.diffs == [nil, nil])

        // hoc + j: the seed is what makes "học" instead of "hocj".
        var h = Session("hoc")
        h.type("j")
        #expect(h.doc.text == "học")
        #expect(h.diffs == [true])

        // A read that finds no word is not seeded and has no diff; the next key has no trace.
        var n = Session("xin, ")
        n.type("as")
        #expect(n.traces == [InPlaceComposer.TypedWordRead(trigger: .mark, seeded: false), nil])
        #expect(n.diffs == [nil, nil])
    }
    #endif
}

/// The three exceptions of D20, on the first key after a reset. Every
/// decision uses the text the read already returned: no client call beyond the read (N3).
/// `⟦x⟧` in the names is the text before the cursor after a click.
@Suite("InPlaceComposer: the three exceptions of D20")
struct InPlaceComposerExceptionTests {
    private static func telex(_ text: String, autoRestore: Bool = true) -> Session {
        var settings = DauSettings.defaults
        settings.autoRestore = autoRestore
        return Session(text, settings: settings)
    }

    /// `insertText` calls with a replacement range (text rewritten, not typed at the caret).
    private static func rewrites(_ s: Session) -> Int {
        s.doc.calls.filter { if case .insert(_, let range) = $0 { range != nil } else { false } }.count
    }

    // MARK: (a) upper case after lower case

    @Test("(a) an upper-case letter after a lower-case one starts a new word", arguments: [
        ("#Hà", "Nooij ", "#HàNội "),
        ("Hà", "Nooij ", "HàNội "),
        ("#Đà", "Nawngx ", "#ĐàNẵng "),
        ("Hà", "Oi ", "HàOi "),             // O only adds a letter: new word "Oi"
    ])
    func upperAfterLower(_ before: String, _ keys: String, _ expected: String) {
        var s = Self.telex(before)
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.kinds.first == .seedNone)
        #expect(s.reads == 1)
        #expect(s.overCalls == 0)
    }

    @Test("(a) not for a mark key that places a tone or transform: ⟦hoc⟧J → học")
    func upperMarkKeyApplies() {
        var s = Self.telex("hoc")
        s.type("J ")
        #expect(s.doc.text == "học ")
        #expect(s.kinds.first == .seed)
        var t = Self.telex("hoc")
        t.type("j ")
        #expect(t.doc.text == "học ")
        #expect(s.overCalls == 0 && t.overCalls == 0)
    }

    @Test("(a) decomposed (NFD) text: the last character, not its mark, is lower case")
    func upperAfterDecomposed() {
        var s = Self.telex("Ha\u{0300}")
        s.type("Nooij ")
        #expect(s.doc.text == "Ha\u{0300}Nội ")
    }

    @Test("(a) upper after upper, lower after upper: still joins", arguments: [
        ("VI", "EEJT ", "VIỆT "),
        ("V", "ieejt ", "Việt "),
        ("NG", "UOWIF ", "NGƯỜI "),
    ])
    func sameCaseJoins(_ before: String, _ keys: String, _ expected: String) {
        var s = Self.telex(before)
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.kinds.first == .seed || s.kinds.first == .seedPass)
        #expect(s.overCalls == 0)
    }

    @Test("(a) VNI: ⟦Hà⟧No6i5 → HàNội")
    func upperAfterLowerVNI() {
        var settings = DauSettings.defaults
        settings.typingMethod = .vni
        var s = Session("Hà", settings: settings)
        s.type("No6i5 ")
        #expect(s.doc.text == "HàNội ")
        #expect(s.reads == 1)
    }

    // MARK: (b) a foreign word before the cursor

    @Test("(b) a word that is not Vietnamese takes the letters unchanged until it ends", arguments: [
        ("foo", "bar ", "foobar "),
        ("keyboard", "bar ", "keyboardbar "),
        ("iPhone", "mowis ", "iPhonemowis "),
        ("hello", "banj ", "hellobanj "),
        ("car", "s ", "cars "),
        ("keyboard", "sas ", "keyboardsas "),
        // (b) wins over (a): camelCase after a foreign word, short or long.
        ("foo", "Bar ", "fooBar "),
        ("keyboard", "Bar ", "keyboardBar "),
        ("abcdefghijklmnopq", "Bar ", "abcdefghijklmnopqBar "),
    ])
    func foreignWord(_ before: String, _ keys: String, _ expected: String) {
        var s = Self.telex(before)
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.kinds.first == .seedPass)
        #expect(Self.rewrites(s) == 0)      // every key typed at the caret as it is (N3)
        #expect(s.reads == 1)               // no D11 re-read of a word just read
        #expect(s.overCalls == 0)
    }

    @Test("(b) also with auto restore off; the next word is Vietnamese again")
    func foreignWordThenVietnamese() {
        var s = Self.telex("foo", autoRestore: false)
        s.type("bar ")
        #expect(s.doc.text == "foobar ")
        var t = Self.telex("keyboard")
        t.type("bar vieetj ")
        #expect(t.doc.text == "keyboardbar việt ")
        var u = Self.telex("foo")
        u.type("bar tooi ")
        #expect(u.doc.text == "foobar tôi ")
    }

    @Test("(b) ⌫ over a long foreign word and its letters ends the pass-through (D33)")
    func foreignWordDeleted() {
        var s = Self.telex("keyboard")
        s.type("b⌫⌫⌫⌫⌫⌫⌫⌫⌫")
        #expect(s.doc.text == "")
        s.type("vieetj ")
        #expect(s.doc.text == "việt ")
    }

    @Test("(b) a word with digits is not taken for a foreign word: the key starts a new word")
    func wordWithDigits() {
        var s = Self.telex("abc12345")
        s.type("vieetj ")
        #expect(s.doc.text == "abc12345việt ")
    }

    // MARK: (c) a mark key that is not applied to a Vietnamese word

    @Test("(c) a mark key that does not apply starts a new word", arguments: [
        ("anh", "emx ", "anhẽm "),
        ("anh", "ems ", "anhém "),
        ("tôi", "ddi ", "tôiđi "),
        ("Hà", "ddi ", "Hàđi "),
        ("tôi", "awn ", "tôiăn "),
        ("ba", "ef ", "baè "),
    ])
    func markStartsWord(_ before: String, _ keys: String, _ expected: String) {
        var s = Self.telex(before)
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.kinds.first == .seedNone)
        #expect(s.reads == 1)
        #expect(s.overCalls == 0)
    }

    @Test("(c) unchanged: a double key is applied, and keys that apply or keep a prefix", arguments: [
        ("cả", "r", "car"),
        ("ca", "rr ", "car "),
        ("hoc", "f", "hòc"),
        ("hoc", "f ", "hocf "),
        ("viet", "j ", "vietj "),
        ("viet", "ej ", "việt "),
    ])
    func markUnchanged(_ before: String, _ keys: String, _ expected: String) {
        var s = Self.telex(before)
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.overCalls == 0)
    }
}

extension Session {
    /// A mouse click, as `DauInputController` reports it: reset (D4), then the event time.
    mutating func click() {
        doc.now += interval
        composer.reset(engine: &engine)
        composer.noteEvent(at: doc.now)
    }

    /// The calls the last key made.
    func calls(since count: Int) -> [FakeDocument.Call] { Array(doc.calls[count...]) }
}

/// D20 "Từ hệ thống vừa sửa": macOS autocorrect changes the word Dấu just produced right
/// after the word-ending character (D4 "Giới hạn đã biết"); ⌫ and a mark key then keep the
/// text when it already is what the key makes of Dấu's word. The fake document changes
/// the word after the Space (`FakeDocument.autocorrect`).
@Suite("InPlaceComposer: D20, a word the system just changed")
struct InPlaceComposerSystemFixTests {
    private static func session(_ text: String = "", _ edit: (inout DauSettings) -> Void = { _ in }) -> Session {
        var settings = DauSettings.defaults
        edit(&settings)
        return Session(text, settings: settings)
    }

    @Test("the system's word is kept when it is what the key makes of Dấu's word", arguments: [
        ("Tôi ", "hoc ", "học", "j", "Tôi học"),      // 1
        ("", "chep ", "chép", "s", "chép"),           // 2
        ("", "hoc ", "Học", "j", "Học"),              // 3: ignoring case
        ("", "cat ", "cát", "s", "cát"),              // 9
    ])
    func kept(_ start: String, _ keys: String, _ corrected: String, _ key: String, _ expected: String) {
        var s = Self.session(start)
        s.type(keys)
        s.doc.autocorrect(to: corrected)
        s.type("⌫")
        let before = s.doc.calls.count
        s.type(key)
        #expect(s.doc.text == expected)
        #expect(s.kinds.last == .seedKept)
        #expect(s.consumed.last == true)
        // N3: the D20 read only; nothing sent.
        #expect(s.calls(since: before) == [.selectedRange, .read(NSRange(location: s.doc.cursor - min(s.doc.cursor, 16),
                                                                              length: min(s.doc.cursor, 16)))])
        #expect(s.overCalls == 0)
    }

    @Test("1: the sentence of D20 — Tôi hoc␣⌫j bài → Tôi học bài")
    func sentence() {
        var s = Self.session()
        s.type("Tooi hoc ")
        s.doc.autocorrect(to: "học")
        s.type("⌫j bai ")
        #expect(s.doc.text == "Tôi học bai ")
        s.type("⌫f ")
        #expect(s.doc.text == "Tôi học bài ")
        #expect(s.overCalls == 0)
    }

    @Test("⌫ over the kept word, then a new word — Tôi học ⌫⌫ oaf → Tôi hoà")
    func backspaceAfterKept() {
        var s = Self.session()
        s.type("Tooi hoc ")
        s.doc.autocorrect(to: "học")
        s.type("⌫j⌫⌫")
        #expect(s.doc.text == "Tôi h")
        s.type("oaf ")
        #expect(s.doc.text == "Tôi hoà ")
    }

    @Test("4: another key than the system's is D20 as usual — học ⌫s → hóc")
    func otherKey() {
        var s = Self.session()
        s.type("hoc ")
        s.doc.autocorrect(to: "học")
        s.type("⌫s")
        #expect(s.doc.text == "hóc")
        #expect(s.kinds.last == .seed)
    }

    @Test("5: the user typed the tone, the app changed nothing — học ⌫j → hocj (D26)")
    func ownToneUndone() {
        var s = Self.session()
        s.type("hocj ⌫j")
        #expect(s.doc.text == "hocj")
        #expect(s.kinds.last == .seed)
    }

    @Test("6: a word un-toned by a double key is not kept — carr → car, system cả, ⌫r → car")
    func doubleKeyWord() {
        var s = Self.session()
        s.type("carr ")
        #expect(s.doc.text == "car ")
        #expect(s.composer.produced == nil)
        s.doc.autocorrect(to: "cả")
        s.type("⌫r")
        #expect(s.doc.text == "car")
        #expect(s.kinds.last == .seed)
    }

    @Test("6: ⌫ that deletes the double key's letter ends the exclusion — carr⌫r → cả is remembered")
    func doubleKeyLetterDeleted() {
        var s = Self.session()
        s.type("carr⌫r ")
        #expect(s.doc.text == "cả ")
        #expect(s.composer.produced == InPlaceComposer.ProducedWord(word: Array("cả".unicodeScalars)))
        var t = Self.session()
        t.type("carrs⌫ ")   // "car": the double key's letter is still shown
        #expect(t.doc.text == "car ")
        #expect(t.composer.produced == nil)
    }

    @Test("6: the exclusion decides when the un-toned word is still Vietnamese — xooong → xoong")
    func doubleKeyVietnameseWord() {
        // "xooo" undoes the circumflex (D26: "ooo" → "oo"); "xoong" is a valid syllable,
        // so D20 on it would apply: only the exclusion keeps today's behaviour.
        var s = Self.session()
        s.type("xooong ")
        #expect(s.doc.text == "xoong ")
        #expect(s.composer.produced == nil)
        s.doc.autocorrect(to: "xoòng")
        s.type("⌫f")
        #expect(s.kinds.last == .seed)
        #expect(s.doc.text != "xoòng")
        // Control: without the exclusion the comparison would hold.
        #expect(InPlaceComposer.isSystemFix(Array("xoòng".unicodeScalars), of: Array("xoong".unicodeScalars),
                                            key: "f", options: DauSettings.defaults.engineOptions))
    }

    @Test("a word D4 restored is not remembered — hocf␣ → hocf")
    func restoredWord() {
        var s = Self.session()
        s.type("hocf ")
        #expect(s.doc.text == "hocf ")
        #expect(s.composer.produced == nil)
    }

    @Test("a consonant shortcut (D21) is not a restore — fai␣ → phai, system phải, ⌫r → phải")
    func consonantShortcutWord() {
        var s = Self.session { $0.advanced = .consonantShortcuts }
        s.type("fai ")
        #expect(s.doc.text == "phai ")
        #expect(s.composer.produced?.word == Array("phai".unicodeScalars))
        s.doc.autocorrect(to: "phải")
        s.type("⌫r")
        #expect(s.doc.text == "phải")
        #expect(s.kinds.last == .seedKept)
    }

    @Test("7: the system only capitalised the word — Hoc ⌫j → Học")
    func capitalisedOnly() {
        var s = Self.session()
        s.type("hoc ")
        s.doc.autocorrect(to: "Hoc")
        s.type("⌫j")
        #expect(s.doc.text == "Học")
        #expect(s.kinds.last == .seed)
    }

    @Test("8: a click or an arrow before ⌫ forgets the word — hocj as today", arguments: [true, false])
    func forgottenAfterReset(_ click: Bool) {
        var s = Self.session()
        s.type("hoc ")
        s.doc.autocorrect(to: "học")
        if click { s.click() } else { s.type("←") }
        #expect(s.composer.produced == nil)
        s.type("⌫j")
        #expect(s.doc.text == "hocj")
    }

    @Test("a second ⌫, or any other key, forgets the word")
    func forgottenAfterOtherKeys() {
        var s = Self.session()
        s.type("hoc ")
        #expect(s.composer.produced == ProducedWordTests.word("hoc"))
        s.type("⌫")
        #expect(s.composer.produced?.backspaced == true)
        s.type("⌫")
        #expect(s.composer.produced == nil)

        var t = Self.session()
        t.type("hoc ")
        t.doc.autocorrect(to: "học")
        t.type(" ⌫⌫j")  // a second Space in between: the word is no longer the last key's
        #expect(t.doc.text == "hocj")
    }

    @Test("the kept word goes on as the word shown: học, j → hocj (D26), s → hóc")
    func keysAfterKeeping() {
        var s = Self.session()
        s.type("hoc ")
        s.doc.autocorrect(to: "học")
        s.type("⌫jj")
        #expect(s.doc.text == "hocj")
        var t = Self.session()
        t.type("hoc ")
        t.doc.autocorrect(to: "học")
        t.type("⌫js ")
        #expect(t.doc.text == "hóc ")
        #expect(t.overCalls == 0)
    }

    @Test("10: no autocorrect, D20 after ⌫ — hoc␣⌫j → học")
    func noAutocorrect() {
        var s = Self.session()
        s.type("hoc ⌫j")
        #expect(s.doc.text == "học")
        #expect(s.kinds.last == .seed)
    }

    @Test("with adding marks off: nothing read, the key goes on as typed (D20)")
    func addMarksOff() {
        var s = Self.session { $0.addMarksToTypedWords = false }
        s.type("hoc ")
        s.doc.autocorrect(to: "học")
        s.type("⌫j")
        #expect(s.doc.text == "họcj")
        #expect(s.reads == 0)
    }
}

/// A double key seen from the text (D26) must leave the word out of `produced`.
@Suite("InPlaceComposer: a double key seen from the text")
struct ProducedWordTests {
    static func word(_ text: String) -> InPlaceComposer.ProducedWord {
        InPlaceComposer.ProducedWord(word: Array(text.unicodeScalars))
    }

    @Test("undoes a mark and types the key", arguments: [
        ("cả", "car", "r", true), ("ô", "oo", "o", true), ("đ", "dd", "d", true),
        ("ư", "w", "w", true), ("Cả", "CaR", "R", true),
        ("cá", "cà", "f", false),   // tone change
        ("cá", "ca", "z", false),   // z removes the tone, adds nothing
        ("hóa", "hoán", "n", false), // the tone moves, no mark removed
        ("ca", "car", "r", false),  // a letter, nothing removed
    ])
    func undidMark(_ before: String, _ after: String, _ key: String, _ expected: Bool) {
        #expect(InPlaceComposer.undidMark(before: Array(before.unicodeScalars), after: Array(after.unicodeScalars),
                                          key: key.unicodeScalars.first!) == expected)
    }
}

/// A word typed without its tone, Space, ⌫ back over the Space, then the mark key: the
/// mark reaches the word ("học", not "hocj") at any pace and after a read that got
/// nothing. An answer within `LatenessBudget.humanPaceEdits` edits late is in `LateBackspaceMarkTests`.
@Suite("InPlaceComposer: ⌫ over Space, then a mark key")
struct BackspaceThenMarkTests {
    @Test("1: ⌫ then the mark key under 50 ms: the mark applies (D20 does not wait)", arguments: [0.005, 0.03])
    func fastMarkAfterBackspace(_ interval: Double) {
        var s = Session("Tôi ")
        s.interval = interval
        s.type("hoc ⌫j")
        #expect(s.doc.text == "Tôi học")
        #expect(s.overCalls == 0)
    }

    /// One odd answer to a read (no position: NSTextInputClient allows `{NSNotFound, 0}`
    /// when there is no selection; or no text) costs that key only, not every later D20
    /// read until the next activation (D20, "Phạm vi").
    @Test("2: one read that got no position or no text costs only that key (D18, D20)", arguments: [false, true])
    func oneOddAnswer(_ nilText: Bool) {
        var s = Session("Xin chao ")
        if nilText { s.doc.noText = true } else { s.doc.noAccess = true }
        s.type("b")  // the first key of the session reads (D20) and gets nothing
        #expect(!s.composer.readUnavailable)
        s.doc.noText = false
        s.doc.noAccess = false
        s.type("an hoc ⌫j")
        #expect(s.doc.text == "Xin chao ban học")
        #expect(s.overCalls == 0)
    }

    @Test("2: two reads in a row that got nothing stop D20 until activation (N3)")
    func twoOddAnswers() {
        var s = Session("Xin chao ")
        s.doc.noText = true
        s.type("b⌫b")
        #expect(s.composer.readUnavailable)
        s.doc.noText = false
        s.type("an hoc ⌫j")
        #expect(s.doc.text == "Xin chao ban hocj")
        s.composer.activate()
        s.type("⌫j")
        #expect(s.doc.text == "Xin chao ban học")
    }

    /// The Claude app: "khuyến" right, then "cao␣⌫s" gave "caos", ⌫⌫ gave "ca", s gave
    /// "cas". Of the mechanisms here, only an earlier read that got nothing gives all of
    /// it at 150 ms between keys: an answer 3 edits late
    /// (Chrome's cache model) gives "caos" but then "cá"; 4 late also breaks "khuyến";
    /// the 50 ms gap would have to happen twice in a row.
    @Test("2: the reported keys — khuyeens cao␣⌫s after one earlier read that got nothing")
    func reportedKeys() {
        var s = Session("Hello ")
        s.doc.noText = true
        s.type("x⌫")  // some earlier key whose read got no text
        s.doc.noText = false
        s.interval = 0.15
        s.type("khuyeens cao ⌫s")
        #expect(s.doc.text == "Hello khuyến cáo")
        #expect(s.overCalls == 0)
    }
}

/// N3 "Ngoại lệ gõ đè vùng chọn": a key the engine leaves unchanged over a selection the D20
/// ask found goes to the app; the next key waits for it as after a ⌫.
@Suite("InPlaceComposer: a key over a selection (N3)")
struct OvertypeTests {
    private static func selected(_ text: String, interval: TimeInterval = 0.12) -> Session {
        var s = Session(text)
        s.interval = interval
        s.doc.selectionLength = text.utf16.count
        return s
    }

    @Test("the word typed over a selection comes out whole; only the first key goes to the app")
    func wordOverSelection() {
        var s = Self.selected("Tiêu đề")
        s.type("vieetj ")
        #expect(s.doc.text == "việt ")
        #expect(s.kinds.first == .overtype)
        #expect(s.consumed == [false, true, true, true, true, true, true])
        #expect(s.overCalls == 0)
    }

    @Test("the key after the overtype asks one selectedRange; an app on time makes it wait no more")
    func nextKeyAsksOnce() {
        var s = Self.selected("abc")
        s.type("qk")
        #expect(s.doc.text == "qk")
        #expect(s.selectionCounts == [1, 1])
        #expect(s.waits.allSatisfy { $0 == nil })
    }

    @Test("an app that still holds the key: the next key waits until it is applied, then goes on")
    func nextKeyWaitsForApp() {
        var s = Self.selected("abc", interval: 0.01)
        s.doc.lag = 0.02
        s.type("qk")
        #expect((s.waits.last??.asks ?? 0) > 0)
        #expect(s.waits.last??.applied == true)
        #expect(s.doc.text == "qk")
        #expect(s.overCalls == 0)
    }

    @Test("a key later than the wait window asks nothing", arguments: [0.3, 0.5])
    func noAskAfterWindow(interval: TimeInterval) {
        var s = Self.selected("abc", interval: interval)
        s.type("qk")
        #expect(s.doc.text == "qk")
        #expect(s.selectionCounts == [1, 0])
    }

    @Test("the caret is followed from the selection's start, the overtyped key and the word after it")
    func caretFollowed() {
        var s = Self.selected("Tiêu đề")
        s.type("H")
        #expect(s.composer.tracker.followed.caret == 1)
        s.type("ocj ")
        #expect(s.doc.text == "Học ")
        #expect(s.composer.tracker.followed.caret == 4)
        #expect(s.composer.tracker.followed.typedBeforeCaret == Array("Học ".utf16))
    }

    @Test("a click between the overtype and the next key: no wait")
    func clickClearsWait() {
        var s = Self.selected("abc", interval: 0.01)
        s.type("q")
        s.composer.noteEvent(at: s.doc.now + 0.005)
        s.type("k")
        #expect(s.selectionCounts == [1, 0])
    }

    @Test("D20 off: the selection is not asked, so Dấu types the key itself")
    func addMarksOff() {
        var settings = DauSettings.defaults
        settings.addMarksToTypedWords = false
        var s = Session("abc", settings: settings)
        s.doc.selectionLength = 3
        s.type("q")
        #expect(s.doc.calls == [.insert("q", nil)])
        #expect(s.consumed == [true])
    }

    @Test("a key the engine changes over a selection (Telex w → ư) is still sent by Dấu")
    func changedKeyStaysWithDau() {
        var s = Self.selected("abc")
        s.type("w")
        #expect(s.consumed == [true])
        #expect(!s.kinds.contains(.overtype))
        #expect(s.doc.text == "ư")
    }

    @Test("no selection: the key is typed by Dấu as before")
    func noSelection() {
        var s = Session("abc ")
        s.type("q")
        #expect(s.consumed == [true])
        #expect(!s.kinds.contains(.overtype))
    }
}
