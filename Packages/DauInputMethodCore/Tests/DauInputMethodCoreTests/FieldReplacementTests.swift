import Foundation
import DauEngine
import DauShared
@testable import DauInputMethodCore
import Testing

extension InPlaceComposer.Outcome {
    /// `selectedRange` calls a key may make after its first (N3): the asks of a wait for a key
    /// not applied yet, and the probe after a replacement (`FieldReplacement`).
    var allowedExtraAsks: Int { (backspaceWait?.asks ?? 0) + (fieldProbe == nil ? 0 : 1) }
}

/// Records the calls in-place mode makes. Text and caret change at once with each
/// `insertText`; the `selectedRange` asked right after a replacement answers from
/// `afterReplacement`, then `afterReplacementOtherwise` once the list is used up.
private final class ProbedClient: InPlaceClient {
    enum Call: Equatable {
        case selectedRange
        case read
        case insert(String, NSRange?)
    }

    /// An answer to the `selectedRange` right after a replacement.
    enum AfterReplacement {
        /// The replaced range, selected.
        case range
        /// The caret after the new text.
        case caret
        /// The start of the text: neither the range nor the caret after the new text.
        case start
    }

    var afterReplacement: [AfterReplacement] = []
    var afterReplacementOtherwise = AfterReplacement.caret
    private(set) var text = ""
    private(set) var caret = 0
    private(set) var calls: [Call] = []
    private var lastReplacement: NSRange?

    var selections: Int { calls.filter { $0 == .selectedRange }.count }
    var inserts: [Call] { calls.filter { if case .insert = $0 { true } else { false } } }

    func selectedRange() -> NSRange {
        calls.append(.selectedRange)
        defer { lastReplacement = nil }
        if let range = lastReplacement {
            let next = afterReplacement.isEmpty ? afterReplacementOtherwise : afterReplacement.removeFirst()
            switch next {
            case .range: return range
            case .caret: return NSRange(location: caret, length: 0)
            case .start: return NSRange(location: 0, length: 0)
            }
        }
        return NSRange(location: caret, length: 0)
    }

    func text(in range: NSRange) -> String? {
        calls.append(.read)
        let units = Array(text.utf16)
        guard range.location >= 0, range.location + range.length <= units.count else { return nil }
        return String(decoding: units[range.location..<(range.location + range.length)], as: UTF16.self)
    }

    func insertText(_ string: String, replacementRange: NSRange) {
        let atCaret = replacementRange.location == NSNotFound
        let range = atCaret ? NSRange(location: caret, length: 0) : replacementRange
        calls.append(.insert(string, atCaret ? nil : replacementRange))
        let ns = NSMutableString(string: text)
        ns.replaceCharacters(in: range, with: string)
        text = ns as String
        caret = range.location + string.utf16.count
        lastReplacement = atCaret ? nil : replacementRange
    }

    func pause(_ seconds: TimeInterval) { waitClock += seconds }

    /// The app's Delete for a ⌫ the input method left to it.
    func deleteBackward() {
        guard caret > 0 else { return }
        var units = Array(text.utf16)
        let start = caret - 1
        units.removeSubrange(start..<caret)
        text = String(decoding: units, as: UTF16.self)
        caret = start
    }
    private(set) var waitClock: TimeInterval = 0
}

@Suite("InPlaceComposer: fields that select the replacement range, then type (D4, N3)")
struct FieldReplacementTests {
    private struct Session {
        var engine = VietEngine(options: DauSettings.defaults.engineOptions)
        var composer = InPlaceComposer()
        let client = ProbedClient()
        var now: TimeInterval = 0
        var outcomes: [InPlaceComposer.Outcome] = []
        var overCalls = 0

        var last: InPlaceComposer.Outcome { outcomes.last ?? InPlaceComposer.Outcome() }
        var probes: [FieldReplacement.Evidence] { outcomes.compactMap(\.fieldProbe) }

        mutating func key(_ route: KeyRoute) {
            now += 0.2
            let selections = client.selections, inserts = client.inserts.count
            let outcome = composer.handle(route, time: now, engine: &engine, client: client)
            if client.selections - selections > 1 + outcome.allowedExtraAsks || client.inserts.count - inserts > 1 {
                overCalls += 1
            }
            outcomes.append(outcome)
            // The app types what the input method left to it.
            if !outcome.consumed, route == .backspace { client.deleteBackward() }
            if !outcome.consumed, case .character(let c) = route {
                client.insertText(String(Character(c)), replacementRange: NSRange(location: NSNotFound, length: NSNotFound))
            }
        }

        mutating func type(_ keys: String) {
            for scalar in keys.unicodeScalars { key(.character(scalar)) }
        }
    }

    /// Return, Tab and keypad Enter as `KeyRouter` routes them.
    static let endWordKeys: [(keyCode: UInt16, characters: String)] = [(0x24, "\r"), (0x30, "\t"), (0x4C, "\u{03}")]

