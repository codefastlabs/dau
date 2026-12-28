import DauEngine
import Foundation

/// A ⌫ the app spends on something the input method is not told of (D11 "⌫ trong từ"), as Spotlight
/// on the suggestion it draws after the word: the letter stays, and the typist presses ⌫ again.
extension InPlaceComposer {
    /// The state a ⌫ came in, kept for the next key.
    final class SentBackspace {
        let engine: VietEngine
        let tracker: CursorTracker
        let wordState: WordState
        /// What the key before the ⌫ left for it.
        let previous: LastKey
        /// Where the app's caret was.
        let caret: Int

        init(
            engine: VietEngine, tracker: CursorTracker, wordState: WordState, previous: LastKey,
            caret: Int
        ) {
            self.engine = engine
            self.tracker = tracker
            self.wordState = wordState
            self.previous = previous
            self.caret = caret
        }

        /// The text that ended at `caret`, precomposed: the word as shown, or the last character
        /// typed when no word was being typed. Empty when nothing is known of it.
        var textAtCaret: [UInt16] {
            guard engine.isComposing else {
                return Array(tracker.followed.typedBeforeCaret.suffix(1))
            }
            let shown = engine.lastShown == nil ? wordState.passThroughWord ?? [] : engine.shown
            return Array(
                String(String.UnicodeScalarView(shown)).precomposedStringWithCanonicalMapping.utf16)
        }
    }

    /// What the field's answers may lack, asked once an activation (N3), at the first ⌫ or before the
    /// first answer that may be judged late: another kind of field is another client of the input
    /// method.
    @discardableResult
    mutating func learnAnswers(of client: some InPlaceClient) -> FieldAnswers {
        if let known = activation.answers { return known }
        let answers = FieldAnswers(attributes: client.attributesForMarkedText)
        activation.answers = answers
        tracker.answers = answers
        return answers
    }

    /// What the next key needs to take this ⌫ back, before the ⌫ changes anything. nil: the field
    /// may be late, or the ⌫ deletes a selection.
    mutating func stateBeforeBackspace(engine: VietEngine, client: some InPlaceClient)
        -> SentBackspace?
    {
        guard learnAnswers(of: client) == .complete else { return nil }
        let (tracker, wordState) = (tracker, wordState)
        let answer = thisKey.selection ?? currentAnswer(of: client)
        thisKey.selection = answer
        guard answer.length == 0, answer.location != NSNotFound else { return nil }
        return SentBackspace(
            engine: engine, tracker: tracker, wordState: wordState, previous: thisKey.previous,
            caret: answer.location)
    }

    /// In a field that answers at once, the key after a ⌫ asks where the caret is, and reads the text
    /// before it when it has not moved. The word still there: the ⌫ deleted nothing, and the word goes
    /// on as if it had not come. Any other field may only be late, and its next answers tell
    /// (`settleBackspace`).
    ///
    /// Keys that only reset ask nothing.
    mutating func takeBackSpentBackspace(
        before route: KeyRoute, engine: inout VietEngine, client: some InPlaceClient
    ) {
        switch route {
        case .character, .backspace, .endWord: break
        case .ignore, .move, .step: return
        }
        guard let sent = thisKey.previous.sentBackspace else { return }
        let answer = Self.selectedRange(of: client)
        if takeBack(sent, answered: answer, engine: &engine, client: client) {
            let read = thisKey.read
            thisKey = KeyState(route, after: sent.previous, in: wordState)
            thisKey.read = read
            thisKey.tookBackBackspace = true
        }
        // Settled: a later key does not judge this ⌫ again.
        thisKey.previous.sentBackspace = nil
        thisKey.selection = noteAnswer(answer)
    }

    /// Puts back the state `sent` came in, when it deleted nothing; whether it did.
    mutating func takeBack(
        _ sent: SentBackspace, answered answer: NSRange, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Bool {
        guard answer == NSRange(location: sent.caret, length: 0), isTextStillThere(sent, client)
        else { return false }
        engine = sent.engine
        tracker = sent.tracker
        wordState = sent.wordState
        return true
    }

    /// One read (`readOnce`): the caret is also back where it was when something else put one
    /// character where the ⌫ deleted one, as a Return the app runs itself or a paste with the mouse.
    private mutating func isTextStillThere(_ sent: SentBackspace, _ client: some InPlaceClient)
        -> Bool
    {
        let expected = sent.textAtCaret
        guard !expected.isEmpty, !readUnavailable,
            let read = readOnce(before: sent.caret, client: client), !read.isEmpty
        else { return false }
        let units = Array(read.precomposedStringWithCanonicalMapping.utf16)
        return units.suffix(expected.count).elementsEqual(expected.suffix(units.count))
    }
}
