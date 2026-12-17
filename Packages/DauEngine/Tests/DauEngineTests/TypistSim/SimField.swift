// Text fields the simulated typist types into (TypistSimTests).
@testable import DauEngine

protocol SimField {
    init(_ options: EngineOptions, variant: SimVariant)
    /// One key: "⌫" is Backspace, everything else a typed character.
    mutating func press(_ key: Unicode.Scalar)
    var text: [Unicode.Scalar] { get }
}

/// Candidate changes to Dấu that exist only in the simulator, acting on the engine from
/// outside and on `ImkField` (docs/internal/research/EditingTypedText.md, section 4.2).
/// Empty is Dấu as it is.
struct SimVariant: OptionSet, Hashable, Sendable {
    let rawValue: Int

    /// (b) After ⌫ back into a word D4 restored, the next letter or mark key retypes the
    /// remembered keys plus itself into a fresh engine and shows the result when it is a
    /// valid prefix (D30). The memory lasts through at most two word-ending characters
    /// and the ⌫ over them.
    static let restoredKeys = SimVariant(rawValue: 1)
    /// (b′) As (b), and also rewrite at the ⌫ itself when the remembered keys left form a
    /// full valid syllable (D31): "ddungsg␣⌫⌫" shows "đúng".
    static let rewriteOnBackspace = SimVariant(rawValue: 2)
    /// (c) ⌫ over a character typed unchanged on a word locked by spelling (D30) restores
    /// the engine state from before that key.
    static let tailStraight = SimVariant(rawValue: 4)

    var label: String {
        if isEmpty { return "a" }
        var parts: [String] = []
        if contains(.rewriteOnBackspace) { parts.append("b′") } else if contains(.restoredKeys) { parts.append("b") }
        if contains(.tailStraight) { parts.append("c") }
        return parts.joined(separator: "+")
    }

    /// The rows of section 4.2, in table order.
    static let options: [SimVariant] = [
        [], [.restoredKeys], [.restoredKeys, .rewriteOnBackspace], [.tailStraight],
        [.restoredKeys, .tailStraight], [.restoredKeys, .rewriteOnBackspace, .tailStraight],
    ]
}

/// The engine alone through `Typist`, with no D20 read; ignores `variant`.
struct EngineField: SimField {
    var typist: Typist
    init(_ options: EngineOptions, variant: SimVariant = []) { typist = Typist(options) }
    mutating func press(_ key: Unicode.Scalar) { typist.type(String(key)) }
    var text: [Unicode.Scalar] { typist.text }
}

/// The engine plus the input method's D20 reads (`ExternalCasesTests.seedTypedWord`) in
/// a synchronous field with the caret at the end.
///
/// `TypistSimTests.matrixRows` checks it against rows measured with the real
/// `InPlaceComposer`. Not modelled: late or empty answers, autocorrect, underline mode
/// (D13), fields that ignore the replacement range (D43), arrows and clicks.
struct ImkField: SimField {
    var field: ExternalCasesTests.Field
    let method: EngineOptions.InputMethod
    let variant: SimVariant

    /// (b): the restored word, with `after` word-ending characters still after the caret.
    enum Memory: Equatable {
        case ended(word: [Unicode.Scalar], after: Int)
        case inside([Unicode.Scalar])
    }
    var memory: Memory?
    /// D20 "Từ D4 vừa khôi phục sau gõ đúp": the engine from just before a word end that
    /// dropped a double key's baseline, the restored word left on screen, word-ending
    /// characters still after the caret, and the letters through the double key's letter.
    var restoredDouble: (engine: VietEngine, word: [Unicode.Scalar], after: Int, letters: Int)?
    /// Keys that `restoredDouble` took.
    var restoredDoubleKeys = 0
    /// (c): the engine before each character typed straight on a word locked by spelling.
    var tail: [VietEngine] = []

    /// False: no D20 read, as with `Typist`, but with the variant.
    var reads = true

    init(_ options: EngineOptions, variant: SimVariant = []) {
        field = ExternalCasesTests.Field(engine: VietEngine(options: options))
        method = options.inputMethod
        self.variant = variant
    }

    var text: [Unicode.Scalar] { field.text }

    static func isBoundary(_ key: Unicode.Scalar) -> Bool {
        Letters.decompose(key.value) == nil && key.value >= 0x20 && key.value != 0x7F
    }

