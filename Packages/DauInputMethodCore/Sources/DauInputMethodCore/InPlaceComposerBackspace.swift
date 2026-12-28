import DauEngine
import Foundation

/// What a ⌫ inside the word deletes in the app (D11 "⌫ trong từ").
extension InPlaceComposer {
    /// What the app showed when a ⌫ reached the word, before acting on it.
    public enum BackspaceTarget: String {
        /// The caret right after the word: the ⌫ deletes its last letter.
        case letter
        /// A suggestion the app keeps selected right after the word, which the ⌫ deletes instead.
        case suggestion
        /// Neither: a later key settles what the ⌫ deleted (`settleBackspace`).
        case unknown
    }

    /// One `selectedRange`, and one read when the ⌫s before this one may not be applied or no caret
    /// is followed (N3). Once a ⌫ is applied, an app that deleted a suggestion with it answers as
    /// one that has not applied it yet, so only now can the two be told apart.
    mutating func askBeforeBackspace(
        in word: VietEngine, client: some InPlaceClient
    ) -> (target: BackspaceTarget, answer: NSRange) {
        let answer = thisKey.selection ?? currentAnswer(of: client)
        // The answer as it came: `answer` takes one letter selected there for the last ⌫ still being
        // applied (`CursorTracker.caretBeforeReplacing`).
        if let selected = thisKey.answer, selected.length > 0,
            endsRight(before: selected.location, word, client: client)
        {
            return (.suggestion, selected)
        }
        let followed = tracker.followed.caret
        if answer.length == 0, answer.location == followed {
            wordState.editsAppliedAtBackspace =
                tracker.followed.editsRecorded &- tracker.followed.editsAnAnswerAtCaretMayLack
            return (.letter, answer)
        }
        // Late since the ⌫ before this one, the app showed no suggestion then.
        if answer.length == 0, answer.location != NSNotFound, !readUnavailable,
            isLateSinceBackspace(answer, word: word, client: client)
        {
            return (.letter, answer)
        }
        return (.unknown, answer)
    }

    /// The word ends at `location`. With no caret followed the text before it tells: the selection
    /// may be the word itself, picked with a click the input method does not see.
    private mutating func endsRight(
        before location: Int, _ word: VietEngine, client: some InPlaceClient
    ) -> Bool {
        if let followed = tracker.followed.caret { return followed == location }
        guard !readUnavailable, ClientRange.isUsable(position: location),
            let read = readOnce(before: location, client: client)
        else { return false }
        return Self.endsWithWord(Array(read.utf16), word.shown)
    }

    /// The app answers from before the last ⌫, which deletes a letter, or from before a key typed
    /// since. It had the edits before them when that ⌫ came, so an answer lacking more of them is of
    /// text that changed (a click the input method does not see).
    private mutating func isLateSinceBackspace(
        _ answer: NSRange, word: VietEngine, client: some InPlaceClient
    ) -> Bool {
        guard wordState.backspace == .letter,
            let lacking = editsLacking(at: answer, word: word, client: client)
        else { return false }
        return lacking <= tracker.followed.editsRecorded &- wordState.editsAppliedAtBackspace
    }

    /// The app, late, answers this key as it answered the ⌫ right before it, which it has not
    /// applied yet.
    mutating func answersAsAtLastBackspace(
        _ answer: NSRange, word: VietEngine, client: some InPlaceClient
    ) -> Bool {
        answer == thisKey.previous.backspaceAnswer
            && editsLacking(at: answer, word: word, client: client) != nil
    }

    /// How many of the latest edits the app lacks when the text before `answer` is the word from
    /// before them, at the followed caret too (`CursorTracker.prove`, `cacheForm`). They must delete
    /// text this composer knows, or a line break of the app's own would pass for it.
    private mutating func editsLacking(
        at answer: NSRange, word: VietEngine, client: some InPlaceClient
    ) -> Int? {
        guard let read = readOnce(before: answer.location, client: client) else { return nil }
        let shown = word.shown
        let proof = tracker.prove(
            Array(read.utf16), at: answer, inWord: true, cacheForm: true, requireDeletedText: true,
            accept: { Self.word(in: $0) == shown })
        return proof.text == nil ? nil : proof.edits
    }

