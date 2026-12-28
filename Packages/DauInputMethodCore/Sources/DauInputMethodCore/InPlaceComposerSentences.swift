import DauShared
import Foundation

/// D46 "Viết hoa đầu câu": the first letter of a sentence goes on as if typed with ⇧, so the engine
/// and every replacement after it hold the letter the app shows.
extension InPlaceComposer {
    /// `letter`, the first of a word, in upper case when the word is known to start a sentence. The
    /// same letter typed again right after one ⌫ deleted it stays as typed: the typist took the
    /// capital back. After more was deleted it is a word being corrected.
    mutating func sentenceCased(_ letter: Unicode.Scalar) -> Unicode.Scalar {
        guard capitalizesSentences, let capital = wordState.textBefore.capital(for: letter)
        else { return letter }
        lastKey.sentenceLetter = letter
        return thisKey.previous.deletedSentenceLetter == letter ? letter : capital
    }

    /// Where the D20 read does not come first: with D20 off, or after characters typed since a
    /// reset that alone do not tell. One `selectedRange` and one read (N3), until one gets nothing.
    mutating func readTextBefore(client: some InPlaceClient) {
        guard !readUnavailable, !activation.hidesTextBefore else { return }
        // Only the reads of D11 and D20 count for `failedReadLimit`.
        let failedReads = activation.failedReads
        defer { activation.failedReads = failedReads }
        let selection = askSelection(client: client)
        guard selection.length == 0 || selection.location == NSNotFound else { return }
        guard selection.location != NSNotFound, selection.location >= 0,
            let text = readOnce(before: selection.location, client: client)
        else {
            activation.hidesTextBefore = true
            return
        }
        noteTextBefore(text, at: selection.location)
    }

    /// `text` ends at the caret, `location`. A client that holds only the word before the caret
    /// does not show what comes before it (D11).
    mutating func noteTextBefore(_ text: String, at location: Int) {
        guard capitalizesSentences, tracker.coordinates == .document else { return }
        // Google Docs answers 1 and gives one character wherever its caret is
        // (docs/internal/Compatibility.md 5.10), so one space alone tells nothing.
        let isOneSpace = location == 1 && text.unicodeScalars.allSatisfy(TextBeforeWord.isSpace)
        wordState.textBefore = TextBeforeWord(
            text, isWhole: text.utf16.count == location && !isOneSpace)
    }

    /// `ending` was typed, after `word` if there was one. nil `word`: its letters are not known.
    mutating func noteTextBeforeNextWord(_ word: [Unicode.Scalar]?, ending: Unicode.Scalar) {
        guard capitalizesSentences else { return }
        // macOS may put a full stop for the first of two spaces, which only the app's text shows.
        let mayBeFullStop =
            ending == " " && word?.isEmpty == true && wordState.textBefore.endsWithSpace
            && wordState.textBefore.startsSentence == false
        if let word, !mayBeFullStop {
            wordState.textBefore.append(word)
        } else {
            wordState.textBefore = TextBeforeWord()
        }
        wordState.textBefore.append([ending])
    }
}
