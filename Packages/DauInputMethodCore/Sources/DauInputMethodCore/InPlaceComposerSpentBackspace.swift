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
    }

    /// Whether the field answers at once (`InPlaceClient.answersAtOnce`), asked at the first ⌫ of
    /// an activation (N3): another kind of field is another client of the input method.
    private mutating func fieldAnswersAtOnce(_ client: some InPlaceClient) -> Bool {
        if let known = activation.answersAtOnce { return known }
        let atOnce = client.answersAtOnce
        activation.answersAtOnce = atOnce
        return atOnce
    }

    /// What the next key needs to take this ⌫ back, before the ⌫ changes anything. nil: the field
    /// may be late, or the ⌫ deletes a selection.
    mutating func stateBeforeBackspace(engine: VietEngine, client: some InPlaceClient)
        -> SentBackspace?
    {
        guard fieldAnswersAtOnce(client) else { return nil }
        let (tracker, wordState) = (tracker, wordState)
        let answer = thisKey.selection ?? currentAnswer(of: client)
        thisKey.selection = answer
        guard answer.length == 0, answer.location != NSNotFound else { return nil }
        return SentBackspace(
            engine: engine, tracker: tracker, wordState: wordState, previous: thisKey.previous,
            caret: answer.location)
    }

    /// In a field that answers at once, the key after a ⌫ asks where the caret is. Still where it
    /// was before that ⌫: the ⌫ deleted nothing, and the word goes on as if it had not come. Any
    /// other field may only be late, and its next answers tell (`settleBackspace`).
    ///
    /// Keys that end the word without changing it ask nothing.
    mutating func takeBackSpentBackspace(
        before route: KeyRoute, engine: inout VietEngine, client: some InPlaceClient
    ) {
        switch route {
        case .character, .backspace, .endWord: break
        case .ignore, .move, .step: return
        }
        guard let sent = thisKey.previous.sentBackspace else { return }
        let answer = Self.selectedRange(of: client)
        if answer == NSRange(location: sent.caret, length: 0) {
            engine = sent.engine
            tracker = sent.tracker
            wordState = sent.wordState
            thisKey = KeyState(route, after: sent.previous, in: wordState)
            thisKey.tookBackBackspace = true
        }
        // Settled: a later key does not judge this ⌫ again.
        thisKey.previous.sentBackspace = nil
        thisKey.selection = noteAnswer(answer)
    }
}