    mutating func press(_ key: Unicode.Scalar) {
        if key == "⌫" { backspace(); return }
        if key == "←" {
            // D4 reset; the caret stays at the end in this model.
            field.engine.reset()
            field.knownNoWord = false
            memory = nil
            restoredDouble = nil
            tail.removeAll()
            return
        }
        if key == "⏎" {
            let ending = field.engine
            field.apply(field.engine.endWord(), passing: nil)
            restoredDouble = nil
            if reads, let letters = ending.lettersThroughDroppedDouble {
                let word = Array(ExternalCasesTests.trailingWord(field.text))
                if !word.isEmpty { restoredDouble = (ending, word, 1, letters) }
            }
            field.text.append("\n")
            field.knownNoWord = false
            memory = nil
            tail.removeAll()
            return
        }
        let before = field.engine
        let textBefore = field.text
        let remembered = memory
        memory = nil
        let rememberedDouble = restoredDouble
        restoredDouble = nil
        let mark = ExternalCasesTests.isMarkKey(key, method: method)
        var done = false

        if reads, let r = rememberedDouble, r.after == 0, r.engine.shown.count == r.letters - 1,
           mark || ExternalCasesTests.isLetter(key), !field.engine.isComposing,
           ExternalCasesTests.trailingWord(Array(field.text.suffix(16))) == r.word {
            var e = r.engine
            e.restoreFromAppText(r.word)
            _ = e.handle(key)
            if e.isComposing, !e.isSpellingLocked, e.lastShown != nil {
                field.text.removeLast(r.word.count)
                field.text.append(contentsOf: e.shown)
                field.engine = e
                restoredDoubleKeys += 1
                done = true
            }
        }

        if case .ended(let word, let after) = remembered, Self.isBoundary(key), after < 2 {
            memory = .ended(word: word, after: after + 1)
        }
        if reads, case .inside(let keys) = remembered, !field.engine.isComposing, !field.knownNoWord,
           mark || ExternalCasesTests.isLetter(key) {
            done = replay(keys, key)
        }

        if !done {
            var action: Action?
            if reads, !field.engine.isComposing, !field.knownNoWord, mark || ExternalCasesTests.isLetter(key) {
                action = ExternalCasesTests.seedTypedWord(&field, key: key, letter: !mark)
                if action == nil { field.engine.reset() }
            }
            field.apply(action ?? field.engine.handle(key), passing: key)
        }
        if !field.engine.isComposing { field.knownNoWord = true }

        if reads, VietEngine.endsWord(key), let letters = before.lettersThroughDroppedDouble,
           field.text.last == key {
            let word = Array(ExternalCasesTests.trailingWord(Array(field.text.dropLast())))
            if !word.isEmpty { restoredDouble = (before, word, 1, letters) }
        }
        // (b): a word-ending character that made D4 restore the word.
        if variant.contains(.restoredKeys), before.isComposing, before.lastShown != nil,
           !field.engine.isComposing, Self.isBoundary(key), field.text.last == key {
            let word = Array(ExternalCasesTests.trailingWord(Array(field.text.dropLast())))
            if word != before.shown, !word.isEmpty { memory = .ended(word: word, after: 1) }
        }
        // (c): a character typed straight on a word locked by spelling.
        if variant.contains(.tailStraight), field.engine.isSpellingLocked,
           field.text.count == textBefore.count + 1, field.text.last == key,
           field.text.starts(with: textBefore) {
            tail.append(before)
        } else {
            tail.removeAll()
        }

    }

    /// (b) at the D20 read: the remembered keys and `key` typed into a fresh engine.
    mutating func replay(_ keys: [Unicode.Scalar], _ key: Unicode.Scalar) -> Bool {
        let window = Array(field.text.suffix(16))
        guard keys.count < window.count || keys.count == field.text.count,
              ExternalCasesTests.trailingWord(window) == keys else { return false }
        var e = VietEngine(options: field.engine.options)
        for k in keys { _ = e.handle(k) }
        _ = e.handle(key)
        guard e.isComposing, !e.isSpellingLocked, e.lastShown != nil, e.shown != keys + [key] else { return false }
        field.text.removeLast(keys.count)
        field.text.append(contentsOf: e.shown)
        field.engine = e
        return true
    }

    mutating func backspace() {
        let remembered = memory
        memory = nil
        if var r = restoredDouble, !field.engine.isComposing {
            restoredDouble = nil
            if r.after > 0 {
                r.after -= 1
                restoredDouble = r
            } else if !r.word.isEmpty {
                r.word.removeLast()
                r.engine.backspace()
                if !r.word.isEmpty && r.engine.isComposing { restoredDouble = r }
            }
        } else {
            restoredDouble = nil
        }
        if variant.contains(.tailStraight), field.engine.isSpellingLocked, let snapshot = tail.popLast() {
            field.engine = snapshot
            if !field.text.isEmpty { field.text.removeLast() }
            if !field.engine.isComposing { field.knownNoWord = false }
            return
        }
        tail.removeAll()
        let composing = field.engine.isComposing
        if !field.text.isEmpty { field.text.removeLast() }
        field.engine.backspace()
        if !field.engine.isComposing { field.knownNoWord = false }

        guard !composing else { return }
        switch remembered {
        case .ended(let word, let after):
            memory = after > 1 ? .ended(word: word, after: after - 1) : .inside(word)
        case .inside(var keys):
            keys.removeLast()
            guard !keys.isEmpty else { return }
            memory = .inside(keys)
            if variant.contains(.rewriteOnBackspace) { rewriteAtBackspace(keys) }
        case nil:
            break
        }
    }

    /// (b′): shows the keys left when they form a full syllable.
    mutating func rewriteAtBackspace(_ keys: [Unicode.Scalar]) {
        guard ExternalCasesTests.trailingWord(Array(field.text.suffix(16))) == keys else { return }
        var e = VietEngine(options: field.engine.options)
        for k in keys { _ = e.handle(k) }
        guard e.isComposing, !e.isSpellingLocked, e.lastShown != nil, e.shown != keys else { return }
        var end = e
        guard case .passThrough = end.endWord() else { return }
        field.text.removeLast(keys.count)
        field.text.append(contentsOf: e.shown)
        field.engine = e
        memory = nil
    }
}