    /// A pause (`backspaceWaitWindow`) as long as a busy page holds a key, unless it stops for
    /// longer, and shorter than a person takes to click or to undo with the mouse: the app is taken
    /// to have applied every key before it, and an older text after it is no late answer.
    mutating func noteAppCaughtUp() {
        wordState.editsAppliedAtBackspace = tracker.followed.editsRecorded
        tracker.lateness.noteCaughtUp()
        thisKey.previous.backspaceAnswer = nil
    }

    /// The keys a word keeps after a ⌫ (D32) may make a later key replace letters: at the word's
    /// end (D4), at the eighth letter (D33), or where a tone returns to its letter. The place is
    /// wrong when the ⌫ deleted something the app had put after the word, a line break of its own
    /// or a suggestion. So the first key they matter to asks what the ⌫ deleted; when the app does
    /// not show it, the word goes on from the text shown.
    mutating func settleBackspace(
        before key: UnseenWordEnd.Key, engine: inout VietEngine, client: some InPlaceClient
    ) {
        // The key goes on the restored word, which replaces the one on screen (D20).
        let goesOnRestoredWord = thisKey.previous.firstRetypedKey?.typed == 0
        guard goesOnRestoredWord || wordState.backspace != nil,
            // Return and Tab replace nothing there (D4 "Ô chọn rồi gõ").
            key != .wordEnd || activation.field.classification != .selectsThenTypes
        else { return }
        var byKeys = engine
        var fromText = engine
        fromText.goOnFromTextShown()
        let (action, actionFromText) = (byKeys.apply(key), fromText.apply(key))
        let probes =
            activation.field.isProbing && !activation.probedEarly
            && wordChangesAtEnd(byKeys) && !wordChangesAtEnd(fromText)
        guard goesOnRestoredWord || probes || action.replacesText || action != actionFromText
        else { return }
        let isConfirmed = isBackspaceConfirmed(engine, key, client: client)
        wordState.backspace = nil
        if isConfirmed {
            thisKey.replacesByKeysAfterBackspace = actionFromText == .passThrough
        } else {
            engine.goOnFromTextShown()
            // The app does not show the abbreviation the đ key would replace a letter of (D31).
            if engine.isSpellingLocked { engine.lockMarks() }
            thisKey.previous.firstRetypedKey = nil
        }
    }

    /// The app's caret is the followed one, the app has not applied the ⌫ yet, or the text read
    /// shows the letters left of the word right before the caret or before a word end the input
    /// method never saw.
    private mutating func isBackspaceConfirmed(
        _ word: VietEngine, _ key: UnseenWordEnd.Key, client: some InPlaceClient
    ) -> Bool {
        // A Return the app kept and the ⌫ that deleted it leave the caret where it was.
        let selection = askSelection(client: client) { composer, answer in
            !composer.readUnavailable
                && composer.unseenEnd(at: answer, (word, key), client: client) != nil
        }
        if selection.location == tracker.followed.caret { return true }
        guard word.isComposing, !readUnavailable,
            ClientRange.isUsable(position: selection.location),
            let read = readOnce(before: selection.location, client: client)
        else { return false }
        return Self.endsWithWord(Array(read.utf16), word.shown)
            || isLateSinceBackspace(selection, word: word, client: client)
            || answersAsAtLastBackspace(selection, word: word, client: client)
            || unseenEnd(at: selection, (word, key), client: client) != nil
    }
}

extension VietEngine {
    fileprivate mutating func apply(_ key: UnseenWordEnd.Key) -> Action {
        switch key {
        case .character(let scalar): handle(scalar)
        case .wordEnd: endWord()
        case .other: .passThrough
        }
    }
}

extension Action {
    /// More than text put in at the caret.
    fileprivate var replacesText: Bool {
        if case .replace(let deleteCount, _) = self { return deleteCount > 0 }
        return false
    }
}
