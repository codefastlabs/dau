import DauEngine
import Foundation

/// D4 "Ranh giới từ không tới bộ gõ": an app that runs Return or Tab itself (Zed sends keys
/// that carry a control character to its keymap first) puts whitespace between two keys typed
/// at the caret, so the engine holds one word across it, and over the next one if no key asked in
/// between. A read made for a key, or by `InPlaceComposer.endWordBeforeUnseenEnd`, shows them:
/// each word before whitespace ends as at a word end and the key goes on the letters after the
/// last, in one replacement (N3).
struct UnseenWordEnd {
    /// A key of the current word typed at the caret without a range, with the engine as it
    /// was before the key: where the word may be split.
    struct KeyAtCaret {
        var engineBefore: VietEngine
        var key: Unicode.Scalar
        /// What the key put at the caret.
        var typed: [UInt16]
    }

    /// What reaches the word after the last boundary.
    enum Key: Equatable {
        case character(Unicode.Scalar)
        /// Return or Tab: that word ends too.
        case wordEnd
        /// A key that types nothing and ends no word (an arrow, a shortcut).
        case other
    }

    /// From the first unit that changes through the caret: each word before a boundary as its
    /// end leaves it and the boundary written back unchanged, then the word after the last.
    var range: NSRange
    var text: String
    /// The engine of the word after the last boundary, the key applied.
    @Boxed var engine: VietEngine
    /// What the key did to that word.
    var action: Action
    /// The engine of that word before the key.
    @Boxed var engineBeforeKey: VietEngine
    /// That word as shown, the key applied, when `engine` tracks no letters (D33).
    var passedThrough: [Unicode.Scalar]?

    var changesText: Bool { range.length > 0 || !text.isEmpty }

    /// Keys at the caret kept: a split leaves at most a read's worth of units after it.
    static let keyLimit = InPlaceComposer.readLength
    /// Unseen units read besides `InPlaceComposer.readLength`: Return in a code editor also puts
    /// in the indentation of the line.
    static let unseenLimit = 64

    /// The split that `read`, the text before the app's caret `caret`, shows; nil unless it ends
    /// with the units of the word and, between them, whitespace the input method never typed: no
    /// more than `caret` minus the followed caret, the rest of which stands before the word (a
    /// word end no key asked about). Each run of it stands after a key typed at the caret, or
    /// before the first one, and only keys typed since the app's last answer
    /// (`typedSinceAnswer`) come after it. `word`: the engine before `key`, showing
    /// `passedThrough` when it tracks no letters (D33). Only at a `key` that types nothing may a
    /// split change no text (`changesText`).
    static func find(
        read: [UInt16], caret: Int, followed: Int, word: VietEngine, key: Key,
        keysAtCaret: [KeyAtCaret], typedSinceAnswer: [UInt16],
        passedThrough: [Unicode.Scalar] = []
    ) -> UnseenWordEnd? {
        let unseen = caret - followed
        guard unseen > 0, word.isComposing else { return nil }
        let shown = units(word.lastShown != nil ? word.shown : passedThrough)
        guard
            let gaps = gaps(in: read, between: shown, unseen: unseen)
                ?? gaps(in: read, between: shown, unseen: unseen, withLineStarts: true),
            let first = gaps.first
        else { return nil }
        let after = Array(shown[first.offset...])
        guard typedSinceAnswer.suffix(after.count).elementsEqual(after),
            let keys = keysAfter(gaps, in: keysAtCaret, wordLength: shown.count)
        else { return nil }
        let held = keys.first?.first?.engineBefore ?? word
        // The read may not reach the word's start; what the end deletes must be in it (`applied`).
        let inWord = gaps.reduce(0) { $0 + $1.text.count }
        let heldLength = min(first.offset, read.count - inWord - after.count)
        guard heldLength > 0,
            held.lastShown == nil || units(held.shown)[...] == shown[..<first.offset]
        else { return nil }
        return split(
            span: Array(read.suffix(heldLength + inWord + after.count)), held: held,
            heldUnits: Array(shown[..<first.offset].suffix(heldLength)),
            wordsAfter: Array(zip(gaps.map(\.text), keys)), key: key, caret: caret)
    }

    /// The whitespace inside the word at the end of `read`, first to last, each run with the
    /// number of units of `shown` before it. nil: `read` ends with something else than the word,
    /// or, too short to reach the word's start, does not account for all `unseen` units.
    /// `withLineStarts`: a run may go on after its line break with what the app starts the new
    /// line with (`lineStart`).
    private static func gaps(
        in read: [UInt16], between shown: [UInt16], unseen: Int, withLineStarts: Bool = false
    ) -> [(offset: Int, text: [UInt16])]? {
        var gaps: [(offset: Int, text: [UInt16])] = []
        var left = unseen
        var offset = shown.count
        var rest = read[...]
        while offset > 0, let unit = rest.last {
            if unit == shown[offset - 1] {
                offset -= 1
                rest.removeLast()
                continue
            }
            let start = withLineStarts ? lineStart(endingWith: rest.suffix(left)) : nil
            guard left > 0, let gap = start ?? (isWordEndSpace(unit) ? rest.suffix(1) : nil)
            else { return nil }
            left -= gap.count
            rest.removeLast(gap.count)
            if gaps.last?.offset == offset {
                gaps[gaps.count - 1].text += gap.reversed()
            } else {
                gaps.append((offset, gap.reversed()))
            }
        }
        guard left == 0 || offset == 0 else { return nil }
        return gaps.reversed().map { ($0.offset, $0.text.reversed()) }
    }

