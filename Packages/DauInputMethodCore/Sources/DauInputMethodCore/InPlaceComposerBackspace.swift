import DauEngine
import DauShared
import Foundation

/// What a ⌫ inside the word deletes in the app (D11 "⌫ trong từ").
extension InPlaceComposer {
    /// The complete transition for a ⌫, from observing what the app saw to updating this word.
    mutating func handleBackspaceKey(
        engine: inout VietEngine, client: some InPlaceClient
    ) -> Outcome {
        var ended: Outcome?
        let sent = stateBeforeBackspace(engine: engine, client: client)
        if engine.isComposing {
            let observation = askBeforeBackspace(in: engine, client: client)
            thisKey.backspace = observation
            switch observation.target {
            case .letter: break
            case .suggestion:
                // The word stays, and so does what the key before this one left.
                lastKey = thisKey.previous
                return Outcome()
            case .unknown:
                ended = endWordBeforeBackspace(
                    answered: observation.answer, engine: &engine, client: client)
            }
            lastKey.backspaceAnswer = observation.answer
        }
        if thisKey.wordAfterUnseenEnd == nil {
            endWordBeforeDeletedReturn(engine: &engine, client: client)
        }
        if !engine.isComposing, var remembered = thisKey.previous.restoredDouble {
            remembered.backspace()
            if !remembered.shown.isEmpty, remembered.composition.isComposing {
                lastKey.restoredDouble = remembered
            }
        }
        if !engine.isComposing, var restored = thisKey.previous.restoredWord {
            restored.backspace()
            if !restored.shown.isEmpty { lastKey.restoredWord = restored }
        }
        let composedBefore = engine.isComposing ? engine.shown : nil
        if engine.isComposing, engine.lastShown == nil, var word = wordState.passThroughWord,
            !word.isEmpty
        {
            word.removeLast()
            wordState.passThroughWord = word
        } else {
            wordState.passThroughWord = nil
        }
        let outcome = handleBackspace(engine: &engine)
        // ⌫ right after the first retyped key: the typist took it back.
        // D32 deletes a word of one character whole; the key went on it all the same.
        if var retype = thisKey.previous.firstRetypedKey, retype.typed == 1,
            composedBefore == retype.composed,
            engine.isComposing || retype.composed.count == 1
        {
            let shown = engine.isComposing ? engine.shown : []
            retype.typed = 0
            retype.composed = shown
            lastKey.firstRetypedKey = retype
        }
        if ended == nil { lastKey.sentBackspace = sent }
        lastKey.deletedSentenceLetter = thisKey.previous.sentenceLetter
        return ended ?? outcome
    }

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
    ) -> BackspaceObservation {
        let answer = thisKey.selection ?? currentAnswer(of: client)
        // The answer as it came: `answer` takes one letter selected there for the last ⌫ still being
        // applied (`CursorTracker.caretBeforeReplacing`).
        if let selected = thisKey.answer, selected.length > 0,
            endsRight(before: selected.location, word, client: client)
        {
            return BackspaceObservation(target: .suggestion, answer: selected)
        }
        let followed = tracker.followed.caret
        if answer.length == 0, answer.location == followed {
            wordState.editsAppliedAtBackspace =
                tracker.followed.editsRecorded &- tracker.followed.editsAnAnswerAtCaretMayLack
            return BackspaceObservation(target: .letter, answer: answer)
        }
        // Late since the ⌫ before this one, the app showed no suggestion then.
        if answer.length == 0, answer.location != NSNotFound, !readUnavailable,
            isLateSinceBackspace(answer, word: word, client: client)
        {
            return BackspaceObservation(target: .letter, answer: answer)
        }
        return BackspaceObservation(target: .unknown, answer: answer)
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

    /// ⌫ in a word its end would restore, in an app that may withhold Return: the word before an
    /// unseen word end ends first, as nothing in the text shows that word end once ⌫ deleted it
    /// (D4). The engine holds the letters after that word end. It may stand right before the
    /// letter ⌫ deletes, so the word without that letter counts too ("law", Return, "n": "lăn"
    /// stays).
    private mutating func endWordBeforeBackspace(
        answered: NSRange, engine: inout VietEngine, client: some InPlaceClient
    ) -> Outcome? {
        guard wordEndDelivery != .given else { return nil }
        if !readUnavailable, answered.length == 0, answered.location != NSNotFound,
            answered.location > tracker.followed.caret ?? .max
        {
            _ = readOnce(before: answered.location, client: client)
        }
        let ended = endWordBeforeUnseenEnd(
            engine: engine, endingBefore: wordState.keysAtCaret.last?.engineBefore,
            answered: (answered, thisKey.read), client: client)
        guard let after = thisKey.wordAfterUnseenEnd else { return nil }
        thisKey.keysAtCaret = []
        continueAfterUnseenEnd(after, engine: &engine)
        return ended
    }

    /// ⌫ right after a Return or Tab the app kept (D4), whose whitespace the ⌫ deletes and not a
    /// letter: the word ends there, as at a Return the input method sees. Asked before the app acts
    /// on the ⌫, as after it the app answers like one that has not applied it yet. An app late since a
    /// ⌫ before this one has its caret ahead too, but shows what that ⌫ deleted, never a line break: past one
    /// deleted no caret is followed (`CursorTracker.backspaceOutsideWord`).
    private mutating func endWordBeforeDeletedReturn(
        engine: inout VietEngine, client: some InPlaceClient
    ) {
        guard wordEndDelivery != .given, !readUnavailable, tracker.coordinates == .document,
            let followed = tracker.followed.caret,
            case let answer = thisKey.backspace?.answer ?? thisKey.selection
                ?? currentAnswer(of: client),
            answer.length == 0, answer.location != NSNotFound, answer.location > followed,
            let read = readOnce(before: answer.location, client: client).map({ Array($0.utf16) })
        else { return }
        let hidden = answer.location - followed
        let typed = tracker.followed.typedBeforeCaret.suffix(max(0, read.count - hidden))
        guard !typed.isEmpty, read.dropLast(hidden).suffix(typed.count).elementsEqual(typed),
            read.suffix(hidden).allSatisfy(UnseenWordEnd.isWordEndSpace),
            tracker.caretBeforeDeletion == nil || Self.hasLineBreak(read.suffix(hidden))
        else { return }
        wordEndDelivery.noteWithheld()
        if engine.isComposing {
            thisKey.previous.restoredWord = Self.restoredWord(
                engine, word: engine.shown, deleteCount: 0, insert: [])
            thisKey.previous.restoredWord?.endings = hidden
        } else {
            thisKey.previous.restoredWord?.endings += hidden
            thisKey.previous.restoredDouble?.endings += hidden
        }
        thisKey.previous.produced = nil
        thisKey.keysAtCaret = []
        engine.reset()
        wordState = WordState()
        tracker.typedAtCaret(String(decoding: read.suffix(hidden), as: UTF16.self))
        tracker.endWord()
        // One ⌫ may delete a whole step of indentation: how much text is left is not known.
        if !Self.hasLineBreak(read.suffix(1)) {
            thisKey.previous.restoredWord = nil
            thisKey.previous.restoredDouble = nil
            tracker.invalidate()
        }
    }

    private static func hasLineBreak(_ units: some Sequence<UInt16>) -> Bool {
        units.contains { $0 == 0x0A || $0 == 0x0D }
    }

    /// ⌫ is never consumed: the app's own Delete removes the last character shown, marks included,
    /// and the engine drops the same letter (D32). What the key asks the app is asked before this.
    private mutating func handleBackspace(engine: inout VietEngine) -> Outcome {
        let wasComposing = engine.isComposing
        let recordedBefore = tracker.followed.editsRecorded
        engine.backspace()
        if engine.isComposing, let deleted = thisKey.keysAtCaret.last {
            wordState.typedSinceAnswer.backspace(deleted.typed.count)
            wordState.keysAtCaret = thisKey.keysAtCaret.dropLast()
        } else {
            wordState.typedSinceAnswer.clear()
            wordState.keysAtCaret = []
        }
        if wasComposing {
            tracker.backspacePassedThrough()
        } else {
            tracker.backspaceOutsideWord()
        }
        wordState.backspace = engine.isComposing ? thisKey.backspace?.target : nil
        if !engine.isComposing {
            tracker.endWord()
            wordState.before = .unknown
            wordState.textBefore = TextBeforeWord()
            wordState.checkedLockedWord = false
            wordState.anchorsAfterBackspace = tracker.followed.caret == nil
        }
        if !wasComposing, let produced = thisKey.previous.produced, !produced.backspaced {
            // The one ⌫ over the character that ended the produced word.
            lastKey.produced = ProducedWord(word: produced.word, backspaced: true)
        }
        if tracker.followed.editsRecorded != recordedBefore,
            let pending = tracker.caretBeforeDeletion
        {
            lastKey.caretBeforeDeletion = pending
        }
        return Outcome()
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
