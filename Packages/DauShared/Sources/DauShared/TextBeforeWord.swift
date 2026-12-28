/// The end of the text before the word being typed, as far as it is known: enough to tell whether
/// that word starts a sentence (D46).
public struct TextBeforeWord: Equatable, Sendable {
    private(set) var end: [Unicode.Scalar] = []
    /// `end` begins where the text of the field does.
    private(set) var isWhole = false

    private static let limit = 16
    private static let sentenceMarks: Set<Unicode.Scalar> = [".", "!", "?"]
    private static let openers: Set<Unicode.Scalar> = ["\"", "'", "“", "‘", "«", "("]
    private static let closingQuotes: Set<Unicode.Scalar> = ["\"", "'", "”", "’", "»"]

    public init() {}

    /// `text` ends at the caret and is all there is before it when `isWhole`.
    public init(_ text: String, isWhole: Bool) {
        self.isWhole = isWhole
        append(text.unicodeScalars)
    }

    public mutating func append(_ typed: some Sequence<Unicode.Scalar>) {
        end += typed
        guard end.count > Self.limit else { return }
        end.removeFirst(end.count - Self.limit)
        isWhole = false
    }

    public var endsWithSpace: Bool { end.last.map(Self.isSpace) ?? false }

    /// nil: the known text does not reach far enough back to tell.
    public var startsSentence: Bool? {
        var rest = end[...]
        while let last = rest.last, Self.openers.contains(last) { rest.removeLast() }
        let hasSpace = rest.last.map(Self.isSpace) ?? false
        while let last = rest.last, Self.isSpace(last) { rest.removeLast() }
        guard let last = rest.last else { return isWhole ? true : nil }
        if last.properties.isWhitespace { return true }  // a line break
        guard hasSpace else { return false }
        while let last = rest.last, Self.closingQuotes.contains(last) { rest.removeLast() }
        guard let mark = rest.popLast() else { return isWhole ? false : nil }
        guard Self.sentenceMarks.contains(mark) else { return false }
        return mark == "." ? Self.fullStopEndsSentence(after: rest, isWhole: isWhole) : true
    }

    /// `letter`, the first of the word, in upper case when the word starts a sentence; nil: it
    /// stays as typed.
    public func capital(for letter: Unicode.Scalar) -> Unicode.Scalar? {
        startsSentence == true ? Self.uppercased(letter) : nil
    }

    /// nil: not an ASCII lower-case letter, the only ones a key types.
    public static func uppercased(_ letter: Unicode.Scalar) -> Unicode.Scalar? {
        ("a"..."z").contains(letter) ? Unicode.Scalar(letter.value - 0x20) : nil
    }

    /// Not the last dot of an ellipsis or of an abbreviation such as "v.v.".
    private static func fullStopEndsSentence(
        after text: ArraySlice<Unicode.Scalar>, isWhole: Bool
    ) -> Bool? {
        guard let before = text.last else { return isWhole ? true : nil }
        guard before != ".", before != "…" else { return false }
        guard before.properties.isAlphabetic else { return true }
        guard let beforeLetter = text.dropLast().last else { return isWhole ? true : nil }
        return beforeLetter != "."
    }

    /// Whitespace that does not end a line.
    public static func isSpace(_ scalar: Unicode.Scalar) -> Bool {
        scalar == "\t" || scalar.properties.generalCategory == .spaceSeparator
    }
}