    /// The end of `units` from its last line break, when it ends no word: what an editor writes at
    /// Return to go on with a comment or a list ("// ", "- ").
    private static func lineStart(endingWith units: ArraySlice<UInt16>) -> ArraySlice<UInt16>? {
        guard let lineBreak = units.lastIndex(where: { $0 == 0x0A || $0 == 0x0D }),
            InPlaceComposer.word(in: Array(units[lineBreak...])).isEmpty
        else { return nil }
        return units[lineBreak...]
    }

    /// The keys typed after each gap and before the next one; nil when a gap stands inside the
    /// units of one key or before the first key kept.
    private static func keysAfter(
        _ gaps: [(offset: Int, text: [UInt16])], in keysAtCaret: [KeyAtCaret], wordLength: Int
    ) -> [[KeyAtCaret]]? {
        var words: [[KeyAtCaret]] = []
        var keys = keysAtCaret[...]
        var offset = wordLength
        for gap in gaps.reversed() {
            var word: [KeyAtCaret] = []
            while offset > gap.offset, let key = keys.popLast() {
                offset -= key.typed.count
                word.append(key)
            }
            guard offset == gap.offset else { return nil }
            words.append(word.reversed())
        }
        return words.reversed()
    }

    /// Whitespace or a newline: what Return and Tab put in a text editor. Other characters
    /// reach the input method as keys, so alone they are not taken for a missed word end.
    static func isWordEndSpace(_ unit: UInt16) -> Bool {
        Unicode.Scalar(unit).map { CharacterSet.whitespacesAndNewlines.contains($0) } ?? false
    }

    private static func split(
        span: [UInt16], held: VietEngine, heldUnits: [UInt16],
        wordsAfter: [(gap: [UInt16], keys: [KeyAtCaret])], key: Key, caret: Int
    ) -> UnseenWordEnd? {
        var engine = held
        var shown = heldUnits
        var replacement: [UInt16] = []
        for (gap, keys) in wordsAfter {
            guard let end = applied(ended(&engine), to: shown, key: nil) else { return nil }
            replacement += end + gap
            // The keys after the boundary went in unchanged on a held word past valid (D30); a
            // new word gives them their own meaning ("too" → "tô").
            engine = VietEngine(options: held.options)
            shown = []
            for key in keys {
                guard let typed = applied(engine.handle(key.key), to: shown, key: key.key)
                else { return nil }
                shown = typed
            }
        }
        let engineBeforeKey = engine
        let action: Action
        var typed: Unicode.Scalar?
        switch key {
        case .character(let scalar):
            action = engine.handle(scalar)
            typed = scalar
        case .wordEnd: action = ended(&engine)
        case .other: action = .passThrough
        }
        guard let afterKey = applied(action, to: shown, key: typed) else { return nil }
        replacement += afterKey
        let kept = zip(span, replacement).prefix { $0 == $1 }.count
        return UnseenWordEnd(
            range: NSRange(location: caret - span.count + kept, length: span.count - kept),
            text: String(decoding: replacement[kept...], as: UTF16.self),
            engine: engine, action: action, engineBeforeKey: engineBeforeKey,
            passedThrough: engine.isComposing && engine.lastShown == nil
                ? Array(String(decoding: afterKey, as: UTF16.self).unicodeScalars) : nil)
    }

    /// What the end of the word changes; nothing in one past the length tracked (D33).
    private static func ended(_ engine: inout VietEngine) -> Action {
        engine.lastShown == nil ? .passThrough : engine.endWord()
    }

    /// `shown` after `action`; `key` is the character a pass-through adds. nil when the
    /// action deletes more than `shown`.
    private static func applied(_ action: Action, to shown: [UInt16], key: Unicode.Scalar?)
        -> [UInt16]?
    {
        switch action {
        case .passThrough:
            return shown + (key.map { Array(String(Character($0)).utf16) } ?? [])
        case .replace(let deleteCount, let insert):
            guard deleteCount <= shown.count else { return nil }
            return Array(shown.dropLast(deleteCount)) + Array(insert.description.utf16)
        }
    }

    private static func units(_ scalars: [Unicode.Scalar]) -> [UInt16] {
        Array(String(String.UnicodeScalarView(scalars)).utf16)
    }
}