    @Test("a field that answers the replaced range: Return, Tab or keypad Enter after the first word leaves it as shown and goes to the app",
          arguments: endWordKeys)
    func selectsThenTypes(_ key: (keyCode: UInt16, characters: String)) {
        var s = Session()
        s.client.afterReplacement = [.range]
        s.type("Sunrise")
        #expect(s.composer.field.classification == .selectsThenTypes)
        #expect(s.probes == [.selectionHeld])
        let inserts = s.client.inserts.count
        let route = KeyRouter.route(keyCode: key.keyCode, modifiers: [], characters: key.characters)
        #expect(route == .endWord)
        s.key(route)
        #expect(s.client.inserts.count == inserts)
        #expect(s.last.consumed == false)
        #expect(s.last.restoreSkipped)
        #expect(s.last.fieldLogFields == " probe=- field=sel restore_skipped=1")
        #expect(!s.engine.isComposing)
        #expect(s.client.text == "Sủnise")
        #expect(s.overCalls == 0)
    }

    @Test("a field that answers the replaced range: Return or Tab after a retyped key taken back with ⌫ leaves the word as shown (D20, D4)",
          arguments: endWordKeys)
    func selectsThenTypesTakenBack(_ key: (keyCode: UInt16, characters: String)) {
        var s = Session()
        s.client.afterReplacement = [.range]
        s.type("Sunrise defender ")
        #expect(s.composer.field.classification == .selectsThenTypes)
        for _ in 0..<3 { s.key(.backspace) }
        s.type("e")
        s.key(.backspace)
        let shown = s.client.text
        let inserts = s.client.inserts.count
        s.key(KeyRouter.route(keyCode: key.keyCode, modifiers: [], characters: key.characters))
        #expect(s.client.inserts.count == inserts)
        #expect(s.last.consumed == false)
        #expect(s.last.restoreSkipped)
        #expect(!s.engine.isComposing)
        #expect(s.client.text == shown)
        #expect(s.overCalls == 0)
    }

    @Test("a field that answers the caret after the new text: Return restores the word (D4)", arguments: endWordKeys)
    func appliesAtOnce(_ key: (keyCode: UInt16, characters: String)) {
        var s = Session()
        s.type("Chaof Sunrise")
        #expect(s.composer.field.classification == .appliesAtOnce)
        let inserts = s.client.inserts.count
        s.key(KeyRouter.route(keyCode: key.keyCode, modifiers: [], characters: key.characters))
        guard case .insert(_, let range)? = s.client.inserts.last else {
            Issue.record("no insertText")
            return
        }
        #expect(s.client.inserts.count == inserts + 1)
        #expect((range?.length ?? 0) > 0)
        #expect(s.last.consumed == false)
        #expect(!s.last.restoreSkipped)
        #expect(s.client.text == "Chào Sunrise")
        #expect(s.overCalls == 0)
    }

    @Test("the caret after the new text first: applies at once, a later range answer is never asked, Return restores")
    func appliedThenRange() {
        var s = Session()
        s.client.afterReplacement = [.caret, .range]
        s.type("Chaof Sunrise")
        #expect(s.probes == [.applied])
        #expect(s.composer.field.classification == .appliesAtOnce)
        s.key(.endWord)
        #expect(s.client.text == "Chào Sunrise")
        #expect(!s.last.restoreSkipped)
    }

    @Test("no probe once the field is classified: one selectedRange per replacing key")
    func probesStopWhenClassified() {
        var s = Session()
        s.type("Chaof cacs banj tooi ")
        #expect(s.probes == [.applied])
        let replacing = s.outcomes.filter { $0.kind == .replace }
        #expect(replacing.count == 4)
        #expect(s.client.selections == 1 + replacing.count + 1)  // the D20 read at "C", and the probe
        #expect(s.last.fieldLogFields == " probe=- field=once")
    }

    @Test("answers that tell nothing: probes stop after the limit, the field stays unknown and restores")
    func probesStopAtLimit() {
        var s = Session()
        s.client.afterReplacementOtherwise = .start
        s.type("Chaof cacs banj tooi Sunrise")
        #expect(s.probes == Array(repeating: .other, count: FieldReplacement.probeLimit))
        #expect(s.composer.field.classification == .unknown)
        s.key(.endWord)
        #expect(s.client.text == "Chào các bạn tôi Sunrise")
        #expect(s.last.fieldLogFields == " probe=- field=unk")
    }

    @Test("a new activation forgets the classification and probes again")
    func activationResets() {
        var s = Session()
        s.client.afterReplacement = [.range]
        s.type("Chaof Sunrise")
        s.key(.endWord)
        #expect(s.client.text == "Chào Sủnise")
        s.composer.activate()
        #expect(s.composer.field.classification == .unclassified)
        s.type(" Sunrise")
        #expect(s.probes.last == .applied)
        #expect(s.composer.field.classification == .appliesAtOnce)
        s.key(.endWord)
        #expect(s.client.text == "Chào Sủnise Sunrise")
    }

    @Test("a reset keeps the classification; only activation clears it")
    func resetKeeps() {
        var s = Session()
        s.client.afterReplacement = [.range]
        s.type("Chaof Sunrise")
        s.key(.ignore)
        #expect(s.composer.field.classification == .selectsThenTypes)
    }

    @Test("the replaced range that was already the answer before the replacement is no evidence")
    func rangeAnsweredBefore() {
        var field = FieldReplacement()
        let range = NSRange(location: 4, length: 2)
        #expect(field.note(answer: range, answerBefore: range, replaced: range, insertedLength: 2) == .other)
        #expect(field.classification == .unclassified)
        #expect(field.note(answer: range, answerBefore: NSRange(location: 6, length: 0), replaced: range,
                           insertedLength: 2) == .selectionHeld)
        #expect(field.classification == .selectsThenTypes)
    }
}
