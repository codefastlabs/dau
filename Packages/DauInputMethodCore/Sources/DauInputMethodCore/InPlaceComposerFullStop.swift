import DauEngine
import DauShared
import Foundation

/// D47 "Hai dấu cách thành dấu chấm": macOS makes a full stop of two spaces only when the input
/// method gives both keys back to the app, and Dấu types its spaces itself (N3), so it does the same
/// when the setting of macOS is on.
extension InPlaceComposer {
    /// The two spaces are less than this apart, as macOS asks (measured on macOS 27.3).
    static let fullStopWindow: TimeInterval = 0.4

    /// The second of two spaces: the first becomes a full stop, with one `selectedRange`, one read
    /// and one `insertText` (N3). nil: the key is a space like any other.
    mutating func fullStop(settled: Bool, sinceLast: TimeInterval?, client: some InPlaceClient)
        -> Outcome?
    {
        guard twoSpacesMakeFullStop, thisKey.character == " ", thisKey.previous.typedSpace,
            !thisKey.isRepeat, let sinceLast, (0..<Self.fullStopWindow).contains(sinceLast),
            tracker.coordinates == .document, !readUnavailable
        else { return nil }
        let selection = askSelection(client: client)
        guard selection.length == 0, selection.location != NSNotFound,
            isCaretNow(selection.location, settled: settled, client: client),
            let text = readUncounted(before: selection.location, client: client),
            Self.takesFullStop(text)
        else { return nil }
        let result = replace(
            deleteCount: 1, insert: TextBuffer([".", " "]), selection: selection, client: client)
        guard result.consumed else { return nil }
        tracker.endWord()
        noteTextBefore(String(text.dropLast()) + ". ", at: selection.location + 1)
        return result
    }

    /// Whether the app has its caret at `caret` now. A late app may show the end of an earlier word,
    /// which looks the same; in a field that is never late, macOS moved the caret as it corrected the
    /// word (D11 "App trả lời chậm"). With no caret followed, only the pause since the key before
    /// tells.
    private mutating func isCaretNow(_ caret: Int, settled: Bool, client: some InPlaceClient)
        -> Bool
    {
        guard let followed = tracker.followed.caret else { return settled }
        if caret == followed { return true }
        learnAnswers(of: client)
        return !tracker.mayBeLate(at: caret)
    }

    /// Whether macOS makes a full stop of the space `text` ends with and one more: there is
    /// something before that space other than a space, and no mark that already ends or breaks the
    /// sentence, also when quotes follow the mark. The rule of macOS says the same of quotes, but an
    /// input method of Apple gets it asked about the last two characters only.
    static func takesFullStop(_ text: String) -> Bool {
        var rest = text.unicodeScalars[...]
        guard rest.popLast() == " " else { return false }
        while let last = rest.last, quotes.contains(last) { rest.removeLast() }
        guard let last = rest.last else { return false }
        return !last.properties.isWhitespace && !marks.contains(last)
    }

    private static let quotes = Set("\"'“”‘’»".unicodeScalars)
    /// With the full stops of five other scripts, and U+200B, which macOS counts as a space.
    private static let marks = Set(
        ("!,-.:;?‒–—‼‽⁈⁉、。" + "\u{589}\u{6D4}\u{964}\u{1362}\u{166E}" + "\u{200B}")
            .unicodeScalars)
}
